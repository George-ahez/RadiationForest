-- Every client animates server-approved pats; no uploaded animation is required.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local UserInputService=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local player=Players.LocalPlayer
local Settings=require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig")).PetPetting
local request=ReplicatedStorage:WaitForChild("GameRemotes"):WaitForChild("PetCompanionInteraction")
local playerGui=player:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui")
gui.Name,gui.ResetOnSpawn,gui.DisplayOrder="PetInteractionHUD",false,7
gui.ScreenInsets,gui.Parent=Enum.ScreenInsets.CoreUISafeInsets,playerGui
local button=Instance.new("TextButton")
button.Name,button.AnchorPoint,button.Position="PetCompanion",Vector2.new(.5,.5),UDim2.fromScale(.5,.73)
button.Size,button.BackgroundColor3=UDim2.fromOffset(188,46),Color3.fromRGB(45,87,75)
button.BackgroundTransparency,button.TextColor3=.15,Color3.fromRGB(240,234,218)
button.Font,button.TextSize,button.Visible=Enum.Font.GothamBold,14,false
button.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,10);corner.Parent=button
local help=Instance.new("TextLabel")
help.Name,help.Position,help.Size="Help",UDim2.new(0,-35,1,6),UDim2.new(1,70,0,24)
help.BackgroundTransparency,help.TextColor3,help.TextSize=1,Color3.fromRGB(218,229,221),12
help.TextStrokeTransparency,help.Font,help.Parent=.5,Enum.Font.Gotham,button
help.Text="A moment with your companion"

local visuals={}
local cameraState
local ignoredUntil,pendingUntil,lastSent=0,0,-math.huge
local function clock() return workspace:GetServerTimeNow() end
local function localIdle()
	local c=player.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local root=c and c:FindFirstChild("HumanoidRootPart")
	return root and h and h.Health>0 and not h.Sit and not h.PlatformStand
		and h.MoveDirection.Magnitude<.05 and root.AssemblyLinearVelocity.Magnitude<.8
		and h.FloorMaterial~=Enum.Material.Air and not c:FindFirstChildOfClass("Tool")
		and not player:GetAttribute("IsCrouching")
end
local function menuOpen()
	if GuiService.MenuIsOpen or UserInputService:GetFocusedTextBox() then return true end
	for _,object in ipairs(playerGui:GetDescendants()) do
		if object:IsA("GuiButton") and object.Modal then
			local visible=true
			local ancestor=object
			while ancestor and ancestor~=playerGui do
				if ancestor:IsA("GuiObject") and not ancestor.Visible then visible=false;break end
				if ancestor:IsA("ScreenGui") and not ancestor.Enabled then visible=false;break end
				ancestor=ancestor.Parent
			end
			if visible then return true end
		end
	end
	return false
end
local function restoreCamera()
	if not cameraState then return end
	local saved=cameraState;cameraState=nil
	for part,modifier in pairs(saved.modifiers) do
		if part.Parent then part.LocalTransparencyModifier=modifier end
	end
	if workspace.CurrentCamera==saved.camera and saved.camera.CameraType==Enum.CameraType.Scriptable then
		saved.camera.CameraType=saved.kind
		if saved.subject and saved.subject.Parent then saved.camera.CameraSubject=saved.subject end
	end
end
local function cleanup(owner)
	local state=visuals[owner]
	if state then
		if state.ik then state.ik:Destroy() end
		if state.target then state.target:Destroy() end
		if state.pole then state.pole:Destroy() end
		if state.shoulder and state.shoulder.Parent then state.shoulder.Transform=state.originalTransform end
		visuals[owner]=nil
	end
	if owner==player then restoreCamera() end
end
local function cancelLocal()
	local untilTime=player:GetAttribute("PettingUntil") or 0
	if untilTime>clock() then
		ignoredUntil=untilTime
		request:FireServer("cancel")
	end
	cleanup(player)
end
local function createVisual(owner,untilTime)
	local character=owner.Character
	local human=character and character:FindFirstChildOfClass("Humanoid")
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local folder=workspace:FindFirstChild("PetCompanions")
	local pet=folder and folder:FindFirstChild("PetCompanion_"..owner.UserId)
	if not human or human.Health<=0 or not root or not pet
		or pet:GetAttribute("PetId")~=owner:GetAttribute("PettingPetId") then return end
	local state={character=character,root=root,pet=pet,untilTime=untilTime,startedAt=untilTime-Settings.Duration}
	local upper,hand=character:FindFirstChild("RightUpperArm"),character:FindFirstChild("RightHand")
	if upper and hand then
		state.target=Instance.new("Attachment")
		state.target.Name,state.target.Parent="PettingHandTarget",root
		state.pole=Instance.new("Attachment")
		state.pole.Name,state.pole.Position,state.pole.Parent="PettingElbowPole",Vector3.new(3,-.2,-.25),root
		state.ik=Instance.new("IKControl")
		state.ik.Name,state.ik.Type="PettingRightHand",Enum.IKControlType.Position
		state.ik.ChainRoot,state.ik.EndEffector=upper,hand
		state.ik.Target,state.ik.Pole=state.target,state.pole
		state.ik.Priority,state.ik.SmoothTime,state.ik.Weight=20,.06,0
		state.ik.Parent=human
	else
		local torso=character:FindFirstChild("Torso")
		local shoulder=torso and torso:FindFirstChild("Right Shoulder")
		if not shoulder or not shoulder:IsA("Motor6D") or not shoulder.Part0 or not shoulder.Part1 then return end
		state.shoulder,state.originalTransform=shoulder,shoulder.Transform
	end
	visuals[owner]=state
	if owner==player then
		pendingUntil=0
		local camera=workspace.CurrentCamera
		if camera then
			cameraState={camera=camera,kind=camera.CameraType,subject=camera.CameraSubject,modifiers={}}
			for _,object in ipairs(character:GetDescendants()) do
				if object:IsA("BasePart") then cameraState.modifiers[object]=object.LocalTransparencyModifier end
			end
			camera.CameraType=Enum.CameraType.Scriptable
		end
	end
end

local function pet()
	if not button.Visible or clock()<pendingUntil or not localIdle() or menuOpen() then return end
	if clock()-lastSent<.5 then return end
	lastSent,pendingUntil=clock(),clock()+1
	request:FireServer("start")
end
button.Activated:Connect(function()
	if visuals[player] then cancelLocal() else pet() end
end)
UserInputService.InputBegan:Connect(function(input,processed)
	if processed then return end
	if input.KeyCode==Enum.KeyCode.P or input.KeyCode==Enum.KeyCode.ButtonY then
		if visuals[player] then cancelLocal() else pet() end
	end
end)
player.CharacterRemoving:Connect(cancelLocal)
Players.PlayerRemoving:Connect(cleanup)

local elapsed=0
RunService.Heartbeat:Connect(function(dt)
	elapsed+=dt;if elapsed<.1 then return end;elapsed=0
	local time=clock()
	for _,owner in ipairs(Players:GetPlayers()) do
		local untilTime=owner:GetAttribute("PettingUntil") or 0
		local state=visuals[owner]
		if state and (untilTime~=state.untilTime or untilTime<=time or owner.Character~=state.character
			or not state.pet.Parent or not state.root.Parent or state.pet:GetAttribute("LookAtOwner")~=true) then
			cleanup(owner);state=nil
		end
		if not state and untilTime>time and (owner~=player or untilTime~=ignoredUntil) then createVisual(owner,untilTime) end
	end
	local active=visuals[player]~=nil
	local idle=localIdle()
	local blocked=menuOpen()
	if active and (not idle or blocked) then cancelLocal();active=false end
	button.Visible=not blocked and idle and (active or (Settings.Enabled and player:GetAttribute("PetInteractionAvailable")==true)) or false
	button.AutoButtonColor=clock()>=pendingUntil
	local control=UserInputService.TouchEnabled and "" or (UserInputService.GamepadEnabled and "Y · " or "P · ")
	button.Text=active and "STOP PETTING" or (time<pendingUntil and "..." or control.."PET COMPANION")
	help.Text=active and "Move to finish" or "A moment with your companion"
end)

-- Animator runs first; R6's nonreplicated Transform is posed locally on every client.
RunService.PreSimulation:Connect(function()
	local time=clock()
	for _,state in pairs(visuals) do
		if not state.pet.Parent or not state.root.Parent then continue end
		local age=time-state.startedAt
		local weight=math.clamp((age-.35)/.4,0,1)*math.clamp((state.untilTime-time)/.4,0,1)
		local phase=math.clamp((age-.75)/(Settings.Duration-1.15),0,1)*math.pi*6
		local center,size=state.pet:GetBoundingBox()
		local toOwner=state.root.Position-center.Position
		local forward=Vector3.new(toOwner.X,0,toOwner.Z)
		forward=forward.Magnitude>.01 and forward.Unit or -state.root.CFrame.LookVector
		local height=state.pet:GetAttribute("SpeciesId")=="LightBunny" and .22 or .5
		local point=center.Position+forward*(.38+math.sin(phase)*.15)+Vector3.new(0,height+.08+math.cos(phase)*.08,0)
		if state.ik then
			state.target.Position=state.root.CFrame:PointToObjectSpace(point)
			state.ik.Weight=weight
		else
			local joint=state.shoulder
			if not joint.Parent or not joint.Part0 or not joint.Part1 then continue end
			local jointWorld=joint.Part0.CFrame*joint.C0
			local direction=point-jointWorld.Position
			if direction.Magnitude<.01 then continue end
			local up=-direction.Unit
			local right=state.root.CFrame.RightVector
			right=right-up*right:Dot(up)
			if right.Magnitude<.01 then continue end
			right=right.Unit
			local rotation=CFrame.fromMatrix(Vector3.zero,right,up,right:Cross(up))
			local arm=CFrame.new(jointWorld.Position-rotation:VectorToWorldSpace(joint.C1.Position))*rotation
			local pose=jointWorld:ToObjectSpace(arm*joint.C1)
			joint.Transform=state.originalTransform:Lerp(pose,weight)
		end
	end
end)

RunService:BindToRenderStep("LobbyPettingCamera",Enum.RenderPriority.Camera.Value+2,function(dt)
	local state=visuals[player]
	if not state or not cameraState then return end
	if not localIdle() or GuiService.MenuIsOpen or clock()>=state.untilTime
		or workspace.CurrentCamera~=cameraState.camera or cameraState.camera.CameraType~=Enum.CameraType.Scriptable then
		cancelLocal();return
	end
	local root=state.root
	local frame=root.CFrame
	local focus=root.Position+frame.LookVector*.8+Vector3.new(0,.5,0)
	local desired=root.Position+frame.RightVector*5-frame.LookVector*6+Vector3.new(0,2.5,0)
	local rays=RaycastParams.new()
	local ignore={state.character,state.pet}
	for _,owner in ipairs(Players:GetPlayers()) do if owner.Character then table.insert(ignore,owner.Character) end end
	rays.FilterType,rays.FilterDescendantsInstances=Enum.RaycastFilterType.Exclude,ignore
	rays.RespectCanCollide=true
	local hit=workspace:Raycast(focus,desired-focus,rays)
	if hit then desired=hit.Position+hit.Normal*.3 end
	local target=CFrame.lookAt(desired,focus)
	cameraState.camera.CFrame=cameraState.camera.CFrame:Lerp(target,1-math.exp(-dt*10))
	cameraState.camera.Focus=CFrame.new(focus)
	for part in pairs(cameraState.modifiers) do if part.Parent then part.LocalTransparencyModifier=0 end end
end)

-- Aim assistance is visual only; every hit and cooldown is checked by the server.
local Players=game:GetService('Players')
local ReplicatedStorage=game:GetService('ReplicatedStorage')
local CollectionService=game:GetService('CollectionService')
local RunService=game:GetService('RunService')
local UserInputService=game:GetService('UserInputService')
local player=Players.LocalPlayer
local Settings=require(ReplicatedStorage:WaitForChild('Shared'):WaitForChild('GameConfig')).MagmaWolfAbility
local remotes=ReplicatedStorage:WaitForChild('GameRemotes')
local request=remotes:WaitForChild('MagmaWolfStrike')
local feedback=remotes:WaitForChild('MagmaWolfFeedback')
local gui=Instance.new('ScreenGui')
gui.Name='MagmaWolfAbilityHUD';gui.ResetOnSpawn=false;gui.DisplayOrder=6
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets;gui.Parent=player:WaitForChild('PlayerGui')
local card=Instance.new('Frame')
card.Name='WolfCommand';card.AnchorPoint=Vector2.new(1,.5);card.BackgroundTransparency=1
card.Visible=false;card.Parent=gui
local button=Instance.new('TextButton')
button.Name='EmberStrike';button.Size=UDim2.new(1,0,0,54);button.Position=UDim2.fromOffset(0,25)
button.BackgroundColor3=Color3.fromRGB(125,60,33);button.BackgroundTransparency=.15
button.TextColor3=Color3.fromRGB(255,233,199);button.Font=Enum.Font.GothamBold
button.TextSize=12;button.TextWrapped=true;button.Parent=card
local corner=Instance.new('UICorner');corner.CornerRadius=UDim.new(0,10);corner.Parent=button
local detail=Instance.new('TextLabel')
detail.Name='AimHelp';detail.Size=UDim2.new(1,16,0,27);detail.AnchorPoint=Vector2.new(1,0)
detail.Position=UDim2.new(1,0,0,82);detail.BackgroundTransparency=1
detail.TextColor3=Color3.fromRGB(255,222,179);detail.TextStrokeTransparency=.3
detail.TextStrokeColor3=Color3.fromRGB(22,20,18);detail.TextSize=10
detail.TextWrapped=true;detail.Font=Enum.Font.Gotham;detail.Parent=card
local preview=detail:Clone();preview.Name='StudioPreview';preview.Position=UDim2.new(1,0,0,0)
preview.Size=UDim2.new(1,0,0,22);preview.Text='STUDIO PREVIEW';preview.Parent=card
local marker=Instance.new('Highlight')
marker.Name='MagmaWolfTarget';marker.DepthMode=Enum.HighlightDepthMode.Occluded
marker.OutlineColor=Color3.fromRGB(255,169,71);marker.OutlineTransparency=.05
marker.FillColor=Color3.fromRGB(255,120,40);marker.FillTransparency=.9
marker.Enabled=false;marker.Parent=workspace
local selected,message,messageUntil,lastSent=nil,'',0,-math.huge
local function now() return workspace:GetServerTimeNow() end
local function validOwner()
	local character=player.Character
	local root=character and character:FindFirstChild('HumanoidRootPart')
	local human=character and character:FindFirstChildOfClass('Humanoid')
	return root and human and human.Health>0 and root or nil
end
local function chooseTarget(root)
	local camera=workspace.CurrentCamera
	if not camera then return nil end
	local ignored={}
	for _,other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(ignored,other.Character) end end
	local pets=workspace:FindFirstChild('PetCompanions')
	if pets then table.insert(ignored,pets) end
	local rays=RaycastParams.new();rays.FilterType=Enum.RaycastFilterType.Exclude;rays.IgnoreWater=true
	local best,bestScore=nil,math.huge
	local size=camera.ViewportSize
	for _,enemy in ipairs(CollectionService:GetTagged('PetStaggerable')) do
		if not enemy:IsA('Model') or not enemy:IsDescendantOf(workspace) then continue end
		if math.max(enemy:GetAttribute('PetStaggerImmuneUntil') or 0,enemy:GetAttribute('PetStrikeReservedUntil') or 0)>now() then continue end
		local human=enemy:FindFirstChildOfClass('Humanoid')
		if human and human.Health<=0 then continue end
		local point=enemy:GetBoundingBox().Position
		local delta=point-root.Position
		if delta.Magnitude>Settings.Range then continue end
		local flat=Vector3.new(delta.X,0,delta.Z)
		local forward=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
		if flat.Magnitude>3 and (forward.Magnitude<.01 or forward.Unit:Dot(flat.Unit)<Settings.AimDot) then continue end
		local screen,onScreen=camera:WorldToViewportPoint(point)
		if not onScreen then continue end
		local aim=Vector2.new((screen.X-size.X*.5)/math.max(size.X*.5,1),(screen.Y-size.Y*.5)/math.max(size.Y*.5,1)).Magnitude
		if aim>.68 then continue end
		rays.FilterDescendantsInstances=ignored
		-- Targets often have CanQuery off; ignore them explicitly and test scenery.
		local exclusions=table.clone(ignored);table.insert(exclusions,enemy);rays.FilterDescendantsInstances=exclusions
		local eye=root.Position+Vector3.new(0,1.5,0)
		if workspace:Raycast(eye,point-eye,rays) then continue end
		local score=aim+delta.Magnitude/Settings.Range*.22
		if score<bestScore then best,bestScore=enemy,score end
	end
	return best
end
local function cast()
	if not card.Visible or not player:GetAttribute('MagmaWolfUnlocked') or UserInputService:GetFocusedTextBox() then return end
	if now()<(player:GetAttribute('MagmaWolfReadyAt') or 0) or now()-lastSent<.25 then return end
	lastSent=now()
	request:FireServer(selected)
end
button.Activated:Connect(cast)
UserInputService.InputBegan:Connect(function(input,processed)
	if not processed and (input.KeyCode==Enum.KeyCode.Q or input.KeyCode==Enum.KeyCode.ButtonX) then cast() end
end)
feedback.OnClientEvent:Connect(function(value)
	if type(value)~='table' then return end
	message=tostring(value.message or '');messageUntil=now()+2.5
end)
local elapsed=0
RunService.RenderStepped:Connect(function(dt)
	elapsed+=dt;if elapsed<.1 then return end;elapsed=0
	local root=validOwner()
	card.Visible=Settings.Enabled and root~=nil and player:GetAttribute('MagmaWolfEquipped')==true
		and player:GetAttribute('MagmaWolfInMission')==true
	local camera=workspace.CurrentCamera
	local viewport=camera and camera.ViewportSize or Vector2.new(1280,720)
	local compact=UserInputService.TouchEnabled or viewport.X<900
	card.Size=UDim2.fromOffset(compact and 132 or 170,115)
	local rightInset=compact and 104 or 114
	local hud=player.PlayerGui:FindFirstChild('ForestFoundationHUD')
	local sprint=hud and hud:FindFirstChild('HoldSprint',true)
	if sprint and sprint.AbsolutePosition.X>0 then rightInset=math.max(rightInset,gui.AbsolutePosition.X+gui.AbsoluteSize.X-sprint.AbsolutePosition.X+12) end
	card.Position=UDim2.new(1,-rightInset,compact and .53 or .66,0)
	local unlocked=player:GetAttribute('MagmaWolfUnlocked')==true
	preview.Visible=player:GetAttribute('MagmaWolfStudioPreview')==true
	local remaining=math.max(0,(player:GetAttribute('MagmaWolfReadyAt') or 0)-now())
	selected=card.Visible and unlocked and remaining<=0 and chooseTarget(root) or nil
	marker.Adornee=selected;marker.Enabled=selected~=nil
	button.AutoButtonColor=unlocked and remaining<=0
	button.BackgroundColor3=selected and Color3.fromRGB(157,69,28) or Color3.fromRGB(65,58,54)
	local control=UserInputService.TouchEnabled and 'TAP TO COMMAND' or (UserInputService.GamepadEnabled and 'X TO COMMAND' or 'Q TO COMMAND')
	button.Text=not unlocked and 'EMBER STRIKE\nUNLOCK AT TIER 3'
		or (remaining>0 and ('EMBER STRIKE\n%.1fs'):format(remaining) or 'EMBER STRIKE\n'..control)
	detail.Text=now()<messageUntil and message or (not unlocked and 'Tier 3 • Magma Wolf'
		or (remaining>0 and 'Wolf recovering' or (selected and 'TARGET LOCKED' or 'Aim at a nearby creature')))
end)

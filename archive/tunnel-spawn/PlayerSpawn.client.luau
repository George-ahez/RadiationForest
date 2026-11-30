-- Release a server-held spawn only after this client has the destination floor.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local remote = game:GetService("ReplicatedStorage"):WaitForChild("GameRemotes"):WaitForChild("SafeSpawnReady")
local entry=require(game.ReplicatedStorage.Shared:WaitForChild("DepartureClient")).new(player,remote)
-- Manually swapping to the expedition rig can leave CameraSubject on the
-- destroyed lobby Humanoid. Bind the new character explicitly on every swap.
local function attachCamera(character, snap)
	if character ~= player.Character then return end
	local human = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	local camera = workspace.CurrentCamera
	if not human or not root or not camera then return end
	if player:GetAttribute("RescueState") or (player:GetAttribute("PettingUntil") or 0) > workspace:GetServerTimeNow() then return end
	if snap then camera.CameraType = Enum.CameraType.Custom end
	if camera.CameraType ~= Enum.CameraType.Custom then return end
	if camera.CameraSubject ~= human or snap then
		camera.CameraSubject = human
		local head = character:FindFirstChild("Head")
		local position = head and head.Position or root.Position+Vector3.new(0,1.5,0)
		camera.CFrame = CFrame.new(position)*camera.CFrame.Rotation
		camera.Focus = CFrame.new(position)
	end
end
local function onCameraCharacter(character)
	task.spawn(function()
		character:WaitForChild("Humanoid",10)
		character:WaitForChild("HumanoidRootPart",10)
		if character == player.Character then attachCamera(character,true) end
	end)
end
player.CharacterAdded:Connect(onCameraCharacter)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	if player.Character then attachCamera(player.Character,true) end
end)
if player.Character then onCameraCharacter(player.Character) end
remote.OnClientEvent:Connect(function(token,zone,position,supportId,info)
 entry:Prepare(token,zone,position,supportId,info)
end)

-- The owner must not see the inside of their own hood in first person.
local helmets = {}
local helmetAdded
local function bind(character)
	if helmetAdded then helmetAdded:Disconnect() end
	table.clear(helmets)
	local function track(part)
		if part:IsA("BasePart") and part:GetAttribute("HazmatHelmet") then table.insert(helmets,part) end
	end
	helmetAdded = character.DescendantAdded:Connect(track)
	for _,part in ipairs(character:GetDescendants()) do track(part) end
end
player.CharacterAdded:Connect(bind)
if player.Character then bind(player.Character) end
RunService:BindToRenderStep("LocalHazmatHelmetVisibility",Enum.RenderPriority.Camera.Value+12,function()
	local camera, character = workspace.CurrentCamera, player.Character
	if character then attachCamera(character,false) end
	local head = character and character:FindFirstChild("Head")
	local firstPerson = camera and camera.CameraType == Enum.CameraType.Custom
		and (player.CameraMode == Enum.CameraMode.LockFirstPerson
			or (camera.CFrame.Position-camera.Focus.Position).Magnitude < 1.65)
	-- The mining animation moves the head away from the camera for part of the swing.
	local hidden = firstPerson or (camera and head and (camera.CFrame.Position-head.Position).Magnitude < 1.5)
	for _, part in ipairs(helmets) do if part.Parent then part.LocalTransparencyModifier = hidden and 1 or 0 end end
end)

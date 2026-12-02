-- Shared fixed-size R15 expedition body; account avatars return in the lobby.
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local Avatar = {}
Avatar.__index = Avatar

-- Model factories can leave a stored character with attachments but no motors.
-- Pair the standard R15 attachments explicitly before assigning the character.
function Avatar.EnsureRig(model)
	local links = {
		{"Root", "HumanoidRootPart", "LowerTorso"},
		{"Waist", "LowerTorso", "UpperTorso"},
		{"Neck", "UpperTorso", "Head"},
	}
	for _, side in ipairs({"Left", "Right"}) do
		for _, item in ipairs({
			{"Shoulder", "UpperTorso", side .. "UpperArm"},
			{"Elbow", side .. "UpperArm", side .. "LowerArm"},
			{"Wrist", side .. "LowerArm", side .. "Hand"},
			{"Hip", "LowerTorso", side .. "UpperLeg"},
			{"Knee", side .. "UpperLeg", side .. "LowerLeg"},
			{"Ankle", side .. "LowerLeg", side .. "Foot"},
		}) do table.insert(links, {side .. item[1], item[2], item[3]}) end
	end
	for _, spec in ipairs(links) do
		local p0, p1 = assert(model:FindFirstChild(spec[2])), assert(model:FindFirstChild(spec[3]))
		local joint
		for _, v in ipairs(model:GetDescendants()) do
			if v:IsA("Motor6D") and v.Part0 == p0 and v.Part1 == p1 then joint = v; break end
		end
		if not joint then
			local a0 = assert(p0:FindFirstChild(spec[1] .. "RigAttachment"), spec[1] .. " attachment missing")
			local a1 = assert(p1:FindFirstChild(spec[1] .. "RigAttachment"), spec[1] .. " attachment missing")
			joint = Instance.new("Motor6D")
			joint.Name, joint.Part0, joint.Part1 = spec[1], p0, p1
			joint.C0, joint.C1, joint.Parent = a0.CFrame, a1.CFrame, p1
		end
	end
	return model
end

-- Rotate only the glove shells. Keep native wrists, grip attachments and tools intact.
local function gloveOffset(part)
 local limb=part:GetAttribute("RigPart")
 if limb~="LeftHand"and limb~="RightHand"then return part:GetAttribute("RigOffset")end
 local base=part:GetAttribute("GloveBaseRigOffset")or part:GetAttribute("RigOffset")
 part:SetAttribute("GloveBaseRigOffset",base)
 local yaw=limb=="LeftHand"and 90 or -90
 local offset=CFrame.new(base.Position)*CFrame.Angles(0,math.rad(yaw),0)*base.Rotation
 part:SetAttribute("RigOffset",offset);part:SetAttribute("GlovePalmYaw",yaw)
 return offset
end
function Avatar.AlignGloves(model, appearance)
 local suit=appearance or model:FindFirstChild("HazmatSuit");if not suit then return end
 for _,part in suit:GetDescendants()do if part:IsA("BasePart")then
  local name=part:GetAttribute("RigPart")
  if name=="LeftHand"or name=="RightHand"then
   local limb=model:FindFirstChild(name);local offset=gloveOffset(part)
   if limb and part:GetAttribute("GlovePoseVersion")~="PalmsIn_Oct30"then
    local weld=part:FindFirstChild("SuitAttachment");local enabled=weld and weld.Enabled
    if weld then weld.Enabled=false;weld.Part1=nil end
    part.CFrame=limb.CFrame*offset
    if weld then weld.Part1=part;weld.Enabled=enabled end
    part:SetAttribute("GlovePoseVersion","PalmsIn_Oct30")
   end
  end
 end end
 model:SetAttribute("GlovePoseVersion","PalmsIn_Oct30")
end

function Avatar.Dress(model)
	local visual = assert(ServerStorage:FindFirstChild("HazmatSuitTemplate"), "Blue HazmatSuitTemplate missing")
	local human = assert(model:FindFirstChildOfClass("Humanoid"))
	human.AutomaticScalingEnabled = false
	Avatar.EnsureRig(model)
	local old = model:FindFirstChild("HazmatSuit")
	if old then old:Destroy() end
	for _, part in ipairs(model:GetChildren()) do
		if part:IsA("BasePart") then
			part.Transparency = 1
			for _, child in ipairs(part:GetChildren()) do if child:IsA("Decal") then child.Transparency = 1 end end
		end
	end
	local suit = visual:Clone(); suit.Name = "HazmatSuit"
	for _, part in ipairs(suit:GetDescendants()) do
		if part:IsA("BasePart") then
			local limb = assert(model:FindFirstChild(part:GetAttribute("RigPart")), "Suit limb missing")
			part.CFrame = limb.CFrame * gloveOffset(part)
   if part:GetAttribute("GlovePalmYaw")then part:SetAttribute("GlovePoseVersion","PalmsIn_Oct30")end
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, false, true
			for _, child in ipairs(part:GetChildren()) do if child:IsA("JointInstance") or child:IsA("WeldConstraint") then child:Destroy() end end
			local weld = Instance.new("WeldConstraint"); weld.Name = "SuitAttachment"
			weld.Part0, weld.Part1, weld.Parent = limb, part, part
		end
	end
	suit.Parent = model
	model:SetAttribute("HazmatCharacter", true)
	model:SetAttribute("AvatarVersion", "BlueContainment_R15_Oct25")
	return model
end

function Avatar.new(context)
	return setmetatable({context = context, loading = {}}, Avatar)
end

function Avatar:NeedsChange(player)
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	return not human or human.Health <= 0
		or (character:GetAttribute("HazmatCharacter") == true) ~= self.context.IsMission(player)
end

function Avatar:Load(player)
	while self.loading[player] and player.Parent == Players do task.wait(.05) end
	if player.Parent ~= Players then return end
	self.loading[player] = true
	local ok, result = xpcall(function()
		if not self.context.IsMission(player) then
			player:LoadCharacterAsync()
			return player.Character
		end
		local template = assert(ServerStorage:FindFirstChild("HazmatCharacterTemplate"), "HazmatCharacterTemplate missing")
		local previous = player.Character
		local character = template:Clone(); character.Name = player.Name
		Avatar.EnsureRig(character)
  Avatar.AlignGloves(character)
		local human = character:FindFirstChildOfClass("Humanoid")
		local root = assert(character:FindFirstChild("HumanoidRootPart"))
		human.DisplayName = player.DisplayName
		if not human:FindFirstChildOfClass("Animator") then Instance.new("Animator", human) end
		for _, part in ipairs(character:GetDescendants()) do if part:IsA("BasePart") then part.Anchored = false end end
		for _, source in ipairs(StarterPlayer.StarterCharacterScripts:GetChildren()) do
			if not character:FindFirstChild(source.Name) then source:Clone().Parent = character end
		end
		local health = previous and previous:FindFirstChild("Health")
		if health and health:IsA("Script") and not character:FindFirstChild("Health") then health:Clone().Parent = character end
		local initial = self.context.EntryFrame and self.context.EntryFrame(player)
			or CFrame.new(self.context.LobbyPosition())
		character:PivotTo(initial * root.CFrame:ToObjectSpace(character:GetPivot()))
		-- Hold the prepared rig at the truck until safe-spawn completes its handshake.
		root.Anchored = true
		character.Parent = workspace
		player.Character = character
		if previous and previous ~= character then previous:Destroy() end
		return character
	end, debug.traceback)
	self.loading[player] = nil
	if not ok then error(result) end
	return result
end

return Avatar

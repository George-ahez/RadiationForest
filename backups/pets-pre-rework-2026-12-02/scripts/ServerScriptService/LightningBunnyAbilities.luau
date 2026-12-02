-- Mobility buffs are computed by the server's existing movement/stamina loop.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Inventory = require(script.Parent:WaitForChild("OverallInventory"))
local Follower = require(script.Parent:WaitForChild("PetFollower"))
local Settings = require(ReplicatedStorage.Shared:WaitForChild("GameConfig")).LightningBunnyAbility
local Progression = require(ReplicatedStorage.Shared:WaitForChild("PetProgression"))
local Bunny = {}

function Bunny.new(context)
	local service = {}
	local nextReady, lastRequest, active = {}, {}, {}
	local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
	local function remote(name)
		local event = remotes:FindFirstChild(name) or Instance.new("RemoteEvent")
		event.Name, event.Parent = name, remotes
		return event
	end
	local request = remote("LightningBunnyRush")
	local feedback = remote("LightningBunnyFeedback")
	local function now() return workspace:GetServerTimeNow() end
	local function attribute(player, key, value)
		if player:GetAttribute(key) ~= value then player:SetAttribute(key, value) end
	end
	local function petState(player)
		local pet = Inventory.EquippedPet(player)
		local equipped = pet ~= nil and pet.speciesId == "LightBunny"
		local preview = RunService:IsStudio() and Settings.StudioTierBypass == true
			and player.UserId == Settings.StudioTierBypassUserId
		return pet, equipped, equipped and (preview or pet.evolutionTier >= Settings.PassiveUnlockTier),
			equipped and (preview or pet.evolutionTier >= Settings.UnlockTier), preview
	end
	local function livingRoot(player)
		local character = player.Character
		local human = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		return human and human.Health > 0 and root or nil
	end
	local function stop(player)
		local state = active[player]
		if state then
			for _, object in ipairs(state.effects) do object:Destroy() end
			active[player] = nil
		end
		if player.Parent == Players then attribute(player, "BunnyRushActiveUntil", 0) end
	end
	local function validBurst(player, pet, root, crouching)
		local state = active[player]
		if not state then return false end
		if not Settings.Enabled or now() >= state.endsAt or not root or not pet
			or pet.id ~= state.petId or pet.speciesId ~= "LightBunny"
			or player.Character ~= state.character or context.RunId() ~= state.runId
			or not context.IsActive(player) or context.IsSafe(root.Position)
			or crouching or player:GetAttribute("IsCrouching") == true or player:GetAttribute("GrasslurkerAttached") == true
			or not Follower.GetVisual(player) then
			stop(player)
			return false
		end
		return true
	end
	local function sync(player)
		local pet, equipped, passive, unlocked, preview = petState(player)
		validBurst(player, pet, livingRoot(player), false)
		attribute(player, "LightningBunnyEquipped", equipped)
		attribute(player, "BunnyPassiveUnlocked", passive)
		attribute(player, "BunnyRushUnlocked", unlocked)
		attribute(player, "BunnyRushStudioPreview", preview)
		attribute(player, "LightningBunnyInMission", Settings.Enabled and context.IsActive(player) == true)
		attribute(player, "BunnyRushReadyAt", nextReady[player] or 0)
		attribute(player, "BunnyRushActiveUntil", active[player] and active[player].endsAt or 0)
	end
	local function reply(player, message)
		if player.Parent == Players then feedback:FireClient(player, {message=message}) end
	end
	local function effects(player, root)
		local made = {}
		for _, side in ipairs({-1, 1}) do
			local attachment = Instance.new("Attachment")
			attachment.Name = side < 0 and "BunnyRushLeft" or "BunnyRushRight"
			attachment.Position = Vector3.new(side * 0.55, -0.5, 0.4)
			attachment.Parent = root
			table.insert(made, attachment)
		end
		local trail = Instance.new("Trail")
		trail.Name, trail.Attachment0, trail.Attachment1 = "LightningRushTrail", made[1], made[2]
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 225, 102), Color3.fromRGB(255, 250, 215))
		trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, .3), NumberSequenceKeypoint.new(1, 1)})
		trail.Lifetime, trail.MinLength, trail.LightEmission = .18, .15, .7
		trail.FaceCamera = true
		trail.Parent = root
		table.insert(made, trail)
		local pet = Follower.GetVisual(player)
		if pet then
			local glow = Instance.new("Highlight")
			glow.Name, glow.Adornee = "LightningRushPetGlow", pet
			glow.DepthMode = Enum.HighlightDepthMode.Occluded
			glow.FillColor, glow.FillTransparency = Color3.fromRGB(255, 224, 95), .86
			glow.OutlineColor, glow.OutlineTransparency = Color3.fromRGB(255, 239, 160), .4
			glow.Parent = pet
			table.insert(made, glow)
		end
		return made
	end
	request.OnServerEvent:Connect(function(player)
		local time = now()
		if time - (lastRequest[player] or -math.huge) < .25 then return end
		lastRequest[player] = time
		sync(player)
		if not Settings.Enabled or not context.IsActive(player) then reply(player, "Use Lightning Rush during an expedition."); return end
		local pet, equipped, _, unlocked = petState(player)
		if not equipped then reply(player, "Equip your Light Bunny at Pet Management."); return end
		if not unlocked then reply(player, ("Lightning Rush unlocks at Tier %d / Level %d."):format(Settings.UnlockTier, Progression.Tiers[Settings.UnlockTier].Level)); return end
		if player:GetAttribute("GrasslurkerAttached") then reply(player, "Remove the grasslurker before using bunny mobility."); return end
		local root = livingRoot(player)
		if not root or context.IsSafe(root.Position) then reply(player, "Step outside the truck to use Lightning Rush."); return end
		if player:GetAttribute("IsCrouching") == true then reply(player, "Stand up before using Lightning Rush."); return end
		if not Follower.GetVisual(player) then reply(player, "Your bunny is still catching up."); return end
		if (nextReady[player] or 0) > time then return end
		stop(player)
		active[player] = {petId=pet.id, character=player.Character, runId=context.RunId(),
			endsAt=time + Settings.Duration, effects=effects(player, root)}
		nextReady[player] = time + Settings.Cooldown
		sync(player)
		reply(player, "Lightning Rush! Move to use your speed burst.")
	end)
	function service:MovementModifiers(player, crouching)
		if player:GetAttribute("GrasslurkerAttached") then stop(player); return 1, 1 end
		local pet, equipped, passive = petState(player)
		local root = livingRoot(player)
		local bursting = validBurst(player, pet, root, crouching)
		if not Settings.Enabled or not equipped or not root or not context.IsActive(player)
			or context.IsSafe(root.Position) or crouching then return 1, 1 end
		return bursting and Settings.SpeedMultiplier or 1,
			passive and Settings.SprintDrainMultiplier or 1
	end
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < .25 then return end
		elapsed = 0
		for _, player in ipairs(Players:GetPlayers()) do sync(player) end
	end)
	Players.PlayerRemoving:Connect(function(player)
		stop(player); nextReady[player], lastRequest[player] = nil, nil
	end)
	return service
end

return Bunny

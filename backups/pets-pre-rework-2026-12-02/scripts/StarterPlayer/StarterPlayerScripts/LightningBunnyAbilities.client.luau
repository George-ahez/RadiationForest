-- The client requests a command; the server owns tier, movement and cooldown.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local Settings = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig")).LightningBunnyAbility
local Progression = require(ReplicatedStorage.Shared:WaitForChild("PetProgression"))
local rushLevel = Progression.Tiers[Settings.UnlockTier].Level
local passiveLevel = Progression.Tiers[Settings.PassiveUnlockTier].Level
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local request = remotes:WaitForChild("LightningBunnyRush")
local feedback = remotes:WaitForChild("LightningBunnyFeedback")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "LightningBunnyAbilityHUD", false, 6
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")
local card = Instance.new("Frame")
card.Name, card.AnchorPoint, card.BackgroundTransparency = "BunnyCommand", Vector2.new(1, .5), 1
card.Visible, card.Parent = false, gui
local button = Instance.new("TextButton")
button.Name, button.Size, button.Position = "LightningRush", UDim2.new(1, 0, 0, 54), UDim2.fromOffset(0, 25)
button.BackgroundTransparency = .15
button.TextColor3, button.Font, button.TextSize = Color3.fromRGB(255, 246, 204), Enum.Font.GothamBold, 12
button.TextWrapped, button.Parent = true, card
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = button
local detail = Instance.new("TextLabel")
detail.Name, detail.Size, detail.Position = "BunnyHelp", UDim2.new(1, 12, 0, 47), UDim2.new(1, 0, 0, 82)
detail.AnchorPoint, detail.BackgroundTransparency = Vector2.new(1, 0), 1
detail.TextColor3, detail.TextSize, detail.Font = Color3.fromRGB(255, 236, 161), 10, Enum.Font.Gotham
detail.TextStrokeTransparency, detail.TextWrapped, detail.Parent = .3, true, card
local preview = detail:Clone()
preview.Name, preview.Position, preview.Size = "StudioPreview", UDim2.new(1, 0, 0, 0), UDim2.new(1, 0, 0, 22)
preview.Text, preview.Parent = "STUDIO PREVIEW", card
local message, messageUntil, lastSent = "", 0, -math.huge
local function now() return workspace:GetServerTimeNow() end
local function cast()
	if not card.Visible or not player:GetAttribute("BunnyRushUnlocked") or player:GetAttribute("GrasslurkerAttached") or UserInputService:GetFocusedTextBox() then return end
	if now() < (player:GetAttribute("BunnyRushReadyAt") or 0) or now() - lastSent < .25 then return end
	lastSent = now(); request:FireServer()
end
button.Activated:Connect(cast)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and (input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonX) then cast() end
end)
feedback.OnClientEvent:Connect(function(value)
	if type(value) ~= "table" then return end
	message, messageUntil = tostring(value.message or ""), now() + 2.5
end)
local elapsed = 0
RunService.RenderStepped:Connect(function(dt)
	elapsed += dt; if elapsed < .1 then return end; elapsed = 0
	local character = player.Character
	local human = character and character:FindFirstChildOfClass("Humanoid")
	card.Visible = Settings.Enabled and human ~= nil and human.Health > 0
		and player:GetAttribute("LightningBunnyEquipped") == true and player:GetAttribute("LightningBunnyInMission") == true
	local camera = workspace.CurrentCamera
	local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local compact = UserInputService.TouchEnabled or viewport.X < 900
	card.Size = UDim2.fromOffset(compact and 132 or 170, 135)
	local rightInset=compact and 104 or 114
	local hud=player.PlayerGui:FindFirstChild("ForestFoundationHUD")
	local sprint=hud and hud:FindFirstChild("HoldSprint",true)
	if sprint and sprint.AbsolutePosition.X>0 then rightInset=math.max(rightInset,gui.AbsolutePosition.X+gui.AbsoluteSize.X-sprint.AbsolutePosition.X+12) end
	card.Position = UDim2.new(1, -rightInset, compact and .53 or .66, 0)
	local unlocked = player:GetAttribute("BunnyRushUnlocked") == true
	preview.Visible = player:GetAttribute("BunnyRushStudioPreview") == true
	local time = now()
	local active = math.max(0, (player:GetAttribute("BunnyRushActiveUntil") or 0) - time)
	local remaining = math.max(0, (player:GetAttribute("BunnyRushReadyAt") or 0) - time)
	local blocked = player:GetAttribute("GrasslurkerAttached") == true
	local ready = unlocked and remaining <= 0 and not blocked
	button.Active = ready
	button.AutoButtonColor = ready
	button.BackgroundColor3 = active > 0 and Color3.fromRGB(152, 116, 28)
		or (ready and Color3.fromRGB(107, 87, 38) or Color3.fromRGB(65, 62, 54))
	local control = UserInputService.TouchEnabled and "TAP TO RUSH"
		or (UserInputService.GamepadEnabled and "X TO RUSH" or "Q TO RUSH")
	button.Text = blocked and "LIGHTNING RUSH\nREMOVE GRASSLURKER" or not unlocked and ("LIGHTNING RUSH\nUNLOCK AT LEVEL %d"):format(rushLevel)
		or (active > 0 and ("LIGHTNING RUSH\nACTIVE %.1fs"):format(active)
		or (remaining > 0 and ("LIGHTNING RUSH\n%.1fs"):format(remaining) or "LIGHTNING RUSH\n" .. control))
	local passive = player:GetAttribute("BunnyPassiveUnlocked") == true
	local passiveText = passive and ("LIGHT STEP: %d%% LESS SPRINT DRAIN"):format(math.floor((1-Settings.SprintDrainMultiplier)*100+.5))
		or ("LIGHT STEP UNLOCKS AT LEVEL %d"):format(passiveLevel)
	detail.Text = blocked and "MOBILITY BLOCKED\nPet Repel or return to the truck" or (time < messageUntil and message or (active > 0 and "Speed burst active"
		or (not unlocked and ("Level %d mobility ability"):format(rushLevel) or ("Speed burst • %g seconds"):format(Settings.Duration)))) .. "\n" .. passiveText
end)

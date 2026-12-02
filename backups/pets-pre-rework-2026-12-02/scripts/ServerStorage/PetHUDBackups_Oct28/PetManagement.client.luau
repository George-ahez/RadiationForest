-- Owned pet inspection and one saved floating companion at the Pet Management tent.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local shared = ReplicatedStorage:WaitForChild("Shared")
local UI = require(shared:WaitForChild("CollectionStationUI"))
local catalog = require(shared:WaitForChild("PetCatalog"))
local Progression = require(shared:WaitForChild("PetProgression"))
local window = UI.Create("PetManagementHUD", "YOUR PETS")
local detail = UI.Section(window.Body, "SelectedPet", 504, 1)
local name = UI.Text(detail, "PetName", "CHOOSE YOUR PET", UDim2.fromOffset(14, 12), UDim2.new(1, -28, 0, 28), 21)
local ownership = UI.Text(detail, "Ownership", "Only you can see this collection.", UDim2.fromOffset(14, 44), UDim2.new(1, -28, 0, 24), 12, UI.Muted)
local preview = UI.Preview(detail, nil, UDim2.fromOffset(12, 76), UDim2.new(1, -24, 0, 162))
local left = UI.Button(detail, "TurnLeft", "↶", UDim2.fromOffset(12, 245), UDim2.new(0.25, -10, 0, 42))
local reset = UI.Button(detail, "ResetView", "RESET VIEW", UDim2.new(0.25, 4, 0, 245), UDim2.new(0.5, -8, 0, 42))
local right = UI.Button(detail, "TurnRight", "↷", UDim2.new(0.75, 4, 0, 245), UDim2.new(0.25, -16, 0, 42))
left.Activated:Connect(function() preview:Rotate(-math.rad(30)) end)
right.Activated:Connect(function() preview:Rotate(math.rad(30)) end)
reset.Activated:Connect(function() preview:Reset() end)
local stats = UI.Text(detail, "PetStats", "", UDim2.fromOffset(14, 294), UDim2.new(1, -28, 0, 40), 13)
local follow = UI.Button(detail, "FollowPet", "EQUIP / FOLLOW ME", UDim2.fromOffset(12, 404), UDim2.new(1, -24, 0, 42), Color3.fromRGB(47, 112, 99))
local lookAtOwner = UI.Button(detail, "LookAtOwner", "LOOK AT OWNER: OFF", UDim2.fromOffset(12, 452), UDim2.new(1, -24, 0, 42), Color3.fromRGB(67, 73, 76))
local xpTrack=Instance.new("Frame")
xpTrack.Name,xpTrack.Position,xpTrack.Size="XPTrack",UDim2.fromOffset(14,338),UDim2.new(1,-28,0,10)
xpTrack.BackgroundColor3,xpTrack.BorderSizePixel,xpTrack.Parent=Color3.fromRGB(21,29,33),0,detail
UI.Corner(xpTrack,5)
local xpFill=Instance.new("Frame")
xpFill.Name,xpFill.Size,xpFill.BackgroundColor3="XPFill",UDim2.fromScale(0,1),Color3.fromRGB(101,207,170)
xpFill.BorderSizePixel,xpFill.Parent=0,xpTrack;UI.Corner(xpFill,5)
local xpText=UI.Text(detail,"XPProgress","",UDim2.fromOffset(14,356),UDim2.new(1,-28,0,20),12)
local nextTier=UI.Text(detail,"NextTier","",UDim2.fromOffset(14,375),UDim2.new(1,-28,0,22),12,UI.Muted)
local roadmap=UI.Section(window.Body,"TierRoadmap",114,5)
UI.Text(roadmap,"Heading","PET DEVELOPMENT",UDim2.fromOffset(14,10),UDim2.new(1,-28,0,22),14)
UI.Text(roadmap,"Milestones","Tier 1 · Lv 1   →   Tier 2 · Lv 10   →   Tier 3 · Lv 25\nTier 4 · Lv 45   →   Tier 5 · Lv 70   →   SCP MUTATION · Lv 100",
	UDim2.fromOffset(14,37),UDim2.new(1,-28,0,61),12,UI.Muted)
local about = UI.Section(window.Body, "AboutPet", 118, 3)
UI.Text(about, "AboutTitle", "ABOUT THIS PET", UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 22), 14)
local description = UI.Text(about, "Summary", "", UDim2.fromOffset(14, 40), UDim2.new(1, -28, 0, 68), 13, UI.Muted)
local list = UI.Section(window.Body, "OwnedPets", 112, 0)
local count = UI.Text(list, "OwnedCount", "YOUR PETS", UDim2.fromOffset(14, 10), UDim2.new(1, -28, 0, 25), 16)
local rows = Instance.new("ScrollingFrame")
rows.Name, rows.Position, rows.Size = "PetList", UDim2.fromOffset(12, 46), UDim2.new(1, -24, 0, 100)
rows.BackgroundTransparency, rows.BorderSizePixel, rows.Parent = 1, 0, list
rows.CanvasSize, rows.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.X
rows.ScrollingDirection, rows.ScrollBarThickness = Enum.ScrollingDirection.X, 4
rows.Size = UDim2.new(1,-24,0,58)
local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 8); layout.FillDirection = Enum.FillDirection.Horizontal; layout.Parent = rows
local selectedId, selectedSpecies, petButtons = nil, nil, {}
local lastSnapshot, pending = {}, false
local Config = require(shared:WaitForChild("GameConfig"))
local abilitySection = UI.Section(window.Body, "Abilities", 56, 2)
local abilityToggle = UI.Button(abilitySection, "ExpandAbilities", "+ ABILITIES & UNLOCKS",
	UDim2.fromOffset(10, 6), UDim2.new(1, -20, 0, 44))
local abilityBody = Instance.new("Frame")
abilityBody.Name, abilityBody.Position, abilityBody.Size = "AbilityDetails", UDim2.fromOffset(14, 60), UDim2.new(1, -28, 0, 0)
abilityBody.BackgroundTransparency, abilityBody.Visible, abilityBody.Parent = 1, false, abilitySection
local expanded = false
local currentPet
local function drawAbilities()
	for _, child in ipairs(abilityBody:GetChildren()) do child:Destroy() end
	local entries = {}
	local level = currentPet and Progression.Info(currentPet.totalXP or Progression.TotalForLevel(currentPet.level or 1)).level or 0
	local function add(title, tier, text)
		local milestone = Progression.Tiers[tier]
		local unlocked = level >= milestone.Level
		table.insert(entries, {title=title, text=(unlocked and "UNLOCKED" or "LOCKED") .. " · " .. milestone.Name .. " / Level " .. milestone.Level .. "\n" .. text})
	end
	if currentPet then
		add("Floating companion", 1, "Equip this pet to follow you and earn expedition XP.")
		add("Pet Repel", Config.Grasslurkers.RepelUnlockTier, ("Remove an attached grasslurker. V on PC / tap Repel on mobile; %s-second cooldown."):format(Config.Grasslurkers.RepelCooldown))
		if currentPet.speciesId == "MagmaWolf" then
			local settings = Config.MagmaWolfAbility
			add("Ember Strike", settings.UnlockTier,
				("Aim at a visible creature within %d studs. Staggers for %s seconds; %s-second cooldown. Some bosses resist stagger."):format(settings.Range, settings.StaggerSeconds, settings.Cooldown))
		elseif currentPet.speciesId == "Toasty" then
			local settings=Config.ToastyPunchAbility
			add("Toasty Punch",settings.UnlockTier,
				("Punch impact on a visible creature within %d studs. Staggers for %s second; %s-second cooldown. Some bosses resist stagger."):format(settings.Range,settings.StaggerSeconds,settings.Cooldown))
		elseif currentPet.speciesId == "LightBunny" then
			local settings = Config.LightningBunnyAbility
			add("Efficient sprint", settings.PassiveUnlockTier,
				("Passive: use %d%% less stamina while sprinting with this pet equipped."):format(math.floor((1-settings.SprintDrainMultiplier)*100+0.5)))
			add("Lightning Rush", settings.UnlockTier,
				("Run %d%% faster for %s seconds; %s-second cooldown."):format(math.floor((settings.SpeedMultiplier-1)*100+0.5), settings.Duration, settings.Cooldown))
		elseif currentPet.speciesId == "VoidBear" then
			table.insert(entries, {title="Carrier rescue · planned", text="Rescue carrying is not available yet. Its unlock level has not been set."})
		end
	else
		table.insert(entries, {title="Your next companion", text="Hatch an egg, then select your pet here to see its abilities."})
	end
	for index, entry in ipairs(entries) do
		UI.Text(abilityBody, "Ability"..index, entry.title, UDim2.fromOffset(0, (index-1)*112), UDim2.new(1,0,0,22), 15)
		UI.Text(abilityBody, "Description"..index, entry.text, UDim2.fromOffset(0,(index-1)*112+27), UDim2.new(1,0,0,78), 12, UI.Muted)
	end
	abilityBody.Size = UDim2.new(1,-28,0,#entries*112)
	abilityBody.Visible = expanded
	abilitySection.Size = UDim2.new(1,-8,0,expanded and 68+#entries*112 or 56)
	abilityToggle.Text = expanded and "− HIDE ABILITIES & UNLOCKS" or "+ ABILITIES & UNLOCKS"
end
abilityToggle.Activated:Connect(function() expanded = not expanded; drawAbilities() end)
local function selectedLookAtOwner()
	for _, pet in ipairs(lastSnapshot.pets or {}) do
		if pet.id == selectedId then return pet.lookAtOwner == true end
	end
	return false
end
local function updateFollowButton()
	local ready = selectedId ~= nil and lastSnapshot.hasProfile == true and lastSnapshot.status ~= "saving" and not pending
	follow.Active, follow.AutoButtonColor = ready, ready
	follow.BackgroundColor3 = ready and Color3.fromRGB(47, 112, 99) or Color3.fromRGB(67, 73, 76)
	follow.Text = pending and "SAVING SELECTION..." or (not selectedId and "HATCH AN EGG TO EQUIP"
		or (lastSnapshot.status == "saving" and "SAVING COLLECTION..."
		or (lastSnapshot.equippedPetId == selectedId and "UNEQUIP / STOP FOLLOWING" or "EQUIP / FOLLOW ME")))
	local canTurn = ready and lastSnapshot.equippedPetId == selectedId
	lookAtOwner.Active, lookAtOwner.AutoButtonColor = canTurn, canTurn
	lookAtOwner.BackgroundColor3 = canTurn and selectedLookAtOwner() and Color3.fromRGB(47, 112, 99) or Color3.fromRGB(67, 73, 76)
	lookAtOwner.Text = pending and "SAVING..." or (lastSnapshot.status == "saving" and "SAVING COLLECTION..."
		or (not selectedId and "HATCH A PET TO CHANGE FACING"
		or (lastSnapshot.equippedPetId ~= selectedId and "EQUIP THIS PET TO CHANGE FACING"
		or (selectedLookAtOwner() and "LOOK AT OWNER: ON" or "LOOK AT OWNER: OFF"))))
end

local function showPet(pet)
	currentPet = pet
	local info = catalog[pet.speciesId]
	name.Text = string.upper(pet.displayName or (info and info.Name) or pet.speciesId)
	ownership.Text = pet.id and (pet.id == lastSnapshot.equippedPetId and "EQUIPPED • FLOATING COMPANION" or "OWNED PET • STORED IN YOUR COLLECTION") or "SPECIES PREVIEW • HATCH AN EGG TO COLLECT"
	local progress=Progression.Info(pet.totalXP or Progression.TotalForLevel(pet.level or 1)+(pet.xp or 0))
	stats.Text=("%s • Level %d • %s\nSkin rarity: %s"):format(progress.evolution,progress.level,
		pet.class or (info and info.Class) or "Unknown",pet.rarity or "Epic")
	xpFill.Size=UDim2.fromScale(progress.xpRequired>0 and progress.xp/progress.xpRequired or 1,1)
	xpText.Text=progress.level>=Progression.MaxLevel and "MAX LEVEL • SCP MUTATION"
		or ("%d / %d XP to Level %d"):format(progress.xp,progress.xpRequired,progress.level+1)
	if (lastSnapshot.pendingXP or 0)>0 then xpText.Text..=" • save pending" end
	nextTier.Text=progress.nextTier and ("Next: %s at Level %d"):format(progress.nextTier.Name,progress.nextTier.Level)
		or "Final development tier reached."
	description.Text = pet.description or (info and info.Summary) or "A pet collected during your forest adventures."
	if selectedSpecies ~= pet.speciesId then
		preview:SetKind(info and info.PreviewKind); selectedSpecies = pet.speciesId
	end
	selectedId = pet.id
	drawAbilities()
	updateFollowButton()
	for id, b in pairs(petButtons) do
		b.BackgroundColor3 = id == selectedId and Color3.fromRGB(47, 112, 99) or Color3.fromRGB(67, 73, 76)
	end
end
local function emptyCollection()
	currentPet, selectedId, selectedSpecies = nil, nil, nil
	preview:SetKind(nil)
	name.Text, ownership.Text = "YOUR COLLECTION STARTS HERE", "Your collection and this preview are private."
	stats.Text, xpText.Text, nextTier.Text = "", "", ""
	xpFill.Size = UDim2.fromScale(0,1)
	description.Text = "Hatch a saved egg at the Egg Management tent. Your new companion will appear here."
	drawAbilities()
	updateFollowButton()
end
local function render(value)
	if type(value) ~= "table" then return end
	lastSnapshot = value
	window.Status.Text = UI.LoadStatus(value, "Private collection · Select a pet below. Only equipped followers are visible to others.")
	count.Text = "YOUR PETS • " .. tostring(value.petCount or 0)
	for _, b in pairs(petButtons) do b:Destroy() end; petButtons = {}
	local pets, chosen, equipped = value.pets or {}, nil, nil
	for index, pet in ipairs(pets) do
		local entry = pet
		local b = UI.Button(rows, "OwnedPet" .. index, ("%s • Level %d • %s"):format(pet.displayName or pet.speciesId,
			pet.level or 1, (pet.class or "Attack") .. (pet.id == value.equippedPetId and " • FOLLOWING" or "")), UDim2.new(), UDim2.fromOffset(190, 48))
		b.LayoutOrder = index; petButtons[pet.id] = b
		b.Activated:Connect(function() showPet(entry) end)
		if pet.id == selectedId then chosen = pet end
		if pet.id == value.equippedPetId then equipped = pet end
	end
	local oldEmpty = rows:FindFirstChild("NoPets"); if oldEmpty then oldEmpty:Destroy() end
	if #pets == 0 then
		UI.Text(rows, "NoPets", "No pets collected yet. Hatch a saved egg at the Egg Management tent.", UDim2.new(), UDim2.fromOffset(270, 48), 13, UI.Muted)
	end
	rows.Size = UDim2.new(1, -24, 0, 58)
	list.Size = UDim2.new(1, -8, 0, 112)
	if chosen or equipped or pets[1] then showPet(chosen or equipped or pets[1]) else emptyCollection() end
end
local setFollowing = remotes:WaitForChild("SetFollowingPet")
local setLookAtOwner = remotes:WaitForChild("SetPetLookAtOwner")
follow.Activated:Connect(function()
	if pending or not selectedId or not lastSnapshot.hasProfile or lastSnapshot.status == "saving" then return end
	local requestedId = lastSnapshot.equippedPetId == selectedId and "" or selectedId
	pending = true; updateFollowButton()
	local ok, result = pcall(function() return setFollowing:InvokeServer(requestedId) end)
	pending = false
	if ok and type(result) == "table" then
		if result.snapshot then render(result.snapshot) end
		window.Status.Text = result.message or "Pet selection updated."
	else
		window.Status.Text = "Could not change your following pet. Please try again."
	end
	updateFollowButton()
end)
lookAtOwner.Activated:Connect(function()
	if pending or not selectedId or not lastSnapshot.hasProfile or lastSnapshot.status == "saving"
		or lastSnapshot.equippedPetId ~= selectedId then return end
	local requestedId, enabled = selectedId, not selectedLookAtOwner()
	pending = true; updateFollowButton()
	local ok, result = pcall(function() return setLookAtOwner:InvokeServer(requestedId, enabled) end)
	pending = false
	if ok and type(result) == "table" then
		if result.snapshot then render(result.snapshot) end
		window.Status.Text = result.message or "Pet facing updated."
	else
		window.Status.Text = "Could not change your pet's facing. Please try again."
	end
	updateFollowButton()
end)
remotes:WaitForChild("PetInventoryUpdate").OnClientEvent:Connect(render)
remotes:WaitForChild("OpenPetManagement").OnClientEvent:Connect(function(value)
	window.Panel.Visible = true; window.Body.CanvasPosition = Vector2.zero; render(value)
end)
remotes:WaitForChild("OpenEggManagement").OnClientEvent:Connect(function() window.Panel.Visible = false end)
emptyCollection()
UI.BindStation(window, "PetManagementTent", "PetCollectionTerminal")

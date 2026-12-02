-- Expedition camp blockout. All scenery is anchored primitive geometry.
-- Build is also usable in Edit mode to keep the layout visible while authoring.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local CollectionDisplay = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CollectionDisplay"))
local PetCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("PetCatalog"))
local Lobby = {}

function Lobby.Build(hub, config, options)
	options = options or {}
	local offset = options.Offset or Vector3.new(0, 0, 1000)
	local colors = {
		ground = Color3.fromRGB(74, 94, 64), path = Color3.fromRGB(129, 116, 88),
		wood = Color3.fromRGB(99, 75, 52), trim = Color3.fromRGB(55, 61, 58),
		canvas = Color3.fromRGB(104, 115, 73), teal = Color3.fromRGB(67, 124, 115),
		purple = Color3.fromRGB(122, 102, 148), cream = Color3.fromRGB(247, 235, 201),
		truck = Color3.fromRGB(101, 115, 99), steel = Color3.fromRGB(65, 76, 72),
		cyan = Color3.fromRGB(77, 198, 222), amber = Color3.fromRGB(255, 204, 123),
	}
	-- Capture authored tent transforms before rebuilding their interactive contents.
	-- Use Floor as the stable anchor: model pivots change when displays are added.
	local layoutVersion = "SocialExpeditionCamp_v2"
	local preserveAuthoredTents = hub:GetAttribute("LayoutVersion") == layoutVersion
	local authoredTents = {}
	for _, name in ipairs({"StoreTent", "PetManagementTent", "EggManagementTent"}) do
		local tent = hub:FindFirstChild(name)
		local floor = tent and tent:FindFirstChild("Floor")
		if preserveAuthoredTents and floor and floor:IsA("BasePart") then
			authoredTents[name] = floor.CFrame
		end
	end
	hub:ClearAllChildren()
	hub:SetAttribute("LayoutVersion", layoutVersion)
	local made = 0
	local function block(parent, name, size, position, color, material, rotation)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = CFrame.new(position + offset) * (rotation or CFrame.identity)
		p.Anchored = true
		p.CanTouch = false
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = parent
		made += 1
		return p
	end
	local function model(name)
		local m = Instance.new("Model")
		m.Name = name
		return m
	end
	local function label(p, text, face, color)
		local surface = Instance.new("SurfaceGui")
		surface.Name = "StationLabel"
		surface.Face = face or Enum.NormalId.Back -- +Z faces the camp entrance.
		surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		surface.PixelsPerStud = 30
		surface.LightInfluence = 0
		surface.AlwaysOnTop = false
		surface.MaxDistance = 180
		surface.Parent = p
		local textLabel = Instance.new("TextLabel")
		textLabel.Size = UDim2.fromScale(0.94, 0.86)
		textLabel.Position = UDim2.fromScale(0.03, 0.07)
		textLabel.BackgroundTransparency = 1
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextScaled = true
		textLabel.TextWrapped = true
		textLabel.TextColor3 = color or colors.cream
		textLabel.Text = text
		textLabel.Parent = surface
	end
	local function sign(parent, name, text, size, position, color)
		local p = block(parent, name, size, position, color or colors.trim)
		p.CanCollide = false
		label(p, text)
		return p
	end
	local function lamp(parent, x, z)
		block(parent, "LampPost", Vector3.new(0.55, 7, 0.55), Vector3.new(x, 3.5, z), colors.trim)
		local head = block(parent, "Lamp", Vector3.new(1.8, 1.6, 1.8), Vector3.new(x, 7.6, z), colors.amber, Enum.Material.SmoothPlastic)
		head.CanCollide = false
		local light = Instance.new("PointLight")
		light.Color = colors.amber
		light.Brightness = 1.12
		light.Range = 24
		light.Shadows = false
		light.Parent = head
	end

	-- Share safe display models with the tent and its per-player collection menu.
	local previews = options.PreviewFolder or ReplicatedStorage:FindFirstChild("CollectionPreviews")
	if not previews then previews = Instance.new("Folder"); previews.Name = "CollectionPreviews"; previews.Parent = ReplicatedStorage end
	for _, name in ipairs({"MagmaEgg", "MagmaWolf", "LightningEgg", "LightBunny", "VoidEgg", "VoidBear", "MysteryEgg", "CommonEgg", "UncommonEgg", "Toasty", "SatchelHorse", "PinkSatchelHorse"}) do
		local previous = previews:FindFirstChild(name)
		if previous then previous:Destroy() end
	end
	local eggTemplate = ServerStorage:FindFirstChild("MagmaEggTemplate")
	local eggPreview
	if eggTemplate and (eggTemplate:IsA("Model") or eggTemplate:IsA("BasePart")) then
		local imported = eggTemplate:Clone()
		if imported:IsA("Model") then eggPreview = imported
		else eggPreview = Instance.new("Model"); imported.Parent = eggPreview end
		local hasPart = false
		for _, object in ipairs(eggPreview:GetDescendants()) do
			if object:IsA("LuaSourceContainer") or object:IsA("ProximityPrompt") or object:IsA("ClickDetector")
				or object:IsA("Highlight") or object:IsA("BillboardGui") then object:Destroy()
			elseif object:IsA("BasePart") then
				hasPart = true
				object.Anchored, object.CanCollide, object.CanTouch, object.CanQuery = true, false, false, false
			end
		end
		if not hasPart then eggPreview:Destroy(); eggPreview = nil end
	end
	if not eggPreview then eggPreview = CollectionDisplay.Build("MagmaEgg", nil) end
	eggPreview.Name = "MagmaEgg"
	eggPreview:SetAttribute("DisplayOnly", true)
	local eggBounds, eggSize = eggPreview:GetBoundingBox()
	eggPreview:ScaleTo(eggPreview:GetScale() * 3.2 / math.max(eggSize.X, eggSize.Y, eggSize.Z, 0.01))
	eggBounds = eggPreview:GetBoundingBox()
	eggPreview:PivotTo(eggPreview:GetPivot() + (Vector3.zero - eggBounds.Position))
	eggPreview.Parent = previews
	local bunnyPreview = CollectionDisplay.Build("LightBunny", previews)
	local lightningPreview = CollectionDisplay.Build("LightningEgg", previews)
	local voidEggPreview = CollectionDisplay.Build("VoidEgg", previews)
	CollectionDisplay.Build("MysteryEgg", previews)
	CollectionDisplay.Build("CommonEgg", previews)
	CollectionDisplay.Build("UncommonEgg", previews)
	CollectionDisplay.Build("Toasty", previews)
	CollectionDisplay.Build("SatchelHorse", previews)
	CollectionDisplay.Build("PinkSatchelHorse", previews)
	local bearPreview = CollectionDisplay.Build("VoidBear", previews)
	local wolfPreview = CollectionDisplay.Build("MagmaWolf", previews)
	local wolfBounds = wolfPreview:GetBoundingBox()
	wolfPreview:PivotTo(wolfPreview:GetPivot() + (Vector3.zero - wolfBounds.Position))

	-- Keep these names compatible with existing hub spawn helpers.
	block(hub, "HubGround", Vector3.new(400, 2, 400), Vector3.new(0, -1, 0), Color3.fromRGB(88, 98, 64), Enum.Material.Grass)
	block(hub, "CampPlaza", Vector3.new(174, 0.12, 160), Vector3.new(5, 0.06, -12), colors.path, Enum.Material.Ground)
	local paths = model("CampPaths")
	local function path(name, size, position)
		local p = block(paths, name, size, position, Color3.fromRGB(157, 144, 111), Enum.Material.Ground)
		p.CanCollide, p.CanQuery = false, false
		return p
	end
	for _, x in ipairs({-31, 31}) do path("MainLoop", Vector3.new(14, .16, 66), Vector3.new(x, .19, 0)) end
	for _, z in ipairs({-26, 26}) do path("MainLoop", Vector3.new(62, .16, 14), Vector3.new(0, .19, z)) end
	path("EggsApproach", Vector3.new(9, .16, 14), Vector3.new(-40, .19, 25))
	path("PetsApproach", Vector3.new(9, .16, 14), Vector3.new(-40, .19, -10))
	path("ShopApproach", Vector3.new(9, .16, 14), Vector3.new(40, .19, 24))
	path("DepartureApron", Vector3.new(58, .16, 24), Vector3.new(41, .19, -42))
	paths.Parent = hub
	local support = Instance.new("Model")
	support.Name, support.ModelStreamingMode = "HubSpawnSupport", Enum.ModelStreamingMode.Persistent
	local platform = block(support, "HubArrivalPlatform", Vector3.new(32, 0.6, 16), Vector3.new(0, 0.3, 29), Color3.fromRGB(118, 120, 101))
	platform:SetAttribute("SpawnSupportId", game:GetService("HttpService"):GenerateGUID(false))
	support.PrimaryPart, support.Parent = platform, hub
	local spawnPosition = offset + Vector3.new(0, 4.5, 29)
	config.LobbySpawn = spawnPosition
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "HubSpawn"
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(offset + Vector3.new(0, 0.15, 29))
	spawn.Anchored = true
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.CanTouch = false
	spawn.Neutral = true
	spawn.Enabled = true
	spawn.AllowTeamChangeOnTouch = false
	spawn.Parent = hub
	local catch = block(hub, "HubSafetyCatch", Vector3.new(420, 2, 420), Vector3.new(0, -20, 0), colors.ground)
	catch.Transparency = 1
	catch.CanTouch = true
	catch.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not player or not root then return end
		if options.OnRecover then options.OnRecover(player) end
	end)

	local function stall(name, title, x, z, canvas)
		local m = model(name)
		m:SetAttribute("StationType", title)
		m:SetAttribute("BlockoutOnly", true)
		local origin = Vector3.new(x, 0, z)
		local function piece(n, size, pos, color, rotation)
			return block(m, n, size, origin + pos, color, nil, rotation)
		end
		piece("Floor", Vector3.new(30, 0.5, 25), Vector3.new(0, 0.25, 0), colors.wood)
		piece("BackWall", Vector3.new(29, 9, 0.6), Vector3.new(0, 5, -11.6), canvas)
		for _, side in ipairs({-1, 1}) do
			piece("SideWall", Vector3.new(0.6, 8, 23), Vector3.new(side * 14.5, 4.5, 0), canvas)
			piece("FrontPost", Vector3.new(0.7, 10, 0.7), Vector3.new(side * 14.2, 5.3, 11.3), colors.wood)
			piece("Roof", Vector3.new(16, 0.6, 27), Vector3.new(side * 7.4, 11.1, 0), canvas,
				CFrame.Angles(0, 0, math.rad(-side * 17)))
		end
		sign(m, "StationSign", title, Vector3.new(25, 3.2, 0.5), origin + Vector3.new(0, 10.1, 12), colors.trim)
		m.Parent = hub
		task.wait()
		return m, origin
	end
	local store, storeAt = stall("StoreTent", "SHOP", -48, 15, colors.canvas)
	require(script.Parent:WaitForChild("PetAuraShop")).Attach(store,options.OnOpenAuras)
	local pets, petsAt = stall("PetManagementTent", "PETS", -48, -36, colors.teal)
	pets:SetAttribute("BlockoutOnly", false)
	pets.StationSign.Position += Vector3.new(0, -0.5, 2.5)
	-- Private selected-pet previews replace public species displays.
	require(ReplicatedStorage.Shared:WaitForChild("PetTentPresentation")).Build(pets)
	local petTerminal = block(pets, "PetCollectionTerminal", Vector3.new(6, 3.5, 2), petsAt + Vector3.new(-8, 2.3, 9), colors.trim)
	sign(pets, "PetCollectionScreen", "YOUR PETS\nVIEW & EQUIP", Vector3.new(5.4, 2.4, 0.18),
		petsAt + Vector3.new(-8, 4.2, 10.12), Color3.fromRGB(38, 105, 87))
	local petPrompt = Instance.new("ProximityPrompt")
	petPrompt.Name, petPrompt.ActionText, petPrompt.ObjectText = "OpenPetCollection", "View Pets", "Pet Management"
	petPrompt.HoldDuration, petPrompt.MaxActivationDistance, petPrompt.RequiresLineOfSight = 0, 11, false
	petPrompt.ClickablePrompt = true
	petPrompt.Parent = petTerminal
	petPrompt.Triggered:Connect(function(player)
		if options.OnOpenPets then options.OnOpenPets(player) end
	end)

	local eggs, eggsAt = stall("EggManagementTent", "EGGS", -13, -44, colors.purple)
	eggs:SetAttribute("BlockoutOnly", false)
	eggs.StationSign.Position += Vector3.new(0, -0.5, 2.5)
	local terminal = block(eggs, "EggCollectionTerminal", Vector3.new(6, 3.5, 2), eggsAt + Vector3.new(-8, 2.3, 9), colors.trim)
	sign(eggs, "EggCollectionScreen", "SAVED EGGS\nVIEW & HATCH", Vector3.new(5.4, 2.4, 0.18),
		eggsAt + Vector3.new(-8, 4.2, 10.12), Color3.fromRGB(97, 64, 123))
	local stationPrompt = Instance.new("ProximityPrompt")
	stationPrompt.Name, stationPrompt.ActionText, stationPrompt.ObjectText = "OpenEggCollection", "View & Hatch Eggs", "Egg Management"
	stationPrompt.HoldDuration, stationPrompt.MaxActivationDistance, stationPrompt.RequiresLineOfSight = 0, 11, false
	stationPrompt.ClickablePrompt = true
	stationPrompt.Parent = terminal
	stationPrompt.Triggered:Connect(function(player)
		if options.OnOpenEggs then options.OnOpenEggs(player) end
	end)

	local function bench(parent, position, yaw)
		local b = model("CampBench")
		local frame = CFrame.new(offset + position) * CFrame.Angles(0,yaw,0)
		local function piece(name,size,pos,color)
			local p = block(b,name,size,Vector3.zero,color)
			p.CFrame = frame * CFrame.new(pos)
			return p
		end
		piece("SeatPlank",Vector3.new(9,.4,2.6),Vector3.new(0,1.7,0),colors.wood)
		piece("BackRest",Vector3.new(9,1.5,.4),Vector3.new(0,2.65,1.3),colors.wood)
		for _, x in ipairs({-3,3}) do piece("BenchLeg",Vector3.new(.6,1.5,2),Vector3.new(x,.75,0),colors.trim) end
		for _, x in ipairs({-2.2,2.2}) do
			local seat=Instance.new("Seat");seat.Name="SocialSeat";seat.Size=Vector3.new(3.8,.2,2.3)
			seat.CFrame=frame*CFrame.new(x,2,0);seat.Transparency=1;seat.Anchored=true;seat.CanCollide=false;seat.Parent=b
		end
		b.Parent=parent
	end

	require(script.Parent.PetParkScenery).Build(hub,offset)
	task.wait()

	-- Full truck display uses the same shell, ladder, hatch and downstairs cabinet.
 local display=require(script.Parent.ExpeditionTruck).Build(hub,config,{
  Name="ExpeditionTruck",Origin=CFrame.new(offset+Vector3.new(36,0,-82))*CFrame.Angles(0,math.pi/2,0),DisplayOnly=true,DoorOpen=false,
 })
 display.Model:SetAttribute("LobbyDisplay",true)
 for _,p in ipairs(display.Model:GetDescendants())do
  if p:IsA("ProximityPrompt")then p.Enabled=false end
 end
 task.wait()

	local selectors = model("TruckMissionSelectors")
	block(selectors, "FloatingBoard", Vector3.new(49, 12, 1), Vector3.new(41, 10, -26), colors.trim).CanCollide = false
	sign(selectors, "MissionHeader", "EXPEDITIONS  |  QUICK / SOLO / FRIENDS", Vector3.new(47, 2.1, 0.2), Vector3.new(41, 14.6, -25.35), colors.steel)
	for index = 1, 4 do
		local x = 23 + (index - 1) * 12
		local card = sign(selectors, "PartyCard" .. index,
			("PARTY %d\n0 / 4 PLAYERS\nOPEN PARTY"):format(index), Vector3.new(10.6, 7.2, 0.3), Vector3.new(x, 9.5, -25.2),
			Color3.fromRGB(25, 70, 85))
		card:SetAttribute("PartyIndex", index)
		block(selectors, "PartyPadBorder" .. index, Vector3.new(9, 0.14, 8), Vector3.new(x, 0.21, -16), colors.cyan, Enum.Material.Neon)
		local pad = block(selectors, "PartyPad" .. index, Vector3.new(8.1, 0.15, 7.1), Vector3.new(x, 0.3, -16), colors.steel)
		pad.CanTouch = true
		pad:SetAttribute("PartyIndex", index)
		label(pad, "PARTY " .. index, Enum.NormalId.Top, colors.cyan)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = "JoinParty", "Board / View Party", "Party " .. index
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0, 12, false
		prompt.ClickablePrompt = true
		prompt.Parent = card
		local partyIndex = index
		prompt.Triggered:Connect(function(player)
			if options.OnJoinParty then options.OnJoinParty(player, partyIndex) end
		end)
		pad.Touched:Connect(function(hit)
			local character = hit:FindFirstAncestorOfClass("Model")
			local player = character and Players:GetPlayerFromCharacter(character)
			if player and options.OnJoinParty then options.OnJoinParty(player, partyIndex) end
		end)
	end
	selectors:PivotTo(selectors:GetPivot() + Vector3.new(0,0,-26))
	selectors.Parent = hub

	local underground = model("UndergroundDeparture")
	local tint = Color3.fromRGB(171, 209, 148)
	block(underground, "PadBorder", Vector3.new(10, .16, 8), Vector3.new(3, .21, -50), tint, Enum.Material.Neon)
	local pad = block(underground, "UndergroundSelectorPad", Vector3.new(9, .16, 7), Vector3.new(3, .33, -50), colors.steel)
	pad.CanTouch = true
	sign(underground, "UndergroundSign", "TUNNELS MAPS", Vector3.new(11, 2.8, .35), Vector3.new(3, 3.8, -54.4), Color3.fromRGB(47, 63, 45)).CanCollide = false
	label(pad, "TUNNELS", Enum.NormalId.Top, tint)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText, prompt.ObjectText = "Open maps", "Tunnels Maps"
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 12, false
	prompt.Parent = pad
	local function join(player)
		if options.OnJoinParty then options.OnJoinParty(player, 6) end
	end
	prompt.Triggered:Connect(join)
	pad.Touched:Connect(function(hit)
		local character = hit:FindFirstAncestorOfClass("Model")
		local player = character and Players:GetPlayerFromCharacter(character)
		if player then join(player) end
	end)
	underground.Parent = hub
	bench(hub,Vector3.new(78,0,-31),math.rad(-90))
	task.wait()

	local surrounds = model("CampSurrounds")
	for _, pos in ipairs({Vector2.new(-23, 31), Vector2.new(23, 31), Vector2.new(-23, -31),
		Vector2.new(8, -33), Vector2.new(73, -18), Vector2.new(-73, 8),Vector2.new(47,44),Vector2.new(-47,45)}) do
		lamp(surrounds, pos.X, pos.Y)
	end
	require(script.Parent:WaitForChild("TreeScenery")).AddLobby(surrounds,offset)
	sign(surrounds, "CampWelcomeSign", "EXPEDITION CAMP", Vector3.new(23, 3, 0.6), Vector3.new(0, 7, 45), colors.wood)
	sign(surrounds,"WestDirections","← EGGS / PETS",Vector3.new(12,1.8,.35),Vector3.new(-25,3.7,41),colors.purple)
	sign(surrounds,"EastDirections","SHOP →",Vector3.new(9,1.8,.35),Vector3.new(25,3.7,41),colors.canvas)
	sign(surrounds,"DepartureDirections","EXPEDITIONS ↑",Vector3.new(15,2,.35),Vector3.new(65,4,-27),colors.steel)
	for _, pos in ipairs({Vector3.new(-25,1.4,41),Vector3.new(25,1.4,41),Vector3.new(65,1.5,-27)}) do
		block(surrounds,"WayfindingPost",Vector3.new(.4,pos.Y*2,.4),pos,colors.wood).CanCollide=false
	end
	surrounds.Parent = hub
	-- Migrate the old blockout once, then preserve future authored tent placements.
	local targets = {
		StoreTent = CFrame.new(offset + Vector3.new(55,.25,24)) * CFrame.Angles(0,-math.pi/2,0),
		PetManagementTent = CFrame.new(offset + Vector3.new(-55,.25,-10)) * CFrame.Angles(0,math.pi/2,0),
		EggManagementTent = CFrame.new(offset + Vector3.new(-55,.25,25)) * CFrame.Angles(0,math.pi/2,0),
	}
	for name, target in pairs(targets) do if not authoredTents[name] then authoredTents[name] = target end end
	-- Move complete tents, including signs, terminals, prompts and the rarity post.
	for name, authoredFloor in pairs(authoredTents) do
		local tent = hub:FindFirstChild(name)
		local floor = tent and tent:FindFirstChild("Floor")
		if tent and tent:IsA("Model") and floor and floor:IsA("BasePart") then
			local delta = authoredFloor * floor.CFrame:Inverse()
			tent:PivotTo(delta * tent:GetPivot())
		end
	end
	require(script.Parent.FixersLobby).Build(hub,offset)
	local actualParts = 0
	for _, object in ipairs(hub:GetDescendants()) do
		if object:IsA("BasePart") then actualParts += 1 end
	end
	hub:SetAttribute("BlockoutPartCount", actualParts)
	return spawnPosition
end

return Lobby
local World = {}
local V = Vector3.new
local C = Color3.fromRGB
local rock = C(60, 63, 57)
local concrete = C(92, 90, 79)
local green = C(105, 170, 137)

local function block(parent, name, size, frame, color, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame = name, size, frame
	p.Material, p.Color, p.Anchored = material or Enum.Material.Concrete, color or concrete, true
	p.CanTouch = false
	p.Parent = parent
	return p
end

local function sign(parent, text, position)
	local plate = block(parent, "Wayfinding", V(13, 1.8, .25), CFrame.new(position), C(55, 82, 66), Enum.Material.Metal)
	plate.CanCollide = false
	local surface = Instance.new("SurfaceGui")
	surface.Face, surface.LightInfluence, surface.MaxDistance = Enum.NormalId.Back, 0.2, 95
	surface.Parent = plate
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency, label.Size, label.TextScaled = 1, UDim2.fromScale(1,1), true
	label.Font, label.Text, label.TextColor3 = Enum.Font.GothamBold, text, C(232, 225, 192)
	label.Parent = surface
end

local function light(parent, location, color)
	local strip = block(parent, "EmergencyLight", V(3,.2,.5), CFrame.new(location), color, Enum.Material.Neon)
	strip.CanCollide = false
	local glow = Instance.new("PointLight")
	glow.Color, glow.Range, glow.Brightness = color, 23, 0.9
	glow.Parent = strip
end

local function ramp(parent, x)
	local a, b = V(x,-.3,-54), V(x,-28.15,-98)
	local frame = CFrame.lookAt((a+b)/2, b)
	block(parent, "ServiceAccessRamp", V(15,0.7,(b-a).Magnitude+0.6), frame, concrete)
	for _, offset in {-8,8} do
		block(parent, "RampRetainingWall", V(1.4,14,(b-a).Magnitude), frame+V(offset,6,0), rock, Enum.Material.Slate)
	end
	for _, t in {.28,.68,.92} do light(parent, a:Lerp(b,t)+V(7,7,0), green) end
end

local function carnival(scene)
	block(scene,"MaintenanceFloor",V(132,.2,108),CFrame.new(0,.05,-113),C(83,79,68))
	block(scene,"MaintenanceCeiling",V(135,1.2,108),CFrame.new(0,21,-113),rock)
	for _,x in {-65,65} do block(scene,"SideWall",V(2,21,108),CFrame.new(x,10.5,-113)) end
	block(scene,"RearWall",V(132,21,2),CFrame.new(0,10.5,-166))
	for _, wall in {{-37,50},{24.5,32},{60.5,8}} do
		block(scene,"EntranceWall",V(wall[2],21,2),CFrame.new(wall[1],10.5,-60))
	end
	for _,x in {0,49} do block(scene,"EntranceHeader",V(15,10,2),CFrame.new(x,16,-60)) end
	for _,z in {-85,-115,-142} do
		for _,x in {-50,50} do light(scene,V(x,14,z),C(216,180,121)) end
	end
	for _,x in {-12,12} do
		block(scene,"CarouselServiceRing",V(3,9,42),CFrame.new(x,4.5,-110),C(94,63,61),Enum.Material.CorrodedMetal)
	end
	block(scene,"CarouselDeck",V(23,1,38),CFrame.new(0,.5,-110),C(113,89,62),Enum.Material.WoodPlanks)
	for _,x in {-7,0,7} do
		for _,z in {-100,-119} do
			block(scene,"CarouselPole",V(.25,13,.25),CFrame.new(x,7,-1+z),C(118,100,61),Enum.Material.Metal)
			block(scene,"CoveredRideSeat",V(3,2.6,5),CFrame.new(x,3.3,z),C(151,144,118),Enum.Material.Fabric)
		end
	end
	for _,x in {-44,-33,32,44} do
		block(scene,"ServiceBooth",V(7,5,6),CFrame.new(x,2.5,-146),C(95,70,60),Enum.Material.WoodPlanks)
	end
	for _,z in {-101,-126} do
		block(scene,"ServiceBarrier",V(17,6,1.5),CFrame.new(z==-101 and -53 or 53,3,z),C(69,79,73),Enum.Material.Metal)
	end
	sign(scene,"MIDWAY SERVICE",V(0,10,-89))
	sign(scene,"PRIZE STORAGE",V(-39,7,-148))
end

function World.Build(world, seed, level)
	if level == 17 then return require(script.Parent.RootfallBeta).Build(world, seed) end
	if level == 16 then return require(script.Parent.BurrowRunBeta).Build(world, seed) end
	if level == 12 then return require(script.Parent.BuriedSupermarketLayout).Build(world,seed) end
	if level == 14 then return require(script.Parent.BackwardBowField).Build(world) end
	if level == 15 then return require(script.Parent.CarnivalTunnelsBeta).Build(world) end
	local scene = Instance.new("Model")
	scene.Name, scene.Parent = "CarnivalMaintenance", world
	carnival(scene)
	local arrival = block(world,"MarketArrivalFloor",V(25,.35,27),CFrame.new(0,.13,-41))
	arrival:SetAttribute("SpawnSupportId",game:GetService("HttpService"):GenerateGUID(false))
	arrival:SetAttribute("SpawnFacing",V(0,0,-1))

	local delta = V(0,-28,-38)
	scene:PivotTo(scene:GetPivot()+delta)
	local shell = Instance.new("Model")
	shell.Name, shell.Parent = "UndergroundPassages", world
	block(world,"Ground",V(560,3,560),CFrame.new(0,-29.55,0),rock,Enum.Material.Rock)
	block(shell,"SurfaceCamp",V(560,6,335),CFrame.new(0,-3,113.5),rock,Enum.Material.Ground)
	block(shell,"Overburden",V(560,5,182),CFrame.new(0,-2.5,-189),rock,Enum.Material.Rock)
	block(shell,"WestSurface",V(273,5,44),CFrame.new(-143.5,-2.5,-76),rock,Enum.Material.Ground)
	block(shell,"EastSurface",V(223,5,44),CFrame.new(168.5,-2.5,-76),rock,Enum.Material.Ground)
	block(shell,"SurfaceIsland",V(33,5,44),CFrame.new(24.5,-2.5,-76),rock,Enum.Material.Rock)
	for _,x in {0,49} do ramp(shell,x) end
	sign(shell,"MIDWAY ACCESS",V(0,5,-54))
	sign(shell,"SERVICE RAMP",V(49,5,-54))
	for _, x in {-20,-10,10,24,37,62,76} do
		block(shell,"SurfaceBedrock",V(10,9,8),CFrame.new(x,3,-59)*CFrame.Angles(0,0.23,x*.009),rock,Enum.Material.Slate)
	end
	for _,x in {-67,67} do
		block(shell,"ExcavationWall",V(4,30,177),CFrame.new(x,-13,-175),rock,Enum.Material.Rock)
	end
	local p = function(x,z) return V(x,0,z)+delta end
	local flip = Random.new(seed):NextInteger(1,2)==1
	local fallX = flip and -53 or 43
	block(scene,"CollapsedAisle",V(8,4.8,3.2),CFrame.new(p(fallX,-99)+V(0,2.35,0))*CFrame.Angles(0,.20,0),rock,Enum.Material.Slate)
	return {
		Finds = {{Kind="TicketRoll",Position=p(-37,-87)}, {Kind="PrizeClock",Position=p(36,-136)}, {Kind="CarouselHead",Position=p(-24,-123)}},
		Cache = {Kind="DuckDollar",Position=p(45,-155)}, Egg=p(-54,-151),
		Patrol = {p(-25,-86),p(-25,-137),p(23,-137),p(23,-87)},
	}
end

return World
local Terrain = workspace.Terrain
local MaterialService = game:GetService("MaterialService")
local propKit = game:GetService("ServerStorage"):WaitForChild("BuriedSupermarketProps")
local Ridge = require(script.Parent.SupermarketCaveTerrain)
local Walls = require(script.Parent.SupermarketChippableWalls)
local Scenery = require(script.Parent.BuriedMarketScenery)

local Map = {}
local V, C = Vector3.new, Color3.fromRGB
local ROCK = Enum.Material.Rock
local LEGACY = "HillsBetaLegacyTerrainRock"
local OBSIDIAN = "TunnelObsidianFloor"
local FLOOR = -28
Map.CabinOrigin = CFrame.new(-18,FLOOR-.06,-60)*CFrame.Angles(0,-math.pi/2,0)
local GRID = 4
local MIN, MAX = V(-104, -36, -280), V(136, 20, -36)
local region = Region3.new(MIN, MAX)
local bounds = Region3int16.new(
	Vector3int16.new(MIN.X / GRID, MIN.Y / GRID, MIN.Z / GRID),
	Vector3int16.new(MAX.X / GRID - 1, MAX.Y / GRID - 1, MAX.Z / GRID - 1)
)

local function space(x1, z1, x2, z2, height, floor, raw, ramp)
	return {X1=x1, Z1=z1, X2=x2, Z2=z2, Height=height, Floor=floor or FLOOR, Raw=raw, Ramp=ramp}
end

local startRamp = {A=V(-76, 0, -54), B=V(-76, FLOOR, -112), Width=21}
local exitRamp = {A=V(76, FLOOR, -145), B=V(76, 0, -84), Width=21}
local pumpRamp = {A=V(34, FLOOR, -233), B=V(34, -31, -245), Width=15}

local rooms = {
	space(-54,-83,6,-36,23,FLOOR,true), -- excavator bay
	space(-23,-111,-7,-80,17,FLOOR,true), -- boarding approach
	space(-23,-111,23,-98,17,FLOOR,true), -- turn around the office
	space(7,-142,23,-98,17,FLOOR,true), -- access to the checkout floor
	space(-90,-115,-62,-52,17,FLOOR,true,startRamp),
	space(-87,-213,-65,-109,17,FLOOR,true),
	space(-78,-223,-34,-202,17,FLOOR,true),
	space(-61,-168,-13,-125,17),
	space(13,-168,60,-121,17),
	space(-61,-240,-13,-193,17),
	space(13,-242,61,-193,17),
	space(-57,-131,-14,-104,17), -- buried entrance vestibule
	space(-29,-141,7,-111,17), -- office and unobstructed checkout sightline
	space(35,-208,60,-163,17), -- freezer aisle
	space(-24,-156,24,-134,17),
	space(-45,-204,-23,-154,17),
	space(23,-204,45,-154,17),
	space(-24,-224,24,-202,17),
	space(46,-156,80,-134,17),
	space(65,-146,87,-83,17,FLOOR,false,exitRamp),
	space(26,-252,42,-226,16,FLOOR,false,pumpRamp),
	space(17,-266,51,-244,16,-31),
	space(47,-224,80,-202,17),
	space(65,-248,84,-210,17,FLOOR,true),
	space(75,-248,123,-230,17,FLOOR,true),
}

local surfaceOpenings = {
	{-90,-50,-115,-54}, {63,90,-122,-84},
}

local cuts = {{80,88},{88,96},{96,104}}
local miningRegion = {Z1=-252,Z2=-226,Y1=-28,Y2=-8}
local active
local panelStarts = {
	{-33,-145}, {34,-145}, {-34,-210}, {34,-212},
	{0,-145}, {-34,-180}, {34,-181}, {0,-213},
	{-76,-130}, {-76,-163}, {-76,-198}, {-56,-212},
	{60,-145}, {76,-128}, {34,-249}, {59,-215},
	{47,-178}, {47,-196}, {-41,-228},
}

local function part(parent, name, size, frame, color, material)
	local piece = Instance.new("Part")
	piece.Name, piece.Size, piece.CFrame = name, size, frame
	piece.Color, piece.Material = color, material or Enum.Material.Metal
	piece.Anchored, piece.CanTouch = true, false
	piece.Parent = parent
	return piece
end

local function rockPart(parent, name, size, position, polished)
	local piece = part(parent,name,size,CFrame.new(position),
		polished and C(102,82,125) or C(102,108,111),ROCK)
	piece.MaterialVariant = polished and OBSIDIAN or LEGACY
	return piece
end

local function floorAt(room, x, z)
	local ramp = room.Ramp
	if not ramp then return room.Floor end
	local span = ramp.B.Z - ramp.A.Z
	local fraction = math.clamp((z - ramp.A.Z) / span, 0, 1)
	return ramp.A.Y + (ramp.B.Y - ramp.A.Y) * fraction
end

local function nearRoom(x, z, margin)
	local result = {}
	for i, room in ipairs(rooms) do
		local horizontal = math.max(room.X1-x, x-room.X2, room.Z1-z, z-room.Z2)
		if horizontal <= margin then
			table.insert(result,{Room=room,Horizontal=horizontal,Floor=floorAt(room,x,z),Index=i})
		end
	end
	return result
end

local function density(x,y,z,nearby)
	local nearest, shell = math.huge, 0
	for _, sample in ipairs(nearby) do
		local room, floor = sample.Room, sample.Floor
		if y >= floor - 6 then
			local highest = floor + room.Height
			local open = room.Ramp and room.Ramp ~= pumpRamp and floor >= -12
			local corner = math.clamp((y-highest+4)/4,0,1)
			local index = math.floor(x/GRID)*5 + math.floor(z/GRID)*3 + math.floor(y/GRID) + sample.Index
			local relief = Ridge.SampleRelief(index) * (room.Raw and 3 or 1.7)
			local edge = math.max(sample.Horizontal + corner*1.6 + relief, open and -100 or y-highest+relief)
			nearest = math.min(nearest,edge)
			if not open or y <= 1 then
				local amount = math.clamp(.5 + (8-edge)/GRID,0,1)
				shell = math.max(shell,amount)
			end
		end
	end
	if shell <= 0 then return nil end
	return math.min(shell,math.clamp(.5 + nearest/GRID,0,1))
end

local function rampFloor(parent, ramp, raw)
	local center = ramp.A:Lerp(ramp.B,.5)
	local frame = CFrame.lookAt(center,ramp.B)
	local slab = rockPart(parent,"RampFloor",V(ramp.Width,.9,(ramp.B-ramp.A).Magnitude+.3),center,not raw)
	slab.CFrame = frame - frame.UpVector * (slab.Size.Y*.5)
	for _, side in {-1,1} do
		local b = rockPart(parent,"RampRetainingRock",V(1.8,4,(ramp.B-ramp.A).Magnitude),
			center,false)
		b.CFrame=frame + V(side*(ramp.Width*.5+.5),1.55,0)
	end
end

local function pumpSteps(parent)
	for step=1,4 do
		local at=pumpRamp.A:Lerp(pumpRamp.B,(step-.5)/4)
		local y=pumpRamp.A.Y+(pumpRamp.B.Y-pumpRamp.A.Y)*step/4
		rockPart(parent,"PumpStep",V(pumpRamp.Width,1.2,3.03),V(at.X,y-.6,at.Z),true)
	end
end

local function floorRow(parent, runs, row, zi)
	for key, strip in pairs(runs) do
		if not row[key] then
			local x0, x1 = MIN.X + (strip.First-1)*GRID, MIN.X + (strip.Last-1)*GRID
			local za, zb = MIN.Z + (strip.Row-1)*GRID, MIN.Z + (zi-1)*GRID
			rockPart(parent,strip.Raw and "ExposedRockFloor" or "ObsidianFloor",
				V(x1-x0,.55,zb-za),V((x0+x1)/2,strip.Floor-.275,(za+zb)/2),not strip.Raw)
		end
	end
end

local function floormesh(parent, columns, size)
	local runs = {}
	for zi=1,size.Z+1 do
		local row, first, style = {}, nil, nil
		for xi=1,size.X+1 do
			local nextStyle = xi<=size.X and zi<=size.Z and columns[xi][zi] or nil
			if nextStyle ~= style then
				if first then
					local key=first..":"..xi..":"..style
					row[key]=runs[key] or {First=first,Last=xi,Row=zi,Raw=style=="Raw",Floor=style=="Pump" and -31 or FLOOR}
				end
				first,style=nextStyle and xi or nil,nextStyle
			end
		end
		floorRow(parent,runs,row,zi)
		runs=row
	end
end

local function buildRock(parent)
	local materials, occupancies = Terrain:ReadVoxels(region,GRID)
	local size = materials.Size
	local floors, open, protected = {}, {}, {}
	for xi=1,size.X do
		floors[xi],open[xi],protected[xi]={},{},{}
		local x=MIN.X+(xi-.5)*GRID
		for zi=1,size.Z do
			local z=MIN.Z+(zi-.5)*GRID
			local nearby=nearRoom(x,z,11)
			for _,sample in ipairs(nearby) do
				if sample.Horizontal<=3 and (sample.Room.Ramp or sample.Floor~=FLOOR) then protected[xi][zi]=true end
				if sample.Horizontal<=1 and not sample.Room.Ramp and sample.Floor==FLOOR then open[xi][zi]=true end
				if sample.Horizontal<=1.8 and not sample.Room.Ramp then
					floors[xi][zi]=sample.Room.Floor==-31 and "Pump" or sample.Room.Raw and "Raw" or "Finished"
				end
			end
			if x>=72 and z<=-220 then protected[xi][zi]=true end
			if x>=-44 and x<=-20 and z<=-227 and z>=-277 then protected[xi][zi]=true end
			for yi=1,size.Y do
				local y=MIN.Y+(yi-.5)*GRID
				local value=density(x,y,z,nearby)
				if value~=nil then
					materials[xi][yi][zi]=value>0 and ROCK or Enum.Material.Air
					occupancies[xi][yi][zi]=value
				end
			end
		end
	end
	local excavationRuns = Walls.Prepare(MIN,GRID,FLOOR,size,open,protected,materials,occupancies)
	Terrain:WriteVoxels(region,GRID,materials,occupancies)
	floormesh(parent,floors,size)
	rampFloor(parent,startRamp,true)
	rampFloor(parent,exitRamp,false)
	pumpSteps(parent)
	return Walls.Build(parent,excavationRuns)
end

local function revealCut(spec)
	Terrain:WriteVoxels(spec.Region,GRID,spec.Materials,spec.Occupancies)
end

local function buildMine(parent)
	local layers = {}
	for index, edge in ipairs(cuts) do
		local section=Region3.new(V(edge[1],miningRegion.Y1,miningRegion.Z1),V(edge[2],miningRegion.Y2,miningRegion.Z2)):ExpandToGrid(GRID)
		local original, occupancy = Terrain:ReadVoxels(section,GRID)
		local blocked, packed = Terrain:ReadVoxels(section,GRID)
		for xi=1,blocked.Size.X do for yi=1,blocked.Size.Y do for zi=1,blocked.Size.Z do
			local center = section.CFrame.Position-section.Size/2+V(xi-.5,yi-.5,zi-.5)*GRID
			if center.Z>-249 and center.Z<-229 and center.Y<-12 then
				local ridge=Ridge.SampleRelief(xi+yi*4+zi*9+index*13)
				local face=xi==1 and .75+ridge*.37 or 1
				blocked[xi][yi][zi],packed[xi][yi][zi]=ROCK,math.max(packed[xi][yi][zi],face)
			end
		end end end
		Terrain:WriteVoxels(section,GRID,blocked,packed)
		layers[index]={MinX=edge[1]-2,MaxX=edge[2]+1,Position=V(edge[1]-1,-24.6,-239),
			Region=section,Materials=original,Occupancies=occupancy}
	end
	local seal=rockPart(parent,"ObsidianSeam",V(3,15.4,19),V(118,-20.3,-239),true)
	seal.Color=C(74,55,105)
	return {Layers=layers,Seal=seal,Open=revealCut}
end

local function surface(parent)
	local xs, zs = {-240,240}, {-280,240}
	for _, h in ipairs(surfaceOpenings) do
		table.insert(xs,h[1]);table.insert(xs,h[2])
		table.insert(zs,h[3]);table.insert(zs,h[4])
	end
	table.sort(xs);table.sort(zs)
	for xi=1,#xs-1 do for zi=1,#zs-1 do
		local x,z=(xs[xi]+xs[xi+1])/2,(zs[zi]+zs[zi+1])/2
		local open=false
		for _,h in ipairs(surfaceOpenings) do
			if x>h[1] and x<h[2] and z>h[3] and z<h[4] then open=true break end
		end
		if not open then
			local slab=rockPart(parent,"SurfaceOverburden",V(xs[xi+1]-xs[xi],4,zs[zi+1]-zs[zi]),V(x,-2,z),false)
			slab.Material,slab.MaterialVariant,slab.Color=Enum.Material.Ground,"",C(79,79,64)
		end
	end end
	-- The rim encloses the ascent and keeps the egg hollow separated from the van approach.
	for _, spec in ipairs({
		{V(62,6,-85),V(8,14,81)}, {V(92,6,-85),V(8,14,81)},
		{V(77,6,-47),V(37,14,7)}, {V(77,6,-123),V(36,14,8)},
	}) do
		Terrain:FillBlock(CFrame.new(spec[1]),spec[2],ROCK)
	end
	for _, point in {V(62,8,-82),V(92,8,-70),V(60,7,-51),V(94,7,-51),V(62,8,-111),V(81,8,-124)} do
		Terrain:FillBall(point,5.3,ROCK)
	end
end

local function buildPracticeBoulder(parent)
	local base = V(-29,0,-36)
	local frame = CFrame.lookAt(base,V(-10,0,-42))
	local model = Instance.new("Model")
	model.Name, model.Parent = "PracticeBoulder", parent

	local function stone(name, size, x, y, z, purple, angle)
		local p = rockPart(model,name,size,base,purple)
		p.CFrame = frame*CFrame.new(x,y,z)*CFrame.Angles(0,angle or 0,0)
		if purple then p.Color = C(166,115,199) end
		return p
	end

	-- The purple inner seam is visible from the truck-facing side before any cuts are removed.
	stone("ObsidianLeft",V(.70,5.34,4.65),-2.72,2.92,-.73,true)
	stone("ObsidianRight",V(.77,5.28,4.65),2.75,2.90,-.73,true)
	stone("ObsidianSill",V(5.4,.68,4.65),0,.54,-.73,true)
	stone("ObsidianCrown",V(5.6,.69,4.65),0,5.25,-.73,true)
	local seal = stone("ObsidianBackstop",V(5.6,5.30,.85),0,2.88,1.05,true)

	-- Dark sloping shoulders and a rear mass give the exposed seam a boulder silhouette.
	for _, facet in {
		{V(4.85,4.45,2.65),-3.72,2.15,.23,math.rad(83)},
		{V(4.77,4.92,2.52),3.63,2.36,.47,math.rad(-94)},
		{V(5.5,1.54,3.92),-.12,5.43,.18,math.rad(12)},
		{V(6.6,5.5,2.52),.18,2.64,2.21,math.rad(-8)},
		{V(3.01,1.19,2.6),-3.4,.48,-1.67,math.rad(34)},
		{V(2.69,1.37,2.05),3.72,.57,-1.38,math.rad(-30)},
	} do
		local wedge = Instance.new("WedgePart")
		wedge.Name, wedge.Size = "DarkRockFacet", facet[1]
		wedge.CFrame = frame*CFrame.new(facet[2],facet[3],facet[4])*CFrame.Angles(0,facet[5],0)
		wedge.Material, wedge.MaterialVariant = ROCK, LEGACY
		wedge.Color = C(91,95,98)
		wedge.Anchored, wedge.CanTouch = true, false
		wedge.Parent = model
	end

	local layers = {}
	for index = 1,3 do
		local fill = stone("LooseRockLayer"..index,V(4.86,4.15,1.22),0,2.95,-2.36+(index-1)*1.20,false)
		fill.Color = index == 2 and C(117,121,121) or C(104,108,109)
		for i, crack in {{-.64,.55,-.49},{.12,-.21,.48},{.87,-.69,-.31}} do
			local mark = part(fill,"RockFracture",V(.055,.86+i*.17,.04),
				fill.CFrame*CFrame.new(crack[1],crack[2],-.62)*CFrame.Angles(0,0,crack[3]),C(43,43,46),Enum.Material.Slate)
			mark.CanCollide, mark.CanQuery = false, false
			mark.Transparency = i == 1 and .22 or 1
		end
		table.insert(layers,fill)
	end
	return {Model=model,Layers=layers,Seal=seal}
end

local function label(parent, message, position, width)
	local plate=part(parent,"DepartmentSign",V(width,2.1,.3),CFrame.new(position),C(51,73,67))
	plate.CanCollide=false
	for _,face in {Enum.NormalId.Back,Enum.NormalId.Front} do
		local gui=Instance.new("SurfaceGui")
		gui.Face,gui.PixelsPerStud,gui.LightInfluence=face,29,.25
		gui.Parent=plate
		local text=Instance.new("TextLabel")
		text.Size,text.BackgroundTransparency=UDim2.fromScale(1,1),1
		text.Text,text.Font,text.TextScaled=message,Enum.Font.GothamBold,true
		text.TextColor3=C(225,212,180)
		text.Parent=gui
	end
end

local function prop(parent, name, frame)
	local model = propKit[name]:Clone()
	model:PivotTo(frame)
	model.Parent = parent
	return model
end

local function cover(parent, name, size, frame)
	local collision = part(parent,name,size,frame,C(0,0,0))
	collision.Transparency = 1
	collision.CastShadow = false
end

local function shelf(parent, x, z, variant)
	local frame = CFrame.new(x,FLOOR,z)*CFrame.Angles(0,math.pi/2,0)
	local model = Instance.new("Model")
	model.Name = "GroceryShelf"..variant
	prop(model,"Shelf_Frame",frame)
	prop(model,"Shelf_Insert_"..variant,frame)
	cover(model,"ShelfCollision",V(8,7.2,4.352),frame*CFrame.new(0,3.6,0))
	model.Parent = parent
end

local function checkout(parent, x, z, keepRegister)
	local frame = CFrame.new(x,FLOOR,z)*CFrame.Angles(0,math.pi,0)
	local model = prop(parent,"Checkout_Counter",frame)
	cover(model,"CheckoutCollision",V(11.82,3.94,3.52),frame*CFrame.new(-.81,1.97,0))
	if keepRegister then prop(model,"Cash_Register",frame*CFrame.new(-3.2,3.95,0)) end
end

local function populate(parent)
	label(parent,"MARKET ACCESS",V(-76,3.7,-50),18)
	label(parent,"FRONT AISLES",V(-34,FLOOR+9,-159),17)
	label(parent,"BAKERY",V(35,FLOOR+9,-156),15)
	label(parent,"SEAFOOD",V(-35,FLOOR+9,-208),18)
	label(parent,"STOCKROOM",V(35,FLOOR+9,-204),16)
	label(parent,"PUMPS",V(34,FLOOR+9,-227),12)
	for index,x in {-48,-40,-26,-18} do
		shelf(parent,x,-152,({"Stocked","Empty","Damaged","Stocked"})[index])
	end
	checkout(parent,-45,-139,false)
	checkout(parent,-21,-139,true)
	for index,x in {17,51} do
		shelf(parent,x,-218,index==1 and "Stocked" or "Damaged")
	end
	Terrain:FillBlock(CFrame.new(34,-29.7,-256),V(17,2.5,13),Enum.Material.Water)
end

local function lights(parent, snapshot)
	local cast=RaycastParams.new()
	cast.FilterType,cast.FilterDescendantsInstances=Enum.RaycastFilterType.Include,{Terrain}
	task.spawn(function()
		task.wait(.25)
		if active~=snapshot or not parent.Parent then return end
		for _,site in ipairs(panelStarts) do
			local x,z=site[1],site[2]
			local y=FLOOR+9.5
			local hit=workspace:Raycast(V(x,FLOOR+3,z),V(0,24,0),cast)
			if hit then y=hit.Position.Y-.65 end
			local panel=part(parent,"CeilingStrip",V(3.4,.18,.95),CFrame.new(x,y,z),C(161,174,180),Enum.Material.Neon)
			panel.CanCollide,panel.CanQuery=false,false
			local light=Instance.new("SurfaceLight")
			light.Face,light.Range,light.Angle=Enum.NormalId.Bottom,24,137
			light.Brightness,light.Shadows,light.Color= .78,true,C(234,240,243)
			light.Parent=panel
			-- Short-range bounce below the strip helps reveal the floor and aisle edges.
			local bounce=Instance.new("Attachment")
			bounce.Name,bounce.Position="FixtureBounce",V(0,-3.5,0)
			bounce.Parent=panel
			local fill=Instance.new("PointLight")
			fill.Range,fill.Brightness,fill.Shadows=22,.52,true
			fill.Color,fill.Parent=C(214,225,237),bounce
		end
	end)
end

function Map.Restore()
	if not active then return end
	local old=active
	active=nil
	Terrain:PasteRegion(old.Region,bounds.Min,true)
	Terrain:SetMaterialColor(ROCK,old.Color)
	if MaterialService:GetBaseMaterialOverride(ROCK)==LEGACY then
		MaterialService:SetBaseMaterialOverride(ROCK,old.Override)
	end
	old.Region:Destroy()
end

local function buildBurrow(parent)
	-- Clear an aligned voxel volume and use fitted rock pieces for predictable clearance.
	Terrain:FillBlock(CFrame.new(-32,-22,-252),V(16,12,48),Enum.Material.Air)
	local burrow = Instance.new("Model")
	burrow.Name = "Seafood Burrow"
	burrow.Parent = parent
	local x, z = -32, -247
	rockPart(burrow,"BurrowFloor",V(16,.65,47),V(x,FLOOR-.325,-252.5),false)
	rockPart(burrow,"LowRockCeiling",V(16,3.5,19),V(x,FLOOR+10,-246.5),false)
	for _, side in {-1,1} do
		rockPart(burrow,"SqueezeWall",V(2,12,19),V(x+side*7, FLOOR+6,z+.5),false)
		rockPart(burrow,"DenWall",V(1.5,12,20),V(x+side*7.8,FLOOR+6,-266),false)
	end
	rockPart(burrow,"DenRoof",V(16,2,20),V(x,FLOOR+11,-266),false)
	rockPart(burrow,"DenBack",V(17,12,1.65),V(x,FLOOR+6,-275.2),false)

	local gate = part(burrow,"CrouchThrough",V(12,8.25,.5),CFrame.new(x,FLOOR+4.125,-238),C(0,0,0))
	gate.Transparency,gate.CastShadow = 1,false
	local modifier = Instance.new("PathfindingModifier")
	modifier.PassThrough = true
	modifier.Parent = gate

	local function scrap(name,size,cf,color,material)
		local piece=part(burrow,name,size,cf,color,material)
		piece.CanCollide,piece.CanQuery=false,false
	end
	for i = 1, 6 do
		local angle = i*2.4
		scrap("Nest Fabric",V(2.7,.21,1.1),CFrame.new(-36+math.cos(angle)*1.15,FLOOR+.13,-271+math.sin(angle)*1.9)*CFrame.Angles(0,angle,0),
			i%2==0 and C(94,82,64) or C(68,56,49),Enum.Material.Fabric)
	end
	for i = 1, 4 do
		scrap("Dragged Seafood Tray",V(1.35,.13,.9),CFrame.new(-27.3+i%2,FLOOR+.09,-235-i*1.33)*CFrame.Angles(0,i*.65,0),
			C(113,122,111),Enum.Material.Metal)
	end
	scrap("Crushed Produce Crate",V(2.4,.72,1.5),CFrame.new(-27,FLOOR+.36,-272)*CFrame.Angles(0,-.48,0),C(63,83,65),Enum.Material.Plastic)

	-- Keep the passage collision per character so standing teammates remain blocked.
	task.spawn(function()
		local Players = game:GetService("Players")
		local passes = {}
		while gate:IsDescendantOf(workspace) do
			local nearby = {}
			for _, player in Players:GetPlayers() do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if root and player:GetAttribute("IsCrouching") and (root.Position-gate.Position).Magnitude < 24 then
					nearby[character] = true
					if not passes[character] then
						local folder = Instance.new("Folder")
						folder.Name = "BurrowCrouchPass"
						for _, bodyPart in character:GetDescendants() do
							if bodyPart:IsA("BasePart") then
								local pass = Instance.new("NoCollisionConstraint")
								pass.Part0,pass.Part1,pass.Parent = gate,bodyPart,folder
							end
						end
						folder.Parent = gate
						passes[character] = folder
					end
				end
			end
			for character, folder in passes do
				if not nearby[character] then
					folder:Destroy()
					passes[character] = nil
				end
			end
			task.wait(.12)
		end
	end)
	return gate
end

function Map.Build(world, seed)
	Map.Restore()
	local oldGround=world:FindFirstChild("Ground")
	if oldGround then oldGround:Destroy() end
	rockPart(world,"Ground",V(560,2,560),V(0,-34,0),false)
	local scene=Instance.new("Model")
	scene.Name,scene.Parent="BuriedSupermarket",world
	active={Region=Terrain:CopyRegion(bounds),Color=Terrain:GetMaterialColor(ROCK),Override=MaterialService:GetBaseMaterialOverride(ROCK)}
	Terrain:SetMaterialColor(ROCK,C(102,108,111))
	MaterialService:SetBaseMaterialOverride(ROCK,LEGACY)
	local wallCuts = buildRock(scene)
	-- Cut the boarding chamber inside the saved terrain region so Restore can undo it.
	Terrain:FillBlock(CFrame.new(-24,-18,-60),V(60,28,48),Enum.Material.Air)
	Terrain:FillBlock(CFrame.new(-18,-20,-96),V(24,24,28),Enum.Material.Air)
	rockPart(scene,"ExcavatorBayFloor",V(60,1,48),V(-24,FLOOR-.5,-60),false)
	rockPart(scene,"ExcavatorApproachFloor",V(24,1,28),V(-18,FLOOR-.5,-96),true)
	rockPart(scene,"ExcavatorBayCeiling",V(60,2,48),V(-24,-4,-60),false)
	rockPart(scene,"ExcavatorApproachCeiling",V(24,3,25),V(-18,-12,-94.5),false)
	rockPart(scene,"ExcavatorBayRear",V(60,24,2),V(-24,-16,-36.5),false)
	for _,side in {-1,1} do
		rockPart(scene,"ExcavatorBaySide",V(2,24,48),V(-24+side*29,-16,-60),false)
		rockPart(scene,"ExcavatorApproachSide",V(2,17,16),V(-18+side*11,-19.5,-91),false)
		rockPart(scene,"ExcavatorBayShoulder",V(18,23,2),V(-21+side*21,-16.5,-83),false)
	end
	local lamp=part(scene,"BoardingApronLight",V(3,.24,1.4),CFrame.new(-18,-13.5,-91),C(224,215,191),Enum.Material.Neon)
	lamp.CanCollide=false
	local pool=Instance.new("SurfaceLight")
	pool.Face,pool.Brightness,pool.Range,pool.Angle=Enum.NormalId.Bottom,.75,19,120
	pool.Parent=lamp
	local burrowGate = buildBurrow(scene)
	surface(scene)
	populate(scene)
	local freezers = Scenery.Build(scene,FLOOR)
	local mine=buildMine(scene)
	mine.WallCuts=wallCuts
	mine.PracticeBoulder = buildPracticeBoulder(scene)
	lights(scene,active)
	mine.CachePosition=V(112,FLOOR,-239)
	local lootSide=Random.new(seed):NextInteger(0,1)
	return {
		Finds={{Kind="Receipt",Position=V(-33,FLOOR,-151+lootSide*6)},
			{Kind="ShiftBell",Position=V(49,FLOOR,-128)},{Kind="TicketRoll",Position=V(26,FLOOR,-217)}},
		Cache={Kind="DuckDollar",Position=V(105,FLOOR,-239)},
		Mine=mine,Freezers=freezers,Egg=V(73,0,-63),EggGroundY=0,
		BurrowGate=burrowGate,
		Patrol={V(-33,FLOOR,-174),V(-32,FLOOR,-222),V(-32,FLOOR,-267),V(-32,FLOOR,-222),V(-33,FLOOR,-210),V(35,FLOOR,-213),V(43,FLOOR,-179),V(35,FLOOR,-145),V(-33,FLOOR,-145)},
	}
end

return Map

local Terrain = workspace.Terrain
local Materials = game:GetService("MaterialService")
local Ridge = require(script.Parent.SupermarketCaveTerrain)
local Hazards = require(script.Parent.RootfallHazards)

local Rootfall = {}
local V, C = Vector3.new, Color3.fromRGB
local Rock = Enum.Material.Rock
local Legacy = "HillsBetaLegacyTerrainRock"
local FloorVariant = "TunnelObsidianFloor"
local Ground = -35.44
local RockColor, FloorColor = C(102,108,111), C(102,82,125)
local Plaster, Stripe, Skirt = C(150,141,125), C(112,57,49), C(59,60,60)
local Metal = Enum.Material.Metal
local Min, Max = V(-232,-48,-60), V(32,-8,60)
local Region = Region3.new(Min,Max)
local Bounds = Region3int16.new(Vector3int16.new(-58,-12,-15),Vector3int16.new(7,-3,14))
local snapshot
Rootfall.CabinOrigin = CFrame.new(0,-35.48,0)

function Rootfall.Restore()
	if not snapshot then return end
	local saved = snapshot
	snapshot = nil
	Terrain:PasteRegion(saved.Terrain,Bounds.Min,true)
	saved.Terrain:Destroy()
	Terrain:SetMaterialColor(Rock,saved.Color)
	if Materials:GetBaseMaterialOverride(Rock) == Legacy then
		Materials:SetBaseMaterialOverride(Rock,saved.Override)
	end
end

local function inside(x,z,x0,x1,z0,z1)
	return x>=x0 and x<=x1 and z>=z0 and z<=z1
end

local function writeBedrock(pocket,shortcutA,shortcutB,sinkhole)
	snapshot = {Terrain=Terrain:CopyRegion(Bounds),Color=Terrain:GetMaterialColor(Rock),
		Override=Materials:GetBaseMaterialOverride(Rock)}
	Materials:SetBaseMaterialOverride(Rock,Legacy)
	Terrain:SetMaterialColor(Rock,RockColor)
	local material, occupancy = Terrain:ReadVoxels(Region,4)
	for ix = 1,material.Size.X do
		local x = Min.X+ix*4-2
		for iz = 1,material.Size.Z do
			local z = Min.Z+iz*4-2
			local headroom = 0
			if inside(x,z,-201,-38,-38,38) then
				headroom = inside(x,z,-146,-102,-38,-9) and 16 or 20
				if inside(x,z,-138,-124,-38,-33+Ridge.SampleRelief(ix)*4) then headroom = 0 end
			end
			if inside(x,z,-43,27,-34,34) then headroom = 24 end
			if ((x+211)/19)^2+(z/20)^2 < 1 or inside(x,z,-205,-193,-10,10) then
				headroom = 17
			end
			if inside(x,z,pocket-9,pocket+9,-55,-40) or inside(x,z,pocket-5,pocket+5,-46,-35)
				or inside(x,z,shortcutB-6,shortcutA+6,36,49)
				or inside(x,z,shortcutA-5,shortcutA+5,35,46)
				or inside(x,z,shortcutB-5,shortcutB+5,35,46) then
				headroom = 13
			end
			local pitColumn = math.abs(x-sinkhole.X)<sinkhole.Width/2 and math.abs(z-sinkhole.Z)<sinkhole.Length/2
			for iy = 1,material.Size.Y do
				local y = Min.Y+iy*4-2
				local relief = Ridge.SampleRelief(ix*5+iz*3+iy) * 2.8
				local fill = if y<Ground then 1 elseif headroom==0 then 1
					else math.clamp(.5+(y-Ground-headroom+relief)/4,0,1)
				if pitColumn and y>=-42 and y<Ground then fill=0 end
				material[ix][iy][iz] = fill>0 and Rock or Enum.Material.Air
				occupancy[ix][iy][iz] = fill
			end
		end
	end
	Terrain:WriteVoxels(Region,4,material,occupancy)
end

local function around(rect, opening, build)
	local x0,x1,z0,z1 = table.unpack(rect)
	local left,right = opening.X-opening.Width/2,opening.X+opening.Width/2
	local front,back = opening.Z-opening.Length/2,opening.Z+opening.Length/2
	build(x0,left,z0,z1)
	build(right,x1,z0,z1)
	build(left,right,z0,front)
	build(left,right,back,z1)
	return build(left,right,front,back)
end

function Rootfall.Build(world,seed)
	Rootfall.Restore()
	local oldGround = world:FindFirstChild("Ground")
	if oldGround then oldGround:Destroy() end
	local rng = Random.new(seed)
	local pocket = rng:NextInteger(1,2)==1 and -112 or -168
	local shortcutA,shortcutB = -158,-180
	local shelfShift = rng:NextInteger(1,2)==1 and -2.2 or 2.2
	local hazards = Hazards.Plan(seed)
	writeBedrock(pocket,shortcutA,shortcutB,hazards.Sinkhole)

	local scene = Instance.new("Model")
	scene.Name = "RootfallBeta"
	scene:SetAttribute("LayoutSeed",seed)
	scene:SetAttribute("HiddenRoomX",pocket)
	scene:SetAttribute("ShelfOffset",shelfShift)
	scene.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local function part(parent,name,size,frame,color,material,collision)
		local p = Instance.new("Part")
		p.Name,p.Size,p.CFrame,p.Color,p.Material = name,size,frame,color,material
		p.Anchored,p.CanCollide,p.CanTouch = true,collision~=false,false
		p.CanQuery = p.CanCollide
		p.Parent = parent
		return p
	end
	local function at(parent,name,size,x,y,z,color,material,collision)
		return part(parent,name,size,CFrame.new(x,Ground+y,z),color,material,collision)
	end
	Hazards.Prepare(scene,hazards,Ground)
	local function floor(x0,x1,z0,z1)
		local p = at(scene,"ObsidianWalkingFloor",V(x1-x0,.5,z1-z0),(x0+x1)/2,-.25,(z0+z1)/2,FloorColor,Rock)
		p.MaterialVariant = FloorVariant
		return p
	end
	local sinkhole = hazards.Sinkhole
	sinkhole.Panel = around({-201,-36,-36,36},sinkhole,floor)
	sinkhole.Panel.Name, sinkhole.Panel.Parent = "UnstableFloor", sinkhole.Model
	floor(-42,-31,-9,9)
	floor(-226,-194,-13,13)
	floor(pocket-8,pocket+8,-53,-36)
	floor(shortcutB-4,shortcutA+4,36.7,47)
	for _,x in {shortcutA,shortcutB} do floor(x-4,x+4,35,43) end
	-- Flush joints suggest the original supermarket tile grid over the obsidian walking slab.
	local jointColor = C(69,55,77)
	for x=-196,-44,8 do
		local function strip(parent,z0,z1)
			at(parent,"TransverseTileJoint",V(.085,.018,z1-z0),x,.01,(z0+z1)/2,jointColor,Enum.Material.Slate,false)
		end
		if math.abs(x-sinkhole.X)<sinkhole.Width*.5 then
			local near,far = sinkhole.Z-sinkhole.Length*.5,sinkhole.Z+sinkhole.Length*.5
			strip(scene,-35.7,near)
			strip(sinkhole.Panel,near,far)
			strip(scene,far,35.7)
		else
			strip(scene,-35.7,35.7)
		end
	end
	for z=-32,32,8 do
		local function strip(parent,x0,x1)
			at(parent,"LongitudinalTileJoint",V(x1-x0,.018,.085),(x0+x1)/2,.01,z,jointColor,Enum.Material.Slate,false)
		end
		if math.abs(z-sinkhole.Z)<sinkhole.Length*.5 then
			local left,right = sinkhole.X-sinkhole.Width*.5,sinkhole.X+sinkhole.Width*.5
			strip(scene,-200,left)
			strip(sinkhole.Panel,left,right)
			strip(scene,right,-40)
		else
			strip(scene,-200,-40)
		end
	end
	for _,tile in {{-126,-32,.22},{-114,-27,-.12},{-118,-34,.36}} do
		part(scene,"LiftedTileFragment",V(2.4,.18,1.65),CFrame.new(tile[1],Ground+.16,tile[2])
			*CFrame.Angles(.08,tile[3],.12),C(126,112,119),Enum.Material.Slate,false)
	end

	local cuts = {}
	local function wallPiece(x0,x1,z,damage)
		local length, x = x1-x0,(x0+x1)/2
		local p = at(scene,damage and "SettledStoreWall" or "StoreWall",V(length,13.4,1.35),x,6.7,z,Plaster,Enum.Material.Concrete)
		local face = z>0 and z-.71 or z+.71
		at(p,"RedStoreStripe",V(length,.42,.05),x,8.9,face,Stripe,Enum.Material.Concrete,false)
		at(p,"ScuffedBaseboard",V(length,1.05,.10),x,.53,face,Skirt,Enum.Material.Concrete,false)
		if damage then
			local crack = part(p,"SettlementCrack",V(.1,5,.07),CFrame.new(x,Ground+7.5,face+(z>0 and -.052 or .052))
				*CFrame.Angles(0,0,.4),Skirt,Enum.Material.Slate,false)
			crack.CastShadow = false
		end
	end
	local function wallLine(z,gaps)
		local cursor=-200
		table.sort(gaps,function(a,b) return a[1]<b[1] end)
		table.insert(gaps,{-42,-42})
		for _,gap in ipairs(gaps) do
			while cursor<gap[1] do
				local endpoint = math.min(cursor+12,gap[1])
				wallPiece(cursor,endpoint,z,rng:NextInteger(1,4)==1)
				cursor = endpoint
			end
			cursor = gap[2]
		end
	end
	wallLine(-36,{{pocket-3.5,pocket+3.5},{-139,-121}})
	wallLine(36,{{shortcutA-3.5,shortcutA+3.5},{shortcutB-4,shortcutB+4}})
	-- Rock backing seals the root breach. The wall opening exposes the sampled rock surface.
	local function seam(x,z,outward)
		local origin = V(x,Ground+3.5,z)
		local frame = CFrame.lookAt(origin,origin-V(0,0,outward))
		at(scene,"BrokenWallHeader",V(7.05,6.4,1.35),x,10.2,z,Plaster,Enum.Material.Concrete)
		local plug = part(scene,"ChippableRockSeam",V(7,7,4),frame*CFrame.new(0,0,1.66),RockColor,Rock)
		plug.MaterialVariant = Legacy
		plug:SetAttribute("MineableWall",true)
		plug:SetAttribute("LayersRemaining",3)
		plug:SetAttribute("RockHits",0)
		cuts[plug] = {Frame=frame,Depth=3.66,Step=4/3,Layer=1,Hits=0}
		for i=-1,1 do
			part(plug,"LooseFracture",V(.08,2.2,.06),frame*CFrame.new(i*1.4,i*.7,-.379)
				*CFrame.Angles(0,0,.37-i*.17),C(43,46,50),Enum.Material.Slate,false)
		end
		return plug
	end
	local secret = seam(pocket,-36,-1)
	seam(shortcutA,36,1)

	local function shelf(parent,x,z,length,angle)
		local cf = CFrame.new(x,Ground,z)*CFrame.Angles(0,angle or 0,0)
		part(parent,"ShelfCollision",V(length,5.3,3.4),cf*CFrame.new(0,2.65,0),C(69,73,74),Metal).Transparency=1
		for _,y in {.28,2.03,3.72,5.19} do
			part(parent,"ShelfDeck",V(length,.24,3.4),cf*CFrame.new(0,y,0),C(81,83,81),Metal,false)
		end
		for _,side in {-1,1} do
			part(parent,"ShelfEnd",V(.29,5.2,3.35),cf*CFrame.new(side*(length*.5-.15),2.6,0),C(86,80,69),Metal,false)
		end
		for i=1,math.ceil(length/2.8) do
			local dx = -length*.43 + (i-.5)*length*.86/math.ceil(length/2.8)
			local shade = ({C(123,88,61),C(104,105,91),C(120,105,75)})[rng:NextInteger(1,3)]
			part(parent,"AbandonedStock",V(1.35,1,2.1),cf*CFrame.new(dx,2.66,.15),shade,Enum.Material.Cardboard,false)
		end
	end
	local sections = {{-82,-48},{-148,-94},{-189,-160}}
	for i,section in ipairs(sections) do
		local module = Instance.new("Folder")
		module.Name,module.Parent = ("AisleSection%d"):format(i),scene
		local x0,x1 = table.unpack(section)
		local mid = (x0+x1)/2
		for _,z in {-18,0,18} do
			if i==2 then
				shelf(module,(x0+mid)/2,z,(mid-x0)-4,0)
				shelf(module,(x1+mid)/2,z+(z==0 and shelfShift or -shelfShift),(x1-mid)-4,z==18 and .08 or -.06)
			else
				shelf(module,mid,z,x1-x0-3,z==18 and .045 or 0)
			end
		end
	end
	for _,z in {-26,26} do
		at(scene,"SlumpedCheckout",V(4,3.7,5),-196.5,1.85,z,C(101,92,80),Metal)
		at(scene,"CheckoutRegister",V(1.5,1.2,1.5),-196,4.3,z,C(48,48,51),Enum.Material.SmoothPlastic,false)
	end
	-- The outer route bypasses this collapsed aisle when its seam is open.
	part(scene,"CollapsedServiceCanopy",V(4.8,5.5,18),CFrame.new(-169,Ground+2.6,27)
		*CFrame.Angles(.08,.10,.15),C(100,83,72),Enum.Material.Concrete)
	at(scene,"ChestBase",V(3.5,1.4,2),pocket-2,.7,-49,C(106,74,45),Enum.Material.WoodPlanks)
	at(scene,"OpenChestLid",V(3.6,1.3,.18),pocket-2,1.92,-49.9,C(130,96,58),Enum.Material.WoodPlanks,false)

	local function limb(a,b,width,height,collision)
		local wood = part(scene,"FallenTree",V((a-b).Magnitude,width,height),CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0),
			C(89,64,43),Enum.Material.Wood,collision)
		wood.Shape=Enum.PartType.Cylinder
	end
	local base = V(-118,Ground+9,-34)
	local fall = V(-110,Ground+1.7,-12)
	limb(base,fall,3.6,3.9,true)
	limb(V(-122,Ground+13,-36),base,4.5,4.7,true)
	for _,delta in {V(6,-.8,-5),V(-5,-1,3),V(5,.6,-2),V(-8,-.9,-3)} do
		limb(fall,fall+delta,1.25,1.35,false)
	end
	local function ceiling(x0,x1,z0,z1)
		return at(scene,"ConcreteCeilingBay",V(x1-x0,.8,z1-z0),(x0+x1)/2,14,(z0+z1)/2,
			C(121,111,99),Enum.Material.Concrete)
	end
	ceiling(-104,-42,-36,36)
	ceiling(-199,-148,-36,36)
	local collapse = hazards.Collapse
	collapse.Panel = around({-148,-104,-7,36},collapse,ceiling)
	collapse.Panel.Name,collapse.Panel.Parent = "UnstableCeiling",collapse.Model
	-- The collapse is left open to the enclosed, irregular bedrock above.
	for _,x in {-125,-117,-108} do
		part(scene,"BrokenCeilingEdge",V(8,1.1,5),CFrame.new(x,Ground+13.5,-7)*CFrame.Angles(.12,0,.05),
			C(112,101,89),Enum.Material.Concrete)
	end
	local function fixture(x,y,z,on,tilt)
		local frame = CFrame.new(x,Ground+y,z)*CFrame.Angles(0,0,tilt or 0)
		local body = part(scene,on and "WorkingFluorescent" or "DeadFluorescent",V(5.8,.36,1.35),frame,C(67,68,69),Metal,false)
		part(body,"Tube",V(5.2,.13,.64),frame*CFrame.new(0,-.22,0),on and C(242,228,204) or C(122,120,114),
			on and Enum.Material.Neon or Enum.Material.SmoothPlastic,false)
		if on then
			local light = Instance.new("SurfaceLight")
			light.Face,light.Range,light.Angle = Enum.NormalId.Bottom,21,145
			light.Color,light.Brightness,light.Shadows = C(238,225,206),1.45,true
			light.Parent = body
		end
	end
	fixture(-47,12.8,0,true)
	fixture(-88,13,-8,true)
	fixture(-121,12.5,-12,false,.21)
	fixture(-151,13,7,rng:NextInteger(1,2)==1)
	fixture(-194,13,3,true)
	fixture(pocket+1,10,-47,true)
	for _,x in {-87,-154} do
		at(scene,"JunctionBeam",V(1.1,1.1,72),x,13.02,0,C(117,107,91),Enum.Material.Concrete)
	end
	scene.Parent = world
	local coins = {{Position=V(pocket-2.9,Ground+1.58,-49.14),Amount=3,Gate=secret}}
	for _,x in {-136,-126} do
		table.insert(coins,{WallOrigin=V(x,Ground+4.2,-26),WallDirection=V(0,0,-15),Amount=1})
	end
	return {
		BurrowChase = true,
		Hazards = hazards,
		Coins = coins,
		Finds = {
			{Kind="Receipt",Position=V(pocket-2,Ground+1.4,-49)},
			{Kind="BurrowRelic",Position=V(-221,Ground,2),WakesDigger=true},
		},
		Mine = {WallCuts=cuts,Layers={},Signal=secret},
		Patrol = {V(-217,Ground,-6)},
		InitialFacing = V(1,0,0),
		CanPursue = function(position)
			return position.Y>=Ground-3 and position.Y<Ground+20
		end,
		SearchAisles = true,
	}
end

return Rootfall

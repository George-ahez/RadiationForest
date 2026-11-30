local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Excavator = {}
local V = Vector3.new
local yellow = Color3.fromRGB(214,150,36)
local ochre = Color3.fromRGB(168,110,29)
local steel = Color3.fromRGB(75,76,75)
local tread = Color3.fromRGB(43,43,43)
local glass = Color3.fromRGB(40,49,54)
local cream = Color3.fromRGB(193,187,170)
local metal = Enum.Material.Metal
local turn = CFrame.Angles(0,math.pi/2,0)

function Excavator.BuildShell(piece, origin)
	-- The bit points toward +Z, so the vehicle's right side is -X.
	local function plate(name,s,p,c,rotation)
		return piece(name,s,p,c,metal,false,rotation)
	end
	local function solid(name,s,p,c)
		return piece(name,s,p,c,metal)
	end
	local function disk(name,center,thickness,diameter,color,rotation)
		local part = plate(name,V(thickness,diameter,diameter),center,color,rotation)
		part.Shape = Enum.PartType.Cylinder
	end

	solid("LeftHull",V(1,13,42),V(16,10.3,3),yellow)
	solid("AftHull",V(33,13,1),V(0,10.3,-18),yellow)
	plate("CabinWallLiner",V(.14,12.6,41),V(15.42,10.3,3),cream)
	plate("AftWallLiner",V(31,12.6,.14),V(0,10.3,-17.42),cream)
	solid("FrontBulkhead",V(33,13,1),V(0,10.3,24),cream)
	solid("ExcavatorRoof",V(34,1,43),V(0,17.3,3),yellow)
	local ceilingPanel = Color3.fromRGB(126,131,125)
	for i=0,4 do
		local z=-13.35+i*8.16
		plate("CabinCeilingPanel",V(30.9,.2,8.08),V(0,16.72,z),ceilingPanel)
		if i<4 then
			plate("CeilingCrossmember",V(31,.26,.36),V(0,16.54,z+4.08),steel)
		end
	end
	for _,x in {-15.2,15.2} do
		plate("CeilingEdgeChannel",V(.53,.28,40.9),V(x,16.55,3),steel)
	end
	for _, z in {-13,16} do
		local length = z < 0 and 11 or 16
		solid("RightHullPanel",V(1,13,length),V(-16,10.3,z),yellow)
	end
	solid("DoorHeader",V(1.5,3.15,16.6),V(-16.15,15.25,0),ochre)
	plate("DoorTrack",V(.65,.34,33),V(-17.05,13.76,0),steel)
	plate("Threshold",V(1.35,.17,15.2),V(-16,3.79,0),steel)
	plate("BoardingLight",V(.27,.66,3.5),V(-17,14.2,0),Color3.fromRGB(255,183,62)).Material=Enum.Material.Neon

	plate("ArmorLowerSkirt",V(34,2.5,45),V(0,2.14,3),ochre)
	solid("BitHousing",V(29,12,10),V(0,8.9,29),yellow)
	plate("CutterCollar",V(27,10,1.4),V(0,8.9,34.3),steel)
	for i = 0,18 do
		local diameter = 17-(i/18)*16.3
		disk("TaperedDrill",V(0,8.9,35.05+i*.95),1,diameter,steel,turn)
		if i%4==0 then disk("CutterFlight",V(0,8.9,35.55+i*.95),.41,diameter+1.05,tread,turn) end
	end
	plate("DriverBrow",V(25,4,12),V(0,18.7,14),yellow)
	for _, x in {-7,0,7} do
		plate("ObservationGlass",V(6.3,2.8,.32),V(x,18.73,20.05),glass,CFrame.Angles(-.16,0,0))
	end
	plate("VentHousing",V(10,1.9,5),V(0,18.8,-11),steel)
	for i = 1,3 do
		plate("VentSlot",V(7.6,.26,.15),V(0,18+i*.4,-13.55),tread)
	end

	for _, side in {-1,1} do
		local x = side*15.1
		plate("TrackBelt",V(4.05,5.9,45),V(x,-.64,5),tread)
		for i = -8,10 do
			local z = i*2.38+2
			for _, y in {-3.35,2.08} do plate("Grouser",V(4.7,.66,2.13),V(x,y,z),steel) end
		end
		for _, z in {-17.7,27.7} do disk("TrackEnd",V(x,-.65,z),4.2,5.9,tread) end
		for _, z in {-13,-4,5,14,23} do
			disk("TrackHub",V(side*17.3,-.66,z),.42,3.6,ochre)
		end
	end

	local bottom, top = V(-36,-3.62,0), V(-15.85,3.8,0)
	local rampFrame = CFrame.lookAt((bottom+top)*.5,top)
	local length = (bottom-top).Magnitude
	local ramp = solid("RightBoardingRamp",V(14.6,.55,length),V(0,0,0),steel)
	ramp.Material = Enum.Material.DiamondPlate
	ramp.CFrame = origin*rampFrame*CFrame.new(0,-.275,0)
	for _, side in {-1,1} do
		local strip = plate("RampSafetyTrim",V(.53,.13,length),V(0,0,0),yellow)
		strip.CFrame = origin*rampFrame*CFrame.new(side*7,.045,0)
	end
	for i = 1,9 do
		local bar = plate("RampRib",V(12.8,.11,.23),V(0,0,0),tread)
		bar.CFrame = origin*rampFrame*CFrame.new(0,.053,(i/10-.5)*length)
	end
	local bench = solid("CrewBench",V(3.9,.55,17.2),V(12.65,5.22,12.5),steel)
	bench.Material = Enum.Material.Metal
	for i=1,4 do
		local z = 5.95+i*2.53
		plate("SeatPad",V(3.5,.34,2.35),V(12.6,5.65,z),tread)
		plate("BackPad",V(.36,2.1,2.35),V(14,6.75,z),tread)
	end
end

function Excavator.BuildDoors(model, piece, origin, config, options, bind)
	local open, moving = options.DoorOpen ~= false, false
	local leaves = {}
	for _, side in {-1,1} do
		local leaf = piece("RightSlidingDoor",V(.65,9.85,7.55),V(-17.08,8.76,side*3.76),steel,metal)
		local shut = leaf.CFrame
		local parked = shut + origin:VectorToWorldSpace(V(0,0,side*7.7))
		leaf.CFrame = open and parked or shut
		leaf.CanCollide = not open
		table.insert(leaves,{Leaf=leaf,Shut=shut,Parked=parked})
	end
	local function occupied()
		for _, player in Players:GetPlayers() do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local localPos = origin:PointToObjectSpace(root.Position)
				if math.abs(localPos.X+16.9)<2.6 and math.abs(localPos.Z)<8.2 and localPos.Y>1 and localPos.Y<14 then
					return true
				end
			end
		end
		return false
	end
	model:SetAttribute("DoorOpen",open)
	model:SetAttribute("DoorMoving",false)
	local function setDoor(wantOpen, player)
		if moving or wantOpen==open or not model.Parent then return end
		if not wantOpen and occupied() then
			if player and options.Notify then options.Notify(player,"Clear the excavator doorway first.") end
			return
		end
		moving = true
		model:SetAttribute("DoorMoving",true)
		local duration = config.CabinDoorSeconds or 1.2
		for _, entry in leaves do
			entry.Leaf.CanCollide = false
			TweenService:Create(entry.Leaf,TweenInfo.new(duration,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),
				{CFrame = wantOpen and entry.Parked or entry.Shut}):Play()
		end
		task.delay(duration,function()
			if not model.Parent then return end
			open,moving = wantOpen,false
			model:SetAttribute("DoorMoving",false)
			model:SetAttribute("DoorOpen",open)
			if not open and occupied() then setDoor(true);return end
			for _, entry in leaves do entry.Leaf.CanCollide = not open end
		end)
	end
	for _, spec in {{"InsideDoorButton",-15.2},{"OutsideDoorButton",-17.2}} do
		local button=piece(spec[1],V(.42,1.45,1.45),V(spec[2],7,8.5),Color3.fromRGB(181,37,35),metal,false)
		bind(button,"Open / Close","Excavator side doors",Enum.KeyCode.E,function(player) setDoor(not open,player) end)
	end
	return setDoor
end

return Excavator
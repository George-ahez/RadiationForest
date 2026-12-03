-- Stationary expedition truck with imported shell, upper deck and animated rear hatch.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Truck = {}

-- Separate, idempotent attachment for the future purchasable truck upgrade.
-- Currently enabled for every expedition; no purchase or saved ownership yet.
function Truck.AddExteriorLights(model, config, origin)
	origin = origin or CFrame.identity
	local previous = model:FindFirstChild("ExteriorLightBars")
	if previous then previous:Destroy() end
	local settings = config.TruckExteriorLights or {}
	local enabled = settings.Enabled ~= false
	local assembly = Instance.new("Folder")
	assembly.Name = "ExteriorLightBars"
	assembly:SetAttribute("UpgradeId", "TruckExteriorLights")
	assembly:SetAttribute("Enabled", enabled)
	local color = settings.Color or Color3.fromRGB(237, 245, 255)
	for _, side in ipairs({-1, 1}) do
		for index, z in ipairs({-11, 0, 11}) do
			local base = origin * CFrame.new(side * 16.75, 23.4, z)
				* CFrame.Angles(0, 0, math.rad(-side * 20))
			local housing = Instance.new("Part")
			housing.Name = (side < 0 and "Left" or "Right") .. "BarHousing" .. index
			housing.Size, housing.CFrame = Vector3.new(0.55, 1, 8.2), base
			housing.Color, housing.Material = Color3.fromRGB(38, 47, 49), Enum.Material.Metal
			housing.Anchored, housing.CanCollide, housing.CanTouch, housing.CanQuery = true, false, false, false
			housing.Parent = assembly
			local lens = Instance.new("Part")
			lens.Name = (side < 0 and "Left" or "Right") .. "LightBar" .. index
			lens.Size, lens.CFrame = Vector3.new(0.12, 0.58, 7.5), base * CFrame.new(side * 0.32, 0, 0)
			lens.Color = enabled and color or Color3.fromRGB(91, 104, 111)
			lens.Material = enabled and Enum.Material.Neon or Enum.Material.SmoothPlastic
			lens.Anchored, lens.CanCollide, lens.CanTouch, lens.CanQuery = true, false, false, false
			lens.CastShadow, lens.Parent = false, assembly
			local light = Instance.new("SurfaceLight")
			light.Name, light.Face = "ExteriorAreaLight", side < 0 and Enum.NormalId.Left or Enum.NormalId.Right
			light.Color, light.Brightness = color, settings.Brightness or 1.8
			light.Range, light.Angle = settings.Range or 32, 125
			light.Shadows, light.Enabled, light.Parent = true, enabled, lens
		end
	end
	assembly.Parent = model
	return assembly
end

-- Shared wayfinding for every generated truck; attaching again replaces only the signs.
function Truck.AddSupplyWayfinding(model, config, origin)
	Truck.AddVendingMachine(model,origin)
	origin = origin or CFrame.identity
	local old = model:FindFirstChild("SupplyWayfinding")
	if old then old:Destroy() end
	local folder = Instance.new("Folder")
	folder.Name = "SupplyWayfinding"
	local function sign(name, position, size, text)
		local board = Instance.new("Part")
		board.Name, board.Size, board.CFrame = name, size, origin * CFrame.new(position)
		if name=="SupplyDirectionSign"then board.CFrame=board.CFrame*CFrame.Angles(0,-math.pi/2,0)end
  board.Anchored, board.CanCollide, board.CanTouch, board.CanQuery = true, false, false, false
		board.CastShadow, board.Color, board.Material = false, Color3.fromRGB(27, 48, 43), Enum.Material.SmoothPlastic
		local gui = Instance.new("SurfaceGui")
		gui.Name, gui.Face, gui.SizingMode = "SupplySign", Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud, gui.LightInfluence, gui.MaxDistance = 45, 0, 65
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size, label.Position = UDim2.fromScale(.92,.84), UDim2.fromScale(.04,.08)
		label.BackgroundTransparency, label.TextColor3 = 1, Color3.fromRGB(181, 255, 211)
		label.Font, label.TextScaled, label.TextWrapped = Enum.Font.GothamBold, true, true
		label.Text, label.Parent = text, gui
		board.Parent = folder
	end
	sign("SupplyDirectionSign", Vector3.new(-15.35, 11.4, 9), Vector3.new(6.8, 1.6, .12), "VENDING MACHINE\nEXPEDITION SUPPLIES")
 sign("UpperDeckSign", Vector3.new(11.2, 13.1, 3.4), Vector3.new(3.6, 1.2, .12), "UPPER DECK")
	sign("VendingHeader", Vector3.new(-9, 13.6, 19.9), Vector3.new(9, 1.2, .12), "VENDING · BLOPS")
	folder.Parent = model
	return folder
end

-- The three independent purchase callbacks share one lower-deck cabinet.
function Truck.AddFlareVending(model,config,origin,onPurchase)
 origin=origin or CFrame.identity
 local old=model:FindFirstChild("PurchaseFlareButton");if old then old:Destroy()end
 local p=Instance.new("Part");p.Name="PurchaseFlareButton";p.Size=Vector3.new(8.6,1.6,.3)
 p.CFrame=origin*CFrame.new(-9,7.8,19.9);p.Color=Color3.fromRGB(187,74,42)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.Parent=model
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=45;gui.LightInfluence=0;gui.Parent=p
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.TextScaled=true;text.TextWrapped=true;text.Font=Enum.Font.GothamBold;text.TextColor3=Color3.fromRGB(255,242,225)
 text.Text=("FLARE GUN · %d FLARES\n%d BLOPS"):format(config.FlareGun.Shots,config.FlareGun.Price);text.Parent=gui
 local prompt=Instance.new("ProximityPrompt");prompt.Name="BuyFlareGunPrompt";prompt.ActionText="Buy Flare Gun";prompt.ObjectText=("%d Blops / %d flares"):format(config.FlareGun.Price,config.FlareGun.Shots)
 prompt.KeyboardKeyCode=Enum.KeyCode.F;prompt.GamepadKeyCode=Enum.KeyCode.ButtonY;prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton;prompt.HoldDuration=0;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=true;prompt.ClickablePrompt=true;prompt.Enabled=onPurchase~=nil;prompt.Parent=p
 if onPurchase then
  prompt.Triggered:Connect(function(player)onPurchase(player,p)end)
  local click=Instance.new("ClickDetector");click.MaxActivationDistance=10;click.Parent=p;click.MouseClick:Connect(function(player)onPurchase(player,p)end)
 end
 return p
end

function Truck.AddBatVending(model,config,origin,onPurchase)
 local old=model:FindFirstChild("PurchaseBatButton");if old then old:Destroy()end
 local housing=model:FindFirstChild("BatVendingHousing");if housing then housing:Destroy()end
 local p=Instance.new("Part");p.Name="PurchaseBatButton";p.Size=Vector3.new(8.6,1.6,.3)
 p.CFrame=(origin or CFrame.identity)*CFrame.new(-9,5.7,19.9);p.Color=Color3.fromRGB(121,88,51)
 p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.Parent=model
 local gui=Instance.new("SurfaceGui");gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=45;gui.LightInfluence=0;gui.Parent=p
 local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.TextScaled=true;text.Font=Enum.Font.GothamBold;text.TextColor3=Color3.fromRGB(255,242,225);text.Text="BASEBALL BAT\n1 BLOP";text.Parent=gui
 local prompt=Instance.new("ProximityPrompt");prompt.Name="BuyBaseballBat";prompt.ActionText="Buy Baseball Bat";prompt.ObjectText="1 Blop / drive off mimics";prompt.KeyboardKeyCode=Enum.KeyCode.R;prompt.GamepadKeyCode=Enum.KeyCode.ButtonB;prompt.Exclusivity=Enum.ProximityPromptExclusivity.OnePerButton;prompt.HoldDuration=0;prompt.MaxActivationDistance=10;prompt.RequiresLineOfSight=true;prompt.ClickablePrompt=true;prompt.Enabled=onPurchase~=nil;prompt.Parent=p
 if onPurchase then prompt.Triggered:Connect(function(ply)onPurchase(ply,p)end);local click=Instance.new("ClickDetector");click.MaxActivationDistance=10;click.Parent=p;click.MouseClick:Connect(function(ply)onPurchase(ply,p)end)end
 return p
end

function Truck.AddVendingMachine(model,origin)
 local template=game:GetService("ServerStorage"):FindFirstChild("WastelandVendingTemplate")
 if not template or not template:IsA("Model")then return false end
 origin=origin or CFrame.identity
 local visual=template:Clone();visual.Name="WastelandVendingMachine"
 local _,size=visual:GetBoundingBox()
 visual:ScaleTo(visual:GetScale()*9/size.Y)
 local box;box,size=visual:GetBoundingBox()
 local target=origin*CFrame.new(-9,3.8+size.Y*.5,23.2-size.Z*.5)
 visual:PivotTo(target*box:ToObjectSpace(visual:GetPivot()))
 for _,d in ipairs(visual:GetDescendants())do
  if d:IsA("BasePart")then d.Anchored=true;d.CanCollide=false;d.CanTouch=false;d.CanQuery=false
  elseif d:IsA("LuaSourceContainer")then d:Destroy()end
 end
 for _,name in ipairs({"WastelandVendingMachine","SupplyMachine","VendingHeaderLight","VendingCollectionTray","PurchaseButton","PurchaseBatButton","PurchaseFlareButton","VendingHeader"})do
  local old=model:FindFirstChild(name);if old then old:Destroy()end
 end
 local header=model:FindFirstChild("VendingHeader",true);if header then header:Destroy()end
 visual.Parent=model
 local collider=Instance.new("Part");collider.Name="SupplyMachine";collider.Size=Vector3.new(size.X-.15,size.Y-.1,size.Z-.15)
 collider.CFrame=target;collider.Transparency=1;collider.Anchored=true;collider.CanCollide=true;collider.CanTouch=false;collider.Parent=model
 local access=Instance.new("Part");access.Name="PurchaseFlareButton";access.Size=Vector3.new(1,1,.1)
 access.CFrame=origin*CFrame.new(-9,7.8,23.2-size.Z-.35)
 access.Transparency=1;access.Anchored=true;access.CanCollide=false;access.CanTouch=false;access.CanQuery=false;access.Parent=model
 model:SetAttribute("VendingDesign","MeshyWastelandSupplies")
 return true
end


function Truck.AttachVisuals(model,origin,door)
 local storage=game:GetService("ServerStorage")
 local template=storage:FindFirstChild("ExpeditionTruckVisualTemplate")
 local hatchTemplate=storage:FindFirstChild("ExpeditionTruckHatchTemplate")
 assert(template and hatchTemplate,"Complete truck templates are missing")
 local visual=template:Clone();visual.Name="TruckVisual";visual:PivotTo(origin);visual.Parent=model
 local hidden={Floor=true,Chassis=true,LeftWall=true,RightWall=true,CabPartition=true,Roof=true,RearDoorPost=true,UpperSideWindow=true,Wheel=true,WheelHub=true,RearMarker=true,DriverCab=true,CabRoof=true,Windshield=true,FrontBumper=true,CabSideWindow=true,Headlamp=true,UpperFloorLeft=true,UpperFloorRight=true,UpperFloorBack=true,UpperFloorFrontLip=true,LadderRail=true,LadderRung=true,MezzanineRail=true,RailPost=true,UpwardDoor=true,BeaconMast=true,CabinReturnBeacon=true}
 for _,p in ipairs(model:GetChildren())do
  if p:IsA("BasePart")and hidden[p.Name]then
   p.Transparency=1
   if p.Name=="Wheel"or p.Name=="DriverCab"or p.Name=="CabRoof"or p.Name=="FrontBumper"or p.Name=="MezzanineRail"or p.Name=="RailPost"then p.CanCollide=false end
   if p.Name=="RearDoorPost"then p.Size=Vector3.new(1.7,21.6,1);local at=origin:PointToObjectSpace(p.Position);p.CFrame=origin*CFrame.new(at.X<0 and -15.2 or 15.2,14.6,-18.1)end
  end
 end
 -- Hidden guard colliders follow the visible rails without spanning the ladder opening.
 local function guard(name,size,at)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=origin*CFrame.new(at);p.Transparency=1;p.Anchored=true;p.CanCollide=true;p.CanTouch=false;p.Parent=model
 end
 guard("UpperDeckHatchCover",Vector3.new(5.05,.22,6.35),Vector3.new(10.8,15.99,9.65))
 guard("UpperRailLeft",Vector3.new(.35,3.3,19.1),Vector3.new(-15.35,17.7,13.85))
 guard("UpperRailRight",Vector3.new(.35,3.3,19.1),Vector3.new(15.35,17.7,13.85))
 guard("UpperRailRearLeft",Vector3.new(24,.35,.4),Vector3.new(-3.4,18.7,4.15))
 guard("UpperRailRearRight",Vector3.new(2.2,.35,.4),Vector3.new(14.3,18.7,4.15))
 -- Cab exterior blocks walking through its visual shell; compartment partition remains separate.
 guard("CabExteriorCollision",Vector3.new(31,14,21.5),Vector3.new(0,6.8,35.6))
 local lights=model:FindFirstChild("ExteriorLightBars")
 if lights then for _,p in ipairs(lights:GetDescendants())do if p:IsA("BasePart")then
  p.Transparency=1;local at=origin:PointToObjectSpace(p.Position);p.CFrame=origin*CFrame.new(at.X<0 and -22.2 or 22.2,at.Y,at.Z)*origin:ToObjectSpace(p.CFrame).Rotation
 end end end
 local hatch=hatchTemplate:Clone();hatch.Name="RearHatchVisual"
 local closed=origin*CFrame.new(0,14.4,-18.55)
 local offset=closed:ToObjectSpace(origin)
 hatch:PivotTo(door.CFrame*offset);hatch.Parent=model
 return hatch,offset
end

-- A narrow loading lane shares the rear stairs without replacing the walking treads.
function Truck.AddCartRamp(model,origin)
 origin=origin or model:GetAttribute("TruckOrigin")or CFrame.identity
 local previous=model:FindFirstChild("CartLoadingRamp");if previous then previous:Destroy()end
 local floor=model:FindFirstChild("Floor");if not floor then return end
 local floorTop=origin:PointToObjectSpace(floor.Position).Y+floor.Size.Y*.5
 local x,startZ,endZ=5.8,-36,-21.45
 local outside=origin:PointToWorldSpace(Vector3.new(x,0,startZ))
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={model};params.RespectCanCollide=true
 local hit=workspace:Raycast(Vector3.new(outside.X,floor.Position.Y+6,outside.Z),Vector3.new(0,-80,0),params)
 local groundY=hit and hit.Position.Y or origin.Position.Y-3.68
 local a=Vector3.new(outside.X,groundY+.055,outside.Z)
 local b=origin:PointToWorldSpace(Vector3.new(x,floorTop+.025,endZ))
 local root=Instance.new("Model");root.Name="CartLoadingRamp";root:SetAttribute("CartSupportSurface",true)
 local function piece(name,size,cf,color,collide)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color
  p.Material=Enum.Material.DiamondPlate;p.Anchored=true;p.CanCollide=collide;p.CanQuery=collide;p.CanTouch=false
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=root;return p
 end
 local frame=CFrame.lookAt((a+b)*.5,b)
 piece("CartRampSlope",Vector3.new(5.5,.22,(b-a).Magnitude),frame-frame.UpVector*.11,Color3.fromRGB(69,79,81),true)
 local deckEnd=-17.45
 piece("CartRampLanding",Vector3.new(5.5,.22,deckEnd-endZ+.18),
  origin*CFrame.new(x,floorTop+.055-.11,(endZ+deckEnd)*.5),Color3.fromRGB(69,79,81),true)
 for _,side in ipairs({-1,1})do
  piece("RampEdgeStripe",Vector3.new(.14,.012,(b-a).Magnitude-.15),frame*CFrame.new(side*2.52,.009,0),Color3.fromRGB(177,154,68),false)
 end
 root:SetAttribute("StartPoint",a);root:SetAttribute("EndPoint",b);root:SetAttribute("LaneWidth",5.5)
 root.Parent=model;model:SetAttribute("CartAccess","RearLoadingRamp")
 return root
end

function Truck.AddRearSteps(model,origin)
 origin=origin or model:GetAttribute("TruckOrigin")or CFrame.identity
 local template=game:GetService("ServerStorage"):FindFirstChild("TruckRearStepsTemplate")
 assert(template,"Rear truck steps template is missing")
 for _,p in ipairs(model:GetChildren())do
  if p.Name=="RearEntrySteps"or p.Name:match("^EntryStep%d+$")then p:Destroy()end
 end
 local assembly=Instance.new("Model");assembly.Name="RearEntrySteps"
 local visual=template:Clone();visual.Name="StairVisual";visual:PivotTo(origin);visual.Parent=assembly
 local sy=(7.48-.95)/(.1745+.18)
 local verticalOffset=3.8-.1745*sy
 local depthScale,depthOffset=13.5,-24.453
 local bands={
  {-.473,-.334,-.1795},{-.334,-.207,-.1135},{-.207,-.079,-.0398},
  {-.079,.076,.0313},{.076,.228,.0971},{.228,.478,.1745},
 }
 local previous
 for i,band in ipairs(bands)do
  local top=verticalOffset+band[3]*sy
  local height=previous and top-previous+.12 or .40
  local depth=(band[2]-band[1])*depthScale+.04
  local z=(band[1]+band[2])*.5*depthScale+depthOffset
  if i==6 then depth+=.15;z+=.075 end
  local p=Instance.new("Part");p.Name="EntryStep"..i
  p.Size=Vector3.new(19.5,height,depth);p.CFrame=origin*CFrame.new(0,top-height*.5,z)
  p.Transparency=1;p.Anchored=true;p.CanCollide=true;p.CanTouch=false;p.CanQuery=true
  p:SetAttribute("WalkingSurface",true);p.Parent=assembly
  previous=top
 end
 assembly:SetAttribute("StepCount",6);assembly:SetAttribute("Suspended",true)
 assembly:SetAttribute("BottomClearance",.41);assembly.Parent=model
 model:SetAttribute("RearStepsDesign","MeshySuspendedSixStep")
 Truck.AddCartRamp(model,origin)
 return assembly
end

function Truck.Build(parent, config, options)
	options = options or {}
	local excavator = options.Excavator and require(script.Parent.ExcavatorPrototype)
	local groundOrigin = options.Origin or CFrame.identity
 local origin = groundOrigin * CFrame.new(0,3.68,0)
	local model = Instance.new("Model")
	-- Retain the internal name used by existing egg banking and safe-spawn code.
	model.Name = options.Name or "SafeCabin"
	model:SetAttribute("BaseType", excavator and "ExcavatorPrototype" or "ExpeditionTruck")
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model:SetAttribute("DesignVersion", "SteelSentinel_v6_SuspendedSteps")
 model:SetAttribute("TruckOrigin",origin)
 model:SetAttribute("InteriorLength",42)
	model:SetAttribute("MonsterSafeZone", config.TruckSafeZoneEnabled == true)
	model:SetAttribute("PartyCapacity", 4)
	local colors = {
		armor = Color3.fromRGB(91, 105, 99), frame = Color3.fromRGB(44, 53, 54),
		floor = Color3.fromRGB(99, 108, 108), rubber = Color3.fromRGB(25, 29, 30),
		glass = Color3.fromRGB(39, 70, 83), cyan = Color3.fromRGB(125, 220, 255),
		green = Color3.fromRGB(43, 164, 87), red = Color3.fromRGB(204, 43, 47),
		light = Color3.fromRGB(247, 238, 209),
	}
	local function piece(name, size, position, color, material, collide, rotation)
		local p = Instance.new("Part")
		p.Name, p.Size = name, size
		p.CFrame = origin * CFrame.new(position) * (rotation or CFrame.identity)
		p.Color, p.Material = color or colors.armor, material or Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanTouch = true, collide ~= false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end
	local function surface(p, name, face)
		local gui = Instance.new("SurfaceGui")
		gui.Name, gui.Face = name, face
		gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, 45
		gui.LightInfluence, gui.AlwaysOnTop, gui.MaxDistance = 0, false, 80
		gui.Parent = p
		return gui
	end
	local function label(p, name, text, face, color)
		local gui = surface(p, name .. "Gui", face)
		local t = Instance.new(name == "EmergencyEvacLabel" and "TextButton" or "TextLabel")
		t.Name, t.Size, t.BackgroundTransparency = name, UDim2.fromScale(1, 1), 1
		t.Font, t.TextColor3, t.TextScaled, t.TextWrapped = Enum.Font.GothamBold, color or colors.light, true, true
		t.Text, t.Parent = text, gui
		if t:IsA("TextButton") then t.Active, t.AutoButtonColor, gui.Active = true, false, true end
		return t
	end
	local function bind(p, action, object, key, callback)
		if options.DisplayOnly then return end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name, prompt.ActionText, prompt.ObjectText = action:gsub("%s", "") .. "Prompt", action, object
		prompt.KeyboardKeyCode = key or Enum.KeyCode.E
		prompt.GamepadKeyCode = action == "Emergency Evac" and Enum.KeyCode.ButtonY or Enum.KeyCode.ButtonX
		prompt.HoldDuration, prompt.MaxActivationDistance = 0, 10
		prompt.RequiresLineOfSight, prompt.ClickablePrompt = action ~= "Emergency Evac", true
		prompt.Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton
		prompt.Parent = p
		local lastUse = {}
		local function use(player)
			if not options.CanUse or not options.CanUse(player, p, 12) or not callback then return end
			local now = os.clock()
			if now - (lastUse[player.UserId] or -math.huge) < 0.5 then return end
			lastUse[player.UserId] = now
			callback(player, p)
		end
		prompt.Triggered:Connect(use)
		if action == "Emergency Evac" then
			-- Direct surface-button input shares the prompt's authoritative guards.
			local activate = Instance.new("RemoteEvent")
			activate.Name, activate.Parent = "EvacuateRequest", p
			activate.OnServerEvent:Connect(use)
		end
		local click = Instance.new("ClickDetector")
		click.MaxActivationDistance, click.Parent = 10, p
		click.MouseClick:Connect(use)
  return prompt
	end

	-- Same 32-stud width; six extra studs of length toward the cab for supplies.
	local floor = piece("Floor", Vector3.new(32, 1, 42), Vector3.new(0, 3.3, 3), colors.floor)
	floor:SetAttribute("InteriorHeight", excavator and 13 or 22)
	floor:SetAttribute("SpawnSupportId", game:GetService("HttpService"):GenerateGUID(false))
	if excavator then
		-- The sliding doors and ramp are on the cabin's local -X side.
		floor:SetAttribute("SpawnFacing", origin:VectorToWorldSpace(Vector3.new(-1,0,0)))
	end
	model.PrimaryPart = floor
	if excavator then
		excavator.BuildShell(piece, origin)
	else
		-- A closed underbody keeps players outside the chassis; entry remains via the rear steps.
		local underbody = piece("UndercarriageBlocker",Vector3.new(42,6.73,64.5),Vector3.new(0,-.565,14.15),colors.frame)
		underbody.Transparency=1;underbody.CanTouch=false;underbody:SetAttribute("BlocksUnderTruck",true)

		piece("Chassis", Vector3.new(32, 1.1, 55), Vector3.new(0, 2.25, 9.5), colors.frame)
		piece("LeftWall", Vector3.new(0.8, 21.2, 42), Vector3.new(-16, 14.4, 3))
		piece("RightWall", Vector3.new(0.8, 21.2, 42), Vector3.new(16, 14.4, 3))
		piece("CabPartition", Vector3.new(32, 21.2, 0.8), Vector3.new(0, 14.4, 24))
		piece("Roof", Vector3.new(33, 0.8, 43), Vector3.new(0, 25.4, 3), colors.frame)
		for _, side in ipairs({-1, 1}) do
			piece("RearDoorPost", Vector3.new(4, 21.2, 0.9), Vector3.new(side * 14, 14.4, -18), colors.frame)
			piece("UpperSideWindow", Vector3.new(0.12, 2.4, 15), Vector3.new(side * 16.45, 21.2, 2), colors.glass, nil, false)
			for _, z in ipairs({-12, 10, 30}) do
				local wheel = piece("Wheel", Vector3.new(2.4, 6.6, 6.6), Vector3.new(side * 17.15, 3.3, z), colors.rubber)
				wheel.Shape = Enum.PartType.Cylinder
				local hub = piece("WheelHub", Vector3.new(0.2, 2.8, 2.8), Vector3.new(side * 18.4, 3.3, z), colors.floor, nil, false)
				hub.Shape = Enum.PartType.Cylinder
			end
			piece("RearMarker", Vector3.new(0.8, 2, 0.2), Vector3.new(side * 14.1, 8, -18.6), colors.red, Enum.Material.Neon, false)
		end
		piece("DriverCab", Vector3.new(30, 8, 11), Vector3.new(0, 7.8, 30), colors.armor)
		piece("CabRoof", Vector3.new(31, 0.8, 12), Vector3.new(0, 12.2, 30), colors.frame)
		piece("Windshield", Vector3.new(25, 3, 0.16), Vector3.new(0, 10, 35.6), colors.glass, nil, false)
		piece("FrontBumper", Vector3.new(33, 1.4, 1.5), Vector3.new(0, 3.4, 36.8), colors.frame)
		for _, side in ipairs({-1, 1}) do
			piece("CabSideWindow", Vector3.new(0.15, 2.7, 6), Vector3.new(side * 15.1, 10, 30), colors.glass, nil, false)
			piece("Headlamp", Vector3.new(3.5, 1.2, 0.2), Vector3.new(side * 10.8, 6, 35.7), colors.light, Enum.Material.Neon, false)
		end

		Truck.AddExteriorLights(model, config, origin)

		-- Imported suspended steps with six stable walking surfaces.
	 Truck.AddRearSteps(model,origin)
		-- A small mezzanine occupies the forward third; its ladder has a 6 x 5 opening.
		piece("UpperFloorLeft", Vector3.new(23.8, 0.8, 19.3), Vector3.new(-3.6, 15.65, 13.85), colors.floor)
		piece("UpperFloorRight", Vector3.new(2.2, 0.8, 19.3), Vector3.new(14.4, 15.65, 13.85), colors.floor)
		piece("UpperFloorBack", Vector3.new(5, 0.8, 10.7), Vector3.new(10.8, 15.65, 18.15), colors.floor)
		piece("UpperFloorFrontLip",Vector3.new(5,.8,2.3),Vector3.new(10.8,15.65,5.35),colors.floor)
	 local ladder = Instance.new("TrussPart")
		ladder.Name, ladder.Size = "UpperFloorLadder", Vector3.new(3.4, 16, 1.5)
		ladder.CFrame, ladder.Anchored, ladder.Color = origin * CFrame.new(11.25, 11.7, 3.65), true, colors.frame
		ladder.Transparency=1;ladder.CanTouch=true
	 ladder:SetAttribute("ClimbableUpperDeck",true);ladder.Parent=model
	 -- Native TrussPart supplies climbing; simple rails/rungs provide the visible ladder.
	 for _,x in ipairs({7.7,10.3})do
	  piece("LadderRail",Vector3.new(.24,13.8,.28),Vector3.new(x,10.7,6.95),colors.frame,Enum.Material.Metal,false)
	 end
	 for rung=0,12 do
	  piece("LadderRung",Vector3.new(2.6,.18,.36),Vector3.new(9,4.3+rung,6.95),colors.floor,Enum.Material.Metal,false)
	 end
		for _, y in ipairs({16.3, 18.2}) do
			piece("MezzanineRail", Vector3.new(21.5, 0.35, 0.35), Vector3.new(-5.25, y, 3.8), colors.frame)
			piece("MezzanineRail", Vector3.new(3.6, 0.35, 0.35), Vector3.new(14.2, y, 3.8), colors.frame)
		end
		for _, x in ipairs({-15.8, -5, 5.5, 12.4, 15.8}) do
			piece("RailPost", Vector3.new(0.35, 3.3, 0.35), Vector3.new(x, 16.8, 3.8), colors.frame)
		end
	end

	local lightPositions = excavator and {Vector3.new(0,16.65,-8),Vector3.new(0,16.65,12)}
		or {Vector3.new(0,24.85,-9),Vector3.new(-6,14.25,11),Vector3.new(0,24.85,11)}
	for _, position in ipairs(lightPositions) do
		local lamp = piece("InteriorLight", Vector3.new(7, 0.2, 2), position, colors.light, Enum.Material.Neon, false)
		local light = Instance.new("SurfaceLight")
		light.Face, light.Color, light.Brightness, light.Range, light.Angle = Enum.NormalId.Bottom, colors.light, 1.6, 22, 150
		light.Shadows, light.Parent = true, lamp
	end
	local navigation = piece("TruckNavigationArea", Vector3.new(60, 30, 84), Vector3.new(0, 13, 0), colors.frame, nil, false)
	navigation.Transparency, navigation.CanQuery = 1, false
	local modifier = Instance.new("PathfindingModifier"); modifier.Label = "TruckInterior"; modifier.Parent = navigation
	local trigger = piece("CabinEntryLootDeposit", excavator and Vector3.new(6,9,14) or Vector3.new(24,10,6),
		excavator and Vector3.new(-12.5,8.3,0) or Vector3.new(0,9,-14.5), colors.frame, nil, false)
	trigger.Transparency, trigger.CanTouch, trigger.CanQuery = 1, true, false

	-- Same live mission label as the console, projected onto a transparent panel.
	local screen = piece("ScreenDisplay_Center", Vector3.new(0.1, 6, 14), Vector3.new(15.35, 9.8, -3.5), colors.cyan, nil, false)
	screen.Transparency, screen.CanQuery = 1, false
	local gui = surface(screen, "ControlCenterScreenGui", Enum.NormalId.Left)
	local background = Instance.new("Frame")
	background.Name, background.Size = "ScreenBackground", UDim2.fromScale(1, 1)
	background.BackgroundColor3, background.BackgroundTransparency, background.BorderSizePixel = Color3.fromRGB(3, 12, 24), 0.88, 0
	background.Parent = gui
	local outline = Instance.new("UIStroke"); outline.Color, outline.Thickness, outline.Parent = colors.cyan, 2, background
	local missionLabel = Instance.new("TextLabel")
	missionLabel.Name, missionLabel.Position, missionLabel.Size = "MissionValueDisplay", UDim2.fromScale(0.06, 0.08), UDim2.fromScale(0.88, 0.84)
	missionLabel.BackgroundTransparency, missionLabel.TextColor3 = 1, colors.cyan
	missionLabel.Font, missionLabel.TextScaled, missionLabel.TextWrapped = Enum.Font.GothamBold, true, true
	missionLabel.TextXAlignment, missionLabel.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	missionLabel.Text = (config.LevelExtractionLootRequirement or 0) > 0
		and ("LOOT LEFT TO EXTRACT\n%d"):format(config.LevelExtractionLootRequirement)
		or "TRUCK REACTOR\nREFUEL TO DEPART"
	missionLabel.Parent = background
	local extractButton = piece("ExtractionButton", Vector3.new(0.45, 2, 5), Vector3.new(15, 5.4, -7.2), colors.green, nil, false)
	label(extractButton, "ExtractionLabel", "EXTRACT\nCONTINUE EXPEDITION", Enum.NormalId.Left)
	local evacButton = piece("EmergencyEvacButton", Vector3.new(0.45, 2, 5), Vector3.new(15, 5.4, 0.2), colors.red, nil, false)
	label(evacButton, "EmergencyEvacLabel", "EMERGENCY EVAC\nRETURN TO LOBBY", Enum.NormalId.Left)
	bind(extractButton, "Extract", "Mission objectives required", Enum.KeyCode.E, options.OnExtract)
	bind(evacButton, "Emergency Evac", "Everyone aboard / save eggs / return party", Enum.KeyCode.E, options.OnEvacuate)

	-- One visible cabinet on the lower deck, facing players as they walk in.
	piece("SupplyMachine",Vector3.new(10,8.2,3),Vector3.new(-9,7.9,21.7),colors.frame)
 piece("VendingHeaderLight",Vector3.new(9,.16,.16),Vector3.new(-9,11.9,20.02),colors.cyan,Enum.Material.Neon,false)
 piece("VendingCollectionTray",Vector3.new(9,.25,1),Vector3.new(-9,4.35,19.8),colors.floor,nil,false)
	local purchaseButton = piece("PurchaseButton", Vector3.new(8.6, 1.6, 0.3), Vector3.new(-9, 9.9, 19.9), colors.green, nil, false)
	label(purchaseButton, "SupplyLabel", ("GLOW STICK\n%d BLOPS"):format(config.GlowStickPrice or 2), Enum.NormalId.Front)
	-- The approach HUD handles purchases; this fallback is replaced by the imported cabinet below.
	Truck.AddFlareVending(model,config,origin,nil)
	Truck.AddBatVending(model,config,origin,nil)
	Truck.AddSupplyWayfinding(model, config, origin)

	if excavator then
		Truck.AddVendingMachine(model,origin)
		local setDoor = excavator.BuildDoors(model,piece,origin,config,options,bind)
		model:SetAttribute("GroundOrigin",groundOrigin)
		model.Parent = parent
		return {Model=model,DepositTrigger=trigger,ExtractButton=extractButton,EvacButton=evacButton,
			MissionLabel=missionLabel,SpawnPosition=origin:PointToWorldSpace(Vector3.new(0,7,-5)),SetDoorOpen=setDoor}
	end

	-- A single anchored hatch turns upward around its top edge.
	local hinge = origin * CFrame.new(0, 25, -18.55)
	local door = piece("UpwardDoor", Vector3.new(29.2, 21.2, 0.7), Vector3.new(0, 14.4, -18.55), colors.armor)
	local angle = Instance.new("NumberValue"); angle.Name, angle.Parent = "DoorAngle", door
	local doorOpen, moving = options.DoorOpen ~= false, false
 local audio=config.TruckDoorAudio or{}
 local function doorSound(name,id,volume,speed)
  local sound=Instance.new("Sound");sound.Name=name;sound.SoundId=id or"";sound.Volume=audio.Enabled==false and 0 or volume
  sound.PlaybackSpeed=speed or 1;sound.RollOffMode=Enum.RollOffMode.InverseTapered;sound.RollOffMinDistance=audio.MinDistance or 8;sound.RollOffMaxDistance=audio.MaxDistance or 90;sound.Parent=door;return sound
 end
 local hydraulicOpen=doorSound("HydraulicOpen",audio.OpenSoundId or"rbxassetid://18918646108",audio.MotorVolume or .45,1.25)
 local hydraulicClose=doorSound("HydraulicClose",audio.CloseSoundId or"rbxassetid://86683751602089",audio.MotorVolume or .45,1.25)
 local metalLatch=doorSound("MetalLatch",audio.LatchSoundId or"rbxassetid://7309106429",audio.LatchVolume or .55)
 task.spawn(function()pcall(function()game:GetService("ContentProvider"):PreloadAsync({hydraulicOpen,hydraulicClose,metalLatch})end)end)
	local hatchVisual, hatchOffset
 local function placeDoor()
  door.CFrame = hinge * CFrame.Angles(math.rad(angle.Value),0,0) * CFrame.new(0,-10.6,0)
  if hatchVisual then hatchVisual:PivotTo(door.CFrame*hatchOffset) end
 end
	angle.Value = doorOpen and 90 or 0; placeDoor()
	angle.Changed:Connect(placeDoor)
	model:SetAttribute("DoorOpen", doorOpen)
	local function doorwayOccupied()
		for _, player in ipairs(Players:GetPlayers()) do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local human = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if root and human and human.Health > 0 then
				local p = origin:PointToObjectSpace(root.Position)
				if math.abs(p.X) < 13 and math.abs(p.Z + 18.25) < 3.5 and p.Y > 3 and p.Y < 26 then return true end
			end
		end
		-- Do not close the hatch through a pursuing creature in the opening.
		for _, creature in ipairs(parent:GetChildren()) do
			if creature:IsA("Model") and creature:GetAttribute("HuntState") then
				local p = origin:PointToObjectSpace(creature:GetPivot().Position)
				if math.abs(p.X) < 14 and math.abs(p.Z + 18.25) < 5 and p.Y > -1 and p.Y < 26 then return true end
			end
		end
		return false
	end
	local controls={}
 local function updateControls()
  model:SetAttribute("DoorMoving",moving)
  for _,control in ipairs(controls)do control.Update(doorOpen,moving)end
 end
	local setDoor
	setDoor = function(open, player)
		if moving or not model.Parent or open==doorOpen then return end
		if not open and doorwayOccupied() then
			if player and options.Notify then options.Notify(player, "The doorway must be clear of players and creatures before closing it.") end
			return
		end
		moving, door.CanCollide = true, false
  updateControls()
  hydraulicOpen:Stop();hydraulicClose:Stop();metalLatch:Stop()
  local motor=open and hydraulicOpen or hydraulicClose;motor.TimePosition=0;motor:Play()
		local tween = TweenService:Create(angle, TweenInfo.new(config.CabinDoorSeconds or 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Value = open and 90 or 0})
		tween.Completed:Once(function(state)
   if not model.Parent then return end
   hydraulicOpen:Stop();hydraulicClose:Stop()
   if state~=Enum.PlaybackState.Completed then moving=false;door.CanCollide=true;updateControls();return end
			moving, doorOpen = false, open
			model:SetAttribute("DoorOpen", open)
   updateControls()
			if not open and doorwayOccupied() then setDoor(true)
   else door.CanCollide=true;if not open then metalLatch.TimePosition=0;metalLatch:Play()end end
		end)
		tween:Play()
	end
 for _,spec in ipairs({{"InsideDoorButton",-17.32,false},{"OutsideDoorButton",-18.88,true}})do
  local control=require(script.Parent.TruckDoorButton).Build(model,origin,spec[1],Vector3.new(15.2,7,spec[2]),spec[3])
  control.Prompt=bind(control.Button,"Open / Close","Truck hatch",Enum.KeyCode.E,function(player)
   control.Press()
   setDoor(not doorOpen,player)
  end)
  table.insert(controls,control)
 end
 updateControls()
	if config.CabinBeaconEnabled ~= false then
		piece("BeaconMast", Vector3.new(0.3, 2, 0.3), Vector3.new(0, 31.3, 0), colors.frame, nil, false)
		local lens = piece("CabinReturnBeacon", Vector3.new(1.3, 1.3, 1.3), Vector3.new(0, 32.9, 0), colors.cyan, Enum.Material.Neon, false)
		local light = Instance.new("PointLight"); light.Color, light.Range, light.Brightness, light.Parent = colors.cyan, 18, 1.2, lens
		local marker = Instance.new("BillboardGui")
		marker.Size, marker.AlwaysOnTop, marker.LightInfluence = UDim2.fromOffset(12, 12), false, 0
		marker.MaxDistance, marker.Parent = config.CabinBeaconMaxDistance or 900, lens
		local dot = Instance.new("Frame"); dot.Size, dot.BackgroundColor3, dot.BackgroundTransparency = UDim2.fromScale(1, 1), colors.cyan, 0.3
		dot.BorderSizePixel, dot.Parent = 0, marker
	end
 hatchVisual,hatchOffset=Truck.AttachVisuals(model,origin,door)
 placeDoor()
 model:SetAttribute("GroundOrigin",groundOrigin)
 model.Parent = parent
 return {Model = model, DepositTrigger = trigger, ExtractButton = extractButton, EvacButton = evacButton,
		MissionLabel = missionLabel, SpawnPosition = origin:PointToWorldSpace(Vector3.new(0, 7, -5)), SetDoorOpen = setDoor}
end

return Truck
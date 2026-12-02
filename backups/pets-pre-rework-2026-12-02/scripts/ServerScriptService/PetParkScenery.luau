-- An open social garden, rebuilt independently from the surrounding camp.
local Park={}
local wood=Color3.fromRGB(139,108,74)
local frame=Color3.fromRGB(48,68,62)
local teal=Color3.fromRGB(62,116,103)
local cream=Color3.fromRGB(242,233,204)
function Park.Build(hub,offset)
 offset=offset or Vector3.new(0,0,1000)
 local park=Instance.new("Model");park.Name="PetPark";park:SetAttribute("ParkLayoutVersion","OpenGarden_Visitor_v2")
 local function part(name,size,position,color,material,rotation,collide)
  local p=Instance.new("Part");p.Name=name;p.Size=size
  p.CFrame=CFrame.new(offset+position)*(rotation or CFrame.identity)
  p.Color=color;p.Material=material or Enum.Material.SmoothPlastic
  p.Anchored=true;p.CanTouch=false;p.CanCollide=collide==true;p.CanQuery=collide==true
  p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=park
  return p
 end
 local function flatDisc(name,diameter,y,x,z,color,material)
  local p=part(name,Vector3.new(.06,diameter,diameter),Vector3.new(x,y,z),color,material,CFrame.Angles(0,0,math.pi/2))
  p.Shape=Enum.PartType.Cylinder;return p
 end
 local function label(p,text,face)
  local g=Instance.new("SurfaceGui");g.Name="StationLabel";g.Face=face or Enum.NormalId.Back
  g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;g.PixelsPerStud=35;g.LightInfluence=0;g.MaxDistance=100;g.Parent=p
  local t=Instance.new("TextLabel");t.Name="TextLabel";t.Size=UDim2.fromScale(.92,.84);t.Position=UDim2.fromScale(.04,.08)
  t.BackgroundTransparency=1;t.Font=Enum.Font.GothamBold;t.TextColor3=cream;t.TextScaled=true;t.TextWrapped=true;t.Text=text;t.Parent=g
 end
 part("ParkGrass",Vector3.new(58,.2,44),Vector3.new(0,.2,0),Color3.fromRGB(96,107,72),Enum.Material.Grass,nil,true)
 -- Flush paths and low borders keep all four sides accessible.
 for _,x in ipairs({-25,25})do part("GardenPath",Vector3.new(5,.07,35),Vector3.new(x,.335,0),Color3.fromRGB(176,163,126),Enum.Material.Ground)end
 for _,z in ipairs({-18.5,18.5})do part("GardenPath",Vector3.new(50,.07,4.5),Vector3.new(0,.335,z),Color3.fromRGB(176,163,126),Enum.Material.Ground)end
 for _,z in ipairs({-20,20})do part("OpenEntrance",Vector3.new(10,.07,5),Vector3.new(0,.335,z),Color3.fromRGB(187,176,142),Enum.Material.Ground)end
 for _,x in ipairs({-27,27})do part("OpenEntrance",Vector3.new(5,.07,10),Vector3.new(x,.335,0),Color3.fromRGB(187,176,142),Enum.Material.Ground)end
 flatDisc("BuddyPlayArea",16,.345,0,0,Color3.fromRGB(183,166,121),Enum.Material.Ground)
 flatDisc("BuddyPlayCenter",3.2,.385,0,0,Color3.fromRGB(106,116,79),Enum.Material.Grass)
 -- Low planting beds mark the corners without enclosing the lawn.
 for _,x in ipairs({-24,24})do for _,z in ipairs({-20.3,20.3})do
  part("PlantingBed",Vector3.new(8,.24,2.2),Vector3.new(x,.38,z),Color3.fromRGB(87,95,75),Enum.Material.Slate)
  part("PlantingSoil",Vector3.new(7.6,.12,1.8),Vector3.new(x,.56,z),Color3.fromRGB(71,66,47),Enum.Material.Ground)
  for i=-2,2 do
   local bush=part("GardenShrub",Vector3.new(1.7,1.15,1.5),Vector3.new(x+i*1.4,1.1,z),i%2==0 and Color3.fromRGB(72,109,75)or Color3.fromRGB(108,139,88),Enum.Material.Grass)
   bush.Shape=Enum.PartType.Ball
   if i%2==0 then
    local flower=part("SmallBloom",Vector3.new(.32,.24,.32),Vector3.new(x+i*1.4,1.7,z),Color3.fromRGB(229,207,133))
    flower.Shape=Enum.PartType.Ball
   end
  end
 end end
 local function bench(name,position,yaw)
  local model=Instance.new("Model");model.Name=name;model.Parent=park
  local cf=CFrame.new(offset+position)*CFrame.Angles(0,yaw,0)
  local function piece(n,size,p,color,material)
   local v=part(n,size,Vector3.zero,color,material,nil,true);v.CFrame=cf*CFrame.new(p);v.Parent=model;return v
  end
  for _,z in ipairs({-.75,0,.75})do piece("SeatSlat",Vector3.new(7.4,.24,.62),Vector3.new(0,1.65,z),wood,Enum.Material.Wood)end
  for _,y in ipairs({2.25,2.85})do piece("BackSlat",Vector3.new(7.4,.43,.22),Vector3.new(0,y,1),wood,Enum.Material.Wood)end
  for _,x in ipairs({-2.7,2.7})do
   piece("BenchFrame",Vector3.new(.25,1.6,2.15),Vector3.new(x,.8,0),frame,Enum.Material.Metal)
   piece("BackSupport",Vector3.new(.24,2.5,.24),Vector3.new(x,1.65,1.05),frame,Enum.Material.Metal)
  end
  local accent=piece("BenchAccent",Vector3.new(7.4,.12,.24),Vector3.new(0,3.14,1),teal,Enum.Material.Metal);accent.CanCollide=false;accent.CanQuery=false
  for _,x in ipairs({-1.8,1.8})do
   local seat=Instance.new("Seat");seat.Name="SocialSeat";seat.Size=Vector3.new(3.3,.18,2.1)
   seat.CFrame=cf*CFrame.new(x,1.88,0);seat.Transparency=1;seat.Anchored=true;seat.CanCollide=false;seat.Parent=model
  end
 end
 bench("WestGardenBench",Vector3.new(-21,0,6),-math.pi/2)
 bench("EastGardenBench",Vector3.new(21,0,6),math.pi/2)
 bench("NorthWestBench",Vector3.new(-11,0,-14.5),math.pi)
 bench("NorthEastBench",Vector3.new(11,0,-14.5),math.pi)
 -- Use the camp's existing imported broadleaf tree rather than the old spherical canopy.
 flatDisc("TreeMulch",9,.345,-19,-8,Color3.fromRGB(111,102,69),Enum.Material.Ground)
 local tree=require(script.Parent.TreeScenery).Place(park,offset+Vector3.new(-19,.3,-8),18,.7)
 if tree then
  tree.Name="GatheringTree"
  local trunk=part("GatheringTreeCollider",Vector3.new(1.3,7,1.3),Vector3.new(-19,3.8,-8),wood,Enum.Material.Wood,nil,true)
  trunk.Transparency=1
 end
 local function paw(x,z)
  flatDisc("EquippedPetSpot",2.2,.405,x,z,teal)
  for _,v in ipairs({{-.6,-.7},{0,-1},{.6,-.7}})do flatDisc("PawToe",.45,.405,x+v[1],z+v[2],teal)end
 end
 paw(-12,3);paw(12,3)
 for _,x in ipairs({-26,26})do
  part("GardenLanternPost",Vector3.new(.26,4.8,.26),Vector3.new(x,2.7,-11),frame,Enum.Material.Metal)
  part("LanternCap",Vector3.new(1.1,.14,1.1),Vector3.new(x,5.3,-11),frame,Enum.Material.Metal)
  local lamp=part("GardenLantern",Vector3.new(.65,.9,.65),Vector3.new(x,4.78,-11),Color3.fromRGB(255,223,160),Enum.Material.Neon)
  local light=Instance.new("PointLight");light.Color=lamp.Color;light.Brightness=.6;light.Range=15;light.Shadows=false;light.Parent=lamp
 end
 local sign=part("ParkSign",Vector3.new(11,2.6,.35),Vector3.new(-23,3.6,22),frame,Enum.Material.Wood)
 label(sign,"PET PARK\nPLAY • TRAIN • RELAX")
 for _,x in ipairs({-27,-19})do part("ParkSignPost",Vector3.new(.25,2.2,.25),Vector3.new(x,1.3,22),frame,Enum.Material.Metal)end
 local info=part("ParkActivitySign",Vector3.new(9,2.2,.3),Vector3.new(23,3.2,22),frame,Enum.Material.Wood)
 label(info,"EQUIPPED PET: +3 XP / 20s\n+1 ESSENCE / MINUTE")
 for _,x in ipairs({19.5,26.5})do part("ActivitySignPost",Vector3.new(.22,2,.22),Vector3.new(x,1.25,22),frame,Enum.Material.Metal)end
 local old=hub:FindFirstChild("PetPark");if old then old:Destroy()end
 local paths=hub:FindFirstChild("CampPaths")
 if paths then for _,p in ipairs(paths:GetChildren())do
  if p.Name=="ParkLoop"or p.Name=="ParkGate"then p:Destroy()
  elseif p:IsA("BasePart")and p.Name=="MainLoop"and p.Size.Z>60 and math.abs(p.Position.Z-offset.Z)<1 then
   p.Size=Vector3.new(9,p.Size.Y,66)
   p.CFrame=CFrame.new(offset+Vector3.new(p.Position.X<offset.X and -33.5 or 33.5,.19,0))
  end
 end end
 require(script.Parent.PetParkLighting).Build(park,offset)
 park.Parent=hub
 return park
end
return Park

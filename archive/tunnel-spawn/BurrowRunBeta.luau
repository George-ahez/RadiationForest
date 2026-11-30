local Map = {}
Map.CabinOrigin = CFrame.new(0,-35.48,0)
local V,C = Vector3.new,Color3.fromRGB
local groundY= -35.44
local rock=C(98,104,110)
local steel=C(55,61,59)
local amber=C(227,167,81)

function Map.Build(world, seed)
	local ground = world:FindFirstChild("Ground")
	if ground then ground:Destroy() end
	local model=Instance.new("Model")
	model.Name="BurrowRunBeta"
	model:SetAttribute("LayoutSeed",seed)
	model.Parent=world

	local function part(name,size,position,color,material,variant,collide,rotation)
		local object=Instance.new("Part")
		object.Name,object.Size,object.CFrame=name,size,CFrame.new(position)*(rotation or CFrame.identity)
		object.Material,object.Color=material,color
		if variant then object.MaterialVariant=variant end
		object.Anchored,object.CanCollide,object.CanTouch=true,collide~=false,false
		object.CanQuery=object.CanCollide
		object.Parent=model
		return object
	end
	local function stone(name,size,position,floor,collide,rotation)
		return part(name,size,position,floor and C(79,66,94) or rock,Enum.Material.Rock,
			floor and "TunnelObsidianFloor" or "HillsBetaLegacyTerrainRock",collide,rotation)
	end
	local function lamp(position,color,range,brightness)
		local fixture=part("ServiceLamp",V(2.3,.35,.72),position,color:Lerp(steel,.48),Enum.Material.SmoothPlastic,nil,false)
		local mount=Instance.new("Attachment")
		mount.Position=V(0,-1,0)
		mount.Parent=fixture
		local light=Instance.new("PointLight")
		light.Color,light.Range,light.Brightness,light.Shadows=color,range,brightness,true
		light.Parent=mount
	end
	local function marker(message, x, z, towardCabin)
		local mark=part("RouteMarker",V(.25,1.5,6),V(x,groundY+4.4,z),steel,Enum.Material.Metal,nil,false)
		local surface=Instance.new("SurfaceGui")
		surface.Face=towardCabin and Enum.NormalId.Left or Enum.NormalId.Right
		surface.CanvasSize=Vector2.new(420,110)
		surface.LightInfluence=.45
		surface.Parent=mark
		local label=Instance.new("TextLabel")
		label.Size=UDim2.fromScale(1,1)
		label.BackgroundTransparency=1
		label.Text,label.TextColor3,label.Font,label.TextScaled=message,amber,Enum.Font.GothamBold,true
		label.Parent=surface
	end

	-- Encase the excavator. The opening is cut around the right-side boarding ramp.
	stone("BoardingApron",V(44,1.2,38),V(-24,groundY-.6,0),true)
	stone("CabinOverburden",V(109,15,136),V(11,groundY+31.8,11))
	stone("BuriedDrillFace",V(79,21,45),V(2,groundY+10.5,47))
	stone("BuriedTrackSide",V(36,21,53),V(35,groundY+10.5,0))
	stone("BuriedRear",V(78,21,30),V(1,groundY+10.5,-34))
	for _,side in {-1,1} do
		stone("BoardingRock",V(26,18,7.4),V(-32,groundY+9,side*13))
		stone("RampRubble",V(13,5,4),V(-28,groundY+2.4,side*11),false,false,CFrame.Angles(0,side*.16,side*.12))
	end
	stone("BoardingCanopy",V(25,7.6,36),V(-29,groundY+21.95,0))
	lamp(V(-32,groundY+11,0),amber,20,.96)
	marker("EXCAVATOR", -45,-8,true)

	-- A single seeded route. Widths and obstacle sides vary without changing connectivity.
	local random=Random.new(seed)
	local widths={22,24,21,24,22,26,30}
	local spans={38,47,48,49,48,47,48}
	local heights={14,15,12.2,15,12.2,15,18}
	local near=-37
	local bends={}
	for index, span in ipairs(spans) do
		if index>1 then span+=random:NextInteger(-4,4) end
		local far=near-span
		local width = widths[index]+random:NextInteger(0,2)
		local center=(near+far)*.5
		local height=heights[index]
		stone("RunFloor",V(span+.08,1.1,width+3),V(center,groundY-.55,0),true)
		stone("RunCeiling",V(span+1,3,width+5),V(center,groundY+height+1.5,0))
		for _,side in {-1,1} do
			stone("RunWall",V(span+1,height+4,3.2),V(center,groundY+height*.5,side*(width*.5+1.35)))
		end
		if index<7 then
			lamp(V(center+span*.28,groundY+height-1,index%2==0 and 5 or -5),C(208,222,232),19,.67)
		end
		if index>=2 and index<=6 then
			local side=random:NextInteger(0,1)==0 and -1 or 1
			local x=center+random:NextInteger(-4,4)
			local half=width*.5
			local depth=half+2.9
			local heightOfObstacle=index%2==0 and 3.4 or 5.35
			local color=index%2==0 and C(91,100,84) or rock
			part(index%2==0 and "ShiftedServiceBarrier" or "CollapsedRock",V(4.8,heightOfObstacle,depth),
				V(x,groundY+heightOfObstacle*.5,side*(half-depth*.5+.7)),color,
				index%2==0 and Enum.Material.Concrete or Enum.Material.Rock,
				index%2~=0 and "HillsBetaLegacyTerrainRock" or nil)
			for _,dz in {-.6,1.7} do
				stone("LooseDebris",V(3.3,1.6,2.3),V(x+3.4,groundY+.65,side*(half-2+dz)),false,false,CFrame.Angles(.12,side*dz,.17))
			end
			table.insert(bends,{X=x,Z=-side*6.8})
		end
		near=far
	end
	stone("BurrowEnd",V(4,23,37),V(near-1.8,groundY+9,0))
	-- The Digger's recess and the prize are at the far end of the run.
	local nest=near+13
	stone("BurrowDivider",V(17,5.4,1.6),V(near+8.5,groundY+2.7,1.4))
	for i=1,6 do
		part("NestScrap",V(2.4,.17,1.4),V(nest+random:NextNumber(-3,3),groundY+.12,-6+random:NextNumber(-2,2)),
			C(103,72,53),Enum.Material.Fabric,nil,false,CFrame.Angles(0,random:NextNumber(0,6.28),0))
	end
	lamp(V(nest+22,groundY+10.5,-6),C(207,150,98),15,.42)
	marker("RETURN TO EXCAVATOR",-67,9,true)
	model:SetAttribute("RouteLength", math.floor(math.abs(near+37)))
	return {
		BurrowChase=true,
		Finds={{Kind="BurrowRelic", Position=V(nest,groundY,-6), WakesDigger=true}},
		Patrol={V(near+5,groundY,-7)},
		InitialFacing=V(1,0,0),
		ChaseBends=bends,
		CanPursue=function(position)
			return position.Y>=groundY-3 and position.Y<groundY+20
		end,
	}
end

return Map
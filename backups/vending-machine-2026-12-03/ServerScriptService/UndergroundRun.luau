local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local Catalog = require(game.ReplicatedStorage.Shared.UndergroundCatalog)

local Run = {}
Run.__index = Run
local V, C = Vector3.new, Color3.fromRGB
local slots = 4
local colors = {
	Receipt=C(221,212,183), ShiftBell=C(175,126,58), CarouselHead=C(110,49,49),
	DuckDollar=C(108,132,84), TicketRoll=C(196,144,104), PrizeClock=C(73,109,103), BurrowRelic=C(174,134,87),
}

local function piece(parent,name,size,position,color,material)
	local p=Instance.new("Part")
	p.Name,p.Size,p.Position,p.Color=name,size,position,color
	p.Material=material or Enum.Material.Metal
	p.Anchored,p.CanCollide,p.CanTouch=true,false,false
	p.Parent=parent
	return p
end

local function interact(parent, label, action, hold)
	local prompt=Instance.new("ProximityPrompt")
	prompt.ObjectText,prompt.ActionText=label,action
	prompt.HoldDuration,prompt.MaxActivationDistance=hold or .2,8
	prompt.RequiresLineOfSight=false
	prompt.Parent=parent
	return prompt
end

local function equipped(player, name)
	return player.Character and player.Character:FindFirstChild(name)
end

local Headlamp = require(script.Parent.UndergroundHeadlamp)

local function tool(parent,name,size,color)
	local result=Instance.new("Tool")
	result.Name,result.CanBeDropped=name,false
	result:SetAttribute("UndergroundTool",true)
	local handle=piece(result,"Handle",size,V(0,0,0),color)
	handle.Anchored,handle.Massless=false,true
	result.Parent=parent
	return result,handle
end

function Run:Alive(player)
	return self.Root.Parent~=nil and self.Context.Active(player) and self.Context.Alive(player)
		and not player:GetAttribute("CrawlerPinned")
end

function Run:Near(player,position,distance)
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return root and self:Alive(player) and not self.Context.Busy()
		and (player:GetAttribute("SpawnTransitionUntil") or 0)<=workspace:GetServerTimeNow()
		and (root.Position-position).Magnitude<=distance
end

function Run:Bag(player)
	local bag=self.Bags[player]
	if not bag then bag={Items={},Coins={}};self.Bags[player]=bag end
	return bag
end

function Run:Sync(player)
	local bag=self:Bag(player)
	local used, names=0,{}
	for _,item in ipairs(bag.Items) do
		local info=Catalog.Finds[item.Kind]
		used+=info.Slots
		table.insert(names,info.Name)
	end
	player:SetAttribute("UndergroundSlots",used)
	player:SetAttribute("UndergroundBag",table.concat(names," · "))
	player:SetAttribute("UndergroundHands",bag.Hand and Catalog.Finds[bag.Hand.Kind].Name or "")
end

function Run:PlaceRescueHorse(position)
	local horse=assert(ServerStorage:FindFirstChild("SatchelHorseTemplate"),"Missing rescue horse"):Clone()
	horse.Name="BurrowRescueHorse"
	local root=horse.PrimaryPart or horse:FindFirstChildWhichIsA("BasePart",true)
	local _,size=horse:GetBoundingBox()
	local parts={}
	for _,part in horse:GetDescendants() do
		if part:IsA("BasePart") then
			table.insert(parts,part)
			part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.Massless=true,false,false,false,true
		end
	end
	local ray=RaycastParams.new()
	ray.RespectCanCollide=true
	local point=position
	local function groundAt(at)
		local hit=workspace:Raycast(at+V(0,3,0),V(0,-12,0),ray)
		return hit and hit.Normal.Y>.55 and hit.Position or nil
	end
	local function place(at)
		horse:PivotTo(CFrame.new(at+V(0,size.Y*.5,0)))
	end
	point=groundAt(point) or point
	place(point)
	horse.Parent=self.Root
	horse:SetAttribute("RescueState","Waiting")
	local prompt=interact(root,"Stranded horse","Pick up",.35)
	prompt.MaxActivationDistance=9
	local carrier,character
	local joints,shoulders={},{}
	task.delay(.8,function()
		if horse.Parent and horse:GetAttribute("RescueState")=="Waiting" and not carrier then
			point=groundAt(point) or point
			place(point)
		end
	end)
	local function letGo()
		for _,part in parts do part.Anchored=true end
		for _,joint in joints do joint:Destroy() end
		table.clear(joints)
		for shoulder,original in shoulders do if shoulder.Parent then shoulder.C0=original end end
		table.clear(shoulders)
		if carrier then carrier:SetAttribute("CarryingRescueHorse",nil) end
		carrier,character=nil,nil
	end
	horse.Destroying:Once(function()
		for shoulder,original in shoulders do if shoulder.Parent then shoulder.C0=original end end
		if carrier then carrier:SetAttribute("CarryingRescueHorse",nil) end
	end)
	prompt.Triggered:Connect(function(player)
		if carrier or not self:Near(player,point,9) then return end
		local char=player.Character
		if self:Bag(player).Hand then self.Context.Notify(player,"Free your hands to pick up the horse.") return end
		local hrp=char.HumanoidRootPart
		ray.FilterDescendantsInstances={horse,char}
		local origin=point+V(0,1.6,0)
		if workspace:Raycast(origin,hrp.Position-origin,ray) then return end
		carrier,character=player,char
		player:SetAttribute("CarryingRescueHorse",true)
		char:FindFirstChildOfClass("Humanoid"):UnequipTools()
		horse:PivotTo(hrp.CFrame*CFrame.new(0,-.50,-1.68)*CFrame.Angles(0,math.pi/2,0))
		for _,part in parts do
			local joint=Instance.new("WeldConstraint")
			joint.Part0=hrp
			joint.Part1=part
			joint.Parent=part
			table.insert(joints,joint)
			part.Anchored=false
		end
		for _,shoulder in char:GetDescendants() do
			if shoulder:IsA("Motor6D") and (shoulder.Name=="LeftShoulder" or shoulder.Name=="RightShoulder"
				or shoulder.Name=="Left Shoulder" or shoulder.Name=="Right Shoulder") then
				shoulders[shoulder]=shoulder.C0
				shoulder.C0=CFrame.new(shoulder.C0.Position)*CFrame.Angles(1.15,0,0)*shoulder.C0.Rotation
			end
		end
		horse:SetAttribute("RescueState","Carried")
		prompt.Enabled=false
		for _,member in self.Context.Members() do self.Context.Notify(member,"Carry the horse back to the excavator.") end
	end)
	task.spawn(function()
		while horse.Parent and self.Root.Parent do
			task.wait(.10)
			if not carrier then continue end
			local hrp=character and character:FindFirstChild("HumanoidRootPart")
			if hrp then point=groundAt(hrp.Position) or point end
			if not hrp or carrier.Character~=character or not self.Context.Active(carrier) or not self.Context.Alive(carrier) then
				letGo()
				place(point)
				horse:SetAttribute("RescueState","Waiting")
				prompt.Enabled=true
			elseif not self.Context.Busy() and self.Context.InVan(carrier) then
				letGo()
				place(point+hrp.CFrame.LookVector*2)
				horse:SetAttribute("RescueState","Rescued")
				for _,member in self.Context.Members() do self.Context.Notify(member,"Horse rescued · It made it back to the excavator.") end
				break
			end
		end
	end)
end

function Run:BindCrawlCollapse(collapse)
	local Tween=game:GetService("TweenService")
	local ray=RaycastParams.new()
	ray.RespectCanCollide=true
	for side,trigger in collapse.Triggers do
		local prompt=interact(trigger,"Low gap","Crawl through",0)
		prompt.MaxActivationDistance=12
		prompt.ClickablePrompt=true
		prompt.UIOffset=Vector2.new(0,-82)
		-- The rock lip can cover the prompt anchor from valid approach angles.
		prompt.RequiresLineOfSight=false
		prompt.Triggered:Connect(function(player)
			if not trigger.Parent or not self:Near(player,trigger.Position,12.5) then return end
			local character=player.Character
			local root=character and character:FindFirstChild("HumanoidRootPart")
			if not root or root.Anchored then return end
			local position=root.Position
			local depth=(position.X-collapse.X)*side
			local lateral=math.abs(position.Z-collapse.Entries[side].Z)
			if depth<3.2 or depth>15 or lateral>5.5 or (depth<5 and lateral>3.85)
				or math.abs(position.Y-collapse.Ground)>6 then return end
			local goal=collapse.Entries[-side]
			ray.FilterDescendantsInstances={character}
			local ground=workspace:Raycast(goal+V(0,6,0),V(0,-12,0),ray)
			if not ground then return end
			local h=character:FindFirstChildOfClass("Humanoid")
			local direction=V(-side,0,0)
			local start=collapse.Entries[side]
			local rootHeight=root.Position.Y-ground.Position.Y
			root.AssemblyLinearVelocity=Vector3.zero
			root.Anchored=true
			character:SetAttribute("IsCrouching",true)
			player:SetAttribute("IsCrouching",true)
			local function slide(point,t)
				local animation=Tween:Create(root,TweenInfo.new(t,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),
					{CFrame=CFrame.lookAlong(point,direction)})
				animation:Play()
				animation.Completed:Wait()
				return player.Character==character and root.Parent and not player:GetAttribute("RescueState")
					and not player:GetAttribute("BossGrabbedBy")
			end
			local low=ground.Position.Y+2
			if slide(V(start.X,low,0),.24) and slide(V(goal.X,low,0),.85) then
				slide(V(goal.X,ground.Position.Y+math.clamp(rootHeight,2.7,4),0),.22)
			end
			if root.Parent and player.Character==character and not player:GetAttribute("RescueState") and not player:GetAttribute("BossGrabbedBy") then
				root.Anchored=false
				if h and h.Health>0 then h:ChangeState(Enum.HumanoidStateType.Running) end
				character:SetAttribute("IsCrouching",false)
				player:SetAttribute("IsCrouching",false)
			end
		end)
	end
end

function Run:PlaceFind(item, position)
	local info=Catalog.Finds[item.Kind]
	local shape=info.Slots==0 and V(2.8,2.9,1.8) or info.Slots==2 and V(1.7,1.35,1.3) or V(1.35,.12,.9)
	local templates = ServerStorage:FindFirstChild("RootfallCollectibleModels")
	local model = item.DisplayHeight and templates and templates:FindFirstChild(item.Kind)
	local mesh = model and model:FindFirstChildWhichIsA("MeshPart", true)
	local body
	if mesh then
		body = mesh:Clone()
		body.Name = item.Kind
		body.Size = mesh.Size * (item.DisplayHeight / mesh.Size.Y)
		-- Rootfall's terrain surface can sit above the nominal map floor.
		local ray = RaycastParams.new()
		ray.RespectCanCollide = true
		local characters = {}
		for _, player in Players:GetPlayers() do
			if player.Character then table.insert(characters, player.Character) end
		end
		ray.FilterDescendantsInstances = characters
		local surfaceY = position.Y
		local half = body.Size / 2
		for _, offset in {V(0,0,0), V(half.X,0,half.Z), V(-half.X,0,half.Z), V(half.X,0,-half.Z), V(-half.X,0,-half.Z)} do
			local hit = workspace:Raycast(position + offset + V(0,4,0), V(0,-8,0), ray)
			if hit then surfaceY = math.max(surfaceY, hit.Position.Y) end
		end
		body.CFrame = CFrame.new(position.X, surfaceY + half.Y + .08, position.Z)

		body.Anchored, body.CanCollide, body.CanTouch = true, false, false
		body.Parent = self.Root
	else
	body=piece(self.Root,item.Kind,shape,position+V(0,shape.Y/2+.12,0),colors[item.Kind] or C(120,115,100),
		info.Slots==1 and Enum.Material.Fabric or Enum.Material.Metal)
	end
	local action=interact(body,info.Name.." · "..info.Value,info.Slots==0 and "Carry" or "Take")
	action.Triggered:Connect(function(player)
		if not body.Parent or not self:Near(player,body.Position,10) then return end
		local bag=self:Bag(player)
		if bag.Busy then return end
		if info.Slots==0 and player:GetAttribute("CarryingRescueHorse") then
			self.Context.Notify(player,"Your hands are full.")
			return
		end
		if info.Slots==0 then
			if bag.Hand then self.Context.Notify(player,"Your hands are full.");return end
			local backpack=player:FindFirstChildOfClass("Backpack")
			local human=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if not backpack or not human then return end
			item.Tool=tool(backpack,info.Name,shape,colors[item.Kind])
			item.Tool:SetAttribute("UndergroundOversized",true)
			human:EquipTool(item.Tool)
			bag.Hand=item
		else
			local used=player:GetAttribute("UndergroundSlots") or 0
			if used+info.Slots>slots then self.Context.Notify(player,"Your backpack is full. Stash finds at the van.");return end
			table.insert(bag.Items,item)
		end
		body:Destroy()
		self:Sync(player)
		if item.WakesDigger then
			self.BurrowTarget=player
			self.BurrowWakeAt=workspace:GetServerTimeNow()+2.4
			for _, member in self.Context.Members() do
				self.Context.Notify(member,"THE DIGGER IS AWAKE · GET BACK TO THE EXCAVATOR")
			end
		end
	end)
end

-- Coins are held for the run and committed through the existing stash receipt.
function Run:PlaceCoinCache(cache, attempt)
 if cache.WallOrigin then
  local ray=RaycastParams.new()
  ray.FilterType,ray.FilterDescendantsInstances = Enum.RaycastFilterType.Include,{workspace.Terrain}
  local hit=workspace:Raycast(cache.WallOrigin,cache.WallDirection,ray)
  if not hit then
   -- The terrain collider becomes available shortly after WriteVoxels.
   if (attempt or 1)<8 then
    task.delay(.18,function()
     if self.Root:IsDescendantOf(workspace) then self:PlaceCoinCache(cache,(attempt or 1)+1) end
    end)
   end
   return
  end
  cache={Position=hit.Position+hit.Normal*.31,Normal=hit.Normal,Amount=cache.Amount}
 end
 local gate=cache.Gate
 if gate and gate.Parent then
  gate.Destroying:Once(function()
   task.defer(function()
    if self.Root:IsDescendantOf(workspace) then self:PlaceCoinCache(cache) end
   end)
  end)
  return
 end
 local container=Instance.new("Model")
 container.Name=cache.Normal and "EmbeddedRadiationCoin" or "RadiationCoinPile"
 local position=cache.Position
 local display=if cache.Normal then CFrame.lookAt(position,position+cache.Normal)*CFrame.new(0,0,.16)
  else CFrame.new(position)*CFrame.Angles(math.pi/2,0,0)
 local template=ServerStorage.RadiationForestCoin:FindFirstChildWhichIsA("MeshPart",true)
 for i=1,cache.Amount do
  local visual=template:Clone()
  local layer=i-1
  local offset=if cache.Normal then CFrame.identity
   else CFrame.new(layer*.16,0,-layer*template.Size.Z)*CFrame.Angles(0,0,layer*.36)
  visual.CFrame=display*offset
  visual.Parent=container
 end
 local target=piece(container,"Pickup",V(.35,.35,.35),position,C(0,0,0))
 target.Transparency,target.CanQuery,target.CastShadow=1,false,false
 local action=interact(target,cache.Amount==1 and "Radiation coin" or ("%d radiation coins"):format(cache.Amount),
  cache.Normal and "Pry free" or "Collect",cache.Normal and .55 or .2)
 action.RequiresLineOfSight=true
 local id=Http:GenerateGUID(false)
 local claimed=false
 action.Triggered:Connect(function(player)
  if claimed or not target.Parent or not self:Near(player,position,8) then return end
  local character=player.Character
  local head=character and character:FindFirstChild("Head")
  if not head then return end
  local ray=RaycastParams.new()
  ray.FilterType,ray.FilterDescendantsInstances=Enum.RaycastFilterType.Exclude,{character,container}
  ray.RespectCanCollide=true
  if workspace:Raycast(head.Position,position-head.Position,ray) then return end
  if cache.Normal then
   local pickaxe=character:FindFirstChild("Pickaxe")
   if not pickaxe or not pickaxe:GetAttribute("StarterPickaxe") then
    self.Context.Notify(player,"Equip your pickaxe to pry the coin loose.")
    return
   end
  end
  local bag=self:Bag(player)
  if bag.Busy then return end
  claimed=true
  table.insert(bag.Coins,{Id=id,Amount=cache.Amount})
  container:Destroy()
  self.Context.Notify(player,("Found %d %s. Stash at the excavator to bank %s."):format(
   cache.Amount,cache.Amount==1 and "coin" or "coins",cache.Amount==1 and "it" or "them"))
 end)
 container.Parent=self.Root
end

function Run:Stash(player, quiet)
	local bag=self:Bag(player)
	if bag.Busy then return false end
	if #bag.Items==0 and #bag.Coins==0 and not bag.Hand then
		if not quiet then self.Context.Notify(player,"You have no finds to stash.") end
		return true
	end
	bag.Busy=true
	local items={}
	for _,item in ipairs(bag.Items) do table.insert(items,{Id=item.Id,Kind=item.Kind}) end
	if bag.Hand then table.insert(items,{Id=bag.Hand.Id,Kind=bag.Hand.Kind}) end
	local ok, saved, sold, coins, looseCoins=pcall(self.Context.Save,player,self.Level,items,bag.Coins)
	bag.Busy=false
	if not ok or not saved then
		self.Context.Notify(player,"Stash unavailable. Your finds are still with you.")
		return false
	end
	if bag.Hand and bag.Hand.Tool then bag.Hand.Tool:Destroy() end
	bag.Items,bag.Hand,bag.Coins={},nil,{}
	self:Sync(player)
	local notices={}
	if (looseCoins or 0)>0 then table.insert(notices,("Banked %d radiation %s."):format(looseCoins,looseCoins==1 and "coin" or "coins")) end
	if (sold or 0)>0 then table.insert(notices,("Relic stacks full. Sold %d extra · +%d coins."):format(sold,coins)) end
	if #notices>0 then
		self.Context.Notify(player,table.concat(notices," "))
	elseif not quiet then
		self.Context.Notify(player,"Finds secured. Check Inventory in the lobby.")
	end
	return true
end

function Run:Gear(player)
	local backpack=player:FindFirstChildOfClass("Backpack")
	if not backpack or not player.Character then return false end
	Headlamp.Grant(player)
	if self.Mine and not self.VendingGear then self.Mine:GrantLantern(player,backpack) end
	if not self.VendingGear and not backpack:FindFirstChild("Geiger counter") and not equipped(player,"Geiger counter") then
		tool(backpack,"Geiger counter",V(.8,.35,1.2),C(78,96,77))
	end
	if not backpack:FindFirstChild("Pickaxe") and not equipped(player,"Pickaxe") then
		local axe,handle=tool(backpack,"Pickaxe",V(.22,2.15,.22),C(115,86,54))
		axe.ToolTip="Basic pickaxe · Break loose fill"
		local visual=ServerStorage.BuriedSupermarketProps.Starter_Pickaxe:Clone()
		visual.Name="PickaxeAppearance"
		local edge=Instance.new("WedgePart")
		edge.Name="HardenedPickPoint"
		edge.Size=V(.29,.29,.70)
		edge.CFrame=visual:GetPivot()*CFrame.new(1.37,3.40,0)*CFrame.Angles(0,-math.pi/2,0)
		edge.Color,edge.Material=C(53,61,68),Enum.Material.Metal
		edge.Parent=visual
		visual:ScaleTo(visual:GetScale()*.72)
		visual:PivotTo(handle.CFrame*CFrame.new(0,-.67,0)*CFrame.Angles(0,math.pi/2,0))
		handle.Transparency,handle.CanQuery=1,false
		for _,part in visual:GetDescendants() do
			if part:IsA("BasePart") then
				part.Anchored,part.Massless=false,true
				part.CanCollide,part.CanTouch,part.CanQuery=false,false,false
				local weld=Instance.new("WeldConstraint")
				weld.Part0,weld.Part1,weld.Parent=handle,part,part
			end
		end
		visual.Parent=axe
		if self.Mine and self.Mine.Plan.WallCuts then
			local swing = Instance.new("RemoteEvent")
			swing.Name = "AimExcavationSwing"
			swing.OnServerEvent:Connect(function(sender, aim)
				if sender==player and axe.Parent==player.Character and typeof(aim)=="Vector3" then
					self.Mine:Swing(player,axe,true,aim)
				end
			end)
			swing.Parent = axe
		else
			axe.Activated:Connect(function()
				if axe.Parent~=player.Character then return end
				if self.Mine then self.Mine:Swing(player,axe,true) elseif self.Dig then self.Dig(player,true) end
			end)
		end
		axe:SetAttribute("StarterPickaxe",true)
	end
	return true
end

local function surveyor(root,position)
	local model=Instance.new("Model")
	model.Name,model.Parent="Surveyor",root
	local torso=piece(model,"Raincoat",V(2.1,3,1.2),position+V(0,3.35,0),C(125,96,49),Enum.Material.Fabric)
	model.PrimaryPart=torso
	piece(model,"Hood",V(1.45,1.5,1.3),position+V(0,5.3,0),C(132,101,52),Enum.Material.Fabric)
	for _,x in {-.64,.64} do
		piece(model,"Boot",V(.55,1.75,.7),position+V(x,1.15,0),C(42,42,37),Enum.Material.Rubber)
	end
	for _,x in {-1.2,1.2} do
		piece(model,"Sleeve",V(.54,2.55,.7),position+V(x,3.18,0),C(125,96,49),Enum.Material.Fabric)
	end
	piece(model,"SurveyLamp",V(1.08,.74,.4),position+V(0,5.1,-.74),C(103,84,61),Enum.Material.Metal)
	return model
end

local function tunnelCreature(root, position, clown, scale, supermarket)
	local templateName = clown and "BackwardBowRig" or supermarket and "SupermarketDiggerRig" or "TunnelCreatureRig"
	local template = assert(ServerStorage:FindFirstChild(templateName), "Missing creature rig: "..templateName)
	local model = template:Clone()
	model.Name = clown and "BackwardBow" or "TunnelCreature"
	if clown then model:SetAttribute("BackwardBow",true) end
	if scale then model:ScaleTo(model:GetScale() * scale) end
	model:PivotTo(CFrame.new(position))
	model.Parent = root
	return model
end

function Run:Track(plan)
	local position=plan.Patrol[1]
	if self.Level == 12 or plan.Practice or plan.BurrowChase then
		local actor = tunnelCreature(self.Root, position, plan.Practice, plan.CreatureScale, self.Level == 12 or plan.SearchAisles)
		if plan.BurrowChase then
			actor.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
			game:GetService("CollectionService"):AddTag(actor,"BurrowDigger")
		end
		return require(script.Parent.TunnelCreatureMotion).Track(self, plan, actor)
	end
	local actor = surveyor(self.Root, position)
	local patrol,tgt,seen=2,nil,0
	local ray=RaycastParams.new()
	ray.FilterType,ray.FilterDescendantsInstances=Enum.RaycastFilterType.Exclude,{actor}
	local facing=V(0,0,-1)
	while self.Root.Parent and actor.Parent do
		local dt=math.min(task.wait(.08),.18)
		if self.Context.Busy() then continue end
		local function clear(player, target)
			local from=position+V(0,4.5,0)
			local hit=workspace:Raycast(from,target-from,ray)
			return not hit or (player and hit.Instance:IsDescendantOf(player.Character))
		end
		local nearest, value= nil,37
		for _, p in ipairs(self.Context.Members()) do
			local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if h and self:Alive(p) and not self.Context.InVan(p) then
				local vector=h.Position-position
				local flat=V(vector.X,0,vector.Z)
				if flat.Magnitude<value and math.abs(vector.Y)<7 and flat.Magnitude>.01
					and (p==tgt or facing:Dot(flat.Unit)>.84) and clear(p,h.Position+V(0,1,0)) then
					nearest,value=p,flat.Magnitude
				end
			end
		end
		if nearest then seen=os.clock();tgt=nearest end
		if not nearest and (os.clock()-seen>1.0 or not tgt or not self:Alive(tgt)) then tgt=nil end
		local dest=plan.Patrol[patrol]
		local speed=8
		if tgt and nearest then
			local pos=tgt.Character.HumanoidRootPart.Position
			dest=V(pos.X,position.Y,pos.Z)
			speed=12
			if value<3.2 then self.Context.Catch(tgt,position);tgt=nil end
		end
		local direction=dest-position
		if direction.Magnitude < .55 then
			if not tgt then patrol=patrol%#plan.Patrol+1 end
		else
			facing=direction.Unit
			local step=facing*math.min(speed*dt,direction.Magnitude)
			local blocked=workspace:Raycast(position+V(0,3,0),step*2,ray)
			if not blocked or not blocked.Instance.CanCollide then position+=step end
			local pivot=position+V(0,3.35,0)
			actor:PivotTo(CFrame.lookAt(pivot,pivot+facing))
		end
	end
end

function Run:Stop()
	if self.Crawler then self.Crawler:Stop() end
	if self.Freezers then self.Freezers:Stop() end
	self.Root:Destroy()
	for p in pairs(self.Bags) do
		for _, container in pairs({p.Character,p:FindFirstChildOfClass("Backpack")}) do
			for _, object in ipairs(container:GetChildren()) do
				if object:IsA("Tool") and object:GetAttribute("UndergroundTool") then object:Destroy() end
			end
		end
		local head = p.Character and p.Character:FindFirstChild("Head")
		local lamp = head and head:FindFirstChild("UndergroundHeadlamp")
		if lamp then lamp:Destroy() end
		for _,key in {"UndergroundSlots","UndergroundBag","UndergroundHands","UndergroundSignal","UndergroundEquippedGear","UndergroundActive","UndergroundLanternAvailable","UndergroundHeadlampOn","UndergroundPractice"} do
			p:SetAttribute(key,nil)
		end
		task.defer(self.Context.RestoreFlashlight,p)
	end
end

function Run.Start(world, level, plan, context)
	local folder=Instance.new("Folder")
	folder.Name,folder.Parent="UndergroundGameplay",world
	local self=setmetatable({Root=folder,Bags={},Level=level,Context=context,VendingGear=plan.BurrowChase == true},Run)
	if plan.Practice then
		local gear = Instance.new("RemoteEvent")
		gear.Name,gear.Parent = "EquipGear",folder
		gear.OnServerEvent:Connect(function(player,name)
			if name == "Headlamp" and self.Bags[player] and self:Alive(player) then
				Headlamp.Set(player,player:GetAttribute("UndergroundHeadlampOn")~=true)
			end
		end)
		task.spawn(function()
			while folder.Parent do
				for _, player in context.Members() do
					if self:Alive(player) and player.Character then
						self:Bag(player)
						player:SetAttribute("UndergroundPractice",true)
						player:SetAttribute("UndergroundActive",true)
						Headlamp.Grant(player)
					end
				end
				task.wait(.3)
			end
		end)
		task.spawn(function() self:Track(plan) end)
		return self
	end
	for _,find in ipairs(plan.Finds) do
		find.Id=Http:GenerateGUID(false)
		self:PlaceFind(find,find.Position)
	end
	for _,coin in ipairs(plan.Coins or {}) do self:PlaceCoinCache(coin) end
	if plan.HorseRescue then self:PlaceRescueHorse(plan.HorseRescue) end
	if plan.Freezers then
		self.Freezers = require(script.Parent.BuriedMarketFreezers).new(self,plan.Freezers)
	end
	local cache=plan.Cache
	if cache then cache.Id=Http:GenerateGUID(false) end
	local panel
	if plan.Mine then
		self.Mine = require(script.Parent.UndergroundExcavation).new(self,plan.Mine,cache)
	elseif cache then
		panel=piece(folder,"CrackedFill",V(5,5,1.4),cache.Position+V(0,2.5,0),C(111,92,68),Enum.Material.Ground)
		panel.CanCollide=true
		for _,x in {-2.9,2.9} do
			piece(folder,"PocketWall",V(.95,5.5,4.5),cache.Position+V(x,2.75,-2.1),C(70,67,57),Enum.Material.Slate).CanCollide=true
		end
		piece(folder,"PocketWall",V(6.8,5.5,.8),cache.Position+V(0,2.75,-4.3),C(70,67,57),Enum.Material.Slate).CanCollide=true
		piece(folder,"PocketLintel",V(6.8,.85,4.8),cache.Position+V(0,5.4,-2.1),C(70,67,57),Enum.Material.Slate).CanCollide=true
		for _,offset in {{-.9,.35,-.38},{.85,-.5,.63},{1.8,.68,-.82}} do
			local crack=piece(panel,"Crack",V(.055,2,.08),panel.Position+V(offset[1],offset[2],.72),C(69,55,45),Enum.Material.Slate)
			crack.CFrame*=CFrame.Angles(0,0,offset[3])
			crack.CanQuery=false
		end
		local dig=interact(panel,"Loose fill","Swing pickaxe",.45)
		local hits=0
		local lastSwing=setmetatable({},{__mode="k"})
		self.Dig=function(player,direct)
			if not panel.Parent or not self:Near(player,panel.Position,10) then return end
			local axe=equipped(player,"Pickaxe")
			if not axe or not axe:GetAttribute("StarterPickaxe") then
				if not direct then context.Notify(player,"Equip your pickaxe to clear the loose fill.") end
				return
			end
			local root=player.Character.HumanoidRootPart
			local from=root.Position+V(0,.5,0)
			local delta=panel.Position-from
			if direct and root.CFrame.LookVector:Dot(delta.Unit)<.5 then return end
			local ray=RaycastParams.new()
			ray.FilterType=Enum.RaycastFilterType.Exclude
			ray.FilterDescendantsInstances={player.Character}
			ray.RespectCanCollide=true
			local hit=workspace:Raycast(from,delta,ray)
			if not hit or hit.Instance~=panel then return end
			local now=os.clock()
			if now-(lastSwing[player] or -math.huge)<.4 then return end
			lastSwing[player]=now
			axe:SetAttribute("PickaxeStrikeAt",workspace:GetServerTimeNow())
			local grip=axe.Grip
			axe.Grip=grip*CFrame.Angles(-.45,0,0)
			task.delay(.15,function() if axe.Parent then axe.Grip=grip end end)
			hits+=1
			if hits<3 then
				dig.ObjectText=("Loose fill · %d/3"):format(hits)
				panel.Color=panel.Color:Lerp(C(136,111,82),.3)
				return
			end
			local position=cache.Position+V(0,0,-2.15)
			panel:Destroy()
			self:PlaceFind(cache,position)
		end
		dig.Triggered:Connect(function(player) self.Dig(player,false) end)
	end

	local cabin=world.SafeCabin
	local locker=piece(folder,"StashLocker",V(2.8,4,1.5),cabin.Floor.CFrame:PointToWorldSpace(V(-11,2.5,-10)),C(85,118,97))
	local deposit=interact(locker,plan.BurrowChase and "Excavator stash" or "Van stash","Stash finds",.25)
	deposit.Triggered:Connect(function(p)
		if self:Near(p,locker.Position,10) and context.InVan(p) then self:Stash(p,false) end
	end)
	local machineAt=cabin.Floor.CFrame:PointToWorldSpace(V(if self.VendingGear then 12 else -12,3.1,9))
	local machine=piece(folder,"UndergroundVending",V(3.8,6.1,2),machineAt,C(63,79,69))
	piece(machine,"Readout",V(2.5,.9,.10),machineAt+V(0,1.65,-1.04),C(116,178,143),Enum.Material.Neon)
	piece(machine,"Dispense",V(2.5,.7,.10),machineAt+V(0,-1.45,-1.04),C(29,35,33))
	local function buyDetector(player)
		if not self:Near(player,machineAt,10) or not context.InVan(player) then return end
		local bag=self:Bag(player)
		if bag.Busy then return end
		if bag.DetectorUpgrade then context.Notify(player,"Your detector already has the range upgrade.");return end
		bag.Busy=true
		local ok,bought,message=pcall(context.BuyDetector,player)
		bag.Busy=false
		if ok and bought then bag.DetectorUpgrade=true;context.Notify(player,"Detector range upgraded.")
		else context.Notify(player,ok and message or "The vending machine is unavailable.") end
	end
	if self.VendingGear then
		local vendor=Instance.new("RemoteEvent")
		vendor.Name,vendor.Parent="DiggerVending",folder
		local vending=interact(machine,"Equipment vending","Browse equipment",.2)
		vending.Triggered:Connect(function(player)
			if self:Near(player,machineAt,10) and context.InVan(player) then
				vendor:FireClient(player,Catalog.DetectorUpgradePrice,self.Mine~=nil)
			end
		end)
		vendor.OnServerEvent:Connect(function(player,name)
			if not self:Near(player,machineAt,10) or not context.InVan(player) then return end
			if name=="Upgrade" then buyDetector(player) return end
			if name~="Geiger counter" and name~="Lantern" then return end
			local bag=self:Bag(player)
			if bag.Hand or player:GetAttribute("CarryingRescueHorse") then
				context.Notify(player,"Free your hands to equip gear.")
				return
			end
			local pack=player:FindFirstChildOfClass("Backpack")
			local human=player.Character:FindFirstChildOfClass("Humanoid")
			if not pack or not human then return end
			if name=="Lantern" then
				if not self.Mine then return end
				self.Mine:GrantLantern(player,pack)
			elseif not pack:FindFirstChild(name) and not equipped(player,name) then
				tool(pack,name,V(.8,.35,1.2),C(78,96,77))
			end
			local item=pack:FindFirstChild(name)
			if item then human:EquipTool(item)
			elseif not equipped(player,name) and name=="Lantern" then
				context.Notify(player,"Pick up your placed lantern before taking it again.")
			end
		end)
	else
		local vending=interact(machine,"Detector range · "..Catalog.DetectorUpgradePrice.." coins","Buy upgrade",.35)
		vending.Triggered:Connect(buyDetector)
	end
	local gear=Instance.new("RemoteEvent")
	gear.Name,gear.Parent="EquipGear",folder
	gear.OnServerEvent:Connect(function(player,name)
		if self.VendingGear and name~="Headlamp" and name~="Pickaxe" then return end
		if name~="Headlamp" and name~="Pickaxe" and name~="Geiger counter" and (name~="Lantern" or not self.Mine or plan.SearchAisles) then return end
		local bag=self.Bags[player]
		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")
		if not bag or not root or not self:Near(player,root.Position,.1) then return end
		if name=="Headlamp" then
			Headlamp.Set(player,player:GetAttribute("UndergroundHeadlampOn")~=true)
			return
		end
		if player:GetAttribute("CarryingRescueHorse") then return end
		if bag.Hand then context.Notify(player,"Set the oversized find down to equip gear.");return end
		local human=character:FindFirstChildOfClass("Humanoid")
		local pack=player:FindFirstChildOfClass("Backpack")
		if not human or not pack then return end
		local tool=pack:FindFirstChild(name)
		if tool and tool:GetAttribute("UndergroundTool") then human:EquipTool(tool)
		elseif character:FindFirstChild(name) then
			if name=="Lantern" then self.Mine:PlaceLantern(player) else human:UnequipTools() end
		end
	end)
	local drop=Instance.new("RemoteEvent")
	drop.Name,drop.Parent="DropOversized",folder
	drop.OnServerEvent:Connect(function(player)
		local bag=self.Bags[player]
		local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not bag or not bag.Hand or bag.Busy or not root or not self:Near(player,root.Position,.1) then return end
		local angle=root.CFrame.LookVector
		local aim=root.Position+V(angle.X,0,angle.Z)*2.5
		local ray=RaycastParams.new()
		ray.FilterType,ray.FilterDescendantsInstances=Enum.RaycastFilterType.Exclude,{player.Character,folder}
		local floor=workspace:Raycast(aim,V(0,-10,0),ray)
		if not floor then return end
		local item=bag.Hand
		item.Tool:Destroy()
		item.Tool,bag.Hand=nil,nil
		self:PlaceFind(item,floor.Position)
		self:Sync(player)
	end)

	task.spawn(function()
		while folder.Parent do
			for _,p in ipairs(context.Members()) do
				if self:Alive(p) and self:Gear(p) then
					if p:GetAttribute("UndergroundActive")~=true then
						local bag=self:Bag(p)
						bag.DetectorUpgrade=context.Progress(p).DetectorUpgrade
						p:SetAttribute("UndergroundActive",true)
						self:Sync(p)
					end
					local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					local signal=0
					local usingGeiger=equipped(p,"Geiger counter")~=nil
					p:SetAttribute("UndergroundEquippedGear",equipped(p,"Pickaxe") and "Pickaxe" or equipped(p,"Lantern") and "Lantern" or usingGeiger and "Geiger counter" or nil)
					local target=self.Mine and self.Mine:SignalPosition() or panel and panel.Parent and panel.Position
				if target and root and usingGeiger then
						local range=self:Bag(p).DetectorUpgrade and 56 or 41
						signal=math.floor(math.clamp(1-(root.Position-target).Magnitude/range,0,1)*5+.5)
					end
					p:SetAttribute("UndergroundSignal",signal)
				end
			end
			task.wait(.32)
		end
	end)
	if plan.CrawlCollapse then self:BindCrawlCollapse(plan.CrawlCollapse) end
	if plan.Hazards then
		require(script.Parent.RootfallHazards).Start(self,plan.Hazards)
	end
	if plan.Crawler then
		self.Crawler = require(script.Parent.RootfallCrawler).Start(self,plan.Crawler)
	end
	task.spawn(function() self:Track(plan) end)
	return self
end

return Run
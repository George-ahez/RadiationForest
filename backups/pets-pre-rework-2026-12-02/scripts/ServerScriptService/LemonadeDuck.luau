-- One paired duck vendor per expedition map; purchases and healing are server-owned.
local Players=game:GetService("Players")
local SS=game:GetService("ServerStorage")
local Http=game:GetService("HttpService")
local Paths=game:GetService("PathfindingService")
local Run=game:GetService("RunService")
local M={};M.__index=M
local DuckSetback = 3.95
local DuckRearEdge = 6.35
local ScrapKinds={SalvageCamera=true,SalvageWatch=true,SalvageRadio=true}
local function idOf(t)return t:IsA("Tool")and t:GetAttribute("LemonadeId")end
local function place(template,parent,height,frame,name)
 local m=template:Clone();m.Name=name;m:ScaleTo(m:GetScale()*height/m:GetExtentsSize().Y)
 m:PivotTo(CFrame.identity);local b,s=m:GetBoundingBox();m:PivotTo(CFrame.new(-b.Position.X,s.Y/2-b.Position.Y,-b.Position.Z));m:PivotTo(frame*m:GetPivot())
 for _,p in m:GetDescendants()do if p:IsA("BasePart")then p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false end end
 m.Parent=parent;return m
end
function M:ClearEffect(p)
 self.Effects[p]=nil;p:SetAttribute("LemonadeUntil",nil);p:SetAttribute("LemonadeStartedAt",nil)
end
function M:Valid(p)
 local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 return p.Parent==Players and self.Context.IsActive(p)and not self.Context.IsBusy()and h and h.Health>0 and r
  and not p:GetAttribute("RescueState")and not p:GetAttribute("BossGrabbedBy")and not p:GetAttribute("CarryingPlayerUserId")
  and(p:GetAttribute("SpawnTransitionUntil")or 0)<=workspace:GetServerTimeNow()
end
function M:MakeTool(id)
 local template=SS:FindFirstChild("LemonadeCupTemplate");if not template then return end
 local t=Instance.new("Tool");t.Name="Duck's Lemonade";t.ToolTip="Drink: faster health recovery and vivid colors for 20 seconds.";t.CanBeDropped=false;t:SetAttribute("LemonadeId",id)
 local h=Instance.new("Part");h.Name="Handle";h.Size=Vector3.new(.2,.2,.2);h.Transparency=1;h.CanCollide=false;h.CanTouch=false;h.CanQuery=false;h.Massless=true;h.Parent=t
 local v=place(template,t,.85,CFrame.new(0,-.425,0),"Cup")
 for _,p in v:GetDescendants()do if p:IsA("BasePart")then p.Anchored=false;p.Massless=true;local w=Instance.new("WeldConstraint");w.Part0=h;w.Part1=p;w.Parent=p end end
 t.Grip=CFrame.new(0,-.1,0)
 t.Activated:Connect(function()local p=Players:GetPlayerFromCharacter(t.Parent);if p then self:Use(p,t)end end)
 return t
end
function M:SyncTools(p)
 local d=self.Context.GetData(p);local bag=p:FindFirstChildOfClass("Backpack");if not d or not bag then return end
 local wanted={};for _,id in d.lemonades or{}do wanted[id]=true end
 local seen={}
 for _,c in {p.Character,bag,p:FindFirstChild("StarterGear")}do if c then
  for _,t in c:GetChildren()do local id=idOf(t);if id then if c.Name=="StarterGear"or not wanted[id]or seen[id]then t:Destroy()else seen[id]=true end end end
 end end
 for id in wanted do if not seen[id]then local t=self:MakeTool(id);if t then t.Parent=bag end end end
end
function M:Reset(p)
 local d=self.Context.GetData(p);if d then d.lemonades={}end
 self:ClearEffect(p);self:SyncTools(p);self.LastBuy[p]=nil
end
function M:Purchase(p)
 local vendor=self.Vendor;local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not vendor or vendor.Parent~=self.Context.World()or not self:Valid(p)or not root then return false end
 local target=vendor:FindFirstChild("Interact");if not target or(root.Position-target.Position).Magnitude>11 then return false end
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={p.Character,vendor};ray.RespectCanCollide=true
 if workspace:Raycast(root.Position,target.Position-root.Position,ray)then return false end
 local now=os.clock();if now-(self.LastBuy[p]or -math.huge)<.8 then return false end;self.LastBuy[p]=now
 local d=self.Context.GetData(p);local bag=p:FindFirstChildOfClass("Backpack")
 if not d or not bag then return false end
 local scrap=vendor:GetAttribute("PaymentKind")=="Scrap"
 local scrapIndex,record
 if scrap then
  local held=p.Character:FindFirstChildOfClass("Tool")
  local heldId=held and held:GetAttribute("HouseholdItemId")
  for i,r in ipairs(d.householdItems or{})do
   if ScrapKinds[r.kind]and(r.count or 1)>0 then
    if not scrapIndex or r.id==heldId then scrapIndex,record=i,r end
    if r.id==heldId then break end
   end
  end
  if not record then self.Context.Notify(p,"Trade one scrap item: a salvage camera, watch, or radio.");return false end
 end
 local freedSlot=record and(record.count or 1)==1 and 1 or 0
 if self.Context.InventoryCount(d)-freedSlot>=self.Config.MaxInventoryItems then self.Context.Notify(p,"Your bag is full.");return false end
 if not scrap and(d.banked or 0)<self.Settings.Price then self.Context.Notify(p,"The duck needs 1 Blop for a lemonade.");return false end
 local id=Http:GenerateGUID(false);local t=self:MakeTool(id);if not t then return false end
 -- No yielding between validation, inventory grant, and debit.
 if scrap then
  if(record.count or 1)>1 then record.count-=1 else table.remove(d.householdItems,scrapIndex)end
  self.Context.SyncItems(p)
 else d.banked-=self.Settings.Price end
 d.lemonades=d.lemonades or{};table.insert(d.lemonades,id);t.Parent=bag
 local h=p.Character:FindFirstChildOfClass("Humanoid");if h then h:EquipTool(t)end
 self.Context.Notify(p,scrap and "Traded 1 scrap item for lemonade. Use the cup to drink!"or "Lemonade bought for 1 Blop. Use the cup to drink!");return true
end
function M:DropEquipped(player, knockedLoose)
	if not self:Valid(player) then return false end
	local character = player.Character
	local tool = character:FindFirstChildOfClass("Tool")
	local id = tool and idOf(tool)
	local data = self.Context.GetData(player)
	local index = id and data and table.find(data.lemonades or {}, id)
	local template = index and SS:FindFirstChild("LemonadeCupTemplate")
	if not template then return false end

	local root = character.HumanoidRootPart
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = {character}
	ray.RespectCanCollide = true
	local forward = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	forward = forward.Magnitude > .01 and forward.Unit or Vector3.new(0, 0, -1)
	local wall = workspace:Raycast(root.Position, forward * 3, ray)
	local point = knockedLoose and root.Position or (root.Position + forward * (wall and math.max(0, wall.Distance - .8) or 3))
	local ground = workspace:Raycast(point + Vector3.yAxis, -Vector3.yAxis * 11, ray)
	if knockedLoose and (not ground or ground.Normal.Y < .5) then
		ground = workspace:Raycast(root.Position, -Vector3.yAxis * 9, ray)
	end
	if not ground or ground.Normal.Y < .5 then return false end

	local world = self.Context.World()
	local cup = place(template, nil, .85, CFrame.new(ground.Position), "DroppedLemonade")
	local anchor = cup.PrimaryPart or cup:FindFirstChildWhichIsA("BasePart", true)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Pick up"
	prompt.ObjectText = "Duck's Lemonade"
	prompt.MaxActivationDistance = 9
	prompt.HoldDuration = .15
	prompt.Parent = anchor
	local claimed = false
	prompt.Triggered:Connect(function(collector)
		if claimed or cup.Parent ~= world or not self:Valid(collector) then return end
		local collectorData = self.Context.GetData(collector)
		local collectorRoot = collector.Character.HumanoidRootPart
		if not collectorData or not collector:FindFirstChildOfClass("Backpack")
			or (collectorRoot.Position - anchor.Position).Magnitude > 11
			or self.Context.InventoryCount(collectorData) >= self.Config.MaxInventoryItems then return end
		ray.FilterDescendantsInstances = {collector.Character, cup}
		if workspace:Raycast(collectorRoot.Position, anchor.Position - collectorRoot.Position, ray) then return end
		claimed = true
		collectorData.lemonades = collectorData.lemonades or {}
		table.insert(collectorData.lemonades, id)
		cup:Destroy()
		self:SyncTools(collector)
		self.Context.Notify(collector, "Lemonade picked up.")
	end)
	table.remove(data.lemonades, index)
	tool:Destroy()
	cup.Parent = world
	self.Context.Notify(player, "Lemonade dropped.")
	return true
end

function M:Use(p,t)
 if not self:Valid(p)or t.Parent~=p.Character then return false end
 local d=self.Context.GetData(p);local id=idOf(t);local index=d and id and table.find(d.lemonades or{},id);if not index then return false end
 table.remove(d.lemonades,index);t.Enabled=false
 local now=workspace:GetServerTimeNow();self.Effects[p]={Until=now+self.Settings.Duration,Last=now,Rate=self.Settings.BonusHealthPerSecond,Character=p.Character}
 p:SetAttribute("LemonadeStartedAt",now);p:SetAttribute("LemonadeUntil",now+self.Settings.Duration)
 t.Grip=CFrame.new(0,-.45,.45)*CFrame.Angles(math.rad(-55),0,0)
 task.delay(.65,function()if t.Parent then t:Destroy()end end)
 self.Context.Notify(p,"Refreshing! Faster health recovery and vivid colors for 20 seconds.");return true
end
function M:Step()
 local now=workspace:GetServerTimeNow()
 for p,e in self.Effects do
  local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
  if not self.Context.IsActive(p)or not c or c~=e.Character or not h or h.Health<=0 then self:ClearEffect(p)
  else
   local dt=math.max(0,math.min(now,e.Until)-e.Last);e.Last=now
   if not self.Context.IsBusy()and not p:GetAttribute("RescueState")and not p:GetAttribute("BossGrabbedBy")then h.Health=math.min(h.MaxHealth,h.Health+e.Rate*dt)end
   if now>=e.Until then self:ClearEffect(p)end
  end
 end
end
function M:Build(world,frame,paymentKind)
 local stand=SS:FindFirstChild("LemonadeStandTemplate");local duck=SS:FindFirstChild("LemonadeDuckTemplate");if not stand or not duck then return end
 local scrap=paymentKind=="Scrap"
 local m=Instance.new("Model");m.Name="DuckLemonadeStand";m:SetAttribute("Price",scrap and 1 or self.Settings.Price);m:SetAttribute("PaymentKind",scrap and "Scrap"or "Blops");m:SetAttribute("PairedVendor",true)
 place(stand,m,10,frame,"Stand")
 place(duck,m,6.6,frame*CFrame.new(0,0,DuckSetback),"Duck")
 local function part(name,size,cf,collide)
  local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=frame*cf;p.Transparency=1;p.Anchored=true;p.CanCollide=collide;p.CanTouch=false;p.Parent=m;return p
 end
 part("CounterCollision",Vector3.new(7.5,3.6,1.7),CFrame.new(0,1.8,-.25),true)
 for _,x in {-3.25,3.25}do part("PostCollision",Vector3.new(.5,4.1,.6),CFrame.new(x,5.6,-.1),true)end
 local target=part("Interact",Vector3.new(.2,.2,.2),CFrame.new(0,4.4,-1.25),false)
 local prompt=Instance.new("ProximityPrompt");prompt.Name="BuyLemonade";prompt.ActionText=scrap and "Trade 1 scrap item"or "Buy lemonade · 1 Blop";prompt.ObjectText="Duck's Lemonade";prompt.MaxActivationDistance=9;prompt.HoldDuration=.35;prompt.RequiresLineOfSight=false;prompt.Parent=target
 prompt.Triggered:Connect(function(p)if self.Vendor==m then self:Purchase(p)end end)
 m:SetAttribute("CustomerPosition",(frame*CFrame.new(0,3,-4.5)).Position);m.WorldPivot=frame;m.Parent=world;self.Vendor=m;return m
end
function M:Candidate(world,point,yaw)
 local excluded={};for _,p in Players:GetPlayers()do if p.Character then table.insert(excluded,p.Character)end end
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances=excluded;ray.RespectCanCollide=true
 local hit=workspace:Raycast(point+Vector3.new(0,5,0),Vector3.new(0,-16,0),ray)
 if not hit or not hit.Instance:IsDescendantOf(world)or hit.Normal.Y<.97 then return end
 local cabin=world:FindFirstChild("SafeCabin");if cabin and hit.Instance:IsDescendantOf(cabin)then return end
 local f=CFrame.new(hit.Position+Vector3.new(0,.035,0))*CFrame.Angles(0,yaw,0)
 for _,offset in {Vector3.new(-4,0,-2),Vector3.new(4,0,-2),Vector3.new(-4,0,3.5),Vector3.new(4,0,3.5),Vector3.new(-1.65,0,DuckRearEdge),Vector3.new(1.65,0,DuckRearEdge),Vector3.new(0,0,-5),Vector3.new(-2,0,-5),Vector3.new(2,0,-5)}do
  local p=(f*CFrame.new(offset)).Position;local h=workspace:Raycast(p+Vector3.new(0,1,0),Vector3.new(0,-2,0),ray)
  if not h or h.Normal.Y<.97 or math.abs(h.Position.Y-hit.Position.Y)>.3 then return end
 end
 local overlap=OverlapParams.new();overlap.FilterType=Enum.RaycastFilterType.Exclude;overlap.FilterDescendantsInstances=excluded
 local standHalfDepth = 3.75
 local duckSpaceDepth = DuckRearEdge - standHalfDepth
 local spaces = {
  {CFrame.new(0,5.2,0), Vector3.new(8.4,10,standHalfDepth*2)},
  {CFrame.new(0,3.4,standHalfDepth+duckSpaceDepth/2), Vector3.new(3.6,6.7,duckSpaceDepth)},
 }
 for _,space in ipairs(spaces) do
  for _,part in workspace:GetPartBoundsInBox(f*space[1],space[2],overlap) do
   if part.CanCollide then return end
  end
 end
 local customer=(f*CFrame.new(0,3,-5)).Position
 local truck=world:FindFirstChild("SafeCabin");local floor=truck and truck:FindFirstChild("Floor")
 if floor then
  local start=(floor.CFrame*CFrame.new(0,4,-40)).Position
  local path=Paths:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true,WaypointSpacing=5})
  local ok=pcall(function()path:ComputeAsync(start,customer)end)
  if not ok or path.Status~=Enum.PathStatus.Success then return end
 end
 return f
end
function M:BeginLevel(world,level,seed)
 self.Vendor=nil;local rng=Random.new((seed+918731)%2147483647);local candidates={}
 local sites=world:FindFirstChild("ExpeditionSupplySites")or world:FindFirstChild("SewerSupplySites")
 if sites then for _,s in sites:GetChildren()do if s:IsA("BasePart")then table.insert(candidates,s.Position)end end end
 for _,o in world:GetChildren()do if o:GetAttribute("FuelCellId")then table.insert(candidates,o:GetPivot().Position)end end
 local radius=self.Context.Radius()
 for i=1,90 do local a=rng:NextNumber(0,math.pi*2);local r=rng:NextNumber(45,math.max(46,radius-25));table.insert(candidates,Vector3.new(math.cos(a)*r,0,math.sin(a)*r))end
 -- Wide walkable space beside the truck remains eligible on narrow mountain maps.
 local truck=world:FindFirstChild("SafeCabin");local floor=truck and truck:FindFirstChild("Floor")
 if floor then for _,x in {-24,24,-32,32}do for _,z in {-32,-16,0,16}do table.insert(candidates,(floor.CFrame*CFrame.new(x,-floor.Size.Y/2,z)).Position)end end end
 for i=#candidates,2,-1 do local j=rng:NextInteger(1,i);candidates[i],candidates[j]=candidates[j],candidates[i]end
 for _,p in candidates do
  for _,a in {0,math.pi/2,math.pi,math.pi*1.5}do
   local f=self:Candidate(world,p,a)
   if f then return self:Build(world,f)end
  end
 end
 warn("[LemonadeDuck] No safe reachable vendor site on map "..level);return nil
end
function M.new(config,context)
 local self=setmetatable({Config=config,Settings=config.Lemonade,Context=context,Effects={},LastBuy={}},M)
 local function connect(p)p.CharacterRemoving:Connect(function()self:ClearEffect(p)end)end
 for _,p in Players:GetPlayers()do connect(p)end;Players.PlayerAdded:Connect(connect)
 Players.PlayerRemoving:Connect(function(p)self:ClearEffect(p);self.LastBuy[p]=nil end)
 local elapsed=0;Run.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed>=.25 then elapsed=0;self:Step()end end)
 return self
end
return M
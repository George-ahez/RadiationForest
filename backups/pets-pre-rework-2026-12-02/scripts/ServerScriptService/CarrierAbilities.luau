-- Server-owned expedition equipment and single-claim supply retrieval.
local Players=game:GetService('Players')
local RunService=game:GetService('RunService')
local Tags=game:GetService('CollectionService')
local RS=game:GetService('ReplicatedStorage')
local Rules=require(RS.Shared.CarrierRules)
local Catalog=require(RS.Shared.PetCatalog)
local Carrier={};Carrier.__index=Carrier
local drops=setmetatable({},{__mode='k'})
function Carrier.RegisterDrop(model,claim)
 drops[model]=claim;Tags:AddTag(model,'CarrierSupplyDrop')
 model.Destroying:Once(function()drops[model]=nil end)
end
function Carrier.new(context)
 local self=setmetatable({context=context,tasks={},last={},ready={}},Carrier)
 self.pet=context.Pet or require(script.Parent.OverallInventory).EquippedPet
 self.follower=context.Follower or require(script.Parent.PetFollower)
 if not context.Manual then
  local remote=context.Remotes:FindFirstChild('CarrierRequest')or Instance.new('RemoteEvent')
  remote.Name='CarrierRequest';remote.Parent=context.Remotes
  remote.OnServerEvent:Connect(function(p,action,arg)self:Request(p,action,arg)end)
  local elapsed=0
  RunService.Heartbeat:Connect(function(dt)elapsed+=dt;if elapsed<.1 then return end;elapsed=0;self:Update()end)
  Players.PlayerRemoving:Connect(function(p)self:Cancel(p);self.last[p]=nil;self.ready[p]=nil end)
 end
 return self
end
function Carrier:Pet(p)
 local pet=self.pet(p)
 return pet and Catalog[pet.speciesId]and Catalog[pet.speciesId].Class=='Carrier'and pet or nil
end
function Carrier:Valid(p)
 return self.context.IsActive(p)and not self.context.IsBusy()and self.context.Alive(p)
  and not p:GetAttribute('BossGrabbedBy')and not p:GetAttribute('GrasslurkerAttached')
  and(p:GetAttribute('SpawnTransitionUntil')or 0)<=workspace:GetServerTimeNow()
  and self:Pet(p)~=nil and self.follower.GetVisual(p)~=nil
end
function Carrier:Cargo(p)
 local d=self.context.GetData(p);if not d then return nil end
 d.carrierCargo=d.carrierCargo or{};return d.carrierCargo
end
function Carrier:CanStore(p,kind)
 local pet=self:Pet(p);local cargo=self:Cargo(p)
 return self:Valid(p)and Rules.Equipment(kind)and cargo~=nil and #cargo<Rules.Capacity(pet.evolutionTier)
end
function Carrier:StoreRecord(p,kind,value)
 if not self:CanStore(p,kind)then return false end
 table.insert(self:Cargo(p),{kind=kind,value=value});return true
end
function Carrier:Sync(p,message)
 local pet=self:Pet(p);local cargo=self:Cargo(p)or{}
 p:SetAttribute('CarrierCapacity',pet and Rules.Capacity(pet.evolutionTier)or 0)
 p:SetAttribute('CarrierInMission',self.context.IsActive(p)and pet~=nil)
 p:SetAttribute('CarrierFetchUnlocked',pet~=nil and pet.evolutionTier>=Rules.FetchTier)
 p:SetAttribute('CarrierRescueUnlocked',pet~=nil and pet.evolutionTier>=Rules.RescueTier)
 p:SetAttribute('CarrierFetchReadyAt',self.ready[p]or 0)
 p:SetAttribute('CarrierFetching',self.tasks[p]~=nil)
 for i=1,2 do p:SetAttribute('CarrierPocket'..i,cargo[i]and Rules.Name(cargo[i])or nil)end
 if message then self.context.Notify(p,message,4)end
end
function Carrier:Stow(p)
 local d=self.context.GetData(p);local tool=p.Character and p.Character:FindFirstChildOfClass('Tool')
 if not d or not tool then return false,'Equip a glowstick, flare gun or baseball bat first.'end
 local kind,value,index
 if tool:GetAttribute('GlowStick')and d.glowSticks>0 then kind,value='GlowStick',true
 elseif tool:GetAttribute('BaseballBatId')==d.baseballBat and d.baseballBat then kind,value='BaseballBat',d.baseballBat
 elseif tool:GetAttribute('FlareGunId')then
  for i,r in ipairs(d.flareGuns or{})do if r.id==tool:GetAttribute('FlareGunId')then kind,value,index='FlareGun',r,i;break end end
 end
 if not kind then return false,'Carrier pockets hold vending equipment only.'end
 if not self:StoreRecord(p,kind,value)then return false,'No unlocked empty Carrier pocket.'end
 if kind=='GlowStick'then d.glowSticks-=1 elseif kind=='BaseballBat'then d.baseballBat=nil else table.remove(d.flareGuns,index)end
 tool:Destroy();self.context.SyncTools(p);return true,'Equipment stored with your Carrier.'
end
function Carrier:Retrieve(p,index)
 if type(index)~='number'or index%1~=0 or index<1 or index>2 then return false end
 local d=self.context.GetData(p);local cargo=self:Cargo(p);local r=cargo and cargo[index]
 if not r then return false,'That pocket is empty.'end
 if self.context.InventoryCount(d)>=self.context.BagCapacity then return false,'Make one space in your bag before taking this equipment.'end
 if r.kind=='BaseballBat'and d.baseballBat then return false,'Put away or drop your current bat first.'end
 table.remove(cargo,index)
 if r.kind=='GlowStick'then d.glowSticks+=1
 elseif r.kind=='BaseballBat'then d.baseballBat=r.value
 else d.flareGuns=d.flareGuns or{};table.insert(d.flareGuns,r.value)end
 self.context.SyncTools(p);return true,'Equipment returned to your bag.'
end
function Carrier:ClearSight(p,model,from,to)
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.RespectCanCollide=true
 local ignore={model,p.Character,self.follower.GetVisual(p)}
 for _,other in ipairs(Players:GetPlayers())do if other.Character then table.insert(ignore,other.Character)end end
 ray.FilterDescendantsInstances=ignore
 return workspace:Raycast(from,to-from,ray)==nil
end
function Carrier:FetchValid(p,model)
 if typeof(model)~='Instance'or not model:IsA('Model')or not drops[model]
  or not model:IsDescendantOf(self.context.World())or not model.PrimaryPart then return false end
 local pet=self:Pet(p);local root=p.Character and p.Character:FindFirstChild('HumanoidRootPart')
 if not root or not pet or pet.evolutionTier<Rules.FetchTier or not self:Valid(p)
  or #self:Cargo(p)>=Rules.Capacity(pet.evolutionTier)or self.context.Rescue.carrying[p]then return false end
 local point=model.PrimaryPart.Position
 return(root.Position-point).Magnitude<=Rules.FetchRange
  and self:ClearSight(p,model,root.Position,point+Vector3.new(0,.4,0))
end
function Carrier:Fetch(p,model)
 if self.tasks[p]or(self.ready[p]or 0)>workspace:GetServerTimeNow()then return false,'Supply Fetch is recovering.'end
 if not self:FetchValid(p,model)then return false,'Face a nearby dropped supply with a clear path and an empty pocket.'end
 local center=self.follower.Center(p);local point=model.PrimaryPart.Position+Vector3.new(0,1.3,0)
 if not center or not self:ClearSight(p,model,center.Position,point)then return false,'Your pet needs a clear route to that supply.'end
 self.tasks[p]={model=model,petId=self:Pet(p).id,character=p.Character,map=self.context.MapId(),endsAt=os.clock()+Rules.FetchTimeout}
 self.ready[p]=workspace:GetServerTimeNow()+Rules.FetchCooldown
 return true,'Fetching supply…'
end
function Carrier:Cancel(p)
 self.tasks[p]=nil;self.follower.CarrierTarget(p,nil)
end
function Carrier:Request(p,action,arg)
 local now=os.clock();if now-(self.last[p]or -math.huge)<.25 then return end;self.last[p]=now
 if not self:Valid(p)then return end
 local ok,message
 if action=='Stow'then ok,message=self:Stow(p)
 elseif action=='Take'then ok,message=self:Retrieve(p,arg)
 elseif action=='Fetch'then ok,message=self:Fetch(p,arg)
 elseif action=='Rescue'then
  local pet=self:Pet(p)
  if pet.evolutionTier>=Rules.RescueTier and not self.tasks[p]then
   ok=self.context.Rescue:PetCarryNearest(p,pet.id)
   message=ok and'Escort your Carrier into the truck, then revive your teammate.'or'Move beside a downed teammate outside the truck.'
  end
 elseif action=='DropRescue'then ok=self.context.Rescue:DropCarried(p)end
 self:Sync(p,message)
end
function Carrier:Update()
 for p,t in pairs(self.tasks)do
  local pet=self:Pet(p);local model=t.model
  if os.clock()>t.endsAt or p.Character~=t.character or self.context.MapId()~=t.map
   or not pet or pet.id~=t.petId or not self:FetchValid(p,model)then
   self:Cancel(p);self:Sync(p,'Fetch cancelled; the supply was left in place.')
  else
   local center=self.follower.Center(p);local point=model.PrimaryPart.Position+Vector3.new(0,1.3,0)
   if not center or not self:ClearSight(p,model,center.Position,point)then self:Cancel(p)
   else
    self.follower.CarrierTarget(p,CFrame.lookAt(point,point+p.Character.HumanoidRootPart.CFrame.LookVector),Rules.FetchSpeed)
    if(center.Position-point).Magnitude<1.8 then
     local claim=drops[model];local ok=claim and claim(p,true)
     self:Cancel(p);self:Sync(p,ok and'Supply fetched into a Carrier pocket.'or'That supply is no longer available.')
    end
   end
  end
 end
 for _,p in ipairs(self.context.Members())do self:Sync(p)end
end
function Carrier:Reset(p,success)
 self:Cancel(p);local d=self.context.GetData(p)
 if d then
  if success then for _,r in ipairs(d.carrierCargo or{})do if r.kind=='GlowStick'then d.glowSticks+=1 end end end
  d.carrierCargo={};self.context.SyncTools(p)
 end
 self:Sync(p)
end
return Carrier

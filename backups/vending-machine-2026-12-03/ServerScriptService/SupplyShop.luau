-- Supply prices and grants stay authoritative on the server.
local Players=game:GetService("Players")
local Shop={};Shop.__index=Shop
local Definitions={
 {Id="EnergyShot",Name="Energy Shot",Description="Single-use energy injector. +40% movement speed for 10 seconds; does not stack."},
 {Id="GlowStick",Name="Glow stick",Description="Portable light. Equip and drop it to mark a route."},
 {Id="FlareGun",Name="Flare gun",Description="Launch a bright signal flare to light the surrounding area."},
 {Id="BaseballBat",Name="Baseball bat",Description="Drive off teammate mimics with two hits."},
 {Id="ShoppingCart",Name="Shopping cart",Description="Shared expedition cart. Spawns beside this vending machine; use the rear loading ramp. Carries fuel and one loot box."},
}
function Shop:Price(id)
 if id=="EnergyShot"then return self.Config.EnergyShot.Price end
 if id=="GlowStick"then return self.Config.GlowStickPrice end
 if id=="FlareGun"then return self.Config.FlareGun.Price end
 if id=="BaseballBat"then return self.Config.TeammateMimic.Price end
 if id=="ShoppingCart"then return self.Config.ShoppingCart.Price end
end
function Shop:Owned(data,id)
 if id=="EnergyShot"then return data and #(data.energyShots or{})or 0 end
 if id=="ShoppingCart"then return self.Context.HasCart()and 1 or 0 end
 if not data then return 0 end
 return id=="GlowStick"and(data.glowSticks or 0)or id=="FlareGun"and #(data.flareGuns or{})or id=="BaseballBat"and(data.baseballBat and 1 or 0)or 0
end
function Shop:Availability(player)
 local c=self.Context
 if player.Parent~=Players then return false,"Unavailable","Player unavailable."end
 local char=player.Character;local h=char and char:FindFirstChildOfClass("Humanoid");local root=char and char:FindFirstChild("HumanoidRootPart")
 if not h or not root or h.Health<=0 then return false,"Unavailable","Supplies are unavailable while you are down."end
 if not c.IsActive(player)then return false,"ExpeditionOnly","Supplies are available during an expedition."end
 if c.IsBusy()or player:GetAttribute("RescueState")or player:GetAttribute("BossGrabbedBy")or player:GetAttribute("CarryingPlayerUserId")
  or(player:GetAttribute("SpawnTransitionUntil")or 0)>workspace:GetServerTimeNow()then
  return false,"Busy","Finish your current action before buying supplies."
 end
 if not c.InTruck(player)then return false,"TruckOnly","Enter the expedition truck to buy supplies."end
 local world=c.World()
 local truck=world and world:FindFirstChild("SafeCabin")
 local machine=truck and truck:FindFirstChild("PurchaseFlareButton")
 if not machine or(root.Position-machine.Position).Magnitude>10 or math.abs(root.Position.Y-machine.Position.Y)>4.5 then
  return false,"VendingOnly","Approach the vending machine inside the truck."
 end
 local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={char,machine};ray.RespectCanCollide=true
 if workspace:Raycast(root.Position,machine.Position-root.Position,ray)then return false,"VendingOnly","Move in front of the vending machine."end
 if not player:FindFirstChildOfClass("Backpack")or not c.GetData(player)then return false,"Unavailable","Your bag is not ready yet."end
 return true,nil,"Spend Blops on temporary equipment for this expedition."
end
function Shop:Snapshot(player)
 local d=self.Context.GetData(player)
 local available,reason,message=self:Availability(player)
 local used=d and self.Context.InventoryCount(d)or 0
 local balance=d and(d.banked or 0)or 0
 local items={}
 for _,definition in ipairs(Definitions)do
  local owned=self:Owned(d,definition.Id)
  local price=self:Price(definition.Id)
  local code=reason
  if available then
   if definition.Id=="ShoppingCart"and self.Config.ShoppingCart.Enabled==false then code="Disabled"
   elseif definition.Id=="ShoppingCart"and owned>0 then code="Deployed"
   elseif definition.Id=="BaseballBat"and owned>0 then code="Owned"
   elseif definition.Id~="ShoppingCart"and used>=self.Config.MaxInventoryItems then code="Full"
   elseif balance<price then code="Funds"end
  end
  table.insert(items,{id=definition.Id,name=definition.Name,description=definition.Description,price=price,owned=owned,enabled=code==nil,reason=code,
   details=definition.Id=="FlareGun"and(tostring(self.Config.FlareGun.Shots).." flares per gun")or definition.Id=="ShoppingCart"and(tostring(self.Config.ShoppingCart.FuelCapacity).." fuel spaces + 1 box; one cart per party.")or nil})
 end
 return{active=self.Context.IsActive(player)==true,available=available,reason=reason,message=message,
  credits=balance,used=used,capacity=self.Config.MaxInventoryItems,items=items}
end
function Shop:Buy(player,id,requestId)
 if type(id)~="string"or not self:Price(id)or type(requestId)~="string"or #requestId<8 or #requestId>80 then
  return{ok=false,message="Unknown supply request.",snapshot=self:Snapshot(player)}
 end
 self.Receipts[player]=self.Receipts[player]or{}
 local receipts=self.Receipts[player]
 for _,receipt in ipairs(receipts)do if receipt.id==requestId then
  return{ok=receipt.item==id and receipt.ok,message=receipt.item==id and receipt.message or"That request was already used.",snapshot=self:Snapshot(player)}
 end end
 local now=os.clock()
 if self.Pending[player]or now-(self.LastBuy[player]or -math.huge)<self.Cooldown then
  return{ok=false,message="Please wait a moment before buying again.",snapshot=self:Snapshot(player)}
 end
 self.LastBuy[player]=now
 local snapshot=self:Snapshot(player);local selected
 for _,item in ipairs(snapshot.items)do if item.id==id then selected=item end end
 local ok,message=false,nil
 if not selected.enabled then
  message=selected.reason=="Deployed"and"Your party already has a cart deployed."
   or selected.reason=="Owned"and"You already have a baseball bat."
   or selected.reason=="Full"and"Your bag is full. Drop or deposit an item first."
   or selected.reason=="Funds"and("You need %d Blops."):format(selected.price)or snapshot.message
 else
  self.Pending[player]=true
  local worked,result=pcall(self.Context.Purchase,player,id)
  self.Pending[player]=nil
  ok=worked and result==true
  message=ok and(id=="ShoppingCart"and"Shopping cart ready beside the vending machine. Use the rear loading ramp."or(selected.name.." purchased for this expedition."))or"Purchase could not be confirmed. Check your supplies before trying again."
  if not worked then warn("[SupplyShop] Purchase callback failed: "..tostring(result))end
 end
 table.insert(receipts,{id=requestId,item=id,ok=ok,message=message})
 if #receipts>16 then table.remove(receipts,1)end
 return{ok=ok,message=message,snapshot=self:Snapshot(player)}
end
function Shop.new(config,context)
 local self=setmetatable({Config=config,Context=context,Pending={},LastBuy={},Receipts={},Cooldown=.55},Shop)
 local remotes=game.ReplicatedStorage:WaitForChild("GameRemotes")
 local function remote(name)
  local r=remotes:FindFirstChild(name)or Instance.new("RemoteFunction");r.Name=name;r.Parent=remotes;return r
 end
 remote("GetExpeditionSupplyShop").OnServerInvoke=function(p)return self:Snapshot(p)end
 remote("BuyExpeditionSupply").OnServerInvoke=function(p,id,requestId)return self:Buy(p,id,requestId)end
 self.Leaving=Players.PlayerRemoving:Connect(function(p)self.Pending[p]=nil;self.LastBuy[p]=nil;self.Receipts[p]=nil end)
 return self
end
return Shop


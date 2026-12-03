-- Supply cards attached only to the expedition vending-machine HUD.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local UI=require(script.Parent.CollectionStationUI)
local Client={}
function Client.Attach(window)
 local self={Window=window,Cards={},Busy=false,Fetching=false,State={}}
 local remotes=RS:WaitForChild("GameRemotes")
 local get=remotes:WaitForChild("GetExpeditionSupplyShop")
 local buy=remotes:WaitForChild("BuyExpeditionSupply")
 local shop=UI.Section(window.Body,"ExpeditionSupplies",430,-1)
 UI.Text(shop,"Heading","VENDING MACHINE",UDim2.fromOffset(12,10),UDim2.new(.63,-12,0,24),15)
 local credits=UI.Text(shop,"Credits","0 BLOPS",UDim2.new(.63,0,0,10),UDim2.new(.37,-12,0,24),14,Color3.fromRGB(148,224,178))
 credits.TextXAlignment=Enum.TextXAlignment.Right
 local eligibility=UI.Text(shop,"Availability","Loading supplies...",UDim2.fromOffset(12,39),UDim2.new(1,-24,0,34),12,UI.Muted)
 local feedback=UI.Text(shop,"Feedback","",UDim2.fromOffset(12,386),UDim2.new(1,-24,0,40),12,UI.Muted)
 local function layout()
  local compact=window.Body.AbsoluteSize.X<500
  local height=compact and 128 or 108
  for i,entry in ipairs(self.Cards)do
   entry.Frame.Position=UDim2.fromOffset(8,78+(i-1)*(height+8));entry.Frame.Size=UDim2.new(1,-16,0,height)
  end
  local y=78+#self.Cards*(height+8)
  feedback.Position=UDim2.fromOffset(12,y+3);shop.Size=UDim2.new(1,-8,0,y+51)
 end
 local function render(snapshot)
  if type(snapshot)~="table"then return end
  self.Snapshot=snapshot
  credits.Text=("%d BLOPS"):format(snapshot.credits or 0)
  eligibility.Text=snapshot.message or"Enter the truck to buy supplies."
  for i,item in ipairs(snapshot.items or{})do
   local entry=self.Cards[i]
   if not entry then
    local frame=Instance.new("Frame");frame.Name=item.id.."Card";frame.BackgroundColor3=Color3.fromRGB(28,38,40);frame.BorderSizePixel=0;frame.Parent=shop;UI.Corner(frame,8)
    local title=UI.Text(frame,"Name","",UDim2.fromOffset(12,9),UDim2.new(1,-142,0,24),16)
    local description=UI.Text(frame,"Description","",UDim2.fromOffset(12,35),UDim2.new(1,-148,1,-42),12,UI.Muted)
    local price=UI.Text(frame,"Price","",UDim2.new(1,-132,0,10),UDim2.fromOffset(120,20),12)
    price.TextXAlignment=Enum.TextXAlignment.Right
    local owned=UI.Text(frame,"Owned","",UDim2.new(1,-132,0,32),UDim2.fromOffset(120,16),10,UI.Muted)
    owned.TextXAlignment=Enum.TextXAlignment.Right
    local button=UI.Button(frame,"Buy"..item.id,"BUY",UDim2.new(1,-132,1,-54),UDim2.fromOffset(120,44),Color3.fromRGB(51,112,79));button.TextSize=12
    local id=item.id
    button.Activated:Connect(function()
     if self.Busy or not button.Active then return end
     self.Busy=true;render(self.Snapshot);feedback.Text="Buying supply...";feedback.TextColor3=UI.Muted
     local ok,result=pcall(function()return buy:InvokeServer(id,Http:GenerateGUID(false))end)
     self.Busy=false
     if ok and type(result)=="table"then
      feedback.Text=result.message or"";feedback.TextColor3=result.ok and Color3.fromRGB(148,224,178)or Color3.fromRGB(245,179,149)
      if result.snapshot then render(result.snapshot)end
     else
      feedback.Text="Could not confirm purchase. Check your bag before trying again."
      feedback.TextColor3=Color3.fromRGB(245,179,149);render(self.Snapshot)
     end
    end)
    entry={Frame=frame,Title=title,Description=description,Price=price,Owned=owned,Button=button};self.Cards[i]=entry
   end
   entry.Title.Text=item.name
   entry.Description.Text=item.description..(item.details and("\n"..item.details)or"")
   entry.Price.Text=("%d BLOPS"):format(item.price)
   entry.Owned.Text=item.id=="ShoppingCart"and((item.owned or 0)>0 and"Party cart deployed"or"Party cart: none")or("Carrying: %d"):format(item.owned or 0)
   local enabled=item.enabled and not self.Busy
   entry.Button.Active=enabled;entry.Button.AutoButtonColor=enabled
   entry.Button.BackgroundColor3=enabled and Color3.fromRGB(51,112,79)or Color3.fromRGB(64,72,73)
   entry.Button.Text=self.Busy and"PLEASE WAIT"or item.enabled and"BUY"
    or item.reason=="Deployed"and"CART DEPLOYED"or item.reason=="Owned"and"ALREADY CARRYING"or item.reason=="Full"and"BAG FULL"or item.reason=="Funds"and"NEED BLOPS"
    or item.reason=="ExpeditionOnly"and"EXPEDITION ONLY"or item.reason=="TruckOnly"and"TRUCK ONLY"or item.reason=="VendingOnly"and"STEP CLOSER"or"UNAVAILABLE"
  end
  layout()
 end
 local function refresh()
  if self.Fetching or self.Busy or not window.Panel.Visible then return end
  self.Fetching=true
  local ok,value=pcall(function()return get:InvokeServer()end)
  self.Fetching=false
  if ok then render(value)else eligibility.Text="Supplies could not load. Close and reopen the vending machine."end
 end
 window.Panel:GetPropertyChangedSignal("Visible"):Connect(function()
  if window.Panel.Visible then
   feedback.Text="Temporary gear: removed before returning to the lobby.";task.spawn(refresh)
  end
 end)
 window.Body:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 remotes:WaitForChild("StateUpdate").OnClientEvent:Connect(function(state)
  self.State=state
  if window.Panel.Visible then task.spawn(refresh)end
 end)
 task.spawn(function()
  while window.Gui.Parent do
   if window.Panel.Visible then refresh()end
   task.wait(.8)
  end
 end)
 self.Refresh=refresh
 self.Render=render
 return self
end
return Client



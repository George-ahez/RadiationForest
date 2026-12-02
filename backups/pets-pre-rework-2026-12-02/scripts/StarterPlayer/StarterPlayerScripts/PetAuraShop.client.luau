-- Permanent pet auras and toppers from the lobby Store; shared companion visuals.
local RS=game:GetService("ReplicatedStorage")
local remotes=RS:WaitForChild("GameRemotes")
local shared=RS:WaitForChild("Shared")
local UI=require(shared:WaitForChild("CollectionStationUI"))
local AuraCatalog=require(shared:WaitForChild("PetAuraCatalog"))
local TopperCatalog=require(shared:WaitForChild("PetTopperCatalog"))
local Pets=require(shared:WaitForChild("PetCatalog"))
local AuraVisual=require(shared:WaitForChild("PetAuraVisual"))
local TopperVisual=require(shared:WaitForChild("PetTopperVisual"))
local window=UI.Create("PetAuraShopHUD","PET COSMETICS")
local overview=UI.Section(window.Body,"CosmeticPreview",235,0)
local preview=UI.Preview(overview,nil,UDim2.fromOffset(10,10),UDim2.new(.49,-15,1,-20))
local title=UI.Text(overview,"SelectedCosmetic","CHOOSE A COSMETIC",UDim2.new(.5,0,0,12),UDim2.new(.5,-12,0,46),18)
local detail=UI.Text(overview,"Description","Buy once. Use on any pet. Cosmetic only.",UDim2.new(.5,0,0,64),UDim2.new(.5,-12,0,145),13,UI.Muted)
local auraCards,topperCards,snapshot,busy,selectedAura,selectedTopper,signature={}, {}, nil, false, nil, nil, nil
local removeAura,removeTopper
local function showPreview()
 local auraId=selectedAura or(snapshot and snapshot.equippedAura)or AuraCatalog.Order[1]
 local topperId=selectedTopper or(snapshot and snapshot.equippedTopper)
 local aura=AuraCatalog.Items[auraId]
 local topper=topperId and TopperCatalog.Items[topperId]
 local pet=snapshot and snapshot.pet
 title.Text=(selectedTopper and topper and topper.Name)or(selectedAura and aura and aura.Name)or(topper and topper.Name)or(aura and aura.Name)or"CHOOSE A COSMETIC"
 title.TextColor3=(selectedTopper or(not selectedAura and topperId))and Color3.fromRGB(247,198,110)or(aura and aura.Color or UI.Cream)
 detail.Text=pet and("Preview on "..pet.displayName..".\nPermanent account unlocks. One aura and one topper can be equipped at a time.")
  or"Equip a pet at Pet Management to preview cosmetics.\nAuras and toppers are permanent and usable on any pet."
 local key=tostring(pet and pet.speciesId)..":"..tostring(auraId)..":"..tostring(topperId)
 if signature~=key then
  signature=key
  preview:SetKind(pet and Pets[pet.speciesId]and Pets[pet.speciesId].PreviewKind or nil)
  local world=preview.View:FindFirstChildOfClass("WorldModel")
  local model=world and world:FindFirstChildOfClass("Model")
  if model then AuraVisual.Apply(model,auraId);TopperVisual.Apply(model,topperId);preview:Fit()end
 end
end
local function render(value)
 if type(value)~="table"then return end
 snapshot=value
 window.Status.Text=UI.LoadStatus(value,("Essence: %d  •  Permanent pet cosmetics"):format(value.essence or 0))
 for id,card in pairs(auraCards)do
  local item=AuraCatalog.Items[id]
  local owned=value.ownedAuras and value.ownedAuras[id]
  local equipped=value.equippedAura==id
  card.State.Text=owned and(equipped and"EQUIPPED"or"OWNED / FREE TO SWITCH")or(item.Price.." ESSENCE")
  card.Action.Text=busy and"SAVING..."or(equipped and"EQUIPPED"or(owned and"EQUIP"or("BUY "..item.Price)))
  card.Action.Active=not busy and value.hasProfile==true and value.status~="saving"and not equipped
  card.Action.AutoButtonColor=card.Action.Active
 end
 for id,card in pairs(topperCards)do
  local item=TopperCatalog.Items[id]
  local owned=value.ownedToppers and value.ownedToppers[id]
  local equipped=value.equippedTopper==id
  card.State.Text=owned and(equipped and"EQUIPPED"or"OWNED / FREE TO SWITCH")or(item.Price.." ESSENCE")
  card.Action.Text=busy and"SAVING..."or(equipped and"EQUIPPED"or(owned and"EQUIP"or("BUY "..item.Price)))
  card.Action.Active=not busy and value.hasProfile==true and value.status~="saving"and not equipped
  card.Action.AutoButtonColor=card.Action.Active
 end
 local canChange=not busy and value.hasProfile==true and value.status~="saving"
 if removeAura then removeAura.Active=canChange and value.equippedAura~=nil;removeAura.AutoButtonColor=removeAura.Active end
 if removeTopper then removeTopper.Active=canChange and value.equippedTopper~=nil;removeTopper.AutoButtonColor=removeTopper.Active end
 showPreview()
end
local function act(id,purchase,kind)
 if busy or not snapshot or not snapshot.hasProfile then return end
 busy=true;render(snapshot)
 local prefix=kind=="topper"and"PetTopper"or"PetAura"
 task.spawn(function()
  local ok,response=pcall(function()
   return remotes[(purchase and"Purchase"or"Equip")..prefix]:InvokeServer(id)
  end)
  busy=false
  if not ok or type(response)~="table"then
   render(snapshot)
   window.Status.Text="Saving could not be confirmed. Retry this cosmetic; owned items never charge twice."
   return
  end
  render(response.snapshot)
  window.Status.Text=response.message or"Cosmetic collection refreshed."
 end)
end
for order,id in ipairs(AuraCatalog.Order)do
 local item=AuraCatalog.Items[id]
 local card=UI.Section(window.Body,id.."Aura",100,order)
 local dot=Instance.new("Frame");dot.Size=UDim2.fromOffset(10,70);dot.Position=UDim2.fromOffset(8,15);dot.BackgroundColor3=item.Color;dot.BorderSizePixel=0;dot.Parent=card;UI.Corner(dot,5)
 UI.Text(card,"Name",item.Name,UDim2.new(0,26,0,12),UDim2.new(.4,-26,0,28),15,item.Color)
 local state=UI.Text(card,"Ownership",item.Price.." ESSENCE",UDim2.new(0,26,0,44),UDim2.new(.4,-26,0,46),11,UI.Muted)
 local look=UI.Button(card,"Preview"..id,"PREVIEW",UDim2.new(.42,0,0,25),UDim2.new(.25,-6,0,50))
 local buy=UI.Button(card,"Purchase"..id,"BUY "..item.Price,UDim2.new(.68,0,0,25),UDim2.new(.32,-10,0,50),item.Color:Lerp(Color3.fromRGB(40,50,58),.65))
 look.Activated:Connect(function()selectedAura=id;selectedTopper=nil;showPreview()end)
 buy.Activated:Connect(function()selectedAura=id;selectedTopper=nil;act(id,not(snapshot and snapshot.ownedAuras and snapshot.ownedAuras[id]),"aura")end)
 auraCards[id]={State=state,Action=buy}
end
for order,id in ipairs(TopperCatalog.Order)do
 local item=TopperCatalog.Items[id]
 local card=UI.Section(window.Body,id.."Topper",100,20+order)
 local swatch=Instance.new("Frame");swatch.Size=UDim2.fromOffset(10,70);swatch.Position=UDim2.fromOffset(8,15);swatch.BackgroundColor3=Color3.fromRGB(247,198,110);swatch.BorderSizePixel=0;swatch.Parent=card;UI.Corner(swatch,5)
 UI.Text(card,"Name",item.Name,UDim2.new(0,26,0,12),UDim2.new(.4,-26,0,28),15,Color3.fromRGB(247,198,110))
 local state=UI.Text(card,"Ownership",item.Price.." ESSENCE",UDim2.new(0,26,0,44),UDim2.new(.4,-26,0,46),11,UI.Muted)
 local look=UI.Button(card,"Preview"..id,"PREVIEW",UDim2.new(.42,0,0,25),UDim2.new(.25,-6,0,50))
 local buy=UI.Button(card,"Purchase"..id,"BUY "..item.Price,UDim2.new(.68,0,0,25),UDim2.new(.32,-10,0,50),Color3.fromRGB(111,78,45))
 look.Activated:Connect(function()selectedTopper=id;selectedAura=nil;showPreview()end)
 buy.Activated:Connect(function()selectedTopper=id;selectedAura=nil;act(id,not(snapshot and snapshot.ownedToppers and snapshot.ownedToppers[id]),"topper")end)
 topperCards[id]={State=state,Action=buy}
end
local footer=UI.Section(window.Body,"RemoveCosmetics",80,40)
removeAura=UI.Button(footer,"RemoveAura","REMOVE AURA",UDim2.new(0,12,0,14),UDim2.new(.48,-18,0,50))
removeTopper=UI.Button(footer,"RemoveTopper","REMOVE TOPPER",UDim2.new(.52,0,0,14),UDim2.new(.48,-12,0,50))
removeAura.Activated:Connect(function()selectedAura=nil;act("",false,"aura")end)
removeTopper.Activated:Connect(function()selectedTopper=nil;act("",false,"topper")end)
remotes:WaitForChild("OpenPetAuraShop").OnClientEvent:Connect(function(value)window.Panel.Visible=true;window.Body.CanvasPosition=Vector2.zero;render(value)end)
remotes:WaitForChild("PetAuraShopUpdate").OnClientEvent:Connect(render)
for _,name in {"OpenEggManagement","OpenPetManagement"}do remotes:WaitForChild(name).OnClientEvent:Connect(function()window.Panel.Visible=false end)end
UI.BindStation(window,"StoreTent","AuraShopTerminal")

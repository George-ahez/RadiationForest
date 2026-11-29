-- Archived 2026-11-29. Original LivingShards client, including the legacy run recap.
-- Reference only. Depends on the original Roblox place and its CollectionStationUI and remotes.
-- The same server-confirmed results card shows shards and saved berry loot.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local UI = require(ReplicatedStorage.Shared:WaitForChild("CollectionStationUI"))
local Food = require(ReplicatedStorage.Shared:WaitForChild("PetFood"))
local Progression = require(ReplicatedStorage.Shared:WaitForChild("PetProgression"))
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "LivingShardRewards", false, 9
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local card = Instance.new("Frame")
card.Name, card.AnchorPoint, card.Position = "ExpeditionReward", Vector2.new(0.5,0.5), UDim2.fromScale(0.5,0.5)
card.Size, card.BackgroundColor3, card.BackgroundTransparency = UDim2.new(0.94,0,0,280), Color3.fromRGB(27,20,38), 0.08
card.Visible, card.Parent = false, gui
UI.Corner(card,10)
local cap = Instance.new("UISizeConstraint")
cap.MaxSize, cap.Parent = Vector2.new(480,280), card
UI.Preview(card,"LivingShard",UDim2.fromOffset(8,8),UDim2.new(0.23,-8,0,140))
local title = UI.Text(card,"Title","EXPEDITION COMPLETE",UDim2.new(0.25,0,0,12),UDim2.new(0.75,-43,0,22),12)
local amount = UI.Text(card,"ShardAmount","",UDim2.new(0.25,0,0,42),UDim2.new(0.75,-12,0,25),17,Color3.fromRGB(222,150,255))
local berries = UI.Text(card,"BerryAmount","",UDim2.new(0.25,0,0,70),UDim2.new(0.75,-12,0,42),14,Color3.fromRGB(255,144,150))
local detail = UI.Text(card,"BerryDetail","",UDim2.new(0.25,0,0,188),UDim2.new(0.75,-12,0,32),11,UI.Muted)
local balance = UI.Text(card,"SavedBalances","",UDim2.new(0.25,0,0,225),UDim2.new(0.75,-12,0,48),10,UI.Muted)
local essence=UI.Text(card,"EssenceAmount","",UDim2.new(0.25,0,0,115),UDim2.new(0.75,-12,0,25),16,Color3.fromRGB(113,208,255))
local cases=UI.Text(card,"CaseContents","",UDim2.new(0.25,0,0,142),UDim2.new(0.75,-14,0,44),13,UI.Muted)
local close = UI.Button(card,"CloseResults","×",UDim2.new(1,-35,0,5),UDim2.fromOffset(30,30))
close.Modal = true
local bag = UI.Button(gui,"LootBag","LOOT BAG · B",UDim2.fromOffset(16,52),UDim2.fromOffset(180,34))
local dock=require(ReplicatedStorage.Shared:WaitForChild("CleanHUD")).Get(Players.LocalPlayer:WaitForChild("PlayerGui"))
dock:MountBag(bag)
local generation, inMission, profileReady = 0, false, false
local savedBerries, savedShards, carried, secured = 0,0,0,0
local savedSCPFruits,carriedSCPFruits,securedSCPFruits=0,0,0
local selectedFood="RedBerry"
local window = UI.Create("PetFoodBagHUD", "LOOT BAG")
window.Gui.DisplayOrder = 10
local supplies = UI.Section(window.Body,"SavedSupplies",176,1)
local suppliesText = UI.Text(supplies,"Balances","Loading saved inventory…",UDim2.fromOffset(14,12),UDim2.new(1,-28,0,66),17)
UI.Text(supplies,"BerryRule","Forest Berry: +20% XP / 15 min.\nSCP Fruit: +50% XP / 30 min.\nOne food boost per pet; no stacking or refreshing.",UDim2.fromOffset(14,82),UDim2.new(1,-28,0,82),12,UI.Muted)
local feeding = UI.Section(window.Body,"FeedSelectedPet",310,2)
local petName = UI.Text(feeding,"PetName","CHOOSE A PET",UDim2.fromOffset(14,12),UDim2.new(1,-28,0,26),18)
local preview = UI.Preview(feeding,nil,UDim2.fromOffset(12,50),UDim2.new(0.33,-12,0,140))
local boostText = UI.Text(feeding,"FoodBoost","",UDim2.new(0.35,0,0,52),UDim2.new(0.65,-14,0,130),13,UI.Muted)
local feed = UI.Button(feeding,"FeedBerry","FEED 1 BERRY",UDim2.fromOffset(12,250),UDim2.new(1,-24,0,48),Color3.fromRGB(127,58,70))
local berryChoice=UI.Button(feeding,"ChooseForestBerry","FOREST BERRY",UDim2.fromOffset(12,197),UDim2.new(.5,-18,0,42))
local fruitChoice=UI.Button(feeding,"ChooseSCPFruit","SCP FRUIT",UDim2.new(.5,6,0,197),UDim2.new(.5,-18,0,42))
local petList = UI.Section(window.Body,"ChoosePet",114,3)
UI.Text(petList,"Heading","FEED WHICH PET?",UDim2.fromOffset(14,10),UDim2.new(1,-28,0,24),15)
local petRows = Instance.new("Frame")
petRows.Name,petRows.Position,petRows.Size="Pets",UDim2.fromOffset(12,42),UDim2.new(1,-24,0,56)
petRows.BackgroundTransparency,petRows.Parent=1,petList
local petLayout=Instance.new("UIListLayout")
petLayout.Padding,petLayout.Parent=UDim.new(0,8),petRows
local petSnapshot, selectedId, shownSpecies = {},nil,nil
local pending, retryRequest, feedback = false,nil,nil
local refreshFeeding, renderPets, refreshBag
local function selectedPet()
	for _, pet in ipairs(petSnapshot.pets or {}) do if pet.id==selectedId then return pet end end
end
refreshFeeding = function()
	suppliesText.Text=profileReady and ("%d RED BERRIES\n%d SCP FRUIT\n%d MUTATION SHARDS"):format(savedBerries,savedSCPFruits,savedShards) or "Loading saved inventory…"
	local food=Food[selectedFood]
 local savedFood=selectedFood=="SCPFruit"and savedSCPFruits or savedBerries
 local pet=selectedPet()
	local boost=pet and Food.Active(pet,workspace:GetServerTimeNow())
	local maxed=pet and (pet.level or 1)>=Progression.MaxLevel
	local ready=not inMission and not pending and petSnapshot.canFeed==true and petSnapshot.hasProfile==true
		and petSnapshot.status=="ready" and pet~=nil and savedFood>0 and not boost and not maxed
	-- An uncertain save must be resolved with its original ID before another feeding.
	if retryRequest then ready=not inMission and not pending and petSnapshot.canFeed==true end
	feed.Active,feed.AutoButtonColor=ready,ready
	feed.BackgroundColor3=ready and Color3.fromRGB(127,58,70) or Color3.fromRGB(67,73,76)
	feed.Text=pending and "SAVING FEEDING…" or retryRequest and "RETRY / CHECK FEEDING"
		or not pet and "HATCH A PET FIRST" or boost and "FOOD BOOST ACTIVE" or maxed and "PET AT MAX LEVEL"
		or savedFood<1 and("NO SAVED "..food.Name:upper())or("FEED 1 "..food.Name:upper())
 for _,entry in ipairs({{id="RedBerry",button=berryChoice},{id="SCPFruit",button=fruitChoice}})do
  entry.button.Active=not pending and not retryRequest
  entry.button.AutoButtonColor=entry.button.Active
  entry.button.BackgroundColor3=selectedFood==entry.id and Color3.fromRGB(57,109,75)or Color3.fromRGB(51,58,60)
 end
	petName.Text=pet and string.upper(pet.displayName or pet.speciesId) or "NO PETS YET"
	if pet and shownSpecies~=pet.speciesId then preview:SetKind(pet.speciesId);shownSpecies=pet.speciesId end
	if not pet and shownSpecies then preview:SetKind(nil);shownSpecies=nil end
	if boost then
		local remaining=math.max(0,math.ceil(boost.expiresAt-workspace:GetServerTimeNow()))
		local activeFood=Food[boost.itemId]
  boostText.Text=("Level %d%s\n%s: +%d%% XP\nRemaining: %d:%02d\nTimer continues while away.")
   :format(pet.level or 1,pet.id==petSnapshot.equippedPetId and " · Following"or" · Stored",activeFood.Name,math.round(activeFood.Bonus*100),math.floor(remaining/60),remaining%60)
	else
		boostText.Text=pet and ("Level %d%s\n%s\nEquip this pet for expedition XP.")
			:format(pet.level or 1,pet.id==petSnapshot.equippedPetId and " · Following" or " · Stored",
			maxed and "Max level — food kept." or("Feed "..food.Name..": +"..math.round(food.Bonus*100).."% XP / "..(food.Duration/60).." minutes."))
			or "Hatch an egg at Egg Management to collect a pet."
	end
	window.Status.Text=feedback or (petSnapshot.canFeed==false and "Feed pets in the lobby, outside the party queue."
		or "Choose an owned pet. Food boosts exploration and extraction XP; it grants no instant XP.")
end
renderPets = function(value)
	if type(value)~="table" then return end
	petSnapshot=value
	if value.hasProfile then
		profileReady=true
		savedBerries=value.lootBag and value.lootBag.RedBerry or savedBerries
  savedSCPFruits=value.lootBag and value.lootBag.SCPFruit or savedSCPFruits
		savedShards=value.livingShards or savedShards
	end
	local pets=value.pets or {}
	if not selectedPet() then selectedId=value.equippedPetId or pets[1] and pets[1].id end
	for _,child in ipairs(petRows:GetChildren()) do if child~=petLayout then child:Destroy() end end
	for index,entry in ipairs(pets) do
		local pet=entry
		local button=UI.Button(petRows,"Pet"..index,(pet.displayName or pet.speciesId)..(pet.id==selectedId and " · SELECTED" or ""),UDim2.new(),UDim2.new(1,0,0,48))
		button.LayoutOrder=index
		button.Activated:Connect(function()
			if pending or retryRequest then return end
			selectedId,feedback=pet.id,nil;renderPets(petSnapshot)
		end)
	end
	if #pets==0 then UI.Text(petRows,"Empty","No owned pets yet.",UDim2.new(),UDim2.new(1,0,0,48),13,UI.Muted) end
	local height=math.max(56,#pets*56)
	petRows.Size,petList.Size=UDim2.new(1,-24,0,height),UDim2.new(1,-8,0,height+52)
	refreshFeeding()
end
berryChoice.Activated:Connect(function()if not pending and not retryRequest then selectedFood="RedBerry";feedback=nil;refreshFeeding()end end)
fruitChoice.Activated:Connect(function()if not pending and not retryRequest then selectedFood="SCPFruit";feedback=nil;refreshFeeding()end end)
feed.Activated:Connect(function()
	if pending or not feed.Active then return end
	local request=retryRequest or {petId=selectedId,itemId=selectedFood,id=HttpService:GenerateGUID(false)}
	if not request.petId then return end
	pending,feedback=true,"Saving food and pet boost…";refreshFeeding()
	local ok,result=pcall(function() return remotes:WaitForChild("FeedPetFood"):InvokeServer(request.petId,request.itemId,request.id) end)
	pending=false
	if ok and type(result)=="table" then
		retryRequest=result.retryable and request or nil
		feedback=result.message
		if result.snapshot then renderPets(result.snapshot) end
	else
		retryRequest=request
		feedback="Could not confirm feeding. Use retry to check safely; it will not spend twice."
	end
	refreshFeeding();refreshBag()
end)
local shownRuns = {}
refreshBag = function()
	bag.Visible=true
 bag.Active=not inMission
 bag.Text=inMission and("BAG · %d"):format(carried+secured+carriedSCPFruits+securedSCPFruits)
  or profileReady and("BAG · %d"):format(savedBerries+savedSCPFruits)or"BAG · ..."

end
local function hide()
	generation += 1
	card.Visible = false
	window.Panel.Visible = false
end
close.Activated:Connect(hide)
local function openBag()
	if inMission then return end
 dock.Menu.Visible=false
	generation += 1
	card.Visible,window.Panel.Visible=false,true
	window.Body.CanvasPosition=Vector2.zero
	feedback=retryRequest and feedback or nil
	refreshFeeding()
	task.spawn(function()
		local ok,value=pcall(function() return remotes:WaitForChild("GetPetInventoryBag"):InvokeServer() end)
		if ok then renderPets(value);refreshBag() end
	end)
end
bag.Activated:Connect(openBag)
UserInputService.InputBegan:Connect(function(input,processed)
	if not processed and input.KeyCode == Enum.KeyCode.B and not inMission and not UserInputService:GetFocusedTextBox() then
		if card.Visible or window.Panel.Visible then hide() else openBag() end
	end
end)
local function inventory(value)
	if type(value) ~= "table" then return end
	profileReady = value.hasProfile == true
	if profileReady then
		savedBerries = value.lootBag and value.lootBag.RedBerry or savedBerries
  savedSCPFruits=value.lootBag and value.lootBag.SCPFruit or savedSCPFruits
		savedShards = value.livingShards or savedShards
	end
	refreshBag()
	if window.Panel.Visible then refreshFeeding() end
end
remotes:WaitForChild("OverallInventoryUpdate").OnClientEvent:Connect(inventory)
remotes:WaitForChild("PetInventoryUpdate").OnClientEvent:Connect(function(value) renderPets(value);refreshBag() end)
remotes:WaitForChild("StateUpdate").OnClientEvent:Connect(function(state)
	local wasMission = inMission
	inMission = state.inMission == true or state.inMission == nil and (tonumber(state.level) or 0) > 0
	carried, secured = state.berriesCarried or 0, state.berriesSecured or 0
 carriedSCPFruits,securedSCPFruits=#(state.scpFruits or{}),state.scpFruitsSecured or 0
	if inMission and not wasMission then hide() end
	refreshBag()
end)
remotes:WaitForChild("LivingShardAwarded").OnClientEvent:Connect(function(value)
	if type(value) ~= "table" or type(value.amount) ~= "number" then return end
	if value.runId and shownRuns[value.runId] then return end
	if value.runId then shownRuns[value.runId] = true end
	generation += 1
	local current = generation
	window.Panel.Visible=false
	title.Text = value.title or "EXPEDITION COMPLETE"
	amount.Text = ("+%d MUTATION SHARD%s"):format(value.amount,value.amount==1 and "" or "S")
	berries.Text = ("+%d RED BERRIES SAVED\n+%d SCP FRUIT SAVED"):format(value.berries or 0,value.scpFruits or 0)
	local box=value.lootBoxRewards or {}
	essence.Text=("+%d ESSENCE"):format(value.essence or 0)
	cases.Text=("BOXES OPENED: %d\nBox loot: +%d berries / +%d Essence\nMystery Eggs saved: %d"):format(box.boxes or 0,box.berries or 0,box.essence or 0,box.mysteryEggs or 0)
	local found, saved = value.collectedBerries or 0,value.forestBerries or value.berries or 0
	detail.Text = ("Berries: %d gathered / %d saved / %d lost\nSCP Fruit: %d gathered / %d saved / %d lost"):format(found,saved,math.max(0,found-saved),value.collectedSCPFruits or 0,value.scpFruits or 0,math.max(0,(value.collectedSCPFruits or 0)-(value.scpFruits or 0)))
	savedBerries, savedShards, profileReady = value.berryBalance or savedBerries,value.balance or savedShards,true
	savedSCPFruits=value.scpFruitBalance or savedSCPFruits
 balance.Text=("BERRIES: %d | SCP: %d\nSHARDS: %d | ESSENCE: %d"):format(savedBerries,savedSCPFruits,savedShards,value.essenceBalance or 0)
	card.Visible = true
	refreshBag()
	task.delay(22,function() if current==generation then card.Visible=false end end)
end)
refreshBag()
task.spawn(function()
	while gui.Parent do
		task.wait(1)
		if window.Panel.Visible then refreshFeeding() end
	end
end)
task.spawn(function()
	local ok, value = pcall(function() return remotes:WaitForChild("GetOverallInventory"):InvokeServer() end)
	if ok then inventory(value) end
end)

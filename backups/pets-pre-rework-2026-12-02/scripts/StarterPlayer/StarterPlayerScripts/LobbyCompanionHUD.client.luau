local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local player = Players.LocalPlayer
local touch = game:GetService("UserInputService").TouchEnabled
local shared = ReplicatedStorage:WaitForChild("Shared")
local UI = require(shared:WaitForChild("CollectionStationUI"))
local RelicInventoryUI = require(shared:WaitForChild("RelicInventoryUI"))
local RelicRules = require(shared:WaitForChild("RelicRules"))
local RelicArt = require(shared:WaitForChild("RelicArt"))
local CrewID = require(shared:WaitForChild("CrewID"))
local CrewProgression = require(shared:WaitForChild("CrewProgression"))
local catalog = require(shared:WaitForChild("UndergroundCatalog"))
local remotes = ReplicatedStorage:WaitForChild("GameRemotes")

local cream = Color3.fromRGB(247,236,214)
local muted = Color3.fromRGB(198,194,175)
local graphite = Color3.fromRGB(20,21,19)
local card = Color3.fromRGB(33,35,30)
local rim = Color3.fromRGB(82,79,69)
local gold = Color3.fromRGB(243,175,58)
local sections = {
	{Name="Pets", Image="rbxassetid://82893054680258", Pixels=Vector2.new(146,132), Offset=Vector2.new(10,6), Accent=Color3.fromRGB(157,180,104)},
	{Name="Journal", Image="rbxassetid://137202665762142", Pixels=Vector2.new(130,124), Offset=Vector2.zero, Accent=gold},
	{Name="Gifts", Image="rbxassetid://76481950171057", Pixels=Vector2.new(172,147), Offset=Vector2.new(8,5), Accent=gold},
	{Name="Crew ID", Image="", Pixels=Vector2.new(831,650), Offset=Vector2.new(95,105), Accent=gold},
	{Name="Inventory", Image="rbxassetid://108449931430871", Pixels=Vector2.new(724,749), Offset=Vector2.new(153,30), Accent=Color3.fromRGB(255,142,35)},
}

local function outline(parent, color)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color, stroke.Parent = color, parent
	return stroke
end

local function icon(parent, spec, position, size)
	local image = Instance.new("ImageLabel")
	image.Name = "Icon"
	image.AnchorPoint = Vector2.new(.5,.5)
	image.Position, image.Size, image.ScaleType = position, size, Enum.ScaleType.Fit
	image.BackgroundTransparency = 1
	image.Image = spec.Name == "Crew ID" and (script:GetAttribute("CrewIDImage") or "") or spec.Image
	image.ImageRectOffset, image.ImageRectSize = spec.Offset, spec.Pixels
	image.Parent = parent
	return image
end

local gui = Instance.new("ScreenGui")
gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "LobbyCompanionHUD", 9, false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local shortcuts = Instance.new("Frame")
shortcuts.Name = "Shortcuts"
shortcuts.Position = UDim2.fromOffset(12,12)
shortcuts.Size = UDim2.fromOffset(216,64)
shortcuts.BackgroundTransparency = 1
shortcuts.Parent = gui

local panel = Instance.new("Frame")
panel.Name = "SectionPanel"
panel.Position = UDim2.fromOffset(12,86)
panel.Size = UDim2.new(1,-24,1,-102)
panel.BackgroundColor3, panel.Visible = graphite,false
panel.Parent = gui
UI.Corner(panel,12)
outline(panel,rim)
local cap = Instance.new("UISizeConstraint")
cap.MaxSize,cap.Parent = Vector2.new(442,444),panel

local header = UI.Text(panel,"Heading","",UDim2.fromOffset(61,18),UDim2.new(1,-125,0,35),23,cream)
header.Font = Enum.Font.GothamBold
local close = UI.Button(panel,"Close","×",UDim2.new(1,-56,0,9),UDim2.fromOffset(44,44),card)
close.TextSize = 24
close.Activated:Connect(function()gui:SetAttribute("OpenSection",nil)end)
local divider = Instance.new("Frame")
divider.Name,divider.BorderSizePixel,divider.BackgroundColor3 = "Divider",0,rim
divider.Position,divider.Size = UDim2.fromOffset(14,57),UDim2.new(1,-28,0,1)
divider.Parent = panel

local body = Instance.new("ScrollingFrame")
body.Name = "Entries"
body.Position,body.Size = UDim2.fromOffset(14,113),UDim2.new(1,-28,1,-127)
body.BackgroundTransparency,body.BorderSizePixel,body.ScrollBarThickness = 1,0,4
body.AutomaticCanvasSize,body.CanvasSize = Enum.AutomaticSize.Y,UDim2.new()
body.ScrollingDirection,body.Parent = Enum.ScrollingDirection.Y,panel
local layout = Instance.new("UIListLayout")
layout.SortOrder,layout.Padding,layout.Parent = Enum.SortOrder.LayoutOrder,UDim.new(0,8),body

local tabs, crewTabs = {}, {}
for i,name in {"Finds","Maps"} do
	local tab = UI.Button(panel,name,string.upper(name),UDim2.new((i-1)*.5,14,0,66),UDim2.new(.5,-20,0,38),card)
	tabs[name] = tab
end

for i,name in {"Banners","Titles","Keychains"} do
	local button = UI.Button(panel,name,string.upper(name),UDim2.new((i-1)/3,14,0,66),UDim2.new(1/3,-12,0,38),card)
	button.TextSize = 12
	crewTabs[name] = button
end

local function row(name, subtext, detail, order)
	local entry = UI.Section(body,"Entry",70,order)
	entry.BackgroundColor3 = card
	local title = UI.Text(entry,"Name",name,UDim2.fromOffset(14,10),UDim2.new(1,-110,0,24),16,cream)
	title.Font = Enum.Font.GothamBold
	UI.Text(entry,"Detail",subtext,UDim2.fromOffset(14,38),UDim2.new(1,-28,0,27),13,muted)
	local value = UI.Text(entry,"Value",detail,UDim2.new(1,-90,0,12),UDim2.fromOffset(76,25),13,gold)
	value.TextXAlignment = Enum.TextXAlignment.Right
end

local buttons, headerIcons, images, tiles = {}, {}, {}, {}
for i,spec in ipairs(sections) do
	local tile = UI.Button(shortcuts,spec.Name,"",UDim2.fromOffset((i-1)*72,0),UDim2.fromOffset(64,64),Color3.fromRGB(9,9,9))
	tiles[i] = tile
	local stroke = outline(tile,rim)
	local art = icon(tile,spec,UDim2.fromOffset(32,24),UDim2.fromOffset(47,43))
	local label = UI.Text(tile,"Label",string.upper(spec.Name),UDim2.fromOffset(0,47),UDim2.new(1,0,0,15),11,cream)
	label.Font,label.TextXAlignment = Enum.Font.GothamBold,Enum.TextXAlignment.Center
	buttons[spec.Name] = {Stroke=stroke,Accent=spec.Accent}
	if spec.Name~="Pets" and spec.Name~="Inventory" then
		local picture = icon(panel,spec,UDim2.fromOffset(35,29),UDim2.fromOffset(39,39))
		picture.Visible = false
		headerIcons[spec.Name] = picture
	end
	table.insert(images,art)
	tile.Activated:Connect(function()
		gui:SetAttribute("OpenSection",gui:GetAttribute("OpenSection")~=spec.Name and spec.Name or nil)
	end)
end
task.spawn(function()
	pcall(function() ContentProvider:PreloadAsync(images) end)
end)

local tab, journal, journalError, request = "Finds",nil,false,0
local finds = {}
for kind, definition in pairs(catalog.Finds) do
	table.insert(finds,{Kind=kind,Name=definition.Name,Value=definition.Value})
end
table.sort(finds,function(a,b) return a.Name<b.Name end)

local crewState, crewError, crewBusy = nil, nil, false
local crewTab = "Banners"
local showReward = false
local render
local inventory = RelicInventoryUI.Create(gui, remotes, sections[5], function(destination)
	if destination == "Keychains" then
		crewTab = "Keychains"
		gui:SetAttribute("OpenSection","Crew ID")
	else
		gui:SetAttribute("OpenSection",nil)
	end
end, function()
	if gui:GetAttribute("OpenSection") == "Crew ID" then render() end
end)
local function requestCrew(action, slot, id)
	if crewBusy then return end
	crewBusy, crewError = true, nil
	render()
	task.spawn(function()
		local endpoint = remotes:WaitForChild("CrewIDAction", 5)
		local ok, result = pcall(function() return endpoint:InvokeServer(action, slot, id) end)
		crewBusy = false
		if ok and type(result) == "table" then
			crewState, crewError = result.State, result.Error
			if action == "Claim" and not crewError then showReward = true end
		else
			crewError = "Crew ID is unavailable. Try again shortly."
		end
		render()
	end)
end

local function crewButton(parent, name, label, y, callback)
	local button = UI.Button(parent, name, label, UDim2.fromOffset(12,y), UDim2.new(1,-24,0,42), card)
	button.Activated:Connect(callback)
	return button
end

local function renderCrew(section)
	if crewError then row(crewError,"","",0) end
	if not crewState then
		row(crewBusy and "Loading your Crew ID" or "Crew ID unavailable","","",1)
		return
	end
	if section == "Gifts" then
		local gift = UI.Section(body,"WelcomeGift",146,1)
		gift.BackgroundColor3 = card
		local banner = CrewID.Banners[crewState.GiftBanner]
		UI.Text(gift,"Title","Welcome Gift",UDim2.fromOffset(12,8),UDim2.new(1,-24,0,30),19,cream).Font = Enum.Font.GothamBold
		local detail = if banner then banner.Name.."  ·  "..CrewID.Titles[crewState.GiftTitle] else "One random banner and one random title."
		UI.Text(gift,"Reward",detail,UDim2.fromOffset(12,43),UDim2.new(1,-24,0,25),14,cream)
		crewButton(gift,"OpenGift", if banner then "CUSTOMIZE CREW ID" elseif crewBusy then "OPENING…" else "OPEN GIFT",88,function()
			if banner then
				showReward = false
				gui:SetAttribute("OpenSection","Crew ID")
			else
				requestCrew("Claim")
			end
		end).BackgroundColor3 = Color3.fromRGB(91,62,26)
		gift.Name = showReward and "WelcomeGiftReveal" or "WelcomeGift"
		return
	end
	local profile = UI.Section(body,"CrewPreview",98,1)
	local banner = CrewID.Banners[crewState.Banner]
	profile.BackgroundColor3 = banner and banner.Color or CrewID.DefaultColor
	local photo = Instance.new("ImageLabel")
	photo.BackgroundTransparency = 1
	photo.Position,photo.Size = UDim2.fromOffset(8,9),UDim2.fromOffset(80,80)
	photo.Image = ("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150"):format(player.UserId)
	photo.Parent = profile
	local level = CrewProgression.Level(player:GetAttribute("CrewXP") or 0)
	UI.Text(profile,"PlayerName",player.DisplayName,UDim2.fromOffset(96,8),UDim2.new(1,-104,0,28),21,cream).Font = Enum.Font.GothamBold
	UI.Text(profile,"Level","Lv. "..level,UDim2.fromOffset(96,36),UDim2.new(1,-104,0,22),14,cream)
	UI.Text(profile,"Title",CrewID.Titles[crewState.Title] or "",UDim2.fromOffset(96,60),UDim2.new(1,-104,0,26),15,cream)
	local relicState = inventory.State
	local equippedKeychain = relicState and relicState.Equipped
	if equippedKeychain then
		profile.PlayerName.Size = UDim2.new(1,-162,0,28)
		profile.PlayerName.TextTruncate = Enum.TextTruncate.AtEnd
		profile.Title.Size = UDim2.new(1,-162,0,26)
		RelicArt.Add(profile,equippedKeychain,UDim2.new(1,-66,0,15),UDim2.fromOffset(60,68),true)
	end
	if crewTab == "Keychains" then
		if inventory.Message then row(inventory.Message,"","",2) end
		local any = false
		for i,kind in ipairs(RelicRules.Order) do
			if relicState and relicState.Keychains[kind] then
				any = true
				local choice = UI.Section(body,kind.."Keychain",60,i+2)
				choice.BackgroundColor3 = card
				RelicArt.Add(choice,kind,UDim2.fromOffset(8,5),UDim2.fromOffset(45,50),true)
				local equipped = equippedKeychain == kind
				local button = UI.Button(choice,"Toggle",catalog.Finds[kind].Name.."  ·  "..(equipped and "Unequip" or "Equip"),
					UDim2.fromOffset(57,8),UDim2.new(1,-65,0,44),equipped and gold or graphite)
				button.TextSize = 12
				if equipped then button.TextColor3 = graphite end
				button.Activated:Connect(function() inventory:Request(equipped and "Unequip" or "Equip",kind) end)
			end
		end
		if not any then
			local entry = UI.Section(body,"KeychainEmpty",62,3)
			entry.BackgroundColor3 = card
			crewButton(entry,"GoToInventory","MAKE A KEYCHAIN IN INVENTORY",10,function()
				gui:SetAttribute("OpenSection","Inventory")
			end)
		end
		return
	end
	local slot = crewTab == "Banners" and "Banner" or "Title"
	local owned = crewState["Gift"..slot]
	local selected = crewState[slot]
	local entry = UI.Section(body,"CosmeticOptions",owned and 112 or 118,2)
	entry.BackgroundColor3 = card
	local default = slot == "Banner" and "Default banner" or "No title"
	crewButton(entry,"Default",default..(not selected and "  ·  Equipped" or ""),8,function()
		if selected then requestCrew("Equip",slot,0) end
	end)
	if owned then
		local label = slot == "Banner" and CrewID.Banners[owned].Name or CrewID.Titles[owned]
		crewButton(entry,"Owned",label..(owned == selected and "  ·  Equipped" or ""),56,function()
			if owned ~= selected then requestCrew("Equip",slot,owned) end
		end)
	else
		crewButton(entry,"GoToGifts","OPEN WELCOME GIFT",61,function() gui:SetAttribute("OpenSection","Gifts") end)
	end
end

render = function()
	for _,child in body:GetChildren() do
		if child:IsA("Frame") then child:Destroy() end
	end
	body.CanvasPosition = Vector2.zero
	local section = gui:GetAttribute("OpenSection")
	shortcuts.Visible = section ~= "Inventory" and (not touch or section == nil)
	for name,button in pairs(buttons) do
		local selected = section==name
		button.Stroke.Color = selected and button.Accent or rim
		button.Stroke.Thickness = selected and 2 or 1
	end
	panel.Visible = section=="Journal" or section=="Gifts" or section=="Crew ID"
	for name,picture in pairs(headerIcons) do picture.Visible = name==section end
	for name,button in pairs(tabs) do
		button.Visible = section=="Journal"
		button.BackgroundColor3 = tab==name and gold or card
		button.TextColor3 = tab==name and graphite or cream
	end
	for name,button in pairs(crewTabs) do
		button.Visible = section == "Crew ID"
		button.BackgroundColor3 = crewTab == name and gold or card
		button.TextColor3 = crewTab == name and graphite or cream
	end
	if section=="Crew ID" then
		header.Text = "CREW ID"
		body.Position,body.Size = UDim2.fromOffset(14,113),UDim2.new(1,-28,1,-127)
		renderCrew(section)
	elseif section=="Gifts" then
		header.Text = "GIFTS"
		body.Position,body.Size = UDim2.fromOffset(14,69),UDim2.new(1,-28,1,-83)
		renderCrew(section)
	elseif section=="Journal" then
		header.Text = "FIELD JOURNAL"
		body.Position,body.Size = UDim2.fromOffset(14,113),UDim2.new(1,-28,1,-127)
		if not journal then
			row(journalError and "Journal unavailable" or "Loading your journal",
				journalError and "Close and reopen the journal to retry." or "Fetching secured finds.","",1)
			return
		end
		if tab=="Finds" then
			local discovered = 0
			for _,info in ipairs(finds) do
				local count = journal.Finds[info.Kind] or 0
				if count > 0 then
					discovered += 1
					row(info.Name,("Secured in Tunnels · %d value each"):format(info.Value),("×%d"):format(count),discovered)
				end
			end
			local remaining = #finds-discovered
			if remaining > 0 then
				row("Undiscovered finds","Recover and stash finds in Tunnels.",tostring(remaining),discovered+1)
			end
		else
			for i,map in ipairs(catalog.Maps) do
				local secured = journal.ValueByMap[tostring(map.Level)] or 0
				local locked = (journal.ValueByMap["12"] or 0)<map.UnlockValue
				row(map.Name,locked and ("Stash %d value in Buried Supermarket"):format(map.UnlockValue)
					or ("Secured value · %d"):format(secured),locked and "LOCKED" or "UNLOCKED",i)
			end
		end
	end
end

for name,button in pairs(tabs) do
	button.Activated:Connect(function() tab=name render() end)
end
for name,button in pairs(crewTabs) do
	button.Activated:Connect(function()
		crewTab=name
		render()
		if name == "Keychains" then inventory:Request("Get") end
	end)
end
player:GetAttributeChangedSignal("CrewXP"):Connect(function()
	if gui:GetAttribute("OpenSection") == "Crew ID" then render() end
end)
gui:GetAttributeChangedSignal("OpenSection"):Connect(function()
	request+=1
	local version=request
	local section=gui:GetAttribute("OpenSection")
	if section=="Journal" then journal,journalError=nil,false end
	inventory:Show(section=="Inventory")
	render()
	if section=="Crew ID" then inventory:Request("Get") end
	if (section == "Crew ID" or section == "Gifts") and not crewState then requestCrew("Get") end
	if section=="Journal" then
		task.spawn(function()
			local getJournal=remotes:WaitForChild("GetFieldJournal",5)
			local ok,value=pcall(function()return getJournal:InvokeServer()end)
			if version~=request then return end
			journal=ok and type(value)=="table" and value or nil
			journalError=journal==nil
			render()
		end)
	end
end)

local function updateVisibility()
	local inLobby = not player:GetAttribute("ForestHUDInMission") and not player:GetAttribute("DepartureId")
	local selectorOpen = gui.Parent:GetAttribute("ExpeditionSelectorOpen")==true
	if not inLobby or selectorOpen then gui:SetAttribute("OpenSection",nil) end
	gui.Enabled = inLobby and not selectorOpen
end
player:GetAttributeChangedSignal("ForestHUDInMission"):Connect(updateVisibility)
player:GetAttributeChangedSignal("DepartureId"):Connect(updateVisibility)
gui.Parent:GetAttributeChangedSignal("ExpeditionSelectorOpen"):Connect(updateVisibility)
local leftStack
local function resize()
	local columns = 3
	local size, gap = if touch then 50 else 64, if touch then 6 else 8
	local step = size + gap
	shortcuts.Size = UDim2.fromOffset(columns*step-gap, math.ceil(#tiles/columns)*step-gap)
	for i,tile in ipairs(tiles) do
		tile.Position = UDim2.fromOffset(((i-1)%columns)*step,math.floor((i-1)/columns)*step)
		tile.Size = UDim2.fromOffset(size,size)
		if touch then
			tile.Icon.Position = UDim2.fromOffset(25,19)
			tile.Icon.Size = UDim2.fromOffset(36,33)
			tile.Label.Position = UDim2.fromOffset(0,36)
			tile.Label.Size = UDim2.new(1,0,0,13)
			tile.Label.TextSize = tile.Name == "Inventory" and 8 or 9
		end
	end
	if touch then
		-- Both HUDs use CoreUISafeInsets, so the dock's offsets share this origin.
		local left = leftStack and leftStack.Position.X.Offset or 10
		local belowDock = leftStack and (leftStack.Position.Y.Offset + leftStack.AbsoluteSize.Y + 8) or 164
		shortcuts.Position = UDim2.fromOffset(left,belowDock)
		panel.Position = UDim2.fromOffset(left,10)
		panel.Size = UDim2.new(1,-left-10,1,-20)
		return
	end
	local narrow = gui.AbsoluteSize.X < 590
	local left = narrow and 12 or 206
	local belowDock = leftStack and (leftStack.Position.Y.Offset + leftStack.AbsoluteSize.Y + 8) or 164
	shortcuts.Position = UDim2.fromOffset(leftStack and leftStack.Position.X.Offset or left,belowDock)
	panel.Position = UDim2.fromOffset(left,narrow and 12 or 86)
	panel.Size = UDim2.new(1,-left-12,1,narrow and -24 or -102)
end
do
	task.spawn(function()
		local dock = gui.Parent:WaitForChild("ForestHUDDock",20)
		leftStack = dock and dock:WaitForChild("LeftStack",5)
		if not leftStack then return end
		leftStack:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
		leftStack:GetPropertyChangedSignal("Position"):Connect(resize)
		resize()
	end)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
updateVisibility()
render()

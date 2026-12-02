-- Generic rarity education; owned pet previews live only in each player's HUD.
local Presentation = {}
function Presentation.Build(tent)
	local old = tent:FindFirstChild("RarityPost")
	if old then old:Destroy() end
	local floor = tent:FindFirstChild("Floor")
	if not floor then return end
	local model = Instance.new("Model")
	model.Name = "RarityPost"
	local function part(name, size, position, color)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame = name, size, floor.CFrame * CFrame.new(position)
		p.Anchored, p.CanTouch, p.CanQuery = true, false, false
		p.Color, p.Material = color, Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	part("Post", Vector3.new(.45,4,.45), Vector3.new(17,1.75,8), Color3.fromRGB(99,75,52))
	local board = part("Poster", Vector3.new(5.4,6.4,.3), Vector3.new(17,5,8), Color3.fromRGB(26,38,40))
	board.CanCollide = false
	local catalog = require(script.Parent.EggCatalog)
	for _, face in ipairs({Enum.NormalId.Back, Enum.NormalId.Front}) do
		local surface = Instance.new("SurfaceGui")
		surface.Face, surface.SizingMode, surface.PixelsPerStud = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, 70
		surface.LightInfluence, surface.MaxDistance, surface.Parent = 0, 65, board
		local function label(text, y, height, color, size)
			local t=Instance.new("TextLabel")
			t.Text, t.Position, t.Size = text, UDim2.fromScale(.07,y), UDim2.fromScale(.86,height)
			t.BackgroundTransparency, t.TextColor3, t.TextWrapped = 1, color, true
			t.Font, t.TextSize, t.Parent = Enum.Font.GothamBold, size, surface
		end
		label("EGG & SKIN RARITY",.04,.1,Color3.fromRGB(240,234,218),23)
		for index, rarity in ipairs(catalog.TierOrder) do
			label(string.upper(rarity),.16+(index-1)*.09,.08,catalog.TierColors[rarity],22)
		end
		label("Pet growth is separate:\nTier 1–5 → SCP MUTATION\nManage your own pets at the terminal.",.73,.23,Color3.fromRGB(178,200,192),17)
	end
	model.Parent = tent
	return model
end
return Presentation

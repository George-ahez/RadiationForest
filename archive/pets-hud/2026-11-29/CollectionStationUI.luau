-- Shared station layout and draggable collection previews for PC and touch.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local visuals = require(script.Parent:WaitForChild("CollectionDisplay"))
local UI = {}
UI.Cream = Color3.fromRGB(240, 234, 218)
UI.Muted = Color3.fromRGB(178, 200, 192)

function UI.Corner(parent, radius)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = parent
end
function UI.Text(parent, name, value, position, size, fontSize, color)
	local label = Instance.new("TextLabel")
	label.Name, label.Text, label.Position, label.Size = name, value, position, size
	label.BackgroundTransparency, label.TextWrapped = 1, true
	label.TextColor3, label.Font, label.TextSize = color or UI.Cream, Enum.Font.Gotham, fontSize or 14
	label.TextXAlignment, label.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	label.Parent = parent
	return label
end
function UI.Button(parent, name, value, position, size, color)
	local b = Instance.new("TextButton")
	b.Name, b.Text, b.Position, b.Size = name, value, position, size
	b.BackgroundColor3, b.TextColor3 = color or Color3.fromRGB(67, 73, 76), UI.Cream
	b.Font, b.TextSize, b.TextWrapped = Enum.Font.GothamBold, 14, true
	b.Parent = parent; UI.Corner(b, 8)
	return b
end
function UI.Create(name, title)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = name, false, 8
	gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.CoreUISafeInsets, Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	local panel = Instance.new("Frame")
	panel.Name, panel.AnchorPoint, panel.Position = "Station", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	panel.Size, panel.BackgroundColor3, panel.Visible = UDim2.fromScale(0.93, 0.89), Color3.fromRGB(26, 32, 34), false
	panel.Parent = gui; UI.Corner(panel, 12)
	local cap = Instance.new("UISizeConstraint"); cap.MaxSize = Vector2.new(760, 660); cap.Parent = panel
	UI.Text(panel, "Heading", title, UDim2.fromOffset(18, 16), UDim2.new(1, -88, 0, 30), 22)
	local status = UI.Text(panel, "Status", "", UDim2.fromOffset(18, 50), UDim2.new(1, -36, 0, 42), 12, UI.Muted)
	local close = UI.Button(panel, "CloseStation", "×", UDim2.new(1, -56, 0, 12), UDim2.fromOffset(44, 44))
	close.TextSize, close.Modal = 26, true
	close.Activated:Connect(function() panel.Visible = false end)
	local body = Instance.new("ScrollingFrame")
	body.Name, body.Position, body.Size = "Contents", UDim2.fromOffset(14, 96), UDim2.new(1, -28, 1, -110)
	body.BackgroundTransparency, body.BorderSizePixel, body.ScrollBarThickness = 1, 0, 5
	body.CanvasSize, body.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.Y
	body.ScrollingDirection, body.Parent = Enum.ScrollingDirection.Y, panel
	local layout = Instance.new("UIListLayout")
	layout.Padding, layout.SortOrder, layout.Parent = UDim.new(0, 12), Enum.SortOrder.LayoutOrder, body
	return {Gui = gui, Panel = panel, Body = body, Status = status}
end
function UI.Section(parent, name, height, order)
	local frame = Instance.new("Frame")
	frame.Name, frame.LayoutOrder, frame.Size = name, order, UDim2.new(1, -8, 0, height)
	frame.BackgroundColor3, frame.Parent = Color3.fromRGB(39, 46, 48), parent
	UI.Corner(frame, 9)
	return frame
end

function UI.Preview(parent, kind, position, size)
	local view = Instance.new("ViewportFrame")
	view.Name, view.Position, view.Size = "ModelPreview", position, size
	view.BackgroundColor3, view.Ambient = Color3.fromRGB(24, 28, 31), Color3.fromRGB(190, 190, 190)
	view.LightColor, view.LightDirection = Color3.fromRGB(255, 229, 195), Vector3.new(-1, -1, -1)
	view.Active, view.Parent = true, parent; UI.Corner(view, 7)
	local world = Instance.new("WorldModel"); world.Parent = view
	local camera = Instance.new("Camera"); camera.FieldOfView = 36; camera.Parent = view; view.CurrentCamera = camera
	local yaw, extent, dragging, lastPosition = math.rad(30), 5, nil, nil
	local function fit()
		local aspect = math.max(0.25, view.AbsoluteSize.X / math.max(1, view.AbsoluteSize.Y))
		local distance = extent * 1.85 / math.min(1, aspect)
		camera.CFrame = CFrame.lookAt(Vector3.new(math.sin(yaw), 0.23, -math.cos(yaw)).Unit * distance, Vector3.zero)
	end
	local controller = {View = view}
	function controller:SetKind(nextKind)
		world:ClearAllChildren()
		local templates = ReplicatedStorage:FindFirstChild("CollectionPreviews")
		local template = templates and templates:FindFirstChild(nextKind or "")
		local model
		if template and template:IsA("Model") then model = template:Clone(); model.Parent = world
		elseif nextKind == "MagmaEgg" or nextKind == "MagmaWolf" or nextKind == "LightningEgg" or nextKind == "LightBunny" or nextKind == "LivingShard" then model = visuals.Build(nextKind, world) end
		if model then
			local bounds, boundsSize = model:GetBoundingBox()
			model:PivotTo(model:GetPivot() + (Vector3.zero - bounds.Position))
			extent = math.max(boundsSize.X, boundsSize.Y, boundsSize.Z, 0.1)
		end
		yaw = math.rad(30); fit()
	end
	function controller:Fit()
		local model=world:FindFirstChildOfClass("Model")
		if model then
			local bounds,size=model:GetBoundingBox()
			model:PivotTo(model:GetPivot()+(Vector3.zero-bounds.Position))
			extent=math.max(size.X,size.Y,size.Z,0.1)
		end
		fit()
	end
	function controller:Rotate(amount) yaw += amount; fit() end
	function controller:Reset() yaw = math.rad(30); fit() end
	view.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging, lastPosition = input, input.Position
		end
	end)
	local changed = UserInputService.InputChanged:Connect(function(input)
		if dragging and (input == dragging or (dragging.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement)) then
			local delta = input.Position.X - lastPosition.X
			lastPosition = input.Position; yaw -= delta * 0.012; fit()
		end
	end)
	local ended = UserInputService.InputEnded:Connect(function(input)
		if input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = nil end
	end)
	view.Destroying:Connect(function() changed:Disconnect(); ended:Disconnect() end)
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	controller:SetKind(kind)
	return controller
end

function UI.BindStation(window, tentName, terminalName)
	local player = Players.LocalPlayer
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		if not window.Panel.Visible then return end
		elapsed += dt; if elapsed < 0.25 then return end; elapsed = 0
		local hub = workspace:FindFirstChild("ForestGameHub")
		local tent = hub and hub:FindFirstChild(tentName)
		local terminal = tent and tent:FindFirstChild(terminalName)
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local human = character and character:FindFirstChildOfClass("Humanoid")
		if not terminal or not root or not human or human.Health <= 0 or (root.Position - terminal.Position).Magnitude > 18 then
			window.Panel.Visible = false
		end
	end)
	ReplicatedStorage:WaitForChild("GameRemotes"):WaitForChild("StateUpdate").OnClientEvent:Connect(function(state)
		if state.inMission == true then window.Panel.Visible = false end
	end)
	player.CharacterRemoving:Connect(function() window.Panel.Visible = false end)
end

function UI.LoadStatus(snapshot, readyMessage)
	if snapshot.status == "ready" then return readyMessage end
	if snapshot.status == "saving" then return "Saving your collection..." end
	if snapshot.status == "unavailable" then
		return snapshot.reason == "studio_api_disabled"
			and "Studio saving is disabled. Enable Studio API access in Experience Settings → Security."
			or "Your collection is unavailable. Reopen this station to retry."
	end
	return "Loading your saved collection..."
end
return UI

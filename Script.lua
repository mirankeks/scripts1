local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local function getPlayer()
	local plr = Players.LocalPlayer
	local tries = 0
	while not plr and tries < 100 do
		task.wait(0.05)
		plr = Players.LocalPlayer
		tries = tries + 1
	end
	return plr
end

local player = getPlayer()
if not player then
	warn("[Mambita] LocalPlayer не найден")
	return
end

local function pickGuiParent()
	if type(gethui) == "function" then
		local ok, res = pcall(gethui)
		if ok and typeof(res) == "Instance" then
			return res
		end
	end

	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and typeof(coreGui) == "Instance" then
		return coreGui
	end

	return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
end

local function destroyOld(parent)
	if not parent then return end
	local ok, old = pcall(function()
		return parent:FindFirstChild("CustomHubUI")
	end)
	if ok and old then
		pcall(function() old:Destroy() end)
	end
end

local primaryParent = pickGuiParent()
local playerGui = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)

destroyOld(primaryParent)
destroyOld(playerGui)

local COLORS = {
	Background = Color3.fromRGB(19, 19, 21),
	Sidebar = Color3.fromRGB(16, 16, 18),
	Card = Color3.fromRGB(24, 24, 27),
	SearchBg = Color3.fromRGB(28, 28, 31),
	TabActive = Color3.fromRGB(32, 32, 37),
	Border = Color3.fromRGB(40, 40, 45),
	Text = Color3.fromRGB(220, 220, 226),
	TextMuted = Color3.fromRGB(145, 145, 155),
	ToggleOff = Color3.fromRGB(36, 36, 40),
	ToggleOn = Color3.fromRGB(90, 90, 102),
	Knob = Color3.fromRGB(245, 245, 248),
}

local COLOR_PRESETS = {
	{ name = "White",  color = Color3.fromRGB(240, 240, 245) },
	{ name = "Red",    color = Color3.fromRGB(255, 75, 75) },
	{ name = "Green",  color = Color3.fromRGB(80, 235, 120) },
	{ name = "Cyan",   color = Color3.fromRGB(70, 225, 255) },
	{ name = "Yellow", color = Color3.fromRGB(255, 215, 70) },
	{ name = "Purple", color = Color3.fromRGB(185, 110, 255) },
}

local FONTS = {
	Header = Enum.Font.GothamMedium,
	Item = Enum.Font.RobotoMono,
}

local function addCorner(parent, radius)
	local ok, corner = pcall(function()
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = parent
		return c
	end)
	return ok and corner or nil
end

local function addStroke(parent, color, thickness)
	local ok, stroke = pcall(function()
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = thickness or 1
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = parent
		return s
	end)
	return ok and stroke or nil
end

local function applyText(label, text, size, color, font)
	label.Text = text or ""
	label.Font = font or FONTS.Item
	label.TextSize = size or 13
	label.TextColor3 = color or COLORS.Text
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Center
	label.RichText = false
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomHubUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.DisplayOrder = 999999 end)

local guiParent = primaryParent
local mounted = false
if guiParent then
	mounted = pcall(function()
		screenGui.Parent = guiParent
	end)
end
if (not mounted or screenGui.Parent == nil) and playerGui then
	guiParent = playerGui
	screenGui.Parent = playerGui
end

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleHubButton"
toggleBtn.Size = UDim2.fromOffset(104, 34)
toggleBtn.Position = UDim2.fromOffset(14, 48)
toggleBtn.BackgroundColor3 = COLORS.Sidebar
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = FONTS.Item
toggleBtn.TextSize = 12
toggleBtn.TextColor3 = COLORS.Text
toggleBtn.Text = "Mambita"
toggleBtn.ZIndex = 10
toggleBtn.Parent = screenGui
addCorner(toggleBtn, 6)
addStroke(toggleBtn, COLORS.Border, 1)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(500, 480)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = COLORS.Background
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 10)
addStroke(mainFrame, COLORS.Border, 1)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	if vp.X <= 0 or vp.Y <= 0 then return end
	local scale = math.min((vp.X - 20) / 500, (vp.Y - 20) / 480, 1)
	uiScale.Scale = math.clamp(scale, 0.45, 1)
end
updateScale()
pcall(function()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateScale)
end)

toggleBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

local sidebar = Instance.new("Frame")
sidebar.Name = "Sidebar"
sidebar.Size = UDim2.new(0, 150, 1, 0)
sidebar.BackgroundColor3 = COLORS.Sidebar
sidebar.BorderSizePixel = 0
sidebar.Parent = mainFrame

local sidebarLine = Instance.new("Frame")
sidebarLine.Size = UDim2.new(0, 1, 1, 0)
sidebarLine.Position = UDim2.new(1, -1, 0, 0)
sidebarLine.BackgroundColor3 = COLORS.Border
sidebarLine.BorderSizePixel = 0
sidebarLine.Parent = sidebar

local logoArea = Instance.new("Frame")
logoArea.Name = "LogoArea"
logoArea.Size = UDim2.new(1, 0, 0, 52)
logoArea.BackgroundTransparency = 1
logoArea.Parent = sidebar

local logoTitle = Instance.new("TextLabel")
logoTitle.Size = UDim2.new(1, -20, 1, 0)
logoTitle.Position = UDim2.fromOffset(12, 0)
logoTitle.Parent = logoArea
applyText(logoTitle, "Mambita Scripts", 14, COLORS.Text, FONTS.Item)

local tabsContainer = Instance.new("Frame")
tabsContainer.Size = UDim2.new(1, -16, 1, -68)
tabsContainer.Position = UDim2.fromOffset(8, 60)
tabsContainer.BackgroundTransparency = 1
tabsContainer.Parent = sidebar

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.Padding = UDim.new(0, 6)
tabsLayout.SortOrder = Enum.SortOrder.LayoutOrder
tabsLayout.Parent = tabsContainer

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, -150, 0, 52)
topBar.Position = UDim2.fromOffset(150, 0)
topBar.BackgroundTransparency = 1
topBar.Parent = mainFrame

local topBarLine = Instance.new("Frame")
topBarLine.Size = UDim2.new(1, 0, 0, 1)
topBarLine.Position = UDim2.new(0, 0, 1, -1)
topBarLine.BackgroundColor3 = COLORS.Border
topBarLine.BorderSizePixel = 0
topBarLine.Parent = topBar

local activeTabLabel = Instance.new("TextLabel")
activeTabLabel.Size = UDim2.new(0, 160, 1, 0)
activeTabLabel.Position = UDim2.fromOffset(14, 0)
activeTabLabel.Parent = topBar
applyText(activeTabLabel, "Visuals", 14, COLORS.Text, FONTS.Header)

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.fromOffset(130, 28)
searchBox.Position = UDim2.new(1, -142, 0.5, 0)
searchBox.AnchorPoint = Vector2.new(0, 0.5)
searchBox.BackgroundColor3 = COLORS.SearchBg
searchBox.BorderSizePixel = 0
searchBox.ClearTextOnFocus = false
searchBox.PlaceholderText = "Search"
searchBox.PlaceholderColor3 = COLORS.TextMuted
searchBox.Text = ""
searchBox.Font = FONTS.Item
searchBox.TextSize = 13
searchBox.TextColor3 = COLORS.Text
searchBox.TextXAlignment = Enum.TextXAlignment.Center
searchBox.Parent = topBar
addCorner(searchBox, 6)
addStroke(searchBox, COLORS.Border, 1)

local contentArea = Instance.new("ScrollingFrame")
contentArea.Size = UDim2.new(1, -150, 1, -52)
contentArea.Position = UDim2.fromOffset(150, 52)
contentArea.BackgroundTransparency = 1
contentArea.BorderSizePixel = 0
contentArea.ScrollBarThickness = 3
contentArea.ScrollBarImageColor3 = COLORS.Border
contentArea.CanvasSize = UDim2.fromOffset(0, 0)
contentArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentArea.Parent = mainFrame

local contentPadding = Instance.new("UIPadding")
contentPadding.PaddingTop = UDim.new(0, 10)
contentPadding.PaddingBottom = UDim.new(0, 10)
contentPadding.PaddingLeft = UDim.new(0, 10)
contentPadding.PaddingRight = UDim.new(0, 10)
contentPadding.Parent = contentArea

local UI = { Pages = {}, TabButtons = {} }

function UI.createTab(name, order)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = COLORS.Sidebar
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.LayoutOrder = order or 1
	btn.Text = ""
	btn.Parent = tabsContainer
	addCorner(btn, 6)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.Parent = btn
	applyText(lbl, name, 13, COLORS.TextMuted, FONTS.Item)

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 0, 0)
	page.AutomaticSize = Enum.AutomaticSize.Y
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = contentArea

	local leftColumn = Instance.new("Frame")
	leftColumn.Size = UDim2.new(0.5, -5, 0, 0)
	leftColumn.AutomaticSize = Enum.AutomaticSize.Y
	leftColumn.BackgroundTransparency = 1
	leftColumn.Parent = page

	local leftLayout = Instance.new("UIListLayout")
	leftLayout.Padding = UDim.new(0, 10)
	leftLayout.SortOrder = Enum.SortOrder.LayoutOrder
	leftLayout.Parent = leftColumn

	local rightColumn = Instance.new("Frame")
	rightColumn.Size = UDim2.new(0.5, -5, 0, 0)
	rightColumn.Position = UDim2.new(0.5, 5, 0, 0)
	rightColumn.AutomaticSize = Enum.AutomaticSize.Y
	rightColumn.BackgroundTransparency = 1
	rightColumn.Parent = page

	local rightLayout = Instance.new("UIListLayout")
	rightLayout.Padding = UDim.new(0, 10)
	rightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rightLayout.Parent = rightColumn

	UI.Pages[name] = page
	UI.TabButtons[name] = { button = btn, label = lbl }
	btn.MouseButton1Click:Connect(function()
		UI.selectTab(name)
	end)
	return leftColumn, rightColumn
end

function UI.selectTab(name)
	for tabName, page in pairs(UI.Pages) do
		local active = (tabName == name)
		page.Visible = active
		local data = UI.TabButtons[tabName]
		if data then
			data.button.BackgroundColor3 = active and COLORS.TabActive or COLORS.Sidebar
			data.label.TextColor3 = active and COLORS.Text or COLORS.TextMuted
		end
	end
	activeTabLabel.Text = name
end

function UI.createCard(titleText, parent, order)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 38)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = COLORS.Card
	card.BorderSizePixel = 0
	card.LayoutOrder = order or 1
	card.Parent = parent
	addCorner(card, 6)
	addStroke(card, COLORS.Border, 1)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -20, 0, 36)
	header.Position = UDim2.fromOffset(10, 0)
	header.Parent = card
	applyText(header, titleText or "", 14, COLORS.Text, FONTS.Header)

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.fromOffset(0, 36)
	line.BackgroundColor3 = COLORS.Border
	line.BorderSizePixel = 0
	line.Parent = card

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, -20, 0, 0)
	body.Position = UDim2.fromOffset(10, 44)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.BackgroundTransparency = 1
	body.Parent = card

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = body

	local pad = Instance.new("UIPadding")
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = body

	return body
end

function UI.addToggle(body, text, defaultState, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundTransparency = 1
	row.Parent = body

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -48, 1, 0)
	label.Parent = row
	applyText(label, text, 13, COLORS.Text, FONTS.Item)

	local state = defaultState == true
	local track = Instance.new("TextButton")
	track.Size = UDim2.fromOffset(38, 20)
	track.Position = UDim2.new(1, -38, 0.5, 0)
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Text = ""
	track.AutoButtonColor = false
	track.BorderSizePixel = 0
	track.BackgroundColor3 = state and COLORS.ToggleOn or COLORS.ToggleOff
	track.Parent = row
	addCorner(track, 10)
	addStroke(track, COLORS.Border, 1)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.fromOffset(3, 3)
	knob.AnchorPoint = state and Vector2.new(0, 0.5) or Vector2.new(0, 0)
	knob.BackgroundColor3 = COLORS.Knob
	knob.BorderSizePixel = 0
	knob.Parent = track
	addCorner(knob, 7)

	local function refresh()
		track.BackgroundColor3 = state and COLORS.ToggleOn or COLORS.ToggleOff
		knob.AnchorPoint = state and Vector2.new(0, 0.5) or Vector2.new(0, 0)
		pcall(function()
			TweenService:Create(knob, TweenInfo.new(0.12), {
				Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.fromOffset(3, 3)
			}):Play()
		end)
	end

	track.MouseButton1Click:Connect(function()
		state = not state
		refresh()
		if callback then callback(state) end
	end)
end

-- Вкладка Visuals
local visualsLeft, visualsRight = UI.createTab("Visuals", 1)
local modesCard = UI.createCard("ESP Modes", visualsLeft, 1)
local colorCard = UI.createCard("ESP Color", visualsRight, 1)
UI.selectTab("Visuals")

local ESP_CONFIG = {
	Enabled = false,
	Highlight = false,
	Box = true,
	Box3D = false,
	Skeleton = false,
	Tracer = false,
	Color = COLOR_PRESETS[1].color,
}

UI.addToggle(modesCard, "ESP Enabled", false, function(v) ESP_CONFIG.Enabled = v end)
UI.addToggle(modesCard, "Highlight", false, function(v) ESP_CONFIG.Highlight = v end)
UI.addToggle(modesCard, "Box", true, function(v) ESP_CONFIG.Box = v end)
UI.addToggle(modesCard, "3D Box", false, function(v) ESP_CONFIG.Box3D = v end)
UI.addToggle(modesCard, "Skeleton", false, function(v) ESP_CONFIG.Skeleton = v end)
UI.addToggle(modesCard, "Tracer", false, function(v) ESP_CONFIG.Tracer = v end)

local colorButtons = {}
for i, preset in ipairs(COLOR_PRESETS) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 28)
	btn.BackgroundColor3 = COLORS.SearchBg
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.LayoutOrder = i
	btn.Text = ""
	btn.Parent = colorCard
	addCorner(btn, 4)
	local stroke = addStroke(btn, i == 1 and preset.color or COLORS.Border, 1)

	local swatch = Instance.new("Frame")
	swatch.Size = UDim2.fromOffset(14, 14)
	swatch.Position = UDim2.new(0, 8, 0.5, 0)
	swatch.AnchorPoint = Vector2.new(0, 0.5)
	swatch.BackgroundColor3 = preset.color
	swatch.BorderSizePixel = 0
	swatch.Parent = btn
	addCorner(swatch, 3)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -32, 1, 0)
	lbl.Position = UDim2.fromOffset(30, 0)
	lbl.Parent = btn
	applyText(lbl, preset.name, 13, COLORS.Text, FONTS.Item)

	btn.MouseButton1Click:Connect(function()
		ESP_CONFIG.Color = preset.color
		for _, item in ipairs(colorButtons) do
			local active = item.btn == btn
			if item.stroke then
				item.stroke.Color = active and preset.color or COLORS.Border
			end
			item.btn.BackgroundColor3 = active and COLORS.TabActive or COLORS.SearchBg
		end
	end)

	table.insert(colorButtons, { btn = btn, stroke = stroke })
end

local hasDrawing = false
do
	local ok = pcall(function()
		if type(Drawing) == "table" and type(Drawing.new) == "function" then
			local test = Drawing.new("Line")
			if test and test.Remove then
				test:Remove()
			end
			hasDrawing = true
		end
	end)
	if not ok then
		hasDrawing = false
	end
end

local SKELETON_PAIRS_R15 = {
	{ "Head", "UpperTorso" },
	{ "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" },
	{ "LeftUpperArm", "LeftLowerArm" },
	{ "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" },
	{ "RightUpperArm", "RightLowerArm" },
	{ "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" },
	{ "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" },
	{ "RightUpperLeg", "RightLowerLeg" },
	{ "RightLowerLeg", "RightFoot" },
}

local SKELETON_PAIRS_R6 = {
	{ "Head", "Torso" },
	{ "Torso", "Left Arm" },
	{ "Torso", "Right Arm" },
	{ "Torso", "Left Leg" },
	{ "Torso", "Right Leg" },
}

local function safeNewLine(thickness)
	if not hasDrawing then return nil end
	local ok, l = pcall(function()
		local line = Drawing.new("Line")
		line.Thickness = thickness or 1.5
		line.Transparency = 1
		line.Visible = false
		return line
	end)
	return ok and l or nil
end

local espObjects = {}

local function createEspForPlayer(plr)
	if plr == player then return end

	local boxLines = {}
	local box3DLines = {}
	local skeletonLines = {}
	local tracer = nil

	if hasDrawing then
		for i = 1, 4 do boxLines[i] = safeNewLine(1.5) end
		for i = 1, 12 do box3DLines[i] = safeNewLine(1.3) end
		for i = 1, 14 do skeletonLines[i] = safeNewLine(1.4) end
		tracer = safeNewLine(1.2)
	end

	local hl = nil
	pcall(function()
		hl = Instance.new("Highlight")
		hl.Name = "MambitaESP_Highlight"
		hl.FillTransparency = 0.85
		hl.OutlineTransparency = 0
		hl.Enabled = false
		hl.Parent = guiParent
	end)

	espObjects[plr] = {
		box = boxLines,
		box3D = box3DLines,
		skeleton = skeletonLines,
		tracer = tracer,
		highlight = hl,
	}
end

local function setLineVisible(line, visible, color, fromPos, toPos)
	if not line then return end
	pcall(function()
		line.Visible = visible
		if visible then
			if color then line.Color = color end
			if fromPos then line.From = fromPos end
			if toPos then line.To = toPos end
		end
	end)
end

local function hideDrawingOnly(item)
	for _, l in ipairs(item.box) do setLineVisible(l, false) end
	for _, l in ipairs(item.box3D) do setLineVisible(l, false) end
	for _, l in ipairs(item.skeleton) do setLineVisible(l, false) end
	setLineVisible(item.tracer, false)
end

local function hideEspItem(item)
	hideDrawingOnly(item)
	if item.highlight then
		pcall(function() item.highlight.Enabled = false end)
	end
end

local function removeEspForPlayer(plr)
	local item = espObjects[plr]
	if not item then return end
	for _, l in ipairs(item.box) do if l then pcall(function() l:Remove() end) end end
	for _, l in ipairs(item.box3D) do if l then pcall(function() l:Remove() end) end end
	for _, l in ipairs(item.skeleton) do if l then pcall(function() l:Remove() end) end end
	if item.tracer then pcall(function() item.tracer:Remove() end) end
	if item.highlight then pcall(function() item.highlight:Destroy() end) end
	espObjects[plr] = nil
end

for _, plr in ipairs(Players:GetPlayers()) do
	createEspForPlayer(plr)
end
Players.PlayerAdded:Connect(createEspForPlayer)
Players.PlayerRemoving:Connect(removeEspForPlayer)

local function worldToScreen(cam, pos)
	local ok, v, onScreen = pcall(function()
		return cam:WorldToViewportPoint(pos)
	end)
	if not ok or not v then
		return Vector2.zero, false
	end
	return Vector2.new(v.X, v.Y), onScreen
end

RunService.RenderStepped:Connect(function()
	local cam = workspace.CurrentCamera
	if not cam then return end

	local vp = cam.ViewportSize
	local tracerOrigin = Vector2.new(vp.X * 0.5, vp.Y)

	for plr, item in pairs(espObjects) do
		local char = plr.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local valid = ESP_CONFIG.Enabled and char and root and hum and hum.Health > 0

		if not valid then
			hideEspItem(item)
		else
			local col = ESP_CONFIG.Color

			if item.highlight then
				pcall(function()
					item.highlight.Adornee = char
					item.highlight.FillColor = col
					item.highlight.OutlineColor = col
					item.highlight.Enabled = ESP_CONFIG.Highlight
				end)
			end

			local rootPos, onScreen = worldToScreen(cam, root.Position)
			if not hasDrawing or not onScreen then
				hideDrawingOnly(item)
			else
				local cf = root.CFrame
				local halfX = math.max(root.Size.X * 0.5 + 0.8, 1.8)
				local halfY = math.max(root.Size.Y

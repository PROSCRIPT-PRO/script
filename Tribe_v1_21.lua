local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local ESP = false
local ESP_MAX = 3

local AUTO_EAT = false
local FOOD_NAMES = {"apple", "cake", "pizza", "bambo"}
local EAT_DELAY = 0
local HP_DEFAULT = 100
local HP_CAP = 125
local EAT_BELOW = 125
local EAT_SKIP = 1

local AIM = false
local AIM_DISTANCE = 60
local AIM_MIN, AIM_MAX = 1, 60

local SPEED_BOOST = false
local DASH_INTERVAL = 0.4
local DASH_DISTANCE = 8
local DASH_TIME = 0.1

local ANTI_WATER = false
local ANTI_SLOW = false
local ANTI_SLOW_SPEED = 20

local TEST_CAMERA = false
local Show
local FULL_BRIGHT = false
local NO_FOG = false

local Character, Humanoid, Root
local OldWalkSpeed, OldAutoRotate
local DashLeft = 0
local DashDirection = Vector3.zero

local function SetupCharacter(char)
	Character = char
	Humanoid = nil
	Root = nil
	DashLeft = 0

	local hum = char:WaitForChild("Humanoid")
	local root = char:WaitForChild("HumanoidRootPart")
	if Character ~= char then return end

	Humanoid, Root = hum, root
	OldWalkSpeed = hum.WalkSpeed
	OldAutoRotate = hum.AutoRotate
end

local OnRespawn

LP.CharacterAdded:Connect(function(char)
	task.spawn(function()
		char:WaitForChild("HumanoidRootPart")
		if OnRespawn then OnRespawn() end
	end)
end)

if LP.Character then
	task.spawn(SetupCharacter, LP.Character)
end
LP.CharacterAdded:Connect(SetupCharacter)

local function Alive()
	return Humanoid and Root and Root.Parent and Humanoid.Health > 0
end

for _, name in ipairs({"TribeSurvivalHub", "TribePlayerWarning", "MobileCamera3DGui", "AntiWaterV2"}) do
	local old = PG:FindFirstChild(name)
	if old then old:Destroy() end
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TribeSurvivalHub"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Gui.Parent = PG

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(430,370)
Main.Position = UDim2.new(0.5,-215,0.25,0)
Main.BackgroundColor3 = Color3.fromRGB(14,19,30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.94
MainScale.Parent = Main

local OPEN_TWEEN = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local CLOSE_TWEEN = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local TAB_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local function PlayTween(object, info, properties)
    local tween = TweenService:Create(object, info, properties)
    tween:Play()
    return tween
end

local PRESS_TWEEN = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local RELEASE_TWEEN = TweenInfo.new(0.14, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local function AddPressAnimation(button)
    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = button

    local stroke = button:FindFirstChildOfClass("UIStroke")
    local normalStrokeColor = stroke and stroke.Color or nil
    local normalStrokeTransparency = stroke and stroke.Transparency or nil

    local function isPress(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch
    end

    button.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        PlayTween(scale, PRESS_TWEEN, {Scale = 0.94})
        if stroke then
            PlayTween(stroke, PRESS_TWEEN, {
                Color = Color3.fromRGB(90, 210, 255),
                Transparency = 0.05
            })
        end
    end)

    button.InputEnded:Connect(function(input)
        if not isPress(input) then return end
        PlayTween(scale, RELEASE_TWEEN, {Scale = 1})
        if stroke and normalStrokeColor then
            PlayTween(stroke, RELEASE_TWEEN, {
                Color = normalStrokeColor,
                Transparency = normalStrokeTransparency
            })
        end
    end)
end

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0,15)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 1.8
MainStroke.Color = Color3.fromRGB(0,190,255)
MainStroke.Transparency = 0.08
MainStroke.Parent = Main

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20,29,46)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10,13,22))
})
MainGradient.Rotation = 90
MainGradient.Parent = Main

local HeaderLine = Instance.new("Frame")
HeaderLine.Name = "HeaderLine"
HeaderLine.Size = UDim2.new(1,-20,0,1)
HeaderLine.Position = UDim2.fromOffset(10,39)
HeaderLine.BackgroundColor3 = Color3.fromRGB(0,175,255)
HeaderLine.BackgroundTransparency = 0.35
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,-80,0,21)
Title.Position = UDim2.fromOffset(12,0)
Title.BackgroundTransparency = 1
Title.Text = "⚡ TRIBE SURVIVAL V4"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1,-90,0,14)
Subtitle.Position = UDim2.fromOffset(13,20)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "SURVIVAL CONTROL PANEL  •  V4"
Subtitle.TextColor3 = Color3.fromRGB(105,170,205)
Subtitle.Font = Enum.Font.GothamMedium
Subtitle.TextSize = 8
Subtitle.TextXAlignment = Enum.TextXAlignment.Left
Subtitle.Parent = Main

local Hide = Instance.new("TextButton")
Hide.Size = UDim2.fromOffset(30,28)
Hide.Position = UDim2.new(1,-36,0,4)
Hide.BackgroundColor3 = Color3.fromRGB(20,95,135)
Hide.Text = "-"
Hide.TextColor3 = Color3.new(1,1,1)
Hide.Font = Enum.Font.GothamBold
Hide.TextSize = 16
Hide.BorderSizePixel = 0
Hide.Parent = Main

local HideCorner = Instance.new("UICorner")
HideCorner.CornerRadius = UDim.new(0,9)
HideCorner.Parent = Hide
AddPressAnimation(Hide)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,108,1,-50)
Sidebar.Position = UDim2.fromOffset(8,43)
Sidebar.BackgroundColor3 = Color3.fromRGB(16,25,39)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0,11)
local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Color3.fromRGB(44,87,119)
SidebarStroke.Transparency = 0.45
SidebarStroke.Thickness = 1
SidebarStroke.Parent = Sidebar
SidebarCorner.Parent = Sidebar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-128,1,-50)
Content.Position = UDim2.fromOffset(120,43)
Content.BackgroundColor3 = Color3.fromRGB(17,24,36)
Content.BorderSizePixel = 0
Content.ClipsDescendants = true
Content.Parent = Main

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0,11)
local ContentStroke = Instance.new("UIStroke")
ContentStroke.Color = Color3.fromRGB(39,76,105)
ContentStroke.Transparency = 0.5
ContentStroke.Thickness = 1
ContentStroke.Parent = Content
ContentCorner.Parent = Content

local Pages = {}

local function CreatePage(name)
	local Page = Instance.new("ScrollingFrame")
	Page.Name = name
	Page.Size = UDim2.fromScale(1,1)
	Page.BackgroundTransparency = 1
	Page.BorderSizePixel = 0
	Page.ScrollBarThickness = 3
	Page.CanvasSize = UDim2.new(0,0,0,450)
	Page.Visible = false
	Page.Parent = Content
	Pages[name] = Page
	return Page
end

local MainPage = CreatePage("MAIN")
MainPage.CanvasSize = UDim2.new(0,0,0,286) -- fits exactly, no empty space at the bottom
local AimPage = CreatePage("AIM")
local SpeedPage = CreatePage("SPEED")
local AntiPage = CreatePage("ANTI")
local MiscPage = CreatePage("MISC")

local SidebarButtons = {}

local function CreateSideButton(text,y)
	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(1,-10,0,35)
	Button.Position = UDim2.fromOffset(5,y)
	Button.BackgroundColor3 = Color3.fromRGB(27,39,56)
	Button.Text = text
	Button.TextColor3 = Color3.fromRGB(220,220,220)
	Button.Font = Enum.Font.GothamBold
	Button.TextSize = 10
	Button.BorderSizePixel = 0
	Button.Parent = Sidebar

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0,8)
	Corner.Parent = Button

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Color3.fromRGB(53,91,122)
	Stroke.Transparency = 0.65
	Stroke.Thickness = 1
	Stroke.Parent = Button
	AddPressAnimation(Button)

	SidebarButtons[text] = Button
	return Button
end

local MainTab = CreateSideButton("MAIN",5)
local AimTab = CreateSideButton("AIM",41)
local SpeedTab = CreateSideButton("SPEED",77)
local AntiTab = CreateSideButton("ANTI",113)
local MiscTab = CreateSideButton("MISC",149)

local CurrentTab = nil
local TabAnimating = false
local function OpenTab(name)
    if CurrentTab == name or TabAnimating then return end
    CurrentTab = name
    TabAnimating = true

    for pageName, page in pairs(Pages) do
        if pageName == name then
            page.Visible = true
            page.Position = UDim2.fromOffset(12, 0)
            PlayTween(page, TAB_TWEEN, {Position = UDim2.fromOffset(0, 0)})
        else
            page.Visible = false
            page.Position = UDim2.fromOffset(0, 0)
        end
    end

    for buttonName, button in pairs(SidebarButtons) do
        if buttonName == name then
            PlayTween(button, TAB_TWEEN, {BackgroundColor3 = Color3.fromRGB(0,135,205)})
            button.TextColor3 = Color3.new(1,1,1)
        else
            PlayTween(button, TAB_TWEEN, {BackgroundColor3 = Color3.fromRGB(27,39,56)})
            button.TextColor3 = Color3.fromRGB(220,220,220)
        end
    end
    task.delay(0.2, function() TabAnimating = false end)
end
MainTab.MouseButton1Click:Connect(function() OpenTab("MAIN") end)
AimTab.MouseButton1Click:Connect(function() OpenTab("AIM") end)
SpeedTab.MouseButton1Click:Connect(function() OpenTab("SPEED") end)
AntiTab.MouseButton1Click:Connect(function() OpenTab("ANTI") end)
MiscTab.MouseButton1Click:Connect(function() OpenTab("MISC") end)

local function PageTitle(parent,text)
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1,-20,0,28)
	Label.Position = UDim2.fromOffset(10,7)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.fromRGB(125,213,255)
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 15
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = parent
	local Accent = Instance.new("Frame")
	Accent.Size = UDim2.fromOffset(34,2)
	Accent.Position = UDim2.fromOffset(10,34)
	Accent.BackgroundColor3 = Color3.fromRGB(0,190,255)
	Accent.BorderSizePixel = 0
	Accent.Parent = parent
	local AccentCorner = Instance.new("UICorner")
	AccentCorner.CornerRadius = UDim.new(1,0)
	AccentCorner.Parent = Accent
	return Label
end

local function CreateButton(parent,text,y)
	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(1,-20,0,34)
	Button.Position = UDim2.fromOffset(10,y)
	Button.BackgroundColor3 = Color3.fromRGB(29,42,60)
	Button.Text = text
	Button.TextColor3 = Color3.new(1,1,1)
	Button.Font = Enum.Font.GothamBold
	Button.TextSize = 11
	Button.BorderSizePixel = 0
	Button.Parent = parent

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0,9)
	Corner.Parent = Button

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Color3.fromRGB(54,103,139)
	Stroke.Transparency = 0.55
	Stroke.Thickness = 1
	Stroke.Parent = Button
	AddPressAnimation(Button)

	return Button
end

local function InfoLabel(page, text, y, h)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1,-20,0,h)
	l.Position = UDim2.fromOffset(10,y)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = Color3.fromRGB(190,190,190)
	l.Font = Enum.Font.Gotham
	l.TextSize = 10
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = page
	return l
end

local function Toggle(page, text, y, callback)
	local state = false
	local b = CreateButton(page, text.." : OFF", y)
	local function set(value)
		state = value
		b.Text = text..(state and " : ON" or " : OFF")
		b.BackgroundColor3 = state and Color3.fromRGB(40,180,40) or Color3.fromRGB(50,50,50)
		callback(state)
	end
	b.MouseButton1Click:Connect(function() set(not state) end)
	return set
end

PageTitle(MainPage,"MAIN")
PageTitle(AimPage,"AIM")
PageTitle(SpeedPage,"SPEED")
PageTitle(AntiPage,"ANTI")
PageTitle(MiscPage,"MISC")


local function CreateMarker(color)
	local circle = Instance.new("Frame")
	circle.Size = UDim2.fromOffset(32, 32)
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.BackgroundTransparency = 1
	circle.Visible = false
	circle.ZIndex = 0
	circle.Parent = Gui
	Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = 2
	stroke.Transparency = 0.6
	stroke.Parent = circle

	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromOffset(180, 18)
	text.AnchorPoint = Vector2.new(0.5, 1)
	text.Position = UDim2.new(0.5, 0, 0, -3)
	text.BackgroundTransparency = 1
	text.TextColor3 = color
	text.TextTransparency = 0.3
	text.TextStrokeTransparency = 0.5
	text.Font = Enum.Font.GothamBold
	text.TextSize = 13
	text.Parent = circle

	return {Circle = circle, Text = text}
end

local Nearby = {}

task.spawn(function()
	while Gui.Parent do
		local list = {}
		if (ESP or AIM) and Root then
			for _, p in ipairs(Players:GetPlayers()) do
				local c = p ~= LP and p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 then
					table.insert(list, {Root = r, Humanoid = h, Name = p.DisplayName, Distance = (Root.Position - r.Position).Magnitude})
				end
			end
			table.sort(list, function(a, b) return a.Distance < b.Distance end)
		end
		Nearby = list
		task.wait(0.2)
	end
end)

-- Shared map scan: works at most about 2 ms per frame
local function ScanMap(handle, running)
	local start = os.clock()
	for i, obj in ipairs(workspace:GetDescendants()) do
		if i % 100 == 0 and os.clock() - start > 0.002 then
			task.wait()
			start = os.clock()
		end
		if not running() then return false end
		handle(obj)
	end
	return true
end

-- ESP GOLD
do
	local enabled, token = false, 0
	local Golds, NearGold = {}, {}
	local Added

	local GoldInfo = InfoLabel(MainPage, "", 257, 18)

	local function Add(obj)
		if not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
		if not obj.Name:lower():find("gold", 1, true) then return end
		Golds[obj] = true
	end

	-- Skip a "gold" part inside a "gold" model to avoid duplicates
	local function IsChildOfGold(obj)
		local model = obj:FindFirstAncestorOfClass("Model")
		while model and model ~= workspace do
			if Golds[model] then return true end
			model = model:FindFirstAncestorOfClass("Model")
		end
		return false
	end

	local function Refresh()
		local list = {}
		for obj in pairs(Golds) do
			if not obj:IsDescendantOf(workspace) then
				Golds[obj] = nil
			elseif Root and not IsChildOfGold(obj) then
				local pos = obj:IsA("Model") and obj:GetPivot().Position or obj.Position
				table.insert(list, {Object = obj, Distance = (Root.Position - pos).Magnitude})
			end
		end
		table.sort(list, function(a, b) return a.Distance < b.Distance end)
		NearGold = list
		GoldInfo.Text = "Gold found: " .. #list
	end

	-- CIRCLE AROUND YOURSELF + DIRECTION ARROW
	local RING_RADIUS = 90
	local Ring = CreateMarker(Color3.fromRGB(0, 190, 255))
	Ring.Circle.Size = UDim2.fromOffset(RING_RADIUS * 2, RING_RADIUS * 2)
	-- Status line under the ring: number of targets found
	Ring.Text.AnchorPoint = Vector2.new(0.5, 0)
	Ring.Text.Position = UDim2.new(0.5, 0, 1, 40)

	-- Arrow and text are children of the ring, placed around its center
	local function CreateText(color, size)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromOffset(150, 20)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.BackgroundTransparency = 1
		label.TextColor3 = color
		label.TextTransparency = 0.3
		label.TextStrokeTransparency = 0.5
		label.Font = Enum.Font.SourceSansBold
		label.TextSize = size
		label.ZIndex = 5
		label.Visible = false
		label.Parent = Ring.Circle
		return label
	end

	local function CreateArrow(color)
		local arrow = CreateText(color, 26)
		arrow.Size = UDim2.fromOffset(26, 26)
		arrow.Text = "▲"
		return {Arrow = arrow, Label = CreateText(color, 15)}
	end

	local PlayerArrows = {}
	for i = 1, ESP_MAX do
		PlayerArrows[i] = CreateArrow(Color3.fromRGB(0, 255, 0))
	end
	local GoldArrow = CreateArrow(Color3.fromRGB(255, 205, 0))

	local function HideArrow(pointer)
		pointer.Arrow.Visible = false
		pointer.Label.Visible = false
	end

	local function PointArrow(pointer, cam, target, name)
		local offset = target - Root.Position
		local direction = cam.CFrame:VectorToObjectSpace(Vector3.new(offset.X, 0, offset.Z))
		-- The camera's Y axis keeps it correct when looking straight down
		local angle = math.atan2(direction.X, direction.Y - direction.Z)
		local x, y = math.sin(angle), -math.cos(angle)

		pointer.Arrow.Position = UDim2.new(0.5, x * RING_RADIUS, 0.5, y * RING_RADIUS)
		pointer.Arrow.Rotation = math.deg(angle)
		pointer.Label.Position = UDim2.new(0.5, x * (RING_RADIUS + 26), 0.5, y * (RING_RADIUS + 26))
		pointer.Label.Text = tostring(name) .. " - " .. math.floor(offset.Magnitude) .. " m"
		pointer.Arrow.Visible = true
		pointer.Label.Visible = true
	end

	local function Draw()
		local cam = workspace.CurrentCamera
		local show = (ESP or enabled) and Alive()
		if show then
			local pos = cam:WorldToViewportPoint(Root.Position)
			show = pos.Z > 0
			Ring.Circle.Position = UDim2.fromOffset(pos.X, pos.Y)
		end
		Ring.Circle.Visible = show and true or false
		if not show then return end

		Ring.Text.Text = "Players: " .. (ESP and #Nearby or 0)
			.. " | Gold: " .. (enabled and #NearGold or 0)

		for i, pointer in ipairs(PlayerArrows) do
			local d = ESP and Nearby[i]
			if d and d.Root.Parent then
				PointArrow(pointer, cam, d.Root.Position, d.Name)
			else
				HideArrow(pointer)
			end
		end

		local item = enabled and NearGold[1]
		local obj = item and item.Object
		if obj and obj.Parent then
			local pos = obj:IsA("Model") and obj:GetPivot().Position or obj.Position
			PointArrow(GoldArrow, cam, pos, obj.Name)
		else
			HideArrow(GoldArrow)
		end
	end

	-- On error, show it under the ring so it can be screenshotted
	local lastDraw = 0
	RunService.RenderStepped:Connect(function()
		if not (ESP or enabled or Ring.Circle.Visible) then return end
		local now = os.clock()
		if now - lastDraw < 1 / 20 then return end
		lastDraw = now
		local ok, err = pcall(Draw)
		if not ok then
			Ring.Text.Text = "ERROR: " .. tostring(err):sub(-80)
		end
	end)

	Toggle(MainPage, "ESP", 145, function(on)
		ESP = on
		enabled = on
		token += 1
		local myToken = token
		if Added then
			Added:Disconnect()
			Added = nil
		end
		table.clear(Golds)
		NearGold = {}
		GoldInfo.Text = on and "Scanning..." or ""
		if not on then return end

		Added = workspace.DescendantAdded:Connect(Add)
		task.spawn(function()
			if not ScanMap(Add, function() return token == myToken end) then return end
			while token == myToken and Gui.Parent do
				Refresh()
				task.wait(1)
			end
		end)
	end)
end

Toggle(MainPage, "A\u{FFF6}\u{FFF6}\u{FFF6}u\u{FFF6}\u{FFF6}\u{FFF6}t\u{FFF6}\u{FFF6}\u{FFF6}o\u{FFF6}\u{FFF6} e\u{FFF6}\u{FFF6}\u{FFF6}\u{FFF6}a\u{FFF6}\u{FFF6}\u{FFF6}\u{FFF6}\u{FFF6}\u{FFF6}t\u{FFF6}\u{FFF6}", 185, function(on) AUTO_EAT = on end)
local EatInfo = InfoLabel(MainPage, "Apple, Cake, Pizza, Bamboo\nEats when HP is below " .. HP_CAP, 223, 30)
local EAT_IDLE_TEXT = "Apple, Cake, Pizza, Bamboo\nEats when HP is below " .. HP_CAP

local function SetEatInfo(text)
	if EatInfo.Text ~= text then EatInfo.Text = text end
end

local function FoodRank(obj)
	if not obj:IsA("Tool") then return nil end
	local n = obj.Name:lower()
	for i, food in ipairs(FOOD_NAMES) do
		if n:find(food, 1, true) then return i end
	end
	return nil
end

local function IsFood(obj)
	return FoodRank(obj) ~= nil
end

local function FindFood()
	local containers = {}
	if Character then table.insert(containers, Character) end
	local backpack = LP:FindFirstChildOfClass("Backpack")
	if backpack then table.insert(containers, backpack) end

	local best, bestScore
	for _, container in ipairs(containers) do
		local held = container == Character
		for _, obj in ipairs(container:GetChildren()) do
			local rank = FoodRank(obj)
			if rank then
				local score = (held and 0 or 100) + rank
				if not bestScore or score < bestScore then
					best, bestScore = obj, score
				end
			end
		end
	end
	return best
end

local function UseFood(food)
	local scripts = food:FindFirstChild("FoodScripts")
	local mobile = scripts and scripts:FindFirstChild("MobileEat")
	if mobile and mobile:IsA("BindableEvent") then
		mobile:Fire()
	else
		food:Activate()
	end
end

local IsEating = false -- AUTO FARM reads this to pause
local FarmOn = false

task.spawn(function()
	local previous, eatingHum
	while Gui.Parent do
		local needEat = AUTO_EAT and Alive()
			and Humanoid.Health < math.min(Humanoid.MaxHealth, HP_CAP) and Humanoid.Health > EAT_SKIP
		local food = needEat and FindFood()
		IsEating = food and true or false

		if food then
			local hum = Humanoid
			if eatingHum ~= hum then
				eatingHum = hum
				previous = Character and Character:FindFirstChildOfClass("Tool")
			end

			local ok = pcall(function()
				if food.Parent ~= Character then
					hum:EquipTool(food)
					task.wait(EAT_DELAY)
				end
				if food.Parent == Character then
					UseFood(food)
					SetEatInfo("Eating: " .. food.Name .. "\nHP: " .. math.floor(hum.Health))
				end
			end)
			if not ok then SetEatInfo("Eating failed, retrying...") end
		else
			if needEat then
				SetEatInfo("Out of food!\nHP: " .. math.floor(Humanoid.Health))
			elseif not eatingHum then
				SetEatInfo(EAT_IDLE_TEXT)
			end

			if eatingHum then
				if eatingHum == Humanoid and Alive() then
					if previous and previous.Parent and not IsFood(previous) then
						eatingHum:EquipTool(previous)
					elseif not previous then
						eatingHum:UnequipTools()
					end
				end
				previous, eatingHum = nil, nil
				SetEatInfo(EAT_IDLE_TEXT)
			end
		end
		task.wait(food and EAT_DELAY or (AUTO_EAT and 0.1 or 0.25))
	end
end)

local hpLastHum, hpLast

task.spawn(function()
	while Gui.Parent do
		local hum = Alive() and Humanoid
		if hum then
			if hum ~= hpLastHum then
				pcall(function() hum.MaxHealth = HP_DEFAULT end)
				hpLastHum, hpLast = hum, hum.Health
			end
			local now = hum.Health
			if now < hpLast then
				SetEatInfo(string.format("Lost %d HP\nHP: %d/%d", math.floor(hpLast - now), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			elseif now > hpLast then
				SetEatInfo(string.format("Healed %d HP\nHP: %d/%d", math.floor(now - hpLast), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			end
			hpLast = now
		end
		task.wait(0.2)
	end
end)

Toggle(AimPage, "AIM", 45, function(on)
	AIM = on
	if Humanoid then
		if on then
			OldAutoRotate = Humanoid.AutoRotate
		else
			Humanoid.AutoRotate = OldAutoRotate
		end
	end
end)

InfoLabel(AimPage, "Aims at the nearest player\nHorizontal only", 83, 35)

local AIMDistanceLabel = Instance.new("TextLabel")
AIMDistanceLabel.Size = UDim2.new(1,-20,0,20)
AIMDistanceLabel.Position = UDim2.fromOffset(10,125)
AIMDistanceLabel.BackgroundTransparency = 1
AIMDistanceLabel.Text = "AIM DISTANCE: 60"
AIMDistanceLabel.TextColor3 = Color3.fromRGB(210,210,210)
AIMDistanceLabel.Font = Enum.Font.GothamBold
AIMDistanceLabel.TextSize = 11
AIMDistanceLabel.TextXAlignment = Enum.TextXAlignment.Left
AIMDistanceLabel.Parent = AimPage

local AIMSlider = Instance.new("Frame")
AIMSlider.Size = UDim2.new(1,-20,0,16)
AIMSlider.Position = UDim2.fromOffset(10,150)
AIMSlider.BackgroundColor3 = Color3.fromRGB(55,55,55)
AIMSlider.BorderSizePixel = 0
AIMSlider.Active = true
AIMSlider.Parent = AimPage

local AISC = Instance.new("UICorner")
AISC.CornerRadius = UDim.new(0,8)
AISC.Parent = AIMSlider

local AIMKnob = Instance.new("Frame")
AIMKnob.Size = UDim2.fromOffset(16,16)
AIMKnob.Position = UDim2.new(1,-8,0,0)
AIMKnob.BackgroundColor3 = Color3.fromRGB(0,170,255)
AIMKnob.BorderSizePixel = 0
AIMKnob.Parent = AIMSlider

local AIKC = Instance.new("UICorner")
AIKC.CornerRadius = UDim.new(0,8)
AIKC.Parent = AIMKnob

local sliderInput

local function SetAimDistance(x)
	local left = AIMSlider.AbsolutePosition.X
	local width = AIMSlider.AbsoluteSize.X
	if width <= 0 then return end

	local scale = math.clamp((x-left)/width,0,1)
	AIM_DISTANCE = math.floor(AIM_MIN + (AIM_MAX-AIM_MIN)*scale + 0.5)
	AIMKnob.Position = UDim2.new(scale,-8,0,0)
	AIMDistanceLabel.Text = "AIM DISTANCE: "..AIM_DISTANCE
end

AIMSlider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliderInput = input
		SetAimDistance(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not sliderInput then return end
	if input == sliderInput or (sliderInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement) then
		SetAimDistance(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input == sliderInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliderInput = nil
	end
end)

RunService.RenderStepped:Connect(function()
	if not AIM or not Alive() then return end
	Humanoid.AutoRotate = false

	local target = Nearby[1]
	if not target or not target.Root.Parent or target.Humanoid.Health <= 0 then return end
	if (target.Root.Position - Root.Position).Magnitude > AIM_DISTANCE then return end

	local p = Vector3.new(target.Root.Position.X, Root.Position.Y, target.Root.Position.Z)
	if (p - Root.Position).Magnitude > 0.05 then
		Root.CFrame = CFrame.lookAt(Root.Position, p)
	end
end)

local SetSpeed = Toggle(SpeedPage, "SPEED BOOST", 45, function(on)
	SPEED_BOOST = on
	if not on then DashLeft = 0 end
end)
InfoLabel(SpeedPage, "While moving, dashes 8 studs forward every 0.4 seconds using velocity", 85, 35)

task.spawn(function()
	while Gui.Parent do
		if SPEED_BOOST and Alive() and Humanoid.MoveDirection.Magnitude > 0.05 and not Humanoid.Sit then
			local look = Root.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude > 0.001 then
				DashDirection = flat.Unit
				DashLeft = DASH_TIME
			end
		end
		task.wait(DASH_INTERVAL)
	end
end)

local function SetHorizontalVelocity(v)
	Root.AssemblyLinearVelocity = Vector3.new(v.X, Root.AssemblyLinearVelocity.Y, v.Z)
end

RunService.Stepped:Connect(function(_, dt)
	if not Alive() then return end

	if ANTI_SLOW then
		Humanoid.WalkSpeed = ANTI_SLOW_SPEED
	end

	if DashLeft > 0 then
		SetHorizontalVelocity(DashDirection * (DASH_DISTANCE / DASH_TIME))
		DashLeft -= dt
		if DashLeft <= 0 then
			SetHorizontalVelocity(Humanoid.MoveDirection * Humanoid.WalkSpeed)
		end
	elseif ANTI_SLOW and Humanoid.MoveDirection.Magnitude > 0.05 and not Humanoid.Sit then
		SetHorizontalVelocity(Humanoid.MoveDirection.Unit * ANTI_SLOW_SPEED)
	end
end)

-- SPEED TELE: while moving, teleport in the movement direction
do
	local distance, delayTime = 6, 1
	local token = 0

	local function Slider(y, title, unit, min, max, step, value, callback)
		local label = InfoLabel(SpeedPage, "", y, 18)

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1,-36,0,16)
		bar.Position = UDim2.fromOffset(18, y + 24)
		bar.BackgroundColor3 = Color3.fromRGB(55,55,55)
		bar.BorderSizePixel = 0
		bar.Active = true
		bar.Parent = SpeedPage
		Instance.new("UICorner", bar).CornerRadius = UDim.new(0,8)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(18,18)
		knob.AnchorPoint = Vector2.new(0.5,0.5)
		knob.BackgroundColor3 = Color3.fromRGB(0,170,255)
		knob.BorderSizePixel = 0
		knob.Parent = bar
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

		local function Show(v)
			knob.Position = UDim2.fromScale((v - min) / (max - min), 0.5)
			label.Text = title .. ": " .. v .. " " .. unit
			callback(v)
		end

		local function Set(x)
			if bar.AbsoluteSize.X <= 0 then return end
			local scale = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			Show(min + math.floor((max - min) * scale / step + 0.5) * step)
		end

		local active
		bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch
				or input.UserInputType == Enum.UserInputType.MouseButton1 then
				active = input
				Set(input.Position.X)
			end
		end)

		UIS.InputChanged:Connect(function(input)
			if not active then return end
			if input == active or (active.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement) then
				Set(input.Position.X)
			end
		end)

		UIS.InputEnded:Connect(function(input)
			if input == active or input.UserInputType == Enum.UserInputType.MouseButton1 then
				active = nil
			end
		end)

		Show(value)
	end

	local function Teleport()
		if not Alive() then return end
		local move = Humanoid.MoveDirection
		local flat = Vector3.new(move.X, 0, move.Z)
		if flat.Magnitude < 0.1 then return end -- no teleport while standing still

		-- Stop before a wall in front
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {Character}
		params.RespectCanCollide = true
		local hit = workspace:Raycast(Root.Position, flat.Unit * (distance + 2), params)
		local step = hit and math.min(distance, math.max(hit.Distance - 2, 0)) or distance

		Root.CFrame = Root.CFrame + flat.Unit * step
	end

	Toggle(SpeedPage, "SPEED TELE", 130, function(on)
		token += 1
		if not on then return end
		local myToken = token
		task.spawn(function()
			local last = os.clock()
			while token == myToken and Gui.Parent do
				if os.clock() - last >= delayTime then
					last = os.clock()
					Teleport()
				end
				task.wait(0.05)
			end
		end)
	end)

	Slider(170, "DISTANCE", "stud", 6, 12, 1, distance, function(v) distance = v end)
	Slider(218, "DELAY", "sec", 1, 4, 0.5, delayTime, function(v) delayTime = v end)
end

local Rivers = {}
local RiverConnection

local function RemoveRiver(part)
	local info = Rivers[part]
	if not info then return end
	Rivers[part] = nil
	info.Watch:Disconnect()
	info.Replacement:Destroy()
	part.LocalTransparencyModifier = info.Transparency
	part.CanCollide = info.CanCollide
end

local function ReplaceRiver(part)
	if not ANTI_WATER or Rivers[part] then return end
	if not part:IsA("BasePart") or part.Name:lower() ~= "river" then return end
	if not part:IsDescendantOf(workspace) then return end

	local new = Instance.new("Part")
	new.Name = "AntiWaterPart"
	new.CFrame = part.CFrame
	new.Size = part.Size
	new.Color = part.Color
	new.Material = Enum.Material.Plastic
	new.Anchored = true
	new.CanCollide = true
	new.Parent = workspace

	Rivers[part] = {
		Replacement = new,
		Transparency = part.LocalTransparencyModifier,
		CanCollide = part.CanCollide,
		Watch = part.AncestryChanged:Connect(function()
			if not part:IsDescendantOf(workspace) then RemoveRiver(part) end
		end)
	}

	part.LocalTransparencyModifier = 1
	part.CanCollide = false
end

Toggle(AntiPage, "ANTI WATER V2", 45, function(on)
	ANTI_WATER = on
	if on then
		task.spawn(ScanMap, ReplaceRiver, function() return ANTI_WATER end)
		RiverConnection = workspace.DescendantAdded:Connect(function(obj)
			if obj:IsA("BasePart") and obj.Name:lower() == "river" then
				task.delay(0.1, ReplaceRiver, obj)
			end
		end)
	else
		if RiverConnection then
			RiverConnection:Disconnect()
			RiverConnection = nil
		end
		for part in pairs(table.clone(Rivers)) do
			RemoveRiver(part)
		end
	end
end)

Toggle(AntiPage, "ANTI SLOW", 85, function(on)
	ANTI_SLOW = on
	if Humanoid then
		if on then
			OldWalkSpeed = Humanoid.WalkSpeed
		else
			Humanoid.WalkSpeed = OldWalkSpeed
		end
	end
end)

-- ANTI SPIKES (shield stays until the spike disappears)
do
	local CHECK_INTERVAL, SETTLE_DELAY = 1, 1
	local MOVE_DISTANCE, GROUND_GAP = 0.1, 0.75

	local enabled, token = false, 0
	local Pending, Spikes = {}, {}
	local AddedConnection

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj.Name == "AntiSpikesV9_Shield" then obj:Destroy() end
	end

	local function RemoveSpike(model)
		local data = Spikes[model]
		if not data then return end
		Spikes[model] = nil
		data.Watch:Disconnect()
		if data.Shield then data.Shield:Destroy() end
	end

	local function IsSpike(model)
		local hitbox, rootPart = false, false
		for _, obj in ipairs(model:GetDescendants()) do
			local name = obj.Name:lower()
			if name == "hitbox" then hitbox = true
			elseif name == "rootpart" then rootPart = true end
			if hitbox and rootPart then return true end
		end
		return false
	end

	local function AddSpike(model)
		if Spikes[model] then return end
		Spikes[model] = {
			Watch = model.AncestryChanged:Connect(function()
				if not model:IsDescendantOf(workspace) then RemoveSpike(model) end
			end)
		}
	end

	local function Queue(obj)
		if obj.Name:lower() == "touchy" then Pending[obj] = 0 end
	end

	-- Find the model of each Touchy, up to 8 tries
	local function ResolvePending()
		local done = 0
		local cache = {} -- check each model only once per pass
		local function Check(model)
			if cache[model] == nil then cache[model] = IsSpike(model) end
			return cache[model]
		end
		for obj, tries in pairs(table.clone(Pending)) do
			done += 1
			if done > 30 then break end -- split the work to avoid lag
			local model = obj:FindFirstAncestorOfClass("Model")
			local level = 0
			while model and level < 3 and not Check(model) do
				model = model:FindFirstAncestorOfClass("Model")
				level += 1
			end
			if model and level < 3 then
				AddSpike(model)
				Pending[obj] = nil
			elseif tries >= 8 or not obj:IsDescendantOf(workspace) then
				Pending[obj] = nil
			else
				Pending[obj] = tries + 1
			end
		end
	end

	-- Being held: inside a character or welded to one
	local function IsHeld(model, characters)
		for _, char in ipairs(characters) do
			if model:IsDescendantOf(char) then return true end
		end
		local part = model:FindFirstChildWhichIsA("BasePart", true)
		if part then
			for _, other in ipairs(part:GetConnectedParts(true)) do
				for _, char in ipairs(characters) do
					if other:IsDescendantOf(char) then return true end
				end
			end
		end
		return false
	end

	local function IsOnGround(model, cf, size, characters)
		local half = (math.abs(cf.RightVector.Y) * size.X
			+ math.abs(cf.UpVector.Y) * size.Y
			+ math.abs(cf.LookVector.Y) * size.Z) / 2
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = table.clone(characters)
		table.insert(ignore, model)
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true
		local origin = cf.Position + Vector3.new(0, half, 0)
		return workspace:Raycast(origin, Vector3.new(0, -(half * 2 + GROUND_GAP), 0), params) ~= nil
	end

	local function CreateShield(cf, size)
		local shield = Instance.new("Part")
		shield.Name = "AntiSpikesV9_Shield"
		shield.Anchored = true
		shield.CanCollide = true
		shield.CanTouch = false
		shield.CanQuery = false
		shield.CastShadow = false
		shield.Transparency = 0.5
		shield.Color = Color3.fromRGB(0, 190, 255)
		shield.Material = Enum.Material.SmoothPlastic
		shield.Size = size
		shield.CFrame = cf
		shield.Parent = workspace
		return shield
	end

	local function Update()
		ResolvePending()

		local characters = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(characters, p.Character) end
		end

		local now = os.clock()
		for model, data in pairs(table.clone(Spikes)) do
			if data.Shield then
				continue -- shield already exists
			end

			local pos = model:GetPivot().Position
			if not data.LastPos or (pos - data.LastPos).Magnitude > MOVE_DISTANCE then
				data.LastPos, data.StillSince = pos, now
			elseif now - data.StillSince >= SETTLE_DELAY then
				local cf, size = model:GetBoundingBox()
				if not IsHeld(model, characters) and IsOnGround(model, cf, size, characters) then
					data.Shield = CreateShield(cf, size)
				else
					data.StillSince = now
				end
			end
		end
	end

	local function Stop()
		enabled = false
		if AddedConnection then
			AddedConnection:Disconnect()
			AddedConnection = nil
		end
		for model in pairs(table.clone(Spikes)) do
			RemoveSpike(model)
		end
		table.clear(Pending)
	end

	Toggle(AntiPage, "ANTI SPIKES", 125, function(on)
		token += 1
		local myToken = token
		Stop()
		if not on then return end
		enabled = true

		-- Scan the map once, then only watch new objects
		AddedConnection = workspace.DescendantAdded:Connect(Queue)
		task.spawn(function()
			if not ScanMap(Queue, function() return token == myToken end) then return end

			while enabled and token == myToken and Gui.Parent do
				local ok, err = pcall(Update)
				if not ok then warn("[Anti Spikes] " .. tostring(err)) end
				task.wait(CHECK_INTERVAL)
			end
		end)
	end)

	Gui.Destroying:Connect(Stop)
end

-- ANTI TRAP: show the name, blue outline and cover the trap
do
	local NAMES = {trap = true, mine = true, landmine = true, spiketrap = true}
	local MAX_SIZE, PADDING = 40, 0.6
	local SHIELD_NAME = "TribeTrapShield"
	local enabled, token = false, 0
	local Traps, Added = {}, nil

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj.Name == SHIELD_NAME then obj:Destroy() end
	end

	local function IsTrapName(obj)
		if not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
		local name = obj.Name:lower():gsub("[%s_%d]", "") -- "Spike Trap" = "spiketrap"
		return NAMES[name] == true
	end

	-- Skip held traps and parts inside another trap
	local function ShouldSkip(obj)
		local parent = obj.Parent
		while parent and parent ~= workspace do
			if IsTrapName(parent) or Players:GetPlayerFromCharacter(parent) then return true end
			parent = parent.Parent
		end
		return false
	end

	local function Bounds(obj)
		if obj:IsA("Model") then
			if not obj:FindFirstChildWhichIsA("BasePart", true) then return nil end
			return obj:GetBoundingBox()
		end
		return obj.CFrame, obj.Size
	end

	local function Remove(obj)
		local shield = Traps[obj]
		if not shield then return end
		Traps[obj] = nil
		shield:Destroy()
	end

	local function Update(obj)
		if not obj:IsDescendantOf(workspace) or ShouldSkip(obj) then
			Remove(obj)
			return
		end
		local cf, size = Bounds(obj)
		if not cf or math.max(size.X, size.Y, size.Z) > MAX_SIZE then return end
		local shield = Traps[obj]
		if not shield then return end
		local newSize = size + Vector3.new(PADDING, PADDING, PADDING)
		if (shield.Size - newSize).Magnitude > 0.1 then shield.Size = newSize end
		if (shield.Position - cf.Position).Magnitude > 0.1 then shield.CFrame = cf end
	end

	local function Add(obj)
		if not enabled or Traps[obj] or not IsTrapName(obj) or ShouldSkip(obj) then return end
		local cf, size = Bounds(obj)
		if not cf or math.max(size.X, size.Y, size.Z) > MAX_SIZE then return end

		local shield = Instance.new("Part")
		shield.Name = SHIELD_NAME
		shield.Anchored = true
		shield.CanCollide = true
		shield.CanTouch = false
		shield.CastShadow = false
		shield.Material = Enum.Material.SmoothPlastic
		shield.Color = Color3.fromRGB(0, 120, 255)
		shield.Transparency = 0.65
		shield.Size = size + Vector3.new(PADDING, PADDING, PADDING)
		shield.CFrame = cf
		shield.Parent = workspace

		local outline = Instance.new("SelectionBox")
		outline.Adornee = shield
		outline.Color3 = Color3.fromRGB(0, 140, 255)
		outline.LineThickness = 0.08
		outline.Parent = shield

		local board = Instance.new("BillboardGui")
		board.Adornee = shield
		board.Size = UDim2.fromOffset(120, 18)
		board.StudsOffsetWorldSpace = Vector3.new(0, size.Y / 2 + 1.5, 0)
		board.AlwaysOnTop = true
		board.MaxDistance = 300
		board.Parent = shield

		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = obj.Name
		label.TextColor3 = Color3.fromRGB(90, 200, 255)
		label.TextStrokeTransparency = 0.3
		label.Font = Enum.Font.GothamBold
		label.TextSize = 12
		label.Parent = board

		Traps[obj] = shield
	end

	local function Stop()
		enabled = false
		token += 1
		if Added then
			Added:Disconnect()
			Added = nil
		end
		for obj in pairs(table.clone(Traps)) do
			Remove(obj)
		end
	end

	Toggle(AntiPage, "ANTI TRAP", 165, function(on)
		Stop()
		if not on then return end
		enabled = true
		local myToken = token

		Added = workspace.DescendantAdded:Connect(function(obj)
			if IsTrapName(obj) then
				task.delay(1, function() -- wait 1 second before creating the part
					if token == myToken and obj:IsDescendantOf(workspace) then Add(obj) end
				end)
			end
		end)

		task.spawn(function()
			task.wait(1) -- wait 1 second before creating the part
			if token ~= myToken then return end
			if not ScanMap(Add, function() return token == myToken end) then return end
			while token == myToken and Gui.Parent do
				for obj in pairs(table.clone(Traps)) do
					Update(obj)
				end
				task.wait(1)
			end
		end)
	end)

	Gui.Destroying:Connect(Stop)
end

-- ANTI CACTUS: cylinder shield around cacti
do
	local SHIELD_NAME = "TribeCactusShield"
	local EXTRA_RADIUS, EXTRA_HEIGHT = 0.5, 1
	local MOVE_DISTANCE, SIZE_CHANGE = 1.5, 1 -- ignore small shaking
	local token = 0
	local Cacti, Added = {}, nil

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj.Name == SHIELD_NAME then obj:Destroy() end
	end

	local function IsCactus(obj)
		return (obj:IsA("Model") or obj:IsA("BasePart")) and obj.Name:lower() == "cactus"
	end

	local function Bounds(obj)
		if obj:IsA("Model") then
			if not obj:FindFirstChildWhichIsA("BasePart", true) then return nil end
			return obj:GetBoundingBox()
		end
		return obj.CFrame, obj.Size
	end

	local function Remove(obj)
		local data = Cacti[obj]
		if not data then return end
		Cacti[obj] = nil
		if data.Shield then data.Shield:Destroy() end
	end

	local function Update(obj, full)
		local data = Cacti[obj]
		if not data then return end
		if not obj:IsDescendantOf(workspace) then
			Remove(obj)
			return
		end

		-- Cheap check: skip the bounding box if it has not moved
		if not full and data.Shield and (obj:GetPivot().Position - data.Pivot).Magnitude < MOVE_DISTANCE then
			return
		end

		-- No extra shield for a part inside another cactus
		local parent = obj.Parent
		while parent and parent ~= workspace do
			if IsCactus(parent) then return end
			parent = parent.Parent
		end

		local cf, size = Bounds(obj)
		if not cf then return end
		if data.Shield and (cf.Position - data.CF.Position).Magnitude < MOVE_DISTANCE
			and (size - data.Size).Magnitude < SIZE_CHANGE then
			return
		end

		local shield = data.Shield
		if not shield then
			shield = Instance.new("Part")
			shield.Name = SHIELD_NAME
			shield.Shape = Enum.PartType.Cylinder
			shield.Anchored = true
			shield.CanCollide = true
			shield.CanTouch = false
			shield.CanQuery = false
			shield.CastShadow = false
			shield.Transparency = 0.45
			shield.Color = Color3.fromRGB(0, 200, 255)
			shield.Material = Enum.Material.ForceField
			data.Shield = shield
		end

		local diameter = math.max(size.X, size.Z) + EXTRA_RADIUS * 2
		shield.Size = Vector3.new(size.Y + EXTRA_HEIGHT, diameter, diameter)
		shield.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
		shield.Parent = workspace
		data.CF, data.Size = cf, size
		data.Pivot = obj:GetPivot().Position
	end

	local function Add(obj)
		if not Cacti[obj] and IsCactus(obj) then
			Cacti[obj] = {}
		end
	end

	local function Stop()
		token += 1
		if Added then
			Added:Disconnect()
			Added = nil
		end
		for obj in pairs(table.clone(Cacti)) do
			Remove(obj)
		end
	end

	Toggle(AntiPage, "ANTI CACTUS", 205, function(on)
		Stop()
		if not on then return end
		local myToken = token

		-- Scan the map once, then only watch new objects
		Added = workspace.DescendantAdded:Connect(Add)
		task.spawn(function()
			task.wait(1) -- wait 1 second before creating the shields
			if token ~= myToken then return end
			if not ScanMap(Add, function() return token == myToken end) then return end
			local pass = 0
			while token == myToken and Gui.Parent do
				pass += 1
				local full = pass % 5 == 0 -- full size check every 5th pass
				local count = 0
				for obj in pairs(table.clone(Cacti)) do
					if token ~= myToken then return end
					Update(obj, full)
					count += 1
					if count % 50 == 0 then task.wait() end
				end
				task.wait(1)
			end
		end)
	end)

	Gui.Destroying:Connect(Stop)
end

-- PLAYER WARNING: text for 1 second, direction arrow for 3 seconds
do
	local RANGE, TEXT_TIME, ARROW_TIME, RADIUS = 140, 1, 3, 110
	local token = 0
	local Inside = {}
	local target, textUntil, arrowUntil = nil, 0, 0

	local function CreateText(size, width)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromOffset(width, size + 8)
		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.fromRGB(255, 70, 70)
		label.TextStrokeTransparency = 0.3
		label.Font = Enum.Font.GothamBold
		label.TextSize = size
		label.ZIndex = 950
		label.Visible = false
		label.Parent = Gui
		return label
	end

	local Warning = CreateText(18, 320)
	Warning.Position = UDim2.fromScale(0.5, 0.2)
	local Arrow = CreateText(34, 40)
	Arrow.Text = "▲"
	local Info = CreateText(14, 220)

	local function Hide()
		Warning.Visible, Arrow.Visible, Info.Visible = false, false, false
	end

	local function Draw()
		local now = os.clock()
		Warning.Visible = now < textUntil
		local char = target and target.Character
		local part = char and char:FindFirstChild("HumanoidRootPart")
		if now >= arrowUntil or not part or not Alive() then
			Arrow.Visible, Info.Visible = false, false
			return
		end
		local offset = part.Position - Root.Position
		local dir = workspace.CurrentCamera.CFrame:VectorToObjectSpace(Vector3.new(offset.X, 0, offset.Z))
		local angle = math.atan2(dir.X, dir.Y - dir.Z)
		local x, y = math.sin(angle), -math.cos(angle)
		Arrow.Position = UDim2.new(0.5, x * RADIUS, 0.5, y * RADIUS)
		Arrow.Rotation = math.deg(angle)
		Info.Position = UDim2.new(0.5, x * (RADIUS + 30), 0.5, y * (RADIUS + 30))
		Info.Text = target.DisplayName .. " - " .. math.floor(offset.Magnitude) .. " m"
		Arrow.Visible, Info.Visible = true, true
	end

	-- Warns once each time a player comes into range
	local function Check()
		if not Alive() then
			table.clear(Inside)
			return
		end
		local newest, best = nil, math.huge
		local seen = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= LP and p.Character
			local part = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if part and hum and hum.Health > 0 then
				local dist = (part.Position - Root.Position).Magnitude
				-- leaving needs 5 extra studs so it does not repeat at the edge
				if dist <= RANGE or (Inside[p] and dist <= RANGE + 5) then
					seen[p] = true
					if not Inside[p] and dist < best then newest, best = p, dist end
				end
			end
		end
		Inside = seen
		if newest then
			target = newest
			textUntil = os.clock() + TEXT_TIME
			arrowUntil = os.clock() + ARROW_TIME
			Warning.Text = "WARNING! " .. newest.DisplayName .. " is nearby"
		end
	end

	Toggle(MiscPage, "PLAYER WARNING", 205, function(on)
		token += 1
		table.clear(Inside)
		textUntil, arrowUntil = 0, 0
		Hide()
		if not on then return end
		local myToken = token
		task.spawn(function()
			local nextCheck = 0
			while token == myToken and Gui.Parent do
				if os.clock() >= nextCheck then
					nextCheck = os.clock() + 0.25
					Check()
				end
				Draw()
				task.wait(0.05)
			end
		end)
	end)
end

-- ANTI NPC: shield follows each mob of the AUTO FARM hard list and pushes you away from it
do
	local SHIELD_NAME = "TribeNpcShield"
	local PADDING, BODY = 0.1, 1.5
	local token = 0
	local Mobs, Added, Follow = {}, nil, nil

	for _, obj in ipairs(workspace:GetChildren()) do
		if obj.Name == SHIELD_NAME then obj:Destroy() end
	end

	local HARD_LIST = {"polarbear", "wolf", "hellhound", "zombie", "orcking", "vampire"} -- same list as AUTO FARM HARD

	local function Add(obj)
		if Mobs[obj] ~= nil or not obj:IsA("Model") or Players:GetPlayerFromCharacter(obj) then return end
		local name = obj.Name:lower():gsub("[%s_]", "") -- "Polar Bear" = "polarbear"
		for _, word in ipairs(HARD_LIST) do
			if name:find(word, 1, true) then
				Mobs[obj] = false -- shield not created yet
				return
			end
		end
	end

	local function Remove(model)
		if Mobs[model] then Mobs[model]:Destroy() end
		Mobs[model] = nil
	end

	local function IsDead(model)
		local hum = model:FindFirstChildOfClass("Humanoid")
		return hum ~= nil and hum.Health <= 0
	end

	-- While you attack, the shield stops pushing you (it stays solid)
	local OPEN_TIME, openUntil = 1, 0

	local function IsSwinging()
		local animator = Humanoid and Humanoid:FindFirstChildOfClass("Animator")
		if not animator then return false end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local name = track.Name:lower()
			if name:find("swing") or name:find("slash") or name:find("attack") or name:find("chop") then
				return true
			end
		end
		return false
	end

	UIS.InputBegan:Connect(function(input)
		if UIS:GetFocusedTextBox() then return end
		if input.KeyCode == Enum.KeyCode.Space or input.UserInputType == Enum.UserInputType.MouseButton1 then
			openUntil = os.clock() + OPEN_TIME
		end
	end)

	local function Update()
		if IsSwinging() then openUntil = os.clock() + OPEN_TIME end
		local open = os.clock() < openUntil
		for model, shield in pairs(table.clone(Mobs)) do
			if not model:IsDescendantOf(workspace) or IsDead(model)
				or not model:FindFirstChildWhichIsA("BasePart", true) then
				-- keep watching a mob that is still in the map but has no shield
				if not model:IsDescendantOf(workspace) then
					Remove(model)
				elseif shield then
					shield:Destroy()
					Mobs[model] = false
				end
				continue
			end

			local cf, size = model:GetBoundingBox()
			-- upright box that fits the mob's own width, length and height
			local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
			local box = look.Magnitude > 0.1 and CFrame.lookAt(cf.Position, cf.Position + look.Unit)
				or CFrame.new(cf.Position)
			local function Extent(axis)
				return math.abs(cf.RightVector:Dot(axis)) * size.X + math.abs(cf.UpVector:Dot(axis)) * size.Y
					+ math.abs(cf.LookVector:Dot(axis)) * size.Z
			end
			local width = Extent(box.RightVector) + PADDING * 2
			local height = Extent(box.UpVector) + PADDING * 2
			local depth = Extent(box.LookVector) + PADDING * 2

			-- One solid box
			if not shield then
				shield = Instance.new("Part")
				shield.Name = SHIELD_NAME
				shield.Shape = Enum.PartType.Block
				shield.Anchored = true
				shield.CanCollide = true
				shield.CanTouch = false
				shield.CanQuery = false
				shield.CastShadow = false
				shield.Transparency = 0.6
				shield.Color = Color3.fromRGB(255, 80, 80)
				shield.Material = Enum.Material.ForceField
				shield.Parent = workspace
				Mobs[model] = shield
			end
			shield.Size = Vector3.new(width, height + 2, depth)
			shield.CFrame = box * CFrame.new(0, 1, 0) -- 2 studs taller, same bottom

			-- Push your character out of the shield
			if not open and Alive() then
				local p = box:PointToObjectSpace(Root.Position)
				local limitX, limitZ = width / 2 + BODY, depth / 2 + BODY
				if math.abs(p.X) < limitX and math.abs(p.Z) < limitZ and math.abs(p.Y) < height / 2 + 3 then
					-- leave through the nearest side of the box
					local push
					if limitX - math.abs(p.X) < limitZ - math.abs(p.Z) then
						push = box.RightVector * ((p.X >= 0 and limitX or -limitX) - p.X)
					else
						push = box:VectorToWorldSpace(Vector3.new(0, 0, (p.Z >= 0 and limitZ or -limitZ) - p.Z))
					end
					Root.CFrame = Root.CFrame + push
				end
			end
		end
	end

	local function Stop()
		token += 1
		if Added then Added:Disconnect() Added = nil end
		if Follow then Follow:Disconnect() Follow = nil end
		for model in pairs(table.clone(Mobs)) do
			Remove(model)
		end
	end

	Toggle(AntiPage, "ANTI NPC", 245, function(on)
		Stop()
		if not on then return end
		local myToken = token
		Added = workspace.DescendantAdded:Connect(Add)
		Follow = RunService.Heartbeat:Connect(Update)
		task.spawn(ScanMap, Add, function() return token == myToken end)
	end)

	Gui.Destroying:Connect(Stop)
end

-- AUTO FARM: cow, fox, quack first; then up to wolf
do
	local FIRST, LAST = {"cow", "fox", "quack"}, {"polarbear", "wolf", "hellhound", "zombie", "orcking", "vampire"}
	local KILLS_NEEDED, KILL_RANGE = 6, 15
	local Kills = 0
	local Use = {EASY = true, HARD = true}
	-- After MAX_FAILS failures against strong mobs, go back to the normal list
	local MAX_FAILS, FIGHT_LIMIT, SKIP_TIME = 1, 30, 120
	local Fails, FightTime, SkipUntil = 0, 0, 0

	local function Failed()
		Fails += 1
		FightTime = 0
		if Fails >= MAX_FAILS then
			Fails, Kills = 0, 0
			SkipUntil = os.clock() + SKIP_TIME
		end
	end
	local STOP_DISTANCE, INTERVAL = 5, 0.3
	local WOLF_RANGE = 25
	local SPEED = 19 -- velocity (studs/second), not WalkSpeed
	local TargetPart
	local WanderGoal -- point to walk to when no NPC is visible
	local NeedPath = false -- forces a new path when stuck
	local Mover
	local Pusher, LastError

	-- LinearVelocity keeps the speed, the Humanoid does not slow it
	local function Push(velocity)
		if not Pusher or Pusher.Parent ~= Root then
			if Pusher then Pusher:Destroy() end
			local attachment = Root:FindFirstChild("RootAttachment") or Instance.new("Attachment", Root)
			Pusher = Instance.new("LinearVelocity")
			Pusher.Attachment0 = attachment
			Pusher.RelativeTo = Enum.ActuatorRelativeTo.World
			Pusher.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			Pusher.MaxAxesForce = Vector3.new(1e6, 0, 1e6) -- do not hold the Y axis
			Pusher.Parent = Root
		end
		Pusher.VectorVelocity = velocity
		Pusher.Enabled = true
	end

	local function StopPush()
		if Pusher then Pusher.Enabled = false end
	end

	-- Wall avoidance
	local LOOK_AHEAD, BODY_RADIUS = 6, 1.2
	local Side, AvoidDir, AvoidUntil = 1, nil, 0
	local Walking = false

	-- Free space in one direction (LOOK_AHEAD = nothing in the way)
	local function Clearance(height, direction, params)
		local hit = workspace:Spherecast(Root.Position + Vector3.new(0, height, 0),
			BODY_RADIUS, direction * LOOK_AHEAD, params)
		-- Gentle slopes do not count as walls
		if hit and hit.Normal.Y < 0.7 then return hit.Distance end
		return LOOK_AHEAD
	end

	local SCAN_COUNT = 8 -- number of rays around the player (45 degrees apart)
	local SCAN_INTERVAL = 0.2
	local NEAR_WALL = 2.5 -- push away from walls closer than this
	local MIN_FREE = 3.5 -- a direction needs at least this much space
	local LastScan, LastDir = 0, nil

	-- 4 directions relative to the target: front, both sides, back
	local function FourWays(direction)
		local ways = {}
		for _, angle in ipairs({0, 90 * Side, -90 * Side, 180}) do
			table.insert(ways, CFrame.Angles(0, math.rad(angle), 0):VectorToWorldSpace(direction))
		end
		return ways
	end

	local function FreeSpace(dir, params)
		return math.min(Clearance(-1, dir, params), Clearance(0, dir, params))
	end

	-- Scan all 360 degrees to find walls, but only move in 4 directions
	local function Scan(direction, params, now)
		local away, front = Vector3.zero, LOOK_AHEAD
		for i = 0, SCAN_COUNT - 1 do
			local dir = CFrame.Angles(0, math.rad(i * 360 / SCAN_COUNT), 0):VectorToWorldSpace(direction)
			local free = FreeSpace(dir, params)
			if i == 0 then front = free end
			if free < NEAR_WALL then
				away -= dir * (1 - free / NEAR_WALL)
			end
		end

		local result = direction

		if front < LOOK_AHEAD then
			-- Low obstacle ahead: jump over it
			if Clearance(3, direction, params) >= LOOK_AHEAD then
				Humanoid.Jump = true
				AvoidDir = nil
				return direction
			end

			if AvoidDir and now < AvoidUntil and FreeSpace(AvoidDir, params) >= MIN_FREE then
				result = AvoidDir -- keep the old avoid direction to prevent wobbling
			else
				-- Try in order: front, this side, other side, back
				local pick, most = nil, -1
				for _, dir in ipairs(FourWays(direction)) do
					local free = FreeSpace(dir, params)
					if free >= MIN_FREE then
						pick = dir
						break
					end
					if free > most then most, result = free, dir end
				end
				result = pick or result -- all 4 are narrow: take the widest
				AvoidDir, AvoidUntil = result, now + 0.8
			end
		else
			AvoidDir = nil
		end

		-- Wall beside or behind: move away so we do not scrape it
		local mixed = result + away * 0.4
		if mixed.Magnitude > 0.1 then result = mixed.Unit end
		return result
	end

	local function Steer(direction, targetModel)
		local now = os.clock()
		if now - LastScan < SCAN_INTERVAL then
			-- LastDir = nil means clear, go straight to the target
			return LastDir or direction
		end

		local ignore = {Character, targetModel}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(ignore, p.Character) end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true

		LastScan = now
		local result = Scan(direction, params, now)
		LastDir = result ~= direction and result or nil
		return result
	end

	local enabled, token = false, 0
	local Npcs = {}
	local Added

	local Status = InfoLabel(MainPage, "", 83, 18)

	local function Matches(name, words)
		name = name:lower():gsub("[%s_]", "") -- "Polar Bear" = "polarbear"
		for _, word in ipairs(words) do
			if name:find(word, 1, true) then return true end
		end
		return false
	end

	local function Add(obj)
		if obj:IsA("Model") and (Matches(obj.Name, FIRST) or Matches(obj.Name, LAST)) then
			Npcs[obj] = true
		end
	end

	-- Alive: a Humanoid with health, or an AnimationController
	local function GetPart(model)
		if Players:GetPlayerFromCharacter(model) then return nil end
		local hum = model:FindFirstChildOfClass("Humanoid")
		if hum then
			if hum.Health <= 0 then return nil end
		elseif not model:FindFirstChildOfClass("AnimationController") then
			return nil
		end
		return model:FindFirstChild("HumanoidRootPart")
			or model.PrimaryPart
			or model:FindFirstChildWhichIsA("BasePart")
	end

	-- Stay away from other players
	local AVOID_RANGE = 30
	local Fleeing = false

	local function OtherPlayers()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= Players.LocalPlayer and p.Character
			local part = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if part and hum and hum.Health > 0 then
				table.insert(list, part.Position)
			end
		end
		return list
	end

	-- Direction away from nearby players, or nil when it is safe
	local function FleeDirection()
		local limit = Fleeing and AVOID_RANGE + 10 or AVOID_RANGE
		local away, found = Vector3.zero, false
		for _, position in ipairs(OtherPlayers()) do
			local offset = (Root.Position - position) * Vector3.new(1, 0, 1)
			local dist = offset.Magnitude
			if dist <= limit then
				found = true
				if dist > 0.1 then away += offset.Unit * (limit - dist + 1) end
			end
		end
		Fleeing = found
		if not found then return nil end
		return away.Magnitude > 0.1 and away.Unit or Root.CFrame.RightVector
	end

	local function FindTarget()
		local first, firstDist, last, lastDist = nil, math.huge, nil, math.huge
		local wolf, wolfDist = nil, math.huge
		local players = OtherPlayers()
		for model in pairs(Npcs) do
			if not model:IsDescendantOf(workspace) then
				Npcs[model] = nil
				continue
			end
			local part = GetPart(model)
			if not part then continue end
			-- Skip mobs that are near another player
			local taken = false
			for _, position in ipairs(players) do
				if (part.Position - position).Magnitude <= AVOID_RANGE then
					taken = true
					break
				end
			end
			if taken then continue end
			local dist = (part.Position - Root.Position).Magnitude
			if Matches(model.Name, FIRST) then
				if dist < firstDist then first, firstDist = {model, part}, dist end
			else
				if dist < lastDist then last, lastDist = {model, part}, dist end
				if dist < wolfDist and Matches(model.Name, {"wolf"}) then
					wolf, wolfDist = {model, part}, dist
				end
			end
		end

		-- Avoiding the strong group (only while EASY is selected)
		if Use.EASY and os.clock() < SkipUntil then
			last, wolf = nil, nil
		end

		-- Only take mobs from the selected lists
		if not Use.EASY then first = nil end
		if not Use.HARD then last = nil end -- a nearby wolf is still attacked even with HARD off

		local pick, dist
		if wolf and wolfDist <= WOLF_RANGE then
			pick, dist = wolf, wolfDist
		elseif Kills >= KILLS_NEEDED and last then
			pick, dist = last, lastDist
		elseif first then
			pick, dist = first, firstDist
		else
			pick, dist = last, lastDist
		end
		if pick then return pick[1], pick[2], dist end
	end

	-- Aim: camera and character always face the target
	local AIM_BIND = "TribeAutoFarmAim"
	local Turned = false
	local AIM_RANGE = 12 -- attack and aim within 12 studs

	local function ReleaseAim()
		if Turned and Humanoid then Humanoid.AutoRotate = true end
		Turned = false
	end

	local function AimTarget()
		local part = TargetPart
		if IsEating or not (part and part.Parent and Alive())
			or (part.Position - Root.Position).Magnitude > AIM_RANGE then
			ReleaseAim() -- still far, camera is free
			return
		end
		local cam = workspace.CurrentCamera
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)

		local flat = Vector3.new(part.Position.X, Root.Position.Y, part.Position.Z)
		if (flat - Root.Position).Magnitude > 0.1 and not Humanoid.Sit then
			Humanoid.AutoRotate = false
			Turned = true
			Root.CFrame = CFrame.lookAt(Root.Position, flat)
		end
	end

	-- AUTO RESPAWN: find the "respawn" text on screen and press it
	local function IsShown(obj, gui)
		while obj and obj ~= gui do
			if obj:IsA("GuiObject") and not obj.Visible then return false end
			if obj:IsA("ScreenGui") and not obj.Enabled then return false end
			obj = obj.Parent
		end
		return true
	end

	local function Click(label)
		local button = label
		while button and not button:IsA("GuiButton") do
			button = button.Parent
		end
		assert(button, "Respawn button not found")
		assert(firesignal, "Script executor has no firesignal")
		firesignal(button.MouseButton1Down)
		firesignal(button.MouseButton1Up)
		firesignal(button.MouseButton1Click)
		firesignal(button.Activated)
	end

	local function Respawn()
		local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
		if not gui then return end
		for _, v in ipairs(gui:GetDescendants()) do
			if (v:IsA("TextLabel") or v:IsA("TextButton"))
				and v.Text:lower():find("respawn") and IsShown(v, gui) then
				local ok, err = pcall(Click, v)
				if not ok then LastError = tostring(err):sub(-60) end
				break
			end
		end
	end

	-- Space is the attack key
		local function PressKey(key)
		-- Do not press while typing in chat
		if game:GetService("UserInputService"):GetFocusedTextBox() then return false end
		task.spawn(function()
			local ok, err = pcall(function()
				local input = game:GetService("VirtualInputManager")
				input:SendKeyEvent(true, key, false, game)
				task.wait(0.1)
				input:SendKeyEvent(false, key, false, game)
			end)
			if not ok then LastError = "Could not press " .. key.Name .. ": " .. tostring(err):sub(-40) end
		end)
		return true
	end

	local function Attack()
		return PressKey(Enum.KeyCode.Space)
	end

	-- Virtual click on the target's position on screen, every 2 seconds
	local CLICK_INTERVAL, lastClick = 2, 0
	local function ClickTarget()
		local part = TargetPart
		if not (part and part.Parent) then return end
		if game:GetService("UserInputService"):GetFocusedTextBox() then return end
		local point, onScreen = workspace.CurrentCamera:WorldToViewportPoint(part.Position)
		if not onScreen then return end
		-- Do not click the script's own menu
		local position = Vector2.new(point.X, point.Y)
		for _, menu in ipairs({Main, Show}) do
			local p, size = menu.AbsolutePosition, menu.AbsoluteSize
			if menu.Visible and position.X >= p.X and position.X <= p.X + size.X
				and position.Y >= p.Y and position.Y <= p.Y + size.Y then return end
		end
		if os.clock() - lastClick < CLICK_INTERVAL then return end
		lastClick = os.clock()
		task.spawn(function()
			local ok, err = pcall(function()
				local input = game:GetService("VirtualInputManager")
				input:SendMouseButtonEvent(point.X, point.Y, 0, true, game, 0)
				task.wait(0.05)
				input:SendMouseButtonEvent(point.X, point.Y, 0, false, game, 0)
			end)
			if not ok then LastError = "Could not click: " .. tostring(err):sub(-40) end
		end)
	end

	-- DROPDOWN LIST: with both on, farm the 6 easy kills, then hard
	local ROWS_HEIGHT = 84 -- pixels the items below move down when open

	-- Remember the items below the list (before creating it)
	local Below = {}
	for _, child in ipairs(MainPage:GetChildren()) do
		if child:IsA("GuiObject") and child.Position.Y.Offset >= 145 then
			Below[child] = child.Position
		end
	end
	local PageCanvas = MainPage.CanvasSize

	local Open = false
	local Rows = {}
	local Header = CreateButton(MainPage, "", 83) -- right under the AUTO FARM button

	local function PaintHeader()
		local names = {}
		if Use.EASY then table.insert(names, "EASY") end
		if Use.HARD then table.insert(names, "HARD") end
		Header.Text = "FARM LIST: " .. table.concat(names, " + ") .. (Open and "  ▲" or "  ▼")
	end

	local function ListRow(key, animals, y)
		local row = CreateButton(MainPage, "", y)
		row.Size = UDim2.new(1, -36, 0, 38)
		row.Position = UDim2.fromOffset(18, y)
		row.TextSize = 10
		row.TextWrapped = true
		row.Visible = false
		table.insert(Rows, row)

		local function Paint()
			row.Text = (Use[key] and "✓ " or "✗ ") .. key .. ": " .. animals
			row.BackgroundColor3 = Use[key] and Color3.fromRGB(30, 130, 90)
				or Color3.fromRGB(40, 45, 58)
		end
		Paint()

		row.MouseButton1Click:Connect(function()
			local other = key == "EASY" and "HARD" or "EASY"
			if Use[key] and not Use[other] then return end -- keep at least 1 list
			Use[key] = not Use[key]
			Kills = 0
			Paint()
			PaintHeader()
		end)
	end

	ListRow("EASY", "Cow, Fox, Duck", 121)
	ListRow("HARD", "Polar Bear, Wolf, Hellhound, Zombie, Orc King, Vampire", 163)
	PaintHeader()

	local function SetOpen(value)
		Open = value
		local shift = Open and ROWS_HEIGHT or 0
		for _, row in ipairs(Rows) do
			row.Visible = Open
		end
		for child, position in pairs(Below) do
			child.Position = position + UDim2.fromOffset(0, shift)
		end
		Status.Position = UDim2.fromOffset(10, 121 + shift) -- status sits under the list
		MainPage.CanvasSize = PageCanvas + UDim2.fromOffset(0, shift)
		PaintHeader()
	end

	Header.MouseButton1Click:Connect(function() SetOpen(not Open) end)
	SetOpen(false) -- closed by default, tap FARM LIST to open

	Toggle(MainPage, "AUTO FARM", 45, function(on)
		FarmOn = on
		enabled = on
		token += 1
		local myToken = token
		if Added then
			Added:Disconnect()
			Added = nil
		end
		table.clear(Npcs)
		TargetPart, WanderGoal = nil, nil
		Kills = 0
		Fails, FightTime, SkipUntil = 0, 0, 0
		if Mover then
			Mover:Disconnect()
			Mover = nil
		end
		StopPush()
		RunService:UnbindFromRenderStep(AIM_BIND)
		ReleaseAim()
		LastError = nil
		if not on then
			Status.Text = ""
			if Alive() then Humanoid:MoveTo(Root.Position) end
			return
		end

		local LUNGE_DISTANCE, LUNGE_INTERVAL = 4, 2
		local LUNGE_SPEED = 40 -- lunge velocity (studs/second)
		local lastLunge, lungeUntil = os.clock(), 0

		-- Returns the push velocity (spikes during a lunge); none if a wall blocks or already there
		local function Lunge(direction, remaining)
			local now = os.clock()
			if now < lungeUntil then return LUNGE_SPEED end
			if now - lastLunge < LUNGE_INTERVAL then return SPEED end
			if remaining < STOP_DISTANCE + LUNGE_DISTANCE then return SPEED end
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {Character}
			params.RespectCanCollide = true
			if Clearance(0, direction, params) < LUNGE_DISTANCE then return SPEED end
			-- Lunge long enough to cover LUNGE_DISTANCE studs
			lastLunge, lungeUntil = now, now + LUNGE_DISTANCE / LUNGE_SPEED
			return LUNGE_SPEED
		end

		-- PATHFINDING: if the straight line is blocked, follow PathfindingService
		local PathfindingService = game:GetService("PathfindingService")
		local Waypoints, WaypointIndex, PathGoal = nil, 1, nil
		local PathTime, Computing = 0, false
		local LineTime, LineOk = 0, true
		NeedPath = false

		local function LineClear(flat, params)
			local length = flat.Magnitude - 3
			if length <= 0 then return true end
			for _, height in ipairs({-1, 0}) do
				local hit = workspace:Spherecast(Root.Position + Vector3.new(0, height, 0),
					BODY_RADIUS, flat.Unit * length, params)
				if hit and hit.Normal.Y < 0.7 then return false end
			end
			return true
		end

		local function ComputePath(goal)
			Computing, NeedPath = true, false
			PathTime = os.clock()
			local from = Root.Position
			task.spawn(function()
				local points
				pcall(function()
					local path = PathfindingService:CreatePath({
						AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 8
					})
					path:ComputeAsync(from, goal)
					if path.Status == Enum.PathStatus.Success then points = path:GetWaypoints() end
				end)
				Waypoints, WaypointIndex, PathGoal = points, 2, goal
				Computing = false
			end)
		end

		-- Returns move direction and remaining distance (used for the lunge)
		local function Navigate(goal, flat, targetModel)
			local now = os.clock()
			if now - LineTime >= 0.2 then
				LineTime = now
				local ignore = {Character, targetModel}
				for _, p in ipairs(Players:GetPlayers()) do
					if p.Character then table.insert(ignore, p.Character) end
				end
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = ignore
				params.RespectCanCollide = true
				LineOk = LineClear(flat, params)
			end

			-- Clear and not stuck: go straight
			if LineOk and not NeedPath and not Waypoints then
				return Steer(flat.Unit, targetModel), flat.Magnitude
			end
			if LineOk and not NeedPath then Waypoints = nil end

			if not LineOk or NeedPath then
				local moved = not PathGoal or (goal - PathGoal).Magnitude > 8
				if not Computing and now - PathTime > 1 and (NeedPath or moved or not Waypoints) then
					ComputePath(goal)
				end
			end

			while Waypoints and Waypoints[WaypointIndex] do
				local point = Waypoints[WaypointIndex]
				local step = (point.Position - Root.Position) * Vector3.new(1, 0, 1)
				if point.Action == Enum.PathWaypointAction.Jump and step.Magnitude < 6 then
					Humanoid.Jump = true
				end
				if step.Magnitude >= 3 then
					return step.Unit, step.Magnitude + STOP_DISTANCE
				end
				WaypointIndex += 1
			end
			Waypoints = nil

			-- No path yet: temporary wall-avoid scan
			return Steer(flat.Unit, targetModel), flat.Magnitude
		end

		-- LOOP DETECTION: not leaving one spot for 6 seconds means break out
		local SAMPLE_TIME, SAMPLES, LOOP_RADIUS, ESCAPE_TIME = 0.5, 12, 10, 2
		local History, SampleAt = {}, 0
		local EscapeDir, EscapeUntil, LastEscape = nil, 0, nil

		local function IsLooping()
			local now = os.clock()
			if now - SampleAt < SAMPLE_TIME then return false end
			-- Just stopped walking (fighting, eating): restart the count
			if now - SampleAt > SAMPLE_TIME * 3 then table.clear(History) end
			SampleAt = now
			table.insert(History, Root.Position)
			if #History <= SAMPLES then return false end
			table.remove(History, 1)
			for _, pos in ipairs(History) do
				if (pos - History[1]).Magnitude > LOOP_RADIUS then return false end
			end
			return true
		end

		-- Pick the clearest of 4 directions, avoiding the one just tried
		local function StartEscape(direction, targetModel)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = {Character, targetModel}
			params.RespectCanCollide = true

			Side = -Side
			local best, bestScore = nil, -math.huge
			for i, dir in ipairs(FourWays(direction)) do
				local score = FreeSpace(dir, params)
				if i == 1 then score -= 2 end -- straight was already tried and still stuck
				if LastEscape and dir:Dot(LastEscape) > 0.7 then score -= 4 end
				if score > bestScore then best, bestScore = dir, score end
			end
			EscapeDir, LastEscape = best, best
			EscapeUntil = os.clock() + ESCAPE_TIME
			NeedPath, Waypoints = true, nil
			table.clear(History)
			Humanoid.Jump = true
		end

		-- Push by velocity
		local function Move()
			local part = TargetPart
			local goal
			if part and part.Parent then
				goal = part.Position
			else
				part, goal = nil, WanderGoal
			end
			if IsEating or not (goal and Alive()) then
				StopPush()
				if IsEating and Walking and Alive() then
					Walking = false
					Humanoid:MoveTo(Root.Position)
				end
				return
			end
			local offset = goal - Root.Position
			local flat = Vector3.new(offset.X, 0, offset.Z)
			if flat.Magnitude <= STOP_DISTANCE then
				StopPush()
				if Walking then
					Walking = false
					Humanoid:MoveTo(Root.Position)
				end
				return
			end
			Walking = true
			local targetModel = part and part:FindFirstAncestorOfClass("Model")
			if IsLooping() then StartEscape(flat.Unit, targetModel) end

			local direction, remaining
			if EscapeDir and os.clock() < EscapeUntil then
				direction, remaining = EscapeDir, flat.Magnitude
			else
				EscapeDir = nil
				direction, remaining = Navigate(goal, flat, targetModel)
			end
			Humanoid:MoveTo(Root.Position + direction * 6)

			Push(direction * Lunge(direction, remaining))
		end

		local lastMove = 0
		Mover = RunService.Stepped:Connect(function()
			if os.clock() - lastMove < 1 / 20 then return end
			lastMove = os.clock()
			local ok, err = pcall(Move)
			if not ok then LastError = tostring(err):sub(-60) end
		end)

		-- Run after the default camera so it is not overwritten
		RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, AimTarget)

		Status.Text = "Scanning..."
		Added = workspace.DescendantAdded:Connect(Add)
		task.spawn(function()
			if not ScanMap(Add, function() return token == myToken end) then return end

			local lastPos
			local lastModel, lastDistance
			local lastRespawn = 0
			-- Search in a spiral around the start point
			local wanderHome, wanderStep, wanderSince, stuck, wanderPos = nil, 0, 0, 0, nil

			local function Wander()
				if IsEating then
					wanderSince, wanderPos = os.clock(), nil
					return
				end
				wanderHome = wanderHome or Root.Position

				if wanderPos and (Root.Position - wanderPos).Magnitude < 1 then
					stuck += 1
					NeedPath = true
					Humanoid.Jump = true
					Side, AvoidDir = -Side, nil
				else
					stuck = 0
				end
				wanderPos = Root.Position

				local reached = WanderGoal and ((WanderGoal - Root.Position) * Vector3.new(1, 0, 1)).Magnitude <= 8
				-- Arrived, stuck too long or over 15 seconds: pick another point
				if not WanderGoal or reached or stuck >= 4 or os.clock() - wanderSince > 15 then
					wanderStep = wanderStep % 18 + 1 -- too far: go back to the inner loop
					local angle = math.rad(wanderStep * 70)
					local radius = 40 + wanderStep * 20 -- 60 -> 400 stud
					WanderGoal = wanderHome + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
					wanderSince, stuck = os.clock(), 0
				end
			end

			while enabled and token == myToken and Gui.Parent do
				if Alive() then
					-- A chased mob that dies while we are close counts as a kill
					if lastModel and lastDistance <= KILL_RANGE
						and (not lastModel:IsDescendantOf(workspace) or not GetPart(lastModel)) then
						if Matches(lastModel.Name, FIRST) then
							Kills += 1
						elseif Kills >= KILLS_NEEDED then
							Kills = 0 -- finished a strong mob, count again
						end
						if not Matches(lastModel.Name, FIRST) then
							Fails = 0
						end
						FightTime = 0
						Npcs[lastModel] = nil
					end

					local away = FleeDirection()
					local model, part, dist
					if not away then model, part, dist = FindTarget() end
					if model ~= lastModel then FightTime = 0 end
					lastModel, lastDistance = model, dist
					TargetPart = part
					if away then
						WanderGoal = Root.Position + away * 40
						wanderHome, wanderPos, lastPos = nil, nil, nil
						Status.Text = "Player nearby, moving away..."
					elseif not model then
						Wander()
						lastPos = nil
						Status.Text = "No NPC found, searching..."
					else
						-- NPC found: drop the search point, next search starts from here
						WanderGoal, wanderHome, wanderPos, wanderStep = nil, nil, nil, 0
						Status.Text = "Going to: " .. model.Name .. " - " .. math.floor(dist) .. " m | "
							.. math.min(Kills, KILLS_NEEDED) .. "/" .. KILLS_NEEDED
						if dist > STOP_DISTANCE then
							-- Jump when stuck
							if lastPos and (Root.Position - lastPos).Magnitude < 1 then
								Humanoid.Jump = true
								NeedPath = true
								Side, AvoidDir = -Side, nil -- try the other side
							end
							lastPos = Root.Position
						else
							lastPos = nil
						end
					end
				end
				-- Keep attacking while the target is within range
				local near = not IsEating and Alive() and TargetPart and TargetPart.Parent
					and (TargetPart.Position - Root.Position).Magnitude <= AIM_RANGE
				if near then
					Attack()
					ClickTarget()
				end

				-- Near a strong mob too long without killing it = 1 failure
				if near and lastModel and not Matches(lastModel.Name, FIRST) then
					FightTime += INTERVAL
					if FightTime >= FIGHT_LIMIT then Failed() end
				end

				if not Alive() then
					-- Dying while fighting a strong mob is also 1 failure
					if lastModel and not Matches(lastModel.Name, FIRST) and lastDistance <= WOLF_RANGE then
						Failed()
					end
					TargetPart, lastModel, lastPos = nil, nil, nil
					WanderGoal, wanderHome, wanderPos, wanderStep = nil, nil, nil, 0
					Status.Text = "Died, respawning..."
					if os.clock() - lastRespawn >= 1 then
						lastRespawn = os.clock()
						Respawn()
					end
				end

				if IsEating then
					lastPos = nil
					Status.Text = "Eating, farm paused"
				end

				if LastError then Status.Text = "ERROR: " .. LastError end
				task.wait(INTERVAL)
			end
		end)
	end)

	-- Remove the old push force when the script is re-run
	Gui.Destroying:Connect(function()
		enabled = false
		if Mover then Mover:Disconnect() end
		if Pusher then Pusher:Destroy() end
		RunService:UnbindFromRenderStep(AIM_BIND)
		ReleaseAim()
	end)
end

local Distance, MinDistance, MaxDistance = 12, 3, 60
local Yaw, Pitch = 0, math.rad(-15)
local Sensitivity, ZoomSensitivity = 0.012, 0.025
local Focus = Vector3.zero
local OldFov
local Touches = {}
local PinchPrevious

local function IsInside(gui, pos)
	if not gui.Visible then return false end
	local p, s = gui.AbsolutePosition, gui.AbsoluteSize
	return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

local function StopTestCamera()
	pcall(function() RunService:UnbindFromRenderStep("MobileCamera3D") end)

	local cam = workspace.CurrentCamera
	if not cam then return end

	local char = LP.Character
	local hum = (Humanoid and Humanoid.Parent and Humanoid) or (char and char:FindFirstChildOfClass("Humanoid"))

	cam.FieldOfView = OldFov or 70
	cam.CameraType = Enum.CameraType.Custom
	if hum then cam.CameraSubject = hum end
end

local FollowToken = 0

local function SetTestCamera(on)
	TEST_CAMERA = on
	FollowToken += 1
	local myToken = FollowToken
	table.clear(Touches)
	PinchPrevious = nil

	local cam = workspace.CurrentCamera
	if on then
		if Root then
			Focus = Root.Position + Vector3.new(0, 2, 0)
		end
		OldFov = cam and cam.FieldOfView or 70

		local oldCam = workspace.CurrentCamera
		local newCam = Instance.new("Camera")
		newCam.Name = "Camera"
		newCam.FieldOfView = 70
		if oldCam then newCam.CFrame = oldCam.CFrame end
		newCam.Parent = workspace
		workspace.CurrentCamera = newCam
		if oldCam and oldCam ~= newCam then
			pcall(function() oldCam:Destroy() end)
		end

		RunService:BindToRenderStep("MobileCamera3D", Enum.RenderPriority.Camera.Value + 1, function()
			if not TEST_CAMERA then
				pcall(function() RunService:UnbindFromRenderStep("MobileCamera3D") end)
				return
			end
			local c = workspace.CurrentCamera
			c.CameraType = Enum.CameraType.Scriptable
			local offset = CFrame.fromOrientation(Pitch, Yaw, 0):VectorToWorldSpace(Vector3.new(0, 0, Distance))
			c.CFrame = CFrame.lookAt(Focus + offset, Focus)
		end)

		task.spawn(function()
			while TEST_CAMERA and FollowToken == myToken and Gui.Parent do
				if Root and Root.Parent then
					Focus = Root.Position + Vector3.new(0, 2, 0)
				end
				task.wait(0.1)
			end
		end)
	else
		StopTestCamera()
		task.defer(StopTestCamera)
		task.delay(0.2, function()
			if not TEST_CAMERA then StopTestCamera() end
		end)
	end
end

OnRespawn = function()
	if TEST_CAMERA and Root then
		Focus = Root.Position + Vector3.new(0, 2, 0)
	end
end

local function Pinch()
	local list = {}
	for _, pos in pairs(Touches) do
		table.insert(list, pos)
	end
	if #list >= 2 then
		return (list[1] - list[2]).Magnitude
	end
end

UIS.TouchStarted:Connect(function(input, processed)
	if not TEST_CAMERA or processed then return end
	if IsInside(Main, input.Position) or IsInside(Show, input.Position)
		then return end
	Touches[input] = input.Position
	PinchPrevious = Pinch()
end)

UIS.TouchMoved:Connect(function(input)
	local old = Touches[input]
	if not TEST_CAMERA or not old then return end
	Touches[input] = input.Position

	local d = Pinch()
	if d then
		if PinchPrevious then
			Distance = math.clamp(Distance - (d - PinchPrevious) * ZoomSensitivity, MinDistance, MaxDistance)
		end
		PinchPrevious = d
		return
	end

	local delta = input.Position - old
	Yaw -= delta.X * Sensitivity
	Pitch = math.clamp(Pitch - delta.Y * Sensitivity, math.rad(-85), math.rad(85))
end)

UIS.TouchEnded:Connect(function(input)
	Touches[input] = nil
	PinchPrevious = nil
end)

-- FAR ZOOM CAMERA: lock the view angle, push the camera 50-500 studs out
do
	local ZOOM_MIN, ZOOM_MAX = 50, 500
	local ZOOM_BIND = "TribeZoomCamera"
	local zoom, zoomOn, zoomInput = ZOOM_MIN, false, nil
	local rotation, focus
	local setTest, setZoom

	setTest = Toggle(MiscPage, "TEST CAMERA", 45, function(on)
		if on and zoomOn then setZoom(false) end
		SetTestCamera(on)
	end)

	setZoom = Toggle(MiscPage, "FAR ZOOM CAMERA", 245, function(on)
		if on and TEST_CAMERA then setTest(false) end
		local wasOn = zoomOn
		zoomOn = on
		if not on then
			if wasOn then
				RunService:UnbindFromRenderStep(ZOOM_BIND)
				StopTestCamera() -- restore the normal camera
			end
			return
		end

		local oldCam = workspace.CurrentCamera
		OldFov = oldCam and oldCam.FieldOfView or 70
		-- Save the original view direction
		rotation = oldCam and oldCam.CFrame.Rotation or CFrame.fromOrientation(math.rad(-15), 0, 0)
		focus = Root and Root.Position or (oldCam and oldCam.Focus.Position) or Vector3.zero

		-- Remove the camera in workspace once
		local newCam = Instance.new("Camera")
		newCam.Name = "Camera"
		newCam.FieldOfView = 70
		newCam.Parent = workspace
		workspace.CurrentCamera = newCam
		if oldCam and oldCam ~= newCam then
			for _, child in ipairs(oldCam:GetChildren()) do
				pcall(function() child.Parent = newCam end) -- keep brightness effects
			end
			pcall(function() oldCam:Destroy() end)
		end

		-- Priority after auto farm aim so the view is not rotated
		RunService:BindToRenderStep(ZOOM_BIND, Enum.RenderPriority.Camera.Value + 2, function()
			local cam = workspace.CurrentCamera
			if not cam then return end
			if Root and Root.Parent then
				focus = Root.Position + Vector3.new(0, 2, 0)
			end
			cam.CameraType = Enum.CameraType.Scriptable
			cam.CFrame = rotation + (focus - rotation.LookVector * zoom)
			cam.Focus = CFrame.new(focus)
		end)
	end)

	local label = InfoLabel(MiscPage, "ZOOM: " .. zoom .. " stud", 287, 18)

	local slider = Instance.new("Frame")
	slider.Size = UDim2.new(1, -36, 0, 16)
	slider.Position = UDim2.fromOffset(18, 311)
	slider.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
	slider.BorderSizePixel = 0
	slider.Active = true
	slider.Parent = MiscPage
	Instance.new("UICorner", slider).CornerRadius = UDim.new(0, 8)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(18, 18)
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.fromScale(0, 0.5)
	knob.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	knob.BorderSizePixel = 0
	knob.Parent = slider
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local function SetZoom(x)
		if slider.AbsoluteSize.X <= 0 then return end
		local scale = math.clamp((x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
		zoom = math.floor(ZOOM_MIN + (ZOOM_MAX - ZOOM_MIN) * scale + 0.5)
		knob.Position = UDim2.fromScale(scale, 0.5)
		label.Text = "ZOOM: " .. zoom .. " stud"
	end

	slider.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			zoomInput = input
			SetZoom(input.Position.X)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not zoomInput then return end
		if input == zoomInput or (zoomInput.UserInputType == Enum.UserInputType.MouseButton1
			and input.UserInputType == Enum.UserInputType.MouseMovement) then
			SetZoom(input.Position.X)
		end
	end)

	UIS.InputEnded:Connect(function(input)
		if input == zoomInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
			zoomInput = nil
		end
	end)

	-- Restore the normal camera when the script is re-run
	Gui.Destroying:Connect(function()
		if zoomOn then
			zoomOn = false
			RunService:UnbindFromRenderStep(ZOOM_BIND)
			StopTestCamera()
		end
	end)
end

local BrightValues = {
	Brightness = 1.5,
	ClockTime = 14,
	GlobalShadows = false,
	ExposureCompensation = 1,
	Ambient = Color3.fromRGB(255, 255, 255),
	OutdoorAmbient = Color3.fromRGB(255, 255, 255),
	ColorShift_Top = Color3.fromRGB(255, 255, 255),
	ColorShift_Bottom = Color3.fromRGB(255, 255, 255),
	EnvironmentDiffuseScale = 1,
	EnvironmentSpecularScale = 1
}
local BrightBackup, FogBackup = {}, {}

local function Override(backup, obj, property, value)
	backup[obj] = backup[obj] or {}
	if backup[obj][property] == nil then
		backup[obj][property] = obj[property]
	end
	obj[property] = value
end

local function Restore(backup)
	for obj, props in pairs(backup) do
		for property, value in pairs(props) do
			obj[property] = value
		end
	end
	table.clear(backup)
end

local BrightFx, BrightLight

local function ApplyBright()
	for property, value in pairs(BrightValues) do
		pcall(Override, BrightBackup, Lighting, property, value)
	end

	for _, obj in ipairs(Lighting:GetDescendants()) do
		if obj:IsA("ColorCorrectionEffect") and obj ~= BrightFx then
			Override(BrightBackup, obj, "Brightness", 0.1)
			Override(BrightBackup, obj, "Contrast", 0)
		end
	end

	if not BrightFx or not BrightFx.Parent then
		BrightFx = Instance.new("ColorCorrectionEffect")
		BrightFx.Name = "TribeBright"
		BrightFx.Brightness = 0.15
		BrightFx.Contrast = 0.1
		BrightFx.Saturation = 0.1
		BrightFx.Parent = Lighting
	end

	local char = LP and LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and (not BrightLight or BrightLight.Parent ~= root) then
		if BrightLight then BrightLight:Destroy() end
		BrightLight = Instance.new("PointLight")
		BrightLight.Name = "TribeBrightLight"
		BrightLight.Brightness = 0
		BrightLight.Range = 60
		BrightLight.Shadows = false
		BrightLight.Parent = root
	end
end

local function RemoveBright()
	Restore(BrightBackup)
	if BrightFx then BrightFx:Destroy() BrightFx = nil end
	if BrightLight then BrightLight:Destroy() BrightLight = nil end
end

local function ClearFogIn(root)
	if not root then return end
	for _, obj in ipairs(root:GetDescendants()) do
		if obj:IsA("Atmosphere") then
			Override(FogBackup, obj, "Density", 0)
			Override(FogBackup, obj, "Haze", 0)
			Override(FogBackup, obj, "Glare", 0)
		elseif obj:IsA("BlurEffect") then
			Override(FogBackup, obj, "Size", 0)
		elseif obj:IsA("DepthOfFieldEffect") then
			Override(FogBackup, obj, "FarIntensity", 0)
			Override(FogBackup, obj, "NearIntensity", 0)
		end
	end
end

local function ApplyNoFog()
	Override(FogBackup, Lighting, "FogStart", 1e8)
	Override(FogBackup, Lighting, "FogEnd", 1e8)
	ClearFogIn(Lighting)
	ClearFogIn(workspace.CurrentCamera)
	ClearFogIn(workspace:FindFirstChildOfClass("Terrain"))
end

Toggle(MiscPage, "FULL BRIGHTNESS", 85, function(on)
	FULL_BRIGHT = on
	if on then ApplyBright() else RemoveBright() end
end)

Toggle(MiscPage, "NO FOG", 125, function(on)
	NO_FOG = on
	if on then ApplyNoFog() else Restore(FogBackup) end
end)

local SCREEN_BRIGHT_STEP = 0.1
local SCREEN_BRIGHT_MAX = 5
local ScreenBrightLevel = 0
local ScreenBrightFx

local ScreenBrightButton = CreateButton(MiscPage, "SCREEN BRIGHTNESS : 0/" .. SCREEN_BRIGHT_MAX, 165)
ScreenBrightButton.MouseButton1Click:Connect(function()
	ScreenBrightLevel = (ScreenBrightLevel + 1) % (SCREEN_BRIGHT_MAX + 1)

	if not ScreenBrightFx or not ScreenBrightFx.Parent then
		ScreenBrightFx = Instance.new("ColorCorrectionEffect")
		ScreenBrightFx.Name = "TribeScreenBright"
		ScreenBrightFx.Parent = workspace.CurrentCamera
	end

	ScreenBrightFx.Brightness = ScreenBrightLevel * SCREEN_BRIGHT_STEP
	ScreenBrightButton.Text = "SCREEN BRIGHTNESS : " .. ScreenBrightLevel .. "/" .. SCREEN_BRIGHT_MAX
	ScreenBrightButton.BackgroundColor3 = ScreenBrightLevel > 0 and Color3.fromRGB(40,180,40) or Color3.fromRGB(50,50,50)
end)

task.spawn(function()
	while Gui.Parent do
		if FULL_BRIGHT then ApplyBright() end
		if NO_FOG then ApplyNoFog() end
		task.wait(3)
	end
end)

Show = Instance.new("TextButton")
Show.Size = UDim2.fromOffset(48,48)
Show.Position = UDim2.new(0.5,-24,0.3,0)
Show.BackgroundColor3 = Color3.fromRGB(0,115,175)
Show.Text = "⚡"
Show.TextColor3 = Color3.new(1,1,1)
Show.TextSize = 21
Show.Font = Enum.Font.GothamBold
Show.BorderSizePixel = 0
Show.Visible = false
Show.Active = true
Show.ZIndex = 900
Show.Parent = Gui

local ShowCorner = Instance.new("UICorner")
ShowCorner.CornerRadius = UDim.new(0,15)
ShowCorner.Parent = Show
local ShowStroke = Instance.new("UIStroke")
ShowStroke.Color = Color3.fromRGB(80,210,255)
ShowStroke.Thickness = 1.8
ShowStroke.Parent = Show

Hide.MouseButton1Click:Connect(function()
    if not Main.Visible then return end
    local tween = PlayTween(MainScale, CLOSE_TWEEN, {Scale = 0.88})
    PlayTween(MainStroke, CLOSE_TWEEN, {Transparency = 1})
    tween.Completed:Once(function()
        Main.Visible = false
        MainScale.Scale = 0.94
        MainStroke.Transparency = 0.08
        Show.Visible = true
        Show.Size = UDim2.fromOffset(40,40)
        local showScale = Show:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
        showScale.Scale = 0.7
        showScale.Parent = Show
        PlayTween(showScale, OPEN_TWEEN, {Scale = 1})
    end)
end)

Show.MouseButton1Click:Connect(function()
    if Main.Visible then return end
    Show.Visible = false
    Main.Visible = true
    MainScale.Scale = 0.88
    MainStroke.Transparency = 1
    PlayTween(MainScale, OPEN_TWEEN, {Scale = 1})
    PlayTween(MainStroke, OPEN_TWEEN, {Transparency = 0.08})
end)

local function Drag(frame)
	local active = false
	local start
	local position

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			active = true
			start = input.Position
			position = frame.Position
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not active then return end

		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local delta = input.Position-start

		frame.Position =
			UDim2.new(
				position.X.Scale,
				position.X.Offset+delta.X,
				position.Y.Scale,
				position.Y.Offset+delta.Y
			)
	end)

	UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			active = false
		end
	end)
end

Drag(Main)
Drag(Show)

OpenTab("MAIN")
MainScale.Scale = 0.88
PlayTween(MainScale, OPEN_TWEEN, {Scale = 1})

local function AddButtonMotion(button)
    if not button:IsA("TextButton") or button == Hide or button == Show then return end
    local baseSize = button.Size
    button.MouseButton1Down:Connect(function()
        PlayTween(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = math.clamp(button.BackgroundTransparency + 0.08, 0, 1)
        })
    end)
    button.MouseButton1Up:Connect(function()
        PlayTween(button, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0
        })
    end)
end

for _, item in ipairs(Gui:GetDescendants()) do
    AddButtonMotion(item)
end

print("[TRIBE V1.21] Loaded")

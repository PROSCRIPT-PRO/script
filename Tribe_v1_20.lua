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
		task.wait(0.1)
	end
end)

-- ESP GOLD
do
	local enabled, token = false, 0
	local Golds, NearGold = {}, {}
	local Added

	local GoldInfo = InfoLabel(MainPage, "", 320, 18)

	local function Add(obj)
		if not obj.Name:lower():find("gold", 1, true) then return end
		if not (obj:IsA("BasePart") or obj:IsA("Model")) then return end
		Golds[obj] = true
	end

	-- Bỏ qua part "gold" nằm trong model "gold" để không hiện trùng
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
		GoldInfo.Text = "Tìm thấy gold: " .. #list
	end

	-- VÒNG TRÒN QUANH BẢN THÂN + MŨI TÊN CHỈ HƯỚNG
	local RING_RADIUS = 90
	local Ring = CreateMarker(Color3.fromRGB(0, 190, 255))
	Ring.Circle.Size = UDim2.fromOffset(RING_RADIUS * 2, RING_RADIUS * 2)
	-- Dòng trạng thái dưới vòng: số mục tiêu tìm được
	Ring.Text.AnchorPoint = Vector2.new(0.5, 0)
	Ring.Text.Position = UDim2.new(0.5, 0, 1, 40)

	-- Mũi tên và chữ là con của vòng tròn, đặt theo tâm vòng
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
		-- Trục Y của camera giúp vẫn đúng khi nhìn thẳng xuống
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

		Ring.Text.Text = "Người: " .. (ESP and #Nearby or 0)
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

	-- Nếu lỗi, hiện ngay dưới vòng để chụp màn hình gửi lại
	RunService.RenderStepped:Connect(function()
		local ok, err = pcall(Draw)
		if not ok then
			Ring.Text.Text = "LỖI: " .. tostring(err):sub(-80)
		end
	end)

	Toggle(MainPage, "ESP", 105, function(on)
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
		GoldInfo.Text = on and "Đang quét..." or ""
		if not on then return end

		Added = workspace.DescendantAdded:Connect(Add)
		task.spawn(function()
			for i, obj in ipairs(workspace:GetDescendants()) do
				if token ~= myToken then return end
				Add(obj)
				if i % 1000 == 0 then task.wait() end
			end
			while token == myToken and Gui.Parent do
				Refresh()
				task.wait(0.5)
			end
		end)
	end)
end

Toggle(MainPage, "ĂN TỰ ĐỘNG", 145, function(on) AUTO_EAT = on end)
local EatInfo = InfoLabel(MainPage, "Apple, Cake, Pizza, Bamboo\nĂn khi máu dưới " .. HP_CAP, 185, 35)
local EAT_IDLE_TEXT = "Apple, Cake, Pizza, Bamboo\nĂn khi máu dưới " .. HP_CAP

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

local IsEating = false -- AUTO FARM đọc biến này để tạm dừng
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
					SetEatInfo("Đang ăn: " .. food.Name .. "\nMáu: " .. math.floor(hum.Health))
				end
			end)
			if not ok then SetEatInfo("Lỗi khi ăn, thử lại...") end
		else
			if needEat then
				SetEatInfo("Hết đồ ăn!\nMáu: " .. math.floor(Humanoid.Health))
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
				SetEatInfo(string.format("Mất %d máu\nMáu: %d/%d", math.floor(hpLast - now), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			elseif now > hpLast then
				SetEatInfo(string.format("Hồi %d máu\nMáu: %d/%d", math.floor(now - hpLast), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			end
			hpLast = now
		end
		task.wait(0.1)
	end
end)

local DASH_TP = false
local TP_DISTANCE = 5
local TP_MIN, TP_MAX = 1, 10
local TP_COOLDOWN = 2
local tpReady = true

local SmallDash = Instance.new("TextButton")
SmallDash.Size = UDim2.fromOffset(52,52)
SmallDash.Position = UDim2.new(0.5,-26,0.72,0)
SmallDash.BackgroundColor3 = Color3.fromRGB(0,170,255)
SmallDash.Text = "⚡"
SmallDash.TextColor3 = Color3.new(1,1,1)
SmallDash.TextSize = 24
SmallDash.Font = Enum.Font.GothamBold
SmallDash.BorderSizePixel = 0
SmallDash.Active = true
SmallDash.Visible = false
SmallDash.ZIndex = 1000
SmallDash.Parent = Gui
Instance.new("UICorner", SmallDash).CornerRadius = UDim.new(0,13)

local pressedAt
SmallDash.MouseButton1Down:Connect(function()
	pressedAt = SmallDash.AbsolutePosition
end)

SmallDash.MouseButton1Click:Connect(function()
	if pressedAt and (SmallDash.AbsolutePosition - pressedAt).Magnitude > 8 then return end
	if not DASH_TP or not tpReady or not Alive() then return end

	local look = Root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.001 then return end

	tpReady = false
	Root.CFrame = Root.CFrame + flat.Unit * TP_DISTANCE
	task.delay(TP_COOLDOWN, function() tpReady = true end)
end)

Toggle(MainPage, "LƯỚT", 230, function(on)
	DASH_TP = on
	SmallDash.Visible = on
end)

local TpLabel = InfoLabel(MainPage, "LƯỚT: 5 stud", 268, 18)

local TpSlider = Instance.new("Frame")
TpSlider.Size = UDim2.new(1,-36,0,16)
TpSlider.Position = UDim2.fromOffset(18,292)
TpSlider.BackgroundColor3 = Color3.fromRGB(55,55,55)
TpSlider.BorderSizePixel = 0
TpSlider.Active = true
TpSlider.Parent = MainPage
Instance.new("UICorner", TpSlider).CornerRadius = UDim.new(0,8)

local TpKnob = Instance.new("Frame")
TpKnob.Size = UDim2.fromOffset(18,18)
TpKnob.AnchorPoint = Vector2.new(0.5,0.5)
TpKnob.Position = UDim2.fromScale((TP_DISTANCE-TP_MIN)/(TP_MAX-TP_MIN), 0.5)
TpKnob.BackgroundColor3 = Color3.fromRGB(0,170,255)
TpKnob.BorderSizePixel = 0
TpKnob.Parent = TpSlider
Instance.new("UICorner", TpKnob).CornerRadius = UDim.new(1,0)

local tpInput

local function SetTpDistance(x)
	if TpSlider.AbsoluteSize.X <= 0 then return end
	local scale = math.clamp((x - TpSlider.AbsolutePosition.X) / TpSlider.AbsoluteSize.X, 0, 1)
	TP_DISTANCE = math.floor(TP_MIN + (TP_MAX - TP_MIN) * scale + 0.5)
	TpKnob.Position = UDim2.fromScale((TP_DISTANCE-TP_MIN)/(TP_MAX-TP_MIN), 0.5)
	TpLabel.Text = "LƯỚT: " .. TP_DISTANCE .. " stud"
end

TpSlider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch
		or input.UserInputType == Enum.UserInputType.MouseButton1 then
		tpInput = input
		SetTpDistance(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not tpInput then return end
	if input == tpInput or (tpInput.UserInputType == Enum.UserInputType.MouseButton1
		and input.UserInputType == Enum.UserInputType.MouseMovement) then
		SetTpDistance(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input == tpInput or input.UserInputType == Enum.UserInputType.MouseButton1 then
		tpInput = nil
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

InfoLabel(AimPage, "Aim người chơi gần nhất\nChỉ xoay ngang", 83, 35)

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
InfoLabel(SpeedPage, "Khi nhân vật đang di chuyển, mỗi 0.4 giây lướt 8 stud về phía trước bằng vận tốc", 85, 35)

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
		for _, obj in ipairs(workspace:GetDescendants()) do
			ReplaceRiver(obj)
		end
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

Toggle(AntiPage, "ANTI SLOW (SPEED 20)", 85, function(on)
	ANTI_SLOW = on
	if Humanoid then
		if on then
			OldWalkSpeed = Humanoid.WalkSpeed
		else
			Humanoid.WalkSpeed = OldWalkSpeed
		end
	end
end)

-- ANTI SPIKES (khiên giữ đến khi spike biến mất)
do
	local StarterGui = game:GetService("StarterGui")
	local CHECK_INTERVAL, SETTLE_DELAY = 0.5, 1.5
	local MOVE_DISTANCE, GROUND_GAP, WARNING_DISTANCE = 0.1, 0.75, 20

	local enabled, token = false, 0
	local Pending, Spikes = {}, {}
	local AddedConnection
	local LastWarning = 0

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

	-- Tìm model của từng Touchy, thử tối đa 8 lần
	local function ResolvePending()
		local done = 0
		for obj, tries in pairs(table.clone(Pending)) do
			done += 1
			if done > 40 then break end -- chia nhỏ để không giật
			local model = obj:FindFirstAncestorOfClass("Model")
			local level = 0
			while model and level < 3 and not IsSpike(model) do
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

	-- Đang cầm: nằm trong nhân vật hoặc hàn vào nhân vật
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
		local near = false
		for model, data in pairs(table.clone(Spikes)) do
			if data.Shield then
				-- Đã có khiên: không kiểm tra hay xoá nữa
				if Root and (Root.Position - data.Shield.Position).Magnitude <= WARNING_DISTANCE then
					near = true
				end
				continue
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

		if near and now - LastWarning >= 3 then
			LastWarning = now
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = "ANTI SPIKES",
					Text = "Cảnh báo! Có spike ở gần!",
					Duration = 2
				})
			end)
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

		-- Quét toàn map 1 lần, sau đó chỉ nghe vật mới
		AddedConnection = workspace.DescendantAdded:Connect(Queue)
		task.spawn(function()
			for i, obj in ipairs(workspace:GetDescendants()) do
				if token ~= myToken then return end
				Queue(obj)
				if i % 1000 == 0 then task.wait() end
			end

			while enabled and token == myToken and Gui.Parent do
				local ok, err = pcall(Update)
				if not ok then warn("[Anti Spikes] " .. tostring(err)) end
				task.wait(CHECK_INTERVAL)
			end
		end)
	end)

	Gui.Destroying:Connect(Stop)
end

-- AUTO FARM: cow, fox, quack trước; hết thì tới wolf
do
	local FIRST, LAST = {"cow", "fox", "quack"}, {"scorpion", "polarbear", "wolf"}
	local KILLS_NEEDED, KILL_RANGE = 6, 15
	local Kills = 0
	-- Đánh con mạnh thất bại MAX_FAILS lần thì quay về danh sách thường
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
	local SPEED = 19 -- vận tốc (stud/giây), không phải WalkSpeed
	local TargetPart
	local Mover
	local Pusher, LastError

	-- LinearVelocity giữ được vận tốc, Humanoid không hãm lại
	local function Push(velocity)
		if not Pusher or Pusher.Parent ~= Root then
			if Pusher then Pusher:Destroy() end
			local attachment = Root:FindFirstChild("RootAttachment") or Instance.new("Attachment", Root)
			Pusher = Instance.new("LinearVelocity")
			Pusher.Attachment0 = attachment
			Pusher.RelativeTo = Enum.ActuatorRelativeTo.World
			Pusher.ForceLimitMode = Enum.ForceLimitMode.PerAxis
			Pusher.MaxAxesForce = Vector3.new(1e6, 0, 1e6) -- không giữ trục Y
			Pusher.Parent = Root
		end
		Pusher.VectorVelocity = velocity
		Pusher.Enabled = true
	end

	local function StopPush()
		if Pusher then Pusher.Enabled = false end
	end

	-- Né tường
	local LOOK_AHEAD, BODY_RADIUS = 6, 1.2
	local Side, AvoidDir, AvoidUntil = 1, nil, 0
	local Walking = false

	local function Cast(height, direction, params)
		local hit = workspace:Spherecast(Root.Position + Vector3.new(0, height, 0),
			BODY_RADIUS, direction * LOOK_AHEAD, params)
		-- Dốc thoải không tính là tường
		return hit ~= nil and hit.Normal.Y < 0.7
	end

	local function Steer(direction, targetModel)
		local ignore = {Character, targetModel}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then table.insert(ignore, p.Character) end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true

		local now = os.clock()
		if AvoidDir and now < AvoidUntil and not Cast(0, AvoidDir, params) then
			return AvoidDir
		end

		local low, body = Cast(-1, direction, params), Cast(0, direction, params)
		if not low and not body then
			AvoidDir = nil
			return direction
		end

		-- Vật thấp: nhảy qua
		if not Cast(3, direction, params) then
			Humanoid.Jump = true
			return direction
		end

		for _, angle in ipairs({45, 90, -45, -90, 135, -135}) do
			local turned = CFrame.Angles(0, math.rad(angle * Side), 0):VectorToWorldSpace(direction)
			if not Cast(0, turned, params) then
				if angle < 0 then Side = -Side end
				AvoidDir, AvoidUntil = turned, now + 0.5
				return turned
			end
		end
		return -direction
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

	-- Con còn sống: có Humanoid còn máu, hoặc có AnimationController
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

	local function FindTarget()
		local first, firstDist, last, lastDist = nil, math.huge, nil, math.huge
		local wolf, wolfDist = nil, math.huge
		for model in pairs(Npcs) do
			if not model:IsDescendantOf(workspace) then
				Npcs[model] = nil
				continue
			end
			local part = GetPart(model)
			if not part then continue end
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

		-- Đang né nhóm mạnh
		if os.clock() < SkipUntil then
			last, wolf = nil, nil
		end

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

	-- Aim: camera và nhân vật luôn hướng vào mục tiêu
	local AIM_BIND = "TribeAutoFarmAim"
	local Turned = false
	local AIM_RANGE = 10 -- chỉ aim khi đến gần

	local function ReleaseAim()
		if Turned and Humanoid then Humanoid.AutoRotate = true end
		Turned = false
	end

	local function AimTarget()
		local part = TargetPart
		if IsEating or not (part and part.Parent and Alive())
			or (part.Position - Root.Position).Magnitude > AIM_RANGE then
			ReleaseAim() -- còn xa thì camera tự do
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

	-- AUTO RESPAWN: tìm chữ "respawn" trên màn hình rồi bấm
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
		assert(button, "Không thấy nút respawn")
		assert(firesignal, "Trình chạy script không có firesignal")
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

	-- E là phím bật/tắt tự động chém của game: chỉ bấm khi cần
	local CHECK_DELAY, NO_SWING_TIME = 15, 3
	local ChopOn = false

	local function PressE()
		-- Đang gõ chat thì không bấm
		if game:GetService("UserInputService"):GetFocusedTextBox() then return false end
		task.spawn(function()
			local ok, err = pcall(function()
				local input = game:GetService("VirtualInputManager")
				input:SendKeyEvent(true, Enum.KeyCode.E, false, game)
				task.wait(0.1)
				input:SendKeyEvent(false, Enum.KeyCode.E, false, game)
			end)
			if not ok then LastError = "Không bấm được E: " .. tostring(err):sub(-40) end
		end)
		return true
	end

	-- Kiểm tra đang chém qua hoạt ảnh
	local function IsSwinging()
		local animator = Humanoid:FindFirstChildOfClass("Animator")
		if not animator then return false end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local name = track.Name:lower()
			if track.Priority.Name:find("Action") or name:find("swing") or name:find("slash")
				or name:find("attack") or name:find("chop") then
				return true
			end
		end
		return false
	end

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
		TargetPart = nil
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
		if on then
			ChopOn = PressE() -- bật tự động chém
		elseif ChopOn then
			PressE() -- tắt tự động chém
			ChopOn = false
		end
		if not on then
			Status.Text = ""
			if Alive() then Humanoid:MoveTo(Root.Position) end
			return
		end

		-- Đẩy theo vận tốc
		local function Move()
			local part = TargetPart
			if IsEating or not (part and part.Parent and Alive()) then
				StopPush()
				if IsEating and Walking and Alive() then
					Walking = false
					Humanoid:MoveTo(Root.Position)
				end
				return
			end
			local offset = part.Position - Root.Position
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
			local direction = Steer(flat.Unit, part:FindFirstAncestorOfClass("Model"))
			Humanoid:MoveTo(Root.Position + direction * 6)

			Push(direction * SPEED)
		end

		Mover = RunService.Stepped:Connect(function()
			local ok, err = pcall(Move)
			if not ok then LastError = tostring(err):sub(-60) end
		end)

		-- Chạy sau camera mặc định để không bị ghi đè
		RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, AimTarget)

		Status.Text = "Đang quét..."
		Added = workspace.DescendantAdded:Connect(Add)
		task.spawn(function()
			for i, obj in ipairs(workspace:GetDescendants()) do
				if token ~= myToken then return end
				Add(obj)
				if i % 1000 == 0 then task.wait() end
			end

			local lastPos
			local lastModel, lastDistance
			local lastRespawn = 0
			local startedAt, lastSwing = os.clock(), os.clock()
			while enabled and token == myToken and Gui.Parent do
				if Alive() then
					-- Con đang đuổi đã chết khi ở gần thì tính là đã giết
					if lastModel and lastDistance <= KILL_RANGE
						and (not lastModel:IsDescendantOf(workspace) or not GetPart(lastModel)) then
						if Matches(lastModel.Name, FIRST) then
							Kills += 1
						elseif Kills >= KILLS_NEEDED then
							Kills = 0 -- xong một con mạnh, đếm lại
						end
						if not Matches(lastModel.Name, FIRST) then
							Fails = 0
						end
						FightTime = 0
						Npcs[lastModel] = nil
					end

					local model, part, dist = FindTarget()
					if model ~= lastModel then FightTime = 0 end
					lastModel, lastDistance = model, dist
					TargetPart = part
					if not model then
						Status.Text = "Không thấy NPC nào"
					else
						Status.Text = "Đến: " .. model.Name .. " - " .. math.floor(dist) .. " m | "
							.. math.min(Kills, KILLS_NEEDED) .. "/" .. KILLS_NEEDED
						if dist > STOP_DISTANCE then
							-- Bị kẹt thì nhảy
							if lastPos and (Root.Position - lastPos).Magnitude < 1 then
								Humanoid.Jump = true
								Side, AvoidDir = -Side, nil -- thử né bên kia
							end
							lastPos = Root.Position
						else
							lastPos = nil
						end
					end
				end
				-- Sau 15 giây: ở gần mục tiêu mà 3 giây không chém thì bấm E
				local now = os.clock()
				local near = not IsEating and Alive() and TargetPart and TargetPart.Parent
					and (TargetPart.Position - Root.Position).Magnitude <= AIM_RANGE
				if not near or now - startedAt < CHECK_DELAY or IsSwinging() then
					lastSwing = now
				elseif now - lastSwing >= NO_SWING_TIME and PressE() then
					lastSwing = now
					ChopOn = true
				end

				-- Ở gần con mạnh quá lâu mà nó không chết = 1 lần thất bại
				if near and lastModel and not Matches(lastModel.Name, FIRST) then
					FightTime += INTERVAL
					if FightTime >= FIGHT_LIMIT then Failed() end
				end

				if not Alive() then
					-- Chết khi đang đánh con mạnh cũng là 1 lần thất bại
					if lastModel and not Matches(lastModel.Name, FIRST) and lastDistance <= WOLF_RANGE then
						Failed()
					end
					TargetPart, lastModel, lastPos = nil, nil, nil
					ChopOn = false -- chết thì game tắt tự động chém
					Status.Text = "Đã chết, đang hồi sinh..."
					if os.clock() - lastRespawn >= 1 then
						lastRespawn = os.clock()
						Respawn()
					end
				end

				if IsEating then
					lastPos = nil
					Status.Text = "Đang ăn, tạm dừng farm"
				end

				if LastError then Status.Text = "LỖI: " .. LastError end
				task.wait(INTERVAL)
			end
		end)
	end)

	-- Chạy lại script thì gỡ lực đẩy cũ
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
		or IsInside(SmallDash, input.Position) then return end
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

Toggle(MiscPage, "TEST CAMERA", 45, SetTestCamera)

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
		task.wait(0.5)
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
Drag(SmallDash)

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

print("[TRIBE V1.20] Loaded")

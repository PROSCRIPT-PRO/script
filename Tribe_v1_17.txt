--==================================================
-- TRIBE SURVIVAL HUB V1.17
-- ROBLOX STUDIO - LOCALSCRIPT
-- StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

--==================================================
-- SETTINGS
--==================================================

local ESP = false
local ESP_MAX = 3

local AUTO_EAT = false
local FOOD_NAMES = {"apple", "cake", "pizza", "bambo"} -- "bambo" khớp cả "bamboo"
local EAT_DELAY = 0
local HP_DEFAULT = 100 -- mức máu tối đa khi hồi sinh
local HP_CAP = 125 -- máu tối đa có thể đạt
local EAT_BELOW = 125 -- dự phòng, ngưỡng thực tế theo MaxHealth
local EAT_SKIP = 1 -- còn 1 máu thì bỏ qua, không ăn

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
local Show -- nút mở lại menu
local FULL_BRIGHT = false
local NO_FOG = false

--==================================================
-- CHARACTER
--==================================================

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

local OnRespawn -- test camera gán hàm này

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

--==================================================
-- GUI (GIỮ NGUYÊN BẢN GỐC)
--==================================================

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

--==================================================
-- MAIN
--==================================================

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(430,370)
Main.Position = UDim2.new(0.5,-215,0.25,0)
Main.BackgroundColor3 = Color3.fromRGB(14,19,30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = Gui

-- Animation scale: pop-in / pop-out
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

-- Press-and-hold feedback: gently shrink the button and brighten its border.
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

--==================================================
-- TITLE
--==================================================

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

--==================================================
-- HIDE
--==================================================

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

--==================================================
-- SIDEBAR
--==================================================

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

--==================================================
-- CONTENT
--==================================================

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

--==================================================
-- PAGE SYSTEM
--==================================================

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

--==================================================
-- SIDEBAR BUTTON
--==================================================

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

--==================================================
-- TAB SWITCH
--==================================================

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

--==================================================
-- HELPERS
--==================================================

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

--==================================================
-- MAIN: ESP (CHỈ NGƯỜI CHƠI)
--==================================================

Toggle(MainPage, "ESP", 45, function(on) ESP = on end)

local Pool = {}
for i = 1, ESP_MAX do
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	line.BorderSizePixel = 0
	line.Visible = false
	line.ZIndex = 0
	line.Parent = Gui

	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromOffset(170, 35)
	text.AnchorPoint = Vector2.new(0.5, 0.5)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.fromRGB(0, 255, 0)
	text.TextStrokeTransparency = 0
	text.Font = Enum.Font.GothamBold
	text.TextSize = 13
	text.Visible = false
	text.Parent = Gui

	Pool[i] = {Line = line, Text = text}
end

-- quét người chơi 10 lần/giây, ESP và AIM dùng chung kết quả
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

local espShown = false

RunService.RenderStepped:Connect(function()
	-- ESP tắt thì không làm gì
	if not ESP and not espShown then return end
	espShown = ESP

	local cam = workspace.CurrentCamera
	local viewport = cam.ViewportSize
	local center = viewport / 2

	for i, e in ipairs(Pool) do
		local d = ESP and Nearby[i]
		local pos = d and d.Root.Parent and cam:WorldToViewportPoint(d.Root.Position)

		if not pos or pos.Z <= 0 then
			e.Line.Visible = false
			e.Text.Visible = false
			continue
		end

		local target = Vector2.new(pos.X, pos.Y)
		local diff = target - center
		local mid = (center + target) / 2

		e.Line.Position = UDim2.fromOffset(mid.X, mid.Y)
		e.Line.Size = UDim2.fromOffset(diff.Magnitude, 2)
		e.Line.Rotation = math.deg(math.atan2(diff.Y, diff.X))
		e.Line.Visible = true

		e.Text.Position = UDim2.fromOffset(
			math.clamp(target.X, 45, math.max(45, viewport.X - 45)),
			math.clamp(target.Y - 25, 20, math.max(20, viewport.Y - 20))
		)
		local label = d.Name .. "\n" .. math.floor(d.Distance) .. " m"
		if e.Text.Text ~= label then e.Text.Text = label end
		e.Text.Visible = true
	end
end)

--==================================================
-- MAIN: AUTO EAT
--==================================================

Toggle(MainPage, "ĂN TỰ ĐỘNG", 85, function(on) AUTO_EAT = on end)
local EatInfo = InfoLabel(MainPage, "Apple, Cake, Pizza, Bamboo\nĂn khi máu dưới " .. HP_CAP, 125, 35)
local EAT_IDLE_TEXT = "Apple, Cake, Pizza, Bamboo\nĂn khi máu dưới " .. HP_CAP

local function SetEatInfo(text)
	if EatInfo.Text ~= text then EatInfo.Text = text end
end

-- trả về thứ hạng ưu tiên của món (theo thứ tự FOOD_NAMES), nil nếu không phải đồ ăn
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

-- ưu tiên món đang cầm trên tay, sau đó theo thứ tự FOOD_NAMES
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

-- dùng đúng cơ chế của món ăn (MobileEat), không có thì Activate
local function UseFood(food)
	local scripts = food:FindFirstChild("FoodScripts")
	local mobile = scripts and scripts:FindFirstChild("MobileEat")
	if mobile and mobile:IsA("BindableEvent") then
		mobile:Fire()
	else
		food:Activate()
	end
end

task.spawn(function()
	local previous, eatingHum -- công cụ đang cầm trước khi ăn
	while Gui.Parent do
		local needEat = AUTO_EAT and Alive()
			and Humanoid.Health < math.min(Humanoid.MaxHealth, HP_CAP) and Humanoid.Health > EAT_SKIP
		local food = needEat and FindFood()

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
				-- ăn xong thì cầm lại công cụ cũ (hoặc cất đồ ăn nếu trước đó tay không)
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
		task.wait(AUTO_EAT and EAT_DELAY or 0.25)
	end
end)

-- THEO DÕI MÁU: mặc định 100, tối đa 125; phát hiện máu tăng/giảm
--==================================================
local hpLastHum, hpLast

task.spawn(function()
	while Gui.Parent do
		local hum = Alive() and Humanoid
		if hum then
			if hum ~= hpLastHum then
				-- nhân vật mới (hồi sinh): đặt lại mức tối đa về 100
				pcall(function() hum.MaxHealth = HP_DEFAULT end)
				hpLastHum, hpLast = hum, hum.Health
			end
			local now = hum.Health
			if now < hpLast then
				-- máu vừa giảm
				SetEatInfo(string.format("Mất %d máu\nMáu: %d/%d", math.floor(hpLast - now), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			elseif now > hpLast then
				-- máu vừa tăng
				SetEatInfo(string.format("Hồi %d máu\nMáu: %d/%d", math.floor(now - hpLast), math.floor(now), math.min(math.floor(hum.MaxHealth), HP_CAP)))
			end
			hpLast = now
		end
		task.wait(0.1)
	end
end)

--==================================================
-- MAIN: LƯỚT (DỊCH CHUYỂN PHÍA TRƯỚC)
--==================================================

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
	-- vừa kéo nút thì không lướt
	if pressedAt and (SmallDash.AbsolutePosition - pressedAt).Magnitude > 8 then return end
	if not DASH_TP or not tpReady or not Alive() then return end

	local look = Root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.001 then return end

	tpReady = false
	Root.CFrame = Root.CFrame + flat.Unit * TP_DISTANCE
	task.delay(TP_COOLDOWN, function() tpReady = true end)
end)

Toggle(MainPage, "LƯỚT", 170, function(on)
	DASH_TP = on
	SmallDash.Visible = on
end)

local TpLabel = InfoLabel(MainPage, "LƯỚT: 5 stud", 208, 18)

local TpSlider = Instance.new("Frame")
TpSlider.Size = UDim2.new(1,-36,0,16)
TpSlider.Position = UDim2.fromOffset(18,232)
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

--==================================================
-- AIM
--==================================================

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

--==================================================
-- SPEED BOOST: MỖI 0.4s LƯỚT 8 STUD BẰNG VẬN TỐC
--==================================================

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

--==================================================
-- MOVEMENT (SPEED BOOST + ANTI SLOW)
--==================================================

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

--==================================================
-- ANTI WATER V2
--==================================================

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

--==================================================
-- ANTI SLOW (SPEED + VẬN TỐC LUÔN 20)
--==================================================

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

--==================================================
-- TEST CAMERA
--==================================================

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

	-- lấy Humanoid mới nhất (biến Humanoid có thể đã cũ sau khi respawn)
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

		-- CHỈ xoá camera workspace khi BẬT: tạo camera mới rồi xoá camera cũ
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
			-- tự gỡ nếu đã tắt, tránh camera bị kẹt
			if not TEST_CAMERA then
				pcall(function() RunService:UnbindFromRenderStep("MobileCamera3D") end)
				return
			end
			local c = workspace.CurrentCamera
			c.CameraType = Enum.CameraType.Scriptable
			local offset = CFrame.fromOrientation(Pitch, Yaw, 0):VectorToWorldSpace(Vector3.new(0, 0, Distance))
			c.CFrame = CFrame.lookAt(Focus + offset, Focus)
		end)

		-- luôn đi theo nhân vật, cập nhật mỗi 0.1 giây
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
		-- khôi phục lại lần nữa sau 1 khung hình phòng khi script camera của game ghi đè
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

--==================================================
-- FULL BRIGHTNESS + NO FOG
--==================================================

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

	-- làm sáng các hiệu ứng màu của game (thường làm map tối/xám)
	for _, obj in ipairs(Lighting:GetDescendants()) do
		if obj:IsA("ColorCorrectionEffect") and obj ~= BrightFx then
			Override(BrightBackup, obj, "Brightness", 0.1)
			Override(BrightBackup, obj, "Contrast", 0)
		end
	end

	-- hiệu ứng tăng sáng riêng
	if not BrightFx or not BrightFx.Parent then
		BrightFx = Instance.new("ColorCorrectionEffect")
		BrightFx.Name = "TribeBright"
		BrightFx.Brightness = 0.15
		BrightFx.Contrast = 0.1
		BrightFx.Saturation = 0.1
		BrightFx.Parent = Lighting
	end

	-- đèn quanh người chơi để chỗ hầm/hang/trong nhà cũng sáng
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
	-- Atmosphere / blur / depth-of-field ở mọi nơi (Lighting, Terrain, Camera)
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

-- game có chu kỳ ngày đêm sẽ ghi đè, nên áp dụng lại
task.spawn(function()
	while Gui.Parent do
		if FULL_BRIGHT then ApplyBright() end
		if NO_FOG then ApplyNoFog() end
		task.wait(0.5)
	end
end)

--==================================================
-- HIDE / SHOW (GỐC)
--==================================================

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


--==================================================
-- DRAG
--==================================================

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

--==================================================
-- UI MICRO-ANIMATIONS
--==================================================

-- Subtle hover/press feedback for interactive buttons.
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

print("[TRIBE V1.17] Loaded")

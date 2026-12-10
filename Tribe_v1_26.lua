--==================================================
-- TRIBE SURVIVAL HUB V4 + SPEED
-- ROBLOX STUDIO - LOCALSCRIPT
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
local AIM = false
local AUTO_FARM = false

local FARM_SPEED = 16
local FARM_TYPE = "Wood"
local FARM_BASE_SPEED = nil

--==================================================
-- AUTO EAT
--==================================================

local EAT = {
	Enabled = false,
	MaxHealth = 100,      -- ăn khi máu < 100
	MinHealth = 1,        -- bỏ qua khi máu <= 1
	Cooldown = 0.6,      -- delay giữa 2 lần ăn (giây)
	Last = 0,
	ToolNames = {"apple","meat","berry","berries","fish","food","bread","cooked","steak","fruit","mushroom","carrot","corn","potato","pumpkin","jerky","soup","pie"},
}

--==================================================
-- SPEED
--==================================================

local SPEED = false
local SPEED_DISTANCE = 2
local SPEED_MIN = 1
local SPEED_MAX = 10
local SPEED_INTERVAL = 0.6
local speedDragging = false

--==================================================
-- AIM
--==================================================

local AIM_TARGET = nil
local AIM_DISTANCE = 60
local AIM_MIN_DISTANCE = 1
local AIM_MAX_DISTANCE = 60
local AIM_AUTO_ROTATE_OLD = true

--==================================================
-- LƯỚT
--==================================================

local POWER = false
local POWER_DISTANCE = 10
local POWER_LOCK = false
local POWER_COOLDOWN = false

--==================================================
-- ANTI SETTINGS
--==================================================

local ANTI_WATER_V2 = false
local ANTI_WATER_SCAN_INTERVAL = 1
local ANTI_WATER_FOLDER_NAME = "AntiWaterV2_Local"
local AntiWaterFolder = nil
local MISC_FULL_BRIGHT = false
local MISC_PLAYER_WARNING = false
local PLAYER_WARNING_DISTANCE = 200
local PlayerWarningGui = nil
local PlayerWarningLabel = nil
local BrightnessBackup = nil
local AntiWaterCache = {}

--==================================================
-- CACHE
--==================================================

local MAX_PLAYER = 3
local MAX_RESOURCE = 3
local RESOURCE_DELAY = 0.8
local PLAYER_DELAY = 0.6

local Cache = {
	Wood = {},
	Stone = {},
	Apple = {},
	Food = {}
}

local PlayersCache = {}

--==================================================
-- CHARACTER
--==================================================

local Character
local Humanoid
local Root

local function SetupCharacter(char)
	Character = char
	Humanoid = char:WaitForChild("Humanoid")
	Root = char:WaitForChild("HumanoidRootPart")

	FARM_BASE_SPEED = nil

	if AIM then
		AIM_AUTO_ROTATE_OLD = Humanoid.AutoRotate
		Humanoid.AutoRotate = false
	end
end

if LP.Character then
	SetupCharacter(LP.Character)
end

LP.CharacterAdded:Connect(SetupCharacter)

--==================================================
-- REMOVE OLD GUI
--==================================================

local Old = PG:FindFirstChild("TribeSurvivalHub")
if Old then
	Old:Destroy()
end

--==================================================
-- GUI
--==================================================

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
Main.BackgroundColor3 = Color3.fromRGB(11,13,24)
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
MainStroke.Thickness = 2
MainStroke.Color = Color3.new(1,1,1)
MainStroke.Transparency = 0.08
MainStroke.Parent = Main

local MainGradient = Instance.new("UIGradient")
MainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(26,21,52)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(8,10,19))
})
MainGradient.Rotation = 125
MainGradient.Parent = Main

local HeaderLine = Instance.new("Frame")
HeaderLine.Name = "HeaderLine"
HeaderLine.Size = UDim2.new(1,-20,0,1)
HeaderLine.Position = UDim2.fromOffset(10,39)
HeaderLine.BackgroundColor3 = Color3.fromRGB(0,225,255)
HeaderLine.BackgroundTransparency = 0
HeaderLine.BorderSizePixel = 0
HeaderLine.Parent = Main
do
local HeaderLineGradient = Instance.new("UIGradient")
HeaderLineGradient.Color = ColorSequence.new(Color3.fromRGB(0,225,255),Color3.fromRGB(160,90,255))
HeaderLineGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0,1),
    NumberSequenceKeypoint.new(0.5,0.1),
    NumberSequenceKeypoint.new(1,1)
})
HeaderLineGradient.Parent = HeaderLine
end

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
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Main
do
local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(130,225,255))
TitleGradient.Parent = Title
end

local Subtitle = Instance.new("TextLabel")
Subtitle.Size = UDim2.new(1,-90,0,14)
Subtitle.Position = UDim2.fromOffset(13,20)
Subtitle.BackgroundTransparency = 1
Subtitle.Text = "SURVIVAL CONTROL PANEL  •  V4"
Subtitle.TextColor3 = Color3.fromRGB(140,150,215)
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
Hide.BackgroundColor3 = Color3.fromRGB(38,34,70)
Hide.Text = "-"
Hide.TextColor3 = Color3.new(1,1,1)
Hide.Font = Enum.Font.GothamBold
Hide.TextSize = 16
Hide.BorderSizePixel = 0
Hide.Parent = Main

local HideCorner = Instance.new("UICorner")
HideCorner.CornerRadius = UDim.new(0,9)
HideCorner.Parent = Hide
do
local HideStroke = Instance.new("UIStroke")
HideStroke.Color = Color3.fromRGB(110,100,200)
HideStroke.Transparency = 0.5
HideStroke.Parent = Hide
end
AddPressAnimation(Hide)
Hide.AutoButtonColor = false
Hide.MouseEnter:Connect(function()
    PlayTween(Hide,TweenInfo.new(0.15),{BackgroundColor3 = Color3.fromRGB(205,60,92)})
end)
Hide.MouseLeave:Connect(function()
    PlayTween(Hide,TweenInfo.new(0.2),{BackgroundColor3 = Color3.fromRGB(38,34,70)})
end)

--==================================================
-- SIDEBAR
--==================================================

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,108,1,-50)
Sidebar.Position = UDim2.fromOffset(8,43)
Sidebar.BackgroundColor3 = Color3.fromRGB(13,15,30)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0,11)
local SidebarStroke = Instance.new("UIStroke")
SidebarStroke.Color = Color3.fromRGB(78,68,150)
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
Content.BackgroundColor3 = Color3.fromRGB(15,17,34)
Content.BorderSizePixel = 0
Content.ClipsDescendants = true
Content.Parent = Main

local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0,11)
local ContentStroke = Instance.new("UIStroke")
ContentStroke.Color = Color3.fromRGB(70,62,135)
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
	Page.ScrollBarImageColor3 = Color3.fromRGB(120,95,255)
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
local OptimizePage = CreatePage("TỐI ƯU")
local AllGamePage = CreatePage("ALL GAME")

--==================================================
-- SIDEBAR BUTTON
--==================================================

local SidebarButtons = {}

local function CreateSideButton(text,y)
	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(1,-10,0,35)
	Button.Position = UDim2.fromOffset(5,y)
	Button.BackgroundColor3 = Color3.fromRGB(22,26,48)
	Button.AutoButtonColor = false
	Button.Text = text
	Button.TextColor3 = Color3.fromRGB(170,178,212)
	Button.Font = Enum.Font.GothamBold
	Button.TextSize = 11

	Button.BorderSizePixel = 0
	Button.Parent = Sidebar

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0,8)
	Corner.Parent = Button

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Color3.fromRGB(85,82,160)
	Stroke.Transparency = 0.65
	Stroke.Thickness = 1
	Stroke.Parent = Button
	AddPressAnimation(Button)

	local Indicator = Instance.new("Frame")
	Indicator.Name = "Indicator"
	Indicator.Size = UDim2.fromOffset(3,16)
	Indicator.AnchorPoint = Vector2.new(0,0.5)
	Indicator.Position = UDim2.new(0,3,0.5,0)
	Indicator.BackgroundColor3 = Color3.fromRGB(120,225,255)
	Indicator.BackgroundTransparency = 1
	Indicator.BorderSizePixel = 0
	Indicator.Parent = Button
	local IndicatorCorner = Instance.new("UICorner")
	IndicatorCorner.CornerRadius = UDim.new(1,0)
	IndicatorCorner.Parent = Indicator

	local SideSheen = Instance.new("UIGradient")
	SideSheen.Color = ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(200,205,238))
	SideSheen.Rotation = 90
	SideSheen.Parent = Button

	SidebarButtons[text] = Button
	return Button
end

local MainTab = CreateSideButton("MAIN",5)
local AimTab = CreateSideButton("AIM",41)
local SpeedTab = CreateSideButton("SPEED",77)
local AntiTab = CreateSideButton("ANTI",113)
local MiscTab = CreateSideButton("MISC",149)
local OptimizeTab = CreateSideButton("TỐI ƯU",185)
local AllGameTab = CreateSideButton("ALL GAME",221)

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
            page.Position = UDim2.fromOffset(0, 0)

            -- các nút trượt vào lần lượt cho mượt
            local order = 0
            for _, child in ipairs(page:GetChildren()) do
                if child:IsA("TextButton") then
                    if child:GetAttribute("HomePos") == nil then
                        child:SetAttribute("HomePos", child.Position)
                    end
                    local home = child:GetAttribute("HomePos")
                    child.Position = home + UDim2.fromOffset(18, 0)
                    TweenService:Create(child, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, order * 0.035), {Position = home}):Play()
                    order += 1
                end
            end
        else
            page.Visible = false
            page.Position = UDim2.fromOffset(0, 0)
        end
    end

    for buttonName, button in pairs(SidebarButtons) do
        if buttonName == name then
            PlayTween(button, TAB_TWEEN, {BackgroundColor3 = Color3.fromRGB(100,86,245)})
            button.TextColor3 = Color3.new(1,1,1)
            local ind = button:FindFirstChild("Indicator")
            if ind then PlayTween(ind, TAB_TWEEN, {BackgroundTransparency = 0}) end
        else
            PlayTween(button, TAB_TWEEN, {BackgroundColor3 = Color3.fromRGB(22,26,48)})
            button.TextColor3 = Color3.fromRGB(170,178,212)
            local ind = button:FindFirstChild("Indicator")
            if ind then PlayTween(ind, TAB_TWEEN, {BackgroundTransparency = 1}) end
        end
    end
    task.delay(0.2, function() TabAnimating = false end)
end
MainTab.MouseButton1Click:Connect(function() OpenTab("MAIN") end)
AimTab.MouseButton1Click:Connect(function() OpenTab("AIM") end)
SpeedTab.MouseButton1Click:Connect(function() OpenTab("SPEED") end)
AntiTab.MouseButton1Click:Connect(function() OpenTab("ANTI") end)
MiscTab.MouseButton1Click:Connect(function() OpenTab("MISC") end)
OptimizeTab.MouseButton1Click:Connect(function() OpenTab("TỐI ƯU") end)
AllGameTab.MouseButton1Click:Connect(function() OpenTab("ALL GAME") end)

--==================================================
-- HELPERS
--==================================================

local function PageTitle(parent,text)
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1,-20,0,28)
	Label.Position = UDim2.fromOffset(10,7)
	Label.BackgroundTransparency = 1
	Label.Text = text
	Label.TextColor3 = Color3.new(1,1,1)
	Label.Font = Enum.Font.GothamBold
	Label.TextSize = 16
	local LabelGradient = Instance.new("UIGradient")
	LabelGradient.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(150,225,255))
	LabelGradient.Parent = Label
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = parent
	local Accent = Instance.new("Frame")
	Accent.Size = UDim2.fromOffset(56,3)
	Accent.Position = UDim2.fromOffset(10,34)
	Accent.BackgroundColor3 = Color3.new(1,1,1)
	Accent.BorderSizePixel = 0
	Accent.Parent = parent
	local AccentGradient = Instance.new("UIGradient")
	AccentGradient.Color = ColorSequence.new(Color3.fromRGB(0,225,255),Color3.fromRGB(160,90,255))
	AccentGradient.Parent = Accent
	local AccentCorner = Instance.new("UICorner")
	AccentCorner.CornerRadius = UDim.new(1,0)
	AccentCorner.Parent = Accent
	return Label
end

local function CreateButton(parent,text,y)
	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(1,-20,0,34)
	Button.Position = UDim2.fromOffset(10,y)
	Button.BackgroundColor3 = Color3.fromRGB(24,28,50)
	Button.Text = text
	Button.TextColor3 = Color3.new(1,1,1)
	Button.Font = Enum.Font.GothamBold
	Button.TextSize = 12
	Button.BorderSizePixel = 0
	Button.AutoButtonColor = false
	Button.Parent = parent

	local Corner = Instance.new("UICorner")
	Corner.CornerRadius = UDim.new(0,9)
	Corner.Parent = Button

	-- đổ bóng nhẹ từ trên xuống cho nút có chiều sâu
	local Gradient = Instance.new("UIGradient")
	Gradient.Color = ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(205,208,236))
	Gradient.Rotation = 90
	Gradient.Parent = Button

	local Stroke = Instance.new("UIStroke")
	Stroke.Color = Color3.fromRGB(88,88,165)
	Stroke.Transparency = 0.55
	Stroke.Thickness = 1
	Stroke.Parent = Button
	AddPressAnimation(Button)

	-- hover: viền sáng lên
	Button.MouseEnter:Connect(function()
		PlayTween(Stroke,TweenInfo.new(0.12),{Transparency = 0.1,Color = Color3.fromRGB(0,225,255)})
	end)
	Button.MouseLeave:Connect(function()
		PlayTween(Stroke,TweenInfo.new(0.18),{Transparency = 0.55,Color = Color3.fromRGB(88,88,165)})
	end)

	-- chấm trạng thái bên phải: xám = tắt, xanh = bật, đỏ = khoá
	local Dot = Instance.new("Frame")
	Dot.Name = "StateDot"
	Dot.AnchorPoint = Vector2.new(1,0.5)
	Dot.Size = UDim2.fromOffset(8,8)
	Dot.Position = UDim2.new(1,-14,0.5,0)
	Dot.BackgroundColor3 = Color3.fromRGB(95,100,140)
	Dot.BorderSizePixel = 0
	Dot.Parent = Button
	Instance.new("UICorner",Dot).CornerRadius = UDim.new(1,0)
	local DotStroke = Instance.new("UIStroke")
	DotStroke.Color = Color3.fromRGB(95,100,140)
	DotStroke.Transparency = 0.6
	DotStroke.Thickness = 3
	DotStroke.Parent = Dot

	-- màu nút đổi mượt theo trạng thái trong chữ: ": ON" = xanh, ": LOCK" = đỏ, còn lại = màu gốc
	local BaseColor = Button.BackgroundColor3
	local function Refresh()
		local t = Button.Text
		local on = t:find(": ON",1,true) ~= nil
		local locked = t:find(": LOCK",1,true) ~= nil
		local toggle = on or locked or t:find(": OFF",1,true) ~= nil
		local goal = on and Color3.fromRGB(14,150,112)
			or locked and Color3.fromRGB(190,48,72)
			or BaseColor
		local dotColor = on and Color3.fromRGB(52,255,176)
			or locked and Color3.fromRGB(255,86,110)
			or Color3.fromRGB(95,100,140)
		Dot.Visible = toggle
		local info = TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		PlayTween(Button,info,{
			BackgroundColor3 = goal,
			TextColor3 = on and Color3.fromRGB(225,255,245) or Color3.new(1,1,1)
		})
		PlayTween(Dot,info,{BackgroundColor3 = dotColor})
		PlayTween(DotStroke,info,{Color = dotColor})
	end
	Button:GetPropertyChangedSignal("Text"):Connect(Refresh)
	Refresh()

	return Button
end

--==================================================
-- MAIN PAGE
--==================================================

PageTitle(MainPage,"MAIN")

local ESPButton = CreateButton(MainPage,"ESP : OFF",45)

local FarmButton = CreateButton(MainPage,"AUTO MOVE : OFF",85)
local FarmSelect = CreateButton(MainPage,"FARM: Wood ▼",125)
local PowerButton = CreateButton(MainPage,"LƯỚT : OFF",165)

local PowerDistanceLabel = Instance.new("TextLabel")
PowerDistanceLabel.Size = UDim2.new(1,-20,0,20)
PowerDistanceLabel.Position = UDim2.fromOffset(10,205)
PowerDistanceLabel.BackgroundTransparency = 1
PowerDistanceLabel.Text = "LƯỚT DISTANCE: 10"
PowerDistanceLabel.TextColor3 = Color3.fromRGB(200,200,200)
PowerDistanceLabel.Font = Enum.Font.GothamBold
PowerDistanceLabel.TextSize = 10
PowerDistanceLabel.Parent = MainPage

local FarmTypes = {"Wood","Stone","Apple","Food","Player"}
local FarmIndex = 1

FarmSelect.MouseButton1Click:Connect(function()
	FarmIndex += 1
	if FarmIndex > #FarmTypes then FarmIndex = 1 end
	FARM_TYPE = FarmTypes[FarmIndex]
	FarmSelect.Text = "FARM: "..FARM_TYPE.." ▼"
end)

ESPButton.MouseButton1Click:Connect(function()
	ESP = not ESP
	ESPButton.Text = ESP and "ESP : ON" or "ESP : OFF"
end)

FarmButton.MouseButton1Click:Connect(function()
	AUTO_FARM = not AUTO_FARM
	FarmButton.Text = AUTO_FARM and "AUTO MOVE : ON" or "AUTO MOVE : OFF"
end)

local function SetPower(value)
	POWER = value
	PowerButton.Text = POWER and "LƯỚT : ON" or "LƯỚT : OFF"
end

PowerButton.MouseButton1Click:Connect(function()
	SetPower(not POWER)
end)



--==================================================
-- LƯỚT SLIDER
--==================================================

local PowerSlider = Instance.new("Frame")
PowerSlider.Size = UDim2.new(1,-20,0,14)
PowerSlider.Position = UDim2.fromOffset(10,230)
PowerSlider.BackgroundColor3 = Color3.fromRGB(32,46,66)
PowerSlider.BorderSizePixel = 0
PowerSlider.Active = true
PowerSlider.Parent = MainPage

local PSC = Instance.new("UICorner")
PSC.CornerRadius = UDim.new(0,7)
PSC.Parent = PowerSlider

local PowerKnob = Instance.new("Frame")
PowerKnob.Size = UDim2.fromOffset(14,14)
PowerKnob.Position = UDim2.new(0,-7,0,0)
PowerKnob.BackgroundColor3 = Color3.fromRGB(0,170,255)
PowerKnob.BorderSizePixel = 0
PowerKnob.Parent = PowerSlider

local PKC = Instance.new("UICorner")
PKC.CornerRadius = UDim.new(0,7)
PKC.Parent = PowerKnob

local powerDragging = false

local function SetPowerDistance(x)
	local left = PowerSlider.AbsolutePosition.X
	local width = PowerSlider.AbsoluteSize.X
	if width <= 0 then return end

	local scale = math.clamp((x-left)/width,0,1)
	POWER_DISTANCE = math.floor(10 + scale*20 + 0.5)
	PowerKnob.Position = UDim2.new(scale,-7,0,0)
	PowerDistanceLabel.Text = "LƯỚT DISTANCE: "..POWER_DISTANCE
end

PowerSlider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		powerDragging = true
		SetPowerDistance(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not powerDragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		SetPowerDistance(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		powerDragging = false
	end
end)

--==================================================
-- AIM PAGE
--==================================================

PageTitle(AimPage,"AIM")

local AIMButton = CreateButton(AimPage,"AIM : OFF",45)

local AIMInfo = Instance.new("TextLabel")
AIMInfo.Size = UDim2.new(1,-20,0,35)
AIMInfo.Position = UDim2.fromOffset(10,83)
AIMInfo.BackgroundTransparency = 1
AIMInfo.Text = "Aim người chơi gần nhất\nChỉ xoay ngang"
AIMInfo.TextColor3 = Color3.fromRGB(190,190,190)
AIMInfo.Font = Enum.Font.Gotham
AIMInfo.TextSize = 10
AIMInfo.TextXAlignment = Enum.TextXAlignment.Left
AIMInfo.Parent = AimPage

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
AIMSlider.BackgroundColor3 = Color3.fromRGB(32,46,66)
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

local AIMDragging = false

local function SetAIMDistance(x)
	local left = AIMSlider.AbsolutePosition.X
	local width = AIMSlider.AbsoluteSize.X
	if width <= 0 then return end

	local scale = math.clamp((x-left)/width,0,1)
	AIM_DISTANCE = math.floor(AIM_MIN_DISTANCE + (AIM_MAX_DISTANCE-AIM_MIN_DISTANCE)*scale + 0.5)
	AIMKnob.Position = UDim2.new(scale,-8,0,0)
	AIMDistanceLabel.Text = "AIM DISTANCE: "..AIM_DISTANCE
end

AIMSlider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		AIMDragging = true
		SetAIMDistance(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not AIMDragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		SetAIMDistance(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		AIMDragging = false
	end
end)

local function GetCharacterData(player)
	if not player or player == LP then return nil end

	local character = player.Character
	if not character or not character.Parent then return nil end

	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	if not root or not humanoid or humanoid.Health <= 0 then
		return nil
	end

	return character,root,humanoid
end

local function FindNearestPlayer()
	if not Root then return nil end

	local nearest
	local nearestDistance = AIM_DISTANCE

	for _,player in ipairs(Players:GetPlayers()) do
		if player ~= LP then
			local _,targetRoot,targetHumanoid = GetCharacterData(player)

			if targetRoot and targetHumanoid then
				local distance = (Root.Position-targetRoot.Position).Magnitude

				if distance <= nearestDistance then
					nearestDistance = distance
					nearest = player
				end
			end
		end
	end

	return nearest
end

AIMButton.MouseButton1Click:Connect(function()
	AIM = not AIM
	AIMButton.Text = AIM and "AIM : ON" or "AIM : OFF"

	if Humanoid then
		if AIM then
			AIM_AUTO_ROTATE_OLD = Humanoid.AutoRotate
			Humanoid.AutoRotate = false
		else
			Humanoid.AutoRotate = AIM_AUTO_ROTATE_OLD
		end
	end

	if not AIM then
		AIM_TARGET = nil
	end
end)

task.spawn(function()
	while Gui.Parent do
		AIM_TARGET = AIM and FindNearestPlayer() or nil
		task.wait(0.6)
	end
end)

RunService.RenderStepped:Connect(function()
	if not AIM or not Root or not Humanoid then return end

	Humanoid.AutoRotate = false

	local target = AIM_TARGET
	if not target then return end

	local _,targetRoot,targetHumanoid = GetCharacterData(target)

	if not targetRoot or not targetHumanoid then
		AIM_TARGET = nil
		return
	end

	local distance = (Root.Position-targetRoot.Position).Magnitude

	if distance > AIM_DISTANCE then
		AIM_TARGET = nil
		return
	end

	local targetPosition = Vector3.new(
		targetRoot.Position.X,
		Root.Position.Y,
		targetRoot.Position.Z
	)

	if (targetPosition-Root.Position).Magnitude > 0.05 then
		Root.CFrame = CFrame.lookAt(Root.Position,targetPosition)
	end
end)

--==================================================
-- SPEED PAGE
--==================================================

PageTitle(SpeedPage,"SPEED")

local SpeedButton = CreateButton(
	SpeedPage,
	"SPEED : OFF",
	45
)

local SpeedInfo = Instance.new("TextLabel")
SpeedInfo.Size = UDim2.new(1,-20,0,55)
SpeedInfo.Position = UDim2.fromOffset(10,85)
SpeedInfo.BackgroundTransparency = 1
SpeedInfo.Text =
	"Di chuyển liên tục về phía trước\n" ..
	"Khoảng cách mỗi bước: 1 - 10 studs\n" ..
	"Nút nhỏ sẽ xuất hiện khi SPEED bật"
SpeedInfo.TextColor3 = Color3.fromRGB(190,190,190)
SpeedInfo.Font = Enum.Font.Gotham
SpeedInfo.TextSize = 10
SpeedInfo.TextXAlignment = Enum.TextXAlignment.Left
SpeedInfo.TextYAlignment = Enum.TextYAlignment.Top
SpeedInfo.Parent = SpeedPage

local SpeedDistanceLabel = Instance.new("TextLabel")
SpeedDistanceLabel.Size = UDim2.new(1,-20,0,20)
SpeedDistanceLabel.Position = UDim2.fromOffset(10,150)
SpeedDistanceLabel.BackgroundTransparency = 1
SpeedDistanceLabel.Text = "SPEED DISTANCE: 2"
SpeedDistanceLabel.TextColor3 = Color3.fromRGB(210,210,210)
SpeedDistanceLabel.Font = Enum.Font.GothamBold
SpeedDistanceLabel.TextSize = 11
SpeedDistanceLabel.TextXAlignment = Enum.TextXAlignment.Left
SpeedDistanceLabel.Parent = SpeedPage

local SpeedSlider = Instance.new("Frame")
SpeedSlider.Size = UDim2.new(1,-20,0,16)
SpeedSlider.Position = UDim2.fromOffset(10,178)
SpeedSlider.BackgroundColor3 = Color3.fromRGB(32,46,66)
SpeedSlider.BorderSizePixel = 0
SpeedSlider.Active = true
SpeedSlider.Parent = SpeedPage

local SpeedSliderCorner = Instance.new("UICorner")
SpeedSliderCorner.CornerRadius = UDim.new(0,8)
SpeedSliderCorner.Parent = SpeedSlider

local SpeedKnob = Instance.new("Frame")
SpeedKnob.Size = UDim2.fromOffset(16,16)
SpeedKnob.Position = UDim2.new(
	(SPEED_DISTANCE-SPEED_MIN)/(SPEED_MAX-SPEED_MIN),
	-8,
	0,
	0
)
SpeedKnob.BackgroundColor3 = Color3.fromRGB(0,170,255)
SpeedKnob.BorderSizePixel = 0
SpeedKnob.Parent = SpeedSlider

local SpeedKnobCorner = Instance.new("UICorner")
SpeedKnobCorner.CornerRadius = UDim.new(0,8)
SpeedKnobCorner.Parent = SpeedKnob

local function SetSpeedDistance(x)
	local left = SpeedSlider.AbsolutePosition.X
	local width = SpeedSlider.AbsoluteSize.X

	if width <= 0 then return end

	local scale = math.clamp((x-left)/width,0,1)

	SPEED_DISTANCE = math.floor(
		SPEED_MIN +
		(SPEED_MAX-SPEED_MIN)*scale +
		0.5
	)

	local knobScale =
		(SPEED_DISTANCE-SPEED_MIN) /
		(SPEED_MAX-SPEED_MIN)

	SpeedKnob.Position = UDim2.new(
		knobScale,
		-8,
		0,
		0
	)

	SpeedDistanceLabel.Text =
		"SPEED DISTANCE: "..SPEED_DISTANCE
end

SpeedSlider.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		speedDragging = true
		SetSpeedDistance(input.Position.X)
	end
end)

UIS.InputChanged:Connect(function(input)
	if not speedDragging then return end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then

		SetSpeedDistance(input.Position.X)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		speedDragging = false
	end
end)

--==================================================
-- SPEED SMALL BUTTON
--==================================================

local SmallSpeed = Instance.new("TextButton")
SmallSpeed.Name = "SpeedSmallButton"
SmallSpeed.Size = UDim2.fromOffset(58,58)
SmallSpeed.Position = UDim2.new(0.5,-29,0.60,0)
SmallSpeed.BackgroundColor3 = Color3.new(1,1,1)
SmallSpeed.Text = "SPEED"
SmallSpeed.TextColor3 = Color3.new(1,1,1)
SmallSpeed.TextSize = 11
SmallSpeed.Font = Enum.Font.GothamBold
SmallSpeed.BorderSizePixel = 0
SmallSpeed.Active = true
SmallSpeed.Visible = false
SmallSpeed.ZIndex = 1000
SmallSpeed.Parent = Gui

local SmallSpeedCorner = Instance.new("UICorner")
SmallSpeedCorner.CornerRadius = UDim.new(0,14)
SmallSpeedCorner.Parent = SmallSpeed

local SmallSpeedStroke = Instance.new("UIStroke")
SmallSpeedStroke.Thickness = 2
SmallSpeedStroke.Color = Color3.fromRGB(190,240,255)
SmallSpeedStroke.Parent = SmallSpeed

do
local SmallSpeedGradient = Instance.new("UIGradient")
SmallSpeedGradient.Color = ColorSequence.new(Color3.fromRGB(0,215,255),Color3.fromRGB(150,90,255))
SmallSpeedGradient.Rotation = 45
SmallSpeedGradient.Parent = SmallSpeed
end

local function SetSpeed(value)
	SPEED = value

	SpeedButton.Text =
		SPEED and "SPEED : ON" or "SPEED : OFF"

	SmallSpeed.Visible = SPEED

	SmallSpeed.BackgroundColor3 = Color3.new(1,1,1)
end

SpeedButton.MouseButton1Click:Connect(function()
	SetSpeed(not SPEED)
end)

SmallSpeed.MouseButton1Click:Connect(function()
	if SmallSpeed:GetAttribute("Dragged") then return end
	SetSpeed(not SPEED)
end)

--==================================================
-- SPEED MOVEMENT
--==================================================

task.spawn(function()
	while Gui.Parent do
		if SPEED and Root and Root.Parent then
			local character = LP.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")

			if humanoid and humanoid.Health > 0 then
				local direction = Root.CFrame.LookVector
				local horizontal = Vector3.new(
					direction.X,
					0,
					direction.Z
				)

				if horizontal.Magnitude > 0.001 then
					horizontal = horizontal.Unit

					Root.CFrame =
						Root.CFrame +
						horizontal * SPEED_DISTANCE
				end
			end
		end

		task.wait(SPEED_INTERVAL)
	end
end)

--==================================================
-- RESOURCE FUNCTIONS
--==================================================

local function GetRoot(obj)
	if obj:IsA("BasePart") then
		return obj
	end

	if obj:IsA("Model") then
		return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart",true)
	end
end

local function GetType(obj)
	local n = obj.Name:lower()

	-- FIX: "log"/"ore" trước đây khớp nhầm "dialog", "core", "score", "store"...
	if n:find("wood") or n:find("tree") or n:find("%f[%a]log") then
		return "Wood"
	end

	if n:find("stone") or n:find("rock") or n:find("%f[%a]ore") then
		return "Stone"
	end

	if n:find("apple") then
		return "Apple"
	end

	if n:find("food") or n:find("meat") or n:find("berry") or n:find("fish") then
		return "Food"
	end
end

local function ScanResources()
	local NewCache = {
		Wood = {},
		Stone = {},
		Apple = {},
		Food = {}
	}

	-- FIX: bỏ qua nhân vật người chơi + folder anti-water, tránh trùng Model/Part, nhường frame để đỡ lag
	local characters = {}
	for _,p in ipairs(Players:GetPlayers()) do
		if p.Character then
			table.insert(characters,p.Character)
		end
	end

	local seen = {}
	local count = 0

	for _,obj in ipairs(workspace:GetDescendants()) do
		count += 1
		if count % 1500 == 0 then
			task.wait()
		end

		if (obj:IsA("BasePart") or obj:IsA("Model")) and obj.Parent then
			local skip = false

			for _,c in ipairs(characters) do
				if obj == c or obj:IsDescendantOf(c) then
					skip = true
					break
				end
			end

			if not skip and AntiWaterFolder and obj:IsDescendantOf(AntiWaterFolder) then
				skip = true
			end

			if not skip then
				local t = GetType(obj)
				local r = t and GetRoot(obj)

				if t and r and not seen[r] then
					seen[r] = true
					table.insert(NewCache[t],{
						Root = r,
						Type = t,
						Name = t
					})
				end
			end
		end
	end

	Cache = NewCache
end

--==================================================
-- PLAYER CACHE
--==================================================

local function ScanPlayers()
	if not Root then
		PlayersCache = {}
		return
	end

	local list = {}

	for _,p in ipairs(Players:GetPlayers()) do
		if p ~= LP then
			local c = p.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			local h = c and c:FindFirstChildOfClass("Humanoid")

			if r and h and h.Health > 0 then
				table.insert(list,{
					Player = p,
					Root = r,
					Type = "Player",
					Name = p.DisplayName,
					Distance = (Root.Position-r.Position).Magnitude
				})
			end
		end
	end

	table.sort(list,function(a,b)
		return a.Distance < b.Distance
	end)

	PlayersCache = {}

	for i = 1,math.min(MAX_PLAYER,#list) do
		PlayersCache[i] = list[i]
	end
end

--==================================================
-- FARM TARGET
--==================================================

local function GetFarmTarget()
	if not Root then return nil end

	if FARM_TYPE == "Player" then
		local best
		local bestDistance = math.huge

		for _,data in ipairs(PlayersCache) do
			if data.Root and data.Root.Parent then
				local d = (Root.Position-data.Root.Position).Magnitude

				if d < bestDistance then
					bestDistance = d
					best = data
				end
			end
		end

		return best
	end

	local best
	local bestDistance = math.huge

	for _,data in ipairs(Cache[FARM_TYPE] or {}) do
		if data.Root and data.Root.Parent then
			local d = (Root.Position-data.Root.Position).Magnitude

			if d < bestDistance then
				bestDistance = d
				best = data
			end
		end
	end

	return best
end

--==================================================
-- AUTO FARM LOOP
--==================================================

task.spawn(function()
	while Gui.Parent do
		if AUTO_FARM then
			if Humanoid and Humanoid.Parent and Root then
				-- FIX: không ghi đè WalkSpeed khi ANTI SLOW đang bật, và nhớ tốc độ gốc để trả lại khi tắt
				if FARM_BASE_SPEED == nil then
					FARM_BASE_SPEED = Humanoid.WalkSpeed
				end
				Humanoid.WalkSpeed = FARM_SPEED

				local target = GetFarmTarget()

				if target and target.Root then
					Humanoid:MoveTo(target.Root.Position)
				end
			end
		elseif FARM_BASE_SPEED ~= nil then
			if Humanoid and Humanoid.Parent then
				Humanoid.WalkSpeed = FARM_BASE_SPEED
			end
			FARM_BASE_SPEED = nil
		end

		task.wait(0.6)
	end
end)

--==================================================
-- LƯỚT USE
--==================================================

local function UsePower()
	if not POWER or POWER_COOLDOWN then
		return
	end

	local char = LP.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")

	if not root then
		return
	end

	POWER_COOLDOWN = true

	root.CFrame =
		root.CFrame +
		root.CFrame.LookVector * POWER_DISTANCE

	task.delay(2,function()
		POWER_COOLDOWN = false
	end)
end

--==================================================
-- POWER SMALL BUTTON
--==================================================

local SmallPower = Instance.new("TextButton")
SmallPower.Name = "PowerSmallButton"
SmallPower.Size = UDim2.fromOffset(52,52)
SmallPower.Position = UDim2.new(0.5,-26,0.72,0)
SmallPower.BackgroundColor3 = Color3.new(1,1,1)
SmallPower.Text = "⚡"
SmallPower.TextColor3 = Color3.new(1,1,1)
SmallPower.TextSize = 24
SmallPower.Font = Enum.Font.GothamBold
SmallPower.BorderSizePixel = 0
SmallPower.Active = true
SmallPower.Visible = false
SmallPower.ZIndex = 1000
SmallPower.Parent = Gui

local SPC = Instance.new("UICorner")
SPC.CornerRadius = UDim.new(0,13)
SPC.Parent = SmallPower

local SPS = Instance.new("UIStroke")
SPS.Thickness = 2
SPS.Color = Color3.fromRGB(255,215,240)
SPS.Parent = SmallPower

do
local SmallPowerGradient = Instance.new("UIGradient")
SmallPowerGradient.Color = ColorSequence.new(Color3.fromRGB(255,95,190),Color3.fromRGB(150,90,255))
SmallPowerGradient.Rotation = 45
SmallPowerGradient.Parent = SmallPower
end

SmallPower.MouseButton1Click:Connect(function()
	if SmallPower:GetAttribute("Dragged") then return end
	UsePower()
end)

--==================================================
-- LƯỚT LOCK
--==================================================

local PowerLockButton =
	CreateButton(
		MainPage,
		"🔓 LƯỚT POSITION: UNLOCK",
		310
	)

PowerLockButton.MouseButton1Click:Connect(function()
	POWER_LOCK = not POWER_LOCK

	if POWER_LOCK then
		PowerLockButton.Text = "🔒 LƯỚT POSITION: LOCK"
	else
		PowerLockButton.Text = "🔓 LƯỚT POSITION: UNLOCK"
	end
end)

task.spawn(function()
	while Gui.Parent do
		SmallPower.Visible = POWER
		task.wait(0.6)
	end
end)

--==================================================
-- ANTI PAGE
--==================================================

do
--==================================================
-- AUTO EAT (BETA)
--==================================================

local AutoEatButton = CreateButton(MainPage,"AUTO EAT (BETA) : OFF",270)

local function FindFoodTool()
	local containers = {Character,LP:FindFirstChildOfClass("Backpack")}

	for _,container in ipairs(containers) do
		if container then
			for _,obj in ipairs(container:GetChildren()) do
				if obj:IsA("Tool") then
					local name = obj.Name:lower()
					for _,key in ipairs(EAT.ToolNames) do
						if name:find(key,1,true) then
							return obj
						end
					end
				end
			end
		end
	end

	return nil
end

local function EatOnce()
	EAT.Last = os.clock()

	if not Character or not Humanoid or Humanoid.Health <= 0 then return end

	local food = FindFoodTool()
	if not food then return end

	-- chỉ cầm đồ ăn (không Activate, không cầm lại tool cũ)
	if food.Parent ~= Character then
		pcall(function() Humanoid:EquipTool(food) end)
	end
end

AutoEatButton.MouseButton1Click:Connect(function()
	EAT.Enabled = not EAT.Enabled
	AutoEatButton.Text = "AUTO EAT (BETA) : "..(EAT.Enabled and "ON" or "OFF")
end)

-- máu < 100 thì tự ăn, bỏ qua khi máu <= 1
task.spawn(function()
	while Gui.Parent do
		if EAT.Enabled and Humanoid and Humanoid.Parent
			and Humanoid.Health > EAT.MinHealth
			and Humanoid.Health < EAT.MaxHealth
			and os.clock()-EAT.Last >= EAT.Cooldown then
			EatOnce()
		end
		task.wait(0.6)
	end
end)

end

--==================================================
-- ANTI PAGE
--==================================================

PageTitle(AntiPage,"ANTI")

local AntiWaterV2Button = CreateButton(AntiPage,"ANTI WATER V2 : OFF",45)

do
--==================================================
-- MISC PAGE
--==================================================

PageTitle(MiscPage,"MISC")
local FullBrightButton = CreateButton(MiscPage,"FULL BRIGHTNESS : OFF",45)
local PlayerWarningButton = CreateButton(MiscPage,"PLAYER WARNING 200M : OFF",85)
local MiscInfo = Instance.new("TextLabel")
MiscInfo.Size = UDim2.new(1,-20,0,48)
MiscInfo.Position = UDim2.fromOffset(10,128)
MiscInfo.BackgroundTransparency = 1
MiscInfo.Text = "Cảnh báo khi người chơi khác ở trong phạm vi 200 studs."
MiscInfo.TextColor3 = Color3.fromRGB(180,180,180)
MiscInfo.Font = Enum.Font.Gotham
MiscInfo.TextSize = 10
MiscInfo.TextWrapped = true
MiscInfo.TextXAlignment = Enum.TextXAlignment.Left
MiscInfo.Parent = MiscPage

local function SetFullBrightness(enabled)
    MISC_FULL_BRIGHT = enabled
    if enabled then
        if not BrightnessBackup then
            BrightnessBackup = {
                Brightness = Lighting.Brightness,
                ClockTime = Lighting.ClockTime,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient
            }
        end
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(180,180,180)
        Lighting.OutdoorAmbient = Color3.fromRGB(180,180,180)
    elseif BrightnessBackup then
        for property,value in pairs(BrightnessBackup) do
            Lighting[property] = value
        end
        BrightnessBackup = nil
    end
    FullBrightButton.Text = "FULL BRIGHTNESS : "..(enabled and "ON" or "OFF")
end

FullBrightButton.MouseButton1Click:Connect(function()
    SetFullBrightness(not MISC_FULL_BRIGHT)
end)

PlayerWarningButton.MouseButton1Click:Connect(function()
    MISC_PLAYER_WARNING = not MISC_PLAYER_WARNING
    PlayerWarningButton.Text = "PLAYER WARNING 200M : "..(MISC_PLAYER_WARNING and "ON" or "OFF")
    if not MISC_PLAYER_WARNING then
        if PlayerWarningGui then PlayerWarningGui.Enabled = false end
    elseif PlayerWarningGui then
        PlayerWarningGui.Enabled = true
    end
end)

PlayerWarningGui = Instance.new("ScreenGui")
PlayerWarningGui.Name = "TribePlayerWarning"
PlayerWarningGui.ResetOnSpawn = false
PlayerWarningGui.Enabled = false
PlayerWarningGui.Parent = PG
PlayerWarningLabel = Instance.new("TextLabel")
PlayerWarningLabel.AnchorPoint = Vector2.new(0.5,0)
PlayerWarningLabel.Position = UDim2.new(0.5,0,0,45)
PlayerWarningLabel.Size = UDim2.fromOffset(280,34)
PlayerWarningLabel.BackgroundColor3 = Color3.fromRGB(38,12,24)
PlayerWarningLabel.BackgroundTransparency = 0.08
PlayerWarningLabel.TextColor3 = Color3.fromRGB(255,130,145)
PlayerWarningLabel.Font = Enum.Font.GothamBold
PlayerWarningLabel.TextSize = 12
PlayerWarningLabel.Text = ""
PlayerWarningLabel.Parent = PlayerWarningGui
Instance.new("UICorner",PlayerWarningLabel).CornerRadius = UDim.new(0,10)
do
local PlayerWarningStroke = Instance.new("UIStroke")
PlayerWarningStroke.Color = Color3.fromRGB(255,80,105)
PlayerWarningStroke.Thickness = 1.6
PlayerWarningStroke.Transparency = 0.15
PlayerWarningStroke.Parent = PlayerWarningLabel
end

task.spawn(function()
    while Gui.Parent do
        if MISC_PLAYER_WARNING and Root and Root.Parent then
            local nearest,nearestDistance = nil,PLAYER_WARNING_DISTANCE + 0.001
            for _,player in ipairs(Players:GetPlayers()) do
                if player ~= LP and player.Character then
                    local otherRoot = player.Character:FindFirstChild("HumanoidRootPart")
                    local otherHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    if otherRoot and otherHumanoid and otherHumanoid.Health > 0 then
                        local distance = (Root.Position-otherRoot.Position).Magnitude
                        if distance <= PLAYER_WARNING_DISTANCE and distance < nearestDistance then
                            nearest,nearestDistance = player,distance
                        end
                    end
                end
            end
            if nearest then
                PlayerWarningGui.Enabled = true
                PlayerWarningLabel.Text = "⚠ PLAYER NEARBY: "..nearest.Name.." ("..math.floor(nearestDistance).." studs)"
            else
                PlayerWarningGui.Enabled = false
            end
        else
            PlayerWarningGui.Enabled = false
        end
        task.wait(0.6)
    end
end)

end


--==================================================
-- MOBILE CAMERA (camera tự do, xoay bằng cảm ứng)
--==================================================

pcall(function() RunService:UnbindFromRenderStep("TribeMobileCamera") end)

local CAM_ENABLED = false
local CAM_DISTANCE = 12
local CAM_MIN = 3
local CAM_MAX = 60
local CAM_YAW = 0
local CAM_PITCH = math.rad(-15)
local CAM_SENS = 0.012
local CAM_ZOOM_SENS = 0.025
local CAM_FOCUS = Vector3.zero
local CAM_DEFAULT = nil
local CAM_CUSTOM = nil
local CamTouches = {}
local CamPinchPrev = nil

local MobileCamButton = CreateButton(MiscPage,"MOBILE CAMERA : OFF",185)
local MobileCamInfo = Instance.new("TextLabel")
MobileCamInfo.Size = UDim2.new(1,-20,0,60)
MobileCamInfo.Position = UDim2.fromOffset(10,225)
MobileCamInfo.BackgroundTransparency = 1
MobileCamInfo.Text = "Bật: camera bám theo nhân vật liên tục.\nVuốt 1 ngón để xoay, chụm 2 ngón để zoom.\nTắt: trả về camera mặc định."
MobileCamInfo.TextColor3 = Color3.fromRGB(180,180,180)
MobileCamInfo.Font = Enum.Font.Gotham
MobileCamInfo.TextSize = 10
MobileCamInfo.TextWrapped = true
MobileCamInfo.TextXAlignment = Enum.TextXAlignment.Left
MobileCamInfo.TextYAlignment = Enum.TextYAlignment.Top
MobileCamInfo.Parent = MiscPage

local function CamInsideGui(position)
	for _,guiName in ipairs({"Main","ShowButton","SpeedSmallButton","PowerSmallButton"}) do
		local obj = Gui:FindFirstChild(guiName)
		if obj and obj.Visible then
			local pos = obj.AbsolutePosition
			local size = obj.AbsoluteSize
			if position.X >= pos.X and position.X <= pos.X+size.X
				and position.Y >= pos.Y and position.Y <= pos.Y+size.Y then
				return true
			end
		end
	end
	return false
end

local function CamActiveTouches()
	local list = {}
	for _,data in pairs(CamTouches) do
		table.insert(list,data)
	end
	return list
end

UIS.TouchStarted:Connect(function(input,processed)
	if not CAM_ENABLED or processed then return end
	if CamInsideGui(input.Position) then return end

	CamTouches[input] = {Position = input.Position}

	local active = CamActiveTouches()
	if #active >= 2 then
		CamPinchPrev = (active[1].Position-active[2].Position).Magnitude
	end
end)

UIS.TouchMoved:Connect(function(input)
	if not CAM_ENABLED then return end

	local data = CamTouches[input]
	if not data then return end

	local oldPosition = data.Position
	local newPosition = input.Position
	data.Position = newPosition

	local active = CamActiveTouches()

	if #active >= 2 then
		local newDistance = (active[1].Position-active[2].Position).Magnitude
		if CamPinchPrev then
			CAM_DISTANCE = math.clamp(
				CAM_DISTANCE-(newDistance-CamPinchPrev)*CAM_ZOOM_SENS,
				CAM_MIN,
				CAM_MAX
			)
		end
		CamPinchPrev = newDistance
		return
	end

	if #active == 1 then
		local delta = newPosition-oldPosition
		CAM_YAW = CAM_YAW-delta.X*CAM_SENS
		CAM_PITCH = math.clamp(CAM_PITCH-delta.Y*CAM_SENS,math.rad(-85),math.rad(85))
	end
end)

UIS.TouchEnded:Connect(function(input)
	CamTouches[input] = nil
	CamPinchPrev = nil
end)

local function SetMobileCamera(enabled)
	CAM_ENABLED = enabled
	MobileCamButton.Text = "MOBILE CAMERA : "..(enabled and "ON" or "OFF")
	table.clear(CamTouches)
	CamPinchPrev = nil

	if enabled then
		CAM_DEFAULT = workspace.CurrentCamera
		if Root and Root.Parent then
			CAM_FOCUS = Root.Position+Vector3.new(0,2,0)
		elseif CAM_DEFAULT then
			CAM_FOCUS = CAM_DEFAULT.Focus.Position
		end

		CAM_CUSTOM = Instance.new("Camera")
		CAM_CUSTOM.Name = "TribeMobileCamera"
		CAM_CUSTOM.FieldOfView = CAM_DEFAULT and CAM_DEFAULT.FieldOfView or 70
		CAM_CUSTOM.CameraType = Enum.CameraType.Scriptable
		CAM_CUSTOM.Parent = workspace
		workspace.CurrentCamera = CAM_CUSTOM

		RunService:BindToRenderStep("TribeMobileCamera",Enum.RenderPriority.Camera.Value+1,function()
			-- cập nhật liên tục: camera luôn bám theo nhân vật (kể cả sau khi hồi sinh)
			local currentRoot = Root
			if currentRoot and currentRoot.Parent then
				CAM_FOCUS = currentRoot.Position+Vector3.new(0,2,0)
			end

			local rotation = CFrame.fromOrientation(CAM_PITCH,CAM_YAW,0)
			local offset = rotation:VectorToWorldSpace(Vector3.new(0,0,CAM_DISTANCE))
			CAM_CUSTOM.CFrame = CFrame.lookAt(CAM_FOCUS+offset,CAM_FOCUS)
		end)
	else
		pcall(function() RunService:UnbindFromRenderStep("TribeMobileCamera") end)

		-- FIX: bản gốc gán CurrentCamera = chính nó nên không trả camera cũ về
		if CAM_DEFAULT and CAM_DEFAULT.Parent then
			workspace.CurrentCamera = CAM_DEFAULT
			CAM_DEFAULT.CameraType = Enum.CameraType.Custom
			if Humanoid and Humanoid.Parent then
				CAM_DEFAULT.CameraSubject = Humanoid
			end
		end

		if CAM_CUSTOM then
			CAM_CUSTOM:Destroy()
			CAM_CUSTOM = nil
		end
	end
end

MobileCamButton.MouseButton1Click:Connect(function()
	SetMobileCamera(not CAM_ENABLED)
end)

do
--==================================================
-- OPTIMIZE PAGE
--==================================================

local OPTIMIZE_ENABLED = false
local OptimizeSaved = setmetatable({},{__mode = "k"}) -- FIX: weak keys, tránh giữ instance đã bị xoá gây rò bộ nhớ
local OptimizeConnections = {}

PageTitle(OptimizePage,"TỐI ƯU")
local OptimizeButton = CreateButton(OptimizePage,"TỐI ƯU SCRIPT : OFF",45)
local OptimizeInfo = Instance.new("TextLabel")
OptimizeInfo.Size = UDim2.new(1,-20,0,66)
OptimizeInfo.Position = UDim2.fromOffset(10,88)
OptimizeInfo.BackgroundTransparency = 1
OptimizeInfo.Text = "Giảm hiệu ứng hình ảnh và bóng đổ cục bộ để hỗ trợ FPS. Có thể bật/tắt và khôi phục trạng thái ban đầu."
OptimizeInfo.TextColor3 = Color3.fromRGB(180,180,180)
OptimizeInfo.Font = Enum.Font.Gotham
OptimizeInfo.TextSize = 10
OptimizeInfo.TextWrapped = true
OptimizeInfo.TextXAlignment = Enum.TextXAlignment.Left
OptimizeInfo.TextYAlignment = Enum.TextYAlignment.Top
OptimizeInfo.Parent = OptimizePage

local function ApplyLocalOptimization(instance)
    if not OPTIMIZE_ENABLED or not instance or not instance.Parent then return end

    local ok, property, oldValue = pcall(function()
        if instance:IsA("ParticleEmitter") or instance:IsA("Trail") or instance:IsA("Beam")
            or instance:IsA("Smoke") or instance:IsA("Fire") or instance:IsA("Sparkles") then
            return "Enabled", instance.Enabled
        elseif instance:IsA("PostEffect") then
            return "Enabled", instance.Enabled
        elseif instance:IsA("BasePart") then
            return "CastShadow", instance.CastShadow
        end
        return nil, nil
    end)

    if ok and property then
        if OptimizeSaved[instance] == nil then
            OptimizeSaved[instance] = {property = property, value = oldValue}
        end
        pcall(function() instance[property] = false end)
    end
end

local function SetOptimize(enabled)
    OPTIMIZE_ENABLED = enabled
    if enabled then
        local count = 0
        for _, instance in ipairs(workspace:GetDescendants()) do
            ApplyLocalOptimization(instance)
            count += 1
            if count % 2000 == 0 then
                task.wait() -- nhường frame, tránh đơ khi map lớn
                if not OPTIMIZE_ENABLED then return end
            end
        end
        for _, instance in ipairs(Lighting:GetDescendants()) do
            ApplyLocalOptimization(instance)
        end
        if not OptimizeConnections.WorkspaceAdded then
            OptimizeConnections.WorkspaceAdded = workspace.DescendantAdded:Connect(ApplyLocalOptimization)
            OptimizeConnections.LightingAdded = Lighting.DescendantAdded:Connect(ApplyLocalOptimization)
        end
    else
        if OptimizeConnections.WorkspaceAdded then
            OptimizeConnections.WorkspaceAdded:Disconnect()
            OptimizeConnections.WorkspaceAdded = nil
        end
        if OptimizeConnections.LightingAdded then
            OptimizeConnections.LightingAdded:Disconnect()
            OptimizeConnections.LightingAdded = nil
        end
        for instance, saved in pairs(OptimizeSaved) do
            if instance and instance.Parent then
                pcall(function() instance[saved.property] = saved.value end)
            end
        end
        table.clear(OptimizeSaved)
    end

    OptimizeButton.Text = "TỐI ƯU SCRIPT : " .. (enabled and "ON" or "OFF")
end

OptimizeButton.MouseButton1Click:Connect(function()
    SetOptimize(not OPTIMIZE_ENABLED)
end)

end

do
--==================================================
-- ANTI WATER V2 (LOCAL RIVER REPLACEMENT)
--==================================================

local RiverAddedConnection = nil

local function EnsureAntiWaterFolder()
	if AntiWaterFolder and AntiWaterFolder.Parent then
		return AntiWaterFolder
	end

	AntiWaterFolder = workspace:FindFirstChild(ANTI_WATER_FOLDER_NAME)
	if not AntiWaterFolder then
		AntiWaterFolder = Instance.new("Folder")
		AntiWaterFolder.Name = ANTI_WATER_FOLDER_NAME
		AntiWaterFolder.Parent = workspace
	end
	return AntiWaterFolder
end

local function RestoreAntiWaterV2()
	for original, info in pairs(AntiWaterCache) do
		if original and original.Parent and original:IsA("BasePart") then
			original.LocalTransparencyModifier = info.OriginalTransparency
			original.CanCollide = info.OriginalCanCollide
		end
		if info.Replacement and info.Replacement.Parent then
			info.Replacement:Destroy()
		end
	end
	table.clear(AntiWaterCache)

	if AntiWaterFolder and AntiWaterFolder.Parent then
		AntiWaterFolder:Destroy()
	end
	AntiWaterFolder = nil
end

local function CreateRiverReplacement(original)
	if not original or not original:IsA("BasePart") then return end

	local cached = AntiWaterCache[original]
	if cached and cached.Replacement and cached.Replacement.Parent then
		local replacement = cached.Replacement
		replacement.Size = original.Size
		replacement.CFrame = original.CFrame
		replacement.Color = original.Color
		original.LocalTransparencyModifier = 1
		original.CanCollide = false
		return
	end

	local replacement = Instance.new("Part")
	replacement.Name = "AntiWaterPart"
	replacement.Size = original.Size
	replacement.CFrame = original.CFrame
	replacement.Color = original.Color
	replacement.Material = Enum.Material.Plastic
	replacement.Transparency = 0
	replacement.Anchored = true
	replacement.CanCollide = true
	replacement.CastShadow = false
	replacement.TopSurface = Enum.SurfaceType.Smooth
	replacement.BottomSurface = Enum.SurfaceType.Smooth
	replacement.Parent = EnsureAntiWaterFolder()

	AntiWaterCache[original] = {
		OriginalTransparency = original.LocalTransparencyModifier,
		OriginalCanCollide = original.CanCollide,
		Replacement = replacement
	}
	original.LocalTransparencyModifier = 1
	original.CanCollide = false -- như bản beta: river gốc không còn va chạm
end

local function ScanRiverParts()
	if not ANTI_WATER_V2 then return end
	local found = {}

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name:lower() == "river" then
			found[obj] = true
			CreateRiverReplacement(obj)
		end
	end

	for original, info in pairs(AntiWaterCache) do
		if not original or not original.Parent or not found[original] then
			if original and original.Parent and original:IsA("BasePart") then
				original.LocalTransparencyModifier = info.OriginalTransparency
				original.CanCollide = info.OriginalCanCollide
			end
			if info.Replacement and info.Replacement.Parent then
				info.Replacement:Destroy()
			end
			AntiWaterCache[original] = nil
		end
	end
end

AntiWaterV2Button.MouseButton1Click:Connect(function()
	ANTI_WATER_V2 = not ANTI_WATER_V2
	AntiWaterV2Button.Text = ANTI_WATER_V2 and "ANTI WATER V2 : ON" or "ANTI WATER V2 : OFF"

	if ANTI_WATER_V2 then
		ScanRiverParts()

		-- như bản beta: river mới xuất hiện sẽ được thay ngay
		if not RiverAddedConnection then
			RiverAddedConnection = workspace.DescendantAdded:Connect(function(obj)
				if not ANTI_WATER_V2 then return end
				if obj:IsA("BasePart") and obj.Name:lower() == "river" then
					task.wait(0.6)
					if obj.Parent then
						CreateRiverReplacement(obj)
					end
				end
			end)
		end
	else
		if RiverAddedConnection then
			RiverAddedConnection:Disconnect()
			RiverAddedConnection = nil
		end
		RestoreAntiWaterV2()
	end
end)

-- Initial state and periodic scan.
if ANTI_WATER_V2 then
	task.defer(ScanRiverParts)
end

task.spawn(function()
	while Gui.Parent do
		if ANTI_WATER_V2 then
			ScanRiverParts()
		end
		task.wait(ANTI_WATER_SCAN_INTERVAL)
	end
end)

end

do
--==================================================
-- ESP
--==================================================

local Pool = {}

local function MakeESP()
	local Line = Instance.new("Frame")
	Line.Size = UDim2.fromOffset(0,2)
	Line.AnchorPoint = Vector2.new(0.5,0.5)
	Line.BackgroundColor3 = Color3.new(1,1,1)
	Line.BorderSizePixel = 0
	Line.Visible = false
	Line.ZIndex = 20
	Line.Parent = Gui

	local Text = Instance.new("TextLabel")
	Text.Size = UDim2.fromOffset(170,35)
	Text.AnchorPoint = Vector2.new(0.5,0.5)
	Text.BackgroundTransparency = 1
	Text.TextColor3 = Color3.new(1,1,1)
	Text.TextStrokeTransparency = 0
	Text.Font = Enum.Font.GothamBold
	Text.TextSize = 13
	Text.Visible = false
	Text.ZIndex = 21
	Text.Parent = Gui

	return {
		Line = Line,
		Text = Text
	}
end

local TOTAL = MAX_PLAYER + MAX_RESOURCE*4

for i = 1,TOTAL do
	Pool[i] = MakeESP()
end

local function ESPColor(t)
	if t == "Player" then
		return Color3.fromRGB(0,255,0)
	elseif t == "Wood" then
		return Color3.fromRGB(170,100,40)
	elseif t == "Stone" then
		return Color3.fromRGB(200,200,200)
	elseif t == "Apple" then
		return Color3.fromRGB(255,40,40)
	elseif t == "Food" then
		return Color3.fromRGB(255,180,0)
	end

	return Color3.new(1,1,1)
end

local espHidden = true

local function HideESP()
	if espHidden then return end
	espHidden = true

	for _,e in ipairs(Pool) do
		e.Line.Visible = false
		e.Text.Visible = false
	end
end

-- chọn MAX_RESOURCE mục gần nhất mà không cần sort cả danh sách
local function PickNearest(list,limit,out)
	local best = {}

	for _,d in ipairs(list) do
		local r = d.Root

		if r and r.Parent then
			local dist = (Root.Position-r.Position).Magnitude
			d.Distance = dist

			local n = #best
			if n < limit or dist < best[n].Distance then
				local i = n
				if n < limit then
					best[n+1] = d
					i = n+1
				else
					best[n] = d
					i = n
				end
				while i > 1 and best[i-1].Distance > best[i].Distance do
					best[i-1],best[i] = best[i],best[i-1]
					i -= 1
				end
			end
		end
	end

	for _,d in ipairs(best) do
		table.insert(out,d)
	end
end

local espTargets = {}
local espLastBuild = 0
local ESP_BUILD_INTERVAL = 0.2

RunService.RenderStepped:Connect(function()
	if not ESP then
		HideESP()
		return
	end

	local cam = workspace.CurrentCamera

	if not cam or not Root then
		HideESP()
		return
	end

	espHidden = false

	-- chỉ dựng lại danh sách mục tiêu 5 lần/giây thay vì mỗi frame
	local now = os.clock()
	if now-espLastBuild >= ESP_BUILD_INTERVAL then
		espLastBuild = now
		espTargets = {}

		for _,d in ipairs(PlayersCache) do
			if d.Root and d.Root.Parent then
				d.Distance = (Root.Position-d.Root.Position).Magnitude
				table.insert(espTargets,d)
			end
		end

		for _,list in pairs(Cache) do
			PickNearest(list,MAX_RESOURCE,espTargets)
		end
	end

	local viewport = cam.ViewportSize
	local center = Vector2.new(viewport.X/2,viewport.Y/2)

	for i = 1,TOTAL do
		local e = Pool[i]
		local d = espTargets[i]

		if not d or not d.Root or not d.Root.Parent then
			if e.Line.Visible then e.Line.Visible = false end
			if e.Text.Visible then e.Text.Visible = false end
			continue
		end

		local pos = cam:WorldToViewportPoint(d.Root.Position)

		if pos.Z <= 0 then
			if e.Line.Visible then e.Line.Visible = false end
			if e.Text.Visible then e.Text.Visible = false end
			continue
		end

		local target = Vector2.new(pos.X,pos.Y)
		local diff = target-center
		local len = diff.Magnitude

		if len > 1 then
			e.Line.Position = UDim2.fromOffset((center.X+target.X)/2,(center.Y+target.Y)/2)
			e.Line.Size = UDim2.fromOffset(len,2)
			e.Line.Rotation = math.deg(math.atan2(diff.Y,diff.X))

			if e.Type ~= d.Type then
				e.Type = d.Type
				local color = ESPColor(d.Type)
				e.Line.BackgroundColor3 = color
				e.Text.TextColor3 = color
			end

			if not e.Line.Visible then e.Line.Visible = true end
		end

		e.Text.Position = UDim2.fromOffset(
			math.clamp(target.X,45,viewport.X-45),
			math.clamp(target.Y-25,20,viewport.Y-20)
		)

		local label = d.Name.."\n"..math.floor(d.Distance or 0).." m"
		if e.Label ~= label then
			e.Label = label
			e.Text.Text = label
		end

		if not e.Text.Visible then e.Text.Visible = true end
	end
end)

end

--==================================================
-- RESOURCE SCANNER
--==================================================

task.spawn(function()
	while Gui.Parent do
		-- chỉ quét khi ESP hoặc AUTO MOVE đang dùng cache
		if ESP or AUTO_FARM then
			ScanResources()
			task.wait(RESOURCE_DELAY)
		else
			task.wait(0.3)
		end
	end
end)

--==================================================
-- PLAYER SCANNER
--==================================================

task.spawn(function()
	while Gui.Parent do
		if ESP or AUTO_FARM then
			ScanPlayers()
			task.wait(PLAYER_DELAY)
		else
			task.wait(0.3)
		end
	end
end)

--==================================================
-- HIDE / SHOW
--==================================================

local Show = Instance.new("TextButton")
Show.Name = "ShowButton"
Show.Size = UDim2.fromOffset(48,48)
Show.Position = UDim2.new(0.5,-24,0.3,0)
Show.BackgroundColor3 = Color3.new(1,1,1)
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
ShowStroke.Color = Color3.fromRGB(190,240,255)
ShowStroke.Thickness = 2
ShowStroke.Parent = Show
do
local ShowGradient = Instance.new("UIGradient")
ShowGradient.Color = ColorSequence.new(Color3.fromRGB(0,215,255),Color3.fromRGB(150,90,255))
ShowGradient.Rotation = 45
ShowGradient.Parent = Show
end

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
    if Show:GetAttribute("Dragged") then return end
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

local function Drag(frame, headerHeight)
	local active = false
	local start
	local position

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			-- FIX: chỉ cho kéo menu từ thanh tiêu đề (trước đây kéo slider cũng làm cả menu di chuyển)
			if headerHeight and (input.Position.Y - frame.AbsolutePosition.Y) > headerHeight then
				return
			end

			active = true
			start = input.Position
			position = frame.Position
			frame:SetAttribute("Dragged", false)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not active then return end

		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local delta = input.Position-start

		-- ngưỡng kéo: di chuyển < 8px vẫn tính là bấm
		if not frame:GetAttribute("Dragged") then
			if delta.Magnitude < 8 then return end
			frame:SetAttribute("Dragged", true)
		end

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

--==================================================
-- LƯỚT DRAG WITH LOCK
--==================================================

local function DragPowerButton(frame)
	local active = false
	local start
	local position

	frame.InputBegan:Connect(function(input)
		if POWER_LOCK then return end

		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then

			active = true
			start = input.Position
			position = frame.Position
			frame:SetAttribute("Dragged", false)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not active then return end

		if POWER_LOCK then
			active = false
			return
		end

		if input.UserInputType ~= Enum.UserInputType.MouseMovement
			and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end

		local delta = input.Position-start

		if not frame:GetAttribute("Dragged") then
			if delta.Magnitude < 8 then return end
			frame:SetAttribute("Dragged", true)
		end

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

--==================================================
-- DRAG OBJECTS
--==================================================

Drag(Main, 40)
Drag(Show)
Drag(SmallSpeed)
DragPowerButton(SmallPower)

--==================================================
-- INITIALIZE
--==================================================

-- núm kéo slider: thêm viền trắng cho nổi bật
for _,knob in ipairs({PowerKnob,AIMKnob,SpeedKnob}) do
	local ks = Instance.new("UIStroke")
	ks.Color = Color3.new(1,1,1)
	ks.Thickness = 1.5
	ks.Transparency = 0.2
	ks.Parent = knob
	knob.ZIndex = 3

	-- thanh màu chạy theo núm kéo
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(0,0,1,0)
	fill.BackgroundColor3 = Color3.fromRGB(0,150,230)
	fill.BorderSizePixel = 0
	fill.ZIndex = 2
	fill.Parent = knob.Parent

	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0,8)
	fc.Parent = fill

	local fg = Instance.new("UIGradient")
	fg.Color = ColorSequence.new(Color3.fromRGB(0,120,200),Color3.fromRGB(70,220,255))
	fg.Parent = fill

	local function sync()
		fill.Size = UDim2.new(math.clamp(knob.Position.X.Scale,0,1),0,1,0)
	end
	knob:GetPropertyChangedSignal("Position"):Connect(sync)
	sync()
end

OpenTab("MAIN")
MainScale.Scale = 0.88
PlayTween(MainScale, OPEN_TWEEN, {Scale = 1})

AIM_DISTANCE = 60
AIMDistanceLabel.Text = "AIM DISTANCE: 60"
AIMKnob.Position = UDim2.new(1,-8,0,0)

POWER_DISTANCE = 10
PowerDistanceLabel.Text = "LƯỚT DISTANCE: 10"
PowerKnob.Position = UDim2.new(0,-7,0,0)

SPEED_DISTANCE = 2
SpeedDistanceLabel.Text = "SPEED DISTANCE: 2"
SpeedKnob.Position = UDim2.new(
	(SPEED_DISTANCE-SPEED_MIN)/(SPEED_MAX-SPEED_MIN),
	-8,
	0,
	0
)


--==================================================
-- GIAO DIỆN: BEAUTY PASS (viền chạy màu, glow, slider fill, hover)
--==================================================

do
	-- viền menu chuyển màu chạy vòng quanh
	local flow = Instance.new("UIGradient")
	flow.Name = "Flow"
	flow.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0,Color3.fromRGB(0,225,255)),
		ColorSequenceKeypoint.new(0.35,Color3.fromRGB(140,90,255)),
		ColorSequenceKeypoint.new(0.7,Color3.fromRGB(255,90,180)),
		ColorSequenceKeypoint.new(1,Color3.fromRGB(0,225,255))
	})
	flow.Parent = MainStroke

	local flowConn
	flowConn = RunService.RenderStepped:Connect(function(dt)
		if not Gui.Parent then
			flowConn:Disconnect()
			return
		end
		if Main.Visible then
			flow.Rotation = (flow.Rotation + dt*55) % 360
		end
	end)

	-- ánh sáng toả (glow) quanh menu
	for i,cfg in ipairs({{2,8,0.82},{2,20,0.93}}) do
		local ring = Instance.new("Frame")
		ring.Name = "Glow"..i
		ring.BackgroundTransparency = 1
		ring.Active = false
		ring.Size = UDim2.new(1,cfg[1]*2,1,cfg[1]*2)
		ring.Position = UDim2.fromOffset(-cfg[1],-cfg[1])
		ring.Parent = Main
		Instance.new("UICorner",ring).CornerRadius = UDim.new(0,15+cfg[1])
		local rs = Instance.new("UIStroke")
		rs.Thickness = cfg[2]
		rs.Color = Color3.fromRGB(120,90,255)
		rs.Transparency = cfg[3]
		rs.Parent = ring
	end

	-- slider: thanh fill gradient + núm trắng viền sáng
	local function StyleSlider(slider,knob)
		slider.BackgroundColor3 = Color3.fromRGB(26,29,52)
		local ss = Instance.new("UIStroke")
		ss.Color = Color3.fromRGB(85,85,160)
		ss.Transparency = 0.5
		ss.Parent = slider

		local fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BackgroundColor3 = Color3.new(1,1,1)
		fill.BorderSizePixel = 0
		fill.Size = UDim2.new(0,0,1,0)
		fill.ZIndex = 1
		fill.Parent = slider
		Instance.new("UICorner",fill).CornerRadius = UDim.new(0,7)
		local fg = Instance.new("UIGradient")
		fg.Color = ColorSequence.new(Color3.fromRGB(0,225,255),Color3.fromRGB(150,90,255))
		fg.Parent = fill

		knob.ZIndex = 2
		knob.BackgroundColor3 = Color3.new(1,1,1)
		local ks = Instance.new("UIStroke")
		ks.Color = Color3.fromRGB(0,225,255)
		ks.Thickness = 2
		ks.Parent = knob

		local function update()
			fill.Size = UDim2.new(math.clamp(knob.Position.X.Scale,0,1),0,1,0)
		end
		knob:GetPropertyChangedSignal("Position"):Connect(update)
		update()
	end

	StyleSlider(PowerSlider,PowerKnob)
	StyleSlider(AIMSlider,AIMKnob)
	StyleSlider(SpeedSlider,SpeedKnob)

	-- chữ phụ (nhãn, mô tả) dịu mắt hơn
	for _,page in pairs(Pages) do
		for _,o in ipairs(page:GetChildren()) do
			if o:IsA("TextLabel") and o.TextSize <= 11 then
				o.TextColor3 = Color3.fromRGB(178,186,224)
			end
		end
	end

	-- hover cho tab bên trái
	for name,btn in pairs(SidebarButtons) do
		btn.MouseEnter:Connect(function()
			if CurrentTab ~= name then
				PlayTween(btn,TweenInfo.new(0.12),{BackgroundColor3 = Color3.fromRGB(34,38,70)})
			end
		end)
		btn.MouseLeave:Connect(function()
			if CurrentTab ~= name then
				PlayTween(btn,TweenInfo.new(0.16),{BackgroundColor3 = Color3.fromRGB(22,26,48)})
			end
		end)
	end
end

--==================================================
-- FOG: lớp sương mờ nhẹ phủ lên màn hình (bật/tắt ở tab MISC)
--==================================================

do
	local FOG_ON = true   -- cho phép fog khi mở menu
	local fogShown = false

	local oldBlur = Lighting:FindFirstChild("TribeFogBlur")
	if oldBlur then oldBlur:Destroy() end

	local blur = Instance.new("BlurEffect")
	blur.Name = "TribeFogBlur"
	blur.Size = 0
	blur.Parent = Lighting

	-- nằm dưới menu (ZIndex 0) và không chặn thao tác
	local fog = Instance.new("Frame")
	fog.Name = "FogOverlay"
	fog.Size = UDim2.fromScale(1,1)
	fog.BackgroundColor3 = Color3.fromRGB(205,215,240)
	fog.BackgroundTransparency = 1
	fog.BorderSizePixel = 0
	fog.Active = false
	fog.Visible = false
	fog.ZIndex = 0
	fog.Parent = Gui

	local fogGradient = Instance.new("UIGradient")
	fogGradient.Rotation = 90
	fogGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,0.35),
		NumberSequenceKeypoint.new(0.5,0.75),
		NumberSequenceKeypoint.new(1,0.25)
	})
	fogGradient.Parent = fog

	local FogButton = CreateButton(MiscPage,"FOG MENU : ON",290)

	local FogInfo = Instance.new("TextLabel")
	FogInfo.Size = UDim2.new(1,-20,0,30)
	FogInfo.Position = UDim2.fromOffset(10,330)
	FogInfo.BackgroundTransparency = 1
	FogInfo.Text = "Bật: khi mở menu sẽ có lớp sương mờ nhẹ phủ màn hình. Đóng menu thì sương tan."
	FogInfo.TextColor3 = Color3.fromRGB(178,186,224)
	FogInfo.Font = Enum.Font.Gotham
	FogInfo.TextSize = 10
	FogInfo.TextWrapped = true
	FogInfo.TextXAlignment = Enum.TextXAlignment.Left
	FogInfo.TextYAlignment = Enum.TextYAlignment.Top
	FogInfo.Parent = MiscPage

	-- fog chỉ hiện khi menu đang mở và tính năng đang bật
	local function Apply()
		local show = FOG_ON and Main.Visible
		if show == fogShown then return end
		fogShown = show

		if show then
			fog.Visible = true
			PlayTween(fog,TweenInfo.new(0.45,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = 0.65})
			PlayTween(blur,TweenInfo.new(0.45),{Size = 3})
		else
			local t = PlayTween(fog,TweenInfo.new(0.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency = 1})
			PlayTween(blur,TweenInfo.new(0.35),{Size = 0})
			t.Completed:Once(function()
				if not fogShown then fog.Visible = false end
			end)
		end
	end

	local function SetFog(on)
		FOG_ON = on
		FogButton.Text = on and "FOG MENU : ON" or "FOG MENU : OFF"
		Apply()
	end

	FogButton.MouseButton1Click:Connect(function()
		SetFog(not FOG_ON)
	end)

	Main:GetPropertyChangedSignal("Visible"):Connect(Apply)
	Apply()

	-- sương trôi nhẹ (chỉ chạy khi đang bật)
	local fogConn
	fogConn = RunService.RenderStepped:Connect(function()
		if not Gui.Parent then
			fogConn:Disconnect()
			return
		end
		if fogShown then
			fogGradient.Offset = Vector2.new(0,math.sin(os.clock()*0.6)*0.08)
		end
	end)

	-- dọn khi GUI bị xoá (chạy lại script)
	Gui.Destroying:Connect(function()
		blur:Destroy()
	end)
end

--==================================================
-- AUTO 200: đi tới gỗ → đá, tự nhận diện số, dừng khi đủ 200
--==================================================

do
	local PathfindingService = game:GetService("PathfindingService")
	local GOAL = 200
	local SCAN_PASSES = 5            -- quét toàn bộ tối đa 5 lần (dừng sớm nếu không có số mới)
	local STEPS = {[1] = true,[2] = true,[4] = true}   -- số thật tăng theo bước 1 / 2 / 4
	local NEED_HITS = 2              -- chỉ cần 2 lần tăng đúng bước là chắc
	local WOOD_WORDS = {"wood","gỗ","log","lumber"}
	local STONE_WORDS = {"stone","đá","rock"}

	local running = false
	local runId = 0
	local stateText = "Sẵn sàng."
	local cands = {}
	local noisy = {}
	local woodC, stoneC

	local AutoButton = CreateButton(MainPage,"AUTO 200 (GỖ→ĐÁ) : OFF",350)

	local Status = Instance.new("TextLabel")
	Status.Size = UDim2.new(1,-20,0,40)
	Status.Position = UDim2.fromOffset(10,390)
	Status.BackgroundTransparency = 1
	Status.Text = "Sẵn sàng."
	Status.TextColor3 = Color3.fromRGB(178,186,224)
	Status.Font = Enum.Font.Gotham
	Status.TextSize = 10
	Status.TextWrapped = true
	Status.TextXAlignment = Enum.TextXAlignment.Left
	Status.TextYAlignment = Enum.TextYAlignment.Top
	Status.Parent = MainPage

	local Blacklist = setmetatable({},{__mode = "k"})

	----------------------------------------------------------
	-- ĐỌC SỐ (leaderstats / Value / chữ trên UI)
	----------------------------------------------------------

	local function ReadNumber(inst)
		if inst:IsA("ValueBase") then
			local v = inst.Value
			if type(v) == "number" then return v end
			return nil
		end
		local text = inst.Text
		if #text == 0 or #text > 30 then return nil end
		local cleaned = text:gsub("[,%s]","")
		return tonumber(cleaned:match("%d+"))
	end

	local function CollectCandidates()
		local list = {}
		for _,d in ipairs(LP:GetDescendants()) do
			if d:IsA("IntValue") or d:IsA("NumberValue") then
				table.insert(list,d)
			end
		end
		for _,d in ipairs(PG:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton"))
				and not d:IsDescendantOf(Gui)
				and not (PlayerWarningGui and d:IsDescendantOf(PlayerWarningGui))
				and d.Text:find("%d") then
				table.insert(list,d)
			end
		end
		return list
	end

	local function Snapshot(list)
		local snap = {}
		for _,c in ipairs(list) do
			snap[c] = ReadNumber(c)
		end
		return snap
	end

	-- quét toàn bộ tối đa SCAN_PASSES lần để tìm mọi số trong khoảng 0 → GOAL;
	-- số đổi giữa các lần quét khi đứng yên (FPS, ping, đồng hồ...) bị loại là nhiễu
	local function ScanNumbers(id)
		local found,order,noise = {},{},{}
		for pass = 1,SCAN_PASSES do
			stateText = "Quét số lần "..pass.."/"..SCAN_PASSES.."…"
			local added = 0
			for _,c in ipairs(CollectCandidates()) do
				local v = ReadNumber(c)
				if v then
					if found[c] == nil then
						if v >= 0 and v <= GOAL then
							found[c] = v
							table.insert(order,c)
							added += 1
						end
					elseif found[c] ~= v then
						noise[c] = true
						found[c] = v
					end
				end
			end
			if runId ~= id then return nil end
			-- đã ổn định thì không cần quét đủ 5 lần
			if pass >= 2 and added == 0 then break end
			task.wait(0.4)
		end
		return order,noise
	end

	local function Rose(list,base)
		local out = {}
		for _,c in ipairs(list) do
			if not noisy[c] and c.Parent then
				local now = ReadNumber(c)
				local was = base[c]
				if now and was and now > was then
					out[c] = now - was
				end
			end
		end
		return out
	end

	local function Progress()
		local sum = 0
		for _,c in ipairs(cands) do
			if not noisy[c] then
				sum += (ReadNumber(c) or 0)
			end
		end
		return sum
	end

	local function Hint(c,words)
		local s = c.Name:lower().." "..(c.Parent and c.Parent.Name:lower() or "")
		if c:IsA("TextLabel") or c:IsA("TextButton") then
			s = s.." "..c.Text:lower()
		end
		for _,w in ipairs(words) do
			if s:find(w,1,true) then return 1 end
		end
		return 0
	end

	local function Choose(set,words,needHint)
		local best,bestScore
		for c,delta in pairs(set) do
			local h = Hint(c,words)
			if h > 0 or not needHint then
				local score = h*1000 + delta
				if not bestScore or score > bestScore then
					best,bestScore = c,score
				end
			end
		end
		return best
	end

	local function Unique(a,b)
		local out = {}
		for c,d in pairs(a) do
			if not b[c] then out[c] = d end
		end
		return out
	end

	----------------------------------------------------------
	-- DI CHUYỂN / ĐẬP TÀI NGUYÊN
	----------------------------------------------------------

	local function Alive()
		return Humanoid and Humanoid.Parent and Humanoid.Health > 0 and Root and Root.Parent
	end

	local function StopDistance(r)
		return math.clamp(math.max(r.Size.X,r.Size.Z)/2 + 5,7,25)
	end

	local function Near(r)
		return Alive() and r.Parent and (Root.Position - r.Position).Magnitude <= StopDistance(r)
	end

	local function PickTarget(kind)
		if not Alive() then return nil end
		local best,bestDistance
		for _,data in ipairs(Cache[kind] or {}) do
			local r = data.Root
			if r and r.Parent and not (Blacklist[r] and Blacklist[r] > os.clock()) then
				local d = (Root.Position - r.Position).Magnitude
				if not bestDistance or d < bestDistance then
					best,bestDistance = data,d
				end
			end
		end
		return best
	end

	local function WalkTo(r,id)
		local ok,path = pcall(function()
			local p = PathfindingService:CreatePath({AgentRadius = 2,AgentHeight = 5,AgentCanJump = true})
			p:ComputeAsync(Root.Position,r.Position)
			return p
		end)

		if ok and path and path.Status == Enum.PathStatus.Success then
			for _,wp in ipairs(path:GetWaypoints()) do
				if runId ~= id or not Alive() or not r.Parent then return false end
				if Near(r) then return true end
				if wp.Action == Enum.PathWaypointAction.Jump then
					Humanoid.Jump = true
				end
				Humanoid:MoveTo(wp.Position)
				local t0 = os.clock()
				repeat
					task.wait(0.1)
				until runId ~= id or not Alive() or Near(r)
					or (Root.Position - wp.Position).Magnitude < 4
					or os.clock() - t0 > 2.5
			end
		else
			Humanoid:MoveTo(r.Position)
			local t0 = os.clock()
			repeat
				task.wait(0.15)
				if os.clock() - t0 > 1 and Humanoid.MoveDirection.Magnitude < 0.1 then
					Humanoid.Jump = true
				end
			until runId ~= id or not Alive() or Near(r) or os.clock() - t0 > 6
		end

		return Near(r) and true or false
	end

	local function EquipFor(kind)
		if not Alive() then return nil end
		local words = kind == "Wood" and {"axe","hatchet","chop","tomahawk"} or {"pick","hammer","mine"}
		local best,any
		for _,container in ipairs({Character,LP:FindFirstChildOfClass("Backpack")}) do
			if container then
				for _,t in ipairs(container:GetChildren()) do
					if t:IsA("Tool") then
						any = any or t
						local n = t.Name:lower()
						for _,w in ipairs(words) do
							if n:find(w,1,true) then
								best = best or t
							end
						end
					end
				end
			end
		end
		local tool = best or Character:FindFirstChildOfClass("Tool") or any
		if tool and tool.Parent ~= Character then
			pcall(function() Humanoid:EquipTool(tool) end)
		end
		return tool
	end

	local function Hit(kind,r)
		local tool = EquipFor(kind)

		-- nếu tài nguyên dùng ProximityPrompt thì giữ phím tương tác
		local scope = r
		if r.Parent and r.Parent:IsA("Model") and #r.Parent:GetChildren() <= 40 then
			scope = r.Parent
		end
		for _,d in ipairs(scope:GetDescendants()) do
			if d:IsA("ProximityPrompt") and d.Enabled then
				pcall(function()
					d:InputHoldBegin()
					task.wait(d.HoldDuration + 0.05)
					d:InputHoldEnd()
				end)
				break
			end
		end

		-- còn lại: vung công cụ đang cầm
		if tool and tool.Parent == Character then
			pcall(function() tool:Activate() end)
		end
	end

	local function Face(r)
		pcall(function()
			local p = r.Position
			Root.CFrame = CFrame.lookAt(Root.Position,Vector3.new(p.X,Root.Position.Y,p.Z))
		end)
	end

	-- đi tới mục tiêu gần nhất của loại kind và đập cho tới khi stop() trả về true
	local function Farm(kind,id,stop,prefix,onTarget)
		local label = kind == "Wood" and "gỗ" or "đá"
		local lastScan = 0

		while runId == id and Gui.Parent do
			if not Alive() then
				task.wait(1)
				continue
			end

			if stop() then return true end

			if os.clock() - lastScan > 4 or #(Cache[kind] or {}) == 0 then
				ScanResources()
				lastScan = os.clock()
			end

			local target = PickTarget(kind)
			if not target then
				stateText = prefix.." – chưa thấy "..label.." nào, đang quét lại…"
				task.wait(1.5)
				lastScan = 0
				continue
			end

			local r = target.Root
			stateText = prefix.." – đang đi tới "..label.."…"

			if WalkTo(r,id) then
				stateText = prefix.." – đã tới, đang đập "..label.."…"
				if onTarget then onTarget(true) end   -- tới nơi rồi mới bắt đầu kiểm tra số
				local p0 = Progress()
				local t0 = os.clock()

				while runId == id and Alive() and r.Parent and Near(r) and not stop() do
					Face(r)
					Hit(kind,r)
					task.wait(0.35)

					local p = Progress()
					if p ~= p0 then
						p0 = p
						t0 = os.clock()
					elseif os.clock() - t0 > 20 then
						-- 20 giây không tăng số → bỏ mục tiêu này
						Blacklist[r] = os.clock() + 60
						stateText = prefix.." – "..label.." này không tăng số, chuyển mục tiêu…"
						break
					end
				end
				if onTarget then onTarget(false) end
			elseif r.Parent then
				Blacklist[r] = os.clock() + 30
			end
		end

		return false
	end

	----------------------------------------------------------
	-- CHẠY / DỪNG
	----------------------------------------------------------

	local function CounterText()
		local w = woodC and (ReadNumber(woodC) or 0)
		local s = stoneC and (ReadNumber(stoneC) or 0)
		return string.format("Gỗ: %s/%d  •  Đá: %s/%d",
			w and tostring(w) or "?",GOAL,
			s and tostring(s) or "?",GOAL)
	end

	local function Stop(message)
		running = false
		runId += 1
		AutoButton.Text = "AUTO 200 (GỖ→ĐÁ) : OFF"
		if message then stateText = message end
		Status.Text = stateText.."\n"..CounterText()
		if Alive() then
			pcall(function() Humanoid:MoveTo(Root.Position) end)
		end
	end

	local function StartUpdater(id)
		task.spawn(function()
			while runId == id and Gui.Parent do
				Status.Text = stateText.."\n"..CounterText()
				task.wait(0.4)
			end
		end)
	end

	-- dò một loại: vừa đập vừa theo dõi từng lần đổi (0.1 giây/lần).
	-- số thật phải tăng đều theo bước 1/2/4 ít nhất NEED_HITS lần và không bao giờ giảm.
	-- trả về: (số ổn định, tất cả số từng tăng)
	local function Probe(kind,id,prefix)
		local last = Snapshot(cands)
		local hits,rises,odd,down,seen = {},{},{},{},{}
		local stable = nil
		local watching = true
		local armed = false      -- chỉ kiểm tra số sau khi đã đi tới mục tiêu gần nhất
		local t0 = nil

		task.spawn(function()
			while watching and runId == id and Gui.Parent do
				if not armed then
					task.wait(0.1)
					continue
				end

				for _,c in ipairs(cands) do
					if not noisy[c] and c.Parent then
						local now = ReadNumber(c)
						local was = last[c]
						if now and was and now ~= was then
							local d = now - was
							if d > 0 then
								rises[c] = (rises[c] or 0) + 1
								seen[c] = true
								if STEPS[d] then
									hits[c] = (hits[c] or 0) + 1
								else
									odd[c] = true
								end
							else
								down[c] = true
							end
						end
						if now then last[c] = now end
					end
				end

				if not stable then
					-- sau 90 giây không có số nào đúng bước 1/2/4 thì nới lỏng: chỉ cần tăng đều
					local relaxed = t0 ~= nil and os.clock() - t0 > 90
					local okSet
					for _,c in ipairs(cands) do
						if not down[c] then
							local strict = (hits[c] or 0) >= NEED_HITS and not odd[c]
							local loose = relaxed and (rises[c] or 0) >= NEED_HITS
							if strict or loose then
								okSet = okSet or {}
								okSet[c] = hits[c] or rises[c]
							end
						end
					end
					stable = okSet
				end
				task.wait(0.1)
			end
		end)

		Farm(kind,id,function()
			return stable ~= nil
		end,prefix,function(arrived)
			if arrived then
				-- vừa tới nơi: lấy mốc số hiện tại làm gốc (bỏ qua mọi thay đổi trong lúc đi)
				last = Snapshot(cands)
				t0 = t0 or os.clock()
				armed = true
			else
				armed = stable ~= nil   -- rời mục tiêu: tạm dừng kiểm tra (trừ khi đã chốt xong)
			end
		end)

		-- chờ thêm chút để bắt các số đi kèm (XP...) cập nhật chậm
		task.wait(0.4)
		watching = false

		if runId ~= id or not stable then return nil end
		return stable,seen
	end

	local function Run(id)
		-- tắt AUTO MOVE cũ để không tranh nhau điều khiển nhân vật
		AUTO_FARM = false
		FarmButton.Text = "AUTO MOVE : OFF"
		woodC,stoneC = nil,nil
		StartUpdater(id)

		cands,noisy = ScanNumbers(id)
		if not cands then return end
		if #cands == 0 then
			Stop("Không tìm thấy số nào trong khoảng 0–"..GOAL..".")
			return
		end

		-- 1) đi tới gỗ, xem số nào tăng rồi quét lại để xác minh
		local woodStable,woodUnion = Probe("Wood",id,"Dò số GỖ")
		if runId ~= id then return end
		if not woodStable then
			Stop("Không thấy số nào tăng đều khi đập gỗ.")
			return
		end

		-- 2) đi tới đá, làm tương tự
		local stoneStable,stoneUnion = Probe("Stone",id,"Dò số ĐÁ")
		if runId ~= id then return end
		if not stoneStable then
			Stop("Không thấy số nào tăng đều khi đập đá.")
			return
		end

		-- 3) số chỉ tăng ở gỗ = số gỗ, chỉ tăng ở đá = số đá (số tăng ở cả hai như XP bị loại)
		woodC = Choose(Unique(woodStable,stoneUnion),WOOD_WORDS) or Choose(woodStable,WOOD_WORDS,true)
		stoneC = Choose(Unique(stoneStable,woodUnion),STONE_WORDS) or Choose(stoneStable,STONE_WORDS,true)
		if not woodC or not stoneC or woodC == stoneC then
			Stop("Không phân biệt được số gỗ và số đá.")
			return
		end
		stateText = "Đã nhận diện số gỗ và số đá. Bắt đầu farm…"
		task.wait(0.6)

		-- 4) gỗ trước, đá sau, mỗi loại tới 200 rồi dừng
		Farm("Wood",id,function()
			return (ReadNumber(woodC) or 0) >= GOAL
		end,"Farm GỖ")
		if runId ~= id then return end

		Farm("Stone",id,function()
			return (ReadNumber(stoneC) or 0) >= GOAL
		end,"Farm ĐÁ")
		if runId ~= id then return end

		Stop("XONG: đã đủ "..GOAL.." gỗ và "..GOAL.." đá.")
	end

	AutoButton.MouseButton1Click:Connect(function()
		if running then
			Stop("Đã dừng.")
			return
		end

		running = true
		runId += 1
		local id = runId
		AutoButton.Text = "AUTO 200 (GỖ→ĐÁ) : ON"

		task.spawn(function()
			local ok,err = pcall(Run,id)
			if not ok then
				warn("[AUTO 200] "..tostring(err))
				if runId == id then
					Stop("Lỗi: "..tostring(err))
				end
			end
		end)
	end)

	Gui.Destroying:Connect(function()
		runId += 1
	end)
end

--==================================================
-- ALL GAME: esp player / esp name / speed / anti fling / find hacker
--==================================================

do
	local Workspace = workspace

	local ON = {Player = false,Name = false,Speed = false,Anti = false,Hacker = false}
	local speedValue = 50
	local origSpeed = nil

	PageTitle(AllGamePage,"ALL GAME")

	local BtnEspPlayer = CreateButton(AllGamePage,"ESP PLAYER : OFF",45)
	local BtnEspName = CreateButton(AllGamePage,"ESP NAME : OFF",85)
	local BtnSpeed = CreateButton(AllGamePage,"SPEED : OFF",125)

	-- ô nhập tốc độ
	local SpeedBox = Instance.new("TextBox")
	SpeedBox.Size = UDim2.new(1,-20,0,30)
	SpeedBox.Position = UDim2.fromOffset(10,165)
	SpeedBox.BackgroundColor3 = Color3.fromRGB(24,28,50)
	SpeedBox.Text = tostring(speedValue)
	SpeedBox.PlaceholderText = "Nhập tốc độ (1 – 500)"
	SpeedBox.PlaceholderColor3 = Color3.fromRGB(120,128,170)
	SpeedBox.TextColor3 = Color3.new(1,1,1)
	SpeedBox.Font = Enum.Font.GothamBold
	SpeedBox.TextSize = 12
	SpeedBox.ClearTextOnFocus = false
	SpeedBox.BorderSizePixel = 0
	SpeedBox.Parent = AllGamePage
	Instance.new("UICorner",SpeedBox).CornerRadius = UDim.new(0,9)
	local SpeedBoxStroke = Instance.new("UIStroke")
	SpeedBoxStroke.Color = Color3.fromRGB(88,88,165)
	SpeedBoxStroke.Transparency = 0.45
	SpeedBoxStroke.Parent = SpeedBox

	SpeedBox.Focused:Connect(function()
		TweenService:Create(SpeedBoxStroke,TweenInfo.new(0.15),{Color = Color3.fromRGB(0,225,255),Transparency = 0.1}):Play()
	end)
	SpeedBox.FocusLost:Connect(function()
		TweenService:Create(SpeedBoxStroke,TweenInfo.new(0.2),{Color = Color3.fromRGB(88,88,165),Transparency = 0.45}):Play()
		local n = tonumber(SpeedBox.Text)
		if n then
			speedValue = math.clamp(math.floor(n*10 + 0.5)/10,1,500)
		end
		SpeedBox.Text = tostring(speedValue)
	end)

	local BtnAnti = CreateButton(AllGamePage,"ANTI FLING : OFF",205)
	local BtnHacker = CreateButton(AllGamePage,"FIND HACKER : OFF",245)

	-- ô nhập ngưỡng speed hợp lệ (dùng khi game cho phép chạy nhanh)
	local MaxBox = Instance.new("TextBox")
	MaxBox.Size = UDim2.new(1,-20,0,28)
	MaxBox.Position = UDim2.fromOffset(10,285)
	MaxBox.BackgroundColor3 = Color3.fromRGB(24,28,50)
	MaxBox.Text = "0"
	MaxBox.PlaceholderText = "Ngưỡng speed hợp lệ (0 = tự động)"
	MaxBox.PlaceholderColor3 = Color3.fromRGB(120,128,170)
	MaxBox.TextColor3 = Color3.new(1,1,1)
	MaxBox.Font = Enum.Font.GothamBold
	MaxBox.TextSize = 12
	MaxBox.ClearTextOnFocus = false
	MaxBox.BorderSizePixel = 0
	MaxBox.Parent = AllGamePage
	Instance.new("UICorner",MaxBox).CornerRadius = UDim.new(0,9)
	local MaxBoxStroke = Instance.new("UIStroke")
	MaxBoxStroke.Color = Color3.fromRGB(88,88,165)
	MaxBoxStroke.Transparency = 0.45
	MaxBoxStroke.Parent = MaxBox

	local Result = Instance.new("TextLabel")
	Result.Size = UDim2.new(1,-20,0,115)
	Result.Position = UDim2.fromOffset(10,320)
	Result.BackgroundTransparency = 1
	Result.Text = "Find Hacker: tắt."
	Result.TextColor3 = Color3.fromRGB(200,208,240)
	Result.Font = Enum.Font.GothamMedium
	Result.TextSize = 11
	Result.TextWrapped = true
	Result.TextXAlignment = Enum.TextXAlignment.Left
	Result.TextYAlignment = Enum.TextYAlignment.Top
	Result.Parent = AllGamePage

	local function SetToggle(btn,label,key,on)
		ON[key] = on
		btn.Text = label.." : "..(on and "ON" or "OFF")
	end

	----------------------------------------------------------
	-- TIỆN ÍCH
	----------------------------------------------------------

	local Flagged = {}   -- [player] = {reason,t}
	local EspData = {}   -- [player] = {char,hl,bb,label}
	local Track = {}     -- [player] = dữ liệu theo dõi vận tốc

	local oldFolder = Workspace:FindFirstChild("TribeAllGameESP")
	if oldFolder then oldFolder:Destroy() end
	local EspFolder = Instance.new("Folder")
	EspFolder.Name = "TribeAllGameESP"
	EspFolder.Parent = Workspace

	local function CharParts(p)
		local char = p.Character
		if not char then return nil end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root or hum.Health <= 0 then return nil end
		return char,hum,root
	end

	local function MyAlive()
		return Humanoid and Humanoid.Parent and Humanoid.Health > 0 and Root and Root.Parent
	end

	----------------------------------------------------------
	-- ESP PLAYER + ESP NAME
	----------------------------------------------------------

	local function ClearEsp(p)
		local d = EspData[p]
		if d then
			if d.hl then d.hl:Destroy() end
			if d.bb then d.bb:Destroy() end
			EspData[p] = nil
		end
	end

	local function UpdateEsp()
		for _,p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local char,hum,root = CharParts(p)

				if char and (ON.Player or ON.Name) then
					local d = EspData[p]
					if not d then
						d = {}
						EspData[p] = d
					end

					if d.char ~= char then
						if d.hl then d.hl:Destroy() d.hl = nil end
						if d.bb then d.bb:Destroy() d.bb = nil end
						d.char = char
					end

					local flag = Flagged[p]
					local color = flag and Color3.fromRGB(255,70,90)
						or (p.Team and p.TeamColor.Color)
						or Color3.fromRGB(0,225,255)

					if ON.Player then
						if not d.hl then
							local hl = Instance.new("Highlight")
							hl.Name = "H"
							hl.Adornee = char
							hl.FillTransparency = 0.75
							hl.OutlineTransparency = 0
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.Parent = EspFolder
							d.hl = hl
						end
						d.hl.FillColor = color
						d.hl.OutlineColor = color
					elseif d.hl then
						d.hl:Destroy()
						d.hl = nil
					end

					if ON.Name then
						if not d.bb then
							local bb = Instance.new("BillboardGui")
							bb.Name = "N"
							bb.Adornee = char:FindFirstChild("Head") or root
							bb.AlwaysOnTop = true
							bb.Size = UDim2.fromOffset(170,40)
							bb.StudsOffset = Vector3.new(0,3,0)
							bb.Parent = EspFolder

							local tl = Instance.new("TextLabel")
							tl.BackgroundTransparency = 1
							tl.Size = UDim2.fromScale(1,1)
							tl.Font = Enum.Font.GothamBold
							tl.TextSize = 13
							tl.TextStrokeTransparency = 0.4
							tl.Parent = bb

							d.bb = bb
							d.label = tl
						end

						local name = p.DisplayName == p.Name and p.Name or (p.DisplayName.." (@"..p.Name..")")
						local dist = MyAlive() and math.floor((Root.Position - root.Position).Magnitude) or 0
						local text = name.."\n"..dist.." studs"
						if flag then
							text = "⚠ "..name.." ["..flag.reason.."]\n"..dist.." studs"
						end
						d.label.Text = text
						d.label.TextColor3 = color
					elseif d.bb then
						d.bb:Destroy()
						d.bb = nil
					end
				else
					ClearEsp(p)
				end
			end
		end

		-- dọn người đã rời game
		for p in pairs(EspData) do
			if not p.Parent then ClearEsp(p) end
		end
	end

	----------------------------------------------------------
	-- SPEED (ô nhập)
	----------------------------------------------------------

	local function ApplySpeed()
		if ON.Speed then
			if Humanoid and Humanoid.Parent and Humanoid.Health > 0 then
				if origSpeed == nil then origSpeed = Humanoid.WalkSpeed end
				Humanoid.WalkSpeed = speedValue
			end
		elseif origSpeed ~= nil then
			if Humanoid and Humanoid.Parent then
				Humanoid.WalkSpeed = origSpeed
			end
			origSpeed = nil
		end
	end

	----------------------------------------------------------
	-- ANTI FLING: giữ nguyên vị trí, giảm vận tốc khi quá cao
	----------------------------------------------------------

	local lastSafe = nil
	local lastRoot = nil

	local function AntiFlingStep()
		if not ON.Anti or not MyAlive() then
			lastSafe = nil
			return
		end

		if lastRoot ~= Root then
			lastRoot = Root
			lastSafe = nil
		end

		local v = Root.AssemblyLinearVelocity
		local horizontal = Vector3.new(v.X,0,v.Z).Magnitude
		local up = math.max(v.Y,0)
		local spin = Root.AssemblyAngularVelocity.Magnitude
		local limit = math.max(120,(Humanoid.WalkSpeed or 16)*3 + 40)

		if horizontal > limit or up > 150 or spin > 60 then
			-- giảm vận tốc (rơi tự nhiên thì giữ) và đưa về vị trí an toàn gần nhất
			Root.AssemblyLinearVelocity = Vector3.new(0,math.clamp(v.Y,-50,0),0)
			Root.AssemblyAngularVelocity = Vector3.zero
			if lastSafe then
				Root.CFrame = lastSafe
			end
		else
			lastSafe = Root.CFrame
		end
	end

	-- tắt va chạm với người chơi khác để không bị húc văng
	local othersParts = {}
	local collideBackup = {}
	local antiWas = false

	local function RefreshOthersParts()
		local list = {}
		for _,p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then
				for _,part in ipairs(p.Character:GetDescendants()) do
					if part:IsA("BasePart") then
						table.insert(list,part)
					end
				end
			end
		end
		othersParts = list
	end

	local function CollideStep()
		if ON.Anti then
			antiWas = true
			for _,part in ipairs(othersParts) do
				if part.Parent and part.CanCollide then
					collideBackup[part] = true
					part.CanCollide = false
				end
			end
		elseif antiWas then
			antiWas = false
			for part in pairs(collideBackup) do
				if part.Parent then part.CanCollide = true end
				collideBackup[part] = nil
			end
		end
	end

	----------------------------------------------------------
	-- FIND HACKER (nâng cấp): loại trừ các cơ chế hợp lệ của game
	----------------------------------------------------------

	local FLY_CHECK_DEPTH = 12   -- có part nào trong 12 studs dưới chân = KHÔNG phải bay
	local GRACE = 3              -- bỏ qua 3 giây sau khi vừa hồi sinh
	local crowdUntil = 0         -- nhiều người cùng "bất thường" = cơ chế game, tạm bỏ qua
	local userMaxSpeed = 0      -- ngưỡng speed hợp lệ do bạn nhập (0 = tự động)
	local spawns = {}

	local FLY_GEAR = {"fly","jet","glide","wing","hover","balloon","rocket","propeller","heli"}

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true

	local function Flag(p,reason,detail)
		Flagged[p] = {reason = reason,detail = detail,t = os.clock()}
	end

	local function RefreshSpawns()
		local list = {}
		for _,d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("SpawnLocation") then
				table.insert(list,d)
			end
		end
		spawns = list
	end

	local function NearSpawn(pos)
		for _,sp in ipairs(spawns) do
			if sp.Parent and (sp.Position - pos).Magnitude < 40 then
				return true
			end
		end
		return false
	end

	-- đang cầm / đeo đồ bay hợp lệ (jetpack, glider, cánh...)
	local function HasFlyGear(char)
		for _,o in ipairs(char:GetChildren()) do
			if o:IsA("Tool") or o:IsA("Accessory") then
				local n = o.Name:lower()
				for _,w in ipairs(FLY_GEAR) do
					if n:find(w,1,true) then return true end
				end
			end
		end
		return false
	end

	-- tìm part dưới chân (5 tia: giữa + 4 góc). bỏ qua mọi nhân vật người chơi
	local OFFSETS = {
		Vector3.zero,
		Vector3.new(1.2,0,0),Vector3.new(-1.2,0,0),
		Vector3.new(0,0,1.2),Vector3.new(0,0,-1.2)
	}

	local function Support(root,hum)
		local reach = (hum.HipHeight > 0 and hum.HipHeight or 2) + root.Size.Y/2 + 3
		local best,bestDepth
		for _,o in ipairs(OFFSETS) do
			local hit = Workspace:Raycast(root.Position + o,Vector3.new(0,-FLY_CHECK_DEPTH,0),rayParams)
			if hit then
				local d = root.Position.Y - hit.Position.Y
				if not bestDepth or d < bestDepth then
					best,bestDepth = hit.Instance,d
				end
			end
		end
		return best,bestDepth,reach
	end

	-- lấy mẫu một người trong 1 lần quét
	local function Sample(tr,char,hum,root,dt,now)
		local s = {}

		if now - tr.born < GRACE then return s end
		if hum.SeatPart ~= nil or hum.Sit then return s end   -- ngồi xe / ghế / thuyền: hợp lệ

		local delta = root.Position - tr.pos
		local part,depth,reach = Support(root,hum)
		local standing = part ~= nil and depth <= reach

		-- vận tốc của vật đang đứng lên (bục di chuyển, băng chuyền, xe...) để trừ ra
		local pv = Vector3.zero
		if standing then pv = part.AssemblyLinearVelocity end

		-- dịch chuyển tức thời (trừ khi điểm đến gần chỗ hồi sinh)
		if delta.Magnitude > 120 and dt < 1 then
			s.tp = not NearSpawn(root.Position)
			return s
		end

		-- speed: chỉ tính khi đang đứng trên đất/part, đã trừ vận tốc của vật đang đứng
		if standing and not hum.PlatformStand then
			local rel = Vector3.new(delta.X,0,delta.Z)/dt - Vector3.new(pv.X,0,pv.Z)
			local maxSpeed = math.max(hum.WalkSpeed*1.8 + 8,40,userMaxSpeed)
			if rel.Magnitude > maxSpeed then
				s.spd = rel.Magnitude
			end
		end

		-- vận tốc vật lý quá cao / xoay quá nhanh
		local v = root.AssemblyLinearVelocity - pv
		if not hum.PlatformStand and v.Magnitude > math.max(250,userMaxSpeed*2) then
			s.vel = v.Magnitude
		end
		if root.AssemblyAngularVelocity.Magnitude > 100 then
			s.spin = true
		end

		-- bay: KHÔNG có part nào dưới chân trong FLY_CHECK_DEPTH studs, không cầm đồ bay
		if part == nil and not HasFlyGear(char) then
			local vspeed = delta.Y/dt
			if math.abs(vspeed) < 4 or vspeed > 6 then
				s.fly = dt
			end
		end

		return s
	end

	local function ScanHackers()
		local now = os.clock()

		local chars = {}
		for _,p in ipairs(Players:GetPlayers()) do
			if p.Character then chars[#chars + 1] = p.Character end
		end
		rayParams.FilterDescendantsInstances = chars

		-- lượt 1: lấy mẫu mọi người
		local samples = {}
		local total,anomalous = 0,0

		for _,p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				local char,hum,root = CharParts(p)
				local tr = Track[p]

				if not char then
					Track[p] = nil
				elseif not tr or tr.char ~= char then
					Track[p] = {
						char = char,pos = root.Position,t = now,born = now,
						fly = 0,spd = 0,vel = 0,spin = 0,tps = {}
					}
				else
					local dt = now - tr.t
					if dt >= 0.2 then
						total += 1
						local s = Sample(tr,char,hum,root,dt,now)
						samples[p] = s
						if s.spd or s.vel or s.spin or s.tp then
							anomalous += 1
						end
						tr.pos = root.Position
						tr.t = now
					end
				end
			end
		end

		-- nhiều người cùng bất thường một lúc (đầu vòng, sự kiện, vùng tăng tốc...) = cơ chế game
		if total >= 3 and anomalous >= math.max(3,math.ceil(total*0.5)) then
			crowdUntil = now + 8
		end
		local crowd = now < crowdUntil

		-- lượt 2: cộng/trừ điểm nghi ngờ và gắn cờ
		for p,s in pairs(samples) do
			local tr = Track[p]
			if tr then
				if s.spd and not crowd then
					tr.spd += 1
					tr.lastSpd = s.spd
				else
					tr.spd = math.max(0,tr.spd - 1)
				end
				if tr.spd >= 4 then
					Flag(p,"SPEED "..math.floor(tr.lastSpd or 0),"chạy nhanh khi đang đứng trên đất")
				end

				if s.vel and not crowd then
					tr.vel += 1
					tr.lastVel = s.vel
				else
					tr.vel = math.max(0,tr.vel - 1)
				end
				if tr.vel >= 4 then
					Flag(p,"VELOCITY "..math.floor(tr.lastVel or 0).."?","vận tốc rất cao (có thể bị đẩy/fling)")
				end

				if s.spin and not crowd then
					tr.spin += 1
				else
					tr.spin = math.max(0,tr.spin - 1)
				end
				if tr.spin >= 3 then
					Flag(p,"SPIN","xoay rất nhanh (dấu hiệu fling)")
				end

				if s.tp and not crowd then
					table.insert(tr.tps,now)
				end
				while #tr.tps > 0 and now - tr.tps[1] > 15 do
					table.remove(tr.tps,1)
				end
				if #tr.tps >= 2 then
					Flag(p,"TELEPORT x"..#tr.tps,"dịch chuyển xa nhiều lần, không gần điểm hồi sinh")
				end

				if s.fly then
					tr.fly += s.fly
				else
					tr.fly = 0
				end
				if tr.fly >= 2.5 then
					Flag(p,"FLY","không có part nào dưới chân trong "..FLY_CHECK_DEPTH.." studs")
				end
			end
		end
	end

	local function RefreshList()
		if not ON.Hacker then
			Result.Text = "Find Hacker: tắt."
			return
		end

		local lines = {}
		for p,f in pairs(Flagged) do
			if os.clock() - f.t > 20 or not p.Parent then
				Flagged[p] = nil
			else
				table.insert(lines,"⚠ "..p.Name.." – "..f.reason.."\n    "..(f.detail or ""))
			end
		end
		table.sort(lines)

		local note = os.clock() < crowdUntil and "\n(Nhiều người cùng bất thường → có thể là cơ chế game, đang bỏ qua.)" or ""

		if #lines == 0 then
			Result.Text = "Chưa phát hiện ai khả nghi (đang theo dõi…)"..note
		else
			if #lines > 5 then
				for i = #lines,6,-1 do lines[i] = nil end
			end
			Result.Text = table.concat(lines,"\n")..note
		end
	end

	----------------------------------------------------------
	-- NÚT BẬT / TẮT
	----------------------------------------------------------

	BtnEspPlayer.MouseButton1Click:Connect(function()
		SetToggle(BtnEspPlayer,"ESP PLAYER","Player",not ON.Player)
		UpdateEsp()
	end)

	BtnEspName.MouseButton1Click:Connect(function()
		SetToggle(BtnEspName,"ESP NAME","Name",not ON.Name)
		UpdateEsp()
	end)

	BtnSpeed.MouseButton1Click:Connect(function()
		SetToggle(BtnSpeed,"SPEED","Speed",not ON.Speed)
		ApplySpeed()
	end)

	BtnAnti.MouseButton1Click:Connect(function()
		SetToggle(BtnAnti,"ANTI FLING","Anti",not ON.Anti)
		if ON.Anti then RefreshOthersParts() end
	end)

	MaxBox.Focused:Connect(function()
		TweenService:Create(MaxBoxStroke,TweenInfo.new(0.15),{Color = Color3.fromRGB(0,225,255),Transparency = 0.1}):Play()
	end)
	MaxBox.FocusLost:Connect(function()
		TweenService:Create(MaxBoxStroke,TweenInfo.new(0.2),{Color = Color3.fromRGB(88,88,165),Transparency = 0.45}):Play()
		local n = tonumber(MaxBox.Text)
		userMaxSpeed = n and math.clamp(n,0,2000) or 0
		MaxBox.Text = tostring(userMaxSpeed)
	end)

	BtnHacker.MouseButton1Click:Connect(function()
		SetToggle(BtnHacker,"FIND HACKER","Hacker",not ON.Hacker)
		if ON.Hacker then
			RefreshSpawns()
			crowdUntil = 0
		else
			Flagged = {}
			Track = {}
		end
		RefreshList()
	end)

	----------------------------------------------------------
	-- VÒNG LẶP
	----------------------------------------------------------

	-- mỗi frame: speed + anti fling
	local frameConn
	frameConn = RunService.Heartbeat:Connect(function()
		if not Gui.Parent then
			frameConn:Disconnect()
			return
		end
		ApplySpeed()
		AntiFlingStep()
	end)

	local steppedConn
	steppedConn = RunService.Stepped:Connect(function()
		if not Gui.Parent then
			steppedConn:Disconnect()
			return
		end
		CollideStep()
	end)

	-- mỗi 0.25 giây: esp + find hacker
	task.spawn(function()
		local tick = 0
		while Gui.Parent do
			if ON.Hacker then ScanHackers() end
			UpdateEsp()
			RefreshList()
			tick += 1
			if ON.Anti and tick % 2 == 0 then RefreshOthersParts() end
			if ON.Hacker and tick % 20 == 0 then RefreshSpawns() end
			task.wait(0.25)
		end
	end)

	-- dọn khi GUI bị xoá (chạy lại script)
	Gui.Destroying:Connect(function()
		ON.Speed = false
		ON.Anti = false
		ApplySpeed()
		CollideStep()
		EspFolder:Destroy()
	end)
end

--==================================================
-- OUTPUT
--==================================================

print("[TRIBE V4] Loaded")
print("[MENU] LEFT SIDEBAR")
print("[AIM] FIXED")
print("[LƯỚT SLIDER] READY")
print("[LƯỚT LOCK] READY")
print("[SPEED] READY")
print("[SPEED] DISTANCE: 2")
print("[SPEED] RANGE: 1 - 10")
print("[SPEED] SMALL BUTTON READY")
print("[ANTI WATER V2] RIVER REPLACEMENT SCAN: 1S")
print("[MISC] FULL BRIGHTNESS + PLAYER WARNING 200 STUDS READY")
print("[OPTIMIZE] LOCAL VISUAL OPTIMIZER READY")

--==================================================
-- END
--==================================================

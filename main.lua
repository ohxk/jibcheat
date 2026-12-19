-- ============================================================
-- JIBCHEAT // ROB RUN — v9
-- Enhanced UI + Animations + Keybinds + Config Save/Load
-- Unload + Rapid Fire + Infinite Ammo + Noclip + Fly + More
-- ============================================================

print("[JIBCHEAT] booting v9...")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- CONFIG
-- ============================================================

local Config = {
    Aimbot = {
        Enabled = true, TargetMode = "Crosshair", Priority = "Head",
        PlayerTarget = true, Smoothing = 0.35, FOV = 200, MaxDistance = 1000,
        TeamCheck = false, Prediction = true, PredictionStrength = 2.0,
    },
    AimAssist = {Enabled = true, Strength = 0.30, FOV = 150, Priority = "Head"},
    MagicBullet = {
        Enabled = false, PenetrationPower = 1.0, MaxThickness = 8.0,
        MaxPenetrations = 5, DamageReductionPerWall = 0.15, TargetBone = "Head",
        MaxDistance = 800, NPCTarget = true, PlayerTarget = true,
        Visualize = true, Debug = true,
        PenColor = Color3.fromRGB(0, 229, 255),
        BlockedColor = Color3.fromRGB(255, 70, 90),
    },
    SilentAim = {
        Enabled = false, FOV = 150, DrawFOV = true,
        FOVColor = Color3.fromRGB(0, 229, 255), BoneMode = "Head",
        NPCTarget = true, PlayerTarget = true, TeamCheck = true,
        VisibilityCheck = false, MaxDistance = 800, Priority = "Crosshair",
        HitChance = 100, Prediction = true, PredictionStrength = 2.0,
        TargetLock = false, StatusIndicator = true,
    },
    Recoil = {Enabled = false, Vertical = 0.5, Horizontal = 0.5,
        Strength = 1.0, Compensation = 1.0, CameraShake = false, Visualize = false},
    WeaponTuning = {
        Enabled = false, FireRate = 1.0, InfiniteAmmo = false, NoSpread = false,
        Accuracy = 1.0, CustomDamage = 35, InstantReload = false,
        ProjectileSpeed = 1.0, WeaponRange = 1.0, UseCustomDamage = false,
        RapidFire = false, RapidFireRate = 0.05,
    },
    ESP = {
        Enabled = true, Box = true, Skeleton = true, Name = true,
        Distance = true, Health = true, HealthBar = true, HeadDot = true,
        MaxDistance = 1000,
        SkeletonColor = Color3.fromRGB(255, 149, 0),
        NameColor = Color3.fromRGB(255, 255, 255),
        HealthColor = Color3.fromRGB(0, 255, 140),
        DistanceColor = Color3.fromRGB(200, 200, 210),
    },
    Player = {GodMode = false, InfiniteHealth = false, Speed = 16, JumpHeight = 50},
    Movement = {Noclip = false, Speed = 16, Freeze = false, Fly = false, FlySpeed = 50},
    Keybinds = {
        ToggleMenu = Enum.KeyCode.F1,
        HideMenu = Enum.KeyCode.F2,
        Panic = Enum.KeyCode.F3,
        Unload = Enum.KeyCode.F4,
        SaveConfig = Enum.KeyCode.F5,
        LoadConfig = Enum.KeyCode.F6,
    },
}

-- ============================================================
-- MATERIAL TABLE
-- ============================================================

local MATERIAL_TABLE = {
    [Enum.Material.Plastic] = true,
    [Enum.Material.SmoothPlastic] = true,
    [Enum.Material.Wood] = true,
    [Enum.Material.WoodPlanks] = true,
    [Enum.Material.Glass] = true,
    [Enum.Material.Fabric] = true,
    [Enum.Material.Grass] = true,
    [Enum.Material.LeafyGrass] = true,
    [Enum.Material.Metal] = true,
    [Enum.Material.DiamondPlate] = true,
    [Enum.Material.CorrodedMetal] = true,
    [Enum.Material.Brick] = false,
    [Enum.Material.Concrete] = false,
    [Enum.Material.Slate] = false,
    [Enum.Material.Granite] = false,
    [Enum.Material.Basalt] = false,
    [Enum.Material.Marble] = false,
    [Enum.Material.Sandstone] = false,
    [Enum.Material.Rock] = false,
    [Enum.Material.Limestone] = false,
    [Enum.Material.Pavement] = false,
    [Enum.Material.Cobblestone] = false,
}

-- ============================================================
-- THEME
-- ============================================================

local Theme = {
    BgDeep = Color3.fromRGB(8, 10, 16),
    BgPanel = Color3.fromRGB(15, 18, 28),
    BgPanel2 = Color3.fromRGB(22, 27, 40),
    BgHover = Color3.fromRGB(32, 40, 58),
    Border = Color3.fromRGB(42, 54, 76),
    Text = Color3.fromRGB(240, 244, 252),
    TextDim = Color3.fromRGB(130, 145, 170),
    TextMute = Color3.fromRGB(80, 95, 120),
    Accent = Color3.fromRGB(0, 229, 255),
    AccentGlow = Color3.fromRGB(120, 245, 255),
    Hot = Color3.fromRGB(255, 149, 0),
    Green = Color3.fromRGB(0, 255, 140),
    Red = Color3.fromRGB(255, 70, 90),
    Purple = Color3.fromRGB(180, 120, 255),
    Font = Enum.Font.Gotham,
    FontBold = Enum.Font.GothamBold,
    FontMono = Enum.Font.Code,
}

-- ============================================================
-- STATE
-- ============================================================

local _menuOpen = false
local _menuShowFn = nil
local _menuHideFn = nil
local _lastToggle = 0
local _unloaded = false
local _connections = {}
local _flyBV = nil
local _flyBG = nil

local function addConn(conn)
    table.insert(_connections, conn)
    return conn
end

-- ============================================================
-- CONFIG PERSISTENCE
-- ============================================================

local CONFIG_FILE = "JIBCHEAT_config.json"

local function serializeConfig()
    local data = {}
    for section, tbl in pairs(Config) do
        if type(tbl) == "table" then
            data[section] = {}
            for k, v in pairs(tbl) do
                if type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
                    data[section][k] = v
                elseif typeof(v) == "EnumItem" then
                    data[section][k] = v.Name
                end
            end
        end
    end
    return HttpService:JSONEncode(data)
end

local function saveConfig()
    local ok, err = pcall(function()
        local json = serializeConfig()
        if writefile then
            writefile(CONFIG_FILE, json)
        else
            LocalPlayer:SetAttribute("JIBCHEAT_Config", json)
        end
    end)
    print("[JIBCHEAT] config saved: " .. tostring(ok))
end

local function loadConfig()
    local ok, err = pcall(function()
        local json
        if readfile then
            json = readfile(CONFIG_FILE)
        else
            json = LocalPlayer:GetAttribute("JIBCHEAT_Config")
        end
        if not json then return end
        local data = HttpService:JSONDecode(json)
        for section, tbl in pairs(data) do
            if Config[section] and type(Config[section]) == "table" then
                for k, v in pairs(tbl) do
                    if Config[section][k] ~= nil then
                        if typeof(Config[section][k]) == "EnumItem" then
                            local enumType = Config[section][k].EnumType
                            local ok2, enumVal = pcall(function() return enumType[v] end)
                            if ok2 then Config[section][k] = enumVal end
                        else
                            Config[section][k] = v
                        end
                    end
                end
            end
        end
    end)
    print("[JIBCHEAT] config loaded: " .. tostring(ok))
end

-- ============================================================
-- KEYBIND HELPER
-- ============================================================

local _awaitingKeybind = nil

local function setKeybind(name, keyCode)
    Config.Keybinds[name] = keyCode
    print("[JIBCHEAT] keybind " .. name .. " -> " .. tostring(keyCode))
end

-- ============================================================
-- UNLOAD
-- ============================================================

local function unload()
    if _unloaded then return end
    _unloaded = true
    print("[JIBCHEAT] unloading...")
    for _, conn in ipairs(_connections) do
        pcall(function() conn:Disconnect() end)
    end
    _connections = {}
    pcall(function()
        for _, gui in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and (gui.Name:find("JIBCHEAT") or gui.Name:find("JIB_")) then
                gui:Destroy()
            end
        end
    end)
    pcall(function()
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "JIB_VIZ" then obj:Destroy() end
        end
    end)
    if _flyBV then _flyBV:Destroy() end
    if _flyBG then _flyBG:Destroy() end
    print("[JIBCHEAT] unloaded.")
end

-- ============================================================
-- PANIC
-- ============================================================

local function panic()
    for _, tbl in pairs(Config) do
        if type(tbl) == "table" then
            for k, v in pairs(tbl) do
                if type(v) == "boolean" then tbl[k] = false end
            end
        end
    end
    print("[JIBCHEAT] PANIC — all disabled")
end

-- ============================================================
-- MENU TOGGLE
-- ============================================================

local function _toggleMenu()
    if tick() - _lastToggle < 0.25 then return end
    _lastToggle = tick()
    _menuOpen = not _menuOpen
    if _menuOpen then
        if _menuShowFn then _menuShowFn() end
    else
        if _menuHideFn then _menuHideFn() end
    end
end

-- ============================================================
-- INPUT BINDINGS
-- ============================================================

addConn(UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if _awaitingKeybind then
        if input.KeyCode ~= Enum.KeyCode.Escape then
            setKeybind(_awaitingKeybind, input.KeyCode)
        end
        _awaitingKeybind = nil
        return
    end
    local kc = input.KeyCode
    if kc == Config.Keybinds.ToggleMenu then
        _toggleMenu()
    elseif kc == Config.Keybinds.HideMenu then
        if _menuOpen then _toggleMenu() end
    elseif kc == Config.Keybinds.Panic then
        panic()
    elseif kc == Config.Keybinds.Unload then
        unload()
    elseif kc == Config.Keybinds.SaveConfig then
        saveConfig()
    elseif kc == Config.Keybinds.LoadConfig then
        loadConfig()
    end
end))

-- ============================================================
-- CLEAN OLD GUIS
-- ============================================================

pcall(function()
    for _, gui in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
        if gui:IsA("ScreenGui") and (gui.Name:find("JIBCHEAT") or gui.Name:find("JIB_")) then
            gui:Destroy()
        end
    end
end)

-- ============================================================
-- ANIMATION HELPERS
-- ============================================================

local function tween(obj, props, duration, style, dir)
    local info = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    )
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function fadeIn(obj, duration)
    obj.BackgroundTransparency = 1
    tween(obj, {BackgroundTransparency = 0}, duration or 0.25)
end

local function popIn(obj, duration)
    local origSize = obj.Size
    obj.Size = UDim2.new(0, 0, 0, 0)
    tween(obj, {Size = origSize}, duration or 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function slideIn(obj, fromPos, duration)
    local origPos = obj.Position
    obj.Position = fromPos
    tween(obj, {Position = origPos}, duration or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
end

local function pulse(obj, scale)
    local orig = obj.Size
    tween(obj, {Size = UDim2.new(orig.X.Scale * (scale or 1.05), orig.X.Offset * (scale or 1.05),
        orig.Y.Scale * (scale or 1.05), orig.Y.Offset * (scale or 1.05))}, 0.1,
        Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.delay(0.1, function()
        tween(obj, {Size = orig}, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    end)
end

-- ============================================================
-- BUILD MENU
-- ============================================================

local menuOK, menuErr = pcall(function()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JIBCHEAT"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true) end)

-- ============================================================
-- OPEN BUTTON
-- ============================================================

local OpenButton = Instance.new("TextButton")
OpenButton.Text = "JIB"
OpenButton.Size = UDim2.new(0, 62, 0, 32)
OpenButton.Position = UDim2.new(0, 12, 0, 12)
OpenButton.BackgroundColor3 = Theme.BgPanel
OpenButton.TextColor3 = Theme.Accent
OpenButton.Font = Theme.FontBold
OpenButton.TextSize = 14
OpenButton.AutoButtonColor = false
OpenButton.Parent = ScreenGui
Instance.new("UICorner").Parent = OpenButton
local OpenStroke = Instance.new("UIStroke")
OpenStroke.Color = Theme.Accent
OpenStroke.Thickness = 1.5
OpenStroke.Transparency = 0.35
OpenStroke.Parent = OpenButton

OpenButton.MouseEnter:Connect(function()
    tween(OpenButton, {BackgroundColor3 = Theme.BgHover, Size = UDim2.new(0, 66, 0, 36)}, 0.15)
end)
OpenButton.MouseLeave:Connect(function()
    tween(OpenButton, {BackgroundColor3 = Theme.BgPanel, Size = UDim2.new(0, 62, 0, 32)}, 0.15)
end)

-- ============================================================
-- WINDOW
-- ============================================================

local Window = Instance.new("Frame")
Window.Size = UDim2.new(0, 980, 0, 660)
Window.Position = UDim2.new(0.5, -490, 0.5, -330)
Window.BackgroundColor3 = Theme.BgDeep
Window.BorderSizePixel = 0
Window.Visible = false
Window.Active = true
Window.ClipsDescendants = true
Window.Parent = ScreenGui
Instance.new("UICorner").Parent = Window
local WindowStroke = Instance.new("UIStroke")
WindowStroke.Color = Theme.Accent
WindowStroke.Thickness = 1.5
WindowStroke.Transparency = 0.55
WindowStroke.Parent = Window

local function cornerBar(pos, size)
    local f = Instance.new("Frame")
    f.Size = size; f.Position = pos
    f.BackgroundColor3 = Theme.Accent
    f.BorderSizePixel = 0; f.ZIndex = 3; f.Parent = Window
    Instance.new("UICorner").Parent = f
end
cornerBar(UDim2.new(0, 0, 0, 0), UDim2.new(0, 60, 0, 3))
cornerBar(UDim2.new(0, 0, 0, 0), UDim2.new(0, 3, 0, 60))
cornerBar(UDim2.new(1, -60, 1, -3), UDim2.new(0, 60, 0, 3))
cornerBar(UDim2.new(1, -3, 1, -60), UDim2.new(0, 3, 0, 60))

-- ============================================================
-- TOP BAR
-- ============================================================

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Theme.BgPanel
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = Window
Instance.new("UICorner").Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Text = "JIBCHEAT // ROB RUN"
Title.Size = UDim2.new(0, 300, 1, 0)
Title.Position = UDim2.new(0, 16, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Theme.Accent
Title.Font = Theme.FontBold
Title.TextSize = 15
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "X"
CloseBtn.Size = UDim2.new(0, 32, 0, 32)
CloseBtn.Position = UDim2.new(1, -40, 0.5, -16)
CloseBtn.BackgroundColor3 = Theme.BgPanel2
CloseBtn.TextColor3 = Theme.TextDim
CloseBtn.Font = Theme.FontBold
CloseBtn.TextSize = 14
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TopBar
Instance.new("UICorner").Parent = CloseBtn
CloseBtn.MouseEnter:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = Theme.Red, TextColor3 = Theme.Text}, 0.15)
end)
CloseBtn.MouseLeave:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = Theme.BgPanel2, TextColor3 = Theme.TextDim}, 0.15)
end)

-- ============================================================
-- SIDEBAR
-- ============================================================

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 190, 1, -48)
Sidebar.Position = UDim2.new(0, 0, 0, 48)
Sidebar.BackgroundColor3 = Theme.BgPanel
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Window
local SidebarLayout = Instance.new("UIListLayout")
SidebarLayout.Padding = UDim.new(0, 4)
SidebarLayout.Parent = Sidebar
local SidebarPad = Instance.new("UIPadding")
SidebarPad.PaddingTop = UDim.new(0, 10)
SidebarPad.PaddingLeft = UDim.new(0, 10)
SidebarPad.PaddingRight = UDim.new(0, 10)
SidebarPad.Parent = Sidebar

-- ============================================================
-- CONTENT
-- ============================================================

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -190, 1, -48)
Content.Position = UDim2.new(0, 190, 0, 48)
Content.BackgroundColor3 = Theme.BgDeep
Content.BorderSizePixel = 0
Content.Parent = Window

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -24, 1, -24)
Scroll.Position = UDim2.new(0, 12, 0, 12)
Scroll.BackgroundTransparency = 1
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Theme.Accent
Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
Scroll.BorderSizePixel = 0
Scroll.Parent = Content
local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 8)
ListLayout.Parent = Scroll
local Padding = Instance.new("UIPadding")
Padding.PaddingLeft = UDim.new(0, 8)
Padding.PaddingTop = UDim.new(0, 6)
Padding.PaddingRight = UDim.new(0, 8)
Padding.PaddingBottom = UDim.new(0, 10)
Padding.Parent = Scroll

-- ============================================================
-- VALUE HELPERS
-- ============================================================

local function getValue(path)
    local a, b = path:match("^(%w+)%.(%w+)$")
    if a and b and Config[a] then return Config[a][b] end
end
local function setValue(path, value)
    local a, b = path:match("^(%w+)%.(%w+)$")
    if a and b and Config[a] then Config[a][b] = value end
end

-- ============================================================
-- UI COMPONENTS
-- ============================================================

local function makeHeader(text, parent)
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 34)
    wrap.BackgroundTransparency = 1
    wrap.Parent = parent
    local h = Instance.new("TextLabel")
    h.Text = "▎ " .. text
    h.Size = UDim2.new(1, 0, 1, 0)
    h.BackgroundTransparency = 1
    h.TextColor3 = Theme.Accent
    h.Font = Theme.FontBold
    h.TextSize = 14
    h.TextXAlignment = Enum.TextXAlignment.Left
    h.Parent = wrap
    return wrap
end

local function makeToggle(label, path, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundColor3 = Theme.BgPanel
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner").Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Theme.Text
    lbl.Font = Theme.Font
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local sw = Instance.new("TextButton")
    sw.Text = ""
    sw.Size = UDim2.new(0, 46, 0, 22)
    sw.Position = UDim2.new(1, -60, 0.5, -11)
    sw.BackgroundColor3 = Theme.BgPanel2
    sw.BorderSizePixel = 0
    sw.AutoButtonColor = false
    sw.Parent = row
    Instance.new("UICorner").Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 3, 0.5, 0)
    knob.BackgroundColor3 = Theme.TextMute
    knob.BorderSizePixel = 0
    knob.Parent = sw
    Instance.new("UICorner").Parent = knob

    local function refresh()
        if getValue(path) then
            tween(sw, {BackgroundColor3 = Theme.Accent}, 0.15)
            tween(knob, {Position = UDim2.new(1, -19, 0.5, 0), BackgroundColor3 = Theme.Text}, 0.15)
        else
            tween(sw, {BackgroundColor3 = Theme.BgPanel2}, 0.15)
            tween(knob, {Position = UDim2.new(0, 3, 0.5, 0), BackgroundColor3 = Theme.TextMute}, 0.15)
        end
    end
    refresh()

    sw.MouseButton1Click:Connect(function()
        setValue(path, not getValue(path))
        refresh()
        pulse(sw, 1.1)
    end)

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgHover}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgPanel}, 0.12)
    end)
end

local function makeSlider(label, path, min, max, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 50)
    row.BackgroundColor3 = Theme.BgPanel
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner").Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(1, -80, 0, 18)
    lbl.Position = UDim2.new(0, 14, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Theme.Text
    lbl.Font = Theme.Font
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 70, 0, 18)
    valLbl.Position = UDim2.new(1, -84, 0, 4)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = Theme.Accent
    valLbl.Font = Theme.FontBold
    valLbl.TextSize = 13
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -28, 0, 6)
    bar.Position = UDim2.new(0, 14, 0, 36)
    bar.BackgroundColor3 = Theme.BgPanel2
    bar.BorderSizePixel = 0
    bar.Active = true
    bar.Parent = row
    Instance.new("UICorner").Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner").Parent = fill

    local function refresh()
        local v = getValue(path) or min
        valLbl.Text = string.format("%.2f", v)
        local pct = (v - min) / (max - min)
        tween(fill, {Size = UDim2.new(pct, 0, 1, 0)}, 0.08)
    end
    refresh()

    local dragging = false
    local function setFromX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        setValue(path, min + (max - min) * rel)
        refresh()
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setFromX(input.Position.X)
        end
    end)
    addConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end))
    addConn(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
        end
    end))

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgHover}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgPanel}, 0.12)
    end)
end

local function makeDropdown(label, path, options, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 62)
    row.BackgroundColor3 = Theme.BgPanel
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner").Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(1, -14, 0, 20)
    lbl.Position = UDim2.new(0, 14, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Theme.Text
    lbl.Font = Theme.Font
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -28, 0, 28)
    btn.Position = UDim2.new(0, 14, 0, 28)
    btn.BackgroundColor3 = Theme.BgPanel2
    btn.TextColor3 = Theme.Accent
    btn.Font = Theme.FontBold
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = row
    Instance.new("UICorner").Parent = btn

    local function refresh() btn.Text = "  " .. tostring(getValue(path)) .. "  ▾" end
    refresh()

    local menu = Instance.new("Frame")
    menu.Size = UDim2.new(1, -28, 0, #options * 28)
    menu.Position = UDim2.new(0, 14, 0, 58)
    menu.BackgroundColor3 = Theme.BgPanel2
    menu.BorderSizePixel = 0
    menu.Visible = false
    menu.ZIndex = 10
    menu.Parent = row
    Instance.new("UICorner").Parent = menu

    for i, opt in ipairs(options) do
        local o = Instance.new("TextButton")
        o.Text = "  " .. opt
        o.Size = UDim2.new(1, 0, 0, 28)
        o.Position = UDim2.new(0, 0, 0, (i - 1) * 28)
        o.BackgroundTransparency = 1
        o.TextColor3 = Theme.Text
        o.Font = Theme.Font
        o.TextSize = 12
        o.TextXAlignment = Enum.TextXAlignment.Left
        o.AutoButtonColor = false
        o.Parent = menu
        o.MouseEnter:Connect(function()
            tween(o, {BackgroundTransparency = 0, BackgroundColor3 = Theme.BgHover}, 0.1)
        end)
        o.MouseLeave:Connect(function()
            tween(o, {BackgroundTransparency = 1}, 0.1)
        end)
        o.MouseButton1Click:Connect(function()
            setValue(path, opt)
            refresh()
            menu.Visible = false
        end)
    end

    btn.MouseButton1Click:Connect(function()
        menu.Visible = not menu.Visible
    end)

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgHover}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgPanel}, 0.12)
    end)
end

local function makeButton(text, fn, parent, color)
    local b = Instance.new("TextButton")
    b.Text = text
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = color or Theme.BgPanel
    b.TextColor3 = Theme.Text
    b.Font = Theme.FontBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = parent
    Instance.new("UICorner").Parent = b
    local stroke = Instance.new("UIStroke")
    stroke.Color = color == Theme.Red and Theme.Red or Theme.Accent
    stroke.Thickness = 1
    stroke.Transparency = 0.5
    stroke.Parent = b
    b.MouseButton1Click:Connect(function()
        pulse(b, 1.03)
        fn()
    end)
    b.MouseEnter:Connect(function()
        tween(b, {BackgroundColor3 = Theme.BgHover}, 0.12)
    end)
    b.MouseLeave:Connect(function()
        tween(b, {BackgroundColor3 = color or Theme.BgPanel}, 0.12)
    end)
end

local function makeKeybind(label, keyName, parent)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Theme.BgPanel
    row.BorderSizePixel = 0
    row.Parent = parent
    Instance.new("UICorner").Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.Size = UDim2.new(1, -100, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.TextColor3 = Theme.Text
    lbl.Font = Theme.Font
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 80, 0, 26)
    btn.Position = UDim2.new(1, -90, 0.5, -13)
    btn.BackgroundColor3 = Theme.BgPanel2
    btn.TextColor3 = Theme.Accent
    btn.Font = Theme.FontBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.Parent = row
    Instance.new("UICorner").Parent = btn

    local function refresh()
        btn.Text = tostring(Config.Keybinds[keyName])
    end
    refresh()

    btn.MouseButton1Click:Connect(function()
        _awaitingKeybind = keyName
        btn.Text = "PRESS KEY..."
        btn.TextColor3 = Theme.Hot
    end)

    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgHover}, 0.12)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = Theme.BgPanel}, 0.12)
    end)

    -- refresh periodically while awaiting
    addConn(RunService.RenderStepped:Connect(function()
        if _awaitingKeybind ~= keyName and btn.Text == "PRESS KEY..." then
            btn.TextColor3 = Theme.Accent
            refresh()
        end
    end))
end

local function clearScroll()
    for _, c in ipairs(Scroll:GetChildren()) do
        if c ~= ListLayout and c ~= Padding then c:Destroy() end
    end
end

-- ============================================================
-- PAGES
-- ============================================================

local Pages = {}

Pages["Aimbot"] = function()
    clearScroll()
    makeHeader("AIMBOT // HOLD RIGHT MOUSE", Scroll)
    makeToggle("Enable Aimbot", "Aimbot.Enabled", Scroll)
    makeDropdown("Target Mode", "Aimbot.TargetMode", {"Crosshair", "Distance"}, Scroll)
    makeDropdown("Priority Bone", "Aimbot.Priority", {"Head", "Torso", "Body"}, Scroll)
    makeToggle("Target Players", "Aimbot.PlayerTarget", Scroll)
    makeToggle("Team Check", "Aimbot.TeamCheck", Scroll)
    makeSlider("Smoothing", "Aimbot.Smoothing", 0.05, 1.0, Scroll)
    makeSlider("FOV", "Aimbot.FOV", 20, 500, Scroll)
    makeSlider("Max Distance", "Aimbot.MaxDistance", 50, 3000, Scroll)
    makeToggle("Prediction", "Aimbot.Prediction", Scroll)
    makeSlider("Prediction Strength", "Aimbot.PredictionStrength", 0, 5, Scroll)
end

Pages["Aim Assist"] = function()
    clearScroll()
    makeHeader("AIM ASSIST // HOLD RIGHT MOUSE", Scroll)
    makeToggle("Enable Aim Assist", "AimAssist.Enabled", Scroll)
    makeSlider("Strength", "AimAssist.Strength", 0, 1, Scroll)
    makeSlider("FOV", "AimAssist.FOV", 10, 500, Scroll)
    makeDropdown("Priority", "AimAssist.Priority", {"Head", "Torso", "Body"}, Scroll)
end

Pages["Magic Bullet"] = function()
    clearScroll()
    makeHeader("MAGIC BULLET // WALL PENETRATION", Scroll)
    makeToggle("Enable Magic Bullet", "MagicBullet.Enabled", Scroll)
    makeToggle("Target NPCs", "MagicBullet.NPCTarget", Scroll)
    makeToggle("Target Players", "MagicBullet.PlayerTarget", Scroll)
    makeDropdown("Target Bone", "MagicBullet.TargetBone", {"Head", "Torso", "HumanoidRootPart"}, Scroll)
    makeSlider("Penetration Power", "MagicBullet.PenetrationPower", 0.1, 3.0, Scroll)
    makeSlider("Max Wall Thickness", "MagicBullet.MaxThickness", 1, 20, Scroll)
    makeSlider("Max Penetrations", "MagicBullet.MaxPenetrations", 1, 10, Scroll)
    makeSlider("Damage Reduction/Wall", "MagicBullet.DamageReductionPerWall", 0, 0.9, Scroll)
    makeSlider("Max Distance", "MagicBullet.MaxDistance", 50, 3000, Scroll)
    makeToggle("Visualize Trajectory", "MagicBullet.Visualize", Scroll)
    makeToggle("Debug Mode", "MagicBullet.Debug", Scroll)
end

Pages["Silent Aim"] = function()
    clearScroll()
    makeHeader("SILENT AIM", Scroll)
    makeToggle("Enable Silent Aim", "SilentAim.Enabled", Scroll)
    makeDropdown("Bone Mode", "SilentAim.BoneMode", {"Head", "Torso", "Random"}, Scroll)
    makeDropdown("Priority", "SilentAim.Priority", {"Crosshair", "Distance"}, Scroll)
    makeToggle("NPC Target", "SilentAim.NPCTarget", Scroll)
    makeToggle("Player Target", "SilentAim.PlayerTarget", Scroll)
    makeToggle("Team Check", "SilentAim.TeamCheck", Scroll)
    makeToggle("Visibility Check", "SilentAim.VisibilityCheck", Scroll)
    makeToggle("Prediction", "SilentAim.Prediction", Scroll)
    makeSlider("Prediction Strength", "SilentAim.PredictionStrength", 0, 5, Scroll)
    makeSlider("FOV", "SilentAim.FOV", 20, 600, Scroll)
    makeToggle("Draw FOV Circle", "SilentAim.DrawFOV", Scroll)
    makeSlider("Max Distance", "SilentAim.MaxDistance", 50, 3000, Scroll)
    makeSlider("Hit Chance %", "SilentAim.HitChance", 0, 100, Scroll)
    makeToggle("Target Lock", "SilentAim.TargetLock", Scroll)
    makeToggle("Status Indicator", "SilentAim.StatusIndicator", Scroll)
end

Pages["Recoil"] = function()
    clearScroll()
    makeHeader("NO RECOIL", Scroll)
    makeToggle("Enable No Recoil", "Recoil.Enabled", Scroll)
    makeSlider("Vertical Control", "Recoil.Vertical", 0, 1, Scroll)
    makeSlider("Horizontal Control", "Recoil.Horizontal", 0, 1, Scroll)
    makeSlider("Strength", "Recoil.Strength", 0, 2, Scroll)
    makeSlider("Compensation", "Recoil.Compensation", 0, 2, Scroll)
    makeToggle("Camera Shake", "Recoil.CameraShake", Scroll)
    makeToggle("Visualize Recoil", "Recoil.Visualize", Scroll)
end

Pages["Weapons"] = function()
    clearScroll()
    makeHeader("WEAPON TUNING", Scroll)
    makeToggle("Enable Weapon Tuning", "WeaponTuning.Enabled", Scroll)
    makeSlider("Fire Rate Multiplier", "WeaponTuning.FireRate", 0.1, 10, Scroll)
    makeToggle("Rapid Fire", "WeaponTuning.RapidFire", Scroll)
    makeSlider("Rapid Fire Rate", "WeaponTuning.RapidFireRate", 0.01, 0.5, Scroll)
    makeToggle("Infinite Ammo", "WeaponTuning.InfiniteAmmo", Scroll)
    makeToggle("No Spread", "WeaponTuning.NoSpread", Scroll)
    makeSlider("Accuracy", "WeaponTuning.Accuracy", 0, 2, Scroll)
    makeToggle("Custom Damage", "WeaponTuning.UseCustomDamage", Scroll)
    makeSlider("Damage Value", "WeaponTuning.CustomDamage", 1, 500, Scroll)
    makeToggle("Instant Reload", "WeaponTuning.InstantReload", Scroll)
    makeSlider("Projectile Speed", "WeaponTuning.ProjectileSpeed", 0.1, 5, Scroll)
    makeSlider("Weapon Range", "WeaponTuning.WeaponRange", 0.1, 5, Scroll)
end

Pages["ESP"] = function()
    clearScroll()
    makeHeader("ESP // PLAYERS ONLY", Scroll)
    makeToggle("Enable ESP", "ESP.Enabled", Scroll)
    makeToggle("Box", "ESP.Box", Scroll)
    makeToggle("Skeleton", "ESP.Skeleton", Scroll)
    makeToggle("Name", "ESP.Name", Scroll)
    makeToggle("Distance", "ESP.Distance", Scroll)
    makeToggle("Health Text", "ESP.Health", Scroll)
    makeToggle("Health Bar", "ESP.HealthBar", Scroll)
    makeToggle("Head Dot", "ESP.HeadDot", Scroll)
    makeSlider("Max Distance", "ESP.MaxDistance", 50, 3000, Scroll)
end

Pages["Player"] = function()
    clearScroll()
    makeHeader("PLAYER", Scroll)
    makeToggle("God Mode", "Player.GodMode", Scroll)
    makeToggle("Infinite Health", "Player.InfiniteHealth", Scroll)
    makeSlider("Speed", "Player.Speed", 1, 200, Scroll)
    makeSlider("Jump Height", "Player.JumpHeight", 10, 500, Scroll)
end

Pages["Movement"] = function()
    clearScroll()
    makeHeader("MOVEMENT", Scroll)
    makeToggle("Noclip", "Movement.Noclip", Scroll)
    makeToggle("Fly", "Movement.Fly", Scroll)
    makeSlider("Fly Speed", "Movement.FlySpeed", 10, 300, Scroll)
    makeSlider("Speed", "Movement.Speed", 1, 500, Scroll)
    makeToggle("Freeze", "Movement.Freeze", Scroll)
end

Pages["Keybinds"] = function()
    clearScroll()
    makeHeader("KEYBINDS // CLICK TO REBIND", Scroll)
    makeKeybind("Toggle Menu", "ToggleMenu", Scroll)
    makeKeybind("Hide Menu", "HideMenu", Scroll)
    makeKeybind("Panic", "Panic", Scroll)
    makeKeybind("Unload", "Unload", Scroll)
    makeKeybind("Save Config", "SaveConfig", Scroll)
    makeKeybind("Load Config", "LoadConfig", Scroll)
end

Pages["Misc"] = function()
    clearScroll()
    makeHeader("MISC", Scroll)
    makeButton("SAVE CONFIG", saveConfig, Scroll, Theme.Accent)
    makeButton("LOAD CONFIG", loadConfig, Scroll, Theme.Accent)
    makeButton("PANIC — disable everything", panic, Scroll, Theme.Hot)
    makeButton("UNLOAD — remove menu & hooks", unload, Scroll, Theme.Red)
end

-- ============================================================
-- SIDEBAR NAVIGATION
-- ============================================================

local catOrder = {"Aimbot", "Aim Assist", "Magic Bullet", "Silent Aim", "Recoil", "Weapons", "ESP", "Player", "Movement", "Keybinds", "Misc"}
local sideButtons = {}

local function selectCategory(name)
    for cname, btn in pairs(sideButtons) do
        local active = (cname == name)
        tween(btn, {
            BackgroundColor3 = active and Theme.BgPanel2 or Theme.BgPanel,
            TextColor3 = active and Theme.Accent or Theme.TextDim,
        }, 0.15)
        tween(btn, {Size = active and UDim2.new(1, 0, 0, 36) or UDim2.new(1, 0, 0, 34)}, 0.15)
    end
    Pages[name]()
end

for _, name in ipairs(catOrder) do
    local btn = Instance.new("TextButton")
    btn.Text = name
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Theme.BgPanel
    btn.TextColor3 = Theme.TextDim
    btn.Font = Theme.FontBold
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = Sidebar
    Instance.new("UICorner").Parent = btn
    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 16)
    pad.Parent = btn

    btn.MouseButton1Click:Connect(function()
        selectCategory(name)
    end)
    btn.MouseEnter:Connect(function()
        if sideButtons[name] ~= btn or true then
            tween(btn, {BackgroundColor3 = Theme.BgHover}, 0.12)
        end
    end)
    btn.MouseLeave:Connect(function()
        -- only restore if not active
        local active = false
        for cname, b in pairs(sideButtons) do
            if b == btn and b.TextColor3 == Theme.Accent then active = true end
        end
        if not active then
            tween(btn, {BackgroundColor3 = Theme.BgPanel}, 0.12)
        end
    end)

    sideButtons[name] = btn
end

selectCategory("Aimbot")

-- ============================================================
-- FAKE CURSOR
-- ============================================================

local FakeCursor = Instance.new("ImageLabel")
FakeCursor.Size = UDim2.new(0, 24, 0, 24)
FakeCursor.BackgroundTransparency = 1
FakeCursor.Image = "rbxasset://textures/UI/Cursor.png"
FakeCursor.ImageColor3 = Theme.Accent
FakeCursor.ZIndex = 1000000
FakeCursor.Visible = false
FakeCursor.Parent = ScreenGui

-- ============================================================
-- MENU SHOW / HIDE
-- ============================================================

_menuShowFn = function()
    Window.Visible = true
    Window.Size = UDim2.new(0, 900, 0, 600)
    Window.Position = UDim2.new(0.5, -450, 0.5, -300)
    tween(Window, {Size = UDim2.new(0, 980, 0, 660), Position = UDim2.new(0.5, -490, 0.5, -330)}, 0.25,
        Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    tween(WindowStroke, {Transparency = 0.2}, 0.2)
    task.delay(0.3, function()
        tween(WindowStroke, {Transparency = 0.55}, 0.4)
    end)
    UserInputService.MouseIconEnabled = true
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

_menuHideFn = function()
    tween(Window, {Size = UDim2.new(0, 900, 0, 600), Position = UDim2.new(0.5, -450, 0.5, -300)}, 0.18,
        Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.18, function()
        Window.Visible = false
    end)
end

OpenButton.MouseButton1Click:Connect(function() _toggleMenu() end)
CloseBtn.MouseButton1Click:Connect(function() if _menuOpen then _toggleMenu() end end)

-- ============================================================
-- CURSOR / MOUSE LOOP
-- ============================================================

addConn(RunService.RenderStepped:Connect(function()
    if _menuOpen then
        if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
            UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        local pos = UserInputService:GetMouseLocation()
        FakeCursor.Position = UDim2.new(0, pos.X - 2, 0, pos.Y - 2)
        FakeCursor.Visible = true
    else
        FakeCursor.Visible = false
    end
end))

-- ============================================================
-- WINDOW DRAG
-- ============================================================

local dragging, dragStart, startPos
addConn(TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = input.Position; startPos = Window.Position
    end
end))
addConn(TopBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end))
addConn(UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end))

end)
if menuOK then print("[JIBCHEAT] menu OK") else print("[JIBCHEAT] MENU FAILED: " .. tostring(menuErr)) end

-- ============================================================
-- ESP SKELETONS
-- ============================================================

pcall(function()
local SKELETON_BONES = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"LowerTorso", "LeftUpperLeg"}, {"LowerTorso", "RightUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"}, {"RightUpperLeg", "RightLowerLeg"},
    {"UpperTorso", "LeftUpperArm"}, {"UpperTorso", "RightUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"}, {"RightUpperArm", "RightLowerArm"},
}
local playerESP = {}

local function findBone(char, name)
    if not char then return nil end
    local p = char:FindFirstChild(name)
    if p and p:IsA("BasePart") then return p end
    if name == "Torso" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("LowerTorso") end
    return nil
end

local function createPlayerESP(player)
    local data = {player = player, billboard = nil, headDot = nil, skeletonLines = {}}
    playerESP[player] = data
    local function setupChar(char)
        if data.billboard then data.billboard:Destroy() end
        data.skeletonLines = {}
        local hrp = char:WaitForChild("HumanoidRootPart", 5)
        if not hrp then return end
        local bb = Instance.new("BillboardGui")
        bb.Name = "JIBSKEL"
        bb.Adornee = hrp
        bb.Size = UDim2.new(0, 100, 0, 100)
        bb.AlwaysOnTop = true
        bb.ResetOnSpawn = false
        bb.Enabled = false
        bb.Parent = char
        data.billboard = bb
        local hd = Instance.new("Frame")
        hd.Size = UDim2.new(0, 4, 0, 4)
        hd.AnchorPoint = Vector2.new(0.5, 0.5)
        hd.BackgroundColor3 = Theme.Accent
        hd.BorderSizePixel = 0
        hd.Visible = false
        hd.Parent = bb
        Instance.new("UICorner").Parent = hd
        data.headDot = hd
        for i = 1, #SKELETON_BONES do
            local line = Instance.new("Frame")
            line.AnchorPoint = Vector2.new(0.5, 0.5)
            line.BackgroundColor3 = Config.ESP.SkeletonColor
            line.BorderSizePixel = 0
            line.Visible = false
            line.ZIndex = 2
            line.Parent = bb
            table.insert(data.skeletonLines, line)
        end
    end
    if player.Character then setupChar(player.Character) end
    addConn(player.CharacterAdded:Connect(setupChar))
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createPlayerESP(p) end
end
addConn(Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then createPlayerESP(p) end end))
addConn(Players.PlayerRemoving:Connect(function(p)
    local d = playerESP[p]
    if d and d.billboard then d.billboard:Destroy() end
    playerESP[p] = nil
end))

local function projectToBillboard(bonePos, adorneePart)
    local screenBone, onScreen = Camera:WorldToViewportPoint(bonePos)
    local screenCenter = Camera:WorldToViewportPoint(adorneePart.Position)
    if not onScreen then return nil end
    return Vector2.new(screenBone.X - screenCenter.X, screenBone.Y - screenCenter.Y)
end

local function drawLine(line, from, to)
    if not from or not to then line.Visible = false; return end
    local dx = to.X - from.X
    local dy = to.Y - from.Y
    local length = math.sqrt(dx * dx + dy * dy)
    if length < 0.5 then line.Visible = false; return end
    local angle = math.deg(math.atan2(dy, dx))
    line.Position = UDim2.new(0.5, (from.X + to.X) / 2, 0.5, (from.Y + to.Y) / 2)
    line.Size = UDim2.new(0, length, 0, 1.5)
    line.Rotation = angle
    line.BackgroundColor3 = Config.ESP.SkeletonColor
    line.Visible = true
end

addConn(RunService.RenderStepped:Connect(function()
    for player, data in pairs(playerESP) do
        if not Config.ESP.Enabled or not data.billboard then
            if data.billboard then data.billboard.Enabled = false end
            continue
        end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        if not char or not hum or not hrp or not head or hum.Health <= 0 then
            data.billboard.Enabled = false; continue
        end
        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
        if dist > Config.ESP.MaxDistance then data.billboard.Enabled = false; continue end
        data.billboard.Enabled = true
        if Config.ESP.Skeleton then
            for i, pair in ipairs(SKELETON_BONES) do
                local a = findBone(char, pair[1])
                local b = findBone(char, pair[2])
                local line = data.skeletonLines[i]
                if a and b and line then
                    local sa = projectToBillboard(a.Position, hrp)
                    local sb = projectToBillboard(b.Position, hrp)
                    if sa and sb then drawLine(line, sa, sb) else line.Visible = false end
                elseif line then
                    line.Visible = false
                end
            end
        else
            for _, l in ipairs(data.skeletonLines) do l.Visible = false end
        end
        if Config.ESP.HeadDot and data.headDot then
            local sh = projectToBillboard(head.Position + Vector3.new(0, 0.5, 0), hrp)
            if sh then data.headDot.Position = UDim2.new(0.5, sh.X, 0.5, sh.Y); data.headDot.Visible = true
            else data.headDot.Visible = false end
        elseif data.headDot then
            data.headDot.Visible = false
        end
    end
end))
end)
print("[JIBCHEAT] ESP skeletons loaded")

-- ============================================================
-- ESP TEXT
-- ============================================================

pcall(function()
local playerESPText = {}

local function createTextESP(player)
    local data = {player = player}
    playerESPText[player] = data
    local function setupChar(char)
        if data.bb then data.bb:Destroy() end
        local head = char:WaitForChild("Head", 5)
        if not head then return end
        local bb = Instance.new("BillboardGui")
        bb.Name = "JIBTEXT"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 140, 0, 70)
        bb.StudsOffset = Vector3.new(0, 2.4, 0)
        bb.AlwaysOnTop = true
        bb.ResetOnSpawn = false
        bb.Enabled = false
        bb.Parent = char
        data.bb = bb

        local nameLbl = Instance.new("TextLabel")
        nameLbl.Size = UDim2.new(1, 0, 0, 16)
        nameLbl.BackgroundTransparency = 1
        nameLbl.TextColor3 = Config.ESP.NameColor
        nameLbl.Font = Theme.FontBold
        nameLbl.TextSize = 14
        nameLbl.TextStrokeTransparency = 0.6
        nameLbl.Text = player.Name
        nameLbl.Visible = false
        nameLbl.Parent = bb
        data.nameLbl = nameLbl

        local healthBg = Instance.new("Frame")
        healthBg.Size = UDim2.new(0, 70, 0, 4)
        healthBg.Position = UDim2.new(0.5, -35, 0, 18)
        healthBg.BackgroundColor3 = Theme.BgPanel2
        healthBg.BorderSizePixel = 0
        healthBg.Visible = false
        healthBg.Parent = bb
        Instance.new("UICorner").Parent = healthBg
        data.healthBg = healthBg

        local healthFill = Instance.new("Frame")
        healthFill.Size = UDim2.new(1, 0, 1, 0)
        healthFill.BackgroundColor3 = Config.ESP.HealthColor
        healthFill.BorderSizePixel = 0
        healthFill.Parent = healthBg
        Instance.new("UICorner").Parent = healthFill
        data.healthFill = healthFill

        local healthTxt = Instance.new("TextLabel")
        healthTxt.Size = UDim2.new(1, 0, 0, 14)
        healthTxt.Position = UDim2.new(0, 0, 0, 24)
        healthTxt.BackgroundTransparency = 1
        healthTxt.TextColor3 = Config.ESP.HealthColor
        healthTxt.Font = Theme.FontMono
        healthTxt.TextSize = 12
        healthTxt.TextStrokeTransparency = 0.6
        healthTxt.Visible = false
        healthTxt.Parent = bb
        data.healthLbl = healthTxt

        local distLbl = Instance.new("TextLabel")
        distLbl.Size = UDim2.new(1, 0, 0, 14)
        distLbl.Position = UDim2.new(0, 0, 0, 40)
        distLbl.BackgroundTransparency = 1
        distLbl.TextColor3 = Config.ESP.DistanceColor
        distLbl.Font = Theme.FontMono
        distLbl.TextSize = 12
        distLbl.TextStrokeTransparency = 0.6
        distLbl.Visible = false
        distLbl.Parent = bb
        data.distLbl = distLbl
    end
    if player.Character then setupChar(player.Character) end
    addConn(player.CharacterAdded:Connect(setupChar))
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then createTextESP(p) end
end
addConn(Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then createTextESP(p) end end))
addConn(Players.PlayerRemoving:Connect(function(p)
    local d = playerESPText[p]
    if d and d.bb then d.bb:Destroy() end
    playerESPText[p] = nil
end))

addConn(RunService.RenderStepped:Connect(function()
    for player, data in pairs(playerESPText) do
        if not Config.ESP.Enabled or not data.bb then
            if data.bb then data.bb.Enabled = false end
            continue
        end
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not hum or not hrp or hum.Health <= 0 then
            data.bb.Enabled = false; continue
        end
        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
        if dist > Config.ESP.MaxDistance then data.bb.Enabled = false; continue end
        data.bb.Enabled = true
        if data.nameLbl then data.nameLbl.Visible = Config.ESP.Name; data.nameLbl.TextColor3 = Config.ESP.NameColor end
        if data.healthBg and data.healthFill then
            data.healthBg.Visible = Config.ESP.HealthBar
            local pct = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
            data.healthFill.Size = UDim2.new(pct, 0, 1, 0)
            data.healthFill.BackgroundColor3 = Color3.fromRGB(math.floor(255 * (1 - pct)), math.floor(255 * pct), 100)
        end
        if data.healthLbl then
            data.healthLbl.Visible = Config.ESP.Health
            data.healthLbl.TextColor3 = Config.ESP.HealthColor
            data.healthLbl.Text = string.format("%d / %d", math.floor(hum.Health), math.floor(hum.MaxHealth))
        end
        if data.distLbl then
            data.distLbl.Visible = Config.ESP.Distance
            data.distLbl.TextColor3 = Config.ESP.DistanceColor
            data.distLbl.Text = string.format("%d studs", math.floor(dist))
        end
    end
end))
end)
print("[JIBCHEAT] ESP text loaded")

-- ============================================================
-- COMBAT
-- ============================================================

pcall(function()
local Combat = {
    aimbotTarget = nil,
    magicBulletViz = {},
    silentAimFOV = nil,
    silentAimStatus = nil,
    originalFire = nil,
    rapidFireConn = nil,
}

local function isNPC(model)
    if not model:IsA("Model") then return false end
    if not model:FindFirstChildOfClass("Humanoid") then return false end
    return Players:GetPlayerFromCharacter(model) == nil
end

local function getTargetBone(char, mode)
    if not char then return nil end
    if mode == "Head" then return char:FindFirstChild("Head")
    elseif mode == "Torso" then return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    elseif mode == "Random" then
        local bones = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm"}
        return char:FindFirstChild(bones[math.random(1, #bones)]) or char:FindFirstChild("Head")
    else return char:FindFirstChild(mode) or char:FindFirstChild("Head") end
end

local function collectTargets(cfg)
    local list = {}
    if cfg.PlayerTarget then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and (not cfg.TeamCheck or p.Team ~= LocalPlayer.Team) then
                    table.insert(list, {char = p.Character, isPlayer = true, player = p})
                end
            end
        end
    end
    if cfg.NPCTarget then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and isNPC(obj) then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    table.insert(list, {char = obj, isPlayer = false})
                end
            end
        end
    end
    return list
end

local function pickSilentAimTarget()
    local sa = Config.SilentAim
    if not sa.Enabled then return nil end
    if sa.TargetLock and Combat.aimbotTarget then
        local char = Combat.aimbotTarget.char
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 and char.Parent then return Combat.aimbotTarget
        else Combat.aimbotTarget = nil end
    end
    local targets = collectTargets(sa)
    local center = Camera.ViewportSize / 2
    local best, bestScore = nil, math.huge
    for _, t in ipairs(targets) do
        local bone = getTargetBone(t.char, sa.BoneMode)
        if bone then
            local screen, onScreen = Camera:WorldToViewportPoint(bone.Position)
            local dist3D = (Camera.CFrame.Position - bone.Position).Magnitude
            if onScreen and dist3D <= sa.MaxDistance then
                local screenDist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                if screenDist <= sa.FOV then
                    local score = sa.Priority == "Crosshair" and screenDist or dist3D
                    if score < bestScore then
                        bestScore = score
                        best = {char = t.char, bone = bone, isPlayer = t.isPlayer, player = t.player}
                    end
                end
            end
        end
    end
    if best and sa.TargetLock then Combat.aimbotTarget = best end
    return best
end

local function buildMagicBulletRay(origin, targetPos, maxThickness, maxPenetrations)
    local mb = Config.MagicBullet
    local direction = (targetPos - origin).Unit
    local totalDistance = (targetPos - origin).Magnitude
    local currentOrigin = origin
    local penetratedParts = {}
    local lastHit = nil
    for step = 1, maxPenetrations + 1 do
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local excludeList = {LocalPlayer.Character}
        for _, p in ipairs(penetratedParts) do table.insert(excludeList, p) end
        params.FilterDescendantsInstances = excludeList
        local result = Workspace:Raycast(currentOrigin, direction * totalDistance, params)
        if not result then break end
        local hit = result.Instance
        local material = hit.Material
        local allowed = MATERIAL_TABLE[material] == true
        local model = hit:FindFirstAncestorOfClass("Model")
        if model and model:FindFirstChildOfClass("Humanoid") then
            lastHit = {position = result.Position, instance = hit, isTarget = true}
            break
        end
        if not allowed then
            lastHit = {position = result.Position, instance = hit, blocked = true, material = material}
            break
        end
        local exitParams = RaycastParams.new()
        exitParams.FilterType = Enum.RaycastFilterType.Exclude
        exitParams.FilterDescendantsInstances = {LocalPlayer.Character}
        local exitRay = Workspace:Raycast(result.Position + direction * 0.1, direction * maxThickness, exitParams)
        local thickness = maxThickness
        if exitRay and exitRay.Instance ~= hit then
            thickness = (exitRay.Position - result.Position).Magnitude
        end
        if thickness > maxThickness then
            lastHit = {position = result.Position, instance = hit, blocked = true, material = material, thickness = thickness}
            break
        end
        table.insert(penetratedParts, hit)
        currentOrigin = result.Position + direction * (thickness + 0.1)
        lastHit = {position = result.Position, instance = hit, penetrated = true, material = material}
        if step >= maxPenetrations then break end
    end
    return lastHit, penetratedParts
end

local function clearViz()
    for _, v in ipairs(Combat.magicBulletViz) do
        if v and v.Parent then v:Destroy() end
    end
    Combat.magicBulletViz = {}
end

local function addVizPart(from, to, color)
    local dist = (to - from).Magnitude
    if dist < 0.1 then return end
    local part = Instance.new("Part")
    part.Anchored = true
    part.CanCollide = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Transparency = 0.2
    part.Size = Vector3.new(0.15, 0.15, dist)
    part.CFrame = CFrame.lookAt((from + to) / 2, to)
    part.Parent = Workspace
    part.Name = "JIB_VIZ"
    table.insert(Combat.magicBulletViz, part)
end

local function visualizeBullet(origin, targetPos, lastHit, penetratedParts)
    local mb = Config.MagicBullet
    if not mb.Visualize then return end
    clearViz()
    local prevPos = origin
    for _, part in ipairs(penetratedParts) do
        local segEnd = part.Position + (targetPos - part.Position).Unit * 0.5
        addVizPart(prevPos, segEnd, mb.PenColor)
        prevPos = segEnd
    end
    if lastHit and lastHit.isTarget then
        addVizPart(prevPos, lastHit.position, mb.PenColor)
    elseif lastHit and lastHit.blocked then
        addVizPart(prevPos, lastHit.position, mb.BlockedColor)
    else
        addVizPart(prevPos, targetPos, mb.PenColor)
    end
    task.delay(1.5, clearViz)
end

if Camera and Camera.Fire then
    Combat.originalFire = Camera.Fire
    Camera.Fire = function(self, weaponName, ...)
        local args = {...}
        local sa = Config.SilentAim
        local mb = Config.MagicBullet
        if sa.Enabled then
            local target = pickSilentAimTarget()
            if target and math.random(1, 100) <= sa.HitChance then
                local targetPos = target.bone.Position
                if sa.Prediction then
                    local hrp = target.char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        targetPos = targetPos + hrp.AssemblyLinearVelocity * (sa.PredictionStrength * 0.016)
                    end
                end
                args[1] = Camera.CFrame.Position
                args[2] = (targetPos - Camera.CFrame.Position).Unit
                return Combat.originalFire(self, weaponName, unpack(args))
            end
        end
        if mb.Enabled then
            local target = pickSilentAimTarget()
            if not target then
                local targets = collectTargets(mb)
                local best, bestDist = nil, mb.MaxDistance
                for _, t in ipairs(targets) do
                    local bone = getTargetBone(t.char, mb.TargetBone)
                    if bone then
                        local d = (Camera.CFrame.Position - bone.Position).Magnitude
                        if d < bestDist then
                            bestDist = d
                            best = {char = t.char, bone = bone, isPlayer = t.isPlayer}
                        end
                    end
                end
                target = best
            end
            if target then
                local targetPos = target.bone.Position
                local lastHit, penetratedParts = buildMagicBulletRay(
                    Camera.CFrame.Position, targetPos, mb.MaxThickness, mb.MaxPenetrations
                )
                if lastHit and not lastHit.blocked then
                    visualizeBullet(Camera.CFrame.Position, targetPos, lastHit, penetratedParts)
                    args[1] = Camera.CFrame.Position
                    args[2] = (targetPos - Camera.CFrame.Position).Unit
                    if mb.Debug then
                        print(string.format("[JIBCHEAT] magic bullet: %d penetrations -> %s", #penetratedParts, target.char.Name))
                    end
                    return Combat.originalFire(self, weaponName, unpack(args))
                elseif lastHit and lastHit.blocked then
                    if mb.Debug then
                        print(string.format("[JIBCHEAT] magic bullet blocked: %s (%s)", lastHit.instance.Name, tostring(lastHit.material)))
                    end
                    visualizeBullet(Camera.CFrame.Position, targetPos, lastHit, penetratedParts)
                end
            end
        end
        if Config.Recoil.Enabled then
            local beforeCF = Camera.CFrame
            local result = Combat.originalFire(self, weaponName, unpack(args))
            task.defer(function()
                if Config.Recoil.Compensation > 0 then
                    local current = Camera.CFrame
                    local deltaPos = current.Position - beforeCF.Position
                    local deltaLook = current.LookVector - beforeCF.LookVector
                    local comp = Config.Recoil.Compensation
                    Camera.CFrame = CFrame.lookAt(
                        current.Position - deltaPos * comp,
                        current.Position - deltaPos * comp + (current.LookVector - deltaLook * comp)
                    )
                end
            end)
            return result
        end
        return Combat.originalFire(self, weaponName, unpack(args))
    end
    print("[JIBCHEAT] Camera.Fire overridden")
end

-- SILENT AIM FOV & STATUS
local statusGui = Instance.new("ScreenGui")
statusGui.Name = "JIB_SilentAimStatus"
statusGui.ResetOnSpawn = false
statusGui.IgnoreGuiInset = true
statusGui.DisplayOrder = 999997
statusGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(0, 200, 0, 26)
lbl.Position = UDim2.new(0, 90, 0, 12)
lbl.BackgroundColor3 = Theme.BgDeep
lbl.TextColor3 = Theme.TextDim
lbl.Font = Theme.FontBold
lbl.TextSize = 13
lbl.Text = "SILENT AIM: OFF"
lbl.Parent = statusGui
Instance.new("UICorner").Parent = lbl
local st = Instance.new("UIStroke")
st.Color = Theme.Accent
st.Thickness = 1
st.Parent = lbl
Combat.silentAimStatus = lbl

local fovGui = Instance.new("ScreenGui")
fovGui.Name = "JIB_SilentAimFOV"
fovGui.ResetOnSpawn = false
fovGui.IgnoreGuiInset = true
fovGui.DisplayOrder = 999996
fovGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
local circle = Instance.new("Frame")
circle.Size = UDim2.new(0, 300, 0, 300)
circle.Position = UDim2.new(0.5, -150, 0.5, -150)
circle.BackgroundTransparency = 1
circle.Parent = fovGui
local uiStroke = Instance.new("UIStroke")
uiStroke.Color = Theme.Accent
uiStroke.Thickness = 1.5
uiStroke.Transparency = 0.4
uiStroke.Parent = circle
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = circle
Combat.silentAimFOV = circle
Combat.silentAimFOVStroke = uiStroke

addConn(RunService.RenderStepped:Connect(function()
    local sa = Config.SilentAim
    if Combat.silentAimFOV then
        Combat.silentAimFOV.Visible = sa.Enabled and sa.DrawFOV
        if Combat.silentAimFOV.Visible then
            local size = sa.FOV * 2
            Combat.silentAimFOV.Size = UDim2.new(0, size, 0, size)
            Combat.silentAimFOV.Position = UDim2.new(0.5, -sa.FOV, 0.5, -sa.FOV)
            if Combat.silentAimFOVStroke then Combat.silentAimFOVStroke.Color = sa.FOVColor end
        end
    end
    if Combat.silentAimStatus then
        Combat.silentAimStatus.Visible = sa.StatusIndicator
        if sa.StatusIndicator then
            if sa.Enabled then
                Combat.silentAimStatus.Text = "SILENT AIM: ON"
                Combat.silentAimStatus.TextColor3 = Theme.Green
            else
                Combat.silentAimStatus.Text = "SILENT AIM: OFF"
                Combat.silentAimStatus.TextColor3 = Theme.TextDim
            end
        end
    end
end))

-- WEAPON TUNING (with rapid fire + infinite ammo + instant reload)
local function applyWeaponTuning(tool)
    if not tool then return end
    tool.ChildAdded:Connect(function(desc)
        -- no-op placeholder
    end)
    for _, desc in ipairs(tool:GetDescendants()) do
        if desc:IsA("RemoteEvent") and not desc:GetAttribute("JIBHooked") then
            local orig = desc.FireServer
            if orig then
                pcall(function()
                    desc.FireServer = function(self, ...)
                        local wt = Config.WeaponTuning
                        local args = {...}
                        if wt.UseCustomDamage and type(args[3]) == "number" then args[3] = wt.CustomDamage end
                        if wt.NoSpread and type(args[2]) == "Vector3" then args[2] = args[2].Unit end
                        if wt.ProjectileSpeed ~= 1 and type(args[4]) == "number" then args[4] = args[4] * wt.ProjectileSpeed end
                        if wt.WeaponRange ~= 1 and type(args[5]) == "number" then args[5] = args[5] * wt.WeaponRange end
                        return orig(self, unpack(args))
                    end
                    desc:SetAttribute("JIBHooked", true)
                end)
            end
        end
    end

    -- Rapid fire / infinite ammo / instant reload via attributes & loops
    if not tool:GetAttribute("JIBTuned") then
        tool:SetAttribute("JIBTuned", true)
        task.spawn(function()
            while tool.Parent do
                local wt = Config.WeaponTuning
                if wt.Enabled then
                    if wt.InfiniteAmmo then
                        pcall(function()
                            if tool:FindFirstChild("Ammo") then tool.Ammo.Value = 999999 end
                            for _, v in ipairs(tool:GetDescendants()) do
                                if v:IsA("IntValue") and v.Name:lower():find("ammo") then
                                    v.Value = 999999
                                end
                            end
                        end)
                    end
                    if wt.InstantReload then
                        pcall(function()
                            for _, v in ipairs(tool:GetDescendants()) do
                                if v:IsA("BoolValue") and v.Name:lower():find("reload") then
                                    v.Value = false
                                end
                            end
                        end)
                    end
                    if wt.RapidFire then
                        pcall(function()
                            if tool:FindFirstChild("Fire") and tool.Fire:IsA("RemoteEvent") then
                                tool.Fire:FireServer()
                            end
                        end)
                    end
                end
                task.wait(wt.RapidFire and wt.RapidFireRate or 0.1)
            end
        end)
    end
end

local function onCharacterAdded(char)
    char.ChildAdded:Connect(function(c)
        if c:IsA("Tool") then applyWeaponTuning(c) end
    end)
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") then applyWeaponTuning(c) end
    end
end
if LocalPlayer.Character then onCharacterAdded(LocalPlayer.Character) end
addConn(LocalPlayer.CharacterAdded:Connect(onCharacterAdded))
end)
print("[JIBCHEAT] combat loaded")

-- ============================================================
-- AIMBOT / AIM ASSIST
-- ============================================================

pcall(function()
local function isRMBHeld()
    return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
end

local function getAimbotBone(char, priority)
    if not char then return nil end
    if priority == "Head" then
        local h = char:FindFirstChild("Head")
        return h and h.Position
    elseif priority == "Torso" then
        local t = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        return t and t.Position
    else
        local hrp = char:FindFirstChild("HumanoidRootPart")
        return hrp and hrp.Position
    end
end

local function getBestAimbotTarget()
    local center = Camera.ViewportSize / 2
    local best, bestScore = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 and (not Config.Aimbot.TeamCheck or p.Team ~= LocalPlayer.Team) then
                local bonePos = getAimbotBone(p.Character, Config.Aimbot.Priority)
                if bonePos then
                    local screen, onScreen = Camera:WorldToViewportPoint(bonePos)
                    if onScreen then
                        local dist3D = (Camera.CFrame.Position - bonePos).Magnitude
                        if dist3D <= Config.Aimbot.MaxDistance then
                            local screenDist = (Vector2.new(screen.X, screen.Y) - center).Magnitude
                            if screenDist <= Config.Aimbot.FOV then
                                local score = Config.Aimbot.TargetMode == "Crosshair" and screenDist or dist3D
                                if score < bestScore then
                                    bestScore = score
                                    best = {char = p.Character, bone = bonePos}
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function snapCameraTo(targetPos, smoothing)
    local camPos = Camera.CFrame.Position
    local currentDir = Camera.CFrame.LookVector
    local desiredDir = (targetPos - camPos).Unit
    local newDir = currentDir:Lerp(desiredDir, math.clamp(smoothing, 0, 1))
    if newDir.Magnitude < 0.001 then return end
    newDir = newDir.Unit
    Camera.CFrame = CFrame.lookAt(camPos, camPos + newDir)
end

addConn(RunService.RenderStepped:Connect(function(dt)
    if _menuOpen then return end
    if not isRMBHeld() then return end
    if not Config.Aimbot.Enabled and not Config.AimAssist.Enabled then return end
    local best = getBestAimbotTarget()
    if not best then return end
    local targetPos = best.bone
    if Config.Aimbot.Prediction then
        local hrp = best.char:FindFirstChild("HumanoidRootPart")
        if hrp then
            targetPos = targetPos + hrp.AssemblyLinearVelocity * (Config.Aimbot.PredictionStrength * dt)
        end
    end
    if Config.Aimbot.Enabled then
        snapCameraTo(targetPos, Config.Aimbot.Smoothing)
    elseif Config.AimAssist.Enabled then
        snapCameraTo(targetPos, Config.AimAssist.Strength * 0.5)
    end
end))
end)
print("[JIBCHEAT] aimbot loaded")

-- ============================================================
-- PLAYER / MOVEMENT (incl. Fly)
-- ============================================================

pcall(function()
addConn(RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum then return end

    if Config.Movement.Freeze then
        hum.WalkSpeed = 0; hum.JumpPower = 0
    else
        hum.WalkSpeed = Config.Movement.Speed
        hum.JumpPower = Config.Player.JumpHeight
    end

    if Config.Player.InfiniteHealth then
        hum.MaxHealth = 1000; hum.Health = 1000
    end
    if Config.Player.GodMode then
        hum.Health = hum.MaxHealth
    end

    if Config.Movement.Noclip then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end

    -- FLY
    if hrp then
        if Config.Movement.Fly then
            if not _flyBV then
                _flyBV = Instance.new("BodyVelocity")
                _flyBV.Name = "JIB_FLY"
                _flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                _flyBV.Velocity = Vector3.zero
                _flyBV.Parent = hrp
                _flyBG = Instance.new("BodyGyro")
                _flyBG.Name = "JIB_FLY_GYRO"
                _flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                _flyBG.P = 10000
                _flyBG.D = 500
                _flyBG.Parent = hrp
            end
            _flyBV.Parent = hrp
            _flyBG.Parent = hrp
            _flyBG.CFrame = Camera.CFrame
            local moveDir = Vector3.zero
            local camCF = Camera.CFrame
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir += camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir -= camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir -= camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir += camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir += Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir -= Vector3.new(0, 1, 0) end
            if moveDir.Magnitude > 0 then
                moveDir = moveDir.Unit * Config.Movement.FlySpeed
            end
            _flyBV.Velocity = moveDir
        else
            if _flyBV then _flyBV:Destroy(); _flyBV = nil end
            if _flyBG then _flyBG:Destroy(); _flyBG = nil end
        end
    end
end))
end)
print("[JIBCHEAT] player/movement loaded")

-- ============================================================
-- AUTO LOAD CONFIG ON START
-- ============================================================

task.spawn(function()
    task.wait(0.5)
    loadConfig()
end)

-- ============================================================
-- BOOT MESSAGE
-- ============================================================

print("[JIBCHEAT] ALL DONE — " .. tostring(Config.Keybinds.ToggleMenu) .. " to open, " .. tostring(Config.Keybinds.Unload) .. " to unload")

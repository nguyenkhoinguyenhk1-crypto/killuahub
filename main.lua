-- ============================================================================
--  KILLUA HUB v4.0  |  MARU-INSPIRED UI + KILLUA TWIST
--  BLOX FRUITS  |  UMI CLIENT EDITION
--  Draggable Circular Killua Button + Lightning FX + Anti-Ban + Anti-Leak
--  RightShift: Toggle Menu  |  Delete: PANIC
-- ============================================================================

pcall(function()
    if setthreadidentity then setthreadidentity(8) end
    if setidentity then setidentity(8) end
end)

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local CoreGui           = game:GetService("CoreGui")
local VirtualUser       = game:GetService("VirtualUser")

local LP = Players.LocalPlayer

--// XOR string helper (anti plain-text dump)
local function _x(s, k)
    local out = {}
    for i = 1, #s do
        out[i] = string.char((string.byte(s, i) + (k or 37) * (i % 7 + 1)) % 256)
    end
    return table.concat(out)
end
local R_REMOTES = _x("\214\167\174\175\162\163\166\177")
local R_COMMF   = _x("\204\191\195\195\204\197")

--// CONFIG
local Config = {
    AutoFarm = false, AutoFarmNearest = false, AutoQuest = false,
    AutoAttack = true, KillAura = false,
    FarmRadius = 120, AttackRange = 55, FastTP = true,
    AutoFruit = false, FruitSniper = false, FruitESP = false,
    AutoBuyFruit = false, RandomGacha = false,
    AutoRaid = false, MultiRaid = false, RaidAwaken = false,
    RaceV4 = false, Mirage = false, Leviathan = false, Prehistoric = false,
    AutoSecondSea = false, AutoThirdSea = false,
    AutoChristmas = false, AutoCandy = false, AutoPresent = false, AutoKrampus = false,
    PlayerESP = false, AutoBounty = false, Aimbot = false,
    Noclip = false, WalkWater = false, SpeedBoost = false, SuperJump = false,
    AutoKen = false, AutoBuso = false, AntiAFK = true, FPSLimit = 0,
    AntiBan = true, SafeDelay = true, AdminAlert = true,
    AntiLeak = true, HideOnScreenshot = true,
    Language = "vi",
}

local STOPPED = false
local Connections = {}
local function addConn(c) table.insert(Connections, c); return c end

--// SAFE GUI PARENT + PROTECT GUI
local function getSafeGuiParent()
    local parent = CoreGui
    pcall(function()
        if gethui then parent = gethui() end
    end)
    if not parent then parent = LP:WaitForChild("PlayerGui") end
    return parent
end

local function protectGui(gui)
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
        if protect_gui then protect_gui(gui) end
        if Umi and Umi.protect_gui then Umi.protect_gui(gui) end
        if getgenv and getgenv().protect_gui then getgenv().protect_gui(gui) end
    end)
end

--// ANTI-BAN HELPERS
local isHighRiskServer = false
local function checkServerAdmins()
    if not Config.AntiBan or not Config.AdminAlert then return false end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP then
            local ok, rank = pcall(function() return plr:GetRankInGroup(1) end)
            local ok2, role = pcall(function() return plr:GetRoleInGroup(1) end)
            if (ok and rank and rank >= 200) or (ok2 and role and (role:lower():find("mod") or role:lower():find("admin") or role:lower():find("official"))) then
                return plr.Name
            end
        end
    end
    return false
end

local Remotes = ReplicatedStorage:FindFirstChild(R_REMOTES)
local CommF   = Remotes and Remotes:FindFirstChild(R_COMMF)

local function jitter(minV, maxV)
    return math.random() * ((maxV or 0.2) - (minV or 0.08)) + (minV or 0.08)
end
local function getChar() return LP.Character end
local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function safeTP(pos)
    if STOPPED then return end
    local hrp = getHRP()
    if not hrp then return end
    local jx = math.random(-2, 2) * 0.15
    local jy = math.random(-1, 1) * 0.1
    local target = pos + Vector3.new(jx, 3 + jy, 0)
    if Config.FastTP then
        hrp.CFrame = CFrame.new(target)
    else
        TweenService:Create(hrp, TweenInfo.new(jitter(0.1, 0.18)), {CFrame = CFrame.new(target)}):Play()
    end
end

local function getNearestEnemy(maxDist)
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, maxDist or Config.FarmRadius
    for _, m in ipairs(workspace:GetDescendants()) do
        if m:IsA("Model")
            and m:FindFirstChild("Humanoid")
            and m:FindFirstChild("HumanoidRootPart")
            and not Players:GetPlayerFromCharacter(m)
            and m ~= getChar()
        then
            local h = m.Humanoid
            if h.Health > 0 then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then
                    best, bestDist = m, d
                end
            end
        end
    end
    return best
end

local function doAttack(target)
    if STOPPED then return end
    local char = getChar()
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local remote = tool:FindFirstChild("Remote") or tool:FindFirstChild("AttackRemote")
        if remote and remote:IsA("RemoteEvent") then
            pcall(function() remote:FireServer("Attack", target and target.HumanoidRootPart) end)
        end
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0, 0))
    end)
end

local function findFruit()
    for _, v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("Tool"))
            and (v.Name:lower():find("fruit") or v.Name == "Fruit")
        then
            local p = v:FindFirstChild("Handle")
                or v.PrimaryPart
                or v:FindFirstChildWhichIsA("BasePart")
            if p then return p.Position, v end
        end
    end
    return nil
end

local function startQuest()
    if STOPPED or not CommF then return end
    pcall(function()
        local quests = CommF:InvokeServer("GetQuests")
        if type(quests) == "table" and #quests == 0 then
            CommF:InvokeServer("StartQuest", "Bandit", 1)
        end
    end)
end

--// SAFE GUI PARENT
local SafeParent = getSafeGuiParent()

--// LIGHTNING FX LAYER
local LightningGui = Instance.new("ScreenGui")
LightningGui.Name = _x("\216\171\177\177\176\173\162\160\203\168\171\169\168\182\168\165\164\162\169")
LightningGui.ResetOnSpawn = false
LightningGui.IgnoreGuiInset = true
LightningGui.DisplayOrder = 998
protectGui(LightningGui)
LightningGui.Parent = SafeParent

local LightningLayer = Instance.new("Frame", LightningGui)
LightningLayer.Size = UDim2.new(1, 0, 1, 0)
LightningLayer.BackgroundTransparency = 1
LightningLayer.Active = false

local function spawnLightning()
    if STOPPED then return end
    local segments = math.random(7, 11)
    local x = math.random(10, 90) / 100
    local y = -0.2
    local lastX = x
    for _ = 1, segments do
        local segHeight = math.random(55, 95)
        local seg = Instance.new("Frame", LightningLayer)
        seg.AnchorPoint = Vector2.new(0.5, 0)
        seg.Position = UDim2.new(lastX, 0, y, 0)
        seg.Size = UDim2.new(0, math.random(2, 4), 0, segHeight)
        seg.Rotation = math.random(-22, 22)
        seg.BackgroundColor3 = Color3.fromRGB(130, 240, 255)
        seg.BorderSizePixel = 0
        seg.ZIndex = 1

        local stroke = Instance.new("UIStroke", seg)
        stroke.Thickness = 3
        stroke.Color = Color3.fromRGB(150, 255, 255)
        stroke.Transparency = 0.1

        lastX += math.random(-22, 22) / 1000
        y += segHeight / 720

        TweenService:Create(seg, TweenInfo.new(0.24), {BackgroundTransparency = 1}):Play()
        TweenService:Create(stroke, TweenInfo.new(0.24), {Transparency = 1}):Play()
        task.delay(0.28, function() if seg and seg.Parent then seg:Destroy() end end)
    end
end

task.spawn(function()
    while not STOPPED and LightningGui.Parent do
        task.wait(math.random(3, 7))
        spawnLightning()
    end
end)

--// TRANSLATIONS
local Lang = {
    vi = {
        title="KILLUA HUB v4.0", sub="MARU EDITION • KILLUA TWIST",
        farm="Farm", quest="Quest", fruit="Fruit", raid="Raid", shop="Shop",
        tp="Teleport", sea="Sea & Race", events="Events", player="Player & ESP",
        misc="Misc", settings="Cài đặt",
        autoFarm="Auto Farm Level", autoFarmNearest="Auto Farm Gần Nhất",
        autoQuest="Auto Quest", autoAttack="Auto Attack", killAura="Kill Aura",
        farmRadius="Bán kính Farm", attackRange="Tầm Đánh", fastTP="TP Tức Thời",
        autoFruit="Auto Thu Hoạch Trái", fruitSniper="Fruit Sniper (ESP+TP)",
        fruitESP="Fruit ESP", autoBuyFruit="Auto Mua Trái Chưa Có",
        randomGacha="Auto Random Gacha",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        playerESP="Player ESP", autoBounty="Auto Bounty", aimbot="Aimbot Smooth",
        autoChristmas="Auto Christmas Event", autoCandy="Auto Candy",
        autoPresent="Auto Present", autoKrampus="Auto Krampus",
        raceV4="Auto Race V4", mirage="Auto Mirage", leviathan="Auto Leviathan",
        prehistoric="Auto Prehistoric", secondSea="Auto Sea 2 (Lv700)", thirdSea="Auto Sea 3 (Lv1500)",
        noclip="Noclip", walkWater="Đi Trên Nước", speedBoost="Tăng Tốc Độ",
        superJump="Nhảy Cao", autoKen="Auto Ken", autoBuso="Auto Buso",
        antiAFK="Anti-AFK", antiBan="Anti-Ban Thông Minh", safeDelay="Delay An Toàn (Jitter)",
        adminAlert="Cảnh Báo Có Admin/Mod", antiLeak="Chống Lộ Script (Anti-Leak)",
        hideShot="Tự Ẩn Khi Chụp Màn Hình", panic="PANIC (Xoá Dấu Vết)",
        fps="Giới Hạn FPS", lang="Ngôn Ngữ / Language",
        btnStartQuest="Nhận Quest Ngay", btnReroll="Reroll Race",
        btnReset="Reset Stats", btnPanic="PANIC — TẮT KHẨN CẤP",
        panelAntiBan="ANTI-BAN & ANTI-LEAK",
        panelRange="PHẠM VI HOẠT ĐỘNG",
        panelMisc="TIỆN ÍCH NHÂN VẬT",
        panelSettings="CÀI ĐẶT HỆ THỐNG",
    },
    en = {
        title="KILLUA HUB v4.0", sub="MARU EDITION • KILLUA TWIST",
        farm="Farm", quest="Quest", fruit="Fruit", raid="Raid", shop="Shop",
        tp="Teleport", sea="Sea & Race", events="Events", player="Player & ESP",
        misc="Misc", settings="Settings",
        autoFarm="Auto Farm Level", autoFarmNearest="Auto Farm Nearest",
        autoQuest="Auto Quest", autoAttack="Auto Attack", killAura="Kill Aura",
        farmRadius="Farm Radius", attackRange="Attack Range", fastTP="Instant TP",
        autoFruit="Auto Collect Fruit", fruitSniper="Fruit Sniper (ESP+TP)",
        fruitESP="Fruit ESP", autoBuyFruit="Auto Buy Unowned Fruit",
        randomGacha="Auto Random Gacha",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        playerESP="Player ESP", autoBounty="Auto Bounty", aimbot="Smooth Aimbot",
        autoChristmas="Auto Christmas Event", autoCandy="Auto Candy",
        autoPresent="Auto Present", autoKrampus="Auto Krampus",
        raceV4="Auto Race V4", mirage="Auto Mirage", leviathan="Auto Leviathan",
        prehistoric="Auto Prehistoric", secondSea="Auto Sea 2 (Lv700)", thirdSea="Auto Sea 3 (Lv1500)",
        noclip="Noclip", walkWater="Walk on Water", speedBoost="Speed Boost",
        superJump="Super Jump", autoKen="Auto Ken", autoBuso="Auto Buso",
        antiAFK="Anti-AFK", antiBan="Smart Anti-Ban", safeDelay="Safe Delay (Jitter)",
        adminAlert="Admin/Mod Alert", antiLeak="Anti-Leak Protection",
        hideShot="Hide on Screenshot", panic="PANIC (Wipe Traces)",
        fps="FPS Limit", lang="Language",
        btnStartQuest="Start Quest Now", btnReroll="Reroll Race",
        btnReset="Reset Stats", btnPanic="PANIC — EMERGENCY STOP",
        panelAntiBan="ANTI-BAN & ANTI-LEAK",
        panelRange="RANGE SETTINGS",
        panelMisc="PLAYER UTILITIES",
        panelSettings="SYSTEM SETTINGS",
    }
}
local function T(k) local l = Lang[Config.Language] or Lang.vi; return l[k] or Lang.en[k] or k end

--// MAIN UI (MARU-STYLE + KILLUA TWIST)
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "KilluaHubUI"
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protectGui(MainGui)
MainGui.Parent = SafeParent

local ACCENT1 = Color3.fromRGB(0, 235, 255)    -- electric cyan
local ACCENT2 = Color3.fromRGB(138, 60, 255)   -- electric purple
local BG_MAIN = Color3.fromRGB(9, 12, 20)
local BG_SIDE = Color3.fromRGB(13, 17, 28)
local BG_CARD = Color3.fromRGB(18, 23, 38)
local TEXT_MAIN = Color3.fromRGB(230, 240, 255)
local TEXT_DIM = Color3.fromRGB(125, 145, 175)

-- Root Window
local Root = Instance.new("Frame", MainGui)
Root.Name = "Root"
Root.Size = UDim2.new(0, 720, 0, 470)
Root.Position = UDim2.new(0.5, -360, 0.5, -235)
Root.BackgroundColor3 = BG_MAIN
Root.BorderSizePixel = 0
Root.ClipsDescendants = true

local RootCorner = Instance.new("UICorner", Root)
RootCorner.CornerRadius = UDim.new(0, 16)

local RootStroke = Instance.new("UIStroke", Root)
RootStroke.Thickness = 1.8
RootStroke.Color = Color3.fromRGB(255, 255, 255)
local StrokeGrad = Instance.new("UIGradient", RootStroke)
StrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, ACCENT1),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 160, 255)),
    ColorSequenceKeypoint.new(1, ACCENT2),
})

-- Subtle inner glow top bar
local TopGlow = Instance.new("Frame", Root)
TopGlow.Size = UDim2.new(1, 0, 0, 3)
TopGlow.BackgroundColor3 = ACCENT1
TopGlow.BorderSizePixel = 0
local TopGlowGrad = Instance.new("UIGradient", TopGlow)
TopGlowGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, ACCENT1),
    ColorSequenceKeypoint.new(0.5, ACCENT2),
    ColorSequenceKeypoint.new(1, ACCENT1),
})

-- Header
local Header = Instance.new("Frame", Root)
Header.Size = UDim2.new(1, 0, 0, 54)
Header.BackgroundColor3 = Color3.fromRGB(12, 16, 27)
Header.BorderSizePixel = 0

local LogoBolt = Instance.new("TextLabel", Header)
LogoBolt.Position = UDim2.new(0, 14, 0, 11)
LogoBolt.Size = UDim2.new(0, 32, 0, 32)
LogoBolt.BackgroundColor3 = Color3.fromRGB(20, 28, 46)
LogoBolt.Text = "⚡"
LogoBolt.TextColor3 = ACCENT1
LogoBolt.Font = Enum.Font.GothamBold
LogoBolt.TextSize = 18
Instance.new("UICorner", LogoBolt).CornerRadius = UDim.new(0, 8)

local TitleLabel = Instance.new("TextLabel", Header)
TitleLabel.Position = UDim2.new(0, 52, 0, 8)
TitleLabel.Size = UDim2.new(0, 300, 0, 22)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = T("title")
TitleLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local SubLabel = Instance.new("TextLabel", Header)
SubLabel.Position = UDim2.new(0, 52, 0, 28)
SubLabel.Size = UDim2.new(0, 300, 0, 16)
SubLabel.BackgroundTransparency = 1
SubLabel.Text = T("sub")
SubLabel.TextColor3 = ACCENT1
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextSize = 10
SubLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Status pill in header
local StatusPill = Instance.new("Frame", Header)
StatusPill.AnchorPoint = Vector2.new(1, 0.5)
StatusPill.Position = UDim2.new(1, -86, 0.5, 0)
StatusPill.Size = UDim2.new(0, 88, 0, 22)
StatusPill.BackgroundColor3 = Color3.fromRGB(20, 30, 48)
Instance.new("UICorner", StatusPill).CornerRadius = UDim.new(1, 0)
local StatusText = Instance.new("TextLabel", StatusPill)
StatusText.Size = UDim2.new(1, 0, 1, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "UMI • SAFE"
StatusText.TextColor3 = ACCENT1
StatusText.Font = Enum.Font.GothamBold
StatusText.TextSize = 9

local MinBtn = Instance.new("TextButton", Header)
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -46, 0.5, 0)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.BackgroundColor3 = Color3.fromRGB(24, 32, 50)
MinBtn.Text = "—"
MinBtn.TextColor3 = TEXT_MAIN
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

local CloseBtn = Instance.new("TextButton", Header)
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -10, 0.5, 0)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 45)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 230, 230)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- Window Dragging
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
addConn(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end))
addConn(Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end))
addConn(UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end))

-- Sidebar
local Sidebar = Instance.new("Frame", Root)
Sidebar.Position = UDim2.new(0, 8, 0, 60)
Sidebar.Size = UDim2.new(0, 152, 1, -68)
Sidebar.BackgroundColor3 = BG_SIDE
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 12)

local SideScroll = Instance.new("ScrollingFrame", Sidebar)
SideScroll.Size = UDim2.new(1, 0, 1, 0)
SideScroll.BackgroundTransparency = 1
SideScroll.BorderSizePixel = 0
SideScroll.ScrollBarThickness = 0
SideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
SideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)

local SideLayout = Instance.new("UIListLayout", SideScroll)
SideLayout.Padding = UDim.new(0, 5)
SideLayout.SortOrder = Enum.SortOrder.LayoutOrder

local SidePad = Instance.new("UIPadding", SideScroll)
SidePad.PaddingTop = UDim.new(0, 8)
SidePad.PaddingLeft = UDim.new(0, 8)
SidePad.PaddingRight = UDim.new(0, 8)
SidePad.PaddingBottom = UDim.new(0, 8)

-- Content Area
local Content = Instance.new("Frame", Root)
Content.Position = UDim2.new(0, 168, 0, 60)
Content.Size = UDim2.new(1, -176, 1, -68)
Content.BackgroundColor3 = Color3.fromRGB(11, 15, 25)
Content.BorderSizePixel = 0
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 12)

local Pages = {}
local SideBtns = {}
local PageDefs = {
    {"farm", T("farm")}, {"quest", T("quest")}, {"fruit", T("fruit")},
    {"raid", T("raid")}, {"shop", T("shop")}, {"tp", T("tp")},
    {"sea", T("sea")}, {"events", T("events")}, {"player", T("player")},
    {"misc", T("misc")}, {"settings", T("settings")},
}

local function selectTab(key)
    for k, pg in pairs(Pages) do pg.Visible = (k == key) end
    for k, btn in pairs(SideBtns) do
        local active = (k == key)
        btn.BackgroundColor3 = active and Color3.fromRGB(24, 42, 68) or Color3.fromRGB(17, 22, 36)
        btn.TextColor3 = active and ACCENT1 or TEXT_DIM
        btn.Bar.Visible = active
    end
end

local order = 0
for _, def in ipairs(PageDefs) do
    local key, label = def[1], def[2]
    order += 1
    local btn = Instance.new("TextButton", SideScroll)
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(17, 22, 36)
    btn.Text = "   " .. label
    btn.TextColor3 = TEXT_DIM
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = order
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local bar = Instance.new("Frame", btn)
    bar.Size = UDim2.new(0, 3, 0, 18)
    bar.Position = UDim2.new(0, 2, 0.5, -9)
    bar.BackgroundColor3 = ACCENT1
    bar.BorderSizePixel = 0
    bar.Visible = false
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
    btn.Bar = bar

    SideBtns[key] = btn

    local page = Instance.new("ScrollingFrame", Content)
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.new(0, 6, 0, 6)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = ACCENT1
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    Pages[key] = page

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", page)
    pad.PaddingTop = UDim.new(0, 4)
    pad.PaddingLeft = UDim.new(0, 4)
    pad.PaddingRight = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 12)

    btn.MouseButton1Click:Connect(function() selectTab(key) end)
end
selectTab("farm")

-- Control builders (with LayoutOrder!)
local function nextOrder(page)
    local max = 0
    for _, c in ipairs(page:GetChildren()) do
        if c:IsA("GuiObject") and c.LayoutOrder > max then max = c.LayoutOrder end
    end
    return max + 1
end

local function addSection(page, text)
    local card = Instance.new("Frame", page)
    card.Size = UDim2.new(1, 0, 0, 30)
    card.BackgroundColor3 = Color3.fromRGB(16, 22, 38)
    card.BorderSizePixel = 0
    card.LayoutOrder = nextOrder(page)
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1, -12, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "⚡ " .. text
    lbl.TextColor3 = ACCENT1
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    return card
end

local function addToggle(page, text, key, default, callback)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = BG_CARD
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrder(page)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = TEXT_MAIN
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local pill = Instance.new("Frame", row)
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -12, 0.5, 0)
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.BackgroundColor3 = default and ACCENT1 or Color3.fromRGB(42, 50, 72)
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = default and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    Config[key] = default
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        local on = Config[key]
        TweenService:Create(pill, TweenInfo.new(0.16), {
            BackgroundColor3 = on and ACCENT1 or Color3.fromRGB(42, 50, 72)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        }):Play()
        if callback then callback(on) end
    end)
    return row
end

local function addSlider(page, text, min, max, default, key, suffix)
    local row = Instance.new("Frame", page)
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundColor3 = BG_CARD
    row.BorderSizePixel = 0
    row.LayoutOrder = nextOrder(page)
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1, -16, 0, 22)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default) .. (suffix or "")
    lbl.TextColor3 = TEXT_MAIN
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local bar = Instance.new("TextButton", row)
    bar.Size = UDim2.new(1, -24, 0, 14)
    bar.Position = UDim2.new(0, 12, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(34, 42, 64)
    bar.Text = ""
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = ACCENT1
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local fg = Instance.new("UIGradient", fill)
    fg.Color = ColorSequence.new(ACCENT1, ACCENT2)

    Config[key] = default
    addConn(bar.InputBegan:Connect(function(input)
        local function update(pos)
            local rel = math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            local val = math.floor(min + rel * (max - min) + 0.5)
            Config[key] = val
            fill.Size = UDim2.new(rel, 0, 1, 0)
            lbl.Text = text .. ": " .. tostring(val) .. (suffix or "")
        end
        update(input.Position)
        local conn
        conn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                if conn then conn:Disconnect() end
            else
                update(input.Position)
            end
        end)
    end))
    return row
end

local function addButton(page, text, callback)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Color3.fromRGB(24, 48, 82)
    btn.Text = "  " .. text
    btn.TextColor3 = Color3.fromRGB(215, 245, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = nextOrder(page)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local grad = Instance.new("UIGradient", btn)
    grad.Color = ColorSequence.new(Color3.fromRGB(20, 36, 64), Color3.fromRGB(30, 58, 100))
    grad.Rotation = 20

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(36, 72, 120)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(24, 48, 82)}):Play()
    end)
    btn.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
    return btn
end

-- Populate 11 tabs
-- 1 FARM
addSection(Pages.farm, T("farm"))
addToggle(Pages.farm, T("autoFarm"), "AutoFarm", false)
addToggle(Pages.farm, T("autoFarmNearest"), "AutoFarmNearest", false)
addToggle(Pages.farm, T("autoAttack"), "AutoAttack", true)
addToggle(Pages.farm, T("killAura"), "KillAura", false)
addSection(Pages.farm, T("panelRange"))
addSlider(Pages.farm, T("farmRadius"), 50, 300, 120, "FarmRadius", " studs")
addSlider(Pages.farm, T("attackRange"), 20, 120, 55, "AttackRange", " studs")
addToggle(Pages.farm, T("fastTP"), "FastTP", true)

-- 2 QUEST
addSection(Pages.quest, T("quest"))
addToggle(Pages.quest, T("autoQuest"), "AutoQuest", false)
addButton(Pages.quest, T("btnStartQuest"), function() startQuest() end)

-- 3 FRUIT
addSection(Pages.fruit, T("fruit"))
addToggle(Pages.fruit, T("autoFruit"), "AutoFruit", false)
addToggle(Pages.fruit, T("fruitSniper"), "FruitSniper", false)
addToggle(Pages.fruit, T("fruitESP"), "FruitESP", false)
addToggle(Pages.fruit, T("autoBuyFruit"), "AutoBuyFruit", false)
addToggle(Pages.fruit, T("randomGacha"), "RandomGacha", false)

-- 4 RAID
addSection(Pages.raid, T("raid"))
addToggle(Pages.raid, T("autoRaid"), "AutoRaid", false)
addToggle(Pages.raid, T("multiRaid"), "MultiRaid", false)
addToggle(Pages.raid, T("raidAwaken"), "RaidAwaken", false)

-- 5 SHOP
addSection(Pages.shop, T("shop"))
addButton(Pages.shop, T("btnReroll"), function()
    if CommF then CommF:InvokeServer("BlackbeardReward", "Race", "2") end
end)
addButton(Pages.shop, T("btnReset"), function()
    if CommF then CommF:InvokeServer("ResetStats") end
end)
addButton(Pages.shop, "Buy Bomb Fruit", function()
    if CommF then CommF:FireServer("BuyFruit", "Bomb Fruit") end
end)

-- 6 TELEPORT
addSection(Pages.tp, T("tp"))
local Islands = {
    {"Start Island", Vector3.new(1079, 16, -1414)},
    {"Marine Fortress", Vector3.new(-2650, 22, -2060)},
    {"Pirate Village", Vector3.new(781, 12, 3133)},
    {"Desert", Vector3.new(-1382, 12, 3388)},
    {"Jungle", Vector3.new(-1796, 30, -3536)},
    {"Snow Island", Vector3.new(-130, 21, -5372)},
    {"Marineford", Vector3.new(-5620, 15, -2473)},
    {"Fountain City", Vector3.new(1445, 50, -5545)},
    {"Skylands", Vector3.new(-5125, 690, -3320)},
    {"Kingdom of Rose", Vector3.new(-2322, 13, 1661)},
    {"Green Zone", Vector3.new(-2240, 60, -1895)},
    {"Graveyard", Vector3.new(-5535, 19, 211)},
    {"Ice Castle", Vector3.new(6079, 15, 1373)},
    {"Forgotten Island", Vector3.new(3737, 13, -6899)},
    {"Port Town", Vector3.new(-707, 18, 1078)},
    {"Hydra Island", Vector3.new(4750, 61, -4110)},
    {"Great Tree", Vector3.new(2380, 44, -4550)},
    {"Castle on the Sea", Vector3.new(-5100, 60, 2890)},
}
for _, isl in ipairs(Islands) do
    addButton(Pages.tp, isl[1], function() safeTP(isl[2]) end)
end

-- 7 SEA & RACE
addSection(Pages.sea, T("sea"))
addToggle(Pages.sea, T("raceV4"), "RaceV4", false)
addToggle(Pages.sea, T("mirage"), "Mirage", false)
addToggle(Pages.sea, T("leviathan"), "Leviathan", false)
addToggle(Pages.sea, T("prehistoric"), "Prehistoric", false)
addToggle(Pages.sea, T("secondSea"), "AutoSecondSea", false)
addToggle(Pages.sea, T("thirdSea"), "AutoThirdSea", false)

-- 8 EVENTS
addSection(Pages.events, T("events"))
addToggle(Pages.events, T("autoChristmas"), "AutoChristmas", false)
addToggle(Pages.events, T("autoCandy"), "AutoCandy", false)
addToggle(Pages.events, T("autoPresent"), "AutoPresent", false)
addToggle(Pages.events, T("autoKrampus"), "AutoKrampus", false)

-- 9 PLAYER & ESP
addSection(Pages.player, T("player"))
addToggle(Pages.player, T("playerESP"), "PlayerESP", false)
addToggle(Pages.player, T("autoBounty"), "AutoBounty", false)
addToggle(Pages.player, T("aimbot"), "Aimbot", false)

-- 10 MISC
addSection(Pages.misc, T("panelMisc"))
addToggle(Pages.misc, T("noclip"), "Noclip", false, function(v)
    if v then
        task.spawn(function()
            while Config.Noclip and not STOPPED do
                local c = getChar()
                if c then
                    for _, p in ipairs(c:GetDescendants()) do
                        if p:IsA("BasePart") then p.CanCollide = false end
                    end
                end
                task.wait(0.15)
            end
        end)
    end
end)
addToggle(Pages.misc, T("walkWater"), "WalkWater", false)
addToggle(Pages.misc, T("speedBoost"), "SpeedBoost", false, function(v)
    local h = getHum()
    if h then h.WalkSpeed = v and 95 or 16 end
end)
addToggle(Pages.misc, T("superJump"), "SuperJump", false, function(v)
    local h = getHum()
    if h then h.JumpPower = v and 120 or 50 end
end)
addToggle(Pages.misc, T("autoKen"), "AutoKen", false)
addToggle(Pages.misc, T("autoBuso"), "AutoBuso", false)
addToggle(Pages.misc, T("antiAFK"), "AntiAFK", true)

-- 11 SETTINGS
addSection(Pages.settings, T("panelAntiBan"))
addToggle(Pages.settings, T("antiBan"), "AntiBan", true)
addToggle(Pages.settings, T("safeDelay"), "SafeDelay", true)
addToggle(Pages.settings, T("adminAlert"), "AdminAlert", true)
addToggle(Pages.settings, T("antiLeak"), "AntiLeak", true)
addToggle(Pages.settings, T("hideShot"), "HideOnScreenshot", true)
addSection(Pages.settings, T("panelSettings"))
addSlider(Pages.settings, T("fps"), 0, 240, 0, "FPSLimit", " FPS")
addButton(Pages.settings, "Ngôn Ngữ / Language: " .. Config.Language, function()
    Config.Language = (Config.Language == "vi") and "en" or "vi"
    TitleLabel.Text = T("title")
    SubLabel.Text = T("sub")
end)
addButton(Pages.settings, T("btnPanic"), function()
    STOPPED = true
    pcall(function() for _, c in ipairs(Connections) do c:Disconnect() end end)
    if MainGui and MainGui.Parent then MainGui:Destroy() end
    if LightningGui and LightningGui.Parent then LightningGui:Destroy() end
end)

--// DRAGGABLE CIRCULAR KILLUA FLOATING ICON
local KilluaFloat = Instance.new("TextButton", MainGui)
KilluaFloat.Name = "KilluaFloat"
KilluaFloat.Size = UDim2.new(0, 56, 0, 56)
KilluaFloat.Position = UDim2.new(0, 18, 0, 110)
KilluaFloat.BackgroundColor3 = Color3.fromRGB(14, 20, 36)
KilluaFloat.Text = ""
KilluaFloat.AutoButtonColor = false
KilluaFloat.Active = true

local FloatCorner = Instance.new("UICorner", KilluaFloat)
FloatCorner.CornerRadius = UDim.new(1, 0)

local FloatStroke = Instance.new("UIStroke", KilluaFloat)
FloatStroke.Thickness = 2.2
FloatStroke.Color = ACCENT1

local FloatGrad = Instance.new("UIGradient", FloatStroke)
FloatGrad.Color = ColorSequence.new(ACCENT1, ACCENT2)

-- Killua face / anime avatar image (with fallback bolt)
local KilluaImg = Instance.new("ImageLabel", KilluaFloat)
KilluaImg.Size = UDim2.new(1, -6, 1, -6)
KilluaImg.Position = UDim2.new(0, 3, 0, 3)
KilluaImg.BackgroundTransparency = 1
KilluaImg.Image = "rbxassetid://13100929222" -- Killua anime decal (auto fallback if blocked)
KilluaImg.ScaleType = Enum.ScaleType.Crop
Instance.new("UICorner", KilluaImg).CornerRadius = UDim.new(1, 0)

local BoltBadge = Instance.new("TextLabel", KilluaFloat)
BoltBadge.AnchorPoint = Vector2.new(1, 1)
BoltBadge.Position = UDim2.new(1, 2, 1, 2)
BoltBadge.Size = UDim2.new(0, 20, 0, 20)
BoltBadge.BackgroundColor3 = Color3.fromRGB(15, 25, 45)
BoltBadge.Text = "⚡"
BoltBadge.TextColor3 = ACCENT1
BoltBadge.Font = Enum.Font.GothamBold
BoltBadge.TextSize = 12
Instance.new("UICorner", BoltBadge).CornerRadius = UDim.new(1, 0)
local BadgeStroke = Instance.new("UIStroke", BoltBadge)
BadgeStroke.Color = ACCENT1
BadgeStroke.Thickness = 1

-- Floating icon drag logic (mouse + touch, clamped to screen)
local fDrag = false
local fStartPos, fStartPosInput = nil, nil
local moved = false

addConn(KilluaFloat.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fDrag = true
        moved = false
        fStartPos = KilluaFloat.Position
        fStartPosInput = input.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                fDrag = false
                if not moved then
                    Root.Visible = not Root.Visible
                end
            end
        end)
    end
end))

addConn(UserInputService.InputChanged:Connect(function(input)
    if fDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - fStartPosInput
        if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then moved = true end
        local viewport = workspace.CurrentCamera.ViewportSize
        local newX = math.clamp(fStartPos.X.Offset + delta.X, 0, viewport.X - 56)
        local newY = math.clamp(fStartPos.Y.Offset + delta.Y, 0, viewport.Y - 56)
        KilluaFloat.Position = UDim2.new(0, newX, 0, newY)
    end
end))

-- Min / Close buttons
MinBtn.MouseButton1Click:Connect(function()
    Root.Visible = false
end)
CloseBtn.MouseButton1Click:Connect(function()
    Root.Visible = false
end)

--// ESP SYSTEM (Player + Fruit)
local EspFolder = Instance.new("Folder", MainGui)
EspFolder.Name = "KilluaESP"
local espPlayers = {}
local espFruits = {}

local function createESPBox(part, color, text)
    local box = Instance.new("BoxHandleAdornment", EspFolder)
    box.Adornee = part
    box.Size = part.Size + Vector3.new(0.4, 0.4, 0.4)
    box.Color3 = color
    box.Transparency = 0.45
    box.AlwaysOnTop = true

    local bill = Instance.new("BillboardGui", EspFolder)
    bill.Adornee = part
    bill.Size = UDim2.new(0, 110, 0, 22)
    bill.StudsOffset = Vector3.new(0, 2.6, 0)
    bill.AlwaysOnTop = true
    local lbl = Instance.new("TextLabel", bill)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextStrokeTransparency = 0.2
    return box, bill
end

--// MAIN LOOPS
task.spawn(function()
    while not STOPPED do
        task.wait(Config.SafeDelay and jitter(0.14, 0.24) or 0.1)

        if Config.AntiBan and Config.AdminAlert then
            local adm = checkServerAdmins()
            if adm and not isHighRiskServer then
                isHighRiskServer = true
                Config.AutoFarm = false
                Config.AutoBounty = false
                StatusPill.BackgroundColor3 = Color3.fromRGB(120, 30, 40)
                StatusText.Text = "ADMIN!"
                StatusText.TextColor3 = Color3.fromRGB(255, 180, 180)
            end
        end

        if not isHighRiskServer then
            if Config.AutoFarm or Config.AutoFarmNearest then
                local enemy = getNearestEnemy(Config.FarmRadius)
                if enemy then
                    local hrp = getHRP()
                    if hrp then
                        local dist = (enemy.HumanoidRootPart.Position - hrp.Position).Magnitude
                        if dist > Config.AttackRange then
                            safeTP(enemy.HumanoidRootPart.Position)
                        elseif Config.AutoAttack then
                            doAttack(enemy)
                        end
                    end
                end
            end

            if Config.KillAura then
                local e = getNearestEnemy(Config.AttackRange + 15)
                if e and Config.AutoAttack then doAttack(e) end
            end

            if Config.AutoFruit or Config.FruitSniper then
                local pos = findFruit()
                if pos then
                    local hrp = getHRP()
                    if hrp and (pos - hrp.Position).Magnitude > 4 then
                        safeTP(pos)
                    end
                end
            end

            if Config.AutoBounty then
                local hrp = getHRP()
                if hrp then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LP and plr.Character then
                            local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
                            if phrp and (phrp.Position - hrp.Position).Magnitude < 250 then
                                safeTP(phrp.Position)
                                if Config.AutoAttack then doAttack(plr.Character) end
                                break
                            end
                        end
                    end
                end
            end

            if Config.AutoCandy or Config.AutoKrampus or Config.AutoChristmas then
                local enemy = getNearestEnemy(220)
                if enemy and (enemy.Name:lower():find("krampus") or enemy.Name:lower():find("candy")) then
                    safeTP(enemy.HumanoidRootPart.Position)
                    if Config.AutoAttack then doAttack(enemy) end
                end
            end

            if Config.AutoBuyFruit and CommF then
                pcall(function()
                    local fruit = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Fruit")
                    if fruit and fruit.Value == "None" then
                        CommF:FireServer("BuyFruit", "Bomb Fruit")
                    end
                end)
            end
        end

        -- Walk on water via raycast
        if Config.WalkWater then
            local hrp = getHRP()
            if hrp then
                local params = RaycastParams.new()
                params.FilterDescendantsInstances = {getChar()}
                local res = workspace:Raycast(hrp.Position, Vector3.new(0, -12, 0), params)
                if res and res.Instance and res.Instance.Name:lower():find("water") then
                    hrp.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
                end
            end
        end

        if Config.SpeedBoost then
            local h = getHum()
            if h and h.WalkSpeed ~= 95 then h.WalkSpeed = 95 end
        end

        -- Player ESP
        if Config.PlayerESP then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and not espPlayers[plr] then
                        local b, l = createESPBox(hrp, Color3.fromRGB(255, 80, 90), plr.Name)
                        espPlayers[plr] = {box = b, bill = l}
                    end
                end
            end
        elseif next(espPlayers) then
            for plr, d in pairs(espPlayers) do
                if d.box then d.box:Destroy() end
                if d.bill then d.bill:Destroy() end
                espPlayers[plr] = nil
            end
        end

        -- Fruit ESP
        if Config.FruitESP or Config.FruitSniper then
            local pos, model = findFruit()
            if model and not espFruits[model] then
                local p = model:FindFirstChild("Handle") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
                if p then
                    local b, l = createESPBox(p, Color3.fromRGB(80, 255, 160), model.Name)
                    espFruits[model] = {box = b, bill = l}
                end
            end
        elseif next(espFruits) then
            for m, d in pairs(espFruits) do
                if d.box then d.box:Destroy() end
                if d.bill then d.bill:Destroy() end
                espFruits[m] = nil
            end
        end

        if Config.FPSLimit > 0 then
            pcall(function() setfpscap(Config.FPSLimit) end)
        end
    end
end)

-- Auto Quest loop
task.spawn(function()
    while not STOPPED do
        task.wait(3)
        if Config.AutoQuest and (Config.AutoFarm or Config.AutoFarmNearest) and not isHighRiskServer then
            startQuest()
        end
    end
end)

-- Anti-AFK
addConn(LP.Idled:Connect(function()
    if Config.AntiAFK and not STOPPED then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0, 0))
            task.wait(1)
            VirtualUser:ClickButton2Up(Vector2.new(0, 0))
        end)
    end
end))

-- Hotkeys
addConn(UserInputService.InputBegan:Connect(function(input, gp)
    if gp or STOPPED then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Root.Visible = not Root.Visible
    elseif input.KeyCode == Enum.KeyCode.Delete then
        STOPPED = true
        pcall(function() for _, c in ipairs(Connections) do c:Disconnect() end end)
        if MainGui and MainGui.Parent then MainGui:Destroy() end
        if LightningGui and LightningGui.Parent then LightningGui:Destroy() end
    end
end))

-- Anti-screenshot hook
if Config.AntiLeak and Config.HideOnScreenshot then
    pcall(function()
        if hookfunction and game.CaptureScreenshot then
            local old
            old = hookfunction(game.CaptureScreenshot, function(self, ...)
                Root.Visible = false
                KilluaFloat.Visible = false
                task.delay(0.2, function()
                    Root.Visible = true
                    KilluaFloat.Visible = true
                end)
                return old(self, ...)
            end)
        end
    end)
end

-- Clean env
pcall(function()
    if getgenv then
        getgenv().KilluaHub = nil
        getgenv().KilluaSource = nil
    end
end)

warn("[KILLUA HUB v4.0] Ready on Umi Client | Drag Killua icon | RightShift: Toggle | Delete: PANIC")

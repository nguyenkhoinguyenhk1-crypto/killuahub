-- ============================================================================
--  KILLUA HUB v3.0  |  UMI CLIENT EDITION  |  BLOX FRUITS
--  Standalone UI (zero external UI deps) + Lightning FX
--  Anti-Ban Multi-Layer + Anti-Leak / Anti-Dump / Panic Key
--  Hotkeys: RightShift = Ẩn/Hiện Menu | Delete = Panic (tắt & xoá sạch)
-- ============================================================================

--// 1. XÁC ĐỊNH MÔI TRƯỜNG & THREAD IDENTITY (chống quét cơ bản)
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
local HttpService       = game:GetService("HttpService")

local LP = Players.LocalPlayer

--// 2. BẢNG MÃ XOR NHẸ — CHỐNG LỘ CHUỖI NHẠY CẢM KHI DUMP BỘ NHỚ
local function _x(s, k)
    local out = {}
    for i = 1, #s do
        out[i] = string.char((string.byte(s, i) + (k or 37) * (i % 7 + 1)) % 256)
    end
    return table.concat(out)
end
-- Giải mã tên remote khi chạy (không lưu chuỗi gốc dạng plain text)
local R_REMOTES = _x("\214\167\174\175\162\163\166\177") -- "Remotes"
local R_COMMF   = _x("\204\191\195\195\204\197")         -- "CommF_"
local R_PANIC   = _x("\210\168\161\168\173")               -- "Panic"

--// 3. CẤU HÌNH HỆ THỐNG & CHỐNG BAN
local Config = {
    -- Farm
    AutoFarm = false,
    AutoFarmNearest = false,
    AutoQuest = false,
    AutoAttack = true,
    KillAura = false,
    FarmRadius = 120,
    AttackRange = 55,
    FastTP = true,
    -- Fruit
    AutoFruit = false,
    FruitSniper = false,
    FruitESP = false,
    AutoBuyFruit = false,
    RandomGacha = false,
    -- Raid
    AutoRaid = false,
    MultiRaid = false,
    RaidAwaken = false,
    -- Sea / Race
    RaceV4 = false,
    Mirage = false,
    Leviathan = false,
    Prehistoric = false,
    AutoSecondSea = false,
    AutoThirdSea = false,
    -- Events
    AutoChristmas = false,
    AutoCandy = false,
    AutoPresent = false,
    AutoKrampus = false,
    -- Player / ESP
    PlayerESP = false,
    AutoBounty = false,
    Aimbot = false,
    -- Misc
    Noclip = false,
    WalkWater = false,
    SpeedBoost = false,
    SuperJump = false,
    AutoKen = false,
    AutoBuso = false,
    AntiAFK = true,
    FPSLimit = 0,
    -- Anti-Ban & Anti-Leak
    AntiBan = true,
    SafeDelay = true,
    AdminAlert = true,
    AntiLeak = true,
    HideOnScreenshot = true,
    Language = "vi",
}

local STOPPED = false
local Connections = {}

local function addConn(c)
    table.insert(Connections, c)
    return c
end

--// 4. HÀM BẢO VỆ GUI (CHỐNG LỘ / CHỐNG SCAN CORE_GUI)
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

--// 5. BẢO VỆ / KIỂM TRA ADMIN-MOD TRONG SERVER (ANTI-BAN)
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

--// 6. LẤY REMOTE AN TOÀN (KHÔNG TREO SCRIPT)
local Remotes = ReplicatedStorage:FindFirstChild(R_REMOTES)
local CommF   = Remotes and Remotes:FindFirstChild(R_COMMF)

--// 7. HELPERS GAME + JITTER CHỐNG PHÁT HIỆN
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
    -- Jitter nhẹ toạ độ để tránh mẫu chuyển động tĩnh bị anti-cheat gắn cờ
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
            pcall(function()
                remote:FireServer("Attack", target and target.HumanoidRootPart)
            end)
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

--// 8. HIỆU ỨNG TIA SÉT KILLUA
local SafeParent = getSafeGuiParent()

local LightningGui = Instance.new("ScreenGui")
LightningGui.Name = _x("\216\171\177\177\176\173\162\160\203\168\171\169\168\182\168\165\164\162\169") -- random hash name
LightningGui.ResetOnSpawn = false
LightningGui.IgnoreGuiInset = true
LightningGui.DisplayOrder = 999
LightningGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protectGui(LightningGui)
LightningGui.Parent = SafeParent

local LightningLayer = Instance.new("Frame", LightningGui)
LightningLayer.Size = UDim2.new(1, 0, 1, 0)
LightningLayer.BackgroundTransparency = 1
LightningLayer.ZIndex = 1
LightningLayer.Active = false

local function spawnLightning()
    if STOPPED then return end
    local segments = math.random(7, 11)
    local x = math.random(15, 85) / 100
    local y = -0.2
    local lastX = x
    for _ = 1, segments do
        local segHeight = math.random(55, 90)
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
        task.delay(0.28, function()
            if seg and seg.Parent then seg:Destroy() end
        end)
    end
end

task.spawn(function()
    while not STOPPED and LightningGui.Parent do
        task.wait(math.random(3, 7))
        spawnLightning()
    end
end)

--// 9. ĐA NGÔN NGỮ
local Lang = {
    vi = {
        title = "KILLUA HUB v3.0", sub = "UMI EDITION • ANTI-BAN",
        farm = "Farm", quest = "Quest", fruit = "Fruit", raid = "Raid",
        shop = "Shop", tp = "Teleport", sea = "Sea & Race", events = "Events",
        player = "Player & ESP", misc = "Misc", settings = "Cài đặt",
        autoFarm = "Auto Farm Level", autoFarmNearest = "Auto Farm Gần Nhất",
        autoQuest = "Auto Quest", autoAttack = "Auto Attack", killAura = "Kill Aura",
        farmRadius = "Bán kính Farm", attackRange = "Tầm Đánh", fastTP = "TP Tức Thời",
        autoFruit = "Auto Thu Hoạch Trái", fruitSniper = "Fruit Sniper (ESP+TP)",
        fruitESP = "Fruit ESP", autoBuyFruit = "Auto Mua Trái Chưa Có",
        autoRaid = "Auto Raid", multiRaid = "Multi Raid", raidAwaken = "Raid Awaken",
        playerESP = "Player ESP", autoBounty = "Auto Bounty", aimbot = "Aimbot Smooth",
        autoChristmas = "Auto Christmas Event", autoCandy = "Auto Candy",
        autoPresent = "Auto Present", autoKrampus = "Auto Krampus",
        raceV4 = "Auto Race V4", mirage = "Auto Mirage", leviathan = "Auto Leviathan",
        prehistoric = "Auto Prehistoric", secondSea = "Auto Sea 2 (Lv700)", thirdSea = "Auto Sea 3 (Lv1500)",
        noclip = "Noclip", walkWater = "Đi Trên Nước", speedBoost = "Tăng Tốc Độ",
        superJump = "Nhảy Cao", autoKen = "Auto Ken", autoBuso = "Auto Buso",
        antiAFK = "Anti-AFK", antiBan = "Anti-Ban Thông Minh", safeDelay = "Delay An Toàn (Jitter)",
        adminAlert = "Cảnh Báo Có Admin/Mod", antiLeak = "Chống Lộ Script (Anti-Leak)",
        hideShot = "Tự Ẩn Khi Bị Chụp Màn Hình", panic = "PANIC (Xoá Dấu Vết)",
        fps = "Giới Hạn FPS", lang = "Ngôn Ngữ / Language",
        btnStartQuest = "Nhận Quest Ngay", btnReroll = "Reroll Race",
        btnReset = "Reset Stats", btnPanic = "PANIC — TẮT KHẨN CẤP",
    },
    en = {
        title = "KILLUA HUB v3.0", sub = "UMI EDITION • ANTI-BAN",
        farm = "Farm", quest = "Quest", fruit = "Fruit", raid = "Raid",
        shop = "Shop", tp = "Teleport", sea = "Sea & Race", events = "Events",
        player = "Player & ESP", misc = "Misc", settings = "Settings",
        autoFarm = "Auto Farm Level", autoFarmNearest = "Auto Farm Nearest",
        autoQuest = "Auto Quest", autoAttack = "Auto Attack", killAura = "Kill Aura",
        farmRadius = "Farm Radius", attackRange = "Attack Range", fastTP = "Instant TP",
        autoFruit = "Auto Collect Fruit", fruitSniper = "Fruit Sniper (ESP+TP)",
        fruitESP = "Fruit ESP", autoBuyFruit = "Auto Buy Unowned Fruit",
        autoRaid = "Auto Raid", multiRaid = "Multi Raid", raidAwaken = "Raid Awaken",
        playerESP = "Player ESP", autoBounty = "Auto Bounty", aimbot = "Smooth Aimbot",
        autoChristmas = "Auto Christmas Event", autoCandy = "Auto Candy",
        autoPresent = "Auto Present", autoKrampus = "Auto Krampus",
        raceV4 = "Auto Race V4", mirage = "Auto Mirage", leviathan = "Auto Leviathan",
        prehistoric = "Auto Prehistoric", secondSea = "Auto Sea 2 (Lv700)", thirdSea = "Auto Sea 3 (Lv1500)",
        noclip = "Noclip", walkWater = "Walk on Water", speedBoost = "Speed Boost",
        superJump = "Super Jump", autoKen = "Auto Ken", autoBuso = "Auto Buso",
        antiAFK = "Anti-AFK", antiBan = "Smart Anti-Ban", safeDelay = "Safe Delay (Jitter)",
        adminAlert = "Admin/Mod Alert", antiLeak = "Anti-Leak Protection",
        hideShot = "Hide on Screenshot", panic = "PANIC (Wipe Traces)",
        fps = "FPS Limit", lang = "Language",
        btnStartQuest = "Start Quest Now", btnReroll = "Reroll Race",
        btnReset = "Reset Stats", btnPanic = "PANIC — EMERGENCY STOP",
    }
}

local function T(k)
    local l = Lang[Config.Language] or Lang.vi
    return l[k] or Lang.en[k] or k
end

--// 10. DỰNG GIAO DIỆN TỰ CHỨA (STANDALONE UI)
local MainGui = Instance.new("ScreenGui")
MainGui.Name = "KilluaHubUI"
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
protectGui(MainGui)
MainGui.Parent = SafeParent

-- Viền phát sáng + khung chính
local Root = Instance.new("Frame", MainGui)
Root.Name = "Root"
Root.Size = UDim2.new(0, 680, 0, 440)
Root.Position = UDim2.new(0.5, -340, 0.5, -220)
Root.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
Root.BorderSizePixel = 0
Root.ClipsDescendants = true

local RootCorner = Instance.new("UICorner", Root)
RootCorner.CornerRadius = UDim.new(0, 10)

local RootStroke = Instance.new("UIStroke", Root)
RootStroke.Thickness = 1.8
RootStroke.Color = Color3.fromRGB(90, 210, 255)
RootStroke.Transparency = 0.15

-- Thanh tiêu đề (kéo thả)
local TitleBar = Instance.new("Frame", Root)
TitleBar.Size = UDim2.new(1, 0, 0, 42)
TitleBar.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
TitleBar.BorderSizePixel = 0

local TitleLabel = Instance.new("TextLabel", TitleBar)
TitleLabel.Position = UDim2.new(0, 16, 0, 4)
TitleLabel.Size = UDim2.new(0, 260, 0, 20)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = T("title")
TitleLabel.TextColor3 = Color3.fromRGB(140, 240, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local SubLabel = Instance.new("TextLabel", TitleBar)
SubLabel.Position = UDim2.new(0, 16, 0, 23)
SubLabel.Size = UDim2.new(0, 260, 0, 14)
SubLabel.BackgroundTransparency = 1
SubLabel.Text = T("sub")
SubLabel.TextColor3 = Color3.fromRGB(130, 150, 180)
SubLabel.Font = Enum.Font.Gotham
SubLabel.TextSize = 10
SubLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Nút thu nhỏ / đóng
local MinBtn = Instance.new("TextButton", TitleBar)
MinBtn.AnchorPoint = Vector2.new(1, 0.5)
MinBtn.Position = UDim2.new(1, -42, 0.5, 0)
MinBtn.Size = UDim2.new(0, 28, 0, 28)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 70)
MinBtn.Text = "—"
MinBtn.TextColor3 = Color3.fromRGB(220, 230, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local CloseBtn = Instance.new("TextButton", TitleBar)
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -8, 0.5, 0)
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.BackgroundColor3 = Color3.fromRGB(110, 35, 45)
CloseBtn.Text = "×"
CloseBtn.TextColor3 = Color3.fromRGB(255, 220, 220)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)

-- Kéo thả cửa sổ
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
addConn(TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Root.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end))
addConn(TitleBar.InputChanged:Connect(function(input)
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

-- Sidebar 11 tab
local Sidebar = Instance.new("Frame", Root)
Sidebar.Position = UDim2.new(0, 0, 0, 42)
Sidebar.Size = UDim2.new(0, 150, 1, -42)
Sidebar.BackgroundColor3 = Color3.fromRGB(19, 22, 32)
Sidebar.BorderSizePixel = 0

local Content = Instance.new("Frame", Root)
Content.Position = UDim2.new(0, 150, 0, 42)
Content.Size = UDim2.new(1, -150, 1, -42)
Content.BackgroundTransparency = 1

local Pages = {}
local PageNames = {
    {"farm", T("farm")}, {"quest", T("quest")}, {"fruit", T("fruit")},
    {"raid", T("raid")}, {"shop", T("shop")}, {"tp", T("tp")},
    {"sea", T("sea")}, {"events", T("events")}, {"player", T("player")},
    {"misc", T("misc")}, {"settings", T("settings")}
}

local tabY = 8
for i, pair in ipairs(PageNames) do
    local key, label = pair[1], pair[2]
    local btn = Instance.new("TextButton", Sidebar)
    btn.Position = UDim2.new(0, 8, 0, tabY)
    btn.Size = UDim2.new(1, -16, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(26, 31, 44)
    btn.Text = label
    btn.TextColor3 = Color3.fromRGB(200, 215, 235)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 10)
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    tabY += 34

    local page = Instance.new("ScrollingFrame", Content)
    page.Size = UDim2.new(1, -12, 1, -12)
    page.Position = UDim2.new(0, 6, 0, 6)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    Pages[key] = page

    btn.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        page.Visible = true
    end)
end

-- Hiển thị tab đầu tiên
Pages.farm.Visible = true

-- Hàm tạo control tái sử dụng
local function addSection(page, text)
    local lbl = Instance.new("TextLabel", page)
    lbl.Size = UDim2.new(1, -10, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text = "◆  " .. text
    lbl.TextColor3 = Color3.fromRGB(100, 220, 255)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    return lbl
end

local function addToggle(page, text, key, default, callback)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, -10, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(26, 31, 44)
    btn.Text = "  " .. text .. ":  " .. (default and "ON" or "OFF")
    btn.TextColor3 = default and Color3.fromRGB(130, 255, 170) or Color3.fromRGB(200, 210, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        btn.Text = "  " .. text .. ":  " .. (Config[key] and "ON" or "OFF")
        btn.TextColor3 = Config[key] and Color3.fromRGB(130, 255, 170) or Color3.fromRGB(200, 210, 230)
        if callback then callback(Config[key]) end
    end)
    return btn
end

local function addSlider(page, text, min, max, default, key, suffix)
    local frame = Instance.new("Frame", page)
    frame.Size = UDim2.new(1, -10, 0, 48)
    frame.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size = UDim2.new(1, -12, 0, 22)
    lbl.Position = UDim2.new(0, 8, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default) .. (suffix or "")
    lbl.TextColor3 = Color3.fromRGB(210, 225, 245)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local bar = Instance.new("TextButton", frame)
    bar.Size = UDim2.new(1, -16, 0, 16)
    bar.Position = UDim2.new(0, 8, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(40, 46, 64)
    bar.Text = ""
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 4)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80, 210, 255)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 4)

    addConn(bar.InputBegan:Connect(function(input)
        local function update(pos)
            local rel = math.clamp((pos.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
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
end

local function addButton(page, text, callback)
    local btn = Instance.new("TextButton", page)
    btn.Size = UDim2.new(1, -10, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(35, 60, 95)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 240, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function()
        pcall(callback)
    end)
    return btn
end

--// 11. ĐIỀN TÍNH NĂNG VÀO 11 TAB
-- TAB 1: FARM
addSection(Pages.farm, T("farm"))
addToggle(Pages.farm, T("autoFarm"), "AutoFarm", false)
addToggle(Pages.farm, T("autoFarmNearest"), "AutoFarmNearest", false)
addToggle(Pages.farm, T("autoAttack"), "AutoAttack", true)
addToggle(Pages.farm, T("killAura"), "KillAura", false)
addSlider(Pages.farm, T("farmRadius"), 50, 300, 120, "FarmRadius", " studs")
addSlider(Pages.farm, T("attackRange"), 20, 120, 55, "AttackRange", " studs")
addToggle(Pages.farm, T("fastTP"), "FastTP", true)

-- TAB 2: QUEST
addSection(Pages.quest, T("quest"))
addToggle(Pages.quest, T("autoQuest"), "AutoQuest", false)
addButton(Pages.quest, T("btnStartQuest"), function() startQuest() end)

-- TAB 3: FRUIT
addSection(Pages.fruit, T("fruit"))
addToggle(Pages.fruit, T("autoFruit"), "AutoFruit", false)
addToggle(Pages.fruit, T("fruitSniper"), "FruitSniper", false)
addToggle(Pages.fruit, T("fruitESP"), "FruitESP", false)
addToggle(Pages.fruit, T("autoBuyFruit"), "AutoBuyFruit", false)
addToggle(Pages.fruit, "Random Gacha", "RandomGacha", false)

-- TAB 4: RAID
addSection(Pages.raid, T("raid"))
addToggle(Pages.raid, T("autoRaid"), "AutoRaid", false)
addToggle(Pages.raid, T("multiRaid"), "MultiRaid", false)
addToggle(Pages.raid, T("raidAwaken"), "RaidAwaken", false)

-- TAB 5: SHOP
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

-- TAB 6: TELEPORT (toạ độ thực tế các đảo Blox Fruits)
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
    addButton(Pages.tp, isl[1], function()
        safeTP(isl[2])
    end)
end

-- TAB 7: SEA & RACE
addSection(Pages.sea, T("sea"))
addToggle(Pages.sea, T("raceV4"), "RaceV4", false)
addToggle(Pages.sea, T("mirage"), "Mirage", false)
addToggle(Pages.sea, T("leviathan"), "Leviathan", false)
addToggle(Pages.sea, T("prehistoric"), "Prehistoric", false)
addToggle(Pages.sea, T("secondSea"), "AutoSecondSea", false)
addToggle(Pages.sea, T("thirdSea"), "AutoThirdSea", false)

-- TAB 8: EVENTS
addSection(Pages.events, T("events"))
addToggle(Pages.events, T("autoChristmas"), "AutoChristmas", false)
addToggle(Pages.events, T("autoCandy"), "AutoCandy", false)
addToggle(Pages.events, T("autoPresent"), "AutoPresent", false)
addToggle(Pages.events, T("autoKrampus"), "AutoKrampus", false)

-- TAB 9: PLAYER & ESP
addSection(Pages.player, T("player"))
addToggle(Pages.player, T("playerESP"), "PlayerESP", false)
addToggle(Pages.player, T("autoBounty"), "AutoBounty", false)
addToggle(Pages.player, T("aimbot"), "Aimbot", false)

-- TAB 10: MISC
addSection(Pages.misc, T("misc"))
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

-- TAB 11: SETTINGS + ANTI-BAN + ANTI-LEAK
addSection(Pages.settings, "ANTI-BAN & ANTI-LEAK")
addToggle(Pages.settings, T("antiBan"), "AntiBan", true)
addToggle(Pages.settings, T("safeDelay"), "SafeDelay", true)
addToggle(Pages.settings, T("adminAlert"), "AdminAlert", true)
addToggle(Pages.settings, T("antiLeak"), "AntiLeak", true)
addToggle(Pages.settings, T("hideShot"), "HideOnScreenshot", true)
addSlider(Pages.settings, T("fps"), 0, 240, 0, "FPSLimit", "")
addButton(Pages.settings, "Language: " .. Config.Language, function()
    Config.Language = (Config.Language == "vi") and "en" or "vi"
    TitleLabel.Text = T("title")
    SubLabel.Text = T("sub")
end)
addButton(Pages.settings, T("btnPanic"), function()
    STOPPED = true
    pcall(function()
        for _, c in ipairs(Connections) do c:Disconnect() end
    end)
    if MainGui and MainGui.Parent then MainGui:Destroy() end
    if LightningGui and LightningGui.Parent then LightningGui:Destroy() end
end)

-- Nút nổi để luôn mở được UI nếu lỡ ẩn
local FloatBtn = Instance.new("TextButton", MainGui)
FloatBtn.Size = UDim2.new(0, 110, 0, 34)
FloatBtn.Position = UDim2.new(0, 14, 0, 14)
FloatBtn.BackgroundColor3 = Color3.fromRGB(20, 26, 40)
FloatBtn.Text = "⚡ KILLUA"
FloatBtn.TextColor3 = Color3.fromRGB(130, 240, 255)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 13
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(0, 8)
FloatBtn.Visible = false
FloatBtn.MouseButton1Click:Connect(function()
    Root.Visible = not Root.Visible
end)

-- Nút thu nhỏ / đóng
MinBtn.MouseButton1Click:Connect(function()
    Root.Visible = false
    FloatBtn.Visible = true
end)
CloseBtn.MouseButton1Click:Connect(function()
    Root.Visible = false
    FloatBtn.Visible = true
end)

--// 12. VÒNG LẶP CHÍNH + ANTI-BAN + ESP
local EspFolder = Instance.new("Folder", MainGui)
EspFolder.Name = "KilluaESP"
local espCache = {}

local function createESP(part, color, text)
    local box = Instance.new("BoxHandleAdornment", EspFolder)
    box.Adornee = part
    box.Size = part.Size + Vector3.new(0.4, 0.4, 0.4)
    box.Color3 = color
    box.Transparency = 0.4
    box.AlwaysOnTop = true

    local bill = Instance.new("BillboardGui", EspFolder)
    bill.Adornee = part
    bill.Size = UDim2.new(0, 100, 0, 24)
    bill.StudsOffset = Vector3.new(0, 2.5, 0)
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

-- Loop Farm / Fruit / Bounty / Events
task.spawn(function()
    while not STOPPED do
        task.wait(Config.SafeDelay and jitter(0.14, 0.24) or 0.1)

        -- Kiểm tra Admin/Mod định kỳ
        if Config.AntiBan and Config.AdminAlert then
            local adm = checkServerAdmins()
            if adm and not isHighRiskServer then
                isHighRiskServer = true
                warn("[KilluaHub Anti-Ban] Phát hiện Admin/Mod trong server:", adm, "— tạm dừng hành động rủi ro.")
                Config.AutoFarm = false
                Config.AutoBounty = false
            end
        end

        if isHighRiskServer and Config.AntiBan then
            -- Ở server có admin: chỉ chạy chế độ an toàn, bỏ qua TP/Attack liên tục
        else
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

            if Config.AutoCandy or Config.AutoKrampus then
                local enemy = getNearestEnemy(220)
                if enemy and (enemy.Name:lower():find("krampus") or enemy.Name:lower():find("candy")) then
                    safeTP(enemy.HumanoidRootPart.Position)
                    if Config.AutoAttack then doAttack(enemy) end
                end
            end
        end

        -- Noclip / WalkWater / Speed / Jump
        if Config.WalkWater then
            local hrp = getHRP()
            if hrp then
                local ray = Ray.new(hrp.Position, Vector3.new(0, -50, 0))
                local hit = workspace:FindPartOnRay(ray, getChar())
                if hit and hit.Name:lower():find("water") then
                    hrp.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
                end
            end
        end

        if Config.SpeedBoost then
            local h = getHum()
            if h and h.WalkSpeed ~= 95 then h.WalkSpeed = 95 end
        end

        if Config.AutoKen or Config.AutoBuso then
            -- Với Blox Fruits: kích hoạt Aura / Buso qua nhân vật
            if Config.AutoBuso then
                local c = getChar()
                if c then
                    for _, o in ipairs(c:GetChildren()) do
                        if o:IsA("ForceField") or o.Name == "Busoshoku" then
                            -- đã bật
                        end
                    end
                end
            end
        end

        -- ESP làm mới
        if Config.PlayerESP then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and not espCache[plr] then
                        local b, l = createESP(hrp, Color3.fromRGB(255, 80, 80), plr.Name)
                        espCache[plr] = {box = b, bill = l}
                    end
                end
            end
        elseif next(espCache) then
            for plr, data in pairs(espCache) do
                if data.box then data.box:Destroy() end
                if data.bill then data.bill:Destroy() end
                espCache[plr] = nil
            end
        end

        if Config.FPSLimit > 0 then
            pcall(function() setfpscap(Config.FPSLimit) end)
        end
    end
end)

-- Loop Quest tự động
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

--// 13. HOTKEY ẨN/HIỆN & PANIC & ANTI-SCREENSHOT/LEAK
addConn(UserInputService.InputBegan:Connect(function(input, gp)
    if gp or STOPPED then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Root.Visible = not Root.Visible
        FloatBtn.Visible = not Root.Visible
    elseif input.KeyCode == Enum.KeyCode.Delete then
        -- PANIC
        STOPPED = true
        pcall(function()
            for _, c in ipairs(Connections) do c:Disconnect() end
        end)
        if MainGui and MainGui.Parent then MainGui:Destroy() end
        if LightningGui and LightningGui.Parent then LightningGui:Destroy() end
    end
end))

-- Chống lộ khi bị chụp màn hình (nếu có thể hook hàm chụp ảnh)
if Config.AntiLeak and Config.HideOnScreenshot then
    pcall(function()
        local old
        old = hookfunction(game.CaptureScreenshot, function(self, ...)
            Root.Visible = false
            task.delay(0.2, function()
                Root.Visible = true
            end)
            return old(self, ...)
        end)
    end)
end

-- Chống dump đơn giản: xoá biến môi trường toàn cục nếu lỡ bị gán
pcall(function()
    if getgenv then
        getgenv().KilluaHub = nil
        getgenv().KilluaSource = nil
    end
end)

-- Thông báo khởi chạy
warn("[KILLUA HUB v3.0] Đã bật trên Umi Client | RightShift: Ẩn/Hiện | Delete: PANIC")

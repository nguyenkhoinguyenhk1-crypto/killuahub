-- ============================================================================
--  KILLUA HUB v5.1  |  GODSPEED EDITION (MARU-INSPIRED + NEON OVERHAUL)
--  BLOX FRUITS  |  UMI CLIENT EDITION
--  Animated Neon UI • Click Ripples • Lightning FX • Toast Alerts
--  1-Click Low-End / Potato Mode + World FPS Booster + 3D AFK Saver
--  RightCtrl / RightShift: Toggle Menu  |  Delete: PANIC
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
local Lighting          = game:GetService("Lighting")
local Stats             = game:GetService("Stats")

local LP = Players.LocalPlayer
local START_TICK = os.clock()

local R_REMOTES = "Remotes"
local R_COMMF   = "CommF_"

--// CONFIG
local Config = {
    -- Performance / Low-End Mode
    LowEndMode = false,       -- Turns off UI animations, lightning, ripples, tweens
    WorldBoost = false,       -- Strips shadows, particles, smooth plastic in workspace
    BlackScreenAFK = false,   -- Disables 3D rendering for ultra-low-end AFK farming
    FPSLimit = 0,
    -- Farm Settings
    Weapon = "Sword",
    BringMob = true,
    AllowM1Fruits = true,
    DoubleAttack = true,
    AllowDragonstorm = false,
    AllowSoulGuitar = false,
    AutoBuso = true,
    AutoKen = true,
    AutoRaceV3 = true,
    AutoRaceV4 = true,
    AutoTweenSpeed = false,
    -- Farm
    AutoFarm = false,
    AutoFarmNearest = false,
    AutoQuest = false,
    AutoAttack = true,
    KillAura = false,
    FarmRadius = 120,
    AttackRange = 55,
    FastTP = true,
    -- Christmas Event
    AutoSantaDelivery = false,
    TradeStockings = false,
    AutoKrampus = false,
    AutoSummonKrampus = false,
    DodgeKrampus = false,
    AutoGiftBoxes = false,
    AutoChristmasPresents = false,
    GiftBoxAction = "Store In Inventory",
    -- Fruit & Shop
    AutoFruit = false,
    FruitSniper = false,
    FruitESP = false,
    AutoBuyFruit = false,
    RandomGacha = false,
    -- Raid & Sea
    AutoRaid = false,
    MultiRaid = false,
    RaidAwaken = false,
    Mirage = false,
    Leviathan = false,
    Prehistoric = false,
    AutoSecondSea = false,
    AutoThirdSea = false,
    -- Player & Misc
    PlayerESP = false,
    AutoBounty = false,
    Noclip = false,
    WalkWater = false,
    SpeedBoost = false,
    SuperJump = false,
    AntiAFK = true,
    -- Safety
    AntiBan = true,
    SafeDelay = true,
    AdminAlert = true,
    HideOnScreenshot = true,
}

local STOPPED = false
local Connections = {}
local function addConn(c)
    if c then table.insert(Connections, c) end
    return c
end

--// SAFE GUI MOUNT & CLEANUP
local function protectGui(gui)
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(gui) end
        if protect_gui then protect_gui(gui) end
        if Umi and Umi.protect_gui then Umi.protect_gui(gui) end
        if getgenv and getgenv().protect_gui then getgenv().protect_gui(gui) end
    end)
end

local function cleanupOldGui(name)
    local parents = {}
    pcall(function() if gethui then table.insert(parents, gethui()) end end)
    pcall(function() table.insert(parents, CoreGui) end)
    pcall(function()
        local pg = LP:FindFirstChild("PlayerGui")
        if pg then table.insert(parents, pg) end
    end)
    for _, p in ipairs(parents) do
        pcall(function()
            local old = p:FindFirstChild(name)
            if old then old:Destroy() end
        end)
    end
end

local function mountGui(gui)
    protectGui(gui)
    local ok = pcall(function()
        if gethui then
            gui.Parent = gethui()
        else
            gui.Parent = CoreGui
        end
    end)
    if not ok or not gui.Parent then
        gui.Parent = LP:WaitForChild("PlayerGui")
    end
end

--// REMOTE & GAME HELPERS
local Remotes = ReplicatedStorage:FindFirstChild(R_REMOTES)
local CommF   = Remotes and Remotes:FindFirstChild(R_COMMF)

local function callCommF(...)
    if not CommF then
        Remotes = ReplicatedStorage:FindFirstChild(R_REMOTES)
        CommF = Remotes and Remotes:FindFirstChild(R_COMMF)
    end
    if not CommF then return nil end
    local args = {...}
    local ok, res = pcall(function()
        if CommF:IsA("RemoteFunction") then
            return CommF:InvokeServer(table.unpack(args))
        elseif CommF:IsA("RemoteEvent") then
            CommF:FireServer(table.unpack(args))
            return true
        end
    end)
    return ok and res or nil
end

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

local activeTween = nil
local function stopTween()
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end
end

local function zeroVelocity(hrp)
    if not hrp then return end
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)
end

local function safeTP(pos, hoverY)
    if STOPPED then return end
    local hrp = getHRP()
    if not hrp then return end
    local yOff = hoverY or 4
    local targetPos = pos + Vector3.new(0, yOff, 0)
    local dist = (targetPos - hrp.Position).Magnitude

    zeroVelocity(hrp)

    -- Short hop: snap directly; longer distance: smooth tween (~300 studs/s) to avoid anti-cheat rubberband
    if dist <= 35 or (Config.FastTP and not Config.AutoTweenSpeed and dist <= 80) then
        stopTween()
        hrp.CFrame = CFrame.new(targetPos)
    else
        local speed = Config.AutoTweenSpeed and 325 or 280
        local duration = math.clamp(dist / speed, 0.08, 12)
        stopTween()
        activeTween = TweenService:Create(
            hrp,
            TweenInfo.new(duration, Enum.EasingStyle.Linear),
            {CFrame = CFrame.new(targetPos)}
        )
        activeTween:Play()
    end
end

local function getEnemiesList()
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        return enemiesFolder:GetChildren()
    end
    return workspace:GetChildren()
end

local function getNearestEnemy(maxDist)
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, maxDist or 2500
    for _, m in ipairs(getEnemiesList()) do
        if m:IsA("Model")
            and m ~= getChar()
            and not Players:GetPlayerFromCharacter(m)
        then
            local h = m:FindFirstChildOfClass("Humanoid")
            local ehrp = m:FindFirstChild("HumanoidRootPart")
            if h and ehrp and h.Health > 0 then
                local d = (ehrp.Position - hrp.Position).Magnitude
                if d < bestDist then
                    best, bestDist = m, d
                end
            end
        end
    end
    return best
end

local function equipSelectedWeapon()
    local char = getChar()
    local hum = getHum()
    local bp = LP:FindFirstChild("Backpack")
    if not char or not hum or not bp then return nil end

    local wanted = (Config.Weapon or "Sword"):lower()
    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then
        local tip = (equipped.ToolTip or ""):lower()
        if tip == wanted or tip:find(wanted, 1, true) then
            return equipped
        end
    end

    -- Search Backpack by ToolTip first
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            local tip = (t.ToolTip or ""):lower()
            if tip == wanted or tip:find(wanted, 1, true) then
                pcall(function() hum:EquipTool(t) end)
                return t
            end
        end
    end

    -- Fallback: keep currently equipped or equip first available tool
    if equipped then return equipped end
    local firstTool = bp:FindFirstChildOfClass("Tool")
    if firstTool then
        pcall(function() hum:EquipTool(firstTool) end)
        return firstTool
    end
    return nil
end

-- Runtime-probed Blox Fruits combat remotes (only used if present in current build)
local NetFolder = nil
local RegAttack = nil
local RegHit = nil
local function resolveCombatRemotes()
    if RegAttack and RegHit and RegAttack.Parent and RegHit.Parent then return end
    pcall(function()
        local mods = ReplicatedStorage:FindFirstChild("Modules")
        NetFolder = mods and mods:FindFirstChild("Net")
        if NetFolder then
            RegAttack = NetFolder:FindFirstChild("RE/RegisterAttack")
            RegHit = NetFolder:FindFirstChild("RE/RegisterHit")
        end
    end)
end

local function doAttack(target)
    if STOPPED then return end
    local tool = equipSelectedWeapon()
    if tool then
        pcall(function() tool:Activate() end)
    end

    -- Runtime-verified Net fast attack path if available in current Blox Fruits build
    resolveCombatRemotes()
    if RegAttack and RegHit and target then
        local ehrp = target:FindFirstChild("HumanoidRootPart")
        if ehrp then
            local hits = {}
            for _, m in ipairs(getEnemiesList()) do
                if m:IsA("Model") then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    local p = m:FindFirstChild("HumanoidRootPart")
                    if h and p and h.Health > 0 and (p.Position - ehrp.Position).Magnitude <= Config.AttackRange then
                        table.insert(hits, {m, p})
                    end
                end
            end
            if #hits > 0 then
                pcall(function()
                    RegAttack:FireServer(0)
                    RegHit:FireServer(ehrp, hits)
                    if Config.DoubleAttack then
                        RegAttack:FireServer(0)
                        RegHit:FireServer(ehrp, hits)
                    end
                end)
            end
        end
    end

    -- Standard mouse click fallback
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(1280, 672))
        VirtualUser:Button1Up(Vector2.new(1280, 672))
    end)
end

local function bringNearbyMobs(target)
    if not Config.BringMob or not target then return end
    local targetHrp = target:FindFirstChild("HumanoidRootPart")
    if not targetHrp then return end
    local anchorCF = targetHrp.CFrame
    for _, m in ipairs(getEnemiesList()) do
        if m:IsA("Model") and m ~= target then
            local h = m:FindFirstChildOfClass("Humanoid")
            local p = m:FindFirstChild("HumanoidRootPart")
            if h and p and h.Health > 0 and (p.Position - targetHrp.Position).Magnitude <= 250 then
                pcall(function()
                    p.CFrame = anchorCF
                    p.CanCollide = false
                    p.AssemblyLinearVelocity = Vector3.zero
                    h.WalkSpeed = 0
                end)
            end
        end
    end
end

local lastBuffCheck = 0
local function maintainCharacterBuffs()
    local now = os.clock()
    if now - lastBuffCheck < 2.0 then return end
    lastBuffCheck = now

    local char = getChar()
    if not char then return end

    if Config.AutoBuso and not char:FindFirstChild("HasBuso") then
        callCommF("Buso")
    end
    if Config.AutoRaceV3 then
        pcall(function()
            local commE = Remotes and Remotes:FindFirstChild("CommE")
            if commE and commE:IsA("RemoteEvent") then
                commE:FireServer("ActivateAbility")
            end
        end)
    end
    if Config.AutoRaceV4 then
        local bp = LP:FindFirstChild("Backpack")
        local awk = (bp and bp:FindFirstChild("Awakening")) or char:FindFirstChild("Awakening")
        if awk and awk:IsA("Tool") then
            local hum = getHum()
            if hum and awk.Parent == bp then
                pcall(function() hum:EquipTool(awk) end)
            end
            pcall(function() awk:Activate() end)
        end
    end
end

local function findFruit()
    for _, v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("Tool"))
            and (v.Name:lower():find("fruit") or v.Name == "Fruit")
        then
            local p = v:FindFirstChild("Handle") or v.PrimaryPart or v:FindFirstChildWhichIsA("BasePart")
            if p then return p.Position, v end
        end
    end
    return nil
end

local function startQuest()
    if STOPPED then return end
    local quests = callCommF("GetQuests")
    if type(quests) == "table" and #quests == 0 then
        callCommF("StartQuest", "Bandit", 1)
    end
end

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

--// KILLUA GODSPEED PALETTE (Maru structure + Midnight Obsidian & Electric Cyan/Violet)
local C_BG        = Color3.fromRGB(8, 11, 18)     -- deep obsidian
local C_SURFACE   = Color3.fromRGB(13, 18, 30)    -- tab bar / controls
local C_CARD      = Color3.fromRGB(16, 22, 36)    -- glass card
local C_BORDER    = Color3.fromRGB(34, 48, 74)    -- cool steel border
local C_TAB_ACT   = Color3.fromRGB(22, 35, 58)    -- active tab pill
local C_CYAN      = Color3.fromRGB(0, 238, 255)   -- Godspeed cyan
local C_VIOLET    = Color3.fromRGB(130, 88, 255)  -- Godspeed violet
local C_MINT      = Color3.fromRGB(56, 240, 195)  -- accent highlight
local C_OFF       = Color3.fromRGB(40, 48, 66)    -- toggle OFF
local C_TEXT      = Color3.fromRGB(238, 246, 255)
local C_DIM       = Color3.fromRGB(128, 148, 178)
local C_RED       = Color3.fromRGB(255, 86, 102)
local C_AMBER     = Color3.fromRGB(255, 196, 72)

local GRAD_GODSPEED = ColorSequence.new({
    ColorSequenceKeypoint.new(0, C_CYAN),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(70, 165, 255)),
    ColorSequenceKeypoint.new(1, C_VIOLET),
})

--// SMART TWEEN HELPER (Instant when LowEndMode is ON)
local function smartTween(obj, duration, props, style, dir)
    if not obj or not obj.Parent then return end
    if Config.LowEndMode then
        for k, v in pairs(props) do
            pcall(function() obj[k] = v end)
        end
        return
    end
    local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, props):Play()
end

--// SCREEN GUI
cleanupOldGui("KilluaHubGodspeedUI")
cleanupOldGui("KilluaHubMaruUI")

local MainGui = Instance.new("ScreenGui")
MainGui.Name = "KilluaHubGodspeedUI"
MainGui.ResetOnSpawn = false
MainGui.IgnoreGuiInset = true
MainGui.DisplayOrder = 999
MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
mountGui(MainGui)

--// SUBTLE AMBIENT LIGHTNING LAYER (Auto-disabled in Low-End Mode)
local FxLayer = Instance.new("Frame", MainGui)
FxLayer.Name = "GodspeedFX"
FxLayer.Size = UDim2.new(1, 0, 1, 0)
FxLayer.BackgroundTransparency = 1
FxLayer.Active = false
FxLayer.ZIndex = 1

local function spawnLightningBolt()
    if STOPPED or Config.LowEndMode or not FxLayer.Parent then return end
    local segments = math.random(5, 8)
    local x = math.random(8, 92) / 100
    local y = -0.05
    for _ = 1, segments do
        local h = math.random(45, 85)
        local seg = Instance.new("Frame", FxLayer)
        seg.AnchorPoint = Vector2.new(0.5, 0)
        seg.Position = UDim2.new(x, 0, y, 0)
        seg.Size = UDim2.new(0, math.random(1, 3), 0, h)
        seg.Rotation = math.random(-24, 24)
        seg.BackgroundColor3 = C_CYAN
        seg.BackgroundTransparency = 0.25
        seg.BorderSizePixel = 0
        seg.ZIndex = 1

        local st = Instance.new("UIStroke", seg)
        st.Color = C_VIOLET
        st.Thickness = 1.5
        st.Transparency = 0.45

        x += math.random(-18, 18) / 1000
        y += h / 820

        TweenService:Create(seg, TweenInfo.new(0.28), {BackgroundTransparency = 1}):Play()
        TweenService:Create(st, TweenInfo.new(0.28), {Transparency = 1}):Play()
        task.delay(0.32, function() if seg and seg.Parent then seg:Destroy() end end)
    end
end

--// CLICK RIPPLE EFFECT (Auto-skipped in Low-End Mode)
local function spawnRipple(parent, color)
    if Config.LowEndMode or not parent or not parent.Parent then return end
    local prevClip = parent.ClipsDescendants
    parent.ClipsDescendants = true
    local r = Instance.new("Frame", parent)
    r.AnchorPoint = Vector2.new(0.5, 0.5)
    r.Position = UDim2.new(0.5, 0, 0.5, 0)
    r.Size = UDim2.new(0, 8, 0, 8)
    r.BackgroundColor3 = color or C_CYAN
    r.BackgroundTransparency = 0.65
    r.BorderSizePixel = 0
    r.ZIndex = (parent.ZIndex or 1) + 5
    Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)

    local maxDim = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y, 60) * 1.4
    TweenService:Create(r, TweenInfo.new(0.32, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, maxDim, 0, maxDim),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.34, function()
        if r and r.Parent then r:Destroy() end
        if parent and parent.Parent then parent.ClipsDescendants = prevClip end
    end)
end

--// TOAST NOTIFICATION SYSTEM (Bottom-Right)
local ToastHolder = Instance.new("Frame", MainGui)
ToastHolder.AnchorPoint = Vector2.new(1, 1)
ToastHolder.Position = UDim2.new(1, -16, 1, -16)
ToastHolder.Size = UDim2.new(0, 260, 0, 220)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ZIndex = 120

local ToastList = Instance.new("UIListLayout", ToastHolder)
ToastList.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastList.HorizontalAlignment = Enum.HorizontalAlignment.Right
ToastList.Padding = UDim.new(0, 8)

local function notify(title, msg, accentColor)
    if STOPPED or not ToastHolder.Parent then return end
    local toast = Instance.new("Frame", ToastHolder)
    toast.Size = UDim2.new(1, 0, 0, 50)
    toast.BackgroundColor3 = C_CARD
    toast.BackgroundTransparency = Config.LowEndMode and 0.05 or 1
    toast.BorderSizePixel = 0
    toast.ZIndex = 121
    Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)

    local st = Instance.new("UIStroke", toast)
    st.Color = accentColor or C_CYAN
    st.Thickness = 1.2
    st.Transparency = Config.LowEndMode and 0.2 or 1

    local bar = Instance.new("Frame", toast)
    bar.Position = UDim2.new(0, 0, 0, 8)
    bar.Size = UDim2.new(0, 3, 1, -16)
    bar.BackgroundColor3 = accentColor or C_CYAN
    bar.BorderSizePixel = 0
    bar.ZIndex = 122
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local tLbl = Instance.new("TextLabel", toast)
    tLbl.Position = UDim2.new(0, 12, 0, 7)
    tLbl.Size = UDim2.new(1, -20, 0, 16)
    tLbl.BackgroundTransparency = 1
    tLbl.Text = title
    tLbl.TextColor3 = C_TEXT
    tLbl.Font = Enum.Font.GothamBold
    tLbl.TextSize = 11
    tLbl.TextXAlignment = Enum.TextXAlignment.Left
    tLbl.ZIndex = 122

    local mLbl = Instance.new("TextLabel", toast)
    mLbl.Position = UDim2.new(0, 12, 0, 24)
    mLbl.Size = UDim2.new(1, -20, 0, 18)
    mLbl.BackgroundTransparency = 1
    mLbl.Text = msg
    mLbl.TextColor3 = C_DIM
    mLbl.Font = Enum.Font.Gotham
    mLbl.TextSize = 11
    mLbl.TextXAlignment = Enum.TextXAlignment.Left
    mLbl.ZIndex = 122

    smartTween(toast, 0.2, {BackgroundTransparency = 0.05})
    smartTween(st, 0.2, {Transparency = 0.2})

    task.delay(2.4, function()
        if toast and toast.Parent then
            smartTween(toast, 0.22, {BackgroundTransparency = 1})
            smartTween(st, 0.22, {Transparency = 1})
            task.delay(Config.LowEndMode and 0 or 0.24, function()
                if toast and toast.Parent then toast:Destroy() end
            end)
        end
    end)
end

--// ULTRA-LOW-END BLACK SCREEN AFK OVERLAY (Disables 3D Rendering)
local AfkScreen = Instance.new("Frame", MainGui)
AfkScreen.Name = "BlackScreenAFK"
AfkScreen.Size = UDim2.new(1, 0, 1, 0)
AfkScreen.BackgroundColor3 = Color3.fromRGB(5, 7, 12)
AfkScreen.Visible = false
AfkScreen.ZIndex = 80

local AfkTitle = Instance.new("TextLabel", AfkScreen)
AfkTitle.AnchorPoint = Vector2.new(0.5, 0.5)
AfkTitle.Position = UDim2.new(0.5, 0, 0.45, 0)
AfkTitle.Size = UDim2.new(0, 360, 0, 34)
AfkTitle.BackgroundTransparency = 1
AfkTitle.Text = "⚡ KILLUA HUB • 3D RENDERING OFF"
AfkTitle.TextColor3 = C_CYAN
AfkTitle.Font = Enum.Font.GothamBold
AfkTitle.TextSize = 18
AfkTitle.ZIndex = 81

local AfkSub = Instance.new("TextLabel", AfkScreen)
AfkSub.AnchorPoint = Vector2.new(0.5, 0.5)
AfkSub.Position = UDim2.new(0.5, 0, 0.51, 0)
AfkSub.Size = UDim2.new(0, 360, 0, 22)
AfkSub.BackgroundTransparency = 1
AfkSub.Text = "Low-End AFK Mode Active • GPU Saver Enabled"
AfkSub.TextColor3 = C_DIM
AfkSub.Font = Enum.Font.Gotham
AfkSub.TextSize = 12
AfkSub.ZIndex = 81

local AfkExitBtn = Instance.new("TextButton", AfkScreen)
AfkExitBtn.AnchorPoint = Vector2.new(0.5, 0.5)
AfkExitBtn.Position = UDim2.new(0.5, 0, 0.59, 0)
AfkExitBtn.Size = UDim2.new(0, 190, 0, 34)
AfkExitBtn.BackgroundColor3 = C_TAB_ACT
AfkExitBtn.Text = "Bật lại đồ họa 3D"
AfkExitBtn.TextColor3 = C_TEXT
AfkExitBtn.Font = Enum.Font.GothamBold
AfkExitBtn.TextSize = 12
AfkExitBtn.ZIndex = 82
Instance.new("UICorner", AfkExitBtn).CornerRadius = UDim.new(0, 8)
local AfkExitStroke = Instance.new("UIStroke", AfkExitBtn)
AfkExitStroke.Color = C_CYAN
AfkExitStroke.Thickness = 1.2

local function setBlackScreenAFK(on)
    Config.BlackScreenAFK = on
    AfkScreen.Visible = on
    pcall(function() RunService:Set3dRenderingEnabled(not on) end)
end
AfkExitBtn.MouseButton1Click:Connect(function()
    setBlackScreenAFK(false)
    notify("3D Rendering", "Đã bật lại hiển thị 3D", C_CYAN)
end)

--// WORLD FPS BOOSTER (Batched so low-end devices never freeze)
local worldBoostApplied = false
local function applyWorldBoost()
    if worldBoostApplied then return end
    worldBoostApplied = true

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") or v:IsA("Atmosphere") or v:IsA("Clouds") then
                pcall(function() v.Enabled = false end)
            end
        end
    end)

    pcall(function()
        local t = workspace:FindFirstChildOfClass("Terrain")
        if t then
            t.WaterWaveSize = 0
            t.WaterWaveSpeed = 0
            t.WaterReflectance = 0
            t.WaterTransparency = 0
        end
    end)

    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    task.spawn(function()
        local count = 0
        for _, obj in ipairs(workspace:GetDescendants()) do
            if STOPPED then break end
            if not obj:IsDescendantOf(LP.Character or workspace) or obj:IsDescendantOf(workspace) then
                local inChar = LP.Character and obj:IsDescendantOf(LP.Character)
                if not inChar then
                    if obj:IsA("BasePart") then
                        obj.Material = Enum.Material.SmoothPlastic
                        obj.Reflectance = 0
                        obj.CastShadow = false
                    elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
                        or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles")
                    then
                        obj.Enabled = false
                    elseif obj:IsA("Decal") or obj:IsA("Texture") then
                        obj.Transparency = 1
                    end
                end
            end
            count += 1
            if count % 350 == 0 then
                task.wait()
            end
        end
    end)
end

--// ROTATING GRADIENTS REGISTRY (Stopped automatically in Low-End Mode)
local AnimatedGradients = {}
local function registerAnimGrad(grad)
    table.insert(AnimatedGradients, grad)
    return grad
end

--// TOP FLOATING GODSPEED STATUS PILL
local TopPill = Instance.new("Frame", MainGui)
TopPill.Name = "StatusPill"
TopPill.AnchorPoint = Vector2.new(0.5, 0)
TopPill.Position = UDim2.new(0.5, 0, 0, 12)
TopPill.Size = UDim2.new(0, 260, 0, 44)
TopPill.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
TopPill.BackgroundTransparency = 0.08
TopPill.ZIndex = 90
Instance.new("UICorner", TopPill).CornerRadius = UDim.new(1, 0)

local PillStroke = Instance.new("UIStroke", TopPill)
PillStroke.Color = Color3.fromRGB(255, 255, 255)
PillStroke.Thickness = 1.3
local PillGrad = registerAnimGrad(Instance.new("UIGradient", PillStroke))
PillGrad.Color = GRAD_GODSPEED

local PillIcon = Instance.new("ImageLabel", TopPill)
PillIcon.Position = UDim2.new(0, 8, 0.5, -14)
PillIcon.Size = UDim2.new(0, 28, 0, 28)
PillIcon.BackgroundColor3 = C_CARD
PillIcon.Image = "rbxthumb://type=Asset&id=13100929222&w=150&h=150"
PillIcon.ScaleType = Enum.ScaleType.Crop
PillIcon.ZIndex = 91
Instance.new("UICorner", PillIcon).CornerRadius = UDim.new(1, 0)

local PillTitle = Instance.new("TextLabel", TopPill)
PillTitle.Position = UDim2.new(0, 44, 0, 6)
PillTitle.Size = UDim2.new(0, 120, 0, 16)
PillTitle.BackgroundTransparency = 1
PillTitle.Text = "Killua Hub"
PillTitle.TextColor3 = C_TEXT
PillTitle.Font = Enum.Font.GothamBold
PillTitle.TextSize = 12
PillTitle.TextXAlignment = Enum.TextXAlignment.Left
PillTitle.ZIndex = 91

local PillStatus = Instance.new("TextLabel", TopPill)
PillStatus.Position = UDim2.new(0, 44, 0, 22)
PillStatus.Size = UDim2.new(0, 130, 0, 16)
PillStatus.BackgroundTransparency = 1
PillStatus.Text = "▷ Idle"
PillStatus.TextColor3 = C_CYAN
PillStatus.Font = Enum.Font.Gotham
PillStatus.TextSize = 11
PillStatus.TextXAlignment = Enum.TextXAlignment.Left
PillStatus.ZIndex = 91

local PillFps = Instance.new("TextLabel", TopPill)
PillFps.AnchorPoint = Vector2.new(1, 0.5)
PillFps.Position = UDim2.new(1, -12, 0.5, 0)
PillFps.Size = UDim2.new(0, 74, 0, 22)
PillFps.BackgroundColor3 = C_SURFACE
PillFps.Text = "60 FPS"
PillFps.TextColor3 = C_MINT
PillFps.Font = Enum.Font.GothamBold
PillFps.TextSize = 10
PillFps.ZIndex = 91
Instance.new("UICorner", PillFps).CornerRadius = UDim.new(1, 0)

--// MAIN WINDOW
local Root = Instance.new("Frame", MainGui)
Root.Name = "Root"
Root.AnchorPoint = Vector2.new(0.5, 0.5)
Root.Size = UDim2.new(0, 710, 0, 456)
Root.Position = UDim2.new(0.5, 0, 0.5, 0)
Root.BackgroundColor3 = C_BG
Root.BorderSizePixel = 0
Root.ClipsDescendants = true
Root.ZIndex = 10
Instance.new("UICorner", Root).CornerRadius = UDim.new(0, 14)

local RootScale = Instance.new("UIScale", Root)
RootScale.Scale = 1

local RootStroke = Instance.new("UIStroke", Root)
RootStroke.Color = Color3.fromRGB(255, 255, 255)
RootStroke.Thickness = 1.6
local RootGrad = registerAnimGrad(Instance.new("UIGradient", RootStroke))
RootGrad.Color = GRAD_GODSPEED

-- Neon Top Accent Strip
local TopStrip = Instance.new("Frame", Root)
TopStrip.Size = UDim2.new(1, 0, 0, 2)
TopStrip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopStrip.BorderSizePixel = 0
TopStrip.ZIndex = 12
local StripGrad = registerAnimGrad(Instance.new("UIGradient", TopStrip))
StripGrad.Color = GRAD_GODSPEED

-- Smooth Menu Toggle Function
local menuOpen = true
local function setMenuVisible(show)
    menuOpen = show
    if Config.LowEndMode then
        RootScale.Scale = 1
        Root.Visible = show
        return
    end
    if show then
        Root.Visible = true
        RootScale.Scale = 0.92
        TweenService:Create(RootScale, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
    else
        TweenService:Create(RootScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Scale = 0.92}):Play()
        task.delay(0.14, function()
            if not menuOpen and Root and Root.Parent then Root.Visible = false end
        end)
    end
end

-- Header Bar
local Header = Instance.new("Frame", Root)
Header.Size = UDim2.new(1, 0, 0, 44)
Header.BackgroundTransparency = 1
Header.ZIndex = 12

local HeaderIcon = Instance.new("ImageLabel", Header)
HeaderIcon.Position = UDim2.new(0, 14, 0.5, -11)
HeaderIcon.Size = UDim2.new(0, 22, 0, 22)
HeaderIcon.BackgroundColor3 = C_CARD
HeaderIcon.Image = "rbxthumb://type=Asset&id=13100929222&w=150&h=150"
HeaderIcon.ScaleType = Enum.ScaleType.Crop
HeaderIcon.ZIndex = 13
Instance.new("UICorner", HeaderIcon).CornerRadius = UDim.new(1, 0)
local HIconStroke = Instance.new("UIStroke", HeaderIcon)
HIconStroke.Color = C_CYAN
HIconStroke.Thickness = 1

local HeaderTitle = Instance.new("TextLabel", Header)
HeaderTitle.Position = UDim2.new(0, 44, 0, 0)
HeaderTitle.Size = UDim2.new(0, 92, 1, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "Killua Hub"
HeaderTitle.TextColor3 = C_TEXT
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.TextSize = 14
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.ZIndex = 13

local VerBadge = Instance.new("TextLabel", Header)
VerBadge.AnchorPoint = Vector2.new(0, 0.5)
VerBadge.Position = UDim2.new(0, 124, 0.5, 0)
VerBadge.Size = UDim2.new(0, 88, 0, 18)
VerBadge.BackgroundColor3 = C_TAB_ACT
VerBadge.Text = "GODSPEED v5"
VerBadge.TextColor3 = C_CYAN
VerBadge.Font = Enum.Font.GothamBold
VerBadge.TextSize = 9
VerBadge.ZIndex = 13
Instance.new("UICorner", VerBadge).CornerRadius = UDim.new(1, 0)

-- 1-Click Low-End Mode Quick Button in Header
local LowEndHeaderBtn = Instance.new("TextButton", Header)
LowEndHeaderBtn.AnchorPoint = Vector2.new(1, 0.5)
LowEndHeaderBtn.Position = UDim2.new(1, -104, 0.5, 0)
LowEndHeaderBtn.Size = UDim2.new(0, 114, 0, 24)
LowEndHeaderBtn.BackgroundColor3 = C_SURFACE
LowEndHeaderBtn.Text = "⚡ FX: MAX"
LowEndHeaderBtn.TextColor3 = C_CYAN
LowEndHeaderBtn.Font = Enum.Font.GothamBold
LowEndHeaderBtn.TextSize = 10
LowEndHeaderBtn.AutoButtonColor = false
LowEndHeaderBtn.ZIndex = 13
Instance.new("UICorner", LowEndHeaderBtn).CornerRadius = UDim.new(1, 0)
local LowEndStroke = Instance.new("UIStroke", LowEndHeaderBtn)
LowEndStroke.Color = C_CYAN
LowEndStroke.Thickness = 1

local lowEndSyncCallbacks = {}
local function setLowEndMode(enabled, alsoBoostWorld)
    Config.LowEndMode = enabled
    if enabled then
        LowEndHeaderBtn.Text = "❄ LOW-END: ON"
        LowEndHeaderBtn.TextColor3 = C_MINT
        LowEndHeaderBtn.BackgroundColor3 = Color3.fromRGB(16, 36, 32)
        LowEndStroke.Color = C_MINT
        RootStroke.Color = C_BORDER
        RootGrad.Enabled = false
        PillGrad.Enabled = false
        StripGrad.Enabled = false
        FxLayer.Visible = false
        for _, child in ipairs(FxLayer:GetChildren()) do child:Destroy() end
        if alsoBoostWorld then
            Config.WorldBoost = true
            applyWorldBoost()
        end
        notify("Chế độ máy yếu", "Đã tắt hiệu ứng UI & tối ưu CPU/FPS", C_MINT)
    else
        LowEndHeaderBtn.Text = "⚡ FX: MAX"
        LowEndHeaderBtn.TextColor3 = C_CYAN
        LowEndHeaderBtn.BackgroundColor3 = C_SURFACE
        LowEndStroke.Color = C_CYAN
        RootStroke.Color = Color3.fromRGB(255, 255, 255)
        RootGrad.Enabled = true
        PillGrad.Enabled = true
        StripGrad.Enabled = true
        FxLayer.Visible = true
        notify("Hiệu ứng Godspeed", "Đã bật lại toàn bộ hiệu ứng Neon & FX", C_CYAN)
    end
    for _, cb in ipairs(lowEndSyncCallbacks) do pcall(cb, enabled) end
end

LowEndHeaderBtn.MouseButton1Click:Connect(function()
    setLowEndMode(not Config.LowEndMode, not Config.LowEndMode)
end)

local function makeHeaderBtn(text, offsetX, callback)
    local b = Instance.new("TextButton", Header)
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, offsetX, 0.5, 0)
    b.Size = UDim2.new(0, 26, 0, 26)
    b.BackgroundTransparency = 1
    b.Text = text
    b.TextColor3 = C_DIM
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.ZIndex = 13
    b.MouseEnter:Connect(function() b.TextColor3 = C_TEXT end)
    b.MouseLeave:Connect(function() b.TextColor3 = C_DIM end)
    b.MouseButton1Click:Connect(function() pcall(callback) end)
    return b
end

local isExpanded = false
makeHeaderBtn("×", -12, function() setMenuVisible(false) end)
makeHeaderBtn("□", -40, function()
    isExpanded = not isExpanded
    local targetSize = isExpanded and UDim2.new(0, 820, 0, 520) or UDim2.new(0, 710, 0, 456)
    smartTween(Root, 0.2, {Size = targetSize}, Enum.EasingStyle.Quint)
end)
makeHeaderBtn("—", -68, function() setMenuVisible(false) end)

-- Window Dragging
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
addConn(Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Root.Position
        local ec
        ec = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                if ec then ec:Disconnect() end
            end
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

--// HORIZONTAL TAB BAR (Maru Style + Neon Active Glow)
local TabBarHolder = Instance.new("Frame", Root)
TabBarHolder.Position = UDim2.new(0, 12, 0, 46)
TabBarHolder.Size = UDim2.new(1, -24, 0, 42)
TabBarHolder.BackgroundColor3 = C_SURFACE
TabBarHolder.BorderSizePixel = 0
TabBarHolder.ZIndex = 12
Instance.new("UICorner", TabBarHolder).CornerRadius = UDim.new(0, 10)
local TabBarStroke = Instance.new("UIStroke", TabBarHolder)
TabBarStroke.Color = C_BORDER
TabBarStroke.Thickness = 1

local TabScroll = Instance.new("ScrollingFrame", TabBarHolder)
TabScroll.Size = UDim2.new(1, -8, 1, 0)
TabScroll.Position = UDim2.new(0, 4, 0, 0)
TabScroll.BackgroundTransparency = 1
TabScroll.BorderSizePixel = 0
TabScroll.ScrollBarThickness = 0
TabScroll.ScrollingDirection = Enum.ScrollingDirection.X
TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.X
TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TabScroll.ZIndex = 13

local TabList = Instance.new("UIListLayout", TabScroll)
TabList.FillDirection = Enum.FillDirection.Horizontal
TabList.VerticalAlignment = Enum.VerticalAlignment.Center
TabList.Padding = UDim.new(0, 6)
TabList.SortOrder = Enum.SortOrder.LayoutOrder

local TabPad = Instance.new("UIPadding", TabScroll)
TabPad.PaddingLeft = UDim.new(0, 4)
TabPad.PaddingRight = UDim.new(0, 4)

--// CONTENT HOLDER
local ContentHolder = Instance.new("Frame", Root)
ContentHolder.Position = UDim2.new(0, 12, 0, 96)
ContentHolder.Size = UDim2.new(1, -24, 1, -134)
ContentHolder.BackgroundTransparency = 1
ContentHolder.ZIndex = 12

--// FOOTER BAR
local Footer = Instance.new("Frame", Root)
Footer.AnchorPoint = Vector2.new(0, 1)
Footer.Position = UDim2.new(0, 0, 1, 0)
Footer.Size = UDim2.new(1, 0, 0, 34)
Footer.BackgroundColor3 = Color3.fromRGB(7, 10, 16)
Footer.BorderSizePixel = 0
Footer.ZIndex = 12

local FooterLine = Instance.new("Frame", Footer)
FooterLine.Size = UDim2.new(1, 0, 0, 1)
FooterLine.BackgroundColor3 = C_BORDER
FooterLine.BorderSizePixel = 0
FooterLine.ZIndex = 13

local AvatarImg = Instance.new("ImageLabel", Footer)
AvatarImg.Position = UDim2.new(0, 14, 0.5, -9)
AvatarImg.Size = UDim2.new(0, 18, 0, 18)
AvatarImg.BackgroundColor3 = C_CARD
AvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LP.UserId) .. "&w=48&h=48"
AvatarImg.ZIndex = 13
Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

local UserLbl = Instance.new("TextLabel", Footer)
UserLbl.Position = UDim2.new(0, 38, 0, 0)
UserLbl.Size = UDim2.new(0, 220, 1, 0)
UserLbl.BackgroundTransparency = 1
UserLbl.Text = LP.Name .. "  •  Umi Client"
UserLbl.TextColor3 = C_TEXT
UserLbl.Font = Enum.Font.GothamSemibold
UserLbl.TextSize = 11
UserLbl.TextXAlignment = Enum.TextXAlignment.Left
UserLbl.ZIndex = 13

local KeyBadge = Instance.new("Frame", Footer)
KeyBadge.AnchorPoint = Vector2.new(1, 0.5)
KeyBadge.Position = UDim2.new(1, -14, 0.5, 0)
KeyBadge.Size = UDim2.new(0, 78, 0, 20)
KeyBadge.BackgroundColor3 = C_SURFACE
KeyBadge.ZIndex = 13
Instance.new("UICorner", KeyBadge).CornerRadius = UDim.new(0, 5)
local KeyStroke = Instance.new("UIStroke", KeyBadge)
KeyStroke.Color = C_BORDER
KeyStroke.Thickness = 1

local KeyLbl = Instance.new("TextLabel", KeyBadge)
KeyLbl.Size = UDim2.new(1, 0, 1, 0)
KeyLbl.BackgroundTransparency = 1
KeyLbl.Text = "Right Ctrl"
KeyLbl.TextColor3 = C_DIM
KeyLbl.Font = Enum.Font.Gotham
KeyLbl.TextSize = 10
KeyLbl.ZIndex = 14

--// TAB SYSTEM
local Pages = {}
local TabBtns = {}
local TabLines = {}
local TabStrokes = {}
local TabDefs = {
    {"home", "🏠", "Home"},
    {"farmset", "⚙", "Farm Settings"},
    {"farm", "⚔", "Farm"},
    {"christmas", "🎁", "Christmas Event"},
    {"fruit", "🍎", "Fruit & Shop"},
    {"raid", "💎", "Raid & Sea"},
    {"tp", "🧭", "Teleport"},
    {"misc", "⚡", "Performance & Misc"},
}

local function selectTab(key)
    for k, pg in pairs(Pages) do pg.Visible = (k == key) end
    for k, btn in pairs(TabBtns) do
        local on = (k == key)
        smartTween(btn, 0.16, {
            BackgroundColor3 = on and C_TAB_ACT or C_SURFACE,
            BackgroundTransparency = on and 0 or 1,
            TextColor3 = on and C_TEXT or C_DIM,
        })
        if TabLines[k] then TabLines[k].Visible = on end
        if TabStrokes[k] then TabStrokes[k].Transparency = on and 0.25 or 1 end
    end
end

local function createPage(key, twoCols)
    local page = Instance.new("ScrollingFrame", ContentHolder)
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C_CYAN
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.ZIndex = 13
    Pages[key] = page

    if twoCols then
        local leftCol = Instance.new("Frame", page)
        leftCol.Name = "Left"
        leftCol.Position = UDim2.new(0, 0, 0, 0)
        leftCol.Size = UDim2.new(0.5, -6, 0, 0)
        leftCol.AutomaticSize = Enum.AutomaticSize.Y
        leftCol.BackgroundTransparency = 1
        leftCol.ZIndex = 13
        local ll = Instance.new("UIListLayout", leftCol)
        ll.Padding = UDim.new(0, 10)
        ll.SortOrder = Enum.SortOrder.LayoutOrder

        local rightCol = Instance.new("Frame", page)
        rightCol.Name = "Right"
        rightCol.Position = UDim2.new(0.5, 6, 0, 0)
        rightCol.Size = UDim2.new(0.5, -10, 0, 0)
        rightCol.AutomaticSize = Enum.AutomaticSize.Y
        rightCol.BackgroundTransparency = 1
        rightCol.ZIndex = 13
        local rl = Instance.new("UIListLayout", rightCol)
        rl.Padding = UDim.new(0, 10)
        rl.SortOrder = Enum.SortOrder.LayoutOrder

        return page, leftCol, rightCol
    else
        local list = Instance.new("UIListLayout", page)
        list.Padding = UDim.new(0, 10)
        list.SortOrder = Enum.SortOrder.LayoutOrder
        return page
    end
end

for idx, def in ipairs(TabDefs) do
    local key, icon, label = def[1], def[2], def[3]
    local btn = Instance.new("TextButton", TabScroll)
    btn.Size = UDim2.new(0, math.max(82, #label * 7 + 36), 0, 32)
    btn.BackgroundColor3 = C_SURFACE
    btn.BackgroundTransparency = 1
    btn.Text = icon .. "  " .. label
    btn.TextColor3 = C_DIM
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.LayoutOrder = idx
    btn.ZIndex = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local tStroke = Instance.new("UIStroke", btn)
    tStroke.Color = C_CYAN
    tStroke.Thickness = 1
    tStroke.Transparency = 1

    local line = Instance.new("Frame", btn)
    line.AnchorPoint = Vector2.new(0.5, 1)
    line.Position = UDim2.new(0.5, 0, 1, 1)
    line.Size = UDim2.new(0.75, 0, 0, 2)
    line.BackgroundColor3 = C_CYAN
    line.BorderSizePixel = 0
    line.Visible = false
    line.ZIndex = 15
    local lg = Instance.new("UIGradient", line)
    lg.Color = GRAD_GODSPEED

    TabBtns[key] = btn
    TabLines[key] = line
    TabStrokes[key] = tStroke
    btn.MouseButton1Click:Connect(function()
        spawnRipple(btn, C_CYAN)
        selectTab(key)
    end)
end

--// UI BUILDERS (Hover-Glowing Cards, Gradient Toggles, Dropdowns, Sliders, Buttons)
local function nextOrder(parent)
    local m = 0
    for _, c in ipairs(parent:GetChildren()) do
        if c:IsA("GuiObject") and c.LayoutOrder > m then m = c.LayoutOrder end
    end
    return m + 1
end

local function createSection(col, title)
    local wrap = Instance.new("Frame", col)
    wrap.Size = UDim2.new(1, 0, 0, 0)
    wrap.AutomaticSize = Enum.AutomaticSize.Y
    wrap.BackgroundTransparency = 1
    wrap.LayoutOrder = nextOrder(col)
    wrap.ZIndex = 14

    local wList = Instance.new("UIListLayout", wrap)
    wList.Padding = UDim.new(0, 6)
    wList.SortOrder = Enum.SortOrder.LayoutOrder

    local header = Instance.new("TextLabel", wrap)
    header.Size = UDim2.new(1, 0, 0, 18)
    header.BackgroundTransparency = 1
    header.Text = "⚡ " .. title
    header.TextColor3 = C_CYAN
    header.Font = Enum.Font.GothamBold
    header.TextSize = 11
    header.TextXAlignment = Enum.TextXAlignment.Left
    header.LayoutOrder = 1
    header.ZIndex = 14

    local card = Instance.new("Frame", wrap)
    card.Size = UDim2.new(1, 0, 0, 0)
    card.AutomaticSize = Enum.AutomaticSize.Y
    card.BackgroundColor3 = C_CARD
    card.BorderSizePixel = 0
    card.LayoutOrder = 2
    card.ZIndex = 14
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", card)
    st.Color = C_BORDER
    st.Thickness = 1

    card.MouseEnter:Connect(function()
        if not Config.LowEndMode then smartTween(st, 0.16, {Color = C_CYAN}) end
    end)
    card.MouseLeave:Connect(function()
        if not Config.LowEndMode then smartTween(st, 0.18, {Color = C_BORDER}) end
    end)

    local cList = Instance.new("UIListLayout", card)
    cList.SortOrder = Enum.SortOrder.LayoutOrder

    return card
end

local function addDivider(card)
    if nextOrder(card) > 1 then
        local d = Instance.new("Frame", card)
        d.Size = UDim2.new(1, -24, 0, 1)
        d.BackgroundColor3 = C_BORDER
        d.BackgroundTransparency = 0.35
        d.BorderSizePixel = 0
        d.LayoutOrder = nextOrder(card)
        d.ZIndex = 15
    end
end

local function addToggle(card, text, key, default, callback)
    addDivider(card)
    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder(card)
    row.ZIndex = 15

    local lbl = Instance.new("TextLabel", row)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.Size = UDim2.new(1, -76, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15

    local pill = Instance.new("Frame", row)
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -14, 0.5, 0)
    pill.Size = UDim2.new(0, 42, 0, 22)
    pill.BackgroundColor3 = default and C_CYAN or C_OFF
    pill.ZIndex = 15
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local pillGrad = Instance.new("UIGradient", pill)
    pillGrad.Color = GRAD_GODSPEED
    pillGrad.Enabled = default

    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.ZIndex = 16
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    Config[key] = default

    local function applyVisual(on)
        pillGrad.Enabled = on and (not Config.LowEndMode)
        smartTween(pill, 0.16, {BackgroundColor3 = on and C_CYAN or C_OFF})
        smartTween(knob, 0.16, {
            Position = on and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        })
    end

    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 17
    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        local on = Config[key]
        spawnRipple(row, on and C_CYAN or C_VIOLET)
        applyVisual(on)
        if callback then pcall(callback, on) end
    end)

    return row, applyVisual
end

local function addDropdown(card, text, options, key, default)
    addDivider(card)
    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder(card)
    row.ZIndex = 15

    local lbl = Instance.new("TextLabel", row)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.Size = UDim2.new(0.5, -14, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15

    local idx = 1
    for i, opt in ipairs(options) do
        if opt == default then idx = i break end
    end
    Config[key] = options[idx]

    local dd = Instance.new("TextButton", row)
    dd.AnchorPoint = Vector2.new(1, 0.5)
    dd.Position = UDim2.new(1, -14, 0.5, 0)
    dd.Size = UDim2.new(0, 138, 0, 28)
    dd.BackgroundColor3 = C_SURFACE
    dd.Text = "  " .. tostring(Config[key]) .. "  ▾"
    dd.TextColor3 = C_TEXT
    dd.Font = Enum.Font.GothamSemibold
    dd.TextSize = 11
    dd.AutoButtonColor = false
    dd.ZIndex = 16
    Instance.new("UICorner", dd).CornerRadius = UDim.new(0, 7)
    local st = Instance.new("UIStroke", dd)
    st.Color = C_BORDER
    st.Thickness = 1

    dd.MouseButton1Click:Connect(function()
        idx = (idx % #options) + 1
        Config[key] = options[idx]
        dd.Text = "  " .. tostring(Config[key]) .. "  ▾"
        spawnRipple(dd, C_CYAN)
    end)
    return row
end

local function addStatusRow(card, labelText, initialValue)
    addDivider(card)
    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder(card)
    row.ZIndex = 15

    local t1 = Instance.new("TextLabel", row)
    t1.Position = UDim2.new(0, 14, 0, 6)
    t1.Size = UDim2.new(1, -28, 0, 16)
    t1.BackgroundTransparency = 1
    t1.Text = labelText
    t1.TextColor3 = C_TEXT
    t1.Font = Enum.Font.Gotham
    t1.TextSize = 12
    t1.TextXAlignment = Enum.TextXAlignment.Left
    t1.ZIndex = 15

    local t2 = Instance.new("TextLabel", row)
    t2.Position = UDim2.new(0, 14, 0, 22)
    t2.Size = UDim2.new(1, -28, 0, 16)
    t2.BackgroundTransparency = 1
    t2.Text = initialValue or "Off"
    t2.TextColor3 = C_DIM
    t2.Font = Enum.Font.GothamSemibold
    t2.TextSize = 11
    t2.TextXAlignment = Enum.TextXAlignment.Left
    t2.ZIndex = 15

    return t2
end

local function addSlider(card, text, min, max, default, key, suffix)
    addDivider(card)
    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, 0, 0, 52)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder(card)
    row.ZIndex = 15

    local lbl = Instance.new("TextLabel", row)
    lbl.Position = UDim2.new(0, 14, 0, 6)
    lbl.Size = UDim2.new(1, -28, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = text .. ": " .. tostring(default) .. (suffix or "")
    lbl.TextColor3 = C_TEXT
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 15

    local bar = Instance.new("TextButton", row)
    bar.Position = UDim2.new(0, 14, 0, 30)
    bar.Size = UDim2.new(1, -28, 0, 10)
    bar.BackgroundColor3 = C_OFF
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.ZIndex = 16
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = C_CYAN
    fill.BorderSizePixel = 0
    fill.ZIndex = 17
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local fg = Instance.new("UIGradient", fill)
    fg.Color = GRAD_GODSPEED

    Config[key] = default
    local sliding = false
    local function update(pos)
        local rel = math.clamp((pos.X - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local val = math.floor(min + rel * (max - min) + 0.5)
        Config[key] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = text .. ": " .. tostring(val) .. (suffix or "")
    end

    addConn(bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            update(input.Position)
            local ec
            ec = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    sliding = false
                    if ec then ec:Disconnect() end
                end
            end)
        end
    end))
    addConn(UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position)
        end
    end))
    return row
end

local function addButton(card, text, callback, danger)
    addDivider(card)
    local row = Instance.new("Frame", card)
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder(card)
    row.ZIndex = 15

    local btn = Instance.new("TextButton", row)
    btn.Position = UDim2.new(0, 10, 0, 5)
    btn.Size = UDim2.new(1, -20, 0, 32)
    btn.BackgroundColor3 = danger and Color3.fromRGB(95, 22, 34) or C_TAB_ACT
    btn.Text = text
    btn.TextColor3 = C_TEXT
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.AutoButtonColor = false
    btn.ZIndex = 16
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", btn)
    st.Color = danger and C_RED or C_BORDER
    st.Thickness = 1

    btn.MouseEnter:Connect(function()
        if not Config.LowEndMode then
            smartTween(btn, 0.12, {BackgroundColor3 = danger and Color3.fromRGB(130, 30, 46) or Color3.fromRGB(30, 48, 82)})
        end
    end)
    btn.MouseLeave:Connect(function()
        if not Config.LowEndMode then
            smartTween(btn, 0.12, {BackgroundColor3 = danger and Color3.fromRGB(95, 22, 34) or C_TAB_ACT})
        end
    end)
    btn.MouseButton1Click:Connect(function()
        spawnRipple(btn, danger and C_RED or C_CYAN)
        pcall(callback)
    end)
    return btn
end

-- ============================================================================
-- TAB 1: HOME (3-Column Godspeed Dashboard)
-- ============================================================================
local HomePage = createPage("home", false)

local GreetTitle = Instance.new("TextLabel", HomePage)
GreetTitle.Size = UDim2.new(1, 0, 0, 26)
GreetTitle.BackgroundTransparency = 1
GreetTitle.Text = "Welcome back, " .. LP.DisplayName
GreetTitle.TextColor3 = C_TEXT
GreetTitle.Font = Enum.Font.GothamBold
GreetTitle.TextSize = 18
GreetTitle.TextXAlignment = Enum.TextXAlignment.Left
GreetTitle.LayoutOrder = 1
GreetTitle.ZIndex = 14

local GreetSub = Instance.new("TextLabel", HomePage)
GreetSub.Size = UDim2.new(1, 0, 0, 16)
GreetSub.BackgroundTransparency = 1
GreetSub.Text = "Blox Fruits • Killua Hub Godspeed v5.0"
GreetSub.TextColor3 = C_CYAN
GreetSub.Font = Enum.Font.Gotham
GreetSub.TextSize = 11
GreetSub.TextXAlignment = Enum.TextXAlignment.Left
GreetSub.LayoutOrder = 2
GreetSub.ZIndex = 14

local function createStatGrid(parent, sectionTitle, items)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1, 0, 0, 18)
    lbl.BackgroundTransparency = 1
    lbl.Text = "⚡ " .. sectionTitle
    lbl.TextColor3 = C_DIM
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = nextOrder(parent)
    lbl.ZIndex = 14

    local grid = Instance.new("Frame", parent)
    grid.Size = UDim2.new(1, -6, 0, 0)
    grid.AutomaticSize = Enum.AutomaticSize.Y
    grid.BackgroundTransparency = 1
    grid.LayoutOrder = nextOrder(parent)
    grid.ZIndex = 14

    local gl = Instance.new("UIGridLayout", grid)
    gl.CellSize = UDim2.new(0.333, -6, 0, 64)
    gl.CellPadding = UDim2.new(0, 8, 0, 8)
    gl.SortOrder = Enum.SortOrder.LayoutOrder

    local valueLabels = {}
    for i, item in ipairs(items) do
        local box = Instance.new("Frame", grid)
        box.BackgroundColor3 = C_CARD
        box.BorderSizePixel = 0
        box.LayoutOrder = i
        box.ZIndex = 14
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
        local st = Instance.new("UIStroke", box)
        st.Color = C_BORDER
        st.Thickness = 1

        local kLbl = Instance.new("TextLabel", box)
        kLbl.Position = UDim2.new(0, 12, 0, 10)
        kLbl.Size = UDim2.new(1, -24, 0, 16)
        kLbl.BackgroundTransparency = 1
        kLbl.Text = item[1]
        kLbl.TextColor3 = C_DIM
        kLbl.Font = Enum.Font.Gotham
        kLbl.TextSize = 11
        kLbl.TextXAlignment = Enum.TextXAlignment.Left
        kLbl.ZIndex = 15

        local vLbl = Instance.new("TextLabel", box)
        vLbl.Position = UDim2.new(0, 12, 0, 30)
        vLbl.Size = UDim2.new(1, -24, 0, 20)
        vLbl.BackgroundTransparency = 1
        vLbl.Text = item[2]
        vLbl.TextColor3 = C_TEXT
        vLbl.Font = Enum.Font.GothamBold
        vLbl.TextSize = 12
        vLbl.TextXAlignment = Enum.TextXAlignment.Left
        vLbl.ZIndex = 15
        valueLabels[item[3]] = vLbl
    end
    return valueLabels
end

local ServerStatLbls = createStatGrid(HomePage, "Server & Performance", {
    {"Place Id", tostring(game.PlaceId), "PlaceId"},
    {"Session Time", "0m 0s", "SessionTime"},
    {"FPS / Ping", "60 FPS • -- ms", "Perf"},
})

local LocalStatLbls = createStatGrid(HomePage, "World Status", {
    {"Players In Server", tostring(#Players:GetPlayers()), "Players"},
    {"Mirage Island", "Mirage Island: ✕", "Mirage"},
    {"Prehistoric Island", "Prehistoric Island: ✕", "Prehistoric"},
})

-- ============================================================================
-- TAB 2: FARM SETTINGS (2-Column)
-- ============================================================================
local _, fsLeft, fsRight = createPage("farmset", true)

local secWeapon = createSection(fsLeft, "Weapon Settings")
addDropdown(secWeapon, "Select Weapon", {"Sword", "Melee", "Blox Fruit", "Gun"}, "Weapon", "Sword")

local secFarmOpt = createSection(fsLeft, "Farm Options")
addToggle(secFarmOpt, "Bring Mob", "BringMob", true)
addToggle(secFarmOpt, "Allow Attack M1 Fruits", "AllowM1Fruits", true)
addToggle(secFarmOpt, "Double Attack", "DoubleAttack", true)
addToggle(secFarmOpt, "Allow Dragonstorm Attack", "AllowDragonstorm", false)
addToggle(secFarmOpt, "Allow Soul Guitar Attack", "AllowSoulGuitar", false)

local secChar = createSection(fsRight, "Character Settings")
addToggle(secChar, "Auto Use Buso", "AutoBuso", true)
addToggle(secChar, "Auto Use Ken", "AutoKen", true)

local secRace = createSection(fsRight, "Race Ability Settings")
addToggle(secRace, "Auto Turn On Race V3", "AutoRaceV3", true)
addToggle(secRace, "Auto Turn On Race V4", "AutoRaceV4", true)

local secMove = createSection(fsRight, "Movement")
addToggle(secMove, "Auto Tween Speed", "AutoTweenSpeed", false)
addToggle(secMove, "Instant TP", "FastTP", true)

-- ============================================================================
-- TAB 3: FARM
-- ============================================================================
local _, fLeft, fRight = createPage("farm", true)

local secMainFarm = createSection(fLeft, "Auto Farm")
addToggle(secMainFarm, "Auto Farm Level", "AutoFarm", false)
addToggle(secMainFarm, "Auto Farm Nearest", "AutoFarmNearest", false)
addToggle(secMainFarm, "Auto Quest", "AutoQuest", false)
addToggle(secMainFarm, "Auto Attack", "AutoAttack", true)
addToggle(secMainFarm, "Kill Aura", "KillAura", false)

local secRange = createSection(fRight, "Range & Quest")
addSlider(secRange, "Farm Radius", 50, 300, 120, "FarmRadius", " studs")
addSlider(secRange, "Attack Range", 20, 120, 55, "AttackRange", " studs")
addButton(secRange, "Start Quest Now", function()
    startQuest()
    notify("Quest", "Đã gửi yêu cầu nhận Quest", C_CYAN)
end)

-- ============================================================================
-- TAB 4: CHRISTMAS EVENT
-- ============================================================================
local _, xLeft, xRight = createPage("christmas", true)

local secSanta = createSection(xLeft, "Santa Delivery")
addToggle(secSanta, "Auto Santa Delivery", "AutoSantaDelivery", false)
addToggle(secSanta, "Trade Stockings For More Gifts", "TradeStockings", false)
local SantaStatusLbl = addStatusRow(secSanta, "Status", "Off")

local secKrampus = createSection(xLeft, "Krampus")
addToggle(secKrampus, "Auto Krampus", "AutoKrampus", false)
addToggle(secKrampus, "Auto Summon Krampus", "AutoSummonKrampus", false)
addToggle(secKrampus, "Dodge Krampus Skills", "DodgeKrampus", false)

local secGiftBox = createSection(xRight, "Gift Boxes")
addToggle(secGiftBox, "Auto Gift Boxes", "AutoGiftBoxes", false)
local GiftStatusLbl = addStatusRow(secGiftBox, "Status", "Off")

local secPresents = createSection(xRight, "Christmas Presents")
addToggle(secPresents, "Auto Christmas Presents", "AutoChristmasPresents", false)
addDropdown(secPresents, "Gift Box Action", {"Store In Inventory", "Open Immediately"}, "GiftBoxAction", "Store In Inventory")

-- ============================================================================
-- TAB 5: FRUIT & SHOP
-- ============================================================================
local _, frLeft, frRight = createPage("fruit", true)

local secFruit = createSection(frLeft, "Fruit Automation")
addToggle(secFruit, "Auto Collect Fruit", "AutoFruit", false)
addToggle(secFruit, "Fruit Sniper (ESP + TP)", "FruitSniper", false)
addToggle(secFruit, "Fruit ESP", "FruitESP", false)
addToggle(secFruit, "Auto Buy Unowned Fruit", "AutoBuyFruit", false)
addToggle(secFruit, "Auto Random Gacha", "RandomGacha", false)

local secShop = createSection(frRight, "Quick Shop Actions")
addButton(secShop, "Reroll Race", function() callCommF("BlackbeardReward", "Race", "2") end)
addButton(secShop, "Reset Stats", function() callCommF("ResetStats") end)
addButton(secShop, "Buy Bomb Fruit", function() callCommF("BuyFruit", "Bomb Fruit") end)

-- ============================================================================
-- TAB 6: RAID & SEA
-- ============================================================================
local _, rLeft, rRight = createPage("raid", true)

local secRaid = createSection(rLeft, "Raid")
addToggle(secRaid, "Auto Raid", "AutoRaid", false)
addToggle(secRaid, "Multi Raid", "MultiRaid", false)
addToggle(secRaid, "Raid Awaken", "RaidAwaken", false)

local secSea = createSection(rRight, "Sea Events & Progression")
addToggle(secSea, "Auto Mirage", "Mirage", false)
addToggle(secSea, "Auto Leviathan", "Leviathan", false)
addToggle(secSea, "Auto Prehistoric", "Prehistoric", false)
addToggle(secSea, "Auto Sea 2 (Lv700)", "AutoSecondSea", false)
addToggle(secSea, "Auto Sea 3 (Lv1500)", "AutoThirdSea", false)

-- ============================================================================
-- TAB 7: TELEPORT
-- ============================================================================
local _, tpLeft, tpRight = createPage("tp", true)
local secTp1 = createSection(tpLeft, "First & Second Sea")
local secTp2 = createSection(tpRight, "Third Sea & Special")

local IslandsLeft = {
    {"Start Island", Vector3.new(1079, 16, -1414)},
    {"Marine Fortress", Vector3.new(-2650, 22, -2060)},
    {"Pirate Village", Vector3.new(781, 12, 3133)},
    {"Jungle", Vector3.new(-1796, 30, -3536)},
    {"Skylands", Vector3.new(-5125, 690, -3320)},
    {"Kingdom of Rose", Vector3.new(-2322, 13, 1661)},
    {"Green Zone", Vector3.new(-2240, 60, -1895)},
    {"Ice Castle", Vector3.new(6079, 15, 1373)},
}
local IslandsRight = {
    {"Port Town", Vector3.new(-707, 18, 1078)},
    {"Hydra Island", Vector3.new(4750, 61, -4110)},
    {"Great Tree", Vector3.new(2380, 44, -4550)},
    {"Castle on the Sea", Vector3.new(-5100, 60, 2890)},
    {"Forgotten Island", Vector3.new(3737, 13, -6899)},
    {"Marineford", Vector3.new(-5620, 15, -2473)},
    {"Fountain City", Vector3.new(1445, 50, -5545)},
    {"Graveyard", Vector3.new(-5535, 19, 211)},
}
for _, isl in ipairs(IslandsLeft) do addButton(secTp1, isl[1], function() safeTP(isl[2]) end) end
for _, isl in ipairs(IslandsRight) do addButton(secTp2, isl[1], function() safeTP(isl[2]) end) end

-- ============================================================================
-- TAB 8: PERFORMANCE (LOW-END MODE) & MISC
-- ============================================================================
local _, mLeft, mRight = createPage("misc", true)

local secPerf = createSection(mLeft, "Chế Độ Máy Yếu (Low-End / Potato)")
local _, syncLowEndToggle = addToggle(secPerf, "Low-End UI Mode (Tắt FX & Tween)", "LowEndMode", false, function(on)
    setLowEndMode(on, false)
end)
table.insert(lowEndSyncCallbacks, syncLowEndToggle)

addToggle(secPerf, "World FPS Boost (Giảm đồ họa Map)", "WorldBoost", false, function(on)
    if on then
        applyWorldBoost()
        notify("World FPS Boost", "Đang tối ưu bóng đổ, hạt & vật liệu map...", C_MINT)
    end
end)
addToggle(secPerf, "Black Screen AFK (Tắt 3D siêu nhẹ)", "BlackScreenAFK", false, function(on)
    setBlackScreenAFK(on)
end)
addSlider(secPerf, "FPS Limit (0 = Không giới hạn)", 0, 240, 0, "FPSLimit", " FPS")

local secPlr = createSection(mLeft, "Player & Combat")
addToggle(secPlr, "Player ESP", "PlayerESP", false)
addToggle(secPlr, "Auto Bounty", "AutoBounty", false)
addToggle(secPlr, "Noclip", "Noclip", false, function(v)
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
addToggle(secPlr, "Walk on Water", "WalkWater", false)
addToggle(secPlr, "Speed Boost", "SpeedBoost", false, function(v)
    local h = getHum()
    if h then h.WalkSpeed = v and 95 or 16 end
end)
addToggle(secPlr, "Super Jump", "SuperJump", false, function(v)
    local h = getHum()
    if h then h.JumpPower = v and 120 or 50 end
end)

local secSys = createSection(mRight, "Safety & System")
addToggle(secSys, "Anti-AFK", "AntiAFK", true)
addToggle(secSys, "Smart Anti-Ban", "AntiBan", true)
addToggle(secSys, "Safe Delay (Jitter)", "SafeDelay", true)
addToggle(secSys, "Admin/Mod Alert", "AdminAlert", true)
addToggle(secSys, "Hide on Screenshot", "HideOnScreenshot", true)
addButton(secSys, "PANIC — EMERGENCY STOP", function()
    STOPPED = true
    pcall(function() RunService:Set3dRenderingEnabled(true) end)
    pcall(function() for _, c in ipairs(Connections) do c:Disconnect() end end)
    if MainGui and MainGui.Parent then MainGui:Destroy() end
end, true)

selectTab("home")

--// DRAGGABLE CIRCULAR KILLUA BUTTON (Godspeed Neon Ring)
local KilluaFloat = Instance.new("TextButton", MainGui)
KilluaFloat.Name = "KilluaFloat"
KilluaFloat.Size = UDim2.new(0, 56, 0, 56)
KilluaFloat.Position = UDim2.new(0, 18, 0, 110)
KilluaFloat.BackgroundColor3 = C_BG
KilluaFloat.Text = ""
KilluaFloat.AutoButtonColor = false
KilluaFloat.Active = true
KilluaFloat.ZIndex = 100
Instance.new("UICorner", KilluaFloat).CornerRadius = UDim.new(1, 0)

local FloatScale = Instance.new("UIScale", KilluaFloat)
FloatScale.Scale = 1

local FloatStroke = Instance.new("UIStroke", KilluaFloat)
FloatStroke.Thickness = 2.4
FloatStroke.Color = Color3.fromRGB(255, 255, 255)
local FloatGrad = registerAnimGrad(Instance.new("UIGradient", FloatStroke))
FloatGrad.Color = GRAD_GODSPEED

local KilluaImg = Instance.new("ImageLabel", KilluaFloat)
KilluaImg.Size = UDim2.new(1, -6, 1, -6)
KilluaImg.Position = UDim2.new(0, 3, 0, 3)
KilluaImg.BackgroundTransparency = 1
KilluaImg.Image = "rbxthumb://type=Asset&id=13100929222&w=150&h=150"
KilluaImg.ScaleType = Enum.ScaleType.Crop
KilluaImg.ZIndex = 101
Instance.new("UICorner", KilluaImg).CornerRadius = UDim.new(1, 0)

local BoltBadge = Instance.new("TextLabel", KilluaFloat)
BoltBadge.AnchorPoint = Vector2.new(1, 1)
BoltBadge.Position = UDim2.new(1, 2, 1, 2)
BoltBadge.Size = UDim2.new(0, 20, 0, 20)
BoltBadge.BackgroundColor3 = C_SURFACE
BoltBadge.Text = "⚡"
BoltBadge.TextColor3 = C_CYAN
BoltBadge.Font = Enum.Font.GothamBold
BoltBadge.TextSize = 11
BoltBadge.ZIndex = 102
Instance.new("UICorner", BoltBadge).CornerRadius = UDim.new(1, 0)
local BadgeStroke = Instance.new("UIStroke", BoltBadge)
BadgeStroke.Color = C_CYAN
BadgeStroke.Thickness = 1

local fDrag, fStartPos, fStartPosInput, moved = false, nil, nil, false
addConn(KilluaFloat.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fDrag = true
        moved = false
        fStartPos = KilluaFloat.Position
        fStartPosInput = input.Position
        smartTween(FloatScale, 0.08, {Scale = 0.92})
        local ec
        ec = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                smartTween(FloatScale, 0.12, {Scale = 1})
                if fDrag then
                    fDrag = false
                    if not moved then setMenuVisible(not menuOpen) end
                end
                if ec then ec:Disconnect() end
            end
        end)
    end
end))
addConn(UserInputService.InputChanged:Connect(function(input)
    if fDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - fStartPosInput
        if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then moved = true end
        local cam = workspace.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        KilluaFloat.Position = UDim2.new(
            0, math.clamp(fStartPos.X.Offset + delta.X, 0, math.max(0, vp.X - 56)),
            0, math.clamp(fStartPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 56))
        )
    end
end))

--// UI ANIMATION & FPS TRACKER (Zero overhead when LowEndMode is ON)
local frameCount, lastFpsTick, currentFps = 0, os.clock(), 60
local rotAngle = 0
addConn(RunService.RenderStepped:Connect(function(dt)
    if STOPPED then return end
    frameCount += 1
    local now = os.clock()
    if now - lastFpsTick >= 0.5 then
        currentFps = math.floor(frameCount / (now - lastFpsTick) + 0.5)
        frameCount = 0
        lastFpsTick = now
    end
    if not Config.LowEndMode then
        rotAngle = (rotAngle + dt * 55) % 360
        for _, g in ipairs(AnimatedGradients) do
            if g and g.Parent and g.Enabled then
                g.Rotation = rotAngle
            end
        end
    end
end))

-- Ambient Lightning Spawner
task.spawn(function()
    while not STOPPED and MainGui.Parent do
        task.wait(Config.LowEndMode and 4 or math.random(4, 8))
        if not Config.LowEndMode then
            spawnLightningBolt()
        end
    end
end)

--// ESP SYSTEM
local EspFolder = Instance.new("Folder", MainGui)
EspFolder.Name = "KilluaESP"
local espPlayers, espFruits = {}, {}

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

--// DASHBOARD UPDATER (1s normal, 2.5s in Low-End Mode)
task.spawn(function()
    while not STOPPED do
        task.wait(Config.LowEndMode and 2.5 or 1)
        local elapsed = math.floor(os.clock() - START_TICK)
        ServerStatLbls.SessionTime.Text = string.format("%dm %ds", math.floor(elapsed / 60), elapsed % 60)

        local pingMs = "--"
        pcall(function()
            local item = Stats.Network.ServerStatsItem["Data Ping"]
            if item then pingMs = tostring(math.floor(item:GetValue())) end
        end)
        ServerStatLbls.Perf.Text = string.format("%d FPS • %s ms", currentFps, pingMs)
        PillFps.Text = tostring(currentFps) .. " FPS"
        PillFps.TextColor3 = currentFps >= 45 and C_MINT or (currentFps >= 25 and C_AMBER or C_RED)

        LocalStatLbls.Players.Text = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)

        local hasMirage = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("MysticIsland") ~= nil
        LocalStatLbls.Mirage.Text = hasMirage and "Mirage Island: ✓" or "Mirage Island: ✕"
        LocalStatLbls.Mirage.TextColor3 = hasMirage and C_MINT or C_TEXT

        local hasPre = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("PrehistoricIsland") ~= nil
        LocalStatLbls.Prehistoric.Text = hasPre and "Prehistoric Island: ✓" or "Prehistoric Island: ✕"
        LocalStatLbls.Prehistoric.TextColor3 = hasPre and C_MINT or C_TEXT

        SantaStatusLbl.Text = Config.AutoSantaDelivery and "Running" or "Off"
        SantaStatusLbl.TextColor3 = Config.AutoSantaDelivery and C_CYAN or C_DIM
        GiftStatusLbl.Text = Config.AutoGiftBoxes and "Running" or "Off"
        GiftStatusLbl.TextColor3 = Config.AutoGiftBoxes and C_CYAN or C_DIM
    end
end)

--// MAIN FEATURE LOOP
task.spawn(function()
    while not STOPPED do
        local delaySec = Config.LowEndMode and 0.25 or (Config.SafeDelay and jitter(0.14, 0.24) or 0.1)
        task.wait(delaySec)

        if Config.AntiBan and Config.AdminAlert then
            local adm = checkServerAdmins()
            if adm and not isHighRiskServer then
                isHighRiskServer = true
                Config.AutoFarm = false
                Config.AutoBounty = false
                PillStatus.Text = "⚠ ADMIN: " .. adm
                PillStatus.TextColor3 = C_RED
                notify("ADMIN DETECTED", "Đã tạm dừng Farm (" .. adm .. ")", C_RED)
            end
        end

        if not isHighRiskServer then
            local statusText = "▷ Idle"

            maintainCharacterBuffs()

            if Config.AutoFarm or Config.AutoFarmNearest then
                local searchRange = Config.AutoFarm and math.max(Config.FarmRadius, 2500) or Config.FarmRadius
                local enemy = getNearestEnemy(searchRange)
                if enemy then
                    local hrp = getHRP()
                    local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                    if hrp and ehrp then
                        statusText = "▷ " .. enemy.Name
                        -- Keep noclip active while hovering/farming so character doesn't get stuck
                        local c = getChar()
                        if c then
                            for _, part in ipairs(c:GetDescendants()) do
                                if part:IsA("BasePart") then part.CanCollide = false end
                            end
                        end
                        bringNearbyMobs(enemy)
                        local dist = (ehrp.Position - hrp.Position).Magnitude
                        if dist > 22 then
                            safeTP(ehrp.Position, 14)
                        else
                            zeroVelocity(hrp)
                            hrp.CFrame = CFrame.new(ehrp.Position + Vector3.new(0, 14, 0))
                        end
                        if Config.AutoAttack and dist <= Config.AttackRange then
                            doAttack(enemy)
                        end
                    end
                else
                    statusText = "▷ No mob in range"
                    stopTween()
                end
            else
                stopTween()
            end

            if Config.KillAura then
                local e = getNearestEnemy(Config.AttackRange + 15)
                if e and Config.AutoAttack then doAttack(e) end
            end

            if Config.AutoFruit or Config.FruitSniper then
                local pos = findFruit()
                if pos then
                    statusText = "▷ Collecting Fruit"
                    local hrp = getHRP()
                    if hrp and (pos - hrp.Position).Magnitude > 4 then safeTP(pos) end
                end
            end

            if Config.AutoKrampus or Config.AutoSantaDelivery or Config.AutoChristmasPresents then
                local enemy = getNearestEnemy(220)
                if enemy and (enemy.Name:lower():find("krampus") or enemy.Name:lower():find("candy") or enemy.Name:lower():find("elf")) then
                    statusText = "▷ Event: " .. enemy.Name
                    local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                    if ehrp then
                        safeTP(ehrp.Position)
                        if Config.AutoAttack then doAttack(enemy) end
                    end
                end
            end

            if Config.AutoBounty then
                statusText = "▷ Auto Bounty"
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

            if Config.AutoBuyFruit then
                pcall(function()
                    local fruit = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Fruit")
                    if fruit and fruit.Value == "None" then
                        callCommF("BuyFruit", "Bomb Fruit")
                    end
                end)
            end

            PillStatus.Text = statusText
            PillStatus.TextColor3 = C_CYAN
        end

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
            for plr, d in pairs(espPlayers) do
                if not plr.Parent or not d.box or not d.box.Adornee or not d.box.Adornee.Parent then
                    if d.box then d.box:Destroy() end
                    if d.bill then d.bill:Destroy() end
                    espPlayers[plr] = nil
                end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp and not espPlayers[plr] then
                        local b, l = createESPBox(hrp, C_RED, plr.Name)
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
            for m, d in pairs(espFruits) do
                if not m.Parent or not d.box or not d.box.Adornee or not d.box.Adornee.Parent then
                    if d.box then d.box:Destroy() end
                    if d.bill then d.bill:Destroy() end
                    espFruits[m] = nil
                end
            end
            local _, model = findFruit()
            if model and not espFruits[model] then
                local p = model:FindFirstChild("Handle") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
                if p then
                    local b, l = createESPBox(p, C_MINT, model.Name)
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
    if input.KeyCode == Enum.KeyCode.RightControl or input.KeyCode == Enum.KeyCode.RightShift then
        setMenuVisible(not menuOpen)
    elseif input.KeyCode == Enum.KeyCode.Delete then
        STOPPED = true
        pcall(function() RunService:Set3dRenderingEnabled(true) end)
        pcall(function() for _, c in ipairs(Connections) do c:Disconnect() end end)
        if MainGui and MainGui.Parent then MainGui:Destroy() end
    end
end))

-- Anti-screenshot hook
if Config.HideOnScreenshot then
    pcall(function()
        if hookfunction and game.CaptureScreenshot then
            local old
            old = hookfunction(game.CaptureScreenshot, function(self, ...)
                Root.Visible = false
                KilluaFloat.Visible = false
                TopPill.Visible = false
                task.delay(0.2, function()
                    Root.Visible = menuOpen
                    KilluaFloat.Visible = true
                    TopPill.Visible = true
                end)
                return old(self, ...)
            end)
        end
    end)
end

notify("Killua Hub v5.1", "Godspeed UI sẵn sàng • Bấm ⚡ FX trên góc để bật Chế độ máy yếu", C_CYAN)
warn("[KILLUA HUB v5.1] Godspeed Edition Ready | RightCtrl/RightShift: Toggle | Delete: PANIC")

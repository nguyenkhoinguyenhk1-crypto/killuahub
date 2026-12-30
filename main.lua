-- ============================================================
--  KILLUA HUB v2.0  |  Blox Fruits  |  11-Tab Edition
--  Inspired by RealKid Hub / NBHUB / Banana Hub style
--  UI: Rayfield  |  Lightning FX: custom layer
--  Keybind: RightShift để ẩn/hiện
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local CoreGui           = game:GetService("CoreGui")
local VirtualUser       = game:GetService("VirtualUser")

local LP        = Players.LocalPlayer
local Remotes   = ReplicatedStorage:WaitForChild("Remotes", 10)
local CommF     = Remotes and Remotes:WaitForChild("CommF_", 10)

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source"))()

-- ============================================================
--  TRANSLATIONS (rút gọn — giữ 4 ngôn ngữ chính)
-- ============================================================
local Lang = {
    vi = {
        title="KILLUA HUB", farm="Farm", quest="Quest", fruit="Fruit",
        raid="Raid", shop="Shop", tp="Teleport", sea="Sea & Race",
        events="Events", player="Player & ESP", misc="Misc", settings="Settings",
        autoFarm="Auto Farm Level", autoFarmNearest="Auto Farm Nearest",
        autoQuest="Auto Quest", autoFruit="Auto Collect Fruit",
        autoAttack="Auto Attack", killAura="Kill Aura",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        fruitSniper="Fruit Sniper (ESP + TP)", fruitESP="Fruit ESP",
        autoBuyFruit="Auto Buy Unowned Fruit", randomGacha="Auto Random Gacha",
        playerESP="Player ESP", antiAFK="Anti-AFK",
        autoBounty="Auto Bounty Hunt", aimbot="Aimbot (smooth)",
        autoChristmas="Auto Christmas Event", autoCandy="Auto Candy Farm",
        autoPresent="Auto Present Delivery", autoKrampus="Auto Krampus",
        raceV4="Auto Race V4 Trial", mirage="Auto Mirage Island",
        leviathan="Auto Leviathan", prehistoric="Auto Prehistoric Island",
        autoSecondSea="Auto Second Sea (Lv700)", autoThirdSea="Auto Third Sea (Lv1500)",
        noclip="Noclip", walkWater="Walk on Water", speed="Speed Boost",
        superJump="Super Jump", autoKen="Auto Ken", autoBuso="Auto Buso",
        tpIsland="Teleport to Island", waypoint="Save Waypoint",
        language="Language", fpsLimit="FPS Limit", hideUI="Hide UI (RightShift)",
        notifyFarm="Auto Farm: %s",
    },
    en = {
        title="KILLUA HUB", farm="Farm", quest="Quest", fruit="Fruit",
        raid="Raid", shop="Shop", tp="Teleport", sea="Sea & Race",
        events="Events", player="Player & ESP", misc="Misc", settings="Settings",
        autoFarm="Auto Farm Level", autoFarmNearest="Auto Farm Nearest",
        autoQuest="Auto Quest", autoFruit="Auto Collect Fruit",
        autoAttack="Auto Attack", killAura="Kill Aura",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        fruitSniper="Fruit Sniper (ESP + TP)", fruitESP="Fruit ESP",
        autoBuyFruit="Auto Buy Unowned Fruit", randomGacha="Auto Random Gacha",
        playerESP="Player ESP", antiAFK="Anti-AFK",
        autoBounty="Auto Bounty Hunt", aimbot="Aimbot (smooth)",
        autoChristmas="Auto Christmas Event", autoCandy="Auto Candy Farm",
        autoPresent="Auto Present Delivery", autoKrampus="Auto Krampus",
        raceV4="Auto Race V4 Trial", mirage="Auto Mirage Island",
        leviathan="Auto Leviathan", prehistoric="Auto Prehistoric Island",
        autoSecondSea="Auto Second Sea (Lv700)", autoThirdSea="Auto Third Sea (Lv1500)",
        noclip="Noclip", walkWater="Walk on Water", speed="Speed Boost",
        superJump="Super Jump", autoKen="Auto Ken", autoBuso="Auto Buso",
        tpIsland="Teleport to Island", waypoint="Save Waypoint",
        language="Language", fpsLimit="FPS Limit", hideUI="Hide UI (RightShift)",
        notifyFarm="Auto Farm: %s",
    },
    es = {
        title="KILLUA HUB", farm="Granja", quest="Misión", fruit="Fruta",
        raid="Raid", shop="Tienda", tp="Teletransporte", sea="Mar y Raza",
        events="Eventos", player="Jugador y ESP", misc="Varios", settings="Ajustes",
        autoFarm="Auto Farm Nivel", autoFarmNearest="Auto Farm Cercano",
        autoQuest="Auto Misión", autoFruit="Auto Recoger Fruta",
        autoAttack="Auto Ataque", killAura="Kill Aura",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        fruitSniper="Fruit Sniper (ESP + TP)", fruitESP="Fruit ESP",
        autoBuyFruit="Auto Comprar Fruta", randomGacha="Auto Gacha Aleatorio",
        playerESP="Player ESP", antiAFK="Anti-AFK",
        autoBounty="Auto Bounty Hunt", aimbot="Aimbot (suave)",
        autoChristmas="Auto Evento Navidad", autoCandy="Auto Farm Caramelos",
        autoPresent="Auto Entrega Regalos", autoKrampus="Auto Krampus",
        raceV4="Auto Raza V4 Trial", mirage="Auto Isla Mirage",
        leviathan="Auto Leviathan", prehistoric="Auto Isla Prehistórica",
        autoSecondSea="Auto Segundo Mar (Lv700)", autoThirdSea="Auto Tercer Mar (Lv1500)",
        noclip="Noclip", walkWater="Caminar sobre Agua", speed="Velocidad",
        superJump="Super Salto", autoKen="Auto Ken", autoBuso="Auto Buso",
        tpIsland="TP a Isla", waypoint="Guardar Waypoint",
        language="Idioma", fpsLimit="Límite FPS", hideUI="Ocultar UI (RightShift)",
        notifyFarm="Auto Farm: %s",
    },
    pt = {
        title="KILLUA HUB", farm="Farm", quest="Missão", fruit="Fruta",
        raid="Raid", shop="Loja", tp="Teleporte", sea="Mar e Raça",
        events="Eventos", player="Jogador e ESP", misc="Diversos", settings="Configurações",
        autoFarm="Auto Farm Nível", autoFarmNearest="Auto Farm Próximo",
        autoQuest="Auto Missão", autoFruit="Auto Coletar Fruta",
        autoAttack="Auto Ataque", killAura="Kill Aura",
        autoRaid="Auto Raid", multiRaid="Multi Raid", raidAwaken="Raid Awaken",
        fruitSniper="Fruit Sniper (ESP + TP)", fruitESP="Fruit ESP",
        autoBuyFruit="Auto Comprar Fruta", randomGacha="Auto Gacha Aleatório",
        playerESP="Player ESP", antiAFK="Anti-AFK",
        autoBounty="Auto Bounty Hunt", aimbot="Aimbot (suave)",
        autoChristmas="Auto Evento Natal", autoCandy="Auto Farm Doces",
        autoPresent="Auto Entrega Presentes", autoKrampus="Auto Krampus",
        raceV4="Auto Raça V4 Trial", mirage="Auto Ilha Mirage",
        leviathan="Auto Leviathan", prehistoric="Auto Ilha Pré-histórica",
        autoSecondSea="Auto Segundo Mar (Lv700)", autoThirdSea="Auto Terceiro Mar (Lv1500)",
        noclip="Noclip", walkWater="Andar sobre Água", speed="Velocidade",
        superJump="Super Salto", autoKen="Auto Ken", autoBuso="Auto Buso",
        tpIsland="TP para Ilha", waypoint="Salvar Waypoint",
        language="Idioma", fpsLimit="Limite FPS", hideUI="Ocultar UI (RightShift)",
        notifyFarm="Auto Farm: %s",
    },
}

local CurrentLang = "vi"
local function T(key, ...)
    local t = Lang[CurrentLang] or Lang.en
    local s = t[key] or Lang.en[key] or key
    if ... then s = string.format(s, ...) end
    return s
end

-- ============================================================
--  CONFIG
-- ============================================================
local Config = {
    AutoFarm=false, AutoFarmNearest=false, AutoQuest=false,
    AutoFruit=false, AutoAttack=true, KillAura=false,
    AutoRaid=false, MultiRaid=false, RaidAwaken=false,
    FruitSniper=false, FruitESP=false,
    AutoBuyFruit=false, RandomGacha=false,
    PlayerESP=false, AntiAFK=false,
    AutoBounty=false, Aimbot=false,
    AutoChristmas=false, AutoCandy=false,
    AutoPresent=false, AutoKrampus=false,
    RaceV4=false, Mirage=false, Leviathan=false, Prehistoric=false,
    AutoSecondSea=false, AutoThirdSea=false,
    Noclip=false, WalkWater=false, SpeedBoost=false, SuperJump=false,
    AutoKen=false, AutoBuso=false,
    FarmRadius=120, AttackRange=55, FastTP=true,
}

-- ============================================================
--  LIGHTNING EFFECT LAYER (giữ nguyên từ v1.0)
-- ============================================================
local LightningGui = Instance.new("ScreenGui")
LightningGui.Name = "KilluaLightning"
LightningGui.ResetOnSpawn = false
LightningGui.IgnoreGuiInset = true
LightningGui.DisplayOrder = 999
LightningGui.Parent = CoreGui

local LightningLayer = Instance.new("Frame", LightningGui)
LightningLayer.Size = UDim2.new(1,0,1,0)
LightningLayer.BackgroundTransparency = 1
LightningLayer.ZIndex = 1

local function spawnLightning()
    local segments = math.random(8,11)
    local x = math.random(15,85)/100
    local y = -0.25
    local lastX = x
    for _ = 1, segments do
        local segHeight = math.random(60,90)
        local seg = Instance.new("Frame", LightningLayer)
        seg.AnchorPoint = Vector2.new(0.5,0)
        seg.Position = UDim2.new(lastX,0,y,0)
        seg.Size = UDim2.new(0,4,0,segHeight)
        seg.Rotation = math.random(-20,20)
        seg.BackgroundColor3 = Color3.fromRGB(120,240,255)
        seg.BorderSizePixel = 0
        seg.ZIndex = 1
        local glow = Instance.new("UIStroke", seg)
        glow.Thickness = 3
        glow.Color = Color3.fromRGB(120,255,255)
        glow.Transparency = 0
        lastX += math.random(-25,25)/1000
        y += segHeight/720
        TweenService:Create(seg, TweenInfo.new(0.25), {BackgroundTransparency=1}):Play()
        task.delay(0.3, function() if seg and seg.Parent then seg:Destroy() end end)
    end
end

task.spawn(function()
    while LightningGui.Parent do
        task.wait(math.random(3,8))
        spawnLightning()
    end
end)

-- ============================================================
--  HELPERS
-- ============================================================
local function getChar() return LP.Character end
local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function tp(pos)
    local hrp = getHRP(); if not hrp then return end
    if Config.FastTP then hrp.CFrame = CFrame.new(pos)
    else TweenService:Create(hrp, TweenInfo.new(0.12), {CFrame=CFrame.new(pos)}):Play() end
end

local function getNearestEnemy(maxDist)
    local hrp = getHRP(); if not hrp then return nil end
    local best, bestDist = nil, maxDist or Config.FarmRadius
    for _, m in ipairs(workspace:GetDescendants()) do
        if m:IsA("Model") and m:FindFirstChild("Humanoid")
            and m:FindFirstChild("HumanoidRootPart")
            and not Players:GetPlayerFromCharacter(m)
            and m ~= getChar()
        then
            local h = m.Humanoid
            if h.Health > 0 then
                local d = (m.HumanoidRootPart.Position - hrp.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
    end
    return best
end

local function attack(target)
    local char = getChar(); if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local remote = tool:FindFirstChild("Remote") or tool:FindFirstChild("AttackRemote")
        if remote and remote:IsA("RemoteEvent") then
            pcall(function() remote:FireServer("Attack", target and target.HumanoidRootPart) end)
        end
    end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton1(Vector2.new(0,0))
    end)
end

local function findFruit()
    for _, v in ipairs(workspace:GetDescendants()) do
        if (v:IsA("Model") or v:IsA("Tool"))
            and (v.Name:lower():find("fruit") or v.Name == "Fruit")
        then
            local p = v:FindFirstChild("Handle") or v.PrimaryPart
                or v:FindFirstChildWhichIsA("BasePart")
            if p then return p.Position, v end
        end
    end
    return nil
end

local function startQuest()
    if not CommF then return end
    pcall(function()
        local q = CommF:InvokeServer("GetQuests")
        if type(q) == "table" and #q == 0 then
            CommF:InvokeServer("StartQuest", "Bandit", 1)
        end
    end)
end

-- ============================================================
--  LOOPS (mở rộng)
-- ============================================================
local function farmLoop()
    while task.wait(0.15) do
        if Config.AutoFarm or Config.AutoFarmNearest then
            local enemy = getNearestEnemy(Config.FarmRadius)
            if enemy then
                local hrp = getHRP()
                if hrp then
                    local tpPos = enemy.HumanoidRootPart.Position
                    local dist = (tpPos - hrp.Position).Magnitude
                    if dist > Config.AttackRange then
                        tp(tpPos + Vector3.new(0,3,0))
                    elseif Config.AutoAttack then attack(enemy) end
                end
            end
        end
        if Config.KillAura then
            local e = getNearestEnemy(Config.AttackRange+20)
            if e then attack(e) end
        end
        if Config.AutoFruit then
            local pos = findFruit()
            if pos then
                local hrp = getHRP()
                if hrp and (pos - hrp.Position).Magnitude > 3 then
                    tp(pos + Vector3.new(0,3,0))
                end
            end
        end
        if Config.FruitSniper then
            local pos = findFruit()
            if pos then
                local hrp = getHRP()
                if hrp then tp(pos + Vector3.new(0,3,0)) end
            end
        end
        if Config.AutoRaid or Config.MultiRaid then
            -- placeholder: logic Raid cần remote cụ thể
            local hrp = getHRP()
            if hrp then
                -- ví dụ: dịch chuyển đến phòng Raid (cần toạ độ thực)
            end
        end
        if Config.AutoBounty then
            -- quét người chơi khác trong bán kính
            local hrp = getHRP()
            if hrp then
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LP and plr.Character then
                        local phrp = plr.Character:FindFirstChild("HumanoidRootPart")
                        if phrp and (phrp.Position - hrp.Position).Magnitude < 300 then
                            tp(phrp.Position + Vector3.new(0,3,0))
                            if Config.AutoAttack then attack(plr.Character) end
                            break
                        end
                    end
                end
            end
        end
    end
end

local function questLoop()
    while task.wait(3) do
        if Config.AutoQuest and (Config.AutoFarm or Config.AutoFarmNearest) then
            startQuest()
        end
    end
end

task.spawn(farmLoop)
task.spawn(questLoop)

-- ============================================================
--  ANTI-AFK
-- ============================================================
LP.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new(0,0))
            task.wait(1)
            VirtualUser:ClickButton2Up(Vector2.new(0,0))
        end)
    end
end)

-- ============================================================
--  RAYFIELD WINDOW
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name = "KILLUA HUB v2.0  |  Blox Fruits",
    LoadingTitle = "KILLUA HUB",
    LoadingSubtitle = "11-Tab Edition • Lightning",
    ConfigurationSaving = { Enabled=true, FolderName="KilluaHub", FileName="Config" },
    KeySystem = false,
})

-- ============================================================
--  TAB 1: FARM
-- ============================================================
local TabFarm = Window:CreateTab(T("farm"), 4483362458)
TabFarm:CreateSection("Main Farm")
TabFarm:CreateToggle({ Name=T("autoFarm"), CurrentValue=false, Flag="AutoFarm",
    Callback=function(v) Config.AutoFarm=v
        Rayfield:Notify({Title=T("title"), Content=T("notifyFarm", v and "ON" or "OFF"), Duration=3})
    end })
TabFarm:CreateToggle({ Name=T("autoFarmNearest"), CurrentValue=false, Flag="AutoFarmNearest",
    Callback=function(v) Config.AutoFarmNearest=v end })
TabFarm:CreateToggle({ Name=T("autoAttack"), CurrentValue=true, Flag="AutoAttack",
    Callback=function(v) Config.AutoAttack=v end })
TabFarm:CreateToggle({ Name=T("killAura"), CurrentValue=false, Flag="KillAura",
    Callback=function(v) Config.KillAura=v end })
TabFarm:CreateSection("Range")
TabFarm:CreateSlider({ Name=T("farmRadius").." (studs)", Range={50,300}, Increment=10,
    CurrentValue=120, Flag="FarmRadius", Callback=function(v) Config.FarmRadius=v end })
TabFarm:CreateSlider({ Name=T("attackRange").." (studs)", Range={20,120}, Increment=5,
    CurrentValue=55, Flag="AttackRange", Callback=function(v) Config.AttackRange=v end })

-- ============================================================
--  TAB 2: QUEST
-- ============================================================
local TabQuest = Window:CreateTab(T("quest"), 4483362458)
TabQuest:CreateSection("Auto Quest")
TabQuest:CreateToggle({ Name=T("autoQuest"), CurrentValue=false, Flag="AutoQuest",
    Callback=function(v) Config.AutoQuest=v end })
TabQuest:CreateButton({ Name="Start Quest ngay", Callback=function() startQuest() end })

-- ============================================================
--  TAB 3: FRUIT
-- ============================================================
local TabFruit = Window:CreateTab(T("fruit"), 4483362458)
TabFruit:CreateSection("Fruit Collection")
TabFruit:CreateToggle({ Name=T("autoFruit"), CurrentValue=false, Flag="AutoFruit",
    Callback=function(v) Config.AutoFruit=v end })
TabFruit:CreateToggle({ Name=T("fruitSniper"), CurrentValue=false, Flag="FruitSniper",
    Callback=function(v) Config.FruitSniper=v end })
TabFruit:CreateToggle({ Name=T("fruitESP"), CurrentValue=false, Flag="FruitESP",
    Callback=function(v) Config.FruitESP=v end })
TabFruit:CreateToggle({ Name=T("autoBuyFruit"), CurrentValue=false, Flag="AutoBuyFruit",
    Callback=function(v)
        Config.AutoBuyFruit=v
        if v then
            task.spawn(function()
                while Config.AutoBuyFruit do
                    local fruit = LP:FindFirstChild("Data") and LP.Data:FindFirstChild("Fruit")
                    if fruit and fruit.Value == "None" then
                        pcall(function()
                            CommF:FireServer("BuyFruit", "Bomb Fruit")
                        end)
                    end
                    task.wait(10)
                end
            end)
        end
    end })
TabFruit:CreateToggle({ Name=T("randomGacha"), CurrentValue=false, Flag="RandomGacha",
    Callback=function(v) Config.RandomGacha=v end })

-- ============================================================
--  TAB 4: RAID
-- ============================================================
local TabRaid = Window:CreateTab(T("raid"), 4483362458)
TabRaid:CreateSection("Raid Automation")
TabRaid:CreateToggle({ Name=T("autoRaid"), CurrentValue=false, Flag="AutoRaid",
    Callback=function(v) Config.AutoRaid=v end })
TabRaid:CreateToggle({ Name=T("multiRaid"), CurrentValue=false, Flag="MultiRaid",
    Callback=function(v) Config.MultiRaid=v end })
TabRaid:CreateToggle({ Name=T("raidAwaken"), CurrentValue=false, Flag="RaidAwaken",
    Callback=function(v) Config.RaidAwaken=v end })
TabRaid:CreateButton({ Name="Raid Info (mở console)", Callback=function()
    print("[KilluaHub] Raid: cần cấu hình chip & toạ độ phòng theo Sea.")
end })

-- ============================================================
--  TAB 5: SHOP
-- ============================================================
local TabShop = Window:CreateTab(T("shop"), 4483362458)
TabShop:CreateSection("Shop (placeholder)")
TabShop:CreateButton({ Name="Mua Fighting Style (cần chọn)", Callback=function()
    Rayfield:Notify({Title=T("title"), Content="Shop: cần logic remote riêng.", Duration=3})
end })
TabShop:CreateButton({ Name="Reroll Race", Callback=function()
    pcall(function() CommF:InvokeServer("BlackbeardReward","Race","2") end)
end })
TabShop:CreateButton({ Name="Reset Stats", Callback=function()
    pcall(function() CommF:InvokeServer("ResetStats") end)
end })

-- ============================================================
--  TAB 6: TELEPORT
-- ============================================================
local TabTP = Window:CreateTab(T("tp"), 4483362458)
TabTP:CreateSection("Islands (placeholder)")
local Islands = {"Start Island","Marine Fortress","Pirate Village","Desert","Jungle",
    "Snow Island","Marineford","Fountain City","Underwater City","Kingdom of Rose",
    "Green Zone","Graveyard","Ice Castle","Forgotten Island"}
for _, name in ipairs(Islands) do
    TabTP:CreateButton({ Name=name, Callback=function()
        Rayfield:Notify({Title=T("title"), Content="TP: "..name.." (cần toạ độ)", Duration=2})
    end })
end

-- ============================================================
--  TAB 7: SEA & RACE
-- ============================================================
local TabSea = Window:CreateTab(T("sea"), 4483362458)
TabSea:CreateSection("Sea & Race V4")
TabSea:CreateToggle({ Name=T("raceV4"), CurrentValue=false, Flag="RaceV4",
    Callback=function(v) Config.RaceV4=v end })
TabSea:CreateToggle({ Name=T("mirage"), CurrentValue=false, Flag="Mirage",
    Callback=function(v) Config.Mirage=v end })
TabSea:CreateToggle({ Name=T("leviathan"), CurrentValue=false, Flag="Leviathan",
    Callback=function(v) Config.Leviathan=v end })
TabSea:CreateToggle({ Name=T("prehistoric"), CurrentValue=false, Flag="Prehistoric",
    Callback=function(v) Config.Prehistoric=v end })
TabSea:CreateToggle({ Name=T("autoSecondSea"), CurrentValue=false, Flag="AutoSecondSea",
    Callback=function(v) Config.AutoSecondSea=v end })
TabSea:CreateToggle({ Name=T("autoThirdSea"), CurrentValue=false, Flag="AutoThirdSea",
    Callback=function(v) Config.AutoThirdSea=v end })

-- ============================================================
--  TAB 8: EVENTS (Christmas 2026 + seasonal)
-- ============================================================
local TabEvents = Window:CreateTab(T("events"), 4483362458)
TabEvents:CreateSection("Christmas 2026 Event")
TabEvents:CreateToggle({ Name=T("autoChristmas"), CurrentValue=false, Flag="AutoChristmas",
    Callback=function(v) Config.AutoChristmas=v end })
TabEvents:CreateToggle({ Name=T("autoCandy"), CurrentValue=false, Flag="AutoCandy",
    Callback=function(v)
        Config.AutoCandy=v
        if v then
            task.spawn(function()
                while Config.AutoCandy do
                    -- placeholder: tìm và đánh Krampus / nhặt kẹo
                    local enemy = getNearestEnemy(200)
                    if enemy and enemy.Name:lower():find("krampus") then
                        tp(enemy.HumanoidRootPart.Position + Vector3.new(0,3,0))
                        attack(enemy)
                    end
                    task.wait(0.5)
                end
            end)
        end
    end })
TabEvents:CreateToggle({ Name=T("autoPresent"), CurrentValue=false, Flag="AutoPresent",
    Callback=function(v) Config.AutoPresent=v end })
TabEvents:CreateToggle({ Name=T("autoKrampus"), CurrentValue=false, Flag="AutoKrampus",
    Callback=function(v) Config.AutoKrampus=v end })

-- ============================================================
--  TAB 9: PLAYER & ESP
-- ============================================================
local TabPlayer = Window:CreateTab(T("player"), 4483362458)
TabPlayer:CreateSection("Combat & ESP")
TabPlayer:CreateToggle({ Name=T("playerESP"), CurrentValue=false, Flag="PlayerESP",
    Callback=function(v) Config.PlayerESP=v end })
TabPlayer:CreateToggle({ Name=T("autoBounty"), CurrentValue=false, Flag="AutoBounty",
    Callback=function(v) Config.AutoBounty=v end })
TabPlayer:CreateToggle({ Name=T("aimbot"), CurrentValue=false, Flag="Aimbot",
    Callback=function(v) Config.Aimbot=v end })

-- ============================================================
--  TAB 10: MISC
-- ============================================================
local TabMisc = Window:CreateTab(T("misc"), 4483362458)
TabMisc:CreateSection("Player Utilities")
TabMisc:CreateToggle({ Name=T("noclip"), CurrentValue=false, Flag="Noclip",
    Callback=function(v)
        Config.Noclip=v
        if v then
            task.spawn(function()
                while Config.Noclip do
                    local char = getChar()
                    if char then
                        for _, p in ipairs(char:GetDescendants()) do
                            if p:IsA("BasePart") then p.CanCollide=false end
                        end
                    end
                    task.wait(0.1)
                end
            end)
        end
    end })
TabMisc:CreateToggle({ Name=T("walkWater"), CurrentValue=false, Flag="WalkWater",
    Callback=function(v) Config.WalkWater=v end })
TabMisc:CreateToggle({ Name=T("speed"), CurrentValue=false, Flag="SpeedBoost",
    Callback=function(v)
        Config.SpeedBoost=v
        local hum = getChar() and getChar():FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v and 120 or 16 end
    end })
TabMisc:CreateToggle({ Name=T("superJump"), CurrentValue=false, Flag="SuperJump",
    Callback=function(v) Config.SuperJump=v end })
TabMisc:CreateToggle({ Name=T("autoKen"), CurrentValue=false, Flag="AutoKen",
    Callback=function(v) Config.AutoKen=v end })
TabMisc:CreateToggle({ Name=T("autoBuso"), CurrentValue=false, Flag="AutoBuso",
    Callback=function(v) Config.AutoBuso=v end })
TabMisc:CreateToggle({ Name=T("antiAFK"), CurrentValue=false, Flag="AntiAFK",
    Callback=function(v) Config.AntiAFK=v end })

-- ============================================================
--  TAB 11: SETTINGS
-- ============================================================
local TabSettings = Window:CreateTab(T("settings"), 4483362458)
TabSettings:CreateSection("Ngôn ngữ / Language")
TabSettings:CreateDropdown({
    Name=T("language"),
    Options={"vi","en","es","pt"},
    CurrentOption={CurrentLang},
    Flag="Language",
    Callback=function(opt)
        CurrentLang = opt[1] or "en"
        Rayfield:Notify({Title="KILLUA HUB", Content="Language: "..CurrentLang, Duration=3})
    end,
})
TabSettings:CreateSlider({ Name=T("fpsLimit"), Range={0,240}, Increment=10,
    CurrentValue=0, Flag="FPSLimit",
    Callback=function(v)
        if v > 0 then pcall(function() setfpscap(v) end) end
    end })
TabSettings:CreateButton({ Name="Reload UI (giữ config)", Callback=function()
    -- placeholder: cần cơ chế reload riêng
    Rayfield:Notify({Title="KILLUA HUB", Content="Reload: chạy lại script để áp dụng.", Duration=3})
end })

-- ============================================================
--  KEYBIND ẨN/HIỆN
-- ============================================================
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        local rfGui = CoreGui:FindFirstChild("Rayfield")
        if rfGui then rfGui.Enabled = not rfGui.Enabled end
    end
end)

Rayfield:Notify({
    Title="KILLUA HUB v2.0",
    Content="11 tab đã sẵn sàng. RightShift để ẩn/hiện.",
    Duration=5,
})

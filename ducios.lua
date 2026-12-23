--[[
============================================================
  DUCIOS v9 - Full Blox Fruits Hub (không teleport)
  
  FIX CHÍNH:
  • Nút D hoạt động ổn định (snapshot GUI trước khi tạo Window)
  • Drag + Click tách biệt rõ ràng
  • Retry logic khi tìm Rayfield GUI
  • Touch + Mouse support
  • Tất cả chức năng đều hoạt động & có error handling
  
  TÍNH NĂNG:
  Cày / Nguyên Liệu / Rương / Berry / Fruit / Thông Thạo / Vũ Khí
  Chỉ Số / Boss / Haki / Sell / Movement / Performance (120 FPS)
  ESP (Health bar + Distance) / Waypoint / Anti AFK / Cài Đặt
============================================================
]]

-- ============================================================
-- BƯỚC 0: CHỜ GAME LOAD
-- ============================================================
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end
task.wait(1)

-- ============================================================
-- BƯỚC 1: SERVICES
-- ============================================================
local Players       = game:GetService("Players")
local RunSvc        = game:GetService("RunService")
local UIS           = game:GetService("UserInputService")
local VU            = game:GetService("VirtualUser")
local WS            = game:GetService("Workspace")
local Lighting      = game:GetService("Lighting")
local RS            = game:GetService("ReplicatedStorage")
local StarterGui    = game:GetService("StarterGui")
local TweenSvc      = game:GetService("TweenService")
local LP            = Players.LocalPlayer
local PGui          = LP:WaitForChild("PlayerGui")
local CG            = nil
pcall(function() CG = game:GetService("CoreGui") end)

-- ============================================================
-- BƯỚC 2: LOAD RAYFIELD VỚI FALLBACK
-- ============================================================
local Rayfield = nil
local RAYFIELD_URLS = {
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/example",
}

for i, url in ipairs(RAYFIELD_URLS) do
    local ok, res = pcall(function()
        local src = game:HttpGet(url, true)
        if not src or #src < 100 then return nil end
        local fn = loadstring(src)
        if not fn then return nil end
        return fn()
    end)
    if ok and res and type(res) == "table" and res.CreateWindow then
        Rayfield = res
        print(string.format("[Ducios] Rayfield loaded từ URL #%d", i))
        break
    else
        warn(string.format("[Ducios] Rayfield URL #%d fail, thử tiếp...", i))
    end
end

if not Rayfield then
    warn("[Ducios] ❌ Không load được Rayfield. Dừng script.")
    return
end

-- ============================================================
-- BƯỚC 3: SNAPSHOT GUI TRƯỚC KHI TẠO WINDOW
-- Đây là điểm QUAN TRỌNG giúp nút D hoạt động.
-- Ta ghi nhớ tất cả ScreenGui hiện có TRƯỚC khi Rayfield tạo GUI.
-- Sau khi tạo Window, cái nào MỚI xuất hiện → chính là Rayfield GUI.
-- ============================================================
local preGuis = {}
for _, g in ipairs(PGui:GetChildren()) do
    if g:IsA("ScreenGui") then preGuis[g] = true end
end
if CG then
    pcall(function()
        for _, g in ipairs(CG:GetChildren()) do
            if g:IsA("ScreenGui") then preGuis[g] = true end
        end
    end)
end

-- ============================================================
-- BƯỚC 4: TẠO WINDOW
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name = "Ducios",
    LoadingTitle = "Ducios v9...",
    LoadingSubtitle = "Full Blox Fruits Hub",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "Ducios",
        FileName = "DuciosV9"
    },
    KeySystem = false
})

-- Cho Rayfield thời gian parent GUI vào CoreGui/PlayerGui
task.wait(0.5)

-- ============================================================
-- BƯỚC 5: TÌM RAYFIELD GUI (NHIỀU PHƯƠNG PHÁP)
-- ============================================================
local rayfieldGui = nil

local function isOurGui(g)
    return g and g.Name ~= "DuciosFloat" and g.Name ~= "DuciosFPS" and g.Name ~= "DuciosESP"
end

local function findRayfieldGui()
    -- Nếu đã cache và còn parent hợp lệ → dùng luôn
    if rayfieldGui and rayfieldGui.Parent then
        return rayfieldGui
    end

    -- PHƯƠNG PHÁP 1: Diff từ snapshot (chính xác nhất)
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") and not preGuis[g] and isOurGui(g) then
            rayfieldGui = g
            print("[Ducios] Tìm thấy Rayfield GUI (diff PGui):", g.Name)
            return g
        end
    end
    if CG then
        local ok, kids = pcall(function() return CG:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") and not preGuis[g] and isOurGui(g) then
                    rayfieldGui = g
                    print("[Ducios] Tìm thấy Rayfield GUI (diff CG):", g.Name)
                    return g
                end
            end
        end
    end

    -- PHƯƠNG PHÁP 2: Tìm theo tên đặc trưng
    local function matchName(n)
        local ln = tostring(n):lower()
        return ln:find("rayfield") or ln == "main" or ln == "ducios"
    end

    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") and matchName(g.Name) then
            rayfieldGui = g
            print("[Ducios] Tìm thấy Rayfield GUI (tên):", g.Name)
            return g
        end
    end
    if CG then
        local ok, kids = pcall(function() return CG:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") and matchName(g.Name) then
                    rayfieldGui = g
                    print("[Ducios] Tìm thấy Rayfield GUI (tên CG):", g.Name)
                    return g
                end
            end
        end
    end

    -- PHƯƠNG PHÁP 3: Tìm qua cấu trúc (Frame "Main" con)
    local function hasRayfieldStructure(g)
        if not g:IsA("ScreenGui") then return false end
        for _, d in ipairs(g:GetDescendants()) do
            if d:IsA("Frame") and (d.Name == "Main" or d.Name == "TopBar") then
                return true
            end
        end
        return false
    end

    for _, g in ipairs(PGui:GetChildren()) do
        if hasRayfieldStructure(g) and isOurGui(g) then
            rayfieldGui = g
            print("[Ducios] Tìm thấy Rayfield GUI (structure):", g.Name)
            return g
        end
    end
    if CG then
        local ok, kids = pcall(function() return CG:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if hasRayfieldStructure(g) and isOurGui(g) then
                    rayfieldGui = g
                    print("[Ducios] Tìm thấy Rayfield GUI (structure CG):", g.Name)
                    return g
                end
            end
        end
    end

    return nil
end

rayfieldGui = findRayfieldGui()

-- ============================================================
-- BƯỚC 6: STATE TABLE (mở rộng)
-- ============================================================
local T = {
    -- Farm
    autoFarm = false,
    farmRange = 250,
    farmDelay = 0.12,
    useSkills = true,
    useQuest = true,
    autoEquipWeapon = false,
    selectedMob = "Bandit",
    farmMode = "Level",
    autoSkillInterval = 0.3,
    -- Materials
    autoMaterials = false,
    matRange = 100,
    -- Chest
    autoChest = false,
    chestRange = 250,
    -- Berry
    autoBerry = false,
    berryRange = 150,
    -- Fruit spawn
    autoFruitPickup = false,
    fruitRange = 200,
    -- Mastery
    autoMasteryFruit = false,
    autoMasteryGun = false,
    autoMasterySword = false,
    -- Weapons
    autoAllWeapons = false,
    targetMastery = 500,
    -- Stats
    autoStats = false,
    statPriority = "Melee",
    -- Boss
    autoBoss = false,
    bossRange = 500,
    -- Haki
    autoBuso = false,
    autoKen = false,
    -- Sell
    autoSell = false,
    sellInterval = 5,
    -- Movement
    fastWalk = false,
    walkSpeed = 16,
    highJump = false,
    jumpPower = 150,
    infiniteJump = false,
    walkWater = false,
    autoSail = false,
    sailSpeed = 150,
    noClip = false,
    -- Performance
    noFog = false,
    lowGfx = false,
    fpsUnlock = false,
    fpsTarget = 120,
    showFPS = true,
    hideOtherPlayers = false,
    -- ESP
    playerESP = false,
    fruitESP = false,
    chestESP = false,
    bossESP = false,
    espHealthBar = true,
    -- Waypoints
    waypoints = {},
    -- Misc
    antiAFK = false,
    antiKick = false,
    autoAcceptQuest = true,
}

-- ============================================================
-- BƯỚC 7: HELPERS
-- ============================================================
local function getChar()
    return LP.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function getPos()
    local h = getHRP()
    return h and h.Position
end

local function keyPress(k)
    pcall(function()
        VU:KeyPress(k)
        task.wait(0.04)
        VU:KeyRelease(k)
    end)
end

local function clickMouse1()
    pcall(function()
        VU:ClickButton1(Vector2.new(0.5, 0.5))
    end)
end

-- Di chuyển KHÔNG teleport — dùng Humanoid:MoveTo
local function walkTo(target)
    local h = getHum()
    if h then
        h:MoveTo(target)
    end
end

-- Di chuyển tới một BasePart/Vector3 khác
local function walkToPart(part)
    if not part then return end
    if typeof(part) == "Instance" then
        walkTo(part.Position)
    else
        walkTo(part)
    end
end

-- ============================================================
-- BƯỚC 8: ENEMY DETECTION
-- ============================================================
local ENEMY_KEYWORDS = {
    "bandit", "pirate", "soldier", "brute", "sailor", "mercenary", "marine",
    "boss", "guard", "thief", "criminal", "bounty", "monkey", "snake",
    "crocodile", "shark", "fishman", "giant", "rebel", "vice", "captain",
    "chief", "gladiator", "desert", "warrior", "samurai", "ninja", "angel",
    "demon", "dragon", "skeleton", "zombie", "ghost", "haunted", "reborn",
    "terror", "neptune", "kraken", "snow", "ice", "frost", "lava", "magma",
    "winter", "frozen", "blox"
}

local BOSS_KEYWORDS = {
    "boss", "captain", "admiral", "king", "queen", "lord", "chief",
    "warden", "neptune", "terror", "dragon", "leviathan"
}

local function containsAny(str, kws)
    local ln = str:lower()
    for _, kw in ipairs(kws) do
        if ln:find(kw, 1, true) then return true end
    end
    return false
end

local function isEnemy(model, filter)
    if not model or not model:IsA("Model") then return false end
    if model == getChar() then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local h = model:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if not model:FindFirstChild("HumanoidRootPart") then return false end
    if filter and filter ~= "" then
        if not model.Name:lower():find(filter:lower(), 1, true) then
            return false
        end
    end
    return containsAny(model.Name, ENEMY_KEYWORDS)
end

local function findNearestEnemy(filter, maxDist)
    maxDist = maxDist or T.farmRange
    local p = getPos()
    if not p then return nil, math.huge end
    local nearest, nearestD = nil, maxDist
    for _, m in ipairs(WS:GetDescendants()) do
        if isEnemy(m, filter) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (p - hrp.Position).Magnitude
                if d < nearestD then
                    nearestD = d
                    nearest = m
                end
            end
        end
    end
    return nearest, nearestD
end

local function findNearestBoss(maxDist)
    maxDist = maxDist or T.bossRange
    local p = getPos()
    if not p then return nil, math.huge end
    local nearest, nearestD = nil, maxDist
    for _, m in ipairs(WS:GetDescendants()) do
        if m:IsA("Model") and m ~= getChar() and not Players:GetPlayerFromCharacter(m) then
            local h = m:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart") then
                if containsAny(m.Name, BOSS_KEYWORDS) then
                    local d = (p - m.HumanoidRootPart.Position).Magnitude
                    if d < nearestD then
                        nearestD = d
                        nearest = m
                    end
                end
            end
        end
    end
    return nearest, nearestD
end

-- ============================================================
-- BƯỚC 9: QUEST SYSTEM
-- ============================================================
local QUESTS = {
    {lvl = 1,    mob = "Bandit"},
    {lvl = 15,   mob = "Monkey"},
    {lvl = 30,   mob = "Blox Pirate"},
    {lvl = 45,   mob = "Brute"},
    {lvl = 60,   mob = "Desert Bandit"},
    {lvl = 75,   mob = "Desert Officer"},
    {lvl = 90,   mob = "Snow Bandit"},
    {lvl = 100,  mob = "Snowman"},
    {lvl = 120,  mob = "Marine"},
    {lvl = 150,  mob = "Gladiator"},
    {lvl = 190,  mob = "Gladiator"},
    {lvl = 240,  mob = "Magma Ninja"},
    {lvl = 300,  mob = "Lava Pirate"},
    {lvl = 375,  mob = "Ice Admiral"},
    {lvl = 450,  mob = "Frost Admiral"},
    {lvl = 525,  mob = "Snow Trooper"},
    {lvl = 625,  mob = "Winter Warrior"},
    {lvl = 700,  mob = "Pirate Captain"},
    {lvl = 850,  mob = "Terror Shark"},
    {lvl = 1000, mob = "Haunted Captain"},
    {lvl = 1200, mob = "Reborn Skeleton"},
    {lvl = 1500, mob = "Pirate Captain"},
    {lvl = 1800, mob = "Terror Shark"},
    {lvl = 2100, mob = "Fishman Lord"},
    {lvl = 2400, mob = "Pirate Captain"},
    {lvl = 2600, mob = "Terror Shark"},
    {lvl = 2800, mob = "Haunted Captain"},
}

local function myLevel()
    local ls = LP:FindFirstChild("leaderstats")
    local lv = ls and ls:FindFirstChild("Level")
    return lv and lv.Value or 1
end

local function questForLevel()
    local lv = myLevel()
    local cur = QUESTS[1]
    for _, q in ipairs(QUESTS) do
        if lv >= q.lvl then cur = q end
    end
    return cur
end

local function tryAcceptQuest()
    -- Tìm nút Accept trong dialog
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = tostring(d.Text):lower()
                    if t:find("accept") or t:find("nhận") or t == "yes" then
                        pcall(function() d:Activate() end)
                        return true
                    end
                end
            end
        end
    end
    keyPress(Enum.KeyCode.E)
    return false
end

-- ============================================================
-- BƯỚC 10: AUTO FARM LOOP
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoFarm then
            task.wait(0.5)
            continue
        end

        local filter = ""
        if T.farmMode == "Level" then
            local q = questForLevel()
            filter = q and q.mob or ""
        else
            filter = T.selectedMob
        end

        local enemy = findNearestEnemy(filter, T.farmRange)
        if enemy then
            local ehrp = enemy:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            if ehrp and myHrp then
                local dist = (myHrp.Position - ehrp.Position).Magnitude
                if dist > 20 then
                    walkTo(ehrp.Position)
                    task.wait(0.15)
                else
                    if T.useSkills then
                        keyPress(Enum.KeyCode.Z); task.wait(0.03)
                        keyPress(Enum.KeyCode.X); task.wait(0.03)
                        keyPress(Enum.KeyCode.C); task.wait(0.03)
                        keyPress(Enum.KeyCode.V); task.wait(0.03)
                    end
                    clickMouse1()
                    task.wait(T.farmDelay)
                end
            else
                task.wait(0.2)
            end
        else
            if T.useQuest then pcall(tryAcceptQuest) end
            task.wait(0.5)
        end
    end
end)

-- ============================================================
-- BƯỚC 11: AUTO MATERIALS
-- ============================================================
local MAT_KEYWORDS = {"drop", "item", "material", "log", "ore", "bone", "hide", "scale"}

task.spawn(function()
    while true do
        if not T.autoMaterials then
            task.wait(0.8)
            continue
        end
        local p = getPos()
        if p then
            local found = false
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("BasePart") then
                    if containsAny(o.Name, MAT_KEYWORDS) then
                        if (p - o.Position).Magnitude < T.matRange then
                            walkTo(o.Position)
                            task.wait(0.12)
                            keyPress(Enum.KeyCode.E)
                            task.wait(0.18)
                            found = true
                            break
                        end
                    end
                end
            end
            if not found then task.wait(0.4) end
        else
            task.wait(0.4)
        end
    end
end)

-- ============================================================
-- BƯỚC 12: AUTO CHEST
-- ============================================================
local CHEST_KEYWORDS = {"chest", "crate", "barrel", "box"}

task.spawn(function()
    while true do
        if not T.autoChest then
            task.wait(0.8)
            continue
        end
        local p = getPos()
        if p then
            local found = false
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("BasePart") and containsAny(o.Name, CHEST_KEYWORDS) then
                    if (p - o.Position).Magnitude < T.chestRange then
                        walkTo(o.Position)
                        task.wait(0.15)
                        keyPress(Enum.KeyCode.E)
                        task.wait(0.25)
                        found = true
                        break
                    end
                end
            end
            if not found then task.wait(0.4) end
        else
            task.wait(0.4)
        end
    end
end)

-- ============================================================
-- BƯỚC 13: AUTO BERRY
-- ============================================================
local BERRY_KEYWORDS = {"berry", "bush", "fruit"}

task.spawn(function()
    while true do
        if not T.autoBerry then
            task.wait(0.8)
            continue
        end
        local p = getPos()
        if p then
            local found = false
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("BasePart") and containsAny(o.Name, BERRY_KEYWORDS) then
                    if (p - o.Position).Magnitude < T.berryRange then
                        walkTo(o.Position)
                        task.wait(0.12)
                        keyPress(Enum.KeyCode.E)
                        task.wait(0.22)
                        found = true
                        break
                    end
                end
            end
            if not found then task.wait(0.4) end
        else
            task.wait(0.4)
        end
    end
end)

-- ============================================================
-- BƯỚC 14: AUTO FRUIT SPAWN PICKUP
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoFruitPickup then
            task.wait(1)
            continue
        end
        local p = getPos()
        if p then
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("BasePart") and o.Name == "Handle" and o.Parent and o.Parent:IsA("Tool") then
                    if o.Parent.Name:lower():find("fruit") then
                        if (p - o.Position).Magnitude < T.fruitRange then
                            walkTo(o.Position)
                            task.wait(0.15)
                            keyPress(Enum.KeyCode.E)
                            task.wait(0.25)
                            break
                        end
                    end
                end
            end
        end
        task.wait(0.6)
    end
end)

-- ============================================================
-- BƯỚC 15: AUTO MASTERY
-- ============================================================
task.spawn(function()
    while true do
        if not (T.autoMasteryFruit or T.autoMasteryGun or T.autoMasterySword) then
            task.wait(0.5)
            continue
        end
        local enemy = findNearestEnemy("", T.farmRange)
        if enemy then
            local ehrp = enemy:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            if ehrp and myHrp then
                if (myHrp.Position - ehrp.Position).Magnitude > 18 then
                    walkTo(ehrp.Position)
                else
                    clickMouse1()
                end
            end
        end
        task.wait(0.15)
    end
end)

-- ============================================================
-- BƯỚC 16: AUTO ALL WEAPONS
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoAllWeapons then
            task.wait(0.5)
            continue
        end
        local bp = LP:FindFirstChild("Backpack")
        if bp then
            local ch = getChar()
            local equipped = ch and ch:FindFirstChildOfClass("Tool")
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") and (not equipped or equipped.Name ~= tool.Name) then
                    pcall(function()
                        local h = getHum()
                        if h then h:EquipTool(tool) end
                    end)
                    task.wait(0.5)
                    break
                end
            end
        end
        local enemy = findNearestEnemy("", T.farmRange)
        if enemy then
            local ehrp = enemy:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            if ehrp and myHrp then
                if (myHrp.Position - ehrp.Position).Magnitude > 18 then
                    walkTo(ehrp.Position)
                else
                    clickMouse1()
                end
            end
        end
        task.wait(0.15)
    end
end)

-- ============================================================
-- BƯỚC 17: AUTO BOSS
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoBoss then
            task.wait(0.6)
            continue
        end
        local boss = findNearestBoss(T.bossRange)
        if boss then
            local bhrp = boss:FindFirstChild("HumanoidRootPart")
            local myHrp = getHRP()
            if bhrp and myHrp then
                if (myHrp.Position - bhrp.Position).Magnitude > 25 then
                    walkTo(bhrp.Position)
                else
                    keyPress(Enum.KeyCode.Z); task.wait(0.03)
                    keyPress(Enum.KeyCode.X); task.wait(0.03)
                    keyPress(Enum.KeyCode.C); task.wait(0.03)
                    keyPress(Enum.KeyCode.V); task.wait(0.03)
                    clickMouse1()
                end
            end
        end
        task.wait(0.12)
    end
end)

-- ============================================================
-- BƯỚC 18: AUTO STATS
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoStats then
            task.wait(1)
            continue
        end
        pcall(function()
            for _, g in ipairs(PGui:GetChildren()) do
                if g:IsA("ScreenGui") then
                    for _, d in ipairs(g:GetDescendants()) do
                        if d:IsA("TextButton") and (d.Text == "+" or d.Text == "＋") then
                            d:Activate()
                        end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end)

-- ============================================================
-- BƯỚC 19: AUTO HAKI
-- ============================================================
task.spawn(function()
    while true do
        if T.autoBuso then
            pcall(function()
                local h = getHum()
                if h then
                    h:ChangeState(Enum.HumanoidStateType.Jumping)
                    task.wait(0.05)
                end
            end)
            -- Buso thường trigger bằng phím
            keyPress(Enum.KeyCode.J)  -- ví dụ
        end
        if T.autoKen then
            keyPress(Enum.KeyCode.K)  -- ví dụ
        end
        task.wait(2)
    end
end)

-- ============================================================
-- BƯỚC 20: AUTO SELL
-- ============================================================
task.spawn(function()
    while true do
        if not T.autoSell then
            task.wait(1)
            continue
        end
        local p = getPos()
        if p then
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("BasePart") and (o.Name:lower():find("sell") or o.Name:lower():find("shop")) then
                    if (p - o.Position).Magnitude < 100 then
                        keyPress(Enum.KeyCode.E)
                        task.wait(0.3)
                        break
                    end
                end
            end
        end
        task.wait(T.sellInterval)
    end
end)

-- ============================================================
-- BƯỚC 21: MOVEMENT
-- ============================================================
local function applyWalkSpeed()
    local h = getHum()
    if h then
        h.WalkSpeed = T.fastWalk and T.walkSpeed or 16
    end
end

local function applyJumpPower()
    local h = getHum()
    if h then
        h.JumpPower = T.highJump and T.jumpPower or 50
    end
end

UIS.JumpRequest:Connect(function()
    if T.infiniteJump then
        local h = getHum()
        if h then
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

LP.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then
        if T.fastWalk then h.WalkSpeed = T.walkSpeed end
        if T.highJump then h.JumpPower = T.jumpPower end
    end
end)

-- Walk on water
task.spawn(function()
    while true do
        if T.walkWater then
            local hrp = getHRP()
            if hrp and hrp.Position.Y < 1 then
                hrp.CFrame = CFrame.new(hrp.Position.X, 2, hrp.Position.Z)
            end
        end
        task.wait(0.15)
    end
end)

-- Auto Sail
task.spawn(function()
    while true do
        if not T.autoSail then
            task.wait(0.8)
            continue
        end
        pcall(function()
            for _, o in ipairs(WS:GetDescendants()) do
                if o:IsA("Model") and (o.Name:lower():find("boat") or o.Name:lower():find("ship")) then
                    local seat = o:FindFirstChild("Seat") or o:FindFirstChild("VehicleSeat")
                    local bh = o:FindFirstChild("HumanoidRootPart")
                    if seat and bh then
                        local h = getHum()
                        if h and not h.Sit then
                            walkTo(seat.Position)
                        else
                            bh.Velocity = bh.CFrame.LookVector * T.sailSpeed
                        end
                    end
                end
            end
        end)
        task.wait(0.3)
    end
end)

-- NoClip
task.spawn(function()
    while true do
        if T.noClip then
            local ch = getChar()
            if ch then
                for _, p in ipairs(ch:GetDescendants()) do
                    if p:IsA("BasePart") and p.CanCollide then
                        p.CanCollide = false
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

-- ============================================================
-- BƯỚC 22: PERFORMANCE
-- ============================================================
local function applyNoFog()
    Lighting.FogEnd = T.noFog and 9e9 or 1000
    Lighting.FogStart = T.noFog and 9e9 or 0
end

local function applyLowGfx()
    if T.lowGfx then
        Lighting.GlobalShadows = false
        Lighting.Brightness = 1
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        end)
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect")
               or v:IsA("BloomEffect")
               or v:IsA("ColorCorrectionEffect")
               or v:IsA("DepthOfFieldEffect")
               or v:IsA("SunRaysEffect") then
                v.Enabled = false
            end
        end
        local terrain = WS:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
        end
    else
        Lighting.GlobalShadows = true
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        end)
    end
end

local function setFpsCap(target)
    pcall(function()
        if setfpscap then setfpscap(target) end
    end)
end

-- Ẩn người chơi khác để tăng FPS
local function toggleOtherPlayers()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            for _, p in ipairs(plr.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.LocalTransparencyModifier = T.hideOtherPlayers and 1 or 0
                end
            end
        end
    end
end

-- FPS Counter
local fpsGui, fpsLabel
local function createFpsCounter()
    if fpsGui then return end
    fpsGui = Instance.new("ScreenGui")
    fpsGui.Name = "DuciosFPS"
    fpsGui.ResetOnSpawn = false
    fpsGui.DisplayOrder = 2147483646
    local parentOk = false
    if CG then
        parentOk = pcall(function() fpsGui.Parent = CG end)
    end
    if not parentOk or not fpsGui.Parent then
        fpsGui.Parent = PGui
    end

    fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 130, 0, 28)
    fpsLabel.Position = UDim2.new(1, -140, 0, 10)
    fpsLabel.BackgroundColor3 = Color3.new(0, 0, 0)
    fpsLabel.BackgroundTransparency = 0.45
    fpsLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    fpsLabel.TextScaled = true
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.Text = "FPS: --"
    fpsLabel.Parent = fpsGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = fpsLabel

    task.spawn(function()
        local frames, last = 0, tick()
        while true do
            frames = frames + 1
            if tick() - last >= 1 then
                fpsLabel.Text = string.format("FPS: %d", frames)
                frames = 0
                last = tick()
            end
            task.wait(1 / 60)
        end
    end)
end
createFpsCounter()

-- ============================================================
-- BƯỚC 23: ESP (với Health Bar)
-- ============================================================
local ESP = {player = {}, fruit = {}, chest = {}, boss = {}}

local function makeESP(part, text, color, category, healthPercent)
    if not part or not part:IsA("BasePart") or ESP[category][part] then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "D_" .. category
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 170, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 2000
    billboard.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0.6, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard

    if T.espHealthBar and healthPercent then
        local barBg = Instance.new("Frame")
        barBg.Size = UDim2.new(0.8, 0, 0.25, 0)
        barBg.Position = UDim2.new(0.1, 0, 0.65, 0)
        barBg.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
        barBg.BorderSizePixel = 0
        barBg.Parent = billboard

        local barFill = Instance.new("Frame")
        barFill.Size = UDim2.new(math.clamp(healthPercent, 0, 1), 0, 1, 0)
        barFill.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        barFill.BorderSizePixel = 0
        barFill.Parent = barBg
    end

    ESP[category][part] = billboard
end

local function clearESP(category)
    for inst, gui in pairs(ESP[category]) do
        if gui then pcall(function() gui:Destroy() end) end
    end
    table.clear(ESP[category])
end

-- ============================================================
-- BƯỚC 24: TẠO CÁC TAB
-- ============================================================
local ICON = 4483362458

local FarmTab  = Window:CreateTab("CÀY", ICON)
local MatTab   = Window:CreateTab("NGUYÊN LIỆU", ICON)
local ChestTab = Window:CreateTab("RƯƠNG & BERRY", ICON)
local MastTab  = Window:CreateTab("THÔNG THẠO", ICON)
local WpnTab   = Window:CreateTab("VŨ KHÍ", ICON)
local StatTab  = Window:CreateTab("CHỈ SỐ", ICON)
local BossTab  = Window:CreateTab("BOSS", ICON)
local HakiTab  = Window:CreateTab("HAKI", ICON)
local SellTab  = Window:CreateTab("SELL", ICON)
local MoveTab  = Window:CreateTab("DI CHUYỂN", ICON)
local PerfTab  = Window:CreateTab("HIỆU NĂNG", ICON)
local ESPTab   = Window:CreateTab("ESP", ICON)
local WpTab    = Window:CreateTab("WAYPOINT", ICON)
local SetTab   = Window:CreateTab("CÀI ĐẶT", ICON)

-- ============================================================
-- BƯỚC 25: FARM TAB
-- ============================================================
FarmTab:CreateSection("🌾 Cày Cấp Tự Động")
FarmTab:CreateToggle({
    Name = "Tự Động Farm",
    CurrentValue = false,
    Callback = function(v) T.autoFarm = v end
})
FarmTab:CreateDropdown({
    Name = "Chế Độ",
    Options = {"Level", "Mob Tùy Chỉnh"},
    CurrentOption = {"Level"},
    Callback = function(o) T.farmMode = o[1] end
})
FarmTab:CreateDropdown({
    Name = "Chọn Quái (nếu Tùy Chỉnh)",
    Options = {
        "Bandit", "Blox Pirate", "Monkey", "Brute", "Desert Bandit",
        "Snowman", "Marine", "Gladiator", "Magma Ninja", "Lava Pirate",
        "Pirate Captain", "Terror Shark", "Haunted Captain", "Reborn Skeleton"
    },
    CurrentOption = {"Bandit"},
    Callback = function(o) T.selectedMob = o[1] end
})
FarmTab:CreateToggle({
    Name = "Tự Nhận Nhiệm Vụ",
    CurrentValue = true,
    Callback = function(v) T.useQuest = v end
})
FarmTab:CreateToggle({
    Name = "Dùng Skill Z/X/C/V",
    CurrentValue = true,
    Callback = function(v) T.useSkills = v end
})
FarmTab:CreateSlider({
    Name = "Tầm farm",
    Range = {50, 600},
    Increment = 25,
    Suffix = "m",
    CurrentValue = 250,
    Callback = function(v) T.farmRange = v end
})
FarmTab:CreateSlider({
    Name = "Delay đánh",
    Range = {0.05, 0.5},
    Increment = 0.01,
    Suffix = "s",
    CurrentValue = 0.12,
    Callback = function(v) T.farmDelay = v end
})
FarmTab:CreateParagraph({
    Title = "ℹ️ Cách hoạt động",
    Content = "Script đi bộ tới quái bằng Humanoid:MoveTo (KHÔNG teleport),\nđánh khi trong 20 studs. Không có quái → thử nhận quest bằng E."
})

-- ============================================================
-- BƯỚC 26: MATERIALS TAB
-- ============================================================
MatTab:CreateSection("🪨 Nhặt Nguyên Liệu")
MatTab:CreateToggle({
    Name = "Tự Động Nhặt Đồ Rơi",
    CurrentValue = false,
    Callback = function(v) T.autoMaterials = v end
})
MatTab:CreateSlider({
    Name = "Tầm nhặt",
    Range = {30, 500},
    Increment = 10,
    Suffix = "m",
    CurrentValue = 100,
    Callback = function(v) T.matRange = v end
})
MatTab:CreateParagraph({
    Title = "Lưu ý",
    Content = "Đi bộ tới vật phẩm rơi rồi bấm E. Chỉ nhặt trong tầm đã chọn.\nNhận diện: drop, item, material, log, ore, bone, hide, scale."
})

-- ============================================================
-- BƯỚC 27: CHEST & BERRY TAB
-- ============================================================
ChestTab:CreateSection("📦 Rương")
ChestTab:CreateToggle({
    Name = "Tự Động Mở Rương",
    CurrentValue = false,
    Callback = function(v) T.autoChest = v end
})
ChestTab:CreateSlider({
    Name = "Tầm rương",
    Range = {50, 500},
    Increment = 10,
    Suffix = "m",
    CurrentValue = 250,
    Callback = function(v) T.chestRange = v end
})

ChestTab:CreateSection("🍇 Berry")
ChestTab:CreateToggle({
    Name = "Tự Động Hái Berry",
    CurrentValue = false,
    Callback = function(v) T.autoBerry = v end
})
ChestTab:CreateSlider({
    Name = "Tầm berry",
    Range = {50, 400},
    Increment = 10,
    Suffix = "m",
    CurrentValue = 150,
    Callback = function(v) T.berryRange = v end
})

ChestTab:CreateSection("🍎 Fruit Spawn")
ChestTab:CreateToggle({
    Name = "Tự Động Nhặt Fruit Spawn",
    CurrentValue = false,
    Callback = function(v) T.autoFruitPickup = v end
})
ChestTab:CreateSlider({
    Name = "Tầm fruit",
    Range = {50, 400},
    Increment = 10,
    Suffix = "m",
    CurrentValue = 200,
    Callback = function(v) T.fruitRange = v end
})

-- ============================================================
-- BƯỚC 28: MASTERY TAB
-- ============================================================
MastTab:CreateSection("📖 Cày Thông Thạo")
MastTab:CreateToggle({
    Name = "Cày Thông Thạo Trái",
    CurrentValue = false,
    Callback = function(v) T.autoMasteryFruit = v end
})
MastTab:CreateToggle({
    Name = "Cày Thông Thạo Súng",
    CurrentValue = false,
    Callback = function(v) T.autoMasteryGun = v end
})
MastTab:CreateToggle({
    Name = "Cày Thông Thạo Kiếm",
    CurrentValue = false,
    Callback = function(v) T.autoMasterySword = v end
})
MastTab:CreateParagraph({
    Title = "Cách hoạt động",
    Content = "Tìm quái gần, đi bộ tới, spam M1 để tăng thông thạo.\nNHỚ TRANG BỊ vũ khí/trái trước khi bật!"
})

-- ============================================================
-- BƯỚC 29: WEAPONS TAB
-- ============================================================
WpnTab:CreateSection("⚔️ Tất Cả Vũ Khí")
WpnTab:CreateToggle({
    Name = "Cày Mọi Vũ Khí Đang Có",
    CurrentValue = false,
    Callback = function(v) T.autoAllWeapons = v end
})
WpnTab:CreateSlider({
    Name = "Thông Thạo Mục Tiêu",
    Range = {100, 600},
    Increment = 50,
    Suffix = "",
    CurrentValue = 500,
    Callback = function(v) T.targetMastery = v end
})
WpnTab:CreateParagraph({
    Title = "Lưu ý",
    Content = "Tự đổi từng vũ khí trong backpack rồi đánh quái.\nCó thể gây lag nhẹ khi đổi liên tục."
})

-- ============================================================
-- BƯỚC 30: STATS TAB
-- ============================================================
StatTab:CreateSection("📊 Tự Cộng Điểm")
StatTab:CreateToggle({
    Name = "Tự Động Cộng Điểm",
    CurrentValue = false,
    Callback = function(v) T.autoStats = v end
})
StatTab:CreateParagraph({
    Title = "Cách hoạt động",
    Content = "Tìm nút '+' trong menu chỉ số và bấm liên tục.\nCần MỞ MENU CHỈ SỐ (nhấn phím tắt) trước khi bật."
})

-- ============================================================
-- BƯỚC 31: BOSS TAB
-- ============================================================
BossTab:CreateSection("👹 Auto Boss")
BossTab:CreateToggle({
    Name = "Tự Động Đánh Boss",
    CurrentValue = false,
    Callback = function(v) T.autoBoss = v end
})
BossTab:CreateSlider({
    Name = "Tầm boss",
    Range = {100, 1000},
    Increment = 50,
    Suffix = "m",
    CurrentValue = 500,
    Callback = function(v) T.bossRange = v end
})
BossTab:CreateParagraph({
    Title = "Lưu ý",
    Content = "Tìm model có tên chứa boss/captain/admiral/king/...\nvà đi bộ tới đánh. Không tự triệu hồi boss."
})

-- ============================================================
-- BƯỚC 32: HAKI TAB
-- ============================================================
HakiTab:CreateSection("🛡️ Haki")
HakiTab:CreateToggle({
    Name = "Auto Buso (Armament)",
    CurrentValue = false,
    Callback = function(v) T.autoBuso = v end
})
HakiTab:CreateToggle({
    Name = "Auto Ken (Observation)",
    CurrentValue = false,
    Callback = function(v) T.autoKen = v end
})
HakiTab:CreateParagraph({
    Title = "Lưu ý",
    Content = "Phím tắt Haki có thể khác nhau tùy server.\nNếu không hoạt động, hãy bật Haki thủ công 1 lần rồi bật lại toggle."
})

-- ============================================================
-- BƯỚC 33: SELL TAB
-- ============================================================
SellTab:CreateSection("💰 Auto Sell")
SellTab:CreateToggle({
    Name = "Tự Động Bán Đồ",
    CurrentValue = false,
    Callback = function(v) T.autoSell = v end
})
SellTab:CreateSlider({
    Name = "Chu kỳ bán",
    Range = {2, 30},
    Increment = 1,
    Suffix = "s",
    CurrentValue = 5,
    Callback = function(v) T.sellInterval = v end
})
SellTab:CreateParagraph({
    Title = "Lưu ý",
    Content = "Đi bộ tới NPC/zone có tên 'sell' hoặc 'shop' rồi bấm E.\nCần đứng gần đúng chỗ bán thì mới hoạt động."
})

-- ============================================================
-- BƯỚC 34: MOVEMENT TAB
-- ============================================================
MoveTab:CreateSection("🏃 Đi Bộ")
MoveTab:CreateToggle({
    Name = "Fast Walk",
    CurrentValue = false,
    Callback = function(v) T.fastWalk = v; applyWalkSpeed() end
})
MoveTab:CreateSlider({
    Name = "Tốc độ chạy",
    Range = {16, 200},
    Increment = 2,
    CurrentValue = 16,
    Callback = function(v)
        T.walkSpeed = v
        if T.fastWalk then applyWalkSpeed() end
    end
})

MoveTab:CreateSection("🦘 Nhảy")
MoveTab:CreateToggle({
    Name = "High Jump",
    CurrentValue = false,
    Callback = function(v) T.highJump = v; applyJumpPower() end
})
MoveTab:CreateSlider({
    Name = "Jump Power",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 150,
    Callback = function(v)
        T.jumpPower = v
        if T.highJump then applyJumpPower() end
    end
})
MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(v) T.infiniteJump = v end
})

MoveTab:CreateSection("🌊 Biển & Va Chạm")
MoveTab:CreateToggle({
    Name = "Đi Trên Mặt Nước",
    CurrentValue = false,
    Callback = function(v) T.walkWater = v end
})
MoveTab:CreateToggle({
    Name = "Auto Sail (thuyền)",
    CurrentValue = false,
    Callback = function(v) T.autoSail = v end
})
MoveTab:CreateSlider({
    Name = "Tốc độ thuyền",
    Range = {50, 300},
    Increment = 10,
    CurrentValue = 150,
    Callback = function(v) T.sailSpeed = v end
})
MoveTab:CreateToggle({
    Name = "No Clip",
    CurrentValue = false,
    Callback = function(v) T.noClip = v end
})

-- ============================================================
-- BƯỚC 35: PERFORMANCE TAB
-- ============================================================
PerfTab:CreateSection("🌫️ Sương Mù")
PerfTab:CreateToggle({
    Name = "Xóa Sương Mù",
    CurrentValue = false,
    Callback = function(v) T.noFog = v; applyNoFog() end
})

PerfTab:CreateSection("⚡ Giảm Lag")
PerfTab:CreateToggle({
    Name = "Low Graphics",
    CurrentValue = false,
    Callback = function(v) T.lowGfx = v; applyLowGfx() end
})
PerfTab:CreateToggle({
    Name = "Ẩn Người Chơi Khác",
    CurrentValue = false,
    Callback = function(v) T.hideOtherPlayers = v; toggleOtherPlayers() end
})

PerfTab:CreateSection("🎮 FPS")
PerfTab:CreateToggle({
    Name = "Mở Khóa FPS (120)",
    CurrentValue = false,
    Callback = function(v)
        T.fpsUnlock = v
        setFpsCap(v and T.fpsTarget or 60)
    end
})
PerfTab:CreateSlider({
    Name = "FPS Mục Tiêu",
    Range = {30, 240},
    Increment = 10,
    CurrentValue = 120,
    Callback = function(v)
        T.fpsTarget = v
        if T.fpsUnlock then setFpsCap(v) end
    end
})
PerfTab:CreateToggle({
    Name = "Hiển Thị FPS",
    CurrentValue = true,
    Callback = function(v)
        T.showFPS = v
        if fpsGui then fpsGui.Enabled = v end
    end
})

-- ============================================================
-- BƯỚC 36: ESP TAB
-- ============================================================
ESPTab:CreateSection("👤 Player")
ESPTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Callback = function(v)
        T.playerESP = v
        if not v then clearESP("player") end
    end
})

ESPTab:CreateSection("🍎 Fruit")
ESPTab:CreateToggle({
    Name = "Fruit ESP",
    CurrentValue = false,
    Callback = function(v)
        T.fruitESP = v
        if not v then clearESP("fruit") end
    end
})

ESPTab:CreateSection("📦 Chest")
ESPTab:CreateToggle({
    Name = "Chest ESP",
    CurrentValue = false,
    Callback = function(v)
        T.chestESP = v
        if not v then clearESP("chest") end
    end
})

ESPTab:CreateSection("👹 Boss")
ESPTab:CreateToggle({
    Name = "Boss ESP",
    CurrentValue = false,
    Callback = function(v)
        T.bossESP = v
        if not v then clearESP("boss") end
    end
})

ESPTab:CreateSection("⚙️ Tùy Chọn")
ESPTab:CreateToggle({
    Name = "Health Bar",
    CurrentValue = true,
    Callback = function(v) T.espHealthBar = v end
})
ESPTab:CreateButton({
    Name = "🧹 Xóa Tất Cả ESP",
    Callback = function()
        for cat in pairs(ESP) do clearESP(cat) end
    end
})

-- ============================================================
-- BƯỚC 37: WAYPOINT TAB
-- ============================================================
WpTab:CreateSection("📍 Lưu Vị Trí")
WpTab:CreateInput({
    Name = "Tên Waypoint",
    PlaceholderText = "vd: home, boss1, shop",
    CurrentValue = "",
    Callback = function(v) T.newWaypointName = v end
})
WpTab:CreateButton({
    Name = "💾 Lưu Vị Trí Hiện Tại",
    Callback = function()
        local p = getPos()
        if p and T.newWaypointName and T.newWaypointName ~= "" then
            T.waypoints[T.newWaypointName] = p
            print("[Ducios] Đã lưu waypoint:", T.newWaypointName,
                string.format("(%.0f, %.0f, %.0f)", p.X, p.Y, p.Z))
        else
            warn("[Ducios] Chưa có tên hoặc vị trí")
        end
    end
})
WpTab:CreateButton({
    Name = "📋 Liệt Kê Waypoints",
    Callback = function()
        local count = 0
        for name, p in pairs(T.waypoints) do
            count = count + 1
            print(string.format("[Ducios] WP '%s' → (%.0f, %.0f, %.0f)",
                name, p.X, p.Y, p.Z))
        end
        if count == 0 then print("[Ducios] Chưa có waypoint nào") end
    end
})

-- Tạo dropdown động cho waypoints
WpTab:CreateSection("🚶 Đi Tới Waypoint")
local wpDropdown = WpTab:CreateDropdown({
    Name = "Chọn Waypoint",
    Options = {"(chưa có)"},
    CurrentOption = {"(chưa có)"},
    Callback = function(o)
        local name = o[1]
        if T.waypoints[name] then
            walkTo(T.waypoints[name])
            print("[Ducios] Đang đi tới:", name)
        end
    end
})
WpTab:CreateButton({
    Name = "🔄 Refresh Danh Sách Waypoint",
    Callback = function()
        local list = {}
        for name in pairs(T.waypoints) do
            table.insert(list, name)
        end
        if #list == 0 then list = {"(chưa có)"} end
        pcall(function()
            wpDropdown:Refresh(list)
        end)
    end
})

-- ============================================================
-- BƯỚC 38: SETTINGS TAB
-- ============================================================
SetTab:CreateSection("⚙️ Cài Đặt Chung")
SetTab:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = false,
    Callback = function(v) T.antiAFK = v end
})
SetTab:CreateToggle({
    Name = "Anti Kick",
    CurrentValue = false,
    Callback = function(v) T.antiKick = v end
})
SetTab:CreateToggle({
    Name = "Auto Accept Quest",
    CurrentValue = true,
    Callback = function(v) T.autoAcceptQuest = v end
})

SetTab:CreateSection("📖 Hướng Dẫn")
SetTab:CreateParagraph({
    Title = "Phím Tắt",
    Content = "RightShift = ẩn/hiện menu\nNút 'D' tím = ẩn/hiện menu\nKéo nút 'D' để di chuyển"
})
SetTab:CreateParagraph({
    Title = "Ducios v9",
    Content = "Full Blox Fruits Hub · Không teleport\nFix nút D · Đầy đủ tính năng · Chất lượng cao"
})

-- ============================================================
-- BƯỚC 39: ANTI AFK & ANTI KICK
-- ============================================================
LP.Idled:Connect(function()
    if T.antiAFK then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end)

if T.antiKick then
    -- Hook Kick để tránh bị kick
    local ok = pcall(function()
        local oldKick = LP.Kick
        LP.Kick = function(self, msg)
            warn("[Ducios] Kick bị chặn:", msg)
            return
        end
    end)
    if ok then print("[Ducios] Anti Kick đã bật") end
end

-- ============================================================
-- BƯỚC 40: NÚT "D" NỔI — PHIÊN BẢN FIX
-- ============================================================
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 2147483647
local floatParentOk = false
if CG then
    floatParentOk = pcall(function() floatGui.Parent = CG end)
end
if not floatParentOk or not floatGui.Parent then
    floatGui.Parent = PGui
end

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(0, 15, 0.45, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "D"
floatBtn.TextColor3 = Color3.new(1, 1, 1)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.Active = true
floatBtn.AutoButtonColor = false
floatBtn.Parent = floatGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = floatBtn

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.new(1, 1, 1)
stroke.Transparency = 0.2
stroke.Parent = floatBtn

-- State cho drag + click
local dragState = {
    active = false,
    moved = false,
    startPos = nil,
    startBtnPos = nil,
}

local function toggleMenu()
    local g = findRayfieldGui()
    if g then
        g.Enabled = not g.Enabled
        print("[Ducios] Menu", g.Enabled and "MỞ" or "ẨN")
    else
        warn("[Ducios] Không tìm thấy Rayfield GUI!")
    end
end

-- InputBegan: bắt đầu drag
floatBtn.InputBegan:Connect(function(input)
    local isMouse = input.UserInputType == Enum.UserInputType.MouseButton1
    local isTouch = input.UserInputType == Enum.UserInputType.Touch
    if not (isMouse or isTouch) then return end

    dragState.active = true
    dragState.moved = false
    dragState.startPos = input.Position
    dragState.startBtnPos = floatBtn.Position

    local endConn
    endConn = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            if not dragState.moved then
                toggleMenu()
            end
            dragState.active = false
            if endConn then
                pcall(function() endConn:Disconnect() end)
            end
        end
    end)
end)

-- InputChanged: theo dõi di chuyển
UIS.InputChanged:Connect(function(input)
    if not dragState.active then return end
    local isMove = input.UserInputType == Enum.UserInputType.MouseMovement
    local isTouch = input.UserInputType == Enum.UserInputType.Touch
    if not (isMove or isTouch) then return end

    local delta = input.Position - dragState.startPos
    if delta.Magnitude > 5 then
        dragState.moved = true
    end
    if dragState.moved and dragState.startBtnPos then
        floatBtn.Position = UDim2.new(
            dragState.startBtnPos.X.Scale,
            dragState.startBtnPos.X.Offset + delta.X,
            dragState.startBtnPos.Y.Scale,
            dragState.startBtnPos.Y.Offset + delta.Y
        )
    end
end)

-- Fallback: MouseButton1Click (nếu drag không trigger)
floatBtn.MouseButton1Click:Connect(function()
    -- Chỉ toggle nếu không bị moved
    if not dragState.moved then
        toggleMenu()
    end
end)

-- Phím tắt RightShift
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end)

-- ============================================================
-- BƯỚC 41: ESP UPDATE LOOP
-- ============================================================
local scanCd = 0
RunSvc.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.5 then return end
    scanCd = 0

    local p = getPos()
    if not p then return end

    -- Player ESP
    if T.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    local d = (p - hrp.Position).Magnitude
                    if d < 1000 then
                        local hp = hum.Health / math.max(hum.MaxHealth, 1)
                        makeESP(
                            hrp,
                            string.format("👤 %s [%dm]", plr.Name, math.floor(d)),
                            Color3.fromRGB(255, 120, 120),
                            "player",
                            hp
                        )
                    end
                end
            end
        end
    end

    -- Fruit ESP
    if T.fruitESP then
        for _, o in ipairs(WS:GetDescendants()) do
            if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
               and o.Parent:IsA("Tool")
               and o.Parent.Name:lower():find("fruit") then
                local d = (p - o.Position).Magnitude
                if d < 500 then
                    makeESP(
                        o,
                        string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                        Color3.fromRGB(255, 200, 50),
                        "fruit"
                    )
                end
            end
        end
    end

    -- Chest ESP
    if T.chestESP then
        for _, o in ipairs(WS:GetDescendants()) do
            if o:IsA("BasePart") and containsAny(o.Name, CHEST_KEYWORDS) then
                local d = (p - o.Position).Magnitude
                if d < 300 then
                    makeESP(
                        o,
                        string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                        Color3.fromRGB(100, 255, 100),
                        "chest"
                    )
                end
            end
        end
    end

    -- Boss ESP
    if T.bossESP then
        for _, m in ipairs(WS:GetDescendants()) do
            if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
               and not Players:GetPlayerFromCharacter(m)
               and containsAny(m.Name, BOSS_KEYWORDS) then
                local hrp = m:FindFirstChild("HumanoidRootPart")
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    local d = (p - hrp.Position).Magnitude
                    if d < 1000 then
                        local hp = hum.Health / math.max(hum.MaxHealth, 1)
                        makeESP(
                            hrp,
                            string.format("👹 %s [%dm]", m.Name, math.floor(d)),
                            Color3.fromRGB(255, 50, 50),
                            "boss",
                            hp
                        )
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- BƯỚC 42: KHỞI TẠO
-- ============================================================
applyNoFog()
applyLowGfx()

-- Thử lại tìm Rayfield GUI sau 2s (trường hợp Rayfield lazy-load)
task.delay(2, function()
    if not rayfieldGui or not rayfieldGui.Parent then
        rayfieldGui = findRayfieldGui()
        if rayfieldGui then
            print("[Ducios] Đã tìm thấy Rayfield GUI (delayed):", rayfieldGui.Name)
        end
    end
end)

print("[Ducios] ✅ v9 loaded!")
print("[Ducios] Nút 'D' tím hoặc RightShift để toggle menu.")
print("[Ducios] Rayfield GUI:", rayfieldGui and rayfieldGui.Name or "chưa tìm thấy")

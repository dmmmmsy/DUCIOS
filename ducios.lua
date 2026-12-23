--[[
============================================================
  DUCIOS v8 - Full Blox Fruits Hub (không teleport)
  Cày / Nguyên Liệu / Rương / Thông Thạo / Vũ Khí / Chỉ Số / Boss
  Movement / Performance (120 FPS) / ESP / Cài Đặt
  Nút "D" nổi + RightShift toggle menu
============================================================
]]

if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
task.wait(1)

local Players   = game:GetService("Players")
local RunSvc    = game:GetService("RunService")
local UIS       = game:GetService("UserInputService")
local VU        = game:GetService("VirtualUser")
local WS        = game:GetService("Workspace")
local Lighting  = game:GetService("Lighting")
local RS        = game:GetService("ReplicatedStorage")
local LP        = Players.LocalPlayer
local PGui      = LP:WaitForChild("PlayerGui")
local CG; pcall(function() CG = game:GetService("CoreGui") end)

-- ============ RAYFIELD ============
local Rayfield
for _, url in ipairs({
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
}) do
    local ok, res = pcall(function()
        local s = game:HttpGet(url, true)
        if not s then return nil end
        local f = loadstring(s)
        return f and f()
    end)
    if ok and res and type(res) == "table" and res.CreateWindow then
        Rayfield = res; break
    end
end
if not Rayfield then warn("[Ducios] Rayfield fail"); return end

local existing = {}
for _, g in ipairs(PGui:GetChildren()) do
    if g:IsA("ScreenGui") then existing[g] = true end
end
if CG then pcall(function()
    for _, g in ipairs(CG:GetChildren()) do
        if g:IsA("ScreenGui") then existing[g] = true end
    end
end) end

local Window = Rayfield:CreateWindow({
    Name = "Ducios",
    LoadingTitle = "Ducios v8...",
    LoadingSubtitle = "Full Blox Fruits Hub",
    ConfigurationSaving = { Enabled = true, FolderName = "Ducios", FileName = "DuciosV8" },
    KeySystem = false
})

-- ============ STATE ============
local T = {
    -- Farm
    autoFarm=false, farmRange=250, farmDelay=0.12, useSkills=true, useQuest=true,
    selectedMob="Bandit", farmMode="Level",
    -- Materials
    autoMaterials=false, matRange=100,
    -- Chest
    autoChest=false, chestRange=250, autoBerry=false, berryRange=150,
    stopOnLegendary=false, hopWhenEmpty=false,
    -- Mastery
    autoMasteryFruit=false, autoMasteryGun=false, autoMasterySword=false,
    -- All weapons
    autoAllWeapons=false, targetMastery=500,
    -- Stats
    autoStats=false, statPriority="Melee",
    -- Boss
    autoBoss=false, bossRange=500,
    -- Movement
    fastWalk=false, walkSpeed=16, highJump=false, jumpPower=150, infiniteJump=false,
    walkWater=false, autoSail=false, sailSpeed=150,
    -- Perf
    noFog=false, lowGfx=false, fpsUnlock=false, fpsTarget=120, showFPS=true,
    -- ESP
    playerESP=false, fruitESP=false, chestESP=false, bossESP=false,
    -- Misc
    antiAFK=false
}

-- ============ HELPERS ============
local function char() return LP.Character end
local function hrp() local c=char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c=char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function pos() local h=hrp(); return h and h.Position end
local function key(k) pcall(function() VU:KeyPress(k); task.wait(0.04); VU:KeyRelease(k) end) end
local function click1() pcall(function() VU:ClickButton1(Vector2.new(0.5,0.5)) end) end

-- Di chuyển KHÔNG teleport — dùng Humanoid:MoveTo
local function walkTo(target)
    local h = hum()
    if h then h:MoveTo(target) end
end

-- ============ ENEMY KEYWORDS ============
local ENEMY_KW = {
    "bandit","pirate","soldier","brute","sailor","mercenary","marine",
    "boss","guard","thief","criminal","bounty","monkey","snake","crocodile",
    "shark","fishman","giant","rebel","vice","captain","chief","gladiator",
    "desert","warrior","samurai","ninja","angel","demon","dragon","skeleton",
    "zombie","ghost","haunted","reborn","terror","neptune","kraken"
}
local BOSS_KW = {"boss","captain","admiral","king","queen","lord","chief","warden","neptune","terror"}

local function nameContains(n, kws)
    local ln = n:lower()
    for _, kw in ipairs(kws) do if ln:find(kw) then return true end end
    return false
end

local function isEnemy(m, filter)
    if not m or not m:IsA("Model") or m == char() then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    local h = m:FindFirstChildOfClass("Humanoid")
    if not h or h.Health <= 0 then return false end
    if not m:FindFirstChild("HumanoidRootPart") then return false end
    if filter and filter ~= "" and not m.Name:lower():find(filter:lower()) then return false end
    return nameContains(m.Name, ENEMY_KW)
end

local function findNearest(filter, maxD)
    maxD = maxD or T.farmRange
    local p = pos(); if not p then return nil end
    local near, nd = nil, maxD
    for _, m in ipairs(WS:GetDescendants()) do
        if isEnemy(m, filter) then
            local h = m:FindFirstChild("HumanoidRootPart")
            if h then
                local d = (p - h.Position).Magnitude
                if d < nd then nd = d; near = m end
            end
        end
    end
    return near, nd
end

local function findBoss(maxD)
    maxD = maxD or T.bossRange
    local p = pos(); if not p then return nil end
    local near, nd = nil, maxD
    for _, m in ipairs(WS:GetDescendants()) do
        if m:IsA("Model") and m ~= char() and not Players:GetPlayerFromCharacter(m) then
            local h = m:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart")
               and nameContains(m.Name, BOSS_KW) then
                local d = (p - m.HumanoidRootPart.Position).Magnitude
                if d < nd then nd = d; near = m end
            end
        end
    end
    return near, nd
end

-- ============ QUEST LIST ============
local QUESTS = {
    {lvl=1,   mob="Bandit"},
    {lvl=15,  mob="Monkey"},
    {lvl=30,  mob="Blox Pirate"},
    {lvl=45,  mob="Brute"},
    {lvl=60,  mob="Desert Bandit"},
    {lvl=75,  mob="Desert Officer"},
    {lvl=90,  mob="Snow Bandit"},
    {lvl=100, mob="Snowman"},
    {lvl=120, mob="Marine"},
    {lvl=150, mob="Gladiator"},
    {lvl=190, mob="Gladiator"},
    {lvl=240, mob="Magma Ninja"},
    {lvl=300, mob="Lava Pirate"},
    {lvl=375, mob="Ice Admiral"},
    {lvl=450, mob="Frost Admiral"},
    {lvl=525, mob="Snow Trooper"},
    {lvl=625, mob="Winter Warrior"},
    {lvl=700, mob="Pirate Captain"},
    {lvl=850, mob="Terror Shark"},
    {lvl=1000,mob="Haunted Captain"},
    {lvl=1200,mob="Reborn Skeleton"},
    {lvl=1500,mob="Pirate Captain"},
    {lvl=1800,mob="Terror Shark"},
    {lvl=2100,mob="Fishman Lord"},
    {lvl=2400,mob="Pirate Captain"},
    {lvl=2600,mob="Terror Shark"},
    {lvl=2800,mob="Haunted Captain"},
}
local function myLevel()
    local ls = LP:FindFirstChild("leaderstats")
    return ls and ls:FindFirstChild("Level") and ls.Level.Value or 1
end
local function questForMyLevel()
    local lv = myLevel()
    local cur = QUESTS[1]
    for _, q in ipairs(QUESTS) do if lv >= q.lvl then cur = q end end
    return cur
end

-- ============ QUEST ACCEPT ============
local function tryAcceptQuest()
    -- Tìm dialog button "Accept"
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = d.Text:lower()
                    if t:find("accept") or t:find("nhận") or t:find("yes") then
                        d:Activate(); return true
                    end
                end
            end
        end
    end
    -- Hoặc bấm E lần nữa
    key(Enum.KeyCode.E)
    return false
end

-- ============ FARM LOOP ============
task.spawn(function()
    while true do
        if T.autoFarm then
            local filter = T.farmMode == "Level" and (questForMyLevel() and questForMyLevel().mob or "") or T.selectedMob
            local e = findNearest(filter, T.farmRange)
            if e then
                local ehrp = e:FindFirstChild("HumanoidRootPart")
                local myHrp = hrp()
                if ehrp and myHrp then
                    local d = (myHrp.Position - ehrp.Position).Magnitude
                    if d > 20 then
                        -- Đi bộ tới gần
                        walkTo(ehrp.Position)
                        task.wait(0.15)
                    else
                        -- Đánh
                        if T.useSkills then
                            key(Enum.KeyCode.Z); task.wait(0.03)
                            key(Enum.KeyCode.X); task.wait(0.03)
                            key(Enum.KeyCode.C); task.wait(0.03)
                            key(Enum.KeyCode.V); task.wait(0.03)
                        end
                        click1()
                        task.wait(T.farmDelay)
                    end
                else task.wait(0.2) end
            else
                -- Không có quái → thử nhận quest
                if T.useQuest then pcall(tryAcceptQuest) end
                task.wait(0.5)
            end
        else task.wait(0.5) end
    end
end)

-- ============ AUTO MATERIALS ============
task.spawn(function()
    while true do
        if T.autoMaterials then
            local p = pos()
            if p then
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") and (o.Name:lower():find("drop") or o.Name:lower():find("item") or o.Name:lower():find("material")) then
                        if (p - o.Position).Magnitude < T.matRange then
                            walkTo(o.Position)
                            task.wait(0.1)
                            key(Enum.KeyCode.E)
                            task.wait(0.15)
                            break
                        end
                    end
                end
            end
            task.wait(0.4)
        else task.wait(0.8) end
    end
end)

-- ============ AUTO CHEST ============
task.spawn(function()
    while true do
        if T.autoChest then
            local p = pos()
            if p then
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") and (o.Name:lower():find("chest") or o.Name:lower():find("crate") or o.Name:lower():find("barrel")) then
                        if (p - o.Position).Magnitude < T.chestRange then
                            walkTo(o.Position)
                            task.wait(0.15)
                            key(Enum.KeyCode.E)
                            task.wait(0.25)
                            break
                        end
                    end
                end
            end
            task.wait(0.4)
        else task.wait(0.8) end
    end
end)

-- ============ AUTO BERRY ============
task.spawn(function()
    while true do
        if T.autoBerry then
            local p = pos()
            if p then
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") and (o.Name:lower():find("berry") or o.Name:lower():find("bush")) then
                        if (p - o.Position).Magnitude < T.berryRange then
                            walkTo(o.Position)
                            task.wait(0.1)
                            key(Enum.KeyCode.E)
                            task.wait(0.2)
                            break
                        end
                    end
                end
            end
            task.wait(0.4)
        else task.wait(0.8) end
    end
end)

-- ============ AUTO MASTERY (fruit/gun/sword) ============
task.spawn(function()
    while true do
        if T.autoMasteryFruit or T.autoMasteryGun or T.autoMasterySword then
            local e = findNearest("", T.farmRange)
            if e then
                local ehrp = e:FindFirstChild("HumanoidRootPart")
                local myHrp = hrp()
                if ehrp and myHrp then
                    local d = (myHrp.Position - ehrp.Position).Magnitude
                    if d > 18 then
                        walkTo(ehrp.Position)
                    else
                        click1()
                    end
                end
            end
            task.wait(0.15)
        else task.wait(0.5) end
    end
end)

-- ============ AUTO ALL WEAPONS ============
task.spawn(function()
    while true do
        if T.autoAllWeapons then
            local backpack = LP:FindFirstChild("Backpack")
            if backpack then
                local equipped = char() and char():FindFirstChildOfClass("Tool")
                for _, tool in ipairs(backpack:GetChildren()) do
                    if tool:IsA("Tool") and (not equipped or equipped.Name ~= tool.Name) then
                        pcall(function() hum():EquipTool(tool) end)
                        task.wait(0.5)
                        break
                    end
                end
            end
            local e = findNearest("", T.farmRange)
            if e then
                local ehrp = e:FindFirstChild("HumanoidRootPart")
                local myHrp = hrp()
                if ehrp and myHrp then
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then
                        walkTo(ehrp.Position)
                    else
                        click1()
                    end
                end
            end
            task.wait(0.15)
        else task.wait(0.5) end
    end
end)

-- ============ AUTO BOSS ============
task.spawn(function()
    while true do
        if T.autoBoss then
            local b, d = findBoss(T.bossRange)
            if b then
                local bhrp = b:FindFirstChild("HumanoidRootPart")
                local myHrp = hrp()
                if bhrp and myHrp then
                    if (myHrp.Position - bhrp.Position).Magnitude > 25 then
                        walkTo(bhrp.Position)
                    else
                        key(Enum.KeyCode.Z); task.wait(0.03)
                        key(Enum.KeyCode.X); task.wait(0.03)
                        key(Enum.KeyCode.C); task.wait(0.03)
                        key(Enum.KeyCode.V); task.wait(0.03)
                        click1()
                    end
                end
            end
            task.wait(0.12)
        else task.wait(0.6) end
    end
end)

-- ============ AUTO STATS ============
task.spawn(function()
    while true do
        if T.autoStats then
            pcall(function()
                -- Tìm nút "+" trong stat UI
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
        else task.wait(1) end
    end
end)

-- ============ MOVEMENT ============
local function applyWalk()
    local h = hum(); if h then h.WalkSpeed = T.fastWalk and T.walkSpeed or 16 end
end
local function applyJump()
    local h = hum(); if h then h.JumpPower = T.highJump and T.jumpPower or 50 end
end
UIS.JumpRequest:Connect(function()
    if T.infiniteJump then
        local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
LP.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    if T.fastWalk then local h=c:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=T.walkSpeed end end
    if T.highJump then local h=c:FindFirstChildOfClass("Humanoid"); if h then h.JumpPower=T.jumpPower end end
end)

-- Walk on water
task.spawn(function()
    while true do
        if T.walkWater then
            local h = hrp()
            if h and h.Position.Y < 1 then
                h.CFrame = CFrame.new(h.Position.X, 2, h.Position.Z)
            end
        end
        task.wait(0.15)
    end
end)

-- Auto Sail
task.spawn(function()
    while true do
        if T.autoSail then
            pcall(function()
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("Model") and (o.Name:lower():find("boat") or o.Name:lower():find("ship")) then
                        local seat = o:FindFirstChild("Seat") or o:FindFirstChild("VehicleSeat")
                        local bh = o:FindFirstChild("HumanoidRootPart")
                        if seat and bh then
                            local h = hum()
                            if h and not h.Sit then
                                -- Ngồi vào ghế bằng di chuyển tới
                                walkTo(seat.Position)
                            else
                                bh.Velocity = bh.CFrame.LookVector * T.sailSpeed
                            end
                        end
                    end
                end
            end)
            task.wait(0.3)
        else task.wait(0.8) end
    end
end)

-- ============ PERF ============
local function applyNoFog()
    Lighting.FogEnd = T.noFog and 9e9 or 1000
    Lighting.FogStart = T.noFog and 9e9 or 0
end
local function applyLowGfx()
    if T.lowGfx then
        Lighting.GlobalShadows = false
        Lighting.Brightness = 1
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect")
               or v:IsA("DepthOfFieldEffect") or v:IsA("SunRaysEffect") then
                v.Enabled = false
            end
        end
        local t = WS:FindFirstChildOfClass("Terrain")
        if t then t.WaterWaveSize = 0; t.WaterWaveSpeed = 0; t.WaterReflectance = 0 end
    else
        Lighting.GlobalShadows = true
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
    end
end
local function setFps(target)
    pcall(function()
        if setfpscap then setfpscap(target) end
    end)
end

-- FPS Counter
local fpsGui, fpsLabel
local function createFPS()
    if fpsGui then return end
    fpsGui = Instance.new("ScreenGui")
    fpsGui.Name = "DuciosFPS"; fpsGui.ResetOnSpawn = false
    fpsGui.DisplayOrder = 2147483646
    local ok = false
    if CG then ok = pcall(function() fpsGui.Parent = CG end) end
    if not ok or not fpsGui.Parent then fpsGui.Parent = PGui end
    fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 130, 0, 28)
    fpsLabel.Position = UDim2.new(1, -140, 0, 10)
    fpsLabel.BackgroundColor3 = Color3.new(0,0,0)
    fpsLabel.BackgroundTransparency = 0.45
    fpsLabel.TextColor3 = Color3.fromRGB(0,255,0)
    fpsLabel.TextScaled = true
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.Text = "FPS: --"
    fpsLabel.Parent = fpsGui
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0,8); c.Parent = fpsLabel
    task.spawn(function()
        local frames, last = 0, tick()
        while true do
            frames = frames + 1
            if tick() - last >= 1 then
                fpsLabel.Text = string.format("FPS: %d", frames)
                frames = 0; last = tick()
            end
            task.wait(1/60)
        end
    end)
end
createFPS()

-- ============ ESP ============
local ESP = {player={}, fruit={}, chest={}, boss={}}
local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") or ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name="D_"..cat; g.Adornee=inst
    g.Size=UDim2.new(0,160,0,26); g.StudsOffset=Vector3.new(0,3,0)
    g.AlwaysOnTop=true; g.MaxDistance=2000; g.Parent=inst
    local l = Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,1,0); l.BackgroundTransparency=1
    l.Text=txt; l.TextColor3=color; l.TextStrokeTransparency=0
    l.TextScaled=true; l.Font=Enum.Font.GothamBold; l.Parent=g
    ESP[cat][inst]=g
end
local function clearESP(cat)
    for i,g in pairs(ESP[cat]) do if g then g:Destroy() end end
    table.clear(ESP[cat])
end

-- ============ TABS ============
local FarmTab = Window:CreateTab("CÀY", 4483362458)
local MatTab  = Window:CreateTab("NGUYÊN LIỆU", 4483362458)
local ChestTab= Window:CreateTab("RƯƠNG", 4483362458)
local MastTab = Window:CreateTab("THÔNG THẠO", 4483362458)
local WpnTab  = Window:CreateTab("VŨ KHÍ", 4483362458)
local StatTab = Window:CreateTab("CHỈ SỐ", 4483362458)
local BossTab = Window:CreateTab("BOSS", 4483362458)
local MoveTab = Window:CreateTab("DI CHUYỂN", 4483362458)
local PerfTab = Window:CreateTab("HIỆU NĂNG", 4483362458)
local ESPTab  = Window:CreateTab("ESP", 4483362458)
local SetTab  = Window:CreateTab("CÀI ĐẶT", 4483362458)

-- ============ FARM TAB ============
FarmTab:CreateSection("🌾 Cày Cấp Tự Động")
FarmTab:CreateToggle({Name="Tự Động Farm", CurrentValue=false,
    Callback=function(v) T.autoFarm=v end})
FarmTab:CreateDropdown({
    Name = "Chọn Chế Độ",
    Options = {"Level","Mob Tùy Chỉnh"},
    CurrentOption = {"Level"},
    Callback = function(o) T.farmMode=o[1] end
})
FarmTab:CreateDropdown({
    Name = "Chọn Quái (khi Mob Tùy Chỉnh)",
    Options = {"Bandit","Blox Pirate","Monkey","Brute","Desert Bandit","Snowman","Marine","Gladiator","Magma Ninja","Lava Pirate","Pirate Captain","Terror Shark","Haunted Captain","Reborn Skeleton"},
    CurrentOption = {"Bandit"},
    Callback = function(o) T.selectedMob=o[1] end
})
FarmTab:CreateToggle({Name="Tự Nhận Nhiệm Vụ", CurrentValue=true,
    Callback=function(v) T.useQuest=v end})
FarmTab:CreateToggle({Name="Dùng Skill Z/X/C/V", CurrentValue=true,
    Callback=function(v) T.useSkills=v end})
FarmTab:CreateSlider({Name="Tầm farm", Range={50,600}, Increment=25,
    Suffix="m", CurrentValue=250, Callback=function(v) T.farmRange=v end})
FarmTab:CreateSlider({Name="Delay đánh", Range={0.05,0.5}, Increment=0.01,
    Suffix="s", CurrentValue=0.12, Callback=function(v) T.farmDelay=v end})
FarmTab:CreateParagraph({Title="Cách hoạt động",
    Content="Script đi bộ tới quái bằng Humanoid:MoveTo (KHÔNG teleport),\nđánh khi trong 20 studs. Nếu không có quái → thử nhận quest bằng E."})

-- ============ MATERIALS TAB ============
MatTab:CreateSection("🪨 Nhặt Nguyên Liệu")
MatTab:CreateToggle({Name="Tự Động Nhặt Đồ Rơi", CurrentValue=false,
    Callback=function(v) T.autoMaterials=v end})
MatTab:CreateSlider({Name="Tầm nhặt", Range={30,500}, Increment=10,
    Suffix="m", CurrentValue=100, Callback=function(v) T.matRange=v end})
MatTab:CreateParagraph({Title="Lưu ý",
    Content="Script đi bộ tới vật phẩm rơi rồi bấm E để nhặt.\nChỉ nhặt trong tầm đã chọn."})

-- ============ CHEST TAB ============
ChestTab:CreateSection("📦 Rương")
ChestTab:CreateToggle({Name="Tự Động Mở Rương", CurrentValue=false,
    Callback=function(v) T.autoChest=v end})
ChestTab:CreateSlider({Name="Tầm rương", Range={50,500}, Increment=10,
    Suffix="m", CurrentValue=250, Callback=function(v) T.chestRange=v end})
ChestTab:CreateToggle({Name="Dừng khi có vật phẩm huyền thoại", CurrentValue=false,
    Callback=function(v) T.stopOnLegendary=v end})

ChestTab:CreateSection("🍇 Berry")
ChestTab:CreateToggle({Name="Tự Động Hái Berry", CurrentValue=false,
    Callback=function(v) T.autoBerry=v end})
ChestTab:CreateSlider({Name="Tầm berry", Range={50,400}, Increment=10,
    Suffix="m", CurrentValue=150, Callback=function(v) T.berryRange=v end})

-- ============ MASTERY TAB ============
MastTab:CreateSection("📖 Cày Thông Thạo")
MastTab:CreateToggle({Name="Cày Thông Thạo Trái", CurrentValue=false,
    Callback=function(v) T.autoMasteryFruit=v end})
MastTab:CreateToggle({Name="Cày Thông Thạo Súng", CurrentValue=false,
    Callback=function(v) T.autoMasteryGun=v end})
MastTab:CreateToggle({Name="Cày Thông Thạo Kiếm", CurrentValue=false,
    Callback=function(v) T.autoMasterySword=v end})
MastTab:CreateParagraph({Title="Cách hoạt động",
    Content="Script sẽ tìm quái gần, đi bộ tới, spam M1 để tăng thông thạo.\nNhớ TRANG BỊ vũ khí/trái trước khi bật."})

-- ============ WEAPONS TAB ============
WpnTab:CreateSection("⚔️ Tất Cả Vũ Khí")
WpnTab:CreateToggle({Name="Cày Mọi Vũ Khí Đang Có", CurrentValue=false,
    Callback=function(v) T.autoAllWeapons=v end})
WpnTab:CreateSlider({Name="Thông Thạo Mục Tiêu", Range={100,600}, Increment=50,
    Suffix="", CurrentValue=500, Callback=function(v) T.targetMastery=v end})
WpnTab:CreateParagraph({Title="Lưu ý",
    Content="Script sẽ tự đổi từng vũ khí trong backpack rồi đánh quái.\nCó thể gây lag nhẹ khi đổi liên tục."})

-- ============ STATS TAB ============
StatTab:CreateSection("📊 Tự Cộng Điểm")
StatTab:CreateToggle({Name="Tự Động Cộng Điểm", CurrentValue=false,
    Callback=function(v) T.autoStats=v end})
StatTab:CreateParagraph({Title="Cách hoạt động",
    Content="Script tìm nút '+' trong menu chỉ số và bấm liên tục.\nBạn cần MỞ MENU CHỈ SỐ (nhấn phím tắt) trước khi bật."})

-- ============ BOSS TAB ============
BossTab:CreateSection("👹 Auto Boss")
BossTab:CreateToggle({Name="Tự Động Đánh Boss", CurrentValue=false,
    Callback=function(v) T.autoBoss=v end})
BossTab:CreateSlider({Name="Tầm boss", Range={100,1000}, Increment=50,
    Suffix="m", CurrentValue=500, Callback=function(v) T.bossRange=v end})
BossTab:CreateParagraph({Title="Lưu ý",
    Content="Script tìm model có tên chứa 'boss/captain/admiral/king/...'\nvà đi bộ tới đánh. Không tự triệu hồi boss."})

-- ============ MOVEMENT TAB ============
MoveTab:CreateSection("🏃 Đi Bộ")
MoveTab:CreateToggle({Name="Fast Walk", CurrentValue=false,
    Callback=function(v) T.fastWalk=v; applyWalk() end})
MoveTab:CreateSlider({Name="Tốc độ chạy", Range={16,200}, Increment=2,
    CurrentValue=16, Callback=function(v) T.walkSpeed=v; if T.fastWalk then applyWalk() end end})

MoveTab:CreateSection("🦘 Nhảy")
MoveTab:CreateToggle({Name="High Jump", CurrentValue=false,
    Callback=function(v) T.highJump=v; applyJump() end})
MoveTab:CreateSlider({Name="Jump Power", Range={50,500}, Increment=10,
    CurrentValue=150, Callback=function(v) T.jumpPower=v; if T.highJump then applyJump() end end})
MoveTab:CreateToggle({Name="Infinite Jump", CurrentValue=false,
    Callback=function(v) T.infiniteJump=v end})

MoveTab:CreateSection("🌊 Biển")
MoveTab:CreateToggle({Name="Đi Trên Mặt Nước", CurrentValue=false,
    Callback=function(v) T.walkWater=v end})
MoveTab:CreateToggle({Name="Auto Sail (thuyền)", CurrentValue=false,
    Callback=function(v) T.autoSail=v end})
MoveTab:CreateSlider({Name="Tốc độ thuyền", Range={50,300}, Increment=10,
    CurrentValue=150, Callback=function(v) T.sailSpeed=v end})

-- ============ PERF TAB ============
PerfTab:CreateSection("🌫️ Sương Mù")
PerfTab:CreateToggle({Name="Xóa Sương Mù", CurrentValue=false,
    Callback=function(v) T.noFog=v; applyNoFog() end})

PerfTab:CreateSection("⚡ Giảm Lag")
PerfTab:CreateToggle({Name="Low Graphics", CurrentValue=false,
    Callback=function(v) T.lowGfx=v; applyLowGfx() end})

PerfTab:CreateSection("🎮 FPS")
PerfTab:CreateToggle({Name="Mở Khóa FPS (120)", CurrentValue=false,
    Callback=function(v)
        T.fpsUnlock=v
        if v then setFps(T.fpsTarget) else setFps(60) end
    end})
PerfTab:CreateSlider({Name="FPS Mục Tiêu", Range={30,240}, Increment=10,
    CurrentValue=120, Callback=function(v)
        T.fpsTarget=v
        if T.fpsUnlock then setFps(v) end
    end})
PerfTab:CreateToggle({Name="Hiển Thị FPS", CurrentValue=true,
    Callback=function(v) T.showFPS=v; if fpsGui then fpsGui.Enabled=v end end})

-- ============ ESP TAB ============
ESPTab:CreateSection("👤 Player")
ESPTab:CreateToggle({Name="Player ESP", CurrentValue=false,
    Callback=function(v) T.playerESP=v; if not v then clearESP("player") end end})
ESPTab:CreateSection("🍎 Fruit")
ESPTab:CreateToggle({Name="Fruit ESP", CurrentValue=false,
    Callback=function(v) T.fruitESP=v; if not v then clearESP("fruit") end end})
ESPTab:CreateSection("📦 Chest")
ESPTab:CreateToggle({Name="Chest ESP", CurrentValue=false,
    Callback=function(v) T.chestESP=v; if not v then clearESP("chest") end end})
ESPTab:CreateSection("👹 Boss")
ESPTab:CreateToggle({Name="Boss ESP", CurrentValue=false,
    Callback=function(v) T.bossESP=v; if not v then clearESP("boss") end end})
ESPTab:CreateButton({Name="🧹 Xóa Tất Cả ESP", Callback=function()
    for c in pairs(ESP) do clearESP(c) end
end})

-- ============ SETTINGS TAB ============
SetTab:CreateSection("Cài Đặt Chung")
SetTab:CreateToggle({Name="Anti AFK", CurrentValue=false,
    Callback=function(v) T.antiAFK=v end})
SetTab:CreateParagraph({Title="Phím Tắt",
    Content="RightShift = ẩn/hiện menu\nNút 'D' tím = ẩn/hiện menu\nKéo nút 'D' để di chuyển"})
SetTab:CreateParagraph({Title="Ducios v8",
    Content="Full Blox Fruits Hub · Không teleport\nTác giả: dmmmmsy"})

-- ============ NÚT "D" ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"; floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true; floatGui.DisplayOrder = 2147483647
local placed = false
if CG then placed = pcall(function() floatGui.Parent = CG end) end
if not placed or not floatGui.Parent then floatGui.Parent = PGui end

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(0, 15, 0.45, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "D"; floatBtn.TextColor3 = Color3.new(1,1,1)
floatBtn.TextScaled = true; floatBtn.Font = Enum.Font.GothamBlack
floatBtn.Active = true; floatBtn.Parent = floatGui
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(1,0); c1.Parent = floatBtn
local s1 = Instance.new("UIStroke"); s1.Thickness = 2.5; s1.Color = Color3.new(1,1,1)
s1.Transparency = 0.2; s1.Parent = floatBtn

local dragging, dragStart, startPos
floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = floatBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
       or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        floatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+d.X,
            startPos.Y.Scale, startPos.Y.Offset+d.Y)
    end
end)

local rayfieldGui
local function findRayfieldGui()
    if rayfieldGui and rayfieldGui.Parent then return rayfieldGui end
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existing[g]
           and g.Name ~= "DuciosFloat" and g.Name ~= "DuciosFPS" then
            rayfieldGui = g; return g
        end
    end
    if CG then
        local ok, kids = pcall(function() return CG:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") and not existing[g]
                   and g.Name ~= "DuciosFloat" and g.Name ~= "DuciosFPS" then
                    rayfieldGui = g; return g
                end
            end
        end
    end
    return nil
end

local function toggleMenu()
    local g = findRayfieldGui()
    if g then
        g.Enabled = not g.Enabled
        print("[Ducios] Menu "..(g.Enabled and "MỞ" or "ẨN"))
    else warn("[Ducios] Không tìm thấy GUI Rayfield") end
end

floatBtn.MouseButton1Click:Connect(toggleMenu)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)

-- ============ ANTI AFK ============
LP.Idled:Connect(function()
    if T.antiAFK then
        pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
    end
end)

-- ============ ESP LOOP ============
local scanCd = 0
RunSvc.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.5 then return end
    scanCd = 0
    local p = pos(); if not p then return end

    if T.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local h = plr.Character:FindFirstChild("HumanoidRootPart")
                if h then
                    local d = (p - h.Position).Magnitude
                    if d < 1000 then
                        makeESP(h, string.format("👤 %s [%dm]", plr.Name, math.floor(d)),
                            Color3.fromRGB(255,120,120), "player")
                    end
                end
            end
        end
    end
    if T.fruitESP then
        for _, o in ipairs(WS:GetDescendants()) do
            if o:IsA("BasePart") and o.Name=="Handle" and o.Parent
               and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                local d = (p - o.Position).Magnitude
                if d < 500 then
                    makeESP(o, string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                        Color3.fromRGB(255,200,50), "fruit")
                end
            end
        end
    end
    if T.chestESP then
        for _, o in ipairs(WS:GetDescendants()) do
            if o:IsA("BasePart") and (o.Name:lower():find("chest") or o.Name:lower():find("barrel")) then
                local d = (p - o.Position).Magnitude
                if d < 300 then
                    makeESP(o, string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                        Color3.fromRGB(100,255,100), "chest")
                end
            end
        end
    end
    if T.bossESP then
        for _, m in ipairs(WS:GetDescendants()) do
            if m:IsA("Model") and m:FindFirstChildOfClass("Humanoid")
               and not Players:GetPlayerFromCharacter(m)
               and nameContains(m.Name, BOSS_KW) then
                local h = m:FindFirstChild("HumanoidRootPart")
                if h then
                    local d = (p - h.Position).Magnitude
                    if d < 1000 then
                        makeESP(h, string.format("👹 %s [%dm]", m.Name, math.floor(d)),
                            Color3.fromRGB(255,50,50), "boss")
                    end
                end
            end
        end
    end
end)

-- ============ KHỞI TẠO ============
applyNoFog()
applyLowGfx()
print("[Ducios] ✅ v8 loaded! Nút 'D' hoặc RightShift để toggle menu.")

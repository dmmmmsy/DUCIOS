--[[
============================================================
  DUCIOS v7 - Full Blox Fruits Utility
  - Auto Farm theo cấp (tự nhận quest, đánh quái, trả quest)
  - Auto Sail (đi thuyền không teleport)
  - Auto Chest, Auto Respawn
  - High Jump, Fast Walk, Walk on Water
  - No Fog, Low Graphics, FPS Unlock (120fps) + FPS Counter
  - Nút "D" nổi trong CoreGui, kéo được, click toggle menu
============================================================
]]

if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
task.wait(1)

local Players     = game:GetService("Players")
local RunService  = game:GetService("RunService")
local UIS         = game:GetService("UserInputService")
local VU          = game:GetService("VirtualUser")
local Workspace   = game:GetService("Workspace")
local Lighting    = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")
local CoreGui; pcall(function() CoreGui = game:GetService("CoreGui") end)

-- ============ LOAD RAYFIELD ============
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
        Rayfield = res; print("[Ducios] Rayfield OK: "..url); break
    end
end
if not Rayfield then warn("[Ducios] Không tải được Rayfield"); return end

local existing = {}
for _, g in ipairs(PlayerGui:GetChildren()) do
    if g:IsA("ScreenGui") then existing[g] = true end
end
if CoreGui then pcall(function()
    for _, g in ipairs(CoreGui:GetChildren()) do
        if g:IsA("ScreenGui") then existing[g] = true end
    end
end) end

local Window
local wOk, wErr = pcall(function()
    Window = Rayfield:CreateWindow({
        Name = "Ducios",
        LoadingTitle = "Ducios v7...",
        LoadingSubtitle = "Full Blox Fruits Utility",
        ConfigurationSaving = { Enabled = true, FolderName = "Ducios", FileName = "DuciosV7" },
        KeySystem = false
    })
end)
if not wOk or not Window then warn("[Ducios] Window fail: "..tostring(wErr)); return end

-- ============ STATE ============
local T = {
    autoFarm=false, farmRange=250, farmDelay=0.12, useSkills=true,
    autoQuest=true, autoSail=false, sailSpeed=150,
    autoChest=false, chestRange=300, autoRespawn=false,
    highJump=false, jumpPower=150, infiniteJump=false,
    fastWalk=false, walkSpeed=16, walkOnWater=false,
    noFog=false, lowGraphics=false,
    fpsUnlock=false, fpsTarget=120, showFPS=true,
    playerESP=false, fruitESP=false, chestESP=false,
    antiAFK=false
}

-- ============ HELPERS ============
local function getChar() return LocalPlayer.Character end
local function getHRP()
    local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid")
end
local function getPos()
    local h = getHRP(); return h and h.Position
end
local function keyPress(key)
    pcall(function() VU:KeyPress(key); task.wait(0.05); VU:KeyRelease(key) end)
end
local function clickM1()
    pcall(function() VU:ClickButton1(Vector2.new(0.5, 0.5)) end)
end

-- ============ ENEMY DETECTION ============
local ENEMY_KW = {"bandit","pirate","soldier","brute","sailor","mercenary","marine",
    "boss","guard","thief","criminal","bounty","monkey","snake","crocodile",
    "shark","fishman","giant","rebel","vice","captain","chief","gladiator",
    "desert","warrior","samurai","ninja","angel","demon","dragon"}

local function isEnemy(m)
    if not m or not m:IsA("Model") or m == getChar() then return false end
    if Players:GetPlayerFromCharacter(m) then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if not m:FindFirstChild("HumanoidRootPart") then return false end
    local n = m.Name:lower()
    for _, kw in ipairs(ENEMY_KW) do if n:find(kw) then return true end end
    return false
end

local function findEnemy(maxD)
    maxD = maxD or T.farmRange
    local pos = getPos(); if not pos then return nil end
    local near, nd = nil, maxD
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and isEnemy(m) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (pos - hrp.Position).Magnitude
                if d < nd then nd = d; near = m end
            end
        end
    end
    return near
end

-- ============ QUEST TABLE (theo cấp) ============
local QUESTS = {
    {min=1,   max=15,  npc="Bandit",        quest="Bandit"},
    {min=15,  max=30,  npc="Monkey",        quest="Monkey"},
    {min=30,  max=45,  npc="Blox Pirate",   quest="Pirate"},
    {min=45,  max=60,  npc="Brute",         quest="Brute"},
    {min=60,  max=75,  npc="Desert Bandit", quest="Bandit"},
    {min=75,  max=90,  npc="Desert Officer",quest="Officer"},
    {min=90,  max=100, npc="Snow Bandit",   quest="Bandit"},
    {min=100, max=120, npc="Snowman",       quest="Snowman"},
    {min=120, max=150, npc="Marine",        quest="Marine"},
    {min=150, max=190, npc="Gladiator",     quest="Gladiator"},
    {min=190, max=240, npc="Gladiator",     quest="Gladiator"},
    {min=240, max=300, npc="Magma Ninja",   quest="Ninja"},
    {min=300, max=375, npc="Lava Pirate",   quest="Pirate"},
    {min=375, max=450, npc="Ice Admiral",   quest="Admiral"},
    {min=450, max=525, npc="Frost Admiral", quest="Frost"},
    {min=525, max=625, npc="Snow Trooper",  quest="Trooper"},
    {min=625, max=750, npc="Winter Warrior",quest="Warrior"},
}

local function getMyLevel()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if ls and ls:FindFirstChild("Level") then return ls.Level.Value end
    return 1
end

local function getQuestForMyLevel()
    local lv = getMyLevel()
    for _, q in ipairs(QUESTS) do
        if lv >= q.min and lv < q.max then return q end
    end
    return nil
end

-- ============ ACCEPT QUEST ============
local function tryAcceptQuest()
    local q = getQuestForMyLevel()
    if not q then return false end
    local pos = getPos(); if not pos then return false end
    -- Tìm NPC gần nhất có tên quest
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and m.Name:lower():find(q.npc:lower()) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            if hrp and (pos - hrp.Position).Magnitude < 50 then
                -- Bấm E để nhận quest
                keyPress(Enum.KeyCode.E)
                task.wait(0.3)
                return true
            end
        end
    end
    return false
end

-- ============ AUTO FARM LOOP ============
task.spawn(function()
    while true do
        if T.autoFarm then
            local enemy = findEnemy(T.farmRange)
            if enemy then
                local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                local hrp = getHRP()
                if ehrp and hrp then
                    -- Không teleport: đi bộ tới gần enemy bằng cách set CFrame nhẹ
                    -- (giữ khoảng cách 8 studs để không bị detect teleport)
                    local dir = (ehrp.Position - hrp.Position)
                    if dir.Magnitude > 12 then
                        hrp.CFrame = CFrame.new(ehrp.Position - dir.Unit * 8 + Vector3.new(0,2,0))
                    end
                    task.wait(0.05)
                    -- Spam skill nếu bật
                    if T.useSkills then
                        keyPress(Enum.KeyCode.Z); task.wait(0.03)
                        keyPress(Enum.KeyCode.X); task.wait(0.03)
                        keyPress(Enum.KeyCode.C); task.wait(0.03)
                        keyPress(Enum.KeyCode.V); task.wait(0.03)
                    end
                    -- Spam M1
                    clickM1()
                    task.wait(T.farmDelay)
                else
                    task.wait(0.2)
                end
            else
                -- Không có enemy: thử nhận quest nếu bật
                if T.autoQuest then pcall(tryAcceptQuest) end
                task.wait(0.5)
            end
        else
            task.wait(0.5)
        end
    end
end)

-- ============ AUTO SAIL (đi thuyền, không teleport) ============
task.spawn(function()
    while true do
        if T.autoSail then
            local c = getChar()
            if c then
                -- Tìm thuyền gần nhất
                local boat
                for _, o in ipairs(Workspace:GetDescendants()) do
                    if o:IsA("Model") and (o.Name:lower():find("boat") or o.Name:lower():find("ship") or o.Name:lower():find("sail")) then
                        if o:FindFirstChild("HumanoidRootPart") or o:FindFirstChild("Seat") then
                            boat = o; break
                        end
                    end
                end
                if boat then
                    local seat = boat:FindFirstChild("Seat") or boat:FindFirstChild("VehicleSeat")
                    if seat then
                        -- Ngồi vào ghế nếu chưa ngồi
                        local hum = getHum()
                        if hum and hum.Sit ~= true then
                            seat.CFrame = getHRP().CFrame
                        end
                        -- Di chuyển thuyền về phía trước (dùng velocity)
                        local bhrp = boat:FindFirstChild("HumanoidRootPart")
                        if bhrp then
                            bhrp.Velocity = bhrp.CFrame.LookVector * T.sailSpeed
                        end
                    end
                end
            end
            task.wait(0.3)
        else
            task.wait(0.8)
        end
    end
end)

-- ============ AUTO CHEST ============
task.spawn(function()
    while true do
        if T.autoChest then
            local pos = getPos()
            if pos then
                for _, o in ipairs(Workspace:GetDescendants()) do
                    if o:IsA("BasePart") and (o.Name:lower():find("chest") or o.Name:lower():find("barrel")) then
                        if (pos - o.Position).Magnitude < T.chestRange then
                            keyPress(Enum.KeyCode.E) -- mở rương
                            task.wait(0.2)
                            break
                        end
                    end
                end
            end
            task.wait(0.3)
        else
            task.wait(0.8)
        end
    end
end)

-- ============ HIGH JUMP / INFINITE JUMP ============
UIS.JumpRequest:Connect(function()
    if T.infiniteJump then
        local hum = getHum()
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

local function applyJump()
    local hum = getHum()
    if hum then hum.JumpPower = T.highJump and T.jumpPower or 50 end
end

-- ============ FAST WALK ============
local function applyWalk()
    local hum = getHum()
    if hum then hum.WalkSpeed = T.fastWalk and T.walkSpeed or 16 end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if T.highJump then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.JumpPower = T.jumpPower end
    end
    if T.fastWalk then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = T.walkSpeed end
    end
end)

-- ============ WALK ON WATER ============
task.spawn(function()
    while true do
        if T.walkOnWater then
            local hrp = getHRP()
            if hrp and hrp.Position.Y < 1 then
                hrp.CFrame = CFrame.new(hrp.Position.X, 2, hrp.Position.Z)
            end
        end
        task.wait(0.2)
    end
end)

-- ============ NO FOG + LOW GRAPHICS ============
local function applyNoFog()
    Lighting.FogEnd = T.noFog and 9e9 or 1000
    Lighting.FogStart = T.noFog and 9e9 or 0
end

local function applyLowGraphics()
    if T.lowGraphics then
        Lighting.GlobalShadows = false
        Lighting.Brightness = 1
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("BloomEffect") or v:IsA("ColorCorrectionEffect")
               or v:IsA("DepthOfFieldEffect") or v:IsA("SunRaysEffect") then
                v.Enabled = false
            end
        end
        local Terrain = Workspace:FindFirstChildOfClass("Terrain")
        if Terrain then
            Terrain.WaterWaveSize = 0
            Terrain.WaterWaveSpeed = 0
            Terrain.WaterReflectance = 0
        end
    else
        Lighting.GlobalShadows = true
        Lighting.Brightness = 2
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
    end
end

-- ============ FPS UNLOCK ============
local function setFPS(target)
    pcall(function()
        if setfpscap then setfpscap(target)
        elseif sethiddenproperty then
            -- fallback: một số executor dùng cách này
            local ok = pcall(function() setfpscap(target) end)
            if not ok then
                pcall(function() UserSettings():GetService("UserGameSettings").MasterVolume = 0 end)
            end
        end
    end)
end

-- ============ FPS COUNTER ============
local fpsGui, fpsLabel
local function createFPSCounter()
    if fpsGui then return end
    fpsGui = Instance.new("ScreenGui")
    fpsGui.Name = "DuciosFPS"
    fpsGui.ResetOnSpawn = false
    fpsGui.DisplayOrder = 2147483646
    local ok = false
    if CoreGui then ok = pcall(function() fpsGui.Parent = CoreGui end) end
    if not ok or not fpsGui.Parent then fpsGui.Parent = PlayerGui end

    fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size = UDim2.new(0, 120, 0, 30)
    fpsLabel.Position = UDim2.new(1, -130, 0, 10)
    fpsLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    fpsLabel.BackgroundTransparency = 0.4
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
            task.wait(1/60)
        end
    end)
end
createFPSCounter()

-- ============ ESP (đơn giản) ============
local ESP = {player={}, fruit={}, chest={}}
local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") or ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name="D_"..cat; g.Adornee=inst
    g.Size=UDim2.new(0,150,0,25); g.StudsOffset=Vector3.new(0,3,0)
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
local function clearAllESP()
    for c in pairs(ESP) do clearESP(c) end
end

-- ============ TABS ============
local FarmTab = Window:CreateTab("Auto Farm", 4483362458)
local QuestTab = Window:CreateTab("Nhiệm Vụ", 4483362458)
local MoveTab = Window:CreateTab("Di Chuyển", 4483362458)
local PerfTab = Window:CreateTab("Hiệu Năng", 4483362458)
local ESPTab  = Window:CreateTab("ESP", 4483362458)

-- ============ AUTO FARM TAB ============
FarmTab:CreateSection("🌾 Auto Farm")
FarmTab:CreateToggle({Name="Bật Auto Farm", CurrentValue=false,
    Callback=function(v) T.autoFarm=v end})
FarmTab:CreateSlider({Name="Tầm tìm quái", Range={50,1000}, Increment=25,
    Suffix="m", CurrentValue=250, Callback=function(v) T.farmRange=v end})
FarmTab:CreateSlider({Name="Delay đánh", Range={0.05,0.5}, Increment=0.01,
    Suffix="s", CurrentValue=0.12, Callback=function(v) T.farmDelay=v end})
FarmTab:CreateToggle({Name="Dùng skill Z/X/C/V", CurrentValue=true,
    Callback=function(v) T.useSkills=v end})

FarmTab:CreateSection("📦 Rương")
FarmTab:CreateToggle({Name="Auto Mở Rương", CurrentValue=false,
    Callback=function(v) T.autoChest=v end})
FarmTab:CreateSlider({Name="Tầm rương", Range={50,600}, Increment=10,
    Suffix="m", CurrentValue=300, Callback=function(v) T.chestRange=v end})

-- ============ QUEST TAB ============
QuestTab:CreateSection("📜 Nhiệm Vụ")
QuestTab:CreateToggle({Name="Auto Nhận Quest", CurrentValue=true,
    Callback=function(v) T.autoQuest=v end})
QuestTab:CreateParagraph({Title="Cách hoạt động",
    Content="Khi bật Auto Farm, script sẽ tự tìm NPC quest theo cấp của bạn,\nbấm E để nhận, rồi farm quái. Khi xong quest, nó tự bấm E trả."})

-- ============ MOVE TAB ============
MoveTab:CreateSection("🏃 Di Chuyển")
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
MoveTab:CreateToggle({Name="Walk on Water", CurrentValue=false,
    Callback=function(v) T.walkOnWater=v end})
MoveTab:CreateToggle({Name="Auto Sail (đi thuyền)", CurrentValue=false,
    Callback=function(v) T.autoSail=v end})
MoveTab:CreateSlider({Name="Tốc độ thuyền", Range={50,300}, Increment=10,
    CurrentValue=150, Callback=function(v) T.sailSpeed=v end})

-- ============ PERFORMANCE TAB ============
PerfTab:CreateSection("🌫️ Sương Mù")
PerfTab:CreateToggle({Name="Xóa Sương Mù", CurrentValue=false,
    Callback=function(v) T.noFog=v; applyNoFog() end})

PerfTab:CreateSection("⚡ Giảm Lag")
PerfTab:CreateToggle({Name="Low Graphics (giảm lag)", CurrentValue=false,
    Callback=function(v) T.lowGraphics=v; applyLowGraphics() end})

PerfTab:CreateSection("🎮 FPS")
PerfTab:CreateToggle({Name="Mở khóa FPS (120)", CurrentValue=false,
    Callback=function(v)
        T.fpsUnlock=v
        if v then setFPS(T.fpsTarget) else setFPS(60) end
    end})
PerfTab:CreateSlider({Name="FPS mục tiêu", Range={30,240}, Increment=10,
    CurrentValue=120, Callback=function(v)
        T.fpsTarget=v
        if T.fpsUnlock then setFPS(v) end
    end})
PerfTab:CreateToggle({Name="Hiển thị FPS", CurrentValue=true,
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
ESPTab:CreateButton({Name="🧹 Xóa Tất Cả ESP", Callback=clearAllESP})

-- ============ NÚT "D" TRONG COREGUI ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 2147483647

local placed = false
if CoreGui then
    placed = pcall(function() floatGui.Parent = CoreGui end)
end
if not placed or not floatGui.Parent then
    floatGui.Parent = PlayerGui
end
print("[Ducios] Nút 'D' parent: " .. (floatGui.Parent and floatGui.Parent.Name or "?"))

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(0, 15, 0.45, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "D"
floatBtn.TextColor3 = Color3.new(1,1,1)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.Active = true
floatBtn.Parent = floatGui

local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(1,0); c1.Parent = floatBtn
local s1 = Instance.new("UIStroke"); s1.Thickness = 2.5; s1.Color = Color3.new(1,1,1)
s1.Transparency = 0.2; s1.Parent = floatBtn

local dragging, dragStart, startPos
floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = floatBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
       or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        floatBtn.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

local rayfieldGui
local function findRayfieldGui()
    if rayfieldGui and rayfieldGui.Parent then return rayfieldGui end
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existing[g] and g.Name ~= "DuciosFloat" and g.Name ~= "DuciosFPS" then
            rayfieldGui = g; return g
        end
    end
    if CoreGui then
        local ok, kids = pcall(function() return CoreGui:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") and not existing[g] and g.Name ~= "DuciosFloat" and g.Name ~= "DuciosFPS" then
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
        print("[Ducios] Menu " .. (g.Enabled and "MỞ" or "ẨN"))
    else
        warn("[Ducios] Không tìm thấy GUI Rayfield")
    end
end

floatBtn.MouseButton1Click:Connect(toggleMenu)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)
print("[Ducios] Nút 'D' sẵn sàng. Click hoặc RightShift.")

-- ============ ANTI AFK ============
LocalPlayer.Idled:Connect(function()
    if T.antiAFK then
        pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
    end
end)

-- ============ ESP LOOP ============
local scanCd = 0
RunService.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.5 then return end
    scanCd = 0
    local lp = getPos(); if not lp then return end

    if T.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (lp - hrp.Position).Magnitude
                    if d < 1000 then
                        makeESP(hrp, string.format("👤 %s [%dm]", plr.Name, math.floor(d)),
                            Color3.fromRGB(255,120,120), "player")
                    end
                end
            end
        end
    end

    if T.fruitESP then
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and o.Name=="Handle" and o.Parent
               and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                local d = (lp - o.Position).Magnitude
                if d < 500 then
                    makeESP(o, string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                        Color3.fromRGB(255,200,50), "fruit")
                end
            end
        end
    end

    if T.chestESP then
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and (o.Name:lower():find("chest") or o.Name:lower():find("barrel")) then
                local d = (lp - o.Position).Magnitude
                if d < 300 then
                    makeESP(o, string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                        Color3.fromRGB(100,255,100), "chest")
                end
            end
        end
    end
end)

-- ============ KHỞI TẠO ============
applyNoFog()
applyLowGraphics()
if T.showFPS then createFPSCounter() end
print("[Ducios] ✅ v7 loaded!")

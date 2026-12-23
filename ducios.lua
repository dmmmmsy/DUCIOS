--[[
============================================================
  DUCIOS v6 - AI Auto Farm + Logo Menu Fixed
  - Auto Farm thực sự: teleport tới enemy, đánh, dùng skill, loot
  - AI Mode: tự động phân tích tình huống (HP thấp/chết/đói...)
  - Nút "D" đặt nhiều lớp bảo vệ + KeyBind RightShift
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
local CoreGui
pcall(function() CoreGui = game:GetService("CoreGui") end)

-- ============ LOAD RAYFIELD ============
local Rayfield
for _, url in ipairs({
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
    "https://raw.githubusercontent.com/shlexware/Rayfield/refs/heads/main/source"
}) do
    local ok, res = pcall(function()
        local s = game:HttpGet(url, true)
        if not s then return nil end
        local f = loadstring(s)
        return f and f()
    end)
    if ok and res and type(res) == "table" and res.CreateWindow then
        Rayfield = res
        print("[Ducios] Rayfield OK: " .. url)
        break
    end
end
if not Rayfield then warn("[Ducios] Không tải được Rayfield"); return end

-- Ghi nhớ GUI hiện có
local existing = {}
for _, g in ipairs(PlayerGui:GetChildren()) do
    if g:IsA("ScreenGui") then existing[g] = true end
end
if CoreGui then
    pcall(function()
        for _, g in ipairs(CoreGui:GetChildren()) do
            if g:IsA("ScreenGui") then existing[g] = true end
        end
    end)
end

-- Tạo Window
local Window
local wOk, wErr = pcall(function()
    Window = Rayfield:CreateWindow({
        Name = "Ducios",
        LoadingTitle = "Ducios v6...",
        LoadingSubtitle = "AI Auto Farm",
        ConfigurationSaving = {
            Enabled = true, FolderName = "Ducios", FileName = "DuciosV6"
        },
        KeySystem = false
    })
end)
if not wOk or not Window then warn("[Ducios] Không tạo được Window: "..tostring(wErr)); return end

-- ============ STATE ============
local T = {
    -- ESP
    fruitESP=false, chestESP=false, playerESP=false, npcESP=false,
    fruitDist=500, chestDist=500, playerDist=1000, npcDist=500,
    showHealth=true,
    -- PvP
    autoAttack=false, autoAttackRate=10,
    skillZ=false, skillX=false, skillC=false, skillV=false,
    antiAFK=false,
    -- Auto Farm (thực sự)
    autoFarm=false, farmRange=200, farmAttackDelay=0.15,
    farmUseSkills=true, farmTeleport=true,
    autoRespawn=false, autoCollect=false, collectRange=150,
    -- AI
    aiMode=false,
    -- Move
    fastWalk=false, walkSpeed=16,
    -- Info
    autoRefresh=true
}

-- ============ ESP ============
local ESP = { fruit={}, chest={}, player={}, npc={} }
local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") or ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name = "Ducios_"..cat; g.Adornee = inst
    g.Size = UDim2.new(0, 170, 0, 30); g.StudsOffset = Vector3.new(0, 3, 0)
    g.AlwaysOnTop = true; g.MaxDistance = 2000; g.Parent = inst
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = color; l.TextStrokeTransparency = 0
    l.TextScaled = true; l.Font = Enum.Font.GothamBold; l.Parent = g
    ESP[cat][inst] = g
end
local function clearESP(cat)
    for i, g in pairs(ESP[cat]) do if g then g:Destroy() end end
    table.clear(ESP[cat])
end
local function clearAllESP() for c in pairs(ESP) do clearESP(c) end end

local function getLocalChar() return LocalPlayer.Character end
local function getHRP()
    local c = getLocalChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getLocalChar()
    return c and c:FindFirstChildOfClass("Humanoid")
end
local function getPos()
    local h = getHRP()
    return h and h.Position
end

-- ============ AI / AUTO FARM LOGIC ============
-- Bảng tên enemy phổ biến của Blox Fruits (có thể mở rộng)
local ENEMY_KEYWORDS = {
    "bandit","pirate","soldier","brute","sailor","mercenary","marine",
    "boss","guard","thief","criminal","bounty","marine captain",
    "monkey","snake","crocodile","shark","fishman","giant",
    "sword","soldier","rebel","vice","captain","chief"
}

local function isEnemy(model)
    if not model or not model:IsA("Model") then return false end
    if model == getLocalChar() then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    if not model:FindFirstChild("HumanoidRootPart") then return false end
    -- Check keyword hoặc có "Enemy" trong name
    local n = model.Name:lower()
    for _, kw in ipairs(ENEMY_KEYWORDS) do
        if n:find(kw) then return true end
    end
    -- Fallback: nếu có tag "Enemy"
    if model:FindFirstChild("Enemy") or n:find("enemy") then return true end
    return false
end

local function findNearestEnemy(maxDist)
    maxDist = maxDist or T.farmRange
    local pos = getPos()
    if not pos then return nil end
    local nearest, nearestD = nil, maxDist
    for _, m in ipairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and isEnemy(m) then
            local hrp = m:FindFirstChild("HumanoidRootPart")
            if hrp then
                local d = (pos - hrp.Position).Magnitude
                if d < nearestD then nearestD = d; nearest = m end
            end
        end
    end
    return nearest, nearestD
end

local function teleportTo(pos)
    local hrp = getHRP()
    if hrp then hrp.CFrame = CFrame.new(pos) end
end

local function faceEnemy(enemy)
    local hrp = getHRP()
    local ehrp = enemy and enemy:FindFirstChild("HumanoidRootPart")
    if hrp and ehrp then
        local dir = (ehrp.Position - hrp.Position).Unit
        hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + dir)
    end
end

local function spamSkill(key)
    pcall(function()
        VU:KeyPress(key)
        task.wait(0.05)
        VU:KeyRelease(key)
    end)
end

-- ============ AUTO FARM LOOP ============
task.spawn(function()
    while true do
        if T.autoFarm or T.aiMode then
            local enemy, dist = findNearestEnemy(T.farmRange)
            if enemy then
                local ehrp = enemy:FindFirstChild("HumanoidRootPart")
                if ehrp then
                    -- Teleport tới sát enemy
                    if T.farmTeleport then
                        teleportTo(ehrp.Position + Vector3.new(3, 2, 0))
                    end
                    faceEnemy(enemy)
                    task.wait(0.05)
                    -- Spam skill nếu bật
                    if T.farmUseSkills then
                        spamSkill(Enum.KeyCode.Z)
                        task.wait(0.03)
                        spamSkill(Enum.KeyCode.X)
                        task.wait(0.03)
                        spamSkill(Enum.KeyCode.C)
                        task.wait(0.03)
                        spamSkill(Enum.KeyCode.V)
                    end
                    -- Spam M1 (click)
                    pcall(function() VU:ClickButton1(Vector2.new(0.5, 0.5)) end)
                    task.wait(T.farmAttackDelay)
                end
            else
                task.wait(0.3)
            end
        else
            task.wait(0.5)
        end
    end
end)

-- ============ AI MODE ============
-- Tự động phân tích tình huống
task.spawn(function()
    while true do
        if T.aiMode then
            local hum = getHum()
            if hum then
                local hp = hum.Health / hum.MaxHealth
                -- HP thấp: dùng skill heal nếu có (thường là V hoặc X)
                if hp < 0.35 then
                    spamSkill(Enum.KeyCode.V)
                    task.wait(0.2)
                    spamSkill(Enum.KeyCode.X)
                    task.wait(0.2)
                end
                -- Chết: auto respawn
                if hum.Health <= 0 and T.autoRespawn then
                    pcall(function()
                        for _, d in ipairs(PlayerGui:GetDescendants()) do
                            if d:IsA("TextButton") and d.Text:lower():find("respawn") then
                                d:Activate()
                            end
                        end
                    end)
                end
            end
            -- Auto collect khi rảnh
            if T.autoCollect then
                local hrp = getHRP()
                if hrp then
                    for _, o in ipairs(Workspace:GetDescendants()) do
                        if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
                           and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                            local d = (hrp.Position - o.Position).Magnitude
                            if d < T.collectRange then
                                hrp.CFrame = CFrame.new(o.Position + Vector3.new(0, 3, 0))
                                break
                            end
                        end
                    end
                end
            end
            task.wait(0.3)
        else
            task.wait(1)
        end
    end
end)

-- ============ TABS ============
local TrackTab = Window:CreateTab("Theo Dõi", 4483362458)
local AITab    = Window:CreateTab("AI Mode",   4483362458)
local PvPTab   = Window:CreateTab("PvP",       4483362458)
local VisTab   = Window:CreateTab("Hiển Thị",  4483362458)
local InfoTab  = Window:CreateTab("Thông Tin", 4483362458)
local SetTab   = Window:CreateTab("Cài Đặt",   4483362458)

-- ============ TAB AI MODE (chính) ============
AITab:CreateSection("🤖 AI Auto Farm")
AITab:CreateToggle({
    Name = "🧠 AI Mode (tự động chơi)",
    Description = "Tự động phân tích tình huống và farm",
    CurrentValue = false, Flag = "AIMode",
    Callback = function(v) T.aiMode = v end
})
AITab:CreateToggle({
    Name = "Auto Farm (teleport + đánh)",
    Description = "Teleport tới enemy gần nhất, spam skill + M1",
    CurrentValue = false, Flag = "AutoFarm",
    Callback = function(v) T.autoFarm = v end
})
AITab:CreateSlider({
    Name = "Tầm tìm enemy",
    Range = {50, 1000}, Increment = 25, Suffix = "m",
    CurrentValue = 200, Flag = "FarmRange",
    Callback = function(v) T.farmRange = v end
})
AITab:CreateSlider({
    Name = "Delay giữa các lần đánh",
    Range = {0.05, 1.0}, Increment = 0.05, Suffix = "s",
    CurrentValue = 0.15, Flag = "FarmDelay",
    Callback = function(v) T.farmAttackDelay = v end
})
AITab:CreateToggle({
    Name = "Dùng skill (Z/X/C/V)",
    CurrentValue = true, Flag = "FarmSkill",
    Callback = function(v) T.farmUseSkills = v end
})
AITab:CreateToggle({
    Name = "Teleport tới enemy",
    Description = "Nếu tắt sẽ dùng đi bộ (chậm hơn)",
    CurrentValue = true, Flag = "FarmTP",
    Callback = function(v) T.farmTeleport = v end
})
AITab:CreateButton({
    Name = "🧪 Test: tìm enemy gần nhất",
    Callback = function()
        local e, d = findNearestEnemy(5000)
        if e then
            Rayfield:Notify({
                Title = "Tìm thấy",
                Content = string.format("%s ở %dm", e.Name, math.floor(d)),
                Duration = 3
            })
        else
            Rayfield:Notify({
                Title = "Không tìm thấy",
                Content = "Không có enemy nào trong 5000m",
                Duration = 3
            })
        end
    end
})

AITab:CreateSection("🍏 Auto Collect")
AITab:CreateToggle({
    Name = "Auto Collect Fruit",
    CurrentValue = false, Flag = "AutoCollect",
    Callback = function(v) T.autoCollect = v end
})
AITab:CreateSlider({
    Name = "Tầm thu thập",
    Range = {50, 1000}, Increment = 10, Suffix = "m",
    CurrentValue = 150, Flag = "CollectRange",
    Callback = function(v) T.collectRange = v end
})

AITab:CreateSection("♻️ Khác")
AITab:CreateToggle({
    Name = "Auto Respawn",
    CurrentValue = false, Flag = "AutoRespawn",
    Callback = function(v) T.autoRespawn = v end
})

-- ============ TAB THEO DÕI ============
TrackTab:CreateSection("🍎 Fruit ESP")
TrackTab:CreateToggle({ Name = "Fruit ESP", CurrentValue = false,
    Callback = function(v) T.fruitESP = v; if not v then clearESP("fruit") end end })
TrackTab:CreateSlider({ Name = "Tầm", Range = {100, 2000}, Increment = 50,
    Suffix = "m", CurrentValue = 500, Callback = function(v) T.fruitDist = v end })

TrackTab:CreateSection("📦 Chest ESP")
TrackTab:CreateToggle({ Name = "Chest ESP", CurrentValue = false,
    Callback = function(v) T.chestESP = v; if not v then clearESP("chest") end end })
TrackTab:CreateSlider({ Name = "Tầm", Range = {100, 2000}, Increment = 50,
    Suffix = "m", CurrentValue = 500, Callback = function(v) T.chestDist = v end })

TrackTab:CreateSection("👤 Player ESP")
TrackTab:CreateToggle({ Name = "Player ESP", CurrentValue = false,
    Callback = function(v) T.playerESP = v; if not v then clearESP("player") end end })
TrackTab:CreateSlider({ Name = "Tầm", Range = {100, 3000}, Increment = 100,
    Suffix = "m", CurrentValue = 1000, Callback = function(v) T.playerDist = v end })
TrackTab:CreateToggle({ Name = "Hiện HP", CurrentValue = true,
    Callback = function(v) T.showHealth = v end })

TrackTab:CreateSection("🤖 NPC ESP")
TrackTab:CreateToggle({ Name = "NPC ESP", CurrentValue = false,
    Callback = function(v) T.npcESP = v; if not v then clearESP("npc") end end })
TrackTab:CreateButton({ Name = "🧹 Xóa Tất Cả ESP", Callback = clearAllESP })

-- ============ TAB PVP ============
PvPTab:CreateSection("⚔️ Tấn Công")
PvPTab:CreateToggle({ Name = "Auto Attack", CurrentValue = false,
    Callback = function(v) T.autoAttack = v end })
PvPTab:CreateSlider({ Name = "Tốc độ click", Range = {1, 20}, Increment = 1,
    Suffix = "/s", CurrentValue = 10, Callback = function(v) T.autoAttackRate = v end })

PvPTab:CreateSection("🔥 Auto Skill")
PvPTab:CreateToggle({ Name = "Auto Z", CurrentValue = false, Callback = function(v) T.skillZ = v end })
PvPTab:CreateToggle({ Name = "Auto X", CurrentValue = false, Callback = function(v) T.skillX = v end })
PvPTab:CreateToggle({ Name = "Auto C", CurrentValue = false, Callback = function(v) T.skillC = v end })
PvPTab:CreateToggle({ Name = "Auto V", CurrentValue = false, Callback = function(v) T.skillV = v end })

PvPTab:CreateSection("🛡️ Khác")
PvPTab:CreateToggle({ Name = "Anti AFK", CurrentValue = false,
    Callback = function(v) T.antiAFK = v end })

-- ============ TAB HIỂN THỊ ============
VisTab:CreateSection("☀️ Ánh Sáng")
VisTab:CreateButton({ Name = "🌙 Đêm", Callback = function()
    Lighting.ClockTime = 0; Lighting.Ambient = Color3.fromRGB(30,30,30)
end })
VisTab:CreateButton({ Name = "☀️ Ngày", Callback = function()
    Lighting.ClockTime = 12; Lighting.Ambient = Color3.fromRGB(140,140,140)
end })
VisTab:CreateButton({ Name = "🔆 Full Bright", Callback = function()
    Lighting.Brightness = 5
    Lighting.Ambient = Color3.fromRGB(255,255,255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
end })
VisTab:CreateSection("🌫️ Sương")
VisTab:CreateToggle({ Name = "Xóa Sương Mù", CurrentValue = false,
    Callback = function(v)
        if v then Lighting.FogStart = 100000; Lighting.FogEnd = 100000
        else Lighting.FogStart = 0; Lighting.FogEnd = 1000 end
    end })

-- ============ TAB THÔNG TIN ============
local infoP  = InfoTab:CreateParagraph({ Title = "Server", Content = "Đang tải..." })
local meP    = InfoTab:CreateParagraph({ Title = "Bạn", Content = "Đang tải..." })
local fruitP = InfoTab:CreateParagraph({ Title = "Fruit", Content = "Đang quét..." })
local enemyP = InfoTab:CreateParagraph({ Title = "Enemy gần nhất", Content = "..." })

local function updateInfo()
    local cnt = #Players:GetPlayers()
    local pos = getPos()
    local posStr = pos and string.format("%.0f,%.0f,%.0f", pos.X,pos.Y,pos.Z) or "N/A"
    infoP:Set({ Title = "Server",
        Content = string.format("👥 %d người\n🆔 %s\n📍 %s",
            cnt, game.JobId ~= "" and game.JobId or "N/A", posStr) })

    local lvl, beli = "?", "?"
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Level") then lvl = ls.Level.Value end
            if ls:FindFirstChild("Beli")  then beli = ls.Beli.Value end
            if ls:FindFirstChild("Money") then beli = ls.Money.Value end
        end
    end)
    meP:Set({ Title = "Bạn",
        Content = string.format("📛 %s\n⭐ Lv %s\n💰 %s",
            LocalPlayer.Name, tostring(lvl), tostring(beli)) })

    local fruits = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
           and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
            table.insert(fruits, o.Parent.Name)
        end
    end
    fruitP:Set({ Title = "Fruit ("..#fruits..")",
        Content = #fruits > 0 and table.concat(fruits, "\n") or "Không có" })

    local e, d = findNearestEnemy(5000)
    if e then
        enemyP:Set({ Title = "Enemy gần nhất",
            Content = string.format("%s\n📏 %dm", e.Name, math.floor(d)) })
    else
        enemyP:Set({ Title = "Enemy gần nhất", Content = "Không có" })
    end
end
InfoTab:CreateButton({ Name = "🔄 Cập Nhật", Callback = function() pcall(updateInfo) end })

-- ============ TAB CÀI ĐẶT ============
SetTab:CreateToggle({ Name = "Auto refresh info (3s)", CurrentValue = true,
    Callback = function(v) T.autoRefresh = v end })
SetTab:CreateButton({ Name = "🗑️ Xóa Toàn Bộ ESP", Callback = clearAllESP })
SetTab:CreateSection("Debug")
SetTab:CreateButton({
    Name = "🔍 In ra tất cả ScreenGui",
    Callback = function()
        print("=== PlayerGui ===")
        for _, g in ipairs(PlayerGui:GetChildren()) do
            if g:IsA("ScreenGui") then
                print("  ", g.Name, "Enabled=" .. tostring(g.Enabled), "Order=" .. tostring(g.DisplayOrder))
            end
        end
        if CoreGui then
            print("=== CoreGui ===")
            pcall(function()
                for _, g in ipairs(CoreGui:GetChildren()) do
                    if g:IsA("ScreenGui") then
                        print("  ", g.Name, "Enabled=" .. tostring(g.Enabled), "Order=" .. tostring(g.DisplayOrder))
                    end
                end
            end)
        end
        Rayfield:Notify({ Title = "Debug", Content = "Xem console executor", Duration = 4 })
    end
})

-- ============ FIND RAYFIELD GUI ============
local rayfieldGui
local function findRayfieldGui()
    if rayfieldGui and rayfieldGui.Parent then return rayfieldGui end
    -- Tìm trong PlayerGui (không phải GUI cũ, không phải float của mình)
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existing[g] and g.Name ~= "DuciosFloat" then
            rayfieldGui = g
            return g
        end
    end
    -- CoreGui
    if CoreGui then
        local ok, kids = pcall(function() return CoreGui:GetChildren() end)
        if ok and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") and not existing[g] then
                    rayfieldGui = g
                    return g
                end
            end
        end
    end
    return nil
end

-- ============ NÚT "D" — ĐẶT TRONG PLAYERGUI + COREGUI ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 2147483647
floatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Thử nhiều cách, ưu tiên CoreGui để không bị ẩn khi respawn
local parentOk = false
if CoreGui then
    local ok = pcall(function() floatGui.Parent = CoreGui end)
    if ok and floatGui.Parent then parentOk = true end
end
if not parentOk then
    floatGui.Parent = PlayerGui
    parentOk = true
end
print("[Ducios] Nút 'D' parent: " .. (floatGui.Parent and floatGui.Parent.Name or "?"))

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "ToggleBtn"
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(0, 15, 0.45, 0)
floatBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "D"
floatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBlack
floatBtn.AutoButtonColor = true
floatBtn.Active = true
floatBtn.Parent = floatGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = floatBtn

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.2
stroke.Parent = floatBtn

-- Kéo nút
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

-- Hàm toggle menu
local function toggleMenu()
    local g = findRayfieldGui()
    if g then
        g.Enabled = not g.Enabled
        print("[Ducios] Menu " .. (g.Enabled and "MỞ" or "ẨN"))
    else
        warn("[Ducios] Không tìm thấy GUI Rayfield để toggle!")
    end
end

-- Click (dùng cả 2 event để chắc ăn)
floatBtn.MouseButton1Click:Connect(toggleMenu)
floatBtn.MouseButton1Down:Connect(function()
    -- Touch devices có thể không trigger MouseButton1Click
    if UIS.TouchEnabled and not UIS.MouseEnabled then
        toggleMenu()
    end
end)

-- KeyBind RightShift (backup nếu nút click không ăn)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        toggleMenu()
    end
end)

print("[Ducios] Nút 'D' sẵn sàng. Click hoặc RightShift.")

-- ============ AUTO ATTACK (dùng chung) ============
task.spawn(function()
    while true do
        if T.autoAttack then
            pcall(function() VU:ClickButton1(Vector2.new(0.5, 0.5)) end)
            task.wait(1 / math.max(T.autoAttackRate, 1))
        else
            task.wait(0.2)
        end
    end
end)

-- ============ AUTO SKILL LOOP ============
local function skillLoop(getter, key)
    task.spawn(function()
        while true do
            if getter() then
                spamSkill(key)
            end
            task.wait(0.4)
        end
    end)
end
skillLoop(function() return T.skillZ end, Enum.KeyCode.Z)
skillLoop(function() return T.skillX end, Enum.KeyCode.X)
skillLoop(function() return T.skillC end, Enum.KeyCode.C)
skillLoop(function() return T.skillV end, Enum.KeyCode.V)

-- ============ ANTI AFK ============
LocalPlayer.Idled:Connect(function()
    if T.antiAFK then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end)

-- ============ CHARACTER RESPAWN HOOK ============
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if T.fastWalk then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = T.walkSpeed end
    end
end)

-- ============ ESP LOOP ============
local scanCd = 0
RunService.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.5 then return end
    scanCd = 0
    local lp = getPos()
    if not lp then return end

    if T.fruitESP then
        local seen = {}
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
               and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                local d = (lp - o.Position).Magnitude
                if d <= T.fruitDist then
                    seen[o] = true
                    makeESP(o, string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                        Color3.fromRGB(255, 200, 50), "fruit")
                end
            end
        end
        for inst, g in pairs(ESP.fruit) do
            if not seen[inst] or not inst.Parent then g:Destroy(); ESP.fruit[inst] = nil end
        end
    end

    if T.chestESP then
        local seen = {}
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") then
                local n = o.Name:lower()
                if n:find("chest") or n:find("container") or n:find("barrel") then
                    local d = (lp - o.Position).Magnitude
                    if d <= T.chestDist then
                        seen[o] = true
                        makeESP(o, string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                            Color3.fromRGB(100, 255, 100), "chest")
                    end
                end
            end
        end
        for inst, g in pairs(ESP.chest) do
            if not seen[inst] or not inst.Parent then g:Destroy(); ESP.chest[inst] = nil end
        end
    end

    if T.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp then
                    local d = (lp - hrp.Position).Magnitude
                    if d <= T.playerDist then
                        local txt = string.format("👤 %s [%dm]", plr.Name, math.floor(d))
                        if T.showHealth and hum then
                            txt = string.format("👤 %s [%dm] ❤️%d",
                                plr.Name, math.floor(d), math.floor(hum.Health))
                        end
                        makeESP(hrp, txt, Color3.fromRGB(255, 120, 120), "player")
                    elseif ESP.player[hrp] then
                        ESP.player[hrp]:Destroy(); ESP.player[hrp] = nil
                    end
                end
            end
        end
        for inst, g in pairs(ESP.player) do
            if not inst.Parent then g:Destroy(); ESP.player[inst] = nil end
        end
    end

    if T.npcESP then
        local seen = {}
        for _, npc in ipairs(Workspace:GetDescendants()) do
            if npc:IsA("Model") and npc:FindFirstChildOfClass("Humanoid")
               and not Players:GetPlayerFromCharacter(npc) then
                local hrp = npc:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (lp - hrp.Position).Magnitude
                    if d <= T.npcDist then
                        seen[hrp] = true
                        makeESP(hrp, string.format("🤖 %s [%dm]", npc.Name, math.floor(d)),
                            Color3.fromRGB(200, 100, 255), "npc")
                    end
                end
            end
        end
        for inst, g in pairs(ESP.npc) do
            if not seen[inst] or not inst.Parent then g:Destroy(); ESP.npc[inst] = nil end
        end
    end
end)

-- ============ UPDATE INFO ============
task.spawn(function()
    while true do
        if T.autoRefresh then pcall(updateInfo) end
        task.wait(3)
    end
end)
pcall(updateInfo)

print("[Ducios] ✅ v6 loaded! Nút 'D' hoặc RightShift để toggle menu.")

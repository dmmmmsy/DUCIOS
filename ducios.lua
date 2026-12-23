--[[
============================================================
  DUCIOS v5 - Rayfield + Nút nổi bảo vệ
  - Rayfield (đã xác nhận chạy được trên máy bạn)
  - Nút "D" đặt trong CoreGui → luôn nổi, kéo được, click toggle menu
  - PvP: Auto Attack, Auto Skill Z/X/C/V, Anti AFK
  - Auto Farm: Fast Walk, Auto Collect, Auto Respawn
  - ESP: Fruit, Chest, Player, NPC
============================================================
]]

if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
task.wait(1)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local CoreGui
pcall(function() CoreGui = game:GetService("CoreGui") end)

-- ============ LOAD RAYFIELD (nhiều URL dự phòng) ============
local Rayfield
local urls = {
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/shlexware/Rayfield/main/source",
    "https://raw.githubusercontent.com/shlexware/Rayfield/refs/heads/main/source"
}
for _, url in ipairs(urls) do
    local ok, result = pcall(function()
        local src = game:HttpGet(url, true)
        if not src then return nil end
        local fn = loadstring(src)
        if not fn then return nil end
        return fn()
    end)
    if ok and result and type(result) == "table" and result.CreateWindow then
        Rayfield = result
        print("[Ducios] Rayfield loaded from: " .. url)
        break
    else
        warn("[Ducios] Rayfield fail: " .. url .. " - " .. tostring(result))
    end
end
if not Rayfield then
    warn("[Ducios] Không tải được Rayfield, dừng.")
    return
end

-- ============ GHI NHỚ GUI HIỆN CÓ ============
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

-- ============ TẠO WINDOW ============
local Window
local wOk, wErr = pcall(function()
    Window = Rayfield:CreateWindow({
        Name = "Ducios",
        LoadingTitle = "Ducios đang tải...",
        LoadingSubtitle = "v5 · Blox Fruits",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "Ducios",
            FileName = "DuciosV5"
        },
        KeySystem = false
    })
end)
if not wOk or not Window then
    warn("[Ducios] Không tạo được Window: " .. tostring(wErr))
    return
end
print("[Ducios] Window đã tạo")

-- ============ TÌM GUI RAYFIELD (chạy nền) ============
local rayfieldGui
local function findRayfieldGui()
    if rayfieldGui and rayfieldGui.Parent then return rayfieldGui end
    -- PlayerGui
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existing[g] then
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
task.spawn(function()
    for i = 1, 50 do
        task.wait(0.15)
        if findRayfieldGui() then
            print("[Ducios] Tìm thấy GUI Rayfield: " .. rayfieldGui.Name ..
                  " parent=" .. (rayfieldGui.Parent and rayfieldGui.Parent.Name or "?"))
            return
        end
    end
    warn("[Ducios] KHÔNG tìm thấy GUI Rayfield sau 7.5s!")
end)

-- ============ STATE ============
local T = {
    fruitESP=false, chestESP=false, playerESP=false, npcESP=false,
    fruitDist=500, chestDist=500, playerDist=1000, npcDist=500,
    showHealth=true,
    autoAttack=false, autoAttackRate=10,
    skillZ=false, skillX=false, skillC=false, skillV=false,
    antiAFK=false,
    fastWalk=false, walkSpeed=16,
    autoCollect=false, collectRange=150,
    autoRespawn=false,
    autoRefresh=true
}

-- ============ ESP ============
local ESP = { fruit={}, chest={}, player={}, npc={} }
local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") then return end
    if ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name = "Ducios_"..cat; g.Adornee = inst
    g.Size = UDim2.new(0, 170, 0, 30)
    g.StudsOffset = Vector3.new(0, 3, 0)
    g.AlwaysOnTop = true; g.MaxDistance = 2000
    g.Parent = inst
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = color
    l.TextStrokeTransparency = 0; l.TextScaled = true
    l.Font = Enum.Font.GothamBold; l.Parent = g
    ESP[cat][inst] = g
end
local function clearESP(cat)
    for i, g in pairs(ESP[cat]) do if g then g:Destroy() end end
    table.clear(ESP[cat])
end
local function clearAllESP()
    for c in pairs(ESP) do clearESP(c) end
end
local function getLocalPos()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart") and c.HumanoidRootPart.Position or nil
end

-- ============ TABS ============
local TrackTab = Window:CreateTab("Theo Dõi", 4483362458)
local PvPTab   = Window:CreateTab("PvP",      4483362458)
local FarmTab  = Window:CreateTab("Auto Farm",4483362458)
local VisTab   = Window:CreateTab("Hiển Thị", 4483362458)
local InfoTab  = Window:CreateTab("Thông Tin",4483362458)
local SetTab   = Window:CreateTab("Cài Đặt",  4483362458)
print("[Ducios] Tabs đã tạo")

-- ============ TAB THEO DÕI ============
TrackTab:CreateSection("🍎 Trái Cây")
TrackTab:CreateToggle({
    Name = "Fruit ESP", CurrentValue = false, Flag = "FruitESP",
    Callback = function(v) T.fruitESP = v; if not v then clearESP("fruit") end end
})
TrackTab:CreateSlider({
    Name = "Tầm Fruit", Range = {100, 2000}, Increment = 50,
    Suffix = "m", CurrentValue = 500, Flag = "FruitDist",
    Callback = function(v) T.fruitDist = v end
})

TrackTab:CreateSection("📦 Rương")
TrackTab:CreateToggle({
    Name = "Chest ESP", CurrentValue = false, Flag = "ChestESP",
    Callback = function(v) T.chestESP = v; if not v then clearESP("chest") end end
})
TrackTab:CreateSlider({
    Name = "Tầm Chest", Range = {100, 2000}, Increment = 50,
    Suffix = "m", CurrentValue = 500, Flag = "ChestDist",
    Callback = function(v) T.chestDist = v end
})

TrackTab:CreateSection("👤 Người Chơi")
TrackTab:CreateToggle({
    Name = "Player ESP", CurrentValue = false, Flag = "PlayerESP",
    Callback = function(v) T.playerESP = v; if not v then clearESP("player") end end
})
TrackTab:CreateSlider({
    Name = "Tầm Player", Range = {100, 3000}, Increment = 100,
    Suffix = "m", CurrentValue = 1000, Flag = "PlayerDist",
    Callback = function(v) T.playerDist = v end
})
TrackTab:CreateToggle({
    Name = "Hiện HP", CurrentValue = true, Flag = "ShowHP",
    Callback = function(v) T.showHealth = v end
})

TrackTab:CreateSection("🤖 NPC")
TrackTab:CreateToggle({
    Name = "NPC ESP", CurrentValue = false, Flag = "NpcESP",
    Callback = function(v) T.npcESP = v; if not v then clearESP("npc") end end
})
TrackTab:CreateSlider({
    Name = "Tầm NPC", Range = {100, 2000}, Increment = 50,
    Suffix = "m", CurrentValue = 500, Flag = "NpcDist",
    Callback = function(v) T.npcDist = v end
})
TrackTab:CreateButton({
    Name = "🧹 Xóa Tất Cả ESP",
    Callback = clearAllESP
})

-- ============ TAB PVP ============
PvPTab:CreateSection("⚔️ Tấn Công")
PvPTab:CreateToggle({
    Name = "Auto Attack (click liên tục)", CurrentValue = false, Flag = "AutoAttack",
    Callback = function(v) T.autoAttack = v end
})
PvPTab:CreateSlider({
    Name = "Tốc độ click", Range = {1, 20}, Increment = 1,
    Suffix = "/s", CurrentValue = 10, Flag = "AutoAttackRate",
    Callback = function(v) T.autoAttackRate = v end
})

PvPTab:CreateSection("🔥 Auto Skill")
PvPTab:CreateToggle({ Name = "Auto Z", CurrentValue = false, Flag = "SkillZ", Callback = function(v) T.skillZ = v end })
PvPTab:CreateToggle({ Name = "Auto X", CurrentValue = false, Flag = "SkillX", Callback = function(v) T.skillX = v end })
PvPTab:CreateToggle({ Name = "Auto C", CurrentValue = false, Flag = "SkillC", Callback = function(v) T.skillC = v end })
PvPTab:CreateToggle({ Name = "Auto V", CurrentValue = false, Flag = "SkillV", Callback = function(v) T.skillV = v end })

PvPTab:CreateSection("🛡️ Khác")
PvPTab:CreateToggle({
    Name = "Anti AFK", CurrentValue = false, Flag = "AntiAFK",
    Callback = function(v) T.antiAFK = v end
})

-- ============ TAB AUTO FARM ============
FarmTab:CreateSection("🌾 Farm")
FarmTab:CreateToggle({
    Name = "Auto Attack", CurrentValue = false, Flag = "FarmAttack",
    Callback = function(v) T.autoAttack = v end
})
FarmTab:CreateToggle({
    Name = "Auto Respawn", CurrentValue = false, Flag = "AutoRespawn",
    Callback = function(v) T.autoRespawn = v end
})

FarmTab:CreateSection("🏃 Di Chuyển")
FarmTab:CreateToggle({
    Name = "Fast Walk", CurrentValue = false, Flag = "FastWalk",
    Callback = function(v)
        T.fastWalk = v
        local c = LocalPlayer.Character
        if c then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = v and T.walkSpeed or 16 end
        end
    end
})
FarmTab:CreateSlider({
    Name = "Tốc độ chạy", Range = {16, 200}, Increment = 2,
    Suffix = "", CurrentValue = 16, Flag = "WalkSpeed",
    Callback = function(v)
        T.walkSpeed = v
        if T.fastWalk then
            local c = LocalPlayer.Character
            if c then
                local h = c:FindFirstChildOfClass("Humanoid")
                if h then h.WalkSpeed = v end
            end
        end
    end
})

FarmTab:CreateSection("🍏 Thu Thập")
FarmTab:CreateToggle({
    Name = "Auto Collect Fruit", CurrentValue = false, Flag = "AutoCollect",
    Callback = function(v) T.autoCollect = v end
})
FarmTab:CreateSlider({
    Name = "Tầm thu thập", Range = {50, 1000}, Increment = 10,
    Suffix = "m", CurrentValue = 150, Flag = "CollectRange",
    Callback = function(v) T.collectRange = v end
})

-- ============ TAB HIỂN THỊ ============
VisTab:CreateSection("☀️ Ánh Sáng")
VisTab:CreateButton({
    Name = "🌙 Đêm",
    Callback = function()
        Lighting.ClockTime = 0
        Lighting.Ambient = Color3.fromRGB(30, 30, 30)
    end
})
VisTab:CreateButton({
    Name = "☀️ Ngày",
    Callback = function()
        Lighting.ClockTime = 12
        Lighting.Ambient = Color3.fromRGB(140, 140, 140)
    end
})
VisTab:CreateButton({
    Name = "🔆 Full Bright",
    Callback = function()
        Lighting.Brightness = 5
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
    end
})

VisTab:CreateSection("🌫️ Sương Mù")
VisTab:CreateToggle({
    Name = "Xóa Sương Mù", CurrentValue = false, Flag = "NoFog",
    Callback = function(v)
        if v then
            Lighting.FogStart = 100000; Lighting.FogEnd = 100000
        else
            Lighting.FogStart = 0; Lighting.FogEnd = 1000
        end
    end
})

-- ============ TAB THÔNG TIN ============
local infoP  = InfoTab:CreateParagraph({ Title = "Server", Content = "Đang tải..." })
local meP    = InfoTab:CreateParagraph({ Title = "Bạn", Content = "Đang tải..." })
local fruitP = InfoTab:CreateParagraph({ Title = "Fruit", Content = "Đang quét..." })

local function updateInfo()
    local cnt = #Players:GetPlayers()
    local pos = getLocalPos()
    local posStr = pos and string.format("%.0f,%.0f,%.0f", pos.X, pos.Y, pos.Z) or "N/A"
    infoP:Set({
        Title = "Server",
        Content = string.format("👥 %d người\n🆔 %s\n📍 %s",
            cnt, game.JobId ~= "" and game.JobId or "N/A", posStr)
    })
    local lvl, beli = "?", "?"
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Level") then lvl = ls.Level.Value end
            if ls:FindFirstChild("Beli") then beli = ls.Beli.Value end
            if ls:FindFirstChild("Money") then beli = ls.Money.Value end
        end
    end)
    meP:Set({
        Title = "Bạn",
        Content = string.format("📛 %s\n⭐ Lv %s\n💰 %s",
            LocalPlayer.Name, tostring(lvl), tostring(beli))
    })
    local fruits = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
           and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
            table.insert(fruits, o.Parent.Name)
        end
    end
    fruitP:Set({
        Title = "Fruit ("..#fruits..")",
        Content = #fruits > 0 and table.concat(fruits, "\n") or "Không có"
    })
end

InfoTab:CreateButton({
    Name = "🔄 Cập Nhật",
    Callback = function() pcall(updateInfo) end
})

-- ============ TAB CÀI ĐẶT ============
SetTab:CreateToggle({
    Name = "Auto refresh info (3s)", CurrentValue = true, Flag = "AutoRefresh",
    Callback = function(v) T.autoRefresh = v end
})
SetTab:CreateButton({
    Name = "🗑️ Xóa Toàn Bộ ESP",
    Callback = clearAllESP
})
SetTab:CreateParagraph({
    Title = "Ducios v5",
    Content = "Bấm nút 'D' trên màn hình để ẩn/hiện menu.\nKéo nút 'D' để di chuyển.\nTác giả: dmmmmsy"
})

-- ============ NÚT CHẤM TRÒN — ĐẶT TRONG COREGUI ĐỂ LUÔN NỔI ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"
floatGui.ResetOnSpawn = false
floatGui.IgnoreGuiInset = true
floatGui.DisplayOrder = 2147483647
floatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Ưu tiên: gethui() → CoreGui → PlayerGui
local placed = false
if gethui then
    local ok, h = pcall(gethui)
    if ok and h then
        local ok2 = pcall(function() floatGui.Parent = h end)
        if ok2 and floatGui.Parent then placed = true end
    end
end
if not placed and CoreGui then
    local ok = pcall(function() floatGui.Parent = CoreGui end)
    if ok and floatGui.Parent then placed = true end
end
if not placed then
    floatGui.Parent = PlayerGui
end
print("[Ducios] Float GUI parented to: " .. (floatGui.Parent and floatGui.Parent.Name or "?"))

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
floatBtn.Parent = floatGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = floatBtn

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.2
stroke.Parent = floatBtn

print("[Ducios] Nút 'D' đã tạo. Bấm để toggle menu.")

-- Kéo nút
local dragging, dragStart, startPos
floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = floatBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
       or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        floatBtn.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)

-- Click toggle menu
floatBtn.MouseButton1Click:Connect(function()
    local g = findRayfieldGui()
    if g then
        g.Enabled = not g.Enabled
        print("[Ducios] Menu " .. (g.Enabled and "mở" or "ẩn"))
    else
        warn("[Ducios] Chưa tìm thấy GUI Rayfield để toggle!")
    end
end)

-- ============ AUTO ATTACK ============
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

-- ============ AUTO SKILL ============
local function skillLoop(getter, key)
    task.spawn(function()
        while true do
            if getter() then
                pcall(function()
                    VU:KeyPress(key)
                    task.wait(0.05)
                    VU:KeyRelease(key)
                end)
            end
            task.wait(0.5)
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

-- ============ RESPAWN HOOK ============
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if T.fastWalk then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = T.walkSpeed end
    end
    if T.autoRespawn then
        task.wait(0.5)
        pcall(function()
            for _, d in ipairs(PlayerGui:GetDescendants()) do
                if d:IsA("TextButton") and d.Text:lower():find("respawn") then
                    d:Activate()
                end
            end
        end)
    end
end)

-- ============ AUTO COLLECT ============
task.spawn(function()
    while true do
        if T.autoCollect then
            pcall(function()
                local c = LocalPlayer.Character
                if not c then return end
                local hrp = c:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                local nearest, nearestD = nil, math.huge
                for _, o in ipairs(Workspace:GetDescendants()) do
                    if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
                       and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                        local d = (hrp.Position - o.Position).Magnitude
                        if d < nearestD and d < T.collectRange then
                            nearestD = d; nearest = o
                        end
                    end
                end
                if nearest then
                    hrp.CFrame = CFrame.new(nearest.Position + Vector3.new(0, 3, 0))
                end
            end)
        end
        task.wait(0.5)
    end
end)

-- ============ ESP LOOP ============
local scanCd = 0
RunService.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.5 then return end
    scanCd = 0
    local lp = getLocalPos()

    if T.fruitESP then
        local seen = {}
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
               and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                if lp then
                    local d = (lp - o.Position).Magnitude
                    if d <= T.fruitDist then
                        seen[o] = true
                        makeESP(o, string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                            Color3.fromRGB(255, 200, 50), "fruit")
                    end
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
                    if lp then
                        local d = (lp - o.Position).Magnitude
                        if d <= T.chestDist then
                            seen[o] = true
                            makeESP(o, string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                                Color3.fromRGB(100, 255, 100), "chest")
                        end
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
                if hrp and lp then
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
                if hrp and lp then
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

print("[Ducios] ✅ v5 loaded! Bấm nút 'D' để ẩn/hiện menu.")

--[[
============================================================
  DUCIOS v3 - Blox Fruits Utility Menu
  - Nút chấm tròn nổi, kéo được, click để ẩn/hiện menu
  - PvP: Auto Attack, Auto Skill, Anti AFK
  - Auto Farm: Auto Attack, Auto Respawn, Fast Walk
  - ESP: Fruit / Chest / Player / NPC
============================================================
]]

-- ===== CHỜ GAME =====
if not game:IsLoaded() then pcall(function() game.Loaded:Wait() end) end
task.wait(1)

-- ===== DỊCH VỤ =====
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local VU         = game:GetService("VirtualUser")
local Workspace  = game:GetService("Workspace")
local Lighting   = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local PlayerGui  = LocalPlayer:WaitForChild("PlayerGui")

-- ===== TẢI RAYFIELD =====
local Rayfield
local ok, err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield", true))()
end)
if not ok or not Rayfield then
    local ok2, err2 = pcall(function()
        Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source", true))()
    end)
    if not ok2 or not Rayfield then
        warn("[Ducios] Không tải được Rayfield: " .. tostring(err2))
        return
    end
end

-- ===== GHI NHỚ SCREENGUI TRƯỚC KHI TẠO WINDOW =====
local existingGuis = {}
for _, g in ipairs(PlayerGui:GetChildren()) do
    if g:IsA("ScreenGui") then existingGuis[g] = true end
end

-- ===== TẠO WINDOW =====
local Window
local wOk, wErr = pcall(function()
    Window = Rayfield:CreateWindow({
        Name = "Ducios",
        LoadingTitle = "Ducios đang tải...",
        LoadingSubtitle = "v3 - Blox Fruits",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "Ducios",
            FileName = "DuciosV3"
        },
        KeySystem = false
    })
end)
if not wOk or not Window then
    warn("[Ducios] Không tạo được Window: " .. tostring(wErr))
    return
end

-- ===== TÌM & ẨN RAYFIELD GUI BAN ĐẦU =====
local rayfieldGui = nil
for attempt = 1, 25 do
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existingGuis[g] then
            if g:FindFirstChild("Main") or g:FindFirstChild("TopBar")
               or g:FindFirstChild("MainFrame", true) then
                rayfieldGui = g
                break
            end
        end
    end
    if rayfieldGui then break end
    task.wait(0.2)
end
if rayfieldGui then rayfieldGui.Enabled = false end

-- ===== BẢNG TRẠNG THÁI =====
local T = {
    -- ESP
    fruitESP=false, chestESP=false, playerESP=false, npcESP=false,
    fruitDist=500, chestDist=500, playerDist=1000, npcDist=500,
    showHealth=true,
    -- PvP
    autoAttack=false, autoAttackRate=10,
    skillZ=false, skillX=false, skillC=false, skillV=false,
    antiAFK=false,
    -- Auto Farm
    farmAttack=false, autoRespawn=false,
    fastWalk=false, walkSpeed=16,
    autoCollect=false, collectRange=150,
    -- Visual
    fullBright=false,
    -- Info
    autoRefresh=true
}

-- ===== TAB =====
local TrackTab  = Window:CreateTab("Theo Dõi", 4483362458)
local PvPTab    = Window:CreateTab("PvP",      4483362458)
local FarmTab   = Window:CreateTab("Auto Farm",4483362458)
local VisualTab = Window:CreateTab("Hiển Thị", 4483362458)
local InfoTab   = Window:CreateTab("Thông Tin",4483362458)
local SetTab    = Window:CreateTab("Cài Đặt",  4483362458)

-- ============ ESP CORE ============
local ESP = { fruit={}, chest={}, player={}, npc={} }

local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") then return end
    if ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name = "DuciosESP_"..cat; g.Adornee = inst
    g.Size = UDim2.new(0,170,0,30); g.StudsOffset = Vector3.new(0,3,0)
    g.AlwaysOnTop = true; g.MaxDistance = 2000; g.Parent = inst
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1
    l.Text = txt; l.TextColor3 = color; l.TextStrokeTransparency = 0
    l.TextScaled = true; l.Font = Enum.Font.GothamBold; l.Parent = g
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

-- ============ TAB THEO DÕI ============
TrackTab:CreateSection("🍎 Fruit")
TrackTab:CreateToggle({Name="Fruit ESP", CurrentValue=false, Callback=function(v)
    T.fruitESP = v; if not v then clearESP("fruit") end
end})
TrackTab:CreateSlider({Name="Tầm Fruit", Range={100,2000}, Increment=50, Suffix="m",
    CurrentValue=500, Callback=function(v) T.fruitDist=v end})

TrackTab:CreateSection("📦 Rương")
TrackTab:CreateToggle({Name="Chest ESP", CurrentValue=false, Callback=function(v)
    T.chestESP = v; if not v then clearESP("chest") end
end})
TrackTab:CreateSlider({Name="Tầm Chest", Range={100,2000}, Increment=50, Suffix="m",
    CurrentValue=500, Callback=function(v) T.chestDist=v end})

TrackTab:CreateSection("👤 Người Chơi")
TrackTab:CreateToggle({Name="Player ESP", CurrentValue=false, Callback=function(v)
    T.playerESP = v; if not v then clearESP("player") end
end})
TrackTab:CreateSlider({Name="Tầm Player", Range={100,3000}, Increment=100, Suffix="m",
    CurrentValue=1000, Callback=function(v) T.playerDist=v end})
TrackTab:CreateToggle({Name="Hiện HP", CurrentValue=true,
    Callback=function(v) T.showHealth=v end})

TrackTab:CreateSection("🤖 NPC")
TrackTab:CreateToggle({Name="NPC ESP", CurrentValue=false, Callback=function(v)
    T.npcESP = v; if not v then clearESP("npc") end
end})
TrackTab:CreateButton({Name="🧹 Xóa Tất Cả ESP", Callback=clearAllESP})

-- ============ TAB PVP ============
PvPTab:CreateSection("⚔️ Tấn Công")
PvPTab:CreateToggle({Name="Auto Attack (spam click)", CurrentValue=false, Callback=function(v)
    T.autoAttack = v
end})
PvPTab:CreateSlider({Name="Tốc độ click (lần/giây)", Range={1,20}, Increment=1,
    Suffix="Hz", CurrentValue=10, Callback=function(v) T.autoAttackRate=v end})

PvPTab:CreateSection("🔥 Skill")
PvPTab:CreateToggle({Name="Auto Skill Z", CurrentValue=false, Callback=function(v) T.skillZ=v end})
PvPTab:CreateToggle({Name="Auto Skill X", CurrentValue=false, Callback=function(v) T.skillX=v end})
PvPTab:CreateToggle({Name="Auto Skill C", CurrentValue=false, Callback=function(v) T.skillC=v end})
PvPTab:CreateToggle({Name="Auto Skill V", CurrentValue=false, Callback=function(v) T.skillV=v end})

PvPTab:CreateSection("🛡️ Khác")
PvPTab:CreateToggle({Name="Anti AFK", CurrentValue=false, Callback=function(v) T.antiAFK=v end})
PvPTab:CreateParagraph({Title="Lưu ý",
    Content="Auto Attack dùng VirtualUser click — một số game chặn. Nếu không ăn damage, thử bật Auto Skill song song."})

-- ============ TAB AUTO FARM ============
FarmTab:CreateSection("🌾 Farm")
FarmTab:CreateToggle({Name="Auto Attack (dùng chung với PvP)", CurrentValue=false,
    Callback=function(v) T.farmAttack = v end})
FarmTab:CreateToggle({Name="Auto Respawn", CurrentValue=false,
    Callback=function(v) T.autoRespawn = v end})

FarmTab:CreateSection("🏃 Di Chuyển")
FarmTab:CreateToggle({Name="Fast Walk", CurrentValue=false, Callback=function(v)
    T.fastWalk = v
    local c = LocalPlayer.Character
    if c then
        local h = c:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v and T.walkSpeed or 16 end
    end
end})
FarmTab:CreateSlider({Name="Tốc độ chạy", Range={16,200}, Increment=2, Suffix="",
    CurrentValue=16, Callback=function(v)
        T.walkSpeed = v
        if T.fastWalk then
            local c = LocalPlayer.Character
            if c then
                local h = c:FindFirstChildOfClass("Humanoid")
                if h then h.WalkSpeed = v end
            end
        end
    end})

FarmTab:CreateSection("🍏 Thu Thập")
FarmTab:CreateToggle({Name="Auto Collect Fruit (teleport)", CurrentValue=false,
    Callback=function(v) T.autoCollect=v end})
FarmTab:CreateSlider({Name="Tầm thu thập", Range={50,1000}, Increment=10, Suffix="m",
    CurrentValue=150, Callback=function(v) T.collectRange=v end})
FarmTab:CreateParagraph({Title="Lưu ý Auto Collect",
    Content="Teleport CFrame có thể bị server check. Nếu không ăn, tắt đi."})

-- ============ TAB HIỂN THỊ ============
VisualTab:CreateSection("☀️ Ánh Sáng")
VisualTab:CreateToggle({Name="Full Bright", CurrentValue=false, Callback=function(v)
    T.fullBright = v
    if v then
        Lighting.Brightness = 5
        Lighting.Ambient = Color3.fromRGB(255,255,255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
    else
        Lighting.Brightness = 1
        Lighting.Ambient = Color3.fromRGB(70,70,70)
        Lighting.OutdoorAmbient = Color3.fromRGB(128,128,128)
    end
end})
VisualTab:CreateButton({Name="🌙 Đêm", Callback=function()
    Lighting.ClockTime = 0; Lighting.Ambient = Color3.fromRGB(30,30,30)
end})
VisualTab:CreateButton({Name="☀️ Ngày", Callback=function()
    Lighting.ClockTime = 12; Lighting.Ambient = Color3.fromRGB(140,140,140)
end})

VisualTab:CreateSection("🌫️ Sương")
VisualTab:CreateToggle({Name="Xóa Sương Mù", CurrentValue=false, Callback=function(v)
    if v then
        Lighting.FogStart = 100000; Lighting.FogEnd = 100000
    else
        Lighting.FogStart = 0; Lighting.FogEnd = 1000
    end
end})

-- ============ TAB THÔNG TIN ============
local infoP = InfoTab:CreateParagraph({Title="Server", Content="Đang tải..."})
local meP   = InfoTab:CreateParagraph({Title="Bạn", Content="Đang tải..."})
local fruitP = InfoTab:CreateParagraph({Title="Fruit", Content="Đang quét..."})

local function updateInfo()
    local cnt = #Players:GetPlayers()
    local pos = getLocalPos()
    local posStr = pos and string.format("%.0f,%.0f,%.0f", pos.X,pos.Y,pos.Z) or "N/A"
    infoP:Set({Title="Server",
        Content=string.format("👥 %d người\n🆔 %s\n📍 %s", cnt, game.JobId~="" and game.JobId or "N/A", posStr)})

    local lvl, beli = "?", "?"
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Level") then lvl = ls.Level.Value end
            if ls:FindFirstChild("Beli")  then beli = ls.Beli.Value end
            if ls:FindFirstChild("Money") then beli = ls.Money.Value end
        end
    end)
    meP:Set({Title="Bạn",
        Content=string.format("📛 %s\n⭐ Lv %s\n💰 %s", LocalPlayer.Name, tostring(lvl), tostring(beli))})

    local fruits = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("BasePart") and o.Name=="Handle" and o.Parent
           and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
            table.insert(fruits, o.Parent.Name)
        end
    end
    fruitP:Set({Title="Fruit ("..#fruits..")",
        Content=#fruits>0 and table.concat(fruits, "\n") or "Không có"})
end

InfoTab:CreateButton({Name="🔄 Cập Nhật Ngay", Callback=function() pcall(updateInfo) end})

-- ============ TAB CÀI ĐẶT ============
SetTab:CreateToggle({Name="Auto refresh info (3s)", CurrentValue=true,
    Callback=function(v) T.autoRefresh=v end})
SetTab:CreateButton({Name="🗑️ Xóa toàn bộ ESP", Callback=clearAllESP})
SetTab:CreateParagraph({Title="Ducios v3", Content="Bấm nút tròn góc màn hình để ẩn/hiện menu.\nKéo nút tròn để di chuyển."})

-- ============ NÚT CHẤM TRÒN NỔI ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloatingBtn"
floatGui.ResetOnSpawn = false
floatGui.DisplayOrder = 9999
floatGui.Parent = PlayerGui

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "Btn"
floatBtn.Size = UDim2.new(0, 60, 0, 60)
floatBtn.Position = UDim2.new(0, 60, 0, 120)
floatBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
floatBtn.BorderSizePixel = 0
floatBtn.Text = "D"
floatBtn.TextColor3 = Color3.new(1,1,1)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBold
floatBtn.AutoButtonColor = true
floatBtn.Parent = floatGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = floatBtn

local stroke = Instance.new("UIStroke")
stroke.Thickness = 2.5
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.4
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.Parent = floatBtn

-- Kéo nút
local dragging, dragInput, dragStart, startPos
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
    if input.UserInputType == Enum.UserInputType.MouseMovement
       or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        floatBtn.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y
        )
    end
end)

-- Click để ẩn/hiện Rayfield
floatBtn.MouseButton1Click:Connect(function()
    if not rayfieldGui or not rayfieldGui.Parent then
        for _, g in ipairs(PlayerGui:GetChildren()) do
            if g:IsA("ScreenGui") and g ~= floatGui then
                if g:FindFirstChild("Main") or g:FindFirstChild("TopBar") then
                    rayfieldGui = g
                    break
                end
            end
        end
    end
    if rayfieldGui then
        rayfieldGui.Enabled = not rayfieldGui.Enabled
        pcall(function()
            Rayfield:Notify({
                Title="Ducios",
                Content=rayfieldGui.Enabled and "Menu đã mở" or "Menu đã ẩn",
                Duration=2
            })
        end)
    end
end)

-- ============ VÒNG LẶP: AUTO ATTACK ============
task.spawn(function()
    while true do
        if T.autoAttack or T.farmAttack then
            pcall(function()
                VU:ClickButton1(Vector2.new(0.5, 0.5))
            end)
            task.wait(1 / math.max(T.autoAttackRate, 1))
        else
            task.wait(0.2)
        end
    end
end)

-- ============ VÒNG LẶP: AUTO SKILL ============
local function skillLoop(toggle, key)
    task.spawn(function()
        while true do
            if toggle() then
                pcall(function()
                    VU:KeyPress(key)
                    task.wait(0.05)
                    VU:KeyRelease(key)
                end)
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

-- ============ FAST WALK khi respawn ============
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    if T.fastWalk then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = T.walkSpeed end
    end
end)

-- ============ AUTO RESPAWN ============
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.8)
    if T.autoRespawn then
        pcall(function()
            for _, d in ipairs(PlayerGui:GetDescendants()) do
                if d:IsA("TextButton") and d.Text:lower():find("respawn") then
                    d:Activate()
                end
            end
        end)
    end
end)

-- ============ AUTO COLLECT FRUIT ============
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
                    if o:IsA("BasePart") and o.Name=="Handle" and o.Parent
                       and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                        local d = (hrp.Position - o.Position).Magnitude
                        if d < nearestD and d < T.collectRange then
                            nearestD = d; nearest = o
                        end
                    end
                end
                if nearest then
                    hrp.CFrame = CFrame.new(nearest.Position + Vector3.new(0,3,0))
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

    -- FRUIT
    if T.fruitESP then
        local seen = {}
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") and o.Name=="Handle" and o.Parent
               and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
                if lp then
                    local d = (lp - o.Position).Magnitude
                    if d <= T.fruitDist then
                        seen[o]=true
                        makeESP(o, string.format("🍎 %s [%dm]", o.Parent.Name, math.floor(d)),
                            Color3.fromRGB(255,200,50), "fruit")
                    end
                end
            end
        end
        for inst, g in pairs(ESP.fruit) do
            if not seen[inst] or not inst.Parent then
                g:Destroy(); ESP.fruit[inst]=nil
            end
        end
    end

    -- CHEST
    if T.chestESP then
        local seen = {}
        for _, o in ipairs(Workspace:GetDescendants()) do
            if o:IsA("BasePart") then
                local n = o.Name:lower()
                if n:find("chest") or n:find("container") or n:find("barrel") then
                    if lp then
                        local d = (lp - o.Position).Magnitude
                        if d <= T.chestDist then
                            seen[o]=true
                            makeESP(o, string.format("📦 %s [%dm]", o.Name, math.floor(d)),
                                Color3.fromRGB(100,255,100), "chest")
                        end
                    end
                end
            end
        end
        for inst, g in pairs(ESP.chest) do
            if not seen[inst] or not inst.Parent then
                g:Destroy(); ESP.chest[inst]=nil
            end
        end
    end

    -- PLAYER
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
                        makeESP(hrp, txt, Color3.fromRGB(255,120,120), "player")
                    elseif ESP.player[hrp] then
                        ESP.player[hrp]:Destroy(); ESP.player[hrp]=nil
                    end
                end
            end
        end
        for inst, g in pairs(ESP.player) do
            if not inst.Parent then g:Destroy(); ESP.player[inst]=nil end
        end
    end

    -- NPC
    if T.npcESP then
        local seen = {}
        for _, npc in ipairs(Workspace:GetDescendants()) do
            if npc:IsA("Model") and npc:FindFirstChildOfClass("Humanoid")
               and not Players:GetPlayerFromCharacter(npc) then
                local hrp = npc:FindFirstChild("HumanoidRootPart")
                if hrp and lp then
                    local d = (lp - hrp.Position).Magnitude
                    if d <= T.npcDist then
                        seen[hrp]=true
                        makeESP(hrp, string.format("🤖 %s [%dm]", npc.Name, math.floor(d)),
                            Color3.fromRGB(200,100,255), "npc")
                    end
                end
            end
        end
        for inst, g in pairs(ESP.npc) do
            if not seen[inst] or not inst.Parent then
                g:Destroy(); ESP.npc[inst]=nil
            end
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

print("[Ducios] ✅ v3 đã load! Bấm nút 'D' góc màn hình để mở/ẩn menu.")

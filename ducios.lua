--[[
============================================================
  DUCIOS v2 - Blox Fruits Utility Menu
  Tác giả: dmmmmsy
  Cách dùng: loadstring(game:HttpGet("https://raw.githubusercontent.com/dmmmmsy/DUCIOS/main/ducios.lua"))()
============================================================
]]

-- ============ CHỜ GAME LOAD ============
if not game:IsLoaded() then
    pcall(function() game.Loaded:Wait() end)
end
task.wait(1)

-- ============ DỊCH VỤ ============
local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace  = game:GetService("Workspace")
local Lighting   = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

-- ============ TẢI RAYFIELD (CÓ FALLBACK) ============
local Rayfield
local ok, err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield", true))()
end)
if not ok or not Rayfield then
    warn("[Ducios] Không tải được Rayfield: " .. tostring(err))
    -- Thử link dự phòng
    local ok2, err2 = pcall(function()
        Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/shlexware/Rayfield/main/source", true))()
    end)
    if not ok2 or not Rayfield then
        warn("[Ducios] Link dự phòng cũng lỗi: " .. tostring(err2))
        return
    end
end

-- ============ TẠO CỬA SỔ CHÍNH ============
local Window
local wOk, wErr = pcall(function()
    Window = Rayfield:CreateWindow({
        Name = "Ducios",
        LoadingTitle = "Ducios đang tải...",
        LoadingSubtitle = "Blox Fruits Utility v2",
        ConfigurationSaving = {
            Enabled = true,
            FolderName = "Ducios",
            FileName = "DuciosConfig"
        },
        KeySystem = false
    })
end)
if not wOk or not Window then
    warn("[Ducios] Không tạo được cửa sổ: " .. tostring(wErr))
    return
end

-- ============ CÁC TAB ============
local TrackTab = Window:CreateTab("Theo Dõi",   4483362458)
local InfoTab  = Window:CreateTab("Thông Tin",  4483362458)
local VisualTab = Window:CreateTab("Hiển Thị",  4483362458)
local SettingTab = Window:CreateTab("Cài Đặt",  4483362458)

-- ============ HỆ THỐNG ESP ============
local ESP = { fruit = {}, chest = {}, player = {}, npc = {} }

local function makeESP(instance, text, color, category)
    if not instance or not instance:IsA("BasePart") then return end
    if ESP[category][instance] then return end

    local gui = Instance.new("BillboardGui")
    gui.Name = "DuciosESP_" .. category
    gui.Adornee = instance
    gui.Size = UDim2.new(0, 170, 0, 30)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.MaxDistance = 2000
    gui.Parent = instance

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.new(0, 0, 0)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    ESP[category][instance] = gui
end

local function clearESP(category)
    for inst, gui in pairs(ESP[category]) do
        if gui then gui:Destroy() end
    end
    table.clear(ESP[category])
end

local function clearAllESP()
    for cat in pairs(ESP) do clearESP(cat) end
end

-- ============ BIẾN TOGGLE ============
local Toggles = {
    fruitESP     = false,
    chestESP     = false,
    playerESP    = false,
    npcESP       = false,
    fruitDist    = 500,
    chestDist    = 500,
    playerDist   = 1000,
    showTeam     = true,
    showHealth   = true,
    autoRefresh  = true
}

-- ============ TAB THEO DÕI ============
TrackTab:CreateSection("🍎 Trái Cây")

TrackTab:CreateToggle({
    Name = "Bật Fruit ESP",
    CurrentValue = false,
    Flag = "FruitESP",
    Callback = function(v)
        Toggles.fruitESP = v
        if not v then clearESP("fruit") end
    end
})

TrackTab:CreateSlider({
    Name = "Khoảng cách Fruit",
    Range = {100, 2000},
    Increment = 50,
    Suffix = "m",
    CurrentValue = 500,
    Flag = "FruitDist",
    Callback = function(v) Toggles.fruitDist = v end
})

TrackTab:CreateSection("📦 Rương")

TrackTab:CreateToggle({
    Name = "Bật Chest ESP",
    CurrentValue = false,
    Flag = "ChestESP",
    Callback = function(v)
        Toggles.chestESP = v
        if not v then clearESP("chest") end
    end
})

TrackTab:CreateSlider({
    Name = "Khoảng cách Chest",
    Range = {100, 2000},
    Increment = 50,
    Suffix = "m",
    CurrentValue = 500,
    Flag = "ChestDist",
    Callback = function(v) Toggles.chestDist = v end
})

TrackTab:CreateSection("👤 Người Chơi")

TrackTab:CreateToggle({
    Name = "Bật Player ESP",
    CurrentValue = false,
    Flag = "PlayerESP",
    Callback = function(v)
        Toggles.playerESP = v
        if not v then clearESP("player") end
    end
})

TrackTab:CreateSlider({
    Name = "Khoảng cách Player",
    Range = {100, 3000},
    Increment = 100,
    Suffix = "m",
    CurrentValue = 1000,
    Flag = "PlayerDist",
    Callback = function(v) Toggles.playerDist = v end
})

TrackTab:CreateToggle({
    Name = "Hiện HP người chơi",
    CurrentValue = true,
    Flag = "ShowHealth",
    Callback = function(v) Toggles.showHealth = v end
})

TrackTab:CreateSection("🤖 NPC / Quái")

TrackTab:CreateToggle({
    Name = "Bật NPC ESP",
    CurrentValue = false,
    Flag = "NpcESP",
    Callback = function(v)
        Toggles.npcESP = v
        if not v then clearESP("npc") end
    end
})

TrackTab:CreateButton({
    Name = "🧹 Xóa Tất Cả ESP",
    Callback = clearAllESP
})

-- ============ TAB HIỂN THỊ ============
VisualTab:CreateSection("Môi Trường")

local bgOriginal = Lighting.Brightness
VisualTab:CreateSlider({
    Name = "Độ Sáng Thế Giới",
    Range = {0, 5},
    Increment = 0.1,
    Suffix = "",
    CurrentValue = Lighting.Brightness,
    Flag = "Brightness",
    Callback = function(v)
        Lighting.Brightness = v
    end
})

VisualTab:CreateButton({
    Name = "🌙 Đêm (Tối)",
    Callback = function()
        Lighting.Ambient = Color3.fromRGB(30, 30, 30)
        Lighting.ClockTime = 0
    end
})

VisualTab:CreateButton({
    Name = "☀️ Ngày (Sáng)",
    Callback = function()
        Lighting.Ambient = Color3.fromRGB(140, 140, 140)
        Lighting.ClockTime = 12
    end
})

VisualTab:CreateButton({
    Name = "↩️ Khôi Phục Mặc Định",
    Callback = function()
        Lighting.Brightness = bgOriginal
    end
})

VisualTab:CreateSection("Bản Đồ")

local FogEnabled = false
VisualTab:CreateToggle({
    Name = "Xóa Sương Mù",
    CurrentValue = false,
    Flag = "NoFog",
    Callback = function(v)
        FogEnabled = v
        if v then
            Lighting.FogEnd = 100000
        end
    end
})

-- ============ TAB THÔNG TIN ============
local infoParagraph = InfoTab:CreateParagraph({
    Title = "Server Info",
    Content = "Đang tải..."
})

local playerInfo = InfoTab:CreateParagraph({
    Title = "Bạn",
    Content = "Đang tải..."
})

local fruitList = InfoTab:CreateParagraph({
    Title = "Fruit Đang Spawn",
    Content = "Đang quét..."
})

local function getLocalPos()
    local c = LocalPlayer.Character
    if c and c:FindFirstChild("HumanoidRootPart") then
        return c.HumanoidRootPart.Position
    end
    return nil
end

local function updateInfo()
    -- Server info
    local cnt = #Players:GetPlayers()
    local jobId = game.JobId ~= "" and game.JobId or "N/A"
    local pos = getLocalPos()
    local posStr = pos and string.format("%.0f, %.0f, %.0f", pos.X, pos.Y, pos.Z) or "N/A"
    infoParagraph:Set({
        Title = "Server Info",
        Content = string.format("👥 Người chơi: %d\n🆔 Job ID: %s\n📍 Vị trí: %s", cnt, jobId, posStr)
    })

    -- Player info
    local level = "?"
    local berries = "?"
    local pOk = pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Level")   then level   = ls.Level.Value end
            if ls:FindFirstChild("Beli")    then berries = ls.Beli.Value end
            if ls:FindFirstChild("Money")   then berries = ls.Money.Value end
        end
    end)
    local teamName = "?"
    if LocalPlayer.Team then teamName = LocalPlayer.Team.Name end
    playerInfo:Set({
        Title = "Bạn",
        Content = string.format("📛 Tên: %s\n⚔️ Team: %s\n⭐ Level: %s\n💰 Beli: %s",
            LocalPlayer.Name, teamName, tostring(level), tostring(berries))
    })

    -- Fruit list
    local fruits = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name == "Handle" then
            local parent = obj.Parent
            if parent and parent:IsA("Tool") and parent.Name:lower():find("fruit") then
                table.insert(fruits, parent.Name)
            end
        end
    end
    if #fruits > 0 then
        fruitList:Set({
            Title = "Fruit Đang Spawn (" .. #fruits .. ")",
            Content = table.concat(fruits, "\n")
        })
    else
        fruitList:Set({Title = "Fruit Đang Spawn (0)", Content = "Không có fruit nào trên server"})
    end
end

InfoTab:CreateButton({
    Name = "🔄 Cập Nhật Ngay",
    Callback = updateInfo
})

-- ============ TAB CÀI ĐẶT ============
SettingTab:CreateSection("Menu")

SettingTab:CreateToggle({
    Name = "Tự Động Cập Nhật Info (3s)",
    CurrentValue = true,
    Flag = "AutoRefresh",
    Callback = function(v) Toggles.autoRefresh = v end
})

SettingTab:CreateButton({
    Name = "🗑️ Xóa Toàn Bộ ESP",
    Callback = clearAllESP
})

SettingTab:CreateParagraph({
    Title = "Ducios v2",
    Content = "Menu theo dõi Blox Fruits.\nTác giả: dmmmmsy\nChỉ dùng cho mục đích học tập."
})

-- ============ VÒNG LẶP CẬP NHẬT ESP ============
local scanCooldown = 0
RunService.Heartbeat:Connect(function(dt)
    scanCooldown = scanCooldown + dt
    if scanCooldown < 0.5 then return end
    scanCooldown = 0

    local localPos = getLocalPos()

    -- ============ FRUIT ESP ============
    if Toggles.fruitESP then
        local seen = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name == "Handle" then
                local parent = obj.Parent
                if parent and parent:IsA("Tool") and parent.Name:lower():find("fruit") then
                    if localPos then
                        local dist = (localPos - obj.Position).Magnitude
                        if dist <= Toggles.fruitDist then
                            seen[obj] = true
                            makeESP(obj, string.format("🍎 %s [%dm]", parent.Name, math.floor(dist)),
                                Color3.fromRGB(255, 200, 50), "fruit")
                        end
                    end
                end
            end
        end
        -- Xóa ESP không còn trong tầm
        for inst, _ in pairs(ESP.fruit) do
            if not seen[inst] or not inst.Parent then
                if ESP.fruit[inst] then ESP.fruit[inst]:Destroy() end
                ESP.fruit[inst] = nil
            end
        end
    end

    -- ============ CHEST ESP ============
    if Toggles.chestESP then
        local seen = {}
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                local n = obj.Name:lower()
                if n:find("chest") or n:find("container") or n:find("barrel") then
                    if localPos then
                        local dist = (localPos - obj.Position).Magnitude
                        if dist <= Toggles.chestDist then
                            seen[obj] = true
                            makeESP(obj, string.format("📦 %s [%dm]", obj.Name, math.floor(dist)),
                                Color3.fromRGB(100, 255, 100), "chest")
                        end
                    end
                end
            end
        end
        for inst, _ in pairs(ESP.chest) do
            if not seen[inst] or not inst.Parent then
                if ESP.chest[inst] then ESP.chest[inst]:Destroy() end
                ESP.chest[inst] = nil
            end
        end
    end

    -- ============ PLAYER ESP ============
    if Toggles.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and localPos then
                    local dist = (localPos - hrp.Position).Magnitude
                    if dist <= Toggles.playerDist then
                        local txt = string.format("👤 %s [%dm]", plr.Name, math.floor(dist))
                        if Toggles.showHealth and hum then
                            txt = string.format("👤 %s [%dm] ❤️%d", plr.Name, math.floor(dist), math.floor(hum.Health))
                        end
                        makeESP(hrp, txt, Color3.fromRGB(255, 120, 120), "player")
                    else
                        if ESP.player[hrp] then ESP.player[hrp]:Destroy() end
                        ESP.player[hrp] = nil
                    end
                end
            end
        end
        -- Dọn player đã out
        for inst, _ in pairs(ESP.player) do
            if not inst.Parent then
                if ESP.player[inst] then ESP.player[inst]:Destroy() end
                ESP.player[inst] = nil
            end
        end
    end

    -- ============ NPC ESP ============
    if Toggles.npcESP then
        local seen = {}
        for _, npc in ipairs(Workspace:GetDescendants()) do
            if npc:IsA("Model") and npc:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(npc) then
                local hrp = npc:FindFirstChild("HumanoidRootPart")
                if hrp and localPos then
                    local dist = (localPos - hrp.Position).Magnitude
                    if dist <= Toggles.fruitDist then
                        seen[hrp] = true
                        makeESP(hrp, string.format("🤖 %s [%dm]", npc.Name, math.floor(dist)),
                            Color3.fromRGB(200, 100, 255), "npc")
                    end
                end
            end
        end
        for inst, _ in pairs(ESP.npc) do
            if not seen[inst] or not inst.Parent then
                if ESP.npc[inst] then ESP.npc[inst]:Destroy() end
                ESP.npc[inst] = nil
            end
        end
    end
end)

-- ============ CẬP NHẬT INFO TỰ ĐỘNG ============
task.spawn(function()
    while true do
        if Toggles.autoRefresh then
            pcall(updateInfo)
        end
        task.wait(3)
    end
end)

-- Cập nhật lần đầu
pcall(updateInfo)

print("[Ducios] ✅ Menu v2 đã load thành công!")

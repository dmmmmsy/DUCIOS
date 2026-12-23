-- ============================================
-- Ducios - Blox Fruits Utility Menu
-- Cách dùng: up file này lên GitHub raw, rồi chạy:
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/USER/REPO/main/Ducios.lua"))()
-- ============================================

local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/shlexware/Rayfield/main/source'))()
if not Rayfield then
    warn("[Ducios] Không thể tải Rayfield UI")
    return
end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace  = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Ducios",
    LoadingTitle = "Ducios",
    LoadingSubtitle = "Blox Fruits Utility",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "Ducios",
        FileName = "DuciosConfig"
    },
    KeySystem = false
})

local TrackTab = Window:CreateTab("Theo Dõi", 4483362458)
local InfoTab  = Window:CreateTab("Thông Tin", 4483362458)

-- ============================================
-- HỆ THỐNG ESP
-- ============================================
local ESP = { fruit = {}, chest = {}, player = {} }

local function addESP(category, instance, text, color)
    if not instance or not instance:IsA("BasePart") then return end
    if ESP[category][instance] then return end

    local gui = Instance.new("BillboardGui")
    gui.Name = "DuciosESP_" .. category
    gui.Adornee = instance
    gui.Size = UDim2.new(0, 150, 0, 28)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = instance

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = gui

    ESP[category][instance] = gui
end

local function clearESP(category)
    for inst, gui in pairs(ESP[category]) do
        if gui and gui.Parent then gui:Destroy() end
    end
    table.clear(ESP[category])
end

local function clearAllESP()
    clearESP("fruit")
    clearESP("chest")
    clearESP("player")
end

-- ============================================
-- TOGGLE: FRUIT ESP
-- ============================================
local fruitESPOn = false
TrackTab:CreateToggle({
    Name = "🍎 Fruit ESP",
    CurrentValue = false,
    Flag = "FruitESP",
    Callback = function(value)
        fruitESPOn = value
        if not value then clearESP("fruit") end
    end
})

-- ============================================
-- TOGGLE: CHEST ESP
-- ============================================
local chestESPOn = false
TrackTab:CreateToggle({
    Name = "📦 Chest ESP",
    CurrentValue = false,
    Flag = "ChestESP",
    Callback = function(value)
        chestESPOn = value
        if not value then clearESP("chest") end
    end
})

-- ============================================
-- TOGGLE: PLAYER ESP
-- ============================================
local playerESPOn = false
TrackTab:CreateToggle({
    Name = "👤 Player ESP (kèm khoảng cách)",
    CurrentValue = false,
    Flag = "PlayerESP",
    Callback = function(value)
        playerESPOn = value
        if not value then clearESP("player") end
    end
})

-- ============================================
-- VÒNG LẶP CẬP NHẬT
-- ============================================
RunService.Heartbeat:Connect(function()
    -- Fruit ESP
    if fruitESPOn then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name == "Handle" then
                local parent = obj.Parent
                if parent and parent:IsA("Tool") and parent.Name:lower():find("fruit") then
                    addESP("fruit", obj, "🍎 " .. parent.Name, Color3.fromRGB(255, 200, 50))
                end
            end
        end
    end

    -- Chest ESP
    if chestESPOn then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name:lower():find("chest") or obj.Name:lower():find("container")) then
                addESP("chest", obj, "📦 " .. obj.Name, Color3.fromRGB(100, 255, 100))
            end
        end
    end

    -- Player ESP
    if playerESPOn then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local dist = 0
                    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        dist = (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude
                    end
                    addESP("player", hrp,
                        string.format("👤 %s [%dm]", plr.Name, math.floor(dist)),
                        Color3.fromRGB(255, 120, 120))
                end
            end
        end
    end
end)

-- ============================================
-- TAB THÔNG TIN
-- ============================================
local serverInfo = InfoTab:CreateParagraph({
    Title = "Server Info",
    Content = "Đang tải..."
})

local function updateServerInfo()
    local playerCount = #Players:GetPlayers()
    local jobId = game.JobId ~= "" and game.JobId or "N/A"
    local posStr = "N/A"
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local p = LocalPlayer.Character.HumanoidRootPart.Position
        posStr = string.format("%.0f, %.0f, %.0f", p.X, p.Y, p.Z)
    end
    serverInfo:Set({
        Title = "Server Info",
        Content = string.format("👥 Người chơi: %d\n🆔 Job ID: %s\n📍 Vị trí: %s",
            playerCount, jobId, posStr)
    })
end

InfoTab:CreateButton({
    Name = "🔄 Cập Nhật Server Info",
    Callback = updateServerInfo
})

InfoTab:CreateButton({
    Name = "🧹 Xóa Toàn Bộ ESP",
    Callback = clearAllESP
})

-- Tự cập nhật mỗi 2 giây
task.spawn(function()
    while true do
        updateServerInfo()
        task.wait(2)
    end
end)

updateServerInfo()
print("[Ducios] Menu đã load thành công!")

--[[
============================================================
  DUCIOS v4 - Fluent UI
  - Giao diện hiện đại kiểu hub YouTube
  - Phím tắt: RightShift để ẩn/hiện menu
  - Nút tròn "D" nổi, kéo được, click để toggle menu
  - PvP: Auto Attack, Auto Skill, Anti AFK
  - Auto Farm: Fast Walk, Auto Collect, Auto Respawn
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

-- ============ TẢI FLUENT ============
local Fluent
local ok, err = pcall(function()
    Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()
end)
if not ok or not Fluent then
    warn("[Ducios] Không tải được Fluent: " .. tostring(err))
    return
end

-- Ghi nhớ ScreenGui hiện có (để nhận diện GUI của Fluent sau)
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

-- ============ TẠO CỬA SỔ ============
local Window = Fluent:CreateWindow({
    Title       = "Ducios",
    SubTitle    = "v4 · Blox Fruits Utility",
    TabWidth    = 160,
    Size        = UDim2.fromOffset(580, 460),
    Acrylic     = true,
    Theme       = "Dark",
    MinimizeKey = Enum.KeyCode.RightShift
})

-- ============ TABS ============
local Tabs = {
    Track  = Window:AddTab({ Title = "Theo Dõi",  Icon = "eye"      }),
    PvP    = Window:AddTab({ Title = "PvP",       Icon = "zap"      }),
    Farm   = Window:AddTab({ Title = "Auto Farm", Icon = "leaf"     }),
    Visual = Window:AddTab({ Title = "Hiển Thị",  Icon = "sun"      }),
    Info   = Window:AddTab({ Title = "Thông Tin", Icon = "info"     }),
    Set    = Window:AddTab({ Title = "Cài Đặt",   Icon = "settings" })
}
Fluent:SelectTab(Tabs.Track)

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
    fullBright=false,
    autoRefresh=true
}

-- ============ ESP CORE ============
local ESP = { fruit={}, chest={}, player={}, npc={} }

local function makeESP(inst, txt, color, cat)
    if not inst or not inst:IsA("BasePart") then return end
    if ESP[cat][inst] then return end
    local g = Instance.new("BillboardGui")
    g.Name = "Ducios_"..cat
    g.Adornee = inst
    g.Size = UDim2.new(0, 170, 0, 30)
    g.StudsOffset = Vector3.new(0, 3, 0)
    g.AlwaysOnTop = true
    g.MaxDistance = 2000
    g.Parent = inst
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = txt
    l.TextColor3 = color
    l.TextStrokeTransparency = 0
    l.TextScaled = true
    l.Font = Enum.Font.GothamBold
    l.Parent = g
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
Tabs.Track:AddSection("🍎 Trái Cây")
Tabs.Track:AddToggle("FruitESP", {
    Title = "Fruit ESP", Default = false,
    Callback = function(v) T.fruitESP = v; if not v then clearESP("fruit") end end
})
Tabs.Track:AddSlider("FruitDist", {
    Title = "Tầm Fruit", Default = 500, Min = 100, Max = 2000, Rounding = 0,
    Callback = function(v) T.fruitDist = v end
})

Tabs.Track:AddSection("📦 Rương")
Tabs.Track:AddToggle("ChestESP", {
    Title = "Chest ESP", Default = false,
    Callback = function(v) T.chestESP = v; if not v then clearESP("chest") end end
})
Tabs.Track:AddSlider("ChestDist", {
    Title = "Tầm Chest", Default = 500, Min = 100, Max = 2000, Rounding = 0,
    Callback = function(v) T.chestDist = v end
})

Tabs.Track:AddSection("👤 Người Chơi")
Tabs.Track:AddToggle("PlayerESP", {
    Title = "Player ESP", Default = false,
    Callback = function(v) T.playerESP = v; if not v then clearESP("player") end end
})
Tabs.Track:AddSlider("PlayerDist", {
    Title = "Tầm Player", Default = 1000, Min = 100, Max = 3000, Rounding = 0,
    Callback = function(v) T.playerDist = v end
})
Tabs.Track:AddToggle("ShowHP", {
    Title = "Hiện HP", Default = true,
    Callback = function(v) T.showHealth = v end
})

Tabs.Track:AddSection("🤖 NPC")
Tabs.Track:AddToggle("NpcESP", {
    Title = "NPC ESP", Default = false,
    Callback = function(v) T.npcESP = v; if not v then clearESP("npc") end end
})
Tabs.Track:AddSlider("NpcDist", {
    Title = "Tầm NPC", Default = 500, Min = 100, Max = 2000, Rounding = 0,
    Callback = function(v) T.npcDist = v end
})

Tabs.Track:AddButton({
    Title = "🧹 Xóa Tất Cả ESP",
    Callback = clearAllESP
})

-- ============ TAB PVP ============
Tabs.PvP:AddSection("⚔️ Tấn Công")
Tabs.PvP:AddToggle("AutoAttack", {
    Title = "Auto Attack (click liên tục)", Default = false,
    Callback = function(v) T.autoAttack = v end
})
Tabs.PvP:AddSlider("AutoAttackRate", {
    Title = "Tốc độ click",
    Description = "Số lần click mỗi giây",
    Default = 10, Min = 1, Max = 20, Rounding = 0,
    Callback = function(v) T.autoAttackRate = v end
})

Tabs.PvP:AddSection("🔥 Auto Skill")
Tabs.PvP:AddToggle("SkillZ", { Title = "Auto Z", Default = false, Callback = function(v) T.skillZ = v end })
Tabs.PvP:AddToggle("SkillX", { Title = "Auto X", Default = false, Callback = function(v) T.skillX = v end })
Tabs.PvP:AddToggle("SkillC", { Title = "Auto C", Default = false, Callback = function(v) T.skillC = v end })
Tabs.PvP:AddToggle("SkillV", { Title = "Auto V", Default = false, Callback = function(v) T.skillV = v end })

Tabs.PvP:AddSection("🛡️ Khác")
Tabs.PvP:AddToggle("AntiAFK", {
    Title = "Anti AFK", Default = false,
    Callback = function(v) T.antiAFK = v end
})

-- ============ TAB AUTO FARM ============
Tabs.Farm:AddSection("🌾 Farm")
Tabs.Farm:AddToggle("FarmAttack", {
    Title = "Auto Attack", Default = false,
    Callback = function(v) T.autoAttack = v end
})
Tabs.Farm:AddToggle("AutoRespawn", {
    Title = "Auto Respawn", Default = false,
    Callback = function(v) T.autoRespawn = v end
})

Tabs.Farm:AddSection("🏃 Di Chuyển")
Tabs.Farm:AddToggle("FastWalk", {
    Title = "Fast Walk", Default = false,
    Callback = function(v)
        T.fastWalk = v
        local c = LocalPlayer.Character
        if c then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = v and T.walkSpeed or 16 end
        end
    end
})
Tabs.Farm:AddSlider("WalkSpeed", {
    Title = "Tốc độ chạy", Default = 16, Min = 16, Max = 200, Rounding = 0,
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

Tabs.Farm:AddSection("🍏 Thu Thập")
Tabs.Farm:AddToggle("AutoCollect", {
    Title = "Auto Collect Fruit",
    Description = "Teleport tới fruit gần nhất",
    Default = false,
    Callback = function(v) T.autoCollect = v end
})
Tabs.Farm:AddSlider("CollectRange", {
    Title = "Tầm thu thập", Default = 150, Min = 50, Max = 1000, Rounding = 0,
    Callback = function(v) T.collectRange = v end
})

-- ============ TAB HIỂN THỊ ============
Tabs.Visual:AddSection("☀️ Ánh Sáng")
Tabs.Visual:AddToggle("FullBright", {
    Title = "Full Bright", Default = false,
    Callback = function(v)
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
    end
})
Tabs.Visual:AddButton({
    Title = "🌙 Đêm",
    Callback = function()
        Lighting.ClockTime = 0
        Lighting.Ambient = Color3.fromRGB(30,30,30)
    end
})
Tabs.Visual:AddButton({
    Title = "☀️ Ngày",
    Callback = function()
        Lighting.ClockTime = 12
        Lighting.Ambient = Color3.fromRGB(140,140,140)
    end
})

Tabs.Visual:AddSection("🌫️ Sương Mù")
Tabs.Visual:AddToggle("NoFog", {
    Title = "Xóa Sương Mù", Default = false,
    Callback = function(v)
        if v then
            Lighting.FogStart = 100000; Lighting.FogEnd = 100000
        else
            Lighting.FogStart = 0; Lighting.FogEnd = 1000
        end
    end
})

-- ============ TAB THÔNG TIN ============
local infoP  = Tabs.Info:AddParagraph({ Title = "Server",  Content = "Đang tải..." })
local meP    = Tabs.Info:AddParagraph({ Title = "Bạn",     Content = "Đang tải..." })
local fruitP = Tabs.Info:AddParagraph({ Title = "Fruit",   Content = "Đang quét..." })

local function updateInfo()
    local cnt = #Players:GetPlayers()
    local pos = getLocalPos()
    local posStr = pos and string.format("%.0f,%.0f,%.0f", pos.X, pos.Y, pos.Z) or "N/A"
    infoP:SetTitle("Server")
    infoP:SetDesc(string.format("👥 %d người\n🆔 %s\n📍 %s",
        cnt, game.JobId ~= "" and game.JobId or "N/A", posStr))

    local lvl, beli = "?", "?"
    pcall(function()
        local ls = LocalPlayer:FindFirstChild("leaderstats")
        if ls then
            if ls:FindFirstChild("Level") then lvl  = ls.Level.Value end
            if ls:FindFirstChild("Beli")  then beli = ls.Beli.Value  end
            if ls:FindFirstChild("Money") then beli = ls.Money.Value end
        end
    end)
    meP:SetTitle("Bạn")
    meP:SetDesc(string.format("📛 %s\n⭐ Lv %s\n💰 %s",
        LocalPlayer.Name, tostring(lvl), tostring(beli)))

    local fruits = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("BasePart") and o.Name == "Handle" and o.Parent
           and o.Parent:IsA("Tool") and o.Parent.Name:lower():find("fruit") then
            table.insert(fruits, o.Parent.Name)
        end
    end
    fruitP:SetTitle("Fruit ("..#fruits..")")
    fruitP:SetDesc(#fruits > 0 and table.concat(fruits, "\n") or "Không có")
end

Tabs.Info:AddButton({
    Title = "🔄 Cập Nhật",
    Callback = function() pcall(updateInfo) end
})

-- ============ TAB CÀI ĐẶT ============
Tabs.Set:AddSection("Menu")
Tabs.Set:AddToggle("AutoRefresh", {
    Title = "Auto refresh info (3s)", Default = true,
    Callback = function(v) T.autoRefresh = v end
})
Tabs.Set:AddButton({
    Title = "🗑️ Xóa Toàn Bộ ESP",
    Callback = clearAllESP
})

Tabs.Set:AddSection("Phím Tắt")
Tabs.Set:AddParagraph({
    Title = "RightShift",
    Content = "Bấm RightShift để ẩn/hiện menu.\nHoặc bấm nút tròn 'D' trên màn hình."
})
Tabs.Set:AddParagraph({
    Title = "Ducios v4",
    Content = "Fluent UI · Tác giả: dmmmmsy\nChỉ dùng cho mục đích học tập."
})

-- ============ NÚT CHẤM TRÒN NỔI ============
local floatGui = Instance.new("ScreenGui")
floatGui.Name = "DuciosFloat"
floatGui.ResetOnSpawn = false
floatGui.DisplayOrder = 999999
floatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
floatGui.Parent = PlayerGui

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "ToggleBtn"
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(0, 20, 0.5, -27)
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
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Transparency = 0.3
stroke.Parent = floatBtn

-- Tìm ScreenGui của Fluent
local fluentGui
local function findFluentGui()
    if CoreGui then
        local okC, kids = pcall(function() return CoreGui:GetChildren() end)
        if okC and kids then
            for _, g in ipairs(kids) do
                if g:IsA("ScreenGui") then
                    local n = g.Name:lower()
                    if n:find("fluent") or n:find("dawid") then
                        return g
                    end
                end
            end
        end
    end
    for _, g in ipairs(PlayerGui:GetChildren()) do
        if g:IsA("ScreenGui") and not existing[g] and g ~= floatGui then
            return g
        end
    end
end

task.spawn(function()
    for i = 1, 30 do
        task.wait(0.2)
        fluentGui = findFluentGui()
        if fluentGui then return end
    end
end)

-- Kéo nút tròn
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

-- Click để toggle
floatBtn.MouseButton1Click:Connect(function()
    if not fluentGui or not fluentGui.Parent then
        fluentGui = findFluentGui()
    end
    if fluentGui then
        fluentGui.Enabled = not fluentGui.Enabled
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
                            nearestD = d
                            nearest = o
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

    -- FRUIT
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

print("[Ducios] ✅ v4 loaded! RightShift hoặc nút 'D' để ẩn/hiện menu.")

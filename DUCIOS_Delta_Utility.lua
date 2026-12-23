--[[
DUCIOS Utility Menu
UI-only utility demo for Roblox client environments.
No Auto Farm, Auto PvP, teleport, remote calls, or gameplay manipulation.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
if not player then
    warn("[DUCIOS] LocalPlayer not found.")
    return
end

-- Remove an older copy
local guiName = "DUCIOS_Utility"
local parentGui
pcall(function()
    if typeof(gethui) == "function" then
        parentGui = gethui()
    end
end)
parentGui = parentGui or game:GetService("CoreGui")

pcall(function()
    local old = parentGui:FindFirstChild(guiName)
    if old then old:Destroy() end
end)

local C = {
    bg = Color3.fromRGB(17, 15, 27),
    panel = Color3.fromRGB(27, 23, 42),
    panel2 = Color3.fromRGB(37, 31, 56),
    purple = Color3.fromRGB(167, 102, 255),
    pink = Color3.fromRGB(235, 105, 210),
    white = Color3.fromRGB(245, 241, 255),
    muted = Color3.fromRGB(163, 153, 183),
    green = Color3.fromRGB(91, 220, 157),
    red = Color3.fromRGB(255, 105, 125)
}

local gui = Instance.new("ScreenGui")
gui.Name = guiName
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parentGui

local function corner(obj, radius)
    local x = Instance.new("UICorner")
    x.CornerRadius = UDim.new(0, radius or 10)
    x.Parent = obj
end

local function stroke(obj, color, thickness, transparency)
    local x = Instance.new("UIStroke")
    x.Color = color or C.purple
    x.Thickness = thickness or 1
    x.Transparency = transparency or 0.25
    x.Parent = obj
end

local function label(parent, text, size, color, font)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Text = text
    x.TextSize = size or 13
    x.TextColor3 = color or C.white
    x.Font = font or Enum.Font.Gotham
    x.TextXAlignment = Enum.TextXAlignment.Left
    x.TextYAlignment = Enum.TextYAlignment.Center
    x.Parent = parent
    return x
end

local function button(parent, text, height)
    local b = Instance.new("TextButton")
    b.AutoButtonColor = false
    b.Text = text
    b.TextSize = 13
    b.Font = Enum.Font.GothamSemibold
    b.TextColor3 = C.white
    b.BackgroundColor3 = C.panel2
    b.Size = UDim2.new(1, 0, 0, height or 38)
    b.Parent = parent
    corner(b, 9)
    stroke(b, C.purple, 1, 0.68)
    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(54, 42, 78)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = C.panel2}):Play()
    end)
    return b
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(370, 440)
main.Position = UDim2.new(0.5, -185, 0.5, -220)
main.BackgroundColor3 = C.bg
main.Parent = gui
corner(main, 15)
stroke(main, C.purple, 1.5, 0.12)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundColor3 = C.panel
top.Parent = main
corner(top, 15)

local title = label(top, "DUCIOS", 20, C.white, Enum.Font.GothamBlack)
title.Position = UDim2.fromOffset(16, 5)
title.Size = UDim2.new(0.6, 0, 0, 27)

local subtitle = label(top, "UTILITY  •  CLIENT MENU", 9, C.muted, Enum.Font.GothamBold)
subtitle.Position = UDim2.fromOffset(17, 32)
subtitle.Size = UDim2.new(0.7, 0, 0, 15)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -42, 0, 14)
close.Text = "×"
close.TextSize = 22
close.Font = Enum.Font.Gotham
close.TextColor3 = C.white
close.BackgroundColor3 = Color3.fromRGB(75, 39, 65)
close.Parent = top
corner(close, 9)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 30)
minimize.Position = UDim2.new(1, -78, 0, 14)
minimize.Text = "—"
minimize.TextSize = 17
minimize.Font = Enum.Font.GothamBold
minimize.TextColor3 = C.white
minimize.BackgroundColor3 = C.panel2
minimize.Parent = top
corner(minimize, 9)

-- Horizontal island, remains available when the main window is hidden
local island = Instance.new("TextButton")
island.Name = "DynamicIsland"
island.Size = UDim2.fromOffset(190, 34)
island.Position = UDim2.new(0.5, -95, 0, 12)
island.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
island.Text = "◆  DUCIOS  •  TAP TO OPEN"
island.TextColor3 = C.white
island.TextSize = 10
island.Font = Enum.Font.GothamBold
island.Visible = false
island.Parent = gui
corner(island, 18)
stroke(island, C.purple, 1, 0.2)

local nav = Instance.new("Frame")
nav.Position = UDim2.fromOffset(12, 68)
nav.Size = UDim2.new(1, -24, 0, 34)
nav.BackgroundTransparency = 1
nav.Parent = main

local navLayout = Instance.new("UIListLayout")
navLayout.FillDirection = Enum.FillDirection.Horizontal
navLayout.Padding = UDim.new(0, 6)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = nav

local body = Instance.new("ScrollingFrame")
body.Position = UDim2.fromOffset(12, 110)
body.Size = UDim2.new(1, -24, 1, -122)
body.BackgroundColor3 = C.panel
body.BorderSizePixel = 0
body.ScrollBarThickness = 3
body.ScrollBarImageColor3 = C.purple
body.CanvasSize = UDim2.new()
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.Parent = main
corner(body, 11)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = body

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = body

local function clearBody()
    for _, child in ipairs(body:GetChildren()) do
        if child ~= padding and child ~= layout then child:Destroy() end
    end
end

local function section(text)
    local t = label(body, text, 12, C.pink, Enum.Font.GothamBold)
    t.Size = UDim2.new(1, 0, 0, 23)
    return t
end

local function infoCard(caption, initial)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 54)
    card.BackgroundColor3 = C.panel2
    card.Parent = body
    corner(card, 9)
    local a = label(card, caption, 10, C.muted, Enum.Font.GothamBold)
    a.Position = UDim2.fromOffset(11, 5)
    a.Size = UDim2.new(1, -22, 0, 16)
    local v = label(card, initial or "--", 16, C.white, Enum.Font.GothamBold)
    v.Position = UDim2.fromOffset(11, 22)
    v.Size = UDim2.new(1, -22, 0, 24)
    return v
end

local function showHome()
    clearBody()
    section("TỔNG QUAN")
    local level = infoCard("LEVEL", "Đang đọc...")
    local health = infoCard("MÁU NHÂN VẬT", "--")
    local pos = infoCard("VỊ TRÍ", "--")
    local fps = infoCard("FPS HIỆN TẠI", "--")
    local note = label(body, "DUCIOS chỉ cung cấp tiện ích hiển thị. Không tự động chơi hoặc thay đổi cơ chế game.", 11, C.muted)
    note.Size = UDim2.new(1, 0, 0, 42)
    note.TextWrapped = true
    local conn
    conn = RunService.RenderStepped:Connect(function(dt)
        if not gui.Parent then conn:Disconnect() return end
        local ls = player:FindFirstChild("leaderstats")
        local lv = ls and ls:FindFirstChild("Level")
        level.Text = lv and tostring(lv.Value) or "Không có leaderstats.Level"
        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        health.Text = hum and (math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)) or "Chưa tải nhân vật"
        pos.Text = root and string.format("%.0f, %.0f, %.0f", root.Position.X, root.Position.Y, root.Position.Z) or "--"
        fps.Text = dt > 0 and tostring(math.floor(1 / dt + 0.5)) or "--"
    end)
end

local function showUtility()
    clearBody()
    section("TIỆN ÍCH")
    local status = label(body, "Trạng thái: Sẵn sàng", 11, C.green)
    status.Size = UDim2.new(1, 0, 0, 22)
    local refresh = button(body, "↻  Làm mới thông tin", 38)
    refresh.MouseButton1Click:Connect(function()
        status.Text = "Trạng thái: Đã làm mới"
        status.TextColor3 = C.green
    end)
    local copyName = button(body, "▣  Sao chép tên người chơi", 38)
    copyName.MouseButton1Click:Connect(function()
        local ok = false
        pcall(function()
            if typeof(setclipboard) == "function" then
                setclipboard(player.Name)
                ok = true
            end
        end)
        status.Text = ok and "Đã sao chép tên người chơi" or ("Tên: " .. player.Name)
        status.TextColor3 = ok and C.green or C.muted
    end)
    local rejoinInfo = label(body, "Tên: " .. player.Name .. "\nUserId: " .. tostring(player.UserId), 11, C.muted)
    rejoinInfo.Size = UDim2.new(1, 0, 0, 42)
    rejoinInfo.TextYAlignment = Enum.TextYAlignment.Top
end

local function showSettings()
    clearBody()
    section("CÀI ĐẶT GIAO DIỆN")
    local accent = button(body, "Đổi màu nhấn: Tím / Hồng", 38)
    accent.MouseButton1Click:Connect(function()
        local nextColor = (C.purple == Color3.fromRGB(167, 102, 255))
            and Color3.fromRGB(255, 105, 190) or Color3.fromRGB(167, 102, 255)
        C.purple = nextColor
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("UIStroke") then obj.Color = nextColor end
            if obj:IsA("TextButton") and obj.Name == "DynamicIsland" then
                obj.TextColor3 = C.white
            end
        end
    end)
    local info = label(body, "Kéo thanh tiêu đề để di chuyển menu.\nNút — thu nhỏ; chạm Dynamic Island để mở lại.\nNút × đóng giao diện.", 11, C.muted)
    info.Size = UDim2.new(1, 0, 0, 58)
    info.TextWrapped = true
end

local pages = {
    {name = "Home", title = "Trang chủ", draw = showHome},
    {name = "Tools", title = "Tiện ích", draw = showUtility},
    {name = "Settings", title = "Cài đặt", draw = showSettings}
}

for i, page in ipairs(pages) do
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0, 108, 1, 0)
    tab.BackgroundColor3 = i == 1 and C.purple or C.panel2
    tab.Text = page.title
    tab.TextColor3 = C.white
    tab.TextSize = 11
    tab.Font = Enum.Font.GothamBold
    tab.Parent = nav
    corner(tab, 8)
    tab.MouseButton1Click:Connect(function()
        for _, item in ipairs(nav:GetChildren()) do
            if item:IsA("TextButton") then item.BackgroundColor3 = C.panel2 end
        end
        tab.BackgroundColor3 = C.purple
        page.draw()
    end)
end

local function makeDraggable(handle, target)
    local dragging, dragInput, startPos, startInput
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

makeDraggable(top, main)
makeDraggable(island, island)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    island.Visible = true
end)
island.MouseButton1Click:Connect(function()
    main.Visible = true
    island.Visible = false
end)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

showHome()
print("[DUCIOS] Utility menu loaded.")

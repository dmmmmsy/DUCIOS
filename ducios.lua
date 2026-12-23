
--==================================================
-- DUCIOS V11 | MOBILE EDITION
-- Vietnamese UI | Black Purple Neon
-- Roblox Studio LocalScript
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local old = PlayerGui:FindFirstChild("DUCIOS_V11")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(13, 12, 20),
    Panel = Color3.fromRGB(22, 19, 33),
    Secondary = Color3.fromRGB(32, 27, 48),
    Purple = Color3.fromRGB(151, 75, 255),
    LightPurple = Color3.fromRGB(190, 130, 255),
    White = Color3.fromRGB(245, 240, 255),
    Gray = Color3.fromRGB(155, 145, 170),
    Green = Color3.fromRGB(65, 220, 145),
    Red = Color3.fromRGB(255, 90, 110)
}

local GUI = Instance.new("ScreenGui")
GUI.Name = "DUCIOS_V11"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.Parent = PlayerGui

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Corner(obj, radius)
    New("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, obj)
end

local function Stroke(obj, color, thickness)
    New("UIStroke", {
        Color = color or Theme.Purple,
        Thickness = thickness or 1,
        Transparency = 0.25
    }, obj)
end

local function Label(parent, text, size, position, color)
    return New("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or Theme.White,
        TextSize = size or 14,
        Font = Enum.Font.GothamMedium,
        Position = position or UDim2.new(),
        Size = UDim2.new(1, 0, 0, 25),
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

-- MAIN WINDOW
local Main = New("Frame", {
    Name = "Main",
    Size = UDim2.new(0, 560, 0, 365),
    Position = UDim2.new(0.5, -280, 0.5, -182),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, GUI)

Corner(Main, 15)
Stroke(Main, Theme.Purple, 1.5)

local Scale = New("UIScale", {
    Scale = UserInputService.TouchEnabled and 0.78 or 1
}, Main)

-- HEADER
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 15)

local Logo = New("Frame", {
    Size = UDim2.new(0, 38, 0, 38),
    Position = UDim2.new(0, 12, 0, 10),
    BackgroundColor3 = Theme.Purple
}, Header)

Corner(Logo, 11)

New("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    Text = "D",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 25,
    Font = Enum.Font.GothamBlack
}, Logo)

Label(Header, "DUCIOS", 20, UDim2.new(0, 60, 0, 7))
local Version = Label(
    Header,
    "ULTIMATE EDITION  •  V11.0",
    9,
    UDim2.new(0, 61, 0, 32),
    Theme.LightPurple
)

local Minimize = New("TextButton", {
    Size = UDim2.new(0, 34, 0, 32),
    Position = UDim2.new(1, -45, 0, 13),
    BackgroundColor3 = Theme.Secondary,
    Text = "—",
    TextColor3 = Theme.White,
    TextSize = 20,
    Font = Enum.Font.GothamBold
}, Header)
Corner(Minimize, 8)

-- LEFT SIDEBAR
local Sidebar = New("Frame", {
    Size = UDim2.new(0, 145, 1, -70),
    Position = UDim2.new(0, 10, 0, 65),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)
Corner(Sidebar, 12)

Label(Sidebar, "  MENU CHÍNH", 10, UDim2.new(0, 5, 0, 8), Theme.Gray)

local TabList = New("ScrollingFrame", {
    Position = UDim2.new(0, 7, 0, 35),
    Size = UDim2.new(1, -14, 1, -43),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Sidebar)

New("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, TabList)

-- RIGHT CONTENT
local Content = New("Frame", {
    Position = UDim2.new(0, 165, 0, 65),
    Size = UDim2.new(1, -175, 1, -75),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)
Corner(Content, 12)

local PageTitle = Label(
    Content,
    "TỔNG QUAN",
    17,
    UDim2.new(0, 15, 0, 12)
)

local PageSubtitle = Label(
    Content,
    "DUCIOS V11 • MOBILE INTERFACE",
    9,
    UDim2.new(0, 15, 0, 37),
    Theme.Gray
)

local PageArea = New("ScrollingFrame", {
    Position = UDim2.new(0, 12, 0, 65),
    Size = UDim2.new(1, -24, 1, -75),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Content)

New("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, PageArea)

-- FLOATING D BUTTON
local Floating = New("TextButton", {
    Name = "DUCIOS_Floating",
    Size = UDim2.new(0, 52, 0, 52),
    Position = UDim2.new(0, 20, 0.5, -26),
    BackgroundColor3 = Theme.Purple,
    Text = "D",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 27,
    Font = Enum.Font.GothamBlack,
    AutoButtonColor = false
}, GUI)
Corner(Floating, 50)
Stroke(Floating, Theme.LightPurple, 2)

-- DRAG SUPPORT
local function MakeDraggable(object, handle)
    local dragging = false
    local dragStart
    local startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = object.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            object.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Main, Header)
MakeDraggable(Floating, Floating)

-- UI COMPONENTS
local function ClearPage()
    for _, item in ipairs(PageArea:GetChildren()) do
        if not item:IsA("UIListLayout") then
            item:Destroy()
        end
    end
end

local function Section(text)
    local frame = New("Frame", {
        Size = UDim2.new(1, -2, 0, 32),
        BackgroundColor3 = Theme.Secondary
    }, PageArea)
    Corner(frame, 8)

    Label(frame, "  " .. text, 12, UDim2.new(0, 3, 0, 3), Theme.LightPurple)
end

local function InfoCard(title, description)
    local card = New("Frame", {
        Size = UDim2.new(1, -2, 0, 65),
        BackgroundColor3 = Theme.Secondary
    }, PageArea)
    Corner(card, 9)

    Label(card, title, 13, UDim2.new(0, 12, 0, 8))
    local desc = Label(
        card,
        description,
        10,
        UDim2.new(0, 12, 0, 32),
        Theme.Gray
    )
    desc.Size = UDim2.new(1, -20, 0, 25)
    desc.TextWrapped = true
end

local function Toggle(title, description, callback)
    local state = false

    local card = New("Frame", {
        Size = UDim2.new(1, -2, 0, 57),
        BackgroundColor3 = Theme.Secondary
    }, PageArea)
    Corner(card, 9)

    Label(card, title, 12, UDim2.new(0, 12, 0, 7))

    local sub = Label(
        card,
        description or "",
        9,
        UDim2.new(0, 12, 0, 30),
        Theme.Gray
    )
    sub.Size = UDim2.new(1, -90, 0, 18)

    local button = New("TextButton", {
        Size = UDim2.new(0, 48, 0, 25),
        Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = Theme.Background,
        Text = "OFF",
        TextColor3 = Theme.Gray,
        TextSize = 10,
        Font = Enum.Font.GothamBold
    }, card)
    Corner(button, 7)

    button.MouseButton1Click:Connect(function()
        state = not state

        button.Text = state and "ON" or "OFF"
        button.BackgroundColor3 = state and Theme.Purple or Theme.Background
        button.TextColor3 = state and Color3.new(1,1,1) or Theme.Gray

        if callback then
            callback(state)
        end
    end)

    return function()
        return state
    end
end

local function ActionButton(title, callback)
    local button = New("TextButton", {
        Size = UDim2.new(1, -2, 0, 42),
        BackgroundColor3 = Theme.Secondary,
        Text = title,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamBold
    }, PageArea)
    Corner(button, 9)
    Stroke(button, Theme.Purple, 1)

    button.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
end

-- PAGES
local Pages = {
    {
        name = "Tổng quan",
        icon = "⌂",
        description = "Thông tin hệ thống",
        build = function()
            Section("THÔNG TIN NGƯỜI CHƠI")

            InfoCard("Người chơi", Player.DisplayName)
            InfoCard("Tên tài khoản", "@" .. Player.Name)

            local levelCard = InfoCard("Cấp độ", "Đang tải...")
            local hpCard = InfoCard("Máu", "Đang tải...")

            local function UpdateStats()
                local leaderstats = Player:FindFirstChild("leaderstats")
                local level = leaderstats and leaderstats:FindFirstChild("Level")

                if level then
                    for _, child in ipairs(levelCard:GetChildren()) do
                        if child:IsA("TextLabel") and child.Text == "Đang tải..." then
                            child.Text = "Level: " .. tostring(level.Value)
                        end
                    end
                end

                local character = Player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")

                if humanoid then
                    for _, child in ipairs(hpCard:GetChildren()) do
                        if child:IsA("TextLabel") and child.Text == "Đang tải..." then
                            child.Text = string.format(
                                "HP: %d / %d",
                                humanoid.Health,
                                humanoid.MaxHealth
                            )
                        end
                    end
                end
            end

            UpdateStats()
            Section("TRẠNG THÁI")
            InfoCard("Phiên bản", "DUCIOS V11.0")
            InfoCard("Nền tảng", UserInputService.TouchEnabled and "Mobile / Touch" or "PC")
        end
    },
    {
        name = "Auto Farm",
        icon = "⚔",
        description = "Công cụ mẫu",
        build = function()
            Section("AUTO FARM")
            InfoCard("Chế độ demo", "Các nút dưới đây chỉ minh họa giao diện.")
            Toggle("Auto Farm", "Công tắc giao diện mẫu")
            Toggle("Auto Quest", "Công tắc giao diện mẫu")
            Toggle("Auto Level", "Công tắc giao diện mẫu")
            Toggle("Auto Skill", "Công tắc giao diện mẫu")
        end
    },
    {
        name = "Combat",
        icon = "✦",
        description = "Thiết lập chiến đấu",
        build = function()
            Section("COMBAT SETTINGS")
            Toggle("Combat UI", "Bật / tắt trạng thái giao diện")
            Toggle("Hiển thị thanh máu", "Cài đặt hiển thị mẫu")
            Toggle("Hiển thị mục tiêu", "Cài đặt hiển thị mẫu")
        end
    },
    {
        name = "Mastery",
        icon = "★",
        description = "Quản lý kỹ năng",
        build = function()
            Section("MASTERY")
            Toggle("Sword Mastery UI", "Giao diện mẫu")
            Toggle("Fruit Mastery UI", "Giao diện mẫu")
            Toggle("Gun Mastery UI", "Giao diện mẫu")
        end
    },
    {
        name = "ESP",
        icon = "◎",
        description = "Hiển thị thông tin",
        build = function()
            Section("ESP SETTINGS")
            Toggle("Player ESP", "Trạng thái hiển thị mẫu")
            Toggle("NPC ESP", "Trạng thái hiển thị mẫu")
            Toggle("Chest ESP", "Trạng thái hiển thị mẫu")
        end
    },
    {
        name = "Teleport",
        icon = "➤",
        description = "Điều hướng",
        build = function()
            Section("WAYPOINT")
            InfoCard("Lưu ý", "Đây là giao diện mẫu. Không tự dịch chuyển nhân vật.")
            ActionButton("Lấy vị trí hiện tại", function()
                local character = Player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if root then
                    local p = root.Position
                    PageTitle.Text = string.format("VỊ TRÍ: %.1f, %.1f, %.1f", p.X, p.Y, p.Z)
                end
            end)
        end
    },
    {
        name = "Settings",
        icon = "⚙",
        description = "Cài đặt giao diện",
        build = function()
            Section("GIAO DIỆN")
            Toggle("Hiệu ứng neon", "Bật / tắt trạng thái mẫu")
            Toggle("Thông báo", "Bật / tắt trạng thái mẫu")

            ActionButton("Đóng menu", function()
                Main.Visible = false
            end)

            ActionButton("Đặt lại giao diện", function()
                Main.Position = UDim2.new(0.5, -280, 0.5, -182)
                Main.Visible = true
            end)
        end
    }
}

-- TAB SYSTEM
local function OpenPage(page)
    ClearPage()

    PageTitle.Text = string.upper(page.name)
    PageSubtitle.Text = page.description

    page.build()
    PageArea.CanvasPosition = Vector2.zero
end

for index, page in ipairs(Pages) do
    local tab = New("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = index == 1 and Theme.Purple or Theme.Secondary,
        Text = page.icon .. "   " .. page.name,
        TextColor3 = Theme.White,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = index
    }, TabList)

    Corner(tab, 8)

    tab.MouseButton1Click:Connect(function()
        for _, other in ipairs(TabList:GetChildren()) do
            if other:IsA("TextButton") then
                other.BackgroundColor3 = Theme.Secondary
            end
        end

        tab.BackgroundColor3 = Theme.Purple
        OpenPage(page)
    end)
end

-- COLLAPSE
local collapsed = false

Minimize.MouseButton1Click:Connect(function()
    collapsed = not collapsed

    if collapsed then
        Sidebar.Visible = false
        Content.Visible = false
        Main.Size = UDim2.new(0, 560, 0, 58)
        Minimize.Text = "+"
    else
        Sidebar.Visible = true
        Content.Visible = true
        Main.Size = UDim2.new(0, 560, 0, 365)
        Minimize.Text = "—"
    end
end)

Floating.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

-- FPS DISPLAY
local fps = 0
local frames = 0
local elapsed = 0

local FpsLabel = New("TextLabel", {
    Size = UDim2.new(0, 100, 0, 22),
    Position = UDim2.new(0, 15, 1, -35),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.15,
    Text = "FPS: --",
    TextColor3 = Theme.Green,
    TextSize = 11,
    Font = Enum.Font.GothamBold
}, GUI)
Corner(FpsLabel, 7)

RunService.RenderStepped:Connect(function(dt)
    frames += 1
    elapsed += dt

    if elapsed >= 1 then
        fps = math.floor(frames / elapsed)
        FpsLabel.Text = "FPS: " .. tostring(fps)

        frames = 0
        elapsed = 0
    end
end)

-- INITIALIZE
OpenPage(Pages[1])

print("DUCIOS V11 loaded successfully.")


--==================================================
-- DUCIOS HUB V1.0 | BLOX FRUITS
-- Vietnamese Edition | Roblox Studio
--==================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local GUI_NAME = "DUCIOS_HUB"

if PlayerGui:FindFirstChild(GUI_NAME) then
    PlayerGui[GUI_NAME]:Destroy()
end

local Theme = {
    Background = Color3.fromRGB(12, 11, 19),
    Panel = Color3.fromRGB(23, 20, 33),
    Panel2 = Color3.fromRGB(32, 27, 45),
    Purple = Color3.fromRGB(160, 105, 255),
    Purple2 = Color3.fromRGB(112, 68, 190),
    White = Color3.fromRGB(245, 240, 255),
    Gray = Color3.fromRGB(155, 148, 170),
    Green = Color3.fromRGB(75, 220, 145),
    Red = Color3.fromRGB(255, 90, 110)
}

local Config = {
    AutoFarm = false,
    AutoPvP = false,
    QuestTracker = true,
    BossTracker = true,
    FruitTracker = true,
    Notifications = true,
    DynamicIsland = true,
    Animations = true,
    ShowStats = true,
    DarkMode = true
}

local CurrentTab = "Trang chủ"
local Minimized = false

--==================================================
-- GUI ROOT
--==================================================

local Screen = Instance.new("ScreenGui")
Screen.Name = GUI_NAME
Screen.ResetOnSpawn = false
Screen.IgnoreGuiInset = false
Screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
Screen.Parent = PlayerGui

local function Corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 12)
    c.Parent = obj
    return c
end

local function Stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.Purple
    s.Thickness = thickness or 1
    s.Transparency = 0.35
    s.Parent = obj
    return s
end

local function New(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Tween(obj, props, duration)
    TweenService:Create(
        obj,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint),
        props
    ):Play()
end

--==================================================
-- NOTIFICATION
--==================================================

local function Notify(title, message)
    if not Config.Notifications then return end

    local box = New("Frame", {
        Size = UDim2.fromOffset(270, 75),
        Position = UDim2.new(1, 290, 0, 75),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 20
    }, Screen)

    Corner(box, 13)
    Stroke(box, Theme.Purple)

    New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 27),
        Position = UDim2.fromOffset(12, 7),
        BackgroundTransparency = 1,
        Text = "✦  " .. title,
        TextColor3 = Theme.Purple,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    New("TextLabel", {
        Size = UDim2.new(1, -20, 0, 27),
        Position = UDim2.fromOffset(12, 36),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Theme.White,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    Tween(box, {
        Position = UDim2.new(1, -285, 0, 75)
    }, 0.35)

    task.delay(3, function()
        if box.Parent then
            Tween(box, {
                Position = UDim2.new(1, 290, 0, 75)
            }, 0.3)
            task.wait(0.35)
            box:Destroy()
        end
    end)
end

--==================================================
-- DYNAMIC ISLAND
--==================================================

local Island = New("Frame", {
    Name = "DynamicIsland",
    Size = UDim2.fromOffset(230, 43),
    Position = UDim2.new(0.5, -115, 0, 12),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BorderSizePixel = 0,
    ZIndex = 10
}, Screen)

Corner(Island, 25)
Stroke(Island, Theme.Purple, 1)

local IslandTitle = New("TextLabel", {
    Size = UDim2.new(0.58, 0, 1, 0),
    Position = UDim2.fromOffset(13, 0),
    BackgroundTransparency = 1,
    Text = "✦ DUCIOS",
    TextColor3 = Theme.White,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 11
}, Island)

local IslandStatus = New("TextLabel", {
    Size = UDim2.new(0.35, -8, 1, 0),
    Position = UDim2.new(0.65, 0, 0, 0),
    BackgroundTransparency = 1,
    Text = "● ONLINE",
    TextColor3 = Theme.Green,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 11
}, Island)

local function SetIsland(text)
    IslandTitle.Text = "✦ " .. text
end

--==================================================
-- MAIN WINDOW
--==================================================

local Main = New("Frame", {
    Name = "MainWindow",
    Size = UDim2.fromOffset(380, 500),
    Position = UDim2.new(0.5, -190, 0.5, -230),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, Screen)

Corner(Main, 16)
Stroke(Main, Theme.Purple, 1.3)

local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 65),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, Main)

Corner(Header, 16)

New("TextLabel", {
    Size = UDim2.new(1, -110, 0, 29),
    Position = UDim2.fromOffset(16, 7),
    BackgroundTransparency = 1,
    Text = "DUCIOS HUB",
    TextColor3 = Theme.White,
    TextSize = 22,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

New("TextLabel", {
    Size = UDim2.new(1, -110, 0, 18),
    Position = UDim2.fromOffset(17, 37),
    BackgroundTransparency = 1,
    Text = "BLOX FRUITS • VIETNAMESE EDITION",
    TextColor3 = Theme.Gray,
    TextSize = 9,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local MinButton = New("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -82, 0, 15),
    BackgroundColor3 = Theme.Panel2,
    Text = "—",
    TextColor3 = Theme.White,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(MinButton, 9)

local CloseButton = New("TextButton", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -42, 0, 15),
    BackgroundColor3 = Color3.fromRGB(75, 35, 55),
    Text = "×",
    TextColor3 = Theme.Red,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(CloseButton, 9)

--==================================================
-- DRAG WINDOW
--==================================================

local function MakeDraggable(object, target)
    local dragging = false
    local dragStart
    local startPosition

    object.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = target.Position
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart
            target.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

MakeDraggable(Header, Main)
MakeDraggable(Island, Island)

--==================================================
-- NAVIGATION
--==================================================

local Navigation = New("ScrollingFrame", {
    Size = UDim2.new(1, -20, 0, 42),
    Position = UDim2.fromOffset(10, 73),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(0, 0)
}, Main)

local NavLayout = New("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Navigation)

local Tabs = {
    "Trang chủ",
    "Auto Farm",
    "Auto PvP",
    "Nhiệm vụ",
    "Boss",
    "Trái",
    "Hiển thị",
    "Cài đặt"
}

--==================================================
-- CONTENT AREA
--==================================================

local Content = New("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -135),
    Position = UDim2.fromOffset(10, 122),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Purple,
    CanvasSize = UDim2.fromOffset(0, 0)
}, Main)

local ContentLayout = New("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

New("UIPadding", {
    PaddingTop = UDim.new(0, 5),
    PaddingBottom = UDim.new(0, 12),
    PaddingLeft = UDim.new(0, 3),
    PaddingRight = UDim.new(0, 3)
}, Content)

ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.fromOffset(
        0,
        ContentLayout.AbsoluteContentSize.Y + 20
    )
end)

--==================================================
-- UI COMPONENTS
--==================================================

local function ClearContent()
    for _, child in ipairs(Content:GetChildren()) do
        if not child:IsA("UIListLayout")
        and not child:IsA("UIPadding") then
            child:Destroy()
        end
    end
end

local function Section(title)
    New("TextLabel", {
        Size = UDim2.new(1, -5, 0, 26),
        BackgroundTransparency = 1,
        Text = string.upper(title),
        TextColor3 = Theme.Purple,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Content)
end

local function Info(title, value)
    local card = New("Frame", {
        Size = UDim2.new(1, -5, 0, 57),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, Content)

    Corner(card, 10)

    New("TextLabel", {
        Size = UDim2.new(0.6, 0, 1, 0),
        Position = UDim2.fromOffset(13, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    New("TextLabel", {
        Size = UDim2.new(0.35, -5, 1, 0),
        Position = UDim2.new(0.65, 0, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Right
    }, card)
end

local function Toggle(title, key, description)
    local card = New("Frame", {
        Size = UDim2.new(1, -5, 0, 61),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0
    }, Content)

    Corner(card, 10)

    New("TextLabel", {
        Size = UDim2.new(0.68, -5, 0, 25),
        Position = UDim2.fromOffset(12, 6),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    New("TextLabel", {
        Size = UDim2.new(0.68, -5, 0, 18),
        Position = UDim2.fromOffset(12, 32),
        BackgroundTransparency = 1,
        Text = description or "Tùy chỉnh chức năng",
        TextColor3 = Theme.Gray,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)

    local button = New("TextButton", {
        Size = UDim2.fromOffset(49, 27),
        Position = UDim2.new(1, -61, 0.5, -13),
        BackgroundColor3 = Config[key] and Theme.Purple2
            or Theme.Panel2,
        Text = Config[key] and "ON" or "OFF",
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false
    }, card)

    Corner(button, 8)

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]

        button.Text = Config[key] and "ON" or "OFF"
        Tween(button, {
            BackgroundColor3 = Config[key]
                and Theme.Purple2 or Theme.Panel2
        }, 0.2)

        Notify(title, Config[key] and "Đã bật" or "Đã tắt")
        SetIsland(title)
    end)
end

local function Action(title, description, callback)
    local button = New("TextButton", {
        Size = UDim2.new(1, -5, 0, 55),
        BackgroundColor3 = Theme.Panel,
        Text = "",
        AutoButtonColor = false
    }, Content)

    Corner(button, 10)
    Stroke(button, Theme.Panel2)

    New("TextLabel", {
        Size = UDim2.new(1, -25, 0, 25),
        Position = UDim2.fromOffset(12, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    New("TextLabel", {
        Size = UDim2.new(1, -25, 0, 18),
        Position = UDim2.fromOffset(12, 30),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Theme.Gray,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left
    }, button)

    button.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
end

--==================================================
-- PLAYER INFORMATION
--==================================================

local function GetStat(name)
    local leaderstats = Player:FindFirstChild("leaderstats")
    if leaderstats then
        local stat = leaderstats:FindFirstChild(name)
        if stat then
            return stat.Value
        end
    end
    return "Chưa có dữ liệu"
end

local function RenderHome()
    Section("Thông tin người chơi")

    Info("Tên nhân vật", Player.Name)
    Info("Cấp độ", GetStat("Level"))
    Info("Bounty / Honor", GetStat("Bounty"))
    Info("Beli", GetStat("Beli"))
    Info("Fragments", GetStat("Fragments"))

    Section("Trung tâm điều khiển")

    Action("Làm mới thông tin", "Đọc lại dữ liệu nhân vật", function()
        Notify("DUCIOS", "Đã làm mới thông tin")
        RenderTab("Trang chủ")
    end)

    Action("Thông tin DUCIOS", "Phiên bản 1.0", function()
        Notify("DUCIOS HUB", "Vietnamese Edition")
    end)
end

--==================================================
-- TAB CONTENT
--==================================================

function RenderTab(tab)
    CurrentTab = tab
    ClearContent()
    SetIsland(tab)

    if tab == "Trang chủ" then

        RenderHome()

    elseif tab == "Auto Farm" then

        Section("HỖ TRỢ CÀY CẤP")

        Toggle(
            "Auto Farm",
            "AutoFarm",
            "Cấu hình mô phỏng, không tự điều khiển nhân vật"
        )

        Action("Theo dõi EXP", "Xem tiến độ kinh nghiệm", function()
            Notify("EXP Tracker", "Đã mở chế độ theo dõi")
        end)

        Action("Theo dõi quái", "Ghi nhận mục tiêu thủ công", function()
            Notify("Auto Farm", "Đã bật bảng theo dõi mục tiêu")
        end)

        Section("THÔNG TIN")

        Info("Chế độ", "Mô phỏng")
        Info("Điều khiển", "Thủ công")

    elseif tab == "Auto PvP" then

        Section("HỖ TRỢ PVP")

        Toggle(
            "Auto PvP",
            "AutoPvP",
            "Bảng cấu hình mô phỏng PvP"
        )

        Action("Theo dõi Bounty", "Hiển thị thống kê Bounty", function()
            Notify("PvP", "Đã mở thống kê Bounty")
        end)

        Action("Lịch sử trận đấu", "Theo dõi kết quả thủ công", function()
            Notify("PvP", "Chưa có dữ liệu trận đấu")
        end)

        Info("Chế độ", "Mô phỏng")
        Info("Tự động chiến đấu", "Không hỗ trợ")

    elseif tab == "Nhiệm vụ" then

        Section("QUẢN LÝ NHIỆM VỤ")

        Toggle("Theo dõi nhiệm vụ", "QuestTracker",
            "Hiển thị trạng thái nhiệm vụ")

        Action("Nhiệm vụ hiện tại", "Xem thông tin nhiệm vụ", function()
            Notify("Quest", "Chưa có dữ liệu nhiệm vụ được kết nối")
        end)

        Action("Tiến độ nhiệm vụ", "Theo dõi mục tiêu thủ công", function()
            Notify("Quest", "Bảng tiến độ đã sẵn sàng")
        end)

        Action("Lịch sử nhiệm vụ", "Xem lịch sử hoàn thành", function()
            Notify("Quest", "Chưa có lịch sử")
        end)

    elseif tab == "Boss" then

        Section("BOSS TRACKER")

        Toggle("Theo dõi Boss", "BossTracker",
            "Theo dõi thông tin Boss")

        Action("Danh sách Boss", "Xem danh sách Boss", function()
            Notify("Boss", "Chức năng danh sách đang ở chế độ demo")
        end)

        Action("Thông báo Boss", "Thông báo khi có dữ liệu", function()
            Notify("Boss", "Đã mở bảng thông báo")
        end)

    elseif tab == "Trái" then

        Section("FRUIT INFORMATION")

        Toggle("Theo dõi trái", "FruitTracker",
            "Quản lý thông tin trái ác quỷ")

        Action("Danh sách trái", "Xem thông tin các loại trái", function()
            Notify("Fruit", "Mở danh sách trái ở chế độ demo")
        end)

        Action("Kỹ năng trái", "Tra cứu thông tin kỹ năng", function()
            Notify("Fruit", "Chưa chọn loại trái")
        end)

    elseif tab == "Hiển thị" then

        Section("GIAO DIỆN")

        Toggle("Dynamic Island", "DynamicIsland",
            "Bật hoặc tắt thanh nổi phía trên")

        Toggle("Hiệu ứng", "Animations",
            "Hiệu ứng chuyển động giao diện")

        Toggle("Thông báo", "Notifications",
            "Hiện thông báo trong DUCIOS")

        Toggle("Thông tin nhân vật", "ShowStats",
            "Cho phép hiển thị thông số")

        Island.Visible = Config.DynamicIsland

        Action("Đổi trạng thái Island", "Hiện hoặc ẩn thanh nổi", function()
            Config.DynamicIsland = not Config.DynamicIsland
            Island.Visible = Config.DynamicIsland
            Notify("Dynamic Island", Config.DynamicIsland and "Đã hiện" or "Đã ẩn")
        end)

    elseif tab == "Cài đặt" then

        Section("NGÔN NGỮ")

        Info("Ngôn ngữ", "Tiếng Việt")

        Section("TÙY CHỈNH")

        Toggle("Chế độ tối", "DarkMode", "Giao diện nền tối")

        Action("Lưu cấu hình phiên", "Giữ cấu hình trong phiên hiện tại", function()
            Notify("Cài đặt", "Cấu hình đang được giữ trong phiên chơi")
        end)

        Action("Khôi phục mặc định", "Đặt lại toàn bộ thiết lập", function()
            Config = {
                AutoFarm = false,
                AutoPvP = false,
                QuestTracker = true,
                BossTracker = true,
                FruitTracker = true,
                Notifications = true,
                DynamicIsland = true,
                Animations = true,
                ShowStats = true,
                DarkMode = true
            }

            Island.Visible = true
            Notify("Cài đặt", "Đã khôi phục mặc định")
            RenderTab("Cài đặt")
        end)

        Section("THÔNG TIN PHIÊN BẢN")

        Info("Tên", "DUCIOS HUB")
        Info("Phiên bản", "1.0")
        Info("Game", "Blox Fruits")
    end
end

--==================================================
-- CREATE TAB BUTTONS
--==================================================

for index, tab in ipairs(Tabs) do

    local button = New("TextButton", {
        Size = UDim2.fromOffset(91, 35),
        BackgroundColor3 = tab == CurrentTab
            and Theme.Purple2 or Theme.Panel,
        Text = tab,
        TextColor3 = Theme.White,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
        LayoutOrder = index
    }, Navigation)

    Corner(button, 9)

    button.MouseButton1Click:Connect(function()

        for _, child in ipairs(Navigation:GetChildren()) do
            if child:IsA("TextButton") then
                Tween(child, {
                    BackgroundColor3 = Theme.Panel
                }, 0.15)
            end
        end

        Tween(button, {
            BackgroundColor3 = Theme.Purple2
        }, 0.15)

        RenderTab(tab)
    end)
end

NavLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Navigation.CanvasSize = UDim2.fromOffset(
        NavLayout.AbsoluteContentSize.X + 10, 0
    )
end)

--==================================================
-- MINIMIZE / CLOSE
--==================================================

MinButton.MouseButton1Click:Connect(function()
    Minimized = not Minimized

    Content.Visible = not Minimized
    Navigation.Visible = not Minimized
    MinButton.Text = Minimized and "+" or "—"

    Tween(Main, {
        Size = Minimized
            and UDim2.fromOffset(380, 65)
            or UDim2.fromOffset(380, 500)
    }, 0.25)

    Notify("DUCIOS", Minimized and "Đã thu nhỏ" or "Đã mở rộng")
end)

CloseButton.MouseButton1Click:Connect(function()
    Screen:Destroy()
end)

--==================================================
-- KEYBOARD SUPPORT
--==================================================

UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        Main.Visible = not Main.Visible
    end
end)

--==================================================
-- INITIALIZE
--==================================================

RenderTab("Trang chủ")

Notify("DUCIOS HUB", "Khởi động thành công!")

print("DUCIOS HUB V1.0 LOADED")

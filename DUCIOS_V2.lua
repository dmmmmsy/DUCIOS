--[[
DUCIOS V2 - Roblox Studio LocalScript
Place this file in StarterPlayer > StarterPlayerScripts.
This is a client-side utility UI. It does not automate combat, farming,
teleporting, or modify Blox Fruits gameplay.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("DUCIOS_V2")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(12, 12, 19),
    panel = Color3.fromRGB(20, 19, 31),
    panel2 = Color3.fromRGB(28, 26, 43),
    purple = Color3.fromRGB(157, 93, 255),
    pink = Color3.fromRGB(225, 91, 202),
    text = Color3.fromRGB(245, 242, 255),
    muted = Color3.fromRGB(157, 151, 176),
    green = Color3.fromRGB(91, 220, 151),
    red = Color3.fromRGB(240, 100, 120),
    line = Color3.fromRGB(57, 51, 78)
}

local state = {
    compact = false,
    notifications = true,
    island = true,
    accent = "Tím",
    toggles = {
        ["Theo dõi chỉ số"] = true,
        ["Thông báo nhiệm vụ"] = true,
        ["Hiệu ứng giao diện"] = true,
        ["Hiển thị Dynamic Island"] = true,
        ["Hiển thị thông tin nhân vật"] = true,
        ["Hiển thị FPS"] = false,
        ["Hiển thị Ping"] = false
    }
}

local function corner(parent, radius)
    local u = Instance.new("UICorner")
    u.CornerRadius = UDim.new(0, radius or 10)
    u.Parent = parent
    return u
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or C.line
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "DUCIOS_V2",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local island = make("TextButton", {
    Name = "DynamicIsland",
    AnchorPoint = Vector2.new(0.5, 0),
    Position = UDim2.new(0.5, 0, 0, 12),
    Size = UDim2.fromOffset(205, 34),
    BackgroundColor3 = Color3.fromRGB(5, 5, 9),
    Text = "",
    AutoButtonColor = false,
    Visible = true
}, gui)
corner(island, 18)
stroke(island, C.purple, 1, 0.35)

local islandDot = make("Frame", {
    Position = UDim2.fromOffset(12, 12),
    Size = UDim2.fromOffset(9, 9),
    BackgroundColor3 = C.green
}, island)
corner(islandDot, 9)

local islandText = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(29, 0),
    Size = UDim2.new(1, -40, 1, 0),
    Font = Enum.Font.GothamSemibold,
    Text = "DUCIOS  •  SẴN SÀNG",
    TextColor3 = C.text,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left
}, island)

local main = make("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.53, 0),
    Size = UDim2.fromOffset(380, 500),
    BackgroundColor3 = C.bg,
    ClipsDescendants = true
}, gui)
corner(main, 16)
stroke(main, C.purple, 1.4, 0.2)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 62),
    BackgroundColor3 = C.panel
}, main)
corner(top, 16)

local title = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(17, 8),
    Size = UDim2.new(1, -105, 0, 24),
    Font = Enum.Font.GothamBlack,
    Text = "DUCIOS V2",
    TextColor3 = C.text,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local subtitle = make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(18, 33),
    Size = UDim2.new(1, -110, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "BẢNG ĐIỀU KHIỂN TIỆN ÍCH",
    TextColor3 = C.muted,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local function smallButton(parent, text, x)
    local b = make("TextButton", {
        Position = UDim2.new(1, x, 0, 15),
        Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = C.panel2,
        Text = text,
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        AutoButtonColor = true
    }, parent)
    corner(b, 8)
    return b
end

local minimize = smallButton(top, "—", -70)
local close = smallButton(top, "×", -36)

local tabBar = make("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 72),
    Size = UDim2.new(1, -20, 0, 38),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(0, 0)
}, main)
local tabLayout = make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, tabBar)
tabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    tabBar.CanvasSize = UDim2.fromOffset(tabLayout.AbsoluteContentSize.X + 8, 0)
end)

local content = make("ScrollingFrame", {
    Position = UDim2.fromOffset(12, 118),
    Size = UDim2.new(1, -24, 1, -130),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.purple,
    CanvasSize = UDim2.fromOffset(0, 0)
}, main)
local contentLayout = make("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, content)
contentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    content.CanvasSize = UDim2.fromOffset(0, contentLayout.AbsoluteContentSize.Y + 12)
end)

local toast = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, -16),
    Size = UDim2.fromOffset(280, 38),
    BackgroundColor3 = C.panel2,
    Text = "",
    TextColor3 = C.text,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    Visible = false,
    ZIndex = 20
}, gui)
corner(toast, 10)
stroke(toast, C.purple, 1, 0.3)

local toastId = 0
local function notify(message)
    if not state.notifications then return end
    toastId += 1
    local this = toastId
    toast.Text = message
    toast.Visible = true
    toast.TextTransparency = 0
    task.delay(2.2, function()
        if toastId == this then
            local tw = TweenService:Create(toast, TweenInfo.new(0.2), {TextTransparency = 1, BackgroundTransparency = 1})
            tw:Play()
            tw.Completed:Wait()
            if toastId == this then
                toast.Visible = false
                toast.BackgroundTransparency = 0
            end
        end
    end)
end

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child ~= contentLayout then child:Destroy() end
    end
    content.CanvasPosition = Vector2.new(0, 0)
end

local function section(text)
    local label = make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = C.purple,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, content)
    return label
end

local function infoCard(label, value)
    local card = make("Frame", {
        Size = UDim2.new(1, -4, 0, 54),
        BackgroundColor3 = C.panel
    }, content)
    corner(card, 10)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 7),
        Size = UDim2.new(0.55, 0, 0, 16),
        Text = label,
        TextColor3 = C.muted,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    local val = make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0.52, 0, 0, 7),
        Size = UDim2.new(0.44, -10, 0, 16),
        Text = value,
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right
    }, card)
    return val
end

local function rowButton(label, description, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, description and 58 or 42),
        BackgroundColor3 = C.panel,
        Text = "",
        AutoButtonColor = true
    }, content)
    corner(b, 10)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, description and 8 or 0),
        Size = UDim2.new(1, -50, 0, 19),
        Text = label,
        TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, b)
    if description then
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 29),
            Size = UDim2.new(1, -24, 0, 17),
            Text = description,
            TextColor3 = C.muted,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left
        }, b)
    end
    local arrow = make("TextLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(20, 20),
        Text = "›",
        TextColor3 = C.purple,
        Font = Enum.Font.GothamBold,
        TextSize = 20
    }, b)
    b.MouseButton1Click:Connect(function()
        if callback then callback() end
    end)
    return b
end

local function toggleRow(label, description, default, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, description and 58 or 44),
        BackgroundColor3 = C.panel,
        Text = "",
        AutoButtonColor = false
    }, content)
    corner(b, 10)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, description and 7 or 0),
        Size = UDim2.new(1, -80, 0, 20),
        Text = label,
        TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left
    }, b)
    if description then
        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(12, 29),
            Size = UDim2.new(1, -24, 0, 16),
            Text = description,
            TextColor3 = C.muted,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left
        }, b)
    end
    local switch = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(38, 21),
        BackgroundColor3 = default and C.purple or C.line
    }, b)
    corner(switch, 12)
    local knob = make("Frame", {
        Position = default and UDim2.fromOffset(19, 2) or UDim2.fromOffset(2, 2),
        Size = UDim2.fromOffset(17, 17),
        BackgroundColor3 = Color3.new(1, 1, 1)
    }, switch)
    corner(knob, 10)
    local enabled = default
    b.MouseButton1Click:Connect(function()
        enabled = not enabled
        switch.BackgroundColor3 = enabled and C.purple or C.line
        TweenService:Create(knob, TweenInfo.new(0.12), {
            Position = enabled and UDim2.fromOffset(19, 2) or UDim2.fromOffset(2, 2)
        }):Play()
        if callback then callback(enabled) end
    end)
    return b
end

local function getStat(names)
    local stats = player:FindFirstChild("leaderstats")
    if not stats then return "—" end
    for _, name in ipairs(names) do
        local v = stats:FindFirstChild(name)
        if v then return tostring(v.Value) end
    end
    return "—"
end

local function renderHome()
    clearContent()
    section("TỔNG QUAN")
    infoCard("Người chơi", player.Name)
    infoCard("Cấp độ", getStat({"Level", "Lvl", " cấp độ"}))
    infoCard("Beli", getStat({"Beli", "Money"}))
    infoCard("Fragments", getStat({"Fragments", "Fragment"}))
    section("TRẠNG THÁI")
    local status = infoCard("DUCIOS", "Đang hoạt động")
    status.TextColor3 = C.green
    rowButton("Làm mới thông tin", "Cập nhật các chỉ số đang đọc từ leaderstats", function()
        renderHome()
        notify("Đã làm mới thông tin")
    end)
    rowButton("Thông tin phiên bản", "DUCIOS V2 • Giao diện tiện ích", function()
        notify("Bạn đang dùng DUCIOS V2")
    end)
end

local function renderFarm()
    clearContent()
    section("CÔNG CỤ THEO DÕI")
    rowButton("Theo dõi cấp độ", "Đọc Level từ leaderstats nếu trò chơi cung cấp", function()
        notify("Cấp độ hiện tại: " .. getStat({"Level", "Lvl"}))
    end)
    rowButton("Theo dõi Beli", "Đọc số dư Beli/Money nếu có", function()
        notify("Beli hiện tại: " .. getStat({"Beli", "Money"}))
    end)
    rowButton("Theo dõi Fragments", "Đọc Fragments nếu trò chơi cung cấp", function()
        notify("Fragments: " .. getStat({"Fragments", "Fragment"}))
    end)
    section("TỰ ĐỘNG HÓA")
    rowButton("Auto Farm", "Không khả dụng: DUCIOS không tự điều khiển nhân vật hoặc chiến đấu.", function()
        notify("Auto Farm không được triển khai trong bản tiện ích này")
    end)
    rowButton("Auto Quest", "Không khả dụng: không tự nhận hoặc hoàn thành nhiệm vụ.", function()
        notify("Auto Quest không được triển khai trong bản tiện ích này")
    end)
end

local function renderPvp()
    clearContent()
    section("PVP • TIỆN ÍCH")
    rowButton("Thông tin PvP", "Xem trạng thái và thông tin nhân vật cục bộ", function()
        notify("PvP: tiện ích chỉ hiển thị, không can thiệp trận đấu")
    end)
    rowButton("Auto PvP", "Không khả dụng: không tự ngắm, đánh hoặc né tránh người chơi.", function()
        notify("Auto PvP không được triển khai trong bản tiện ích này")
    end)
    rowButton("Bounty", "Đọc chỉ số bounty nếu trò chơi cung cấp trong leaderstats", function()
        notify("Bounty: " .. getStat({"Bounty", "Honor"}))
    end)
end

local function renderQuest()
    clearContent()
    section("NHIỆM VỤ")
    infoCard("Trạng thái", "Theo dõi thủ công")
    rowButton("Đánh dấu đang làm", "Ghi nhớ trạng thái trong phiên hiện tại", function()
        islandText.Text = "DUCIOS  •  ĐANG LÀM NHIỆM VỤ"
        notify("Đã đánh dấu đang làm nhiệm vụ")
    end)
    rowButton("Đánh dấu hoàn thành", "Cập nhật trạng thái hiển thị", function()
        islandText.Text = "DUCIOS  •  HOÀN THÀNH"
        notify("Đã đánh dấu hoàn thành")
    end)
    rowButton("Xóa trạng thái", "Đưa Dynamic Island về trạng thái sẵn sàng", function()
        islandText.Text = "DUCIOS  •  SẴN SÀNG"
        notify("Đã xóa trạng thái nhiệm vụ")
    end)
end

local function renderBoss()
    clearContent()
    section("BOSS TRACKER")
    infoCard("Chế độ", "Theo dõi thủ công")
    rowButton("Boss xuất hiện", "Hiển thị thông báo nhắc nhở do người dùng tự kích hoạt", function()
        notify("Đã ghi nhận: Boss xuất hiện")
    end)
    rowButton("Boss đã bị hạ", "Đánh dấu trạng thái trong giao diện", function()
        notify("Đã ghi nhận: Boss đã bị hạ")
    end)
    rowButton("Làm mới trạng thái", "Đặt lại thông tin theo dõi", function()
        notify("Đã làm mới Boss Tracker")
    end)
end

local function renderFruit()
    clearContent()
    section("TRÁI ÁC QUỶ")
    rowButton("Ghi chú trái đang dùng", "Lưu ghi chú trong giao diện phiên hiện tại", function()
        notify("Có thể ghi chú tên trái trong phần ghi chú cá nhân")
    end)
    rowButton("Kiến thức trái", "Dùng để xem/ghi chú thông tin, không tự tìm hoặc nhặt trái", function()
        notify("Fruit Tracker sẵn sàng")
    end)
    infoCard("Lưu ý", "Không tự nhặt trái")
end

local function renderDisplay()
    clearContent()
    section("HIỂN THỊ")
    toggleRow("Dynamic Island", "Bật/tắt thanh trạng thái trên cùng", state.island, function(v)
        state.island = v
        island.Visible = v
    end)
    toggleRow("Hiệu ứng giao diện", "Bật/tắt hiệu ứng chuyển động của nút", state.toggles["Hiệu ứng giao diện"], function(v)
        state.toggles["Hiệu ứng giao diện"] = v
        notify(v and "Đã bật hiệu ứng" or "Đã tắt hiệu ứng")
    end)
    toggleRow("Thông báo", "Cho phép DUCIOS hiện thông báo", state.notifications, function(v)
        state.notifications = v
        if v then notify("Thông báo đã bật") end
    end)
end

local function renderSettings()
    clearContent()
    section("CÀI ĐẶT")
    toggleRow("Thông báo nhiệm vụ", "Bật/tắt thông báo do DUCIOS tạo", state.toggles["Thông báo nhiệm vụ"], function(v)
        state.toggles["Thông báo nhiệm vụ"] = v
        notify(v and "Đã bật thông báo nhiệm vụ" or "Đã tắt thông báo nhiệm vụ")
    end)
    rowButton("Đổi màu tím / hồng", "Thay màu nhấn của giao diện", function()
        if C.purple == Color3.fromRGB(157, 93, 255) then
            C.purple = Color3.fromRGB(255, 91, 190)
        else
            C.purple = Color3.fromRGB(157, 93, 255)
        end
        for _, obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("UIStroke") then obj.Color = C.purple end
        end
        notify("Đã đổi màu giao diện")
    end)
    rowButton("Đặt lại giao diện", "Khôi phục cửa sổ về kích thước ban đầu", function()
        state.compact = false
        main.Visible = true
        main.Size = UDim2.fromOffset(380, 500)
        notify("Đã đặt lại giao diện")
    end)
    rowButton("Đóng DUCIOS", "Đóng cửa sổ; có thể mở lại bằng Dynamic Island", function()
        main.Visible = false
        island.Visible = true
    end)
    section("LƯU CẤU HÌNH")
    rowButton("Thông tin lưu cấu hình", "Thiết lập hiện chỉ được giữ trong phiên chơi hiện tại.", function()
        notify("Cấu hình phiên hiện tại đang được giữ")
    end)
end

local pages = {
    ["Trang chủ"] = renderHome,
    ["Farm"] = renderFarm,
    ["PvP"] = renderPvp,
    ["Nhiệm vụ"] = renderQuest,
    ["Boss"] = renderBoss,
    ["Trái"] = renderFruit,
    ["Hiển thị"] = renderDisplay,
    ["Cài đặt"] = renderSettings
}
local currentTab = "Trang chủ"

local function selectTab(name)
    currentTab = name
    for _, child in ipairs(tabBar:GetChildren()) do
        if child:IsA("TextButton") then
            child.BackgroundColor3 = child.Name == name and C.purple or C.panel
            child.TextColor3 = C.text
        end
    end
    pages[name]()
end

for _, name in ipairs({"Trang chủ", "Farm", "PvP", "Nhiệm vụ", "Boss", "Trái", "Hiển thị", "Cài đặt"}) do
    local tab = make("TextButton", {
        Name = name,
        Size = UDim2.fromOffset(name == "Nhiệm vụ" and 82 or 72, 32),
        BackgroundColor3 = name == "Trang chủ" and C.purple or C.panel,
        Text = name,
        TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        AutoButtonColor = true
    }, tabBar)
    corner(tab, 8)
    tab.MouseButton1Click:Connect(function() selectTab(name) end)
end

minimize.MouseButton1Click:Connect(function()
    state.compact = not state.compact
    if state.compact then
        TweenService:Create(main, TweenInfo.new(0.18), {Size = UDim2.fromOffset(380, 62)}):Play()
        tabBar.Visible = false
        content.Visible = false
    else
        TweenService:Create(main, TweenInfo.new(0.18), {Size = UDim2.fromOffset(380, 500)}):Play()
        tabBar.Visible = true
        content.Visible = true
    end
end)

close.MouseButton1Click:Connect(function()
    main.Visible = false
    island.Visible = true
    notify("DUCIOS đã thu về Dynamic Island")
end)

island.MouseButton1Click:Connect(function()
    main.Visible = not main.Visible
    if main.Visible then
        main.Size = UDim2.fromOffset(380, state.compact and 62 or 500)
        tabBar.Visible = not state.compact
        content.Visible = not state.compact
    end
end)

-- Drag main window using mouse or touch.
local dragging = false
local dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Dynamic Island is draggable too.
local islandDragging = false
local islandStart, islandPos
island.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        islandDragging = true
        islandStart = input.Position
        islandPos = island.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then islandDragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if islandDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - islandStart
        island.Position = UDim2.new(islandPos.X.Scale, islandPos.X.Offset + delta.X, islandPos.Y.Scale, islandPos.Y.Offset + delta.Y)
    end
end)

-- Optional live FPS display on the island.
local frameCount, lastTick, fps = 0, os.clock(), 0
RunService.RenderStepped:Connect(function()
    frameCount += 1
    if os.clock() - lastTick >= 1 then
        fps = frameCount
        frameCount = 0
        lastTick = os.clock()
    end
end)

selectTab("Trang chủ")
notify("DUCIOS V2 đã sẵn sàng")

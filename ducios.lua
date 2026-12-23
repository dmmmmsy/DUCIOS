
--================================================
-- DUCIOS SYSTEM | FAKE DISCONNECT V1.0
-- Fullscreen visual effect
--================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Xóa giao diện cũ
local old = playerGui:FindFirstChild("DUCIOS_SYSTEM")
if old then old:Destroy() end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "DUCIOS_SYSTEM"
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Nền đen
local background = Instance.new("Frame")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
background.BorderSizePixel = 0
background.Parent = gui

-- Lớp phủ tối
local overlay = Instance.new("Frame")
overlay.Size = UDim2.fromScale(1, 1)
overlay.BackgroundColor3 = Color3.fromRGB(8, 5, 15)
overlay.BackgroundTransparency = 0.12
overlay.BorderSizePixel = 0
overlay.Parent = background

-- Nội dung chính
local content = Instance.new("Frame")
content.AnchorPoint = Vector2.new(0.5, 0.5)
content.Position = UDim2.fromScale(0.5, 0.48)
content.Size = UDim2.new(0.88, 0, 0, 270)
content.BackgroundTransparency = 1
content.Parent = background

local function makeLabel(text, size, color, y, height, bold)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.new(1, 0, 0, height)
    label.Position = UDim2.new(0, 0, 0, y)
    label.Text = text
    label.TextColor3 = color
    label.TextSize = size
    label.Font = bold and Enum.Font.GothamBold
        or Enum.Font.GothamMedium
    label.TextWrapped = true
    label.Parent = content
    return label
end

-- Logo hệ thống
local brand = makeLabel(
    "DUCIOS SYSTEM",
    17,
    Color3.fromRGB(177, 104, 255),
    0,
    30,
    true
)

-- Tiêu đề
local title = makeLabel(
    "Disconnected",
    29,
    Color3.fromRGB(255, 255, 255),
    55,
    45,
    true
)

-- Thông báo
local message = makeLabel(
    "Failed to load data.\nPlease check your connection and try again.",
    15,
    Color3.fromRGB(190, 190, 195),
    110,
    55,
    false
)

-- Mã lỗi
local errorCode = makeLabel(
    "Error Code: 267",
    13,
    Color3.fromRGB(255, 110, 125),
    178,
    25,
    true
)

-- Nút Leave
local leave = Instance.new("TextButton")
leave.AnchorPoint = Vector2.new(0.5, 0)
leave.Position = UDim2.new(0.5, 0, 0, 220)
leave.Size = UDim2.new(0, 160, 0, 42)
leave.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
leave.Text = "Leave"
leave.TextColor3 = Color3.new(1, 1, 1)
leave.TextSize = 15
leave.Font = Enum.Font.GothamBold
leave.AutoButtonColor = true
leave.Parent = content

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 9)
corner.Parent = leave

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(190, 125, 255)
stroke.Thickness = 1.3
stroke.Parent = leave

-- Hiệu ứng xuất hiện
background.BackgroundTransparency = 1

TweenService:Create(
    background,
    TweenInfo.new(0.45),
    {BackgroundTransparency = 0}
):Play()

-- Nhấp nháy nhẹ chữ hệ thống
task.spawn(function()
    while gui.Parent do
        TweenService:Create(
            brand,
            TweenInfo.new(1.2),
            {TextTransparency = 0.45}
        ):Play()

        task.wait(1.2)
        if not gui.Parent then break end

        TweenService:Create(
            brand,
            TweenInfo.new(1.2),
            {TextTransparency = 0}
        ):Play()

        task.wait(1.2)
    end
end)

-- Đóng hiệu ứng
leave.Activated:Connect(function()
    local tween = TweenService:Create(
        background,
        TweenInfo.new(0.3),
        {BackgroundTransparency = 1}
    )

    tween:Play()
    tween.Completed:Wait()

    gui:Destroy()
end)

print("DUCIOS SYSTEM: Visual effect loaded.")

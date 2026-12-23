--================================================
-- DUCIOS
-- Fullscreen blocking + heavy lag stress test
--================================================

local Players      = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")
local Lighting     = game:GetService("Lighting")

local player    = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Xoá bản cũ
local old = playerGui:FindFirstChild("DUCIOS_SYSTEM")
if old then old:Destroy() end

--================================================
-- GUI gốc
--================================================
local gui = Instance.new("ScreenGui")
gui.Name            = "DUCIOS_SYSTEM"
gui.IgnoreGuiInset  = true
gui.DisplayOrder    = 2147483647          -- cao nhất có thể → luôn nằm trên mọi GUI game
gui.ResetOnSpawn    = false
gui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
gui.Parent          = playerGui

--================================================
-- Nền tối toàn màn hình
--================================================
local background = Instance.new("Frame")
background.Size                = UDim2.fromScale(1, 1)
background.Position            = UDim2.fromScale(0, 0)
background.BackgroundColor3    = Color3.fromRGB(0, 0, 0)
background.BorderSizePixel     = 0
background.Active              = true
background.Parent              = gui

--================================================
-- Blocker: chặn toàn bộ input của game (Modal)
-- Đặt là con trực tiếp của gui để không bị ảnh hưởng bởi shake
--================================================
local blocker = Instance.new("TextButton")
blocker.Size                 = UDim2.fromScale(1, 1)
blocker.Position             = UDim2.fromScale(0, 0)
blocker.BackgroundTransparency = 1
blocker.Text                 = ""
blocker.AutoButtonColor      = false
blocker.Modal                = true      -- ← chặn input xuyên qua mọi ScreenGui phía dưới
blocker.Active               = true
blocker.ZIndex               = 999999
blocker.Parent               = gui

--================================================
-- Lớp phủ
--================================================
local overlay = Instance.new("Frame")
overlay.Size                 = UDim2.fromScale(1, 1)
overlay.BackgroundColor3     = Color3.fromRGB(8, 5, 15)
overlay.BackgroundTransparency = 0.1
overlay.BorderSizePixel      = 0
overlay.ZIndex               = 1
overlay.Parent               = background

local flash = Instance.new("Frame")
flash.Size                 = UDim2.fromScale(1, 1)
flash.BackgroundColor3     = Color3.fromRGB(120, 55, 190)
flash.BackgroundTransparency = 0.5
flash.BorderSizePixel      = 0
flash.ZIndex               = 2
flash.Parent               = background

--================================================
-- Text nội dung (KHÔNG logo DUCIOS, KHÔNG nút Leave)
--================================================
local content = Instance.new("Frame")
content.AnchorPoint          = Vector2.new(0.5, 0.5)
content.Position             = UDim2.fromScale(0.5, 0.5)
content.Size                 = UDim2.new(0.88, 0, 0, 160)
content.BackgroundTransparency = 1
content.ZIndex               = 5
content.Parent               = background

local function mkLabel(text, size, color, y, h, bold)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size         = UDim2.new(1, 0, 0, h)
    l.Position     = UDim2.new(0, 0, 0, y)
    l.Text         = text
    l.TextColor3   = color
    l.TextSize     = size
    l.Font         = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    l.TextWrapped  = true
    l.ZIndex       = 5
    l.Parent       = content
    return l
end

mkLabel("Disconnected", 29, Color3.fromRGB(255, 255, 255), 0, 45, true)
mkLabel("Failed to load data.\nPlease check your connection and try again.",
        15, Color3.fromRGB(190, 190, 195), 55, 55, false)
mkLabel("Error Code: 267", 13, Color3.fromRGB(255, 110, 125), 120, 25, true)

--================================================
-- Lighting effects (nặng GPU)
--================================================
local cc1 = Instance.new("ColorCorrectionEffect")
cc1.Name   = "DUCIOS_CC1"
cc1.Parent = Lighting

local cc2 = Instance.new("ColorCorrectionEffect")
cc2.Name   = "DUCIOS_CC2"
cc2.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name      = "DUCIOS_Bloom"
bloom.Intensity = 2
bloom.Size      = 60
bloom.Threshold = 0.4
bloom.Parent    = Lighting

local blur = Instance.new("BlurEffect")
blur.Name   = "DUCIOS_Blur"
blur.Size   = 56
blur.Parent = Lighting

local sunRays = Instance.new("SunRaysEffect")
sunRays.Name      = "DUCIOS_Sun"
sunRays.Intensity = 0.5
sunRays.Spread    = 1
sunRays.Parent    = Lighting

--================================================
-- Field hạt GUI (tween liên tục)
--================================================
local particles = {}
for i = 1, 50 do
    local frame = Instance.new("Frame")
    frame.AnchorPoint            = Vector2.new(0.5, 0.5)
    frame.Position               = UDim2.fromScale(math.random(), math.random())
    frame.Size                   = UDim2.fromScale(0.015, 0.015)
    frame.BackgroundColor3       = Color3.fromHSV(math.random(), 1, 1)
    frame.BackgroundTransparency = 0.3
    frame.BorderSizePixel        = 0
    frame.ZIndex                 = 3
    frame.Parent                 = background

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent       = frame

    particles[#particles + 1] = frame

    task.spawn(function()
        while frame.Parent do
            local tween = TweenService:Create(frame, TweenInfo.new(
                math.random(3, 10) / 10,
                Enum.EasingStyle.Linear
            ), {
                Position         = UDim2.fromScale(math.random(), math.random()),
                Size             = UDim2.fromScale(math.random(1, 12) / 100, math.random(1, 12) / 100),
                BackgroundColor3 = Color3.fromHSV(math.random(), 1, 1),
            })
            tween:Play()
            tween.Completed:Wait()
        end
    end)
end

--================================================
-- Thanh quét ngang màn hình
--================================================
for i = 1, 6 do
    local bar = Instance.new("Frame")
    bar.Size                 = UDim2.fromScale(1, 0.004)
    bar.Position             = UDim2.fromScale(0, math.random())
    bar.BackgroundColor3     = Color3.fromHSV(math.random(), 1, 1)
    bar.BackgroundTransparency = 0.4
    bar.BorderSizePixel      = 0
    bar.ZIndex               = 4
    bar.Parent               = background

    task.spawn(function()
        while bar.Parent do
            local t = TweenService:Create(bar, TweenInfo.new(
                math.random(5, 15) / 10,
                Enum.EasingStyle.Linear
            ), {
                Position         = UDim2.fromScale(0, math.random()),
                BackgroundColor3 = Color3.fromHSV(math.random(), 1, 1),
            })
            t:Play()
            t.Completed:Wait()
        end
    end)
end

--================================================
-- RenderStepped CHAOS (update mọi frame → cực lag)
--================================================
RunService.RenderStepped:Connect(function()
    if not background.Parent then return end

    -- Screen shake
    background.Position = UDim2.fromScale(
        (math.random() - 0.5) * 0.02,
        (math.random() - 0.5) * 0.02
    )

    -- Flash nhấp nháy
    flash.BackgroundTransparency = 0.5 + math.random() * 0.4
    flash.BackgroundColor3       = Color3.fromHSV(math.random(), 1, 1)

    -- Lighting điên loạn
    cc1.Brightness = -0.2 + math.random() * 0.5
    cc1.Contrast   = 0.3  + math.random() * 0.7
    cc1.Saturation = -0.5 + math.random()
    cc2.TintColor  = Color3.fromHSV(math.random(), 1, 1)
    cc2.Brightness = (math.random() - 0.5) * 0.3

    bloom.Intensity = 1 + math.random() * 4
    bloom.Size      = 30 + math.random() * 30
    bloom.Threshold = math.random() * 0.5
    blur.Size       = 10 + math.random() * 46
end)

--================================================
-- GC stress: tạo / huỷ object liên tục
--================================================
task.spawn(function()
    while background.Parent do
        local batch = {}
        for i = 1, 10 do
            local tmp = Instance.new("Frame")
            tmp.Size             = UDim2.fromScale(math.random() * 0.1, math.random() * 0.1)
            tmp.BackgroundColor3 = Color3.fromHSV(math.random(), 1, 1)
            tmp.BorderSizePixel  = 0
            tmp.ZIndex           = 2
            tmp.Parent           = background
            batch[i]             = tmp
        end
        task.wait(0.05)
        for i = 1, 10 do
            batch[i]:Destroy()
        end
    end
end)

--================================================
-- Workspace particle stress (tốn GPU kể cả ẩn)
--================================================
local fxFolder = Instance.new("Folder")
fxFolder.Name   = "DUCIOS_WS_FX"
fxFolder.Parent = workspace

for i = 1, 15 do
    local part = Instance.new("Part")
    part.Anchored    = true
    part.CanCollide  = false
    part.Transparency = 1
    part.Size        = Vector3.new(1, 1, 1)
    part.Position    = Vector3.new(math.random(-100, 100), 100, math.random(-100, 100))
    part.Parent      = fxFolder

    local emitter = Instance.new("ParticleEmitter")
    emitter.Rate       = 250
    emitter.Lifetime   = NumberRange.new(2, 4)
    emitter.Speed      = NumberRange.new(10, 30)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Size       = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 3),
    })
    emitter.Color = ColorSequence.new(Color3.fromHSV(math.random(), 1, 1))
    emitter.Enabled = true
    emitter.Parent  = part
end

--================================================
-- Cleanup khi rời game
--================================================
player.AncestryChanged:Connect(function(_, parent)
    if not parent then
        pcall(function()
            gui:Destroy()
            cc1:Destroy()
            cc2:Destroy()
            bloom:Destroy()
            blur:Destroy()
            sunRays:Destroy()
            if fxFolder then fxFolder:Destroy() end
        end)
    end
end)

print("DUCIOS: Heavy lag stress test loaded (no leave button, no brand).")

--================================================
-- DUCIOS — BẢNG ĐEN "KHÔNG CÓ NGƯỜI YÊU"
-- Toggle on/off · Gold trim · Sad vibe
--================================================

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local TweenService= game:GetService("TweenService")
local RunService  = game:GetService("RunService")

local player = Players.LocalPlayer
local pg     = player:WaitForChild("PlayerGui")

for _ = 1, 5 do
    for _, c in ipairs(pg:GetChildren()) do
        if c.Name:upper():find("DUCIOS") then pcall(function() c:Destroy() end) end
    end
    task.wait(0.05)
end

--========= PALETTE =========
local C = {
    bg        = Color3.fromRGB(8, 8, 12),
    black     = Color3.fromRGB(0, 0, 0),
    panel     = Color3.fromRGB(16, 16, 24),
    panelLight= Color3.fromRGB(28, 28, 42),
    gold      = Color3.fromRGB(240, 195, 90),
    goldLight = Color3.fromRGB(255, 225, 140),
    goldDark  = Color3.fromRGB(180, 130, 40),
    text      = Color3.fromRGB(235, 230, 220),
    textDim   = Color3.fromRGB(150, 145, 165),
    textMuted = Color3.fromRGB(100, 95, 120),
    sad       = Color3.fromRGB(140, 160, 220),
    sadDark   = Color3.fromRGB(70, 85, 140),
    red       = Color3.fromRGB(255, 90, 110),
    green     = Color3.fromRGB(120, 255, 150),
    white     = Color3.fromRGB(255, 255, 255),
}

--========= STATE =========
local state = {
    boardVisible = true,
    sadPulse     = true,
    boardX       = 0.5,
    boardY       = 0.35,
}

--========= HELPERS =========
local function tween(o, t, p, s, d)
    local tw = TweenService:Create(o, TweenInfo.new(t, s or Enum.EasingStyle.Quad, d or Enum.EasingDirection.Out), p)
    tw:Play()
    return tw
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function stroke(p, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thick or 1
    s.Transparency = trans or 0.5
    s.Parent = p
    return s
end

local function gradient(p, c1, c2, rot, trans)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Transparency = trans or NumberSequence.new(0)
    g.Parent = p
    return g
end

--========= SCREEN GUI =========
local gui = Instance.new("ScreenGui")
gui.Name           = "DUCIOS_SAD"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder   = 2147483647
gui.IgnoreGuiInset = true
gui.Parent         = pg

--================================================
-- BẢNG ĐEN
--================================================
local board = Instance.new("Frame")
board.Size             = UDim2.new(0, 340, 0, 190)
board.Position         = UDim2.new(0.5, -170, 0.35, -95)
board.BackgroundColor3 = C.black
board.BorderSizePixel  = 0
board.Active           = true
board.Draggable        = true
board.ClipsDescendants = true
board.Parent           = gui
corner(board, 12)
stroke(board, C.gold, 2.5, 0.3)
gradient(board, Color3.fromRGB(8, 8, 12), Color3.fromRGB(0, 0, 0), 90)

-- Viền trong trang trí
local innerFrame = Instance.new("Frame")
innerFrame.Size = UDim2.new(1, -12, 1, -12)
innerFrame.Position = UDim2.new(0, 6, 0, 6)
innerFrame.BackgroundTransparency = 1
innerFrame.Parent = board
corner(innerFrame, 8)
stroke(innerFrame, C.goldDark, 1, 0.6)

-- Góc trang trí vàng (4 góc)
local function mkCorner(posX, posY, sx, sy)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, 14, 0, 2)
    f.Position = UDim2.new(posX, -7, posY, -1)
    f.BackgroundColor3 = C.gold
    f.BorderSizePixel = 0
    f.Parent = board
    local v = Instance.new("Frame")
    v.Size = UDim2.new(0, 2, 0, 14)
    v.Position = UDim2.new(posX, -1, posY, -7)
    v.BackgroundColor3 = C.gold
    v.BorderSizePixel = 0
    v.Parent = board
    if sx then
        f.Position = UDim2.new(posX, -7, posY, -1)
        v.Position = UDim2.new(posX, -1, posY, -7)
    end
end

mkCorner(0, 0)
mkCorner(1, 0)
mkCorner(0, 1)
mkCorner(1, 1)

-- Header "DUCIOS"
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -40, 0, 22)
header.Position = UDim2.new(0, 20, 0, 14)
header.BackgroundTransparency = 1
header.Text = "◆  D U C I O S  ◆"
header.TextColor3 = C.gold
header.TextSize = 13
header.Font = Enum.Font.GothamBold
header.Parent = board

local line1 = Instance.new("Frame")
line1.Size = UDim2.new(0, 80, 0, 1)
line1.Position = UDim2.new(0.5, -40, 0, 44)
line1.BackgroundColor3 = C.gold
line1.BackgroundTransparency = 0.4
line1.BorderSizePixel = 0
line1.Parent = board

-- Nội dung chính
local mainText = Instance.new("TextLabel")
mainText.Size = UDim2.new(1, -40, 0, 60)
mainText.Position = UDim2.new(0, 20, 0, 54)
mainText.BackgroundTransparency = 1
mainText.Text = "KHÔNG CÓ\nNGƯỜI YÊU"
mainText.TextColor3 = C.text
mainText.TextSize = 22
mainText.Font = Enum.Font.GothamBold
mainText.TextWrapped = true
mainText.Parent = board

-- Subtext
local subText = Instance.new("TextLabel")
subText.Size = UDim2.new(1, -40, 0, 22)
subText.Position = UDim2.new(0, 20, 0, 122)
subText.BackgroundTransparency = 1
subText.Text = "buồn..."
subText.TextColor3 = C.sad
subText.TextSize = 14
subText.Font = Enum.Font.GothamMedium
subText.Font = Enum.Font.GothamItalic
subText.Parent = board

-- Footer dấu chấm cảm xúc
local footer = Instance.new("TextLabel")
footer.Size = UDim2.new(1, -40, 0, 18)
footer.Position = UDim2.new(0, 20, 1, -26)
footer.BackgroundTransparency = 1
footer.Text = "• • •   v1.0   • • •"
footer.TextColor3 = C.textMuted
footer.TextSize = 9
footer.Font = Enum.Font.GothamMedium
footer.Parent = board

--========= HEART BROKEN ICON (animation buồn) =========
local heart = Instance.new("TextLabel")
heart.Size = UDim2.new(0, 20, 0, 20)
heart.Position = UDim2.new(1, -30, 0, 12)
heart.BackgroundTransparency = 1
heart.Text = "💔"
heart.TextSize = 14
heart.Parent = board

-- Animation buồn man mác: chữ subtext nhấp nháy nhẹ
task.spawn(function()
    while board.Parent do
        if state.boardVisible and state.sadPulse then
            tween(subText, 1.5, { TextTransparency = 0.5, TextColor3 = C.sadDark })
            task.wait(1.5)
            if board.Parent then
                tween(subText, 1.5, { TextTransparency = 0, TextColor3 = C.sad })
            end
            task.wait(1.5)
        else
            task.wait(0.3)
        end
    end
end)

-- Animation trái tim đập buồn
task.spawn(function()
    while board.Parent do
        if state.boardVisible then
            tween(heart, 0.6, { TextTransparency = 0.6, Rotation = 15 })
            task.wait(0.6)
            if board.Parent then
                tween(heart, 0.6, { TextTransparency = 0, Rotation = -15 })
            end
            task.wait(0.6)
        else
            task.wait(0.3)
        end
    end
end)

--========= CONTROL PANEL (menu thu nhỏ) =========
local panel = Instance.new("Frame")
panel.Size             = UDim2.new(0, 260, 0, 100)
panel.Position         = UDim2.new(0.5, -130, 0.75, 0)
panel.BackgroundColor3 = C.bg
panel.BorderSizePixel  = 0
panel.Active           = true
panel.Draggable        = true
panel.ClipsDescendants = true
panel.Parent           = gui
corner(panel, 12)
stroke(panel, C.gold, 1.5, 0.4)
gradient(panel, C.bg, Color3.fromRGB(4, 4, 8), 90)

-- Title
local pTitle = Instance.new("TextLabel")
pTitle.Size = UDim2.new(1, 0, 0, 24)
pTitle.Position = UDim2.new(0, 0, 0, 6)
pTitle.BackgroundTransparency = 1
pTitle.Text = "DUCIOS MENU"
pTitle.TextColor3 = C.gold
pTitle.TextSize = 11
pTitle.Font = Enum.Font.GothamBold
pTitle.Parent = panel

-- Toggle button BẬT/TẮT BẢNG
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 232, 0, 34)
toggleBtn.Position = UDim2.new(0.5, -116, 0, 34)
toggleBtn.BackgroundColor3 = C.green
toggleBtn.Text = "●  BẢNG ĐEN: BẬT"
toggleBtn.TextColor3 = C.bg
toggleBtn.TextSize = 12
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = panel
corner(toggleBtn, 8)
stroke(toggleBtn, C.white, 1, 0.6)
gradient(toggleBtn, Color3.fromRGB(150, 255, 180), Color3.fromRGB(60, 200, 90), 0)

toggleBtn.Activated:Connect(function()
    state.boardVisible = not state.boardVisible
    if state.boardVisible then
        board.Visible = true
        board.BackgroundTransparency = 1
        board.GroupTransparency = 1
        tween(board, 0.3, { GroupTransparency = 0 })
        toggleBtn.Text = "●  BẢNG ĐEN: BẬT"
        toggleBtn.TextColor3 = C.bg
        toggleBtn.BackgroundColor3 = C.green
        toggleBtn.Gradient = nil
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(Color3.fromRGB(150, 255, 180), Color3.fromRGB(60, 200, 90))
        g.Parent = toggleBtn
    else
        tween(board, 0.3, { GroupTransparency = 1 }).Completed:Connect(function()
            if not state.boardVisible then board.Visible = false end
        end)
        toggleBtn.Text = "○  BẢNG ĐEN: TẮT"
        toggleBtn.TextColor3 = C.text
        toggleBtn.BackgroundColor3 = C.panelLight
        toggleBtn.Gradient = nil
        local g = Instance.new("UIGradient")
        g.Color = ColorSequence.new(Color3.fromRGB(50, 50, 70), Color3.fromRGB(30, 30, 45))
        g.Parent = toggleBtn
    end
end)

-- Nút phụ: pulse toggle
local pulseBtn = Instance.new("TextButton")
pulseBtn.Size = UDim2.new(0, 110, 0, 26)
pulseBtn.Position = UDim2.new(0, 12, 1, -34)
pulseBtn.BackgroundColor3 = C.panelLight
pulseBtn.Text = "Pulse: BẬT"
pulseBtn.TextColor3 = C.sad
pulseBtn.TextSize = 10
pulseBtn.Font = Enum.Font.GothamBold
pulseBtn.AutoButtonColor = false
pulseBtn.Parent = panel
corner(pulseBtn, 6)
stroke(pulseBtn, C.sadDark, 1, 0.5)

pulseBtn.Activated:Connect(function()
    state.sadPulse = not state.sadPulse
    pulseBtn.Text = state.sadPulse and "Pulse: BẬT" or "Pulse: TẮT"
    pulseBtn.TextColor3 = state.sadPulse and C.sad or C.textMuted
end)

-- Nút reset vị trí
local resetBtn = Instance.new("TextButton")
resetBtn.Size = UDim2.new(0, 110, 0, 26)
resetBtn.Position = UDim2.new(1, -122, 1, -34)
resetBtn.BackgroundColor3 = C.panelLight
resetBtn.Text = "↺  Reset"
resetBtn.TextColor3 = C.gold
resetBtn.TextSize = 10
resetBtn.Font = Enum.Font.GothamBold
resetBtn.AutoButtonColor = false
resetBtn.Parent = panel
corner(resetBtn, 6)
stroke(resetBtn, C.goldDark, 1, 0.5)

resetBtn.Activated:Connect(function()
    tween(board, 0.3, { Position = UDim2.new(0.5, -170, 0.35, -95) })
    tween(panel, 0.3, { Position = UDim2.new(0.5, -130, 0.75, 0) })
end)

-- Nút đóng
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -30, 0, 6)
closeBtn.BackgroundColor3 = C.panelLight
closeBtn.Text = "✕"
closeBtn.TextColor3 = C.red
closeBtn.TextSize = 12
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.Parent = panel
corner(closeBtn, 6)

closeBtn.MouseEnter:Connect(function() tween(closeBtn, 0.1, { BackgroundColor3 = C.red, TextColor3 = C.white }) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, 0.1, { BackgroundColor3 = C.panelLight, TextColor3 = C.red }) end)
closeBtn.Activated:Connect(function()
    gui:Destroy()
end)

--========= SPARKLE GOLD (nhẹ) =========
task.spawn(function()
    while gui.Parent do
        if state.boardVisible then
            tween(header, 1.5, { TextColor3 = C.goldLight })
            task.wait(1.5)
            if board.Parent then
                tween(header, 1.5, { TextColor3 = C.gold })
            end
            task.wait(1.5)
        else
            task.wait(0.5)
        end
    end
end)

--========= ENTRANCE ANIMATION =========
board.GroupTransparency = 1
panel.GroupTransparency = 1
tween(board, 0.5, { GroupTransparency = 0 })
tween(panel, 0.5, { GroupTransparency = 0 })

--========= CLEANUP =========
player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("╔═══════════════════════════════════════╗")
print("║  DUCIOS — BẢNG ĐEN 'KHÔNG CÓ NY'      ║")
print("║  Toggle BẬT/TẮT bảng đen              ║")
print("║  Kéo bảng hoặc panel để di chuyển     ║")
print("╚═══════════════════════════════════════╝")

--================================================
-- DUCIOS MENU — LIÊN QUÂN EDITION
-- Gold trim, sparkle particles, 5 tabs
--================================================

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local Lighting    = game:GetService("Lighting")
local RunService  = game:GetService("RunService")
local TweenService= game:GetService("TweenService")
local Stats       = game:GetService("Stats")

local player = Players.LocalPlayer
local pg     = player:WaitForChild("PlayerGui")

for _ = 1, 5 do
    for _, c in ipairs(pg:GetChildren()) do
        if c.Name:upper():find("DUCIOS") then pcall(function() c:Destroy() end) end
    end
    task.wait(0.05)
end

--========= PALETTE (Liên Quân gold/navy) =========
local C = {
    bg          = Color3.fromRGB(10, 14, 28),
    bgDeep      = Color3.fromRGB(6, 9, 20),
    panel       = Color3.fromRGB(18, 22, 42),
    panelLight  = Color3.fromRGB(30, 36, 62),
    panelHover  = Color3.fromRGB(44, 52, 88),
    gold        = Color3.fromRGB(240, 195, 90),
    goldLight   = Color3.fromRGB(255, 225, 140),
    goldDark    = Color3.fromRGB(180, 130, 40),
    cyan        = Color3.fromRGB(80, 200, 255),
    cyanDark    = Color3.fromRGB(40, 130, 200),
    purple      = Color3.fromRGB(150, 100, 255),
    red         = Color3.fromRGB(255, 80, 100),
    green       = Color3.fromRGB(100, 255, 140),
    text        = Color3.fromRGB(240, 235, 220),
    textDim     = Color3.fromRGB(160, 155, 175),
    textMuted   = Color3.fromRGB(105, 100, 130),
    white       = Color3.fromRGB(255, 255, 255),
}

--========= STATE =========
local state = {
    fps          = 0,
    ping         = 0,
    page         = "perf",
    espEnabled   = false,
    espDist      = 500,
    espColor     = Color3.fromRGB(240, 195, 90),
    autoAfk      = false,
    noFx         = false,
    noLighting   = false,
    lowQuality   = false,
    menuOpen     = true,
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

--========= ROOT =========
local W, H = 500, 420

local gui = Instance.new("ScreenGui")
gui.Name           = "DUCIOS_LIENQUAN"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder   = 2147483647
gui.IgnoreGuiInset = true
gui.Parent         = pg

--========= MAIN WINDOW =========
local win = Instance.new("Frame")
win.Size             = UDim2.new(0, W, 0, H)
win.Position         = UDim2.new(0.5, -W/2, 0.5, -H/2)
win.BackgroundColor3 = C.bg
win.BorderSizePixel  = 0
win.Active           = true
win.Draggable        = true
win.ClipsDescendants = true
win.Parent           = gui
corner(win, 14)
stroke(win, C.gold, 2, 0.3)
gradient(win, C.bg, C.bgDeep, 90)

--========= SPARKLE PARTICLES (bay lơ lửng trong menu) =========
local sparkleLayer = Instance.new("Frame")
sparkleLayer.Size = UDim2.fromScale(1, 1)
sparkleLayer.BackgroundTransparency = 1
sparkleLayer.ZIndex = 1
sparkleLayer.ClipsDescendants = true
sparkleLayer.Parent = win

local function makeSparkle()
    local s = Instance.new("Frame")
    s.Size = UDim2.new(0, 3, 0, 3)
    s.BackgroundColor3 = C.goldLight
    s.BorderSizePixel = 0
    s.AnchorPoint = Vector2.new(0.5, 0.5)
    s.Position = UDim2.new(math.random(), 0, math.random(), 0)
    s.ZIndex = 1
    s.Parent = sparkleLayer
    corner(s, 2)
    stroke(s, C.goldLight, 1, 0.2)

    local tw1 = tween(s, 1.2, { BackgroundTransparency = 0.7, Size = UDim2.new(0, 5, 0, 5) })
    task.delay(1.2, function()
        if s.Parent then
            tween(s, 1.2, { BackgroundTransparency = 0, Size = UDim2.new(0, 2, 0, 2) })
            task.wait(1.2)
            if s.Parent then
                tween(s, 2 + math.random()*2, {
                    Position = UDim2.new(math.random(), 0, -0.05, 0),
                }).Completed:Connect(function() s:Destroy() end)
            end
        end
    end)
end

task.spawn(function()
    while gui.Parent do
        for _ = 1, 4 do makeSparkle() end
        task.wait(0.25)
    end
end)

--========= TITLE BAR =========
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundColor3 = C.panel
titleBar.BorderSizePixel = 0
titleBar.Parent = win
corner(titleBar, 14)
local tbFix = Instance.new("Frame")
tbFix.Size = UDim2.new(1, 0, 0, 14)
tbFix.Position = UDim2.new(0, 0, 1, -14)
tbFix.BackgroundColor3 = C.panel
tbFix.BorderSizePixel = 0
tbFix.Parent = titleBar
gradient(tbFix, C.panel, C.panel, 90)

-- Ornate logo (diamond + glow)
local logoWrap = Instance.new("Frame")
logoWrap.Size = UDim2.new(0, 34, 0, 34)
logoWrap.Position = UDim2.new(0, 10, 0.5, -17)
logoWrap.BackgroundTransparency = 1
logoWrap.Parent = titleBar

local logo = Instance.new("Frame")
logo.Size = UDim2.new(0, 24, 0, 24)
logo.Position = UDim2.new(0.5, -12, 0.5, -12)
logo.BackgroundColor3 = C.gold
logo.BorderSizePixel = 0
logo.Rotation = 45
logo.Parent = logoWrap
corner(logo, 4)
gradient(logo, C.goldLight, C.goldDark, 135)
stroke(logo, C.goldLight, 1.5, 0.2)

local logoInner = Instance.new("Frame")
logoInner.Size = UDim2.new(0, 10, 0, 10)
logoInner.Position = UDim2.new(0.5, -5, 0.5, -5)
logoInner.BackgroundColor3 = C.bg
logoInner.BorderSizePixel = 0
logoInner.Rotation = 45
logoInner.Parent = logo
corner(logoInner, 2)

-- Title text
local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -240, 0, 20)
titleLbl.Position = UDim2.new(0, 52, 0, 6)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "DUCIOS"
titleLbl.TextColor3 = C.gold
titleLbl.TextSize = 14
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = titleBar

local subLbl = Instance.new("TextLabel")
subLbl.Size = UDim2.new(1, -240, 0, 14)
subLbl.Position = UDim2.new(0, 52, 0, 24)
subLbl.BackgroundTransparency = 1
subLbl.Text = "LIÊN QUÂN EDITION"
subLbl.TextColor3 = C.textDim
subLbl.TextSize = 9
subLbl.Font = Enum.Font.GothamMedium
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.Parent = titleBar

-- Window buttons
local function mkWinBtn(icon, xOff, hoverColor, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 28, 0, 28)
    b.Position = UDim2.new(1, xOff, 0.5, -14)
    b.BackgroundColor3 = C.panelLight
    b.Text = icon
    b.TextColor3 = C.textDim
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = titleBar
    corner(b, 8)
    b.MouseEnter:Connect(function() tween(b, 0.15, { BackgroundColor3 = hoverColor, TextColor3 = C.white }) end)
    b.MouseLeave:Connect(function() tween(b, 0.15, { BackgroundColor3 = C.panelLight, TextColor3 = C.textDim }) end)
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkWinBtn("▬", -70, C.panelHover, function()
    win.Visible = false
end)
mkWinBtn("✕", -38, C.red, function() gui:Destroy() end)

--========= TABS (horizontal, icon + label) =========
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 40)
tabBar.Position = UDim2.new(0, 0, 0, 44)
tabBar.BackgroundColor3 = C.bgDeep
tabBar.BorderSizePixel = 0
tabBar.Parent = win

local tabRow = Instance.new("Frame")
tabRow.Size = UDim2.new(1, -20, 1, 0)
tabRow.Position = UDim2.new(0, 10, 0, 0)
tabRow.BackgroundTransparency = 1
tabRow.Parent = tabBar

local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)
tabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
tabLayout.Parent = tabRow

local pages, tabs = {}, {}

local function createTab(icon, text, key)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 92, 0, 30)
    tabBtn.BackgroundColor3 = C.panel
    tabBtn.Text = ""
    tabBtn.AutoButtonColor = false
    tabBtn.Parent = tabRow
    corner(tabBtn, 8)
    stroke(tabBtn, C.gold, 1, 0.85)

    local ic = Instance.new("TextLabel")
    ic.Size = UDim2.new(0, 22, 1, 0)
    ic.Position = UDim2.new(0, 6, 0, 0)
    ic.BackgroundTransparency = 1
    ic.Text = icon
    ic.TextSize = 14
    ic.Parent = tabBtn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 26, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = C.textDim
    lbl.TextSize = 10
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = tabBtn

    tabBtn.MouseEnter:Connect(function()
        if state.page ~= key then
            tween(tabBtn, 0.12, { BackgroundColor3 = C.panelHover })
        end
    end)
    tabBtn.MouseLeave:Connect(function()
        if state.page ~= key then
            tween(tabBtn, 0.12, { BackgroundColor3 = C.panel })
        end
    end)

    tabs[key] = { btn = tabBtn, icon = ic, lbl = lbl }

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -20, 1, -12)
    page.Position = UDim2.new(0, 10, 0, 6)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = C.gold
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = pagesContent

    local pl = Instance.new("UIListLayout")
    pl.Padding = UDim.new(0, 6)
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    pl.Parent = page

    pages[key] = page

    tabBtn.Activated:Connect(function()
        state.page = key
        switchPage(key)
    end)
end

--========= CONTENT AREA =========
local pagesContent = Instance.new("Frame")
pagesContent.Size = UDim2.new(1, 0, 1, -44 - 40 - 32)
pagesContent.Position = UDim2.new(0, 0, 0, 44 + 40)
pagesContent.BackgroundColor3 = C.bg
pagesContent.BorderSizePixel = 0
pagesContent.Parent = win

local function switchPage(key)
    for k, p in pairs(pages) do p.Visible = (k == key) end
    for k, t in pairs(tabs) do
        if k == key then
            tween(t.btn, 0.15, { BackgroundColor3 = C.gold })
            tween(t.lbl, 0.15, { TextColor3 = C.bgDeep })
            tween(t.icon, 0.15, { TextColor3 = C.bgDeep })
        else
            tween(t.btn, 0.15, { BackgroundColor3 = C.panel })
            tween(t.lbl, 0.15, { TextColor3 = C.textDim })
            tween(t.icon, 0.15, { TextColor3 = C.textDim })
        end
    end
    -- Fade in page content
    local pg2 = pages[key]
    if pg2 then
        pg2.GroupTransparency = 1
        tween(pg2, 0.2, { GroupTransparency = 0 })
    end
end

--========= FOOTER =========
local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, 0, 0, 32)
footer.Position = UDim2.new(0, 0, 1, -32)
footer.BackgroundColor3 = C.bgDeep
footer.BorderSizePixel = 0
footer.Parent = win

local fpsLbl = Instance.new("TextLabel")
fpsLbl.Size = UDim2.new(0, 120, 1, 0)
fpsLbl.Position = UDim2.new(0, 12, 0, 0)
fpsLbl.BackgroundTransparency = 1
fpsLbl.Text = "● FPS --"
fpsLbl.TextColor3 = C.green
fpsLbl.TextSize = 10
fpsLbl.Font = Enum.Font.GothamBold
fpsLbl.TextXAlignment = Enum.TextXAlignment.Left
fpsLbl.Parent = footer

local pingLbl = Instance.new("TextLabel")
pingLbl.Size = UDim2.new(0, 120, 1, 0)
pingLbl.Position = UDim2.new(0, 140, 0, 0)
pingLbl.BackgroundTransparency = 1
pingLbl.Text = "● PING --"
pingLbl.TextColor3 = C.cyan
pingLbl.TextSize = 10
pingLbl.Font = Enum.Font.GothamBold
pingLbl.TextXAlignment = Enum.TextXAlignment.Left
pingLbl.Parent = footer

local hintLbl = Instance.new("TextLabel")
hintLbl.Size = UDim2.new(0, 180, 1, 0)
hintLbl.Position = UDim2.new(1, -190, 0, 0)
hintLbl.BackgroundTransparency = 1
hintLbl.Text = "RightShift ẩn · Esc hiện"
hintLbl.TextColor3 = C.textMuted
hintLbl.TextSize = 9
hintLbl.Font = Enum.Font.GothamMedium
hintLbl.TextXAlignment = Enum.TextXAlignment.Right
hintLbl.Parent = footer

--========= UI COMPONENTS =========
local function mkSection(parent, text, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 24)
    f.BackgroundTransparency = 1
    f.LayoutOrder = order
    f.Parent = parent

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 6, 0, 6)
    dot.Position = UDim2.new(0, 4, 0.5, -3)
    dot.BackgroundColor3 = C.gold
    dot.BorderSizePixel = 0
    dot.Parent = f
    corner(dot, 3)
    stroke(dot, C.goldLight, 1, 0.3)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -20, 1, 0)
    l.Position = UDim2.new(0, 18, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.goldLight
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f
end

local function mkToggle(parent, text, default, cb, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = C.panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    corner(row, 8)
    stroke(row, C.gold, 1, 0.85)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 1, 0)
    l.Position = UDim2.new(0, 14, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.text
    l.TextSize = 11
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = row

    local tg = Instance.new("TextButton")
    tg.Size = UDim2.new(0, 46, 0, 22)
    tg.Position = UDim2.new(1, -56, 0.5, -11)
    tg.BackgroundColor3 = default and C.gold or C.panelLight
    tg.Text = ""
    tg.AutoButtonColor = false
    tg.Parent = row
    corner(tg, 11)
    stroke(tg, C.gold, 1, 0.5)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = default and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = C.white
    knob.BorderSizePixel = 0
    knob.Parent = tg
    corner(knob, 9)

    local on = default
    tg.Activated:Connect(function()
        on = not on
        tween(tg, 0.15, { BackgroundColor3 = on and C.gold or C.panelLight })
        tween(knob, 0.15, { Position = on and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9) })
        if cb then cb(on) end
    end)
end

local function mkSlider(parent, text, min, max, default, cb, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 50)
    row.BackgroundColor3 = C.panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    corner(row, 8)
    stroke(row, C.gold, 1, 0.85)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 0, 20)
    l.Position = UDim2.new(0, 14, 0, 4)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.text
    l.TextSize = 11
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = row

    local valL = Instance.new("TextLabel")
    valL.Size = UDim2.new(0, 54, 0, 20)
    valL.Position = UDim2.new(1, -68, 0, 4)
    valL.BackgroundTransparency = 1
    valL.Text = tostring(default)
    valL.TextColor3 = C.gold
    valL.TextSize = 11
    valL.Font = Enum.Font.GothamBold
    valL.TextXAlignment = Enum.TextXAlignment.Right
    valL.Parent = row

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -28, 0, 6)
    bar.Position = UDim2.new(0, 14, 1, -16)
    bar.BackgroundColor3 = C.panelLight
    bar.BorderSizePixel = 0
    bar.Parent = row
    corner(bar, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = C.gold
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 3)
    gradient(fill, C.goldLight, C.goldDark, 0)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    local dragging = false
    local function setX(x)
        local a = bar.AbsolutePosition.X
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local p = math.clamp((x - a) / w, 0, 1)
        local v = math.floor(min + (max - min) * p)
        fill.Size = UDim2.new(p, 0, 1, 0)
        valL.Text = tostring(v)
        if cb then cb(v) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            setX(i.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setX(i.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function mkButton(parent, text, cb, order, primary)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34)
    b.BackgroundColor3 = primary and C.gold or C.panel
    b.Text = text
    b.TextColor3 = primary and C.bgDeep or C.text
    b.TextSize = 11
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.LayoutOrder = order
    b.Parent = parent
    corner(b, 8)
    stroke(b, primary and C.goldLight or C.gold, 1, 0.5)
    if primary then gradient(b, C.goldLight, C.gold, 0) end

    b.MouseEnter:Connect(function()
        tween(b, 0.12, { BackgroundColor3 = primary and C.goldLight or C.panelHover })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.12, { BackgroundColor3 = primary and C.gold or C.panel })
    end)
    b.Activated:Connect(function() if cb then cb() end end)
end

--========= CREATE TABS =========
createTab("⚡", "Boost",   "perf")
createTab("👁", "ESP",     "esp")
createTab("🤖", "Auto",    "auto")
createTab("⚙", "Config",  "cfg")
createTab("ℹ", "Info",    "info")

--========= TAB: PERF =========
local ord = 1
local pPerf = pages.perf

mkSection(pPerf, "TỐI ƯU HIỆU SUẤT", ord); ord = ord + 1

mkToggle(pPerf, "Tắt ParticleEmitter (toàn map)", false, function(on)
    state.noFx = on
    task.spawn(function()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Smoke") or d:IsA("Fire") then
                pcall(function() d.Enabled = not on end)
            end
        end
    end)
end, ord); ord = ord + 1

mkToggle(pPerf, "Tắt hiệu ứng Lighting", false, function(on)
    state.noLighting = on
    for _, c in ipairs(Lighting:GetChildren()) do
        if c:IsA("PostEffect") then c.Enabled = not on end
    end
end, ord); ord = ord + 1

mkToggle(pPerf, "Chất lượng thấp (Quality 1)", false, function(on)
    state.lowQuality = on
    pcall(function() settings().Rendering.QualityLevel = on and 1 or 7 end)
end, ord); ord = ord + 1

mkButton(pPerf, "🔥  Clear toàn bộ effects ngay", function()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") then
            pcall(function() d.Enabled = false end)
        end
    end
end, ord); ord = ord + 1

--========= TAB: ESP =========
ord = 1
local pEsp = pages.esp

mkSection(pEsp, "ESP NGƯỜI CHƠI", ord); ord = ord + 1

mkToggle(pEsp, "Bật ESP (Highlight)", false, function(on)
    state.espEnabled = on
    if not on then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl.Character and pl.Character:FindFirstChild("DUCIOS_ESP") then
                pl.Character.DUCIOS_ESP:Destroy()
            end
        end
    end
end, ord); ord = ord + 1

mkSlider(pEsp, "Tầm ESP (studs)", 50, 2000, 500, function(v) state.espDist = v end, ord); ord = ord + 1

mkSection(pEsp, "MÀU ESP", ord); ord = ord + 1

local colorRow = Instance.new("Frame")
colorRow.Size = UDim2.new(1, 0, 0, 32)
colorRow.BackgroundTransparency = 1
colorRow.LayoutOrder = ord; ord = ord + 1
colorRow.Parent = pEsp
local cl = Instance.new("UIListLayout")
cl.FillDirection = Enum.FillDirection.Horizontal
cl.Padding = UDim.new(0, 6)
cl.Parent = colorRow

for _, col in ipairs({
    { name = "Vàng",  color = Color3.fromRGB(240, 195, 90) },
    { name = "Cyan",  color = Color3.fromRGB(80, 200, 255) },
    { name = "Đỏ",    color = Color3.fromRGB(255, 80, 100) },
    { name = "Xanh",  color = Color3.fromRGB(100, 255, 140) },
    { name = "Tím",   color = Color3.fromRGB(150, 100, 255) },
}) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 84, 0, 28)
    b.BackgroundColor3 = C.panel
    b.Text = col.name
    b.TextColor3 = col.color
    b.TextSize = 10
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = colorRow
    corner(b, 6)
    stroke(b, col.color, 1.5, 0.4)
    b.MouseEnter:Connect(function() tween(b, 0.1, { BackgroundColor3 = C.panelHover }) end)
    b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = C.panel }) end)
    b.Activated:Connect(function() state.espColor = col.color end)
end

--========= TAB: AUTO =========
ord = 1
local pAuto = pages.auto

mkSection(pAuto, "CHỐNG TREO", ord); ord = ord + 1

mkToggle(pAuto, "Anti-AFK (chống bị kick idle)", false, function(on)
    state.autoAfk = on
end, ord); ord = ord + 1

mkSection(pAuto, "AUTO FARM (SKELETON)", ord); ord = ord + 1

local warn = Instance.new("Frame")
warn.Size = UDim2.new(1, 0, 0, 70)
warn.BackgroundColor3 = Color3.fromRGB(30, 20, 35)
warn.BorderSizePixel = 0
warn.LayoutOrder = ord; ord = ord + 1
warn.Parent = pAuto
corner(warn, 8)
stroke(warn, C.red, 1, 0.5)

local wl = Instance.new("TextLabel")
wl.Size = UDim2.new(1, -20, 1, 0)
wl.Position = UDim2.new(0, 10, 0, 0)
wl.BackgroundTransparency = 1
wl.Text = "⚠ Auto Farm chưa hoạt động.\nBlox Fruits đổi tên remote mỗi update — bạn cần tự dò\ntrong executor rồi điền vào script."
wl.TextColor3 = Color3.fromRGB(255, 180, 180)
wl.TextSize = 10
wl.Font = Enum.Font.GothamMedium
wl.TextWrapped = true
wl.TextXAlignment = Enum.TextXAlignment.Left
wl.TextYAlignment = Enum.TextYAlignment.Center
wl.Parent = warn

mkButton(pAuto, "📋  Copy hướng dẫn dò remote", function()
    if setclipboard then
        setclipboard([[
-- Dán vào executor, chạy khi đang trong game:
for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
        print(d:GetFullName())
    end
end
        ]])
        if notify then notify("Đã copy hướng dẫn vào clipboard") end
    end
end, ord); ord = ord + 1

--========= TAB: CONFIG ==========
ord = 1
local pCfg = pages.cfg

mkSection(pCfg, "GIAO DIỆN", ord); ord = ord + 1

mkSlider(pCfg, "Độ trong suốt menu (%)", 0, 100, 0, function(v)
    win.BackgroundTransparency = v / 100 * 0.7
end, ord); ord = ord + 1

mkButton(pCfg, "↺  Reset vị trí menu về giữa", function()
    tween(win, 0.3, { Position = UDim2.new(0.5, -W/2, 0.5, -H/2) })
end, ord); ord = ord + 1

mkSection(pCfg, "PHÍM TẮT", ord); ord = ord + 1

local keysInfo = Instance.new("Frame")
keysInfo.Size = UDim2.new(1, 0, 0, 50)
keysInfo.BackgroundColor3 = C.panel
keysInfo.BorderSizePixel = 0
keysInfo.LayoutOrder = ord; ord = ord + 1
keysInfo.Parent = pCfg
corner(keysInfo, 8)
stroke(keysInfo, C.gold, 1, 0.85)

local k1 = Instance.new("TextLabel")
k1.Size = UDim2.new(1, -20, 0, 20)
k1.Position = UDim2.new(0, 12, 0, 6)
k1.BackgroundTransparency = 1
k1.Text = "• RightShift — Ẩn / hiện menu"
k1.TextColor3 = C.text
k1.TextSize = 10
k1.Font = Enum.Font.GothamMedium
k1.TextXAlignment = Enum.TextXAlignment.Left
k1.Parent = keysInfo

local k2 = Instance.new("TextLabel")
k2.Size = UDim2.new(1, -20, 0, 20)
k2.Position = UDim2.new(0, 12, 0, 24)
k2.BackgroundTransparency = 1
k2.Text = "• Kéo thanh tiêu đề để di chuyển menu"
k2.TextColor3 = C.text
k2.TextSize = 10
k2.Font = Enum.Font.GothamMedium
k2.TextXAlignment = Enum.TextXAlignment.Left
k2.Parent = keysInfo

--========= TAB: INFO ==========
ord = 1
local pInfo = pages.info

mkSection(pInfo, "THÔNG TIN HỆ THỐNG", ord); ord = ord + 1

local infoFrame = Instance.new("Frame")
infoFrame.Size = UDim2.new(1, 0, 0, 110)
infoFrame.BackgroundColor3 = C.panel
infoFrame.BorderSizePixel = 0
infoFrame.LayoutOrder = ord; ord = ord + 1
infoFrame.Parent = pInfo
corner(infoFrame, 8)
stroke(infoFrame, C.gold, 1, 0.85)

local function mkInfoRow(y, text, color)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -24, 0, 20)
    l.Position = UDim2.new(0, 12, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or C.text
    l.TextSize = 11
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = infoFrame
    return l
end

local fpsInfo = mkInfoRow(10, "FPS: --", C.green)
local pingInfo = mkInfoRow(32, "Ping: -- ms", C.cyan)
local playerInfo = mkInfoRow(54, "Player: " .. player.Name, C.gold)
local playersInfo = mkInfoRow(76, "Server: -- người", C.text)

mkSection(pInfo, "VỀ DUCIOS", ord); ord = ord + 1

local about = Instance.new("TextLabel")
about.Size = UDim2.new(1, 0, 0, 80)
about.BackgroundTransparency = 1
about.Text = "DUCIOS LIÊN QUÂN EDITION v1.0\n\nUI: Gold theme + sparkle animation\nTabs: Boost · ESP · Auto · Config · Info"
about.TextColor3 = C.textDim
about.TextSize = 10
about.Font = Enum.Font.GothamMedium
about.TextWrapped = true
about.TextXAlignment = Enum.TextXAlignment.Left
about.LayoutOrder = ord; ord = ord + 1
about.Parent = pInfo

--========= FPS + PING LOOP =========
local frameTimes = {}
RunService.RenderStepped:Connect(function(dt)
    table.insert(frameTimes, dt)
    if #frameTimes > 60 then table.remove(frameTimes, 1) end
    local sum = 0
    for _, t in ipairs(frameTimes) do sum = sum + t end
    state.fps = math.floor(#frameTimes / sum)
    fpsLbl.Text = "● FPS " .. state.fps
    fpsInfo.Text = "FPS: " .. state.fps

    -- Ping (update every ~1s using Stats)
    pcall(function()
        local ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
        if ping then
            state.ping = math.floor(ping)
            pingLbl.Text = "● PING " .. state.ping .. "ms"
            pingInfo.Text = "Ping: " .. state.ping .. " ms"
        end
    end)

    playersInfo.Text = "Server: " .. #Players:GetPlayers() .. " người"
end)

--========= ESP LOOP =========
RunService.Heartbeat:Connect(function()
    if not state.espEnabled then return end
    local cam = workspace.CurrentCamera
    if not cam then return end
    local myHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not myHrp then return end
    local myPos = myHrp.Position

    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= player and pl.Character then
            local char = pl.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local dist = (hrp.Position - myPos).Magnitude
                local hl = char:FindFirstChild("DUCIOS_ESP")
                if dist <= state.espDist then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "DUCIOS_ESP"
                        hl.FillColor = state.espColor
                        hl.OutlineColor = C.goldLight
                        hl.FillTransparency = 0.55
                        hl.OutlineTransparency = 0
                        hl.Parent = char
                    else
                        hl.FillColor = state.espColor
                    end
                elseif hl then
                    hl:Destroy()
                end
            end
        end
    end
end)

--========= ANTI-AFK LOOP ==========
task.spawn(function()
    while task.wait(0.5) do
        if state.autoAfk then
            pcall(function()
                local vim = game:GetService("VirtualUser")
                vim:CaptureController()
                vim:ClickButton2(Vector2.new())
            end)
        end
    end
end)

--========= SPARKLE GLOW ON GOLD ELEMENTS =========
task.spawn(function()
    while gui.Parent do
        tween(logo, 1.5, { BackgroundColor3 = C.goldLight })
        task.wait(1.5)
        if logo.Parent then
            tween(logo, 1.5, { BackgroundColor3 = C.gold })
        end
        task.wait(1.5)
    end
end)

--========= KEYBOARD =========
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        state.menuOpen = not state.menuOpen
        win.Visible = state.menuOpen
    end
end)

--========= INIT =========
switchPage("perf")

-- Entrance animation
win.Size = UDim2.new(0, 0, 0, 0)
tween(win, 0.35, { Size = UDim2.new(0, W, 0, H) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("╔══════════════════════════════════════╗")
print("║  DUCIOS — LIÊN QUÂN EDITION v1.0     ║")
print("║  Gold sparkle theme · 5 tabs         ║")
print("║  RightShift: ẩn/hiện                 ║")
print("╚══════════════════════════════════════╝")

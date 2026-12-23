--================================================
-- DUCIOS MUSIC v4 — Beautiful UI + Minimize/Close
--================================================

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService  = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService   = game:GetService("RunService")

local player = Players.LocalPlayer
local pg     = player:WaitForChild("PlayerGui")

for _ = 1, 5 do
    for _, c in ipairs(pg:GetChildren()) do
        if c.Name:upper():find("DUCIOS") then pcall(function() c:Destroy() end) end
    end
    task.wait(0.05)
end

--========= COLOR PALETTE =========
local C = {
    bg          = Color3.fromRGB(18, 16, 26),
    bgDeep      = Color3.fromRGB(12, 10, 18),
    panel       = Color3.fromRGB(26, 23, 38),
    panelLight  = Color3.fromRGB(36, 32, 52),
    panelHover  = Color3.fromRGB(48, 42, 68),
    accent      = Color3.fromRGB(155, 95, 255),
    accentLight = Color3.fromRGB(190, 140, 255),
    accentDark  = Color3.fromRGB(95, 55, 170),
    text        = Color3.fromRGB(235, 232, 245),
    textDim     = Color3.fromRGB(150, 145, 170),
    textMuted   = Color3.fromRGB(110, 105, 130),
    success     = Color3.fromRGB(120, 255, 160),
    danger      = Color3.fromRGB(255, 100, 120),
    sc          = Color3.fromRGB(255, 105, 65),
    white       = Color3.fromRGB(255, 255, 255),
}

--========= STATE =========
local state = {
    tracks = {}, currentIndex = 0, isPlaying = false, volume = 0.5,
    page = "home", query = "",
    searchHistory = {},
    minimized = false,
    scLinks = {
        "https://m.soundcloud.com/artist/chill-lofi",
        "https://m.soundcloud.com/artist/deep-house",
    },
    bookmarks = {
        { id = "1837879083", name = "Chill Vibes" },
        { id = "1837879789", name = "Lo-fi Study" },
        { id = "1837475963", name = "Deep House"  },
        { id = "1837628490", name = "Trap Nation" },
    },
    suggestions = { "lofi", "chill", "house", "trap", "edm", "remix", "piano", "jazz", "hip hop", "pop" },
}

local audio = Instance.new("Sound")
audio.Volume = state.volume
audio.Parent = SoundService

--========= HELPERS =========
local fmtTime = function(s)
    s = math.floor(s or 0)
    return string.format("%d:%02d", math.floor(s/60), s % 60)
end

local function tween(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local function addCorner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = p
    return c
end

local function addStroke(p, color, thick, trans)
    local s = Instance.new("UIStroke")
    s.Color = color or C.accent
    s.Thickness = thick or 1
    s.Transparency = trans or 0.5
    s.Parent = p
    return s
end

local function addGradient(p, c1, c2, rot, trans)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Rotation = rot or 0
    g.Transparency = trans or NumberSequence.new(0)
    g.Parent = p
    return g
end

local refreshPage, updateBar, doSearch, setMinimized

local function playIndex(i)
    local t = state.tracks[i]
    if not t then return end
    state.currentIndex = i
    audio:Stop()
    audio.SoundId = "rbxassetid://" .. tostring(t.id)
    audio.Looped = false
    audio:Play()
    state.isPlaying = true
    if refreshPage then refreshPage() end
    if updateBar   then updateBar()   end
end

local function playDirect(id, name)
    state.tracks = { { id = tostring(id), name = name or ("Track " .. id) } }
    playIndex(1)
    state.page = "playing"
    if refreshPage then refreshPage() end
end

local function togglePlay()
    if audio.SoundId == "" then return end
    if audio.IsPlaying then audio:Pause(); state.isPlaying = false
    else audio:Resume(); state.isPlaying = true end
    if updateBar then updateBar() end
    if state.page == "playing" and refreshPage then refreshPage() end
end

local function nextTrack()
    if #state.tracks == 0 then return end
    local i = state.currentIndex + 1
    if i > #state.tracks then audio:Stop(); state.isPlaying = false
    else playIndex(i) end
    if updateBar then updateBar() end
end

local function prevTrack()
    if #state.tracks == 0 then return end
    local i = state.currentIndex - 1
    if i < 1 then i = #state.tracks end
    playIndex(i)
end

audio.Ended:Connect(nextTrack)

doSearch = function(query)
    query = query:gsub("^%s+", ""):gsub("%s+$", "")
    if query == "" then return end
    state.query = query
    state.tracks = {}
    for i, h in ipairs(state.searchHistory) do
        if h == query then table.remove(state.searchHistory, i); break end
    end
    table.insert(state.searchHistory, 1, query)
    if #state.searchHistory > 5 then table.remove(state.searchHistory) end

    local ok, raw = pcall(function()
        return game:HttpGet(
            "https://apis.roblox.com/toolbox-service/v1/marketplace/3?limit=30&keyword="
            .. HttpService:UrlEncode(query))
    end)
    if ok and raw then
        local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok2 and type(data) == "table" then
            for _, it in ipairs(data.data or {}) do
                local id = (it.asset and it.asset.id) or it.id or it.assetId
                local nm = it.name or it.Name or "Track"
                if id then table.insert(state.tracks, { id = tostring(id), name = nm }) end
            end
        end
    end
    if #state.tracks == 0 then
        for _, b in ipairs(state.bookmarks) do
            if b.name:lower():find(query:lower(), 1, true) then table.insert(state.tracks, b) end
        end
    end
    state.page = "search"
    if refreshPage then refreshPage() end
end

local function parseSC(url)
    url = url:gsub("^%s+", ""):gsub("%s+$", "")
    if not url:lower():find("soundcloud%.com") then return nil end
    local slug = url:match("soundcloud%.com/[^/]+/([^/?#]+)")
    if not slug then return nil end
    return slug:gsub("%-", " "):gsub("_", " ")
end

--========= GUI ROOT =========
local W, H = 440, 420
local PILL = 56

local gui = Instance.new("ScreenGui")
gui.Name           = "DUCIOS_MUSIC_V4"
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
addCorner(win, 14)
addStroke(win, C.accent, 1.5, 0.55)
addGradient(win, C.bg, C.bgDeep, 90)

--========= TITLE BAR =========
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.BackgroundColor3 = C.panel
titleBar.BorderSizePixel = 0
titleBar.Parent = win
addCorner(titleBar, 14)
local tbFix = Instance.new("Frame")
tbFix.Size = UDim2.new(1, 0, 0, 12); tbFix.Position = UDim2.new(0, 0, 1, -12)
tbFix.BackgroundColor3 = C.panel; tbFix.BorderSizePixel = 0; tbFix.Parent = titleBar
addGradient(tbFix, C.panel, C.panel, 90)

-- Logo dots
local logoDots = Instance.new("Frame")
logoDots.Size = UDim2.new(0, 28, 0, 28)
logoDots.Position = UDim2.new(0, 8, 0.5, -14)
logoDots.BackgroundTransparency = 1
logoDots.Parent = titleBar

for i = 1, 3 do
    local d = Instance.new("Frame")
    d.Size = UDim2.new(0, 7, 0, 7)
    d.Position = UDim2.new(0, (i-1)*8, 0.5, -3.5 + math.sin(i*2)*3)
    d.BackgroundColor3 = C.accent
    d.BorderSizePixel = 0
    d.Parent = logoDots
    addCorner(d, 4)
    addStroke(d, C.accentLight, 1, 0.7)
end

local tabLbl = Instance.new("TextLabel")
tabLbl.Size = UDim2.new(1, -220, 1, 0)
tabLbl.Position = UDim2.new(0, 44, 0, 0)
tabLbl.BackgroundTransparency = 1
tabLbl.Text = "DUCIOS Music"
tabLbl.TextColor3 = C.text
tabLbl.TextSize = 12
tabLbl.Font = Enum.Font.GothamBold
tabLbl.TextXAlignment = Enum.TextXAlignment.Left
tabLbl.Parent = titleBar

local verLbl = Instance.new("TextLabel")
verLbl.Size = UDim2.new(0, 40, 1, 0)
verLbl.Position = UDim2.new(1, -170, 0, 0)
verLbl.BackgroundTransparency = 1
verLbl.Text = "v4.0"
verLbl.TextColor3 = C.textMuted
verLbl.TextSize = 9
verLbl.Font = Enum.Font.GothamMedium
verLbl.Parent = titleBar

-- Window controls
local function mkWinBtn(icon, xOff, hoverColor, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 24, 0, 24)
    b.Position = UDim2.new(1, xOff, 0.5, -12)
    b.BackgroundColor3 = C.panelLight
    b.Text = icon
    b.TextColor3 = C.textDim
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = titleBar
    addCorner(b, 6)
    b.MouseEnter:Connect(function()
        tween(b, 0.15, { BackgroundColor3 = hoverColor, TextColor3 = C.white })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.15, { BackgroundColor3 = C.panelLight, TextColor3 = C.textDim })
    end)
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkWinBtn("▬", -85, C.accentDark, function() setMinimized(true) end)
mkWinBtn("✕", -54, C.danger, function() gui:Destroy() end)

--========= ADDRESS BAR =========
local addr = Instance.new("Frame")
addr.Size = UDim2.new(1, 0, 0, 32)
addr.Position = UDim2.new(0, 0, 0, 34)
addr.BackgroundColor3 = C.bgDeep
addr.BorderSizePixel = 0
addr.Parent = win

local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, -16, 0, 24)
urlBox.Position = UDim2.new(0, 8, 0.5, -12)
urlBox.BackgroundColor3 = C.panel
urlBox.Text = ""
urlBox.PlaceholderText = "🔗  Dán rbxassetid://ID hoặc link soundcloud"
urlBox.TextColor3 = C.text
urlBox.PlaceholderColor3 = C.textMuted
urlBox.TextSize = 10
urlBox.Font = Enum.Font.GothamMedium
urlBox.ClearTextOnFocus = false
urlBox.Parent = addr
addCorner(urlBox, 12)
addStroke(urlBox, C.accent, 1, 0.8)

urlBox.Focused:Connect(function()
    tween(urlBox, 0.15, { BackgroundColor3 = C.panelLight })
end)
urlBox.FocusLost:Connect(function(enter)
    tween(urlBox, 0.15, { BackgroundColor3 = C.panel })
    if not enter then return end
    local u = urlBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    if u == "" then return end
    local id = u:match("rbxassetid://(%d+)") or u:match("^(%d+)$")
    if id then playDirect(id); urlBox.Text = ""; return end
    if u:lower():find("soundcloud%.com") then
        local q = parseSC(u)
        if q then urlBox.Text = ""; doSearch(q) end
        return
    end
    urlBox.Text = ""; doSearch(u)
end)

--========= SIDE TABS (icons only, compact) =========
local sideRow = Instance.new("Frame")
sideRow.Size = UDim2.new(1, 0, 0, 32)
sideRow.Position = UDim2.new(0, 0, 0, 66)
sideRow.BackgroundColor3 = C.bgDeep
sideRow.BorderSizePixel = 0
sideRow.Parent = win

local sideTabs = {}
local function mkSideTab(icon, x, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 100, 0, 24)
    b.Position = UDim2.new(0, x, 0.5, -12)
    b.BackgroundColor3 = C.panel
    b.Text = icon
    b.TextColor3 = C.textDim
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = sideRow
    addCorner(b, 6)
    b.MouseEnter:Connect(function()
        if sideTabs[key] and sideTabs[key].BackgroundColor3 ~= C.accent then
            tween(b, 0.12, { BackgroundColor3 = C.panelHover })
        end
    end)
    b.MouseLeave:Connect(function()
        if sideTabs[key] and sideTabs[key].BackgroundColor3 ~= C.accent then
            tween(b, 0.12, { BackgroundColor3 = C.panel })
        end
    end)
    b.Activated:Connect(function() if cb then cb() end end)
    sideTabs[key] = b
end

local function highlightTab(key)
    for k, b in pairs(sideTabs) do
        tween(b, 0.15, { BackgroundColor3 = C.panel, TextColor3 = C.textDim })
    end
    if sideTabs[key] then
        tween(sideTabs[key], 0.15, { BackgroundColor3 = C.accent, TextColor3 = C.white })
    end
end

mkSideTab("🏠", 8, "home", function() state.page = "home"; if refreshPage then refreshPage() end end)
mkSideTab("🔍", 112, "search", function() state.page = "search"; if refreshPage then refreshPage() end end)
mkSideTab("☁️", 216, "sc", function() state.page = "sc"; if refreshPage then refreshPage() end end)
mkSideTab("🎵", 320, "playing", function()
    if state.currentIndex > 0 then state.page = "playing"; if refreshPage then refreshPage() end end
end)

--========= CONTENT =========
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -98 - 68)
content.Position = UDim2.new(0, 0, 0, 98)
content.BackgroundColor3 = C.bg
content.BorderSizePixel = 0
content.Parent = win

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -16, 1, -12)
scroll.Position = UDim2.new(0, 8, 0, 6)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = C.accent
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = content

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

--========= PLAYER BAR =========
local pbar = Instance.new("Frame")
pbar.Size = UDim2.new(1, 0, 0, 68)
pbar.Position = UDim2.new(0, 0, 1, -68)
pbar.BackgroundColor3 = C.panel
pbar.BorderSizePixel = 0
pbar.Parent = win
addCorner(pbar, 14)
local pbFix = Instance.new("Frame")
pbFix.Size = UDim2.new(1, 0, 0, 14); pbFix.Position = UDim2.new(0, 0, 0, 0)
pbFix.BackgroundColor3 = C.panel; pbFix.BorderSizePixel = 0; pbFix.Parent = pbar

-- Now playing album art placeholder (small)
local artBox = Instance.new("Frame")
artBox.Size = UDim2.new(0, 44, 0, 44)
artBox.Position = UDim2.new(0, 12, 0, 8)
artBox.BackgroundColor3 = C.accent
artBox.BorderSizePixel = 0
artBox.Parent = pbar
addCorner(artBox, 8)
addGradient(artBox, C.accent, C.accentDark, 45)

local artIcon = Instance.new("TextLabel")
artIcon.Size = UDim2.fromScale(1, 1)
artIcon.BackgroundTransparency = 1
artIcon.Text = "🎵"
artIcon.TextColor3 = C.white
artIcon.TextSize = 22
artIcon.Parent = artBox

local nowName = Instance.new("TextLabel")
nowName.Size = UDim2.new(0, 120, 0, 16)
nowName.Position = UDim2.new(0, 64, 0, 10)
nowName.BackgroundTransparency = 1
nowName.Text = "Chưa phát gì"
nowName.TextColor3 = C.text
nowName.TextSize = 11
nowName.Font = Enum.Font.GothamBold
nowName.TextXAlignment = Enum.TextXAlignment.Left
nowName.TextTruncate = Enum.TextTruncate.AtEnd
nowName.Parent = pbar

local nowArtist = Instance.new("TextLabel")
nowArtist.Size = UDim2.new(0, 120, 0, 14)
nowArtist.Position = UDim2.new(0, 64, 0, 26)
nowArtist.BackgroundTransparency = 1
nowArtist.Text = "DUCIOS"
nowArtist.TextColor3 = C.textMuted
nowArtist.TextSize = 9
nowArtist.Font = Enum.Font.GothamMedium
nowArtist.TextXAlignment = Enum.TextXAlignment.Left
nowArtist.Parent = pbar

-- Controls
local ctrls = Instance.new("Frame")
ctrls.Size = UDim2.new(0, 120, 0, 36)
ctrls.Position = UDim2.new(0, 188, 0, 6)
ctrls.BackgroundTransparency = 1
ctrls.Parent = pbar

local function mkCtrl(icon, x, cb, sz, primary)
    sz = sz or 28
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, sz, 0, sz)
    b.Position = UDim2.new(0, x, 0.5, -sz/2)
    b.BackgroundColor3 = primary and C.accent or C.panelLight
    b.Text = icon
    b.TextColor3 = primary and C.white or C.textDim
    b.TextSize = sz >= 34 and 14 or 12
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = false
    b.Parent = ctrls
    addCorner(b, sz/2)
    if primary then addStroke(b, C.accentLight, 1, 0.7) end
    b.MouseEnter:Connect(function()
        tween(b, 0.12, { BackgroundColor3 = primary and C.accentLight or C.panelHover })
    end)
    b.MouseLeave:Connect(function()
        tween(b, 0.12, { BackgroundColor3 = primary and C.accent or C.panelLight })
    end)
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkCtrl("⏮", 0, prevTrack, 26)
local playBtn = mkCtrl("▶", 40, togglePlay, 36, true)
mkCtrl("⏭", 88, nextTrack, 26)

-- Seek bar
local seekBar = Instance.new("Frame")
seekBar.Size = UDim2.new(1, -16, 0, 5)
seekBar.Position = UDim2.new(0, 8, 0, 48)
seekBar.BackgroundColor3 = C.panelLight
seekBar.BorderSizePixel = 0
seekBar.Parent = pbar
addCorner(seekBar, 3)

local seekFill = Instance.new("Frame")
seekFill.Size = UDim2.new(0, 0, 1, 0)
seekFill.BackgroundColor3 = C.accent
seekFill.BorderSizePixel = 0
seekFill.Parent = seekBar
addCorner(seekFill, 3)
addGradient(seekFill, C.accent, C.accentLight, 0)

local curT = Instance.new("TextLabel")
curT.Size = UDim2.new(0, 34, 0, 12)
curT.Position = UDim2.new(0, 8, 1, -14)
curT.BackgroundTransparency = 1
curT.Text = "0:00"
curT.TextColor3 = C.textMuted
curT.TextSize = 9
curT.Font = Enum.Font.GothamMedium
curT.Parent = pbar

local durT = Instance.new("TextLabel")
durT.Size = UDim2.new(0, 34, 0, 12)
durT.Position = UDim2.new(1, -42, 1, -14)
durT.BackgroundTransparency = 1
durT.Text = "0:00"
durT.TextColor3 = C.textMuted
durT.TextSize = 9
durT.Font = Enum.Font.GothamMedium
durT.TextXAlignment = Enum.TextXAlignment.Right
durT.Parent = pbar

-- Volume pill
local volPill = Instance.new("TextButton")
volPill.Size = UDim2.new(0, 44, 0, 20)
volPill.Position = UDim2.new(1, -54, 0, 8)
volPill.BackgroundColor3 = C.panelLight
volPill.Text = "50%"
volPill.TextColor3 = C.accentLight
volPill.TextSize = 10
volPill.Font = Enum.Font.GothamBold
volPill.AutoButtonColor = false
volPill.Parent = pbar
addCorner(volPill, 10)
volPill.Activated:Connect(function()
    local n = tonumber(volPill.Text:match("%d+"))
    if n then
        local nv = (n >= 100) and 0 or (n + 25)
        audio.Volume = nv / 100
        state.volume = audio.Volume
        volPill.Text = nv .. "%"
    end
end)

local seeking = false
local function seekTo(x)
    local a = seekBar.AbsolutePosition.X
    local w = seekBar.AbsoluteSize.X
    if w <= 0 then return end
    local p = math.clamp((x - a)/w, 0, 1)
    seekFill.Size = UDim2.new(p, 0, 1, 0)
    if audio.TimeLength > 0 then audio.TimePosition = audio.TimeLength * p end
end

seekBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        seeking = true
        seekTo(i.Position.X)
    end
end)
UIS.InputChanged:Connect(function(i)
    if seeking and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        seekTo(i.Position.X)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        seeking = false
    end
end)

updateBar = function()
    if state.currentIndex > 0 and state.tracks[state.currentIndex] then
        nowName.Text = state.tracks[state.currentIndex].name
        nowArtist.Text = state.tracks[state.currentIndex].artist or "Roblox Audio"
    end
    playBtn.Text = state.isPlaying and "⏸" or "▶"
end

--========= MINIMIZE PILL =========
local pill = Instance.new("TextButton")
pill.Size = UDim2.new(0, PILL, 0, PILL)
pill.Position = UDim2.new(1, -PILL - 16, 1, -PILL - 16)
pill.BackgroundColor3 = C.accent
pill.Text = "🎵"
pill.TextColor3 = C.white
pill.TextSize = 24
pill.Font = Enum.Font.GothamBold
pill.AutoButtonColor = false
pill.Visible = false
pill.Active = true
pill.Draggable = true
pill.Parent = gui
addCorner(pill, PILL/2)
addStroke(pill, C.accentLight, 1.5, 0.4)
addGradient(pill, C.accent, C.accentDark, 45)

pill.MouseEnter:Connect(function()
    tween(pill, 0.2, { Size = UDim2.new(0, PILL+6, 0, PILL+6) })
end)
pill.MouseLeave:Connect(function()
    tween(pill, 0.2, { Size = UDim2.new(0, PILL, 0, PILL) })
end)
pill.Activated:Connect(function() setMinimized(false) end)

-- Mini pulse animation when playing
task.spawn(function()
    while gui.Parent do
        task.wait(0.6)
        if pill.Visible and state.isPlaying then
            tween(pill, 0.3, { BackgroundColor3 = C.accentLight })
            task.wait(0.3)
            if pill.Parent then
                tween(pill, 0.3, { BackgroundColor3 = C.accent })
            end
        end
    end
end)

setMinimized = function(m)
    state.minimized = m
    if m then
        -- Hide main window, show pill
        tween(win, 0.25, { Size = UDim2.new(0, 0, 0, 0) }).Completed:Connect(function()
            if state.minimized then win.Visible = false end
        end)
        pill.Visible = true
        pill.Size = UDim2.new(0, 0, 0, 0)
        tween(pill, 0.25, { Size = UDim2.new(0, PILL, 0, PILL) })
    else
        pill.Visible = false
        win.Visible = true
        win.Size = UDim2.new(0, 0, 0, 0)
        tween(win, 0.25, { Size = UDim2.new(0, W, 0, H) })
    end
end

--========= PAGE BUILDERS =========
local function mkSection(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 18)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = C.accentLight
    l.TextSize = 10
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = scroll
    return l
end

local function buildHome()
    mkSection("🎵  NHANH")

    -- Quick chips
    local chipRow = Instance.new("Frame")
    chipRow.Size = UDim2.new(1, 0, 0, 26)
    chipRow.BackgroundTransparency = 1
    chipRow.Parent = scroll
    local chipLayout = Instance.new("UIListLayout")
    chipLayout.FillDirection = Enum.FillDirection.Horizontal
    chipLayout.Padding = UDim.new(0, 5)
    chipLayout.Parent = chipRow

    for _, kw in ipairs({ "lofi", "chill", "house", "trap" }) do
        local qb = Instance.new("TextButton")
        qb.Size = UDim2.new(0, 68, 0, 24)
        qb.BackgroundColor3 = C.accentDark
        qb.Text = kw
        qb.TextColor3 = C.text
        qb.TextSize = 10
        qb.Font = Enum.Font.GothamMedium
        qb.AutoButtonColor = false
        qb.Parent = chipRow
        addCorner(qb, 12)
        addStroke(qb, C.accent, 1, 0.6)
        qb.MouseEnter:Connect(function() tween(qb, 0.12, { BackgroundColor3 = C.accent }) end)
        qb.MouseLeave:Connect(function() tween(qb, 0.12, { BackgroundColor3 = C.accentDark }) end)
        qb.Activated:Connect(function() doSearch(kw) end)
    end

    mkSection("📚  BOOKMARK")

    for i, bm in ipairs(state.bookmarks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 38)
        item.BackgroundColor3 = C.panel
        item.Text = ""
        item.AutoButtonColor = false
        item.Parent = scroll
        addCorner(item, 8)
        item.MouseEnter:Connect(function() tween(item, 0.12, { BackgroundColor3 = C.panelHover }) end)
        item.MouseLeave:Connect(function() tween(item, 0.12, { BackgroundColor3 = C.panel }) end)

        local iconBox = Instance.new("Frame")
        iconBox.Size = UDim2.new(0, 28, 0, 28)
        iconBox.Position = UDim2.new(0, 6, 0.5, -14)
        iconBox.BackgroundColor3 = C.accent
        iconBox.BorderSizePixel = 0
        iconBox.Parent = item
        addCorner(iconBox, 6)
        addGradient(iconBox, C.accent, C.accentDark, 45)

        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.fromScale(1, 1)
        ic.BackgroundTransparency = 1
        ic.Text = "🎵"
        ic.TextSize = 13
        ic.Parent = iconBox

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -70, 1, 0)
        nl.Position = UDim2.new(0, 42, 0, 0)
        nl.BackgroundTransparency = 1
        nl.Text = bm.name
        nl.TextColor3 = C.text
        nl.TextSize = 11
        nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd
        nl.Parent = item

        local playI = Instance.new("TextLabel")
        playI.Size = UDim2.new(0, 26, 0, 26)
        playI.Position = UDim2.new(1, -32, 0.5, -13)
        playI.BackgroundColor3 = C.accentDark
        playI.Text = "▶"
        playI.TextColor3 = C.accentLight
        playI.TextSize = 12
        playI.Font = Enum.Font.GothamBold
        playI.Parent = item
        addCorner(playI, 13)

        item.Activated:Connect(function()
            state.tracks = state.bookmarks
            playIndex(i)
            state.page = "playing"
            if refreshPage then refreshPage() end
        end)
    end
end

local function buildSearch()
    -- Search bar
    local sf = Instance.new("Frame")
    sf.Size = UDim2.new(1, 0, 0, 34)
    sf.BackgroundColor3 = C.panel
    sf.BorderSizePixel = 0
    sf.Parent = scroll
    addCorner(sf, 17)
    addStroke(sf, C.accent, 1.2, 0.6)

    local si = Instance.new("TextLabel")
    si.Size = UDim2.new(0, 26, 1, 0)
    si.Position = UDim2.new(0, 8, 0, 0)
    si.BackgroundTransparency = 1
    si.Text = "🔍"
    si.TextSize = 14
    si.Parent = sf

    local sb = Instance.new("TextBox")
    sb.Size = UDim2.new(1, -120, 1, 0)
    sb.Position = UDim2.new(0, 30, 0, 0)
    sb.BackgroundTransparency = 1
    sb.Text = state.query or ""
    sb.PlaceholderText = "Nhập tên bài hát, thể loại..."
    sb.PlaceholderColor3 = C.textMuted
    sb.TextColor3 = C.text
    sb.TextSize = 11
    sb.Font = Enum.Font.GothamMedium
    sb.ClearTextOnFocus = false
    sb.Parent = sf

    local sgo = Instance.new("TextButton")
    sgo.Size = UDim2.new(0, 54, 0, 24)
    sgo.Position = UDim2.new(1, -58, 0.5, -12)
    sgo.BackgroundColor3 = C.accent
    sgo.Text = "Tìm"
    sgo.TextColor3 = C.white
    sgo.TextSize = 10
    sgo.Font = Enum.Font.GothamBold
    sgo.AutoButtonColor = false
    sgo.Parent = sf
    addCorner(sgo, 12)
    sgo.MouseEnter:Connect(function() tween(sgo, 0.12, { BackgroundColor3 = C.accentLight }) end)
    sgo.MouseLeave:Connect(function() tween(sgo, 0.12, { BackgroundColor3 = C.accent }) end)
    sgo.Activated:Connect(function() doSearch(sb.Text) end)
    sb.FocusLost:Connect(function(e) if e then doSearch(sb.Text) end end)

    -- History chips
    if #state.searchHistory > 0 then
        local hr = Instance.new("Frame")
        hr.Size = UDim2.new(1, 0, 0, 22)
        hr.BackgroundTransparency = 1
        hr.Parent = scroll
        local hl = Instance.new("UIListLayout")
        hl.FillDirection = Enum.FillDirection.Horizontal
        hl.Padding = UDim.new(0, 4)
        hl.Parent = hr

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0, 48, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = "Gần đây:"
        lbl.TextColor3 = C.textMuted
        lbl.TextSize = 9
        lbl.Font = Enum.Font.GothamMedium
        lbl.Parent = hr

        for _, h in ipairs(state.searchHistory) do
            local hb = Instance.new("TextButton")
            hb.Size = UDim2.new(0, math.max(50, #h * 7 + 16), 0, 20)
            hb.BackgroundColor3 = C.accentDark
            hb.Text = h
            hb.TextColor3 = C.accentLight
            hb.TextSize = 9
            hb.Font = Enum.Font.GothamMedium
            hb.AutoButtonColor = false
            hb.Parent = hr
            addCorner(hb, 10)
            hb.MouseEnter:Connect(function() tween(hb, 0.1, { BackgroundColor3 = C.accent }) end)
            hb.MouseLeave:Connect(function() tween(hb, 0.1, { BackgroundColor3 = C.accentDark }) end)
            hb.Activated:Connect(function() doSearch(h) end)
        end
    end

    if state.query == "" or state.query == nil then
        mkSection("💡  GỢI Ý")
        local sg = Instance.new("Frame")
        sg.Size = UDim2.new(1, 0, 0, 90)
        sg.BackgroundTransparency = 1
        sg.Parent = scroll
        local sgl = Instance.new("UIGridLayout")
        sgl.CellSize = UDim2.new(0, 82, 0, 22)
        sgl.CellPadding = UDim2.new(0, 5, 0, 5)
        sgl.Parent = sg

        for _, sg2 in ipairs(state.suggestions) do
            local b = Instance.new("TextButton")
            b.BackgroundColor3 = C.panel
            b.Text = sg2
            b.TextColor3 = C.textDim
            b.TextSize = 10
            b.Font = Enum.Font.GothamMedium
            b.AutoButtonColor = false
            b.Parent = sg
            addCorner(b, 10)
            b.MouseEnter:Connect(function() tween(b, 0.1, { BackgroundColor3 = C.accent, TextColor3 = C.white }) end)
            b.MouseLeave:Connect(function() tween(b, 0.1, { BackgroundColor3 = C.panel, TextColor3 = C.textDim }) end)
            b.Activated:Connect(function() doSearch(sg2) end)
        end
        return
    end

    mkSection("📋  KẾT QUẢ \"" .. state.query .. "\"  (" .. #state.tracks .. ")")

    if #state.tracks == 0 then
        local e = Instance.new("TextLabel")
        e.Size = UDim2.new(1, 0, 0, 40)
        e.BackgroundTransparency = 1
        e.Text = "Không tìm thấy. Thử từ khoá khác."
        e.TextColor3 = C.textMuted
        e.TextSize = 11
        e.Font = Enum.Font.GothamMedium
        e.Parent = scroll
        return
    end

    for i, t in ipairs(state.tracks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 34)
        item.BackgroundColor3 = C.panel
        item.Text = ""
        item.AutoButtonColor = false
        item.Parent = scroll
        addCorner(item, 8)
        item.MouseEnter:Connect(function() tween(item, 0.1, { BackgroundColor3 = C.panelHover }) end)
        item.MouseLeave:Connect(function() tween(item, 0.1, { BackgroundColor3 = C.panel }) end)

        local num = Instance.new("TextLabel")
        num.Size = UDim2.new(0, 24, 1, 0)
        num.Position = UDim2.new(0, 6, 0, 0)
        num.BackgroundTransparency = 1
        num.Text = tostring(i)
        num.TextColor3 = C.textMuted
        num.TextSize = 10
        num.Font = Enum.Font.GothamBold
        num.Parent = item

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -56, 1, 0)
        nl.Position = UDim2.new(0, 30, 0, 0)
        nl.BackgroundTransparency = 1
        nl.Text = t.name
        nl.TextColor3 = C.text
        nl.TextSize = 11
        nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd
        nl.Parent = item

        local pI = Instance.new("TextLabel")
        pI.Size = UDim2.new(0, 24, 0, 24)
        pI.Position = UDim2.new(1, -28, 0.5, -12)
        pI.BackgroundColor3 = C.accentDark
        pI.Text = "▶"
        pI.TextColor3 = C.accentLight
        pI.TextSize = 11
        pI.Font = Enum.Font.GothamBold
        pI.Parent = item
        addCorner(pI, 12)

        item.Activated:Connect(function()
            playIndex(i)
            state.page = "playing"
            if refreshPage then refreshPage() end
        end)
    end
end

local function buildSC()
    mkSection("☁️  SOUNDCLOUD MOBILE")

    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, 0, 0, 26)
    s.BackgroundTransparency = 1
    s.Text = "Dán link m.soundcloud.com → search bài trong kho Roblox"
    s.TextColor3 = C.textMuted
    s.TextSize = 9
    s.Font = Enum.Font.GothamMedium
    s.TextWrapped = true
    s.TextXAlignment = Enum.TextXAlignment.Left
    s.Parent = scroll

    local inpF = Instance.new("Frame")
    inpF.Size = UDim2.new(1, 0, 0, 34)
    inpF.BackgroundColor3 = C.panel
    inpF.BorderSizePixel = 0
    inpF.Parent = scroll
    addCorner(inpF, 17)
    addStroke(inpF, C.sc, 1.2, 0.6)

    local ic = Instance.new("TextLabel")
    ic.Size = UDim2.new(0, 26, 1, 0)
    ic.Position = UDim2.new(0, 8, 0, 0)
    ic.BackgroundTransparency = 1
    ic.Text = "☁️"
    ic.TextSize = 14
    ic.Parent = inpF

    local scBox = Instance.new("TextBox")
    scBox.Size = UDim2.new(1, -120, 1, 0)
    scBox.Position = UDim2.new(0, 30, 0, 0)
    scBox.BackgroundTransparency = 1
    scBox.Text = ""
    scBox.PlaceholderText = "https://m.soundcloud.com/artist/track-name"
    scBox.PlaceholderColor3 = C.textMuted
    scBox.TextColor3 = C.text
    scBox.TextSize = 10
    scBox.Font = Enum.Font.GothamMedium
    scBox.ClearTextOnFocus = false
    scBox.Parent = inpF

    local scGo = Instance.new("TextButton")
    scGo.Size = UDim2.new(0, 54, 0, 24)
    scGo.Position = UDim2.new(1, -58, 0.5, -12)
    scGo.BackgroundColor3 = C.sc
    scGo.Text = "Phát"
    scGo.TextColor3 = C.white
    scGo.TextSize = 10
    scGo.Font = Enum.Font.GothamBold
    scGo.AutoButtonColor = false
    scGo.Parent = inpF
    addCorner(scGo, 12)
    scGo.Activated:Connect(function()
        local q = parseSC(scBox.Text)
        if q then table.insert(state.scLinks, scBox.Text); doSearch(q) end
    end)

    mkSection("🔗  LINK ĐÃ LƯU")

    for i, link in ipairs(state.scLinks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 32)
        item.BackgroundColor3 = C.panel
        item.Text = ""
        item.AutoButtonColor = false
        item.Parent = scroll
        addCorner(item, 8)
        item.MouseEnter:Connect(function() tween(item, 0.1, { BackgroundColor3 = C.panelHover }) end)
        item.MouseLeave:Connect(function() tween(item, 0.1, { BackgroundColor3 = C.panel }) end)

        local ic2 = Instance.new("TextLabel")
        ic2.Size = UDim2.new(0, 24, 1, 0)
        ic2.Position = UDim2.new(0, 6, 0, 0)
        ic2.BackgroundTransparency = 1
        ic2.Text = "☁️"
        ic2.TextColor3 = C.sc
        ic2.TextSize = 12
        ic2.Parent = item

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -80, 1, 0)
        nl.Position = UDim2.new(0, 30, 0, 0)
        nl.BackgroundTransparency = 1
        nl.Text = link
        nl.TextColor3 = C.text
        nl.TextSize = 10
        nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd
        nl.Parent = item

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 22, 0, 22)
        del.Position = UDim2.new(1, -26, 0.5, -11)
        del.BackgroundColor3 = C.panelLight
        del.Text = "×"
        del.TextColor3 = C.danger
        del.TextSize = 14
        del.Font = Enum.Font.GothamBold
        del.AutoButtonColor = false
        del.Parent = item
        addCorner(del, 11)
        del.MouseEnter:Connect(function() tween(del, 0.1, { BackgroundColor3 = C.danger, TextColor3 = C.white }) end)
        del.MouseLeave:Connect(function() tween(del, 0.1, { BackgroundColor3 = C.panelLight, TextColor3 = C.danger }) end)
        del.Activated:Connect(function()
            table.remove(state.scLinks, i)
            if refreshPage then refreshPage() end
        end)

        item.Activated:Connect(function()
            local q = parseSC(link)
            if q then doSearch(q) end
        end)
    end
end

local function buildPlaying()
    if state.currentIndex == 0 or not state.tracks[state.currentIndex] then
        local e = Instance.new("TextLabel")
        e.Size = UDim2.new(1, 0, 0, 40)
        e.BackgroundTransparency = 1
        e.Text = "Chưa chọn bài nào."
        e.TextColor3 = C.textMuted
        e.TextSize = 11
        e.Font = Enum.Font.GothamMedium
        e.Parent = scroll
        return
    end

    local t = state.tracks[state.currentIndex]

    local coverWrap = Instance.new("Frame")
    coverWrap.Size = UDim2.new(1, 0, 0, 150)
    coverWrap.BackgroundTransparency = 1
    coverWrap.Parent = scroll

    local cover = Instance.new("Frame")
    cover.Size = UDim2.new(0, 130, 0, 130)
    cover.AnchorPoint = Vector2.new(0.5, 0)
    cover.Position = UDim2.new(0.5, 0, 0, 6)
    cover.BackgroundColor3 = C.accent
    cover.BorderSizePixel = 0
    cover.Parent = coverWrap
    addCorner(cover, 14)
    addGradient(cover, C.accent, C.accentDark, 45)
    addStroke(cover, C.accentLight, 1.5, 0.5)

    local ci = Instance.new("TextLabel")
    ci.Size = UDim2.fromScale(1, 1)
    ci.BackgroundTransparency = 1
    ci.Text = "🎵"
    ci.TextColor3 = C.white
    ci.TextSize = 56
    ci.Parent = cover

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 22)
    title.BackgroundTransparency = 1
    title.Text = t.name
    title.TextColor3 = C.text
    title.TextSize = 14
    title.Font = Enum.Font.GothamBold
    title.TextWrapped = true
    title.Parent = scroll

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 18)
    status.BackgroundTransparency = 1
    status.Text = state.isPlaying and "▶  Đang phát..." or "⏸  Tạm dừng"
    status.TextColor3 = state.isPlaying and C.success or C.textDim
    status.TextSize = 11
    status.Font = Enum.Font.GothamMedium
    status.Parent = scroll
end

refreshPage = function()
    for _, c in ipairs(scroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    highlightTab(state.page)

    -- Fade in animation
    scroll.GroupTransparency = 1
    tween(scroll, 0.2, { GroupTransparency = 0 })

    if state.page == "home"    then buildHome()
    elseif state.page == "search"  then buildSearch()
    elseif state.page == "sc"      then buildSC()
    elseif state.page == "playing" then buildPlaying()
    end
end

--========= UPDATE LOOP =========
RunService.Heartbeat:Connect(function()
    if audio.TimeLength > 0 and not seeking then
        seekFill.Size = UDim2.new(audio.TimePosition / audio.TimeLength, 0, 1, 0)
        curT.Text = fmtTime(audio.TimePosition)
        durT.Text = fmtTime(audio.TimeLength)
    end
end)

--========= KEYBOARD =========
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Space then togglePlay()
    elseif input.KeyCode == Enum.KeyCode.RightArrow then nextTrack()
    elseif input.KeyCode == Enum.KeyCode.LeftArrow then prevTrack() end
end)

--========= INIT =========
refreshPage()
updateBar()

-- Entrance animation
win.Size = UDim2.new(0, 0, 0, 0)
tween(win, 0.3, { Size = UDim2.new(0, W, 0, H) })

player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("DUCIOS MUSIC v4 loaded — có nút thu nhỏ ▬ và đóng ✕ ở góc phải title bar")

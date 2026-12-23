--================================================
-- DUCIOS BROWSER v3.2 — Inline Search
--================================================

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService  = game:GetService("HttpService")
local RunService   = game:GetService("RunService")

local player = Players.LocalPlayer
local pg     = player:WaitForChild("PlayerGui")

for _ = 1, 5 do
    for _, c in ipairs(pg:GetChildren()) do
        if c.Name:upper():find("DUCIOS") then pcall(function() c:Destroy() end) end
    end
    task.wait(0.05)
end

--========= STATE =========
local state = {
    tracks = {}, currentIndex = 0, isPlaying = false, volume = 0.5,
    page = "home", query = "",
    searchHistory = {},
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
    suggestions = { "lofi", "chill", "house", "trap", "edm", "remix", "piano", "guitar", "jazz", "hip hop", "pop", "rock" },
}

local audio = Instance.new("Sound")
audio.Volume = state.volume
audio.Parent = SoundService

--========= HELPERS =========
local fmtTime = function(s)
    s = math.floor(s or 0)
    return string.format("%d:%02d", math.floor(s/60), s % 60)
end

local refreshPage, updateBar, doSearch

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

--========= SEARCH =========
doSearch = function(query)
    query = query:gsub("^%s+", ""):gsub("%s+$", "")
    if query == "" then return end

    state.query = query
    state.tracks = {}

    -- Lưu lịch sử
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
            if b.name:lower():find(query:lower(), 1, true) then
                table.insert(state.tracks, b)
            end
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

--========= UI =========
local W, H = 420, 400

local gui = Instance.new("ScreenGui")
gui.Name           = "DUCIOS_BROWSER_V32"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder   = 2147483647
gui.IgnoreGuiInset = true
gui.Parent         = pg

local win = Instance.new("Frame")
win.Size             = UDim2.new(0, W, 0, H)
win.Position         = UDim2.new(0.5, -W/2, 0.5, -H/2)
win.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
win.BorderSizePixel  = 0
win.Active           = true
win.Draggable        = true
win.Parent           = gui
local wc = Instance.new("UICorner"); wc.CornerRadius = UDim.new(0, 8); wc.Parent = win
local ws = Instance.new("UIStroke"); ws.Color = Color3.fromRGB(100, 60, 160); ws.Thickness = 1.2; ws.Transparency = 0.4; ws.Parent = win

-- TITLE BAR
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
titleBar.BorderSizePixel = 0; titleBar.Parent = win
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 8); tbc.Parent = titleBar
local tbf = Instance.new("Frame")
tbf.Size = UDim2.new(1, 0, 0, 8); tbf.Position = UDim2.new(0, 0, 1, -8)
tbf.BackgroundColor3 = Color3.fromRGB(24, 24, 28); tbf.BorderSizePixel = 0; tbf.Parent = titleBar

for i = 1, 3 do
    local d = Instance.new("Frame")
    d.Size = UDim2.new(0, 10, 0, 10)
    d.Position = UDim2.new(0, 10 + (i-1)*15, 0.5, -5)
    d.BackgroundColor3 = (i==3) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(55, 55, 65)
    d.BorderSizePixel = 0; d.Parent = titleBar
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = d
end

local tabLbl = Instance.new("TextLabel")
tabLbl.Size = UDim2.new(1, -140, 1, 0); tabLbl.Position = UDim2.new(0, 60, 0, 0)
tabLbl.BackgroundTransparency = 1
tabLbl.Text = "🎵 DUCIOS Music"
tabLbl.TextColor3 = Color3.fromRGB(210, 210, 225)
tabLbl.TextSize = 11; tabLbl.Font = Enum.Font.GothamMedium
tabLbl.TextXAlignment = Enum.TextXAlignment.Left; tabLbl.Parent = titleBar

local brand = Instance.new("TextLabel")
brand.Size = UDim2.new(0, 80, 1, 0); brand.Position = UDim2.new(1, -85, 0, 0)
brand.BackgroundTransparency = 1
brand.Text = "v3.2"
brand.TextColor3 = Color3.fromRGB(180, 120, 255)
brand.TextSize = 11; brand.Font = Enum.Font.GothamBold
brand.TextXAlignment = Enum.TextXAlignment.Right; brand.Parent = titleBar

-- URL BAR (vẫn giữ để dán link)
local addr = Instance.new("Frame")
addr.Size = UDim2.new(1, 0, 0, 32)
addr.Position = UDim2.new(0, 0, 0, 28)
addr.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
addr.BorderSizePixel = 0; addr.Parent = win

local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, -12, 0, 24)
urlBox.Position = UDim2.new(0, 6, 0.5, -12)
urlBox.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
urlBox.Text = ""
urlBox.PlaceholderText = "🔗  Dán rbxassetid://ID hoặc link soundcloud (hoặc bấm tab Tìm kiếm)"
urlBox.TextColor3 = Color3.fromRGB(230, 230, 240)
urlBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
urlBox.TextSize = 10; urlBox.Font = Enum.Font.GothamMedium
urlBox.ClearTextOnFocus = false; urlBox.Parent = addr
local ubc = Instance.new("UICorner"); ubc.CornerRadius = UDim.new(1, 0); ubc.Parent = urlBox

urlBox.FocusLost:Connect(function(enter)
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

-- SIDE TABS
local sideRow = Instance.new("Frame")
sideRow.Size = UDim2.new(1, 0, 0, 26)
sideRow.Position = UDim2.new(0, 0, 0, 60)
sideRow.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
sideRow.BorderSizePixel = 0; sideRow.Parent = win

local sideTabs = {}
local function mkSideTab(icon, text, x, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 96, 0, 20); b.Position = UDim2.new(0, x, 0.5, -10)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    b.Text = icon .. " " .. text
    b.TextColor3 = Color3.fromRGB(200, 200, 215)
    b.TextSize = 10; b.Font = Enum.Font.GothamMedium
    b.AutoButtonColor = true; b.Parent = sideRow
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
    sideTabs[key] = b
end

local function highlightTab(key)
    for k, b in pairs(sideTabs) do
        b.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
        b.TextColor3 = Color3.fromRGB(200, 200, 215)
    end
    if sideTabs[key] then
        sideTabs[key].BackgroundColor3 = Color3.fromRGB(120, 55, 190)
        sideTabs[key].TextColor3 = Color3.new(1, 1, 1)
    end
end

mkSideTab("🏠", "Trang chủ", 6, "home", function()
    state.page = "home"; if refreshPage then refreshPage() end
end)
mkSideTab("🔍", "Tìm kiếm", 106, "search", function()
    state.page = "search"; if refreshPage then refreshPage() end
end)
mkSideTab("☁️", "SoundCloud", 206, "sc", function()
    state.page = "sc"; if refreshPage then refreshPage() end
end)
mkSideTab("🎵", "Đang phát", 306, "playing", function()
    if state.currentIndex > 0 then state.page = "playing"; if refreshPage then refreshPage() end end
end)

-- CONTENT
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -86 - 62)
content.Position = UDim2.new(0, 0, 0, 86)
content.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
content.BorderSizePixel = 0; content.Parent = win

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -12, 1, -12)
scroll.Position = UDim2.new(0, 6, 0, 6)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.ScrollBarImageColor3 = Color3.fromRGB(120, 55, 190)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = content

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

-- PLAYER BAR
local pbar = Instance.new("Frame")
pbar.Size = UDim2.new(1, 0, 0, 62)
pbar.Position = UDim2.new(0, 0, 1, -62)
pbar.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
pbar.BorderSizePixel = 0; pbar.Parent = win

local nowName = Instance.new("TextLabel")
nowName.Size = UDim2.new(0, 130, 0, 16); nowName.Position = UDim2.new(0, 10, 0, 6)
nowName.BackgroundTransparency = 1
nowName.Text = "Chưa phát gì"; nowName.TextColor3 = Color3.fromRGB(230, 230, 240)
nowName.TextSize = 11; nowName.Font = Enum.Font.GothamBold
nowName.TextXAlignment = Enum.TextXAlignment.Left
nowName.TextTruncate = Enum.TextTruncate.AtEnd; nowName.Parent = pbar

local nowArtist = Instance.new("TextLabel")
nowArtist.Size = UDim2.new(0, 130, 0, 14); nowArtist.Position = UDim2.new(0, 10, 0, 22)
nowArtist.BackgroundTransparency = 1
nowArtist.Text = "DUCIOS"; nowArtist.TextColor3 = Color3.fromRGB(150, 150, 165)
nowArtist.TextSize = 9; nowArtist.Font = Enum.Font.GothamMedium
nowArtist.TextXAlignment = Enum.TextXAlignment.Left
nowArtist.TextTruncate = Enum.TextTruncate.AtEnd; nowArtist.Parent = pbar

local function mkCtrl(icon, x, cb, sz)
    sz = sz or 28
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, sz, 0, sz); b.Position = UDim2.new(0, x, 0, 8)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    b.Text = icon; b.TextColor3 = Color3.fromRGB(220, 220, 230)
    b.TextSize = sz >= 32 and 14 or 12; b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true; b.Parent = pbar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkCtrl("⏮", 146, prevTrack, 26)
local playBtn = mkCtrl("▶", 176, togglePlay, 32)
mkCtrl("⏭", 212, nextTrack, 26)

local seekBar = Instance.new("Frame")
seekBar.Size = UDim2.new(1, -12, 0, 4)
seekBar.Position = UDim2.new(0, 6, 0, 44)
seekBar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
seekBar.BorderSizePixel = 0; seekBar.Parent = pbar
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(1, 0); sbc.Parent = seekBar

local seekFill = Instance.new("Frame")
seekFill.Size = UDim2.new(0, 0, 1, 0)
seekFill.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
seekFill.BorderSizePixel = 0; seekFill.Parent = seekBar
local sfc = Instance.new("UICorner"); sfc.CornerRadius = UDim.new(1, 0); sfc.Parent = seekFill

local curT = Instance.new("TextLabel")
curT.Size = UDim2.new(0, 34, 0, 12); curT.Position = UDim2.new(0, 6, 1, -14)
curT.BackgroundTransparency = 1; curT.Text = "0:00"
curT.TextColor3 = Color3.fromRGB(150, 150, 165); curT.TextSize = 9
curT.Font = Enum.Font.GothamMedium; curT.Parent = pbar

local durT = Instance.new("TextLabel")
durT.Size = UDim2.new(0, 34, 0, 12); durT.Position = UDim2.new(1, -40, 1, -14)
durT.BackgroundTransparency = 1; durT.Text = "0:00"
durT.TextColor3 = Color3.fromRGB(150, 150, 165); durT.TextSize = 9
durT.Font = Enum.Font.GothamMedium; durT.TextXAlignment = Enum.TextXAlignment.Right
durT.Parent = pbar

local volBox = Instance.new("TextBox")
volBox.Size = UDim2.new(0, 50, 0, 20); volBox.Position = UDim2.new(1, -58, 0, 32)
volBox.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
volBox.Text = "50%"; volBox.TextColor3 = Color3.fromRGB(200, 200, 215)
volBox.TextSize = 10; volBox.Font = Enum.Font.GothamBold
volBox.Parent = pbar
local vbc = Instance.new("UICorner"); vbc.CornerRadius = UDim.new(0, 5); vbc.Parent = volBox
volBox.FocusLost:Connect(function()
    local n = tonumber(volBox.Text:match("%d+"))
    if n then audio.Volume = math.clamp(n/100, 0, 1); state.volume = audio.Volume end
    volBox.Text = tostring(math.floor(audio.Volume*100)) .. "%"
end)

local seeking = false
local function seekTo(x)
    local a = seekBar.AbsolutePosition.X; local w = seekBar.AbsoluteSize.X
    if w <= 0 then return end
    local p = math.clamp((x - a)/w, 0, 1)
    seekFill.Size = UDim2.new(p, 0, 1, 0)
    if audio.TimeLength > 0 then audio.TimePosition = audio.TimeLength * p end
end
seekBar.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        seeking = true; seekTo(i.Position.X)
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

--========= PAGE BUILDERS =========
local function buildHome()
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, 0, 0, 22); h.BackgroundTransparency = 1
    h.Text = "🎵  DUCIOS Music"
    h.TextColor3 = Color3.fromRGB(200, 140, 255)
    h.TextSize = 13; h.Font = Enum.Font.GothamBold
    h.TextXAlignment = Enum.TextXAlignment.Left; h.Parent = scroll

    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, 0, 0, 16); s.BackgroundTransparency = 1
    s.Text = "Bấm tab Tìm kiếm để tìm nhạc, hoặc dán link vào thanh trên."
    s.TextColor3 = Color3.fromRGB(150, 150, 165); s.TextSize = 10
    s.Font = Enum.Font.GothamMedium
    s.TextXAlignment = Enum.TextXAlignment.Left; s.Parent = scroll

    -- Nút nhanh
    local quickRow = Instance.new("Frame")
    quickRow.Size = UDim2.new(1, 0, 0, 24); quickRow.BackgroundTransparency = 1
    quickRow.Parent = scroll

    local quickLayout = Instance.new("UIListLayout")
    quickLayout.FillDirection = Enum.FillDirection.Horizontal
    quickLayout.Padding = UDim.new(0, 4)
    quickLayout.Parent = quickRow

    for _, kw in ipairs({ "lofi", "chill", "house", "trap" }) do
        local qb = Instance.new("TextButton")
        qb.Size = UDim2.new(0, 70, 0, 22)
        qb.BackgroundColor3 = Color3.fromRGB(60, 40, 90)
        qb.Text = kw
        qb.TextColor3 = Color3.fromRGB(210, 190, 255)
        qb.TextSize = 10; qb.Font = Enum.Font.GothamMedium
        qb.Parent = quickRow
        local qc = Instance.new("UICorner"); qc.CornerRadius = UDim.new(0, 10); qc.Parent = qb
        qb.Activated:Connect(function() doSearch(kw) end)
    end

    local bh = Instance.new("TextLabel")
    bh.Size = UDim2.new(1, 0, 0, 18); bh.BackgroundTransparency = 1
    bh.Text = "📚  Bookmark"
    bh.TextColor3 = Color3.fromRGB(180, 180, 195)
    bh.TextSize = 10; bh.Font = Enum.Font.GothamBold
    bh.TextXAlignment = Enum.TextXAlignment.Left; bh.Parent = scroll

    for i, bm in ipairs(state.bookmarks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 32)
        item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
        item.Text = ""; item.AutoButtonColor = true; item.Parent = scroll
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.new(0, 24, 1, 0); ic.Position = UDim2.new(0, 6, 0, 0)
        ic.BackgroundTransparency = 1; ic.Text = "🎵"
        ic.TextColor3 = Color3.fromRGB(120, 55, 190); ic.TextSize = 14; ic.Parent = item

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -36, 1, 0); nl.Position = UDim2.new(0, 30, 0, 0)
        nl.BackgroundTransparency = 1; nl.Text = bm.name
        nl.TextColor3 = Color3.fromRGB(220, 220, 230)
        nl.TextSize = 11; nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd; nl.Parent = item

        item.Activated:Connect(function()
            state.tracks = state.bookmarks; playIndex(i)
            state.page = "playing"; if refreshPage then refreshPage() end
        end)
    end
end

local function buildSearch()
    -- Ô tìm kiếm INLINE
    local searchFrame = Instance.new("Frame")
    searchFrame.Size = UDim2.new(1, 0, 0, 32)
    searchFrame.BackgroundColor3 = Color3.fromRGB(48, 48, 56)
    searchFrame.BorderSizePixel = 0
    searchFrame.Parent = scroll
    local sfc2 = Instance.new("UICorner"); sfc2.CornerRadius = UDim.new(0, 6); sfc2.Parent = searchFrame

    local searchIcon = Instance.new("TextLabel")
    searchIcon.Size = UDim2.new(0, 22, 1, 0); searchIcon.Position = UDim2.new(0, 4, 0, 0)
    searchIcon.BackgroundTransparency = 1; searchIcon.Text = "🔍"
    searchIcon.TextColor3 = Color3.fromRGB(150, 150, 165); searchIcon.TextSize = 13
    searchIcon.Parent = searchFrame

    local searchBox = Instance.new("TextBox")
    searchBox.Size = UDim2.new(1, -70, 1, 0)
    searchBox.Position = UDim2.new(0, 24, 0, 0)
    searchBox.BackgroundTransparency = 1
    searchBox.Text = state.query or ""
    searchBox.PlaceholderText = "Nhập tên bài hát, thể loại..."
    searchBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
    searchBox.TextColor3 = Color3.fromRGB(230, 230, 240)
    searchBox.TextSize = 11; searchBox.Font = Enum.Font.GothamMedium
    searchBox.ClearTextOnFocus = false; searchBox.Parent = searchFrame

    local searchGo = Instance.new("TextButton")
    searchGo.Size = UDim2.new(0, 42, 0, 24); searchGo.Position = UDim2.new(1, -46, 0.5, -12)
    searchGo.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
    searchGo.Text = "Tìm"; searchGo.TextColor3 = Color3.new(1, 1, 1)
    searchGo.TextSize = 10; searchGo.Font = Enum.Font.GothamBold
    searchGo.Parent = searchFrame
    local sgc = Instance.new("UICorner"); sgc.CornerRadius = UDim.new(0, 5); sgc.Parent = searchGo

    searchGo.Activated:Connect(function() doSearch(searchBox.Text) end)
    searchBox.FocusLost:Connect(function(enter) if enter then doSearch(searchBox.Text) end end)

    -- Lịch sử tìm kiếm
    if #state.searchHistory > 0 then
        local histRow = Instance.new("Frame")
        histRow.Size = UDim2.new(1, 0, 0, 20); histRow.BackgroundTransparency = 1
        histRow.Parent = scroll
        local histLayout = Instance.new("UIListLayout")
        histLayout.FillDirection = Enum.FillDirection.Horizontal
        histLayout.Padding = UDim.new(0, 4)
        histLayout.Parent = histRow

        local hLabel = Instance.new("TextLabel")
        hLabel.Size = UDim2.new(0, 46, 1, 0); hLabel.BackgroundTransparency = 1
        hLabel.Text = "Gần đây:"
        hLabel.TextColor3 = Color3.fromRGB(150, 150, 165); hLabel.TextSize = 9
        hLabel.Font = Enum.Font.GothamMedium; hLabel.Parent = histRow

        for _, h in ipairs(state.searchHistory) do
            local hb = Instance.new("TextButton")
            hb.Size = UDim2.new(0, math.max(50, #h * 7 + 16), 0, 18)
            hb.BackgroundColor3 = Color3.fromRGB(55, 45, 75)
            hb.Text = h; hb.TextColor3 = Color3.fromRGB(200, 180, 240)
            hb.TextSize = 9; hb.Font = Enum.Font.GothamMedium
            hb.Parent = histRow
            local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 8); hc.Parent = hb
            hb.Activated:Connect(function() doSearch(h) end)
        end
    end

    -- Gợi ý khi chưa có query
    if state.query == "" or state.query == nil then
        local sugLbl = Instance.new("TextLabel")
        sugLbl.Size = UDim2.new(1, 0, 0, 16); sugLbl.BackgroundTransparency = 1
        sugLbl.Text = "💡  Gợi ý:"
        sugLbl.TextColor3 = Color3.fromRGB(180, 180, 195); sugLbl.TextSize = 10
        sugLbl.Font = Enum.Font.GothamBold
        sugLbl.TextXAlignment = Enum.TextXAlignment.Left; sugLbl.Parent = scroll

        local sugFrame = Instance.new("Frame")
        sugFrame.Size = UDim2.new(1, 0, 0, 80); sugFrame.BackgroundTransparency = 1
        sugFrame.Parent = scroll
        local sugLayout = Instance.new("UIGridLayout")
        sugLayout.CellSize = UDim2.new(0, 78, 0, 20)
        sugLayout.CellPadding = UDim2.new(0, 4, 0, 4)
        sugLayout.Parent = sugFrame

        for _, sg in ipairs(state.suggestions) do
            local sb = Instance.new("TextButton")
            sb.BackgroundColor3 = Color3.fromRGB(55, 45, 75)
            sb.Text = sg; sb.TextColor3 = Color3.fromRGB(210, 190, 255)
            sb.TextSize = 10; sb.Font = Enum.Font.GothamMedium
            sb.Parent = sugFrame
            local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 10); sc.Parent = sb
            sb.Activated:Connect(function() doSearch(sg) end)
        end
        return
    end

    -- Kết quả
    local resultLbl = Instance.new("TextLabel")
    resultLbl.Size = UDim2.new(1, 0, 0, 18); resultLbl.BackgroundTransparency = 1
    resultLbl.Text = "📋  Kết quả cho \"" .. state.query .. "\": " .. #state.tracks
    resultLbl.TextColor3 = Color3.fromRGB(200, 140, 255)
    resultLbl.TextSize = 11; resultLbl.Font = Enum.Font.GothamBold
    resultLbl.TextXAlignment = Enum.TextXAlignment.Left; resultLbl.Parent = scroll

    if #state.tracks == 0 then
        local e = Instance.new("TextLabel")
        e.Size = UDim2.new(1, 0, 0, 40); e.BackgroundTransparency = 1
        e.Text = "Không tìm thấy. Thử từ khoá khác hoặc dán rbxassetid://ID."
        e.TextColor3 = Color3.fromRGB(150, 150, 165)
        e.TextSize = 11; e.Font = Enum.Font.GothamMedium
        e.TextWrapped = true; e.Parent = scroll
        return
    end

    for i, t in ipairs(state.tracks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 32)
        item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
        item.Text = ""; item.AutoButtonColor = true; item.Parent = scroll
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

        local num = Instance.new("TextLabel")
        num.Size = UDim2.new(0, 22, 1, 0); num.Position = UDim2.new(0, 4, 0, 0)
        num.BackgroundTransparency = 1; num.Text = tostring(i)
        num.TextColor3 = Color3.fromRGB(150, 150, 165); num.TextSize = 10
        num.Font = Enum.Font.GothamMedium; num.Parent = item

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -52, 1, 0); nl.Position = UDim2.new(0, 26, 0, 0)
        nl.BackgroundTransparency = 1; nl.Text = t.name
        nl.TextColor3 = Color3.fromRGB(220, 220, 230)
        nl.TextSize = 11; nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd; nl.Parent = item

        local playIcon = Instance.new("TextLabel")
        playIcon.Size = UDim2.new(0, 22, 1, 0); playIcon.Position = UDim2.new(1, -26, 0, 0)
        playIcon.BackgroundTransparency = 1; playIcon.Text = "▶"
        playIcon.TextColor3 = Color3.fromRGB(120, 55, 190); playIcon.TextSize = 12
        playIcon.Parent = item

        item.Activated:Connect(function()
            playIndex(i); state.page = "playing"
            if refreshPage then refreshPage() end
        end)
    end
end

local function buildSC()
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, 0, 0, 20); h.BackgroundTransparency = 1
    h.Text = "☁️  SoundCloud Mobile Links"
    h.TextColor3 = Color3.fromRGB(255, 100, 60)
    h.TextSize = 12; h.Font = Enum.Font.GothamBold
    h.TextXAlignment = Enum.TextXAlignment.Left; h.Parent = scroll

    local s = Instance.new("TextLabel")
    s.Size = UDim2.new(1, 0, 0, 24); s.BackgroundTransparency = 1
    s.Text = "Dán link m.soundcloud.com → search tên bài trong kho nhạc Roblox"
    s.TextColor3 = Color3.fromRGB(150, 150, 165); s.TextSize = 9
    s.Font = Enum.Font.GothamMedium; s.TextWrapped = true
    s.TextXAlignment = Enum.TextXAlignment.Left; s.Parent = scroll

    local inpFrame = Instance.new("Frame")
    inpFrame.Size = UDim2.new(1, 0, 0, 30)
    inpFrame.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
    inpFrame.BorderSizePixel = 0; inpFrame.Parent = scroll
    local ifc = Instance.new("UICorner"); ifc.CornerRadius = UDim.new(0, 5); ifc.Parent = inpFrame

    local scBox = Instance.new("TextBox")
    scBox.Size = UDim2.new(1, -70, 1, 0); scBox.Position = UDim2.new(0, 4, 0, 0)
    scBox.BackgroundTransparency = 1; scBox.Text = ""
    scBox.PlaceholderText = "https://m.soundcloud.com/artist/track-name"
    scBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
    scBox.TextColor3 = Color3.fromRGB(230, 230, 240)
    scBox.TextSize = 10; scBox.Font = Enum.Font.GothamMedium
    scBox.ClearTextOnFocus = false; scBox.Parent = inpFrame

    local scGo = Instance.new("TextButton")
    scGo.Size = UDim2.new(0, 56, 0, 24); scGo.Position = UDim2.new(1, -60, 0.5, -12)
    scGo.BackgroundColor3 = Color3.fromRGB(255, 100, 60)
    scGo.Text = "Phát"; scGo.TextColor3 = Color3.new(1, 1, 1)
    scGo.TextSize = 10; scGo.Font = Enum.Font.GothamBold
    scGo.Parent = inpFrame
    local sgc = Instance.new("UICorner"); sgc.CornerRadius = UDim.new(0, 5); sgc.Parent = scGo

    scGo.Activated:Connect(function()
        local q = parseSC(scBox.Text)
        if q then table.insert(state.scLinks, scBox.Text); doSearch(q) end
    end)

    local lh = Instance.new("TextLabel")
    lh.Size = UDim2.new(1, 0, 0, 18); lh.BackgroundTransparency = 1
    lh.Text = "Link đã lưu:"
    lh.TextColor3 = Color3.fromRGB(180, 180, 195)
    lh.TextSize = 10; lh.Font = Enum.Font.GothamBold
    lh.TextXAlignment = Enum.TextXAlignment.Left; lh.Parent = scroll

    for i, link in ipairs(state.scLinks) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 30)
        item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
        item.Text = ""; item.AutoButtonColor = true; item.Parent = scroll
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

        local ic = Instance.new("TextLabel")
        ic.Size = UDim2.new(0, 22, 1, 0); ic.Position = UDim2.new(0, 4, 0, 0)
        ic.BackgroundTransparency = 1; ic.Text = "☁️"
        ic.TextColor3 = Color3.fromRGB(255, 100, 60); ic.TextSize = 12; ic.Parent = item

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -80, 1, 0); nl.Position = UDim2.new(0, 26, 0, 0)
        nl.BackgroundTransparency = 1; nl.Text = link
        nl.TextColor3 = Color3.fromRGB(220, 220, 230)
        nl.TextSize = 10; nl.Font = Enum.Font.GothamMedium
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.TextTruncate = Enum.TextTruncate.AtEnd; nl.Parent = item

        local del = Instance.new("TextButton")
        del.Size = UDim2.new(0, 22, 0, 22); del.Position = UDim2.new(1, -26, 0.5, -11)
        del.BackgroundColor3 = Color3.fromRGB(60, 30, 30)
        del.Text = "×"; del.TextColor3 = Color3.fromRGB(255, 160, 160)
        del.TextSize = 14; del.Font = Enum.Font.GothamBold
        del.Parent = item
        local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = del
        del.Activated:Connect(function()
            table.remove(state.scLinks, i); if refreshPage then refreshPage() end
        end)

        item.Activated:Connect(function()
            local q = parseSC(link); if q then doSearch(q) end
        end)
    end
end

local function buildPlaying()
    if state.currentIndex == 0 or not state.tracks[state.currentIndex] then
        local e = Instance.new("TextLabel")
        e.Size = UDim2.new(1, 0, 0, 40); e.BackgroundTransparency = 1
        e.Text = "Chưa chọn bài nào."
        e.TextColor3 = Color3.fromRGB(150, 150, 165)
        e.TextSize = 11; e.Font = Enum.Font.GothamMedium
        e.Parent = scroll
        return
    end
    local t = state.tracks[state.currentIndex]
    local cover = Instance.new("Frame")
    cover.Size = UDim2.new(0, 120, 0, 120)
    cover.Position = UDim2.new(0.5, -60, 0, 6)
    cover.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
    cover.BorderSizePixel = 0; cover.Parent = scroll
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = cover

    local ci = Instance.new("TextLabel")
    ci.Size = UDim2.fromScale(1, 1); ci.BackgroundTransparency = 1
    ci.Text = "🎵"; ci.TextColor3 = Color3.new(1, 1, 1); ci.TextSize = 48
    ci.Parent = cover

    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, 0, 0, 22); tl.BackgroundTransparency = 1
    tl.Text = t.name; tl.TextColor3 = Color3.new(1, 1, 1)
    tl.TextSize = 14; tl.Font = Enum.Font.GothamBold
    tl.TextWrapped = true; tl.Parent = scroll

    local st = Instance.new("TextLabel")
    st.Size = UDim2.new(1, 0, 0, 18); st.BackgroundTransparency = 1
    st.Text = state.isPlaying and "▶ Đang phát..." or "⏸ Tạm dừng"
    st.TextColor3 = Color3.fromRGB(120, 255, 120)
    st.TextSize = 11; st.Font = Enum.Font.GothamMedium; st.Parent = scroll
end

--========= REFRESH =========
refreshPage = function()
    for _, c in ipairs(scroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end
    highlightTab(state.page)

    if state.page == "home"    then buildHome()
    elseif state.page == "search"  then buildSearch()
    elseif state.page == "sc"      then buildSC()
    elseif state.page == "playing" then buildPlaying()
    end
end

RunService.Heartbeat:Connect(function()
    if audio.TimeLength > 0 and not seeking then
        seekFill.Size = UDim2.new(audio.TimePosition / audio.TimeLength, 0, 1, 0)
        curT.Text = fmtTime(audio.TimePosition)
        durT.Text = fmtTime(audio.TimeLength)
    end
end)

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Space then togglePlay()
    elseif input.KeyCode == Enum.KeyCode.RightArrow then nextTrack()
    elseif input.KeyCode == Enum.KeyCode.LeftArrow then prevTrack() end
end)

refreshPage()
updateBar()

player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("DUCIOS BROWSER v3.2 — Inline Search loaded (420x400)")

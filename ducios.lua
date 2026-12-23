--================================================
-- DUCIOS BROWSER v3 — Compact + SoundCloud Panel
--================================================

local Players      = game:GetService("Players")
local UIS          = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")
local HttpService  = game:GetService("HttpService")
local RunService   = game:GetService("RunService")

local player = Players.LocalPlayer
local pg     = player:WaitForChild("PlayerGui")

local old = pg:FindFirstChild("DUCIOS_BROWSER")
if old then old:Destroy() end

--========= STATE =========
local state = {
    tracks       = {},
    currentIndex = 0,
    isPlaying    = false,
    volume       = 0.5,
    repeatMode   = "off",
    page         = "home",   -- home | search | playing | sc
    query        = "",
    scLinks      = {
        "https://m.soundcloud.com/artist/chill-lofi",
        "https://m.soundcloud.com/artist/deep-house",
        "https://m.soundcloud.com/artist/trap-nation",
    },
    bookmarks = {
        { id = "1837879083", name = "Chill Vibes" },
        { id = "1837879789", name = "Lo-fi Study" },
        { id = "1837475963", name = "Deep House"  },
        { id = "1837628490", name = "Trap Nation" },
    },
}

--========= AUDIO =========
local audio = Instance.new("Sound")
audio.Volume = state.volume
audio.Parent = SoundService

--========= HELPERS =========
local fmtTime = function(s)
    s = math.floor(s or 0)
    return string.format("%d:%02d", math.floor(s/60), s % 60)
end

local refreshPage, updateBar

local function playIndex(i)
    local t = state.tracks[i]
    if not t then return end
    state.currentIndex = i
    audio:Stop()
    audio.SoundId = "rbxassetid://" .. tostring(t.id)
    audio.Looped  = (state.repeatMode == "one")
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
    if i > #state.tracks then
        if state.repeatMode == "all" then i = 1 else
            audio:Stop(); state.isPlaying = false
            if updateBar then updateBar() end; return
        end
    end
    playIndex(i)
end

local function prevTrack()
    if #state.tracks == 0 then return end
    local i = state.currentIndex - 1
    if i < 1 then i = #state.tracks end
    playIndex(i)
end

audio.Ended:Connect(function()
    if state.repeatMode == "one" then audio:Play() else nextTrack() end
end)

--========= SEARCH =========
local function searchTracks(query)
    state.query = query
    state.tracks = {}

    local ok, raw = pcall(function()
        return game:HttpGet(
            "https://apis.roblox.com/toolbox-service/v1/marketplace/3?limit=20&keyword="
            .. HttpService:UrlEncode(query)
        )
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

-- Parse SoundCloud mobile link → tên bài
local function parseSC(url)
    url = url:gsub("^%s+", ""):gsub("%s+$", "")
    if not url:lower():find("soundcloud%.com") then return nil end
    -- m.soundcloud.com/artist/track-name  hoặc  soundcloud.com/artist/track
    local slug = url:match("soundcloud%.com/[^/]+/([^/?#]+)")
    if not slug then return nil end
    slug = slug:gsub("%-", " "):gsub("_", " ")
    return slug
end

--========= UI (COMPACT) =========
local W, H = 420, 380

local gui = Instance.new("ScreenGui")
gui.Name           = "DUCIOS_BROWSER"
gui.ResetOnSpawn   = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder   = 2147483646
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
local ws = Instance.new("UIStroke"); ws.Color = Color3.fromRGB(100, 60, 160); ws.Thickness = 1.2; ws.Transparency = 0.5; ws.Parent = win

--========= TITLE BAR =========
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 28)
titleBar.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
titleBar.BorderSizePixel = 0
titleBar.Parent = win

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
tabLbl.TextXAlignment = Enum.TextXAlignment.Left
tabLbl.Parent = titleBar

local brand = Instance.new("TextLabel")
brand.Size = UDim2.new(0, 80, 1, 0); brand.Position = UDim2.new(1, -85, 0, 0)
brand.BackgroundTransparency = 1
brand.Text = "DUCIOS"; brand.TextColor3 = Color3.fromRGB(180, 120, 255)
brand.TextSize = 12; brand.Font = Enum.Font.GothamBold
brand.TextXAlignment = Enum.TextXAlignment.Right
brand.Parent = titleBar

--========= URL BAR =========
local addr = Instance.new("Frame")
addr.Size = UDim2.new(1, 0, 0, 34)
addr.Position = UDim2.new(0, 0, 0, 28)
addr.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
addr.BorderSizePixel = 0
addr.Parent = win

local function mkNav(icon, x, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 24, 0, 24); b.Position = UDim2.new(0, x, 0.5, -12)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    b.Text = icon; b.TextColor3 = Color3.fromRGB(200, 200, 220)
    b.TextSize = 14; b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true; b.Parent = addr
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
end

mkNav("←", 6, function()
    state.page = "home"; if refreshPage then refreshPage() end
end)
mkNav("↻", 32, function()
    if state.page == "search" and state.query ~= "" then searchTracks(state.query) end
end)

local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, -120, 0, 24)
urlBox.Position = UDim2.new(0, 62, 0.5, -12)
urlBox.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
urlBox.Text = "ducios://home"
urlBox.PlaceholderText = "rbxassetid://ID hoặc m.soundcloud.com/..."
urlBox.TextColor3 = Color3.fromRGB(230, 230, 240)
urlBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
urlBox.TextSize = 11; urlBox.Font = Enum.Font.GothamMedium
urlBox.ClearTextOnFocus = false; urlBox.Parent = addr
local ubc = Instance.new("UICorner"); ubc.CornerRadius = UDim.new(1, 0); ubc.Parent = urlBox

local goBtn = Instance.new("TextButton")
goBtn.Size = UDim2.new(0, 50, 0, 24); goBtn.Position = UDim2.new(1, -56, 0.5, -12)
goBtn.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
goBtn.Text = "Đi"; goBtn.TextColor3 = Color3.new(1,1,1)
goBtn.TextSize = 11; goBtn.Font = Enum.Font.GothamBold
goBtn.Parent = addr
local gbc = Instance.new("UICorner"); gbc.CornerRadius = UDim.new(1, 0); gbc.Parent = goBtn

local function navigate(input)
    if not input or input == "" then return end
    local u = input:gsub("^%s+", ""):gsub("%s+$", "")

    local id = u:match("rbxassetid://(%d+)") or u:match("^(%d+)$")
    if id then playDirect(id); urlBox.Text = "rbxassetid://" .. id; return end

    if u:lower():find("soundcloud%.com") then
        local q = parseSC(u)
        if q then
            urlBox.Text = "sc://" .. q
            searchTracks(q)
        end
        return
    end

    if u:lower() == "home" or u:lower() == "ducios://home" then
        state.page = "home"; if refreshPage then refreshPage() end; return
    end

    searchTracks(u)
end

goBtn.Activated:Connect(function() navigate(urlBox.Text) end)
urlBox.FocusLost:Connect(function(e) if e then navigate(urlBox.Text) end end)

--========= SIDE BUTTONS (tab nhỏ) =========
local sideRow = Instance.new("Frame")
sideRow.Size = UDim2.new(1, 0, 0, 26)
sideRow.Position = UDim2.new(0, 0, 0, 62)
sideRow.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
sideRow.BorderSizePixel = 0
sideRow.Parent = win

local function mkSideTab(icon, text, x, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 96, 0, 20); b.Position = UDim2.new(0, x, 0.5, -10)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    b.Text = icon .. " " .. text
    b.TextColor3 = Color3.fromRGB(200, 200, 215)
    b.TextSize = 10; b.Font = Enum.Font.GothamMedium
    b.AutoButtonColor = true; b.Parent = sideRow
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
end

mkSideTab("🏠", "Trang chủ", 6, function()
    state.page = "home"; urlBox.Text = "ducios://home"
    if refreshPage then refreshPage() end
end)
mkSideTab("🔍", "Tìm kiếm", 106, function()
    state.page = "search"; urlBox.Text = "ducios://search"
    if refreshPage then refreshPage() end
end)
mkSideTab("☁️", "SoundCloud", 206, function()
    state.page = "sc"; urlBox.Text = "sc://links"
    if refreshPage then refreshPage() end
end)
mkSideTab("🎵", "Đang phát", 306, function()
    if state.currentIndex > 0 then
        state.page = "playing"; if refreshPage then refreshPage() end
    end
end)

--========= CONTENT =========
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -88 - 62)
content.Position = UDim2.new(0, 0, 0, 88)
content.BackgroundColor3 = Color3.fromRGB(36, 36, 42)
content.BorderSizePixel = 0
content.Parent = win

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

--========= PLAYER BAR =========
local pbar = Instance.new("Frame")
pbar.Size = UDim2.new(1, 0, 0, 62)
pbar.Position = UDim2.new(0, 0, 1, -62)
pbar.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
pbar.BorderSizePixel = 0
pbar.Parent = win

local nowName = Instance.new("TextLabel")
nowName.Size = UDim2.new(0, 130, 0, 16)
nowName.Position = UDim2.new(0, 10, 0, 6)
nowName.BackgroundTransparency = 1
nowName.Text = "Chưa phát gì"
nowName.TextColor3 = Color3.fromRGB(230, 230, 240)
nowName.TextSize = 11; nowName.Font = Enum.Font.GothamBold
nowName.TextXAlignment = Enum.TextXAlignment.Left
nowName.TextTruncate = Enum.TextTruncate.AtEnd
nowName.Parent = pbar

local nowArtist = Instance.new("TextLabel")
nowArtist.Size = UDim2.new(0, 130, 0, 14)
nowArtist.Position = UDim2.new(0, 10, 0, 22)
nowArtist.BackgroundTransparency = 1
nowArtist.Text = "DUCIOS"
nowArtist.TextColor3 = Color3.fromRGB(150, 150, 165)
nowArtist.TextSize = 9; nowArtist.Font = Enum.Font.GothamMedium
nowArtist.TextXAlignment = Enum.TextXAlignment.Left
nowArtist.TextTruncate = Enum.TextTruncate.AtEnd
nowArtist.Parent = pbar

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
volBox.Size = UDim2.new(0, 50, 0, 20)
volBox.Position = UDim2.new(1, -58, 0, 32)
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

-- SEEK INPUT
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

--========= UPDATE BAR =========
updateBar = function()
    if state.currentIndex > 0 and state.tracks[state.currentIndex] then
        nowName.Text = state.tracks[state.currentIndex].name
        nowArtist.Text = state.tracks[state.currentIndex].artist or "Roblox Audio"
    end
    playBtn.Text = state.isPlaying and "⏸" or "▶"
end

--========= REFRESH PAGE =========
refreshPage = function()
    for _, c in ipairs(scroll:GetChildren()) do
        if not c:IsA("UIListLayout") then c:Destroy() end
    end

    -- HOME
    if state.page == "home" then
        local h = Instance.new("TextLabel")
        h.Size = UDim2.new(1, 0, 0, 22); h.BackgroundTransparency = 1
        h.Text = "🎵  DUCIOS Music"
        h.TextColor3 = Color3.fromRGB(200, 140, 255)
        h.TextSize = 13; h.Font = Enum.Font.GothamBold
        h.TextXAlignment = Enum.TextXAlignment.Left; h.Parent = scroll

        local s = Instance.new("TextLabel")
        s.Size = UDim2.new(1, 0, 0, 16); s.BackgroundTransparency = 1
        s.Text = "Dán link m.soundcloud.com hoặc rbxassetid://ID vào thanh địa chỉ."
        s.TextColor3 = Color3.fromRGB(150, 150, 165); s.TextSize = 10
        s.Font = Enum.Font.GothamMedium
        s.TextXAlignment = Enum.TextXAlignment.Left; s.Parent = scroll

        for i, bm in ipairs(state.bookmarks) do
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, 0, 0, 34)
            item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
            item.Text = ""; item.AutoButtonColor = true
            item.Parent = scroll
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

            local ic = Instance.new("TextLabel")
            ic.Size = UDim2.new(0, 24, 1, 0); ic.Position = UDim2.new(0, 6, 0, 0)
            ic.BackgroundTransparency = 1; ic.Text = "🎵"
            ic.TextColor3 = Color3.fromRGB(120, 55, 190); ic.TextSize = 14
            ic.Parent = item

            local nl = Instance.new("TextLabel")
            nl.Size = UDim2.new(1, -36, 1, 0); nl.Position = UDim2.new(0, 30, 0, 0)
            nl.BackgroundTransparency = 1
            nl.Text = bm.name .. "  •  ID " .. bm.id
            nl.TextColor3 = Color3.fromRGB(220, 220, 230)
            nl.TextSize = 11; nl.Font = Enum.Font.GothamMedium
            nl.TextXAlignment = Enum.TextXAlignment.Left
            nl.TextTruncate = Enum.TextTruncate.AtEnd
            nl.Parent = item

            item.Activated:Connect(function()
                state.tracks = state.bookmarks
                playIndex(i)
                state.page = "playing"
                if refreshPage then refreshPage() end
            end)
        end

    -- SEARCH
    elseif state.page == "search" then
        local h = Instance.new("TextLabel")
        h.Size = UDim2.new(1, 0, 0, 20); h.BackgroundTransparency = 1
        h.Text = "🔍 \"" .. state.query .. "\" — " .. #state.tracks .. " kết quả"
        h.TextColor3 = Color3.fromRGB(200, 140, 255)
        h.TextSize = 12; h.Font = Enum.Font.GothamBold
        h.TextXAlignment = Enum.TextXAlignment.Left; h.Parent = scroll

        if #state.tracks == 0 then
            local e = Instance.new("TextLabel")
            e.Size = UDim2.new(1, 0, 0, 40); e.BackgroundTransparency = 1
            e.Text = "Không có kết quả. Thử dán rbxassetid://ID."
            e.TextColor3 = Color3.fromRGB(150, 150, 165)
            e.TextSize = 11; e.Font = Enum.Font.GothamMedium; e.Parent = scroll
        else
            for i, t in ipairs(state.tracks) do
                local item = Instance.new("TextButton")
                item.Size = UDim2.new(1, 0, 0, 32)
                item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
                item.Text = ""; item.AutoButtonColor = true
                item.Parent = scroll
                local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

                local num = Instance.new("TextLabel")
                num.Size = UDim2.new(0, 22, 1, 0); num.Position = UDim2.new(0, 4, 0, 0)
                num.BackgroundTransparency = 1; num.Text = tostring(i)
                num.TextColor3 = Color3.fromRGB(150, 150, 165); num.TextSize = 10
                num.Font = Enum.Font.GothamMedium; num.Parent = item

                local nl = Instance.new("TextLabel")
                nl.Size = UDim2.new(1, -30, 1, 0); nl.Position = UDim2.new(0, 26, 0, 0)
                nl.BackgroundTransparency = 1
                nl.Text = t.name
                nl.TextColor3 = Color3.fromRGB(220, 220, 230)
                nl.TextSize = 11; nl.Font = Enum.Font.GothamMedium
                nl.TextXAlignment = Enum.TextXAlignment.Left
                nl.TextTruncate = Enum.TextTruncate.AtEnd
                nl.Parent = item

                item.Activated:Connect(function()
                    playIndex(i)
                    state.page = "playing"
                    if refreshPage then refreshPage() end
                end)
            end
        end

    -- SOUNDCLOUD PANEL
    elseif state.page == "sc" then
        local h = Instance.new("TextLabel")
        h.Size = UDim2.new(1, 0, 0, 20); h.BackgroundTransparency = 1
        h.Text = "☁️  SoundCloud Mobile Links"
        h.TextColor3 = Color3.fromRGB(255, 100, 60)
        h.TextSize = 12; h.Font = Enum.Font.GothamBold
        h.TextXAlignment = Enum.TextXAlignment.Left; h.Parent = scroll

        local s = Instance.new("TextLabel")
        s.Size = UDim2.new(1, 0, 0, 24); s.BackgroundTransparency = 1
        s.Text = "Roblox không phát SoundCloud trực tiếp. Dán link mobile → nó sẽ search tên bài trong kho nhạc Roblox."
        s.TextColor3 = Color3.fromRGB(150, 150, 165); s.TextSize = 9
        s.Font = Enum.Font.GothamMedium; s.TextWrapped = true
        s.TextXAlignment = Enum.TextXAlignment.Left; s.Parent = scroll

        -- Input riêng cho link SoundCloud
        local inpFrame = Instance.new("Frame")
        inpFrame.Size = UDim2.new(1, 0, 0, 30)
        inpFrame.BackgroundColor3 = Color3.fromRGB(42, 42, 50)
        inpFrame.BorderSizePixel = 0; inpFrame.Parent = scroll
        local ifc = Instance.new("UICorner"); ifc.CornerRadius = UDim.new(0, 5); ifc.Parent = inpFrame

        local scBox = Instance.new("TextBox")
        scBox.Size = UDim2.new(1, -70, 1, 0)
        scBox.Position = UDim2.new(0, 4, 0, 0)
        scBox.BackgroundTransparency = 1
        scBox.Text = ""
        scBox.PlaceholderText = "https://m.soundcloud.com/artist/track-name"
        scBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
        scBox.TextColor3 = Color3.fromRGB(230, 230, 240)
        scBox.TextSize = 10; scBox.Font = Enum.Font.GothamMedium
        scBox.ClearTextOnFocus = false; scBox.Parent = inpFrame

        local scGo = Instance.new("TextButton")
        scGo.Size = UDim2.new(0, 56, 0, 24); scGo.Position = UDim2.new(1, -60, 0.5, -12)
        scGo.BackgroundColor3 = Color3.fromRGB(255, 100, 60)
        scGo.Text = "Phát"; scGo.TextColor3 = Color3.new(1,1,1)
        scGo.TextSize = 10; scGo.Font = Enum.Font.GothamBold
        scGo.Parent = inpFrame
        local sgc = Instance.new("UICorner"); sgc.CornerRadius = UDim.new(0, 5); sgc.Parent = scGo

        scGo.Activated:Connect(function()
            local q = parseSC(scBox.Text)
            if q then
                table.insert(state.scLinks, scBox.Text)
                urlBox.Text = "sc://" .. q
                searchTracks(q)
            end
        end)

        -- Danh sách link đã lưu
        local lh = Instance.new("TextLabel")
        lh.Size = UDim2.new(1, 0, 0, 18); lh.BackgroundTransparency = 1
        lh.Text = "Link đã lưu:"
        lh.TextColor3 = Color3.fromRGB(180, 180, 195)
        lh.TextSize = 10; lh.Font = Enum.Font.GothamBold
        lh.TextXAlignment = Enum.TextXAlignment.Left; lh.Parent = scroll

        for i, link in ipairs(state.scLinks) do
            local item = Instance.new("TextButton")
            item.Size = UDim2.new(1, 0, 0, 32)
            item.BackgroundColor3 = Color3.fromRGB(46, 46, 54)
            item.Text = ""; item.AutoButtonColor = true
            item.Parent = scroll
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = item

            local ic = Instance.new("TextLabel")
            ic.Size = UDim2.new(0, 22, 1, 0); ic.Position = UDim2.new(0, 4, 0, 0)
            ic.BackgroundTransparency = 1; ic.Text = "☁️"
            ic.TextColor3 = Color3.fromRGB(255, 100, 60); ic.TextSize = 12
            ic.Parent = item

            local nl = Instance.new("TextLabel")
            nl.Size = UDim2.new(1, -80, 1, 0); nl.Position = UDim2.new(0, 26, 0, 0)
            nl.BackgroundTransparency = 1
            nl.Text = link
            nl.TextColor3 = Color3.fromRGB(220, 220, 230)
            nl.TextSize = 10; nl.Font = Enum.Font.GothamMedium
            nl.TextXAlignment = Enum.TextXAlignment.Left
            nl.TextTruncate = Enum.TextTruncate.AtEnd
            nl.Parent = item

            local del = Instance.new("TextButton")
            del.Size = UDim2.new(0, 22, 0, 22); del.Position = UDim2.new(1, -28, 0.5, -11)
            del.BackgroundColor3 = Color3.fromRGB(60, 30, 30)
            del.Text = "×"; del.TextColor3 = Color3.fromRGB(255, 160, 160)
            del.TextSize = 14; del.Font = Enum.Font.GothamBold
            del.Parent = item
            local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = del
            del.Activated:Connect(function()
                table.remove(state.scLinks, i)
                if refreshPage then refreshPage() end
            end)

            item.Activated:Connect(function()
                local q = parseSC(link)
                if q then
                    urlBox.Text = "sc://" .. q
                    searchTracks(q)
                end
            end)
        end

    -- PLAYING
    elseif state.page == "playing" then
        if state.currentIndex > 0 and state.tracks[state.currentIndex] then
            local t = state.tracks[state.currentIndex]
            local cover = Instance.new("Frame")
            cover.Size = UDim2.new(0, 120, 0, 120)
            cover.Position = UDim2.new(0.5, -60, 0, 6)
            cover.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
            cover.BorderSizePixel = 0; cover.Parent = scroll
            local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = cover

            local ci = Instance.new("TextLabel")
            ci.Size = UDim2.fromScale(1, 1); ci.BackgroundTransparency = 1
            ci.Text = "🎵"; ci.TextColor3 = Color3.new(1,1,1); ci.TextSize = 48
            ci.Parent = cover

            local tl = Instance.new("TextLabel")
            tl.Size = UDim2.new(1, 0, 0, 22); tl.BackgroundTransparency = 1
            tl.Text = t.name; tl.TextColor3 = Color3.new(1,1,1)
            tl.TextSize = 14; tl.Font = Enum.Font.GothamBold
            tl.TextWrapped = true; tl.Parent = scroll

            local st = Instance.new("TextLabel")
            st.Size = UDim2.new(1, 0, 0, 18); st.BackgroundTransparency = 1
            st.Text = state.isPlaying and "▶ Đang phát..." or "⏸ Tạm dừng"
            st.TextColor3 = Color3.fromRGB(120, 255, 120)
            st.TextSize = 11; st.Font = Enum.Font.GothamMedium
            st.Parent = scroll
        end
    end
end

--========= UPDATE TIME =========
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

player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("DUCIOS BROWSER v3 loaded.")

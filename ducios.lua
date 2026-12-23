--================================================
-- DUCIOS BROWSER — Music Player
-- Chrome-style UI with DUCIOS branding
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
    tracks        = {},
    currentIndex  = 0,
    isPlaying     = false,
    volume        = 0.5,
    repeatMode    = "off",     -- off | one | all
    currentPage   = "home",
    searchQuery   = "",
    history       = {},
    historyIndex  = -1,
    bookmarks     = {
        { id = "1837879083", name = "Chill Vibes",  artist = "SoundCloud" },
        { id = "1837879789", name = "Lo-fi Study",  artist = "SoundCloud" },
        { id = "1837475963", name = "Deep House",   artist = "SoundCloud" },
        { id = "1837628490", name = "Trap Nation",  artist = "SoundCloud" },
        { id = "1838085132", name = "EDM Mix",      artist = "SoundCloud" },
        { id = "1838102627", name = "R&B Chill",    artist = "SoundCloud" },
    },
}

--========= AUDIO =========
local audio = Instance.new("Sound")
audio.Volume  = state.volume
audio.Parent  = SoundService

--========= HELPERS =========
local function fmtTime(s)
    s = math.floor(s or 0)
    return string.format("%d:%02d", math.floor(s/60), s % 60)
end

local function setVolume(v)
    state.volume = math.clamp(v, 0, 1)
    audio.Volume = state.volume
end

--========= PLAYBACK LOGIC =========
local refreshPage, updatePlayerBar -- forward refs

local function playIndex(i)
    if not state.tracks[i] then return end
    state.currentIndex = i
    local t = state.tracks[i]
    audio:Stop()
    audio.SoundId = "rbxassetid://" .. tostring(t.id)
    audio.Looped  = (state.repeatMode == "one")
    audio:Play()
    state.isPlaying = true
    if refreshPage    then refreshPage()    end
    if updatePlayerBar then updatePlayerBar() end
end

local function playDirect(id, name)
    state.tracks = { { id = tostring(id), name = name or ("Track " .. id), artist = "Direct URL" } }
    playIndex(1)
    state.currentPage = "playing"
    if refreshPage then refreshPage() end
end

local function togglePlay()
    if not audio.SoundId or audio.SoundId == "" then return end
    if audio.IsPlaying then
        audio:Pause()
        state.isPlaying = false
    else
        audio:Resume()
        state.isPlaying = true
    end
    if updatePlayerBar then updatePlayerBar() end
    if state.currentPage == "playing" and refreshPage then refreshPage() end
end

local function nextTrack()
    if #state.tracks == 0 then return end
    local i = state.currentIndex + 1
    if i > #state.tracks then
        if state.repeatMode == "all" then i = 1
        else
            audio:Stop(); state.isPlaying = false
            if updatePlayerBar then updatePlayerBar() end
            return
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

--========= SEARCH (HTTP) =========
local function searchTracks(query)
    state.searchQuery = query
    state.tracks = {}

    local ok, raw = pcall(function()
        local url = "https://apis.roblox.com/toolbox-service/v1/marketplace/3?limit=25&keyword="
                    .. HttpService:UrlEncode(query)
        return game:HttpGet(url)
    end)

    if ok and raw then
        local ok2, data = pcall(function() return HttpService:JSONDecode(raw) end)
        if ok2 and type(data) == "table" then
            local items = data.data or {}
            for _, it in ipairs(items) do
                local id = (it.asset and it.asset.id) or it.id or it.assetId
                local nm = it.name or it.Name or "Track"
                local cr = (it.creator and it.creator.name) or it.creatorName or "Roblox"
                if id then
                    table.insert(state.tracks, { id = tostring(id), name = nm, artist = cr })
                end
            end
        end
    end

    -- Fallback: filter bookmarks
    if #state.tracks == 0 then
        for _, b in ipairs(state.bookmarks) do
            if b.name:lower():find(query:lower(), 1, true) then
                table.insert(state.tracks, b)
            end
        end
    end

    state.currentPage = "search"
    if refreshPage then refreshPage() end
end

--========= UI =========
local W, H = 750, 520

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
win.BackgroundColor3 = Color3.fromRGB(32, 32, 37)
win.BorderSizePixel  = 0
win.Active           = true
win.Draggable        = true
win.Parent           = gui

local wc = Instance.new("UICorner"); wc.CornerRadius = UDim.new(0, 10); wc.Parent = win
local ws = Instance.new("UIStroke"); ws.Color = Color3.fromRGB(100, 60, 160); ws.Thickness = 1.5; ws.Transparency = 0.5; ws.Parent = win

--========= TITLE BAR =========
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 34)
titleBar.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
titleBar.BorderSizePixel = 0
titleBar.Parent = win

local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 10); tbc.Parent = titleBar
local tbfix = Instance.new("Frame")
tbfix.Size = UDim2.new(1, 0, 0, 10); tbfix.Position = UDim2.new(0, 0, 1, -10)
tbfix.BackgroundColor3 = Color3.fromRGB(28, 28, 32); tbfix.BorderSizePixel = 0; tbfix.Parent = titleBar

for i = 1, 3 do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0, 12, 0, 12)
    dot.Position = UDim2.new(0, 14 + (i-1)*18, 0.5, -6)
    dot.BackgroundColor3 = (i == 3) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(60, 60, 70)
    dot.BorderSizePixel = 0
    dot.Parent = titleBar
    local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(1, 0); dc.Parent = dot
end

local activeTab = Instance.new("Frame")
activeTab.Size = UDim2.new(0, 180, 0, 26)
activeTab.Position = UDim2.new(0, 80, 0, 4)
activeTab.BackgroundColor3 = Color3.fromRGB(48, 48, 55)
activeTab.BorderSizePixel = 0
activeTab.Parent = titleBar
local atc = Instance.new("UICorner"); atc.CornerRadius = UDim.new(0, 6); atc.Parent = activeTab

local tabIcon = Instance.new("TextLabel")
tabIcon.Size = UDim2.new(0, 20, 1, 0); tabIcon.Position = UDim2.new(0, 6, 0, 0)
tabIcon.BackgroundTransparency = 1
tabIcon.Text = "🎵"; tabIcon.TextColor3 = Color3.fromRGB(255, 100, 60); tabIcon.TextSize = 14
tabIcon.Parent = activeTab

local tabText = Instance.new("TextLabel")
tabText.Size = UDim2.new(1, -30, 1, 0); tabText.Position = UDim2.new(0, 26, 0, 0)
tabText.BackgroundTransparency = 1
tabText.Text = "DUCIOS Music"; tabText.TextColor3 = Color3.fromRGB(220, 220, 230)
tabText.TextSize = 12; tabText.Font = Enum.Font.GothamMedium
tabText.TextXAlignment = Enum.TextXAlignment.Left
tabText.Parent = activeTab

local brand = Instance.new("TextLabel")
brand.Size = UDim2.new(0, 120, 1, 0); brand.Position = UDim2.new(1, -130, 0, 0)
brand.BackgroundTransparency = 1
brand.Text = "DUCIOS"; brand.TextColor3 = Color3.fromRGB(180, 120, 255)
brand.TextSize = 13; brand.Font = Enum.Font.GothamBold
brand.TextXAlignment = Enum.TextXAlignment.Right
brand.Parent = titleBar

--========= ADDRESS BAR =========
local addrBar = Instance.new("Frame")
addrBar.Size = UDim2.new(1, 0, 0, 40)
addrBar.Position = UDim2.new(0, 0, 0, 34)
addrBar.BackgroundColor3 = Color3.fromRGB(32, 32, 37)
addrBar.BorderSizePixel = 0
addrBar.Parent = win

local function mkNavBtn(icon, xPos, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 28, 0, 28)
    b.Position = UDim2.new(0, xPos, 0.5, -14)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    b.Text = icon; b.TextColor3 = Color3.fromRGB(200, 200, 220)
    b.TextSize = 16; b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true; b.Parent = addrBar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

local function goBack()
    if state.historyIndex > 0 then
        state.historyIndex = state.historyIndex - 1
        local p = state.history[state.historyIndex]
        state.currentPage = p.page
        state.searchQuery = p.query or ""
        if refreshPage then refreshPage() end
    end
end

local function goFwd()
    if state.historyIndex < #state.history - 1 then
        state.historyIndex = state.historyIndex + 1
        local p = state.history[state.historyIndex]
        state.currentPage = p.page
        state.searchQuery = p.query or ""
        if refreshPage then refreshPage() end
    end
end

mkNavBtn("←", 8, goBack)
mkNavBtn("→", 40, goFwd)
mkNavBtn("↻", 72, function()
    if state.currentPage == "search" and state.searchQuery ~= "" then
        searchTracks(state.searchQuery)
    end
end)

local urlBox = Instance.new("TextBox")
urlBox.Size = UDim2.new(1, -240, 0, 30)
urlBox.Position = UDim2.new(0, 112, 0.5, -15)
urlBox.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
urlBox.Text = "ducios://home"
urlBox.PlaceholderText = "Nhập rbxassetid://ID, link soundcloud, hoặc từ khoá..."
urlBox.TextColor3 = Color3.fromRGB(230, 230, 240)
urlBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 140)
urlBox.TextSize = 13
urlBox.Font = Enum.Font.GothamMedium
urlBox.ClearTextOnFocus = false
urlBox.Parent = addrBar
local ubc = Instance.new("UICorner"); ubc.CornerRadius = UDim.new(1, 0); ubc.Parent = urlBox

local goBtn = Instance.new("TextButton")
goBtn.Size = UDim2.new(0, 70, 0, 30)
goBtn.Position = UDim2.new(1, -80, 0.5, -15)
goBtn.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
goBtn.Text = "Đi"; goBtn.TextColor3 = Color3.new(1,1,1)
goBtn.TextSize = 13; goBtn.Font = Enum.Font.GothamBold
goBtn.Parent = addrBar
local gbc = Instance.new("UICorner"); gbc.CornerRadius = UDim.new(1, 0); gbc.Parent = goBtn

local function navigateTo(input)
    if not input or input == "" then return end
    local u = input:gsub("^%s+", ""):gsub("%s+$", "")
    table.insert(state.history, { page = state.currentPage, query = state.searchQuery, url = u })
    state.historyIndex = #state.history - 1

    local directId = u:match("rbxassetid://(%d+)") or u:match("^(%d+)$")
    if directId then
        playDirect(directId, "Track " .. directId)
        urlBox.Text = "rbxassetid://" .. directId
        return
    end

    if u:lower():find("soundcloud%.com") then
        local query = u:match("soundcloud%.com/[^/]+/([^/?#]+)") or "soundcloud"
        query = query:gsub("%-", " ")
        searchTracks(query)
        urlBox.Text = "ducios://search/" .. query
        return
    end

    if u:lower() == "ducios://home" or u:lower() == "home" then
        state.currentPage = "home"
        if refreshPage then refreshPage() end
        return
    end

    searchTracks(u)
    urlBox.Text = "ducios://search/" .. u
end

goBtn.Activated:Connect(function() navigateTo(urlBox.Text) end)
urlBox.FocusLost:Connect(function(enter) if enter then navigateTo(urlBox.Text) end end)

--========= BODY =========
local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -34-40-56)
body.Position = UDim2.new(0, 0, 0, 74)
body.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
body.BorderSizePixel = 0
body.Parent = win

-- SIDEBAR
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 170, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
sidebar.BorderSizePixel = 0
sidebar.Parent = body

local sideTitle = Instance.new("TextLabel")
sideTitle.Size = UDim2.new(1, 0, 0, 26)
sideTitle.Position = UDim2.new(0, 12, 0, 6)
sideTitle.BackgroundTransparency = 1
sideTitle.Text = "THƯ VIỆN"
sideTitle.TextColor3 = Color3.fromRGB(150, 100, 220)
sideTitle.TextSize = 11
sideTitle.Font = Enum.Font.GothamBold
sideTitle.TextXAlignment = Enum.TextXAlignment.Left
sideTitle.Parent = sidebar

local sidePad = Instance.new("Frame")
sidePad.Size = UDim2.new(1, -12, 1, -40)
sidePad.Position = UDim2.new(0, 8, 0, 32)
sidePad.BackgroundTransparency = 1
sidePad.Parent = sidebar

local sideScroll = Instance.new("ScrollingFrame")
sideScroll.Size = UDim2.fromScale(1, 1)
sideScroll.BackgroundTransparency = 1
sideScroll.BorderSizePixel = 0
sideScroll.ScrollBarThickness = 3
sideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
sideScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
sideScroll.Parent = sidePad

local sideLayout = Instance.new("UIListLayout")
sideLayout.Padding = UDim.new(0, 3)
sideLayout.Parent = sideScroll

local function mkSideItem(icon, text, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 28)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
    b.Text = "  " .. icon .. "  " .. text
    b.TextColor3 = Color3.fromRGB(210, 210, 220)
    b.TextSize = 12
    b.Font = Enum.Font.GothamMedium
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.AutoButtonColor = true
    b.Parent = sideScroll
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 5); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkSideItem("🏠", "Trang chủ", function()
    state.currentPage = "home"; urlBox.Text = "ducios://home"
    if refreshPage then refreshPage() end
end)
mkSideItem("🔍", "Tìm kiếm", function()
    state.currentPage = "search"; urlBox.Text = "ducios://search"
    if refreshPage then refreshPage() end
end)
mkSideItem("🎵", "Đang phát", function()
    if state.currentIndex > 0 then
        state.currentPage = "playing"
        if refreshPage then refreshPage() end
    end
end)

-- CONTENT
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -170, 1, 0)
content.Position = UDim2.new(0, 170, 0, 0)
content.BackgroundColor3 = Color3.fromRGB(38, 38, 44)
content.BorderSizePixel = 0
content.Parent = body

local contentScroll = Instance.new("ScrollingFrame")
contentScroll.Size = UDim2.new(1, -20, 1, -20)
contentScroll.Position = UDim2.new(0, 10, 0, 10)
contentScroll.BackgroundTransparency = 1
contentScroll.BorderSizePixel = 0
contentScroll.ScrollBarThickness = 4
contentScroll.ScrollBarImageColor3 = Color3.fromRGB(120, 55, 190)
contentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
contentScroll.Parent = content

local contentLayout = Instance.new("UIListLayout")
contentLayout.Padding = UDim.new(0, 6)
contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
contentLayout.Parent = contentScroll

-- PLAYER BAR
local playerBar = Instance.new("Frame")
playerBar.Size = UDim2.new(1, 0, 0, 56)
playerBar.Position = UDim2.new(0, 0, 1, -56)
playerBar.BackgroundColor3 = Color3.fromRGB(26, 26, 30)
playerBar.BorderSizePixel = 0
playerBar.Parent = win

local nowName = Instance.new("TextLabel")
nowName.Size = UDim2.new(0, 160, 0, 18)
nowName.Position = UDim2.new(0, 12, 0, 8)
nowName.BackgroundTransparency = 1
nowName.Text = "Chưa phát gì"
nowName.TextColor3 = Color3.fromRGB(230, 230, 240)
nowName.TextSize = 12
nowName.Font = Enum.Font.GothamBold
nowName.TextXAlignment = Enum.TextXAlignment.Left
nowName.TextTruncate = Enum.TextTruncate.AtEnd
nowName.Parent = playerBar

local nowArtist = Instance.new("TextLabel")
nowArtist.Size = UDim2.new(0, 160, 0, 16)
nowArtist.Position = UDim2.new(0, 12, 0, 26)
nowArtist.BackgroundTransparency = 1
nowArtist.Text = "DUCIOS Music"
nowArtist.TextColor3 = Color3.fromRGB(160, 160, 175)
nowArtist.TextSize = 10
nowArtist.Font = Enum.Font.GothamMedium
nowArtist.TextXAlignment = Enum.TextXAlignment.Left
nowArtist.TextTruncate = Enum.TextTruncate.AtEnd
nowArtist.Parent = playerBar

local ctrlFrame = Instance.new("Frame")
ctrlFrame.Size = UDim2.new(0, 120, 0, 30)
ctrlFrame.Position = UDim2.new(0, 185, 0.5, -15)
ctrlFrame.BackgroundTransparency = 1
ctrlFrame.Parent = playerBar

local function mkCtrl(icon, x, cb, sz)
    sz = sz or 30
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, sz, 0, sz)
    b.Position = UDim2.new(0, x, 0.5, -sz/2)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
    b.Text = icon
    b.TextColor3 = Color3.fromRGB(220, 220, 230)
    b.TextSize = sz >= 36 and 16 or 14
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = ctrlFrame
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = b
    b.Activated:Connect(function() if cb then cb() end end)
    return b
end

mkCtrl("⏮", 0, prevTrack, 30)
local playBtn = mkCtrl("▶", 40, togglePlay, 36)
mkCtrl("⏭", 85, nextTrack, 30)

-- SEEK
local seekBar = Instance.new("Frame")
seekBar.Size = UDim2.new(0, 220, 0, 4)
seekBar.Position = UDim2.new(0, 320, 0.5, -2)
seekBar.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
seekBar.BorderSizePixel = 0
seekBar.Parent = playerBar
local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(1, 0); sbc.Parent = seekBar

local seekFill = Instance.new("Frame")
seekFill.Size = UDim2.new(0, 0, 1, 0)
seekFill.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
seekFill.BorderSizePixel = 0
seekFill.Parent = seekBar
local sfc = Instance.new("UICorner"); sfc.CornerRadius = UDim.new(1, 0); sfc.Parent = seekFill

local seekBtn = Instance.new("TextButton")
seekBtn.Size = UDim2.fromScale(1, 1); seekBtn.BackgroundTransparency = 1
seekBtn.Text = ""; seekBtn.Parent = seekBar

local curTime = Instance.new("TextLabel")
curTime.Size = UDim2.new(0, 36, 0, 16)
curTime.Position = UDim2.new(0, 320, 0, 6)
curTime.BackgroundTransparency = 1
curTime.Text = "0:00"; curTime.TextColor3 = Color3.fromRGB(160, 160, 175)
curTime.TextSize = 10; curTime.Font = Enum.Font.GothamMedium
curTime.Parent = playerBar

local durTime = Instance.new("TextLabel")
durTime.Size = UDim2.new(0, 36, 0, 16)
durTime.Position = UDim2.new(0, 504, 0, 6)
durTime.BackgroundTransparency = 1
durTime.Text = "0:00"; durTime.TextColor3 = Color3.fromRGB(160, 160, 175)
durTime.TextSize = 10; durTime.Font = Enum.Font.GothamMedium
durTime.TextXAlignment = Enum.TextXAlignment.Right
durTime.Parent = playerBar

-- VOLUME
local volIcon = Instance.new("TextLabel")
volIcon.Size = UDim2.new(0, 20, 0, 20)
volIcon.Position = UDim2.new(1, -140, 0.5, -10)
volIcon.BackgroundTransparency = 1
volIcon.Text = "🔊"; volIcon.TextColor3 = Color3.fromRGB(200, 200, 220)
volIcon.TextSize = 14; volIcon.Parent = playerBar

local volBar = Instance.new("Frame")
volBar.Size = UDim2.new(0, 100, 0, 4)
volBar.Position = UDim2.new(1, -115, 0.5, -2)
volBar.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
volBar.BorderSizePixel = 0
volBar.Parent = playerBar
local vbc = Instance.new("UICorner"); vbc.CornerRadius = UDim.new(1, 0); vbc.Parent = volBar

local volFill = Instance.new("Frame")
volFill.Size = UDim2.new(0.5, 0, 1, 0)
volFill.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
volFill.BorderSizePixel = 0
volFill.Parent = volBar
local vfc = Instance.new("UICorner"); vfc.CornerRadius = UDim.new(1, 0); vfc.Parent = volFill

local volBtn = Instance.new("TextButton")
volBtn.Size = UDim2.fromScale(1, 1); volBtn.BackgroundTransparency = 1
volBtn.Text = ""; volBtn.Parent = volBar

-- SEEK & VOLUME INTERACTION
local seeking = false
local function seekFromX(x)
    local abs = seekBar.AbsolutePosition.X
    local w = seekBar.AbsoluteSize.X
    if w <= 0 then return end
    local p = math.clamp((x - abs) / w, 0, 1)
    seekFill.Size = UDim2.new(p, 0, 1, 0)
    if audio.TimeLength > 0 then audio.TimePosition = audio.TimeLength * p end
end

seekBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        seeking = true; seekFromX(i.Position.X)
    end
end)
UIS.InputChanged:Connect(function(i)
    if seeking and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        seekFromX(i.Position.X)
    end
end)

local vAdjusting = false
local function volFromX(x)
    local abs = volBar.AbsolutePosition.X
    local w = volBar.AbsoluteSize.X
    if w <= 0 then return end
    local p = math.clamp((x - abs) / w, 0, 1)
    volFill.Size = UDim2.new(p, 0, 1, 0)
    setVolume(p)
end
volBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        vAdjusting = true; volFromX(i.Position.X)
    end
end)
UIS.InputChanged:Connect(function(i)
    if vAdjusting and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        volFromX(i.Position.X)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        seeking = false; vAdjusting = false
    end
end)

--========= UPDATE BAR =========
updatePlayerBar = function()
    if state.currentIndex > 0 and state.tracks[state.currentIndex] then
        local t = state.tracks[state.currentIndex]
        nowName.Text = t.name
        nowArtist.Text = t.artist or "Unknown"
    else
        nowName.Text = "Chưa phát gì"
        nowArtist.Text = "DUCIOS Music"
    end
    playBtn.Text = state.isPlaying and "⏸" or "▶"
end

--========= REFRESH PAGE =========
refreshPage = function()
    for _, c in ipairs(contentScroll:GetChildren()) do
        if c:IsA("Frame") or c:IsA("TextLabel") or c:IsA("TextButton") then c:Destroy() end
    end

    if state.currentPage == "home" then
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, 0, 0, 30)
        header.BackgroundTransparency = 1
        header.Text = "🎵  DUCIOS Music — SoundCloud style"
        header.TextColor3 = Color3.fromRGB(200, 140, 255)
        header.TextSize = 15
        header.Font = Enum.Font.GothamBold
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Parent = contentScroll

        local sub = Instance.new("TextLabel")
        sub.Size = UDim2.new(1, 0, 0, 20)
        sub.BackgroundTransparency = 1
        sub.Text = "Nhập 'rbxassetid://ID' hoặc link SoundCloud vào thanh địa chỉ để phát."
        sub.TextColor3 = Color3.fromRGB(160, 160, 175)
        sub.TextSize = 11
        sub.Font = Enum.Font.GothamMedium
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.Parent = contentScroll

        local grid = Instance.new("Frame")
        grid.Size = UDim2.new(1, 0, 0, 320)
        grid.BackgroundTransparency = 1
        grid.Parent = contentScroll

        for i, bm in ipairs(state.bookmarks) do
            local card = Instance.new("TextButton")
            card.Size = UDim2.new(0, 140, 0, 140)
            card.Position = UDim2.new(0, ((i-1) % 3) * 150, 0, math.floor((i-1)/3) * 150)
            card.BackgroundColor3 = Color3.fromRGB(48, 48, 55)
            card.Text = ""
            card.AutoButtonColor = true
            card.Parent = grid
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = card

            local cover = Instance.new("Frame")
            cover.Size = UDim2.new(1, -16, 0, 80)
            cover.Position = UDim2.new(0, 8, 0, 8)
            cover.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
            cover.BorderSizePixel = 0
            cover.Parent = card
            local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = cover

            local coverIcon = Instance.new("TextLabel")
            coverIcon.Size = UDim2.fromScale(1, 1)
            coverIcon.BackgroundTransparency = 1
            coverIcon.Text = "🎵"
            coverIcon.TextColor3 = Color3.new(1, 1, 1)
            coverIcon.TextSize = 36
            coverIcon.Parent = cover

            local nameL = Instance.new("TextLabel")
            nameL.Size = UDim2.new(1, -16, 0, 18)
            nameL.Position = UDim2.new(0, 8, 1, -38)
            nameL.BackgroundTransparency = 1
            nameL.Text = bm.name
            nameL.TextColor3 = Color3.fromRGB(230, 230, 240)
            nameL.TextSize = 12
            nameL.Font = Enum.Font.GothamBold
            nameL.TextXAlignment = Enum.TextXAlignment.Left
            nameL.TextTruncate = Enum.TextTruncate.AtEnd
            nameL.Parent = card

            local artistL = Instance.new("TextLabel")
            artistL.Size = UDim2.new(1, -16, 0, 14)
            artistL.Position = UDim2.new(0, 8, 1, -20)
            artistL.BackgroundTransparency = 1
            artistL.Text = bm.artist
            artistL.TextColor3 = Color3.fromRGB(160, 160, 175)
            artistL.TextSize = 10
            artistL.Font = Enum.Font.GothamMedium
            artistL.TextXAlignment = Enum.TextXAlignment.Left
            artistL.TextTruncate = Enum.TextTruncate.AtEnd
            artistL.Parent = card

            card.Activated:Connect(function()
                state.tracks = state.bookmarks
                playIndex(i)
                state.currentPage = "playing"
                if refreshPage then refreshPage() end
            end)
        end

    elseif state.currentPage == "search" then
        local header = Instance.new("TextLabel")
        header.Size = UDim2.new(1, 0, 0, 26)
        header.BackgroundTransparency = 1
        header.Text = "🔍 Kết quả: \"" .. state.searchQuery .. "\"  (" .. #state.tracks .. ")"
        header.TextColor3 = Color3.fromRGB(200, 140, 255)
        header.TextSize = 14
        header.Font = Enum.Font.GothamBold
        header.TextXAlignment = Enum.TextXAlignment.Left
        header.Parent = contentScroll

        if #state.tracks == 0 then
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 60)
            empty.BackgroundTransparency = 1
            empty.Text = "Không tìm thấy kết quả.\nThử nhập 'rbxassetid://ID' hoặc từ khoá khác."
            empty.TextColor3 = Color3.fromRGB(160, 160, 175)
            empty.TextSize = 12
            empty.Font = Enum.Font.GothamMedium
            empty.Parent = contentScroll
        else
            for i, t in ipairs(state.tracks) do
                local item = Instance.new("TextButton")
                item.Size = UDim2.new(1, 0, 0, 44)
                item.BackgroundColor3 = Color3.fromRGB(48, 48, 55)
                item.Text = ""
                item.AutoButtonColor = true
                item.Parent = contentScroll
                local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = item

                local num = Instance.new("TextLabel")
                num.Size = UDim2.new(0, 30, 1, 0)
                num.Position = UDim2.new(0, 6, 0, 0)
                num.BackgroundTransparency = 1
                num.Text = tostring(i)
                num.TextColor3 = Color3.fromRGB(160, 160, 175)
                num.TextSize = 12
                num.Font = Enum.Font.GothamMedium
                num.Parent = item

                local icon = Instance.new("TextLabel")
                icon.Size = UDim2.new(0, 30, 1, 0)
                icon.Position = UDim2.new(0, 36, 0, 0)
                icon.BackgroundTransparency = 1
                icon.Text = "🎵"
                icon.TextColor3 = Color3.fromRGB(120, 55, 190)
                icon.TextSize = 16
                icon.Parent = item

                local nL = Instance.new("TextLabel")
                nL.Size = UDim2.new(1, -80, 1, 0)
                nL.Position = UDim2.new(0, 70, 0, 0)
                nL.BackgroundTransparency = 1
                nL.Text = t.name .. "  •  " .. (t.artist or "Roblox")
                nL.TextColor3 = Color3.fromRGB(230, 230, 240)
                nL.TextSize = 12
                nL.Font = Enum.Font.GothamMedium
                nL.TextXAlignment = Enum.TextXAlignment.Left
                nL.TextTruncate = Enum.TextTruncate.AtEnd
                nL.Parent = item

                item.Activated:Connect(function()
                    playIndex(i)
                    state.currentPage = "playing"
                    if refreshPage then refreshPage() end
                end)
            end
        end

    elseif state.currentPage == "playing" then
        if state.currentIndex > 0 and state.tracks[state.currentIndex] then
            local t = state.tracks[state.currentIndex]
            local cover = Instance.new("Frame")
            cover.Size = UDim2.new(0, 200, 0, 200)
            cover.Position = UDim2.new(0.5, -100, 0, 20)
            cover.BackgroundColor3 = Color3.fromRGB(120, 55, 190)
            cover.BorderSizePixel = 0
            cover.Parent = contentScroll
            local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 12); cc.Parent = cover

            local coverIcon = Instance.new("TextLabel")
            coverIcon.Size = UDim2.fromScale(1, 1)
            coverIcon.BackgroundTransparency = 1
            coverIcon.Text = "🎵"
            coverIcon.TextColor3 = Color3.new(1, 1, 1)
            coverIcon.TextSize = 60
            coverIcon.Parent = cover

            local title = Instance.new("TextLabel")
            title.Size = UDim2.new(1, 0, 0, 30)
            title.Position = UDim2.new(0, 0, 0, 240)
            title.BackgroundTransparency = 1
            title.Text = t.name
            title.TextColor3 = Color3.fromRGB(255, 255, 255)
            title.TextSize = 18
            title.Font = Enum.Font.GothamBold
            title.Parent = contentScroll

            local artist = Instance.new("TextLabel")
            artist.Size = UDim2.new(1, 0, 0, 20)
            artist.Position = UDim2.new(0, 0, 0, 270)
            artist.BackgroundTransparency = 1
            artist.Text = t.artist or "Unknown"
            artist.TextColor3 = Color3.fromRGB(180, 180, 200)
            artist.TextSize = 13
            artist.Font = Enum.Font.GothamMedium
            artist.Parent = contentScroll

            local status = Instance.new("TextLabel")
            status.Size = UDim2.new(1, 0, 0, 20)
            status.Position = UDim2.new(0, 0, 0, 300)
            status.BackgroundTransparency = 1
            status.Text = state.isPlaying and "▶ Đang phát..." or "⏸ Tạm dừng"
            status.TextColor3 = Color3.fromRGB(120, 255, 120)
            status.TextSize = 12
            status.Font = Enum.Font.GothamMedium
            status.Parent = contentScroll
        else
            local empty = Instance.new("TextLabel")
            empty.Size = UDim2.new(1, 0, 0, 40)
            empty.BackgroundTransparency = 1
            empty.Text = "Chưa chọn bài nào.\nVào Trang chủ hoặc Tìm kiếm để chọn nhạc."
            empty.TextColor3 = Color3.fromRGB(160, 160, 175)
            empty.TextSize = 12
            empty.Font = Enum.Font.GothamMedium
            empty.Parent = contentScroll
        end
    end
end

--========= UPDATE TIME =========
RunService.Heartbeat:Connect(function()
    if audio.TimeLength > 0 and not seeking then
        local p = audio.TimePosition / audio.TimeLength
        seekFill.Size = UDim2.new(p, 0, 1, 0)
        curTime.Text = fmtTime(audio.TimePosition)
        durTime.Text = fmtTime(audio.TimeLength)
    end
end)

--========= KEYBOARD =========
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Space then
        togglePlay()
    elseif input.KeyCode == Enum.KeyCode.RightArrow then
        nextTrack()
    elseif input.KeyCode == Enum.KeyCode.LeftArrow then
        prevTrack()
    end
end)

--========= INIT =========
refreshPage()
updatePlayerBar()

player.AncestryChanged:Connect(function(_, parent)
    if not parent then pcall(function() gui:Destroy() end) end
end)

print("DUCIOS BROWSER loaded.")

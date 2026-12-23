--[[
============================================================
  DUCIOS v18 - Futuristic Mechanical HUD
  • Rayfield UI + Sci-Fi overlay
  • Fix click bug (screen center, not 0,0)
  • 3 input fallbacks
============================================================
]]

if not game:IsLoaded() then
    local done = false
    task.spawn(function() pcall(function() game.Loaded:Wait() end); done = true end)
    local t = 0
    while not done and t < 30 do task.wait(0.5); t = t + 0.5 end
end
task.wait(1)

-- ============ LOAD RAYFIELD ============
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
if not Rayfield then
    warn("[Ducios] ❌ Rayfield failed")
    return
end

-- ============ SERVICES ============
local Players = game:GetService("Players")
local RunSvc = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenSvc = game:GetService("TweenService")
local LP = Players.LocalPlayer
local PGui = LP:WaitForChild("PlayerGui")

-- ============ DIAGNOSTIC ============
print("═══════════════════════════════════════════")
print("[Ducios v18] DIAGNOSTIC")
print("───────────────────────────────────────────")
print("Executor:", identifyexecutor and identifyexecutor() or "unknown")
print("mouse1click:", mouse1click ~= nil)
print("mouse1press:", mouse1press ~= nil)
print("keypress:", keypress ~= nil)
print("keyclick:", keyclick ~= nil)
print("setfpscap:", setfpscap ~= nil)
print("Character:", LP.Character and "OK" or "NIL")
print("═══════════════════════════════════════════")

-- ============ STATE ============
local T = {
    autoFarm = false, farmDelay = 0.12, useSkills = true, useQuest = true,
    farmMode = "Level", selectedMob = "Bandit",
    autoChest = false, autoChestFly = true,
    autoMaterials = false, autoBerry = false, autoFruit = false,
    autoMastery = false, autoBoss = false,
    autoStats = false, autoBuso = false, autoKen = false,
    autoSell = false,
    fastWalk = false, walkSpeed = 100,
    highJump = false, jumpPower = 150, infiniteJump = false,
    walkWater = false, autoSail = false, sailSpeed = 150,
    fly = false, flySpeed = 100,
    noClip = false,
    noFog = false, lowGfx = false,
    fpsUnlock = false, fpsTarget = 120,
    playerESP = false, fruitESP = false, chestESP = false, bossESP = false,
    antiAFK = false,
}

-- ============ HELPERS ============
local function getChar() return LP.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function getPos() local h = getHRP(); return h and h.Position end

-- ============ INPUT — CRITICAL FIX ============
local inputStatus = {click = "none", key = "none"}

local function doClick()
    -- FIX: click SCREEN CENTER, not (0.5, 0.5) pixel
    local cam = WS.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X / 2, vp.Y / 2)

    -- Method 1: executor mouse1click
    local ok1 = pcall(function()
        if mouse1click then
            inputStatus.click = "mouse1click"
            mouse1click()
        end
    end)

    -- Method 2: mouse1press/release
    pcall(function()
        if mouse1press and mouse1release then
            inputStatus.click = inputStatus.click == "none" and "mouse1press" or inputStatus.click
            mouse1press()
            task.wait(0.03)
            mouse1release()
        end
    end)

    -- Method 3: VU at screen center
    pcall(function()
        if not ok1 then
            inputStatus.click = inputStatus.click == "none" and "VU" or inputStatus.click
        end
        VU:ClickButton1(center)
    end)
end

local function doKey(keyCode)
    -- Method 1: executor keypress/keyrelease
    pcall(function()
        if keypress and keyrelease then
            inputStatus.key = "keypress"
            keypress(keyCode.Name)
            task.wait(0.04)
            keyrelease(keyCode.Name)
        end
    end)

    -- Method 2: keyclick
    pcall(function()
        if keyclick then
            inputStatus.key = inputStatus.key == "none" and "keyclick" or inputStatus.key
            keyclick(keyCode.Name)
        end
    end)

    -- Method 3: VU
    pcall(function()
        VU:KeyPress(keyCode)
        task.wait(0.04)
        VU:KeyRelease(keyCode)
    end)
end

local function walkTo(pos)
    local hum = getHum()
    if hum and pos then hum:MoveTo(pos) end
end

-- ============ KEYWORDS ============
local ENEMY_KW = {"bandit","pirate","soldier","brute","sailor","mercenary","marine","boss","guard","thief","criminal","bounty","monkey","snake","crocodile","shark","fishman","giant","rebel","vice","captain","chief","gladiator","desert","warrior","samurai","ninja","angel","demon","dragon","skeleton","zombie","ghost","haunted","reborn","terror","neptune","kraken","snow","ice","frost","lava","magma","winter","frozen","blox"}
local BOSS_KW = {"boss","captain","admiral","king","queen","lord","chief","warden","neptune","terror","dragon","leviathan"}
local CHEST_KW = {"chest","crate","barrel","box"}
local MAT_KW = {"drop","item","material","log","ore","bone","hide","scale"}
local BERRY_KW = {"berry","bush","fruit"}
local BOAT_KW = {"boat","ship","sail"}

local function hasKw(s, kws)
    local l = s:lower()
    for _, k in ipairs(kws) do
        if l:find(k, 1, true) then return true end
    end
    return false
end

-- ============ CACHE (event-driven) ============
local cache = {enemies={}, bosses={}, chests={}, berries={}, fruits={}, boats={}}

local function addToCache(inst)
    pcall(function()
        if not inst or not inst.Parent then return end
        if inst:IsA("Model") then
            if Players:GetPlayerFromCharacter(inst) or inst == getChar() then return end
            local h = inst:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and inst:FindFirstChild("HumanoidRootPart") then
                if hasKw(inst.Name, BOSS_KW) then cache.bosses[inst] = true
                elseif hasKw(inst.Name, ENEMY_KW) then cache.enemies[inst] = true end
            end
            if hasKw(inst.Name, BOAT_KW) then
                local seat = inst:FindFirstChildWhichIsA("VehicleSeat") or inst:FindFirstChildWhichIsA("Seat")
                local body = inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart
                if seat and body then cache.boats[inst] = {seat=seat, body=body} end
            end
        elseif inst:IsA("BasePart") then
            if hasKw(inst.Name, CHEST_KW) then cache.chests[inst] = true end
            if hasKw(inst.Name, BERRY_KW) then cache.berries[inst] = true end
            if inst.Name == "Handle" and inst.Parent and inst.Parent:IsA("Tool")
               and inst.Parent.Name:lower():find("fruit") then
                cache.fruits[inst] = true
            end
        end
    end)
end

local function removeFromCache(inst)
    cache.enemies[inst] = nil
    cache.bosses[inst] = nil
    cache.chests[inst] = nil
    cache.berries[inst] = nil
    cache.fruits[inst] = nil
    cache.boats[inst] = nil
end

WS.DescendantAdded:Connect(addToCache)
WS.DescendantRemoving:Connect(removeFromCache)

-- Initial scan chunked
task.spawn(function()
    local ok, all = pcall(function() return WS:GetDescendants() end)
    if not ok or not all then return end
    local count = 0
    for _, inst in ipairs(all) do
        addToCache(inst)
        count = count + 1
        if count % 200 == 0 then task.wait() end
    end
    local function cnt(set) local n=0; for _ in pairs(set) do n=n+1 end; return n end
    print(string.format("[Ducios] Cache: %d enemies, %d bosses, %d chests, %d fruits, %d berries, %d boats",
        cnt(cache.enemies), cnt(cache.bosses), cnt(cache.chests),
        cnt(cache.fruits), cnt(cache.berries), cnt(cache.boats)))
end)

local function nearestFromSet(set, filterFn)
    local p = getPos()
    if not p then return nil, math.huge end
    local n, nd = nil, math.huge
    local dead = {}
    for inst in pairs(set) do
        if not inst.Parent then
            table.insert(dead, inst)
        else
            local pos
            if inst:IsA("Model") then
                local hrp = inst:FindFirstChild("HumanoidRootPart")
                pos = hrp and hrp.Position
            else
                pos = inst.Position
            end
            if pos and (not filterFn or filterFn(inst)) then
                local d = (p - pos).Magnitude
                if d < nd then nd = d; n = inst end
            end
        end
    end
    for _, d in ipairs(dead) do set[d] = nil end
    return n, nd
end

-- ============ QUEST ============
local QUESTS = {
    {1,"Bandit"},{15,"Monkey"},{30,"Blox Pirate"},{45,"Brute"},
    {60,"Desert Bandit"},{75,"Desert Officer"},{90,"Snow Bandit"},{100,"Snowman"},
    {120,"Marine"},{150,"Gladiator"},{240,"Magma Ninja"},{300,"Lava Pirate"},
    {375,"Ice Admiral"},{450,"Frost Admiral"},{700,"Pirate Captain"},
    {850,"Terror Shark"},{1000,"Haunted Captain"},{1200,"Reborn Skeleton"},
    {1500,"Pirate Captain"},{1800,"Terror Shark"},{2100,"Fishman Lord"}
}

local function myLevel()
    local ls = LP:FindFirstChild("leaderstats")
    local lv = ls and ls:FindFirstChild("Level")
    return lv and lv.Value or 1
end

local function questForLevel()
    local lv, cur = myLevel(), QUESTS[1][2]
    for _, q in ipairs(QUESTS) do
        if lv >= q[1] then cur = q[2] end
    end
    return cur
end

local function tryAcceptQuest()
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = tostring(d.Text):lower()
                    if t:find("accept") or t:find("nhận") or t == "yes" then
                        pcall(function() d:Activate() end)
                        return true
                    end
                end
            end
        end
    end
    doKey(Enum.KeyCode.E)
    return false
end

-- ============ WALKSPEED / JUMP ============
RunSvc.Heartbeat:Connect(function()
    local h = getHum()
    if not h then return end
    if T.fastWalk and math.abs(h.WalkSpeed - T.walkSpeed) > 0.1 then
        h.WalkSpeed = T.walkSpeed
    end
    if T.highJump and math.abs(h.JumpPower - T.jumpPower) > 0.1 then
        h.JumpPower = T.jumpPower
    end
end)

UIS.JumpRequest:Connect(function()
    if T.infiniteJump then
        local h = getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ============ FLY ============
local flyState = {conn=nil, bv=nil, bg=nil}

local function makeFly(root)
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    flyState.bv = bv

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    bg.P = 10000; bg.D = 500
    bg.CFrame = root.CFrame
    bg.Parent = root
    flyState.bg = bg
end

local function disableFly()
    if flyState.conn then pcall(function() flyState.conn:Disconnect() end); flyState.conn = nil end
    if flyState.bv then pcall(function() flyState.bv:Destroy() end); flyState.bv = nil end
    if flyState.bg then pcall(function() flyState.bg:Destroy() end); flyState.bg = nil end
    local h = getHum()
    if h then
        pcall(function() h.PlatformStand = false end)
        task.wait(0.05)
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function enableFly()
    local char, hrp, hum = getChar(), getHRP(), getHum()
    if not char or not hrp or not hum then return end
    disableFly()
    task.wait(0.05)
    hum.PlatformStand = true
    makeFly(hrp)
    flyState.conn = RunSvc.RenderStepped:Connect(function()
        if not T.fly then return end
        local c = getChar(); if not c then return end
        local root = c:FindFirstChild("HumanoidRootPart"); if not root then return end
        if not flyState.bv or not flyState.bv.Parent then makeFly(root) end
        if not flyState.bg or not flyState.bg.Parent then makeFly(root) end
        local cam = WS.CurrentCamera; if not cam then return end
        local move = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then move = move + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then move = move - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then move = move - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then move = move + cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move = move - Vector3.new(0,1,0) end
        if move.Magnitude > 0 then move = move.Unit * T.flySpeed end
        flyState.bv.Velocity = move
        local horiz = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if horiz.Magnitude > 0.01 then
            horiz = horiz.Unit
            flyState.bg.CFrame = CFrame.lookAt(root.Position, root.Position + horiz)
        end
    end)
end

local function setFly(v)
    T.fly = v
    if v then enableFly() else disableFly() end
end

-- ============ SMART NOCLIP ============
local ncState = {conn=nil, lastSafe=nil, params=RaycastParams.new()}
ncState.params.FilterType = Enum.RaycastFilterType.Exclude
ncState.params.IgnoreWater = true

local function getRootOffset()
    local h, hrp = getHum(), getHRP()
    if not h or not hrp then return 3 end
    local hip = h.HipHeight > 0 and h.HipHeight or 2
    return (hrp.Size.Y / 2) + hip
end

local function setNoclip(v)
    T.noClip = v
    if v then
        local c = getChar()
        if c then ncState.params.FilterDescendantsInstances = {c} end
        local hrp = getHRP()
        if hrp then ncState.lastSafe = hrp.CFrame end
        if ncState.conn then pcall(function() ncState.conn:Disconnect() end) end
        ncState.conn = RunSvc.Stepped:Connect(function()
            if not T.noClip then return end
            local c = getChar(); if not c then return end
            local root = c:FindFirstChild("HumanoidRootPart")
            local hum = c:FindFirstChildOfClass("Humanoid")
            if not root or not hum then return end
            for _, p in ipairs(c:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide = false end
            end
            if T.fly then ncState.lastSafe = root.CFrame; return end
            local offset = getRootOffset()
            local res = WS:Raycast(root.Position, Vector3.new(0, -offset-4, 0), ncState.params)
            if res then
                ncState.lastSafe = root.CFrame
                local expY = res.Position.Y + offset
                if root.Position.Y < expY and hum:GetState() ~= Enum.HumanoidStateType.Jumping then
                    root.CFrame = CFrame.new(root.Position.X, expY, root.Position.Z) * root.CFrame.Rotation
                    local vel = root.AssemblyLinearVelocity
                    if vel.Y < 0 then root.AssemblyLinearVelocity = Vector3.new(vel.X, 0, vel.Z) end
                end
            else
                local threshold = WS.FallenPartsDestroyHeight + 60
                if root.Position.Y <= threshold and ncState.lastSafe then
                    root.CFrame = ncState.lastSafe + Vector3.new(0, 3, 0)
                    root.AssemblyLinearVelocity = Vector3.zero
                end
            end
        end)
    else
        if ncState.conn then pcall(function() ncState.conn:Disconnect() end); ncState.conn = nil end
        local c = getChar()
        if c then
            local h = getHum()
            if h and h:GetState() == Enum.HumanoidStateType.Physics then
                pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
            local hrp = getHRP()
            local head = c:FindFirstChild("Head")
            if hrp then hrp.CanCollide = true end
            if head then head.CanCollide = true end
        end
        ncState.lastSafe = nil
    end
end

-- ============ RESPAWN ============
LP.CharacterAdded:Connect(function(c)
    task.wait(0.4)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then
        if T.fastWalk then h.WalkSpeed = T.walkSpeed end
        if T.highJump then h.JumpPower = T.jumpPower end
    end
    task.wait(0.3)
    if T.fly then enableFly() end
end)

-- ============ AUTO FARM ============
task.spawn(function()
    while true do
        if T.autoFarm then
            local filter = T.farmMode == "Level" and questForLevel() or T.selectedMob
            local e, d = nearestFromSet(cache.enemies, function(m)
                return m.Name:lower():find(filter:lower(), 1, true) ~= nil
            end)
            if e then
                local ehrp = e:FindFirstChild("HumanoidRootPart")
                local myHrp = getHRP()
                if ehrp and myHrp then
                    local dist = (myHrp.Position - ehrp.Position).Magnitude
                    if dist > 20 then
                        walkTo(ehrp.Position)
                        task.wait(0.15)
                    else
                        if T.useSkills then
                            doKey(Enum.KeyCode.Z); task.wait(0.03)
                            doKey(Enum.KeyCode.X); task.wait(0.03)
                            doKey(Enum.KeyCode.C); task.wait(0.03)
                            doKey(Enum.KeyCode.V); task.wait(0.03)
                        end
                        doClick()
                        task.wait(T.farmDelay)
                    end
                else task.wait(0.2) end
            else
                if T.useQuest then pcall(tryAcceptQuest) end
                task.wait(0.5)
            end
        else task.wait(0.5) end
    end
end)

-- ============ AUTO CHEST ============
local chestCombo = {wasOn=false, savedFly=false, savedNc=false}

task.spawn(function()
    while true do
        if T.autoChest then
            if not chestCombo.wasOn then
                chestCombo.wasOn = true
                chestCombo.savedFly = T.fly
                chestCombo.savedNc = T.noClip
                if T.autoChestFly then
                    if not T.fly then setFly(true) end
                    if not T.noClip then setNoclip(true) end
                end
                task.wait(0.3)
            end
            local near, nd = nearestFromSet(cache.chests)
            if near then
                local myHrp = getHRP()
                if myHrp then
                    if T.fly and flyState.bv then
                        local dir = near.Position - myHrp.Position
                        if dir.Magnitude > 5 then
                            flyState.bv.Velocity = dir.Unit * math.min(T.flySpeed, dir.Magnitude * 5)
                        else flyState.bv.Velocity = Vector3.zero end
                        if nd < 8 then doKey(Enum.KeyCode.E); task.wait(0.25) end
                    else
                        if nd < 8 then doKey(Enum.KeyCode.E); task.wait(0.25)
                        else walkTo(near.Position) end
                    end
                end
                task.wait(0.12)
            else task.wait(0.4) end
        else
            if chestCombo.wasOn then
                chestCombo.wasOn = false
                if T.autoChestFly then
                    if not chestCombo.savedFly and T.fly then setFly(false) end
                    if not chestCombo.savedNc and T.noClip then setNoclip(false) end
                end
            end
            task.wait(0.5)
        end
    end
end)

-- ============ AUTO MATERIALS / BERRY / FRUIT ============
task.spawn(function()
    while true do
        if T.autoMaterials then
            local p = getPos()
            if p then
                local found = false
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") and hasKw(o.Name, MAT_KW) then
                        if (p - o.Position).Magnitude < 100 then
                            walkTo(o.Position); task.wait(0.12)
                            doKey(Enum.KeyCode.E); task.wait(0.18)
                            found = true; break
                        end
                    end
                end
                if not found then task.wait(0.4) end
            else task.wait(0.4) end
        else task.wait(0.8) end
    end
end)

task.spawn(function()
    while true do
        if T.autoBerry then
            local near, nd = nearestFromSet(cache.berries)
            if near then
                if nd < 8 then doKey(Enum.KeyCode.E); task.wait(0.25)
                else walkTo(near.Position) end
            end
            task.wait(0.15)
        else task.wait(0.8) end
    end
end)

task.spawn(function()
    while true do
        if T.autoFruit then
            local near, nd = nearestFromSet(cache.fruits)
            if near then
                if nd < 8 then doKey(Enum.KeyCode.E); task.wait(0.25)
                else walkTo(near.Position) end
            end
            task.wait(0.2)
        else task.wait(1) end
    end
end)

-- ============ AUTO MASTERY / BOSS ============
task.spawn(function()
    while true do
        if T.autoMastery then
            local e = nearestFromSet(cache.enemies)
            if e then
                local ehrp, myHrp = e:FindFirstChild("HumanoidRootPart"), getHRP()
                if ehrp and myHrp then
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then walkTo(ehrp.Position)
                    else doClick() end
                end
            end
            task.wait(0.15)
        else task.wait(0.5) end
    end
end)

task.spawn(function()
    while true do
        if T.autoBoss then
            local b = nearestFromSet(cache.bosses)
            if b then
                local bhrp, myHrp = b:FindFirstChild("HumanoidRootPart"), getHRP()
                if bhrp and myHrp then
                    if (myHrp.Position - bhrp.Position).Magnitude > 25 then walkTo(bhrp.Position)
                    else
                        doKey(Enum.KeyCode.Z); task.wait(0.03)
                        doKey(Enum.KeyCode.X); task.wait(0.03)
                        doKey(Enum.KeyCode.C); task.wait(0.03)
                        doKey(Enum.KeyCode.V); task.wait(0.03)
                        doClick()
                    end
                end
            end
            task.wait(0.12)
        else task.wait(0.6) end
    end
end)

-- ============ AUTO STATS / HAKI / SELL ============
task.spawn(function()
    while true do
        if T.autoStats then
            pcall(function()
                for _, g in ipairs(PGui:GetChildren()) do
                    if g:IsA("ScreenGui") then
                        for _, d in ipairs(g:GetDescendants()) do
                            if d:IsA("TextButton") and (d.Text == "+" or d.Text == "＋") then
                                d:Activate()
                            end
                        end
                    end
                end
            end)
            task.wait(0.5)
        else task.wait(1) end
    end
end)

task.spawn(function()
    while true do
        if T.autoBuso then doKey(Enum.KeyCode.J) end
        if T.autoKen then doKey(Enum.KeyCode.K) end
        task.wait(2)
    end
end)

task.spawn(function()
    while true do
        if T.autoSell then
            local p = getPos()
            if p then
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") then
                        local ln = o.Name:lower()
                        if ln:find("sell") or ln:find("shop") then
                            if (p - o.Position).Magnitude < 100 then
                                doKey(Enum.KeyCode.E); task.wait(0.3); break
                            end
                        end
                    end
                end
            end
            task.wait(5)
        else task.wait(1) end
    end
end)

-- ============ WATER / SAIL ============
task.spawn(function()
    while true do
        if T.walkWater then
            local hrp = getHRP()
            if hrp and hrp.Position.Y < 1 then
                hrp.CFrame = CFrame.new(hrp.Position.X, 2, hrp.Position.Z)
            end
        end
        task.wait(0.15)
    end
end)

task.spawn(function()
    while true do
        if T.autoSail then
            pcall(function()
                local h = getHum()
                if h and h.Sit and h.SeatPart then
                    local boat = h.SeatPart.Parent
                    if boat then
                        local bh = boat:FindFirstChild("HumanoidRootPart") or boat.PrimaryPart
                        if bh then bh.AssemblyLinearVelocity = bh.CFrame.LookVector * T.sailSpeed end
                    end
                end
            end)
        end
        task.wait(0.2)
    end
end)

-- ============ PERFORMANCE ============
local function applyFog()
    Lighting.FogEnd = T.noFog and 9e9 or 1000
    Lighting.FogStart = T.noFog and 9e9 or 0
end

local function applyGfx()
    if T.lowGfx then
        Lighting.GlobalShadows = false; Lighting.Brightness = 1
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then v.Enabled = false end
        end
    else
        Lighting.GlobalShadows = true
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
    end
end

local function setFps(t)
    pcall(function() if setfpscap then setfpscap(t) end end)
end

-- ============ ESP ============
local ESP = {player={}, fruit={}, chest={}, boss={}}

local function makeESP(part, text, color, cat)
    if not part or not part:IsA("BasePart") or ESP[cat][part] then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "D_"..cat; bb.Adornee = part
    bb.Size = UDim2.new(0, 150, 0, 36)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true; bb.MaxDistance = 5000
    bb.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text; lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0; lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold; lbl.Parent = bb
    ESP[cat][part] = bb
end

local function clearESP(cat)
    for k, v in pairs(ESP[cat]) do
        if v then pcall(function() v:Destroy() end) end
    end
    table.clear(ESP[cat])
end

local scanCd = 0
RunSvc.Heartbeat:Connect(function(dt)
    scanCd = scanCd + dt
    if scanCd < 0.4 then return end
    scanCd = 0
    local p = getPos(); if not p then return end
    if T.playerESP then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and plr.Character then
                local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (p - hrp.Position).Magnitude
                    if d < 2000 then
                        makeESP(hrp, string.format("%s [%dm]", plr.Name, math.floor(d)),
                            Color3.fromRGB(0, 200, 255), "player")
                    end
                end
            end
        end
    end
    if T.fruitESP then
        for o in pairs(cache.fruits) do
            if o.Parent then
                local d = (p - o.Position).Magnitude
                if d < 1000 then
                    makeESP(o, string.format("F [%dm]", math.floor(d)),
                        Color3.fromRGB(255, 200, 50), "fruit")
                end
            end
        end
    end
    if T.chestESP then
        for o in pairs(cache.chests) do
            if o.Parent then
                local d = (p - o.Position).Magnitude
                if d < 1000 then
                    makeESP(o, string.format("C [%dm]", math.floor(d)),
                        Color3.fromRGB(100, 255, 200), "chest")
                end
            end
        end
    end
    if T.bossESP then
        for m in pairs(cache.bosses) do
            if m.Parent then
                local hrp = m:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d = (p - hrp.Position).Magnitude
                    if d < 2000 then
                        makeESP(hrp, string.format("%s [%dm]", m.Name, math.floor(d)),
                            Color3.fromRGB(255, 50, 100), "boss")
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- FUTURISTIC HUD OVERLAY (decorative)
-- ============================================================
local sciFiGui = Instance.new("ScreenGui")
sciFiGui.Name = "DuciosHUD"
sciFiGui.ResetOnSpawn = false
sciFiGui.IgnoreGuiInset = true
sciFiGui.DisplayOrder = 2147483645
local okSci = pcall(function() sciFiGui.Parent = game:GetService("CoreGui") end)
if not okSci or not sciFiGui.Parent then sciFiGui.Parent = PGui end

-- Corner brackets — top-left
local function makeCorner(parent, size, pos, anchor, rot)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0, size, 0, 2)
    f.Position = pos
    f.AnchorPoint = anchor
    f.BackgroundColor3 = Color3.fromRGB(0, 220, 255)
    f.BorderSizePixel = 0
    f.Rotation = rot or 0
    f.Parent = parent
    return f
end

-- HUD Panel top-left
local hudPanel = Instance.new("Frame")
hudPanel.Size = UDim2.new(0, 260, 0, 90)
hudPanel.Position = UDim2.new(0, 14, 0, 14)
hudPanel.BackgroundColor3 = Color3.fromRGB(8, 14, 20)
hudPanel.BackgroundTransparency = 0.25
hudPanel.BorderSizePixel = 0
hudPanel.Parent = sciFiGui
local hpc = Instance.new("UICorner"); hpc.CornerRadius = UDim.new(0, 4); hpc.Parent = hudPanel
local hps = Instance.new("UIStroke"); hps.Thickness = 1.5; hps.Color = Color3.fromRGB(0, 220, 255); hps.Transparency = 0.2; hps.Parent = hudPanel

-- Corner brackets around HUD
makeCorner(hudPanel, 16, UDim2.new(0,0,0,0), Vector2.new(0,0), 0)
makeCorner(hudPanel, 16, UDim2.new(1,0,0,0), Vector2.new(1,0), 0)
makeCorner(hudPanel, 16, UDim2.new(0,0,1,0), Vector2.new(0,1), 0)
makeCorner(hudPanel, 16, UDim2.new(1,0,1,0), Vector2.new(1,1), 0)

-- HUD text
local hudTitle = Instance.new("TextLabel")
hudTitle.Size = UDim2.new(1, -20, 0, 20)
hudTitle.Position = UDim2.new(0, 10, 0, 8)
hudTitle.BackgroundTransparency = 1
hudTitle.Text = "◆ DUCIOS v18 · SYSTEM ONLINE"
hudTitle.TextColor3 = Color3.fromRGB(0, 220, 255)
hudTitle.TextSize = 12
hudTitle.Font = Enum.Font.GothamBold
hudTitle.TextXAlignment = Enum.TextXAlignment.Left
hudTitle.Parent = hudPanel

local hudStatus = Instance.new("TextLabel")
hudStatus.Size = UDim2.new(1, -20, 0, 16)
hudStatus.Position = UDim2.new(0, 10, 0, 30)
hudStatus.BackgroundTransparency = 1
hudStatus.Text = "STATUS: STANDBY"
hudStatus.TextColor3 = Color3.fromRGB(100, 200, 220)
hudStatus.TextSize = 11
hudStatus.Font = Enum.Font.Code
hudStatus.TextXAlignment = Enum.TextXAlignment.Left
hudStatus.Parent = hudPanel

local hudFps = Instance.new("TextLabel")
hudFps.Size = UDim2.new(1, -20, 0, 16)
hudFps.Position = UDim2.new(0, 10, 0, 46)
hudFps.BackgroundTransparency = 1
hudFps.Text = "FPS: --"
hudFps.TextColor3 = Color3.fromRGB(100, 200, 220)
hudFps.TextSize = 11
hudFps.Font = Enum.Font.Code
hudFps.TextXAlignment = Enum.TextXAlignment.Left
hudFps.Parent = hudPanel

local hudCache = Instance.new("TextLabel")
hudCache.Size = UDim2.new(1, -20, 0, 16)
hudCache.Position = UDim2.new(0, 10, 0, 62)
hudCache.BackgroundTransparency = 1
hudCache.Text = "CACHE: --"
hudCache.TextColor3 = Color3.fromRGB(100, 200, 220)
hudCache.TextSize = 11
hudCache.Font = Enum.Font.Code
hudCache.TextXAlignment = Enum.TextXAlignment.Left
hudCache.Parent = hudPanel

-- Update status based on active toggles
local function updateStatus()
    local active = {}
    if T.autoFarm then table.insert(active, "FARM") end
    if T.autoChest then table.insert(active, "CHEST") end
    if T.fly then table.insert(active, "FLY") end
    if T.noClip then table.insert(active, "NOCLIP") end
    if T.fastWalk then table.insert(active, "SPEED") end
    if T.autoBoss then table.insert(active, "BOSS") end
    if #active > 0 then
        hudStatus.Text = "ACTIVE: " .. table.concat(active, " · ")
        hudStatus.TextColor3 = Color3.fromRGB(100, 255, 150)
    else
        hudStatus.Text = "STATUS: STANDBY"
        hudStatus.TextColor3 = Color3.fromRGB(100, 200, 220)
    end
end

-- FPS counter
task.spawn(function()
    local frames, last = 0, tick()
    while true do
        frames = frames + 1
        if tick() - last >= 1 then
            hudFps.Text = string.format("FPS: %d", frames)
            frames = 0; last = tick()
        end
        task.wait(1/60)
    end
end)

-- Cache counter
task.spawn(function()
    while true do
        local function cnt(s) local n=0; for _ in pairs(s) do n=n+1 end; return n end
        hudCache.Text = string.format("CACHE: %dE %dC %dF",
            cnt(cache.enemies), cnt(cache.chests), cnt(cache.fruits))
        task.wait(1)
    end
end)

-- Status refresh
task.spawn(function()
    while true do
        updateStatus()
        task.wait(0.5)
    end
end)

-- ============================================================
-- RAYFIELD UI — FUTURISTIC THEME
-- ============================================================
local Window = Rayfield:CreateWindow({
    Name = "DUCIOS",
    LoadingTitle = "Ducios v18",
    LoadingSubtitle = "Futuristic Mechanical HUD",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "Ducios",
        FileName = "v18"
    },
    KeySystem = false
})

-- ============ FARM TAB ============
local farmTab = Window:CreateTab("FARM", 4483362458)
farmTab:CreateSection("Auto Farm")

farmTab:CreateToggle({
    Name = "Bật Auto Farm",
    CurrentValue = false,
    Flag = "autoFarm",
    Callback = function(v) T.autoFarm = v end
})
farmTab:CreateDropdown({
    Name = "Chế Độ",
    Options = {"Level", "Mob Tùy Chỉnh"},
    CurrentOption = {"Level"},
    Flag = "farmMode",
    Callback = function(o) T.farmMode = o[1] end
})
farmTab:CreateDropdown({
    Name = "Chọn Quái",
    Options = {"Bandit","Blox Pirate","Monkey","Brute","Desert Bandit","Snowman","Marine","Gladiator","Magma Ninja","Lava Pirate","Pirate Captain","Terror Shark","Haunted Captain","Reborn Skeleton"},
    CurrentOption = {"Bandit"},
    Flag = "selectedMob",
    Callback = function(o) T.selectedMob = o[1] end
})
farmTab:CreateToggle({
    Name = "Tự Nhận Quest",
    CurrentValue = true,
    Flag = "useQuest",
    Callback = function(v) T.useQuest = v end
})
farmTab:CreateToggle({
    Name = "Dùng Skill Z/X/C/V",
    CurrentValue = true,
    Flag = "useSkills",
    Callback = function(v) T.useSkills = v end
})
farmTab:CreateSlider({
    Name = "Delay Đánh",
    Range = {0.05, 0.5},
    Increment = 0.01,
    Suffix = "s",
    CurrentValue = 0.12,
    Flag = "farmDelay",
    Callback = function(v) T.farmDelay = v end
})

farmTab:CreateSection("Nguyên Liệu")
farmTab:CreateToggle({
    Name = "Tự Nhặt Nguyên Liệu",
    CurrentValue = false,
    Flag = "autoMaterials",
    Callback = function(v) T.autoMaterials = v end
})

-- ============ CHEST TAB ============
local chestTab = Window:CreateTab("RƯƠNG", 4483362458)
chestTab:CreateSection("Rương (Auto All Maps)")

chestTab:CreateToggle({
    Name = "Tự Mở Rương",
    CurrentValue = false,
    Flag = "autoChest",
    Callback = function(v) T.autoChest = v end
})
chestTab:CreateToggle({
    Name = "Auto Fly + Noclip",
    CurrentValue = true,
    Flag = "autoChestFly",
    Callback = function(v) T.autoChestFly = v end
})
chestTab:CreateParagraph({
    Title = "Info",
    Content = "Bật Chest → tự bật Fly + Noclip. Tắt → tự tắt lại."
})

chestTab:CreateSection("Berry & Fruit")
chestTab:CreateToggle({
    Name = "Tự Hái Berry",
    CurrentValue = false,
    Flag = "autoBerry",
    Callback = function(v) T.autoBerry = v end
})
chestTab:CreateToggle({
    Name = "Tự Nhặt Fruit",
    CurrentValue = false,
    Flag = "autoFruit",
    Callback = function(v) T.autoFruit = v end
})

-- ============ COMBAT TAB ============
local combatTab = Window:CreateTab("ĐÁNH", 4483362458)
combatTab:CreateSection("Mastery & Boss")

combatTab:CreateToggle({
    Name = "Cày Mastery (đánh quái)",
    CurrentValue = false,
    Flag = "autoMastery",
    Callback = function(v) T.autoMastery = v end
})
combatTab:CreateToggle({
    Name = "Auto Boss",
    CurrentValue = false,
    Flag = "autoBoss",
    Callback = function(v) T.autoBoss = v end
})

combatTab:CreateSection("Stats & Haki")
combatTab:CreateToggle({
    Name = "Auto Cộng Điểm",
    CurrentValue = false,
    Flag = "autoStats",
    Callback = function(v) T.autoStats = v end
})
combatTab:CreateToggle({
    Name = "Auto Buso (J)",
    CurrentValue = false,
    Flag = "autoBuso",
    Callback = function(v) T.autoBuso = v end
})
combatTab:CreateToggle({
    Name = "Auto Ken (K)",
    CurrentValue = false,
    Flag = "autoKen",
    Callback = function(v) T.autoKen = v end
})

combatTab:CreateSection("Bán Đồ")
combatTab:CreateToggle({
    Name = "Auto Sell",
    CurrentValue = false,
    Flag = "autoSell",
    Callback = function(v) T.autoSell = v end
})

-- ============ MOVEMENT TAB ============
local moveTab = Window:CreateTab("CHẠY", 4483362458)
moveTab:CreateSection("Chạy Bộ")

moveTab:CreateToggle({
    Name = "Fast Walk",
    CurrentValue = false,
    Flag = "fastWalk",
    Callback = function(v)
        T.fastWalk = v
        local h = getHum()
        if h then h.WalkSpeed = v and T.walkSpeed or 16 end
    end
})
moveTab:CreateSlider({
    Name = "Tốc Độ",
    Range = {16, 300},
    Increment = 2,
    Suffix = " studs/s",
    CurrentValue = 100,
    Flag = "walkSpeed",
    Callback = function(v)
        T.walkSpeed = v
        if T.fastWalk then
            local h = getHum()
            if h then h.WalkSpeed = v end
        end
    end
})

moveTab:CreateSection("Nhảy")
moveTab:CreateToggle({
    Name = "High Jump",
    CurrentValue = false,
    Flag = "highJump",
    Callback = function(v)
        T.highJump = v
        local h = getHum()
        if h then h.JumpPower = v and T.jumpPower or 50 end
    end
})
moveTab:CreateSlider({
    Name = "Jump Power",
    Range = {50, 500},
    Increment = 10,
    CurrentValue = 150,
    Flag = "jumpPower",
    Callback = function(v)
        T.jumpPower = v
        if T.highJump then
            local h = getHum()
            if h then h.JumpPower = v end
        end
    end
})
moveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "infiniteJump",
    Callback = function(v) T.infiniteJump = v end
})

moveTab:CreateSection("Biển")
moveTab:CreateToggle({
    Name = "Đi Trên Nước",
    CurrentValue = false,
    Flag = "walkWater",
    Callback = function(v) T.walkWater = v end
})
moveTab:CreateToggle({
    Name = "Auto Sail",
    CurrentValue = false,
    Flag = "autoSail",
    Callback = function(v) T.autoSail = v end
})
moveTab:CreateSlider({
    Name = "Tốc Thuyền",
    Range = {50, 300},
    Increment = 10,
    CurrentValue = 150,
    Flag = "sailSpeed",
    Callback = function(v) T.sailSpeed = v end
})

-- ============ FLY TAB ============
local flyTab = Window:CreateTab("FLY", 4483362458)
flyTab:CreateSection("Bay")

flyTab:CreateToggle({
    Name = "Bật Fly",
    CurrentValue = false,
    Flag = "fly",
    Callback = function(v) setFly(v) end
})
flyTab:CreateSlider({
    Name = "Tốc Độ Bay",
    Range = {30, 500},
    Increment = 10,
    Suffix = " studs/s",
    CurrentValue = 100,
    Flag = "flySpeed",
    Callback = function(v) T.flySpeed = v end
})
flyTab:CreateParagraph({
    Title = "Điều Khiển",
    Content = "W = bay tới (theo camera)\nS = lùi · A/D = strafe\nSpace = lên · LeftCtrl = xuống\nNhân vật giữ thẳng đứng."
})

-- ============ NOCLIP TAB ============
local ncTab = Window:CreateTab("XUYÊN", 4483362458)
ncTab:CreateSection("Smart Noclip")

ncTab:CreateToggle({
    Name = "Bật Xuyên Tường",
    CurrentValue = false,
    Flag = "noClip",
    Callback = function(v) setNoclip(v) end
})
ncTab:CreateParagraph({
    Title = "Cách Hoạt Động",
    Content = "Raycast dò sàn → đứng trên bề mặt\nAnti-void → không rơi xuống void\nFly bật → noclip chỉ tắt va chạm"
})

-- ============ ESP TAB ============
local espTab = Window:CreateTab("ESP", 4483362458)
espTab:CreateSection("Hiển Thị")

espTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Flag = "playerESP",
    Callback = function(v) T.playerESP = v; if not v then clearESP("player") end end
})
espTab:CreateToggle({
    Name = "Fruit ESP",
    CurrentValue = false,
    Flag = "fruitESP",
    Callback = function(v) T.fruitESP = v; if not v then clearESP("fruit") end end
})
espTab:CreateToggle({
    Name = "Chest ESP",
    CurrentValue = false,
    Flag = "chestESP",
    Callback = function(v) T.chestESP = v; if not v then clearESP("chest") end end
})
espTab:CreateToggle({
    Name = "Boss ESP",
    CurrentValue = false,
    Flag = "bossESP",
    Callback = function(v) T.bossESP = v; if not v then clearESP("boss") end end
})
espTab:CreateButton({
    Name = "Xóa Tất Cả ESP",
    Callback = function()
        for cat in pairs(ESP) do clearESP(cat) end
    end
})

-- ============ PERF TAB ============
local perfTab = Window:CreateTab("PERF", 4483362458)
perfTab:CreateSection("Đồ Họa")

perfTab:CreateToggle({
    Name = "Xóa Sương Mù",
    CurrentValue = false,
    Flag = "noFog",
    Callback = function(v) T.noFog = v; applyFog() end
})
perfTab:CreateToggle({
    Name = "Low Graphics",
    CurrentValue = false,
    Flag = "lowGfx",
    Callback = function(v) T.lowGfx = v; applyGfx() end
})

perfTab:CreateSection("FPS")
perfTab:CreateToggle({
    Name = "Mở Khóa FPS",
    CurrentValue = false,
    Flag = "fpsUnlock",
    Callback = function(v)
        T.fpsUnlock = v
        setFps(v and T.fpsTarget or 60)
    end
})
perfTab:CreateSlider({
    Name = "FPS Mục Tiêu",
    Range = {30, 240},
    Increment = 10,
    CurrentValue = 120,
    Flag = "fpsTarget",
    Callback = function(v)
        T.fpsTarget = v
        if T.fpsUnlock then setFps(v) end
    end
})

-- ============ DEBUG TAB ============
local debugTab = Window:CreateTab("DEBUG", 4483362458)
debugTab:CreateSection("Test Chức Năng")

debugTab:CreateButton({
    Name = "🖱️ TEST CLICK",
    Callback = function()
        doClick()
        print("[Ducios] Click test →", inputStatus.click)
    end
})
debugTab:CreateButton({
    Name = "⌨️ TEST KEY E",
    Callback = function()
        doKey(Enum.KeyCode.E)
        print("[Ducios] Key test →", inputStatus.key)
    end
})
debugTab:CreateButton({
    Name = "📊 PRINT STATE",
    Callback = function()
        print("═══ STATE ═══")
        print("click method:", inputStatus.click)
        print("key method:", inputStatus.key)
        print("WalkSpeed:", getHum() and getHum().WalkSpeed or "N/A")
        print("Character:", getChar() and "OK" or "NIL")
        local function cnt(s) local n=0; for _ in pairs(s) do n=n+1 end; return n end
        print(string.format("Cache: %d enemies, %d bosses, %d chests, %d fruits, %d berries",
            cnt(cache.enemies), cnt(cache.bosses), cnt(cache.chests),
            cnt(cache.fruits), cnt(cache.berries)))
        print("═══════════")
    end
})
debugTab:CreateButton({
    Name = "👟 TEST SPEED 100",
    Callback = function()
        T.fastWalk = true
        local h = getHum()
        if h then h.WalkSpeed = 100 end
        print("[Ducios] WalkSpeed = 100")
    end
})

debugTab:CreateSection("Misc")
debugTab:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = false,
    Flag = "antiAFK",
    Callback = function(v) T.antiAFK = v end
})

-- ============ ANTI AFK ============
LP.Idled:Connect(function()
    if T.antiAFK then
        pcall(function()
            VU:CaptureController()
            VU:ClickButton2(Vector2.new())
        end)
    end
end)

-- ============ INIT ============
applyFog()
applyGfx()

print("═══════════════════════════════════════════")
print("[Ducios v18] ✅ LOADED")
print("─────────��─────────────────────────────────")
print("→ Menu: Rayfield (RightShift để mở)")
print("→ HUD: góc trên-trái (cyan sci-fi)")
print("→ Tab DEBUG để test chức năng")
print("═══════════════════════════════════════════")

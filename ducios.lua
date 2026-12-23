--[[
============================================================
  DUCIOS v16 - Bug Fix Release
  Fixes since v15:
  • Click position CORRECT (screen center, not 0,0)
  • Multiple input fallbacks (VU + keypress + mouse1click)
  • All buttons use Activated (most reliable)
  • Slider defaults to VISIBLE values (100 not 16)
  • pcall wrappers on cache
  • gethui() if available
  • Diagnostic prints on every toggle
  • Test buttons to verify
============================================================
]]

-- ============ LOAD ============
if not game:IsLoaded() then
    local done = false
    task.spawn(function() pcall(function() game.Loaded:Wait() end); done = true end)
    local t = 0
    while not done and t < 30 do task.wait(0.5); t = t + 0.5 end
end
task.wait(1)

-- ============ SERVICES ============
local Players = game:GetService("Players")
local RunSvc = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local WS = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenSvc = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local LP = Players.LocalPlayer

local PGui = nil
pcall(function() PGui = LP:WaitForChild("PlayerGui", 10) end)
if not PGui then
    for _, c in ipairs(LP:GetChildren()) do
        if c:IsA("PlayerGui") then PGui = c; break end
    end
end
if not PGui then warn("[v16] No PlayerGui"); return end

-- ============ DIAGNOSTIC ============
print("═══════════════════════════════════════")
print("[v16] STARTING DIAGNOSTIC")
print("═══════════════════════════════════════")
print("Executor:", identifyexecutor and identifyexecutor() or "unknown")
print("gethui:", gethui ~= nil)
print("keypress:", keypress ~= nil)
print("keyclick:", keyclick ~= nil)
print("mouse1click:", mouse1click ~= nil)
print("mouse1press:", mouse1press ~= nil)
print("setfpscap:", setfpscap ~= nil)
local okCG, CGsvc = pcall(function() return game:GetService("CoreGui") end)
print("CoreGui:", okCG and "OK" or "BLOCKED")
print("Character:", LP.Character and "EXISTS" or "NIL")
print("═══════════════════════════════════════")

-- ============ GUI PARENT (gethui priority) ============
local function getGuiParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui, "gethui" end
    end
    if okCG and CGsvc then
        local test = Instance.new("Folder")
        local ok = pcall(function() test.Parent = CGsvc end)
        if ok and test.Parent then
            test:Destroy()
            return CGsvc, "CoreGui"
        end
        test:Destroy()
    end
    return PGui, "PlayerGui"
end

local guiParent, guiParentName = getGuiParent()
print("[v16] GUI parent:", guiParentName)

-- ============ STATE ============
local T = {
    autoFarm = false, farmDelay = 0.12, useSkills = true, useQuest = true,
    selectedMob = "Bandit", farmMode = "Level",
    autoMaterials = false, matRange = 100,
    autoChest = false, autoChestFly = true,
    autoBerry = false, autoFruit = false,
    autoMasteryFruit = false, autoMasteryGun = false, autoMasterySword = false,
    autoAllWeapons = false,
    autoStats = false, autoBoss = false,
    autoBuso = false, autoKen = false,
    autoSell = false, sellInterval = 5,
    fastWalk = false, walkSpeed = 100,  -- FIX: default 100 not 16
    highJump = false, jumpPower = 150, infiniteJump = false,
    walkWater = false, autoSail = false, sailSpeed = 150,
    fly = false, flySpeed = 100,
    noClip = false,
    noFog = false, lowGfx = false, hideOtherPlayers = false,
    fpsUnlock = false, fpsTarget = 120, showFPS = true,
    playerESP = false, fruitESP = false, chestESP = false, bossESP = false,
    espHealthBar = true,
    antiAFK = false,
}

-- ============ HELPERS ============
local function getChar() return LP.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function getPos() local h = getHRP(); return h and h.Position end

-- ============ INPUT — MULTIPLE FALLBACKS ============
local clickMethod = "none"

local function clickCenter()
    -- FIX: click screen CENTER, not (0.5, 0.5) pixel
    local cam = WS.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local pos = Vector2.new(vp.X / 2, vp.Y / 2)

    -- Method 1: VU ClickButton1
    local ok1 = pcall(function() VU:ClickButton1(pos) end)
    if ok1 then clickMethod = "VU" end

    -- Method 2: mouse1click (executor)
    pcall(function()
        if mouse1click then
            clickMethod = "mouse1click"
            if mousemoverel then
                -- Move mouse to center first
            end
            mouse1click()
        end
    end)

    -- Method 3: mouse1press + mouse1release
    pcall(function()
        if mouse1press and mouse1release then
            clickMethod = "mouse1press"
            mouse1press(); task.wait(0.05); mouse1release()
        end
    end)
end

local function pressKey(keyCode)
    local name = keyCode.Name:lower()

    -- Method 1: VU
    pcall(function() VU:KeyPress(keyCode); task.wait(0.04); VU:KeyRelease(keyCode) end)

    -- Method 2: keypress executor
    pcall(function()
        if keypress and keyrelease then
            keypress(keyCode.Name); task.wait(0.04); keyrelease(keyCode.Name)
        end
    end)

    -- Method 3: keyclick
    pcall(function()
        if keyclick then keyclick(keyCode.Name) end
    end)
end

local function walkTo(p)
    local h = getHum()
    if h and p then h:MoveTo(p) end
end

-- ============ KEYWORDS ============
local ENEMY_KW={"bandit","pirate","soldier","brute","sailor","mercenary","marine","boss","guard","thief","criminal","bounty","monkey","snake","crocodile","shark","fishman","giant","rebel","vice","captain","chief","gladiator","desert","warrior","samurai","ninja","angel","demon","dragon","skeleton","zombie","ghost","haunted","reborn","terror","neptune","kraken","snow","ice","frost","lava","magma","winter","frozen","blox"}
local BOSS_KW={"boss","captain","admiral","king","queen","lord","chief","warden","neptune","terror","dragon","leviathan"}
local CHEST_KW={"chest","crate","barrel","box"}
local MAT_KW={"drop","item","material","log","ore","bone","hide","scale"}
local BERRY_KW={"berry","bush","fruit"}
local BOAT_KW={"boat","ship","sail"}

local function hasKw(s, kws)
    local l = s:lower()
    for _, k in ipairs(kws) do if l:find(k, 1, true) then return true end end
    return false
end

-- ============ CACHE (SAFE) ============
local cache = {enemies={}, bosses={}, chests={}, berries={}, fruits={}, boats={}}

local function addToCache(inst)
    -- FIX: wrap in pcall so 1 bad instance doesn't break scan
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
    cache.enemies[inst]=nil; cache.bosses[inst]=nil
    cache.chests[inst]=nil; cache.berries[inst]=nil
    cache.fruits[inst]=nil; cache.boats[inst]=nil
end

WS.DescendantAdded:Connect(addToCache)
WS.DescendantRemoving:Connect(removeFromCache)

-- Initial scan
task.spawn(function()
    local ok, all = pcall(function() return WS:GetDescendants() end)
    if not ok or not all then
        print("[v16] Initial scan FAILED:", all)
        return
    end
    local count = 0
    for _, inst in ipairs(all) do
        addToCache(inst)
        count = count + 1
        if count % 200 == 0 then task.wait() end
    end
    print(string.format("[v16] Cache: %d enemies, %d chests, %d berries, %d fruits, %d bosses, %d boats",
        (function() local n=0; for _ in pairs(cache.enemies) do n=n+1 end; return n end)(),
        (function() local n=0; for _ in pairs(cache.chests) do n=n+1 end; return n end)(),
        (function() local n=0; for _ in pairs(cache.berries) do n=n+1 end; return n end)(),
        (function() local n=0; for _ in pairs(cache.fruits) do n=n+1 end; return n end)(),
        (function() local n=0; for _ in pairs(cache.bosses) do n=n+1 end; return n end)(),
        (function() local n=0; for _ in pairs(cache.boats) do n=n+1 end; return n end)()
    ))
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
local QUESTS={{1,"Bandit"},{15,"Monkey"},{30,"Blox Pirate"},{45,"Brute"},{60,"Desert Bandit"},{75,"Desert Officer"},{90,"Snow Bandit"},{100,"Snowman"},{120,"Marine"},{150,"Gladiator"},{190,"Gladiator"},{240,"Magma Ninja"},{300,"Lava Pirate"},{375,"Ice Admiral"},{450,"Frost Admiral"},{525,"Snow Trooper"},{625,"Winter Warrior"},{700,"Pirate Captain"},{850,"Terror Shark"},{1000,"Haunted Captain"},{1200,"Reborn Skeleton"},{1500,"Pirate Captain"},{1800,"Terror Shark"},{2100,"Fishman Lord"}}

local function myLevel()
    local ls = LP:FindFirstChild("leaderstats")
    local lv = ls and ls:FindFirstChild("Level")
    return lv and lv.Value or 1
end
local function questForLevel()
    local lv, cur = myLevel(), QUESTS[1][2]
    for _, q in ipairs(QUESTS) do if lv >= q[1] then cur = q[2] end end
    return cur
end

local function tryAcceptQuest()
    for _, g in ipairs(PGui:GetChildren()) do
        if g:IsA("ScreenGui") then
            for _, d in ipairs(g:GetDescendants()) do
                if d:IsA("TextButton") then
                    local t = tostring(d.Text):lower()
                    if t:find("accept") or t:find("nhận") or t == "yes" then
                        pcall(function() d:Activate() end); return true
                    end
                end
            end
        end
    end
    pressKey(Enum.KeyCode.E); return false
end

-- ============ WALKSPEED / JUMP ============
RunSvc.Heartbeat:Connect(function()
    local h = getHum()
    if not h then return end
    if T.fastWalk and math.abs(h.WalkSpeed - T.walkSpeed) > 0.1 then h.WalkSpeed = T.walkSpeed end
    if T.highJump and math.abs(h.JumpPower - T.jumpPower) > 0.1 then h.JumpPower = T.jumpPower end
end)

local function hookHumanoid(h)
    if not h then return end
    pcall(function()
        h:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if T.fastWalk and h.Parent and math.abs(h.WalkSpeed - T.walkSpeed) > 0.1 then
                h.WalkSpeed = T.walkSpeed
            end
        end)
    end)
end

UIS.JumpRequest:Connect(function()
    if T.infiniteJump then
        local h = getHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- ============ FLY ============
local flyState = {conn=nil, bv=nil, bg=nil}

local function makeFlyParts(root)
    local bv = Instance.new("BodyVelocity")
    bv.Name="DuciosFlyBV"; bv.MaxForce=Vector3.new(math.huge,math.huge,math.huge)
    bv.Velocity=Vector3.zero; bv.Parent=root; flyState.bv=bv
    local bg = Instance.new("BodyGyro")
    bg.Name="DuciosFlyBG"; bg.MaxTorque=Vector3.new(math.huge,math.huge,math.huge)
    bg.P=10000; bg.D=500; bg.CFrame=root.CFrame; bg.Parent=root; flyState.bg=bg
end

local function disableFly()
    if flyState.conn then pcall(function() flyState.conn:Disconnect() end); flyState.conn=nil end
    if flyState.bv then pcall(function() flyState.bv:Destroy() end); flyState.bv=nil end
    if flyState.bg then pcall(function() flyState.bg:Destroy() end); flyState.bg=nil end
    local h = getHum()
    if h then
        pcall(function() h.PlatformStand=false end)
        task.wait(0.05)
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
end

local function enableFly()
    local char, hrp, hum = getChar(), getHRP(), getHum()
    if not char or not hrp or not hum then
        warn("[v16] Fly: missing char/hrp/hum")
        return
    end
    disableFly(); task.wait(0.05)
    hum.PlatformStand = true
    makeFlyParts(hrp)
    flyState.conn = RunSvc.RenderStepped:Connect(function()
        if not T.fly then return end
        local c = getChar(); if not c then return end
        local root = c:FindFirstChild("HumanoidRootPart"); if not root then return end
        if not flyState.bv or not flyState.bv.Parent then makeFlyParts(root) end
        if not flyState.bg or not flyState.bg.Parent then makeFlyParts(root) end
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
    print("[v16] Fly ON")
end

local function setFly(v)
    T.fly = v
    if v then enableFly() else disableFly() end
end

-- ============ SMART NOCLIP ============
local ncState={conn=nil, lastSafe=nil, params=RaycastParams.new()}
ncState.params.FilterType = Enum.RaycastFilterType.Exclude
ncState.params.IgnoreWater = true

local function updateNcFilter()
    local c = getChar()
    if c then ncState.params.FilterDescendantsInstances = {c} end
end
local function getRootOffset()
    local h, hrp = getHum(), getHRP()
    if not h or not hrp then return 3 end
    local hip = h.HipHeight > 0 and h.HipHeight or 2
    return (hrp.Size.Y/2) + hip
end

local function setNoclip(v)
    T.noClip = v
    if v then
        updateNcFilter()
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
        print("[v16] Noclip ON")
    else
        if ncState.conn then pcall(function() ncState.conn:Disconnect() end); ncState.conn = nil end
        local c = getChar()
        if c then
            local h = getHum()
            if h and h:GetState() == Enum.HumanoidStateType.Physics then
                pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
            local hrp = getHRP(); local head = c:FindFirstChild("Head")
            if hrp then hrp.CanCollide = true end
            if head then head.CanCollide = true end
        end
        ncState.lastSafe = nil
        print("[v16] Noclip OFF")
    end
end

-- ============ RESPAWN ============
LP.CharacterAdded:Connect(function(c)
    task.wait(0.4)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then
        if T.fastWalk then h.WalkSpeed = T.walkSpeed end
        if T.highJump then h.JumpPower = T.jumpPower end
        hookHumanoid(h)
    end
    task.wait(0.3)
    if T.fly then enableFly() end
end)

task.spawn(function()
    local c = getChar()
    if c then local h = c:FindFirstChildOfClass("Humanoid"); if h then hookHumanoid(h) end end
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
                    if dist > 20 then walkTo(ehrp.Position); task.wait(0.15)
                    else
                        if T.useSkills then
                            pressKey(Enum.KeyCode.Z); task.wait(0.03)
                            pressKey(Enum.KeyCode.X); task.wait(0.03)
                            pressKey(Enum.KeyCode.C); task.wait(0.03)
                            pressKey(Enum.KeyCode.V); task.wait(0.03)
                        end
                        clickCenter()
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
                        if nd < 8 then pressKey(Enum.KeyCode.E); task.wait(0.25) end
                    else
                        if nd < 8 then pressKey(Enum.KeyCode.E); task.wait(0.25)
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

-- ============ AUTO BERRY / FRUIT ============
task.spawn(function()
    while true do
        if T.autoBerry then
            local near, nd = nearestFromSet(cache.berries)
            if near then
                if nd < 8 then pressKey(Enum.KeyCode.E); task.wait(0.25)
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
                if nd < 8 then pressKey(Enum.KeyCode.E); task.wait(0.25)
                else walkTo(near.Position) end
            end
            task.wait(0.2)
        else task.wait(1) end
    end
end)

-- ============ MASTERY / WEAPONS / BOSS ============
task.spawn(function()
    while true do
        if T.autoMasteryFruit or T.autoMasteryGun or T.autoMasterySword then
            local e = nearestFromSet(cache.enemies)
            if e then
                local ehrp, myHrp = e:FindFirstChild("HumanoidRootPart"), getHRP()
                if ehrp and myHrp then
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then walkTo(ehrp.Position)
                    else clickCenter() end
                end
            end
            task.wait(0.15)
        else task.wait(0.5) end
    end
end)

task.spawn(function()
    while true do
        if T.autoAllWeapons then
            local bp = LP:FindFirstChild("Backpack")
            if bp then
                local ch = getChar()
                local eq = ch and ch:FindFirstChildOfClass("Tool")
                for _, tool in ipairs(bp:GetChildren()) do
                    if tool:IsA("Tool") and (not eq or eq.Name ~= tool.Name) then
                        pcall(function() local h = getHum(); if h then h:EquipTool(tool) end end)
                        task.wait(0.5); break
                    end
                end
            end
            local e = nearestFromSet(cache.enemies)
            if e then
                local ehrp, myHrp = e:FindFirstChild("HumanoidRootPart"), getHRP()
                if ehrp and myHrp then
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then walkTo(ehrp.Position)
                    else clickCenter() end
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
                    local dist = (myHrp.Position - bhrp.Position).Magnitude
                    if dist > 25 then walkTo(bhrp.Position)
                    else
                        pressKey(Enum.KeyCode.Z); task.wait(0.03)
                        pressKey(Enum.KeyCode.X); task.wait(0.03)
                        pressKey(Enum.KeyCode.C); task.wait(0.03)
                        pressKey(Enum.KeyCode.V); task.wait(0.03)
                        clickCenter()
                    end
                end
            end
            task.wait(0.12)
        else task.wait(0.6) end
    end
end)

-- ============ STATS / HAKI / SELL ============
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
        if T.autoBuso then pressKey(Enum.KeyCode.J) end
        if T.autoKen then pressKey(Enum.KeyCode.K) end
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
                                pressKey(Enum.KeyCode.E); task.wait(0.3); break
                            end
                        end
                    end
                end
            end
            task.wait(T.sellInterval)
        else task.wait(1) end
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
local function setFps(t) pcall(function() if setfpscap then setfpscap(t) end end) end

-- ============ PINK UI ============
local C = {
    bg      = Color3.fromRGB(28, 12, 35),
    bg2     = Color3.fromRGB(40, 18, 50),
    bg3     = Color3.fromRGB(55, 25, 65),
    bg4     = Color3.fromRGB(70, 35, 85),
    accent  = Color3.fromRGB(255, 71, 147),
    accent2 = Color3.fromRGB(255, 130, 190),
    accent3 = Color3.fromRGB(255, 190, 220),
    text    = Color3.fromRGB(255, 240, 250),
    textDim = Color3.fromRGB(190, 150, 180),
    success = Color3.fromRGB(140, 255, 180),
    danger  = Color3.fromRGB(255, 90, 120),
    border  = Color3.fromRGB(180, 80, 140),
}

local gui = Instance.new("ScreenGui")
gui.Name = "DuciosUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = guiParent

print("[v16] GUI created in:", guiParentName)

-- ============ LOGO ============
local LOGO_URL = "https://abc07.asia/logo.jpg"

local function makeLogo(size)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.BackgroundColor3 = C.accent
    btn.BorderSizePixel = 0
    btn.Text = "D"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = math.floor(size.Y.Offset * 0.5)
    btn.Font = Enum.Font.GothamBlack
    btn.AutoButtonColor = false
    btn.Active = true
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local s = Instance.new("UIStroke"); s.Thickness = 2; s.Color = C.accent3; s.Transparency = 0.4; s.Parent = btn
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, -4, 1, -4)
    img.Position = UDim2.new(0, 2, 0, 2)
    img.BackgroundTransparency = 1
    img.Image = LOGO_URL
    img.ScaleType = Enum.ScaleType.Crop
    img.Parent = btn
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(0, 8); ic.Parent = img
    task.spawn(function()
        local ok = pcall(function() ContentProvider:PreloadAsync({img}) end)
        if ok then task.wait(0.5); btn.Text = "" end
    end)
    return btn
end

-- ============ FLOAT BUTTON ============
local floatBtn = makeLogo(UDim2.new(0, 58, 0, 58))
floatBtn.Position = UDim2.new(0, 20, 0.5, -29)
floatBtn.ZIndex = 50
floatBtn.Parent = gui

-- ============ MAIN MENU ============
local mainFrame = Instance.new("Frame")
mainFrame.Name = "DuciosMenu"
mainFrame.Size = UDim2.new(0, 460, 0, 420)
mainFrame.Position = UDim2.new(0.5, -230, 0.5, -210)
mainFrame.BackgroundColor3 = C.bg
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.ZIndex = 10
mainFrame.ClipsDescendants = false
mainFrame.Parent = gui
local mfc = Instance.new("UICorner"); mfc.CornerRadius = UDim.new(0, 18); mfc.Parent = mainFrame
local mfs = Instance.new("UIStroke"); mfs.Thickness = 2; mfs.Color = C.accent; mfs.Transparency = 0.5; mfs.Parent = mainFrame

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 15, 55)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 10, 40)),
})
mainGrad.Rotation = 135
mainGrad.Parent = mainFrame

-- Header
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 52)
titleBar.BackgroundColor3 = C.accent
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame
local tbc = Instance.new("UICorner"); tbc.CornerRadius = UDim.new(0, 18); tbc.Parent = titleBar
local tbfix = Instance.new("Frame")
tbfix.Size = UDim2.new(1, 0, 12, 0)
tbfix.Position = UDim2.new(0, 0, 1, -12)
tbfix.BackgroundColor3 = C.accent
tbfix.BorderSizePixel = 0
tbfix.Parent = titleBar

local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 71, 147)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 130)),
})
headerGrad.Rotation = 30
headerGrad.Parent = titleBar

local headerLogo = makeLogo(UDim2.new(0, 36, 0, 36))
headerLogo.Position = UDim2.new(0, 14, 0.5, -18)
headerLogo.Parent = titleBar
headerLogo.BackgroundColor3 = C.bg

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -110, 1, 0)
titleLbl.Position = UDim2.new(0, 58, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "DUCIOS"
titleLbl.TextColor3 = Color3.new(1, 1, 1)
titleLbl.TextSize = 18
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = titleBar

local verLbl = Instance.new("TextLabel")
verLbl.Size = UDim2.new(0, 60, 1, 0)
verLbl.Position = UDim2.new(1, -106, 0, 0)
verLbl.BackgroundTransparency = 1
verLbl.Text = "v16"
verLbl.TextColor3 = C.accent3
verLbl.TextSize = 11
verLbl.Font = Enum.Font.GothamBold
verLbl.TextXAlignment = Enum.TextXAlignment.Right
verLbl.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -38, 0.5, -15)
closeBtn.BackgroundColor3 = C.bg
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = C.accent2
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.AutoButtonColor = false
closeBtn.Parent = titleBar
local cbc = Instance.new("UICorner"); cbc.CornerRadius = UDim.new(1, 0); cbc.Parent = closeBtn

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 116, 1, -52)
sidebar.Position = UDim2.new(0, 0, 0, 52)
sidebar.BackgroundColor3 = C.bg2
sidebar.BorderSizePixel = 0
sidebar.ClipsDescendants = true
sidebar.Parent = mainFrame

local sbLayout = Instance.new("UIListLayout")
sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
sbLayout.Padding = UDim.new(0, 4)
sbLayout.Parent = sidebar

local sbPad = Instance.new("UIPadding")
sbPad.PaddingTop = UDim.new(0, 10)
sbPad.PaddingBottom = UDim.new(0, 10)
sbPad.PaddingLeft = UDim.new(0, 6)
sbPad.PaddingRight = UDim.new(0, 6)
sbPad.Parent = sidebar

-- Content
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -116, 1, -52)
content.Position = UDim2.new(0, 116, 0, 52)
content.BackgroundColor3 = C.bg
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ClipsDescendants = true
content.Parent = mainFrame

local tabPages = {}
local activeTab = nil
local tabBtns = {}

local function switchTab(name)
    for n, page in pairs(tabPages) do page.Visible = (n == name) end
    for n, btn in pairs(tabBtns) do
        if n == name then
            TweenSvc:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.accent}):Play()
        else
            TweenSvc:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.bg3}):Play()
        end
    end
    activeTab = name
end

local function createTab(name, icon)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = C.bg3
    btn.BorderSizePixel = 0
    btn.Text = icon .. "  " .. name
    btn.TextColor3 = C.text
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamBold
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = sidebar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.ScrollBarImageColor3 = C.accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarImageTransparency = 0.1
    page.Visible = false
    page.Active = false
    page.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 10)
    layout.Parent = page

    local pad2 = Instance.new("UIPadding")
    pad2.PaddingTop = UDim.new(0, 16)
    pad2.PaddingLeft = UDim.new(0, 14)
    pad2.PaddingRight = UDim.new(0, 20)
    pad2.PaddingBottom = UDim.new(0, 16)
    pad2.Parent = page

    local function updateCanvas()
        page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 32)
    end
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
    task.defer(updateCanvas)

    tabPages[name] = page
    tabBtns[name] = btn

    -- FIX: use Activated instead of InputBegan
    btn.Activated:Connect(function()
        print("[v16] Tab clicked:", name)
        switchTab(name)
    end)

    if not activeTab then switchTab(name) end
    return page
end

-- ============ WIDGETS ============
local function createSection(page, text)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 22)
    frame.BackgroundTransparency = 1
    frame.Parent = page
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "◆ " .. text
    lbl.TextColor3 = C.accent2
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    return frame
end

local function createToggle(page, name, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame
    local st = Instance.new("UIStroke"); st.Thickness = 1; st.Color = C.border; st.Transparency = 0.6; st.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = frame

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 40, 0, 22)
    sw.Position = UDim2.new(1, -52, 0.5, -11)
    sw.BackgroundColor3 = C.bg4
    sw.BorderSizePixel = 0
    sw.Parent = frame
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(1, 0); swc.Parent = sw

    local handle = Instance.new("Frame")
    handle.Size = UDim2.new(0, 18, 0, 18)
    handle.Position = UDim2.new(0, 2, 0.5, -9)
    handle.BackgroundColor3 = C.textDim
    handle.BorderSizePixel = 0
    handle.Parent = sw
    local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(1, 0); hc.Parent = handle

    local state = default or false
    local function update()
        if state then
            TweenSvc:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = C.accent}):Play()
            TweenSvc:Create(handle, TweenInfo.new(0.15), {
                Position = UDim2.new(1, -20, 0.5, -9),
                BackgroundColor3 = Color3.new(1, 1, 1)
            }):Play()
        else
            TweenSvc:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = C.bg4}):Play()
            TweenSvc:Create(handle, TweenInfo.new(0.15), {
                Position = UDim2.new(0, 2, 0.5, -9),
                BackgroundColor3 = C.textDim
            }):Play()
        end
    end
    update()

    -- FIX: use Activated
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Active = true
    btn.Parent = frame
    btn.Activated:Connect(function()
        state = not state
        update()
        print(string.format("[v16] Toggle '%s' = %s", name, tostring(state)))
        if callback then pcall(callback, state) end
    end)
    return frame
end

local function createSlider(page, name, min, max, default, callback, suffix)
    suffix = suffix or ""
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 54)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame
    local st = Instance.new("UIStroke"); st.Thickness = 1; st.Color = C.border; st.Transparency = 0.6; st.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -100, 0, 18)
    lbl.Position = UDim2.new(0, 14, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 90, 0, 18)
    valLbl.Position = UDim2.new(1, -102, 0, 8)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(default) .. suffix
    valLbl.TextColor3 = C.accent2
    valLbl.TextSize = 11
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -28, 0, 8)
    track.Position = UDim2.new(0, 14, 0, 36)
    track.BackgroundColor3 = C.bg4
    track.BorderSizePixel = 0
    track.Active = true
    track.Parent = frame
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local val = default
    local function setVal(v)
        val = math.clamp(v, min, max)
        local pct = (val - min) / (max - min)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        valLbl.Text = tostring(math.floor(val * 100) / 100) .. suffix
        if callback then pcall(callback, val) end
    end
    setVal(default)

    local dragging = false
    local function handleInput(x)
        local absX = track.AbsolutePosition.X
        local absW = track.AbsoluteSize.X
        local rel = math.clamp((x - absX) / absW, 0, 1)
        setVal(min + (max - min) * rel)
    end

    local det = Instance.new("TextButton")
    det.Size = UDim2.new(1, 0, 1, 0)
    det.BackgroundTransparency = 1
    det.Text = ""
    det.Active = true
    det.Parent = frame
    det.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            handleInput(inp.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement
           or inp.UserInputType == Enum.UserInputType.Touch) then
            handleInput(inp.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return frame
end

local function createButton(page, name, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = color or C.accent
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local st = Instance.new("UIStroke"); st.Thickness = 1.5; st.Color = Color3.new(1, 1, 1); st.Transparency = 0.6; st.Parent = btn
    -- FIX: Activated
    btn.Activated:Connect(function()
        print("[v16] Button clicked:", name)
        if callback then pcall(callback) end
    end)
    return btn
end

local function createDropdown(page, name, options, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame
    local st = Instance.new("UIStroke"); st.Thickness = 1; st.Color = C.border; st.Transparency = 0.6; st.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 120, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local valBtn = Instance.new("TextButton")
    valBtn.Size = UDim2.new(0, 160, 0, 26)
    valBtn.Position = UDim2.new(1, -174, 0.5, -13)
    valBtn.BackgroundColor3 = C.bg4
    valBtn.BorderSizePixel = 0
    valBtn.Text = default or "-"
    valBtn.TextColor3 = C.text
    valBtn.TextSize = 11
    valBtn.Font = Enum.Font.Gotham
    valBtn.AutoButtonColor = false
    valBtn.Active = true
    valBtn.Parent = frame
    local vc = Instance.new("UICorner"); vc.CornerRadius = UDim.new(0, 6); vc.Parent = valBtn

    local selected = default
    local popupH = #options * 26 + 10
    local popup = Instance.new("Frame")
    popup.Size = UDim2.new(0, 160, 0, popupH)
    popup.AnchorPoint = Vector2.new(0, 0)
    popup.Position = UDim2.new(1, -174, 0, 42)
    popup.BackgroundColor3 = C.bg4
    popup.BorderSizePixel = 0
    popup.Visible = false
    popup.ZIndex = 100
    popup.Active = true
    popup.Parent = frame
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 10); pc.Parent = popup
    local ps = Instance.new("UIStroke"); ps.Thickness = 1.5; ps.Color = C.accent; ps.Parent = popup
    local pl = Instance.new("UIListLayout"); pl.Parent = popup
    pl.Padding = UDim.new(0, 2)
    local pp = Instance.new("UIPadding")
    pp.PaddingTop = UDim.new(0, 5); pp.PaddingBottom = UDim.new(0, 5)
    pp.PaddingLeft = UDim.new(0, 5); pp.PaddingRight = UDim.new(0, 5)
    pp.Parent = popup

    for _, opt in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 26)
        b.BackgroundColor3 = C.bg4
        b.BorderSizePixel = 0
        b.Text = tostring(opt)
        b.TextColor3 = C.text
        b.TextSize = 11
        b.Font = Enum.Font.Gotham
        b.AutoButtonColor = false
        b.ZIndex = 101
        b.Active = true
        b.Parent = popup
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 5); bc.Parent = b
        b.Activated:Connect(function()
            selected = opt
            valBtn.Text = tostring(opt)
            popup.Visible = false
            print("[v16] Dropdown", name, "=", opt)
            if callback then pcall(callback, opt) end
        end)
    end

    valBtn.Activated:Connect(function()
        popup.Visible = not popup.Visible
    end)
    return {frame = frame, get = function() return selected end}
end

-- ============ MENU TOGGLE ============
local function toggleMenu()
    mainFrame.Visible = not mainFrame.Visible
    print("[v16] Menu:", mainFrame.Visible and "OPEN" or "CLOSED")
end

-- Float button drag + click
local dragBtn = {active=false, moved=false, start=nil, startPos=nil}
floatBtn.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
       and input.UserInputType ~= Enum.UserInputType.Touch then return end
    dragBtn.active = true; dragBtn.moved = false
    dragBtn.start = input.Position; dragBtn.startPos = floatBtn.Position
    local endC
    endC = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            if not dragBtn.moved then toggleMenu() end
            dragBtn.active = false
            if endC then pcall(function() endC:Disconnect() end) end
        end
    end)
end)

UIS.InputChanged:Connect(function(input)
    if not dragBtn.active then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
       and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = input.Position - dragBtn.start
    if d.Magnitude > 5 then dragBtn.moved = true end
    if dragBtn.moved and dragBtn.startPos then
        floatBtn.Position = UDim2.new(
            dragBtn.startPos.X.Scale, dragBtn.startPos.X.Offset + d.X,
            dragBtn.startPos.Y.Scale, dragBtn.startPos.Y.Offset + d.Y)
    end
end)

-- Menu drag
local dragMenu = {active=false, start=nil, startPos=nil}
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseButton1
       and input.UserInputType ~= Enum.UserInputType.Touch then return end
    dragMenu.active = true
    dragMenu.start = input.Position
    dragMenu.startPos = mainFrame.Position
end)
UIS.InputChanged:Connect(function(input)
    if not dragMenu.active then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
       and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local d = input.Position - dragMenu.start
    mainFrame.Position = UDim2.new(
        dragMenu.startPos.X.Scale, dragMenu.startPos.X.Offset + d.X,
        dragMenu.startPos.Y.Scale, dragMenu.startPos.Y.Offset + d.Y)
end)
UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
       or input.UserInputType == Enum.UserInputType.Touch then
        dragMenu.active = false
    end
end)

closeBtn.Activated:Connect(toggleMenu)
UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)

-- ============ BUILD TABS ============

-- TEST TAB
local testTab = createTab("TEST", "★")
createSection(testTab, "KIỂM TRA")
createButton(testTab, "🔍 IN TRẠNG THÁI (xem F9)", function()
    print("═══ STATE DUMP ═══")
    for k, v in pairs(T) do
        if type(v) ~= "table" then
            print(string.format("  T.%s = %s", k, tostring(v)))
        end
    end
    print("═══ CACHE ═══")
    for cat, set in pairs(cache) do
        local n = 0
        for _ in pairs(set) do n = n + 1 end
        print(string.format("  cache.%s = %d", cat, n))
    end
    print("═══ PLAYER ═══")
    print("  Character:", getChar() and "OK" or "NIL")
    print("  Humanoid:", getHum() and "OK" or "NIL")
    print("  HRP:", getHRP() and "OK" or "NIL")
    if getHum() then
        print("  WalkSpeed:", getHum().WalkSpeed)
        print("  JumpPower:", getHum().JumpPower)
    end
    print("═══ INPUT ═══")
    print("  clickMethod:", clickMethod)
    print("═══ END ═══")
end, C.accent2)

createButton(testTab, "🖱️ TEST CLICK (giữa màn hình)", function()
    clickCenter()
    print("[v16] Test click sent, method:", clickMethod)
end, C.accent2)

createButton(testTab, "⌨️ TEST KEY 'E'", function()
    pressKey(Enum.KeyCode.E)
    print("[v16] Test key E sent")
end, C.accent2)

createButton(testTab, "👟 TEST FAST WALK (WalkSpeed=100)", function()
    T.fastWalk = true
    local h = getHum()
    if h then
        h.WalkSpeed = 100
        print("[v16] WalkSpeed set to 100")
    else
        print("[v16] No humanoid!")
    end
end, C.success)

createSection(testTab, "GHI CHÚ")
local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, 0, 0, 80)
note.BackgroundColor3 = C.bg2
note.BorderSizePixel = 0
note.Text = "1. Bấm TEST CLICK → xem F9 có 'Test click sent'\n2. Vào game → có thấy click không\n3. Bấm STATE DUMP → gửi log cho ad"
note.TextColor3 = C.textDim
note.TextSize = 11
note.Font = Enum.Font.Gotham
note.TextWrapped = true
note.TextXAlignment = Enum.TextXAlignment.Left
note.TextYAlignment = Enum.TextYAlignment.Top
note.Parent = testTab
local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(0, 10); nc.Parent = note

-- FARM
local farmTab = createTab("CÀY", "◆")
createSection(farmTab, "FARM")
createToggle(farmTab, "Tự Động Farm", false, function(v) T.autoFarm = v end)
createDropdown(farmTab, "Chế Độ", {"Level", "Mob Tùy Chỉnh"}, "Level", function(o) T.farmMode = o end)
createDropdown(farmTab, "Chọn Quái", {"Bandit","Blox Pirate","Monkey","Brute","Desert Bandit","Snowman","Marine","Gladiator","Magma Ninja","Lava Pirate","Pirate Captain","Terror Shark","Haunted Captain","Reborn Skeleton"}, "Bandit", function(o) T.selectedMob = o end)
createToggle(farmTab, "Tự Nhận Quest", true, function(v) T.useQuest = v end)
createToggle(farmTab, "Skill Z/X/C/V", true, function(v) T.useSkills = v end)
createSlider(farmTab, "Delay Đánh", 0.05, 0.5, 0.12, function(v) T.farmDelay = v end, "s")
createSection(farmTab, "NGUYÊN LIỆU")
createToggle(farmTab, "Tự Nhặt Nguyên Liệu", false, function(v) T.autoMaterials = v end)
createSlider(farmTab, "Tầm Nhặt", 30, 500, 100, function(v) T.matRange = v end, "m")

-- CHEST
local chestTab = createTab("RƯƠNG", "◆")
createSection(chestTab, "RƯƠNG")
createToggle(chestTab, "Tự Mở Rương", false, function(v) T.autoChest = v end)
createToggle(chestTab, "Auto Fly + Noclip", true, function(v) T.autoChestFly = v end)
createSection(chestTab, "BERRY & FRUIT")
createToggle(chestTab, "Tự Hái Berry", false, function(v) T.autoBerry = v end)
createToggle(chestTab, "Tự Nhặt Fruit", false, function(v) T.autoFruit = v end)

-- COMBAT
local combatTab = createTab("ĐÁNH", "◆")
createSection(combatTab, "MASTERY")
createToggle(combatTab, "Mastery Trái", false, function(v) T.autoMasteryFruit = v end)
createToggle(combatTab, "Mastery Súng", false, function(v) T.autoMasteryGun = v end)
createToggle(combatTab, "Mastery Kiếm", false, function(v) T.autoMasterySword = v end)
createToggle(combatTab, "Cày Mọi Vũ Khí", false, function(v) T.autoAllWeapons = v end)
createSection(combatTab, "BOSS")
createToggle(combatTab, "Auto Boss", false, function(v) T.autoBoss = v end)
createSection(combatTab, "STATS & HAKI")
createToggle(combatTab, "Auto Cộng Điểm", false, function(v) T.autoStats = v end)
createToggle(combatTab, "Auto Buso (J)", false, function(v) T.autoBuso = v end)
createToggle(combatTab, "Auto Ken (K)", false, function(v) T.autoKen = v end)
createSection(combatTab, "SELL")
createToggle(combatTab, "Auto Sell", false, function(v) T.autoSell = v end)
createSlider(combatTab, "Chu Kỳ Bán", 2, 30, 5, function(v) T.sellInterval = v end, "s")

-- MOVE
local moveTab = createTab("CHẠY", "◆")
createSection(moveTab, "CHẠY BỘ")
createToggle(moveTab, "Fast Walk", false, function(v)
    T.fastWalk = v
    local h = getHum()
    if h then h.WalkSpeed = v and T.walkSpeed or 16 end
    hookHumanoid(h)
end)
-- FIX: default 100 not 16
createSlider(moveTab, "Tốc Độ", 16, 300, 100, function(v)
    T.walkSpeed = v
    if T.fastWalk then local h = getHum(); if h then h.WalkSpeed = v end end
end, " ss")
createSection(moveTab, "NHẢY")
createToggle(moveTab, "High Jump", false, function(v)
    T.highJump = v
    local h = getHum(); if h then h.JumpPower = v and T.jumpPower or 50 end
end)
createSlider(moveTab, "Jump Power", 50, 500, 150, function(v)
    T.jumpPower = v
    if T.highJump then local h = getHum(); if h then h.JumpPower = v end end
end)
createToggle(moveTab, "Infinite Jump", false, function(v) T.infiniteJump = v end)
createSection(moveTab, "BIỂN")
createToggle(moveTab, "Đi Trên Nước", false, function(v) T.walkWater = v end)
createToggle(moveTab, "Auto Sail", false, function(v) T.autoSail = v end)
createSlider(moveTab, "Tốc Thuyền", 50, 300, 150, function(v) T.sailSpeed = v end)

-- FLY
local flyTab = createTab("FLY", "◆")
createSection(flyTab, "BAY")
createToggle(flyTab, "Bật Fly", false, function(v) setFly(v) end)
createSlider(flyTab, "Tốc Độ Bay", 30, 500, 100, function(v) T.flySpeed = v end, " ss")

-- NOCLIP
local ncTab = createTab("XUYÊN", "◆")
createSection(ncTab, "SMART NOCLIP")
createToggle(ncTab, "Bật Xuyên Tường", false, function(v) setNoclip(v) end)

-- ESP
local espTab = createTab("ESP", "◆")
createSection(espTab, "HIỂN THỊ")
createToggle(espTab, "Player ESP", false, function(v) T.playerESP = v end)
createToggle(espTab, "Fruit ESP", false, function(v) T.fruitESP = v end)
createToggle(espTab, "Chest ESP", false, function(v) T.chestESP = v end)
createToggle(espTab, "Boss ESP", false, function(v) T.bossESP = v end)

-- PERF
local perfTab = createTab("PERF", "◆")
createSection(perfTab, "ĐỒ HỌA")
createToggle(perfTab, "Xóa Sương Mù", false, function(v) T.noFog = v; applyFog() end)
createToggle(perfTab, "Low Graphics", false, function(v) T.lowGfx = v; applyGfx() end)
createSection(perfTab, "FPS")
createToggle(perfTab, "Mở Khóa FPS", false, function(v)
    T.fpsUnlock = v; setFps(v and T.fpsTarget or 60)
end)
createSlider(perfTab, "FPS Mục Tiêu", 30, 240, 120, function(v)
    T.fpsTarget = v; if T.fpsUnlock then setFps(v) end
end)

-- MISC
local miscTab = createTab("KHÁC", "◆")
createSection(miscTab, "CÀI ĐẶT")
createToggle(miscTab, "Anti AFK", false, function(v) T.antiAFK = v end)

-- ============ INIT ============
applyFog()
applyGfx()

print("═══════════════════════════════════════")
print("[v16] ✅ LOADED SUCCESSFULLY")
print("[v16] Click button 'D' on screen")
print("[v16] Go to TEST tab → click buttons to verify")
print("[v16] Check F9 for diagnostic output")
print("═══════════════════════════════════════")

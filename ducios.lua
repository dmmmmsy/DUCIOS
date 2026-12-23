--[[
============================================================
  DUCIOS v15 - Pink Vibes Edition
  💗 Theme hồng · Logo · Full chức năng
============================================================
]]

if not game:IsLoaded() then
    local ok, done = false, false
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
if not PGui then return end
local CG = nil
pcall(function() CG = game:GetService("CoreGui") end)

-- ============ STATE ============
local T = {
    autoFarm=false, farmDelay=0.12, useSkills=true, useQuest=true,
    selectedMob="Bandit", farmMode="Level",
    autoMaterials=false, matRange=100,
    autoChest=false, autoChestFly=true,
    autoBerry=false, autoFruit=false,
    autoMasteryFruit=false, autoMasteryGun=false, autoMasterySword=false,
    autoAllWeapons=false, targetMastery=500,
    autoStats=false, autoBoss=false,
    autoBuso=false, autoKen=false,
    autoSell=false, sellInterval=5,
    fastWalk=false, walkSpeed=16,
    highJump=false, jumpPower=150, infiniteJump=false,
    walkWater=false, autoSail=false, sailSpeed=150,
    fly=false, flySpeed=100,
    noClip=false,
    noFog=false, lowGfx=false, hideOtherPlayers=false,
    fpsUnlock=false, fpsTarget=120, showFPS=true,
    playerESP=false, fruitESP=false, chestESP=false, bossESP=false,
    espHealthBar=true,
    antiAFK=false,
    waypoints={},
    tpPlayer="",
}

-- ============ HELPERS ============
local function getChar() return LP.Character end
local function getHRP() local c=getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c=getChar(); return c and c:FindFirstChildOfClass("Humanoid") end
local function getPos() local h=getHRP(); return h and h.Position end

local function safeKey(k)
    pcall(function() VU:KeyPress(k); task.wait(0.04); VU:KeyRelease(k) end)
end
local function safeClick()
    pcall(function() VU:ClickButton1(Vector2.new(0.5, 0.5)) end)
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

-- ============ EVENT-DRIVEN CACHE ============
local cache = {enemies={}, bosses={}, chests={}, berries={}, fruits={}, boats={}}

local function addToCache(inst)
    if not inst then return end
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
end

local function removeFromCache(inst)
    cache.enemies[inst]=nil; cache.bosses[inst]=nil
    cache.chests[inst]=nil; cache.berries[inst]=nil
    cache.fruits[inst]=nil; cache.boats[inst]=nil
end

WS.DescendantAdded:Connect(addToCache)
WS.DescendantRemoving:Connect(removeFromCache)

task.spawn(function()
    local count = 0
    local all = WS:GetDescendants()
    for _, inst in ipairs(all) do
        addToCache(inst)
        count = count + 1
        if count % 200 == 0 then task.wait() end
    end
end)

local function nearestFromSet(set, filterFn)
    local p = getPos()
    if not p then return nil, math.huge end
    local n, nd, dead = nil, math.huge, {}
    for inst in pairs(set) do
        if not inst.Parent then table.insert(dead, inst)
        else
            local pos = inst:IsA("Model") and (inst:FindFirstChild("HumanoidRootPart") or inst.PrimaryPart) or inst
            if pos then
                local ppos = pos.Position
                if ppos and (not filterFn or filterFn(inst)) then
                    local d = (p - ppos).Magnitude
                    if d < nd then nd = d; n = inst end
                end
            end
        end
    end
    for _, d in ipairs(dead) do set[d] = nil end
    return n, nd
end

local function nearestBoat()
    local p = getPos()
    if not p then return nil, math.huge end
    local n, nd, dead = nil, math.huge, {}
    for boat, info in pairs(cache.boats) do
        if not boat.Parent or not info.body or not info.body.Parent then
            table.insert(dead, boat)
        else
            local d = (p - info.body.Position).Magnitude
            if d < nd then nd = d; n = info end
        end
    end
    for _, d in ipairs(dead) do cache.boats[d] = nil end
    return n, nd
end

-- ============ AUTO-SAIL TRAVEL ============
local lastTravel = 0

local function boardBoat(info)
    if not info or not info.seat or not info.seat.Parent then return end
    local hum = getHum()
    if not hum or (hum.Sit and hum.SeatPart) then return end
    local p = getPos()
    if not p then return end
    local d = (p - info.seat.Position).Magnitude
    if d < 12 then
        pcall(function() info.seat:Sit(hum) end)
    else
        walkTo(info.seat.Position)
    end
end

local function sailToward(targetPos)
    local h = getHum()
    if not h or not h.Sit or not h.SeatPart then return false end
    local boat = h.SeatPart.Parent
    if not boat then return false end
    local bh = boat:FindFirstChild("HumanoidRootPart") or boat.PrimaryPart
    if not bh then return false end
    local dir = targetPos - bh.Position
    local horiz = Vector3.new(dir.X, 0, dir.Z)
    if horiz.Magnitude < 3 then return false end
    pcall(function() bh.AssemblyLinearVelocity = horiz.Unit * T.sailSpeed end)
    return true
end

local function travelTo(targetPos)
    if not targetPos then return end
    if tick() - lastTravel < 0.15 then return end
    lastTravel = tick()
    local p = getPos()
    if not p then return end
    local dist = (p - targetPos).Magnitude
    if dist < 30 then return end
    if dist < 200 then walkTo(targetPos); return end
    local hum = getHum()
    if hum and hum.Sit and hum.SeatPart then
        sailToward(targetPos)
    else
        local boatInfo = nearestBoat()
        if boatInfo then boardBoat(boatInfo) else walkTo(targetPos) end
    end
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
    safeKey(Enum.KeyCode.E); return false
end

-- ============ WALKSPEED/JUMP LOOP ============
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
            if T.fastWalk and math.abs(h.WalkSpeed - T.walkSpeed) > 0.1 then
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
    if not char or not hrp or not hum then return end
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
    print("[Ducios] Fly ON")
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
        print("[Ducios] Noclip ON")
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
        print("[Ducios] Noclip OFF")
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

-- ============ WATER/SAIL ============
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
                    if dist > 20 then travelTo(ehrp.Position); task.wait(0.15)
                    else
                        if T.useSkills then
                            safeKey(Enum.KeyCode.Z); task.wait(0.03)
                            safeKey(Enum.KeyCode.X); task.wait(0.03)
                            safeKey(Enum.KeyCode.C); task.wait(0.03)
                            safeKey(Enum.KeyCode.V); task.wait(0.03)
                        end
                        safeClick(); task.wait(T.farmDelay)
                    end
                else task.wait(0.2) end
            else
                if T.useQuest then pcall(tryAcceptQuest) end
                task.wait(0.5)
            end
        else task.wait(0.5) end
    end
end)

-- ============ AUTO MATERIALS ============
task.spawn(function()
    while true do
        if T.autoMaterials then
            local p = getPos()
            if p then
                local found = false
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("BasePart") and hasKw(o.Name, MAT_KW) then
                        local d = (p - o.Position).Magnitude
                        if d < T.matRange then
                            walkTo(o.Position); task.wait(0.12)
                            safeKey(Enum.KeyCode.E); task.wait(0.18)
                            found = true; break
                        end
                    end
                end
                if not found then task.wait(0.4) end
            else task.wait(0.4) end
        else task.wait(0.8) end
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
                        if nd < 8 then safeKey(Enum.KeyCode.E); task.wait(0.25) end
                    else
                        if nd < 8 then safeKey(Enum.KeyCode.E); task.wait(0.25)
                        elseif nd < 200 then walkTo(near.Position)
                        else travelTo(near.Position) end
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

-- ============ AUTO BERRY ============
task.spawn(function()
    while true do
        if T.autoBerry then
            local near, nd = nearestFromSet(cache.berries)
            if near then
                if nd < 8 then safeKey(Enum.KeyCode.E); task.wait(0.25)
                elseif nd < 200 then walkTo(near.Position)
                else travelTo(near.Position) end
            end
            task.wait(0.15)
        else task.wait(0.8) end
    end
end)

-- ============ AUTO FRUIT ============
task.spawn(function()
    while true do
        if T.autoFruit then
            local near, nd = nearestFromSet(cache.fruits)
            if near then
                if nd < 8 then safeKey(Enum.KeyCode.E); task.wait(0.25)
                elseif nd < 200 then walkTo(near.Position)
                else travelTo(near.Position) end
            end
            task.wait(0.2)
        else task.wait(1) end
    end
end)

-- ============ MASTERY/WEAPONS/BOSS ============
task.spawn(function()
    while true do
        if T.autoMasteryFruit or T.autoMasteryGun or T.autoMasterySword then
            local e = nearestFromSet(cache.enemies)
            if e then
                local ehrp, myHrp = e:FindFirstChild("HumanoidRootPart"), getHRP()
                if ehrp and myHrp then
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then travelTo(ehrp.Position)
                    else safeClick() end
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
                    if (myHrp.Position - ehrp.Position).Magnitude > 18 then travelTo(ehrp.Position)
                    else safeClick() end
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
                    if dist > 25 then travelTo(bhrp.Position)
                    else
                        safeKey(Enum.KeyCode.Z); task.wait(0.03)
                        safeKey(Enum.KeyCode.X); task.wait(0.03)
                        safeKey(Enum.KeyCode.C); task.wait(0.03)
                        safeKey(Enum.KeyCode.V); task.wait(0.03)
                        safeClick()
                    end
                end
            end
            task.wait(0.12)
        else task.wait(0.6) end
    end
end)

-- ============ STATS/HAKI/SELL ============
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
        if T.autoBuso then safeKey(Enum.KeyCode.J) end
        if T.autoKen then safeKey(Enum.KeyCode.K) end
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
                                safeKey(Enum.KeyCode.E); task.wait(0.3); break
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
local function toggleOtherPlayers()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            for _, p in ipairs(plr.Character:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.LocalTransparencyModifier = T.hideOtherPlayers and 1 or 0
                end
            end
        end
    end
end

-- ============ FPS COUNTER ============
local fpsLabel
task.spawn(function()
    local g = Instance.new("ScreenGui")
    g.Name="DuciosFPS"; g.ResetOnSpawn=false; g.DisplayOrder=2147483645
    local ok = pcall(function() g.Parent=CG end)
    if not ok or not g.Parent then g.Parent=PGui end
    fpsLabel = Instance.new("TextLabel")
    fpsLabel.Size=UDim2.new(0,110,0,26)
    fpsLabel.Position=UDim2.new(1,-120,0,10)
    fpsLabel.BackgroundColor3=Color3.fromRGB(40,15,45)
    fpsLabel.BackgroundTransparency=0.3
    fpsLabel.TextColor3=Color3.fromRGB(255,100,180)
    fpsLabel.TextScaled=true
    fpsLabel.Font=Enum.Font.GothamBold
    fpsLabel.Text="FPS: --"
    fpsLabel.Parent=g
    local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(1,0); c.Parent=fpsLabel
    local frames, last = 0, tick()
    while true do
        frames = frames + 1
        if tick() - last >= 1 then
            fpsLabel.Text = string.format("FPS: %d", frames)
            frames = 0; last = tick()
        end
        task.wait(1/60)
    end
end)

-- ============ ESP ============
local ESP = {player={}, fruit={}, chest={}, boss={}}

local function makeESP(part, txt, color, cat, hp)
    if not part or not part:IsA("BasePart") or ESP[cat][part] then return end
    local bb = Instance.new("BillboardGui")
    bb.Name="D_"..cat; bb.Adornee=part
    bb.Size=UDim2.new(0,150,0,36)
    bb.StudsOffset=Vector3.new(0,3,0)
    bb.AlwaysOnTop=true; bb.MaxDistance=5000
    bb.Parent=part
    local lbl = Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,0,0.6,0)
    lbl.BackgroundTransparency=1; lbl.Text=txt
    lbl.TextColor3=color; lbl.TextStrokeTransparency=0
    lbl.TextScaled=true; lbl.Font=Enum.Font.GothamBold
    lbl.Parent=bb
    if T.espHealthBar and hp then
        local bg = Instance.new("Frame")
        bg.Size=UDim2.new(0.8,0,0.25,0)
        bg.Position=UDim2.new(0.1,0,0.65,0)
        bg.BackgroundColor3=Color3.new(0.2,0.2,0.2)
        bg.BorderSizePixel=0; bg.Parent=bb
        local fill = Instance.new("Frame")
        fill.Size=UDim2.new(math.clamp(hp,0,1),0,1,0)
        fill.BackgroundColor3=Color3.fromRGB(255,80,140)
        fill.BorderSizePixel=0; fill.Parent=bg
    end
    ESP[cat][part] = bb
end

local function clearESP(cat)
    for k, v in pairs(ESP[cat]) do if v then pcall(function() v:Destroy() end) end end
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
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    local d = (p - hrp.Position).Magnitude
                    if d < 2000 then
                        makeESP(hrp, string.format("P %s [%dm]", plr.Name, math.floor(d)),
                            Color3.fromRGB(255, 120, 180), "player",
                            hum.Health / math.max(hum.MaxHealth, 1))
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
                    makeESP(o, string.format("F %s [%dm]", o.Parent.Name, math.floor(d)),
                        Color3.fromRGB(255, 200, 80), "fruit")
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
                        Color3.fromRGB(120, 255, 160), "chest")
                end
            end
        end
    end
    if T.bossESP then
        for m in pairs(cache.bosses) do
            if m.Parent then
                local hrp = m:FindFirstChild("HumanoidRootPart")
                local hum = m:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    local d = (p - hrp.Position).Magnitude
                    if d < 2000 then
                        makeESP(hrp, string.format("B %s [%dm]", m.Name, math.floor(d)),
                            Color3.fromRGB(255, 60, 100), "boss",
                            hum.Health / math.max(hum.MaxHealth, 1))
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- PINK UI FRAMEWORK
-- ============================================================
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
gui.Name = "DuciosUI"; gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true; gui.DisplayOrder = 2147483647
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function() gui.Parent = CG end)
if not ok or not gui.Parent then gui.Parent = PGui end

-- ============ NOTIFICATIONS ============
local notifyList = {}
local function notify(text, color)
    pcall(function()
        local n = Instance.new("Frame")
        n.Size = UDim2.new(0, 240, 0, 34)
        n.Position = UDim2.new(1, -252, 0, 50)
        n.BackgroundColor3 = color or C.accent
        n.BorderSizePixel = 0
        n.ZIndex = 5000
        n.Parent = gui
        local nc = Instance.new("UICorner"); nc.CornerRadius = UDim.new(0, 10); nc.Parent = n
        local ns = Instance.new("UIStroke"); ns.Thickness = 1.5; ns.Color = Color3.new(1,1,1); ns.Transparency = 0.5; ns.Parent = n
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -16, 1, 0); nl.Position = UDim2.new(0, 8, 0, 0)
        nl.BackgroundTransparency = 1; nl.Text = text
        nl.TextColor3 = Color3.new(1,1,1); nl.TextSize = 12
        nl.Font = Enum.Font.GothamBold
        nl.TextXAlignment = Enum.TextXAlignment.Left; nl.Parent = n
        table.insert(notifyList, n)
        for i, item in ipairs(notifyList) do
            if item.Parent then
                TweenSvc:Create(item, TweenInfo.new(0.2), {
                    Position = UDim2.new(1, -252, 0, 50 + (i - 1) * 40)
                }):Play()
            end
        end
        task.delay(2.5, function()
            pcall(function()
                TweenSvc:Create(n, TweenInfo.new(0.3), {
                    Position = UDim2.new(1, -252, 0, n.Position.Y.Offset - 40),
                    BackgroundTransparency = 1
                }):Play()
                TweenSvc:Create(nl, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
                task.wait(0.35)
                for i, item in ipairs(notifyList) do
                    if item == n then table.remove(notifyList, i); break end
                end
                n:Destroy()
                for i, item in ipairs(notifyList) do
                    if item.Parent then
                        TweenSvc:Create(item, TweenInfo.new(0.15), {
                            Position = UDim2.new(1, -252, 0, 50 + (i - 1) * 40)
                        }):Play()
                    end
                end
            end)
        end)
    end)
end

-- ============ LOGO ============
local LOGO_URL = "https://abc07.asia/logo.jpg"

local function makeLogoButton(size, fallbackText)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.BackgroundColor3 = C.accent
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Active = true
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local s = Instance.new("UIStroke"); s.Thickness = 2; s.Color = C.accent3; s.Transparency = 0.4; s.Parent = btn

    -- Fallback text (always visible under image)
    local fb = Instance.new("TextLabel")
    fb.Size = UDim2.new(1, 0, 1, 0)
    fb.BackgroundTransparency = 1
    fb.Text = fallbackText or "D"
    fb.TextColor3 = Color3.new(1, 1, 1)
    fb.TextSize = math.floor(size.Y.Offset * 0.5)
    fb.Font = Enum.Font.GothamBlack
    fb.Parent = btn

    -- Logo image on top
    local img = Instance.new("ImageLabel")
    img.Size = UDim2.new(1, -4, 1, -4)
    img.Position = UDim2.new(0, 2, 0, 2)
    img.BackgroundTransparency = 1
    img.Image = LOGO_URL
    img.ScaleType = Enum.ScaleType.Crop
    img.Parent = btn
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(0, 8); ic.Parent = img

    -- Try preload
    task.spawn(function()
        local ok = pcall(function()
            ContentProvider:PreloadAsync({img})
        end)
        if ok then
            task.wait(0.4)
            fb.Visible = false
        end
    end)

    return btn, img
end

-- ============ Nút D Nổi ============
local floatBtn, floatLogo = makeLogoButton(UDim2.new(0, 58, 0, 58), "D")
floatBtn.Position = UDim2.new(0, 20, 0.5, -29)
floatBtn.ZIndex = 50
floatBtn.Parent = gui

-- ============ Menu chính ============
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

-- Pink gradient background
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
-- Fix bottom corners
local tbfix = Instance.new("Frame")
tbfix.Size = UDim2.new(1, 0, 12, 0)
tbfix.Position = UDim2.new(0, 0, 1, -12)
tbfix.BackgroundColor3 = C.accent
tbfix.BorderSizePixel = 0
tbfix.Parent = titleBar

-- Header gradient
local headerGrad = Instance.new("UIGradient")
headerGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 71, 147)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 40, 130)),
})
headerGrad.Rotation = 30
headerGrad.Parent = titleBar

-- Logo in header
local headerLogo, headerLogoImg = makeLogoButton(UDim2.new(0, 36, 0, 36), "D")
headerLogo.Position = UDim2.new(0, 14, 0.5, -18)
headerLogo.Parent = titleBar
-- Adjust logo appearance for header
headerLogo.BackgroundColor3 = C.bg
headerLogo.Size = UDim2.new(0, 36, 0, 36)
headerLogo.BorderSizePixel = 0

-- Title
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

-- Version
local verLbl = Instance.new("TextLabel")
verLbl.Size = UDim2.new(0, 60, 1, 0)
verLbl.Position = UDim2.new(1, -106, 0, 0)
verLbl.BackgroundTransparency = 1
verLbl.Text = "v15"
verLbl.TextColor3 = C.accent3
verLbl.TextSize = 11
verLbl.Font = Enum.Font.GothamBold
verLbl.TextXAlignment = Enum.TextXAlignment.Right
verLbl.Parent = titleBar

-- Close button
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
local cbs = Instance.new("UIStroke"); cbs.Thickness = 1.5; cbs.Color = C.accent2; cbs.Transparency = 0.3; cbs.Parent = closeBtn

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
    for n, page in pairs(tabPages) do
        page.Visible = (n == name)
        if n == name then
            page.Position = UDim2.new(0, 20, 0, 0)
            TweenSvc:Create(page, TweenInfo.new(0.2), {Position = UDim2.new(0, 0, 0, 0)}):Play()
        end
    end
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
    btn.Parent = sidebar
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = btn
    local st = Instance.new("UIStroke"); st.Thickness = 0; st.Color = C.accent; st.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 5
    page.ScrollBarImageColor3 = C.accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.ScrollBarImageTransparency = 0.1
    page.Visible = false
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

    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            switchTab(name)
        end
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

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = frame
    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            state = not state
            update()
            if callback then pcall(callback, state) end
        end
    end)
    return frame
end

local function createSlider(page, name, min, max, default, callback, suffix)
    suffix = suffix or ""
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 54)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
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
    track.Parent = frame
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, C.accent),
        ColorSequenceKeypoint.new(1, C.accent2),
    })
    fillGrad.Parent = fill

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
    btn.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = btn
    local st = Instance.new("UIStroke"); st.Thickness = 1.5; st.Color = Color3.new(1, 1, 1); st.Transparency = 0.6; st.Parent = btn
    btn.MouseEnter:Connect(function()
        TweenSvc:Create(btn, TweenInfo.new(0.1), {
            BackgroundColor3 = color and color:Lerp(Color3.new(1,1,1), 0.2) or C.accent2
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenSvc:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = color or C.accent}):Play()
    end)
    btn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            if callback then pcall(callback) end
        end
    end)
    return btn
end

local function createDropdown(page, name, options, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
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
        b.Parent = popup
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 5); bc.Parent = b
        b.MouseEnter:Connect(function()
            TweenSvc:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = C.accent}):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenSvc:Create(b, TweenInfo.new(0.1), {BackgroundColor3 = C.bg4}):Play()
        end)
        b.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1
               or inp.UserInputType == Enum.UserInputType.Touch then
                selected = opt
                valBtn.Text = tostring(opt)
                popup.Visible = false
                if callback then pcall(callback, opt) end
            end
        end)
    end

    valBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1
           or inp.UserInputType == Enum.UserInputType.Touch then
            popup.Visible = not popup.Visible
            if popup.Visible then
                local absY = valBtn.AbsolutePosition.Y
                local screenH = gui.AbsoluteSize.Y
                if absY + 42 + popupH > screenH - 20 then
                    popup.AnchorPoint = Vector2.new(0, 1)
                    popup.Position = UDim2.new(1, -174, 0, 0)
                else
                    popup.AnchorPoint = Vector2.new(0, 0)
                    popup.Position = UDim2.new(1, -174, 0, 42)
                end
            end
        end
    end)
    return {frame = frame, get = function() return selected end}
end

local function createParagraph(page, title, content)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 0)
    frame.AutomaticSize = Enum.AutomaticSize.Y
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
    frame.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame
    local st = Instance.new("UIStroke"); st.Thickness = 1; st.Color = C.border; st.Transparency = 0.6; st.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = frame

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 14); pad.PaddingRight = UDim.new(0, 14)
    pad.PaddingTop = UDim.new(0, 10); pad.PaddingBottom = UDim.new(0, 10)
    pad.Parent = frame

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 0, 16)
    t.BackgroundTransparency = 1
    t.Text = "◆ " .. title
    t.TextColor3 = C.accent2
    t.TextSize = 11
    t.Font = Enum.Font.GothamBold
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.LayoutOrder = 1
    t.Parent = frame

    local b = Instance.new("TextLabel")
    b.Size = UDim2.new(1, 0, 0, 0)
    b.AutomaticSize = Enum.AutomaticSize.Y
    b.BackgroundTransparency = 1
    b.Text = content
    b.TextColor3 = C.textDim
    b.TextSize = 10
    b.Font = Enum.Font.Gotham
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.TextYAlignment = Enum.TextYAlignment.Top
    b.LayoutOrder = 2
    b.Parent = frame
    return frame
end

local function createInput(page, name, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = C.bg2
    frame.BorderSizePixel = 0
    frame.Parent = page
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 10); c.Parent = frame
    local st = Instance.new("UIStroke"); st.Thickness = 1; st.Color = C.border; st.Transparency = 0.6; st.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 100, 1, 0)
    lbl.Position = UDim2.new(0, 14, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = C.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 180, 0, 26)
    box.Position = UDim2.new(1, -194, 0.5, -13)
    box.BackgroundColor3 = C.bg4
    box.BorderSizePixel = 0
    box.Text = default or ""
    box.PlaceholderText = "Nhập..."
    box.TextColor3 = C.text
    box.PlaceholderColor3 = C.textDim
    box.TextSize = 11
    box.Font = Enum.Font.Gotham
    box.ClearTextOnFocus = false
    box.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = box

    box.FocusLost:Connect(function()
        if callback then pcall(callback, box.Text) end
    end)
    return {frame = frame, get = function() return box.Text end}
end

-- ============ MENU TOGGLE ============
local function toggleMenu()
    mainFrame.Visible = not mainFrame.Visible
    if mainFrame.Visible then
        mainFrame.Size = UDim2.new(0, 460, 0, 0)
        TweenSvc:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 460, 0, 420)
        }):Play()
    end
end

-- Nút D drag + click
local dragBtn = {active = false, moved = false, start = nil, startPos = nil}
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
local dragMenu = {active = false, start = nil, startPos = nil}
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

closeBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1
       or inp.UserInputType == Enum.UserInputType.Touch then
        toggleMenu()
    end
end)

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end
end)

-- ============ BUILD TABS ============
-- FARM
local farmTab = createTab("CÀY", "◆")
createSection(farmTab, "FARM TỰ ĐỘNG")
createToggle(farmTab, "Tự Động Farm", false, function(v)
    T.autoFarm = v
    notify("Farm " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createDropdown(farmTab, "Chế Độ", {"Level", "Mob Tùy Chỉnh"}, "Level", function(o) T.farmMode = o end)
createDropdown(farmTab, "Chọn Quái", {"Bandit","Blox Pirate","Monkey","Brute","Desert Bandit","Snowman","Marine","Gladiator","Magma Ninja","Lava Pirate","Pirate Captain","Terror Shark","Haunted Captain","Reborn Skeleton"}, "Bandit", function(o) T.selectedMob = o end)
createToggle(farmTab, "Tự Nhận Quest", true, function(v) T.useQuest = v end)
createToggle(farmTab, "Skill Z/X/C/V", true, function(v) T.useSkills = v end)
createSlider(farmTab, "Delay Đánh", 0.05, 0.5, 0.12, function(v) T.farmDelay = v end, "s")
createSection(farmTab, "NGUYÊN LIỆU")
createToggle(farmTab, "Tự Nhặt Nguyên Liệu", false, function(v)
    T.autoMaterials = v
    notify("Materials " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createSlider(farmTab, "Tầm Nhặt", 30, 500, 100, function(v) T.matRange = v end, "m")

-- CHEST
local chestTab = createTab("RƯƠNG", "◆")
createSection(chestTab, "RƯƠNG (ALL MAPS)")
createToggle(chestTab, "Tự Mở Rương", false, function(v)
    T.autoChest = v
    notify("Chest " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createToggle(chestTab, "Auto Fly + Noclip", true, function(v) T.autoChestFly = v end)
createParagraph(chestTab, "Info", "Bật Chest → tự bật Fly + Noclip + auto sail đến rương xa. Tắt → tự tắt.")
createSection(chestTab, "BERRY & FRUIT")
createToggle(chestTab, "Tự Hái Berry", false, function(v)
    T.autoBerry = v
    notify("Berry " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createToggle(chestTab, "Tự Nhặt Fruit", false, function(v)
    T.autoFruit = v
    notify("Fruit " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)

-- COMBAT
local combatTab = createTab("ĐÁNH", "◆")
createSection(combatTab, "MASTERY")
createToggle(combatTab, "Mastery Trái", false, function(v) T.autoMasteryFruit = v end)
createToggle(combatTab, "Mastery Súng", false, function(v) T.autoMasteryGun = v end)
createToggle(combatTab, "Mastery Kiếm", false, function(v) T.autoMasterySword = v end)
createToggle(combatTab, "Cày Mọi Vũ Khí", false, function(v) T.autoAllWeapons = v end)
createSlider(combatTab, "Mastery Mục Tiêu", 100, 600, 500, function(v) T.targetMastery = v end)
createSection(combatTab, "BOSS (ALL MAPS)")
createToggle(combatTab, "Auto Boss", false, function(v)
    T.autoBoss = v
    notify("Boss " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createSection(combatTab, "STATS & HAKI")
createToggle(combatTab, "Auto Cộng Điểm", false, function(v) T.autoStats = v end)
createToggle(combatTab, "Auto Buso (J)", false, function(v) T.autoBuso = v end)
createToggle(combatTab, "Auto Ken (K)", false, function(v) T.autoKen = v end)
createSection(combatTab, "SELL")
createToggle(combatTab, "Auto Sell", false, function(v) T.autoSell = v end)
createSlider(combatTab, "Chu Kỳ Bán", 2, 30, 5, function(v) T.sellInterval = v end, "s")

-- MOVEMENT
local moveTab = createTab("CHẠY", "◆")
createSection(moveTab, "CHẠY BỘ")
createToggle(moveTab, "Fast Walk", false, function(v)
    T.fastWalk = v
    local h = getHum()
    if h then h.WalkSpeed = v and T.walkSpeed or 16 end
    hookHumanoid(h)
    notify("Fast Walk " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createSlider(moveTab, "Tốc Độ", 16, 200, 16, function(v)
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
createToggle(flyTab, "Bật Fly", false, function(v)
    setFly(v)
    notify("Fly " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createSlider(flyTab, "Tốc Độ Bay", 30, 500, 100, function(v) T.flySpeed = v end, " ss")
createParagraph(flyTab, "Điều Khiển", "W = bay tới (theo camera)\nS = lùi · A/D = strafe\nSpace = lên · LeftCtrl = xuống\nNhân vật giữ thẳng đứng.")

-- NOCLIP
local ncTab = createTab("XUYÊN", "◆")
createSection(ncTab, "SMART NOCLIP")
createToggle(ncTab, "Bật Xuyên Tường", false, function(v)
    setNoclip(v)
    notify("Noclip " .. (v and "ON" or "OFF"), v and C.success or C.danger)
end)
createParagraph(ncTab, "Cách Hoạt Động", "Raycast dò sàn → đứng trên bề mặt\nAnti-void → không rơi xuống void\nFly bật → noclip chỉ tắt va chạm")

-- ESP
local espTab = createTab("ESP", "◆")
createSection(espTab, "HIỂN THỊ")
createToggle(espTab, "Player ESP", false, function(v) T.playerESP = v; if not v then clearESP("player") end end)
createToggle(espTab, "Fruit ESP", false, function(v) T.fruitESP = v; if not v then clearESP("fruit") end end)
createToggle(espTab, "Chest ESP", false, function(v) T.chestESP = v; if not v then clearESP("chest") end end)
createToggle(espTab, "Boss ESP", false, function(v) T.bossESP = v; if not v then clearESP("boss") end end)
createToggle(espTab, "Health Bar", true, function(v) T.espHealthBar = v end)
createButton(espTab, "Xóa Tất Cả ESP", function()
    for cat in pairs(ESP) do clearESP(cat) end
    notify("Đã xóa ESP", C.danger)
end, C.danger)

-- PERF
local perfTab = createTab("PERF", "◆")
createSection(perfTab, "ĐỒ HỌA")
createToggle(perfTab, "Xóa Sương Mù", false, function(v) T.noFog = v; applyFog() end)
createToggle(perfTab, "Low Graphics", false, function(v) T.lowGfx = v; applyGfx() end)
createToggle(perfTab, "Ẩn Người Khác", false, function(v) T.hideOtherPlayers = v; toggleOtherPlayers() end)
createSection(perfTab, "FPS")
createToggle(perfTab, "Mở Khóa FPS", false, function(v)
    T.fpsUnlock = v; setFps(v and T.fpsTarget or 60)
end)
createSlider(perfTab, "FPS Mục Tiêu", 30, 240, 120, function(v)
    T.fpsTarget = v; if T.fpsUnlock then setFps(v) end
end)
createToggle(perfTab, "Hiện FPS", true, function(v)
    T.showFPS = v; if fpsLabel then fpsLabel.Visible = v end
end)

-- MISC
local miscTab = createTab("KHÁC", "◆")
createSection(miscTab, "CÀI ĐẶT")
createToggle(miscTab, "Anti AFK", false, function(v) T.antiAFK = v end)
createSection(miscTab, "TELEPORT")
createDropdown(miscTab, "Chọn Player", {"(không)"}, "(không)", function(o) T.tpPlayer = o end)
createButton(miscTab, "Teleport Tới Player", function()
    if not T.tpPlayer or T.tpPlayer == "(không)" then return end
    local target = Players:FindFirstChild(T.tpPlayer)
    if target and target.Character then
        local hrp = target.Character:FindFirstChild("HumanoidRootPart")
        local myHrp = getHRP()
        if hrp and myHrp then
            myHrp.CFrame = hrp.CFrame * CFrame.new(0, 0, 3)
            notify("Đã TP tới " .. T.tpPlayer, C.success)
        end
    end
end)
createSection(miscTab, "WAYPOINT")
local wpInput = createInput(miscTab, "Tên WP", "", function(v) T._wpName = v end)
createButton(miscTab, "Lưu Vị Trí Hiện Tại", function()
    local p = getPos()
    local n = wpInput.get()
    if p and n and n ~= "" then
        T.waypoints[n] = p
        notify("Đã lưu WP: " .. n, C.success)
        print(string.format("[Ducios] WP '%s' (%.0f,%.0f,%.0f)", n, p.X, p.Y, p.Z))
    else
        notify("Cần tên + vị trí", C.danger)
    end
end)
createButton(miscTab, "Liệt Kê WP", function()
    local c = 0
    for name, p in pairs(T.waypoints) do
        c = c + 1
        print(string.format("[Ducios] WP '%s' (%.0f,%.0f,%.0f)", name, p.X, p.Y, p.Z))
    end
    if c == 0 then print("[Ducios] Chưa có WP") end
    notify("Đã in " .. c .. " WP", C.accent)
end)
createSection(miscTab, "THÔNG TIN")
createParagraph(miscTab, "Ducios v15 · Pink Vibes", "Full Blox Fruits Hub · Auto All Maps\nRightShift hoặc nút D = toggle menu\nLogo: abc07.asia")

-- ============ ANTI AFK ============
LP.Idled:Connect(function()
    if T.antiAFK then
        pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
    end
end)

-- ============ INIT ============
applyFog()
applyGfx()

print("[Ducios] v15 · Pink Vibes loaded!")
print("[Ducios] Nút D → mở menu")
print("[Ducios] Logo: " .. LOGO_URL)

--[[
    Haruki's | MM2 coin farm (NyxUI engine)
    loadstring(game:HttpGet("https://is.gd/XXXXXX"))()
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local UIS = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local function char() return plr.Character end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end

local S = {
    walkSpeed = 20, jumpPower = 50,
    noclip = true, autoNoclip = true,
    antiAfk = true, antiVoid = true, antiRagdoll = true, antiFreeze = true, antiSlow = false,
    esp = false, espPlayers = false,
    markMurderer = false, markSheriff = false, markInnocent = false, markAll = false,
    safeFarm = false, dangerRadius = 55,
    flyCoins = false, flySpeed = 80, maxDist = 600,
    theme = "Nyx", glass = true,
}

-- ============================================================
-- LOG
-- ============================================================
local UI = { Window = nil, Tabs = {} }
local LOGS, LOG_PARA, playerPara = {}, nil, nil

local function log(msg)
    local line = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(msg)
    print("[Haruki] " .. tostring(msg))
    table.insert(LOGS, 1, line)
    while #LOGS > 150 do table.remove(LOGS) end
    if LOG_PARA then pcall(function() LOG_PARA:SetDesc(table.concat(LOGS, "\n")) end) end
end

-- ============================================================
-- ROLES
-- ============================================================
local rolesSnapshot

local function toolHas(p, kws)
    local c = p.Character
    local bp = p:FindFirstChild("Backpack")
    local list = {}
    if c then table.insert(list, c) end
    if bp then table.insert(list, bp) end
    for _, cont in ipairs(list) do
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                for _, kw in ipairs(kws) do if n:find(kw) then return true end end
            end
        end
    end
    return false
end

function rolesSnapshot()
    local murderer, sheriff, any = {}, {}, false
    for _, p in ipairs(Players:GetPlayers()) do
        if toolHas(p, {"knife"}) then murderer[p] = true; any = true end
        if toolHas(p, {"gun", "revolver", "pistol"}) then sheriff[p] = true; any = true end
    end
    return murderer, sheriff, any
end

function myRole()
    if toolHas(plr, {"knife"}) then return "ASSASSINO" end
    if toolHas(plr, {"gun", "revolver", "pistol"}) then return "XERIFE" end
    return "Inocente"
end

function murdererRoots()
    local m = rolesSnapshot()
    local out = {}
    for p in pairs(m) do
        if p ~= plr then
            local c = p.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r then table.insert(out, r) end
        end
    end
    return out
end

function roleRoots(kind)
    local m, sh = rolesSnapshot()
    local tbl = (kind == "sheriff") and sh or m
    local out = {}
    for p in pairs(tbl) do
        if p ~= plr then
            local c = p.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r then out[#out + 1] = r end
        end
    end
    return out
end

function nearestDangerDist()
    local me = hrp(); if not me then return nil end
    local best
    local roots = murdererRoots()
    if myRole() == "ASSASSINO" then
        for _, r in ipairs(roleRoots("sheriff")) do roots[#roots + 1] = r end
    end
    for _, r in ipairs(roots) do
        local d = (r.Position - me.Position).Magnitude
        if not best or d < best then best = d end
    end
    return best
end

-- ============================================================
-- COINS
-- ============================================================
local function findMap()
    for _, v in ipairs(Workspace:GetChildren()) do
        if v:IsA("Model") and v.Name ~= "Lobby" then
            if v:FindFirstChild("CoinContainer") or v:FindFirstChild("Coin_Container") then return v end
        end
    end
end

local function coinContainer()
    local m = findMap(); if not m then return nil end
    return m:FindFirstChild("CoinContainer") or m:FindFirstChild("Coin_Container")
end

local function getPos(o)
    if not o then return nil end
    if o:IsA("BasePart") then return o.Position end
    local ok, piv = pcall(function() return o:GetPivot().Position end)
    return ok and piv or nil
end

local function isCollectible(o)
    if not o or not o.Parent then return false end
    local n = o.Name:lower()
    if o:IsA("BasePart") then
        if n:find("coin", 1, true) or n:find("drop", 1, true) or n:find("pickup", 1, true)
            or n:find("cash", 1, true) or n:find("money", 1, true) then return true end
        local par = o.Parent
        for _ = 1, 3 do
            if not par then break end
            local pn = par.Name:lower()
            if pn:find("coin", 1, true) or pn:find("drop", 1, true) or pn:find("pickup", 1, true) then return true end
            par = par.Parent
        end
        local ok, has = pcall(function() return o:GetAttribute("CoinValue") ~= nil end)
        if ok and has then return true end
        return false
    end
    if o:IsA("Model") then
        return n:find("coin", 1, true) ~= nil or n:find("drop", 1, true) ~= nil or n:find("pickup", 1, true) ~= nil
    end
    return false
end

local function targetPart(o)
    if not o then return nil end
    if o:IsA("BasePart") then return o end
    local pp = o.PrimaryPart
    if pp then return pp end
    for _, d in ipairs(o:GetDescendants()) do
        if d:IsA("BasePart") then return d end
    end
    return nil
end

local function coinList()
    local out, seen = {}, {}
    local function add(o)
        if seen[o] then return end
        local part = targetPart(o)
        if not part or seen[part] then return end
        seen[o] = true
        seen[part] = true
        table.insert(out, { obj = o, part = part })
    end
    local map = findMap()
    local cont = coinContainer()
    if cont then
        pcall(function()
            for _, d in ipairs(cont:GetDescendants()) do
                if isCollectible(d) then add(d) end
            end
        end)
        if #out == 0 then
            pcall(function()
                for _, d in ipairs(map:GetDescendants()) do
                    if #out > 250 then break end
                    if isCollectible(d) then add(d) end
                end
            end)
        end
    end
    return out
end

local coinCache, coinCacheAt = {}, 0
local function collectibles(force)
    local now = os.clock()
    if not force and (now - coinCacheAt) < 0.35 then return coinCache end
    coinCache = coinList()
    coinCacheAt = now
    return coinCache
end

local function fastCoins()
    local cont = coinContainer()
    if not cont then return {} end
    if cont then
        local out = {}
        local ok = pcall(function()
            for _, d in ipairs(cont:GetDescendants()) do
                if isCollectible(d) then
                    local part = targetPart(d)
                    if part then table.insert(out, { obj = d, part = part }) end
                end
            end
        end)
        if ok and #out > 0 then return out end
    end
    return collectibles()
end

local function isFinitePos(p)
    if not p then return false end
    if p.X ~= p.X or p.Y ~= p.Y or p.Z ~= p.Z then return false end
    if math.abs(p.X) > 10000 or math.abs(p.Z) > 10000 then return false end
    if p.Y < -100 or p.Y > 5000 then return false end
    return true
end

local function safeTP(target)
    local r = hrp()
    if not r or not isFinitePos(target) then return false end
    local dist = (target - r.Position).Magnitude
    if dist > (tonumber(S.maxDist) or 600) then return false end
    local start = r.Position
    local steps = math.clamp(math.ceil(dist / 90), 1, 8)
    for i = 1, steps do
        local cur = hrp()
        if not cur then return false end
        cur.CFrame = CFrame.new(start:Lerp(target, i / steps))
        task.wait(0.02)
    end
    return true
end

-- ============================================================
-- MOVE
-- ============================================================
Move = { moving = false, speed = 80, savedCollide = {} }

function Move.Noclip(enable)
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if enable then
                if Move.savedCollide[p] == nil then Move.savedCollide[p] = p.CanCollide end
                p.CanCollide = false
            else
                if Move.savedCollide[p] ~= nil then
                    p.CanCollide = Move.savedCollide[p]
                    Move.savedCollide[p] = nil
                end
            end
        end
    end
end

function Move.Fly(enable)
    local h = hum()
    if h then h.PlatformStand = enable and true or false end
end

function Move.Stop()
    Move.moving = false
    Move.Fly(false)
end

function Move.FlyTo(target, speed, tracker)
    Move.moving = true
    Move.Fly(true)
    Move.Noclip(true)
    local spd = tonumber(speed) or Move.speed
    local started = os.clock()
    while Move.moving do
        if os.clock() - started > 12 then break end
        local r = hrp(); if not r then break end
        local goal = tracker and tracker() or target
        if not goal then break end
        local pos = goal.Position or goal
        if not pos then break end
        local dir = pos - r.Position
        local dist = dir.Magnitude
        if dist <= 3 then break end
        local dt = RunService.Heartbeat:Wait()
        r.CFrame = CFrame.new(r.Position + dir.Unit * math.min(spd * dt, dist))
    end
    Move.moving = false
end

-- ============================================================
-- FARM (coin only)
-- ============================================================
local Farm = {
    running = false,
    paused = false,
    actions = 0,
    errors = 0,
    lastAction = "-",
}

function Farm.PhysicalCoins()
    if not findMap() then return false, "lobby: esperando partida" end
    local list = collectibles()
    if #list == 0 then return false, "sem moedas" end
    local root = hrp()
    if not root then return false, "sem personagem" end
    local now = os.clock()
    Farm.skip = Farm.skip or {}
    local best, bestD
    for _, entry in ipairs(list) do
        local part = entry.part
        local inChar = false
        if part then
            local c = char()
            if c then inChar = part:IsDescendantOf(c) end
        end
        if part and part.Parent and not inChar and not (Farm.skip[part] and Farm.skip[part] > now) then
            local p = getPos(part)
            if p and isFinitePos(p) then
                local d = (p - root.Position).Magnitude
                local dy = math.abs(p.Y - root.Position.Y)
                if p.Y >= 0 and dy <= 120 and d <= (tonumber(S.maxDist) or 600) and (not bestD or d < bestD) then
                    best, bestD = entry, d
                end
            end
        end
    end
    if not best then return false, "esperando moeda" end
    local targetPos = getPos(best.part)
    if not targetPos then return false, "sem posicao" end

    pcall(function()
        local r = hrp()
        if r then r.Anchored = true end
    end)
    pcall(function()
        local h = hum()
        if h then h.PlatformStand = true end
    end)
    local spd = tonumber(S.flySpeed) or 80
    local t0 = os.clock()
    local lastPos, lastMove = nil, os.clock()
    local voided = false
    while os.clock() - t0 < 10 do
        local cur = hrp()
        if not cur or not best.obj or not best.obj.Parent then break end
        if cur.Position.Y < -20 then voided = true; break end
        local live = getPos(best.part) or targetPos
        local dir = live - cur.Position
        local d = dir.Magnitude
        if d <= 2.5 then break end
        local dt = RunService.Heartbeat:Wait()
        cur.CFrame = cur.CFrame + dir.Unit * math.min(spd * dt, d)
        if lastPos and (cur.Position - lastPos).Magnitude < 0.6 then
            if os.clock() - lastMove > 0.6 then break end
        else
            lastPos = cur.Position
            lastMove = os.clock()
        end
    end
    if voided then
        Farm.skip[best.part] = os.clock() + 8
        pcall(function()
            local cur = hrp()
            if cur and lastSafe then cur.CFrame = lastSafe + Vector3.new(0, 4, 0) end
        end)
        pcall(function()
            local r = hrp()
            if r then r.Anchored = false end
        end)
        pcall(Move.Stop)
        return false, "caiu no void"
    end
    if not best.obj or not best.obj.Parent then
        Farm.skip[best.part] = os.clock() + 5
        return false, "moeda sumiu"
    end

    for _ = 1, 2 do
        local cur = hrp(); if not cur then break end
        if not best.obj or not best.obj.Parent then return true end
        local p = getPos(best.part) or targetPos
        pcall(function() cur.CFrame = CFrame.new(p) end)
        pcall(function()
            local f = firetouchinterest
            if f then f(cur, best.part, 0); task.wait(0.02); f(cur, best.part, 1) end
        end)
        pcall(function()
            local prompt = best.part:FindFirstChildOfClass("ProximityPrompt") or best.obj:FindFirstChildOfClass("ProximityPrompt")
            if prompt then
                if fireproximityprompt then fireproximityprompt(prompt)
                else prompt:InputHoldBegin(); task.wait(0.05); prompt:InputHoldEnd() end
            end
        end)
        task.wait(0.06)
        if not best.obj.Parent then return true end
    end
    Farm.skip[best.part] = os.clock() + 2
    Farm.errors = Farm.errors + 1
    return false, "nao coletou"
end

function Farm.StartLoop()
    if Farm.running then return end
    Farm.running = true
    Farm.paused = false
    Farm.thread = task.spawn(function()
        while Farm.running do
            if Farm.paused then
                task.wait(0.2)
            elseif S.voidRescue then
                task.wait(0.1)
            else
                if S.safeFarm and nearestDangerDist and nearestDangerDist() and nearestDangerDist() < S.dangerRadius then
                    Farm.lastAction = "safe farm"
                    task.wait(0.2)
                else
                    local ok, why = Farm.PhysicalCoins()
                    if ok then
                        Farm.actions = Farm.actions + 1
                        Farm.lastAction = "coletou"
                        task.wait(0.1)
                    else
                        Farm.lastAction = why or "procurando"
                        task.wait(0.12)
                    end
                end
            end
        end
    end)
    log("auto farm iniciado")
end

function Farm.StopLoop()
    Farm.running = false
    S.farm = false
    pcall(Move.Stop)
    pcall(Move.Noclip, false)
    pcall(function()
        local r = hrp()
        if r then r.Anchored = false end
    end)
    pcall(function()
        local h = hum()
        if h then h.PlatformStand = false end
    end)
    log("auto farm parado")
end

function Farm.Status()
    local n = 0
    pcall(function() n = #collectibles() end)
    return {
        running = Farm.running,
        paused = Farm.paused,
        actions = Farm.actions,
        errors = Farm.errors,
        last = Farm.lastAction,
        coins = n,
    }
end

-- ============================================================
-- ANTI
-- ============================================================
local lastSafe, voidActive, voidCooldown = nil, false, 0
S.voidRescue = false

local function updateSafe()
    if voidActive then return end
    local r = hrp(); local h = hum()
    if r and h and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -20 then
        lastSafe = r.CFrame
    end
end

local function rescueVoid()
    if voidActive or os.clock() < voidCooldown then return end
    if Move.moving or Farm.running then return end
    local r = hrp(); if not r then return end
    local fy = lastSafe and lastSafe.Position.Y or 0
    local inVoid = (r.Position.Y < -35) or (lastSafe and r.Position.Y < fy - 300)
    if lastSafe and not isFinitePos(lastSafe.Position) then lastSafe = nil; fy = 0 end
    if not inVoid then return end

    voidActive = true
    S.voidRescue = true
    pcall(function()
        local h = hum()
        if h then h.PlatformStand = true end
    end)
    pcall(function()
        r.Anchored = true
        r.AssemblyLinearVelocity = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
    end)

    local destY = fy + 25
    if destY < 30 then destY = 60 end
    local xz
    if lastSafe then
        xz = Vector2.new(lastSafe.Position.X, lastSafe.Position.Z)
    else
        local sp = Workspace:FindFirstChildOfClass("SpawnLocation")
        if sp then xz = Vector2.new(sp.Position.X, sp.Position.Z); destY = sp.Position.Y + 12 end
    end
    if not xz then xz = Vector2.new(r.Position.X, r.Position.Z) end

    task.spawn(function()
        log("anti-void: resgatando")
        pcall(function()
            local cur = hrp()
            if cur then
                local dest = lastSafe and (lastSafe + Vector3.new(0, 4, 0)) or CFrame.new(xz.X, destY, xz.Y)
                cur.CFrame = dest
            end
        end)
        task.wait(0.25)
        pcall(function()
            local h = hum()
            if h then
                h.PlatformStand = false
                h:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end)
        pcall(function() local cur = hrp(); if cur then cur.Anchored = false end end)
        voidCooldown = os.clock() + 2
        voidActive = false
        S.voidRescue = false
        log("anti-void: safe")
    end)
end

RunService.Heartbeat:Connect(function()
    updateSafe()
    if S.antiVoid then pcall(rescueVoid) end
end)

RunService.Heartbeat:Connect(function()
    if not (S.noclip or S.autoNoclip or Farm.running) then return end
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end)

plr.CharacterAdded:Connect(function(c)
    lastSafe = nil
    task.wait(1)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end)

task.spawn(function()
    while task.wait(0.4) do
        local h = hum()
        if h then
            if S.antiRagdoll then
                local st = h:GetState()
                if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown then
                    h:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                if h.PlatformStand and not Move.moving then pcall(function() h.PlatformStand = false end) end
            end
            if S.antiFreeze and h.WalkSpeed == 0 and not Farm.running and not S.flyCoins then
                h.WalkSpeed = S.walkSpeed
            end
            if S.antiSlow and h.WalkSpeed > 0 and h.WalkSpeed < 16 then
                h.WalkSpeed = 16
            end
        end
    end
end)

local AntiAfk = { enabled = false, conn = nil }

function AntiAfk.Enable()
    if AntiAfk.enabled then return end
    AntiAfk.enabled = true
    AntiAfk.conn = plr.Idled:Connect(function()
        if not AntiAfk.enabled then return end
        pcall(function()
            VirtualUser:Button2Down(Vector2.new(0, 0), camera.CFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.new(0, 0), camera.CFrame)
        end)
    end)
end

function AntiAfk.Disable()
    AntiAfk.enabled = false
    if AntiAfk.conn then pcall(function() AntiAfk.conn:Disconnect() end) end
end

-- ============================================================
-- ESP
-- ============================================================
local espFolder = Instance.new("Folder")
espFolder.Name = "HarukiESP"
espFolder.Parent = Workspace
local espMap = {}
local espPool = {}

local function makeHL()
    local hl = Instance.new("Highlight")
    hl.FillColor = Color3.fromRGB(255, 210, 60)
    hl.FillTransparency = 0.45
    hl.OutlineColor = Color3.fromRGB(255, 240, 150)
    hl.Parent = espFolder
    return hl
end

local function releaseHL(hl)
    hl.Enabled = false
    hl.Adornee = nil
    table.insert(espPool, hl)
end

task.spawn(function()
    while task.wait(0.12) do
        if S.esp then
            local list = fastCoins()
            local alive = {}
            for _, entry in ipairs(list) do
                local part = entry.part
                if part and part.Parent then
                    alive[part] = true
                    local hl = espMap[part]
                    if not hl then
                        hl = table.remove(espPool) or makeHL()
                        hl.Enabled = true
                        hl.Adornee = part
                        espMap[part] = hl
                    end
                end
            end
            for part, hl in pairs(espMap) do
                if not alive[part] or not part.Parent then
                    releaseHL(hl)
                    espMap[part] = nil
                end
            end
        elseif next(espMap) then
            for part, hl in pairs(espMap) do releaseHL(hl) end
            espMap = {}
        end
    end
end)

-- player marks + ESP
local pvMap = {}
local ROLE_COLOR = {
    ASSASSINO = Color3.fromRGB(255, 60, 60),
    XERIFE = Color3.fromRGB(60, 140, 255),
    Inocente = Color3.fromRGB(60, 220, 120),
}
local pgui = plr:WaitForChild("PlayerGui")

local function clearPv(rec)
    if rec.hl then pcall(function() rec.hl:Destroy() end) end
    if rec.bg then pcall(function() rec.bg:Destroy() end) end
end

task.spawn(function()
    while task.wait(0.5) do
        if S.markAll or S.markMurderer or S.markSheriff or S.markInnocent or S.espPlayers then
            local murderer, sheriff, any = rolesSnapshot()
            local me = hrp()
            local myPos = me and me.Position or Vector3.zero
            local seen = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= plr then
                    seen[p] = true
                    local role
                    if murderer[p] then role = "ASSASSINO"
                    elseif sheriff[p] then role = "XERIFE"
                    elseif any then role = "Inocente"
                    else role = "?" end
                    local color = ROLE_COLOR[role] or Color3.fromRGB(200, 200, 200)
                    local mark = S.markAll
                        or (S.markMurderer and role == "ASSASSINO")
                        or (S.markSheriff and role == "XERIFE")
                        or (S.markInnocent and role == "Inocente")
                    local chr = p.Character
                    local head = chr and (chr:FindFirstChild("Head") or chr:FindFirstChild("HumanoidRootPart"))
                    local root = chr and chr:FindFirstChild("HumanoidRootPart")
                    local rec = pvMap[p]
                    if (mark or S.espPlayers) and head then
                        if not rec then rec = {}; pvMap[p] = rec end
                        if mark then
                            if not rec.hl or not rec.hl.Parent then
                                rec.hl = Instance.new("Highlight")
                                rec.hl.Parent = chr
                            end
                            rec.hl.Adornee = chr
                            rec.hl.FillColor = color
                            rec.hl.FillTransparency = 0.6
                            rec.hl.OutlineColor = color
                        elseif rec.hl then
                            rec.hl:Destroy(); rec.hl = nil
                        end
                        if S.espPlayers then
                            if not rec.bg or not rec.bg.Parent then
                                local bg = Instance.new("BillboardGui")
                                bg.Name = "HarukiPV"
                                bg.Size = UDim2.new(0, 160, 0, 34)
                                bg.AlwaysOnTop = true
                                bg.StudsOffset = Vector3.new(0, 2.5, 0)
                                bg.Parent = pgui
                                local nameL = Instance.new("TextLabel")
                                nameL.Size = UDim2.new(1, 0, 0, 16)
                                nameL.BackgroundTransparency = 1
                                nameL.Font = Enum.Font.GothamBold
                                nameL.TextSize = 13
                                nameL.TextStrokeTransparency = 0.6
                                nameL.Parent = bg
                                local roleL = Instance.new("TextLabel")
                                roleL.Size = UDim2.new(1, 0, 0, 14)
                                roleL.Position = UDim2.new(0, 0, 0, 16)
                                roleL.BackgroundTransparency = 1
                                roleL.Font = Enum.Font.Gotham
                                roleL.TextSize = 11
                                roleL.TextStrokeTransparency = 0.6
                                roleL.Parent = bg
                                rec.bg, rec.nameL, rec.roleL = bg, nameL, roleL
                            end
                            rec.bg.Adornee = head
                            local dist = root and math.floor((root.Position - myPos).Magnitude) or 0
                            rec.nameL.Text = p.Name .. "  [" .. dist .. "m]"
                            rec.roleL.Text = role
                            rec.nameL.TextColor3 = color
                            rec.roleL.TextColor3 = color
                        elseif rec.bg then
                            rec.bg:Destroy(); rec.bg = nil; rec.nameL = nil; rec.roleL = nil
                        end
                    elseif rec then
                        clearPv(rec)
                        pvMap[p] = nil
                    end
                end
            end
            for p, rec in pairs(pvMap) do
                if not seen[p] then clearPv(rec); pvMap[p] = nil end
            end
        elseif next(pvMap) then
            for p, rec in pairs(pvMap) do clearPv(rec); pvMap[p] = nil end
        end
    end
end)

function diagnoseCoins()
    log("== diagnostico moedas ==")
    local map = findMap()
    log("map: " .. (map and map.Name or "nil"))
    local cont = coinContainer()
    log("container: " .. (cont and cont.Name or "nil"))
    if cont then
        local n, shown = 0, 0
        pcall(function()
            for _, d in ipairs(cont:GetDescendants()) do
                n = n + 1
                if d:IsA("BasePart") and shown < 8 then
                    shown = shown + 1
                    log("  cont: " .. d:GetFullName() .. " [" .. d.ClassName .. "]")
                end
            end
        end)
        log("desc no container: " .. n)
    end
    local found, shown = 0, 0
    pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BasePart") and d.Name:lower():find("coin", 1, true) then
                found = found + 1
                if shown < 8 then
                    shown = shown + 1
                    log("  ws: " .. d:GetFullName() .. " [" .. d.ClassName .. "]")
                end
            end
        end
    end)
    log("parts com 'coin' no ws: " .. found)
end

-- ============================================================
-- HELPERS
-- ============================================================
function serverHop()
    task.spawn(function()
        local ok = pcall(function()
            local raw = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
            local data = HttpService:JSONDecode(raw)
            for _, s in ipairs(data.data or {}) do
                if s.id ~= game.JobId and (s.playing or 0) < (s.maxPlayers or 0) then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, plr)
                    return
                end
            end
            TeleportService:Teleport(game.PlaceId, plr)
        end)
        if not ok then pcall(function() TeleportService:Teleport(game.PlaceId, plr) end) end
    end)
end

local function refreshPlayers()
    if not playerPara then return end
    local murderer, sheriff, any = rolesSnapshot()
    local lines = {}
    for _, p in ipairs(Players:GetPlayers()) do
        local role
        if murderer[p] then role = "ASSASSINO"
        elseif sheriff[p] then role = "XERIFE"
        elseif any then role = "Inocente"
        else role = "?" end
        table.insert(lines, p.Name .. ((p == plr) and " (voce)" or "") .. "  ->  " .. role)
    end
    pcall(function() playerPara:SetDesc(table.concat(lines, "\n")) end)
end

task.spawn(function()
    while task.wait(2) do pcall(refreshPlayers) end
end)

-- ============================================================
-- UI
-- ============================================================
local UI_LAYOUT = "side"
local LIB_URL = "https://cdn.jsdelivr.net/gh/whesleydev/nyx-ui@3c3fecef9b0f7daeda08d3fd2a60e867a90c6fc4/nyxui.lua"

local function loadLib()
    local lib
    for _, u in ipairs({ LIB_URL, "https://raw.githubusercontent.com/whesleydev/nyx-ui/main/nyxui.lua" }) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and res then lib = res; break end
    end
    assert(lib, "NyxUI nao carregou")
    return lib
end

local function updateFarmStatus()
    local st = Farm.Status()
    local txt = string.format(
        "%s | coins no mapa: %d\nacoes: %d | last: %s",
        st.running and "LIGADO" or "parado", st.coins, st.actions, st.last
    )
    if UI.farmStatus then pcall(function() UI.farmStatus:SetDesc(txt) end) end
    if UI.Window then pcall(function() UI.Window:SetStatus(st.running and "farm: on" or "idle", st.running) end) end
end

local function buildUI(layout)
    layout = layout or UI_LAYOUT
    UI_LAYOUT = layout
    local Lib = loadLib()
    local W = Lib:Window({
        Title = "Haruki's",
        Subtitle = "mm2 farm",
        Theme = S.theme,
        Layout = layout,
    })
    UI.Window = W

    local T = {}
    T.Farm = W:AddTab({ Title = "Farm", Icon = "farm" })
    T.Player = W:AddTab({ Title = "Player", Icon = "player" })
    T.ESP = W:AddTab({ Title = "ESP", Icon = "esp" })
    T.Anti = W:AddTab({ Title = "Anti", Icon = "anti" })
    T.Mov = W:AddTab({ Title = "Mov", Icon = "move" })
    T.Misc = W:AddTab({ Title = "Misc", Icon = "misc" })
    T.Config = W:AddTab({ Title = "Config", Icon = "config" })
    T.Log = W:AddTab({ Title = "Log", Icon = "logs" })

    -- FARM
    local fs = T.Farm:AddSection("Auto Farm")
    UI.farmStatus = fs:AddParagraph({ Title = "Status", Content = "-" })
    fs:AddToggle("master", { Title = "Start / Stop Auto Farm", Desc = "voa ate a moeda, encosta e coleta", Default = false }):OnChanged(function(v)
        S.farm = v
        if v then Farm.StartLoop() else Farm.StopLoop() end
        updateFarmStatus()
    end)

    -- PLAYER
    local ps = T.Player:AddSection("Jogadores")
    playerPara = ps:AddParagraph({ Title = "Lista", Content = "..." })
    local pb = T.Player:AddSection("Acoes")
    pb:AddButton({ Title = "Atualizar lista", Callback = function() refreshPlayers() end })
    pb:AddButton({ Title = "Reset (morrer)", Callback = function() local h = hum(); if h then h.Health = 0 end end })
    pb:AddButton({ Title = "Rejoin", Callback = function() pcall(function() TeleportService:Teleport(game.PlaceId, plr) end) end })
    pb:AddButton({ Title = "Trocar de servidor", Callback = function() serverHop() end })

    -- ESP
    local e1 = T.ESP:AddSection("Moedas")
    e1:AddToggle("espCoin", { Title = "ESP Coin", Default = false }):OnChanged(function(v)
        S.esp = v
        if v then
            local n = #collectibles(true)
            log("ESP coin on: " .. n .. " moedas encontradas")
        end
    end)

    local e2 = T.ESP:AddSection("Players")
    e2:AddToggle("espPlayers", { Title = "ESP Players (nome + papel + distancia)", Default = false }):OnChanged(function(v) S.espPlayers = v end)

    local e3 = T.ESP:AddSection("Marcas de papel")
    e3:AddToggle("markMurderer", { Title = "Marcar Assassino", Default = false }):OnChanged(function(v) S.markMurderer = v end)
    e3:AddToggle("markSheriff", { Title = "Marcar Xerife", Default = false }):OnChanged(function(v) S.markSheriff = v end)
    e3:AddToggle("markInnocent", { Title = "Marcar Inocentes", Default = false }):OnChanged(function(v) S.markInnocent = v end)
    e3:AddToggle("markAll", { Title = "Marcar todos", Default = false }):OnChanged(function(v) S.markAll = v end)

    -- ANTI
    local as = T.Anti:AddSection("Protecao")
    as:AddToggle("antiAfk", { Title = "Anti-AFK", Default = true }):OnChanged(function(v)
        S.antiAfk = v
        if v then AntiAfk.Enable() else AntiAfk.Disable() end
    end)
    as:AddToggle("antiVoid", { Title = "Anti-Void", Default = true }):OnChanged(function(v) S.antiVoid = v end)
    as:AddToggle("antiRagdoll", { Title = "Anti-Ragdoll", Default = true }):OnChanged(function(v) S.antiRagdoll = v end)
    as:AddToggle("antiFreeze", { Title = "Anti-Freeze", Default = true }):OnChanged(function(v) S.antiFreeze = v end)
    as:AddToggle("antiSlow", { Title = "Anti-Slow", Default = false }):OnChanged(function(v) S.antiSlow = v end)

    -- MOV
    local ms = T.Mov:AddSection("Movimento")
    ms:AddInput("ws", { Title = "WalkSpeed", Default = tostring(S.walkSpeed) }):OnChanged(function(v)
        local n = tonumber(v); if n then S.walkSpeed = n; local h = hum(); if h then h.WalkSpeed = n end end
    end)
    ms:AddInput("jp", { Title = "JumpPower", Default = tostring(S.jumpPower) }):OnChanged(function(v)
        local n = tonumber(v); if n then S.jumpPower = n; local h = hum(); if h then h.JumpPower = n end end
    end)
    ms:AddInput("flySpeed", { Title = "Velocidade de voo", Default = tostring(S.flySpeed) }):OnChanged(function(v)
        local n = tonumber(v); if n then S.flySpeed = n end
    end)
    ms:AddToggle("noclip", { Title = "Noclip", Default = true }):OnChanged(function(v) S.noclip = v end)
    ms:AddToggle("flyCoins", { Title = "Voo automatico (sem coletar)", Default = false }):OnChanged(function(v)
        S.flyCoins = v
        if v then
            task.spawn(function()
                while S.flyCoins do
                    local entry = coinList()[1]
                    if entry then Move.FlyTo(getPos(entry.part), S.flySpeed, function()
                        if entry.obj and entry.obj.Parent then return getPos(entry.part) end
                        return nil
                    end) end
                    task.wait(0.2)
                end
            end)
        end
    end)

    -- MISC
    local md = T.Misc:AddSection("Debug")
    md:AddButton({ Title = "Diagnosticar moedas", Callback = function() diagnoseCoins() end })
    local mc = T.Misc:AddSection("Farm")
    mc:AddToggle("safeFarm", { Title = "Safe farm (nao coleta se assassino perto)", Default = false }):OnChanged(function(v) S.safeFarm = v end)
    mc:AddInput("danger", { Title = "Raio de perigo", Default = tostring(S.dangerRadius) }):OnChanged(function(v)
        local n = tonumber(v); if n then S.dangerRadius = n end
    end)

    -- CONFIG
    local c1 = T.Config:AddSection("Aparencia")
    c1:AddDropdown("theme", { Title = "Tema", Values = Lib.Themes, Default = S.theme }):OnChanged(function(v)
        S.theme = v
        pcall(function() UI.Window:SetTheme(v) end)
    end)
    c1:AddToggle("glass", { Title = "Vidro (transparencia)", Default = true }):OnChanged(function(v)
        S.glass = v
        pcall(function() UI.Window:SetGlass(v) end)
    end)
    c1:AddInput("uiScale", { Title = "Escala da UI (%)", Default = "100", Placeholder = "100" }):OnChanged(function(v)
        local n = tonumber(v)
        if n then pcall(function() UI.Window:SetScale(n / 100) end) end
    end)

    local c2 = T.Config:AddSection("Janela")
    c2:AddToggle("topTabs", { Title = "Abas no topo", Default = (UI_LAYOUT == "top") }):OnChanged(function(v)
        local target = v and "top" or "side"
        if target == UI_LAYOUT then return end
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        task.defer(function() pcall(buildUI, target) end)
    end)
    c2:AddButton({ Title = "Esconder UI", Callback = function() pcall(function() UI.Window:SetVisible(false) end) end })
    c2:AddButton({ Title = "Mostrar UI", Callback = function() pcall(function() UI.Window:SetVisible(true) end) end })
    c2:AddButton({ Title = "Centralizar janela", Callback = function() pcall(function() UI.Window:Center() end) end })
    c2:AddButton({ Title = "Reabrir UI (rebuild)", Callback = function()
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        task.defer(function() pcall(buildUI, UI_LAYOUT) end)
    end })
    c2:AddButton({ Title = "Destruir UI", Callback = function()
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        if floatyGui then floatyGui.Enabled = true end
    end })

    local c3 = T.Config:AddSection("Farm")
    c3:AddInput("maxDist", { Title = "Alcance maximo (studs)", Default = tostring(S.maxDist), Placeholder = "600" }):OnChanged(function(v)
        local n = tonumber(v)
        if n then S.maxDist = n end
    end)
    c3:AddButton({ Title = "Parar farm", Callback = function() Farm.StopLoop() end })

    local c4 = T.Config:AddSection("Sistema")
    c4:AddButton({ Title = "Diagnosticar moedas", Callback = function() diagnoseCoins() end })
    c4:AddButton({ Title = "Limpar Log", Callback = function()
        LOGS = {}
        if LOG_PARA then LOG_PARA:SetDesc("") end
    end })

    -- LOG
    LOG_PARA = T.Log:AddSection("Eventos"):AddParagraph({ Title = "Log", Content = table.concat(LOGS, "\n") })
    T.Log:AddSection("Acoes"):AddButton({ Title = "Clear", Callback = function()
        LOGS = {}
        if LOG_PARA then LOG_PARA:SetDesc("") end
    end })

    updateFarmStatus()
    task.defer(function() pcall(refreshPlayers) end)
end

-- floating button
local floatyGui = nil
local function makeFloating()
    local pg = plr:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "HarukiFloat"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 998
    sg.Parent = pg
    floatyGui = sg
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 46, 0, 46)
    btn.Position = UDim2.new(0, 18, 0.5, -23)
    btn.BackgroundColor3 = Color3.fromRGB(26, 16, 42)
    btn.Text = "H"
    btn.TextColor3 = Color3.fromRGB(168, 85, 247)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 20
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Draggable = true
    btn.Parent = sg
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = btn
    btn.MouseButton1Click:Connect(function()
        if UI.Window then UI.Window:SetVisible(not UI.Window:IsVisible()) end
    end)
end

-- ============================================================
-- BOOT
-- ============================================================
AntiAfk.Enable()
makeFloating()

local okUI, errUI = pcall(buildUI)
if okUI then
    log("UI ok")
else
    log("UI erro: " .. tostring(errUI))
end

task.spawn(function()
    while task.wait(1) do
        pcall(updateFarmStatus)
    end
end)

log("Haruki coin farm pronto")

--[[
    Haruki's | MM2 Farm  (NyxUI engine, single file)
    layers: Discover / Net / Farm / UI
    loadstring(game:HttpGet("https://is.gd/XXXXXX"))()
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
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
    antiAfk = true, antiVoid = true, antiKick = true, antiRagdoll = true, antiFreeze = true,
    esp = false, espPlayers = false,
    markMurderer = false, markSheriff = false, markInnocent = false, markAll = false,
    safeFarm = true, dangerRadius = 55, hiding = false,
    underFarm = false, underDepth = 14,
    flyCoins = false, flySpeed = 80, delay = 0.05, range = 250, collectRadius = 22,
    farm = false, roundActive = false, roundMiss = 0,
    savePoint = nil, saveCooldown = 0, threatLast = nil, threatStrikes = 0,
    method = "Fly", theme = "Nyx", glass = true,
    antiSlow = false, voidCheck = true, smoothTp = true, smoothFrames = 4,
    jitter = true, jitterPct = 25, randOrder = true,
    microPause = true, microMin = 20, microMax = 40,
    sessionCooldown = true, sessionMinutes = 10,
    inputPause = true, shadowDetect = true, rateDetect = true,
    hookMode = "Instance", autoReconnect = false, autoResume = false,
    killSwitch = true, quickToggle = true, saveState = true,
    parentCore = true, randomName = true,
    killKey = "K", uiKey = "RightShift",
}

local function jitterWait(base)
    base = tonumber(base) or 0.1
    if not S.jitter then return base end
    local pct = (tonumber(S.jitterPct) or 25) / 100
    return base * (1 + (math.random() * 2 - 1) * pct)
end

function tpSmooth(pos)
    local r = hrp(); if not r or not pos then return end
    local frames = S.smoothTp and (tonumber(S.smoothFrames) or 4) or 1
    if frames <= 1 then
        pcall(function() r.CFrame = CFrame.new(pos) end)
        return
    end
    local start = r.CFrame
    local target = CFrame.new(pos)
    for i = 1, frames do
        local cur = hrp(); if not cur then return end
        cur.CFrame = start:Lerp(target, i / frames)
        RunService.Heartbeat:Wait()
    end
end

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
-- LOG
-- ============================================================
local UI = { Window = nil, Tabs = {} }
local LOGS = {}
local LOG_MAX = 200
local LOG_PARA, STATUS_PARA

local function log(msg)
    local line = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(msg)
    print("[Nyx] " .. tostring(msg))
    table.insert(LOGS, 1, line)
    while #LOGS > LOG_MAX do table.remove(LOGS) end
    if LOG_PARA then pcall(function() LOG_PARA:SetDesc(table.concat(LOGS, "\n")) end) end
end

local function notify(title, content)
    if UI and UI.Window then pcall(function() UI.Window:Notify({ Title = title, Content = content }) end) end
end

-- ============================================================
-- STORAGE (executor filesystem, in-memory fallback)
-- ============================================================
local STORE_FILE = "nyx_mm2_state.json"
local Store = { data = {} }

local function hasFs()
    return type(writefile) == "function" and type(readfile) == "function"
end

function Store.Load()
    if not hasFs() then return Store.data end
    local ok, txt = pcall(function()
        if isfile and not isfile(STORE_FILE) then return nil end
        return readfile(STORE_FILE)
    end)
    if ok and txt and txt ~= "" then
        local ok2, data = pcall(function() return HttpService:JSONDecode(txt) end)
        if ok2 and type(data) == "table" then Store.data = data end
    end
    return Store.data
end

function Store.Save()
    if not hasFs() then return false end
    local ok = pcall(function() writefile(STORE_FILE, HttpService:JSONEncode(Store.data)) end)
    return ok
end

function Store.Get(k, default) local v = Store.data[k]; if v == nil then return default end return v end
function Store.Set(k, v) Store.data[k] = v; Store.Save() end
function Store.Reset() Store.data = {}; Store.Save() end

Store.Load()

local ANTI_KEYS = {
    "antiAfk","jitter","randOrder","microPause","sessionCooldown","inputPause",
    "antiRagdoll","antiFreeze","antiVoid","voidCheck","smoothTp","antiSlow",
    "shadowDetect","rateDetect","autoReconnect","autoResume",
    "killSwitch","saveState","quickToggle","parentCore","randomName",
    "antiKick","safeFarm","esp","espPlayers","noclip",
}

local function saveAnti()
    local cfg = {}
    for _, k in ipairs(ANTI_KEYS) do cfg[k] = S[k] end
    cfg.hookMode = S.hookMode
    cfg.killKey = S.killKey
    cfg.uiKey = S.uiKey
    Store.data.anti_config = cfg
    Store.Save()
end

do
    local cfg = Store.Get("anti_config", nil)
    if type(cfg) == "table" then
        for k, v in pairs(cfg) do if S[k] ~= nil then S[k] = v end end
    end
end

local function setClipboard(txt)
    if type(setclipboard) == "function" then pcall(setclipboard, txt); return true end
    return false
end

local function exportFile(name, txt)
    if not hasFs() then return nil end
    local ok = pcall(function() writefile(name, txt) end)
    return ok and name or nil
end

-- ============================================================
-- LAYER 1: DISCOVER
-- ============================================================
local Discover = {
    remotes = {},
    modules = {},
    state = { leaderstats = {}, attributes = {}, currency = {}, workspace = {} },
    scanned = false,
}

local COMBAT_WORDS = {"kill", "attack", "hit", "damage", "shot", "knife", "gun", "role", "round", "murder", "sheriff"}
local FARM_WORDS = {"coin", "collect", "pickup", "reward", "claim", "daily", "spin", "roll", "crate", "box", "open", "unbox", "buy", "purchase", "redeem", "code", "inventory", "item", "equip", "unequip", "drop", "pet", "summon", "egg", "trade", "gift", "vote", "streak", "login"}

local function containsAny(name, list)
    local low = tostring(name):lower()
    for _, w in ipairs(list) do if low:find(w, 1, true) then return true end end
    return false
end

function Discover.ClassName(inst)
    return inst.ClassName
end

function Discover.Remotes(area)
    local out = {}
    local root = area or RS
    local ok = pcall(function()
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
                local name = d.Name
                local skip = containsAny(name, COMBAT_WORDS)
                local farm = (not skip) and containsAny(name, FARM_WORDS)
                table.insert(out, {
                    fullName = d:GetFullName(),
                    className = d.ClassName,
                    name = name,
                    parent = d.Parent and d.Parent.Name or "",
                    farmRelevant = farm,
                    skip = skip,
                    instance = d,
                })
            end
        end
    end)
    table.sort(out, function(a, b)
        if a.farmRelevant ~= b.farmRelevant then return a.farmRelevant end
        return a.fullName < b.fullName
    end)
    Discover.remotes = out
    return out
end

function Discover.Modules()
    local map = {}
    pcall(function()
        for _, d in ipairs(RS:GetDescendants()) do
            if d:IsA("ModuleScript") then
                local ok, res = pcall(require, d)
                map[d:GetFullName()] = { ok = ok, value = res, error = (not ok) and tostring(res) or nil }
            end
        end
    end)
    Discover.modules = map
    return map
end

function Discover.Leaderstats()
    local out = {}
    local ls = plr:FindFirstChild("leaderstats")
    if ls then
        for _, c in ipairs(ls:GetChildren()) do
            local val
            local ok = pcall(function() val = c.Value end)
            out[c.Name] = { className = c.ClassName, value = ok and val or nil }
        end
    end
    Discover.state.leaderstats = out
    return out
end

function Discover.Attributes()
    local out = {}
    pcall(function()
        for k, v in pairs(plr:GetAttributes()) do out[k] = v end
    end)
    Discover.state.attributes = out
    return out
end

function Discover.Workspace()
    local out = {}
    local keywords = {"drop", "coin", "pickup", "round", "map", "item"}
    for _, c in ipairs(Workspace:GetChildren()) do
        local n = c.Name:lower()
        local hit = false
        for _, k in ipairs(keywords) do if n:find(k, 1, true) then hit = true break end end
        if hit then
            local sample = {}
            local count = 0
            pcall(function()
                for _, ch in ipairs(c:GetChildren()) do
                    count = count + 1
                    if #sample < 5 then table.insert(sample, ch.ClassName) end
                end
            end)
            out[c.Name] = { className = c.ClassName, count = count, sample = sample }
        end
    end
    Discover.state.workspace = out
    return out
end

local CURRENCY_WORDS = {"coin", "cash", "gem", "token", "xp", "level", "win", "streak"}

function Discover.CurrencyPaths()
    local out = {}
    local ls = Discover.Leaderstats()
    for k, v in pairs(ls) do
        if type(v.value) == "number" then
            local low = k:lower()
            if containsAny(low, CURRENCY_WORDS) or true then
                out[low] = { path = "leaderstats." .. k, initial = v.value, key = k }
            end
        end
    end
    local attrs = Discover.Attributes()
    for k, v in pairs(attrs) do
        if type(v) == "number" and containsAny(k, CURRENCY_WORDS) then
            out[k:lower()] = { path = "attribute." .. k, initial = v, key = k }
        end
    end
    Discover.state.currency = out
    return out
end

local function deepTables(value, depth, seen, out)
    if depth > 3 or type(value) ~= "table" or seen[value] then return end
    seen[value] = true
    table.insert(out, value)
    for _, v in pairs(value) do
        if type(v) == "table" then deepTables(v, depth + 1, seen, out) end
    end
end

function Discover.ConfigTable(keywords)
    local found = {}
    local seen = {}
    for path, mod in pairs(Discover.modules) do
        if mod.ok and type(mod.value) == "table" then
            local tables = {}
            deepTables(mod.value, 1, {}, tables)
            for _, t in ipairs(tables) do
                for k, v in pairs(t) do
                    if type(k) == "string" and containsAny(k, keywords) and type(v) == "table" then
                        table.insert(found, { path = path, key = k, value = v })
                    end
                end
            end
        end
    end
    return found
end

function Discover.CrateNames()
    local names, seen = {}, {}
    for _, hit in ipairs(Discover.ConfigTable({"crate", "box", "case", "egg", "chest"})) do
        for k, v in pairs(hit.value) do
            local label = type(k) == "string" and k or nil
            if type(v) == "table" then
                for _, f in ipairs({"Name", "name", "DisplayName", "Title"}) do
                    if type(v[f]) == "string" then label = v[f] break end
                end
            end
            if label and not seen[label] then seen[label] = true; table.insert(names, label) end
        end
    end
    table.sort(names)
    return names
end

function Discover.Items()
    local items = {}
    for _, hit in ipairs(Discover.ConfigTable({"item", "weapon", "rarity"})) do
        for k, v in pairs(hit.value) do
            if type(v) == "table" then
                table.insert(items, { id = k, data = v })
            end
        end
    end
    return items
end

function Discover.All()
    Discover.Remotes()
    Discover.Modules()
    Discover.Leaderstats()
    Discover.Attributes()
    Discover.Workspace()
    Discover.CurrencyPaths()
    Discover.scanned = true
    return true
end

-- ============================================================
-- LAYER 2: NET
-- ============================================================
local Net = {
    capturing = false,
    traffic = {},
    hooks = {},
    metaHook = nil,
    metaOld = nil,
    cache = {},
    learned = {},
    lastFire = {},
    interval = {},
    cooldown = {},
    rateLimitHits = {},
    MAX_TRAFFIC = 200,
}

local function serialize(v, maxLen)
    local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
    if not ok then ok, s = pcall(tostring, v) end
    s = tostring(s)
    if maxLen and #s > maxLen then s = s:sub(1, maxLen) .. "..." end
    return s
end

local function callerName()
    local ok, info = pcall(debug.getinfo, 3, "n")
    if ok and info and info.name then return tostring(info.name) end
    return "?"
end

function Net.Record(kind, remote, args, ret)
    local entry = {
        t = os.clock(),
        kind = kind,
        remote = (typeof(remote) == "Instance") and remote:GetFullName() or tostring(remote),
        args = args,
        caller = callerName(),
        ret = ret,
        remoteType = (typeof(remote) == "Instance") and remote.ClassName or "?",
    }
    table.insert(Net.traffic, 1, entry)
    while #Net.traffic > Net.MAX_TRAFFIC do table.remove(Net.traffic) end
    if kind == "FireServer" or kind == "InvokeServer" then
        if type(args) == "table" and #args > 0 then
            Net.learned[entry.remote] = args
        end
    end
    return entry
end

local function wrapRemote(remote, kind)
    local prop = (kind == "FireServer") and "FireServer" or "InvokeServer"
    if type(hookfunction) ~= "function" then return false end
    local original
    local ok = pcall(function() original = remote[prop] end)
    if not ok or type(original) ~= "function" then return false end
    local oldFn
    local ok2, hooked = pcall(function()
        return hookfunction(original, function(self, ...)
            local args = { ... }
            if Net.capturing then Net.Record(kind, self or remote, args) end
            return oldFn(self, ...)
        end)
    end)
    if not ok2 then return false end
    oldFn = hooked
    table.insert(Net.hooks, { remote = remote, kind = kind, original = original, hooked = hooked, prop = prop })
    return true
end

function Net.Hook(mode)
    Net.Unhook()
    Net.capturing = true
    mode = mode or S.hookMode or "Instance"
    Discover.Remotes()
    local count = 0
    if mode ~= "Global" then
    for _, r in ipairs(Discover.remotes) do
        if r.instance then
            if r.className == "RemoteEvent" then
                if wrapRemote(r.instance, "FireServer") then count = count + 1 end
            elseif r.className == "RemoteFunction" then
                if wrapRemote(r.instance, "InvokeServer") then count = count + 1 end
            end
        end
    end
    end
    if (mode == "Global" or count == 0) and type(hookmetamethod) == "function" then
        local ok = pcall(function()
            local old
            old = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if Net.capturing and (method == "FireServer" or method == "InvokeServer") then
                    Net.Record(method, self, { ... })
                end
                return old(self, ...)
            end)
            Net.metaHook = old
            Net.metaOld = true
        end)
        if ok then count = 1; log("hook global (fallback)") end
    end
    log("captura ativa | hooks=" .. tostring(count))
    notify("Dump", "captura ativa (" .. tostring(count) .. " hooks)")
    return count
end

function Net.Unhook()
    if type(hookfunction) == "function" then
        for _, h in ipairs(Net.hooks) do
            pcall(function() hookfunction(h.hooked, h.original) end)
        end
    end
    Net.hooks = {}
    Net.metaHook = nil
    Net.capturing = false
    log("captura parada")
end

function Net.Resolve(path)
    if type(path) == "Instance" then return path end
    if Net.cache[path] and Net.cache[path].Parent then return Net.cache[path] end
    local cur = game
    for part in tostring(path):gmatch("[^%.]+") do
        if cur == game then
            cur = game:GetService(part)
                or game:FindFirstChild(part)
        else
            cur = cur and cur:FindFirstChild(part)
        end
        if not cur then return nil end
    end
    if cur then Net.cache[path] = cur end
    return cur
end

function Net.findRemote(words, exclude)
    for _, r in ipairs(Discover.remotes) do
        if not r.skip then
            local low = r.fullName:lower()
            local hit = false
            for _, w in ipairs(words) do if low:find(w, 1, true) then hit = true break end end
            if hit then
                local blocked = false
                for _, w in ipairs(exclude or {}) do if low:find(w, 1, true) then blocked = true break end end
                if not blocked then return r.fullName end
            end
        end
    end
    return nil
end

function Net.learnedArgs(path)
    local a = Net.learned[path]
    if type(a) == "table" then
        local copy = {}
        for i, v in ipairs(a) do copy[i] = v end
        return copy
    end
    return nil
end

function Net.allow(path)
    local now = os.clock()
    local cd = Net.cooldown[path]
    if cd and now < cd then return false, "cooldown" end
    local iv = Net.interval[path] or 0.08
    local last = Net.lastFire[path] or 0
    if now - last < iv then return false, "rate" end
    Net.lastFire[path] = now
    return true
end

function Net.bumpCooldown(path)
    local iv = Net.interval[path] or 0.08
    Net.interval[path] = math.min(iv * 2, 2)
    Net.cooldown[path] = os.clock() + 60
    Net.rateLimitHits[path] = (Net.rateLimitHits[path] or 0) + 1
    log("rate limit em " .. tostring(path) .. " -> interval " .. tostring(Net.interval[path]))
end

function Net.Fire(path, args)
    local remote = Net.Resolve(path)
    if not remote then return { ok = false, error = "remote_gone" } end
    if type(remote.FireServer) ~= "function" then return { ok = false, error = "not_remote_event" } end
    local allowed, why = Net.allow(path)
    if not allowed then return { ok = false, error = why } end
    local ok, err = pcall(function() remote:FireServer(unpack(args or {})) end)
    if not ok then
        log("Net.Fire falhou " .. tostring(path) .. ": " .. tostring(err))
        return { ok = false, error = tostring(err) }
    end
    return { ok = true }
end

function Net.Invoke(path, args, timeout)
    timeout = timeout or 3
    local remote = Net.Resolve(path)
    if not remote then return { ok = false, error = "remote_gone" } end
    if type(remote.InvokeServer) ~= "function" then return { ok = false, error = "not_remote_function" } end
    local allowed, why = Net.allow(path)
    if not allowed then return { ok = false, error = why } end
    local done, value = false, nil
    task.spawn(function()
        local ok, res = pcall(function() return remote:InvokeServer(unpack(args or {})) end)
        done = true
        value = ok and res or nil
    end)
    local started = os.clock()
    while not done and os.clock() - started < timeout do task.wait(0.02) end
    if not done then return { ok = false, error = "timeout" } end
    if type(value) == "string" then
        local low = value:lower()
        if low:find("too fast") or low:find("rate") or low:find("cooldown") then
            Net.bumpCooldown(path)
            return { ok = false, error = "rate_limited", value = value }
        end
    end
    return { ok = true, value = value }
end

function Net.TrafficText(limit)
    local lines = {}
    local n = 0
    for _, e in ipairs(Net.traffic) do
        n = n + 1
        if n > (limit or 30) then break end
        local args = serialize(e.args, 80)
        local time = os.date("%H:%M:%S", os.time())
        local ret = e.ret ~= nil and (" -> " .. serialize(e.ret, 60)) or ""
        table.insert(lines, time .. " " .. e.kind .. " " .. e.remote .. " args=" .. args .. ret)
    end
    if #lines == 0 then return "sem trafego capturado" end
    return table.concat(lines, "\n")
end

function Net.Export()
    local lines = {}
    for i = #Net.traffic, 1, -1 do
        table.insert(lines, serialize(Net.traffic[i]))
    end
    local path = exportFile("dump_traffic.log", table.concat(lines, "\n"))
    if path then log("traffic export -> " .. path) end
    return path
end

-- ============================================================
-- LAYER 3: FARM
-- ============================================================
local Farm = {
    running = false,
    paused = false,
    actionsDone = 0,
    errors = 0,
    lastAction = "-",
    lastResult = "-",
    broken = {},
    loopThread = nil,
    cfg = {
        coins = true,
        crates = {},
        daily = false,
        spin = false,
        equipBest = false,
        dropPickup = false,
        trade = false,
        interval = 0.1,
        maxRetries = 3,
        roundGuard = true,
        crateMaxPerSecond = 1,
        autoEquipMinutes = 0,
    },
}

function Farm.Snapshot()
    local out = {}
    local cur = Discover.CurrencyPaths()
    for k, v in pairs(cur) do
        out[k] = v.initial
    end
    return out
end

function Farm.Diff(before, after)
    local d = {}
    for k, v in pairs(after or {}) do
        local b = (before or {})[k]
        if b ~= nil and v ~= b then d[k] = { before = b, after = v, delta = v - b } end
    end
    return d
end

function Farm.ValidateState()
    return { snapshot = Farm.Snapshot(), attributes = Discover.Attributes(), round = roundActive(), traffic = #Net.traffic }
end

function Farm.WaitForDelta(key, minDelta, timeout)
    timeout = timeout or 1
    local base = Farm.Snapshot()
    local startVal = base[key]
    if startVal == nil then return false end
    local start = os.clock()
    while os.clock() - start < timeout do
        local now = Farm.Snapshot()
        if now[key] ~= nil and math.abs(now[key] - startVal) >= math.abs(minDelta or 1) then
            return true, now[key] - startVal
        end
        task.wait(0.05)
    end
    return false
end

local function firstDelta(before, timeout)
    timeout = timeout or 1
    local start = os.clock()
    while os.clock() - start < timeout do
        local now = Farm.Snapshot()
        local d = Farm.Diff(before, now)
        for k, info in pairs(d) do return true, k, info end
        task.wait(0.05)
    end
    return false
end

-- physical coin helpers (fallback when no coin remote is known)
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

local function isCoin(o)
    if not o or not o.Parent or not o:IsA("BasePart") then return false end
    local n = o.Name:lower()
    return n == "coin_server" or n:find("coin", 1, true) ~= nil
end

local function coinList()
    local out, seen = {}, {}
    local cont = coinContainer()
    if cont then
        for _, o in ipairs(cont:GetChildren()) do
            if isCoin(o) then table.insert(out, o); seen[o] = true end
        end
    end
    if #out == 0 then
        local root = findMap() or Workspace
        local ok = pcall(function()
            for _, o in ipairs(root:GetDescendants()) do
                if #out > 200 then break end
                if not seen[o] and isCoin(o) then table.insert(out, o); seen[o] = true end
            end
        end)
        if not ok then
            pcall(function()
                for _, o in ipairs(Workspace:GetChildren()) do
                    if isCoin(o) then table.insert(out, o) end
                end
            end)
        end
    end
    return out
end

local function hrp()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

function voidCheck(pos)
    if not S.voidCheck or not pos then return true end
    local m = findMap()
    if not m then return true end
    local ok, cf, size = pcall(function() return m:GetBoundingBox() end)
    if not ok or not cf or not size then return true end
    local rel = pos - cf.Position
    return math.abs(rel.X) <= size.X / 2 + 25
       and math.abs(rel.Z) <= size.Z / 2 + 25
       and pos.Y >= cf.Position.Y - size.Y / 2 - 60
end

function roundActive()
    local ok, attr = pcall(function() return game:GetAttribute("RoundActive") end)
    if ok and attr == true then return true end
    ok, attr = pcall(function() return Workspace:GetAttribute("RoundActive") end)
    if ok and attr == true then return true end
    if Workspace:FindFirstChild("Round") then return true end
    if findMap() then return true end
    return false
end

function Farm.PhysicalCoins()
    if bagFull and bagFull() then return false end
    local list = coinList()
    if #list == 0 then return false end
    local root = hrp()
    if not root then return false end
    local best, bestD
    for _, c in ipairs(list) do
        local p = getPos(c)
        if p then
            local d = (p - root.Position).Magnitude
            if not bestD or d < bestD then best, bestD = c, d end
        end
    end
    if not best then return false end
    local pos = getPos(best)
    if not pos then return false end
    if not voidCheck(pos) then return false end

    if S.method == "Walk" then
        local h = hum()
        if h then
            h:MoveTo(pos)
            local t0 = os.clock()
            while os.clock() - t0 < 0.6 do
                local r = hrp()
                if not r or not best.Parent then break end
                local bp = getPos(best) or r.Position
                if (r.Position - bp).Magnitude < 4 then break end
                task.wait(0.05)
            end
        end
    else
        Move.FlyTo(pos, S.flySpeed, function()
            if best and best.Parent then return best end
            return nil
        end)
    end

    for i = 1, 3 do
        local cur = hrp(); if not cur then break end
        pcall(function()
            local f = firetouchinterest
            if f then f(cur, best, 0); task.wait(0.03); f(cur, best, 1) end
        end)
        if best:IsA("BasePart") then
            pcall(function() cur.CFrame = CFrame.new(best.Position) end)
        end
        task.wait(0.12)
        if not best.Parent then return true end
    end
    return false
end

function Farm.CollectCoins()
    if S.safeFarm and updateDanger and updateDanger() then
        if smartSave then smartSave() end
        return false
    end
    -- physical-first: fly to coin and touch it
    if Farm.PhysicalCoins() then
        Farm.noDelta = 0
        Farm.actionsDone = Farm.actionsDone + 1
        Farm.lastAction = "coins:fly"
        Farm.lastResult = "coletada"
        return true
    end
    local path = Net.findRemote({"coin", "collect", "pickup"}, COMBAT_WORDS)
    if path and not Farm.broken[path] then
        local before = Farm.Snapshot()
        local args = Net.learnedArgs(path) or {}
        local res = Net.Fire(path, args)
        if res.ok then
            local ok = firstDelta(before, 0.8)
            if ok then
                Farm.noDelta = 0
                Farm.actionsDone = Farm.actionsDone + 1
                Farm.lastAction = "coins:remote"
                Farm.lastResult = "delta ok"
                return true
            end
            Farm.noDelta = (Farm.noDelta or 0) + 1
            if S.shadowDetect and Farm.noDelta >= 10 then
                Farm.shadowUntil = os.clock() + 300
                Farm.noDelta = 0
                log("shadow ban suspeito: 10 sem delta, pausa 5min")
            end
        end
        Farm.errors = Farm.errors + 1
        Farm.broken[path] = (Farm.broken[path] or 0) + 1
        if Farm.broken[path] >= 2 then log("coin remote marcado broken: " .. path) end
    end
    if Farm.PhysicalCoins() then
        Farm.actionsDone = Farm.actionsDone + 1
        Farm.lastAction = "coins:physical"
        Farm.lastResult = "coin coletada"
        return true
    end
    return false
end

function Farm.OpenCrate(name, count)
    count = math.max(1, math.min(tonumber(count) or 1, 5))
    local path = Net.findRemote({"crate", "open", "unbox", "chest", "box", "roll"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local opened, lastKey, lastDelta = 0, nil, nil
    local args = Net.learnedArgs(path) or (name and name ~= "" and { name } or {})
    for i = 1, count do
        local before = Farm.Snapshot()
        local res = Net.Fire(path, args)
        if not res.ok then
            if opened == 0 then return { ok = false, reason = res.error } end
            break
        end
        local changed, key, info = firstDelta(before, 2)
        if changed and info.delta < 0 then
            opened = opened + 1
            lastKey, lastDelta = key, info.delta
        else
            if opened == 0 then
                Farm.errors = Farm.errors + 1
                return { ok = false, reason = "no_charge" }
            end
            break
        end
        if i < count then task.wait(1) end
    end
    Farm.actionsDone = Farm.actionsDone + 1
    Farm.lastAction = "crate:" .. tostring(name) .. " x" .. tostring(opened)
    Farm.lastResult = tostring(lastKey) .. " " .. tostring(lastDelta)
    return { ok = true, opened = opened, key = lastKey, delta = lastDelta }
end

function Farm.ClaimDaily()
    local today = os.date("%Y-%m-%d")
    if Store.Get("last_daily") == today then return { ok = false, reason = "cooldown" } end
    local path = Net.findRemote({"daily", "claim", "login", "reward"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local before = Farm.Snapshot()
    local res = Net.Fire(path, Net.learnedArgs(path) or {})
    if not res.ok then return { ok = false, reason = res.error } end
    local ok, key, info = firstDelta(before, 2)
    if ok then
        Store.Set("last_daily", today)
        Farm.actionsDone = Farm.actionsDone + 1
        Farm.lastAction = "daily"
        Farm.lastResult = tostring(key) .. " " .. tostring(info.delta)
        return { ok = true }
    end
    return { ok = false, reason = "no_delta" }
end

function Farm.Spin()
    local today = os.date("%Y-%m-%d")
    if Store.Get("last_spin") == today then return { ok = false, reason = "cooldown" } end
    local path = Net.findRemote({"spin", "wheel", "roll"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local before = Farm.Snapshot()
    local res = Net.Fire(path, Net.learnedArgs(path) or {})
    if not res.ok then return { ok = false, reason = res.error } end
    local ok = firstDelta(before, 2)
    if ok then
        Store.Set("last_spin", today)
        Farm.actionsDone = Farm.actionsDone + 1
        Farm.lastAction = "spin"
        Farm.lastResult = "delta ok"
        return { ok = true }
    end
    return { ok = false, reason = "no_delta" }
end

function Farm.RedeemCode(code)
    if not code or code == "" then return { ok = false, reason = "empty" } end
    local path = Net.findRemote({"code", "redeem", "promo"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local remote = Net.Resolve(path)
    local res
    if remote and remote.ClassName == "RemoteFunction" then
        res = Net.Invoke(path, { code }, 3)
        if res.ok and type(res.value) == "string" then
            local low = res.value:lower()
            if low:find("invalid") or low:find("expired") then return { ok = false, reason = "invalid_code" } end
        end
    else
        res = Net.Fire(path, { code })
    end
    return res
end

function Farm.EquipBest()
    local path = Net.findRemote({"equip"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local items = Discover.Items()
    if #items == 0 then return { ok = false, reason = "no_items" } end
    table.sort(items, function(a, b)
        local ra = tonumber(a.data and (a.data.Rarity or a.data.rarity or a.data.Level)) or 0
        local rb = tonumber(b.data and (b.data.Rarity or b.data.rarity or b.data.Level)) or 0
        return ra > rb
    end)
    local top = items[1]
    local res = Net.Fire(path, { top.id })
    if res.ok then
        Farm.actionsDone = Farm.actionsDone + 1
        Farm.lastAction = "equip:" .. tostring(top.id)
        Farm.lastResult = "enviado"
        return { ok = true, item = top.id }
    end
    return res
end

function Farm.DropPickup()
    local path = Net.findRemote({"pickup", "drop", "collect"}, COMBAT_WORDS)
    local root = hrp()
    if not root then return false end
    local target
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") or (d:IsA("BasePart") and (d.Name:lower():find("drop") or d.Name:lower():find("pickup"))) then
            target = d
            break
        end
    end
    if not target then return false end
    local pos = getPos(target) or (target.Parent and getPos(target.Parent))
    if not pos then return false end
    Move.FlyTo(pos, S.flySpeed)
    task.wait(1 / 60)
    if path then pcall(function() Net.Fire(path, Net.learnedArgs(path) or {}) end) end
    task.wait(0.2)
    return target.Parent == nil
end

function Farm.TradePropose(targetPlayer, items)
    if not targetPlayer then return { ok = false, reason = "no_player" } end
    local last = Store.Get("last_trade", 0)
    if os.time() - last < 60 then return { ok = false, reason = "cooldown" } end
    local path = Net.findRemote({"trade"}, COMBAT_WORDS)
    if not path then return { ok = false, reason = "no_remote" } end
    local res = Net.Fire(path, { targetPlayer.Name or targetPlayer, items })
    if res.ok then Store.Set("last_trade", os.time()) end
    return res
end

local function shuffle(t)
    for i = #t, 2, -1 do
        local k = math.random(i)
        t[i], t[k] = t[k], t[i]
    end
    return t
end

function Farm.TrackRate()
    local snap = Farm.Snapshot()
    local key
    for k in pairs(snap) do if k:find("coin", 1, true) then key = k; break end end
    if not key then return end
    local v = snap[key]
    if type(v) ~= "number" then return end
    Farm.rateHist = Farm.rateHist or {}
    table.insert(Farm.rateHist, { t = os.clock(), v = v })
    local now = os.clock()
    while Farm.rateHist[1] and now - Farm.rateHist[1].t > 130 do table.remove(Farm.rateHist, 1) end
    if #Farm.rateHist < 2 then return end
    local first, last = Farm.rateHist[1], Farm.rateHist[#Farm.rateHist]
    local span = last.t - first.t
    if span < 120 then return end
    local rateOld = (last.v - first.v) / (span / 60)
    local mid = Farm.rateHist[math.max(1, math.floor(#Farm.rateHist / 2))]
    local rateNew = (last.v - mid.v) / math.max(1, (last.t - mid.t) / 60)
    if S.rateDetect and rateOld > 0 and rateNew < rateOld * 0.5 then
        if not Farm.lastRateWarn or now - Farm.lastRateWarn > 300 then
            Farm.lastRateWarn = now
            log("possivel shadow rate limit: taxa caiu >50% (aviso)")
        end
    end
end

function Farm.StartLoop(cfg)
    if Farm.running then return end
    for k, v in pairs(cfg or {}) do Farm.cfg[k] = v end
    Farm.running = true
    Farm.paused = false
    Farm.manualPause = false
    Farm.sessionStart = os.clock()
    Farm.microCount = 0
    Farm.microNext = math.random(S.microMin or 20, S.microMax or 40)
    Farm.loopThread = task.spawn(function()
        while Farm.running do
            local now = os.clock()
            if (Farm.shadowUntil or 0) > now then
                Farm.lastAction = "shadow pause"
                task.wait(5)
            elseif Farm.paused or Farm.manualPause then
                task.wait(0.2)
            elseif Farm.inputPauseUntil and Farm.inputPauseUntil > now then
                Farm.lastAction = "input pause"
                task.wait(0.2)
            elseif S.sessionCooldown and Farm.sessionStart and (now - Farm.sessionStart) > (tonumber(S.sessionMinutes) or 10) * 60 then
                Farm.lastAction = "sessao: cooldown"
                log("cooldown de sessao")
                Farm.paused = true
                local nap = math.random(30, 60)
                task.delay(nap, function()
                    Farm.sessionStart = os.clock()
                    Farm.paused = false
                end)
                task.wait(0.5)
            elseif Farm.cfg.roundGuard and roundActive() then
                Farm.lastAction = "round guard"
                task.wait(5)
            else
                local before = Farm.Snapshot()
                local actions = {}
                if Farm.cfg.coins then table.insert(actions, function() pcall(Farm.CollectCoins) end) end
                if Farm.cfg.dropPickup then table.insert(actions, function() pcall(Farm.DropPickup) end) end
                if Farm.cfg.crates and #Farm.cfg.crates > 0 then
                    table.insert(actions, function()
                        pcall(Farm.OpenCrate, Farm.cfg.crates[math.random(#Farm.cfg.crates)], 1)
                    end)
                end
                if Farm.cfg.daily then table.insert(actions, function() pcall(Farm.ClaimDaily) end) end
                if Farm.cfg.spin then table.insert(actions, function() pcall(Farm.Spin) end) end
                if Farm.cfg.equipBest then
                    local every = tonumber(Farm.cfg.autoEquipMinutes) or 0
                    local last = Store.Get("last_equip", 0)
                    if every > 0 and (os.time() - last) >= every * 60 then
                        table.insert(actions, function()
                            pcall(Farm.EquipBest)
                            Store.Set("last_equip", os.time())
                        end)
                    end
                end
                if S.randOrder then shuffle(actions) end
                for _, fn in ipairs(actions) do
                    if not Farm.running then break end
                    fn()
                    Farm.microCount = Farm.microCount + 1
                    if S.microPause and Farm.microCount >= Farm.microNext then
                        Farm.microCount = 0
                        Farm.microNext = math.random(tonumber(S.microMin) or 20, tonumber(S.microMax) or 40)
                        Farm.lastAction = "micro pause"
                        task.wait(math.random(1, 3))
                    else
                        task.wait(jitterWait(S.delay or Farm.cfg.interval))
                    end
                end
                local d = Farm.Diff(before, Farm.Snapshot())
                for k, info in pairs(d) do log("delta " .. k .. " " .. tostring(info.delta)) end
                if S.rateDetect then pcall(Farm.TrackRate) end
                task.wait(jitterWait(Farm.cfg.interval))
            end
        end
    end)
    Move.Noclip(true)
    log("farm loop iniciado")
end

function Farm.StopLoop()
    Farm.running = false
    S.farm = false
    pcall(Move.Stop)
    pcall(Move.Noclip, false)
    log("farm loop parado")
end

function Farm.Pause()
    Farm.paused = true
end

function Farm.Resume()
    Farm.paused = false
end

function Farm.Status()
    return {
        running = Farm.running,
        paused = Farm.paused,
        lastAction = Farm.lastAction,
        lastResult = Farm.lastResult,
        actionsDone = Farm.actionsDone,
        errors = Farm.errors,
        rateLimited = Net.rateLimitHits,
        traffic = #Net.traffic,
        capturing = Net.capturing,
    }
end


-- ============================================================
-- ROLES / SAFE / ESP (restored)
-- ============================================================
local rolesSnapshot

local function toolHas(p, kws)
    local c = p.Character; local bp = p:FindFirstChild("Backpack")
    local list = {}; if c then table.insert(list, c) end; if bp then table.insert(list, bp) end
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

function dangerRoots()
    local out = murdererRoots()
    if myRole() == "ASSASSINO" then
        for _, r in ipairs(roleRoots("sheriff")) do out[#out + 1] = r end
    end
    return out
end

function nearestDangerDist()
    local me = hrp(); if not me then return nil end
    local best
    for _, r in ipairs(dangerRoots()) do
        local d = (r.Position - me.Position).Magnitude
        if not best or d < best then best = d end
    end
    return best
end

local lastSafe = nil
local voidStrikes = 0

function updateSafe()
    local r = hrp(); local h = hum()
    if r and h and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -20 then lastSafe = r.CFrame end
end

function rescueVoid()
    if S.hiding then return end
    local r = hrp(); if not r then return end
    local fy = lastSafe and lastSafe.Position.Y or 0
    local margin = (Farm.running or S.flyCoins) and 55 or 12
    if r.Position.Y < fy - margin or r.Position.Y < -35 then
        voidStrikes = voidStrikes + 1
        local dest = lastSafe and (lastSafe + Vector3.new(0, 3, 0)) or nil
        if not dest then
            local sp = Workspace:FindFirstChildOfClass("SpawnLocation")
            if sp then dest = sp.CFrame + Vector3.new(0, 5, 0) end
        end
        if dest then r.CFrame = dest end
        local h = hum()
        if h then h:ChangeState(Enum.HumanoidStateType.GettingUp); h.PlatformStand = false end
    end
end

RunService.Heartbeat:Connect(function() updateSafe(); if S.antiVoid then rescueVoid() end end)

plr.CharacterAdded:Connect(function(c)
    lastSafe = nil; task.wait(1)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end)

RunService.Heartbeat:Connect(function()
    local active = S.noclip or S.autoNoclip or Farm.running or S.flyCoins
    if not active then return end
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        S.roundActive = roundActive()
        if not S.roundActive and not S.hiding then
            local h = hum()
            if h then
                if h.PlatformStand then h.PlatformStand = false end
                if h:GetState() == Enum.HumanoidStateType.Physics then
                    pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                end
                if not h.AutoRotate then h.AutoRotate = true end
            end
        end
    end
end)

function flyToPos(target, keepGoing, speed)
    local h = hum(); local r = hrp(); if not h or not r then return end
    h.PlatformStand = true
    local spd = speed or S.flySpeed
    while keepGoing() do
        local cur = hrp(); if not cur then break end
        local dir = target - cur.Position
        local dist = dir.Magnitude
        if dist < 3 then break end
        local dt = task.wait(0.02)
        cur.CFrame = cur.CFrame + dir.Unit * math.min(spd * dt, dist)
    end
    if h then h.PlatformStand = false end
end

function flyTo(part, keepGoing)
    local h = hum(); local r = hrp(); if not h or not r then return end
    h.PlatformStand = true
    while keepGoing() do
        local cur = hrp(); if not cur or not part.Parent then break end
        local dir = (getPos(part) or cur.Position) - cur.Position
        local dist = dir.Magnitude
        if dist < 3 then break end
        local dt = task.wait(0.02)
        local jitter = 0.9 + math.random() * 0.2
        cur.CFrame = cur.CFrame + dir.Unit * math.min(S.flySpeed * jitter * dt, dist)
    end
    if h then h.PlatformStand = false end
end

function walkTo(part, keepGoing)
    local h = hum(); if not h then return end
    local pos = getPos(part); if not pos then return end
    h:MoveTo(pos)
    while keepGoing() do
        local r = hrp(); if not r or not part.Parent then break end
        local p2 = getPos(part); if not p2 then break end
        if (r.Position - p2).Magnitude < 4 then break end
        task.wait(0.1)
    end
end

function saveTop()
    local me = hrp(); if not me then return end
    local px, pz = me.Position.X, me.Position.Z
    local maxY = me.Position.Y
    for _, p in ipairs(Workspace:GetDescendants()) do
        if p:IsA("BasePart") and math.abs(p.Position.X - px) < 250 and math.abs(p.Position.Z - pz) < 250 then
            if p.Position.Y > maxY then maxY = p.Position.Y end
        end
    end
    S.savePoint = Vector3.new(px, maxY + 4, pz)
    pcall(function() me.CFrame = CFrame.new(S.savePoint) end)
    log("ponto seguro salvo")
end

function smartSave()
    local me = hrp(); if not me or not S.savePoint then return false end
    local now = os.clock()
    if now < (S.saveCooldown or 0) then return false end
    local d = nearestDangerDist()
    if not d or d > S.dangerRadius then return false end
    if (me.Position - S.savePoint).Magnitude < 8 then return false end
    tpSmooth(S.savePoint)
    S.saveCooldown = now + 5
    return true
end

function updateDanger()
    local d = nearestDangerDist()
    if not d then S.threatLast = nil; S.threatStrikes = 0; return false end
    if d > S.dangerRadius * 1.3 then S.threatLast = d; S.threatStrikes = 0; return false end
    if S.threatLast and d < S.threatLast - 0.4 then
        S.threatStrikes = (S.threatStrikes or 0) + 1
    else
        S.threatStrikes = math.max(0, (S.threatStrikes or 0) - 1)
    end
    S.threatLast = d
    return (d < 14) or ((S.threatStrikes or 0) >= 3)
end

function bagFull()
    local pg = plr:FindFirstChild("PlayerGui")
    local mg = pg and mg:FindFirstChild("MainGUI")
    local g = mg and mg:FindFirstChild("Game")
    local cb = g and g:FindFirstChild("CoinBags")
    if not cb then return false end
    for _, d in ipairs(cb:GetDescendants()) do
        if d:IsA("TextLabel") and d.Name == "Coins" and d.Text == "40" then return true end
    end
    return false
end

-- coin ESP
local espFolder = Instance.new("Folder"); espFolder.Name = "NyxESP"; espFolder.Parent = Workspace
local espMap = {}
RunService.Heartbeat:Connect(function()
    if not S.esp then
        if next(espMap) then for _, hl in pairs(espMap) do pcall(function() hl:Destroy() end) end espMap = {} end
        return
    end
    for _, part in ipairs(coinList()) do
        if part.Parent and not espMap[part] then
            local hl = Instance.new("Highlight")
            hl.FillColor = Color3.fromRGB(255, 210, 60); hl.FillTransparency = 0.5
            hl.OutlineColor = Color3.fromRGB(255, 240, 150); hl.Adornee = part; hl.Parent = espFolder
            espMap[part] = hl
        end
    end
    for part, hl in pairs(espMap) do if not part.Parent then pcall(function() hl:Destroy() end); espMap[part] = nil end end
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

RunService.Heartbeat:Connect(function()
    local murderer, sheriff, any = rolesSnapshot()
    local seen = {}
    local me = hrp()
    local myPos = me and me.Position or Vector3.zero
    for _, p in ipairs(Players:GetPlayers()) do
        seen[p] = true
        if p ~= plr then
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
                        rec.hl = Instance.new("Highlight"); rec.hl.Parent = chr
                    end
                    rec.hl.Adornee = chr
                    rec.hl.FillColor = color; rec.hl.FillTransparency = 0.6; rec.hl.OutlineColor = color
                elseif rec.hl then
                    rec.hl:Destroy(); rec.hl = nil
                end
                if S.espPlayers then
                    if not rec.bg or not rec.bg.Parent then
                        local bg = Instance.new("BillboardGui")
                        bg.Name = "NyxPV"; bg.Size = UDim2.new(0, 150, 0, 34); bg.AlwaysOnTop = true
                        bg.StudsOffset = Vector3.new(0, 2.5, 0); bg.Parent = pgui
                        local nameL = Instance.new("TextLabel")
                        nameL.Size = UDim2.new(1, 0, 0, 16); nameL.BackgroundTransparency = 1
                        nameL.Font = Enum.Font.GothamBold; nameL.TextSize = 13; nameL.TextStrokeTransparency = 0.6
                        nameL.Parent = bg
                        local roleL = Instance.new("TextLabel")
                        roleL.Size = UDim2.new(1, 0, 0, 14); roleL.Position = UDim2.new(0, 0, 0, 16)
                        roleL.BackgroundTransparency = 1; roleL.Font = Enum.Font.Gotham; roleL.TextSize = 11
                        roleL.TextStrokeTransparency = 0.6; roleL.Parent = bg
                        rec.bg = bg; rec.nameL = nameL; rec.roleL = roleL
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
                clearPv(rec); pvMap[p] = nil
            end
        end
    end
    for p, rec in pairs(pvMap) do
        if not seen[p] then clearPv(rec); pvMap[p] = nil end
    end
end)

task.spawn(function()
    while task.wait(0.3) do
        local h = hum()
        if h then
            if S.antiRagdoll then
                local st = h:GetState()
                if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown then
                    h:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                pcall(function() h.PlatformStand = false end)
            end
            if S.antiFreeze and h.WalkSpeed == 0 and not S.flyCoins and not Farm.running then
                h.WalkSpeed = S.walkSpeed
            end
            if S.antiSlow and Farm.running and h.WalkSpeed > 0 and h.WalkSpeed < 16 then
                h.WalkSpeed = 16
            end
        end
    end
end)

function applyAntiKick()
    pcall(function()
        local mt = getrawmetatable(game); setreadonly(mt, false); local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if getnamecallmethod() == "Kick" and self == plr then return end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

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

-- ============================================================
-- ANTI AFK
-- ============================================================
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
    log("anti-afk on")
end

function AntiAfk.Disable()
    AntiAfk.enabled = false
    if AntiAfk.conn then pcall(function() AntiAfk.conn:Disconnect() end) end
    log("anti-afk off")
end

function AntiAfk.KeepWindowFocus()
    if type(setfpscap) == "function" then pcall(setfpscap, 30) end
end

-- ============================================================
-- UI
-- ============================================================
local LIB_URL = "https://cdn.jsdelivr.net/gh/whesleydev/nyx-ui@bff0e6d7a5f535a6c3be9a31564c678df6338615/nyxui.lua"

local function loadLib()
    local urls = {
        LIB_URL,
        "https://raw.githubusercontent.com/whesleydev/nyx-ui/main/nyxui.lua",
    }
    local lib
    for _, u in ipairs(urls) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and res then lib = res; break end
    end
    assert(lib, "NyxUI nao carregou")
    return lib
end

local function scanStatus(txt)
    if UI.scanPara then pcall(function() UI.scanPara:SetDesc(txt) end) end
end

local function updateRemotesPanel()
    local lines = {}
    for _, r in ipairs(Discover.remotes) do
        local badge = r.farmRelevant and "[Farm]" or (r.skip and "[skip]" or "[?]")
        table.insert(lines, badge .. " " .. r.fullName .. "  " .. r.className)
    end
    if #lines == 0 then lines = {"clique em Scan Remotes"} end
    if UI.remotesPara then UI.remotesPara:SetDesc(table.concat(lines, "\n")) end
end

local lastSnap = {}
local function updateCurrencyPanel()
    local cur = Discover.CurrencyPaths()
    local lines = {}
    local now = {}
    for k, v in pairs(cur) do
        now[k] = v.initial
        local prev = lastSnap[k]
        local mark = ""
        if prev ~= nil and v.initial ~= prev then
            mark = v.initial > prev and "  ↑" or "  ↓"
        end
        table.insert(lines, string.format("%s = %s%s", v.key or k, tostring(v.initial), mark))
    end
    table.sort(lines)
    lastSnap = now
    if UI.currencyPara then UI.currencyPara:SetDesc(#lines > 0 and table.concat(lines, "\n") or "sem currency") end
end

local function updateTrafficPanel()
    if UI.trafficPara then UI.trafficPara:SetDesc(Net.TrafficText(30)) end
    if UI.capturePara then
        UI.capturePara:SetDesc(Net.capturing and "● CAPTURING" or "○ idle")
    end
end

local function updateFarmStatus()
    local s = Farm.Status()
    local coinCount = 0
    pcall(function() coinCount = #coinList() end)
    local txt = string.format(
        "running=%s paused=%s | actions=%d errors=%d\ncoins no mapa=%d | last=%s (%s)\nhooks=%d traffic=%d",
        tostring(s.running), tostring(s.paused), s.actionsDone, s.errors, coinCount,
        tostring(s.lastAction), tostring(s.lastResult), #Net.hooks, s.traffic
    )
    if UI.farmStatus then pcall(function() UI.farmStatus:SetDesc(txt) end) end
    if UI.Window then pcall(function() UI.Window:SetStatus(s.running and "farm: on" or "idle", s.running) end) end
end

local function buildReport()
    local lines = {"# MM2 Farm Dump Report", "", "## Remotes (Farm-relevant)"}
    for _, r in ipairs(Discover.remotes) do
        if r.farmRelevant then table.insert(lines, "- " .. r.fullName .. " (" .. r.className .. ")") end
    end
    table.insert(lines, "")
    table.insert(lines, "## Remotes (Skipped)")
    for _, r in ipairs(Discover.remotes) do
        if r.skip then table.insert(lines, "- " .. r.fullName .. " (" .. r.className .. ")") end
    end
    table.insert(lines, "")
    table.insert(lines, "## Remotes (Other)")
    for _, r in ipairs(Discover.remotes) do
        if not r.farmRelevant and not r.skip then table.insert(lines, "- " .. r.fullName .. " (" .. r.className .. ")") end
    end
    table.insert(lines, "")
    table.insert(lines, "## Modules")
    for path, m in pairs(Discover.modules) do
        table.insert(lines, "- " .. path .. " -> " .. (m.ok and "loaded" or ("error: " .. tostring(m.error))))
    end
    table.insert(lines, "")
    table.insert(lines, "## Traffic (last 50)")
    local n = 0
    for i = #Net.traffic, 1, -1 do
        n = n + 1
        if n > 50 then break end
        table.insert(lines, serialize(Net.traffic[i]))
    end
    table.insert(lines, "")
    table.insert(lines, "## State")
    for k, v in pairs(Farm.Snapshot()) do
        table.insert(lines, k .. " = " .. tostring(v))
    end
    return table.concat(lines, "\n")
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
        local tag = (p == plr) and " (voce)" or ""
        table.insert(lines, p.Name .. tag .. "  ->  " .. role)
    end
    local txt = table.concat(lines, "\n")
    pcall(function() playerPara:SetDesc(txt) end)
    pcall(function() playerPara:SetValue(txt) end)
end

task.spawn(function()
    while task.wait(2) do
        if playerPara then pcall(refreshPlayers) end
    end
end)

local UI_LAYOUT = "side"
local DEV_MODE = Store.Get("dev", false)
local function snapshotConfig()
    local anti = {}
    for _, k in ipairs(ANTI_KEYS) do anti[k] = S[k] end
    return {
        anti = anti,
        theme = S.theme,
        glass = S.glass,
        layout = UI_LAYOUT,
        hookMode = S.hookMode,
        killKey = S.killKey,
        uiKey = S.uiKey,
        farm = {
            coins = Farm.cfg.coins, daily = Farm.cfg.daily, spin = Farm.cfg.spin,
            equipBest = Farm.cfg.equipBest, dropPickup = Farm.cfg.dropPickup,
            trade = Farm.cfg.trade, interval = Farm.cfg.interval,
            roundGuard = Farm.cfg.roundGuard, autoEquipMinutes = Farm.cfg.autoEquipMinutes,
            crates = Farm.cfg.crates,
        },
        autoStart = true,
    }
end

function applyConfig(cfg)
    if type(cfg) ~= "table" then return end
    if type(cfg.anti) == "table" then
        for k, v in pairs(cfg.anti) do if S[k] ~= nil then S[k] = v end end
    end
    if cfg.theme then S.theme = cfg.theme end
    if cfg.glass ~= nil then S.glass = cfg.glass end
    if cfg.layout then UI_LAYOUT = cfg.layout end
    if cfg.hookMode then S.hookMode = cfg.hookMode end
    if cfg.killKey then S.killKey = cfg.killKey end
    if cfg.uiKey then S.uiKey = cfg.uiKey end
    if type(cfg.farm) == "table" then
        for k, v in pairs(cfg.farm) do Farm.cfg[k] = v end
    end
end

local function buildUI(layout)
    layout = layout or UI_LAYOUT
    UI_LAYOUT = layout
    local Lib = loadLib()
    local W = Lib:Window({ Title = "Haruki's", Subtitle = "mm2 farm", Theme = S.theme, Decor = true, Layout = layout,
        Parent = S.parentCore and "CoreGui" or nil, RandomName = S.randomName })
    UI.Window = W

    Tabs = {}
    Tabs.Farm = W:AddTab({ Title = "Farm", Icon = "farm" })
    Tabs.Player = W:AddTab({ Title = "Player", Icon = "player" })
    Tabs.Anti = W:AddTab({ Title = "Anti", Icon = "anti" })
    Tabs.Mov = W:AddTab({ Title = "Mov", Icon = "move" })
    Tabs.Misc = W:AddTab({ Title = "Misc", Icon = "misc" })
    Tabs.Config = W:AddTab({ Title = "Config", Icon = "config" })
    Tabs.Log = W:AddTab({ Title = "Log", Icon = "logs" })
    if DEV_MODE then Tabs.Dump = W:AddTab({ Title = "Dump", Icon = "dump" }) end

    -- FARM
    local fs = Tabs.Farm:AddSection("Status")
    UI.farmStatus = fs:AddParagraph({ Title = "Farm", Content = "-" })

    local fa = Tabs.Farm:AddSection("Auto Farm")
    fa:AddToggle("master", { Title = "Start / Stop Auto Farm", Desc = "voa ate a moeda, coleta e valida", Default = Farm.running }):OnChanged(function(v)
        S.farm = v
        if v then Farm.StartLoop(Farm.cfg) else Farm.StopLoop() end
    end)
    fa:AddParagraph({ Title = "Modo", Content = "voo fisico + noclip | coleta por toque/remote | valida por delta" })

    -- PLAYER
    local ps = Tabs.Player:AddSection("Jogadores")
    playerPara = ps:AddParagraph({ Title = "Lista", Content = "..." })
    ps:AddToggle("markMurderer", { Title = "Marcar Assassino", Default = S.markMurderer }):OnChanged(function(v) S.markMurderer = v end)
    ps:AddToggle("markSheriff", { Title = "Marcar Xerife", Default = S.markSheriff }):OnChanged(function(v) S.markSheriff = v end)
    ps:AddToggle("markInnocent", { Title = "Marcar Inocentes", Default = S.markInnocent }):OnChanged(function(v) S.markInnocent = v end)
    ps:AddToggle("markAll", { Title = "Marcar todos", Default = S.markAll }):OnChanged(function(v) S.markAll = v end)
    ps:AddToggle("espPlayers", { Title = "ESP Players (nome + papel)", Default = S.espPlayers }):OnChanged(function(v) S.espPlayers = v end)
    local pb = Tabs.Player:AddSection("Acoes")
    pb:AddButton({ Title = "Atualizar lista", Callback = function() refreshPlayers() end })
    pb:AddButton({ Title = "Reset (morrer)", Callback = function() local h = hum(); if h then h.Health = 0 end end })
    pb:AddButton({ Title = "Rejoin", Callback = function() pcall(function() TeleportService:Teleport(game.PlaceId, plr) end) end })
    pb:AddButton({ Title = "Trocar de servidor", Callback = function() serverHop() end })

    -- ANTI
    local function persist(key, extra)
        return function(v)
            S[key] = v
            saveAnti()
            if extra then extra(v) end
        end
    end

    local a1 = Tabs.Anti:AddSection("Farm Protection")
    a1:AddToggle("antiAfk", { Title = "Anti-AFK", Desc = "VirtualUser + Idled: mantem a sessao viva", Default = S.antiAfk })
        :OnChanged(persist("antiAfk", function(v) if v then AntiAfk.Enable() else AntiAfk.Disable() end end))
    a1:AddToggle("jitter", { Title = "Jitter de intervalo", Desc = "todo wait varia +-25% (Config)", Default = S.jitter }):OnChanged(persist("jitter"))
    a1:AddToggle("randOrder", { Title = "Randomizacao de ordem", Desc = "embaralha a ordem das acoes", Default = S.randOrder }):OnChanged(persist("randOrder"))
    a1:AddToggle("microPause", { Title = "Micro-pausas", Desc = "pausa 1-3s a cada 20-40 acoes", Default = S.microPause }):OnChanged(persist("microPause"))
    a1:AddToggle("sessionCooldown", { Title = "Sessao com cooldown", Desc = "pausa 30-60s a cada 10 min", Default = S.sessionCooldown }):OnChanged(persist("sessionCooldown"))
    a1:AddToggle("inputPause", { Title = "Input Pause", Desc = "mouse/teclado real pausa 3s", Default = S.inputPause }):OnChanged(persist("inputPause"))

    local a2 = Tabs.Anti:AddSection("Movement Protection")
    a2:AddToggle("antiRagdoll", { Title = "Anti-Ragdoll", Desc = "desfaz PlatformStand/Anchored", Default = S.antiRagdoll }):OnChanged(persist("antiRagdoll"))
    a2:AddToggle("antiFreeze", { Title = "Anti-Freeze", Desc = "WalkSpeed 0 por 2s -> 16", Default = S.antiFreeze }):OnChanged(persist("antiFreeze"))
    a2:AddToggle("antiVoid", { Title = "Anti-Void", Desc = "volta pro ultimo chao seguro", Default = S.antiVoid }):OnChanged(persist("antiVoid"))
    uiVoidCheck = a2:AddToggle("voidCheck", { Title = "Anti-Void-Check no TP", Desc = "inativo em modo voo", Default = false }):OnChanged(persist("voidCheck"))
    uiVoidCheck:SetDisabled(true)
    uiSmoothTp = a2:AddToggle("smoothTp", { Title = "Teleport Suave", Desc = "inativo em modo voo", Default = false }):OnChanged(persist("smoothTp"))
    uiSmoothTp:SetDisabled(true)
    a2:AddToggle("antiSlow", { Title = "Anti-Slow", Desc = "WalkSpeed < 16 -> 16 (pode ser legitimo)", Default = S.antiSlow }):OnChanged(persist("antiSlow"))

    local a3 = Tabs.Anti:AddSection("Detection Protection")
    a3:AddToggle("roundGuard", { Title = "Round Guard", Desc = "pausa coleta durante o round", Default = Farm.cfg.roundGuard }):OnChanged(function(v)
        Farm.cfg.roundGuard = v
        Store.Set("roundGuard", v)
    end)
    a3:AddToggle("shadowDetect", { Title = "Detector de Shadow Ban", Desc = "10 chamadas sem delta -> pausa 5min", Default = S.shadowDetect }):OnChanged(persist("shadowDetect"))
    a3:AddToggle("rateDetect", { Title = "Detector de Taxa Reduzida", Desc = "avisa se coins/min cair >50%", Default = S.rateDetect }):OnChanged(persist("rateDetect"))
    a3:AddDropdown("hookMode", { Title = "Hook Mode", Values = {"Instance", "Global"}, Default = S.hookMode }):OnChanged(function(v)
        S.hookMode = v; saveAnti()
        if Net.capturing then pcall(Net.Hook, v) end
    end)
    a3:AddToggle("autoReconnect", { Title = "Auto-Reconnect", Desc = "kick/disconnect -> tenta voltar (off)", Default = S.autoReconnect }):OnChanged(persist("autoReconnect"))
    a3:AddToggle("autoResume", { Title = "Auto-Resume pos-reconnect", Desc = "volta a farmar sozinho (off)", Default = S.autoResume }):OnChanged(persist("autoResume"))

    local a4 = Tabs.Anti:AddSection("Emergency")
    a4:AddToggle("killSwitch", { Title = "Kill Switch", Desc = "tecla K para tudo", Default = S.killSwitch }):OnChanged(persist("killSwitch"))
    a4:AddInput("killKey", { Title = "Tecla do Kill Switch", Default = S.killKey, Placeholder = "K" }):OnChanged(function(v)
        S.killKey = (v ~= "" and v:upper()) or "K"; saveAnti()
    end)
    a4:AddToggle("quickToggle", { Title = "Quick-Toggle UI", Desc = "RightShift esconde/mostra", Default = S.quickToggle }):OnChanged(persist("quickToggle"))
    a4:AddInput("uiKey", { Title = "Tecla esconder UI", Default = S.uiKey, Placeholder = "RightShift" }):OnChanged(function(v)
        S.uiKey = (v ~= "" and v) or "RightShift"; saveAnti()
    end)
    a4:AddToggle("saveState", { Title = "Salvar estado ao cair", Desc = "config + ultimo estado no disco", Default = S.saveState }):OnChanged(persist("saveState"))
    a4:AddToggle("parentCore", { Title = "UI em CoreGui", Desc = "mais escondido; cai pra PlayerGui", Default = S.parentCore }):OnChanged(persist("parentCore"))
    a4:AddToggle("randomName", { Title = "Nome aleatorio da ScreenGui", Desc = "Haruki_Farm_XXXX", Default = S.randomName }):OnChanged(persist("randomName"))

    -- MOV
    local ms = Tabs.Mov:AddSection("Movimento")
    ms:AddInput("ws", { Title = "WalkSpeed", Default = tostring(S.walkSpeed), Placeholder = "20" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.walkSpeed = n; local h = hum(); if h then h.WalkSpeed = n end end
    end)
    ms:AddInput("jp", { Title = "JumpPower", Default = tostring(S.jumpPower), Placeholder = "50" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.jumpPower = n; local h = hum(); if h then h.JumpPower = n end end
    end)
    ms:AddToggle("noclip", { Title = "Noclip", Default = S.noclip }):OnChanged(function(v) S.noclip = v end)
    ms:AddToggle("flyCoins", { Title = "Fly continuo (moedas)", Default = S.flyCoins }):OnChanged(function(v)
        S.flyCoins = v
        if v then
            task.spawn(function()
                while S.flyCoins do
                    local c = coinList()[1]
                    if c then flyTo(c, function() return S.flyCoins end) end
                    task.wait(0.1)
                end
            end)
        end
    end)
    ms:AddInput("flySpeed", { Title = "Velocidade voo", Default = tostring(S.flySpeed), Placeholder = "120" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.flySpeed = n end
    end)

    -- MISC
    local mi = Tabs.Misc:AddSection("Visual")
    mi:AddToggle("espCoin", { Title = "ESP Coin", Default = S.esp }):OnChanged(function(v) S.esp = v end)
    mi:AddToggle("espPlayersMisc", { Title = "ESP Players", Default = S.espPlayers }):OnChanged(function(v) S.espPlayers = v end)
    local mc = Tabs.Misc:AddSection("Farm (ajustes)")
    mc:AddToggle("safeFarm", { Title = "Safe farm (teleporta se assassino vem)", Default = S.safeFarm }):OnChanged(function(v) S.safeFarm = v end)
    mc:AddInput("danger", { Title = "Raio de perigo", Default = tostring(S.dangerRadius), Placeholder = "55" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.dangerRadius = n end
    end)
    mc:AddInput("range", { Title = "Range de busca", Default = tostring(S.range), Placeholder = "250" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.range = n end
    end)
    mc:AddInput("collect", { Title = "Raio de coleta", Default = tostring(S.collectRadius), Placeholder = "22" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.collectRadius = n end
    end)
    mc:AddInput("delay", { Title = "Delay", Default = tostring(S.delay), Placeholder = "0.05" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.delay = n end
    end)
    mc:AddToggle("underFarm", { Title = "Farm por baixo", Default = S.underFarm }):OnChanged(function(v) S.underFarm = v end)
    mc:AddInput("underDepth", { Title = "Profundidade (por baixo)", Default = tostring(S.underDepth), Placeholder = "14" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.underDepth = n end
    end)

    -- CONFIG
    local c1b = Tabs.Config:AddSection("Timing avancado")
    c1b:AddInput("jitterPct", { Title = "Jitter (%)", Default = tostring(S.jitterPct), Placeholder = "25" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.jitterPct = n; saveAnti() end
    end)
    c1b:AddInput("microMin", { Title = "Micro-pausa min (acoes)", Default = tostring(S.microMin), Placeholder = "20" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.microMin = n; saveAnti() end
    end)
    c1b:AddInput("microMax", { Title = "Micro-pausa max (acoes)", Default = tostring(S.microMax), Placeholder = "40" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.microMax = n; saveAnti() end
    end)
    c1b:AddInput("sessionMinutes", { Title = "Sessao (min)", Default = tostring(S.sessionMinutes), Placeholder = "10" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.sessionMinutes = n; saveAnti() end
    end)
    c1b:AddInput("smoothFrames", { Title = "Frames do TP suave", Default = tostring(S.smoothFrames), Placeholder = "4" }):OnChanged(function(v)
        local n = tonumber(v); if n then S.smoothFrames = n; saveAnti() end
    end)

    local c2 = Tabs.Config:AddSection("Interface")
    c2:AddDropdown("theme", { Title = "Tema", Values = Lib.Themes, Default = S.theme }):OnChanged(function(v)
        S.theme = v; pcall(function() W:SetTheme(v) end)
    end)
    c2:AddToggle("glass", { Title = "Vidro (transparencia)", Default = S.glass }):OnChanged(function(v)
        S.glass = v; pcall(function() W:SetGlass(v) end)
    end)
    c2:AddToggle("topTabs", { Title = "Abas no topo", Default = (UI_LAYOUT == "top") }):OnChanged(function(v)
        local target = v and "top" or "side"
        if target == UI_LAYOUT then return end
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        task.defer(function() pcall(buildUI, target) end)
    end)
    c2:AddToggle("devMode", { Title = "Modo dev (aba Dump)", Default = DEV_MODE }):OnChanged(function(v)
        DEV_MODE = v; Store.Set("dev", v)
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        task.defer(function() pcall(buildUI, UI_LAYOUT) end)
    end)

    local c3 = Tabs.Config:AddSection("Dados")
    c3:AddButton({ Title = "Salvar config atual", Callback = function()
        Store.Set("cfg_saved", snapshotConfig())
        log("config salva")
    end })
    c3:AddButton({ Title = "Deletar config salva", Callback = function()
        Store.data.cfg_saved = nil
        Store.Save()
        log("config salva apagada")
    end })
    c3:AddToggle("autoLoader", { Title = "Auto Loader (aplica e liga ao entrar)", Desc = "carrega a config salva e inicia o farm", Default = (Store.Get("auto_loader", false) == true) }):OnChanged(function(v)
        Store.Set("auto_loader", v)
        log(v and "auto loader ON" or "auto loader OFF")
    end)
    c3:AddButton({ Title = "Reset LocalStorage", Callback = function() Store.Reset(); log("storage resetado") end })
    c3:AddButton({ Title = "Reset stats", Callback = function()
        Farm.actionsDone = 0; Farm.errors = 0; Farm.lastAction = "-"; Farm.lastResult = "-"
        updateFarmStatus()
    end })

    -- LOG
    LOG_PARA = Tabs.Log:AddSection("Eventos"):AddParagraph({ Title = "Log", Content = table.concat(LOGS, "\n") })
    Tabs.Log:AddSection("Acoes"):AddButton({ Title = "Clear", Callback = function()
        LOGS = {}; if LOG_PARA then LOG_PARA:SetDesc("") end
    end })
    Tabs.Log:AddSection("+"):AddButton({ Title = "Export Log", Callback = function()
        local p = exportFile("haruki_mm2_log.txt", table.concat(LOGS, "\n"))
        log(p and ("log export ok: " .. p) or "sem filesystem")
    end })

    -- DUMP (dev)
    if Tabs.Dump then
        local d1 = Tabs.Dump:AddSection("Descoberta")
        d1:AddButton({ Title = "Scan Remotes", Callback = function()
            local list = Discover.Remotes(); updateRemotesPanel(); log("scan remotes: " .. #list)
        end })
        d1:AddButton({ Title = "Scan Modules", Callback = function()
            Discover.Modules(); log("scan modules ok")
        end })
        d1:AddButton({ Title = "Scan State", Callback = function()
            Discover.Leaderstats(); Discover.Attributes(); Discover.Workspace(); Discover.CurrencyPaths()
            updateCurrencyPanel(); log("scan state ok")
        end })
        d1:AddButton({ Title = "Scan All", Callback = function()
            Discover.All(); updateRemotesPanel(); updateCurrencyPanel(); log("scan all ok")
        end })
        UI.scanPara = d1:AddParagraph({ Title = "Scan", Content = "idle" })

        local d2 = Tabs.Dump:AddSection("Remotes")
        UI.remotesPara = d2:AddParagraph({ Title = "Descobertos", Content = "clique em Scan Remotes" })

        local d3 = Tabs.Dump:AddSection("Trafego")
        d3:AddButton({ Title = "Start Capture", Callback = function() Net.Hook(); updateTrafficPanel() end })
        d3:AddButton({ Title = "Stop Capture", Callback = function() Net.Unhook(); updateTrafficPanel() end })
        d3:AddButton({ Title = "Clear", Callback = function() Net.traffic = {}; updateTrafficPanel() end })
        d3:AddButton({ Title = "Export JSON", Callback = function()
            local path = Net.Export(); log(path and ("export: " .. path) or "export falhou")
        end })
        d3:AddButton({ Title = "Copy Last", Callback = function()
            local e = Net.traffic[1]; if not e then return end
            setClipboard(e.remote .. " " .. serialize(e.args))
        end })
        UI.capturePara = d3:AddParagraph({ Title = "Status", Content = "○ idle" })
        UI.trafficPara = d3:AddParagraph({ Title = "Chamadas", Content = "sem trafego" })

        local d4 = Tabs.Dump:AddSection("Currency")
        UI.currencyPara = d4:AddParagraph({ Title = "State", Content = "clique em Scan State" })

        Tabs.Dump:AddSection("Report"):AddButton({ Title = "Copy Report", Callback = function()
            if setClipboard(buildReport()) then log("report copiado") end
        end })
    end

    updateRemotesPanel(); updateCurrencyPanel(); updateTrafficPanel(); updateFarmStatus()
    task.defer(function() refreshPlayers() end)
end

-- ============================================================
-- FLOATING BUTTON
-- ============================================================
floatyGui = nil
local function makeFloating()
    local pg = plr:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "NyxFloaty"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 998
    sg.Parent = pg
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
    floatyGui = sg
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = btn
    btn.MouseButton1Click:Connect(function()
        if UI.Window then UI.Window:SetVisible(not UI.Window:IsVisible()) end
    end)
end

-- ============================================================
-- BOOT
-- ============================================================
function KillSwitch()
    S.farm = false
    pcall(Farm.StopLoop)
    pcall(Net.Unhook)
    if UI.Window then pcall(function() UI.Window:Destroy() end); UI.Window = nil end
    if floatyGui then floatyGui.Enabled = false end
    log("KILL SWITCH ativado")
end

local function keyEnum(name)
    local ok, k = pcall(function() return Enum.KeyCode[name] end)
    return ok and k or nil
end

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if S.killSwitch and input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == keyEnum(S.killKey) then
        KillSwitch(); return
    end
    if S.quickToggle and input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode == keyEnum(S.uiKey) then
        if UI.Window then pcall(function() UI.Window:SetVisible(not UI.Window:IsVisible()) end) end
        if floatyGui then floatyGui.Enabled = not floatyGui.Enabled end
        return
    end
    if S.inputPause and Farm.running then
        Farm.inputPauseUntil = os.clock() + 3
    end
end)

plr.AncestryChanged:Connect(function(_, parent)
    if parent == nil then
        if S.saveState then
            Store.Set("was_running", Farm.running)
            Store.Set("anti_config", Store.data.anti_config)
            Store.Save()
            log("estado salvo (disconnect)")
        end
        if S.autoReconnect then
            task.delay(3, function() pcall(function() TeleportService:Teleport(game.PlaceId, plr) end) end)
        end
    end
end)

AntiAfk.Enable()
if S.antiKick then pcall(applyAntiKick) end
do
    local h = hum()
    if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end
makeFloating()

local function showError(msg)
    local pg = plr:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "NyxError"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true; sg.DisplayOrder = 1000
    sg.Parent = pg
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(320, 170); f.Position = UDim2.fromScale(0.5, 0.5); f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.BackgroundColor3 = Color3.fromRGB(20, 12, 32); f.BorderSizePixel = 0
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 12); c.Parent = f
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(240, 80, 80); st.Thickness = 1.5; st.Parent = f
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -24, 1, -50); t.Position = UDim2.fromOffset(12, 12)
    t.BackgroundTransparency = 1; t.TextColor3 = Color3.fromRGB(255, 235, 235)
    t.Font = Enum.Font.GothamMedium; t.TextSize = 12; t.TextWrapped = true; t.TextXAlignment = Enum.TextXAlignment.Left
    t.Text = "Nyx: falha na UI\n\n" .. tostring(msg) .. "\n\nTira print disso e manda."
    t.Parent = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(120, 32); b.Position = UDim2.new(0, 12, 1, -42)
    b.BackgroundColor3 = Color3.fromRGB(124, 58, 237); b.Text = "Copiar erro"; b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.BorderSizePixel = 0; b.Parent = f
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = b
    b.MouseButton1Click:Connect(function() pcall(setClipboard, tostring(msg)) end)
    f.Parent = sg
end

if Store.Get("auto_loader", false) then
    local saved = Store.Get("cfg_saved", nil)
    if type(saved) == "table" then
        applyConfig(saved)
        log("auto loader: config aplicada")
    end
end

local okUI, errUI = pcall(buildUI)
if not okUI then
    log("UI erro: " .. tostring(errUI))
    warn("[Nyx] UI erro: " .. tostring(errUI))
    pcall(showError, errUI)
else
    log("UI ok")
    if Store.Get("auto_loader", false) then
        local saved = Store.Get("cfg_saved", nil)
        if type(saved) == "table" and saved.autoStart ~= false then
            task.delay(5, function()
                if not Farm.running then S.farm = true; Farm.StartLoop(Farm.cfg) end
            end)
        end
    end
    task.defer(function()
        local okD, dbg = pcall(function() return UI.Window:Debug() end)
        if not okD then log("debug falhou: " .. tostring(dbg)); return end
        for _, d in ipairs(dbg) do
            log(string.format("tab %s vis=%s %.0fx%.0f @ %.0f,%.0f page=%s",
                d.name, tostring(d.visible), d.width, d.height, d.x, d.y, tostring(d.pageVisible)))
        end
        if #dbg < 4 then
            notify("UI", "abas " .. #dbg .. "/4")
            if UI_LAYOUT ~= "top" then
                log("UI auto: poucas abas, trocando para topo")
                if UI.Window then pcall(function() UI.Window:Destroy() end) end
                UI.Window = nil
                local ok2, err2 = pcall(buildUI, "top")
                if not ok2 then log("UI auto falhou: " .. tostring(err2)) end
            end
        end
    end)
end

if S.autoResume and Store.Get("was_running", false) then
    task.delay(5, function()
        if not Farm.running then S.farm = true; Farm.StartLoop(Farm.cfg) end
    end)
end

task.spawn(function()
    while task.wait(1) do
        if UI.Window then
            pcall(updateFarmStatus)
            pcall(updateCurrencyPanel)
            pcall(updateTrafficPanel)
        end
    end
end)

log("Haruki MM2 Farm pronto")

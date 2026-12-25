--[[
    Nyx Hub | MM2 Farm  (NyxUI, single file)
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

local plr = Players.LocalPlayer
local camera = Workspace.CurrentCamera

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

function Net.Hook()
    Net.Unhook()
    Net.capturing = true
    Discover.Remotes()
    local count = 0
    for _, r in ipairs(Discover.remotes) do
        if r.instance then
            if r.className == "RemoteEvent" then
                if wrapRemote(r.instance, "FireServer") then count = count + 1 end
            elseif r.className == "RemoteFunction" then
                if wrapRemote(r.instance, "InvokeServer") then count = count + 1 end
            end
        end
    end
    if count == 0 and type(hookmetamethod) == "function" then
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
        daily = true,
        spin = true,
        equipBest = true,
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
    if not (o.Name == "Coin_Server" or o.Name:lower():find("coin")) then return false end
    return o:FindFirstChild("CoinVisual") ~= nil or o:FindFirstChildWhichIsA("TouchTransmitter") ~= nil
end

local function coinList()
    local out = {}
    local cont = coinContainer()
    if cont then
        for _, o in ipairs(cont:GetChildren()) do if isCoin(o) then table.insert(out, o) end end
    end
    return out
end

local function hrp()
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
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

function Farm.PhysicalCoins(timeout)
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
    pcall(function() root.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) end)
    task.wait(0.08)
    pcall(function()
        local f = firetouchinterest or firetouchinterest_unsafe
        if f then f(root, best, 0); task.wait(); f(root, best, 1) end
        if best:IsA("BasePart") then best.CFrame = root.CFrame end
    end)
    task.wait(0.1)
    return best.Parent == nil
end

function Farm.CollectCoins()
    local path = Net.findRemote({"coin", "collect", "pickup"}, COMBAT_WORDS)
    if path and not Farm.broken[path] then
        local before = Farm.Snapshot()
        local args = Net.learnedArgs(path) or {}
        local res = Net.Fire(path, args)
        if res.ok then
            local ok = firstDelta(before, 0.8)
            if ok then
                Farm.actionsDone = Farm.actionsDone + 1
                Farm.lastAction = "coins:remote"
                Farm.lastResult = "delta ok"
                return true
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
    pcall(function() root.CFrame = CFrame.new(pos + Vector3.new(0, 2, 0)) end)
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

function Farm.StartLoop(cfg)
    if Farm.running then return end
    for k, v in pairs(cfg or {}) do Farm.cfg[k] = v end
    Farm.running = true
    Farm.paused = false
    Farm.loopThread = task.spawn(function()
        while Farm.running do
            if Farm.paused then task.wait(0.2) else
                if Farm.cfg.roundGuard and roundActive() then
                    Farm.lastAction = "round guard"
                    task.wait(5)
                else
                    local before = Farm.Snapshot()
                    if Farm.cfg.coins then pcall(Farm.CollectCoins) end
                    if Farm.cfg.dropPickup then pcall(Farm.DropPickup) end
                    if Farm.cfg.crates and #Farm.cfg.crates > 0 then
                        pcall(Farm.OpenCrate, Farm.cfg.crates[math.random(#Farm.cfg.crates)], 1)
                    end
                    if Farm.cfg.daily then pcall(Farm.ClaimDaily) end
                    if Farm.cfg.spin then pcall(Farm.Spin) end
                    if Farm.cfg.equipBest then
                        local every = tonumber(Farm.cfg.autoEquipMinutes) or 0
                        local last = Store.Get("last_equip", 0)
                        if every > 0 and (os.time() - last) >= every * 60 then
                            pcall(Farm.EquipBest)
                            Store.Set("last_equip", os.time())
                        end
                    end
                    local d = Farm.Diff(before, Farm.Snapshot())
                    for k, info in pairs(d) do
                        log("delta " .. k .. " " .. tostring(info.delta))
                    end
                end
                task.wait(tonumber(Farm.cfg.interval) or 0.1)
            end
        end
    end)
    log("farm loop iniciado")
end

function Farm.StopLoop()
    Farm.running = false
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
local LIB_URL = "https://cdn.jsdelivr.net/gh/whesleydev/nyx-ui@445a8091aca04d8ad460f2247eb1be196fb0a1b8/nyxui.lua"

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
    local txt = string.format(
        "running=%s paused=%s | actions=%d errors=%d\nlast=%s (%s)\nhooks=%d traffic=%d",
        tostring(s.running), tostring(s.paused), s.actionsDone, s.errors,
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

local UI_LAYOUT = "side"

local function buildUI(layout)
    layout = layout or UI_LAYOUT
    UI_LAYOUT = layout
    local Lib = loadLib()
    local W = Lib:Window({ Title = "Nyx", Version = "v9.2", Subtitle = "mm2 farm", Theme = "Nyx", Decor = false, Layout = layout })
    UI.Window = W

    local FarmTab = W:AddTab({ Title = "Farm", Icon = "farm" })
    local DumpTab = W:AddTab({ Title = "Dump", Icon = "dump" })
    local ConfigTab = W:AddTab({ Title = "Config", Icon = "config" })
    local LogTab = W:AddTab({ Title = "Log", Icon = "logs" })
    UI.Tabs = { Farm = FarmTab, Dump = DumpTab, Config = ConfigTab, Log = LogTab }

    -- FARM TAB
    local fs = FarmTab:AddSection("Status")
    UI.farmStatus = fs:AddParagraph({ Title = "Farm", Content = "-" })

    local fa = FarmTab:AddSection("Acoes")
    fa:AddToggle("master", { Title = "Start / Stop Farm", Default = false }):OnChanged(function(v)
        if v then Farm.StartLoop(Farm.cfg) else Farm.StopLoop() end
    end)
    fa:AddToggle("coins", { Title = "Coletar moedas", Default = true }):OnChanged(function(v) Farm.cfg.coins = v end)
    fa:AddToggle("daily", { Title = "Daily reward", Default = true }):OnChanged(function(v) Farm.cfg.daily = v end)
    fa:AddToggle("spin", { Title = "Spin", Default = true }):OnChanged(function(v) Farm.cfg.spin = v end)
    fa:AddToggle("equip", { Title = "Equip best", Default = true }):OnChanged(function(v) Farm.cfg.equipBest = v end)
    fa:AddToggle("drop", { Title = "Drop pickup", Default = false }):OnChanged(function(v) Farm.cfg.dropPickup = v end)
    fa:AddToggle("trade", { Title = "Trade (1/min, off por padrao)", Default = false }):OnChanged(function(v) Farm.cfg.trade = v end)

    local fc = FarmTab:AddSection("Crates")
    UI.cratesPara = fc:AddParagraph({ Title = "Crates descobertos", Content = "Scan Modules na aba Dump" })
    fc:AddButton({ Title = "Rescan modules", Callback = function()
        Discover.Modules()
        local names = Discover.CrateNames()
        if UI.cratesPara then UI.cratesPara:SetDesc(#names > 0 and table.concat(names, "\n") or "nenhum crate encontrado") end
    end })
    local crateInput = fc:AddInput("crateName", { Title = "Nome do crate", Default = "", Placeholder = "ex: Basic" })
    local crateCount = fc:AddInput("crateCount", { Title = "Quantidade (max 1/s)", Default = "1", Placeholder = "1" })
    fc:AddButton({ Title = "Abrir crate agora", Callback = function()
        local res = Farm.OpenCrate(crateInput:Get(), tonumber(crateCount:Get()) or 1)
        log("crate: " .. tostring(res.ok) .. " " .. tostring(res.reason or res.key or ""))
    end })
    fc:AddButton({ Title = "Equip Best agora", Callback = function()
        local res = Farm.EquipBest()
        log("equip: " .. tostring(res.ok) .. " " .. tostring(res.reason or res.item or ""))
    end })
    fc:AddButton({ Title = "Daily agora", Callback = function()
        local res = Farm.ClaimDaily()
        log("daily: " .. tostring(res.ok) .. " " .. tostring(res.reason or ""))
    end })
    fc:AddButton({ Title = "Spin agora", Callback = function()
        local res = Farm.Spin()
        log("spin: " .. tostring(res.ok) .. " " .. tostring(res.reason or ""))
    end })
    local codeIn = fc:AddInput("code", { Title = "Redeem code", Default = "", Placeholder = "codigo" })
    fc:AddButton({ Title = "Resgatar codigo", Callback = function()
        local res = Farm.RedeemCode(codeIn:Get())
        log("code: " .. tostring(res.ok) .. " " .. tostring(res.reason or ""))
    end })

    local ft = FarmTab:AddSection("Timing")
    ft:AddInput("interval", { Title = "Interval (ms)", Default = "100", Placeholder = "100" }):OnChanged(function(v)
        Farm.cfg.interval = (tonumber(v) or 100) / 1000
    end)
    ft:AddInput("retries", { Title = "Max retries", Default = "3", Placeholder = "3" }):OnChanged(function(v)
        Farm.cfg.maxRetries = tonumber(v) or 3
    end)
    ft:AddInput("crateRate", { Title = "Crates por segundo", Default = "1", Placeholder = "1" }):OnChanged(function(v)
        Farm.cfg.crateMaxPerSecond = math.min(tonumber(v) or 1, 1)
    end)

    -- DUMP TAB
    local d1 = DumpTab:AddSection("Descoberta")
    d1:AddButton({ Title = "Scan Remotes", Callback = function()
        scanStatus("scanning remotes...")
        local list = Discover.Remotes()
        updateRemotesPanel()
        scanStatus(#list .. " remotes")
        log("scan remotes: " .. #list)
    end })
    d1:AddButton({ Title = "Scan Modules", Callback = function()
        scanStatus("scanning modules...")
        local map = Discover.Modules()
        local okCount, errCount = 0, 0
        for _, m in pairs(map) do if m.ok then okCount = okCount + 1 else errCount = errCount + 1 end end
        scanStatus("modules ok=" .. okCount .. " erro=" .. errCount)
        log("scan modules: ok=" .. okCount .. " erro=" .. errCount)
    end })
    d1:AddButton({ Title = "Scan State", Callback = function()
        scanStatus("scanning state...")
        Discover.Leaderstats(); Discover.Attributes(); Discover.Workspace(); Discover.CurrencyPaths()
        updateCurrencyPanel()
        local cur = Discover.CurrencyPaths()
        local n = 0; for _ in pairs(cur) do n = n + 1 end
        scanStatus("state: " .. n .. " currency")
        log("scan state: " .. n .. " currency")
    end })
    d1:AddButton({ Title = "Scan All", Callback = function()
        scanStatus("scanning all...")
        Discover.All()
        updateRemotesPanel(); updateCurrencyPanel()
        scanStatus("scan completo | remotes=" .. #Discover.remotes .. " modules=" .. tostring((function() local n = 0 for _ in pairs(Discover.modules) do n = n + 1 end return n end)()))
        log("scan all ok")
    end })
    UI.scanPara = d1:AddParagraph({ Title = "Scan", Content = "idle" })

    local d2 = DumpTab:AddSection("Remotes")
    UI.remotesPara = d2:AddParagraph({ Title = "Descobertos", Content = "clique em Scan Remotes" })

    local d3 = DumpTab:AddSection("Trafego")
    d3:AddButton({ Title = "Start Capture", Callback = function()
        Net.Hook(); updateTrafficPanel()
    end })
    d3:AddButton({ Title = "Stop Capture", Callback = function()
        Net.Unhook(); updateTrafficPanel()
    end })
    d3:AddButton({ Title = "Clear", Callback = function()
        Net.traffic = {}; updateTrafficPanel()
    end })
    d3:AddButton({ Title = "Export JSON", Callback = function()
        local p = Net.Export()
        log(p and ("export ok: " .. p) or "export falhou (executor sem writefile)")
    end })
    d3:AddButton({ Title = "Copy Last", Callback = function()
        local e = Net.traffic[1]
        if not e then log("sem trafego"); return end
        local txt = e.remote .. " " .. serialize(e.args)
        if setClipboard(txt) then log("copiado: " .. txt) else log(txt) end
    end })
    UI.capturePara = d3:AddParagraph({ Title = "Status", Content = "○ idle" })
    UI.trafficPara = d3:AddParagraph({ Title = "Chamadas", Content = "sem trafego capturado" })

    local d4 = DumpTab:AddSection("Currency")
    UI.currencyPara = d4:AddParagraph({ Title = "State", Content = "clique em Scan State" })

    local d5 = DumpTab:AddSection("Report")
    d5:AddButton({ Title = "Copy Report", Callback = function()
        local txt = buildReport()
        if setClipboard(txt) then log("report copiado (" .. #txt .. " chars)") else log("clipboard indisponivel") end
    end })

    -- CONFIG TAB
    local c1 = ConfigTab:AddSection("Farm")
    c1:AddToggle("roundGuard", { Title = "Round guard (nao farma em round)", Default = true }):OnChanged(function(v)
        Farm.cfg.roundGuard = v; Store.Set("roundGuard", v)
    end)
    c1:AddToggle("autoEquip", { Title = "Auto equip best", Default = true }):OnChanged(function(v)
        Farm.cfg.equipBest = v; Store.Set("autoEquip", v)
    end)
    c1:AddInput("equipMin", { Title = "Auto equip (min)", Default = "10", Placeholder = "0 = off" }):OnChanged(function(v)
        Farm.cfg.autoEquipMinutes = tonumber(v) or 0
    end)

    local c2 = ConfigTab:AddSection("Interface")
    c2:AddToggle("topTabs", { Title = "Abas no topo (se lateral falhar)", Default = (UI_LAYOUT == "top") }):OnChanged(function(v)
        local target = v and "top" or "side"
        if target == UI_LAYOUT then return end
        if UI.Window then pcall(function() UI.Window:Destroy() end) end
        UI.Window = nil
        task.defer(function()
            local ok, err = pcall(buildUI, target)
            if not ok then log("UI erro (layout): " .. tostring(err)) end
        end)
    end)
    c2:AddDropdown("theme", { Title = "Tema", Values = Lib.Themes, Default = "Nyx" }):OnChanged(function(v)
        pcall(function() W:SetTheme(v) end)
    end)
    c2:AddToggle("glass", { Title = "Vidro (transparencia)", Default = true }):OnChanged(function(v)
        pcall(function() W:SetGlass(v) end)
    end)

    local c3 = ConfigTab:AddSection("Dados")
    c3:AddButton({ Title = "Reset LocalStorage", Callback = function()
        Store.Reset(); log("storage resetado")
    end })
    c3:AddButton({ Title = "UI self-test", Callback = function()
        local okD, dbg = pcall(function() return W:Debug() end)
        if not okD then log("debug falhou: " .. tostring(dbg)); return end
        for _, d in ipairs(dbg) do
            log(string.format("tab %s vis=%s %.0fx%.0f @ %.0f,%.0f page=%s",
                d.name, tostring(d.visible), d.width, d.height, d.x, d.y, tostring(d.pageVisible)))
        end
    end })
    c3:AddButton({ Title = "Reset stats", Callback = function()
        Farm.actionsDone = 0; Farm.errors = 0; Farm.lastAction = "-"; Farm.lastResult = "-"
        updateFarmStatus()
    end })

    -- LOG TAB
    local l1 = LogTab:AddSection("Eventos")
    LOG_PARA = l1:AddParagraph({ Title = "Log", Content = table.concat(LOGS, "\n") })
    l1:AddButton({ Title = "Clear", Callback = function()
        LOGS = {}; if LOG_PARA then LOG_PARA:SetDesc("") end
    end })
    l1:AddButton({ Title = "Export Log", Callback = function()
        local p = exportFile("nyx_mm2_log.txt", table.concat(LOGS, "\n"))
        log(p and ("log export ok: " .. p) or "sem filesystem")
    end })

    updateRemotesPanel()
    updateCurrencyPanel()
    updateTrafficPanel()
    updateFarmStatus()
end

-- ============================================================
-- FLOATING BUTTON
-- ============================================================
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
    btn.Text = "N"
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

local okUI, errUI = pcall(buildUI)
if not okUI then
    log("UI erro: " .. tostring(errUI))
    warn("[Nyx] UI erro: " .. tostring(errUI))
    pcall(showError, errUI)
else
    log("UI ok")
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

task.spawn(function()
    while task.wait(1) do
        if UI.Window then
            pcall(updateFarmStatus)
            pcall(updateCurrencyPanel)
            pcall(updateTrafficPanel)
        end
    end
end)

log("Nyx Hub MM2 Farm pronto")

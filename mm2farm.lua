--[[
    Nyx Hub | MM2 Mobile  (Fluent)
    loadstring(game:HttpGet("https://is.gd/yCxCCR"))()
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")

local plr = Players.LocalPlayer

local function char() return plr.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function log(m) print("[Nyx] " .. tostring(m)) end

-- ================= FLUENT =================
local URLs = {
    "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
    "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/main.lua",
}
local Fluent
for _, u in ipairs(URLs) do
    local ok, res = pcall(function() return loadstring(game:HttpGet(u))() end)
    if ok and res then Fluent = res; break end
end
assert(Fluent, "Fluent nao carregou - verifique conexao")

local Options = Fluent.Options
local Window = Fluent:CreateWindow({
    Title = "Nyx Hub",
    SubTitle = "mm2 - mobile",
    TabWidth = 150,
    Size = UDim2.fromOffset(520, 340),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl,
})

local Tabs = {
    Farm   = Window:AddTab({ Title = "Farm",   Icon = "sprout" }),
    Mov    = Window:AddTab({ Title = "Mov",    Icon = "move" }),
    Anti   = Window:AddTab({ Title = "Anti",   Icon = "shield" }),
    Player = Window:AddTab({ Title = "Player", Icon = "users" }),
}

Window:SelectTab(1)
log("Fluent carregado")

-- ================= STATE =================
local S = {
    farm = false,
    flyCoins = false,
    method = "Fly",
    range = 60,
    delay = 0.15,
    flySpeed = 90,
    esp = false,
    noclip = false,
    autoNoclip = true,
    walkSpeed = 20,
    jumpPower = 50,
    fullbright = false,
    antiAfk = true,
    antiVoid = true,
    antiKick = true,
    antiRagdoll = true,
    antiFreeze = true,
}

-- ================= SAFE POSITION / ANTI VOID =================
local lastSafe = nil
local function updateSafe()
    local r = hrp(); local h = hum()
    if r and h and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -20 then
        lastSafe = r.CFrame
    end
end

local function rescueVoid()
    local r = hrp()
    if not r then return end
    local floorY = lastSafe and lastSafe.Position.Y or 0
    if r.Position.Y < floorY - 35 or r.Position.Y < -40 then
        if lastSafe then
            r.CFrame = lastSafe + Vector3.new(0, 3, 0)
        else
            local sp = Workspace:FindFirstChildOfClass("SpawnLocation")
            if sp then r.CFrame = sp.CFrame + Vector3.new(0, 5, 0) end
        end
        local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end

RunService.Heartbeat:Connect(function()
    updateSafe()
    if S.antiVoid then rescueVoid() end
end)

-- respawn reset
plr.CharacterAdded:Connect(function(c)
    lastSafe = nil
    task.wait(1)
    local h = c:FindFirstChildOfClass("Humanoid")
    if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end)

-- ================= NOCLIP (100%) =================
RunService.Stepped:Connect(function()
    local active = S.noclip or (S.autoNoclip and (S.farm or S.flyCoins))
    if not active then return end
    local c = char()
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if p.CanCollide then p.CanCollide = false end
            if p.CanTouch then p.CanTouch = false end
        end
    end
end)

-- ================= MOVIMENTO REGRADO =================
-- voo em linha reta via CFrame: nao respeita parede, sem balancar pra cima/baixo
local function flyTo(part, keepGoing)
    local h = hum(); local r = hrp()
    if not h or not r then return end
    h.PlatformStand = true
    local speed = S.flySpeed
    while keepGoing() do
        local cur = hrp()
        if not cur or not part.Parent then break end
        local dir = part.Position - cur.Position
        local dist = dir.Magnitude
        if dist < 3 then break end
        local dt = task.wait(0.02)
        cur.CFrame = cur.CFrame + dir.Unit * math.min(speed * dt, dist)
    end
    if h then h.PlatformStand = false end
end

local function walkTo(part, keepGoing)
    local h = hum()
    if not h then return end
    h:MoveTo(part.Position)
    while keepGoing() do
        local r = hrp()
        if not r or not part.Parent then break end
        if (r.Position - part.Position).Magnitude < 4 then break end
        task.wait(0.1)
    end
end

-- ================= COINS =================
local function getCoins()
    local list = {}
    local r = hrp()
    if not r then return list end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            local d = (obj.Position - r.Position).Magnitude
            if d <= S.range then table.insert(list, {part = obj, dist = d}) end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end

local function nearestCoin()
    local l = getCoins()
    return l[1] and l[1].part or nil
end

local function goTo(part, keepGoing)
    if S.method == "Walk" then
        walkTo(part, keepGoing)
    else
        flyTo(part, keepGoing)
    end
end

local function farmLoop()
    while S.farm do
        local coin = nearestCoin()
        if coin then
            pcall(goTo, coin, function() return S.farm end)
            task.wait(S.delay)
        else
            task.wait(0.4)
        end
    end
end

-- ================= ESP =================
local espFolder = Instance.new("Folder")
espFolder.Name = "NyxESP"
espFolder.Parent = Workspace
local espMap = {}

RunService.Heartbeat:Connect(function()
    if not S.esp then
        if next(espMap) then
            for _, o in pairs(espMap) do o.hl:Destroy(); o.bg:Destroy() end
            espMap = {}
        end
        return
    end
    local alive = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            alive[obj] = true
            if not espMap[obj] then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255, 210, 60)
                hl.FillTransparency = 0.55
                hl.OutlineColor = Color3.fromRGB(255, 240, 150)
                hl.Adornee = obj
                hl.Parent = espFolder
                local bg = Instance.new("BillboardGui")
                bg.Size = UDim2.new(0, 60, 0, 20)
                bg.AlwaysOnTop = true
                bg.Adornee = obj
                bg.Parent = espFolder
                local tl = Instance.new("TextLabel")
                tl.Size = UDim2.new(1, 0, 1, 0)
                tl.BackgroundTransparency = 1
                tl.Text = "coin"
                tl.TextColor3 = Color3.fromRGB(255, 230, 120)
                tl.Font = Enum.Font.GothamBold
                tl.TextSize = 11
                tl.Parent = bg
                espMap[obj] = {hl = hl, bg = bg}
            end
        end
    end
    for part, o in pairs(espMap) do
        if not alive[part] or not part.Parent then
            o.hl:Destroy(); o.bg:Destroy(); espMap[part] = nil
        end
    end
end)

-- ================= ANTI AFK =================
plr.Idled:Connect(function()
    if not S.antiAfk then return end
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

-- ================= ANTI RAGDOLL / FREEZE =================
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
            if S.antiFreeze and h.WalkSpeed == 0 and not S.flyCoins and not S.farm then
                h.WalkSpeed = S.walkSpeed
            end
        end
    end
end)

-- ================= ANTI KICK =================
local function applyAntiKick()
    pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if getnamecallmethod() == "Kick" and self == plr then return end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

-- ================= FULLBRIGHT =================
local function applyFullbright(on)
    if on then
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
    else
        Lighting.Brightness = 2
        Lighting.GlobalShadows = true
    end
end

-- ================= ROLE DETECTION =================
local function toolHas(p, kws)
    local c = p.Character
    local bp = p:FindFirstChild("Backpack")
    local containers = {}
    if c then table.insert(containers, c) end
    if bp then table.insert(containers, bp) end
    for _, cont in ipairs(containers) do
        for _, t in ipairs(cont:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                for _, kw in ipairs(kws) do
                    if n:find(kw) then return true end
                end
            end
        end
    end
    return false
end

local function rolesSnapshot()
    local murderer, sheriff = {}, {}
    local anyWeapon = false
    for _, p in ipairs(Players:GetPlayers()) do
        if toolHas(p, {"knife"}) then murderer[p] = true; anyWeapon = true end
        if toolHas(p, {"gun", "revolver", "pistol"}) then sheriff[p] = true; anyWeapon = true end
    end
    return murderer, sheriff, anyWeapon
end

local function roleOf(p, murderer, sheriff, anyWeapon)
    if murderer[p] then return "ASSASSINO" end
    if sheriff[p] then return "XERIFE" end
    if anyWeapon then return "Inocente" end
    return "?"
end

-- ================= UI BUILD =================
-- FARM
local farmGroup = Tabs.Farm:AddLeftGroupbox("Farm")
farmGroup:AddDropdown("Method", {
    Title = "Metodo",
    Values = {"Fly", "Walk"},
    Default = "Fly",
}):OnChanged(function(v) S.method = v end)

farmGroup:AddSlider("Range", {
    Title = "Range (raio)",
    Min = 20, Max = 200, Default = 60, Rounding = 0,
}):OnChanged(function(v) S.range = v end)

farmGroup:AddSlider("Delay", {
    Title = "Delay",
    Min = 0.05, Max = 1, Default = 0.15, Rounding = 2,
}):OnChanged(function(v) S.delay = v end)

farmGroup:AddSlider("FlySpeed", {
    Title = "Fly Speed",
    Min = 30, Max = 200, Default = 90, Rounding = 0,
}):OnChanged(function(v) S.flySpeed = v end)

local farmRight = Tabs.Farm:AddRightGroupbox("Acoes")
farmRight:AddToggle("AutoNoclip", {
    Title = "Auto Noclip (no farm)",
    Default = true,
}):OnChanged(function(v) S.autoNoclip = v end)

farmRight:AddToggle("ESP", {
    Title = "ESP Coin",
    Default = false,
}):OnChanged(function(v) S.esp = v end)

farmRight:AddToggle("FlyCoins", {
    Title = "Fly continuo",
    Default = false,
}):OnChanged(function(v)
    S.flyCoins = v
    if v then
        task.spawn(function()
            while S.flyCoins do
                local c = nearestCoin()
                if c then flyTo(c, function() return S.flyCoins end) end
                task.wait(0.1)
            end
        end)
    end
end)

farmRight:AddButton({
    Title = "Start Farm",
    Callback = function()
        if S.farm then return end
        S.farm = true
        log("farm iniciado (" .. S.method .. ")")
        task.spawn(farmLoop)
    end,
})
farmRight:AddButton({
    Title = "Stop Farm",
    Callback = function()
        S.farm = false
        log("farm parado")
    end,
})

-- MOV
local movGroup = Tabs.Mov:AddLeftGroupbox("Movimento")
movGroup:AddSlider("WalkSpeed", {
    Title = "Walk Speed",
    Min = 16, Max = 150, Default = 20, Rounding = 0,
}):OnChanged(function(v)
    S.walkSpeed = v
    local h = hum(); if h then h.WalkSpeed = v end
end)
movGroup:AddSlider("JumpPower", {
    Title = "Jump Power",
    Min = 50, Max = 200, Default = 50, Rounding = 0,
}):OnChanged(function(v)
    S.jumpPower = v
    local h = hum(); if h then h.JumpPower = v end
end)

local movRight = Tabs.Mov:AddRightGroupbox("Util")
movRight:AddToggle("Noclip", {
    Title = "Noclip (atravessar)",
    Default = false,
}):OnChanged(function(v) S.noclip = v end)
movRight:AddToggle("Fullbright", {
    Title = "Fullbright",
    Default = false,
}):OnChanged(function(v) S.fullbright = v; applyFullbright(v) end)

-- ANTI
local antiGroup = Tabs.Anti:AddLeftGroupbox("Anti")
antiGroup:AddToggle("AntiAfk", { Title = "Anti AFK", Default = true }):OnChanged(function(v) S.antiAfk = v end)
antiGroup:AddToggle("AntiVoid", { Title = "Anti Void", Default = true }):OnChanged(function(v) S.antiVoid = v end)
antiGroup:AddToggle("AntiKick", { Title = "Anti Kick", Default = true }):OnChanged(function(v)
    S.antiKick = v; if v then applyAntiKick() end
end)

local antiRight = Tabs.Anti:AddRightGroupbox("Anti 2")
antiRight:AddToggle("AntiRagdoll", { Title = "Anti Ragdoll", Default = true }):OnChanged(function(v) S.antiRagdoll = v end)
antiRight:AddToggle("AntiFreeze", { Title = "Anti Freeze", Default = true }):OnChanged(function(v) S.antiFreeze = v end)

-- PLAYER
local playerGroup = Tabs.Player:AddLeftGroupbox("Players")
local playerPara = playerGroup:AddParagraph({
    Title = "Lista",
    Content = "aguardando...",
})

local function buildPlayerText()
    local murderer, sheriff, anyWeapon = rolesSnapshot()
    local lines = {}
    for _, p in ipairs(Players:GetPlayers()) do
        local role = roleOf(p, murderer, sheriff, anyWeapon)
        local tag = (p == plr) and " (voce)" or ""
        table.insert(lines, p.Name .. tag .. "  ->  " .. role)
    end
    return table.concat(lines, "\n")
end

local function refreshPlayers()
    local txt = buildPlayerText()
    pcall(function() playerPara:SetDesc(txt) end)
    pcall(function() playerPara:SetValue(txt) end)
end

local playerRight = Tabs.Player:AddRightGroupbox("Acoes")
playerRight:AddButton({ Title = "Atualizar Lista", Callback = refreshPlayers })
playerRight:AddButton({
    Title = "Reset Character",
    Callback = function() local h = hum(); if h then h.Health = 0 end end,
})
playerRight:AddButton({
    Title = "Rejoin",
    Callback = function() TeleportService:Teleport(game.PlaceId, plr) end,
})

task.spawn(function()
    while task.wait(2) do
        if Tabs.Player and playerPara then refreshPlayers() end
    end
end)

-- anti-kick default on
applyAntiKick()
log("Nyx Hub pronto")

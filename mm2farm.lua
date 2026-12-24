--[[
    Nyx Hub | MM2 Mobile
    loadstring(game:HttpGet("https://is.gd/rZO3GC"))()
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local plr = Players.LocalPlayer
local plrGui = plr:WaitForChild("PlayerGui")

local S = {
    farm        = false,
    method      = "Fly",
    range       = 40,
    delay       = 0.15,
    espCoin     = false,
    walkSpeed   = 20,
    jumpPower   = 50,
    noclip      = false,
    flyToCoins  = false,
    antiAfk     = true,
    antiVoid    = true,
    antiKick    = true,
    antiRagdoll = true,
    antiFreeze  = true,
    fullbright  = false,
}

local function char() return plr.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local function log(m) print("[Nyx] " .. m) end

-- ================== UI ==================
local gui = Instance.new("ScreenGui")
gui.Name = "NyxHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true
gui.Parent = plrGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 520, 0, 340)
main.Position = UDim2.new(0.5, -260, 0.5, -170)
main.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
main.BackgroundTransparency = 0.08
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 55, 65)
stroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 34)
top.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
top.BorderSizePixel = 0
top.Parent = main

local topTitle = Instance.new("TextLabel")
topTitle.Size = UDim2.new(1, -80, 1, 0)
topTitle.Position = UDim2.new(0, 14, 0, 0)
topTitle.BackgroundTransparency = 1
topTitle.Text = "Nyx Hub  |  mm2 - mobile"
topTitle.TextColor3 = Color3.fromRGB(180, 180, 190)
topTitle.Font = Enum.Font.GothamMedium
topTitle.TextSize = 13
topTitle.TextXAlignment = Enum.TextXAlignment.Left
topTitle.Parent = top

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -56, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = top
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 52)
closeBtn.Text = "x"
closeBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = top
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    main.Size = UDim2.new(0, 520, 0, minimized and 34 or 340)
end)
closeBtn.MouseButton1Click:Connect(function() gui.Enabled = false end)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 140, 1, -34)
sidebar.Position = UDim2.new(0, 0, 0, 34)
sidebar.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
sidebar.BorderSizePixel = 0
sidebar.Parent = main
local sbLayout = Instance.new("UIListLayout")
sbLayout.Padding = UDim.new(0, 2)
sbLayout.Parent = sidebar
local sbPad = Instance.new("UIPadding")
sbPad.PaddingTop = UDim.new(0, 8)
sbPad.PaddingLeft = UDim.new(0, 6)
sbPad.PaddingRight = UDim.new(0, 6)
sbPad.Parent = sidebar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, -34)
content.Position = UDim2.new(0, 140, 0, 34)
content.BackgroundTransparency = 1
content.Parent = main

local pageTitle = Instance.new("TextLabel")
pageTitle.Size = UDim2.new(1, -24, 0, 28)
pageTitle.Position = UDim2.new(0, 16, 0, 6)
pageTitle.BackgroundTransparency = 1
pageTitle.Text = "Farm"
pageTitle.TextColor3 = Color3.fromRGB(240, 240, 245)
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextSize = 18
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = content

local pages = {}
local tabOrder = {}

local function newPage(name)
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, -20, 1, -44)
    sf.Position = UDim2.new(0, 12, 0, 38)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Color3.fromRGB(70, 70, 80)
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.Visible = false
    sf.Parent = content
    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 6)
    l.Parent = sf
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 4)
    p.Parent = sf
    pages[name] = sf
    return sf
end

local function addTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(32, 32, 37)
    btn.BackgroundTransparency = 1
    btn.Text = "   " .. name
    btn.TextColor3 = Color3.fromRGB(150, 150, 160)
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.AutoButtonColor = false
    btn.Parent = sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n == name) end
        for _, t in ipairs(tabOrder) do
            t.btn.TextColor3 = Color3.fromRGB(150, 150, 160)
            t.btn.BackgroundTransparency = 1
        end
        btn.TextColor3 = Color3.fromRGB(240, 240, 245)
        btn.BackgroundTransparency = 0
        pageTitle.Text = name
    end)
    table.insert(tabOrder, {btn = btn, name = name})
    return btn
end

-- ================== COMPONENTS ==================
local function section(parent, text)
    local f = Instance.new("TextLabel")
    f.Size = UDim2.new(1, 0, 0, 24)
    f.BackgroundTransparency = 1
    f.Text = text:upper()
    f.TextColor3 = Color3.fromRGB(110, 110, 125)
    f.Font = Enum.Font.GothamBold
    f.TextSize = 11
    f.TextXAlignment = Enum.TextXAlignment.Left
    f.Parent = parent
    return f
end

local function toggle(parent, label, key, cb)
    local row = Instance.new("TextButton")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
    row.Text = ""
    row.AutoButtonColor = false
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(220, 220, 230)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 40, 0, 22)
    track.Position = UDim2.new(1, -52, 0.5, -11)
    track.BackgroundColor3 = S[key] and Color3.fromRGB(90, 150, 255) or Color3.fromRGB(52, 52, 60)
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = S[key] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    row.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        track.BackgroundColor3 = S[key] and Color3.fromRGB(90, 150, 255) or Color3.fromRGB(52, 52, 60)
        knob.Position = S[key] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        if cb then cb(S[key]) end
    end)
    return row
end

local function slider(parent, label, key, min, max, isFloat, cb)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, 56)
    box.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 7)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. "   " .. tostring(S[key])
    lbl.TextColor3 = Color3.fromRGB(220, 220, 230)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = box

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 38)
    bar.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = box
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((S[key] - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(90, 150, 255)
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function upd(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local v = min + (max - min) * rel
        v = isFloat and math.floor(v * 100 + 0.5) / 100 or math.floor(v + 0.5)
        S[key] = v
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = label .. "   " .. tostring(v)
        if cb then cb(v) end
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; upd(i.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            upd(i.Position.X)
        end
    end)
    return box
end

local function dropdown(parent, label, key, options, cb)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, 38)
    box.BackgroundColor3 = Color3.fromRGB(34, 34, 40)
    box.ClipsDescendants = true
    box.Parent = parent
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)

    local head = Instance.new("TextButton")
    head.Size = UDim2.new(1, 0, 0, 38)
    head.BackgroundTransparency = 1
    head.Text = ""
    head.AutoButtonColor = false
    head.Parent = box

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -30, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. ": " .. S[key]
    lbl.TextColor3 = Color3.fromRGB(220, 220, 230)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = head

    local list = Instance.new("Frame")
    list.Size = UDim2.new(1, 0, 0, 0)
    list.Position = UDim2.new(0, 0, 0, 38)
    list.BackgroundTransparency = 1
    list.Parent = box
    local ll = Instance.new("UIListLayout")
    ll.Padding = UDim.new(0, 2)
    ll.Parent = list

    local open = false
    head.MouseButton1Click:Connect(function()
        open = not open
        box.Size = UDim2.new(1, 0, 0, open and (40 + #options * 30) or 38)
    end)

    for _, opt in ipairs(options) do
        local ob = Instance.new("TextButton")
        ob.Size = UDim2.new(1, -16, 0, 28)
        ob.Position = UDim2.new(0, 8, 0, 0)
        ob.BackgroundColor3 = Color3.fromRGB(40, 40, 46)
        ob.Text = opt
        ob.TextColor3 = Color3.fromRGB(200, 200, 210)
        ob.Font = Enum.Font.Gotham
        ob.TextSize = 12
        ob.Parent = list
        Instance.new("UICorner", ob).CornerRadius = UDim.new(0, 5)
        ob.MouseButton1Click:Connect(function()
            S[key] = opt
            lbl.Text = label .. ": " .. opt
            open = false
            box.Size = UDim2.new(1, 0, 0, 38)
            if cb then cb(opt) end
        end)
    end
    return box
end

local function button(parent, label, color, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 38)
    b.BackgroundColor3 = color or Color3.fromRGB(90, 150, 255)
    b.Text = label
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(cb)
    return b
end

-- ================== CORE ==================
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

local function walkTo(pos)
    local h = hum(); if h then h:MoveTo(pos) end
end

local function tweenTo(part)
    local r = hrp(); if not r then return end
    local tw = TweenService:Create(r, TweenInfo.new(0.4, Enum.EasingStyle.Linear),
        {CFrame = part.CFrame + Vector3.new(0, 2, 0)})
    tw:Play(); tw.Completed:Wait()
end

local bv
local function flyTo(part)
    local r = hrp(); if not r then return end
    if not bv or not bv.Parent then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        bv.Parent = r
    end
    local dir = part.Position - r.Position
    local dist = dir.Magnitude
    if dist < 1 then return end
    bv.Velocity = dir.Unit * math.min(dist * 3, 90)
    task.wait(math.clamp(dist / 60, 0.08, 0.5))
    bv.Velocity = Vector3.zero
end

local function stepToCoin(coin)
    if S.method == "Walk" then
        walkTo(coin.Position)
        local r = hrp()
        if r then task.wait(math.clamp((r.Position - coin.Position).Magnitude / 40, 0.1, 1)) end
    elseif S.method == "Tween" then
        tweenTo(coin)
    elseif S.method == "Fly" then
        flyTo(coin)
    end
end

local function farmLoop()
    while S.farm do
        local coin = nearestCoin()
        if coin then
            pcall(stepToCoin, coin)
            task.wait(S.delay)
        else
            task.wait(0.4)
        end
    end
end

-- ESP
local espFolder = Instance.new("Folder")
espFolder.Name = "NyxESP"
espFolder.Parent = Workspace
local espMap = {}
local espCounter = 0

RunService.Heartbeat:Connect(function()
    if not S.espCoin then
        if next(espMap) then
            for part, objs in pairs(espMap) do
                objs.hl:Destroy(); objs.bg:Destroy()
            end
            espMap = {}
        end
        return
    end
    local alive = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            alive[obj] = true
            if not espMap[obj] then
                espCounter = espCounter + 1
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
    for part, objs in pairs(espMap) do
        if not alive[part] or not part.Parent then
            objs.hl:Destroy(); objs.bg:Destroy()
            espMap[part] = nil
        end
    end
end)

-- Noclip
RunService.Stepped:Connect(function()
    if S.noclip then
        local c = char()
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end
end)

-- Anti AFK
plr.Idled:Connect(function()
    if not S.antiAfk then return end
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end)

-- Anti Void
task.spawn(function()
    while task.wait(0.5) do
        if S.antiVoid then
            local r = hrp()
            if r and r.Position.Y < -60 then
                local sp = Workspace:FindFirstChildOfClass("SpawnLocation")
                if sp then r.CFrame = sp.CFrame + Vector3.new(0, 5, 0) end
            end
        end
    end
end)

-- Anti Ragdoll
task.spawn(function()
    while task.wait(0.3) do
        if S.antiRagdoll then
            local h = hum()
            if h then
                local st = h:GetState()
                if st == Enum.HumanoidStateType.Physics or st == Enum.HumanoidStateType.FallingDown then
                    h:ChangeState(Enum.HumanoidStateType.GettingUp)
                end
                pcall(function() h.PlatformStand = false end)
            end
        end
    end
end)

-- Anti Freeze
task.spawn(function()
    while task.wait(0.4) do
        if S.antiFreeze then
            local h = hum()
            if h and h.WalkSpeed == 0 and not S.flyToCoins then h.WalkSpeed = S.walkSpeed end
        end
    end
end)

-- Anti Kick
local function applyAntiKick()
    local ok = pcall(function()
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if getnamecallmethod() == "Kick" and self == plr then return end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
    if not ok then log("anti-kick indisponivel neste executor") end
end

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

-- ================== PAGES ==================
addTab("Farm"); newPage("Farm")
local fp = pages["Farm"]
section(fp, "Farm")
slider(fp, "Range", "range", 10, 150, false)
slider(fp, "Delay", "delay", 0.05, 1.0, true)
dropdown(fp, "Method", "method", {"Walk", "Tween", "Fly"})
toggle(fp, "ESP Coin", "espCoin")
toggle(fp, "Fly to Coins", "flyToCoins", function(v)
    if v then
        task.spawn(function()
            while S.flyToCoins do
                local c = nearestCoin()
                if c then flyTo(c) end
                task.wait(0.1)
            end
            if bv then bv:Destroy() end
        end)
    end
end)
toggle(fp, "Noclip (atravessar)", "noclip")
button(fp, "Start Farm", Color3.fromRGB(90, 150, 255), function()
    if S.farm then return end
    S.farm = true
    log("farm iniciado (" .. S.method .. ")")
    task.spawn(farmLoop)
end)
button(fp, "Stop Farm", Color3.fromRGB(200, 70, 70), function()
    S.farm = false
    log("farm parado")
end)

addTab("Mov"); newPage("Mov")
local mp = pages["Mov"]
section(mp, "Movimento")
slider(mp, "Walk Speed", "walkSpeed", 16, 120, false, function(v)
    local h = hum(); if h then h.WalkSpeed = v end
end)
slider(mp, "Jump Power", "jumpPower", 50, 200, false, function(v)
    local h = hum(); if h then h.JumpPower = v end
end)
toggle(mp, "Noclip", "noclip")
toggle(mp, "Fullbright", "fullbright", applyFullbright)

addTab("Anti"); newPage("Anti")
local ap = pages["Anti"]
section(ap, "Anti")
toggle(ap, "Anti AFK", "antiAfk")
toggle(ap, "Anti Void", "antiVoid")
toggle(ap, "Anti Kick", "antiKick", function(v) if v then applyAntiKick() end end)
toggle(ap, "Anti Ragdoll", "antiRagdoll")
toggle(ap, "Anti Freeze", "antiFreeze")

addTab("Player"); newPage("Player")
local pp = pages["Player"]
section(pp, "Player")
button(pp, "Reset Character", Color3.fromRGB(200, 70, 70), function()
    local h = hum(); if h then h.Health = 0 end
end)
button(pp, "Rejoin", Color3.fromRGB(90, 150, 255), function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, plr)
end)

addTab("Config"); newPage("Config")
local cp = pages["Config"]
section(cp, "Config")
button(cp, "Close UI", Color3.fromRGB(200, 70, 70), function() gui.Enabled = false end)

addTab("Logs"); newPage("Logs")
local lp = pages["Logs"]
section(lp, "Console")
local logBox = Instance.new("Frame")
logBox.Size = UDim2.new(1, 0, 0, 180)
logBox.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
logBox.Parent = lp
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 7)
local logText = Instance.new("TextLabel")
logText.Size = UDim2.new(1, -20, 1, -20)
logText.Position = UDim2.new(0, 12, 0, 10)
logText.BackgroundTransparency = 1
logText.Text = "aguardando..."
logText.TextColor3 = Color3.fromRGB(160, 200, 160)
logText.Font = Enum.Font.Code
logText.TextSize = 11
logText.TextXAlignment = Enum.TextXAlignment.Left
logText.TextYAlignment = Enum.TextYAlignment.Top
logText.TextWrapped = true
logText.Parent = logBox

-- primeira aba
for n, pg in pairs(pages) do pg.Visible = (n == "Farm") end
tabOrder[1].btn.TextColor3 = Color3.fromRGB(240, 240, 245)
tabOrder[1].btn.BackgroundTransparency = 0
pageTitle.Text = "Farm"

log("Nyx Hub carregado")

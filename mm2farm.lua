--[[
    Nyx Hub | MM2 Mobile  (Fluent, single file)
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

-- ================= STATE =================
local S = {
    lang = "pt", theme = "Dark", scale = 0.9, acrylic = true,
    farm = false, flyCoins = false, method = "Fly",
    range = 60, delay = 0.15, flySpeed = 90,
    esp = false, noclip = false, autoNoclip = true,
    walkSpeed = 20, jumpPower = 50, fullbright = false,
    antiAfk = true, antiVoid = true, antiKick = true, antiRagdoll = true, antiFreeze = true,
    markMurderer = false, markSheriff = false, markInnocent = false, markAll = false, espPlayers = false,
}

-- ================= TRANSLATIONS =================
local T = {
    pt = { farm="Farm", mov="Mov", anti="Anti", player="Player", config="Config",
        method="Metodo", range="Range", delay="Delay", flyspeed="Velocidade voo",
        autonc="Auto Noclip (farm)", esp="ESP Coin", flycont="Fly continuo", start="Iniciar Farm", stop="Parar Farm",
        walkspeed="Velocidade", jump="Pulo", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Void", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Freeze",
        plist="Lista de players", refresh="Atualizar", reset="Resetar char", rejoin="Rejoin",
        theme="Tema", language="Idioma", size="Tamanho", small="Pequeno", medium="Medio", large="Grande", acrylic="Acrylic" },
    en = { farm="Farm", mov="Move", anti="Anti", player="Player", config="Config",
        method="Method", range="Range", delay="Delay", flyspeed="Fly Speed",
        autonc="Auto Noclip (farm)", esp="ESP Coin", flycont="Fly continuous", start="Start Farm", stop="Stop Farm",
        walkspeed="Walk Speed", jump="Jump", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Void", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Freeze",
        plist="Player list", refresh="Refresh", reset="Reset char", rejoin="Rejoin",
        theme="Theme", language="Language", size="Size", small="Small", medium="Medium", large="Large", acrylic="Acrylic" },
    es = { farm="Farmeo", mov="Mov", anti="Anti", player="Jugador", config="Config",
        method="Metodo", range="Rango", delay="Retraso", flyspeed="Vel. vuelo",
        autonc="Auto Noclip (farm)", esp="ESP Moneda", flycont="Vuelo continuo", start="Iniciar", stop="Parar",
        walkspeed="Velocidad", jump="Salto", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Vacio", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Congelar",
        plist="Jugadores", refresh="Actualizar", reset="Reiniciar", rejoin="Rejoin",
        theme="Tema", language="Idioma", size="Tamano", small="Pequeno", medium="Medio", large="Grande", acrylic="Acrylic" },
    fr = { farm="Farm", mov="Depl", anti="Anti", player="Joueur", config="Config",
        method="Methode", range="Portee", delay="Delai", flyspeed="Vit. vol",
        autonc="Auto Noclip (farm)", esp="ESP Piece", flycont="Vol continu", start="Demarrer", stop="Arreter",
        walkspeed="Vitesse", jump="Saut", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Vide", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Gel",
        plist="Joueurs", refresh="Actualiser", reset="Reset", rejoin="Rejoin",
        theme="Theme", language="Langue", size="Taille", small="Petit", medium="Moyen", large="Grand", acrylic="Acrylic" },
    de = { farm="Farm", mov="Beweg", anti="Anti", player="Spieler", config="Config",
        method="Methode", range="Reichweite", delay="Verzogerung", flyspeed="Fluggeschw.",
        autonc="Auto Noclip (farm)", esp="ESP Munze", flycont="Dauerflug", start="Start", stop="Stop",
        walkspeed="Geschw.", jump="Sprung", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Leere", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Frost",
        plist="Spieler", refresh="Aktualisieren", reset="Reset", rejoin="Rejoin",
        theme="Thema", language="Sprache", size="Grosse", small="Klein", medium="Mittel", large="Gross", acrylic="Acrylic" },
    it = { farm="Farm", mov="Mov", anti="Anti", player="Giocatore", config="Config",
        method="Metodo", range="Raggio", delay="Ritardo", flyspeed="Vel. volo",
        autonc="Auto Noclip (farm)", esp="ESP Moneta", flycont="Volo continuo", start="Avvia", stop="Ferma",
        walkspeed="Velocita", jump="Salto", noclip="Noclip", fullbright="Fullbright",
        aafk="Anti AFK", avoid="Anti Vuoto", akick="Anti Kick", arag="Anti Ragdoll", afrz="Anti Blocco",
        plist="Giocatori", refresh="Aggiorna", reset="Reset", rejoin="Rejoin",
        theme="Tema", language="Lingua", size="Dimensione", small="Piccolo", medium="Medio", large="Grande", acrylic="Acrylic" },
    ru = { farm="Фарм", mov="Движ", anti="Защита", player="Игроки", config="Настройки",
        method="Метод", range="Радиус", delay="Задержка", flyspeed="Скор. полёта",
        autonc="Авто Noclip", esp="ESP монет", flycont="Полёт", start="Старт", stop="Стоп",
        walkspeed="Скорость", jump="Прыжок", noclip="Noclip", fullbright="Fullbright",
        aafk="Анти AFK", avoid="Анти пустота", akick="Анти кик", arag="Анти рэгдолл", afrz="Анти заморозка",
        plist="Список игроков", refresh="Обновить", reset="Сброс", rejoin="Перезайти",
        theme="Тема", language="Язык", size="Размер", small="Малый", medium="Средний", large="Большой", acrylic="Акрилик" },
    ja = { farm="ファーム", mov="移動", anti="防御", player="プレイヤー", config="設定",
        method="方法", range="範囲", delay="遅延", flyspeed="飛行速度",
        autonc="自動Noclip", esp="コインESP", flycont="連続飛行", start="開始", stop="停止",
        walkspeed="速度", jump="ジャンプ", noclip="Noclip", fullbright="全輝度",
        aafk="AFK防止", avoid="奈落防止", akick="キック防止", arag="ラグドール防止", afrz="凍結防止",
        plist="プレイヤー一覧", refresh="更新", reset="リセット", rejoin="再参加",
        theme="テーマ", language="言語", size="サイズ", small="小", medium="中", large="大", acrylic="アクリル" },
    zh = { farm="刷取", mov="移动", anti="防", player="玩家", config="设置",
        method="方式", range="范围", delay="延迟", flyspeed="飞行速度",
        autonc="自动穿墙", esp="金币透视", flycont="连续飞行", start="开始", stop="停止",
        walkspeed="速度", jump="跳跃", noclip="穿墙", fullbright="全亮",
        aafk="防挂机", avoid="防虚空", akick="防踢", arag="防布娃娃", afrz="防冻结",
        plist="玩家列表", refresh="刷新", reset="重置", rejoin="重进",
        theme="主题", language="语言", size="大小", small="小", medium="中", large="大", acrylic="亚克力" },
    ar = { farm="زراعة", mov="حركة", anti="حماية", player="لاعبون", config="إعدادات",
        method="طريقة", range="مدى", delay="تأخير", flyspeed="سرعة الطيران",
        autonc="اختراق تلقائي", esp="رؤية العملات", flycont="طيران مستمر", start="بدء", stop="إيقاف",
        walkspeed="سرعة", jump="قفز", noclip="اختراق", fullbright="إضاءة",
        aafk="ضد الخمول", avoid="ضد الفراغ", akick="ضد الطرد", arag="ضد السقوط", afrz="ضد التجمد",
        plist="قائمة اللاعبين", refresh="تحديث", reset="إعادة", rejoin="دخول",
        theme="المظهر", language="اللغة", size="الحجم", small="صغير", medium="متوسط", large="كبير", acrylic="زجاجي" },
}
local function tr(k) local l = T[S.lang]; return (l and l[k]) or T.en[k] or k end

local LANGS = {
    {k="pt", n="Portugues"}, {k="en", n="English"}, {k="es", n="Espanol"},
    {k="fr", n="Francais"}, {k="de", n="Deutsch"}, {k="it", n="Italiano"},
    {k="ru", n="Russkiy"}, {k="ja", n="Nihongo"}, {k="zh", n="Zhongwen"},
    {k="ar", n="Arabi"},
}

-- ================= THEME INJECTION =================
local BUILTIN = {"Dark","Darker","Light","Aqua","Amethyst","Rose"}
local CUSTOM_THEMES = {
    {name="Crimson", accent=Color3.fromRGB(255,77,77)},
    {name="Emerald", accent=Color3.fromRGB(61,220,132)},
    {name="Ocean",   accent=Color3.fromRGB(47,128,237)},
    {name="Amber",   accent=Color3.fromRGB(255,176,32)},
    {name="Magenta", accent=Color3.fromRGB(224,64,251)},
    {name="Teal",    accent=Color3.fromRGB(0,191,165)},
    {name="Indigo",  accent=Color3.fromRGB(92,107,192)},
    {name="Lime",    accent=Color3.fromRGB(198,255,0)},
    {name="Slate",   accent=Color3.fromRGB(144,164,174)},
}

local function upvals(f)
    local t = {}
    if not (debug and debug.getupvalue) then return t end
    local i = 1
    while true do
        local n, v = debug.getupvalue(f, i)
        if not n then break end
        t[#t+1] = {n, v}
        i = i + 1
    end
    return t
end

local function injectThemes(Fluent)
    local ok = pcall(function()
        local creator
        for _, uv in ipairs(upvals(Fluent.SetTheme)) do
            if type(uv[2]) == "table" and type(uv[2].GetThemeProperty) == "function" then creator = uv[2] end
        end
        assert(creator, "creator")
        local themes
        for _, uv in ipairs(upvals(creator.GetThemeProperty)) do
            if type(uv[2]) == "table" and uv[2].Names then themes = uv[2] end
        end
        assert(themes, "themes")
        local base = themes.Dark
        for _, def in ipairs(CUSTOM_THEMES) do
            if not themes[def.name] then
                local t = {}
                for k, v in pairs(base) do t[k] = v end
                t.Name = def.name
                t.Accent = def.accent
                t.SliderRail = def.accent
                t.ToggleToggled = def.accent
                t.Tab = def.accent
                themes[def.name] = t
                table.insert(themes.Names, def.name)
            end
        end
    end)
    return ok
end

-- ================= LOGIC (once) =================
local lastSafe = nil
local function updateSafe()
    local r = hrp(); local h = hum()
    if r and h and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -20 then lastSafe = r.CFrame end
end
local function rescueVoid()
    if S.farm or S.flyCoins then return end
    local r = hrp(); if not r then return end
    local fy = lastSafe and lastSafe.Position.Y or 0
    if r.Position.Y < fy - 35 or r.Position.Y < -40 then
        if lastSafe then r.CFrame = lastSafe + Vector3.new(0, 3, 0)
        else local sp = Workspace:FindFirstChildOfClass("SpawnLocation"); if sp then r.CFrame = sp.CFrame + Vector3.new(0,5,0) end end
        local h = hum(); if h then h:ChangeState(Enum.HumanoidStateType.GettingUp) end
    end
end
RunService.Heartbeat:Connect(function() updateSafe(); if S.antiVoid then rescueVoid() end end)

plr.CharacterAdded:Connect(function(c)
    lastSafe = nil; task.wait(1)
    local h = c:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end)

RunService.Stepped:Connect(function()
    local active = S.noclip or (S.autoNoclip and (S.farm or S.flyCoins))
    if not active then return end
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then
            if p.CanCollide then p.CanCollide = false end
            if p.CanTouch then p.CanTouch = false end
        end
    end
end)

local function flyTo(part, keepGoing)
    local h = hum(); local r = hrp(); if not h or not r then return end
    h.PlatformStand = true
    while keepGoing() do
        local cur = hrp(); if not cur or not part.Parent then break end
        local dir = part.Position - cur.Position
        local dist = dir.Magnitude
        if dist < 3 then break end
        local dt = task.wait(0.02)
        cur.CFrame = cur.CFrame + dir.Unit * math.min(S.flySpeed * dt, dist)
    end
    if h then h.PlatformStand = false end
end

local function walkTo(part, keepGoing)
    local h = hum(); if not h then return end
    h:MoveTo(part.Position)
    while keepGoing() do
        local r = hrp(); if not r or not part.Parent then break end
        if (r.Position - part.Position).Magnitude < 4 then break end
        task.wait(0.1)
    end
end

local function getCoins()
    local list = {}; local r = hrp(); if not r then return list end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            local d = (obj.Position - r.Position).Magnitude
            if d <= S.range then table.insert(list, {part = obj, dist = d}) end
        end
    end
    table.sort(list, function(a,b) return a.dist < b.dist end)
    return list
end
local blacklist = {}

-- escolha inteligente: moeda com mais vizinhas (cluster) / distancia
local function pickSmart()
    local list = getCoins()
    if #list == 0 then return nil end
    local now = tick()
    local best, bestScore
    for _, info in ipairs(list) do
        local p = info.part
        if not (blacklist[p] and blacklist[p] > now) then
            local nei = 0
            for _, o in ipairs(list) do
                if (o.part.Position - p.Position).Magnitude <= 25 then nei = nei + 1 end
            end
            local score = (nei + 1) / (info.dist + 10)
            if not bestScore or score > bestScore then bestScore = score; best = p end
        end
    end
    return best
end

local function nearestCoin() local l = getCoins(); return l[1] and l[1].part or nil end

-- voo inteligente: reto, com deteccao de travamento e timeout por moeda
local function smartGo(part)
    local h = hum(); local r = hrp(); if not h or not r then return end
    if S.method == "Walk" then return walkTo(part, function() return S.farm end) end
    h.PlatformStand = true
    local lastPos = r.Position
    local acc, start = 0, os.clock()
    while S.farm do
        local cur = hrp(); if not cur or not part.Parent then break end
        local dir = part.Position - cur.Position
        local dist = dir.Magnitude
        if dist < 3.5 then break end
        local dt = task.wait(0.02)
        cur.CFrame = cur.CFrame + dir.Unit * math.min(S.flySpeed * dt, dist)
        acc = acc + dt
        if acc >= 0.5 then
            if (cur.Position - lastPos).Magnitude < 2 then
                cur.CFrame = cur.CFrame + Vector3.new(0, 5, 0)
            end
            lastPos = cur.Position
            acc = 0
        end
        if os.clock() - start > 6 then blacklist[part] = tick() + 20; break end
    end
    h.PlatformStand = false
end

local function farmLoop()
    while S.farm do
        local coin = pickSmart()
        if coin then pcall(smartGo, coin); task.wait(S.delay)
        else task.wait(0.3) end
    end
end

-- ESP
local espFolder = Instance.new("Folder"); espFolder.Name = "NyxESP"; espFolder.Parent = Workspace
local espMap = {}
RunService.Heartbeat:Connect(function()
    if not S.esp then
        if next(espMap) then for _,o in pairs(espMap) do o.hl:Destroy(); o.bg:Destroy() end espMap = {} end
        return
    end
    local alive = {}
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            alive[obj] = true
            if not espMap[obj] then
                local hl = Instance.new("Highlight")
                hl.FillColor = Color3.fromRGB(255,210,60); hl.FillTransparency = 0.55
                hl.OutlineColor = Color3.fromRGB(255,240,150); hl.Adornee = obj; hl.Parent = espFolder
                local bg = Instance.new("BillboardGui")
                bg.Size = UDim2.new(0,60,0,20); bg.AlwaysOnTop = true; bg.Adornee = obj; bg.Parent = espFolder
                local tl = Instance.new("TextLabel")
                tl.Size = UDim2.new(1,0,1,0); tl.BackgroundTransparency = 1; tl.Text = "coin"
                tl.TextColor3 = Color3.fromRGB(255,230,120); tl.Font = Enum.Font.GothamBold; tl.TextSize = 11; tl.Parent = bg
                espMap[obj] = {hl = hl, bg = bg}
            end
        end
    end
    for part,o in pairs(espMap) do if not alive[part] or not part.Parent then o.hl:Destroy(); o.bg:Destroy(); espMap[part] = nil end end
end)

-- PLAYER MARKS + ESP
local pvFolder = Instance.new("Folder"); pvFolder.Name = "NyxPlayerViz"; pvFolder.Parent = Workspace
local pvMap = {}
local ROLE_COLOR = {
    ASSASSINO = Color3.fromRGB(255, 60, 60),
    XERIFE    = Color3.fromRGB(60, 140, 255),
    Inocente  = Color3.fromRGB(60, 220, 120),
}
RunService.Heartbeat:Connect(function()
    local murderer, sheriff, any = rolesSnapshot()
    local seen = {}
    for _, p in ipairs(Players:GetPlayers()) do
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
        local root = chr and chr:FindFirstChild("HumanoidRootPart")
        local needAny = (mark or S.espPlayers) and root ~= nil

        if needAny then
            local rec = pvMap[p]
            if not rec then
                local hl = Instance.new("Highlight")
                hl.Parent = pvFolder
                local bg = Instance.new("BillboardGui")
                bg.Size = UDim2.new(0, 140, 0, 34); bg.AlwaysOnTop = true
                bg.StudsOffset = Vector3.new(0, 3, 0); bg.Parent = pvFolder
                local nameL = Instance.new("TextLabel")
                nameL.Size = UDim2.new(1, 0, 0, 16); nameL.BackgroundTransparency = 1
                nameL.Font = Enum.Font.GothamBold; nameL.TextSize = 13; nameL.TextColor3 = color
                nameL.Parent = bg
                local roleL = Instance.new("TextLabel")
                roleL.Size = UDim2.new(1, 0, 0, 14); roleL.Position = UDim2.new(0, 0, 0, 16)
                roleL.BackgroundTransparency = 1; roleL.Font = Enum.Font.Gotham; roleL.TextSize = 11
                roleL.TextColor3 = color; roleL.Parent = bg
                rec = {hl = hl, bg = bg, nameL = nameL, roleL = roleL}
                pvMap[p] = rec
            end
            rec.hl.Adornee = mark and chr or nil
            rec.hl.FillColor = color; rec.hl.FillTransparency = mark and 0.6 or 1
            rec.hl.OutlineColor = color
            rec.bg.Adornee = S.espPlayers and root or nil
            local dist = root and math.floor((root.Position - (hrp() and hrp().Position or Vector3.zero)).Magnitude) or 0
            rec.nameL.Text = p.Name .. "  [" .. dist .. "m]"
            rec.roleL.Text = role
            rec.nameL.TextColor3 = color
        else
            local rec = pvMap[p]
            if rec then rec.hl:Destroy(); rec.bg:Destroy(); pvMap[p] = nil end
        end
    end
    for p, rec in pairs(pvMap) do
        if not seen[p] then rec.hl:Destroy(); rec.bg:Destroy(); pvMap[p] = nil end
    end
end)

plr.Idled:Connect(function()
    if not S.antiAfk then return end
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame); task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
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
            if S.antiFreeze and h.WalkSpeed == 0 and not S.flyCoins and not S.farm then h.WalkSpeed = S.walkSpeed end
        end
    end
end)

local function applyAntiKick()
    pcall(function()
        local mt = getrawmetatable(game); setreadonly(mt, false); local old = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            if getnamecallmethod() == "Kick" and self == plr then return end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end)
end

local function applyFullbright(on)
    if on then
        Lighting.Brightness = 3; Lighting.ClockTime = 14; Lighting.GlobalShadows = false; Lighting.FogEnd = 100000
    else
        Lighting.Brightness = 2; Lighting.GlobalShadows = true
    end
end

-- roles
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
local function rolesSnapshot()
    local murderer, sheriff, any = {}, {}, false
    for _, p in ipairs(Players:GetPlayers()) do
        if toolHas(p, {"knife"}) then murderer[p] = true; any = true end
        if toolHas(p, {"gun","revolver","pistol"}) then sheriff[p] = true; any = true end
    end
    return murderer, sheriff, any
end

-- ================= UI BUILD =================
local Fluent, Window, Tabs, playerPara

local function loadFluent()
    local urls = {
        "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua",
        "https://raw.githubusercontent.com/dawid-scripts/Fluent/master/main.lua",
    }
    local f
    for _, u in ipairs(urls) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and res then f = res; break end
    end
    assert(f, "Fluent nao carregou")
    return f
end

local function applyScale()
    if not Window then return end
    local root = Window.Root or Window.Frame or Window.Main
    if root then
        local us = root:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", root)
        us.Scale = S.scale
    end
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

local function destroyUI()
    if Fluent then pcall(function() Fluent:Destroy() end) end
    Window, Tabs, playerPara = nil, nil, nil
    Fluent = nil
end

local function buildUI()
    Fluent = loadFluent()
    injectThemes(Fluent)

    Window = Fluent:CreateWindow({
        Title = "Nyx Hub", SubTitle = "mm2 - mobile",
        TabWidth = 150, Size = UDim2.fromOffset(520, 350),
        Acrylic = S.acrylic, Theme = S.theme, MinimizeKey = Enum.KeyCode.LeftControl,
    })

    Tabs = {
        Farm   = Window:AddTab({ Title = tr("farm"),   Icon = "sprout" }),
        Mov    = Window:AddTab({ Title = tr("mov"),    Icon = "move" }),
        Anti   = Window:AddTab({ Title = tr("anti"),   Icon = "shield" }),
        Player = Window:AddTab({ Title = tr("player"), Icon = "users" }),
        Config = Window:AddTab({ Title = tr("config"), Icon = "settings" }),
    }

    -- FARM
    local fg = Tabs.Farm:AddSection(tr("farm"))
    fg:AddDropdown("Method", { Title = tr("method"), Values = {"Walk","Fly"}, Default = S.method }):OnChanged(function(v) S.method = v end)
    fg:AddSlider("Range", { Title = tr("range"), Min = 20, Max = 200, Default = S.range, Rounding = 0 }):OnChanged(function(v) S.range = v end)
    fg:AddSlider("Delay", { Title = tr("delay"), Min = 0.05, Max = 1, Default = S.delay, Rounding = 2 }):OnChanged(function(v) S.delay = v end)
    fg:AddSlider("FlySpeed", { Title = tr("flyspeed"), Min = 30, Max = 200, Default = S.flySpeed, Rounding = 0 }):OnChanged(function(v) S.flySpeed = v end)
    local fr = Tabs.Farm:AddSection("+")
    fr:AddToggle("AutoNoclip", { Title = tr("autonc"), Default = S.autoNoclip }):OnChanged(function(v) S.autoNoclip = v end)
    fr:AddToggle("ESP", { Title = tr("esp"), Default = S.esp }):OnChanged(function(v) S.esp = v end)
    fr:AddToggle("FlyCoins", { Title = tr("flycont"), Default = S.flyCoins }):OnChanged(function(v)
        S.flyCoins = v
        if v then task.spawn(function() while S.flyCoins do local c = nearestCoin(); if c then flyTo(c, function() return S.flyCoins end) end; task.wait(0.1) end end) end
    end)
    fr:AddButton({ Title = tr("start"), Callback = function() if S.farm then return end S.farm = true; log("farm on"); task.spawn(farmLoop) end })
    fr:AddButton({ Title = tr("stop"), Callback = function() S.farm = false; log("farm off") end })

    -- MOV
    local mg = Tabs.Mov:AddSection(tr("mov"))
    mg:AddSlider("WS", { Title = tr("walkspeed"), Min = 16, Max = 150, Default = S.walkSpeed, Rounding = 0 }):OnChanged(function(v) S.walkSpeed = v; local h = hum(); if h then h.WalkSpeed = v end end)
    mg:AddSlider("JP", { Title = tr("jump"), Min = 50, Max = 200, Default = S.jumpPower, Rounding = 0 }):OnChanged(function(v) S.jumpPower = v; local h = hum(); if h then h.JumpPower = v end end)
    local mr = Tabs.Mov:AddSection("+")
    mr:AddToggle("Noclip", { Title = tr("noclip"), Default = S.noclip }):OnChanged(function(v) S.noclip = v end)
    mr:AddToggle("FB", { Title = tr("fullbright"), Default = S.fullbright }):OnChanged(function(v) S.fullbright = v; applyFullbright(v) end)

    -- ANTI
    local ag = Tabs.Anti:AddSection(tr("anti"))
    ag:AddToggle("AntiAfk", { Title = tr("aafk"), Default = S.antiAfk }):OnChanged(function(v) S.antiAfk = v end)
    ag:AddToggle("AntiVoid", { Title = tr("avoid"), Default = S.antiVoid }):OnChanged(function(v) S.antiVoid = v end)
    ag:AddToggle("AntiKick", { Title = tr("akick"), Default = S.antiKick }):OnChanged(function(v) S.antiKick = v; if v then applyAntiKick() end end)
    local ar = Tabs.Anti:AddSection("+")
    ar:AddToggle("AntiRag", { Title = tr("arag"), Default = S.antiRagdoll }):OnChanged(function(v) S.antiRagdoll = v end)
    ar:AddToggle("AntiFreeze", { Title = tr("afrz"), Default = S.antiFreeze }):OnChanged(function(v) S.antiFreeze = v end)

    -- PLAYER
    local pg = Tabs.Player:AddSection(tr("plist"))
    playerPara = pg:AddParagraph({ Title = tr("plist"), Content = "..." })
    pg:AddToggle("MMur", { Title = "Marcar Assassino", Default = S.markMurderer }):OnChanged(function(v) S.markMurderer = v end)
    pg:AddToggle("MSher", { Title = "Marcar Xerife", Default = S.markSheriff }):OnChanged(function(v) S.markSheriff = v end)
    pg:AddToggle("MInn", { Title = "Marcar Inocentes", Default = S.markInnocent }):OnChanged(function(v) S.markInnocent = v end)
    pg:AddToggle("MAll", { Title = "Marcar Players (todos)", Default = S.markAll }):OnChanged(function(v) S.markAll = v end)
    pg:AddToggle("EspP", { Title = "ESP Players (basica)", Default = S.espPlayers }):OnChanged(function(v) S.espPlayers = v end)
    pg:AddButton({ Title = "Marcar Todos", Callback = function() S.markAll = true; S.markMurderer = true; S.markSheriff = true; S.markInnocent = true end })
    local pr = Tabs.Player:AddSection("+")
    pr:AddButton({ Title = tr("refresh"), Callback = refreshPlayers })
    pr:AddButton({ Title = tr("reset"), Callback = function() local h = hum(); if h then h.Health = 0 end end })
    pr:AddButton({ Title = tr("rejoin"), Callback = function() TeleportService:Teleport(game.PlaceId, plr) end })

    -- CONFIG
    local cg = Tabs.Config:AddSection(tr("config"))
    local themeNames = {}
    for _, n in ipairs(Fluent.Themes) do table.insert(themeNames, n) end
    cg:AddDropdown("Theme", { Title = tr("theme"), Values = themeNames, Default = S.theme }):OnChanged(function(v)
        S.theme = v; pcall(function() Fluent:SetTheme(v) end)
    end)

    local langNames, langMap = {}, {}
    for _, l in ipairs(LANGS) do table.insert(langNames, l.n); langMap[l.n] = l.k end
    cg:AddDropdown("Lang", { Title = tr("language"), Values = langNames, Default = "Portugues" }):OnChanged(function(v)
        local code = langMap[v]
        if code and code ~= S.lang then
            S.lang = code
            task.defer(function() destroyUI(); task.wait(0.3); buildUI() end)
        end
    end)

    local sizeNames = { tr("small"), tr("medium"), tr("large") }
    cg:AddDropdown("Size", { Title = tr("size"), Values = sizeNames, Default = tr("medium") }):OnChanged(function(v)
        if v == tr("small") then S.scale = 0.8 elseif v == tr("large") then S.scale = 1.1 else S.scale = 0.95 end
        applyScale()
    end)

    local cr = Tabs.Config:AddSection("+")
    cr:AddToggle("Acrylic", { Title = tr("acrylic"), Default = S.acrylic }):OnChanged(function(v)
        S.acrylic = v; pcall(function() Fluent:ToggleAcrylic(v) end)
    end)
    cr:AddButton({ Title = "Fechar / Close", Callback = function() pcall(function() Fluent:Destroy() end) end })

    applyScale()
    task.defer(function() refreshPlayers() end)
end

-- loops for player refresh independent of rebuild
task.spawn(function()
    while task.wait(2) do
        if playerPara then pcall(refreshPlayers) end
    end
end)

-- ================= BOTAO FLUTUANTE =================
local function makeFloating()
    local pgui = plr:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name = "NyxFloaty"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.DisplayOrder = 999
    sg.Parent = pgui

    local btn = Instance.new("TextButton")
    btn.Name = "Toggle"
    btn.Size = UDim2.new(0, 46, 0, 46)
    btn.Position = UDim2.new(0, 18, 0.5, -23)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
    btn.Text = "N"
    btn.TextColor3 = Color3.fromRGB(96, 205, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 20
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Draggable = true
    btn.Parent = sg
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(96, 205, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.4
    stroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        if Fluent and Fluent.GUI then
            Fluent.GUI.Enabled = not Fluent.GUI.Enabled
        end
    end)
end

applyAntiKick()
makeFloating()
buildUI()
log("Nyx Hub pronto")

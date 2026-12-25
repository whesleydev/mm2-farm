--[[
    Nyx Hub | MM2 Mobile  (NyxUI, single file)
    loadstring(game:HttpGet("https://is.gd/yCxCCR"))()
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

local plr = Players.LocalPlayer

local function char() return plr.Character end
local function hrp() local c = char(); return c and c:FindFirstChild("HumanoidRootPart") end
local function hum() local c = char(); return c and c:FindFirstChildOfClass("Humanoid") end
local LOGS, LOGS_PARA = {}, nil
local function log(m)
    local s = "[" .. os.date("%H:%M:%S") .. "] " .. tostring(m)
    print("[Nyx] " .. tostring(m))
    table.insert(LOGS, 1, s)
    while #LOGS > 60 do table.remove(LOGS) end
    if LOGS_PARA then pcall(function() LOGS_PARA:SetDesc(table.concat(LOGS, "\n")) end) end
end
local rolesSnapshot

-- ================= STATE =================
local S = {
    lang = "pt", theme = "Nyx", scale = 1, acrylic = true,
    farm = false, flyCoins = false, method = "Fly",
    range = 250, delay = 0.05, flySpeed = 120, collectRadius = 22,
    esp = false, noclip = true, autoNoclip = true,
    walkSpeed = 20, jumpPower = 50,
    antiAfk = true, antiVoid = true, antiKick = true, antiRagdoll = true, antiFreeze = true,
    markMurderer = false, markSheriff = false, markInnocent = false, markAll = false, espPlayers = false,
    safeFarm = true, hiding = false, dangerRadius = 55,
    underFarm = false, underDepth = 14,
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

-- ================= LOGIC (once) =================
local lastSafe = nil
local voidStrikes = 0
local function updateSafe()
    local r = hrp(); local h = hum()
    if r and h and h.FloorMaterial ~= Enum.Material.Air and r.Position.Y > -20 then lastSafe = r.CFrame end
end
-- anti-void agressivo: margem curta, checa todo frame, ignora durante safe-hide
local function rescueVoid()
    if S.hiding then return end
    local r = hrp(); if not r then return end
    local fy = lastSafe and lastSafe.Position.Y or 0
    local margin = (S.farm or S.flyCoins) and 55 or 12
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
    local h = c:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed = S.walkSpeed; h.JumpPower = S.jumpPower end
end)

RunService.Heartbeat:Connect(function()
    local active = S.noclip or S.autoNoclip or S.farm or S.flyCoins
    if not active then return end
    local c = char(); if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
    end
end)

-- watchdog: fora do farm/round, garante que não fica preso no ar nem com state travado
task.spawn(function()
    while task.wait(0.5) do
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

local function flyToPos(target, keepGoing, speed)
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

local function flyTo(part, keepGoing)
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

local function walkTo(part, keepGoing)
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

-- moedas reais: workspace.<Mapa>.CoinContainer.Coin_Server (BasePart)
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
    if not o or not o.Parent then return false end
    if not o:IsA("BasePart") then return false end
    if not (o.Name == "Coin_Server" or o.Name:lower():find("coin")) then return false end
    return o:FindFirstChild("CoinVisual") ~= nil or o:FindFirstChildWhichIsA("TouchTransmitter") ~= nil
end
local function coinList()
    local out = {}
    local cont = coinContainer()
    if cont then
        for _, o in ipairs(cont:GetChildren()) do
            if isCoin(o) then table.insert(out, o) end
        end
    else
        for _, o in ipairs(Workspace:GetDescendants()) do
            if isCoin(o) then table.insert(out, o) end
        end
    end
    return out
end
local function getCoins()
    local list = {}; local r = hrp(); if not r then return list end
    for _, part in ipairs(coinList()) do
        local pos = getPos(part)
        if pos then
            local d = (pos - r.Position).Magnitude
            if d <= S.range then list[#list+1] = {part = part, dist = d, pos = pos} end
        end
    end
    table.sort(list, function(a,b) return a.dist < b.dist end)
    if #list > 40 then for i = #list, 41, -1 do list[i] = nil end end
    return list
end

-- coleta: encosta + move a moeda pro corpo (funciona nos 4 metodos conhecidos)
local function tryCollect(part)
    local r = hrp(); if not r or not part or not part.Parent then return false end
    pcall(function()
        if part:IsA("BasePart") then
            local f = firetouchinterest or firetouchinterest_unsafe
            if f then f(r, part, 0); task.wait(); f(r, part, 1) end
            part.CFrame = r.CFrame
        else
            part:PivotTo(r.CFrame)
        end
    end)
    return true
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
            local nb = math.max(12, S.collectRadius or 20)
            for _, o in ipairs(list) do
                local op = o.pos or getPos(o.part)
                if op and (op - info.pos).Magnitude <= nb then nei = nei + 1 end
            end
            local score = (nei + 1) / (info.dist + 10)
            if not bestScore or score > bestScore then bestScore = score; best = p end
        end
    end
    return best
end

local function nearestCoin() local l = getCoins(); return l[1] and l[1].part or nil end

-- movimento suave (RenderStepped) + coleta no raio/encostando
local function smartGo(part)
    local h = hum(); local r = hrp(); if not h or not r then return end
    local cr = math.max(4, S.collectRadius or 20)
    r.CanTouch = true
    r.CanCollide = false

    local basePos = getPos(part) or r.Position
    if S.method == "TP" then
        pcall(function() r.CFrame = CFrame.new(basePos + Vector3.new(0, 2.5, 0)) end)
        tryCollect(part); task.wait(0.05); tryCollect(part)
        blacklist[part] = tick() + 1.5
        return
    end
    if S.method == "Walk" then
        walkTo(part, function() return S.farm end)
        tryCollect(part)
        blacklist[part] = tick() + 1.5
        return
    end

    h.PlatformStand = true
    h.WalkSpeed = 0
    h.AutoRotate = false

    local function targetPos()
        local p = getPos(part) or basePos
        if S.underFarm then
            local baseY = (lastSafe and lastSafe.Position.Y) or p.Y
            return Vector3.new(p.X, baseY - (S.underDepth or 14), p.Z)
        end
        return p
    end

    -- voo por velocidade: contínuo, atravessa tudo (noclip), rápido
    local conn
    local moving = true
    conn = RunService.Heartbeat:Connect(function()
        if not moving then return end
        local cur = hrp()
        if not cur or not part.Parent then moving = false; return end
        local tp = targetPos()
        local delta = tp - cur.Position
        local dist = delta.Magnitude
        if dist < 3 then
            cur.AssemblyLinearVelocity = Vector3.zero
            return
        end
        cur.AssemblyLinearVelocity = delta.Unit * S.flySpeed
        local ch = char()
        if ch then
            for _, p in ipairs(ch:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end
    end)

    local start = os.clock()
    while S.farm and S.roundActive and os.clock() - start < 8 do
        local cur = hrp()
        if not cur or not part.Parent then break end
        local pcur = getPos(part)
        if not pcur then break end
        local realDist = (pcur - cur.Position).Magnitude
        if realDist < cr then
            tryCollect(part)
            task.wait(0.05)
            if not part.Parent then break end
        end
        if realDist < 3 then tryCollect(part); break end
        task.wait(0.03)
    end
    moving = false
    if conn then conn:Disconnect() end
    local rr = hrp(); if rr then rr.AssemblyLinearVelocity = Vector3.zero end
    if h then
        h.PlatformStand = false; h.WalkSpeed = S.walkSpeed; h.AutoRotate = true
        pcall(function() h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
    end
    if not part.Parent then blacklist[part] = tick() + 1.5 end
end

-- safe farm: achar assassino e esconder embaixo do mapa (ignora eu mesmo)
local function murdererRoots()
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

local function myRole()
    if toolHas(plr, {"knife"}) then return "ASSASSINO" end
    if toolHas(plr, {"gun","revolver","pistol"}) then return "XERIFE" end
    return "Inocente"
end

local function roleRoots(kind)
    local m, s = rolesSnapshot()
    local tbl = (kind == "sheriff") and s or m
    local out = {}
    for p in pairs(tbl) do
        if p ~= plr then
            local c = p.Character
            local r = c and c:FindFirstChild("HumanoidRootPart")
            if r then out[#out+1] = r end
        end
    end
    return out
end

-- combate: equipar arma e atacar alvo (usar só se você for o papel)
local function equipByName(names)
    local h = hum(); if not h then return nil end
    local c = char(); local bp = plr:FindFirstChild("Backpack")
    for _, n in ipairs(names) do
        local t = (c and c:FindFirstChild(n)) or (bp and bp:FindFirstChild(n))
        if t and t:IsA("Tool") then pcall(function() h:EquipTool(t) end); return t end
    end
    return nil
end
local function activateAll()
    local c = char(); if not c then return end
    for _, t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then pcall(function() t:Activate() end) end
    end
end
-- ameaça: assassino sempre; se eu for assassino, o xerife também
local function dangerRoots()
    local out = murdererRoots()
    if myRole() == "ASSASSINO" then
        for _, r in ipairs(roleRoots("sheriff")) do out[#out+1] = r end
    end
    return out
end
local function nearestDangerDist()
    local me = hrp(); if not me then return nil end
    local best
    for _, r in ipairs(dangerRoots()) do
        local d = (r.Position - me.Position).Magnitude
        if not best or d < best then best = d end
    end
    return best
end

local function hideUnder()
    S.hiding = true
    local h = hum()
    local me = hrp()
    local base = lastSafe and lastSafe.Position or (me and me.Position) or Vector3.zero
    local hidePos = Vector3.new(base.X, base.Y - math.max(20, S.underDepth or 20), base.Z)
    if me then me.Anchored = true end
    if h then h.PlatformStand = true; h.AutoRotate = false end
    local t0 = os.clock()
    while S.farm and os.clock() - t0 < 40 do
        local d = nearestDangerDist()
        if not d or d > S.dangerRadius * 1.6 then break end
        local cur = hrp()
        if cur then cur.CFrame = CFrame.new(hidePos) end
        task.wait(0.2)
    end
    local cur = hrp(); if cur then cur.Anchored = false end
    if h then h.PlatformStand = false; h.AutoRotate = true end
    S.hiding = false
    if lastSafe and S.farm then flyToPos(lastSafe.Position + Vector3.new(0, 3, 0), function() return S.farm end) end
end

-- auto-save: sobe ao topo da plataforma no início e salva o ponto
local function saveTop()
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

-- teleporte inteligente: só em perigo real, com cooldown e sem atrapalhar coleta
local function smartSave()
    local me = hrp(); if not me or not S.savePoint then return false end
    local now = os.clock()
    if now < (S.saveCooldown or 0) then return false end
    local l = getCoins()
    if l[1] and l[1].dist < 8 then return false end
    local d = nearestDangerDist()
    if not d or d > S.dangerRadius then return false end
    if (me.Position - S.savePoint).Magnitude < 8 then return false end
    pcall(function() me.CFrame = CFrame.new(S.savePoint) end)
    S.saveCooldown = now + 5
    return true
end

-- perigo real: exige aproximação (não só proximidade) para não surtar com scripts
local function updateDanger()
    local d = nearestDangerDist()
    if not d then
        S.threatLast = nil; S.threatStrikes = 0; return false
    end
    if d > S.dangerRadius * 1.3 then
        S.threatLast = d; S.threatStrikes = 0; return false
    end
    if S.threatLast and d < S.threatLast - 0.4 then
        S.threatStrikes = (S.threatStrikes or 0) + 1
    else
        S.threatStrikes = math.max(0, (S.threatStrikes or 0) - 1)
    end
    S.threatLast = d
    return (d < 14) or ((S.threatStrikes or 0) >= 3)
end

local function hasCoins()
    return #coinList() > 0
end
local function inRound()
    if findMap() then return true end
    if hasCoins() then return true end
    if next(murdererRoots()) then return true end
    if myRole() ~= "Inocente" then return true end
    return false
end
local function bagFull()
    local pg = plr:FindFirstChild("PlayerGui")
    local mg = pg and pg:FindFirstChild("MainGUI")
    local g = mg and mg:FindFirstChild("Game")
    local cb = g and g:FindFirstChild("CoinBags")
    if not cb then return false end
    for _, d in ipairs(cb:GetDescendants()) do
        if d:IsA("TextLabel") and d.Name == "Coins" and d.Text == "40" then return true end
    end
    return false
end

local function farmLoop()
    if not S.savePoint then pcall(saveTop) end
    while S.farm and S.roundActive do
        if bagFull() then task.wait(1) else
        local danger = S.safeFarm and updateDanger()
        if danger then
            if not smartSave() then task.wait(0.15) end
        else
            local coin = pickSmart()
            if coin then pcall(smartGo, coin); task.wait(S.delay)
            else task.wait(0.25) end
        end
        end
    end
end

-- supervisor: espera a partida começar (lobby -> sorteio -> round) e farma sozinho
task.spawn(function()
    while task.wait(1) do
        if S.farm then
            local ready = inRound()
            if ready then S.roundMiss = 0 else S.roundMiss = (S.roundMiss or 0) + 1 end
            if ready and not S.roundActive then
                S.roundActive = true
                S.savePoint = nil; S.saveCooldown = 0; S.threatLast = nil; S.threatStrikes = 0
                S.method = "Fly"; S.noclip = true; S.autoNoclip = true
                task.spawn(farmLoop)
                log("round detectado: farm iniciado")
            elseif S.roundActive and (S.roundMiss or 0) >= 4 then
                S.roundActive = false
                log("fora de round: aguardando")
            end
        else
            S.roundActive = false; S.roundMiss = 0
        end
    end
end)

-- ESP
local espFolder = Instance.new("Folder"); espFolder.Name = "NyxESP"; espFolder.Parent = Workspace
local espMap = {}
RunService.Heartbeat:Connect(function()
    if not S.esp then
        if next(espMap) then for _,hl in pairs(espMap) do hl:Destroy() end espMap = {} end
        return
    end
    for part in pairs(coins) do
        if part.Parent and not espMap[part] then
            local hl = Instance.new("Highlight")
            hl.FillColor = Color3.fromRGB(255,210,60); hl.FillTransparency = 0.5
            hl.OutlineColor = Color3.fromRGB(255,240,150); hl.Adornee = part; hl.Parent = espFolder
            espMap[part] = hl
        end
    end
    for part,hl in pairs(espMap) do if not part.Parent then hl:Destroy(); espMap[part] = nil end end
end)

-- PLAYER MARKS + ESP (billboard no PlayerGui + adornee na Head)
local pvMap = {}
local ROLE_COLOR = {
    ASSASSINO = Color3.fromRGB(255, 60, 60),
    XERIFE    = Color3.fromRGB(60, 140, 255),
    Inocente  = Color3.fromRGB(60, 220, 120),
}
local pgui = plr:WaitForChild("PlayerGui")

local function clearPv(rec)
    if rec.hl then rec.hl:Destroy() end
    if rec.bg then rec.bg:Destroy() end
end

RunService.Heartbeat:Connect(function()
    local murderer, sheriff, any = rolesSnapshot()
    local seen = {}
    local myPos = hrp() and hrp().Position or Vector3.zero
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
                if not rec then
                    rec = {}
                    pvMap[p] = rec
                end
                -- highlight (marcar)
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
                -- esp nameplate
                if S.espPlayers then
                    if not rec.bg or not rec.bg.Parent then
                        local bg = Instance.new("BillboardGui")
                        bg.Name = "NyxPV"
                        bg.Size = UDim2.new(0, 150, 0, 34)
                        bg.AlwaysOnTop = true
                        bg.StudsOffset = Vector3.new(0, 2.5, 0)
                        bg.Parent = pgui
                        local nameL = Instance.new("TextLabel")
                        nameL.Size = UDim2.new(1, 0, 0, 16); nameL.BackgroundTransparency = 1
                        nameL.Font = Enum.Font.GothamBold; nameL.TextSize = 13
                        nameL.TextStrokeTransparency = 0.6; nameL.Parent = bg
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
rolesSnapshot = function()
    local murderer, sheriff, any = {}, {}, false
    for _, p in ipairs(Players:GetPlayers()) do
        if toolHas(p, {"knife"}) then murderer[p] = true; any = true end
        if toolHas(p, {"gun","revolver","pistol"}) then sheriff[p] = true; any = true end
    end
    return murderer, sheriff, any
end

local function serverHop()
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

local DUMP_FILTER, DUMP_PARA = "", nil

local function fullPath(inst)
    local parts = {}
    local cur = inst
    while cur and cur ~= game do table.insert(parts, 1, cur.Name); cur = cur.Parent end
    return table.concat(parts, ".")
end
local function getRemotes()
    local out = {}
    local rs = game:GetService("ReplicatedStorage")
    for _, d in ipairs(rs:GetDescendants()) do
        if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then table.insert(out, d) end
    end
    pcall(function()
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then table.insert(out, d) end
        end
    end)
    return out
end
local function refreshDump()
    local list = {}
    for _, r in ipairs(getRemotes()) do
        local n = fullPath(r)
        if DUMP_FILTER == "" or n:lower():find(DUMP_FILTER:lower(), 1, true) then table.insert(list, n) end
    end
    table.sort(list)
    if DUMP_PARA then DUMP_PARA:SetDesc(#list .. " remotes\n" .. table.concat(list, "\n")) end
    return list
end
local function setClipboard(txt)
    if setclipboard then pcall(setclipboard, txt) else log("clipboard indisponivel") end
end
local function hookFireServer()
    local ok, err = pcall(function()
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local m = getnamecallmethod()
            if m == "FireServer" or m == "InvokeServer" then log("remote " .. m .. ": " .. fullPath(self)) end
            return old(self, ...)
        end)
    end)
    if ok then log("hook FireServer on") else log("hook falhou: " .. tostring(err)) end
end
local function dumpMap()
    local m = findMap()
    log("mapa: " .. (m and m:GetFullName() or "nenhum"))
    local c = coinContainer()
    log("coins: " .. (c and c:GetFullName() or "nenhum") .. " | total=" .. #coinList())
    log("placeId=" .. tostring(game.PlaceId) .. " jobId=" .. tostring(game.JobId))
end
local function dumpPlayers()
    local mu, sh, any = rolesSnapshot()
    for _, p in ipairs(Players:GetPlayers()) do
        local role = mu[p] and "murderer" or sh[p] and "sheriff" or (any and "innocent" or "?")
        local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        local pos = r and string.format("%.0f,%.0f,%.0f", r.Position.X, r.Position.Y, r.Position.Z) or "sem char"
        log(p.Name .. " | " .. role .. " | " .. pos)
    end
end
local function dumpTools()
    local c = char(); local bp = plr:FindFirstChild("Backpack")
    for _, cont in ipairs({c, bp}) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") then log("tool: " .. t.Name) end
            end
        end
    end
end

-- ================= UI BUILD =================
local Lib, Window, Tabs, playerPara

local LIB_URLS = {
    "https://cdn.jsdelivr.net/gh/whesleydev/nyx-ui@5fe97779a253c7dff35fdfc38032b48667af6aa1/nyxui.lua",
    "https://raw.githubusercontent.com/whesleydev/nyx-ui/main/nyxui.lua",
}

local function loadLib()
    local l
    for _, u in ipairs(LIB_URLS) do
        local ok, res = pcall(function() return loadstring(game:HttpGet(u))() end)
        if ok and res then l = res; break end
    end
    assert(l, "NyxUI nao carregou")
    return l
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
    if Window then pcall(function() Window:Destroy() end) end
    Window, Tabs, playerPara = nil, nil, nil
end

local function buildUI()
    Lib = loadLib()
    Window = Lib:Window({ Title = "Nyx", Version = "v8.0", Subtitle = "mm2 - mobile", Theme = S.theme })

    Tabs = {
        Farm   = Window:AddTab({ Title = tr("farm"),   Icon = "farm" }),
        Dump   = Window:AddTab({ Title = "Dump",        Icon = "dump" }),
        Player = Window:AddTab({ Title = tr("player"),  Icon = "player" }),
        Anti   = Window:AddTab({ Title = tr("anti"),    Icon = "anti" }),
        Mov    = Window:AddTab({ Title = tr("mov"),     Icon = "move" }),
        Misc   = Window:AddTab({ Title = "Misc",        Icon = "misc" }),
        Config = Window:AddTab({ Title = tr("config"),  Icon = "config" }),
        Logs   = Window:AddTab({ Title = "Logs",        Icon = "logs" }),
    }

    -- FARM
    local fg = Tabs.Farm:AddSection("Farm")
    fg:AddParagraph({ Title = "Farm inteligente", Content = "Liga e vai.\nFly + rota inteligente + noclip + safe, velocidade e coleta ja otimizadas (sem ban/kick)." })
    local fr = Tabs.Farm:AddSection("Auto")
    fr:AddToggle("AutoFarm", { Title = "Auto Farm", Default = S.farm }):OnChanged(function(v)
        S.farm = v
        log(v and "auto farm on" or "auto farm off")
    end)

    -- MOV
    local mg = Tabs.Mov:AddSection(tr("mov"))
    mg:AddInput("WS", { Title = tr("walkspeed"), Default = tostring(S.walkSpeed), Placeholder = "ex: 20" }):OnChanged(function(v) local n = tonumber(v); if n then S.walkSpeed = n; local h = hum(); if h then h.WalkSpeed = n end end end)
    mg:AddInput("JP", { Title = tr("jump"), Default = tostring(S.jumpPower), Placeholder = "ex: 50" }):OnChanged(function(v) local n = tonumber(v); if n then S.jumpPower = n; local h = hum(); if h then h.JumpPower = n end end end)

    -- MISC
    local xg = Tabs.Misc:AddSection("Misc")
    xg:AddToggle("Noclip", { Title = "Noclip (atravessar tudo)", Default = S.noclip }):OnChanged(function(v) S.noclip = v end)
    xg:AddToggle("ESP", { Title = "ESP Coin", Default = S.esp }):OnChanged(function(v) S.esp = v end)
    xg:AddToggle("FlyCoins", { Title = "Fly continuo", Default = S.flyCoins }):OnChanged(function(v)
        S.flyCoins = v
        if v then task.spawn(function() while S.flyCoins do local c = nearestCoin(); if c then flyTo(c, function() return S.flyCoins end) end; task.wait(0.1) end end) end
    end)

    local xcfg = Tabs.Misc:AddSection("Configuracoes (indisponivel no momento)")
    xcfg:AddParagraph({ Title = "Indisponivel no momento", Content = "O farm usa padroes otimizados automaticamente." })
    xcfg:AddDropdown("Method", { Title = tr("method"), Values = {"Fly","Walk","TP"}, Default = S.method }):OnChanged(function(v) S.method = v end)
    xcfg:AddInput("Speed", { Title = "Velocidade", Default = tostring(S.flySpeed), Placeholder = "ex: 120" }):OnChanged(function(v) local n = tonumber(v); if n then S.flySpeed = n end end)
    xcfg:AddInput("Delay", { Title = tr("delay"), Default = tostring(S.delay), Placeholder = "ex: 0.05" }):OnChanged(function(v) local n = tonumber(v); if n then S.delay = n end end)
    xcfg:AddInput("Range", { Title = tr("range"), Default = tostring(S.range), Placeholder = "ex: 250" }):OnChanged(function(v) local n = tonumber(v); if n then S.range = n end end)
    xcfg:AddInput("Collect", { Title = "Raio de coleta", Default = tostring(S.collectRadius), Placeholder = "ex: 22" }):OnChanged(function(v) local n = tonumber(v); if n then S.collectRadius = n end end)

    local xp = Tabs.Misc:AddSection("Protecao (assassino)")
    xp:AddToggle("UnderFarm", { Title = "Farm por baixo (coletar sob o mapa)", Default = S.underFarm }):OnChanged(function(v) S.underFarm = v end)
    xp:AddInput("UnderDepth", { Title = "Profundidade (por baixo)", Default = tostring(S.underDepth), Placeholder = "ex: 14" }):OnChanged(function(v) local n = tonumber(v); if n then S.underDepth = n end end)
    xp:AddToggle("SafeFarm", { Title = "Teleportar quando assassino vem", Default = S.safeFarm }):OnChanged(function(v) S.safeFarm = v end)
    xp:AddInput("Danger", { Title = "Raio de perigo", Default = tostring(S.dangerRadius), Placeholder = "ex: 55" }):OnChanged(function(v) local n = tonumber(v); if n then S.dangerRadius = n end end)

    -- DUMP (temporario: ferramenta de desenvolvimento)
    local dr = Tabs.Dump:AddSection("Remotes")
    dr:AddInput("DumpFilter", { Title = "Filtro", Default = "", Placeholder = "nome do remote" }):OnChanged(function(v)
        DUMP_FILTER = tostring(v or "")
        refreshDump()
    end)
    dr:AddButton({ Title = "Listar remotes", Callback = function()
        local l = refreshDump()
        Window:Notify({ Title = "Dump", Content = #l .. " remotes encontrados" })
    end })
    dr:AddButton({ Title = "Copiar lista", Callback = function()
        local l = refreshDump()
        setClipboard(table.concat(l, "\n"))
    end })
    dr:AddToggle("HookFS", { Title = "Hook: logar FireServer", Default = false }):OnChanged(function(v)
        if v then hookFireServer() else log("hook FireServer: off (relog para desligar)") end
    end)
    DUMP_PARA = dr:AddParagraph({ Title = "Remotes", Content = "clique em Listar remotes" })

    local dd = Tabs.Dump:AddSection("Dump completo")
    dd:AddButton({ Title = "Dump mapa", Callback = function() dumpMap() end })
    dd:AddButton({ Title = "Dump jogadores", Callback = function() dumpPlayers() end })
    dd:AddButton({ Title = "Dump ferramentas", Callback = function() dumpTools() end })
    dd:AddButton({ Title = "Dump tudo", Callback = function()
        dumpMap(); dumpPlayers(); dumpTools()
    end })
    dd:AddButton({ Title = "Copiar dump", Callback = function() setClipboard(table.concat(LOGS, "\n")) end })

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
    pr:AddButton({ Title = "Trocar de servidor", Callback = serverHop })

    -- CONFIG
    local cg = Tabs.Config:AddSection(tr("config"))
    cg:AddDropdown("Theme", { Title = tr("theme"), Values = Lib.Themes, Default = S.theme }):OnChanged(function(v)
        S.theme = v; pcall(function() Window:SetTheme(v) end)
    end)

    local langNames, langMap = {}, {}
    for _, l in ipairs(LANGS) do table.insert(langNames, l.n); langMap[l.n] = l.k end
    cg:AddDropdown("Lang", { Title = tr("language"), Values = langNames, Default = "Portugues" }):OnChanged(function(v)
        local code = langMap[v]
        if code and code ~= S.lang then
            S.lang = code
            task.defer(function()
                destroyUI(); task.wait(0.3)
                local ok, err = pcall(buildUI)
                if not ok then log("UI erro: " .. tostring(err)) end
            end)
        end
    end)

    local cr = Tabs.Config:AddSection("+")
    cr:AddToggle("Acrylic", { Title = tr("acrylic"), Default = S.acrylic }):OnChanged(function(v)
        S.acrylic = v; pcall(function() Window:SetGlass(v) end)
    end)
    cr:AddButton({ Title = "Fechar / Close", Callback = function() pcall(function() Window:SetVisible(false) end) end })

    local lg = Tabs.Logs:AddSection("Logs")
    LOGS_PARA = lg:AddParagraph({ Title = "Eventos", Content = table.concat(LOGS, "\n") })
    lg:AddButton({ Title = "Limpar logs", Callback = function()
        LOGS = {}; if LOGS_PARA then LOGS_PARA:SetDesc("") end
    end })

    task.defer(function() refreshPlayers() end)
end

-- status pill
task.spawn(function()
    while task.wait(1) do
        if Window then
            local txt = "idle"
            if S.farm then txt = S.roundActive and "farm: round" or "farm: esperando" end
            pcall(function() Window:SetStatus(txt, S.farm) end)
        end
    end
end)

-- refresh de players independente de rebuild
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
    btn.BackgroundColor3 = Color3.fromRGB(26, 16, 42)
    btn.Text = "N"
    btn.TextColor3 = Color3.fromRGB(168, 85, 247)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 20
    btn.AutoButtonColor = false
    btn.Active = true
    btn.Draggable = true
    btn.Parent = sg
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(168, 85, 247)
    st.Thickness = 1.5
    st.Transparency = 0.3
    st.Parent = btn

    btn.MouseButton1Click:Connect(function()
        if Window then Window:SetVisible(not Window:IsVisible()) end
    end)
end

applyAntiKick()
makeFloating()
local okUI, errUI = pcall(buildUI)
if okUI then
    log("UI ok | tabs: " .. tostring(#Window._tabs))
else
    log("UI erro: " .. tostring(errUI))
    warn("[Nyx] UI erro: " .. tostring(errUI))
end
log("Nyx Hub pronto")

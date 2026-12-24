--[[
    MM2 Farm | Fluent UI
    Executors: Delta / Fluxus / Hydrogen / Codex (Android)
    Loadstring: loadstring(game:HttpGet("https://raw.githubusercontent.com/whesleydev/mm2-farm/main/mm2farm.lua"))()
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")

local plr = Players.LocalPlayer
local plrGui = plr:WaitForChild("PlayerGui")

local CONFIG = {
    coinRange    = 30,
    collectDelay = 0.35,
    walkSpeed    = 22,
    antiAfk      = true,
    autoRejoin   = true,
    farming      = false,
}

-- ============ UI CORE ============
local gui = Instance.new("ScreenGui")
gui.Name = "MM2FarmUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = plrGui

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 300, 0, 420)
main.Position = UDim2.new(0.5, -150, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(45, 45, 55)
stroke.Thickness = 1
stroke.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 44)
titleBar.BackgroundTransparency = 1
titleBar.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "MM2 Farm"
title.TextColor3 = Color3.fromRGB(240, 240, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = titleBar

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 28, 0, 28)
close.Position = UDim2.new(1, -38, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
close.Text = "-"
close.TextColor3 = Color3.fromRGB(200, 200, 210)
close.Font = Enum.Font.GothamBold
close.TextSize = 20
close.Parent = titleBar
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() gui.Enabled = not gui.Enabled end)

local content = Instance.new("ScrollingFrame")
content.Size = UDim2.new(1, -20, 1, -56)
content.Position = UDim2.new(0, 10, 0, 48)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 3
content.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 70)
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 4)
pad.Parent = content

-- ============ COMPONENTS ============

local function makeSection(text)
    local f = Instance.new("TextLabel")
    f.Size = UDim2.new(1, 0, 0, 26)
    f.BackgroundTransparency = 1
    f.Text = text:upper()
    f.TextColor3 = Color3.fromRGB(120, 120, 140)
    f.Font = Enum.Font.GothamBold
    f.TextSize = 11
    f.TextXAlignment = Enum.TextXAlignment.Left
    f.Parent = content
    return f
end

local function makeToggle(label, key, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = content
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(225, 225, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local track = Instance.new("Frame")
    track.Size = UDim2.new(0, 40, 0, 22)
    track.Position = UDim2.new(1, -52, 0.5, -11)
    track.BackgroundColor3 = CONFIG[key] and Color3.fromRGB(80, 140, 255) or Color3.fromRGB(50, 50, 58)
    track.Parent = btn
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = CONFIG[key] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(245, 245, 250)
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    btn.MouseButton1Click:Connect(function()
        CONFIG[key] = not CONFIG[key]
        if CONFIG[key] then
            track.BackgroundColor3 = Color3.fromRGB(80, 140, 255)
            knob.Position = UDim2.new(1, -19, 0.5, -8)
        else
            track.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
            knob.Position = UDim2.new(0, 3, 0.5, -8)
        end
        if callback then callback(CONFIG[key]) end
    end)
    return btn
end

local function makeSlider(label, key, min, max, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 58)
    f.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    f.BorderSizePixel = 0
    f.Parent = content
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -24, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 8)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. "  -  " .. CONFIG[key]
    lbl.TextColor3 = Color3.fromRGB(225, 225, 235)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local bar = Instance.new("TextButton")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 40)
    bar.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = f
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((CONFIG[key]-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80, 140, 255)
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false

    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * rel + 0.5)
        CONFIG[key] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        lbl.Text = label .. "  -  " .. val
        if callback then callback(val) end
    end

    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(i.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            update(i.Position.X)
        end
    end)
    return f
end

local function makeButton(label, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Color3.fromRGB(80, 140, 255)
    b.Text = label
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.AutoButtonColor = false
    b.Parent = content
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function log(msg)
    print("[MM2 Farm] " .. msg)
end

-- ============ FARM LOGIC ============

local function collectCoins()
    local c = plr.Character
    if not c then return end
    local hrp = c:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if not CONFIG.farming then break end
        if obj:IsA("BasePart") and obj.Name:lower():find("coin") then
            local dist = (obj.Position - hrp.Position).Magnitude
            if dist <= CONFIG.coinRange then
                hrp.CFrame = obj.CFrame + Vector3.new(0, 3, 0)
                task.wait(CONFIG.collectDelay)
            end
        end
    end
end

plr.Idled:Connect(function()
    if not CONFIG.antiAfk then return end
    VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
end)

plr.CharacterRemoving:Connect(function()
    if not CONFIG.autoRejoin then return end
    task.wait(2)
    TeleportService:Teleport(game.PlaceId, plr)
end)

-- ============ BUILD UI ============

makeSection("Farm")
makeSlider("Coin Range", "coinRange", 10, 100)
makeSlider("Collect Delay", "collectDelay", 0.1, 2.0)
makeSlider("Walk Speed", "walkSpeed", 16, 60, function(v)
    local c = plr.Character
    if c then c:FindFirstChild("Humanoid").WalkSpeed = v end
end)

makeSection("Automation")
makeToggle("Anti AFK", "antiAfk")
makeToggle("Auto Rejoin", "autoRejoin")

makeSection("Actions")
makeButton("Start Farm", function()
    if CONFIG.farming then return end
    CONFIG.farming = true
    log("farm iniciado")
    spawn(function()
        while CONFIG.farming do
            collectCoins()
            task.wait(0.1)
        end
    end)
end)

makeButton("Stop Farm", function()
    CONFIG.farming = false
    log("farm parado")
end)

print("[MM2 Farm] Fluent UI carregada")

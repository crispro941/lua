-- ═══════════════════════════════════════════
-- LucianoHub · Custom v12 (terminado)
-- LocalScript en StarterPlayerScripts
-- ═══════════════════════════════════════════
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local lp = Players.LocalPlayer
local mouse = lp:GetMouse()

local RED = Color3.fromRGB(255, 0, 90)
local PURPLE = Color3.fromRGB(170, 0, 255)
local DARK = Color3.fromRGB(12, 10, 20)
local DARK2 = Color3.fromRGB(20, 14, 32)

local cfg = {
    esp = false, tracers = true, names = true, hpBar = true,
    fullbright = false, rainbow = false,
    speed = 16, jumpPower = 50, walkEnabled = false, jumpEnabled = false,
    noclip = false, antiAFK = true,
    thickness = 2, transparency = 0,
    espObjetos = false, espEntidades = false, vidaInf = false, freecam = false,
}
local cached = {}
local applied = {}
local toggleSetters = {}
local currentTab = nil

-- ─── Utilidades UI ─────────────────────────
local function corner(f, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = f; return c
end
local function stroke(f, col, th)
    local s = Instance.new("UIStroke"); s.Color = col; s.Thickness = th; s.Parent = f; return s
end

-- ─── GUI base ──────────────────────────────
local gui = Instance.new("ScreenGui")
gui.Name = "LucianoHub"; gui.ResetOnSpawn = false
gui.DisplayOrder = 999999; gui.IgnoreGuiInset = true
gui.Parent = lp:WaitForChild("PlayerGui")

-- Botón flotante
local floatBtn = Instance.new("TextButton")
floatBtn.AnchorPoint = Vector2.new(0, 1)
floatBtn.Size = UDim2.new(0, 64, 0, 64)
floatBtn.Position = UDim2.new(0, 12, 1, -12)
floatBtn.BackgroundColor3 = DARK
floatBtn.Text = "LH"; floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 18; floatBtn.TextColor3 = RED
floatBtn.BorderSizePixel = 0; floatBtn.Parent = gui
corner(floatBtn, 32)
local fs = stroke(floatBtn, PURPLE, 3)
task.spawn(function()
    while floatBtn.Parent do
        TweenService:Create(fs, TweenInfo.new(0.8), {Transparency = 0}):Play(); task.wait(0.8)
        TweenService:Create(fs, TweenInfo.new(0.8), {Transparency = 0.5}):Play(); task.wait(0.8)
    end
end)

-- Ventana principal con blur de fondo
local blur = Instance.new("BlurEffect")
blur.Size = 0; blur.Parent = Lighting

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.new(0, 640, 0, 420)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = DARK; main.BorderSizePixel = 0
main.Visible = false; main.Parent = gui
corner(main, 14)
stroke(main, PURPLE, 2).Transparency = 0.4
local uiScale = Instance.new("UIScale"); uiScale.Parent = main
main.Size = UDim2.new(0, 0, 0, 0) -- animación de apertura

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 220, 0, 34); title.Position = UDim2.new(0, 14, 0, 4)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold
title.TextSize = 20; title.TextColor3 = RED
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "⚔ LucianoHub v12"; title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 220, 0, 16); subtitle.Position = UDim2.new(0, 14, 0, 28)
subtitle.BackgroundTransparency = 1; subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11; subtitle.TextColor3 = PURPLE
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Text = "Luciano Tapia · custom v12"; subtitle.Parent = main

local dragZone = Instance.new("Frame")
dragZone.Size = UDim2.new(0.5, 0, 0, 34)
dragZone.Position = UDim2.new(0.25, 0, 0, 0)
dragZone.BackgroundTransparency = 1; dragZone.Parent = main

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 118, 1, -96)
sidebar.Position = UDim2.new(0, 8, 0, 48)
sidebar.BackgroundColor3 = DARK2; sidebar.BorderSizePixel = 0
sidebar.Parent = main; corner(sidebar, 10)

-- Botón cerrar (X)
local closeBtn = Instance.new("TextButton")
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -8, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 20, 40)
closeBtn.Text = "✕"; closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14; closeBtn.TextColor3 = RED
closeBtn.BorderSizePixel = 0; closeBtn.Parent = main
corner(closeBtn, 8)
closeBtn.MouseButton1Click:Connect(function()
    floatBtn.Text = "LH"
    TweenService:Create(main, TweenInfo.new(0.25), {Size = UDim2.new(0, 0, 0, 0)}):Play()
    TweenService:Create(blur, TweenInfo.new(0.25), {Size = 0}):Play()
    task.wait(0.25); main.Visible = false
end)

-- Contenido con 2 columnas
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -142, 1, -56)
content.Position = UDim2.new(0, 134, 0, 48)
content.BackgroundTransparency = 1; content.Parent = main

local function makeCol(pos)
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(0.5, -6, 1, 0); sf.Position = pos
    sf.BackgroundTransparency = 1; sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3; sf.Parent = content
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6); lay.Parent = sf
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4); pad.Parent = sf
    lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sf.CanvasSize = UDim2.new(0, 0, 0, lay.AbsoluteContentSize.Y + 8)
    end)
    return sf
end
local colL = makeCol(UDim2.new(0, 0, 0, 0))
local colR = makeCol(UDim2.new(0.5, 6, 0, 0))

-- ─── Constructores ─────────────────────────
local function makeToggle(parent, text, state, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = DARK2; row.BorderSizePixel = 0
    row.Parent = parent; corner(row, 8)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -52, 1, 0)
    label.BackgroundTransparency = 1; label.Font = Enum.Font.Gotham
    label.TextSize = 12; label.TextColor3 = Color3.fromRGB(230, 225, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = text; label.Parent = row
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 40, 0, 20); btn.Position = UDim2.new(1, -46, 0.5, -10)
    btn.BackgroundColor3 = state and RED or Color3.fromRGB(40, 34, 54)
    btn.Text = ""; btn.BorderSizePixel = 0; btn.Parent = row
    corner(btn, 10)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.BorderSizePixel = 0
    knob.Parent = btn; corner(knob, 7)
    local function set(v)
        state = v
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = state and RED or Color3.fromRGB(40, 34, 54)}):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)}):Play()
    end
    btn.MouseButton1Click:Connect(function() set(not state); cb(state) end)
    return set
end

local function makeSlider(parent, text, min, max, value, fmt, cb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = DARK2; row.BorderSizePixel = 0
    row.Parent = parent; corner(row, 8)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -10, 0, 18); label.Position = UDim2.new(0, 8, 0, 2)
    label.BackgroundTransparency = 1; label.Font = Enum.Font.Gotham
    label.TextSize = 12; label.TextColor3 = Color3.fromRGB(230, 225, 240)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = text .. ": " .. fmt(value); label.Parent = row
    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 6); track.Position = UDim2.new(0, 8, 0, 28)
    track.BackgroundColor3 = Color3.fromRGB(40, 34, 54); track.BorderSizePixel = 0
    track.Parent = row; corner(track, 3)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = PURPLE; fill.BorderSizePixel = 0
    fill.Parent = track; corner(fill, 3)
    local dragging = false
    local function upd(x)
        local r = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = min + (max - min) * r
        fill.Size = UDim2.new(r, 0, 1, 0)
        label.Text = text .. ": " .. fmt(v); cb(v)
    end
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; upd(i.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            upd(i.Position.X)
        end
    end)
end

local function makeBtn(parent, text, color, cb)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32); btn.BackgroundColor3 = color
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 13
    btn.TextColor3 = Color3.new(1, 1, 1); btn.Text = text
    btn.BorderSizePixel = 0; btn.Parent = parent; corner(btn, 8)
    btn.MouseButton1Click:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {Size = UDim2.new(0.95, 0, 0, 32)}):Play()
        task.wait(0.1)
        TweenService:Create(btn, TweenInfo.new(0.1), {Size = UDim2.new(1, 0, 0, 32)}):Play()
        cb()
    end)
end

local function header(parent, text)
    local h = Instance.new("TextLabel")
    h.Size = UDim2.new(1, 0, 0, 20); h.BackgroundTransparency = 1
    h.Font = Enum.Font.GothamBold; h.TextSize = 12; h.TextColor3 = PURPLE
    h.TextXAlignment = Enum.TextXAlignment.Left; h.Text = text
    h.Parent = parent
end

-- ─── Jugadores ─────────────────────────────
local function refresh()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then list[#list + 1] = p end
    end
    cached = list
end
refresh()
Players.PlayerAdded:Connect(refresh)
Players.PlayerRemoving:Connect(function(p)
    refresh()
    local d = applied[p]
    if d then d.tag:Destroy(); d.tracer:Destroy(); applied[p] = nil end
end)

-- ─── ESP ───────────────────────────────────
local function applyEffect(p)
    if applied[p] then return end
    local char = p.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local tag = Instance.new("BillboardGui")
    tag.Size = UDim2.new(0, 100, 0, 44)
    tag.StudsOffset = Vector3.new(0, 3, 0)
    tag.AlwaysOnTop = true; tag.Adornee = root; tag.Parent = gui
    local nameText = Instance.new("TextLabel")
    nameText.Size = UDim2.new(1, 0, 0, 16); nameText.BackgroundTransparency = 1
    nameText.Font = Enum.Font.GothamBold; nameText.TextSize = 14
    nameText.TextColor3 = RED; nameText.TextStrokeTransparency = 0
    nameText.Text = p.Name; nameText.Parent = tag
    local distText = Instance.new("TextLabel")
    distText.Size = UDim2.new(1, 0, 0, 14); distText.Position = UDim2.new(0, 0, 0, 14)
    distText.BackgroundTransparency = 1; distText.Font = Enum.Font.Gotham
    distText.TextSize = 12; distText.TextColor3 = Color3.new(1, 1, 1)
    distText.TextStrokeTransparency = 0; distText.Parent = tag
    local hpBar = Instance.new("Frame")
    hpBar.Size = UDim2.new(0, 60, 0, 4); hpBar.Position = UDim2.new(0.5, -30, 0, 32)
    hpBar.BackgroundColor3 = Color3.fromRGB(40, 34, 54); hpBar.BorderSizePixel = 0
    hpBar.Parent = tag; corner(hpBar, 2)
    local hpFill = Instance.new("Frame")
    hpFill.Size = UDim2.new(1, 0, 1, 0); hpFill.BackgroundColor3 = RED
    hpFill.BorderSizePixel = 0; hpFill.Parent = hpBar; corner(hpFill, 2)
    local tracer = Instance.new("Frame")
    tracer.AnchorPoint = Vector2.new(0, 0.5)
    tracer.BackgroundColor3 = PURPLE; tracer.BorderSizePixel = 0
    tracer.Visible = false; tracer.Parent = gui
    applied[p] = {tag = tag, nameText = nameText, distText = distText, hpFill = hpFill, tracer = tracer}
end

-- ─── Noclip ────────────────────────────────
RunService.Stepped:Connect(function()
    if cfg.noclip and lp.Character then
        for _, part in ipairs(lp.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end
end)

-- ─── Anti-AFK ──────────────────────────────
lp.Idled:Connect(function()
    if cfg.antiAFK then
        local vu = lp:GetMouse()
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton2(vu.X, vu.Y)
    end
end)

-- ─── Doors: ESP de objetos y entidades ─────
local espCarpetas = {}
local function espObj(part, color, texto)
    if not part:IsA("BasePart") then return end
    local caja = Instance.new("BoxHandleAdornment")
    caja.Adornee = part
    caja.Size = part.Size + Vector3.new(0.1, 0.1, 0.1)
    caja.Color3 = color
    caja.AlwaysOnTop = true
    caja.ZIndex = 5
    caja.Parent = part
    local nom = Instance.new("BillboardGui")
    nom.Size = UDim2.new(0, 100, 0, 20)
    nom.StudsOffset = Vector3.new(0, part.Size.Y / 2 + 0.5, 0)
    nom.AlwaysOnTop = true
    nom.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = texto
    lbl.TextColor3 = color
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.Parent = nom
    table.insert(espCarpetas, caja)
    table.insert(espCarpetas, nom)
end

local function limpiarESP()
    for _, o in ipairs(espCarpetas) do pcall(function() o:Destroy() end) end
    espCarpetas = {}
end

local nombresObjetos = { "Key", "GoldKey", "Lever", "Lamp", "Flashlight", "Battery", "Crucifix", "Vitamin", "Lockpick", "Bookshelf", "SkeletonKey", "Ladder", "Scissors", "Fork", "Oil", "Candle", "Lighter", "GoldBar", "Money" }
local nombresEntidades = { "Rush", "RushMovingEntity", "Ambush", "AmbushMovingEntity", "Screech", "Seek", "Eyes", "Halt", "Figure", "Flesh", "Giggle", "Lookman" }

local function escanearDoors()
    limpiarESP()
    if cfg.espObjetos then
        for _, d in ipairs(workspace:GetDescendants()) do
            for _, n in ipairs(nombresObjetos) do
                if d.Name == n or d.Name:match("^" .. n) then
                    espObj(d, Color3.fromRGB(255, 215, 0), d.Name)
                    break
                end
            end
        end
    end
    if cfg.espEntidades then
        for _, d in ipairs(workspace:GetDescendants()) do
            for _, n in ipairs(nombresEntidades) do
                if d.Name == n or d.Name:match(n) then
                    espObj(d, Color3.fromRGB(255, 60, 60), d.Name)
                    break
                end
            end
        end
    end
end

-- ─── Doors: vida infinita ─────────────────
local function aplicarVidaInf()
    local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.MaxHealth = 1000000; hum.Health = 1000000 end
end

-- ─── Doors: ir a la siguiente puerta ───────
local function siguientePuerta()
    local mejor, dist = nil, math.huge
    for _, d in ipairs(workspace:GetDescendants()) do
        if (d.Name == "Door" or d.Name == "Door1" or d.Name:match("Door%d")) and d:IsA("BasePart") then
            local dd = (d.Position - Camera.CFrame.Position).Magnitude
            if dd > 3 and dd < dist then mejor, dist = d, dd end
        end
    end
    if mejor then
        local char = lp.Character
        local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
        if root then
            root.CFrame = mejor.CFrame * CFrame.new(0, 0, -3)
        end
    end
end

-- ─── Doors: freecam ────────────────────────
local fcPos, fcYaw, fcPitch
local function activarFreecam()
    fcPos = Camera.CFrame.Position
    local _, ry, rp = Camera.CFrame:ToEulerAnglesYXZ()
    fcYaw, fcPitch = ry, rp
    Camera.CameraType = Enum.CameraType.Scriptable
    Camera.FieldOfView = 70
end
local function desactivarFreecam()
    Camera.CameraType = Enum.CameraType.Custom
    Camera.FieldOfView = 70
end

-- ─── Tabs ──────────────────────────────────
local tabs = {}
local tabOrder = {{"Visual", 1}, {"Movimiento", 2}, {"Jugadores", 3}, {"Doors", 4}, {"Info", 5}}
local buildTab

local function selectTab(name)
    currentTab = name
    for n, b in pairs(tabs) do
        b.BackgroundColor3 = n == name and RED or Color3.fromRGB(30, 22, 46)
        b.TextColor3 = n == name and Color3.new(1, 1, 1) or Color3.fromRGB(200, 190, 220)
    end
    buildTab(name)
end

local function clearCol(c)
    for _, ch in ipairs(c:GetChildren()) do
        if ch:IsA("Frame") or ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
    end
end

buildTab = function(name)
    clearCol(colL); clearCol(colR)
    if name == "Visual" then
        toggleSetters.esp = makeToggle(colL, "👁 ESP", cfg.esp, function(v) cfg.esp = v end)
        toggleSetters.tracers = makeToggle(colL, "📏 TRACERS", cfg.tracers, function(v) cfg.tracers = v end)
        toggleSetters.names = makeToggle(colL, "🏷 NOMBRES + DIST.", cfg.names, function(v) cfg.names = v end)
        toggleSetters.hpBar = makeToggle(colL, "❤ BARRA DE VIDA", cfg.hpBar, function(v) cfg.hpBar = v end)
        toggleSetters.rainbow = makeToggle(colL, "🌈 ARCOÍRIS", cfg.rainbow, function(v) cfg.rainbow = v end)
        toggleSetters.fullbright = makeToggle(colR, "💡 FULLBRIGHT", cfg.fullbright, function(v)
            cfg.fullbright = v
            if v then
                Lighting.Ambient = Color3.fromRGB(178, 178, 178)
                Lighting.Brightness = 2
                Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
            else
                Lighting.Ambient = Color3.fromRGB(70, 70, 70)
                Lighting.Brightness = 1
                Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
            end
        end)
        makeSlider(colR, "GROSOR TRACER", 1, 6, cfg.thickness, function(v) return v .. " px" end, function(v) cfg.thickness = v end)
    elseif name == "Movimiento" then
        toggleSetters.walkEnabled = makeToggle(colL, "🏃 CAMBIAR VELOCIDAD", cfg.walkEnabled, function(v)
            cfg.walkEnabled = v
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = v and cfg.speed or 16 end
        end)
        makeSlider(colL, "VELOCIDAD", 10, 200, cfg.speed, function(v) return tostring(math.floor(v)) end, function(v)
            cfg.speed = math.floor(v)
            if cfg.walkEnabled then
                local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = cfg.speed end
            end
        end)
        toggleSetters.jumpEnabled = makeToggle(colL, "🦘 CAMBIAR SALTO", cfg.jumpEnabled, function(v)
            cfg.jumpEnabled = v
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum then hum.UseJumpPower = true; hum.JumpPower = v and cfg.jumpPower or 50 end
        end)
        makeSlider(colL, "SALTO", 20, 300, cfg.jumpPower, function(v) return tostring(math.floor(v)) end, function(v)
            cfg.jumpPower = math.floor(v)
            if cfg.jumpEnabled then
                local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.UseJumpPower = true; hum.JumpPower = cfg.jumpPower end
            end
        end)
        toggleSetters.noclip = makeToggle(colR, "👻 NOCLIP", cfg.noclip, function(v) cfg.noclip = v end)
        toggleSetters.antiAFK = makeToggle(colR, "⏰ ANTI-AFK", cfg.antiAFK, function(v) cfg.antiAFK = v end)
        makeBtn(colR, "🔄 REAPARECER", PURPLE, function()
            if lp.Character then lp.Character:BreakJoints() end
        end)
    elseif name == "Jugadores" then
        header(colL, "TELETRANSPORTE")
        local tpAll = makeBtn(colL, "TP A TODOS (UNO POR UNO)", RED, function()
            for _, p in ipairs(cached) do
                local tRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if tRoot and root then
                    root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
                    task.wait(0.4)
                end
            end
        end)
        tpAll.Size = UDim2.new(1, 0, 0, 32)
        header(colR, "TP A JUGADOR")
        for _, p in ipairs(cached) do
            makeBtn(colR, "TP a " .. p.Name, Color3.fromRGB(60, 40, 90), function()
                local tRoot = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
                if tRoot and root then root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3) end
            end)
        end
    elseif name == "Doors" then
        toggleSetters.espObjetos = makeToggle(colL, "🔑 ESP OBJETOS Y LLAVES", cfg.espObjetos, function(v)
            cfg.espObjetos = v
            if not v and not cfg.espEntidades then limpiarESP() end
        end)
        toggleSetters.espEntidades = makeToggle(colL, "👻 ESP ENTIDADES", cfg.espEntidades, function(v)
            cfg.espEntidades = v
            if not v and not cfg.espObjetos then limpiarESP() end
        end)
        toggleSetters.vidaInf = makeToggle(colL, "❤ VIDA INFINITA", cfg.vidaInf, function(v)
            cfg.vidaInf = v
            if v then aplicarVidaInf() end
        end)
        toggleSetters.freecam = makeToggle(colR, "🎥 FREECAM", cfg.freecam, function(v)
            cfg.freecam = v
            if v then activarFreecam() else desactivarFreecam() end
        end)
        makeBtn(colR, "🚪 IR A LA SIGUIENTE PUERTA", RED, siguientePuerta)
        header(colL, "FREECAM: WASD · Shift sube · Ctrl baja · rueda velocidad")
    elseif name == "Info" then
        header(colL, "INFO DE JUGADORES")
        local infoLabel = Instance.new("TextLabel")
        infoLabel.Size = UDim2.new(1, 0, 0, 220)
        infoLabel.BackgroundTransparency = 1; infoLabel.Font = Enum.Font.Gotham
        infoLabel.TextSize = 11; infoLabel.TextColor3 = Color3.fromRGB(230, 225, 240)
        infoLabel.TextXAlignment = Enum.TextXAlignment.Left
        infoLabel.TextYAlignment = Enum.TextYAlignment.Top
        infoLabel.TextWrapped = true; infoLabel.Text = "cargando..."
        infoLabel.Parent = colL
        task.spawn(function()
            while currentTab == "Info" and infoLabel.Parent do
                local lines = {}
                for _, p in ipairs(cached) do
                    local char = p.Character
                    local hum = char and char:FindFirstChildOfClass("Humanoid")
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    local dist = "?"
                    if root and lp.Character then
                        local r = lp.Character:FindFirstChild("HumanoidRootPart")
                        if r then dist = math.floor((r.Position - root.Position).Magnitude) .. " m" end
                    end
                    lines[#lines + 1] = p.Name .. " | vida: " .. (hum and math.floor(hum.Health) or "?") .. "/" .. (hum and math.floor(hum.MaxHealth) or "?") .. " | dist: " .. dist .. " | equipo: " .. (p.Team and p.Team.Name or "sin equipo")
                end
                infoLabel.Text = table.concat(lines, "\n")
                task.wait(0.5)
            end
        end)
    end
end

for _, t in ipairs(tabOrder) do
    local name, idx = t[1], t[2]
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -12, 0, 32)
    btn.Position = UDim2.new(0, 6, 0, 6 + (idx - 1) * 38)
    btn.BackgroundColor3 = Color3.fromRGB(30, 22, 46)
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(200, 190, 220); btn.Text = name
    btn.BorderSizePixel = 0; btn.Parent = sidebar; corner(btn, 8)
    tabs[name] = btn
    btn.MouseButton1Click:Connect(function() selectTab(name) end)
end

-- ─── Loop principal ────────────────────────
local lastDist = 0
RunService.RenderStepped:Connect(function()
    local now = tick()
    if cfg.rainbow then
        cfg.color = Color3.fromHSV((now * 0.3) % 1, 1, 1)
    end
    -- freecam
    if cfg.freecam then
        local delta = UserInputService:GetMouseDelta()
        fcYaw = fcYaw - delta.X * 0.003
        fcPitch = math.clamp(fcPitch - delta.Y * 0.003, -1.5, 1.5)
        local frente = Vector3.new(-math.sin(fcYaw), 0, -math.cos(fcYaw))
        local derecha = Vector3.new(math.cos(fcYaw), 0, -math.sin(fcYaw))
        local dir = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + frente end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - frente end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - derecha end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + derecha end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then fcPos = fcPos + dir.Unit * 30 * dt end
        Camera.CFrame = CFrame.new(fcPos) * CFrame.Angles(fcPitch, fcYaw, 0)
    end
    -- vida infinita continua
    if cfg.vidaInf then
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
    end
    if not cfg.esp then
        for _, d in pairs(applied) do d.tag.Enabled = false; d.tracer.Visible = false end
        return
    end
    local vp = Camera.ViewportSize
    local halfX = vp.X * 0.5
    local camPos = Camera.CFrame.Position
    local doDist = now - lastDist > 0.25
    if doDist then lastDist = now end
    for _, p in ipairs(cached) do
        local d = applied[p]
        if not d then
            if p.Character then applyEffect(p) end
            d = applied[p]
        end
        if d then
            local char = p.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if root then
                local screen, onScreen = Camera:WorldToViewportPoint(root.Position)
                if onScreen then
                    d.tag.Enabled = cfg.names or cfg.hpBar
                    d.nameText.Visible = cfg.names
                    d.hpBar.Visible = cfg.hpBar
                    d.tracer.Visible = cfg.tracers
                    d.tracer.BackgroundColor3 = cfg.rainbow and cfg.color or PURPLE
                    d.nameText.TextColor3 = cfg.rainbow and cfg.color or RED
                    if doDist then
                        d.distText.Text = math.floor((root.Position - camPos).Magnitude) .. " m"
                    end
                    if cfg.tracers then
                        local goal = Vector2.new(screen.X, screen.Y)
                        local start = Vector2.new(halfX, vp.Y)
                        local len = (goal - start).Magnitude
                        d.tracer.Position = UDim2.new(0, start.X, 0, start.Y)
                        d.tracer.Rotation = math.deg(math.atan2(goal.Y - start.Y, goal.X - start.X))
                        d.tracer.Size = UDim2.new(0, len, 0, cfg.thickness)
                    end
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and d.hpFill then
                        local r = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
                        d.hpFill.Size = UDim2.new(r, 0, 1, 0)
                        d.hpFill.BackgroundColor3 = r > 0.5 and RED or (r > 0.25 and Color3.fromRGB(255, 140, 0) or Color3.fromRGB(255, 40, 40))
                    end
                else
                    d.tag.Enabled = false
                    d.tracer.Visible = false
                end
            end
        end
    end
end)

-- ─── Escaneo periódico de Doors ────────────
task.spawn(function()
    while task.wait(1.5) do
        if cfg.espObjetos or cfg.espEntidades then escanearDoors() end
    end
end)

-- ─── Apertura / cierre ──────────────────────
local dragging = false
local dragStart, startPos
dragZone.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true; dragStart = i.Position; startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

floatBtn.MouseButton1Click:Connect(function()
    if main.Visible then
        TweenService:Create(main, TweenInfo.new(0.25), {Size = UDim2.new(0, 0, 0, 0)}):Play()
        TweenService:Create(blur, TweenInfo.new(0.25), {Size = 0}):Play()
        floatBtn.Text = "LH"
        task.wait(0.25); main.Visible = false
    else
        main.Visible = true
        floatBtn.Text = "✕"
        main.Position = UDim2.new(0.5, 0, 0.5, 0)
        TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 640, 0, 420)}):Play()
        TweenService:Create(blur, TweenInfo.new(0.25), {Size = 20}):Play()
    end
end)

selectTab("Visual")

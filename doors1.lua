-- Doors Hub v2 · ligero + gamma · para Delta
local RS = game:GetService("ReplicatedStorage")
local WS = workspace
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera

if _G.DoorsHub then pcall(function() _G.DoorsHub:Destroy() end) end
_G.DoorsHub = Instance.new("Folder")

local cfg = {
    llaves = false, armarios = false, objetos = false, entidades = false, puertas = false,
    aviso = true, vidaInf = false, freecam = false, espJugadores = false, gamma = false,
}

-- ══════════ GUI ══════════
local gui = Instance.new("ScreenGui")
gui.Name = "DoorsHub"; gui.ResetOnSpawn = false; gui.DisplayOrder = 999
gui.Parent = lp:WaitForChild("PlayerGui")

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 56, 0, 56); floatBtn.Position = UDim2.new(0, 14, 1, -70)
floatBtn.BackgroundColor3 = Color3.fromRGB(140, 50, 200)
floatBtn.Font = Enum.Font.GothamBold; floatBtn.TextSize = 22; floatBtn.TextColor3 = Color3.new(1,1,1)
floatBtn.Text = "🚪"; floatBtn.BorderSizePixel = 0; floatBtn.Active = true; floatBtn.Draggable = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local win = Instance.new("Frame")
win.AnchorPoint = Vector2.new(0.5, 0.5); win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.Size = UDim2.new(0, 560, 0, 380)
win.BackgroundColor3 = Color3.fromRGB(16, 13, 24); win.BorderSizePixel = 0
win.Visible = false; win.Active = true; win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", win); stroke.Color = Color3.fromRGB(140, 50, 200); stroke.Transparency = 0.4

local function resize()
    local vp = cam.ViewportSize
    win.Size = UDim2.new(0, math.min(560, vp.X * 0.85), 0, math.min(380, vp.Y * 0.85))
end
resize()
cam:GetPropertyChangedSignal("ViewportSize"):Connect(resize)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 40); top.BackgroundTransparency = 1; top.Parent = win
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0); title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 215, 0); title.Text = "🚪 DOORS HUB v2"
title.Parent = top
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30); closeBtn.Position = UDim2.new(1, -38, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 80); closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14; closeBtn.TextColor3 = Color3.new(1,1,1); closeBtn.Text = "✕"
closeBtn.BorderSizePixel = 0; closeBtn.Parent = top
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -50); body.Position = UDim2.new(0, 10, 0, 44)
body.BackgroundTransparency = 1; body.Parent = win
local side = Instance.new("Frame")
side.Size = UDim2.new(0, 130, 1, 0); side.BackgroundTransparency = 1; side.Parent = body
local sideLayout = Instance.new("UIListLayout", side); sideLayout.Padding = UDim.new(0, 6)
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, 0); content.Position = UDim2.new(0, 135, 0, 0)
content.BackgroundTransparency = 1; content.Parent = body

local pages, sideBtns = {}, {}
local function page(name, icon)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0); f.BackgroundTransparency = 1
    f.BorderSizePixel = 0; f.ScrollBarThickness = 4; f.Visible = false; f.Parent = content
    local l = Instance.new("UIListLayout", f); l.Padding = UDim.new(0, 6)
    local p = Instance.new("UIPadding", f); p.PaddingBottom = UDim.new(0, 8)
    pages[name] = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.fromRGB(200, 190, 220)
    b.Text = icon .. "  " .. name; b.BorderSizePixel = 0; b.Parent = side
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    sideBtns[name] = b
    b.MouseButton1Click:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n == name) end
        for n, bt in pairs(sideBtns) do
            bt.BackgroundColor3 = (n == name) and Color3.fromRGB(120, 40, 160) or Color3.fromRGB(28, 22, 42)
        end
    end)
    return f
end

local function toggle(padre, texto, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32); b.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.fromRGB(210, 200, 230)
    b.Text = "✗  " .. texto; b.BorderSizePixel = 0; b.Parent = padre
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = (cfg[key] and "✓  " or "✗  ") .. texto
        b.BackgroundColor3 = cfg[key] and Color3.fromRGB(120, 40, 160) or Color3.fromRGB(28, 22, 42)
        if cb then cb(cfg[key]) end
    end)
    return b
end

local function action(padre, texto, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32); b.BackgroundColor3 = Color3.fromRGB(70, 30, 120)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.new(1,1,1)
    b.Text = texto; b.BorderSizePixel = 0; b.Parent = padre
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(cb)
    return b
end

local espP = page("ESP", "👁")
local jugP = page("Jugadores", "👥")
local movP = page("Movimiento", "🏃")
local gfxP = page("Gráficos", "🎨")
local infP = page("Info", "ℹ")

-- ══════════ ESP LIGERO (con caché) ══════════
local espObjs = {}      -- part -> adornos
local cache = {}       -- grupo -> {parts ya vistos}
local MAX_ESP = 120     -- límite de cajas para no ahogar el PC

local grupos = {
    llaves = { color = Color3.fromRGB(255, 215, 0), nombres = { "Key", "GoldKey", "SkeletonKey", "Llave" } },
    armarios = { color = Color3.fromRGB(80, 200, 255), nombres = { "Locker", "Wardrobe", "Armario", "Closet" } },
    objetos = { color = Color3.fromRGB(120, 255, 120), nombres = { "Flashlight", "Battery", "Lamp", "Crucifix", "Vitamin", "Lockpick", "Bookshelf", "Ladder", "Scissors", "Lighter", "Oil", "Candle", "Lever" } },
    entidades = { color = Color3.fromRGB(255, 60, 60), nombres = { "Rush", "Ambush", "Screech", "Seek", "Eyes", "Halt", "Figure", "Flesh", "Giggle", "Lookman" } },
    puertas = { color = Color3.fromRGB(200, 120, 255), nombres = { "Door" } },
}

local function limpiarESP()
    for part, o in pairs(espObjs) do
        pcall(function() o[1]:Destroy(); o[2]:Destroy() end)
    end
    espObjs = {}
end

local function esp(part, color, texto)
    if not part:IsA("BasePart") or espObjs[part] then return end
    local caja = Instance.new("BoxHandleAdornment")
    caja.Adornee = part; caja.Size = part.Size + Vector3.new(0.15, 0.15, 0.15)
    caja.Color3 = color; caja.AlwaysOnTop = true; caja.ZIndex = 5; caja.Parent = part
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 130, 0, 22); bb.StudsOffset = Vector3.new(0, part.Size.Y/2 + 0.6, 0)
    bb.AlwaysOnTop = true; bb.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.3; lbl.Text = texto; lbl.Parent = bb
    espObjs[part] = {caja, bb}
end

local function escanear()
    limpiarESP()
    local total = 0
    for key, g in pairs(grupos) do
        if cfg[key] and total < MAX_ESP then
            cache[key] = cache[key] or {}
            local vistos = cache[key]
            for _, d in ipairs(WS:GetDescendants()) do
                if total >= MAX_ESP then break end
                for _, n in ipairs(g.nombres) do
                    if d.Name == n or d.Name:match("^" .. n) then
                        if not vistos[d] then
                            vistos[d] = true
                            esp(d, g.color, d.Name)
                            total = total + 1
                        end
                        break
                    end
                end
            end
        end
    end
    if cfg.espJugadores then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= lp and pl.Character then
                local root = pl.Character:FindFirstChild("HumanoidRootPart")
                if root then esp(root, Color3.fromRGB(255, 120, 200), pl.Name) end
            end
        end
    end
end

toggle(espP, "🔑 Solo llaves", "llaves", escanear)
toggle(espP, "🚪 Solo armarios", "armarios", escanear)
toggle(espP, "📦 Solo objetos", "objetos", escanear)
toggle(espP, "👻 Solo entidades", "entidades", escanear)
toggle(espP, "🚶 Solo puertas", "puertas", escanear)
toggle(espP, "⚠ Aviso de entidades", "aviso")
action(espP, "🔄 Escanear ahora", function() cache = {}; escanear() end)

-- ══════════ JUGADORES ══════════
toggle(jugP, "👥 ESP jugadores", "espJugadores", escanear)
action(jugP, "🎯 TP al más cercano", function()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local mejor, dist = nil, math.huge
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= lp and pl.Character then
            local r = pl.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - root.Position).Magnitude
                if d < dist then mejor, dist = r, d end
            end
        end
    end
    if mejor then root.CFrame = mejor.CFrame * CFrame.new(0, 0, 3) end
end)

-- ══════════ MOVIMIENTO ══════════
toggle(movP, "❤ Vida infinita", "vidaInf")
toggle(movP, "🎥 Freecam (WASD)", "freecam", function(on)
    if on then
        fcPos = cam.CFrame.Position
        local _, ry, rp = cam.CFrame:ToEulerAnglesYXZ()
        fcYaw, fcPitch = ry, rp
        cam.CameraType = Enum.CameraType.Scriptable
    else
        cam.CameraType = Enum.CameraType.Custom
    end
end)
action(movP, "🚪 Ir a la siguiente puerta", function()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local mejor, dist = nil, 0
    for _, d in ipairs(WS:GetDescendants()) do
        if (d.Name == "Door" or d.Name:match("^Door%d")) and d:IsA("BasePart") then
            local dd = (d.Position - root.Position).Magnitude
            if dd > 10 and dd < 400 and dd > dist then mejor, dist = d, dd end
        end
    end
    if mejor then root.CFrame = mejor.CFrame * CFrame.new(0, 0, -4) end
end)

-- ══════════ GRÁFICOS (gamma) ══════════
local gammaGuardado = { brightness = Lighting.Brightness, cc = nil }
toggle(gfxP, "☀ Gamma / Fullbright", "gamma", function(on)
    if on then
        gammaGuardado.brightness = Lighting.Brightness
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        local cc = Lighting:FindFirstChild("DoorsHubCC")
        if not cc then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "DoorsHubCC"
            cc.Brightness = 0.15
            cc.Contrast = 0.15
            cc.Saturation = 0.2
            cc.Parent = Lighting
        end
        cc.Enabled = true
    else
        Lighting.Brightness = gammaGuardado.brightness or 2
        local cc = Lighting:FindFirstChild("DoorsHubCC")
        if cc then cc.Enabled = false end
    end
end)
toggle(gfxP, "🌑 Sin niebla", "niebla", function(on)
    if on then
        gammaGuardado.fog = Lighting.FogEnd
        Lighting.FogEnd = 100000
    else
        Lighting.FogEnd = gammaGuardado.fog or 60
    end
end)

-- ══════════ INFO ══════════
local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, 0, 0, 200); infoLbl.BackgroundTransparency = 1
infoLbl.Font = Enum.Font.Gotham; infoLbl.TextSize = 13
infoLbl.TextColor3 = Color3.fromRGB(200, 190, 220); infoLbl.TextXAlignment = Enum.TextXAlignment.Left
infoLbl.TextYAlignment = Enum.TextYAlignment.Top; infoLbl.Text = "Cargando..."
infoLbl.Parent = infP
task.spawn(function()
    while task.wait(1) do
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        infoLbl.Text = string.format("Jugador: %s\nVida: %s/%s\nCajas ESP activas: %d",
            lp.Name,
            hum and math.floor(hum.Health) or "?",
            hum and math.floor(hum.MaxHealth) or "?",
            #espObjs)
    end
end)

pages["ESP"].Visible = true
sideBtns["ESP"].BackgroundColor3 = Color3.fromRGB(120, 40, 160)

-- ══════════ AVISO DE ENTIDADES (ligero) ══════════
local avisoGui = Instance.new("TextLabel")
avisoGui.AnchorPoint = Vector2.new(0.5, 0); avisoGui.Position = UDim2.new(0.5, 0, 0, 50)
avisoGui.Size = UDim2.new(0, 320, 0, 42)
avisoGui.BackgroundColor3 = Color3.fromRGB(140, 25, 25); avisoGui.BackgroundTransparency = 0.2
avisoGui.Font = Enum.Font.GothamBold; avisoGui.TextSize = 17; avisoGui.TextColor3 = Color3.new(1,1,1)
avisoGui.TextStrokeTransparency = 0.5; avisoGui.Visible = false; avisoGui.Parent = gui
Instance.new("UICorner", avisoGui).CornerRadius = UDim.new(0, 10)

task.spawn(function()
    while task.wait(0.5) do
        if not cfg.aviso then avisoGui.Visible = false
        else
            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local closest, dist = nil, math.huge
                for _, d in ipairs(WS:GetDescendants()) do
                    if d.Name:match("Rush") or d.Name:match("Ambush") or d.Name:match("Seek") or d.Name:match("Eyes") or d.Name:match("Halt") or d.Name:match("Figure") then
                        local p = d:IsA("BasePart") and d.Position or (d:IsA("Model") and d.PrimaryPart and d.PrimaryPart.Position)
                        if p then
                            local dd = (p - root.Position).Magnitude
                            if dd < dist then closest, dist = d, dd end
                        end
                    end
                end
                if closest and dist < 80 then
                    avisoGui.Visible = true
                    avisoGui.Text = "⚠ " .. closest.Name .. " a " .. math.floor(dist) .. " m"
                    avisoGui.BackgroundColor3 = dist < 30 and Color3.fromRGB(220, 30, 30) or Color3.fromRGB(170, 95, 20)
                else
                    avisoGui.Visible = false
                end
            end
        end
    end
end)

-- ══════════ VIDA INFINITA ══════════
task.spawn(function()
    while task.wait(0.5) do
        if cfg.vidaInf then
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
        end
    end
end)

-- ══════════ FREECAM ══════════
local fcPos, fcYaw, fcPitch
task.spawn(function()
    while task.wait() do
        if cfg.freecam then
            local delta = UIS:GetMouseDelta()
            fcYaw = fcYaw - delta.X * 0.003
            fcPitch = math.clamp(fcPitch - delta.Y * 0.003, -1.5, 1.5)
            local frente = Vector3.new(-math.sin(fcYaw), 0, -math.cos(fcYaw))
            local derecha = Vector3.new(math.cos(fcYaw), 0, -math.sin(fcYaw))
            local dir = Vector3.new(0, 0, 0)
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + frente end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - frente end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - derecha end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + derecha end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then fcPos = fcPos + dir.Unit * 30 * task.wait() end
            cam.CFrame = CFrame.new(fcPos) * CFrame.Angles(fcPitch, fcYaw, 0)
        end
    end
end)

-- ══════════ ESCANEO PERIÓDICO LENTO (8s, no 1.5s) ══════════
task.spawn(function()
    while task.wait(8) do
        if cfg.llaves or cfg.armarios or cfg.objetos or cfg.entidades or cfg.puertas or cfg.espJugadores then
            escanear()
        end
    end
end)

-- ══════════ ABRIR/CERRAR ══════════
local function abrir()
    resize()
    win.Visible = not win.Visible
    floatBtn.Visible = not win.Visible
end
floatBtn.MouseButton1Click:Connect(abrir)
closeBtn.MouseButton1Click:Connect(abrir)
UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.Period then abrir() end
end)
-- Doors Hub v2 · ligero + gamma · para Delta
local RS = game:GetService("ReplicatedStorage")
local WS = workspace
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera

if _G.DoorsHub then pcall(function() _G.DoorsHub:Destroy() end) end
_G.DoorsHub = Instance.new("Folder")

local cfg = {
    llaves = false, armarios = false, objetos = false, entidades = false, puertas = false,
    aviso = true, vidaInf = false, freecam = false, espJugadores = false, gamma = false,
}

-- ══════════ GUI ══════════
local gui = Instance.new("ScreenGui")
gui.Name = "DoorsHub"; gui.ResetOnSpawn = false; gui.DisplayOrder = 999
gui.Parent = lp:WaitForChild("PlayerGui")

local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0, 56, 0, 56); floatBtn.Position = UDim2.new(0, 14, 1, -70)
floatBtn.BackgroundColor3 = Color3.fromRGB(140, 50, 200)
floatBtn.Font = Enum.Font.GothamBold; floatBtn.TextSize = 22; floatBtn.TextColor3 = Color3.new(1,1,1)
floatBtn.Text = "🚪"; floatBtn.BorderSizePixel = 0; floatBtn.Active = true; floatBtn.Draggable = true
floatBtn.Parent = gui
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(1, 0)

local win = Instance.new("Frame")
win.AnchorPoint = Vector2.new(0.5, 0.5); win.Position = UDim2.new(0.5, 0, 0.5, 0)
win.Size = UDim2.new(0, 560, 0, 380)
win.BackgroundColor3 = Color3.fromRGB(16, 13, 24); win.BorderSizePixel = 0
win.Visible = false; win.Active = true; win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", win); stroke.Color = Color3.fromRGB(140, 50, 200); stroke.Transparency = 0.4

local function resize()
    local vp = cam.ViewportSize
    win.Size = UDim2.new(0, math.min(560, vp.X * 0.85), 0, math.min(380, vp.Y * 0.85))
end
resize()
cam:GetPropertyChangedSignal("ViewportSize"):Connect(resize)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 40); top.BackgroundTransparency = 1; top.Parent = win
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0); title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 215, 0); title.Text = "🚪 DOORS HUB v2"
title.Parent = top
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30); closeBtn.Position = UDim2.new(1, -38, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 80); closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14; closeBtn.TextColor3 = Color3.new(1,1,1); closeBtn.Text = "✕"
closeBtn.BorderSizePixel = 0; closeBtn.Parent = top
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -20, 1, -50); body.Position = UDim2.new(0, 10, 0, 44)
body.BackgroundTransparency = 1; body.Parent = win
local side = Instance.new("Frame")
side.Size = UDim2.new(0, 130, 1, 0); side.BackgroundTransparency = 1; side.Parent = body
local sideLayout = Instance.new("UIListLayout", side); sideLayout.Padding = UDim.new(0, 6)
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -140, 1, 0); content.Position = UDim2.new(0, 135, 0, 0)
content.BackgroundTransparency = 1; content.Parent = body

local pages, sideBtns = {}, {}
local function page(name, icon)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0); f.BackgroundTransparency = 1
    f.BorderSizePixel = 0; f.ScrollBarThickness = 4; f.Visible = false; f.Parent = content
    local l = Instance.new("UIListLayout", f); l.Padding = UDim.new(0, 6)
    local p = Instance.new("UIPadding", f); p.PaddingBottom = UDim.new(0, 8)
    pages[name] = f
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.fromRGB(200, 190, 220)
    b.Text = icon .. "  " .. name; b.BorderSizePixel = 0; b.Parent = side
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    sideBtns[name] = b
    b.MouseButton1Click:Connect(function()
        for n, pg in pairs(pages) do pg.Visible = (n == name) end
        for n, bt in pairs(sideBtns) do
            bt.BackgroundColor3 = (n == name) and Color3.fromRGB(120, 40, 160) or Color3.fromRGB(28, 22, 42)
        end
    end)
    return f
end

local function toggle(padre, texto, key, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32); b.BackgroundColor3 = Color3.fromRGB(28, 22, 42)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.fromRGB(210, 200, 230)
    b.Text = "✗  " .. texto; b.BorderSizePixel = 0; b.Parent = padre
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        b.Text = (cfg[key] and "✓  " or "✗  ") .. texto
        b.BackgroundColor3 = cfg[key] and Color3.fromRGB(120, 40, 160) or Color3.fromRGB(28, 22, 42)
        if cb then cb(cfg[key]) end
    end)
    return b
end

local function action(padre, texto, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 32); b.BackgroundColor3 = Color3.fromRGB(70, 30, 120)
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = Color3.new(1,1,1)
    b.Text = texto; b.BorderSizePixel = 0; b.Parent = padre
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(cb)
    return b
end

local espP = page("ESP", "👁")
local jugP = page("Jugadores", "👥")
local movP = page("Movimiento", "🏃")
local gfxP = page("Gráficos", "🎨")
local infP = page("Info", "ℹ")

-- ══════════ ESP LIGERO (con caché) ══════════
local espObjs = {}      -- part -> adornos
local cache = {}       -- grupo -> {parts ya vistos}
local MAX_ESP = 120     -- límite de cajas para no ahogar el PC

local grupos = {
    llaves = { color = Color3.fromRGB(255, 215, 0), nombres = { "Key", "GoldKey", "SkeletonKey", "Llave" } },
    armarios = { color = Color3.fromRGB(80, 200, 255), nombres = { "Locker", "Wardrobe", "Armario", "Closet" } },
    objetos = { color = Color3.fromRGB(120, 255, 120), nombres = { "Flashlight", "Battery", "Lamp", "Crucifix", "Vitamin", "Lockpick", "Bookshelf", "Ladder", "Scissors", "Lighter", "Oil", "Candle", "Lever" } },
    entidades = { color = Color3.fromRGB(255, 60, 60), nombres = { "Rush", "Ambush", "Screech", "Seek", "Eyes", "Halt", "Figure", "Flesh", "Giggle", "Lookman" } },
    puertas = { color = Color3.fromRGB(200, 120, 255), nombres = { "Door" } },
}

local function limpiarESP()
    for part, o in pairs(espObjs) do
        pcall(function() o[1]:Destroy(); o[2]:Destroy() end)
    end
    espObjs = {}
end

local function esp(part, color, texto)
    if not part:IsA("BasePart") or espObjs[part] then return end
    local caja = Instance.new("BoxHandleAdornment")
    caja.Adornee = part; caja.Size = part.Size + Vector3.new(0.15, 0.15, 0.15)
    caja.Color3 = color; caja.AlwaysOnTop = true; caja.ZIndex = 5; caja.Parent = part
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 130, 0, 22); bb.StudsOffset = Vector3.new(0, part.Size.Y/2 + 0.6, 0)
    bb.AlwaysOnTop = true; bb.Parent = part
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.3; lbl.Text = texto; lbl.Parent = bb
    espObjs[part] = {caja, bb}
end

local function escanear()
    limpiarESP()
    local total = 0
    for key, g in pairs(grupos) do
        if cfg[key] and total < MAX_ESP then
            cache[key] = cache[key] or {}
            local vistos = cache[key]
            for _, d in ipairs(WS:GetDescendants()) do
                if total >= MAX_ESP then break end
                for _, n in ipairs(g.nombres) do
                    if d.Name == n or d.Name:match("^" .. n) then
                        if not vistos[d] then
                            vistos[d] = true
                            esp(d, g.color, d.Name)
                            total = total + 1
                        end
                        break
                    end
                end
            end
        end
    end
    if cfg.espJugadores then
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= lp and pl.Character then
                local root = pl.Character:FindFirstChild("HumanoidRootPart")
                if root then esp(root, Color3.fromRGB(255, 120, 200), pl.Name) end
            end
        end
    end
end

toggle(espP, "🔑 Solo llaves", "llaves", escanear)
toggle(espP, "🚪 Solo armarios", "armarios", escanear)
toggle(espP, "📦 Solo objetos", "objetos", escanear)
toggle(espP, "👻 Solo entidades", "entidades", escanear)
toggle(espP, "🚶 Solo puertas", "puertas", escanear)
toggle(espP, "⚠ Aviso de entidades", "aviso")
action(espP, "🔄 Escanear ahora", function() cache = {}; escanear() end)

-- ══════════ JUGADORES ══════════
toggle(jugP, "👥 ESP jugadores", "espJugadores", escanear)
action(jugP, "🎯 TP al más cercano", function()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local mejor, dist = nil, math.huge
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= lp and pl.Character then
            local r = pl.Character:FindFirstChild("HumanoidRootPart")
            if r then
                local d = (r.Position - root.Position).Magnitude
                if d < dist then mejor, dist = r, d end
            end
        end
    end
    if mejor then root.CFrame = mejor.CFrame * CFrame.new(0, 0, 3) end
end)

-- ══════════ MOVIMIENTO ══════════
toggle(movP, "❤ Vida infinita", "vidaInf")
toggle(movP, "🎥 Freecam (WASD)", "freecam", function(on)
    if on then
        fcPos = cam.CFrame.Position
        local _, ry, rp = cam.CFrame:ToEulerAnglesYXZ()
        fcYaw, fcPitch = ry, rp
        cam.CameraType = Enum.CameraType.Scriptable
    else
        cam.CameraType = Enum.CameraType.Custom
    end
end)
action(movP, "🚪 Ir a la siguiente puerta", function()
    local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local mejor, dist = nil, 0
    for _, d in ipairs(WS:GetDescendants()) do
        if (d.Name == "Door" or d.Name:match("^Door%d")) and d:IsA("BasePart") then
            local dd = (d.Position - root.Position).Magnitude
            if dd > 10 and dd < 400 and dd > dist then mejor, dist = d, dd end
        end
    end
    if mejor then root.CFrame = mejor.CFrame * CFrame.new(0, 0, -4) end
end)

-- ══════════ GRÁFICOS (gamma) ══════════
local gammaGuardado = { brightness = Lighting.Brightness, cc = nil }
toggle(gfxP, "☀ Gamma / Fullbright", "gamma", function(on)
    if on then
        gammaGuardado.brightness = Lighting.Brightness
        Lighting.Brightness = 3
        Lighting.ClockTime = 14
        local cc = Lighting:FindFirstChild("DoorsHubCC")
        if not cc then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "DoorsHubCC"
            cc.Brightness = 0.15
            cc.Contrast = 0.15
            cc.Saturation = 0.2
            cc.Parent = Lighting
        end
        cc.Enabled = true
    else
        Lighting.Brightness = gammaGuardado.brightness or 2
        local cc = Lighting:FindFirstChild("DoorsHubCC")
        if cc then cc.Enabled = false end
    end
end)
toggle(gfxP, "🌑 Sin niebla", "niebla", function(on)
    if on then
        gammaGuardado.fog = Lighting.FogEnd
        Lighting.FogEnd = 100000
    else
        Lighting.FogEnd = gammaGuardado.fog or 60
    end
end)

-- ══════════ INFO ══════════
local infoLbl = Instance.new("TextLabel")
infoLbl.Size = UDim2.new(1, 0, 0, 200); infoLbl.BackgroundTransparency = 1
infoLbl.Font = Enum.Font.Gotham; infoLbl.TextSize = 13
infoLbl.TextColor3 = Color3.fromRGB(200, 190, 220); infoLbl.TextXAlignment = Enum.TextXAlignment.Left
infoLbl.TextYAlignment = Enum.TextYAlignment.Top; infoLbl.Text = "Cargando..."
infoLbl.Parent = infP
task.spawn(function()
    while task.wait(1) do
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        infoLbl.Text = string.format("Jugador: %s\nVida: %s/%s\nCajas ESP activas: %d",
            lp.Name,
            hum and math.floor(hum.Health) or "?",
            hum and math.floor(hum.MaxHealth) or "?",
            #espObjs)
    end
end)

pages["ESP"].Visible = true
sideBtns["ESP"].BackgroundColor3 = Color3.fromRGB(120, 40, 160)

-- ══════════ AVISO DE ENTIDADES (ligero) ══════════
local avisoGui = Instance.new("TextLabel")
avisoGui.AnchorPoint = Vector2.new(0.5, 0); avisoGui.Position = UDim2.new(0.5, 0, 0, 50)
avisoGui.Size = UDim2.new(0, 320, 0, 42)
avisoGui.BackgroundColor3 = Color3.fromRGB(140, 25, 25); avisoGui.BackgroundTransparency = 0.2
avisoGui.Font = Enum.Font.GothamBold; avisoGui.TextSize = 17; avisoGui.TextColor3 = Color3.new(1,1,1)
avisoGui.TextStrokeTransparency = 0.5; avisoGui.Visible = false; avisoGui.Parent = gui
Instance.new("UICorner", avisoGui).CornerRadius = UDim.new(0, 10)

task.spawn(function()
    while task.wait(0.5) do
        if not cfg.aviso then avisoGui.Visible = false
        else
            local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local closest, dist = nil, math.huge
                for _, d in ipairs(WS:GetDescendants()) do
                    if d.Name:match("Rush") or d.Name:match("Ambush") or d.Name:match("Seek") or d.Name:match("Eyes") or d.Name:match("Halt") or d.Name:match("Figure") then
                        local p = d:IsA("BasePart") and d.Position or (d:IsA("Model") and d.PrimaryPart and d.PrimaryPart.Position)
                        if p then
                            local dd = (p - root.Position).Magnitude
                            if dd < dist then closest, dist = d, dd end
                        end
                    end
                end
                if closest and dist < 80 then
                    avisoGui.Visible = true
                    avisoGui.Text = "⚠ " .. closest.Name .. " a " .. math.floor(dist) .. " m"
                    avisoGui.BackgroundColor3 = dist < 30 and Color3.fromRGB(220, 30, 30) or Color3.fromRGB(170, 95, 20)
                else
                    avisoGui.Visible = false
                end
            end
        end
    end
end)

-- ══════════ VIDA INFINITA ══════════
task.spawn(function()
    while task.wait(0.5) do
        if cfg.vidaInf then
            local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health < hum.MaxHealth then hum.Health = hum.MaxHealth end
        end
    end
end)

-- ══════════ FREECAM ══════════
local fcPos, fcYaw, fcPitch
task.spawn(function()
    while task.wait() do
        if cfg.freecam then
            local delta = UIS:GetMouseDelta()
            fcYaw = fcYaw - delta.X * 0.003
            fcPitch = math.clamp(fcPitch - delta.Y * 0.003, -1.5, 1.5)
            local frente = Vector3.new(-math.sin(fcYaw), 0, -math.cos(fcYaw))
            local derecha = Vector3.new(math.cos(fcYaw), 0, -math.sin(fcYaw))
            local dir = Vector3.new(0, 0, 0)
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + frente end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - frente end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - derecha end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + derecha end
            if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
            if dir.Magnitude > 0 then fcPos = fcPos + dir.Unit * 30 * task.wait() end
            cam.CFrame = CFrame.new(fcPos) * CFrame.Angles(fcPitch, fcYaw, 0)
        end
    end
end)

-- ══════════ ESCANEO PERIÓDICO LENTO (8s, no 1.5s) ══════════
task.spawn(function()
    while task.wait(8) do
        if cfg.llaves or cfg.armarios or cfg.objetos or cfg.entidades or cfg.puertas or cfg.espJugadores then
            escanear()
        end
    end
end)

-- ══════════ ABRIR/CERRAR ══════════
local function abrir()
    resize()
    win.Visible = not win.Visible
    floatBtn.Visible = not win.Visible
end
floatBtn.MouseButton1Click:Connect(abrir)
closeBtn.MouseButton1Click:Connect(abrir)
UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.Period then abrir() end
end)

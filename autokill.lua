-- FREE FIRE ZONE MAX - HUB
-- Botón abajo a la izquierda: "Script activo". Clic = abre/cierra el menú.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- ============ ESTADO ============
local estado = {
    autoKill = true,
    autoReload = true,
    esp = true,
    velocidad = 16,
    salto = 50,
}

-- ============ INTERFAZ ============
local gui = Instance.new("ScreenGui")
gui.Name = "FFZMaxHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Botón activar
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 130, 0, 34)
btn.Position = UDim2.new(0, 10, 1, -44)
btn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
btn.TextColor3 = Color3.fromRGB(0, 255, 120)
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.Text = "Script activo"
btn.Active = true
btn.Draggable = true
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

-- Menú
local menu = Instance.new("Frame")
menu.Size = UDim2.new(0, 220, 0, 300)
menu.Position = UDim2.new(0, 10, 0.5, -150)
menu.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
menu.Visible = false
menu.Active = true
menu.Draggable = true
menu.Parent = gui
Instance.new("UICorner", menu).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", menu).Color = Color3.fromRGB(0, 255, 120)

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, 0, 0, 32)
titulo.BackgroundTransparency = 1
titulo.TextColor3 = Color3.fromRGB(255, 255, 255)
titulo.Font = Enum.Font.GothamBold
titulo.TextSize = 15
titulo.Text = "FF ZONE MAX"
titulo.Parent = menu

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = menu
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.PaddingTop = UDim.new(0, 4)
pad.Parent = menu

-- Botón del menú (toggle)
local function crearBoton(texto, orden, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 34)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.Gotham
    b.TextSize = 14
    b.Text = texto
    b.LayoutOrder = orden
    b.Parent = menu
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    b.MouseButton1Click:Connect(fn)
    return b
end

-- ============ FUNCIONES ============

-- 1. AUTO KILL: dispara solo al enemigo más cercano
local function enemigoCercano()
    local masCerca, dist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local d = (p.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    dist, masCerca = d, p
                end
            end
        end
    end
    return masCerca
end

-- 2. AUTO RECARGA: aprieta R cada 3 a 3.5 segundos
task.spawn(function()
    while true do
        task.wait(math.random(30, 35) / 10) -- 3.0 a 3.5 segundos
        if estado.autoReload then
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(0, 0))
            VirtualUser:Button2Down(Vector2.new(0, 0))
            game:GetService("VirtualInputManager"):SendKeyEvent(true, Enum.KeyCode.R, false, game)
            task.wait(0.05)
            game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.R, false, game)
        end
    end
end)

-- 3. TELETRANSPORTE al enemigo más cercano
local function teleAlCercano()
    local e = enemigoCercano()
    if e and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        player.Character.HumanoidRootPart.CFrame = e.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
    end
end

-- 4. ESP: resaltado de enemigos
local espCarpeta = Instance.new("Folder")
espCarpeta.Name = "ESP"
espCarpeta.Parent = gui

local function actualizarESP()
    espCarpeta:ClearAllChildren()
    if not estado.esp then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local caja = Instance.new("BoxHandleAdornment")
            caja.Size = p.Character:GetPivot().Scale -- tamaño base
            caja.Size = Vector3.new(4, 6, 2)
            caja.Adornee = p.Character
            caja.AlwaysOnTop = true
            caja.ZIndex = 5
            caja.Color3 = Color3.fromRGB(255, 60, 60)
            caja.Transparency = 0.4
            caja.Parent = espCarpeta
        end
    end
end

-- 5. VELOCIDAD Y SALTO
local function aplicarStats()
    if player.Character then
        local hum = player.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = estado.velocidad
            hum.JumpPower = estado.salto
        end
    end
end

-- ============ BOTONES DEL MENÚ ============
local b1 = crearBoton("Auto Kill: ON", 1, function()
    estado.autoKill = not estado.autoKill
    b1.Text = "Auto Kill: " .. (estado.autoKill and "ON" or "OFF")
end)

local b2 = crearBoton("Auto Recarga (R): ON", 2, function()
    estado.autoReload = not estado.autoReload
    b2.Text = "Auto Recarga (R): " .. (estado.autoReload and "ON" or "OFF")
end)

crearBoton("Teleport al enemigo", 3, teleAlCercano)

local b4 = crearBoton("ESP: ON", 4, function()
    estado.esp = not estado.esp
    b4.Text = "ESP: " .. (estado.esp and "ON" or "OFF")
    actualizarESP()
end)

crearBoton("+ Velocidad", 5, function()
    estado.velocidad = estado.velocidad + 10
    aplicarStats()
end)

crearBoton("+ Salto", 6, function()
    estado.salto = estado.salto + 25
    aplicarStats()
end)

-- ============ LÓGICA PRINCIPAL ============
btn.MouseButton1Click:Connect(function()
    menu.Visible = not menu.Visible
end)

RunService.Heartbeat:Connect(function()
    if not estado.autoKill then return end
    local e = enemigoCercano()
    if e and player.Character then
        local hrp = player.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(hrp.Position, e.Character.HumanoidRootPart.Position)
            VirtualUser:CaptureController()
            VirtualUser:Button1Down(Vector2.new(0, 0))
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        actualizarESP()
        aplicarStats()
    end
end)

player.CharacterAdded:Connect(function()
    task.wait(1)
    aplicarStats()
end)

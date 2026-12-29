-- SWIM HUB lite — menú en CoreGui, abre al ejecutar, tamaño directo
local pg = game:GetService("Players")
local pl = pg.LocalPlayer
local rs = game:GetService("RunService")
local uis = game:GetService("UserInputService")

local parentUI = pl:WaitForChild("PlayerGui")
pcall(function()
    local t = Instance.new("ScreenGui")
    t.Parent = game:GetService("CoreGui")
    t:Destroy()
    parentUI = game:GetService("CoreGui")
end)

if _G.SwimHub then
    pcall(function() _G.SwimHub.gui:Destroy() end)
    for _, n in {"SwimSpeed","SwimJump","SwimPath"} do
        pcall(function() rs:UnbindFromRenderStep(n) end)
    end
end
_G.SwimHub = {}

local cfg = { velocidad=false, salto=false, auto=false, camino=false }
local multVel, multSalto = 20, 10
local BASE_SPEED, BASE_JUMP = 16, 50

local gui = Instance.new("ScreenGui")
gui.Name = "SwimHubGUI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 2147483647
gui.Parent = parentUI
_G.SwimHub.gui = gui

-- botón grande, difícil de tapar
local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 70, 0, 70)
btn.Position = UDim2.new(0, 10, 1, -90)
btn.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
btn.BackgroundTransparency = 0.1
btn.Text = "🏊"
btn.TextSize = 32
btn.Font = Enum.Font.GothamBold
btn.Active = true
btn.AutoButtonColor = true
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
local bs = Instance.new("UIStroke", btn)
bs.Color = Color3.fromRGB(0, 190, 255)
bs.Thickness = 2

local win = Instance.new("Frame")
win.Size = UDim2.new(0, 340, 0, 300)
win.Position = UDim2.new(0.5, -170, 0.5, -150)
win.BackgroundColor3 = Color3.fromRGB(13, 17, 28)
win.Active = true
win.Draggable = true
win.Visible = false
win.Parent = gui
Instance.new("UICorner", win).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", win)
stroke.Color = Color3.fromRGB(0, 190, 255)
stroke.Thickness = 1.5
stroke.Transparency = 0.4

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "🏊 SWIM HUB lite"
title.TextColor3 = Color3.fromRGB(0, 190, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBlack
title.Parent = win

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -16, 1, -52)
list.Position = UDim2.new(0, 8, 0, 46)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 3
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = win
local lay = Instance.new("UIListLayout", list)
lay.Padding = UDim.new(0, 8)

local function fila(texto)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -6, 0, 42)
    f.BackgroundColor3 = Color3.fromRGB(22, 28, 44)
    f.Parent = list
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -110, 1, 0)
    l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = texto
    l.TextColor3 = Color3.fromRGB(230, 240, 255)
    l.TextSize = 14
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f
    return f
end

local function toggle(texto, key)
    local f = fila(texto)
    local t = Instance.new("TextButton")
    t.Size = UDim2.new(0, 70, 0, 28)
    t.Position = UDim2.new(1, -82, 0.5, -14)
    t.Text = "OFF"
    t.TextSize = 13
    t.Font = Enum.Font.GothamBold
    t.BackgroundColor3 = Color3.fromRGB(60, 66, 84)
    t.TextColor3 = Color3.fromRGB(200, 205, 220)
    t.Parent = f
    Instance.new("UICorner", t).CornerRadius = UDim.new(0, 8)
    t.MouseButton1Click:Connect(function()
        cfg[key] = not cfg[key]
        t.Text = cfg[key] and "ON" or "OFF"
        t.BackgroundColor3 = cfg[key] and Color3.fromRGB(0, 150, 220) or Color3.fromRGB(60, 66, 84)
        t.TextColor3 = cfg[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 205, 220)
    end)
end

local function variable(texto, ini, paso, max, cb)
    local f = fila(texto)
    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.new(0, 60, 0, 28)
    lab.Position = UDim2.new(1, -216, 0.5, -14)
    lab.BackgroundTransparency = 1
    lab.Text = "x" .. ini
    lab.TextColor3 = Color3.fromRGB(0, 190, 255)
    lab.TextSize = 15
    lab.Font = Enum.Font.GothamBlack
    lab.Parent = f
    local val = ini
    local function set(v)
        val = math.clamp(v, 1, max)
        lab.Text = "x" .. val
        cb(val)
    end
    local function boton(txt, x, col)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 44, 0, 28)
        b.Position = UDim2.new(1, x, 0.5, -14)
        b.Text = txt
        b.TextSize = 14
        b.Font = Enum.Font.GothamBold
        b.BackgroundColor3 = col or Color3.fromRGB(35, 44, 66)
        b.TextColor3 = Color3.fromRGB(220, 230, 250)
        b.Parent = f
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
        return b
    end
    boton("−", -150).MouseButton1Click:Connect(function() set(val - paso) end)
    boton("+", -100).MouseButton1Click:Connect(function() set(val + paso) end)
    boton("x100", -50, Color3.fromRGB(0, 120, 200)).MouseButton1Click:Connect(function() set(100) end)
end

toggle("⚡ Velocidad instantánea", "velocidad")
variable("  Velocidad", 20, 5, 100, function(v) multVel = v end)
toggle("🦘 Salto", "salto")
variable("  Salto", 10, 5, 100, function(v) multSalto = v end)
toggle("🏊 Auto-nadar", "auto")
toggle("🛤️ Camino recto sobre el agua", "camino")

rs:BindToRenderStep("SwimSpeed", Enum.RenderPriority.Character.Value, function()
    pcall(function()
        if not cfg.velocidad then return end
        local char = pl.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end
        local sp = BASE_SPEED * multVel
        if hum.WalkSpeed ~= sp then hum.WalkSpeed = sp end
        if hum.MoveDirection.Magnitude > 0 then
            root.AssemblyLinearVelocity = Vector3.new(
                hum.MoveDirection.X * sp,
                root.AssemblyLinearVelocity.Y,
                hum.MoveDirection.Z * sp)
        end
    end)
end)

rs:BindToRenderStep("SwimJump", Enum.RenderPriority.Character.Value, function()
    pcall(function()
        if not cfg.salto then return end
        local char = pl.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local jp = BASE_JUMP * multSalto
        if hum.JumpPower < jp then hum.JumpPower = jp end
    end)
end)

task.spawn(function()
    while task.wait(0.35) do
        if cfg.auto then
            pcall(function()
                for _, d in pg:GetDescendants() do
                    if d:IsA("TextButton") or d:IsA("ImageButton") then
                        local t = string.lower((d.Text or "") .. " " .. d.Name)
                        if t:find("nadar") or t:find("train") or t:find("entrenar") or t:find("start") then
                            local cd = d:FindFirstChildOfClass("ClickDetector")
                            if not cd then
                                for _, c in d:GetChildren() do
                                    if c:IsA("ClickDetector") then cd = c; break end
                                end
                            end
                            if cd and fireclickdetector then fireclickdetector(cd) end
                        end
                    end
                end
            end)
        end
    end
end)

local camino = nil
rs:BindToRenderStep("SwimPath", Enum.RenderPriority.Character.Value + 2, function()
    pcall(function()
        if not cfg.camino then
            if camino then camino:Destroy(); camino = nil end
            return
        end
        local char = pl.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        if not camino or not camino.Parent then
            camino = Instance.new("Part")
            camino.Name = "CaminoRecto"
            camino.Anchored = true
            camino.CanCollide = true
            camino.CanTouch = false
            camino.CanQuery = false
            camino.Transparency = 1
            camino.Size = Vector3.new(8, 1, 60)
            camino.Parent = workspace
        end
        local cam = workspace.CurrentCamera
        local y = root.Position.Y - 3.5
        local pos = root.Position
        local dir
        if cam then
            local mv = cam.CFrame.LookVector
            dir = Vector3.new(mv.X, 0, mv.Z)
        end
        if dir and dir.Magnitude > 0.01 then
            dir = dir.Unit
            camino.CFrame = CFrame.lookAt(pos, pos + dir) * CFrame.new(0, 0, 20)
                * CFrame.new(0, y - pos.Y, 0)
        else
            camino.CFrame = CFrame.new(pos.X, y, pos.Z)
        end
    end)
end)

-- abrir/cerrar: tamaño directo, sin tween
local function abrir()
    win.Visible = not win.Visible
    if win.Visible then
        win.Size = UDim2.new(0, 340, 0, 300)
    end
end

btn.MouseButton1Click:Connect(abrir)
btn.Activated:Connect(abrir)
btn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        abrir()
    end
end)

-- red de seguridad: si tocaste donde está el botón pero el evento no llegó
uis.InputBegan:Connect(function(i, tipo)
    if tipo then return end
    if i.KeyCode == Enum.KeyCode.Period then
        abrir()
        return
    end
    if not win.Visible then
        local p = i.Position
        if p then
            local bp = btn.AbsolutePosition
            local bsz = btn.AbsoluteSize
            if p.X >= bp.X and p.X <= bp.X + bsz.X
                and p.Y >= bp.Y and p.Y <= bp.Y + bsz.Y then
                abrir()
            end
        end
    end
end)

-- abre ya al ejecutar, tamaño directo
win.Size = UDim2.new(0, 340, 0, 300)
win.Visible = true

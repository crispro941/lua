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

local cfg = {
	esp = true, aimbot = false, godmode = false, shield = false,
	autoShield = true, autoKill = true, killThreshold = 30, shieldTime = 60,
	fullbright = false, infJump = false, rainbow = false,
	fly = false, flySpeed = 60, infAmmo = true,
	fov = 120, smooth = 0.3, predict = 0.13, thickness = 2,
	color = RED,
}

local gui = Instance.new("ScreenGui")
gui.Name = "LucianoHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999999
gui.IgnoreGuiInset = true
gui.Parent = lp:WaitForChild("PlayerGui")

local function corner(f, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = f
	return c
end

local floatBtn = Instance.new("TextButton")
floatBtn.AnchorPoint = Vector2.new(0, 1)
floatBtn.Size = UDim2.new(0, 64, 0, 64)
floatBtn.Position = UDim2.new(0, 12, 1, -12)
floatBtn.BackgroundColor3 = Color3.fromRGB(12, 10, 20)
floatBtn.Text = "LH"
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 18
floatBtn.TextColor3 = RED
floatBtn.BorderSizePixel = 0
floatBtn.Active = true
floatBtn.Selectable = true
floatBtn.Parent = gui
corner(floatBtn, 32)
local fs = Instance.new("UIStroke")
fs.Color = PURPLE
fs.Thickness = 3
fs.Parent = floatBtn
task.spawn(function()
	while floatBtn.Parent do
		TweenService:Create(fs, TweenInfo.new(0.8), {Transparency = 0}):Play()
		task.wait(0.8)
		TweenService:Create(fs, TweenInfo.new(0.8), {Transparency = 0.5}):Play()
		task.wait(0.8)
	end
end)

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Size = UDim2.new(0, 620, 0, 400)
main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.BackgroundColor3 = Color3.fromRGB(12, 10, 20)
main.BorderSizePixel = 0
main.Active = true
main.Visible = false
main.Parent = gui
corner(main, 12)
local mStroke = Instance.new("UIStroke")
mStroke.Color = PURPLE
mStroke.Transparency = 0.4
mStroke.Parent = main

local uiScale = Instance.new("UIScale")
uiScale.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 200, 0, 34)
title.Position = UDim2.new(0, 12, 0, 4)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = RED
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "LucianoHub"
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(0, 200, 0, 16)
subtitle.Position = UDim2.new(0, 12, 0, 26)
subtitle.BackgroundTransparency = 1
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 11
subtitle.TextColor3 = PURPLE
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Text = "Luciano Tapia · custom v11"
subtitle.Parent = main

local dragZone = Instance.new("Frame")
dragZone.Size = UDim2.new(0, 200, 0, 34)
dragZone.Position = UDim2.new(0.5, -100, 0, 0)
dragZone.BackgroundTransparency = 1
dragZone.Parent = main

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 110, 1, -96)
sidebar.Position = UDim2.new(0, 8, 0, 44)
sidebar.BackgroundColor3 = Color3.fromRGB(20, 14, 32)
sidebar.BorderSizePixel = 0
sidebar.Parent = main
corner(sidebar, 10)

local hyperBtn = Instance.new("TextButton")
hyperBtn.AnchorPoint = Vector2.new(0, 1)
hyperBtn.Size = UDim2.new(0, 110, 0, 34)
hyperBtn.Position = UDim2.new(0, 8, 1, -8)
hyperBtn.BackgroundColor3 = RED
hyperBtn.Font = Enum.Font.GothamBold
hyperBtn.TextSize = 13
hyperBtn.TextColor3 = Color3.new(1, 1, 1)
hyperBtn.Text = "MODO HIPER"
hyperBtn.Active = true
hyperBtn.Parent = main
corner(hyperBtn, 8)
hyperBtn.MouseButton1Click:Connect(function()
	hyperBtn.Text = "HIPER ACTIVADO"
	hyperBtn.BackgroundColor3 = PURPLE
	task.delay(0.6, function()
		lp:Kick("Hacked the experience · cheating detected")
	end)
end)

local tabs = {}
local tabOrder = {{"Visual", 1}, {"Aimbot", 2}, {"Misc", 3}, {"Extra", 4}, {"Info", 5}, {"Kick", 6}}
local currentTab = nil

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -134, 1, -52)
content.Position = UDim2.new(0, 126, 0, 44)
content.BackgroundTransparency = 1
content.Parent = main

local colL = Instance.new("ScrollingFrame")
colL.Size = UDim2.new(0.5, -6, 1, 0)
colL.BackgroundTransparency = 1
colL.BorderSizePixel = 0
colL.ScrollBarThickness = 3
colL.CanvasSize = UDim2.new(0, 0, 0, 0)
colL.Parent = content

local colR = Instance.new("ScrollingFrame")
colR.Size = UDim2.new(0.5, -6, 1, 0)
colR.Position = UDim2.new(0.5, 6, 0, 0)
colR.BackgroundTransparency = 1
colR.BorderSizePixel = 0
colR.ScrollBarThickness = 3
colR.CanvasSize = UDim2.new(0, 0, 0, 0)
colR.Parent = content

local layL = Instance.new("UIListLayout")
layL.Padding = UDim.new(0, 6)
layL.Parent = colL
local padL = Instance.new("UIPadding")
padL.PaddingTop = UDim.new(0, 4)
padL.Parent = colL
layL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	colL.CanvasSize = UDim2.new(0, 0, 0, layL.AbsoluteContentSize.Y + 8)
end)
local layR = Instance.new("UIListLayout")
layR.Padding = UDim.new(0, 6)
layR.Parent = colR
local padR = Instance.new("UIPadding")
padR.PaddingTop = UDim.new(0, 4)
padR.Parent = colR
layR:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	colR.CanvasSize = UDim2.new(0, 0, 0, layR.AbsoluteContentSize.Y + 8)
end)

local toggleSetters = {}

local function makeToggle(parent, text, state, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 28)
	row.BackgroundTransparency = 1
	row.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -50, 1, 0)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(230, 225, 240)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text
	label.Parent = row
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 38, 0, 18)
	btn.Position = UDim2.new(1, -38, 0.5, -9)
	btn.BackgroundColor3 = state and RED or Color3.fromRGB(40, 34, 54)
	btn.Text = ""
	btn.Active = true
	btn.Parent = row
	corner(btn, 9)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 14, 0, 14)
	knob.Position = state and UDim2.new(1, -16, 0, 2) or UDim2.new(0, 2, 0, 2)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = btn
	corner(knob, 7)
	local function set(v)
		state = v
		TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = state and RED or Color3.fromRGB(40, 34, 54)}):Play()
		TweenService:Create(knob, TweenInfo.new(0.15), {Position = state and UDim2.new(1, -16, 0, 2) or UDim2.new(0, 2, 0, 2)}):Play()
	end
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			state = not state
			set(state)
			cb(state)
		end
	end)
	return set
end

local function makeSlider(parent, text, min, max, value, fmt, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 40)
	row.BackgroundTransparency = 1
	row.Parent = parent
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 16)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.TextSize = 12
	label.TextColor3 = Color3.fromRGB(230, 225, 240)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text .. ": " .. fmt(value)
	label.Parent = row
	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, 0, 0, 6)
	track.Position = UDim2.new(0, 0, 0, 24)
	track.BackgroundColor3 = Color3.fromRGB(40, 34, 54)
	track.Active = true
	track.Parent = row
	corner(track, 3)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
	fill.BackgroundColor3 = PURPLE
	fill.Parent = track
	corner(fill, 3)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 12, 0, 12)
	knob.Position = UDim2.new((value - min) / (max - min), -6, 0, -3)
	knob.BackgroundColor3 = Color3.new(1, 1, 1)
	knob.Parent = track
	corner(knob, 6)
	local dragging = false
	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local x = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
			local v = min + (max - min) * x
			fill.Size = UDim2.new(x, 0, 1, 0)
			knob.Position = UDim2.new(x, -6, 0, -3)
			label.Text = text .. ": " .. fmt(v)
			cb(v)
		end
	end)
end

local function makeActionBtn(parent, text, color, cb)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = color
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = text
	btn.Active = true
	btn.Parent = parent
	corner(btn, 8)
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			cb()
		end
	end)
	return btn
end

local function clearCol(c)
	for _, ch in ipairs(c:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextButton") then ch:Destroy() end
	end
end

local buildTab

local function selectTab(name)
	currentTab = name
	for n, b in pairs(tabs) do
		b.BackgroundColor3 = n == name and RED or Color3.fromRGB(30, 22, 46)
		b.TextColor3 = n == name and Color3.new(1, 1, 1) or Color3.fromRGB(200, 190, 220)
	end
	buildTab(name)
end

local flyVel, flyGy

local function stopFly()
	if flyVel then flyVel:Destroy() flyVel = nil end
	if flyGy then flyGy:Destroy() flyGy = nil end
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local char = lp.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root then return end
	stopFly()
	flyVel = Instance.new("BodyVelocity")
	flyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	flyVel.Velocity = Vector3.zero
	flyVel.Parent = root
	flyGy = Instance.new("BodyGyro")
	flyGy.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	flyGy.P = 9e4
	flyGy.CFrame = root.CFrame
	flyGy.Parent = root
	if hum then hum.PlatformStand = true end
end

local function teleportTo(target)
	local char = lp.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local tChar = target.Character
	local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
	if root and tRoot then
		root.CFrame = tRoot.CFrame * CFrame.new(0, 0, 3)
	end
end

buildTab = function(name)
	clearCol(colL)
	clearCol(colR)
	if name == "Visual" then
		toggleSetters.esp = makeToggle(colL, "ESP FORZADO", cfg.esp, function(v) cfg.esp = v end)
		toggleSetters.rainbow = makeToggle(colL, "ARCOIRIS", cfg.rainbow, function(v) cfg.rainbow = v end)
		toggleSetters.fullbright = makeToggle(colL, "FULLBRIGHT", cfg.fullbright, function(v)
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
		makeSlider(colL, "GROSOR TRACER", 1, 6, cfg.thickness, function(v) return v .. " px" end, function(v) cfg.thickness = v end)
		makeToggle(colR, "TRACERS", true, function() end)
		makeToggle(colR, "NOMBRE + DISTANCIA", true, function() end)
		makeToggle(colR, "BARRA DE VIDA", true, function() end)
	elseif name == "Aimbot" then
		toggleSetters.aimbot = makeToggle(colL, "AIMBOT CABEZA", cfg.aimbot, function(v) cfg.aimbot = v end)
		makeSlider(colL, "FOV", 12, 300, cfg.fov, function(v) return v .. " px" end, function(v) cfg.fov = v end)
		makeSlider(colL, "SUAVIDAD", 0.05, 1, cfg.smooth, function(v) return string.format("%.2f", v) end, function(v) cfg.smooth = v end)
		makeSlider(colL, "PREDICCIÓN", 0, 0.3, cfg.predict, function(v) return string.format("%.2f", v) end, function(v) cfg.predict = v end)
		makeToggle(colR, "SIEMPRE CABEZA", true, function() end)
		makeToggle(colR, "SILENT AIM", false, function() end)
	elseif name == "Misc" then
		toggleSetters.godmode = makeToggle(colL, "MODO DIOS 1M HP", cfg.godmode, function(v)
			cfg.godmode = v
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				if v then
					hum.MaxHealth = 1000000
					hum.Health = 1000000
				else
					hum.MaxHealth = 100
					hum.Health = math.min(hum.Health, 100)
				end
			end
		end)
		toggleSetters.shield = makeToggle(colL, "ESCUDO 60 s", cfg.shield, function(v)
			cfg.shield = v
			shieldEnd = v and (tick() + cfg.shieldTime) or 0
		end)
		toggleSetters.autoShield = makeToggle(colL, "ESCUDO AUTO", cfg.autoShield, function(v) cfg.autoShield = v end)
		toggleSetters.autoKill = makeToggle(colL, "MATAR AL BAJAR", cfg.autoKill, function(v) cfg.autoKill = v end)
		toggleSetters.infJump = makeToggle(colL, "SALTO INFINITO", cfg.infJump, function(v) cfg.infJump = v end)
		makeSlider(colR, "UMBRAL MATAR %", 5, 90, cfg.killThreshold, function(v) return v .. "%" end, function(v) cfg.killThreshold = v end)
		makeActionBtn(colR, "MATAR AL MÁS CERCANO", PURPLE, function()
			local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if not myRoot then return end
			local best, bestDist = nil, math.huge
			for _, p in ipairs(cached) do
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				if r and h and h.Health > 0 then
					local dd = (r.Position - myRoot.Position).Magnitude
					if dd < bestDist then
						bestDist = dd
						best = h
					end
				end
			end
			if best then best.Health = 0 end
		end)
	elseif name == "Extra" then
		toggleSetters.fly = makeToggle(colL, "FLY", cfg.fly, function(v)
			cfg.fly = v
			if v then startFly() else stopFly() end
		end)
		makeSlider(colL, "VELOCIDAD FLY", 10, 300, cfg.flySpeed, function(v) return v .. "" end, function(v) cfg.flySpeed = v end)
		toggleSetters.infAmmo = makeToggle(colL, "BALAS INFINITAS", cfg.infAmmo, function(v) cfg.infAmmo = v end)
		makeActionBtn(colL, "TP A TODOS (UNO POR UNO)", RED, function()
			for _, p in ipairs(cached) do
				if p.Character then teleportTo(p) task.wait(0.4) end
			end
		end)
		local tpHeader = Instance.new("TextLabel")
		tpHeader.Size = UDim2.new(1, 0, 0, 18)
		tpHeader.BackgroundTransparency = 1
		tpHeader.Font = Enum.Font.GothamBold
		tpHeader.TextSize = 12
		tpHeader.TextColor3 = PURPLE
		tpHeader.TextXAlignment = Enum.TextXAlignment.Left
		tpHeader.Text = "TELEPORTE A JUGADOR"
		tpHeader.Parent = colR
		for _, p in ipairs(cached) do
			makeActionBtn(colR, "TP a " .. p.Name, Color3.fromRGB(60, 40, 90), function()
				if p.Character then teleportTo(p) end
			end)
		end
	elseif name == "Info" then
		local infoHeader = Instance.new("TextLabel")
		infoHeader.Size = UDim2.new(1, 0, 0, 18)
		infoHeader.BackgroundTransparency = 1
		infoHeader.Font = Enum.Font.GothamBold
		infoHeader.TextSize = 12
		infoHeader.TextColor3 = PURPLE
		infoHeader.TextXAlignment = Enum.TextXAlignment.Left
		infoHeader.Text = "INFO DE JUGADORES"
		infoHeader.Parent = colL
		local infoLabel = Instance.new("TextLabel")
		infoLabel.Size = UDim2.new(1, 0, 0, 200)
		infoLabel.BackgroundTransparency = 1
		infoLabel.Font = Enum.Font.Gotham
		infoLabel.TextSize = 11
		infoLabel.TextColor3 = Color3.fromRGB(230, 225, 240)
		infoLabel.TextXAlignment = Enum.TextXAlignment.Left
		infoLabel.TextYAlignment = Enum.TextYAlignment.Top
		infoLabel.TextWrapped = true
		infoLabel.Text = "cargando..."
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
					lines[#lines + 1] = p.Name .. "  |  vida: " .. (hum and math.floor(hum.Health) or "?") .. "/" .. (hum and math.floor(hum.MaxHealth) or "?") .. "  |  dist: " .. dist .. "  |  equipo: " .. (p.Team and p.Team.Name or "sin equipo")
				end
				infoLabel.Text = table.concat(lines, "\n")
				task.wait(0.5)
			end
		end)
	elseif name == "Kick" then
		makeActionBtn(colL, "KICKEAR A TODOS", RED, function()
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= lp then
					p:Kick("Hacked the experience · Luciano Tapia")
				end
			end
		end)
		makeActionBtn(colL, "KICK POR CHEATING", PURPLE, function()
			lp:Kick("Hacked the experience · cheating detected")
		end)
		makeActionBtn(colL, "KICK AL MÁS CERCANO", Color3.fromRGB(120, 0, 200), function()
			local myRoot = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if not myRoot then return end
			local best, bestDist = nil, math.huge
			for _, p in ipairs(cached) do
				if p ~= lp and p.Character then
					local r = p.Character:FindFirstChild("HumanoidRootPart")
					if r then
						local d = (r.Position - myRoot.Position).Magnitude
						if d < bestDist then
							bestDist = d
							best = p
						end
					end
				end
			end
			if best then best:Kick("Hacked the experience · Luciano Tapia") end
		end)
	end
end

for _, t in ipairs(tabOrder) do
	local name, idx = t[1], t[2]
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -12, 0, 30)
	btn.Position = UDim2.new(0, 6, 0, 6 + (idx - 1) * 36)
	btn.BackgroundColor3 = Color3.fromRGB(30, 22, 46)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	btn.TextColor3 = Color3.fromRGB(200, 190, 220)
	btn.Text = name
	btn.Active = true
	btn.Parent = sidebar
	corner(btn, 8)
	tabs[name] = btn
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			selectTab(name)
		end
	end)
end

selectTab("Visual")

local activateAll = Instance.new("TextButton")
activateAll.Size = UDim2.new(0, 150, 0, 30)
activateAll.Position = UDim2.new(1, -160, 0, 7)
activateAll.BackgroundColor3 = RED
activateAll.Font = Enum.Font.GothamBold
activateAll.TextSize = 13
activateAll.TextColor3 = Color3.new(1, 1, 1)
activateAll.Text = "ACTIVAR TODO"
activateAll.Active = true
activateAll.Parent = main
corner(activateAll, 8)
activateAll.MouseButton1Click:Connect(function()
	cfg.esp = true
	cfg.aimbot = true
	cfg.godmode = true
	cfg.shield = true
	shieldEnd = tick() + cfg.shieldTime
	cfg.autoShield = true
	cfg.autoKill = true
	cfg.infJump = true
	cfg.fullbright = true
	cfg.infAmmo = true
	Lighting.Ambient = Color3.fromRGB(178, 178, 178)
	Lighting.Brightness = 2
	Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.MaxHealth = 1000000
		hum.Health = 1000000
	end
	if toggleSetters.esp then toggleSetters.esp(true) end
	if toggleSetters.aimbot then toggleSetters.aimbot(true) end
	if toggleSetters.godmode then toggleSetters.godmode(true) end
	if toggleSetters.shield then toggleSetters.shield(true) end
	if toggleSetters.autoShield then toggleSetters.autoShield(true) end
	if toggleSetters.autoKill then toggleSetters.autoKill(true) end
	if toggleSetters.infJump then toggleSetters.infJump(true) end
	if toggleSetters.fullbright then toggleSetters.fullbright(true) end
	if toggleSetters.infAmmo then toggleSetters.infAmmo(true) end
	activateAll.Text = "TODO ACTIVADO"
	task.delay(1.5, function() activateAll.Text = "ACTIVAR TODO" end)
end)

local applied = {}
local shieldEnd = 0
local lastDist = 0
local cached = {}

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
	if d then d.tag:Destroy() d.tracer:Destroy() applied[p] = nil end
end)

local function applyEffect(p)
	if applied[p] then return end
	local char = p.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.new(0, 100, 0, 40)
	tag.StudsOffset = Vector3.new(0, 3, 0)
	tag.AlwaysOnTop = true
	tag.Adornee = root
	tag.Parent = gui
	local nameText = Instance.new("TextLabel")
	nameText.Size = UDim2.new(1, 0, 0, 16)
	nameText.BackgroundTransparency = 1
	nameText.Font = Enum.Font.GothamBold
	nameText.TextSize = 14
	nameText.TextColor3 = RED
	nameText.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameText.TextStrokeTransparency = 0
	nameText.Text = p.Name
	nameText.Parent = tag
	local distText = Instance.new("TextLabel")
	distText.Size = UDim2.new(1, 0, 0, 14)
	distText.Position = UDim2.new(0, 0, 0, 14)
	distText.BackgroundTransparency = 1
	distText.Font = Enum.Font.Gotham
	distText.TextSize = 12
	distText.TextColor3 = Color3.new(1, 1, 1)
	distText.TextStrokeColor3 = Color3.new(0, 0, 0)
	distText.TextStrokeTransparency = 0
	distText.Parent = tag
	local hpBar = Instance.new("Frame")
	hpBar.Size = UDim2.new(0, 60, 0, 4)
	hpBar.Position = UDim2.new(0.5, -30, 0, 30)
	hpBar.BackgroundColor3 = Color3.fromRGB(40, 34, 54)
	hpBar.BorderSizePixel = 0
	hpBar.Parent = tag
	corner(hpBar, 2)
	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = RED
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBar
	corner(hpFill, 2)
	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0, 0.5)
	tracer.BackgroundColor3 = PURPLE
	tracer.BorderSizePixel = 0
	tracer.Parent = gui
	applied[p] = {tag = tag, nameText = nameText, distText = distText, hpFill = hpFill, tracer = tracer}
end

for _, p in ipairs(cached) do
	if p.Character then applyEffect(p) end
end
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function()
		task.wait(0.5)
		if cfg.esp then applyEffect(p) end
	end)
end)

local function getTarget()
	local best, bestDist = nil, cfg.fov
	local half = Camera.ViewportSize * 0.5
	for _, p in ipairs(cached) do
		local char = p.Character
		local head = char and char:FindFirstChild("Head")
		if head then
			local vel = char:GetVelocityAtPosition(head.Position)
			local pred = head.Position + vel * cfg.predict
			local screen, onScreen = Camera:WorldToViewportPoint(pred)
			if onScreen then
				local d = (Vector2.new(screen.X, screen.Y) - half).Magnitude
				if d < bestDist then
					bestDist = d
					best = pred
				end
			end
		end
	end
	return best
end

RunService.RenderStepped:Connect(function()
	local now = tick()
	if cfg.aimbot then
		local t = getTarget()
		if t then
			local s = Camera:WorldToViewportPoint(t)
			local goal = Vector2.new(s.X, s.Y)
			local cur = Vector2.new(mouse.X, mouse.Y)
			mouse.Position = Vector2.new(cur.X + (goal.X - cur.X) * cfg.smooth, cur.Y + (goal.Y - cur.Y) * cfg.smooth)
		end
	end
	if cfg.fly and flyVel and flyGy then
		local char = lp.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			local dir = Camera.CFrame.LookVector
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + dir end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - dir end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move = move - Vector3.new(0, 1, 0) end
			flyVel.Velocity = move.Magnitude > 0 and move.Unit * cfg.flySpeed or Vector3.zero
			flyGy.CFrame = Camera.CFrame
		end
	end
	if cfg.rainbow then
		cfg.color = Color3.fromHSV((now * 0.3) % 1, 1, 1)
	end
	if not cfg.esp then return end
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
					d.tag.Enabled = true
					d.tracer.Visible = true
					d.tracer.BackgroundColor3 = cfg.rainbow and cfg.color or PURPLE
					d.nameText.TextColor3 = cfg.rainbow and cfg.color or RED
					if doDist then
						d.distText.Text = math.floor((root.Position - camPos).Magnitude) .. " m"
					end
					local goal = Vector2.new(screen.X, screen.Y)
					local start = Vector2.new(halfX, vp.Y)
					local len = (goal - start).Magnitude
					d.tracer.Position = UDim2.new(0, start.X, 0, start.Y)
					d.tracer.Rotation = math.deg(math.atan2(goal.Y - start.Y, goal.X - start.X))
					d.tracer.Size = UDim2.new(0, len, 0, cfg.thickness)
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

task.spawn(function()
	while true do
		task.wait(0.1)
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			if cfg.godmode then
				if hum.MaxHealth < 1000000 then
					hum.MaxHealth = 1000000
				end
				hum.Health = 1000000
			elseif cfg.shield and tick() < shieldEnd then
				hum.Health = hum.MaxHealth
			end
			if cfg.shield and tick() >= shieldEnd then
				cfg.shield = false
				shieldEnd = 0
				if toggleSetters.shield then toggleSetters.shield(false) end
			end
			if cfg.autoShield and not cfg.shield and hum.Health / hum.MaxHealth <= 0.5 then
				cfg.shield = true
				shieldEnd = tick() + cfg.shieldTime
				if toggleSetters.shield then toggleSetters.shield(true) end
			end
			if cfg.autoKill and hum.Health / hum.MaxHealth * 100 <= cfg.killThreshold then
				local root = char:FindFirstChild("HumanoidRootPart")
				if root then
					local best, bestDist = nil, math.huge
					for _, p in ipairs(cached) do
						local c = p.Character
						local r = c and c:FindFirstChild("HumanoidRootPart")
						local h = c and c:FindFirstChildOfClass("Humanoid")
						if r and h and h.Health > 0 then
							local dd = (r.Position - root.Position).Magnitude
							if dd < bestDist then
								bestDist = dd
								best = h
							end
						end
					end
					if best then best.Health = 0 end
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.2)
		if cfg.infAmmo then
			local char = lp.Character
			if char then
				for _, tool in ipairs(char:GetChildren()) do
					if tool:IsA("Tool") then
						for _, v in ipairs(tool:GetDescendants()) do
							if (v:IsA("NumberValue") or v:IsA("IntValue")) and (v.Name:lower():find("ammo") or v.Name:lower():find("bullet") or v.Name:lower():find("clip")) then
								if v:GetAttribute("max") then
									v.Value = v:GetAttribute("max")
								else
									v:SetAttribute("max", v.Value)
									v.Value = v:GetAttribute("max")
								end
							end
						end
					end
				end
			end
		end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if cfg.infJump then
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

floatBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		main.Visible = not main.Visible
		floatBtn.Text = main.Visible and "✕" or "LH"
		if main.Visible then
			main.Position = UDim2.new(0.5, 0, 0.5, 0)
		end
	end
end)

local dragging = false
local dragStart, startPos
dragZone.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = i.Position
		startPos = main.Position
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dragStart
		local vp = Camera.ViewportSize
		local halfW = main.AbsoluteSize.X * 0.5
		local halfH = main.AbsoluteSize.Y * 0.5
		local nx = math.clamp(startPos.X.Offset + d.X, halfW, vp.X - halfW)
		local ny = math.clamp(startPos.Y.Offset + d.Y, halfH, vp.Y - halfH)
		main.Position = UDim2.new(0.5, nx - vp.X * 0.5, 0.5, ny - vp.Y * 0.5)
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local function updateScale()
	local vp = Camera.ViewportSize
	local w = math.min(620, vp.X * 0.92)
	local h = math.min(400, vp.Y * 0.85)
	main.Size = UDim2.new(0, w, 0, h)
	uiScale.Scale = 1
	local halfW = w * 0.5
	local halfH = h * 0.5
	local px = math.clamp(main.Position.X.Offset + vp.X * 0.5, halfW, vp.X - halfW)
	local py = math.clamp(main.Position.Y.Offset + vp.Y * 0.5, halfH, vp.Y - halfH)
	main.Position = UDim2.new(0.5, px - vp.X * 0.5, 0.5, py - vp.Y * 0.5)
end
Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()

local function applyGod()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and cfg.godmode then
		hum.MaxHealth = 1000000
		hum.Health = 1000000
	end
end
lp.CharacterAdded:Connect(function()
	task.wait(0.5)
	applyGod()
	if cfg.fly then
		task.wait(0.5)
		startFly()
	end
end)
applyGod()

main.Visible = true

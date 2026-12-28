local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local localPlayer = Players.LocalPlayer
local mouse = localPlayer:GetMouse()

local config = {
	esp = true,
	aimbot = false,
	rainbow = false,
	thickness = 2,
	godmode = false,
	shield = false,
	autoShield = true,
	autoKill = true,
	killThreshold = 30,
	shieldTime = 60,
	fullbright = false,
	infiniteJump = false,
	fov = 120,
	smooth = 0.35,
	predict = 0.12,
	color = Color3.fromRGB(0, 255, 200),
}

local gui = Instance.new("ScreenGui")
gui.Name = "ESPPremium"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = localPlayer:WaitForChild("PlayerGui")

local function newCorner(f, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = f
	return c
end

local floatBtn = Instance.new("TextButton")
floatBtn.AnchorPoint = Vector2.new(0, 1)
floatBtn.Size = UDim2.new(0, 54, 0, 54)
floatBtn.Position = UDim2.new(0, 14, 1, -14)
floatBtn.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
floatBtn.Text = "ESP"
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 13
floatBtn.TextColor3 = config.color
floatBtn.BorderSizePixel = 0
floatBtn.Active = true
floatBtn.Parent = gui
newCorner(floatBtn, 27)
local floatStroke = Instance.new("UIStroke")
floatStroke.Color = config.color
floatStroke.Thickness = 2
floatStroke.Parent = floatBtn

local floatScale = Instance.new("UIScale")
floatScale.Parent = floatBtn

local shieldRing = Instance.new("Frame")
shieldRing.AnchorPoint = Vector2.new(0.5, 0.5)
shieldRing.Position = UDim2.new(0.5, 0, 0.5, 0)
shieldRing.Size = UDim2.new(1, 8, 1, 8)
shieldRing.BackgroundTransparency = 1
shieldRing.Visible = false
shieldRing.Parent = floatBtn
local ringStroke = Instance.new("UIStroke")
ringStroke.Color = Color3.fromRGB(80, 180, 255)
ringStroke.Thickness = 3
ringStroke.Parent = shieldRing
newCorner(shieldRing, 30)

local shieldText = Instance.new("TextLabel")
shieldText.AnchorPoint = Vector2.new(0.5, 0)
shieldText.Position = UDim2.new(0.5, 0, 1, 4)
shieldText.Size = UDim2.new(0, 80, 0, 16)
shieldText.BackgroundTransparency = 1
shieldText.Font = Enum.Font.GothamBold
shieldText.TextSize = 12
shieldText.TextColor3 = Color3.fromRGB(80, 180, 255)
shieldText.TextStrokeColor3 = Color3.new(0, 0, 0)
shieldText.TextStrokeTransparency = 0
shieldText.Text = ""
shieldText.Parent = floatBtn

local applied = {}
local fovCircle
local main, uiScale, minimized = nil, nil, false
local shieldEnd = 0
local savedAmbient, savedBrightness, savedOutdoors = nil, nil, nil
local lastDistUpdate = 0
local cachedPlayers = {}

local function refreshPlayers()
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then list[#list + 1] = p end
	end
	cachedPlayers = list
end
refreshPlayers()
Players.PlayerAdded:Connect(refreshPlayers)
Players.PlayerRemoving:Connect(function(p)
	refreshPlayers()
	removeEffect(p)
end)

local function getHumanoid()
	local char = localPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function updateResponsive()
	local vp = Camera.ViewportSize
	if main and uiScale then
		local scale = math.min(1, vp.X * 0.85 / 254, vp.Y * 0.85 / 470)
		uiScale.Scale = math.clamp(scale, 0.4, 1)
		if main.Visible then
			main.Position = UDim2.new(0.5, 0, 0.5, 0)
		end
	end
	local fscale = math.min(1, vp.X / 700)
	floatScale.Scale = math.clamp(fscale, 0.7, 1)
end

local function buildMenu()
	main = Instance.new("Frame")
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Size = UDim2.new(0, 254, 0, 470)
	main.Position = UDim2.new(0.5, 0, 0.5, 0)
	main.BackgroundColor3 = Color3.fromRGB(14, 16, 24)
	main.BorderSizePixel = 0
	main.Active = true
	main.Parent = gui
	newCorner(main, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Color = config.color
	stroke.Transparency = 0.6
	stroke.Parent = main

	uiScale = Instance.new("UIScale")
	uiScale.Parent = main

	local topbar = Instance.new("Frame")
	topbar.Size = UDim2.new(0, 254, 0, 36)
	topbar.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
	topbar.BorderSizePixel = 0
	topbar.Parent = main
	newCorner(topbar, 12)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -70, 1, 0)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 14
	title.TextColor3 = config.color
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Text = "ESP PREMIUM"
	title.Parent = topbar

	local dragZone = Instance.new("Frame")
	dragZone.Size = UDim2.new(0, 120, 1, 0)
	dragZone.Position = UDim2.new(0.5, -60, 0, 0)
	dragZone.BackgroundTransparency = 1
	dragZone.Parent = topbar

	local minimizeBtn = Instance.new("TextButton")
	minimizeBtn.Size = UDim2.new(0, 26, 0, 26)
	minimizeBtn.Position = UDim2.new(1, -34, 0, 5)
	minimizeBtn.BackgroundColor3 = Color3.fromRGB(30, 32, 44)
	minimizeBtn.TextColor3 = Color3.new(1, 1, 1)
	minimizeBtn.Font = Enum.Font.GothamBold
	minimizeBtn.TextSize = 16
	minimizeBtn.Text = "-"
	minimizeBtn.Parent = topbar
	newCorner(minimizeBtn, 6)

	local body = Instance.new("ScrollingFrame")
	body.Size = UDim2.new(1, 0, 1, -40)
	body.Position = UDim2.new(0, 0, 0, 40)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ScrollBarThickness = 3
	body.CanvasSize = UDim2.new(0, 0, 0, 0)
	body.Parent = main

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = body
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 8)
	pad.Parent = body

	local order = 0
	local function nextOrder()
		order = order + 1
		return order
	end

	local function makeToggle(text, state, cb)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 30)
		row.BackgroundTransparency = 1
		row.LayoutOrder = nextOrder()
		row.Parent = body

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -50, 1, 0)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.Gotham
		label.TextSize = 13
		label.TextColor3 = Color3.fromRGB(220, 225, 235)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = text
		label.Parent = row

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 40, 0, 20)
		btn.Position = UDim2.new(1, -40, 0.5, -10)
		btn.BackgroundColor3 = state and config.color or Color3.fromRGB(40, 42, 54)
		btn.Text = ""
		btn.Parent = row
		newCorner(btn, 10)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 16, 0, 16)
		knob.Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.Parent = btn
		newCorner(knob, 8)

		btn.MouseButton1Click:Connect(function()
			state = not state
			TweenService:Create(btn, TweenInfo.new(0.15), {
				BackgroundColor3 = state and config.color or Color3.fromRGB(40, 42, 54),
			}):Play()
			TweenService:Create(knob, TweenInfo.new(0.15), {
				Position = state and UDim2.new(1, -18, 0, 2) or UDim2.new(0, 2, 0, 2),
			}):Play()
			cb(state)
		end)
	end

	local function makeSlider(text, min, max, value, fmt, cb)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 44)
		row.BackgroundTransparency = 1
		row.LayoutOrder = nextOrder()
		row.Parent = body

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 0, 18)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.Gotham
		label.TextSize = 13
		label.TextColor3 = Color3.fromRGB(220, 225, 235)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = text .. ": " .. fmt(value)
		label.Parent = row

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, 0, 0, 6)
		track.Position = UDim2.new(0, 0, 0, 26)
		track.BackgroundColor3 = Color3.fromRGB(40, 42, 54)
		track.Parent = row
		newCorner(track, 3)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		fill.BackgroundColor3 = config.color
		fill.Parent = track
		newCorner(fill, 3)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.Position = UDim2.new((value - min) / (max - min), -6, 0, -3)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.Parent = track
		newCorner(knob, 6)

		local dragging = false
		track.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch) then
				local x = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				local v = min + (max - min) * x
				fill.Size = UDim2.new(x, 0, 1, 0)
				knob.Position = UDim2.new(x, -6, 0, -3)
				label.Text = text .. ": " .. fmt(v)
				cb(v)
			end
		end)
	end

	makeToggle("ESP FORZADO", config.esp, function(v) config.esp = v end)
	makeToggle("AIMBOT", config.aimbot, function(v) config.aimbot = v end)
	makeToggle("ARCOIRIS", config.rainbow, function(v) config.rainbow = v end)
	makeToggle("MODO DIOS", config.godmode, function(v) config.godmode = v end)
	makeToggle("ESCUDO (60 s)", config.shield, function(v)
		config.shield = v
		shieldEnd = v and (tick() + config.shieldTime) or 0
	end)
	makeToggle("ESCUDO AUTO", config.autoShield, function(v) config.autoShield = v end)
	makeToggle("MATAR AL BAJAR", config.autoKill, function(v) config.autoKill = v end)
	makeToggle("FULLBRIGHT", config.fullbright, function(v)
		config.fullbright = v
		if v then
			savedAmbient = Lighting.Ambient
			savedBrightness = Lighting.Brightness
			savedOutdoors = Lighting.OutdoorAmbient
			Lighting.Ambient = Color3.fromRGB(178, 178, 178)
			Lighting.Brightness = 2
			Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
		elseif savedAmbient then
			Lighting.Ambient = savedAmbient
			Lighting.Brightness = savedBrightness
			Lighting.OutdoorAmbient = savedOutdoors
		end
	end)
	makeToggle("SALTO INFINITO", config.infiniteJump, function(v) config.infiniteJump = v end)
	makeSlider("GROSOR NEON", 1, 6, config.thickness, function(v) return string.format("%d px", v) end, function(v) config.thickness = v end)
	makeSlider("FOV AIMBOT", 12, 300, config.fov, function(v) return string.format("%d px", v) end, function(v)
		config.fov = v
		if fovCircle then fovCircle.Size = UDim2.new(0, v * 2, 0, v * 2) end
	end)
	makeSlider("SUAVIDAD AIMBOT", 0.05, 1, config.smooth, function(v) return string.format("%.2f", v) end, function(v) config.smooth = v end)
	makeSlider("UMBRAL MATAR %", 5, 90, config.killThreshold, function(v) return string.format("%d%%", v) end, function(v) config.killThreshold = v end)

	local tpRow = Instance.new("Frame")
	tpRow.Size = UDim2.new(1, 0, 0, 34)
	tpRow.BackgroundTransparency = 1
	tpRow.LayoutOrder = nextOrder()
	tpRow.Parent = body

	local tpDrop = Instance.new("TextButton")
	tpDrop.Size = UDim2.new(1, -90, 0, 30)
	tpDrop.BackgroundColor3 = Color3.fromRGB(30, 32, 44)
	tpDrop.Font = Enum.Font.Gotham
	tpDrop.TextSize = 13
	tpDrop.TextColor3 = Color3.fromRGB(220, 225, 235)
	tpDrop.Text = "Elegir jugador..."
	tpDrop.Parent = tpRow
	newCorner(tpDrop, 8)

	local tpGo = Instance.new("TextButton")
	tpGo.Size = UDim2.new(0, 80, 0, 30)
	tpGo.Position = UDim2.new(1, -80, 0, 0)
	tpGo.BackgroundColor3 = config.color
	tpGo.Font = Enum.Font.GothamBold
	tpGo.TextSize = 13
	tpGo.TextColor3 = Color3.new(1, 1, 1)
	tpGo.Text = "IR"
	tpGo.Parent = tpRow
	newCorner(tpGo, 8)

	local tpList = Instance.new("Frame")
	tpList.Size = UDim2.new(1, 0, 0, 0)
	tpList.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
	tpList.BorderSizePixel = 0
	tpList.Visible = false
	tpList.ClipsDescendants = true
	tpList.LayoutOrder = nextOrder()
	tpList.Parent = body
	newCorner(tpList, 8)

	local tpListLayout = Instance.new("UIListLayout")
	tpListLayout.Padding = UDim.new(0, 4)
	tpListLayout.Parent = tpList
	local tpPad = Instance.new("UIPadding")
	tpPad.PaddingTop = UDim.new(0, 4)
	tpPad.PaddingBottom = UDim.new(0, 4)
	tpPad.Parent = tpList

	local selectedPlayer = nil
	local function refreshTpList()
		tpList:ClearAllChildren()
		tpListLayout.Parent = tpList
		tpPad.Parent = tpList
		local count = 0
		for _, p in ipairs(cachedPlayers) do
			count = count + 1
			local item = Instance.new("TextButton")
			item.Size = UDim2.new(1, -8, 0, 26)
			item.BackgroundColor3 = selectedPlayer == p and config.color or Color3.fromRGB(30, 32, 44)
			item.Font = Enum.Font.Gotham
			item.TextSize = 13
			item.TextColor3 = Color3.new(1, 1, 1)
			item.Text = p.Name
			item.Parent = tpList
			newCorner(item, 6)
			item.MouseButton1Click:Connect(function()
				selectedPlayer = p
				tpDrop.Text = p.Name
				tpList.Visible = false
				tpList.Size = UDim2.new(1, 0, 0, 0)
			end)
		end
		tpList.Size = UDim2.new(1, 0, 0, math.min(count, 5) * 30 + 8)
	end

	tpDrop.MouseButton1Click:Connect(function()
		tpList.Visible = not tpList.Visible
		if tpList.Visible then refreshTpList() end
	end)

	tpGo.MouseButton1Click:Connect(function()
		if selectedPlayer and selectedPlayer.Character then
			local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			local theirRoot = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
			if myRoot and theirRoot then
				myRoot.CFrame = theirRoot.CFrame * CFrame.new(0, 0, -3)
			end
		end
	end)

	local footer = Instance.new("TextLabel")
	footer.Size = UDim2.new(1, 0, 0, 24)
	footer.BackgroundTransparency = 1
	footer.Font = Enum.Font.Gotham
	footer.TextSize = 11
	footer.TextColor3 = Color3.fromRGB(120, 130, 150)
	footer.Text = "Luciano Tapia · custom v9.8"
	footer.LayoutOrder = nextOrder()
	footer.Parent = body

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		body.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 16)
	end)

	local dragging = false
	local dragStart, startPos
	dragZone.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	minimizeBtn.MouseButton1Click:Connect(function()
		minimized = not minimized
		body.Visible = not minimized
		TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = minimized and UDim2.new(0, 254, 0, 36) or UDim2.new(0, 254, 0, 470),
		}):Play()
		minimizeBtn.Text = minimized and "+" or "-"
	end)

	fovCircle = Instance.new("Frame")
	fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
	fovCircle.BackgroundTransparency = 1
	fovCircle.Size = UDim2.new(0, config.fov * 2, 0, config.fov * 2)
	fovCircle.Parent = gui
	local fovStroke = Instance.new("UIStroke")
	fovStroke.Color = config.color
	fovStroke.Transparency = 0.5
	fovStroke.Parent = fovCircle

	Camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsive)
	updateResponsive()
	main.Visible = true
end

floatBtn.MouseButton1Click:Connect(function()
	if not main then return end
	main.Visible = not main.Visible
	if main.Visible then
		main.Position = UDim2.new(0.5, 0, 0.5, 0)
		updateResponsive()
	end
end)

local function getTarget()
	local best, bestDist = nil, config.fov
	local half = Camera.ViewportSize * 0.5
	for _, player in ipairs(cachedPlayers) do
		local character = player.Character
		local head = character and character:FindFirstChild("Head")
		if head then
			local velocity = character:GetVelocityAtPosition(head.Position)
			local predicted = head.Position + velocity * config.predict
			predicted = predicted + Vector3.new(0, 0.6, 0)
			local screen, onScreen = Camera:WorldToViewportPoint(predicted)
			if onScreen then
				local dist = (Vector2.new(screen.X, screen.Y) - half).Magnitude
				if dist < bestDist then
					bestDist = dist
					best = predicted
				end
			end
		end
	end
	return best
end

local function applyEffect(player)
	if applied[player] then return end
	local character = player.Character
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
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
	nameText.TextColor3 = config.color
	nameText.TextStrokeColor3 = Color3.new(0, 0, 0)
	nameText.TextStrokeTransparency = 0
	nameText.Text = player.Name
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
	hpBar.BackgroundColor3 = Color3.fromRGB(30, 32, 44)
	hpBar.BorderSizePixel = 0
	hpBar.Parent = tag
	newCorner(hpBar, 2)

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = config.color
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBar
	newCorner(hpFill, 2)

	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0, 0.5)
	tracer.BackgroundColor3 = config.color
	tracer.BorderSizePixel = 0
	tracer.Parent = gui

	applied[player] = {
		tag = tag,
		nameText = nameText,
		distText = distText,
		hpFill = hpFill,
		tracer = tracer,
	}
end

function removeEffect(player)
	local data = applied[player]
	if data then
		data.tag:Destroy()
		data.tracer:Destroy()
		applied[player] = nil
	end
end

Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		if config.esp then applyEffect(player) end
	end)
end)

for _, player in ipairs(cachedPlayers) do
	if player.Character then
		applyEffect(player)
	end
end

RunService.RenderStepped:Connect(function()
	local now = tick()
	local doDist = now - lastDistUpdate > 0.25
	if doDist then lastDistUpdate = now end

	if config.aimbot then
		local target = getTarget()
		if target then
			local screen = Camera:WorldToViewportPoint(target)
			local goal = Vector2.new(screen.X, screen.Y)
			local current = Vector2.new(mouse.X, mouse.Y)
			mouse.Position = Vector2.new(
				current.X + (goal.X - current.X) * config.smooth,
				current.Y + (goal.Y - current.Y) * config.smooth
			)
		end
	end

	if config.rainbow then
		config.color = Color3.fromHSV((now * 0.3) % 1, 1, 1)
	end

	if not config.esp then return end

	local vp = Camera.ViewportSize
	local halfX = vp.X * 0.5
	local camPos = Camera.CFrame.Position

	for _, player in ipairs(cachedPlayers) do
		local data = applied[player]
		if not data then
			if player.Character then applyEffect(player) end
			data = applied[player]
		end
		if data then
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				local screen, onScreen = Camera:WorldToViewportPoint(root.Position)
				if onScreen then
					data.tag.Enabled = true
					data.tracer.Visible = true
					data.tracer.BackgroundColor3 = config.color
					data.nameText.TextColor3 = config.color

					if doDist then
						data.distText.Text = math.floor((root.Position - camPos).Magnitude) .. " m"
					end

					local goal = Vector2.new(screen.X, screen.Y)
					local start = Vector2.new(halfX, vp.Y)
					local len = (goal - start).Magnitude
					data.tracer.Position = UDim2.new(0, start.X, 0, start.Y)
					data.tracer.Rotation = math.deg(math.atan2(goal.Y - start.Y, goal.X - start.X))
					data.tracer.Size = UDim2.new(0, len, 0, config.thickness)

					local humanoid = character:FindFirstChildOfClass("Humanoid")
					if humanoid and data.hpFill then
						local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
						data.hpFill.Size = UDim2.new(ratio, 0, 1, 0)
						data.hpFill.BackgroundColor3 = ratio > 0.5 and config.color
							or (ratio > 0.25 and Color3.fromRGB(255, 190, 0) or Color3.fromRGB(255, 60, 60))
					end
				else
					data.tag.Enabled = false
					data.tracer.Visible = false
				end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(0.1)
		local hum = getHumanoid()
		if hum and hum.Health > 0 then
			if config.godmode or (config.shield and tick() < shieldEnd) then
				hum.Health = hum.MaxHealth
			end
			if config.shield and tick() >= shieldEnd then
				config.shield = false
				shieldEnd = 0
			end
			if config.autoShield and not config.shield and hum.Health / hum.MaxHealth <= 0.5 then
				config.shield = true
				shieldEnd = tick() + config.shieldTime
			end
			if config.autoKill and hum.Health / hum.MaxHealth * 100 <= config.killThreshold then
				local root = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if root then
					local best, bestDist = nil, math.huge
					for _, player in ipairs(cachedPlayers) do
						local char = player.Character
						local otherRoot = char and char:FindFirstChild("HumanoidRootPart")
						local otherHum = char and char:FindFirstChildOfClass("Humanoid")
						if otherRoot and otherHum and otherHum.Health > 0 then
							local d = (otherRoot.Position - root.Position).Magnitude
							if d < bestDist then
								bestDist = d
								best = otherHum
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
		task.wait(0.25)
		if config.shield and tick() < shieldEnd then
			shieldRing.Visible = true
			shieldText.Text = math.ceil(shieldEnd - tick()) .. "s"
			floatBtn.TextColor3 = Color3.fromRGB(80, 180, 255)
		else
			shieldRing.Visible = false
			shieldText.Text = ""
			floatBtn.TextColor3 = config.color
		end
	end
end)

UserInputService.JumpRequest:Connect(function()
	if config.infiniteJump then
		local hum = getHumanoid()
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

buildMenu()

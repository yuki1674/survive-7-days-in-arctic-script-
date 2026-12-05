-- I-execute habang nakatayo mismo sa base spot mo
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

-- CONFIGURATIONS
local MIN_SPEED = 16
local MAX_SPEED = 1000
local CURRENT_SPEED = 100
local SPEED_ENABLED = false
local ANTI_HUNGER_ENABLED = false
local ANTI_COLD_ENABLED = false
local AUTO_DIG_ENABLED = false
local AUTO_WOOD_FIRE_ENABLED = false
local IS_MINIMIZED = false
local SAVED_BASE_CFRAME: CFrame? = nil

local function getChar()
	return player.Character or player.CharacterAdded:Wait()
end

local function getRoot(): BasePart?
	local char = getChar()
	return char:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function getHumanoid(): Humanoid?
	local char = getChar()
	return char:FindFirstChildOfClass("Humanoid")
end

local function safeTeleport(targetCFrame: CFrame)
	local root = getRoot()
	local hum = getHumanoid()
	if root and hum then
		if hum.Sit then
			hum.Sit = false
			task.wait()
		end
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
		root.CFrame = targetCFrame + Vector3.new(0, 4, 0)
	end
end

-- Auto-save base spot pag-execute
local startRoot = getRoot()
if startRoot then
	SAVED_BASE_CFRAME = startRoot.CFrame + Vector3.new(0, 3, 0)
end

-- GUI SETUP
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ArcticCustomHubV3"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local FULL_SIZE = UDim2.new(0, 235, 0, 358)
local MINI_SIZE = UDim2.new(0, 150, 0, 32)

local frame = Instance.new("Frame")
frame.Size = FULL_SIZE
frame.Position = UDim2.new(0.68, 0, 0.12, 0)
frame.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.ClipsDescendants = true
frame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = frame

-- TOP BAR (Title + Minimize '-' + Close 'X')
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 32)
topBar.BackgroundColor3 = Color3.fromRGB(30, 35, 46)
topBar.BorderSizePixel = 0
topBar.Parent = frame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 8)
topCorner.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -64, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Arctic Hub"
titleLabel.TextColor3 = Color3.fromRGB(235, 240, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 12
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 22)
minBtn.Position = UDim2.new(1, -54, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = topBar
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 5)
mc.Parent = minBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 22)
closeBtn.Position = UDim2.new(1, -27, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 55)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = topBar
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 5)
cc.Parent = closeBtn

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -32)
content.Position = UDim2.new(0, 0, 0, 32)
content.BackgroundTransparency = 1
content.Parent = frame

minBtn.MouseButton1Click:Connect(function()
	IS_MINIMIZED = not IS_MINIMIZED
	if IS_MINIMIZED then
		content.Visible = false
		frame.Size = MINI_SIZE
		minBtn.Text = "+"
	else
		frame.Size = FULL_SIZE
		content.Visible = true
		minBtn.Text = "-"
	end
end)

closeBtn.MouseButton1Click:Connect(function()
	SPEED_ENABLED = false
	ANTI_HUNGER_ENABLED = false
	ANTI_COLD_ENABLED = false
	AUTO_DIG_ENABLED = false
	AUTO_WOOD_FIRE_ENABLED = false
	local hum = getHumanoid()
	if hum then
		hum.WalkSpeed = 16
	end
	screenGui:Destroy()
end)

local function makeButton(text: string, yPos: number, color: Color3, widthScale: number?, xPos: number?)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(widthScale or 1, widthScale and -10 or -16, 0, 29)
	btn.Position = UDim2.new(0, xPos or 8, 0, yPos)
	btn.BackgroundColor3 = color
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Text = text
	btn.Parent = content
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn
	return btn
end

-- ROW 1: BASE TELEPORT
local tpBtn = makeButton("TP to Base", 6, Color3.fromRGB(35, 150, 90), 0.62, 8)
local saveBtn = makeButton("Save Spot", 6, Color3.fromRGB(45, 110, 200), 0.36, 148)

-- ROW 2: RANDOM TREE & FROZEN RIVER
local treeTpBtn = makeButton("TP Random Tree", 40, Color3.fromRGB(40, 125, 85), 0.5, 8)
local riverTpBtn = makeButton("TP Frozen River", 40, Color3.fromRGB(45, 130, 175), 0.5, 121)

-- ROW 3 & 4: SPEED BOOST (16 - 1000)
local speedToggleBtn = makeButton("Speed Boost: OFF", 74, Color3.fromRGB(160, 55, 55))

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(0.46, -8, 0, 27)
speedInput.Position = UDim2.new(0, 8, 0, 108)
speedInput.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
speedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
speedInput.PlaceholderText = "16 - 1000"
speedInput.Text = tostring(CURRENT_SPEED)
speedInput.Font = Enum.Font.GothamBold
speedInput.TextSize = 11
speedInput.ClearTextOnFocus = false
speedInput.Parent = content
local inCorner = Instance.new("UICorner")
inCorner.CornerRadius = UDim.new(0, 6)
inCorner.Parent = speedInput

local setMaxBtn = makeButton("Set 1000", 108, Color3.fromRGB(70, 80, 105), 0.52, 112)
setMaxBtn.Size = UDim2.new(0.52, -10, 0, 27)

-- ROW 5: ANTI-HUNGER & ANTI-COLD
local hungerBtn = makeButton("Anti-Hunger: OFF", 140, Color3.fromRGB(160, 55, 55), 0.5, 8)
local coldBtn = makeButton("Anti-Cold: OFF", 140, Color3.fromRGB(160, 55, 55), 0.5, 121)

-- ROW 6: AUTO-DIG
local digBtn = makeButton("Auto-Dig: OFF", 174, Color3.fromRGB(160, 55, 55))

-- ROW 7: AUTO-FIRE WOOD
local woodFireBtn = makeButton("Auto Fire Wood: OFF", 208, Color3.fromRGB(160, 55, 55))

-- STATUS LABEL
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 38)
statusLabel.Position = UDim2.new(0, 8, 0, 244)
statusLabel.BackgroundTransparency = 1
statusLabel.TextColor3 = Color3.fromRGB(180, 190, 210)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 10
statusLabel.TextWrapped = true
statusLabel.Text = "Ready! May Anti-Cold, Anti-Hunger, Auto-Dig & Wood Fire."
statusLabel.Parent = content

-- 1. BASE TP LOGIC
tpBtn.MouseButton1Click:Connect(function()
	if not SAVED_BASE_CFRAME then
		statusLabel.Text = "Walang naka-save na spot!"
		return
	end
	safeTeleport(SAVED_BASE_CFRAME)
	statusLabel.Text = "Teleported sa Base!"
end)

saveBtn.MouseButton1Click:Connect(function()
	local root = getRoot()
	if root then
		SAVED_BASE_CFRAME = root.CFrame + Vector3.new(0, 3, 0)
		statusLabel.Text = "Bagong base spot naka-save!"
	end
end)

-- 2. TELEPORT TO RANDOM TREE
treeTpBtn.MouseButton1Click:Connect(function()
	local trees: { BasePart } = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		local lower = string.lower(obj.Name)
		if string.find(lower, "tree") or string.find(lower, "pine") or string.find(lower, "spruce") or string.find(lower, "wood") then
			if obj:IsA("Model") then
				local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				if part and part.Anchored then
					table.insert(trees, part)
				end
			elseif obj:IsA("BasePart") and obj.Anchored and obj.Size.Y > 6 then
				table.insert(trees, obj)
			end
		end
	end

	if #trees > 0 then
		local picked = trees[math.random(1, #trees)]
		safeTeleport(picked.CFrame + Vector3.new(4, 2, 0))
		statusLabel.Text = "Teleported sa puno (" .. picked.Parent.Name .. ")"
	else
		statusLabel.Text = "Walang nahanap na tree sa map."
	end
end)

-- 3. TELEPORT TO FROZEN RIVER
riverTpBtn.MouseButton1Click:Connect(function()
	local riverPart: BasePart? = nil
	for _, obj in ipairs(workspace:GetDescendants()) do
		local lower = string.lower(obj.Name)
		if string.find(lower, "river") or string.find(lower, "frozen") or string.find(lower, "ice") then
			if obj:IsA("Model") then
				local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				if p then
					riverPart = p
					break
				end
			elseif obj:IsA("BasePart") and obj.Size.X > 20 then
				riverPart = obj
				break
			end
		end
	end

	if riverPart then
		safeTeleport(riverPart.CFrame + Vector3.new(0, (riverPart.Size.Y / 2) + 3, 0))
		statusLabel.Text = "Teleported sa Frozen River!"
	else
		statusLabel.Text = "Hindi mahanap ang Frozen River part."
	end
end)

-- 4. SPEED BOOST LOGIC (16 - 1000)
local function applySpeedInput()
	local num = tonumber(speedInput.Text)
	if num then
		CURRENT_SPEED = math.clamp(num, MIN_SPEED, MAX_SPEED)
		speedInput.Text = tostring(CURRENT_SPEED)
		if SPEED_ENABLED then
			speedToggleBtn.Text = "Speed Boost: ON (" .. CURRENT_SPEED .. ")"
		end
	else
		speedInput.Text = tostring(CURRENT_SPEED)
	end
end

speedInput.FocusLost:Connect(applySpeedInput)

setMaxBtn.MouseButton1Click:Connect(function()
	CURRENT_SPEED = MAX_SPEED
	speedInput.Text = "1000"
	if SPEED_ENABLED then
		speedToggleBtn.Text = "Speed Boost: ON (1000)"
	end
end)

speedToggleBtn.MouseButton1Click:Connect(function()
	applySpeedInput()
	SPEED_ENABLED = not SPEED_ENABLED
	if SPEED_ENABLED then
		speedToggleBtn.Text = "Speed Boost: ON (" .. CURRENT_SPEED .. ")"
		speedToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 90)
	else
		speedToggleBtn.Text = "Speed Boost: OFF"
		speedToggleBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
		local hum = getHumanoid()
		if hum then
			hum.WalkSpeed = 16
		end
	end
end)

RunService.Heartbeat:Connect(function()
	if not SPEED_ENABLED then return end
	local hum = getHumanoid()
	if hum and hum.Health > 0 and hum.WalkSpeed ~= CURRENT_SPEED then
		hum.WalkSpeed = CURRENT_SPEED
	end
end)

-- 5. ANTI-HUNGER LOGIC
hungerBtn.MouseButton1Click:Connect(function()
	ANTI_HUNGER_ENABLED = not ANTI_HUNGER_ENABLED
	if ANTI_HUNGER_ENABLED then
		hungerBtn.Text = "Anti-Hunger: ON"
		hungerBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 90)
	else
		hungerBtn.Text = "Anti-Hunger: OFF"
		hungerBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
	end
end)

task.spawn(function()
	local keywords = { "hunger", "food", "stomach", "saturation", "energy", "starve" }
	local function isHungerName(name: string): boolean
		local lower = string.lower(name)
		for _, kw in ipairs(keywords) do
			if string.find(lower, kw, 1, true) then
				return true
			end
		end
		return false
	end

	while task.wait(0.25) do
		if not ANTI_HUNGER_ENABLED then continue end
		local char = player.Character
		for _, target in ipairs({ player, char }) do
			if target then
				for attrName, val in pairs(target:GetAttributes()) do
					if typeof(val) == "number" and isHungerName(attrName) and val < 100 then
						target:SetAttribute(attrName, 100)
					end
				end
			end
		end
		for _, container in ipairs({ player, char }) do
			if container then
				for _, obj in ipairs(container:GetDescendants()) do
					if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and isHungerName(obj.Name) and obj.Value < 100 then
						obj.Value = 100
					end
				end
			end
		end
	end
end)

-- 6. ANTI-COLD LOGIC
coldBtn.MouseButton1Click:Connect(function()
	ANTI_COLD_ENABLED = not ANTI_COLD_ENABLED
	if ANTI_COLD_ENABLED then
		coldBtn.Text = "Anti-Cold: ON"
		coldBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 90)
	else
		coldBtn.Text = "Anti-Cold: OFF"
		coldBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
	end
end)

task.spawn(function()
	local coldKeywords = { "cold", "freeze", "frozen", "frost", "chill", "hypothermia", "warm", "warmth", "temp", "temperature", "heat" }
	local function isColdName(name: string): boolean
		local lower = string.lower(name)
		for _, kw in ipairs(coldKeywords) do
			if string.find(lower, kw, 1, true) then
				return true
			end
		end
		return false
	end

	while task.wait(0.2) do
		if not ANTI_COLD_ENABLED then continue end
		local char = player.Character

		-- 1. Attributes sa Player at Character
		for _, target in ipairs({ player, char }) do
			if target then
				for attrName, val in pairs(target:GetAttributes()) do
					if typeof(val) == "number" and isColdName(attrName) then
						local lower = string.lower(attrName)
						-- Kung "warmth/heat/temp" at mababa, itaas sa 100; kung "cold/freeze/frost/chill", ibaba sa 0
						if string.find(lower, "warm", 1, true) or string.find(lower, "heat", 1, true) then
							if val < 100 then
								target:SetAttribute(attrName, 100)
							end
						elseif val > 0 then
							target:SetAttribute(attrName, 0)
						end
					end
				end
			end
		end

		-- 2. NumberValue / IntValue sa Player, Character, at PlayerGui
		for _, container in ipairs({ player, char, player:FindFirstChild("PlayerGui") }) do
			if container then
				for _, obj in ipairs(container:GetDescendants()) do
					if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and isColdName(obj.Name) then
						local lower = string.lower(obj.Name)
						if string.find(lower, "warm", 1, true) or string.find(lower, "heat", 1, true) then
							if obj.Value < 100 then
								obj.Value = 100
							end
						elseif obj.Value > 0 then
							obj.Value = 0
						end
					end
				end
			end
		end
	end
end)

-- 7. AUTO-DIG LOGIC
digBtn.MouseButton1Click:Connect(function()
	AUTO_DIG_ENABLED = not AUTO_DIG_ENABLED
	if AUTO_DIG_ENABLED then
		AUTO_WOOD_FIRE_ENABLED = false
		woodFireBtn.Text = "Auto Fire Wood: OFF"
		woodFireBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
		digBtn.Text = "Auto-Dig: ON"
		digBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 90)
	else
		digBtn.Text = "Auto-Dig: OFF"
		digBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
	end
end)

task.spawn(function()
	while task.wait(0.15) do
		if not AUTO_DIG_ENABLED then continue end
		local char = player.Character
		if not char then continue end

		local tool = char:FindFirstChildOfClass("Tool")
		if not tool or not string.find(string.lower(tool.Name), "shovel") then
			for _, item in ipairs(player.Backpack:GetChildren()) do
				if item:IsA("Tool") and string.find(string.lower(item.Name), "shovel") then
					local hum = getHumanoid()
					if hum then
						hum:EquipTool(item)
						tool = item
					end
					break
				end
			end
		end

		if tool then
			tool:Activate()
			for _, desc in ipairs(tool:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					pcall(function() desc:FireServer() end)
				end
			end
		end
	end
end)

-- 8. AUTO FIRE WOOD LOGIC
woodFireBtn.MouseButton1Click:Connect(function()
	AUTO_WOOD_FIRE_ENABLED = not AUTO_WOOD_FIRE_ENABLED
	if AUTO_WOOD_FIRE_ENABLED then
		AUTO_DIG_ENABLED = false
		digBtn.Text = "Auto-Dig: OFF"
		digBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
		woodFireBtn.Text = "Auto Fire Wood: ON"
		woodFireBtn.BackgroundColor3 = Color3.fromRGB(215, 110, 30)
		statusLabel.Text = "Lumapit sa wood log para sindihan!"
	else
		woodFireBtn.Text = "Auto Fire Wood: OFF"
		woodFireBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55)
	end
end)

task.spawn(function()
	local fireToolKeywords = { "lighter", "flint", "match", "torch", "fire", "ignite" }
	local function isFireTool(name: string): boolean
		local lower = string.lower(name)
		for _, kw in ipairs(fireToolKeywords) do
			if string.find(lower, kw, 1, true) then
				return true
			end
		end
		return false
	end

	while task.wait(0.2) do
		if not AUTO_WOOD_FIRE_ENABLED then continue end
		local char = player.Character
		local root = getRoot()
		if not char or not root then continue end

		local equipped = char:FindFirstChildOfClass("Tool")
		if not equipped or not isFireTool(equipped.Name) then
			for _, item in ipairs(player.Backpack:GetChildren()) do
				if item:IsA("Tool") and isFireTool(item.Name) then
					local hum = getHumanoid()
					if hum then
						hum:EquipTool(item)
						equipped = item
					end
					break
				end
			end
		end

		if equipped then
			equipped:Activate()
			for _, desc in ipairs(equipped:GetDescendants()) do
				if desc:IsA("RemoteEvent") then
					pcall(function() desc:FireServer() end)
				end
			end
		end

		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ProximityPrompt") and obj.Enabled then
				local parentPart = obj.Parent
				if parentPart and parentPart:IsA("BasePart") then
					if (parentPart.Position - root.Position).Magnitude <= 18 then
						pcall(function()
							fireproximityprompt(obj)
						end)
					end
				end
			end
		end

		for _, rem in ipairs(ReplicatedStorage:GetDescendants()) do
			if rem:IsA("RemoteEvent") then
				local lower = string.lower(rem.Name)
				if string.find(lower, "fire") or string.find(lower, "ignite") or string.find(lower, "burn") or string.find(lower, "light") then
					pcall(function() rem:FireServer() end)
				end
			end
		end
	end
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local MIN_SPEED, MAX_SPEED, CURRENT_SPEED = 16, 1000, 100
local SPEED_ON, HUNGER_ON, COLD_ON, DIG_ON, FIRE_ON, SKIP_ON, MINIMIZED = false, false, false, false, false, false, false
local SAVED_BASE = nil

local function getChar() return player.Character or player.CharacterAdded:Wait() end
local function getRoot() local c = getChar() return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar() return c and c:FindFirstChildOfClass("Humanoid") end

local function safeTP(cf)
	local r, h = getRoot(), getHum()
	if r and h then
		if h.Sit then h.Sit = false task.wait() end
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		r.CFrame = cf + Vector3.new(0, 4, 0)
	end
end

local startRoot = getRoot()
if startRoot then SAVED_BASE = startRoot.CFrame + Vector3.new(0, 3, 0) end

local guiParent = gethui and gethui() or player:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("ArcticMiniHub") then guiParent.ArcticMiniHub:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "ArcticMiniHub"
sg.ResetOnSpawn = false
sg.Parent = guiParent

local FULL_SIZE, MINI_SIZE = UDim2.new(0, 190, 0, 286), UDim2.new(0, 125, 0, 26)
local frame = Instance.new("Frame")
frame.Size = FULL_SIZE
frame.Position = UDim2.new(0.72, 0, 0.12, 0)
frame.BackgroundColor3 = Color3.fromRGB(22, 25, 33)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.ClipsDescendants = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 26)
topBar.BackgroundColor3 = Color3.fromRGB(30, 35, 46)
topBar.BorderSizePixel = 0
topBar.Parent = frame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 6)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 8, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Arctic Hub"
title.TextColor3 = Color3.fromRGB(235, 240, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 11
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 20, 0, 18)
minBtn.Position = UDim2.new(1, -44, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.Parent = topBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 4)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 20, 0, 18)
closeBtn.Position = UDim2.new(1, -22, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 55)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 10
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 4)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -26)
content.Position = UDim2.new(0, 0, 0, 26)
content.BackgroundTransparency = 1
content.Parent = frame

minBtn.MouseButton1Click:Connect(function()
	MINIMIZED = not MINIMIZED
	content.Visible = not MINIMIZED
	frame.Size = MINIMIZED and MINI_SIZE or FULL_SIZE
	minBtn.Text = MINIMIZED and "+" or "-"
end)

closeBtn.MouseButton1Click:Connect(function()
	SPEED_ON, HUNGER_ON, COLD_ON, DIG_ON, FIRE_ON, SKIP_ON = false, false, false, false, false, false
	local h = getHum() if h then h.WalkSpeed = 16 end
	sg:Destroy()
end)

local function mkBtn(txt, y, col, wScale, xOff, wPad)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(wScale or 1, wPad or -12, 0, 23)
	b.Position = UDim2.new(0, xOff or 6, 0, y)
	b.BackgroundColor3 = col
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 10
	b.Text = txt
	b.Parent = content
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
	return b
end

local tpBtn = mkBtn("TP Base", 5, Color3.fromRGB(35, 150, 90), 0.62, 6, -8)
local saveBtn = mkBtn("Save", 5, Color3.fromRGB(45, 110, 200), 0.38, 118, -8)
local treeBtn = mkBtn("TP Tree", 32, Color3.fromRGB(40, 125, 85), 0.5, 6, -8)
local riverBtn = mkBtn("TP River", 32, Color3.fromRGB(45, 130, 175), 0.5, 97, -8)
local speedBtn = mkBtn("Speed: OFF", 59, Color3.fromRGB(160, 55, 55))

local speedIn = Instance.new("TextBox")
speedIn.Size = UDim2.new(0.48, -6, 0, 22)
speedIn.Position = UDim2.new(0, 6, 0, 86)
speedIn.BackgroundColor3 = Color3.fromRGB(35, 40, 52)
speedIn.TextColor3 = Color3.new(1, 1, 1)
speedIn.PlaceholderText = "16-1000"
speedIn.Text = tostring(CURRENT_SPEED)
speedIn.Font = Enum.Font.GothamBold
speedIn.TextSize = 10
speedIn.ClearTextOnFocus = false
speedIn.Parent = content
Instance.new("UICorner", speedIn).CornerRadius = UDim.new(0, 5)

local maxBtn = mkBtn("Max 1000", 86, Color3.fromRGB(70, 80, 105), 0.52, 95, -8)
maxBtn.Size = UDim2.new(0.52, -8, 0, 22)

local hungerBtn = mkBtn("Anti-Hunger: OFF", 112, Color3.fromRGB(160, 55, 55))
local coldBtn = mkBtn("Anti-Cold (0): OFF", 139, Color3.fromRGB(160, 55, 55))
local digBtn = mkBtn("Auto-Dig: OFF", 166, Color3.fromRGB(160, 55, 55))
local fireBtn = mkBtn("Auto Fire Wood: OFF", 193, Color3.fromRGB(160, 55, 55))
local skipBtn = mkBtn("Skip 1 Day", 220, Color3.fromRGB(95, 75, 175), 0.48, 6, -8)
local autoSkipBtn = mkBtn("Auto Skip: OFF", 220, Color3.fromRGB(160, 55, 55), 0.52, 95, -8)

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -12, 0, 14)
status.Position = UDim2.new(0, 6, 0, 245)
status.BackgroundTransparency = 1
status.TextColor3 = Color3.fromRGB(170, 180, 200)
status.Font = Enum.Font.Gotham
status.TextSize = 9
status.Text = "Ready!"
status.Parent = content

local function triggerSkipDay()
	local kws = { "skip", "nextday", "advance", "day", "sleep", "time", "night", "pass" }
	for _, c in ipairs({ ReplicatedStorage, workspace }) do
		for _, obj in ipairs(c:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				local l = string.lower(obj.Name)
				for _, kw in ipairs(kws) do
					if string.find(l, kw, 1, true) then
						pcall(function()
							if obj:IsA("RemoteEvent") then obj:FireServer(); obj:FireServer(1); obj:FireServer("Skip") else obj:InvokeServer() end
						end)
						break
					end
				end
			end
		end
	end
	for _, c in ipairs({ ReplicatedStorage, workspace, player }) do
		for _, obj in ipairs(c:GetDescendants()) do
			if (obj:IsA("NumberValue") or obj:IsA("IntValue")) and (string.lower(obj.Name) == "day" or string.lower(obj.Name) == "currentday") then
				pcall(function() obj.Value += 1 end)
			end
		end
	end
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") and obj.Enabled then
			local p = string.lower(obj.Name .. " " .. (obj.Parent and obj.Parent.Name or "") .. " " .. (obj.ActionText or ""))
			if string.find(p, "sleep") or string.find(p, "skip") or string.find(p, "rest") or string.find(p, "bed") then
				pcall(function() fireproximityprompt(obj) end)
			end
		end
	end
	pcall(function() Lighting.ClockTime = 7 end)
end

skipBtn.MouseButton1Click:Connect(function() triggerSkipDay(); status.Text = "Skipped 1 Day!" end)
autoSkipBtn.MouseButton1Click:Connect(function()
	SKIP_ON = not SKIP_ON
	autoSkipBtn.Text = SKIP_ON and "Auto Skip: ON" or "Auto Skip: OFF"
	autoSkipBtn.BackgroundColor3 = SKIP_ON and Color3.fromRGB(35, 150, 90) or Color3.fromRGB(160, 55, 55)
end)
task.spawn(function() while task.wait(1) do if SKIP_ON then triggerSkipDay() end end end)

tpBtn.MouseButton1Click:Connect(function() if SAVED_BASE then safeTP(SAVED_BASE); status.Text = "TP Base!" end end)
saveBtn.MouseButton1Click:Connect(function()
	local r = getRoot()
	if r then SAVED_BASE = r.CFrame + Vector3.new(0, 3, 0); status.Text = "Base Saved!" end
end)

treeBtn.MouseButton1Click:Connect(function()
	local trees = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		local l = string.lower(obj.Name)
		if string.find(l, "tree") or string.find(l, "pine") or string.find(l, "spruce") or string.find(l, "wood") then
			if obj:IsA("Model") then
				local p = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
				if p and p.Anchored then table.insert(trees, p) end
			elseif obj:IsA("BasePart") and obj.Anchored and obj.Size.Y > 6 then
				table.insert(trees, obj)
			end
		end
	end
	if #trees > 0 then safeTP(trees[math.random(1, #trees)].CFrame + Vector3.new(4, 2, 0)); status.Text = "TP Tree!" end
end)

riverBtn.MouseButton1Click:Connect(function()
	for _, obj in ipairs(workspace:GetDescendants()) do
		local l = string.lower(obj.Name)
		if string.find(l, "river") or string.find(l, "frozen") or string.find(l, "ice") then
			local p = obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")) or (obj:IsA("BasePart") and obj.Size.X > 20 and obj or nil)
			if p then safeTP(p.CFrame + Vector3.new(0, (p.Size.Y / 2) + 3, 0)); status.Text = "TP River!"; break end
		end
	end
end)

local function applySpeed()
	local n = tonumber(speedIn.Text)
	if n then
		CURRENT_SPEED = math.clamp(n, MIN_SPEED, MAX_SPEED)
		speedIn.Text = tostring(CURRENT_SPEED)
		if SPEED_ON then speedBtn.Text = "Speed: ON (" .. CURRENT_SPEED .. ")" end
	else
		speedIn.Text = tostring(CURRENT_SPEED)
	end
end
speedIn.FocusLost:Connect(applySpeed)
maxBtn.MouseButton1Click:Connect(function()
	CURRENT_SPEED = MAX_SPEED; speedIn.Text = "1000"
	if SPEED_ON then speedBtn.Text = "Speed: ON (1000)" end
end)
speedBtn.MouseButton1Click:Connect(function()
	applySpeed(); SPEED_ON = not SPEED_ON
	speedBtn.Text = SPEED_ON and ("Speed: ON (" .. CURRENT_SPEED .. ")") or "Speed: OFF"
	speedBtn.BackgroundColor3 = SPEED_ON and Color3.fromRGB(35, 150, 90) or Color3.fromRGB(160, 55, 55)
	if not SPEED_ON then local h = getHum(); if h then h.WalkSpeed = 16 end end
end)
RunService.Heartbeat:Connect(function()
	if SPEED_ON then local h = getHum(); if h and h.Health > 0 and h.WalkSpeed ~= CURRENT_SPEED then h.WalkSpeed = CURRENT_SPEED end end
end)

hungerBtn.MouseButton1Click:Connect(function()
	HUNGER_ON = not HUNGER_ON
	hungerBtn.Text = HUNGER_ON and "Anti-Hunger: ON" or "Anti-Hunger: OFF"
	hungerBtn.BackgroundColor3 = HUNGER_ON and Color3.fromRGB(35, 150, 90) or Color3.fromRGB(160, 55, 55)
end)
task.spawn(function()
	local kws = { "hunger", "food", "stomach", "saturation", "energy", "starve" }
	while task.wait(0.2) do
		if not HUNGER_ON then continue end
		for _, t in ipairs({ player, player.Character, player:FindFirstChild("Backpack"), player:FindFirstChild("PlayerGui") }) do
			if t then
				for k, v in pairs(t:GetAttributes()) do
					for _, kw in ipairs(kws) do if typeof(v) == "number" and string.find(string.lower(k), kw, 1, true) and v < 100 then t:SetAttribute(k, 100) end end
				end
				for _, o in ipairs(t:GetDescendants()) do
					if o:IsA("NumberValue") or o:IsA("IntValue") then
						for _, kw in ipairs(kws) do if string.find(string.lower(o.Name), kw, 1, true) and o.Value < 100 then o.Value = 100 end end
					end
				end
			end
		end
	end
end)

-- LOCK COLD TO 0 / WARMTH TO 100
coldBtn.MouseButton1Click:Connect(function()
	COLD_ON = not COLD_ON
	coldBtn.Text = COLD_ON and "Anti-Cold (0): ON" or "Anti-Cold (0): OFF"
	coldBtn.BackgroundColor3 = COLD_ON and Color3.fromRGB(35, 150, 90) or Color3.fromRGB(160, 55, 55)
	if COLD_ON then status.Text = "Cold locked at 0!" end
end)

local function enforceZeroCold()
	local kws = { "cold", "freeze", "frozen", "frost", "chill", "hypothermia", "warm", "warmth", "temp", "temperature", "heat" }
	for _, t in ipairs({ player, player.Character, player:FindFirstChild("PlayerGui"), player:FindFirstChild("Backpack") }) do
		if t then
			for k, v in pairs(t:GetAttributes()) do
				local l = string.lower(k)
				for _, kw in ipairs(kws) do
					if typeof(v) == "number" and string.find(l, kw, 1, true) then
						if string.find(l, "warm") or string.find(l, "heat") then
							if v < 100 then pcall(function() t:SetAttribute(k, 100) end) end
						elseif v ~= 0 then
							pcall(function() t:SetAttribute(k, 0) end)
						end
					end
				end
			end
			for _, o in ipairs(t:GetDescendants()) do
				if o:IsA("NumberValue") or o:IsA("IntValue") then
					local l = string.lower(o.Name)
					for _, kw in ipairs(kws) do
						if string.find(l, kw, 1, true) then
							if string.find(l, "warm") or string.find(l, "heat") then
								if o.Value < 100 then pcall(function() o.Value = 100 end) end
							elseif o.Value ~= 0 then
								pcall(function() o.Value = 0 end)
							end
						end
					end
				end
			end
		end
	end
	local char = player.Character
	if char then
		pcall(function() char:SetAttribute("Cold", 0) end)
	end
end

RunService.Heartbeat:Connect(function()
	if COLD_ON then enforceZeroCold() end
end)

digBtn.MouseButton1Click:Connect(function()
	DIG_ON = not DIG_ON
	if DIG_ON then FIRE_ON = false; fireBtn.Text = "Auto Fire Wood: OFF"; fireBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55) end
	digBtn.Text = DIG_ON and "Auto-Dig: ON" or "Auto-Dig: OFF"
	digBtn.BackgroundColor3 = DIG_ON and Color3.fromRGB(35, 150, 90) or Color3.fromRGB(160, 55, 55)
end)
task.spawn(function()
	while task.wait(0.15) do
		if not DIG_ON or not player.Character then continue end
		local tool = player.Character:FindFirstChildOfClass("Tool")
		if not tool or not string.find(string.lower(tool.Name), "shovel") then
			for _, it in ipairs(player.Backpack:GetChildren()) do
				if it:IsA("Tool") and string.find(string.lower(it.Name), "shovel") then
					local h = getHum(); if h then h:EquipTool(it); tool = it end; break
				end
			end
		end
		if tool then
			tool:Activate()
			for _, d in ipairs(tool:GetDescendants()) do if d:IsA("RemoteEvent") then pcall(function() d:FireServer() end) end end
		end
	end
end)

fireBtn.MouseButton1Click:Connect(function()
	FIRE_ON = not FIRE_ON
	if FIRE_ON then DIG_ON = false; digBtn.Text = "Auto-Dig: OFF"; digBtn.BackgroundColor3 = Color3.fromRGB(160, 55, 55) end
	fireBtn.Text = FIRE_ON and "Auto Fire Wood: ON" or "Auto Fire Wood: OFF"
	fireBtn.BackgroundColor3 = FIRE_ON and Color3.fromRGB(215, 110, 30) or Color3.fromRGB(160, 55, 55)
end)
task.spawn(function()
	local kws = { "lighter", "flint", "match", "torch", "fire", "ignite" }
	while task.wait(0.2) do
		local r = getRoot()
		if not FIRE_ON or not player.Character or not r then continue end
		local eq = player.Character:FindFirstChildOfClass("Tool")
		if not eq then
			for _, it in ipairs(player.Backpack:GetChildren()) do
				if it:IsA("Tool") then
					for _, kw in ipairs(kws) do if string.find(string.lower(it.Name), kw, 1, true) then local h = getHum(); if h then h:EquipTool(it); eq = it end; break end end
				end
			end
		end
		if eq then
			eq:Activate()
			for _, d in ipairs(eq:GetDescendants()) do if d:IsA("RemoteEvent") then pcall(function() d:FireServer() end) end end
		end
		for _, o in ipairs(workspace:GetDescendants()) do
			if o:IsA("ProximityPrompt") and o.Enabled and o.Parent and o.Parent:IsA("BasePart") and (o.Parent.Position - r.Position).Magnitude <= 18 then
				pcall(function() fireproximityprompt(o) end)
			end
		end
		for _, rem in ipairs(ReplicatedStorage:GetDescendants()) do
			if rem:IsA("RemoteEvent") then
				local l = string.lower(rem.Name)
				if string.find(l, "fire") or string.find(l, "ignite") or string.find(l, "burn") or string.find(l, "light") then pcall(function() rem:FireServer() end) end
			end
		end
	end
end)

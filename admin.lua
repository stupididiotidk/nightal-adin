--[[
    NIGHTFALL ADMIN
    PART 1/3
    GUI + INTELLISENSE
]]
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Config = {
	Accent = Color3.fromRGB(155, 115, 255),
	Background = Color3.fromRGB(15, 15, 19),
	Surface = Color3.fromRGB(23, 23, 29),
	Hover = Color3.fromRGB(35, 33, 45),
	Text = Color3.fromRGB(235, 235, 242),
	Muted = Color3.fromRGB(125, 125, 140),
	Success = Color3.fromRGB(120, 220, 160),
	Error = Color3.fromRGB(255, 110, 110),
	FlySpeed = 50
}
local Commands = {
	{
		Name = ";fly",
		Description = "Enable flight mode",
		Category = "MOVEMENT"
	},
	{
		Name = ";unfly",
		Description = "Disable flight mode",
		Category = "MOVEMENT"
	},
	{
		Name = ";fps",
		Description = "Toggle FPS counter",
		Category = "VISUAL"
	},
	{
		Name = ";cmds",
		Description = "Display available commands",
		Category = "UTILITY"
	},
	{
		Name = ";speed",
		Description = "Change walkspeed (e.g. ;speed 50)",
		Category = "MOVEMENT"
	},
	{
		Name = ";unspeed",
		Description = "Restore original walkspeed",
		Category = "MOVEMENT"
	},
	{
		Name = ";tp",
		Description = "Teleport to a random player",
		Category = "PLAYER"
	},
	{
		Name = ";orbit",
		Description = "Orbit around player (e.g. ;orbit Builderman)",
		Category = "MOVEMENT"
	},
	{
		Name = ";unorbit",
		Description = "Stop orbiting",
		Category = "MOVEMENT"
	},
	{
		Name = ";noclip",
		Description = "Walk through collidable parts",
		Category = "MOVEMENT"
	},
	{
		Name = ";clip",
		Description = "Restore character collisions",
		Category = "MOVEMENT"
	},
	{
		Name = ";flyspeed",
		Description = "Change flight speed (e.g. ;flyspeed 100)",
		Category = "MOVEMENT"
	},
	{
		Name = ";spin",
		Description = "Spin your character continuously",
		Category = "MOVEMENT"
	},
	{
		Name = ";unspin",
		Description = "Stop spinning",
		Category = "MOVEMENT"
	},
	{
		Name = ";wallwalk",
		Description = "Hold SPACE to walk on walls",
		Category = "MOVEMENT"
	},
	{
		Name = ";unwallwalk",
		Description = "Disable wall walking",
		Category = "MOVEMENT"
	},
	{
		Name = ";ragdoll",
		Description = "Swim through the air",
		Category = "MOVEMENT"
	},
	{
		Name = ";unragdoll",
		Description = "Disable air swimming",
		Category = "MOVEMENT"
	},
	{
		Name = ";gravity",
		Description = "Change world gravity",
		Category = "MOVEMENT"
	},
	{
		Name = ";ungravity",
		Description = "Reset gravity to default",
		Category = "MOVEMENT"
	},
}
--// HELPERS
local function tween(object, properties, duration, style)
	local t = TweenService:Create(
		object,
		TweenInfo.new(
			duration or 0.2,
			style or Enum.EasingStyle.Quart,
			Enum.EasingDirection.Out
		),
		properties
	)
	t:Play()
	return t
end
local function corner(object, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = object
end
local function stroke(object, color, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Transparency = transparency or 0
	s.Thickness = 1
	s.Parent = object
	return s
end
--// GUI
local GUI = Instance.new("ScreenGui")
GUI.Name = "NightfallCommandBar"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 100
GUI.Parent = Player:WaitForChild("PlayerGui")
local Container = Instance.new("Frame")
Container.Name = "Container"
Container.Size = UDim2.fromOffset(510, 62)
Container.Position = UDim2.new(0.5, 0, 0.78, 0)
Container.AnchorPoint = Vector2.new(0.5, 0.5)
Container.BackgroundColor3 = Config.Background
Container.BorderSizePixel = 0
Container.Parent = GUI
corner(Container, 9)
local MainStroke = stroke(
	Container,
	Color3.fromRGB(65, 60, 78),
	0.15
)
local AccentLine = Instance.new("Frame")
AccentLine.Size = UDim2.new(0, 0, 0, 2)
AccentLine.Position = UDim2.fromOffset(12, 0)
AccentLine.BackgroundColor3 = Config.Accent
AccentLine.BorderSizePixel = 0
AccentLine.Parent = Container
corner(AccentLine, 5)
local Icon = Instance.new("TextLabel")
Icon.Size = UDim2.fromOffset(35, 35)
Icon.Position = UDim2.fromOffset(12, 13)
Icon.BackgroundColor3 = Color3.fromRGB(37, 32, 49)
Icon.Text = ">"
Icon.TextColor3 = Config.Accent
Icon.Font = Enum.Font.Code
Icon.TextSize = 21
Icon.Parent = Container
corner(Icon, 6)
local Input = Instance.new("TextBox")
Input.Name = "CommandInput"
Input.Size = UDim2.new(1, -115, 0, 35)
Input.Position = UDim2.fromOffset(56, 13)
Input.BackgroundTransparency = 1
Input.ClearTextOnFocus = false
Input.MultiLine = false
Input.Text = ""
Input.PlaceholderText = "Enter a command..."
Input.PlaceholderColor3 = Config.Muted
Input.TextColor3 = Config.Text
Input.TextSize = 15
Input.Font = Enum.Font.Code
Input.TextXAlignment = Enum.TextXAlignment.Left
Input.Parent = Container
local Status = Instance.new("TextLabel")
Status.Size = UDim2.fromOffset(65, 25)
Status.Position = UDim2.new(1, -75, 0, 18)
Status.BackgroundTransparency = 1
Status.Text = "READY"
Status.TextColor3 = Config.Muted
Status.TextSize = 10
Status.Font = Enum.Font.GothamBold
Status.Parent = Container
--// COMPACT SCROLLABLE INTELLISENSE
local Dropdown = Instance.new("ScrollingFrame")
Dropdown.Name = "Intellisense"
Dropdown.Size = UDim2.fromOffset(510, 0)
Dropdown.Position = UDim2.new(0.5, 0, 0.78, -42)
Dropdown.AnchorPoint = Vector2.new(0.5, 1)
Dropdown.BackgroundColor3 = Config.Background
Dropdown.BorderSizePixel = 0
Dropdown.ClipsDescendants = true
Dropdown.Visible = false
Dropdown.CanvasSize = UDim2.new(0, 0, 0, 0)
Dropdown.AutomaticCanvasSize = Enum.AutomaticSize.Y
Dropdown.ScrollingDirection = Enum.ScrollingDirection.Y
Dropdown.ScrollBarThickness = 3
Dropdown.ScrollBarImageColor3 = Config.Accent
Dropdown.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
Dropdown.Parent = GUI
corner(Dropdown, 9)
stroke(Dropdown, Color3.fromRGB(65, 60, 78), 0.2)
local Padding = Instance.new("UIPadding")
Padding.PaddingTop = UDim.new(0, 7)
Padding.PaddingBottom = UDim.new(0, 7)
Padding.PaddingLeft = UDim.new(0, 7)
Padding.PaddingRight = UDim.new(0, 7)
Padding.Parent = Dropdown
local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 4)
List.SortOrder = Enum.SortOrder.LayoutOrder
List.Parent = Dropdown

--// DRAGGABLE COMMAND BAR
Icon.Active = true

local dragging = false
local dragInput
local dragStart
local startPosition

local function updateDropdownPosition()
	Dropdown.Position = UDim2.fromOffset(
		Container.AbsolutePosition.X + Container.AbsoluteSize.X / 2,
		Container.AbsolutePosition.Y - 8
	)
end

local function updateDrag(input)
	local delta = input.Position - dragStart

	Container.Position = UDim2.new(
		startPosition.X.Scale,
		startPosition.X.Offset + delta.X,
		startPosition.Y.Scale,
		startPosition.Y.Offset + delta.Y
	)

	updateDropdownPosition()
end

Icon.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPosition = Container.Position

		if input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end
end)

UIS.InputChanged:Connect(function(input)
	if not dragging then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input == dragInput then
		updateDrag(input)
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input == dragInput then
		dragging = false
		dragInput = nil
	end
end)

local suggestions = {}
local selected = 1
local dropdownOpen = false
local function closeDropdown()
	if not dropdownOpen then return end
	dropdownOpen = false
	tween(Dropdown, {
		Size = UDim2.fromOffset(510, 0),
		BackgroundTransparency = 0.3
	}, 0.16)
	task.delay(0.17, function()
		if not dropdownOpen then
			Dropdown.Visible = false
		end
	end)
end
local function openDropdown()
	if dropdownOpen or #suggestions == 0 then
		return
	end
	dropdownOpen = true
	Dropdown.Visible = true
	Dropdown.CanvasPosition = Vector2.zero
	Dropdown.BackgroundTransparency = 0
	local targetHeight = math.min(
		#suggestions * 34 + 14,
		150
	)
	tween(Dropdown, {
		Size = UDim2.fromOffset(510, targetHeight)
	}, 0.23, Enum.EasingStyle.Quart)
end
local function updateSelection()
	for _, child in ipairs(Dropdown:GetChildren()) do
		if child:IsA("TextButton") then
			local active = child.LayoutOrder == selected
			tween(child, {
				BackgroundColor3 = active and Config.Hover or Config.Surface
			}, 0.12)
			local indicator = child:FindFirstChild("Indicator")
			if indicator then
				tween(indicator, {
					BackgroundTransparency = active and 0 or 1
				}, 0.12)
			end
		end
	end
end
local function completeCommand()
	local command = suggestions[selected]
	if not command then return end
	Input.Text = command.Name
	Input.CursorPosition = #Input.Text + 1
	closeDropdown()
end
local function refreshSuggestions()
	local query = string.lower(Input.Text)
	suggestions = {}
	selected = 1
	-- Find matching commands
	for _, command in ipairs(Commands) do
		local name = command.Name:lower()
		local cleanName = name:sub(2)
		if query == ""
			or name:sub(1, #query) == query
			or cleanName:sub(1, #query) == query then
			table.insert(suggestions, command)
		end
	end
	-- Sort alphabetically
	table.sort(suggestions, function(a, b)
		return a.Name < b.Name
	end)
	-- Remove previous suggestions
	for _, child in ipairs(Dropdown:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	-- Create suggestion entries
	for index, command in ipairs(suggestions) do
		local Item = Instance.new("TextButton")
		Item.Name = command.Name
		Item.Size = UDim2.new(1, 0, 0, 30)
		Item.BackgroundColor3 = Config.Surface
		Item.BorderSizePixel = 0
		Item.Text = ""
		Item.LayoutOrder = index
		Item.AutoButtonColor = false
		Item.Parent = Dropdown
		corner(Item, 5)
		-- Selection indicator
		local Indicator = Instance.new("Frame")
		Indicator.Name = "Indicator"
		Indicator.Size = UDim2.new(0, 2, 0, 16)
		Indicator.Position = UDim2.fromOffset(0, 7)
		Indicator.BackgroundColor3 = Config.Accent
		Indicator.BackgroundTransparency = 1
		Indicator.BorderSizePixel = 0
		Indicator.Parent = Item
		-- Command name
		local Name = Instance.new("TextLabel")
		Name.Size = UDim2.fromOffset(85, 30)
		Name.Position = UDim2.fromOffset(12, 0)
		Name.BackgroundTransparency = 1
		Name.Text = command.Name
		Name.TextColor3 = Config.Text
		Name.TextSize = 12
		Name.Font = Enum.Font.Code
		Name.TextXAlignment = Enum.TextXAlignment.Left
		Name.Parent = Item
		-- Description
		local Description = Instance.new("TextLabel")
		Description.Size = UDim2.new(1, -190, 1, 0)
		Description.Position = UDim2.fromOffset(100, 0)
		Description.BackgroundTransparency = 1
		Description.Text = command.Description
		Description.TextColor3 = Config.Muted
		Description.TextSize = 10
		Description.Font = Enum.Font.Gotham
		Description.TextXAlignment = Enum.TextXAlignment.Left
		Description.TextTruncate = Enum.TextTruncate.AtEnd
		Description.Parent = Item
		-- Category
		local Category = Instance.new("TextLabel")
		Category.Size = UDim2.fromOffset(75, 30)
		Category.Position = UDim2.new(1, -83, 0, 0)
		Category.BackgroundTransparency = 1
		Category.Text = command.Category
		Category.TextColor3 = Config.Accent
		Category.TextSize = 9
		Category.Font = Enum.Font.GothamBold
		Category.Parent = Item
		-- Hover
		Item.MouseEnter:Connect(function()
			selected = index
			updateSelection()
		end)
		-- Click to autocomplete
		Item.MouseButton1Click:Connect(function()
			selected = index
			completeCommand()
			Input:CaptureFocus()
		end)
	end
	-- Update selection
	updateSelection()
	-- Show or hide dropdown
	if #suggestions > 0 and Input:IsFocused() then
		openDropdown()
	else
		closeDropdown()
	end
end
--[[
    NIGHTFALL ADMIN
    PART 2/3
    FLY + FPS + SPASM SYSTEMS
]]
--// FLY SYSTEM
local flying = false
local flyConnection
local flyVelocity
local flyGyro
local function stopFly()
	flying = false
	if flyConnection then
		flyConnection:Disconnect()
		flyConnection = nil
	end
	if flyVelocity then
		flyVelocity:Destroy()
		flyVelocity = nil
	end
	if flyGyro then
		flyGyro:Destroy()
		flyGyro = nil
	end
end
local function toggleFly()
	if flying then
		stopFly()
		return
	end
	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root then
		return
	end
	flying = true
	flyVelocity = Instance.new("BodyVelocity")
	flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
	flyVelocity.Velocity = Vector3.zero
	flyVelocity.Parent = root
	flyGyro = Instance.new("BodyGyro")
	flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	flyGyro.P = 10000
	flyGyro.Parent = root
	flyConnection = RunService.RenderStepped:Connect(function()
		if not root.Parent then
			stopFly()
			return
		end
		local cf = Camera.CFrame
		local movement = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then
			movement += cf.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.S) then
			movement -= cf.LookVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.A) then
			movement -= cf.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.D) then
			movement += cf.RightVector
		end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then
			movement += Vector3.yAxis
		end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			movement -= Vector3.yAxis
		end
		flyVelocity.Velocity = movement.Magnitude > 0
			and movement.Unit * Config.FlySpeed
			or Vector3.zero
		flyGyro.CFrame = cf
	end)
end
--// FPS COUNTER
local fpsEnabled = false
local fpsGui
local fpsConnection
local function toggleFPS()
	fpsEnabled = not fpsEnabled
	if fpsEnabled then
		fpsGui = Instance.new("TextLabel")
		fpsGui.Name = "FPSCounter"
		fpsGui.Size = UDim2.fromOffset(115, 30)
		fpsGui.Position = UDim2.fromOffset(15, 15)
		fpsGui.BackgroundColor3 = Config.Background
		fpsGui.BackgroundTransparency = 0.1
		fpsGui.TextColor3 = Config.Success
		fpsGui.Text = "FPS  --"
		fpsGui.Font = Enum.Font.Code
		fpsGui.TextSize = 13
		fpsGui.Parent = GUI
		corner(fpsGui, 6)
		stroke(fpsGui, Color3.fromRGB(60, 65, 70), 0.3)
		local frames = 0
		local elapsed = 0
		fpsConnection = RunService.RenderStepped:Connect(function(dt)
			frames += 1
			elapsed += dt
			if elapsed >= 1 then
				if fpsGui and fpsGui.Parent then
					fpsGui.Text = "FPS  " .. frames
				end
				frames = 0
				elapsed = 0
			end
		end)
	else
		if fpsConnection then
			fpsConnection:Disconnect()
			fpsConnection = nil
		end
		if fpsGui then
			fpsGui:Destroy()
			fpsGui = nil
		end
	end
end
--// SPEED SYSTEM
local originalSpeed = 16
local speedChanged = false
local function setSpeed(amount)
	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	if not speedChanged then
		originalSpeed = humanoid.WalkSpeed
		speedChanged = true
	end
	humanoid.WalkSpeed = math.clamp(amount, 0, 100)
	return true
end
local function resetSpeed()
	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	humanoid.WalkSpeed = speedChanged and originalSpeed or 16
	speedChanged = false
	return true
end
--// TELEPORT SYSTEM
local function teleportToPlayer(targetName)
	if not targetName or targetName == "" then
		return false, "ENTER PLAYER NAME"
	end
	local target
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			if plr.Name:lower():sub(1, #targetName) == targetName:lower()
				or plr.DisplayName:lower():sub(1, #targetName) == targetName:lower() then
				target = plr
				break
			end
		end
	end
	if not target then
		return false, "PLAYER NOT FOUND"
	end
	local character = Player.Character
	local targetCharacter = target.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")
	if not root or not targetRoot then
		return false, "CHARACTER NOT FOUND"
	end
	root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
	return true, "TELEPORTED"
end
--// CHARACTER ORBIT SYSTEM
local orbiting = false
local orbitConnection
local orbitTarget
local orbitAngle = 0
local ORBIT_RADIUS = 8
local ORBIT_SPEED = 2.5
local ORBIT_HEIGHT = 2
local function stopOrbit()
	orbiting = false
	orbitTarget = nil
	if orbitConnection then
		orbitConnection:Disconnect()
		orbitConnection = nil
	end
end
local function startOrbit(targetName)
	stopOrbit()
	if not targetName or targetName == "" then
		return false, "ENTER PLAYER NAME"
	end
	local target
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= Player then
			local query = targetName:lower()
			if plr.Name:lower():sub(1, #query) == query
				or plr.DisplayName:lower():sub(1, #query) == query then
				target = plr
				break
			end
		end
	end
	if not target then
		return false, "PLAYER NOT FOUND"
	end
	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return false, "CHARACTER NOT READY"
	end
	orbiting = true
	orbitTarget = target
	orbitAngle = 0
	orbitConnection = RunService.Heartbeat:Connect(function(dt)
		if not orbiting then return end
		local currentCharacter = Player.Character
		local currentRoot = currentCharacter
			and currentCharacter:FindFirstChild("HumanoidRootPart")
		local targetCharacter = orbitTarget.Character
		local targetRoot = targetCharacter
			and targetCharacter:FindFirstChild("HumanoidRootPart")
		if not currentRoot or not targetRoot then
			stopOrbit()
			return
		end
		orbitAngle += dt * ORBIT_SPEED
		local offset = Vector3.new(
			math.cos(orbitAngle) * ORBIT_RADIUS,
			ORBIT_HEIGHT,
			math.sin(orbitAngle) * ORBIT_RADIUS
		)
		local destination = targetRoot.Position + offset
		-- Calculate facing direction toward the target.
		local lookAt = Vector3.new(
			targetRoot.Position.X,
			destination.Y,
			targetRoot.Position.Z
		)
		currentRoot.CFrame = CFrame.lookAt(destination, lookAt)
	end)
	return true, "ORBIT STARTED"
end
--// NIGHTFALL NOCLIP SYSTEM (R6 + R15)
local noclipEnabled = false
local noclipConnection
local noclipAddedConnection
local originalCollision = {}
local originalClimbingState
local function applyNoclip(part)
	if not part:IsA("BasePart") then
		return
	end
	if originalCollision[part] == nil then
		originalCollision[part] = part.CanCollide
	end
	part.CanCollide = false
end
local function stopNoclip()
	noclipEnabled = false
	if noclipConnection then
		noclipConnection:Disconnect()
		noclipConnection = nil
	end
	if noclipAddedConnection then
		noclipAddedConnection:Disconnect()
		noclipAddedConnection = nil
	end
	for part, original in pairs(originalCollision) do
		if part and part.Parent then
			part.CanCollide = original
		end
	end
	table.clear(originalCollision)
	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and originalClimbingState ~= nil then
		humanoid:SetStateEnabled(
			Enum.HumanoidStateType.Climbing,
			originalClimbingState
		)
	end
	originalClimbingState = nil
end
local function toggleNoclip()
	if noclipEnabled then
		stopNoclip()
		return false
	end
	local character = Player.Character
	if not character then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	noclipEnabled = true
	originalClimbingState = humanoid:GetStateEnabled(
		Enum.HumanoidStateType.Climbing
	)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
	local function updateCharacter()
		local currentCharacter = Player.Character
		if not currentCharacter then
			return
		end
		for _, part in ipairs(currentCharacter:GetDescendants()) do
			if part:IsA("BasePart") then
				applyNoclip(part)
			end
		end
	end
	updateCharacter()
	noclipAddedConnection = character.DescendantAdded:Connect(function(part)
		if noclipEnabled then
			applyNoclip(part)
		end
	end)
	-- Stepped runs before physics and supports both R6 and R15 characters.
	noclipConnection = RunService.Stepped:Connect(function()
		if not noclipEnabled then
			return
		end
		if not Player.Character then
			stopNoclip()
			return
		end
		updateCharacter()
	end)
	return true
end
--// FLY SPEED SYSTEM
local function setFlySpeed(amount)
	if not amount or amount < 1 then
		return false
	end

	Config.FlySpeed = math.clamp(amount, 1, 1000)

	return true
end
--// SPIN SYSTEM
local spinning = false
local spinVelocity
local spinSpeed = 30
local function stopSpin()
	spinning = false

	if spinVelocity then
		spinVelocity:Destroy()
		spinVelocity = nil
	end

	if flyGyro then
		flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
	end
end
local function toggleSpin(speed)
	if spinning then
		stopSpin()
		return false
	end

	local character = Player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	spinSpeed = math.clamp(tonumber(speed) or 30, 1, 1000000000)
	spinning = true

	spinVelocity = Instance.new("BodyAngularVelocity")
	spinVelocity.MaxTorque = Vector3.new(0, 1e6, 0)
	spinVelocity.AngularVelocity = Vector3.new(0, spinSpeed, 0)
	spinVelocity.P = 10000
	spinVelocity.Parent = root

	if flyGyro then
		flyGyro.MaxTorque = Vector3.new(1e6, 0, 1e6)
	end

	return true
end

--// WALL WALK GRAVITY SYSTEM

local wallWalkEnabled = false
local wallWalkActive = false
local wallWalkConnection

local wallAttachment
local wallAlign
local wallForce

local wallWalkNormal = Vector3.yAxis
local wallWalkOriginalAutoRotate
local wallWalkNoSurfaceTime = 0

local function deactivateWallWalk()
	if not wallWalkActive then
		return
	end

	wallWalkActive = false

	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if wallAlign then
		wallAlign:Destroy()
		wallAlign = nil
	end

	if wallForce then
		wallForce:Destroy()
		wallForce = nil
	end

	if wallAttachment then
		wallAttachment:Destroy()
		wallAttachment = nil
	end

	if humanoid then
		humanoid.AutoRotate = wallWalkOriginalAutoRotate
		humanoid:ChangeState(Enum.HumanoidStateType.Running)
	end
end

local function stopWallWalk()
	wallWalkEnabled = false

	deactivateWallWalk()

	if wallWalkConnection then
		wallWalkConnection:Disconnect()
		wallWalkConnection = nil
	end

	wallWalkNormal = Vector3.yAxis
end

local function toggleWallWalkMode()
	if not wallWalkEnabled then
		return
	end

	if wallWalkActive then
		deactivateWallWalk()
		return
	end

	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root then
		return
	end

	wallWalkActive = true
	wallWalkNoSurfaceTime = 0
	wallWalkNormal = Vector3.yAxis

	wallWalkOriginalAutoRotate = humanoid.AutoRotate
	humanoid.AutoRotate = false
	humanoid:ChangeState(Enum.HumanoidStateType.Physics)

	wallAttachment = Instance.new("Attachment")
	wallAttachment.Name = "NightfallWallAttachment"
	wallAttachment.Parent = root

	wallAlign = Instance.new("AlignOrientation")
	wallAlign.Mode = Enum.OrientationAlignmentMode.OneAttachment
	wallAlign.Attachment0 = wallAttachment
	wallAlign.Responsiveness = 50
	wallAlign.MaxTorque = 1000000000
	wallAlign.RigidityEnabled = false
	wallAlign.Parent = root

	wallForce = Instance.new("VectorForce")
	wallForce.Attachment0 = wallAttachment
	wallForce.RelativeTo = Enum.ActuatorRelativeTo.World
	wallForce.ApplyAtCenterOfMass = true
	wallForce.Parent = root
end

local function toggleWallWalk()
	if wallWalkEnabled then
		stopWallWalk()
		return false
	end

	wallWalkEnabled = true
	return true
end

local function updateWallWalk(dt)
	if not wallWalkActive then
		return
	end

	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoid or not root then
		deactivateWallWalk()
		return
	end

	-- Find the nearest walkable surface.

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {character}
	params.IgnoreWater = true

	local directions = {
		-wallWalkNormal,
		Vector3.new(0, -1, 0),
		Vector3.new(0, 1, 0),
		Vector3.new(1, 0, 0),
		Vector3.new(-1, 0, 0),
		Vector3.new(0, 0, 1),
		Vector3.new(0, 0, -1),
	}

	local closestResult
	local closestDistance = math.huge

	for _, direction in ipairs(directions) do
		local result = workspace:Raycast(
			root.Position,
			direction.Unit * 4.5,
			params
		)

		if result and result.Distance < closestDistance then
			closestResult = result
			closestDistance = result.Distance
		end
	end

	if closestResult then
		wallWalkNormal = closestResult.Normal
		wallWalkNoSurfaceTime = 0
	else
		wallWalkNoSurfaceTime += dt

		if wallWalkNoSurfaceTime > 0.3 then
			deactivateWallWalk()
			return
		end
	end

	local normal = wallWalkNormal

	-- Cancel normal gravity and pull toward the surface.

	local mass = root.AssemblyMass

	wallForce.Force =
		Vector3.new(0, workspace.Gravity * mass, 0)
	- normal * (workspace.Gravity * mass * 1.5)

	-- Camera-relative movement along the surface.

	local cameraForward = Camera.CFrame.LookVector

	local forward = cameraForward
	- normal * cameraForward:Dot(normal)

	if forward.Magnitude < 0.05 then
		forward = root.CFrame.LookVector
		- normal * root.CFrame.LookVector:Dot(normal)
	end

	if forward.Magnitude < 0.05 then
		forward = normal:Cross(Vector3.xAxis)
	end

	forward = forward.Unit

	local right = forward:Cross(normal).Unit

	local movement = Vector3.zero

	if UIS:IsKeyDown(Enum.KeyCode.W) then
		movement += forward
	end

	if UIS:IsKeyDown(Enum.KeyCode.S) then
		movement -= forward
	end

	if UIS:IsKeyDown(Enum.KeyCode.D) then
		movement += right
	end

	if UIS:IsKeyDown(Enum.KeyCode.A) then
		movement -= right
	end

	if movement.Magnitude > 0 then
		movement = movement.Unit
	end

	root.AssemblyLinearVelocity =
		movement * humanoid.WalkSpeed

	-- Rotate the character to match the surface.

	wallAlign.CFrame = CFrame.lookAt(
		Vector3.zero,
		forward,
		normal
	)
end


--// NIGHTFALL RAGDOLL SYSTEM

local ragdolled = false
local ragdollMotors = {}
local ragdollConstraints = {}
local ragdollAttachments = {}

local function ragdollCharacter()
	if ragdolled then return end

	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not character or not humanoid then return end

	ragdolled = true

	humanoid.BreakJointsOnDeath = false
	humanoid.RequiresNeck = false
	humanoid.AutoRotate = false

	for _, motor in ipairs(character:GetDescendants()) do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
			local attachment0 = Instance.new("Attachment")
			attachment0.CFrame = motor.C0
			attachment0.Parent = motor.Part0

			local attachment1 = Instance.new("Attachment")
			attachment1.CFrame = motor.C1
			attachment1.Parent = motor.Part1

			local socket = Instance.new("BallSocketConstraint")
			socket.Attachment0 = attachment0
			socket.Attachment1 = attachment1
			socket.LimitsEnabled = true
			socket.UpperAngle = 45
			socket.TwistLimitsEnabled = true
			socket.TwistLowerAngle = -45
			socket.TwistUpperAngle = 45
			socket.Parent = motor.Parent

			table.insert(ragdollMotors, motor)
			table.insert(ragdollConstraints, socket)
			table.insert(ragdollAttachments, attachment0)
			table.insert(ragdollAttachments, attachment1)

			motor.Enabled = false
		end
	end

	humanoid:ChangeState(Enum.HumanoidStateType.Physics)
end

local function unragdollCharacter()
	if not ragdolled then return end

	local character = Player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	for _, motor in ipairs(ragdollMotors) do
		if motor.Parent then
			motor.Enabled = true
		end
	end

	for _, constraint in ipairs(ragdollConstraints) do
		constraint:Destroy()
	end

	for _, attachment in ipairs(ragdollAttachments) do
		attachment:Destroy()
	end

	table.clear(ragdollMotors)
	table.clear(ragdollConstraints)
	table.clear(ragdollAttachments)

	ragdolled = false

	if humanoid then
		humanoid.AutoRotate = true
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end
--// GRAVITY SYSTEM

local defaultGravity = workspace.Gravity

local function setGravity(value)
	value = tonumber(value)

	if not value then
		return false
	end

	workspace.Gravity = math.clamp(value, 0, 100000)
	return true
end

local function resetGravity()
	workspace.Gravity = defaultGravity
end


--// CHARACTER CLEANUP
Player.CharacterAdded:Connect(function()
	stopFly()
	stopOrbit()
	stopNoclip()
	stopSpin()
	stopWallWalk()
	unragdollCharacter()
end)
print("[NIGHTFALL] Character systems loaded.")
--[[
    NIGHTFALL ADMIN
    PART 3/3
    COMMAND EXECUTION + KEYBINDS + ANIMATIONS
]]
--// STATUS SYSTEM
local statusToken = 0
local function setStatus(message, color)
	statusToken += 1
	local token = statusToken
	Status.Text = message
	Status.TextColor3 = color
	tween(AccentLine, {
		Size = UDim2.new(1, -24, 0, 2)
	}, 0.2)
	task.delay(0.65, function()
		if token ~= statusToken then
			return
		end
		tween(AccentLine, {
			Size = UDim2.new(0, 0, 0, 2)
		}, 0.25)
		Status.Text = "READY"
		Status.TextColor3 = Config.Muted
	end)
end
--// COMMAND EXECUTION
local function executeCommand(raw)
	local args = string.split(string.lower(raw), " ")
	local command = args[1]
	if command == ";fly" then
		toggleFly()
		setStatus(flying and "FLY ON" or "FLY OFF", Config.Success)
	elseif command == ";unfly" then
		stopFly()
		setStatus("FLY DISABLED", Config.Success)
	elseif command == ";fps" then
		toggleFPS()
		setStatus(fpsEnabled and "FPS ON" or "FPS OFF", Config.Success)
	elseif command == ";cmds" then
		for _, cmd in ipairs(Commands) do
			print(cmd.Name .. " | " .. cmd.Description)
		end
		setStatus("20 COMMANDS", Config.Success)
	elseif command == ";speed" then
		local amount = tonumber(args[2])
		if amount and amount >= 0 then
			if setSpeed(amount) then
				setStatus("SPEED " .. math.clamp(amount, 0, 100), Config.Success)
			else
				setStatus("NO CHARACTER", Config.Error)
			end
		else
			setStatus("USAGE: ;speed 50", Config.Error)
		end
	elseif command == ";unspeed" then	
		if resetSpeed() then
			setStatus("SPEED RESET", Config.Success)
		else
			setStatus("NO CHARACTER", Config.Error)
		end
	elseif command == ";tp" then
		local targetName = args[2]
		local success, message = teleportToPlayer(targetName)
		setStatus(
			message,
			success and Config.Success or Config.Error
		)
	elseif command == ";orbit" then
		local success, message = startOrbit(args[2] or "")
		setStatus(
			message,
			success and Config.Success or Config.Error
		)
	elseif command == ";unorbit" then
		stopOrbit()
		setStatus("ORBIT STOPPED", Config.Success)
	elseif command == ";noclip" then
		local enabled = toggleNoclip()
		setStatus(
			enabled and "NOCLIP ON" or "NOCLIP OFF",
			Config.Success
		)
	elseif command == ";clip" then
		stopNoclip()
		setStatus("COLLISION RESTORED", Config.Success)
	elseif command == ";flyspeed" then
		local amount = tonumber(args[2])

		if setFlySpeed(amount) then
			setStatus("FLY SPEED " .. Config.FlySpeed, Config.Success)
		else
			setStatus("USAGE: ;flyspeed 100", Config.Error)
		end
	elseif command == ";spin" then
		local enabled = toggleSpin()

		setStatus(
			enabled and "SPIN ON" or "SPIN OFF",
			Config.Success
		)

	elseif command == ";unspin" then
		stopSpin()
		setStatus("SPIN STOPPED", Config.Success)
	elseif command == ";wallwalk" then
		local enabled = toggleWallWalk()

		setStatus(
			enabled and "WALL WALK READY - PRESS N" or "WALL WALK OFF",
			Config.Success
		)

	elseif command == ";unwallwalk" then
		stopWallWalk()
		setStatus("WALL WALK DISABLED", Config.Success)
	elseif command == ";ragdoll" then
		ragdollCharacter()
		setStatus("RAGDOLL ENABLED", Config.Success)

	elseif command == ";unragdoll" then
		unragdollCharacter()
		setStatus("RAGDOLL DISABLED", Config.Success)
	elseif command == ";gravity" then
		local amount = tonumber(args[2])

		if setGravity(amount) then
			setStatus("GRAVITY: " .. amount, Config.Success)
		else
			setStatus("USAGE: ;gravity [number]", Config.Error)
		end

	elseif command == ";ungravity" then
		resetGravity()
		setStatus("GRAVITY RESET", Config.Success)
	else
		setStatus("UNKNOWN CMD", Config.Error)
	end
end
--// INPUT EVENTS
Input:GetPropertyChangedSignal("Text"):Connect(function()
	refreshSuggestions()
end)
Input.Focused:Connect(function()
	tween(MainStroke, {
		Color = Config.Accent,
		Transparency = 0
	}, 0.2)
	refreshSuggestions()
end)
Input.FocusLost:Connect(function(enterPressed)
	tween(MainStroke, {
		Color = Color3.fromRGB(65, 60, 78),
		Transparency = 0.15
	}, 0.2)
	closeDropdown()
	if enterPressed then
		executeCommand(Input.Text)
		Input.Text = ""
	end
end)
--// KEYBOARD CONTROLS
UIS.InputBegan:Connect(function(key, processed)
	-- Open command bar with semicolon
	if not Input:IsFocused() then

		if key.KeyCode == Enum.KeyCode.N and not processed then
			toggleWallWalkMode()
		end

		if key.KeyCode == Enum.KeyCode.Semicolon and not processed then
			Input:CaptureFocus()
			Input.Text = ";"
			Input.CursorPosition = 2
		end

		return
	end
	-- Autocomplete
	if key.KeyCode == Enum.KeyCode.Tab then
		completeCommand()
		-- Next suggestion
	elseif key.KeyCode == Enum.KeyCode.Down then
		if #suggestions > 0 then
			selected = selected % #suggestions + 1
			updateSelection()
		end
		-- Previous suggestion
	elseif key.KeyCode == Enum.KeyCode.Up then
		if #suggestions > 0 then
			selected = (selected - 2) % #suggestions + 1
			updateSelection()
		end
		-- Close suggestions
	elseif key.KeyCode == Enum.KeyCode.Escape then
		closeDropdown()
	end
end)
--// INTRO ANIMATION
Container.Position = UDim2.new(0.5, 0, 0.85, 0)
Container.BackgroundTransparency = 1
Icon.TextTransparency = 1
Input.TextTransparency = 1
Status.TextTransparency = 1
tween(Container, {
	Position = UDim2.new(0.5, 0, 0.78, 0),
	BackgroundTransparency = 0
}, 0.45)
task.delay(0.15, function()
	tween(Icon, {
		TextTransparency = 0
	}, 0.3)
	tween(Input, {
		TextTransparency = 0
	}, 0.3)
	tween(Status, {
		TextTransparency = 0
	}, 0.3)
end)
--// FINISHED
print("--------------------------------")
print("       NIGHTFALL ADMIN")
print("--------------------------------")
print("20 commands registered.")
print(";fly")
print(";unfly")
print(";fps")
print(";cmds")
print(";speed")
print(";unspeed")
print(";tp [player]")
print(";orbit [player]")
print(";unorbit")
print(";noclip")
print(";clip")
print(";flyspeed [number]")
print(";spin [number]")
print(";unspin")
print(";wallwalk")
print(";unwallwalk")
print(";ragdoll")
print(";unragdoll")
print(";gravity [number]")
print(";ungravity")
print("--------------------------------")

--!strict
-- The field has nothing on screen. Words appear when the sleigh or the course needs them.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Look = require(script.Parent.Look)
local Sleigh = require(script.Parent.Sleigh)

local Hud = {}
local player = Players.LocalPlayer
local CREAM = Color3.fromRGB(255, 241, 220)
local PALE = Color3.fromRGB(206, 216, 240)
local NIGHT = Color3.fromRGB(16, 20, 38)
local GOLD, BLUE = Color3.fromRGB(255, 190, 104), Color3.fromRGB(134, 176, 255)

local function serif(weight: Enum.FontWeight): Font
	return Font.new("rbxasset://fonts/families/Merriweather.json", weight)
end

local function label(parent: Instance, size: number, color: Color3, weight: Enum.FontWeight): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.FontFace = serif(weight)
	l.TextColor3 = color
	l.TextSize = size
	l.Text = ""
	l.TextWrapped = true
	l.AutomaticSize = Enum.AutomaticSize.Y
	l.Size = UDim2.new(1, 0, 0, 0)
	l.Parent = parent
	return l
end

local function ease(object: Instance, seconds: number, goal: { [string]: any }): Tween
	local tween = TweenService:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), goal)
	tween:Play()
	return tween
end

-- A quiet dark panel that is only as tall as its words.
local function panel(gui: Instance, position: UDim2, anchor: Vector2, width: number): Frame
	local p = Instance.new("Frame")
	p.AnchorPoint = anchor
	p.Position = position
	p.Size = UDim2.new(0.9, 0, 0, 0)
	p.AutomaticSize = Enum.AutomaticSize.Y
	p.BackgroundColor3 = NIGHT
	p.BackgroundTransparency = 0.32
	p.BorderSizePixel = 0
	p.Visible = false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(width, math.huge)
	limit.Parent = p
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = p
	local pad = Instance.new("UIPadding")
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 14)
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 20), UDim.new(0, 20)
	pad.Parent = p
	local list = Instance.new("UIListLayout")
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 5)
	list.Parent = p
	p.Parent = gui
	return p
end

-- Fades a panel and everything on it, and takes it off the screen when it is gone.
local rest: { [Instance]: { [string]: number } } = {}
local wanted: { [Instance]: boolean } = {}
local function reveal(p: Frame, on: boolean, seconds: number)
	if wanted[p] == on then
		return
	end
	wanted[p] = on
	local things: { Instance } = p:GetDescendants()
	table.insert(things, p)
	if on then
		p.Visible = true
	end
	for _, item in things do
		if item:IsA("GuiObject") then
			local full = rest[item]
			if not full then
				full = { BackgroundTransparency = item.BackgroundTransparency }
				if item:IsA("TextLabel") then
					full.TextTransparency = 0
					item.TextTransparency = 1
				end
				rest[item] = full
				item.BackgroundTransparency = 1
			end
			local goal = {}
			for key, value in full do
				goal[key] = if on then value else 1
			end
			ease(item, seconds, goal)
		end
	end
	if not on then
		task.delay(seconds, function()
			if not wanted[p] then
				p.Visible = false
			end
		end)
	end
end

local function sleighPanel(gui: Instance)
	local box = panel(gui, UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), 420)
	local title = label(box, 26, CREAM, Enum.FontWeight.Bold)
	title.LayoutOrder = 1
	local rule = label(box, 17, PALE, Enum.FontWeight.Regular)
	rule.LayoutOrder = 2
	local track = Instance.new("Frame")
	track.LayoutOrder = 3
	track.Size = UDim2.new(1, 0, 0, 4)
	track.BackgroundColor3 = PALE
	track.BackgroundTransparency = 0.78
	track.BorderSizePixel = 0
	track.Parent = box
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = GOLD
	fill.BorderSizePixel = 0
	fill.Parent = track
	for _, f in { track, fill } do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = f
	end

	local sleigh = workspace:WaitForChild("Sleigh")
	local shown = false
	local last = ""
	RunService.RenderStepped:Connect(function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local seat = humanoid and humanoid.SeatPart
		local aboard = seat ~= nil and seat:IsDescendantOf(sleigh)
		local text = (sleigh:GetAttribute("Title") or "") :: string
		local want = text ~= "" and (player:GetAttribute("Riding") == true or aboard)
		if want ~= shown then
			shown = want
			reveal(box, want, 0.45)
		end
		if not want then
			return
		end
		local left = math.max(0, ((sleigh:GetAttribute("EndsAt") or 0) :: number) - workspace:GetServerTimeNow())
		local length = math.max(0.1, (sleigh:GetAttribute("Length") or 1) :: number)
		fill.Size = UDim2.fromScale(math.clamp(left / length, 0, 1), 1)
		local stop = text == "Stand still"
		fill.BackgroundColor3 = if left < 4 or stop then Color3.fromRGB(255, 120, 96) else GOLD
		title.TextColor3 = if stop then Color3.fromRGB(255, 150, 128) else CREAM
		title.Text = string.format("%s  %d", text, math.ceil(left))
		rule.Text = (sleigh:GetAttribute("Rule") or "") :: string
		if text ~= last then
			last = text
			title.TextSize = 32
			ease(title, 0.5, { TextSize = 26 })
		end
	end)
end

local function coursePanel(gui: Instance)
	-- Only near the course: which stones are holding right now.
	local box = panel(gui, UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), 250)
	local text = label(box, 18, CREAM, Enum.FontWeight.Regular)
	local function write()
		text.Text = if Look.Toward then "The gold stones hold" else "The blue stones hold"
		text.TextColor3 = if Look.Toward then GOLD else BLUE
	end
	Look.Changed.Event:Connect(write)
	write()
	local shown = false
	task.spawn(function()
		while true do
			task.wait(0.4)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local near = false
			if root and not player:GetAttribute("Riding") then
				for _, model in CollectionService:GetTagged("LightStone") do
					if ((model :: Model):GetPivot().Position - root.Position).Magnitude < 34 then
						near = true
						break
					end
				end
			end
			if near ~= shown then
				shown = near
				reveal(box, near, 0.45)
			end
		end
	end)
end

Hud.label, Hud.ease = label, ease

function Hud.run()
	local gui = Instance.new("ScreenGui")
	gui.Name = "LastLight"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local cover = Instance.new("ScreenGui")
	cover.Name = "Cover"
	cover.ResetOnSpawn = false
	cover.IgnoreGuiInset = true
	cover.DisplayOrder = -1
	cover.Parent = player:WaitForChild("PlayerGui")

	-- One line of words, low on the screen, on its own dark panel.
	local box = panel(gui, UDim2.new(0.5, 0, 0.8, 0), Vector2.new(0.5, 1), 520)
	local words = label(box, 20, CREAM, Enum.FontWeight.Regular)
	local turn = 0
	local function say(text: string, seconds: number)
		turn += 1
		local mine = turn
		words.Text = text
		reveal(box, true, 0.5)
		task.delay(seconds, function()
			if turn == mine then
				reveal(box, false, 0.9)
			end
		end)
	end

	local fog = Instance.new("Frame")
	fog.Size = UDim2.fromScale(1, 1)
	fog.BackgroundColor3 = Color3.fromRGB(150, 166, 206)
	fog.BackgroundTransparency = 1
	fog.BorderSizePixel = 0
	fog.Parent = cover
	RunService.RenderStepped:Connect(function()
		fog.BackgroundTransparency = if player:GetAttribute("Riding") then 1 - Sleigh.Fog else 1
	end)

	local chime = Instance.new("Sound")
	chime.SoundId = Config.Sounds.Lantern
	chime.Volume = 0.5
	chime.Parent = SoundService

	local function lanterns()
		for _, model in CollectionService:GetTagged("Lantern") do
			local lit = player:GetAttribute("Lit" .. tostring(model:GetAttribute("Id"))) == true
			local flame = model:FindFirstChild("Flame") :: BasePart?
			if flame then
				flame.Material = if lit then Enum.Material.Neon else Enum.Material.Glass
				flame.Color = if lit then GOLD else Color3.fromRGB(70, 74, 96)
				local light = flame:FindFirstChildOfClass("PointLight")
				if light then
					light.Enabled = lit
				end
			end
		end
	end
	player:GetAttributeChangedSignal("Lanterns"):Connect(lanterns)
	CollectionService:GetInstanceAddedSignal("Lantern"):Connect(function()
		task.defer(lanterns)
	end)
	local seen: { [number]: boolean } = {}
	player:GetAttributeChangedSignal("Checkpoint"):Connect(function()
		local id = player:GetAttribute("Checkpoint") :: number
		chime:Play()
		if not seen[id] then
			seen[id] = true
			say(Config.Lines[id], 5)
		end
	end)

	-- The opening
	local night = Instance.new("Frame")
	night.Size = UDim2.fromScale(1, 1)
	night.BackgroundColor3 = Color3.fromRGB(8, 10, 22)
	night.BorderSizePixel = 0
	night.Parent = cover
	local title = label(night, 54, CREAM, Enum.FontWeight.Regular)
	title.Text = "last light"
	title.AnchorPoint = Vector2.new(0.5, 0.5)
	title.Position = UDim2.fromScale(0.5, 0.46)
	title.TextTransparency = 1
	ease(title, 1.4, { TextTransparency = 0 })
	task.spawn(function()
		while not workspace:GetAttribute("Ready") do
			task.wait(0.1)
		end
		lanterns()
		sleighPanel(gui)
		coursePanel(gui);
		(ReplicatedStorage:WaitForChild("Tell") :: RemoteEvent).OnClientEvent:Connect(function(text: string, seconds: number)
			chime:Play()
			say(text, seconds)
		end)
		task.wait(2.2)
		ease(title, 1.2, { TextTransparency = 1 })
		TweenService:Create(night, TweenInfo.new(2.4, Enum.EasingStyle.Sine), { BackgroundTransparency = 1 }):Play()
		task.wait(2.6)
		night:Destroy()
		say("Climb the great tree to the market square. Golden acorns lie about on the way.", 8)
		task.wait(9)
		say(if game:GetService("UserInputService").TouchEnabled then "Tap Fly to take off, and look where you want to go." else "Press F to fly and F again to walk. You go where you look.", 7)
	end)
end

return Hud

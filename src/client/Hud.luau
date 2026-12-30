--!strict
-- Almost nothing on screen: the sun on its line, two marks for the stones, and a few words when they matter.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Courses = require(Shared.Courses)
local Look = require(script.Parent.Look)

local Hud = {}
local player = Players.LocalPlayer
local CREAM = Color3.fromRGB(255, 240, 216)
local GOLD, BLUE = Color3.fromRGB(255, 186, 92), Color3.fromRGB(122, 168, 255)
local SERIF = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular)

local function label(parent: Instance, text: string, size: number, position: UDim2, box: UDim2): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.FontFace = SERIF
	l.TextColor3 = CREAM
	l.TextStrokeColor3 = Color3.fromRGB(40, 22, 12)
	l.TextStrokeTransparency = 0.5
	l.TextSize = size
	l.Text = text
	l.TextWrapped = true
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = position
	l.Size = box
	l.Parent = parent
	return l
end

local function fade(object: GuiObject, seconds: number, goal: { [string]: any }): Tween
	local tween = TweenService:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Sine), goal)
	tween:Play()
	return tween
end

function Hud.run()
	local gui = Instance.new("ScreenGui")
	gui.Name = "LastLight"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = player:WaitForChild("PlayerGui")

	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.Position = UDim2.new(0.5, 0, 0, 30)
	bar.Size = UDim2.fromOffset(170, 2)
	bar.BackgroundColor3 = CREAM
	bar.BackgroundTransparency = 0.55
	bar.BorderSizePixel = 0
	bar.Parent = gui

	-- A soft dark backing, so the line reads against a bright sky.
	local back = Instance.new("Frame")
	back.AnchorPoint = Vector2.new(0.5, 0)
	back.Position = UDim2.new(0.5, 0, 0, 14)
	back.Size = UDim2.fromOffset(206, 52)
	back.BackgroundColor3 = Color3.fromRGB(38, 24, 16)
	back.BackgroundTransparency = 0.55
	back.BorderSizePixel = 0
	back.ZIndex = 0
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(0, 14)
	round.Parent = back
	back.Parent = gui

	local function dot(size: number, color: Color3): Frame
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.fromOffset(size, size)
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = f
		f.Parent = bar
		return f
	end
	local sun = dot(12, GOLD)
	local gold, blue = dot(9, GOLD), dot(9, BLUE)
	gold.Position, blue.Position = UDim2.new(0.5, -54, 0, 21), UDim2.new(0.5, 54, 0, 21)
	local count = label(bar, "", 14, UDim2.new(0.5, 0, 0, 21), UDim2.fromOffset(92, 18))

	RunService.RenderStepped:Connect(function(delta)
		local level = (workspace:GetAttribute("SunLevel") or 1) :: number
		local x = sun.Position.X.Scale
		sun.Position = UDim2.fromScale(x + (level - x) * math.min(1, delta * 2), 0.5)
	end)
	local function marks()
		local both = workspace:GetAttribute("BlueHour") == true
		fade(gold, 0.2, { BackgroundTransparency = if both or Look.Toward then 0 else 0.8 })
		fade(blue, 0.2, { BackgroundTransparency = if both or not Look.Toward then 0 else 0.8 })
		fade(sun, 1, { BackgroundTransparency = if both then 1 else 0 })
	end
	Look.Changed.Event:Connect(marks)
	marks()

	local words = label(gui, "", 24, UDim2.fromScale(0.5, 0.76), UDim2.new(0.8, 0, 0, 70))
	words.TextTransparency, words.TextStrokeTransparency = 1, 1
	local turn = 0
	local function say(text: string, seconds: number)
		turn += 1
		local mine = turn
		words.Text = text
		fade(words, 0.8, { TextTransparency = 0, TextStrokeTransparency = 0.75 })
		task.delay(seconds, function()
			if turn == mine then
				fade(words, 1.2, { TextTransparency = 1, TextStrokeTransparency = 1 })
			end
		end)
	end

	local chime = Instance.new("Sound")
	chime.SoundId = Config.Sounds.Lantern
	chime.Volume = 0.5
	chime.Parent = SoundService

	local function lanterns()
		count.Text = string.format("%d of %d", (player:GetAttribute("Lanterns") or 0) :: number, Courses.LanternCount)
		for _, model in CollectionService:GetTagged("Lantern") do
			local lit = player:GetAttribute("Lit" .. tostring(model:GetAttribute("Id"))) == true
			local flame = model:FindFirstChild("Flame") :: BasePart?
			if flame then
				flame.Material = if lit then Enum.Material.Neon else Enum.Material.Glass
				flame.Color = if lit then GOLD else Color3.fromRGB(90, 74, 60)
				local light = flame:FindFirstChildOfClass("PointLight")
				if light then
					light.Enabled = lit
				end
			end
		end
	end
	player:GetAttributeChangedSignal("Lanterns"):Connect(lanterns)
	lanterns()

	local seen: { [number]: boolean } = {}
	player:GetAttributeChangedSignal("Checkpoint"):Connect(function()
		local id = player:GetAttribute("Checkpoint") :: number
		chime:Play()
		if not seen[id] then
			seen[id] = true
			say(Config.Lines[id], 5)
		end
		if player:GetAttribute("Kite") and not seen[0] then
			seen[0] = true
			task.delay(7, say, "All nine are lit. Jump, and hold it. The wind will carry you.", 7)
		end
	end)
	workspace:GetAttributeChangedSignal("BlueHour"):Connect(function()
		marks()
		if workspace:GetAttribute("BlueHour") then
			say("The sun is down. For one minute, every stone will hold.", 7)
		else
			say("And there it is again.", 5)
		end
	end)

	-- The opening
	local black = Instance.new("Frame")
	black.Size = UDim2.fromScale(1, 1)
	black.BackgroundColor3 = Color3.fromRGB(12, 8, 6)
	black.BorderSizePixel = 0
	black.ZIndex = 5
	black.Parent = gui
	local title = label(gui, "last light", 54, UDim2.fromScale(0.5, 0.46), UDim2.new(0.9, 0, 0, 80))
	title.ZIndex = 6
	title.TextTransparency, title.TextStrokeTransparency = 1, 1
	fade(title, 1.4, { TextTransparency = 0 })
	task.spawn(function()
		while not workspace:GetAttribute("Ready") do
			task.wait(0.1)
		end
		lanterns()
		task.wait(2.4)
		fade(black, 2.2, { BackgroundTransparency = 1 })
		task.wait(1)
		fade(title, 1.6, { TextTransparency = 1 }).Completed:Wait()
		black:Destroy()
		title:Destroy()
		say("Look at the sun and the gold stones hold you.", 5)
		task.wait(6.5)
		say("Look away from it and the blue ones do.", 5)
	end)
end

return Hud

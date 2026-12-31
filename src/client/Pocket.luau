--!strict
-- The acorns in your pocket, what a stall sells, and the stamp book. One panel is open at a time.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Market = require(ReplicatedStorage:WaitForChild("Shared").Market)
local Options = require(ReplicatedStorage.Shared.Options)
local Ease = require(script.Parent.Ease)
local Hud = require(script.Parent.Hud)
local Settings = require(script.Parent.Settings)

local Pocket = {}
local player = Players.LocalPlayer
local CREAM, PALE, NIGHT, GOLD = Color3.fromRGB(255, 241, 220), Color3.fromRGB(206, 216, 240), Color3.fromRGB(16, 20, 38), Color3.fromRGB(255, 190, 104)
local LINE = Color3.fromRGB(58, 62, 88)

local function round(item: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = item
end
local function pad(item: Instance, x: number, y: number)
	local p = Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight, p.PaddingTop, p.PaddingBottom = UDim.new(0, x), UDim.new(0, x), UDim.new(0, y), UDim.new(0, y)
	p.Parent = item
end
local function stack(item: Instance, gap: number, flow: Enum.FillDirection?): UIListLayout
	local l = Instance.new("UIListLayout")
	l.SortOrder, l.Padding = Enum.SortOrder.LayoutOrder, UDim.new(0, gap)
	l.FillDirection = flow or Enum.FillDirection.Vertical
	l.Parent = item
	return l
end
-- A small acorn drawn with two shapes.
local function acorn(parent: Instance, size: number): Frame
	local box = Instance.new("Frame")
	box.BackgroundTransparency, box.Size = 1, UDim2.fromOffset(size, size)
	for i, s in { { 0.16, 0.36, 0.68, 0.6, Color3.fromRGB(232, 168, 76) }, { 0.08, 0.16, 0.84, 0.34, Color3.fromRGB(138, 92, 52) }, { 0.44, 0, 0.12, 0.2, Color3.fromRGB(138, 92, 52) } } :: { any } do
		local f = Instance.new("Frame")
		f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = UDim2.fromScale(s[1], s[2]), UDim2.fromScale(s[3], s[4]), s[5], 0, i + 1
		round(f, math.floor(size * 0.3))
		f.Parent = box
	end
	box.Parent = parent
	return box
end
local function button(parent: Instance, width: number, text: string): TextButton
	local b = Instance.new("TextButton")
	b.Size, b.Text, b.TextSize = UDim2.fromOffset(width, 44), text, 17
	b.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
	b.TextColor3, b.BackgroundColor3, b.BorderSizePixel = CREAM, LINE, 0
	round(b, 10)
	b.Parent = parent
	return b
end

function Pocket.run()
	local buy = ReplicatedStorage:WaitForChild("Buy") :: RemoteEvent
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "Pocket", false, 2
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The pocket: acorns, and the book under them. On the right, clear of the player list and of the jump button.
	local side = Instance.new("Frame")
	side.AnchorPoint, side.Position = Vector2.new(1, 0.5), UDim2.new(1, -12, 0.42, 0)
	side.BackgroundTransparency, side.AutomaticSize = 1, Enum.AutomaticSize.XY
	stack(side, 6).HorizontalAlignment = Enum.HorizontalAlignment.Right
	side.Parent = gui
	local pill = Instance.new("Frame")
	pill.AutomaticSize, pill.Size, pill.BackgroundColor3, pill.BackgroundTransparency = Enum.AutomaticSize.X, UDim2.fromOffset(0, 44), NIGHT, 0.25
	round(pill, 22)
	pad(pill, 14, 0)
	local row = stack(pill, 8, Enum.FillDirection.Horizontal)
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	acorn(pill, 24)
	local count = Hud.label(pill, 22, CREAM, Enum.FontWeight.Bold)
	count.AutomaticSize, count.Size, count.TextWrapped = Enum.AutomaticSize.XY, UDim2.new(), false
	count.LayoutOrder = 2
	pill.Parent = side
	local book = button(side, 118, "")
	book.BackgroundColor3, book.BackgroundTransparency, book.TextSize = NIGHT, 0.25, 15
	local gear = button(side, 118, "Settings")
	gear.Name, gear.LayoutOrder = "Settings", 3
	gear.BackgroundColor3, gear.BackgroundTransparency, gear.TextSize = NIGHT, 0.25, 15

	local scale = Instance.new("UIScale")
	scale.Parent = pill
	local was: number? = nil
	local function money()
		local now = (player:GetAttribute("Acorns") or 0) :: number
		count.Text = tostring(now)
		if was and now > was then
			scale.Scale = 1.22
			Hud.ease(scale, 0.5, { Scale = 1 })
		end
		was = now
	end

	-- The panel, filled anew every time it opens.
	local sheet = Instance.new("CanvasGroup")
	sheet.AnchorPoint, sheet.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	sheet.Size, sheet.AutomaticSize = UDim2.new(0.92, 0, 0, 0), Enum.AutomaticSize.Y
	sheet.BackgroundColor3, sheet.BackgroundTransparency, sheet.Visible = NIGHT, 0.1, false
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(430, math.huge)
	limit.Parent = sheet
	local fit = Instance.new("UIScale")
	fit.Parent = sheet
	round(sheet, 14)
	pad(sheet, 20, 16)
	stack(sheet, 8)
	sheet.Name = "Sheet"
	sheet.Parent = gui
	local open: string? = nil
	local spot: Vector3? = nil

	local function close()
		if not open then
			return
		end
		open = nil
		GuiService.SelectedObject = nil
		Hud.ease(sheet, 0.2, { GroupTransparency = 1 })
		task.delay(0.2, function()
			if not open then
				sheet.Visible = false
			end
		end)
	end
	local function empty()
		for _, item in sheet:GetChildren() do
			if item:IsA("GuiObject") then
				item:Destroy()
			end
		end
	end
	local function head(title: string, small: string)
		local a = Hud.label(sheet, 25, CREAM, Enum.FontWeight.Bold)
		a.Text, a.TextXAlignment, a.LayoutOrder = title, Enum.TextXAlignment.Left, 1
		local b = Hud.label(sheet, 16, PALE, Enum.FontWeight.Regular)
		b.Text, b.TextXAlignment, b.LayoutOrder = small, Enum.TextXAlignment.Left, 2
	end
	local function appear(which: string)
		-- Small screens get the whole sheet, only smaller.
		local first = open == nil
		open = which
		sheet.Visible = true
		if first then
			sheet.GroupTransparency = 1
			Hud.ease(sheet, 0.25, { GroupTransparency = 0 })
		end
		task.defer(function()
			local tall = sheet.AbsoluteSize.Y / fit.Scale
			fit.Scale = math.min(1, (gui.AbsoluteSize.Y - 24) / math.max(tall, 1))
		end)
		if UserInputService.GamepadEnabled and UserInputService:GetLastInputType().Name:find("Gamepad") then
			GuiService.SelectedObject = sheet:FindFirstChildWhichIsA("TextButton", true)
		end
	end
	local function done()
		local b = button(sheet, 120, "Close")
		b.LayoutOrder = 99
		b.Activated:Connect(close)
	end

	local function shop(id: string)
		local stall: Market.Stall? = nil
		for _, s in Market.Stalls do
			if s.id == id then
				stall = s
			end
		end
		if not stall then
			return
		end
		empty()
		head(stall.title, stall.small)
		for i, good in stall.goods do
			local has = player:GetAttribute("Has_" .. good.id) == true
			if good.price == 0 and not has then
				continue -- the golden trail is earned, not sold
			end
			local line = Instance.new("Frame")
			line.Size, line.BackgroundTransparency, line.LayoutOrder = UDim2.new(1, 0, 0, 54), 1, 2 + i
			line.Parent = sheet
			local words = Instance.new("Frame")
			words.Size, words.BackgroundTransparency = UDim2.new(1, -112, 1, 0), 1
			stack(words, 2).VerticalAlignment = Enum.VerticalAlignment.Center
			words.Parent = line
			local name = Hud.label(words, 19, CREAM, Enum.FontWeight.Bold)
			name.Text, name.TextXAlignment = good.name, Enum.TextXAlignment.Left
			local note = Hud.label(words, 14, PALE, Enum.FontWeight.Regular)
			note.Text, note.TextXAlignment = good.note, Enum.TextXAlignment.Left
			local worn = player:GetAttribute("Wear") == good.id
			local enough = ((player:GetAttribute("Acorns") or 0) :: number) >= good.price
			local b = button(line, 100, if has then (if worn then "Take off" else "Wear") else "")
			b.AnchorPoint, b.Position = Vector2.new(1, 0.5), UDim2.fromScale(1, 0.5)
			if not has then
				local mid = stack(b, 7, Enum.FillDirection.Horizontal)
				mid.HorizontalAlignment, mid.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
				acorn(b, 20)
				local price = Hud.label(b, 19, if enough then CREAM else Color3.fromRGB(150, 150, 168), Enum.FontWeight.Bold)
				price.AutomaticSize, price.Size, price.TextWrapped = Enum.AutomaticSize.XY, UDim2.new(), false
				price.Text, price.LayoutOrder = tostring(good.price), 2
				b.BackgroundTransparency = if enough then 0 else 0.6
			end
			b.Activated:Connect(function()
				if not has and not enough then
					note.Text = string.format("You need %d more. Acorns lie all over the land", good.price - (player:GetAttribute("Acorns") :: number))
					note.TextColor3 = GOLD
					return
				end
				buy:FireServer(good.id)
				if good.kind ~= "trail" then
					close()
				end
			end)
		end
		done()
		appear("shop:" .. id)
	end

	local function stamps()
		empty()
		local streak = (player:GetAttribute("Streak") or 0) :: number
		local today = workspace:GetServerTimeNow() // 86400
		local wished = player:GetAttribute("LastDay") == today
		head("Stamp book", if wished then string.format("Wish made today. Days in a row: %d", streak) else "The wishing pool has acorns for you today")
		local grid = Instance.new("Frame")
		grid.Size, grid.AutomaticSize, grid.BackgroundTransparency, grid.LayoutOrder = UDim2.fromScale(1, 0), Enum.AutomaticSize.Y, 1, 3
		local cells = Instance.new("UIGridLayout")
		cells.CellSize, cells.CellPadding, cells.SortOrder = UDim2.new(0.5, -5, 0, 34), UDim2.fromOffset(8, 4), Enum.SortOrder.LayoutOrder
		cells.Parent = grid
		grid.Parent = sheet
		for i, p in Market.Places do
			local been = player:GetAttribute("Been_" .. p.id) == true
			local cell = Instance.new("Frame")
			cell.BackgroundTransparency, cell.LayoutOrder = 1, i
			local l = stack(cell, 9, Enum.FillDirection.Horizontal)
			l.VerticalAlignment = Enum.VerticalAlignment.Center
			local dot = Instance.new("Frame")
			dot.Size, dot.BackgroundColor3, dot.BackgroundTransparency = UDim2.fromOffset(18, 18), if been then GOLD else LINE, 0
			round(dot, 9)
			dot.Parent = cell
			local name = Hud.label(cell, 16, if been then CREAM else Color3.fromRGB(160, 166, 190), Enum.FontWeight.Regular)
			name.Size, name.AutomaticSize = UDim2.new(1, -28, 1, 0), Enum.AutomaticSize.None
			name.Text, name.TextXAlignment, name.LayoutOrder = p.name, Enum.TextXAlignment.Left, 2
			cell.Parent = grid
		end
		local foot = Hud.label(sheet, 15, PALE, Enum.FontWeight.Regular)
		foot.LayoutOrder, foot.TextXAlignment = 4, Enum.TextXAlignment.Left
		foot.Text = "Walk in for a stamp and 3 acorns. All ten earn the golden trail."
		done()
		appear("stamps")
	end

	-- The settings. Every row is one choice; the chosen one is gold and bold, so it can be told without its colour.
	local bold, plain = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold), Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Regular)
	local function settings()
		empty()
		head("Settings", "Kept for your next visit")
		local cross = button(sheet:FindFirstChildWhichIsA("TextLabel") :: Instance, 44, "×")
		cross.AnchorPoint, cross.Position, cross.TextSize = Vector2.new(1, 0), UDim2.new(1, 4, 0, -4), 26
		cross.Activated:Connect(close)
		for i, o in Options.List do
			local wide = #o.values > 3
			local line = Instance.new("Frame")
			line.Name = o.id
			line.Size, line.BackgroundTransparency, line.LayoutOrder = UDim2.new(1, 0, 0, if wide then 72 else 44), 1, 2 + i
			local name = Hud.label(line, 16, CREAM, Enum.FontWeight.Regular)
			name.AutomaticSize, name.Size = Enum.AutomaticSize.None, if wide then UDim2.new(1, 0, 0, 24) else UDim2.fromScale(0.5, 1)
			name.Text, name.TextXAlignment = o.name, Enum.TextXAlignment.Left
			local bar = Instance.new("Frame")
			bar.AnchorPoint, bar.Position = Vector2.new(1, 1), UDim2.fromScale(1, 1)
			bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = if wide then UDim2.new(1, 0, 0, 44) else UDim2.new(0.5, 0, 0, 44), LINE, 0
			round(bar, 10)
			bar.Name = "Bar"
			bar.Parent = line
			local keys: { [string]: TextButton } = {}
			local function show()
				local now = Settings.get(o.id)
				for value, b in keys do
					local on = value == now
					b.BackgroundColor3, b.BackgroundTransparency = if on then GOLD else LINE, if on then 0 else 1
					b.TextColor3, b.FontFace = if on then NIGHT else CREAM, if on then bold else plain
				end
				if wide then
					name.Text = string.format("%s: %s now, %d fps", o.name, ({ [0] = "potato", "low", "medium", "high" })[Ease.Level], math.round(Ease.Fps))
				end
			end
			for k, value in o.values do
				local b = button(bar, 40, o.words[k])
				b.Name = o.id .. "_" .. value
				b.Size, b.Position, b.TextSize = UDim2.fromScale(1 / #o.values, 1), UDim2.fromScale((k - 1) / #o.values, 0), 15
				keys[value] = b
				b.Activated:Connect(function()
					Settings.set(o.id, value)
					show()
				end)
			end
			show()
			line.Parent = sheet
			if wide then
				task.spawn(function()
					while line.Parent do
						task.wait(1)
						show()
					end
				end)
			end
		end
		local foot = Hud.label(sheet, 14, PALE, Enum.FontWeight.Regular)
		foot.LayoutOrder, foot.TextXAlignment = 20, Enum.TextXAlignment.Left
		foot.Text = "Auto lowers itself when the game is slow. Potato is fastest."
		appear("settings")
	end

	local function refresh()
		money()
		book.Text = string.format("Stamps %d/%d", (player:GetAttribute("Stamps") or 0) :: number, #Market.Places)
		local now = open
		if now == "settings" then
			return
		elseif now == "stamps" then
			stamps()
		elseif now then
			shop(now:sub(6))
		end
	end
	local waiting = false
	player.AttributeChanged:Connect(function(name)
		if (name == "Acorns" or name == "Stamps" or name == "Wear" or name == "LastDay" or name:sub(1, 4) == "Has_") and not waiting then
			waiting = true -- several change at once
			task.defer(function()
				waiting = false
				refresh()
			end)
		end
	end)
	refresh()

	gear.Activated:Connect(function()
		if open == "settings" then
			close()
		else
			spot = nil
			settings()
		end
	end)
	book.Activated:Connect(function()
		if open == "stamps" then
			close()
		else
			spot = nil
			stamps()
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local use = prompt:GetAttribute("Use")
		if type(use) == "string" and use:sub(1, 5) == "shop:" then
			spot = (prompt.Parent :: BasePart).Position
			shop(use:sub(6))
		end
	end)
	-- Walking off closes a stall.
	task.spawn(function()
		while true do
			task.wait(0.3)
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
			local at = spot
			if open and at and root and (root.Position - at).Magnitude > 19 then
				close()
			end
		end
	end)
end

return Pocket

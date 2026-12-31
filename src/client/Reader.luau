--!strict
-- Reading: an open book on the screen, two pages wide where there is room. It remembers the page. Also the doors of the library.
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Books = require(ReplicatedStorage:WaitForChild("Shared").Books)
local Hud = require(script.Parent.Hud)

local Reader = {}
local player = Players.LocalPlayer
local PAPER, EDGE, INK, FADED = Color3.fromRGB(238, 226, 198), Color3.fromRGB(206, 188, 150), Color3.fromRGB(52, 38, 28), Color3.fromRGB(108, 84, 62)
local SERIF = "rbxasset://fonts/families/Merriweather.json"

local function round(item: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = item
end
local function words(parent: Instance, size: number, color: Color3, weight: Enum.FontWeight): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Text, l.TextWrapped = 1, "", true
	l.FontFace, l.TextSize, l.TextColor3 = Font.new(SERIF, weight), size, color
	l.Parent = parent
	return l
end
local function button(parent: Instance, text: string, width: number, color: Color3): TextButton
	local b = Instance.new("TextButton")
	b.Size, b.Text, b.TextSize, b.TextColor3 = UDim2.fromOffset(width, 44), text, 16, color
	b.FontFace, b.BackgroundTransparency, b.BorderSizePixel = Font.new(SERIF, Enum.FontWeight.Bold), 1, 0
	b.Parent = parent
	return b
end

local function doors()
	type Leaf = { model: Model, home: CFrame, swing: number, open: number }
	local leaves: { [Instance]: Leaf } = {}
	require(script.Parent.Ease).each("HeartDoor", function(m: Model)
		leaves[m] = { model = m, home = m:GetPivot(), swing = m:GetAttribute("Swing") :: number, open = 0 }
	end, function(m)
		leaves[m] = nil
	end)
	RunService.Heartbeat:Connect(function(delta)
		local _, first = next(leaves)
		if not first or ((workspace.CurrentCamera :: Camera).CFrame.Position - first.home.Position).Magnitude > 140 then
			return
		end
		local near = false
		for _, p in Players:GetPlayers() do
			local root = p.Character and (p.Character :: Model):FindFirstChild("HumanoidRootPart") :: BasePart?
			near = near or root ~= nil and (root.Position - first.home.Position).Magnitude < 13
		end
		for _, l in leaves do
			local want = if near then 1 else 0
			if math.abs(want - l.open) > 0.002 then
				l.open += (want - l.open) * (1 - math.exp(-delta * 4.5))
				l.model:PivotTo(l.home * CFrame.Angles(0, l.swing * l.open, 0))
			end
		end
	end)
end

-- The planets over the candles of the library. Only whoever is in there needs them to move.
local function planets()
	local Ease = require(script.Parent.Ease)
	type Arm = { speed: number, tilt: number, parts: { BasePart }, rest: { CFrame } }
	local sun, arms = CFrame.identity, {} :: { Arm }
	Ease.each("Orrery", function(m: Model)
		sun, arms = m:GetPivot(), {}
		for _, arm in m:GetChildren() do
			if arm:IsA("Model") then
				local a: Arm = { speed = arm:GetAttribute("Speed") :: number, tilt = arm:GetAttribute("Tilt") :: number, parts = {}, rest = {} }
				for _, p in arm:GetChildren() do
					table.insert(a.parts, p :: BasePart)
					table.insert(a.rest, (sun:ToObjectSpace((p :: BasePart).CFrame)))
				end
				table.insert(arms, a)
			end
		end
	end, function()
		arms = {}
	end)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	RunService.RenderStepped:Connect(function()
		if not Ease.Indoors then
			return
		end
		table.clear(parts)
		table.clear(frames)
		local now = workspace:GetServerTimeNow() % 7200
		for i, a in arms do
			local turn = sun * CFrame.Angles(a.tilt, 0, 0) * CFrame.Angles(0, now * a.speed + i * 1.9, 0)
			for k, p in a.parts do
				table.insert(parts, p)
				table.insert(frames, turn * a.rest[k])
			end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
end

function Reader.run()
	doors()
	planets()
	local read = ReplicatedStorage:WaitForChild("ReadBook") :: RemoteFunction
	local mark = ReplicatedStorage:WaitForChild("MarkPage") :: RemoteEvent
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "Reader", false, 4, false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- The cover, the two pages on it, and the shadow in the fold.
	local cover = Instance.new("Frame")
	cover.AnchorPoint, cover.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.48)
	cover.BorderSizePixel = 0
	round(cover, 10)
	cover.Parent = gui
	local paper = Instance.new("Frame")
	paper.Position, paper.Size = UDim2.fromOffset(9, 9), UDim2.new(1, -18, 1, -18)
	paper.BackgroundColor3, paper.BorderSizePixel, paper.ClipsDescendants = PAPER, 0, true
	round(paper, 4)
	paper.Parent = cover
	local tint = Instance.new("UIGradient")
	tint.Parent = paper

	local title = words(paper, 15, FADED, Enum.FontWeight.Bold)
	title.Position, title.Size, title.TextTruncate, title.TextWrapped = UDim2.fromOffset(20, 6), UDim2.new(1, -240, 0, 44), Enum.TextTruncate.AtEnd, false
	title.TextXAlignment = Enum.TextXAlignment.Left
	local close = button(paper, "Close", 80, INK)
	close.AnchorPoint, close.Position = Vector2.new(1, 0), UDim2.new(1, -8, 0, 6)
	local contents = button(paper, "Contents", 110, INK)
	contents.AnchorPoint, contents.Position = Vector2.new(1, 0), UDim2.new(1, -92, 0, 6)

	local pages: { TextLabel } = {}
	for i = 1, 2 do
		local p = words(paper, 17, INK, Enum.FontWeight.Regular)
		p.TextXAlignment, p.TextYAlignment, p.LineHeight = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, 1.18
		pages[i] = p
	end
	local back = button(paper, "Previous", 110, INK)
	back.AnchorPoint, back.Position = Vector2.new(0, 1), UDim2.new(0, 10, 1, -4)
	local on = button(paper, "Next", 110, INK)
	on.AnchorPoint, on.Position = Vector2.new(1, 1), UDim2.new(1, -10, 1, -4)
	local where = words(paper, 14, FADED, Enum.FontWeight.Regular)
	where.AnchorPoint, where.Position, where.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -4), UDim2.new(1, -250, 0, 44)
	where.TextWrapped, where.TextTruncate = false, Enum.TextTruncate.AtEnd

	local list = Instance.new("ScrollingFrame")
	list.Position, list.Size = UDim2.fromOffset(14, 54), UDim2.new(1, -28, 1, -64)
	list.BackgroundColor3, list.BorderSizePixel, list.Visible = PAPER, 0, false
	list.AutomaticCanvasSize, list.CanvasSize = Enum.AutomaticSize.Y, UDim2.new()
	list.ScrollBarThickness, list.ScrollBarImageColor3, list.ZIndex = 8, FADED, 5
	local column = Instance.new("UIListLayout")
	column.SortOrder = Enum.SortOrder.LayoutOrder
	column.Parent = list
	list.Parent = paper

	local book: Books.Book? = nil
	local names: { string } = {}
	local chapter, text = 1, ""
	local starts: { number } = { 1 } -- where the pages of this chapter begin
	local page, wide = 1, 2
	local size = Vector2.new(300, 400)
	local turn = 0 -- goes up whenever something newer is asked for
	local params = Instance.new("GetTextBoundsParams")
	params.Font, params.Size, params.RichText = Font.new(SERIF), 17, false

	local function fits(piece: string): boolean
		params.Text, params.Width = piece, size.X
		local ok, box = pcall(TextService.GetTextBoundsAsync, TextService, params)
		return ok and box.Y * 1.18 <= size.Y
	end
	-- Finds page starts up to this one. False when the chapter is shorter.
	local function upTo(n: number): boolean
		while #starts < n do
			local ends = Books.pageEnd(text, starts[#starts], fits)
			if ends >= #text then
				return false
			end
			local after = ends + 1
			while after < #text and (text:byte(after) == 10 or text:byte(after) == 32) do
				after += 1
			end
			table.insert(starts, after)
		end
		return true
	end

	local function shape()
		local screen = gui.AbsoluteSize
		wide = if screen.X > 760 then 2 else 1
		local w, h = math.min(screen.X - 20, if wide == 2 then 980 else 520), math.min(screen.Y - 24, 640)
		cover.Size = UDim2.fromOffset(w, h)
		local inner = w - 18
		local column_ = if wide == 2 then (inner - 28 * 2 - 52) / 2 else inner - 44
		size = Vector2.new(math.floor(column_), h - 18 - 54 - 54)
		for i, p in pages do
			p.Visible = i <= wide
			p.Position = UDim2.fromOffset(if wide == 2 then 28 + (i - 1) * (size.X + 52) else 22, 54)
			p.Size = UDim2.fromOffset(size.X + 2, size.Y + 4)
		end
		tint.Color = if wide == 2 then ColorSequence.new({
			ColorSequenceKeypoint.new(0, EDGE:Lerp(PAPER, 0.5)), ColorSequenceKeypoint.new(0.05, PAPER), ColorSequenceKeypoint.new(0.45, PAPER), ColorSequenceKeypoint.new(0.5, EDGE:Lerp(FADED, 0.25)),
			ColorSequenceKeypoint.new(0.55, PAPER), ColorSequenceKeypoint.new(0.95, PAPER), ColorSequenceKeypoint.new(1, EDGE:Lerp(PAPER, 0.5)),
		}) else ColorSequence.new(EDGE, PAPER)
		paper.BackgroundColor3 = Color3.new(1, 1, 1)
	end

	local function show(flip: boolean?)
		local b = book
		if not b then
			return
		end
		local mine = turn
		for i = 1, wide do
			local n = page + i - 1
			local there = upTo(n)
			if turn ~= mine then
				return
			end
			if there or n == 1 then
				local more = upTo(n + 1)
				if turn ~= mine then
					return
				end
				pages[i].Text = text:sub(starts[n], if more then starts[n + 1] - 1 else #text)
			else
				pages[i].Text = ""
			end
			if flip then
				pages[i].TextTransparency = 1
				Hud.ease(pages[i], 0.35, { TextTransparency = 0 })
			else
				pages[i].TextTransparency = 0
			end
		end
		title.Text = b.title .. "  ·  " .. b.by
		where.Text = string.format("%s, page %d", names[chapter] or "", page)
		back.TextTransparency = if page == 1 and chapter == 1 then 0.7 else 0
		local last = chapter == #names and not upTo(page + wide)
		on.TextTransparency = if last then 0.7 else 0
		mark:FireServer(b.id, chapter, starts[page])
	end

	-- Opens a chapter at a letter; 0 is its last page.
	local function go(n: number, letter: number)
		local b = book
		if not b then
			return
		end
		turn += 1
		local mine = turn
		list.Visible = false
		local got = read:InvokeServer(b.id, n)
		if turn ~= mine or type(got) ~= "string" then
			return
		end
		chapter, text, starts, page = n, got, { 1 }, 1
		if letter ~= 1 then
			while upTo(page + wide) and (letter == 0 or starts[page + wide] <= letter) do
				page += wide
				if turn ~= mine then
					return
				end
			end
		end
		show(true)
	end

	local function shut()
		turn += 1
		book = nil
		gui.Enabled = false
		GuiService.SelectedObject = nil
		ContextActionService:UnbindAction("TurnPage")
	end
	local function forward()
		if upTo(page + wide) then
			page += wide
			show(true)
		elseif chapter < #names then
			go(chapter + 1, 1)
		end
	end
	local function backward()
		if page > 1 then
			page = math.max(1, page - wide)
			show(true)
		elseif chapter > 1 then
			go(chapter - 1, 0)
		end
	end

	local function start(id: string)
		if book and book.id == id then
			shut()
			return
		end
		local b = Books.find(id)
		if not b then
			return
		end
		turn += 1
		local mine = turn
		local got, place = read:InvokeServer(id)
		if turn ~= mine or type(got) ~= "table" then
			return
		end
		book, names = b, got
		cover.BackgroundColor3 = Color3.fromRGB(b.color[1], b.color[2], b.color[3])
		for _, item in list:GetChildren() do
			if item:IsA("GuiObject") then
				item:Destroy()
			end
		end
		local about = words(list, 15, FADED, Enum.FontWeight.Regular)
		about.Size, about.TextXAlignment, about.ZIndex, about.LayoutOrder = UDim2.new(1, -20, 0, 40), Enum.TextXAlignment.Left, 6, 0
		about.Text = "  " .. b.from
		for i, name in names do
			local row = button(list, "  " .. name, 10, INK)
			row.Size, row.TextXAlignment, row.TextTruncate, row.LayoutOrder, row.ZIndex = UDim2.new(1, -20, 0, 44), Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd, i, 6
			row.FontFace = Font.new(SERIF)
			row.Activated:Connect(function()
				go(i, 1)
			end)
		end
		for _, p in pages do
			p.Text = ""
		end
		gui.Enabled = true
		shape()
		cover.Position = UDim2.fromScale(0.5, 0.53)
		Hud.ease(cover, 0.4, { Position = UDim2.fromScale(0.5, 0.48) })
		-- Walking still works. The arrow keys turn pages while a book is open.
		ContextActionService:BindActionAtPriority("TurnPage", function(_, state, input)
			if state == Enum.UserInputState.Begin then
				if input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.ButtonR1 then
					task.spawn(forward)
				else
					task.spawn(backward)
				end
			end
			return Enum.ContextActionResult.Sink
		end, false, 3000, Enum.KeyCode.Left, Enum.KeyCode.Right, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)
		if place then
			go(place[1], place[2])
		else
			go(1, 1)
		end
	end

	close.Activated:Connect(shut)
	on.Activated:Connect(forward)
	back.Activated:Connect(backward)
	contents.Activated:Connect(function()
		list.Visible = not list.Visible
	end)
	local waiting = false
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		if book and not waiting then
			waiting = true
			task.delay(0.25, function() -- once the window has stopped moving
				waiting = false
				shape()
				go(chapter, starts[page] or 1)
			end)
		end
	end)

	-- Clicking with the book in the hand opens and closes it; putting it away closes it.
	local function watch(character: Model)
		character.ChildAdded:Connect(function(item)
			local id = item:GetAttribute("Book")
			if item:IsA("Tool") and type(id) == "string" then
				local click = item.Activated:Connect(function()
					start(id)
				end)
				item.AncestryChanged:Connect(function()
					if item.Parent ~= character then
						click:Disconnect()
						if book and book.id == id then
							shut()
						end
					end
				end)
				if not book then
					start(id) -- taken into the hand, it opens
				end
			end
		end)
	end
	if player.Character then
		watch(player.Character)
	end
	player.CharacterAdded:Connect(function(character)
		shut()
		watch(character)
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local use = prompt:GetAttribute("Use")
		if type(use) == "string" and use:sub(1, 5) == "book:" then
			(ReplicatedStorage:WaitForChild("TakeBook") :: RemoteEvent):FireServer(use:sub(6))
		end
	end)
end

return Reader

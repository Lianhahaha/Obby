--!strict
-- Runs the two game tables. Alone at a table, you play the owl; when somebody sits down across from you, a new game begins.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rules = require(Shared.FourRules)
local Market = require(Shared.Market)
local Build = require(script.Parent.Build)
local Progress = require(script.Parent.Progress)

local Four = {}
local COLORS = { Color3.fromRGB(196, 84, 52), Color3.fromRGB(226, 176, 84) }
local STEP = 0.62

local function open(g: Model)
	local cf = g:GetAttribute("Frame") :: CFrame
	local words = (g:FindFirstChild("Words") :: Instance):FindFirstChildOfClass("TextLabel") :: TextLabel
	local seats = { g:FindFirstChild("Player1") :: Seat, g:FindFirstChild("Player2") :: Seat }
	local board = Rules.new()
	local discs: { [number]: BasePart } = {}
	local turn, over, game_ = 1, false, 0
	local owlPaid: { [Player]: number } = {}

	local function who(i: number): Player?
		local human = seats[i].Occupant
		return if human and human.Parent then Players:GetPlayerFromCharacter(human.Parent :: Model) else nil
	end
	local function name(i: number): string
		local p = who(i)
		return if p then p.DisplayName else "The owl"
	end
	local function show()
		if not who(1) and not who(2) then
			words.Text = "Four in a row: sit down to play"
		elseif not over then
			words.Text = name(turn) .. (if turn == 1 then " plays red" else " plays gold")
		end
	end
	local function clear()
		game_ += 1
		for _, d in discs do
			d:Destroy()
		end
		table.clear(discs)
		board = Rules.new()
		turn, over = 1, false
		show()
	end

	local play: (number) -> ()
	local function next_()
		show()
		local mine = game_
		if not over and not who(turn) and who(3 - turn) then
			task.delay(0.9 + math.random() * 0.8, function()
				if game_ == mine and not over and not who(turn) and who(3 - turn) then
					play(Rules.think(board, turn, function(): number
						return math.random()
					end))
				end
			end)
		end
	end
	function play(column: number)
		local player = who(turn)
		local at = Rules.drop(board, column, turn)
		if not at then
			return
		end
		local row = (at - 1) // Rules.Columns
		local here = cf * Vector3.new((column - 4) * STEP, 2.95 + (row + 0.5) * STEP, 0)
		local side = cf.LookVector * 0.09
		local disc = Build.rod(g, "Disc", here - side, here + side, STEP * 0.92, COLORS[turn], Enum.Material.SmoothPlastic)
		disc.CanCollide, disc.CanQuery, disc.CanTouch = false, false, false
		disc:SetAttribute("Fall", (Rules.Rows - row) * STEP + 0.6) -- the client drops it in from above
		CollectionService:AddTag(disc, "Disc")
		discs[at] = disc
		local line = Rules.won(board, at)
		if line or Rules.full(board) then
			over = true
			if line then
				for _, i in line do
					discs[i].Material = Enum.Material.Neon
				end
				words.Text = name(turn) .. (if player then " wins!" else " wins. Hoo.")
				if player then
					if who(3 - turn) then
						Progress.acorns(player, Market.FourPays)
					elseif os.clock() - (owlPaid[player] or -math.huge) > 60 then
						owlPaid[player] = os.clock()
						Progress.acorns(player, Market.OwlPays)
					end
				end
			else
				words.Text = "Nobody wins this one"
			end
			local mine = game_
			task.delay(6, function()
				if game_ == mine then
					clear()
					next_()
				end
			end)
			return
		end
		turn = 3 - turn
		next_()
	end

	for _, key in g:GetChildren() do
		local click = key:FindFirstChildOfClass("ClickDetector")
		if click then
			click.MouseClick:Connect(function(player)
				if not over and who(turn) == player then
					play(key:GetAttribute("Column") :: number)
				end
			end)
		end
	end
	local people = 0
	for _, seat in seats do
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local now = (if who(1) then 1 else 0) + (if who(2) then 1 else 0)
			-- Somebody new, or nobody left: start again. When one of two leaves, the owl takes over the game.
			if now > people or now == 0 then
				clear()
			end
			people = now
			next_()
		end)
	end
	Players.PlayerRemoving:Connect(function(player)
		owlPaid[player] = nil
	end)
end

function Four.run()
	for _, g in CollectionService:GetTagged("Four") do
		open(g :: Model)
	end
end

return Four

--!strict
-- Four in a row: seven columns, six rows. A board is 42 numbers, row by row from the bottom: 0 empty, 1 and 2 the players.
local FourRules = {}
export type Board = { number }
FourRules.Columns, FourRules.Rows = 7, 6
local W, H = 7, 6

function FourRules.new(): Board
	return table.create(W * H, 0)
end

-- Returns where the disc lands, or nil when the column is full.
function FourRules.drop(board: Board, column: number, who: number): number?
	for row = 0, H - 1 do
		local i = row * W + column
		if board[i] == 0 then
			board[i] = who
			return i
		end
	end
	return nil
end

-- The four discs of a line through this one, or nil.
function FourRules.won(board: Board, at: number): { number }?
	local who, column, row = board[at], (at - 1) % W + 1, (at - 1) // W
	for _, d in { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } } do
		local line = { at }
		for _, way in { 1, -1 } do
			local c, r = column + d[1] * way, row + d[2] * way
			while c >= 1 and c <= W and r >= 0 and r < H and board[r * W + c] == who do
				table.insert(line, r * W + c)
				c += d[1] * way
				r += d[2] * way
			end
		end
		if #line >= 4 then
			return line
		end
	end
	return nil
end

function FourRules.full(board: Board): boolean
	for c = 1, W do
		if board[(H - 1) * W + c] == 0 then
			return false
		end
	end
	return true
end

-- The owl wins when it can, stops you when it must, does not set you up, and else likes the middle.
function FourRules.think(board: Board, who: number, random: () -> number): number
	local other = 3 - who
	local function wins(column: number, player: number): boolean
		local at = FourRules.drop(board, column, player)
		if not at then
			return false
		end
		local line = FourRules.won(board, at)
		board[at] = 0
		return line ~= nil
	end
	local best, score = 0, -math.huge
	for c = 1, W do
		local at = FourRules.drop(board, c, who)
		if at then
			board[at] = 0
			local s = 3 - math.abs(c - 4) + random() * 1.5
			if wins(c, who) then
				s += 1000
			elseif wins(c, other) then
				s += 500
			else
				board[at] = who
				if wins(c, other) then
					s -= 100
				end
				board[at] = 0
			end
			if s > score then
				best, score = c, s
			end
		end
	end
	return best
end

return FourRules

--!strict
-- Where every part of the sleigh is at any moment. Server and clients work it out from the same clock,
-- so the ride is smooth on every screen without sending positions.
local Land = require("./Land")

local Flight = {}

-- How far behind the front pair of reindeer each car travels.
Flight.Cars = { 0, 9, 18, 30, 44, 58, 72 }
Flight.FirstCart = 5

export type Path = { points: { Vector3 }, along: { number }, length: number }

local function smooth(knots: { Vector3 }): Path
	local points: { Vector3 }, along: { number } = { knots[1] }, { 0 }
	local length = 0
	for i = 1, #knots - 1 do
		local a, b, c, d = knots[math.max(1, i - 1)], knots[i], knots[i + 1], knots[math.min(#knots, i + 2)]
		for j = 1, 20 do
			local t = j / 20
			local p = 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t * t * t)
			length += (p - points[#points]).Magnitude
			table.insert(points, p)
			table.insert(along, length)
		end
	end
	return { points = points, along = along, length = length }
end

-- Position at a distance along the path. Before the start and after the end it continues straight.
local function at(path: Path, s: number): Vector3
	local points, along = path.points, path.along
	if s <= 0 then
		return points[1] + (points[1] - points[2]).Unit * -s
	elseif s >= path.length then
		return points[#points] + (points[#points] - points[#points - 1]).Unit * (s - path.length)
	end
	local low, high = 1, #along
	while high - low > 1 do
		local middle = (low + high) // 2
		if along[middle] <= s then
			low = middle
		else
			high = middle
		end
	end
	return points[low]:Lerp(points[high], (s - along[low]) / math.max(1e-6, along[high] - along[low]))
end

function Flight.home(): CFrame
	local x, z = Land.Station.x - 36, Land.Station.z
	local p = Vector3.new(x, Land.Station.y, z)
	return CFrame.lookAt(p, p - Vector3.xAxis)
end

function Flight.leave(from: CFrame, isHome: boolean): Path
	local p, ahead, up = from.Position, from.LookVector, Vector3.yAxis
	if not isHome then
		return smooth({ p, p + ahead * 40, p + ahead * 110 + up * 24, p + ahead * 230 + up * 90, p + ahead * 380 + up * 170 })
	end
	-- From the field it goes once round the world tree before it climbs away.
	local tree, base = Land.Tree, Land.height(Land.Tree.x, Land.Tree.z)
	local knots = { p, p + ahead * 36, p + ahead * 86 + up * 14 }
	for i = 0, 6 do
		local angle = math.rad(50 + i * 48)
		table.insert(knots, Vector3.new(tree.x + math.cos(angle) * 142, base + 52 + i * 19, tree.z + math.sin(angle) * 142))
	end
	table.insert(knots, Vector3.new(tree.x + 330, base + 240, tree.z + 90))
	return smooth(knots)
end

function Flight.arrive(to: CFrame): Path
	local p, ahead, up = to.Position, to.LookVector, Vector3.yAxis
	return smooth({ p - ahead * 420 + up * 150, p - ahead * 260 + up * 80, p - ahead * 130 + up * 22, p - ahead * 50 + up * 1.5, p })
end

-- Where one car is, given how far the front pair has come.
function Flight.pose(path: Path, travelled: number, car: number): CFrame
	local s = travelled - Flight.Cars[car]
	local here, next = at(path, s), at(path, s + 2)
	return CFrame.lookAt(here, next)
end

function Flight.parked(dock: CFrame, car: number): CFrame
	return dock * CFrame.new(0, 0, Flight.Cars[car])
end

return Flight

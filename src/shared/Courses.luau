--!strict
-- The three courses. Each step says how it differs from the one before it; positions are worked out here.
local Land = require("./Land")

local Courses = {}

export type Kind = "stone" | "beam" | "sun" | "dusk" | "lantern"
export type Step = {
	kind: Kind,
	x: number,
	y: number, -- top surface
	z: number,
	sx: number, -- size along the heading
	sz: number, -- size across it
	heading: number, -- degrees: 180 walks at the sun, 0 walks away from it
	gap: number,
	rise: number,
	lift: boolean, -- reached by an updraft, not a jump
	lantern: number?,
}
export type Course = { name: string, steps: { Step } }

local SIZE: { [string]: { number } } = {
	stone = { 7, 7 },
	beam = { 18, 2.6 },
	sun = { 8, 8 },
	dusk = { 8, 8 },
	lantern = { 15, 15 },
}

-- kind, gap, rise, turn, lift
type Row = { any }

local ONE: { Row } = {
	{ "stone", 0, 0 }, { "stone", 5, 2 }, { "stone", 5.5, 2 },
	{ "sun", 5, 1.5 }, { "sun", 5.5, 1 }, { "stone", 5.5, 1.5 }, { "sun", 6, 1 }, { "sun", 6, 1 },
	{ "lantern", 5, 1 },
	{ "stone", 5.5, 1, 90 }, { "beam", 4, 1 }, { "stone", 4, 1 },
	{ "dusk", 5.5, 1, 90 }, { "dusk", 6, 1 }, { "stone", 5.5, 1 }, { "dusk", 6, 1 }, { "dusk", 6, 1 },
	{ "lantern", 5, 1 },
	{ "beam", 4, 1, -90 }, { "sun", 6, 1 }, { "stone", 6, 1.5 }, { "dusk", 6, 1.5 },
	{ "lantern", 5.5, 1 },
}

local TWO: { Row } = {
	{ "stone", 0, 0 }, { "stone", 5.5, 2.5 }, { "stone", 5.5, 2 },
	{ "sun", 5.5, 1.5 }, { "stone", 5.5, 1 }, { "dusk", 5.5, 1 }, { "stone", 5.5, 1 },
	{ "sun", 5.5, 1 }, { "dusk", 5, 0.5 },
	{ "lantern", 5, 1 },
	{ "sun", 6, 1, 35 }, { "dusk", 5.5, 0.5, -20 }, { "stone", 6, 1, -20 }, { "beam", 4.5, 1 },
	{ "dusk", 6, 1 }, { "sun", 5.5, 0.5 }, { "dusk", 5.5, 0.5 },
	{ "lantern", 5.5, 1 },
	{ "stone", 6, 1.5, -30 }, { "sun", 6, 1, 25 }, { "dusk", 6, 1, 25 }, { "sun", 6, 1, -25 }, { "dusk", 6, 1, -25 },
	{ "beam", 5, 1 }, { "sun", 6, 1 },
	{ "lantern", 5.5, 1 },
}

local THREE: { Row } = {
	{ "stone", 0, 0 }, { "stone", 5.5, 2.5 }, { "beam", 4.5, 1.5 },
	{ "stone", 9, 18, 0, true }, { "beam", 5, 1, 25 }, { "beam", 6, 1, 25 },
	{ "lantern", 5.5, 1 },
	{ "sun", 6, 1 }, { "dusk", 6, 1 }, { "stone", 9, 16, 30, true }, { "beam", 5.5, 1, 30 },
	{ "dusk", 6, 1 }, { "sun", 6, 1 },
	{ "lantern", 5.5, 1 },
	{ "beam", 5, 1, 30 }, { "sun", 6, 1 }, { "sun", 9, 20, 0, true }, { "dusk", 6.5, 1 }, { "beam", 5.5, 1 },
	{ "stone", 9, 16, 30, true },
	{ "lantern", 5.5, 1 },
}

-- Distance from the middle of a platform to its edge, going out at this many degrees from its long side.
local function reach(sx: number, sz: number, degrees: number): number
	local a = math.rad(degrees)
	local c, s = math.abs(math.cos(a)), math.abs(math.sin(a))
	return math.min(if c > 1e-6 then sx / 2 / c else math.huge, if s > 1e-6 then sz / 2 / s else math.huge)
end

local lanternCount = 0

local function lay(name: string, x: number, z: number, heading: number, rows: { Row }): Course
	local steps: { Step } = {}
	local y = Land.height(x, z) + 1.2
	for i, row in rows do
		local kind: Kind = row[1]
		local gap: number, rise: number, turn: number = row[2], row[3], row[4] or 0
		local size = SIZE[kind]
		heading += turn
		local last = steps[i - 1]
		if last then
			local distance = reach(last.sx, last.sz, heading - last.heading) + gap + size[1] / 2
			x += math.cos(math.rad(heading)) * distance
			z += math.sin(math.rad(heading)) * distance
			y += rise
		end
		local id: number? = nil
		if kind == "lantern" then
			lanternCount += 1
			id = lanternCount
		end
		table.insert(steps, {
			kind = kind, x = x, y = y, z = z, sx = size[1], sz = size[2],
			heading = heading, gap = gap, rise = rise, lift = row[5] == true, lantern = id,
		})
	end
	return { name = name, steps = steps }
end

Courses.List = {
	lay("The Way Out", 28, -66, 180, ONE),
	lay("Half Turn", -44, 100, 90, TWO),
	lay("The Lift", 180, 118, 45, THREE),
}
Courses.LanternCount = lanternCount

return Courses

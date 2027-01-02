--!strict
--!native
-- What stands behind something big need not be drawn. Three things here hide much: the hills, the trunk of the great tree
-- and the deck of the market square. Everything is asked carefully: when in doubt, a thing can be seen.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Land = require(Shared.Land)
local TreePlan = require(Shared.TreePlan)

local Hidden = { Ready = false }

-- The heights of the land, once, in a grid. A little too low, so a hill never hides what peeps over it.
local GRID, HALF = 20, Config.HalfSize
local N = HALF * 2 // GRID
local high: { number } = table.create((N + 1) * (N + 1), -50)
function Hidden.learn()
	for i = 0, N do
		for k = 0, N do
			high[i * (N + 1) + k + 1] = Land.height(i * GRID - HALF, k * GRID - HALF) - 2.5
		end
		if i % 2 == 0 then
			task.wait()
		end
	end
	Hidden.Ready = true
end
local function ground(x: number, z: number): number
	local u, v = (x + HALF) / GRID, (z + HALF) / GRID
	local i, k = math.floor(u), math.floor(v)
	if i < 0 or k < 0 or i >= N or k >= N then
		return -50
	end
	local at = i * (N + 1) + k + 1
	local a, b, c, d = high[at], high[at + 1], high[at + N + 1], high[at + N + 2]
	u -= i
	v -= k
	return (a * (1 - v) + b * v) * (1 - u) + (c * (1 - v) + d * v) * u
end

-- The horizon: for each of so many directions, the steepest look upward that the land forces by each distance.
local WAYS, STEP, STEPS = 96, 16, 34
local horizon: { number } = table.create(WAYS * STEPS, -math.huge)
local cos, sin = table.create(WAYS, 0), table.create(WAYS, 0)
for w = 1, WAYS do
	cos[w], sin[w] = math.cos((w - 1) / WAYS * math.pi * 2), math.sin((w - 1) / WAYS * math.pi * 2)
end
local ex, ey, ez = 0, 0, 0
local drawn = Vector3.new(0, 1e6, 0)
local free = true -- the eye is where none of this counts

local FOOT = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z)
local TRUNK = 14 -- thinner than it is anywhere up to the square
local DECK, EDGE = FOOT.Y + TreePlan.Ring.y, TreePlan.Ring.outer - 5
local HOLE = TreePlan.Open + TreePlan.Stair.hole / 2
local hx, hz = FOOT.X + math.cos(HOLE) * TreePlan.Stair.r, FOOT.Z + math.sin(HOLE) * TreePlan.Stair.r
local toTrunk, behind, half, deck = 0, 0, 0, false -- how far the trunk is, its direction and half its width as an angle

function Hidden.eye(eye: Vector3)
	if (eye - drawn).Magnitude < 2.5 then
		return
	end
	drawn = eye
	ex, ey, ez = eye.X, eye.Y, eye.Z
	free = not Hidden.Ready or math.abs(ex) > HALF or math.abs(ez) > HALF or ey < ground(ex, ez) + 2
	if free then
		return
	end
	for w = 1, WAYS do
		local c, s, most, row = cos[w], sin[w], -math.huge, (w - 1) * STEPS
		for n = 1, STEPS do
			local d = n * STEP
			most = math.max(most, (ground(ex + c * d, ez + s * d) - ey) / d)
			horizon[row + n] = most
		end
	end
	local dx, dz = FOOT.X - ex, FOOT.Z - ez
	toTrunk = math.sqrt(dx * dx + dz * dz)
	behind = math.atan2(dz, dx)
	half = if toTrunk > TRUNK + 6 then math.asin(TRUNK / toTrunk) else 0
	deck = math.abs(ey - DECK) > 4 and (ex - hx) ^ 2 + (ez - hz) ^ 2 > 30 ^ 2
end

local function onDeck(x: number, y: number, z: number): boolean
	local t = (DECK - ey) / (y - ey)
	return (ex + (x - ex) * t - FOOT.X) ^ 2 + (ez + (z - ez) * t - FOOT.Z) ^ 2 < EDGE * EDGE
end

-- Is the box round (x, z), "wide" to each side and from low to high, out of sight?
function Hidden.behind(x: number, z: number, wide: number, low: number, top: number): boolean
	if free then
		return false
	end
	local dx, dz = x - ex, z - ez
	local d = math.sqrt(dx * dx + dz * dz)
	local r = wide * 1.42
	local near = d - r
	if near < STEP then
		return false
	end
	local way, span = math.atan2(dz, dx), math.asin(math.min(1, r / d))
	-- The hills. The top seen from as near as it comes is the hardest to hide.
	local n = math.min(STEPS, near // STEP)
	local rise = (top - ey) / (if top > ey then near else d + r)
	local first, last = math.floor((way - span) / (math.pi * 2) * WAYS), math.ceil((way + span) / (math.pi * 2) * WAYS)
	local hills = true
	for w = first, last do
		if horizon[w % WAYS * STEPS + n] <= rise then
			hills = false
			break
		end
	end
	if hills then
		return true
	end
	-- The trunk.
	if half > 0 and near > toTrunk + TRUNK then
		local off = math.abs((way - behind + math.pi) % (math.pi * 2) - math.pi)
		if off + span < half then
			local share = toTrunk / near
			local a, b = ey + (top - ey) * share, ey + (low - ey) * share
			if math.max(a, b) < FOOT.Y + 110 then
				return true
			end
		end
	end
	-- The deck of the square, from above or from below. Who stands at the stairs looks down through the opening.
	if deck and (if ey > DECK then top < DECK - 2 else low > DECK - 0.5) and (x - hx) ^ 2 + (z - hz) ^ 2 > (30 + wide) ^ 2 then
		for _, y in { low, top } do
			for _, sx in { -wide, wide } do
				for _, sz in { -wide, wide } do
					if not onDeck(x + sx, y, z + sz) then
						return false
					end
				end
			end
		end
		return true
	end
	return false
end

return Hidden

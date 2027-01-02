-- lune run tests/courses.luau
-- Proves with the game's own numbers that every jump can be made at walking speed.
local process = require("@lune/process")
local Config = require("../src/shared/Config")
local Land = require("../src/shared/Land")
local Courses = require("../src/shared/Courses")

local failures, checks = 0, 0
local function check(ok, message)
	checks += 1
	if not ok then
		failures += 1
		print("FAIL " .. message)
	end
end

local v = math.sqrt(2 * Config.Gravity * Config.JumpHeight)
local tightest = 0
local all = {}
for c, course in Courses.List do
	local colours = { sun = 0, dusk = 0, lantern = 0 }
	for i, s in course.steps do
		local where = string.format("%s step %d (%s)", course.name, i, s.kind)
		if colours[s.kind] then colours[s.kind] += 1 end
		local ground = Land.height(s.x, s.z)
		if i == 1 then
			check(s.y - ground < 3, where .. " must be easy to step onto")
		elseif i > 2 then
			check(s.y - ground > 3, where .. string.format(" is only %.1f above the ground", s.y - ground))
		end
		check(math.sqrt((s.x - Land.Realm.x) ^ 2 + (s.z - Land.Realm.z) ^ 2) < Land.Realm.r - 12, where .. " is too near the wall")
		if i > 1 then
			check(s.rise < Config.JumpHeight - 2, where .. " is too high")
			local range = Config.WalkSpeed * (v + math.sqrt(v * v - 2 * Config.Gravity * s.rise)) / Config.Gravity
			tightest = math.max(tightest, s.gap / range)
			check(s.gap <= range * 0.8, where .. string.format(" gap %.1f, reach %.1f", s.gap, range))
		end
		for _, o in all do
			local near = math.sqrt((o.x - s.x) ^ 2 + (o.z - s.z) ^ 2) < (o.sx + s.sx) / 2 + 1
			if near and not (o.c == c and i - o.i <= 1) then
				check(math.abs(o.y - s.y) > 14, where .. string.format(" runs into course %d step %d", o.c, o.i))
			end
		end
		table.insert(all, { x = s.x, y = s.y, z = s.z, sx = s.sx, c = c, i = i })
	end
	local last = course.steps[#course.steps]
	print(string.format("%-12s %2d steps, %d gold, %d blue, %d lanterns, ends %.0f above the grass at (%.0f, %.0f)",
		course.name, #course.steps, colours.sun, colours.dusk, colours.lantern, last.y - Land.height(last.x, last.z), last.x, last.z))
end
check(Courses.LanternCount == #Config.Lines, "one line for each lantern")

-- The sleigh and its carts need level ground.
for x = 90, 180, 6 do
	for z = 116, 144, 7 do
		check(math.abs(Land.height(x, z) - Land.Station.y) < 0.6, string.format("the clearing is not level at %d, %d", x, z))
	end
end
for _, fir in Land.Firs do
	check(math.abs(fir[2] - Land.Station.z) > 20, string.format("a fir stands in the sleigh's way at %d, %d", fir[1], fir[2]))
end

local low, high = math.huge, -math.huge
for x = -Config.PlayRadius, Config.PlayRadius, 10 do
	for z = -Config.PlayRadius, Config.PlayRadius, 10 do
		if x * x + z * z < Config.PlayRadius ^ 2 then
			local h = Land.height(x, z)
			if (x - Land.Falls.x) ^ 2 + (z - Land.Falls.z) ^ 2 > 110 ^ 2 then
				low, high = math.min(low, h), math.max(high, h)
			end
			local slope = math.deg(math.atan(math.abs(Land.height(x + 2, z) - h) / 2))
			-- The one big hill has a cliff and a cut trail; everywhere else one can walk up every hill.
			local big = (x - Land.Falls.x) ^ 2 + (z - Land.Falls.z) ^ 2 < 110 ^ 2 or select(2, Land.water(x, z)) < 12
			check(big or slope < 52, string.format("slope %.0f at %d, %d", slope, x, z))
			local toPond = math.sqrt((x - Land.Pond.x) ^ 2 + (z - Land.Pond.z) ^ 2)
			check(h > Config.WaterLevel + 1 or toPond < Land.Pond.r * 1.2 or select(2, Land.water(x, z)) < 2, string.format("hole at %d, %d", x, z))
		end
	end
end
check(high - Land.Level < Land.HillMost + 10, string.format("a hill is %.1f studs high", high - Land.Level))
check(#Land.Hills > 50, "there are many hills")
for i, a in Land.Hills do
	for k = i + 1, #Land.Hills do
		local b = Land.Hills[k]
		check(math.abs(a.h - b.h) > 1e-3 or math.abs(a.wide - b.wide) > 1e-3, "two hills are alike")
	end
end
for x = -160, 160, 8 do
	check(math.abs(Land.height(Land.Pitch.x + x / 160 * Land.Pitch.wide, Land.Pitch.z) - Land.Play.y) < 0.3, "the pitch is level")
end
for x = 100, 330, 10 do
	check(Land.height(x, Land.Station.z) < Land.Station.y + math.max(0, x - 200) * 0.12 + 3, string.format("a hill in the way of the sleigh at %d", x))
end
for x = -600, 600, 10 do
	for z = -600, 600, 10 do
		if Land.wood(x, z) > 0 then
			check(z < -165, string.format("the woods reach out to %d, %d", x, z))
		end
	end
end
for _, g in Land.Giants do
	check(Land.wood(g[1], g[2]) > 0, string.format("a giant stands outside the woods at %d, %d", g[1], g[2]))
	check(Land.pathDistance(g[1], g[2]) > g[3] * 0.17 + 3, string.format("a giant stands on the path at %d, %d", g[1], g[2]))
end
print(string.format("land from %.1f to %.1f studs; hardest jump uses %.0f%% of walking reach", low, high, tightest * 100))
print(string.format("%d checks, %d failed", checks, failures))
if failures > 0 then process.exit(1) end

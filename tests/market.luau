-- lune run tests/market.luau
-- The four-in-a-row rules, the daily wish, the stamp book and the places where acorns lie.
local process = require("@lune/process")
local Market = require("../src/shared/Market")
local Four = require("../src/shared/FourRules")
local Land = require("../src/shared/Land")
local Plan = require("../src/shared/TreePlan")
local Options = require("../src/shared/Options")
local checks, failures = 0, 0
local function check(ok, message)
	checks += 1
	if not ok then failures += 1 print("FAIL " .. message) end
end

-- The settings: every default is one of the choices, every choice has a word, and nothing else gets through.
for _, o in Options.List do
	check(Options.fits(o.id, o.start), o.id .. " starts on a choice it has")
	check(#o.values == #o.words, o.id .. " has a word for every choice")
	check(not Options.fits(o.id, "nonsense") and not Options.fits(o.id, nil) and not Options.fits(o.id, 1), o.id .. " refuses nonsense")
end
check(not Options.fits("nobody", "on") and not Options.fits({}, "on"), "an unknown setting is refused")

-- Lines in all four directions, across every start.
for _, d in { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } } do
	for c = 1, 7 do for r = 0, 5 do
		local ec, er = c + d[1] * 3, r + d[2] * 3
		if ec <= 7 and er >= 0 and er <= 5 then
			for last = 0, 3 do
				local b = Four.new()
				for k = 0, 3 do b[(r + d[2] * k) * 7 + c + d[1] * k] = 1 end
				check(Four.won(b, (r + d[2] * last) * 7 + c + d[1] * last) ~= nil, "a line is seen from each of its discs")
				b[(r + d[2] * ((last + 1) % 4)) * 7 + c + d[1] * ((last + 1) % 4)] = 2
				check(Four.won(b, (r + d[2] * last) * 7 + c + d[1] * last) == nil, "a broken line is no line")
			end
		end
	end end
end
do -- A row must not wrap round the edge.
	local b = Four.new()
	for _, i in { 6, 7, 8, 9 } do b[i] = 1 end
	check(Four.won(b, 7) == nil, "no line round the edge")
	b = Four.new()
	for i = 1, 6 do check(Four.drop(b, 3, 1 + i % 2) == (i - 1) * 7 + 3, "discs pile up") end
	check(Four.drop(b, 3, 1) == nil, "a full column takes nothing")
end
do -- The owl takes a win, and blocks one.
	local dice = Plan.dice(3)
	local b = Four.new()
	for _ = 1, 3 do Four.drop(b, 6, 2) Four.drop(b, 1, 1) end
	check(Four.think(b, 2, dice) == 6, "the owl takes its win")
	b = Four.new()
	for _ = 1, 3 do Four.drop(b, 1, 1) end
	check(Four.think(b, 2, dice) == 1, "the owl blocks")
	local owl, games = 0, 300
	for g = 1, games do
		b = Four.new()
		local turn = g % 2 + 1
		while not Four.full(b) do
			local c
			if turn == 2 then c = Four.think(b, 2, dice) else repeat c = math.floor(dice() * 7) + 1 until b[35 + c] == 0 end
			local at = Four.drop(b, c, turn)
			check(at ~= nil, "every move is a legal one")
			if Four.won(b, at) then if turn == 2 then owl += 1 end break end
			turn = 3 - turn
		end
	end
	check(owl > games * 0.9, "the owl beats chance: " .. owl .. " of " .. games)
end

check(Market.streak(4, 100, 101) == 5 and Market.streak(4, 100, 102) == 1 and Market.streak(0, 0, 20000) == 1, "streaks")
check(Market.wish(1) == 7 and Market.wish(7) == 19 and Market.wish(50) == 19, "wishes")
local ids = {}
for _, stall in Market.Stalls do
	for _, g in stall.goods do
		check(not ids[g.id], "one " .. g.id) ids[g.id] = true
		check(g.price > 0 or g.id == "gold", g.id .. " has a price")
	end
end
check(#Market.Places == 11, "eleven places")
local spots = Market.spots()
check(#spots >= Market.Acorns + 20, "more spots than acorns")
for i, s in spots do
	if not s.y then
		check(Land.height(s.x, s.z) > Land.Level - 6 and math.sqrt(s.x ^ 2 + s.z ^ 2) < 520, "acorn " .. i .. " lies on dry land inside the walls")
	end
end
-- A zip line only goes down, and its rider stays above the grass.
for i, l in Plan.Lines do
	local foot = Land.height(Land.Tree.x, Land.Tree.z)
	local ex, ez = Land.Tree.x + l.x, Land.Tree.z + l.z
	local a, b = foot + l.from[2], Land.height(ex, ez) + 8
	for k = 0, 50 do
		local t = k / 50
		local x, z = Land.Tree.x + l.from[1] + (l.x - l.from[1]) * t, Land.Tree.z + l.from[3] + (l.z - l.from[3]) * t
		check(a + (b - a) * t - Land.height(x, z) > 7, string.format("line %d is %.1f above the grass at %.2f", i, a + (b - a) * t - Land.height(x, z), t))
	end
	check(b < a - 20, "line " .. i .. " goes down")
end
print(checks .. " checks, " .. failures .. " failed")
process.exit(if failures > 0 then 1 else 0)

--!strict
-- What the keepers on the square sell, and the places in the stamp book. Numbers and words only, so the tests can read it.
local Land = require("./Land")
local TreePlan = require("./TreePlan")

local Market = {}

export type Good = { id: string, name: string, note: string, price: number, kind: string }
export type Stall = { id: string, keeper: string, angle: number, title: string, small: string, hello: { string }, goods: { Good } }

Market.Start = 10 -- acorns in the pocket of somebody new
Market.Acorns = 40 -- lying about at the same time
Market.WishBase, Market.WishStep, Market.WishMost = 5, 2, 7
Market.StampPays = 3
Market.QuickSeconds, Market.QuickTimes = 90, 1.3
Market.CheersPays, Market.CheersWait = 2, 120
Market.FourPays, Market.OwlPays = 3, 1

-- kind: drink and food are used up; toy is held; trail is kept for good.
Market.Stalls = {
	{ id = "cafe", keeper = "Bear", angle = 84, title = "The Copper Kettle", small = "Coffee, cocoa and tea",
		hello = { "Come in, the milk is warm.", "The usual?", "Sit anywhere. I bring nothing, but I wave." }, goods = {
		{ id = "cocoa", name = "Cocoa", note = "Raise it near a friend to say cheers", price = 3, kind = "drink" },
		{ id = "mint", name = "Mint tea", note = "From the box by the window", price = 3, kind = "drink" },
		{ id = "latte", name = "Honey latte", note = "You walk faster for a while", price = 4, kind = "drink" },
	} },
	{ id = "bakery", keeper = "Fox", angle = 156, title = "Fox & Crumb", small = "Baked in the trunk oven",
		hello = { "Careful, the rolls are hot.", "I only ate two of them.", "Bread first, then the world." }, goods = {
		{ id = "cookie", name = "Oat cookie", note = "Three bites", price = 2, kind = "food" },
		{ id = "roll", name = "Cinnamon roll", note = "Still warm", price = 3, kind = "food" },
		{ id = "tart", name = "Berry tart", note = "Picked at the edge of the forest", price = 4, kind = "food" },
	} },
	{ id = "lights", keeper = "Owl", angle = 228, title = "Night Lights", small = "Things that glow and float",
		hello = { "Let one go from the rail.", "Fireflies are free. The jar is not.", "Who? You." }, goods = {
		{ id = "skylantern", name = "Sky lantern", note = "Light it and let it rise", price = 5, kind = "toy" },
		{ id = "balloon", name = "Balloon", note = "Jump higher, land softer", price = 5, kind = "toy" },
		{ id = "fireflies", name = "Fireflies", note = "They follow you. Yours to keep", price = 40, kind = "trail" },
		{ id = "embers", name = "Ember trail", note = "Yours to keep", price = 60, kind = "trail" },
		{ id = "petals", name = "Falling petals", note = "Yours to keep", price = 80, kind = "trail" },
		{ id = "gold", name = "Golden trail", note = "For a full stamp book", price = 0, kind = "trail" },
	} },
} :: { Stall }

function Market.find(id: string): (Good?, Stall?)
	for _, stall in Market.Stalls do
		for _, good in stall.goods do
			if good.id == id then
				return good, stall
			end
		end
	end
	return nil, nil
end

-- Somebody stands at a place when they are this near. y is above the foot of the tree, for places up in it.
export type Place = { id: string, name: string, x: number, z: number, y: number?, reach: number }
Market.Places = {
	{ id = "square", name = "The square", x = Land.Tree.x + 48, z = Land.Tree.z + 8, y = TreePlan.Ring.y, reach = 34 },
} :: { Place }
do
	local names: { [string]: string } = { Hearth = "The hearth room", Tea = "The tea room", Books = "The story room", Dream = "The dream room", Lookout = "The fairy court" }
	for _, h in TreePlan.Houses do
		local p = TreePlan.beside(h, 0, 0, 5)
		table.insert(Market.Places, { id = h.name, name = names[h.name], x = Land.Tree.x + p[1], z = Land.Tree.z + p[3], y = h.y, reach = 11 })
	end
	table.insert(Market.Places, { id = "fire", name = "The campfire", x = Land.Fire.x, z = Land.Fire.z, reach = 15 })
	table.insert(Market.Places, { id = "falls", name = "The falls", x = Land.Pool.x, z = Land.Pool.z, reach = 38 })
	table.insert(Market.Places, { id = "pond", name = "The pond", x = Land.Pond.x, z = Land.Pond.z, reach = 82 })
	table.insert(Market.Places, { id = "santa", name = "Santa's clearing", x = Land.Station.x, z = Land.Station.z, reach = 40 })
	table.insert(Market.Places, { id = "glade", name = "The forest glade", x = Land.Glade.x, z = Land.Glade.z, reach = 26 })
end

function Market.wish(streak: number): number
	return Market.WishBase + Market.WishStep * math.min(streak, Market.WishMost)
end

-- Days are counted from 1970. A wish on the day after the last one adds to the streak.
function Market.streak(was: number, lastDay: number, today: number): number
	return if today == lastDay + 1 then was + 1 else 1
end

-- Where acorns can lie. y is nil on the land, else above the foot of the tree.
export type Spot = { x: number, z: number, y: number? }
function Market.spots(): { Spot }
	local dice = TreePlan.dice(4711)
	local list: { Spot } = {}
	while #list < 64 do
		local a, r = dice() * math.pi * 2, 30 + dice() ^ 0.8 * 400
		local x, z = math.cos(a) * r - 20, math.sin(a) * r
		local fromTree = math.sqrt((x - Land.Tree.x) ^ 2 + (z - Land.Tree.z) ^ 2)
		local open = Land.wood(x, z) < -0.1 or Land.pathDistance(x, z) < 6
		local free = math.sqrt((x - Land.GrandTree.x) ^ 2 + (z - Land.GrandTree.z) ^ 2) > 34 and math.sqrt((x - Land.Gate.x) ^ 2 + (z - Land.Gate.z) ^ 2) > 14
			and math.sqrt((x - Land.Fire.x) ^ 2 + (z - Land.Fire.z) ^ 2) > 12
		local _, bank = Land.water(x, z)
		if open and free and fromTree > 110 and Land.height(x, z) > 3 and bank > 2 and Land.steep(x, z) < 0.6 then
			table.insert(list, { x = x, z = z })
		end
	end
	for _, h in TreePlan.Houses do
		for _, off in { { -17.2, -2 }, { 13, -12 } } do -- on the porch
			local p = TreePlan.beside(h, off[1], 0, off[2])
			table.insert(list, { x = Land.Tree.x + p[1], z = Land.Tree.z + p[3], y = h.y })
		end
	end
	for i = 0, 4 do
		local a = TreePlan.Houses[i + 1].angle
		table.insert(list, { x = Land.Tree.x + math.cos(a) * 62, z = Land.Tree.z + math.sin(a) * 62, y = TreePlan.Ring.y })
	end
	return list
end

return Market

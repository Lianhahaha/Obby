--!strict
-- The library inside the great trunk: a wall of living wood, two floors of shelves, a stair along the wall, and eight old
-- books on stands that people may take out to read (Library.luau).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plan = require(Shared.TreePlan)
local Books = require(Shared.Books)
local Build = require(script.Parent.Build)
local Rooms = require(script.Parent.Rooms)

local Heart = {}
local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, group = Build.part, Build.rod, Build.ball, Build.egg, Build.group
local wood, planks, metal, cloth, leather = Enum.Material.Wood, Enum.Material.WoodPlanks, Enum.Material.Metal, Enum.Material.Fabric, Enum.Material.Leather
local WALNUT, DARK, OAK, PALE = C(88, 66, 52), C(58, 44, 36), C(128, 98, 72), C(158, 130, 100)
local BRASS, PAGE = C(176, 136, 74), C(226, 212, 180)
local WINE, MOSS, PARCHMENT = C(74, 22, 26), C(44, 66, 54), C(158, 132, 92)
local carpet, smooth, glass = Enum.Material.Carpet, Enum.Material.SmoothPlastic, Enum.Material.Glass
local TAU = math.pi * 2
local STEP = TAU / 30 -- one bay of shelves
local STAIR_FROM, STAIR_LONG = math.rad(96), math.rad(84) -- counted from the door

local function small(p: BasePart): any
	p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
	return p
end

type Bark = (parent: Instance, a: Vector3, b: Vector3, width: number, solid: boolean, name: string?, flat: boolean?) -> Part

-- How far out the seven trunks reach at a height, in one direction.
local function outline(angle: number, y: number): number
	local R, t = Plan.Radius, y / Plan.Split
	local r, half = R * (1 - 0.62 * t ^ 0.6), R * (0.98 - 0.42 * t) / 2
	local best = 0
	for s = 1, Plan.Strands do
		local d = angle - (s / Plan.Strands * TAU + t * 2.3)
		local room = half * half - (r * math.sin(d)) ^ 2
		if room > 0 then
			best = math.max(best, r * math.cos(d) + math.sqrt(room))
		end
	end
	return best
end

local COVERS = { C(92, 40, 36), C(48, 66, 72), C(122, 92, 54), C(62, 72, 48), C(84, 62, 84), C(140, 116, 84), C(50, 44, 46), C(104, 62, 40), C(38, 52, 74) }

-- One bay of shelves, its back at +Z. Tall tomes, piles, scrolls, and now and then something that is not a book.
local function bay(m: Instance, cf: CFrame, w: number, tall: number, random: Random, from: number?)
	for _, s in { -1, 1 } do
		small(part(m, "Side", V(0.24, tall, 1.5), cf * CFrame.new(s * w / 2, tall / 2, 0), WALNUT, wood))
	end
	local rows = math.floor(tall / 1.95)
	local high = tall / rows
	for row = 0, rows - 1 do
		local y = row * high
		small(part(m, "Shelf", V(w, 0.18, 1.5), cf * CFrame.new(0, y + 0.1, 0), OAK, wood))
		if from and y > from then
			continue
		end
		local x, last = -w / 2 + 0.2, w / 2 - 0.2
		while x < last - 0.3 do
			local kind = random:NextNumber()
			local color = COVERS[random:NextInteger(1, #COVERS)]
			if kind < 0.72 then
				local thick = math.min(random:NextNumber(0.3, 0.62), last - x)
				local h = random:NextNumber(high * 0.55, high * 0.82)
				local lean = if random:NextNumber() < 0.12 then -0.13 else 0
				local at = cf * CFrame.new(x + thick / 2, y + 0.2 + h / 2, random:NextNumber(-0.18, 0.05)) * CFrame.Angles(0, 0, lean)
				small(part(m, "Tome", V(thick - 0.03, h, 1), at, color, leather))
				if random:NextNumber() < 0.4 then
					small(part(m, "Band", V(thick - 0.01, 0.07, 0.04), at * CFrame.new(0, h * 0.28, -0.5), BRASS, metal))
				end
				x += thick
			elseif kind < 0.86 and last - x > 1.1 then
				for i = 0, random:NextInteger(1, 3) do
					small(part(m, "Tome", V(1.05 - i * 0.06, 0.3, 0.86), cf * CFrame.new(x + 0.58, y + 0.36 + i * 0.3, -0.05) * CFrame.Angles(0, random:NextNumber(-0.2, 0.2), 0), COVERS[random:NextInteger(1, #COVERS)], leather))
				end
				x += 1.2
			elseif kind < 0.95 and last - x > 0.9 then
				for i = 0, 2 do
					local at = cf * V(x + 0.25 + (i % 2) * 0.36, y + 0.4 + (i // 2) * 0.34, 0)
					small(rod(m, "Scroll", at + cf.LookVector * 0.62, at - cf.LookVector * 0.6, 0.34, PARCHMENT, Enum.Material.Leather))
				end
				small(part(m, "Ribbon", V(0.8, 0.09, 0.1), cf * CFrame.new(x + 0.43, y + 0.5, -0.32), WINE, cloth))
				x += 0.95
			else
				small(ball(m, "Orb", cf * V(x + 0.45, y + 0.62, -0.1), 0.78, ({ C(74, 104, 112), C(150, 92, 60), C(120, 128, 92) })[random:NextInteger(1, 3)], Enum.Material.CeramicTiles))
				x += 0.95
			end
		end
	end
	small(part(m, "Crown", V(w + 0.1, 0.34, 1.7), cf * CFrame.new(0, tall + 0.1, 0), WALNUT, wood))
	-- A carved board bows over the top row, with a small brass plate on it.
	for _, s in { -1, 1 } do
		local corner = small(Instance.new("WedgePart") :: any)
		corner.Name, corner.Anchored, corner.Color, corner.Material = "Arch", true, WALNUT, wood
		corner.Size = V(0.16, 0.62, w * 0.36)
		corner.CFrame = cf * CFrame.new(s * (w / 2 - w * 0.18 - 0.1), tall - 0.36, -0.62) * CFrame.Angles(0, s * math.rad(90), 0) * CFrame.Angles(0, 0, math.pi)
		corner.Parent = m
	end
	small(part(m, "Number", V(0.72, 0.26, 0.05), cf * CFrame.new(0, tall + 0.1, -0.87), BRASS, metal))
end

-- A book lying open. Its spine runs along Z.
local function openBook(m: Instance, cf: CFrame, k: number, color: Color3)
	small(part(m, "Cover", V(2.1, 0.08, 1.5) * k, cf, color, leather))
	for _, s in { -1, 1 } do
		small(part(m, "Pages", V(0.98, 0.16, 1.38) * k, cf * CFrame.new(s * 0.49 * k, 0.1 * k, 0) * CFrame.Angles(0, 0, s * 0.09), C(176, 156, 120), Enum.Material.SmoothPlastic))
		for i = -2, 2 do
			small(part(m, "Ink", V(0.72, 0.01, 0.05) * k, cf * CFrame.new(s * 0.5 * k, 0.19 * k + 0.01, i * 0.22 * k) * CFrame.Angles(0, 0, s * 0.09), C(74, 56, 42), Enum.Material.SmoothPlastic))
		end
	end
	small(part(m, "Ribbon", V(0.08, 0.02, 1.8) * k, cf * CFrame.new(0, 0.2 * k, -0.2 * k), C(140, 44, 40), cloth))
end

local function stand(m: Instance, cf: CFrame, book: Books.Book)
	local s = group(m, "Stand")
	rod(s, "Post", cf * V(0, 0, 0), cf * V(0, 3, 0), 0.55, WALNUT, wood)
	small(rod(s, "Foot", cf * V(0, 0, 0), cf * V(0, 0.3, 0), 2, WALNUT, wood))
	local desk = cf * CFrame.new(0, 3.35, 0) * CFrame.Angles(math.rad(-26), 0, 0) -- faces -Z, where people come from
	part(s, "Desk", V(2.7, 0.18, 2), desk, OAK, wood)
	small(part(s, "Ledge", V(2.7, 0.3, 0.14), desk * CFrame.new(0, 0.16, -1), WALNUT, wood))
	local color = C(book.color[1], book.color[2], book.color[3])
	openBook(s, desk * CFrame.new(0, 0.16, -0.05), 1.05, color)
	-- A small brass lamp leans over the page.
	small(rod(s, "Lamp", desk * V(1.15, 0, 0.9), desk * V(0.75, 1.75, 0.9), 0.08, BRASS, metal))
	small(rod(s, "Lamp", desk * V(0.75, 1.75, 0.9), desk * V(0.1, 1.95, 0.35), 0.08, BRASS, metal))
	small(egg(s, "Shade", V(0.7, 0.4, 0.7), desk * CFrame.new(0.1, 1.95, 0.35), color, metal))
	local bulb = small(ball(s, "Bulb", desk * V(0.1, 1.78, 0.33), 0.24, Build.Flame, Enum.Material.Neon))
	Build.glow(bulb, 7, 0.2, C(255, 206, 150))
	-- Its name on the front of the desk.
	local plate = small(part(s, "Plate", V(2.5, 0.72, 0.08), cf * CFrame.new(0, 2.35, -0.62), DARK, wood))
	local gui = Instance.new("SurfaceGui")
	gui.SizingMode, gui.PixelsPerStud, gui.LightInfluence = Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 0.2
	gui.Parent = plate
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Size, l.Position, l.TextScaled = 1, UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1), true
	l.FontFace = Font.new("rbxasset://fonts/families/Merriweather.json", Enum.FontWeight.Bold)
	l.TextColor3, l.Text = C(238, 208, 156), book.title
	l.Parent = gui
	small(rod(s, "Post", cf * V(0, 2.35, -0.58), cf * V(0, 2.35, 0), 0.2, WALNUT, wood))
	local call = small(part(s, "Take", V(1, 1, 1), cf * CFrame.new(0, 4.6, -0.6), PAGE, wood))
	call.Transparency = 1
	call:SetAttribute("Book", book.id)
	CollectionService:AddTag(call, "BookStand")
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = "Take the book", book.title
	p.MaxActivationDistance, p.RequiresLineOfSight = 7, false
	p:SetAttribute("Use", "book:" .. book.id)
	p.Parent = call
end

local function shell(m: Instance, base: Vector3, bark: Bark)
	local h = Plan.Heart
	local levels = { h.low - 7, 64.5, 71.5, 78.5, 85, 91 }
	for k = 0, 27 do
		local start = h.angle + (k + 0.5) / 28 * TAU - 0.46 * 2.3
		local function at(y: number): Vector3
			local a = start + y / Plan.Split * 2.3
			local r = outline(a, y) - 0.9
			return base + V(math.cos(a) * r, y, math.sin(a) * r)
		end
		for i = 1, #levels - 1 do
			local low, high = levels[i], levels[i + 1]
			local near = math.huge
			for _, y in { low, (low + high) / 2, high } do
				near = math.min(near, math.abs((start + y / Plan.Split * 2.3 - h.angle + math.pi) % TAU - math.pi))
			end
			if i > 2 or near > 0.29 then
				bark(m, at(low), at(high), 5.9 - i * 0.16, true)
			end
		end
	end
	-- Two old stems stand beside the door and lean together over it.
	local frame = CFrame.lookAt(base, base + V(math.cos(h.angle), 0, math.sin(h.angle)))
	local last: Vector3? = nil
	for i = 0, 6 do
		local a = i / 6 * math.pi
		local p = frame * V(math.cos(a) * 5.4, h.low + 10.6 + math.sin(a) * 3.4, -21.6)
		if last then
			bark(m, last, p, 3, true)
		end
		last = p
	end
	for _, s in { -1, 1 } do
		bark(m, frame * V(s * 5.7, h.low - 3, -21.4), frame * V(s * 5.4, h.low + 10.6, -21.6), 3.8, true)
		bark(m, frame * V(s * 6.9, h.low - 2, -22.6), frame * V(s * 6, h.low + 5, -22.4), 1.6, false)
	end
end

local function door(m: Instance, frame: CFrame)
	local low = Plan.Heart.low
	local at = frame * CFrame.new(0, low, 0) -- -Z leads out
	part(m, "Threshold", V(7.6, 0.5, 9.4), at * CFrame.new(0, -0.23, -19), WALNUT, planks)
	for _, s in { -1, 1 } do
		part(m, "Jamb", V(0.6, 11.2, 7.6), at * CFrame.new(s * 3.6, 5.6, -18.9), WALNUT, planks)
		small(rod(m, "Trim", at * V(s * 3.4, 0, -22.9), at * V(s * 3.4, 11, -22.9), 0.6, OAK, wood))
		small(rod(m, "Trim", at * V(s * 3.4, 0, -15.2), at * V(s * 3.4, 11, -15.2), 0.6, OAK, wood))
		part(m, "Cheek", V(3, 13, 0.6), at * CFrame.new(s * 4.9, 6.5, -15), DARK, planks)
	end
	part(m, "Lintel", V(7.8, 0.6, 7.6), at * CFrame.new(0, 11.3, -18.9), WALNUT, planks)
	part(m, "Over", V(7.2, 1.6, 0.6), at * CFrame.new(0, 12.2, -15), DARK, planks)
	-- A carved board fills the bow over the door.
	part(m, "Over", V(9, 3.2, 1), at * CFrame.new(0, 13, -21.2), WALNUT, planks)
	Build.sign(m, at * CFrame.new(0, 12.9, -23.7), V(10.4, 2.1, 0.3), "Heartwood Library", "Books older than the tree")
	-- Two leaves that swing in when somebody comes (Library.luau on the client).
	for _, s in { -1, 1 } do
		local leaf = group(m, "Leaf")
		local hinge = at * CFrame.new(s * 3.27, 0.1, -21.6)
		for i = 0, 3 do
			small(part(leaf, "Plank", V(0.78, 10.7, 0.36), hinge * CFrame.new(-s * (0.42 + i * 0.8), 5.35, 0), if i % 2 == 0 then OAK else C(116, 88, 64), wood))
		end
		for _, y in { 1.6, 8.8 } do
			small(part(leaf, "Strap", V(3, 0.32, 0.44), hinge * CFrame.new(-s * 1.6, y, 0), Build.Iron, metal))
		end
		small(rod(leaf, "Ring", hinge * V(-s * 2.85, 4.4, -0.3), hinge * V(-s * 2.85, 4.4, -0.36), 0.7, BRASS, metal))
		leaf.WorldPivot = hinge
		leaf:SetAttribute("Swing", s * math.rad(100))
		CollectionService:AddTag(leaf, "HeartDoor")
	end
	for _, s in { -1, 1 } do
		small(rod(m, "Arm", at * V(s * 5.6, 10.8, -23), at * V(s * 5.6, 11, -25.4), 0.26, OAK, wood))
		Rooms.hanging(m, at * V(s * 5.6, 10.9, -25.2), 0.9, 18, 0.34)
	end
end

function Heart.build(parent: Instance, base: Vector3, bark: Bark)
	local m = group(parent, "Heart")
	local h = Plan.Heart
	shell(group(m, "Wall"), base, bark)
	local frame = CFrame.lookAt(base, base + V(math.cos(h.angle), 0, math.sin(h.angle)))
	door(group(m, "Door"), frame)
	local random = Random.new(77)
	-- A spot at an angle from the door, looking to the middle. Z goes out to the wall.
	local function spot(angle: number, r: number, y: number): CFrame
		return frame * CFrame.Angles(0, -angle, 0) * CFrame.new(0, y, -r) * CFrame.Angles(0, math.pi, 0)
	end
	local function off(angle: number): number -- from the door, 0 to pi
		return math.abs((angle + math.pi) % TAU - math.pi)
	end

	local room = group(m, "Room")
	-- Floor: a dark round with a pale star of boards in it.
	rod(room, "Floor", base + V(0, h.low - 1.4, 0), base + V(0, h.low - 0.02, 0), h.r * 2 + 1.6, WALNUT, planks)
	for i = 0, 47 do
		local a = (i + 0.5) / 48 * TAU
		local long = if i % 2 == 0 then 7.2 else 5.6
		small(part(room, "Board", V(1.75, 0.08, long), spot(a, 8 + long / 2 - 0.4, h.low + 0.01 + (i % 2) * 0.012), if i % 2 == 0 then OAK else C(108, 82, 62), wood))
	end
	-- Brass runs round the star, and a dark carpet round that, along the shelves and the stands.
	local function hoop(r: number, wide: number, high: number, y: number, count: number, color: Color3, material: Enum.Material, skip: ((number) -> boolean)?)
		for i = 0, count - 1 do
			local a = (i + 0.5) / count * TAU
			if not skip or not skip(a) then
				small(part(room, "Inlay", V(TAU * (r + wide / 2) / count + 0.03, high, wide), spot(a, r, y), color, material))
			end
		end
	end
	hoop(8.5, 0.16, 0.05, h.low + 0.07, 40, BRASS, metal)
	hoop(10.6, 2.5, 0.05, h.low + 0.075, 40, WINE, carpet)
	hoop(9.42, 0.12, 0.05, h.low + 0.085, 40, C(176, 134, 78), carpet)
	hoop(11.78, 0.12, 0.05, h.low + 0.085, 40, C(176, 134, 78), carpet)
	small(part(room, "Runner", V(4.4, 0.06, 7.6), frame * CFrame.new(0, h.low + 0.09, -14.6), WINE, carpet))
	for _, s in { -1, 1 } do
		small(part(room, "Runner", V(0.14, 0.06, 7.6), frame * CFrame.new(s * 2, h.low + 0.1, -14.6), C(176, 134, 78), carpet))
	end
	-- The wall behind the shelves, on both floors, and the ceiling.
	for k = 0, 29 do
		local a = k * STEP
		if off(a) > STEP * 1.6 then
			part(room, "Panel", V(3.5, h.gallery - h.low + 0.4, 0.6), spot(a, h.r + 0.3, (h.low + h.gallery) / 2), DARK, planks)
		end
		part(room, "Panel", V(3.1, h.high - h.gallery + 0.8, 0.6), spot(a, h.upper + 0.3, (h.gallery + h.high) / 2), DARK, planks)
	end
	rod(room, "Ceiling", base + V(0, h.high, 0), base + V(0, h.high + 2, 0), h.upper * 2 + 4, C(92, 70, 56), planks)

	-- Shelves. The stair stands in front of some, so those hold books only under it.
	for k = 0, 29 do
		local a = k * STEP
		if off(a) > STEP * 1.6 then
			bay(room, spot(a, h.r - 0.85, h.low), 3.05, 11.6, random)
		end
		bay(room, spot(a, h.upper - 0.8, h.gallery), 2.6, 9.6, random)
	end

	-- The gallery: boards out from an open middle, over a ring of beams. It is open where the stair comes up.
	local gone, back = STAIR_FROM + math.rad(12), STAIR_FROM + STAIR_LONG
	local function open(a: number): boolean
		return a % TAU > gone and a % TAU < back
	end
	local COUNT = 60
	for i = 0, COUNT - 1 do
		local a = (i + 0.5) / COUNT * TAU
		local hole = open(a)
		local far = if hole then h.open + 0.7 else h.r
		part(room, "Gallery", V(TAU * far / COUNT + 0.06, 0.34, far - h.open), spot(a, (far + h.open) / 2, h.gallery - 0.17), if i % 2 == 0 then OAK else C(112, 86, 64), wood)
		if i % 2 == 0 then
			local p, q = spot(a - TAU / COUNT, h.open + 0.3, h.gallery - 0.7).Position, spot(a + TAU / COUNT, h.open + 0.3, h.gallery - 0.7).Position
			small(rod(room, "Hoop", p, q, 0.7, WALNUT, wood))
		end
	end
	-- Its rail: turned posts and two hoops, with a tall unseen guard.
	local function rail(points: { Vector3 })
		for i, p in points do
			small(rod(room, "Post", p, p + V(0, 3.3, 0), 0.26, WALNUT, wood))
			small(ball(room, "Knob", p + V(0, 3.45, 0), 0.42, BRASS, metal))
			local q = points[i + 1]
			if q then
				small(rod(room, "Hand", p + V(0, 3.2, 0), q + V(0, 3.2, 0), 0.3, OAK, wood))
				small(rod(room, "Hand", p + V(0, 0.5, 0), q + V(0, 0.5, 0), 0.18, OAK, wood))
				for j = 1, 3 do
					local b = p:Lerp(q, j / 4)
					small(rod(room, "Baluster", b + V(0, 0.5, 0), b + V(0, 3.2, 0), 0.13, WALNUT, wood))
				end
				local guard = part(room, "Guard", V(0.3, 6.4, (q - p).Magnitude), CFrame.lookAt(p:Lerp(q, 0.5) + V(0, 3.2, 0), q + V(0, 3.2, 0)), OAK, wood)
				guard.Transparency, guard.CastShadow, guard.CanQuery = 1, false, false
			end
		end
	end
	local ring: { Vector3 } = {}
	for i = 0, 24 do
		table.insert(ring, spot(i / 24 * TAU, h.open + 0.25, h.gallery).Position)
	end
	rail(ring)
	rail({ spot(gone, h.open + 0.25, h.gallery).Position, spot(gone, h.upper - 1.6, h.gallery).Position })

	-- The stair climbs along the wall.
	local steps = 16
	local rise = (h.gallery - h.low) / steps
	local side: { Vector3 } = {}
	for i = 0, steps - 1 do
		local a = STAIR_FROM + (i + 0.5) / steps * STAIR_LONG
		local y = h.low + rise * (i + 1)
		part(room, "Step", V(STAIR_LONG * 14 / steps + 0.5, 0.36, 3.5), spot(a, 12.1, y - 0.18), if i % 2 == 0 then OAK else C(112, 86, 64), wood)
		small(rod(room, "Stringer", spot(a - STAIR_LONG / steps / 2, 10.5, y - rise - 0.3).Position, spot(a + STAIR_LONG / steps / 2, 10.5, y - 0.3).Position, 0.5, WALNUT, wood))
		if i % 3 == 1 and i < steps - 3 then
			table.insert(side, spot(a, 10.35, y).Position)
		end
	end
	rail(side)
	for i = 0, steps - 1 do -- a carpet up the middle of the steps, held by brass rods
		local a = STAIR_FROM + (i + 0.5) / steps * STAIR_LONG
		local y = h.low + rise * (i + 1)
		small(part(room, "Runner", V(STAIR_LONG * 12.1 / steps + 0.1, 0.05, 2), spot(a, 12.1, y + 0.025), WINE, carpet))
		local edge = spot(a - STAIR_LONG / steps / 2, 12.1, y + 0.06)
		small(rod(room, "Rod", edge * V(0, 0, -1.1), edge * V(0, 0, 1.1), 0.09, BRASS, metal))
	end
	hoop(11.3, 1.7, 0.05, h.gallery + 0.03, 40, MOSS, carpet, open)
	hoop(10.5, 0.1, 0.05, h.gallery + 0.04, 40, C(176, 134, 78), carpet, open)
	hoop(12.1, 0.1, 0.05, h.gallery + 0.04, 40, C(176, 134, 78), carpet, open)
	hoop(h.open - 0.02, 0.1, 0.14, h.gallery - 0.2, 40, BRASS, metal) -- a brass line round the opening

	-- Eight stands, four on each side of the way in.
	local bays = { 3, -3, 5, -5, 7, -7, -9, -11 }
	for i, book in Books.List do
		stand(room, spot(bays[i] * STEP, 12.7, h.low) * CFrame.new(0, 0, 0), book)
	end

	-- The middle: a round rug, a great table with maps and candles, four deep chairs that face each other.
	small(rod(room, "Rug", base + V(0, h.low, 0), base + V(0, h.low + 0.12, 0), 16.4, C(92, 40, 40), Enum.Material.Carpet))
	small(rod(room, "Rug", base + V(0, h.low, 0), base + V(0, h.low + 0.15, 0), 15.2, C(170, 128, 72), Enum.Material.Carpet))
	small(rod(room, "Rug", base + V(0, h.low, 0), base + V(0, h.low + 0.18, 0), 14.6, C(66, 52, 60), Enum.Material.Carpet))
	for i = 0, 11 do
		small(part(room, "Rug", V(1.1, 0.06, 1.1), spot(i / 12 * TAU, 6.4, h.low + 0.18) * CFrame.Angles(0, math.rad(45), 0), C(170, 128, 72), Enum.Material.Carpet))
	end
	local mid = frame + V(0, h.low, 0)
	Rooms.tableAt(room, mid, 4.4, 2.5, OAK)
	openBook(room, mid * CFrame.new(-0.9, 2.72, 0.5) * CFrame.Angles(0, 0.5, 0), 0.9, COVERS[1])
	small(part(room, "Map", V(1.7, 0.03, 1.2), mid * CFrame.new(0.9, 2.66, -0.7) * CFrame.Angles(0, -0.4, 0), C(206, 184, 140), Enum.Material.SmoothPlastic))
	small(part(room, "Map", V(0.5, 0.02, 0.7), mid * CFrame.new(0.8, 2.69, -0.7) * CFrame.Angles(0, 0.3, 0), C(120, 128, 92), Enum.Material.SmoothPlastic))
	small(rod(room, "Glass", mid * V(1.5, 2.72, 0.6), mid * V(1.5, 2.78, 0.6), 0.7, C(200, 220, 224), Enum.Material.Glass)).Transparency = 0.4
	small(rod(room, "Glass", mid * V(1.2, 2.75, 0.9), mid * V(0.8, 2.75, 1.3), 0.1, BRASS, metal))
	Rooms.candles(room, mid * CFrame.new(0.1, 2.63, 0.2), 3)
	Rooms.mug(room, mid * V(-0.2, 2.63, -1.5), C(74, 104, 112))
	for i = 0, 3 do
		local a = i * math.pi / 2 + math.pi / 4
		local chair = group(room, "Chair")
		Rooms.sofa(chair, spot(a, 6.1, h.low), 2.4, if i % 2 == 0 then C(104, 54, 36) else C(48, 72, 56), if i % 2 == 0 then C(178, 140, 84) else C(142, 68, 44))
		for _, p in chair:GetChildren() do
			if p.Name == "Sofa" and p:IsA("BasePart") then
				p.Material = leather
			end
		end
		-- Brass nails along the front of both arms.
		for _, s in { -1, 1 } do
			for k = 0, 3 do
				small(ball(chair, "Nail", spot(a, 6.1, h.low) * V(s * 1.3, 0.75 + k * 0.34, -1.31), 0.09, BRASS, metal))
			end
		end
	end
	-- An inkwell with a quill, and books somebody means to finish.
	small(rod(room, "Ink", mid * V(-1.2, 2.63, -0.9), mid * V(-1.2, 2.95, -0.9), 0.34, C(38, 44, 62), glass))
	small(egg(room, "Quill", V(0.04, 1.15, 0.24), mid * CFrame.new(-0.98, 3.42, -0.8) * CFrame.Angles(0.25, 0.6, -0.5), C(150, 134, 112), cloth))
	small(rod(room, "Quill", mid * V(-1.22, 2.8, -0.9), mid * V(-0.98, 3.4, -0.8), 0.03, PARCHMENT, smooth))
	for i = 0, 2 do
		small(part(room, "Tome", V(1 - i * 0.08, 0.24, 0.74), mid * CFrame.new(1.35, 2.75 + i * 0.24, -1.45 + i * 0.03) * CFrame.Angles(0, 0.4 + i * 0.35, 0), COVERS[i * 3 + 1], leather))
	end
	-- A globe where the way round ends, a ladder on the shelves, piles of books that found no place.
	local globe = spot(-13 * STEP, 12.4, h.low)
	small(rod(room, "Globe", globe * V(0, 0, 0), globe * V(0, 1.6, 0), 0.4, WALNUT, wood))
	small(rod(room, "Globe", globe * V(0, 0, 0), globe * V(0, 0.25, 0), 1.7, WALNUT, wood))
	ball(room, "Globe", globe * V(0, 3, 0), 2.5, C(70, 100, 108), Enum.Material.SmoothPlastic)
	for i, d in { V(0.5, 0.4, -0.8), V(-0.7, -0.3, -0.6), V(0.2, -0.6, 0.7), V(-0.4, 0.7, 0.5) } do
		small(egg(room, "Land", V(1.4, 1, 0.7), CFrame.lookAt(globe * V(0, 3, 0), globe * (V(0, 3, 0) + d)) * CFrame.new(0, 0, -0.98), if i % 2 == 0 then C(150, 128, 84) else C(108, 116, 76), Enum.Material.Grass))
	end
	small(rod(room, "Axis", globe * V(-0.5, 1.6, 0), globe * V(0.5, 4.5, 0), 0.12, BRASS, metal))
	local ladder = spot(-2 * STEP - 0.05, 12.6, h.low)
	for _, x in { -0.8, 0.8 } do
		small(rod(room, "Ladder", ladder * V(x, 0, -0.6), ladder * V(x, 10.4, 1.4), 0.2, PALE, wood))
	end
	for i = 1, 8 do
		small(rod(room, "Rung", ladder * V(-0.8, i * 1.15, -0.6 + i * 0.22), ladder * V(0.8, i * 1.15, -0.6 + i * 0.22), 0.16, PALE, wood))
	end
	for n, k in { 4, -6, -10 } do
		for i = 0, 3 + n % 2 do
			small(part(room, "Tome", V(1.3 - i * 0.08, 0.34, 1), spot(k * STEP, 13, h.low + 0.2 + i * 0.34) * CFrame.Angles(0, i * 0.7 + n, 0), COVERS[(i * 2 + n) % #COVERS + 1], leather))
		end
	end
	-- Cushions on the gallery, for reading over the rail.
	for i, a in { math.rad(200), math.rad(232), math.rad(264), math.rad(296), math.rad(328), math.rad(20), math.rad(52) } do
		local at = spot(a, 11.6, h.gallery + 0.36)
		Rooms.cushion(room, at, V(1.8, 0.5, 1.8), ({ C(142, 68, 44), C(178, 130, 60), C(66, 96, 104), C(92, 74, 104) })[i % 4 + 1])
		Build.seat(room, "Sit", at * CFrame.new(0, 0.3, 0), V(1.7, 0.2, 1.7))
	end

	for _, a in { math.rad(184), math.rad(248), math.rad(312), math.rad(36) } do
		Rooms.plant(room, spot(a, 12.2, h.gallery), "Fern", 3, C(124, 84, 64))
	end
	Rooms.plant(room, spot(-14.7 * STEP, 12.9, h.low), "Fern", 3.2, C(124, 84, 64))
	-- Glass flames between the shelves. They glow by themselves: the light comes from the lanterns.
	for k = 1, 29, 2 do
		for _, floor in { { h.r - 1.7, h.low + 7.9 }, { h.upper - 1.6, h.gallery + 6.2 } } do
			local a = (k + 0.5) * STEP
			if off(a) > STEP * 1.9 and not (floor[2] < h.gallery and open(a)) then
				local at = spot(a, floor[1], floor[2])
				small(part(room, "Sconce", V(0.3, 0.9, 0.1), at * CFrame.new(0, -0.1, 0.06), BRASS, metal))
				small(rod(room, "Sconce", at * V(0, -0.3, 0), at * V(0, -0.2, -0.5), 0.1, BRASS, metal))
				small(rod(room, "Sconce", at * V(0, -0.22, -0.5), at * V(0, -0.12, -0.5), 0.36, BRASS, metal))
				small(egg(room, "Flame", V(0.16, 0.38, 0.16), at * CFrame.new(0, 0.12, -0.5), Build.Flame, Enum.Material.Neon))
			end
		end
	end

	-- A round window of coloured glass in the ceiling: a flower with twelve petals round a sun, in a ring of brass.
	local TEAL, AMBER, ROSE, LEAF = C(36, 76, 86), C(130, 78, 32), C(98, 34, 40), C(50, 74, 40) -- dark, because it glows
	local roof = h.high - 0.12
	local function pane(a: number, r: number, long: number, wide: number, color: Color3, lift: number)
		local p = small(egg(room, "Glass", V(wide, 0.1, long), spot(a, r, roof - lift), color, Enum.Material.Neon))
		p.Transparency = 0.25
	end
	small(rod(room, "Night", base + V(0, roof - 0.02, 0), base + V(0, roof + 0.1, 0), 15.4, C(22, 28, 36), smooth))
	for i = 0, 11 do
		local a = i / 12 * TAU
		pane(a, 5.1, 3.9, 1.5, if i % 2 == 0 then TEAL else ROSE, 0.05)
		pane(a + TAU / 24, 6.6, 1.3, 1.1, LEAF, 0.07)
		pane(a + TAU / 24, 2.7, 2, 0.9, AMBER, 0.09)
		small(part(room, "Lead", V(0.1, 0.14, 6), spot(a + TAU / 24, 4.6, roof - 0.1), BRASS, metal))
	end
	pane(0, 0, 2.6, 2.6, C(118, 70, 26), 0.12)
	hoop(7.7, 0.4, 0.4, roof - 0.1, 36, BRASS, metal)
	hoop(1.75, 0.14, 0.2, roof - 0.14, 18, BRASS, metal)
	local sky = small(ball(room, "Glow", base + V(0, roof - 2.5, 0), 0.3, TEAL, Enum.Material.Neon))
	sky.Transparency = 1
	Build.glow(sky, 20, 0.3, C(176, 206, 214)) -- cooler than the lamps, so the wood gets its own colour back

	-- Ribs like roots run up to the middle of the ceiling, and a wheel of candles hangs from it.
	for i = 0, 9 do
		local a = i / 10 * TAU
		local last = spot(a, h.upper - 0.6, h.high - 5).Position
		for j = 1, 4 do
			local t = j / 4
			local p = spot(a + t * 0.35, (h.upper - 0.6) * (1 - t * 0.93), h.high - 5 + 5 * math.sin(t * math.pi / 2) - 0.3).Position
			small(bark(room, last, p, 1.25 - t * 0.5, false, "Rib", true))
			last = p
		end
	end
	local hub = base + V(0, h.gallery + 4.6, 0)
	small(rod(room, "Chain", hub, base + V(0, h.high, 0), 0.16, Build.Iron, metal))
	small(ball(room, "Hub", hub, 0.8, BRASS, metal))
	for i = 0, 11 do
		local a, b = i / 12 * TAU, (i + 1) / 12 * TAU
		local p, q = hub + V(math.cos(a) * 4, -0.8, math.sin(a) * 4), hub + V(math.cos(b) * 4, -0.8, math.sin(b) * 4)
		small(rod(room, "Wheel", p, q, 0.34, WALNUT, wood))
		if i % 2 == 0 then
			small(rod(room, "Spoke", hub, p, 0.14, Build.Iron, metal))
		end
		small(rod(room, "Candle", p, p + V(0, 0.9, 0), 0.32, C(232, 220, 194), Enum.Material.SmoothPlastic))
		small(egg(room, "Wick", V(0.18, 0.46, 0.18), CFrame.new(p + V(0, 1.2, 0)), Build.Flame, Enum.Material.Neon))
	end
	-- Over the candles the planets go round (Reader.luau turns them).
	local orrery = group(room, "Orrery")
	local sun = hub + V(0, 3.6, 0)
	orrery.WorldPivot = CFrame.new(sun)
	small(ball(orrery, "Sun", sun, 0.9, C(214, 96, 36), Enum.Material.Neon))
	for i, planet in { { 1.3, 0.3, C(150, 130, 112) }, { 1.95, 0.42, C(196, 150, 92) }, { 2.6, 0.46, C(74, 118, 132) }, { 3.25, 0.36, C(158, 78, 52) }, { 4.2, 0.85, C(188, 150, 112) } } do
		local r = planet[1] :: number
		local arm = group(orrery, "Arm")
		arm:SetAttribute("Speed", 0.5 / i ^ 0.8)
		arm:SetAttribute("Tilt", (i % 3 - 1) * 0.12)
		small(rod(arm, "Rod", sun - V(0, 0.1 * i, 0), sun + V(r, -0.1 * i, 0), 0.06, BRASS, metal))
		small(rod(arm, "Pin", sun + V(r, -0.1 * i, 0), sun + V(r, 0, 0), 0.05, BRASS, metal))
		small(ball(arm, "Planet", sun + V(r, 0, 0), planet[2] :: number, planet[3] :: Color3, smooth))
		if i == 5 then
			local band = small(rod(arm, "Band", sun + V(r, -0.02, 0), sun + V(r, 0.02, 0), 1.5, BRASS, metal))
			band.Transparency = 0.2
		end
	end
	orrery.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	CollectionService:AddTag(orrery, "Orrery")
	local heart = small(ball(room, "Glow", hub - V(0, 1.6, 0), 0.3, Build.Flame, Enum.Material.Neon))
	heart.Transparency = 1
	Build.glow(heart, 34, 0.42, C(255, 204, 150))
	-- Lights under the gallery, so the shelves below are never dark.
	for i = 0, 4 do
		Rooms.hanging(room, spot(math.rad(36 + i * 72), h.open + 1.4, h.gallery - 0.4).Position, 1.1, 17, 0.17)
	end
	-- Stars of glass, high in the wood.
	for i = 1, 26 do
		local top = spot(random:NextNumber(0, TAU), random:NextNumber(3, 9), h.high - 0.2).Position
		local low = top - V(0, random:NextNumber(1.2, 5), 0)
		small(rod(room, "Thread", top, low, 0.03, PAGE, Enum.Material.SmoothPlastic))
		local star = small(ball(room, "Bulb", low, 0.2, C(255, 196, 120), Enum.Material.Neon))
		star:SetAttribute("Beat", i % 7)
		CollectionService:AddTag(star, "Twinkle")
	end
	-- Dust in the lamplight.
	local air = small(part(room, "Dust", V(18, 18, 18), CFrame.new(base + V(0, h.low + 11, 0)), PAGE, Enum.Material.SmoothPlastic))
	air.Transparency = 1
	local dust = Instance.new("ParticleEmitter")
	dust.Shape, dust.ShapeStyle = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
	dust.Rate, dust.Lifetime, dust.Speed, dust.SpreadAngle = 7, NumberRange.new(6, 11), NumberRange.new(0.1, 0.4), Vector2.new(180, 180)
	dust.Size, dust.LightEmission = NumberSequence.new(0.07), 0.6
	dust.Color = ColorSequence.new(C(255, 220, 170))
	dust.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.45), NumberSequenceKeypoint.new(0.7, 0.45), NumberSequenceKeypoint.new(1, 1) })
	dust.Parent = air
end

return Heart

--!strict
-- Keeps the game light. Phones start one step down, and any device that stutters steps down by itself, unless its player
-- has set "Graphics Quality" in the Roblox menu: the game then follows that. Level 0 is for phones that can hardly run it at all.
-- What is small and far away is not drawn: nobody can see a cup from 60 studs, but it costs as much as a house.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = game:GetService("Players").LocalPlayer
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Land = require(Shared.Land)
local Heart = require(Shared.TreePlan).Heart
local Hidden = require(script.Parent.Hidden)

export type Level = {
	sway: number, -- pieces of trees moved in one frame
	leaves: number, -- loose leaves in the air at once
	wings: number, -- butterflies
	air: number, -- share of all particles
	reach: { number }, -- how far each size is drawn; see sizeOf
	-- Less than nothing: never drawn. On weak phones every second flower is left out, rather than springing up before your feet.
	bloom: number, bough: number, wood: number, arbor: number, deep: number, tree: number, -- how far every second flower, cloud of leaves and forest tree, and the leaves over the houses are drawn
	more: number, -- how far the spare leaves of a forest tree are drawn
	light: number, words: number, -- how far lamps shine and signs can be read
	shadow: number, -- smallest thing that casts a shadow
	crowd: number, faces: number, -- how many people are drawn whole, and how near they must be
	blur: boolean, -- depth of field and sun rays
}
local LEVELS: { [number]: Level } = {
	[0] = { sway = 24, leaves = 0, wings = 0, air = 0.12, reach = { 24, 70, 100, 120, 160 }, bloom = -100, bough = 28, more = 30, wood = 45, arbor = 55, deep = 90, tree = 290, light = 26, words = 45, shadow = 14, crowd = 3, faces = 26, blur = false },
	{ sway = 60, leaves = 8, wings = 4, air = 0.35, reach = { 36, 110, 160, 230, 360 }, bloom = -100, bough = 60, more = 55, wood = 110, arbor = 90, deep = 150, tree = 400, light = 48, words = 70, shadow = 14, crowd = 6, faces = 45, blur = false },
	{ sway = 110, leaves = 20, wings = 7, air = 0.5, reach = { 50, 150, 210, 300, 460 }, bloom = 130, bough = 110, more = 100, wood = 170, arbor = 140, deep = 220, tree = 1e6, light = 90, words = 100, shadow = 9, crowd = 10, faces = 70, blur = false },
	{ sway = 280, leaves = 70, wings = 14, air = 1, reach = { 110, 190, 320, 520, 1e6 }, bloom = 190, bough = 1e6, more = 260, wood = 1e6, arbor = 270, deep = 1e6, tree = 1e6, light = 1e6, words = 1e6, shadow = 3, crowd = 24, faces = 140, blur = true },
}
local Ease = { Level = 3, Now = LEVELS[3], Indoors = false, Changed = Instance.new("BindableEvent") }

local CELL, FLOOR = 32, 44
-- One size in one cell of space: shown and hidden together.
type Group = { at: Vector3, size: number, room: boolean, on: boolean, low: number, high: number, wide: number, hides: boolean, things: { [Instance]: boolean } }
local groups: { [number]: Group } = {}
local all: { Group } = {} -- the same, in a row
local home: { [Instance]: Group } = {}
local coming: { Instance }, going: { Instance } = {}, {} -- what has to be shown, and what can be hidden when there is time
local seen = Vector3.zero
local bare: { [Instance]: boolean } = {} -- those whose shadow was taken away, to give it back on a higher level
local dim: { [Instance]: number } = {} -- the full rate of every emitter

local LAMP, WORDS, BLOOM, BOUGH, WOOD, ARBOR, BIG, DEEP, TREE, MORE = 6, 7, 8, 9, 10, 11, 12, 13, 14, 15
-- Leaves cost the most by far. From a distance half of them fill the same outline, so the other half is spare.
local function spare(item: BasePart): boolean
	if item.Name ~= "Leaves" or not item.Parent then
		return false
	elseif item:GetAttribute("More") ~= nil then
		return item:GetAttribute("More") == true -- an old tree of the forest (Elder.luau)
	end
	for _, other in (item.Parent :: Instance):GetChildren() do -- a redwood wears two coats of needles: the outer one stays
		if other ~= item and other.Name == "Leaves" and other:IsA("MeshPart") and other.MeshId ~= (item :: any).MeshId then
			return (item :: any).MeshId < other.MeshId
		end
	end
	if item.Parent:GetAttribute("Kind") == "tree" or item.Parent:FindFirstChild("Trunk") then
		return false -- its only crown: without it the tree looks dead
	end
	local p = item.Position
	return (math.floor(p.X * 7.3) + math.floor(p.Y * 5.1) + math.floor(p.Z * 3.7)) % 2 == 0
end
local function inner(item: BasePart): boolean
	local tree = item.Parent
	if not tree or not tree:IsA("Model") or not tree.Parent or (tree.Parent.Name ~= "Woods" and tree.Parent.Name ~= "Grove") or tree:GetAttribute("Kind") ~= "tree" then
		return false
	end
	local p = tree:GetPivot().Position
	return (math.floor(p.X * 1.3) + math.floor(p.Z * 1.7)) % 2 == 0
end
-- The middle of the forest, and of the trees round Santa: from outside, those at the edge stand before it.
local function deep(item: BasePart): boolean
	local tree = item.Parent
	if not tree or not tree.Parent or tree:GetAttribute("Kind") ~= "tree" then
		return false
	end
	local p = (tree :: Model):GetPivot().Position
	return if tree.Parent.Name == "Woods" then Land.wood(p.X, p.Z) > 0.24 else tree.Parent.Name == "Grove" and Land.grove(p.X, p.Z) > 0.85
end
local function sizeOf(item: Instance): number?
	if item:IsA("BasePart") then
		if item.Transparency >= 1 or item:FindFirstAncestor("Portal") then
			return nil -- the old gate is a landmark, and half of one looks broken
		end
		local s = math.max(item.Size.X, item.Size.Y, item.Size.Z)
		if item:GetAttribute("More") then
			return MORE
		end
		if deep(item) and not spare(item) and not inner(item) then
			return DEEP
		end
		if inner(item) and not spare(item) then
			return WOOD
		end
		if (item.Parent :: Instance):GetAttribute("Kind") == "tree" and not spare(item) then
			return TREE -- crown and trunk go together
		end
		if item.Name == "Leaves" and item:FindFirstAncestor("Arbor") and not spare(item) then
			return ARBOR -- the leaves over the houses: from far off the crown hides them
		end
		if item:IsA("MeshPart") and spare(item) then
			return if s < 8 then BLOOM elseif item:FindFirstAncestor("Arbor") and Ease.Level == 3 then ARBOR else BOUGH
		end
		if s >= 9 and item.Name ~= "Leaves" and item:FindFirstAncestor("WorldTree") and not item:FindFirstAncestor("Room") then
			return BIG -- the great tree is seen from everywhere, and never in pieces
		end
		return if s < 1.3 then 1 elseif s < 3.6 then 2 elseif s < 8 then 3 elseif s < 16 then 4 elseif s < 34 then 5 elseif s < 150 and not item:FindFirstAncestor("Far") then BIG else nil
	elseif item:IsA("Light") then
		-- The lamps of the great tree and the lanterns of the course are switched by others.
		local p = item.Parent :: Instance
		return if p:HasTag("TreeLight") or (p.Parent :: Instance):HasTag("Lantern") then nil else LAMP
	elseif item:IsA("SurfaceGui") or item:IsA("BillboardGui") then
		return WORDS
	end
	return nil
end
local high = false -- above the crowns of the forest, where one looks into its middle
local function fullReach(size: number): number
	return if size == LAMP then Ease.Now.light elseif size == WORDS then Ease.Now.words elseif size == BLOOM then Ease.Now.bloom elseif size == BOUGH then Ease.Now.bough elseif size == WOOD then Ease.Now.wood elseif size == ARBOR then Ease.Now.arbor elseif size == BIG then 1e6 elseif size == TREE then Ease.Now.tree elseif size == MORE then Ease.Now.more elseif size == DEEP then Ease.Now.deep * (if high then 2.5 else 1) else Ease.Now.reach[size]
end
local under = false -- on the market square, among the boughs
-- There the boughs stand one behind the other, and the pines round Santa are a dark line far off: fewer of both fill the view.
local NEAR: { [number]: number } = { [BLOOM] = 0.4, [BOUGH] = 0.3, [ARBOR] = 0.85, [WOOD] = 0.5, [DEEP] = 0.5 }
local function reachOf(size: number): number
	local full = fullReach(size)
	return if not under then full elseif size == TREE then math.min(full, 300) else full * (NEAR[size] or 1)
end

local function set(item: Instance, on: boolean)
	if item:IsA("BasePart") then
		item.LocalTransparencyModifier = if on then 0 else 1
	else
		(item :: any).Enabled = on
	end
end

local function add(item: Instance)
	if item:IsA("ParticleEmitter") then
		dim[item] = item.Rate
		item.Rate *= Ease.Now.air
		return
	end
	local size = sizeOf(item)
	local holder = if item:IsA("BasePart") then item else item:FindFirstAncestorWhichIsA("BasePart")
	if not size or not holder then
		return
	end
	if item:IsA("BasePart") and Ease.Now.shadow > 0 and item.CastShadow and math.max(item.Size.X, item.Size.Y, item.Size.Z) < Ease.Now.shadow then
		item.CastShadow, bare[item] = false, true
	end
	local p = holder.Position
	local x, y, z = p.X // CELL, p.Y // FLOOR, p.Z // CELL
	local room = item:FindFirstAncestor("Room")
	local within = room ~= nil and room.Parent ~= nil and room.Parent.Name == "Heart"
	local key = ((((x + 512) * 1024 + z + 512) * 64 + y + 8) * 16 + size) * 2 + (if within then 1 else 0)
	local g = groups[key]
	if not g then
		g = { at = Vector3.new((x + 0.5) * CELL, (y + 0.5) * FLOOR, (z + 0.5) * CELL), size = size, room = within, on = true, low = math.huge, high = -math.huge, wide = 0, hides = false, things = {} }
		groups[key] = g
		table.insert(all, g)
	end
	-- How much room all of them take together, for Hidden.luau.
	local far = holder.Size.Magnitude / 2 + 1.5
	g.low, g.high = math.min(g.low, p.Y - far), math.max(g.high, p.Y + far)
	g.wide = math.max(g.wide, math.abs(p.X - g.at.X) + far, math.abs(p.Z - g.at.Z) + far)
	g.things[item] = true
	home[item] = g
	if not g.on then
		set(item, false)
	end
end
local function remove(item: Instance)
	dim[item], bare[item] = nil, nil
	local g = home[item]
	if g then
		home[item] = nil
		g.things[item] = nil
	end
end

-- The library is shut in by solid wood. From inside, only what lies behind its door can be seen; from outside nothing of
-- it, unless somebody stands at the door.
local TRUNK = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z)
local OUT, DOOR = Vector3.new(math.cos(Heart.angle), 0, math.sin(Heart.angle)), 22
local ROUND = CELL * 0.71 + 6 -- how far a cell reaches from its middle, and a little for walking
local ahead, aside = 0, 0 -- where the eye is, seen from the middle of the trunk toward the door
local function place(eye: Vector3): boolean
	local d = eye - TRUNK
	ahead, aside = d:Dot(OUT), d.X * OUT.Z - d.Z * OUT.X
	return d.Y > Heart.low - 1 and d.Y < Heart.high + 3 and d.X * d.X + d.Z * d.Z < (Heart.r + 2.5) ^ 2
end
-- Whoever stands on the market square has the low boughs over them. On phones the top of the crown above those is left out.
local TOP = TRUNK.Y + 172
local function open(g: Group, eye: Vector3): boolean
	if under and g.low > TOP then
		return false
	end
	if g.room then
		return Ease.Indoors or (ahead > 0 and (eye - TRUNK - OUT * DOOR - Vector3.yAxis * Heart.low).Magnitude < 60)
	elseif not Ease.Indoors or ahead > DOOR - 9 then
		return true
	end
	local d = g.at - TRUNK
	local far = d:Dot(OUT)
	if far + ROUND < DOOR - 8 then
		return false -- behind the wall
	end
	local share = (DOOR - ahead) / math.max(far - ahead, DOOR - ahead)
	return math.abs(aside + (d.X * OUT.Z - d.Z * OUT.X - aside) * share) < 4 + ROUND * share
end

-- Asks some groups whether they can still be seen. Leaving takes a little longer than coming, so nothing flickers.
local turn = 0
local function look(count: number)
	local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
	-- With shadows on, big things stay: a tree behind a hill still throws its shadow over it. Strong computers need none of this.
	high = eye.Y > 48
	local up = eye.Y - TRUNK.Y
	under = Ease.Level < 3 and up > 56 and up < 112 and (eye.X - TRUNK.X) ^ 2 + (eye.Z - TRUNK.Z) ^ 2 < 92 ^ 2
	local cull = Ease.Level < 3 and not Ease.Indoors and workspace:GetAttribute("EaseAll") == nil
	local last = if Ease.Level < 2 then TREE else ARBOR
	if cull then
		Hidden.eye(eye)
	end
	for _ = 1, math.min(count, #all) do
		turn = turn % #all + 1
		local g = all[turn]
		local reach = reachOf(g.size)
		local on = (g.at - eye).Magnitude - CELL * 0.6 < (if g.on then reach + 12 else reach) and open(g, eye)
		if on and cull and g.size ~= LAMP and g.size <= last then -- a lamp shines round corners
			local more = if g.hides then 5 else 0 -- it comes back a little early
			g.hides = Hidden.behind(g.at.X, g.at.Z, g.wide + more, g.low, g.high + more)
			on = not g.hides
		end
		if on ~= g.on then
			g.on = on
			for item in g.things do
				table.insert(if on then coming else going, item)
			end
		end
	end
end

local function settle(level: number)
	level = math.clamp(level, 0, 3)
	Ease.Level, Ease.Now = level, LEVELS[level]
	for item, rate in dim do
		(item :: ParticleEmitter).Rate = rate * Ease.Now.air
	end
	for _, e in Lighting:GetChildren() do
		if e:IsA("DepthOfFieldEffect") or e:IsA("SunRaysEffect") then
			e.Enabled = Ease.Now.blur
		elseif e:IsA("BloomEffect") then
			e.Enabled = level > 0
		end
	end
	workspace.Terrain.WaterReflectance = if level > 0 then 0.55 else 0
	for item in bare do
		local p = item :: BasePart
		if math.max(p.Size.X, p.Size.Y, p.Size.Z) >= Ease.Now.shadow then
			p.CastShadow, bare[item] = true, nil
		end
	end
	if Ease.Now.shadow > 0 then
		for item in home do
			if item:IsA("BasePart") and item.CastShadow and math.max(item.Size.X, item.Size.Y, item.Size.Z) < Ease.Now.shadow then
				item.CastShadow, bare[item] = false, true
			end
		end
	end
	Lighting.GlobalShadows = level > 1
	workspace:SetAttribute("Ease", level)
	Ease.Changed:Fire()
end

function Ease.run()
	local phone = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local own = if phone then 2 else 3 -- the level while the Roblox menu says "Automatic"
	local menu: number? = nil
	local function choose()
		local level = (workspace:GetAttribute("EaseWish") or menu or own) :: number
		if level ~= Ease.Level or not workspace:GetAttribute("Ease") then
			settle(level)
		end
	end
	-- Graphics Quality has ten steps; Automatic counts as zero.
	local native = UserSettings():GetService("UserGameSettings")
	local function read()
		local step = native.SavedQualityLevel.Value
		menu = if step == 0 then nil elseif step <= 2 then 0 elseif step <= 4 then 1 elseif step <= 7 then 2 else 3
		choose()
	end
	read()
	native:GetPropertyChangedSignal("SavedQualityLevel"):Connect(read)
	workspace:GetAttributeChangedSignal("EaseWish"):Connect(choose) -- for trying a level out

	local world = workspace:WaitForChild("World")
	world.DescendantAdded:Connect(add)
	world.DescendantRemoving:Connect(remove)
	task.spawn(function()
		for i, item in world:GetDescendants() do
			if not home[item] and not dim[item] then
				add(item)
			end
			if i % 1500 == 0 then
				task.wait()
			end
		end
	end)

	task.spawn(Hidden.learn)

	local slow, frames, since = 0, 0, os.clock()
	RunService.Heartbeat:Connect(function(delta)
		-- A share of the groups in every frame, all of them four times a second. All at once after a leap or at a door.
		local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
		local inside = place(eye)
		if inside ~= Ease.Indoors or (eye - seen).Magnitude > 40 then
			Ease.Indoors = inside
			look(#all)
		else
			look(math.ceil(#all * math.min(1, delta * 4)))
		end
		seen = eye
		-- What comes near is shown at once; the rest a few hundred at a time, or walking would hitch.
		local left = 1600
		for _, list in { coming, going } do
			while left > 0 and #list > 0 do
				local item = table.remove(list) :: Instance
				local g = home[item]
				if g then
					set(item, g.on)
				end
				left -= if list == coming then 1 else 5
			end
		end
		-- Below 26 pictures a second for 9 seconds, or below 15 for 3: one step down.
		frames += 1
		local now = os.clock()
		if now - since > 3 then
			local fps = frames / (now - since)
			slow = if fps < 15 then slow + 3 elseif fps < 26 then slow + 1 else 0
			frames, since = 0, now
			if slow >= 3 and own > 0 and not menu and not workspace:GetAttribute("EaseWish") and player:GetAttribute("Known") then
				slow = 0
				own -= 1
				choose()
			end
		end
	end)
end

-- Does something with every tagged thing, now and whenever it arrives. With streaming most of the land comes later.
function Ease.each(tag: string, come: (any) -> (), go: ((any) -> ())?)
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
		task.defer(function()
			if item:IsDescendantOf(workspace) then
				come(item)
			end
		end)
	end)
	if go then
		CollectionService:GetInstanceRemovedSignal(tag):Connect(go)
	end
	for _, item in CollectionService:GetTagged(tag) do
		come(item)
	end
end

return Ease

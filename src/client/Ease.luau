--!strict
-- Keeps the game light. Phones start one step down, and any device that stutters steps down by itself.
-- What is small and far away is not drawn: nobody can see a cup from 60 studs, but it costs as much as a house.
local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

export type Level = {
	tufts: number, -- tufts of grass across
	sway: number, -- pieces of trees moved in one frame
	leaves: number, -- loose leaves in the air at once
	wings: number, -- butterflies
	air: number, -- share of all particles
	reach: { number }, -- how far each size is drawn; see sizeOf
	bloom: number, bough: number, wood: number, -- how far every second flower, cloud of leaves and forest tree is drawn
	light: number, words: number, -- how far lamps shine and signs can be read
	shadow: number, -- smallest thing that casts a shadow
	blur: boolean, -- depth of field and sun rays
}
local LEVELS: { Level } = {
	{ tufts = 13, sway = 60, leaves = 8, wings = 4, air = 0.35, reach = { 36, 95, 150, 230, 360 }, bloom = 30, bough = 60, wood = 110, light = 48, words = 70, shadow = 14, blur = false },
	{ tufts = 21, sway = 130, leaves = 20, wings = 7, air = 0.5, reach = { 50, 150, 210, 300, 460 }, bloom = 55, bough = 110, wood = 170, light = 90, words = 100, shadow = 7, blur = false },
	{ tufts = 35, sway = 420, leaves = 70, wings = 14, air = 1, reach = { 110, 190, 320, 520, 1e6 }, bloom = 190, bough = 1e6, wood = 1e6, light = 1e6, words = 1e6, shadow = 0, blur = true },
}
local Ease = { Level = 3, Now = LEVELS[3], Changed = Instance.new("BindableEvent") }

local CELL, FLOOR = 32, 44
-- One size in one cell of space: shown and hidden together.
type Group = { at: Vector3, size: number, on: boolean, things: { [Instance]: boolean } }
local groups: { [number]: Group } = {}
local home: { [Instance]: Group } = {}
local coming: { Instance }, going: { Instance } = {}, {} -- what has to be shown, and what can be hidden when there is time
local seen = Vector3.zero
local dim: { [Instance]: number } = {} -- the full rate of every emitter

local LAMP, WORDS, BLOOM, BOUGH, WOOD = 6, 7, 8, 9, 10
-- Leaves cost the most by far. From a distance half of them fill the same outline, so the other half is spare.
local function spare(item: BasePart): boolean
	if item.Name ~= "Leaves" or not item.Parent then
		return false
	end
	for _, other in (item.Parent :: Instance):GetChildren() do -- a redwood wears two coats of needles: the outer one stays
		if other ~= item and other.Name == "Leaves" and other:IsA("MeshPart") and other.MeshId ~= (item :: any).MeshId then
			return (item :: any).MeshId < other.MeshId
		end
	end
	local p = item.Position
	return (math.floor(p.X * 7.3) + math.floor(p.Y * 5.1) + math.floor(p.Z * 3.7)) % 2 == 0
end
local FOREST = { Redwood = true, Maple = true }
local function inner(item: BasePart): boolean
	local tree = item.Parent
	if not tree or not tree:IsA("Model") or not FOREST[tree.Name] then
		return false
	end
	local p = tree:GetPivot().Position
	return (math.floor(p.X * 1.3) + math.floor(p.Z * 1.7)) % 2 == 0
end
local function sizeOf(item: Instance): number?
	if item:IsA("BasePart") then
		if item.Transparency >= 1 or item:FindFirstAncestor("Portal") then
			return nil -- the old gate is a landmark, and half of one looks broken
		end
		local s = math.max(item.Size.X, item.Size.Y, item.Size.Z)
		if item:IsA("MeshPart") and inner(item) and not spare(item) then
			return WOOD
		end
		if item:IsA("MeshPart") and spare(item) then
			return if s < 8 then BLOOM else BOUGH
		end
		return if s < 1.3 then 1 elseif s < 3.6 then 2 elseif s < 8 then 3 elseif s < 16 then 4 elseif s < 34 then 5 else nil
	elseif item:IsA("Light") then
		-- The lamps of the great tree and the lanterns of the course are switched by others.
		local p = item.Parent :: Instance
		return if p:HasTag("TreeLight") or (p.Parent :: Instance):HasTag("Lantern") then nil else LAMP
	elseif item:IsA("SurfaceGui") or item:IsA("BillboardGui") then
		return WORDS
	end
	return nil
end
local function reachOf(size: number): number
	return if size == LAMP then Ease.Now.light elseif size == WORDS then Ease.Now.words elseif size == BLOOM then Ease.Now.bloom elseif size == BOUGH then Ease.Now.bough elseif size == WOOD then Ease.Now.wood else Ease.Now.reach[size]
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
		item.CastShadow = false
	end
	local p = holder.Position
	local x, y, z = p.X // CELL, p.Y // FLOOR, p.Z // CELL
	local key = (((x + 512) * 1024 + z + 512) * 64 + y + 8) * 16 + size
	local g = groups[key]
	if not g then
		g = { at = Vector3.new((x + 0.5) * CELL, (y + 0.5) * FLOOR, (z + 0.5) * CELL), size = size, on = true, things = {} }
		groups[key] = g
	end
	g.things[item] = true
	home[item] = g
	if not g.on then
		set(item, false)
	end
end
local function remove(item: Instance)
	dim[item] = nil
	local g = home[item]
	if g then
		home[item] = nil
		g.things[item] = nil
	end
end

-- Asks every group whether it is still near enough. Leaving takes a little longer than coming, so nothing flickers.
local function look()
	local eye = (workspace.CurrentCamera :: Camera).CFrame.Position
	seen = eye
	for _, g in groups do
		local d = (g.at - eye).Magnitude - CELL * 0.6
		local reach = reachOf(g.size)
		local on = d < (if g.on then reach + 12 else reach)
		if on ~= g.on then
			g.on = on
			for item in g.things do
				table.insert(if on then coming else going, item)
			end
		end
	end
end

local function settle(level: number)
	Ease.Level, Ease.Now = level, LEVELS[level]
	for item, rate in dim do
		(item :: ParticleEmitter).Rate = rate * Ease.Now.air
	end
	for _, e in Lighting:GetChildren() do
		if e:IsA("DepthOfFieldEffect") or e:IsA("SunRaysEffect") then
			e.Enabled = Ease.Now.blur
		end
	end
	if Ease.Now.shadow > 0 then
		for item in home do
			if item:IsA("BasePart") and item.CastShadow and math.max(item.Size.X, item.Size.Y, item.Size.Z) < Ease.Now.shadow then
				item.CastShadow = false
			end
		end
	end
	Lighting.GlobalShadows = level > 1
	workspace:SetAttribute("Ease", level)
	Ease.Changed:Fire()
end

function Ease.run()
	local phone = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	settle((workspace:GetAttribute("EaseWish") or (if phone then 2 else 3)) :: number)
	workspace:GetAttributeChangedSignal("EaseWish"):Connect(function() -- for trying a level out
		settle(workspace:GetAttribute("EaseWish") :: number)
	end)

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

	local waited, slow, frames, since = 0, 0, 0, os.clock()
	RunService.Heartbeat:Connect(function(delta)
		waited += delta
		if waited > 0.25 or ((workspace.CurrentCamera :: Camera).CFrame.Position - seen).Magnitude > 24 then -- walking, or carried somewhere
			waited = 0
			look()
		end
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
		-- Below 26 pictures a second for 9 seconds: one step down.
		frames += 1
		local now = os.clock()
		if now - since > 3 then
			slow = if frames / (now - since) < 26 then slow + 1 else 0
			frames, since = 0, now
			if slow >= 3 and Ease.Level > 1 and not workspace:GetAttribute("EaseWish") and workspace:GetAttribute("Ready") then
				slow = 0
				settle(Ease.Level - 1)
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

--!strict
--!native
-- Grass and trees with weight. Everything here is a spring: the wind leans on it, people push it, and it swings back.
-- Runs on each player's own machine, only round the camera, so it costs the server nothing.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Land = require(ReplicatedStorage:WaitForChild("Shared").Land)

local Crowd = require(script.Parent.Crowd)
local Ease = require(script.Parent.Ease)
local GuiService = game:GetService("GuiService")

local Nature = {}

local WIND = Vector3.new(-0.874, 0, 0.486) -- the same way as workspace.GlobalWind
local noise = math.noise

-- Gusts are waves that travel over the land, so the grass bends first here and then there.
local function gust(x: number, z: number, now: number): number
	local along = x * WIND.X + z * WIND.Z
	local across = z * WIND.X - x * WIND.Z
	return 0.42 + noise(along / 46 - now * 0.34, across / 70, 4.2) * 0.95 + noise(along / 11 - now * 0.95, across / 13, 8.8) * 0.28
end

-- ── Who pushes ──────────────────────────────────────────────────────────────
-- Only the nearest few: twenty people in the same grass flatten it no more than eight do.
type Body = { x: number, y: number, z: number, vx: number, vz: number, wide: number, d: number }
local bodies: { Body } = {}
local MOST_BODIES = 8
local function gather(focus: Vector3)
	table.clear(bodies)
	for _, p in Crowd.List do
		local d = (p.at - focus).Magnitude
		if d < 60 then
			table.insert(bodies, { x = p.at.X, y = p.feet, z = p.at.Z, vx = p.v.X, vz = p.v.Z, wide = 2.9, d = d })
		end
	end
	if #bodies > MOST_BODIES then
		table.sort(bodies, function(a: Body, b: Body)
			return a.d < b.d
		end)
		for i = #bodies, MOST_BODIES + 1, -1 do
			bodies[i] = nil
		end
	end
end

-- ── Leaves that come loose ──────────────────────────────────────────────────
type Loose = { part: Part, at: Vector3, v: Vector3, turn: number, spin: number, floor: number, life: number }
local loose: { Loose } = {}
local spare: { Part } = {}
local function shed(at: Vector3, color: Color3, floor: number, amount: number, wide: number)
	for _ = 1, amount do
		if #loose > Ease.Now.leaves then
			return
		end
		local p = table.remove(spare)
		if not p then
			p = Instance.new("Part")
			p.Name = "FallingLeaf"
			p.Size = Vector3.new(0.42, 0.04, 0.26)
			p.Material = Enum.Material.Grass
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		end
		local part = p :: Part
		part.Color = color:Lerp(Color3.fromRGB(190, 120, 60), math.random() * 0.5)
		part.Transparency = 0
		part.Parent = workspace
		local r = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * wide
		table.insert(loose, { part = part, at = at + r, v = r.Unit * 2, turn = math.random() * 6, spin = (math.random() - 0.5) * 5, floor = floor, life = 0 })
	end
end

-- Gravity pulls a leaf down, the air holds its flat side, and that makes it slide from side to side.
local function fall(dt: number, now: number)
	for i = #loose, 1, -1 do
		local l = loose[i]
		l.life += dt
		local swing = math.sin(l.life * 2.6 + l.turn)
		if l.at.Y > l.floor + 0.1 then
			local blow = WIND * gust(l.at.X, l.at.Z, now) * 5 + Vector3.new(math.cos(l.turn), 0, math.sin(l.turn)) * swing * 4
			l.v += (Vector3.new(blow.X, -3.4 - math.abs(swing) * 1.6, blow.Z) - l.v) * math.min(1, dt * 2.4)
			l.at += l.v * dt
			l.part.CFrame = CFrame.new(l.at) * CFrame.Angles(swing * 0.8, l.turn + l.life * l.spin, math.cos(l.life * 2.6 + l.turn) * 0.7)
		elseif l.life < 100 then
			l.life = 100 -- on the ground now
		end
		if l.life >= 100 then
			l.part.Transparency = math.clamp((l.life - 104) / 2, 0, 1)
			if l.life > 106 then
				l.part.Parent = nil
				table.insert(spare, l.part)
				loose[i] = loose[#loose]
				loose[#loose] = nil
			end
		end
	end
end

-- ── Trees ───────────────────────────────────────────────────────────────────
type Piece = { part: BasePart, from: CFrame, beat: number }
type Tree = {
	model: Model, x: number, y: number, z: number, tall: number, bush: boolean, hang: boolean, wide: number, give: number,
	pieces: { Piece }?, color: Color3,
	lx: number, lz: number, vx: number, vz: number, -- how far it leans, and how fast that changes
	stiff: number, drag: number, hit: number, last: number, seen: number, wait: number,
}
local CELL = 64
local grid: { [number]: { Tree } } = {}
local known: { [Instance]: Tree } = {}
local function key(x: number, z: number): number
	return (x // CELL) * 4096 + z // CELL
end

local function add(item: Instance)
	local model = item :: Model
	local p = model:GetPivot().Position
	local tall = (model:GetAttribute("Tall") or 30) :: number
	local kind = model:GetAttribute("Kind")
	local bush = kind == "bush"
	local hang = kind == "hang" -- a lamp on a cord: a pendulum
	bush = bush or hang
	-- Tall trees swing slowly, bushes quickly.
	local beat = if hang then math.sqrt(34 / tall) elseif bush then 9 else 2.2 * math.sqrt(34 / tall)
	local tree: Tree = {
		model = model, x = p.X, y = p.Y, z = p.Z, tall = tall, bush = bush, hang = hang, wide = (model:GetAttribute("Trunk") or 0) :: number, give = math.min(1, 34 / tall),
		pieces = nil, color = (model:GetAttribute("Leaf") or Color3.fromRGB(98, 112, 54)) :: Color3,
		lx = 0, lz = 0, vx = 0, vz = 0, stiff = beat * beat, drag = beat * (if hang then 0.16 elseif bush then 0.45 else 0.3), hit = 0, last = 0, seen = 0, wait = 0,
	}
	local k = key(p.X, p.Z)
	grid[k] = grid[k] or {}
	table.insert(grid[k], tree)
	known[model] = tree
end

local function remove(item: Instance)
	local tree = known[item]
	if tree then
		known[item] = nil
		local list = grid[key(tree.x, tree.z)]
		local i = table.find(list, tree)
		if i then
			table.remove(list, i)
		end
	end
end

local function open(tree: Tree): { Piece }
	local pieces: { Piece } = {}
	local base = CFrame.new(tree.x, tree.y, tree.z):Inverse()
	for _, item in tree.model:GetChildren() do
		if item:IsA("BasePart") and not item.CanCollide then -- the post people bump into stays where it is
			table.insert(pieces, { part = item, from = base * item.CFrame, beat = if item.Name == "Leaves" then math.random() * 6 + 0.1 else 0 })
		end
	end
	tree.pieces = pieces
	return pieces
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}
local MOST = 420 -- pieces moved in one frame, set again every frame
local FAR, OUTSIDE, LIBRARY = 190, 190, 26

local function swing(tree: Tree, dt: number, now: number)
	local wind = gust(tree.x, tree.z, now) * (if tree.bush then 0.12 else 0.085 * tree.give)
	local tx, tz = WIND.X * wind, WIND.Z * wind
	for _, b in bodies do
		local dx, dz = tree.x - b.x, tree.z - b.z
		local d = math.sqrt(dx * dx + dz * dz)
		if tree.bush then
			-- You wade through a bush and it gives way.
			local reach = 3.4 + tree.tall * 0.25
			if d < reach and math.abs(b.y - tree.y) < 5 then
				local push = (1 - d / reach) * 0.9 / math.max(d, 0.3)
				tx += dx * push
				tz += dz * push
			end
		elseif tree.wide > 0 and d < tree.wide + 2.6 and now - tree.hit > 0.7 and math.abs(b.y - tree.y) < 12 then
			local speed = (b.vx * dx + b.vz * dz) / math.max(d, 0.3)
			if speed > 7 then
				-- Running into a trunk shakes the whole tree and loosens some leaves.
				tree.hit = now
				tree.vx += dx / math.max(d, 0.3) * speed * 0.028 * tree.give
				tree.vz += dz / math.max(d, 0.3) * speed * 0.028 * tree.give
				shed(Vector3.new(tree.x, tree.y + math.min(30, tree.tall * 0.55), tree.z), tree.color, tree.y, 9, math.min(26, tree.tall * 0.45))
			end
		end
	end
	local left = math.min(dt, 0.25)
	while left > 0 do
		local h = math.min(left, 1 / 40)
		left -= h
		tree.vx += ((tx - tree.lx) * tree.stiff - tree.vx * tree.drag) * h
		tree.vz += ((tz - tree.lz) * tree.stiff - tree.vz * tree.drag) * h
		tree.lx += tree.vx * h
		tree.lz += tree.vz * h
	end
end

local function pose(tree: Tree, now: number)
	-- It turns about its own foot, so trunk and leaves never come apart.
	local much = if tree.hang then -1 elseif tree.bush then 1 else 0.55 -- what hangs swings from its top
	local rx, rz = tree.lz * much, -tree.lx * much
	local foot = CFrame.new(tree.x, tree.y, tree.z)
	-- Leaves tremble more when the tree itself is moving.
	local tremble = (if tree.bush then 0.022 else 0.006) + math.min(0.03, (math.abs(tree.vx) + math.abs(tree.vz)) * 0.12)
	for _, p in tree.pieces or open(tree) do
		local n = #parts + 1
		parts[n] = p.part
		if p.beat > 0 then
			frames[n] = foot * CFrame.Angles(rx + math.sin(now * 2.3 + p.beat) * tremble, math.sin(now * 1.7 + p.beat) * tremble, rz + math.sin(now * 2.9 + p.beat * 1.7) * tremble) * p.from
		else
			frames[n] = foot * CFrame.Angles(rx, 0, rz) * p.from
		end
	end
end

-- Thousands of flowers and boughs stand within sight. Looking through all of them is the dear part, so it happens ten times
-- a second: those beside you ("close") may move in every frame, the others wait in a row and are served in turn.
local close: { Tree }, near: { Tree } = {}, {}
local served, looked, first = 1, -1, 0
local function survey(eye: Vector3, ahead: Vector3, now: number)
	looked, served = now, 1
	table.clear(close)
	table.clear(near)
	for i = (eye.X - FAR) // CELL, (eye.X + FAR) // CELL do
		for k = (eye.Z - FAR) // CELL, (eye.Z + FAR) // CELL do
			local list = grid[i * 4096 + k]
			if not list then
				continue
			end
			for _, tree in list do
				local dx, dz = tree.x - eye.X, tree.z - eye.Z
				local flat = dx * dx + dz * dz
				if flat > FAR * FAR then
					continue
				end
				local dy = math.max(0, math.abs(tree.y - eye.Y) - tree.tall)
				local d = math.sqrt(flat + dy * dy)
				if d < FAR and (d < 26 or dx * ahead.X + dz * ahead.Z > d * 0.35) then
					-- Whoever is close, or has waited longest, goes first.
					tree.wait = 0.012 + d * d * 0.000012
					if d < 34 then
						table.insert(close, tree)
					else
						tree.seen = (now - tree.last) / tree.wait
						if tree.seen > 1 then
							table.insert(near, tree)
						end
					end
				end
			end
		end
	end
	table.sort(near, function(a: Tree, b: Tree)
		return a.seen > b.seen
	end)
end

local function trees(camera: CFrame, now: number)
	if now - looked > 0.1 or now < looked then
		survey(camera.Position, camera.LookVector, now)
	end
	local start = #parts
	local half = start + (MOST - start) * 0.6 -- a meadow of flowers at your feet must not hold up the trees
	local count = #close
	for i = 1, count do
		if #parts >= half then
			first += i - 1 -- the next frame goes on from here
			break
		end
		local tree = close[(first + i - 1) % count + 1]
		if now - tree.last > tree.wait then
			swing(tree, now - tree.last, now)
			tree.last = now
			pose(tree, now)
		end
	end
	while served <= #near and #parts < MOST do
		local tree = near[served]
		served += 1
		if known[tree.model] then
			swing(tree, now - tree.last, now)
			tree.last = now
			pose(tree, now)
		end
	end
end

-- ── Grass ───────────────────────────────────────────────────────────────────
-- A carpet of tufts follows you. Each one always grows in the same spot, so walking back finds it again.
type Tuft = { part: BasePart, middle: Vector3, i: number, k: number, x: number, y: number, z: number, turn: CFrame, oat: boolean, there: boolean, fresh: boolean, lx: number, lz: number, vx: number, vz: number }
local STEP = 1.6
local SPAN = 35 -- tufts across, set by Ease.luau
local tufts: { Tuft } = {}

local function dice(i: number, k: number, n: number): number
	local s = math.sin(i * 127.1 + k * 311.7 + n * 74.7) * 43758.5453
	return s - math.floor(s)
end

local BARE = { { Land.Mirror.x, Land.Mirror.z, Land.Mirror.r + 5 }, { Land.Fire.x, Land.Fire.z, 17 }, { Land.Gate.x, Land.Gate.z, 9 }, { Land.Tree.x, Land.Tree.z, 40 }, { Land.Rotunda.x, Land.Rotunda.z, Land.Rotunda.r }, { Land.Workshop.x, Land.Workshop.z, 22 }, { Land.Glade.x, Land.Glade.z, 9 } }
for _, n in Land.Nooks do
	table.insert(BARE, { n.x, n.z, n.bare })
end
local function root(t: Tuft)
	local x, z = (t.i + dice(t.i, t.k, 1)) * STEP, (t.k + dice(t.i, t.k, 2)) * STEP
	local h = Land.height(x, z)
	t.x, t.y, t.z = x, h - 0.12, z
	t.lx, t.lz, t.vx, t.vz = 0, 0, 0, 0
	t.fresh = true
	t.there = math.abs(x) < 640 and h > 3 and Land.pathDistance(x, z) > 5.5 and dice(t.i, t.k, 3) < 0.9
	if x < 20 and z < -30 and t.there then -- the hill and its water
		local _, bank = Land.water(x, z)
		t.there = bank > 1.2 and Land.trail(x, z) > 3.6 and Land.steep(x, z) < 1.2
	end
	if Land.play(x, z) < 1 or (x - Land.Spawn.x) ^ 2 + (z - Land.Spawn.z) ^ 2 < 12.5 ^ 2 then
		t.there = false
	end
	-- The sleigh's lane is trodden flat.
	if math.abs(z - Land.Station.z) < 13 and math.abs(x - Land.Station.x) < 78 then
		t.there = false
	end
	-- Round the sleigh the grass is mown. It grows back in a soft edge under the ring of lights.
	local far = math.sqrt((x - Land.Station.x) ^ 2 + (z - Land.Station.z) ^ 2)
	if far < 78 and dice(t.i, t.k, 6) > (far - 64) / 14 then
		t.there = false
	end
	for _, b in BARE do
		if (x - b[1]) ^ 2 + (z - b[2]) ^ 2 < b[3] ^ 2 then
			t.there = false
		end
	end
	t.turn = CFrame.Angles(0, dice(t.i, t.k, 4) * 6.283, 0)
	local shade = dice(t.i, t.k, 5)
	t.part.Color = if t.oat then Color3.fromRGB(150, 126, 74):Lerp(Color3.fromRGB(204, 180, 112), shade) else Color3.fromRGB(64, 86, 42):Lerp(Color3.fromRGB(122, 122, 56), shade * shade)
end

local function sow()
	SPAN = Ease.Now.tufts
	table.clear(tufts)
	local before = workspace:FindFirstChild("Grass")
	if before then
		before:Destroy()
	end
	local folder = Instance.new("Folder")
	folder.Name = "Grass"
	folder.Parent = workspace
	local kinds = ReplicatedStorage:WaitForChild("Tufts"):GetChildren()
	local oats = ReplicatedStorage:WaitForChild("Oats"):GetChildren()
	for n = 0, SPAN * SPAN - 1 do
		local oat = (n * 5 + n // SPAN * 3) % 11 == 0
		local kind = (if oat then oats[n % #oats + 1] else kinds[n * 7 % #kinds + 1]) :: BasePart
		local part = kind:Clone()
		part.CFrame = CFrame.new(0, -400, 0)
		part.Parent = folder
		table.insert(tufts, {
			part = part, middle = kind:GetAttribute("Middle") :: Vector3, i = math.huge, k = math.huge, x = 0, y = -400, z = 0,
			turn = CFrame.identity, oat = oat, there = false, fresh = false, lx = 0, lz = 0, vx = 0, vz = 0,
		})
	end
end

local frame = 0
local function grass(focus: Vector3, ahead: Vector3, dt: number, now: number)
	frame = (frame + 1) % 4
	local half = SPAN // 2
	local edge = half * STEP
	-- A small carpet lies where you look: grass behind your back is not worth its price.
	local shift = if Ease.Level < 3 then edge * 0.55 else 0
	local flat = math.max(0.2, math.sqrt(ahead.X * ahead.X + ahead.Z * ahead.Z))
	local mx, mz = focus.X + ahead.X / flat * shift, focus.Z + ahead.Z / flat * shift
	local ci, ck = mx // STEP, mz // STEP
	local sown = 0 -- new ones in this frame, or a quick turn would hitch
	local once = math.min(dt, 1 / 30)
	for n, t in tufts do
		-- Cells wrap round, so only the row that falls behind is planted again in front.
		local a, b = (n - 1) % SPAN, (n - 1) // SPAN
		local i = ci - half + (a - (ci - half)) % SPAN
		local k = ck - half + (b - (ck - half)) % SPAN
		if (i ~= t.i or k ~= t.k) and (sown < 90 or t.i == math.huge) then
			sown += 1
			t.i, t.k = i, k
			root(t)
			if not t.there then
				table.insert(parts, t.part)
				table.insert(frames, CFrame.new(0, -400, 0))
			end
		end
		-- Tufts further off move every second frame, and those behind you not at all.
		local ox, oz = t.x - focus.X, t.z - focus.Z
		local d = ox * ox + oz * oz
		if t.there and (t.fresh or d < 90 or (if d < 260 then n % 2 == frame % 2 else n % 4 == frame) and ox * ahead.X + oz * ahead.Z > -9) then
			local lean = gust(t.x, t.z, now) * 0.42
			local tx, tz = WIND.X * lean, WIND.Z * lean
			local stiff = 46
			t.fresh = false
			local h = if d < 90 then once elseif d < 260 then math.min(once * 2, 1 / 30) else math.min(once * 4, 1 / 24)
			for _, o in bodies do
				local dx, dz = t.x - o.x, t.z - o.z
				local d2 = dx * dx + dz * dz
				if d2 < o.wide * o.wide and o.y - t.y < 2.2 then
					local apart = math.sqrt(d2)
					local push = (1 - apart / o.wide) * 2 + 0.25
					-- Away from the feet, and along with the way they go.
					tx += dx / math.max(apart, 0.2) * push + o.vx * 0.018
					tz += dz / math.max(apart, 0.2) * push + o.vz * 0.018
					stiff = 190
				end
			end
			t.vx += ((tx - t.lx) * stiff - t.vx * 4.4) * h
			t.vz += ((tz - t.lz) * stiff - t.vz * 4.4) * h
			t.lx += t.vx * h
			t.lz += t.vz * h
			local size = math.sqrt(t.lx * t.lx + t.lz * t.lz)
			if size > 1.25 then
				t.lx, t.lz = t.lx / size * 1.25, t.lz / size * 1.25
				size = 1.25
			end
			-- Toward the border the tufts sit deeper, so none of them pops up.
			local far = math.max(math.abs(t.x - mx), math.abs(t.z - mz)) / edge
			local sink = math.max(0, far - 0.62) / 0.38 * 3.2
			local bent = if size > 1e-3 then CFrame.fromAxisAngle(Vector3.new(t.lz / size, 0, -t.lx / size), size) else CFrame.identity
			table.insert(parts, t.part)
			table.insert(frames, CFrame.new(t.x, t.y - sink, t.z) * bent * t.turn * CFrame.new(t.middle))
		end
	end
end

function Nature.run()
	for _, item in CollectionService:GetTagged("Sway") do
		add(item)
	end
	CollectionService:GetInstanceAddedSignal("Sway"):Connect(function(item)
		task.defer(add, item)
	end)
	CollectionService:GetInstanceRemovedSignal("Sway"):Connect(remove)
	sow()
	Ease.Changed.Event:Connect(function()
		if SPAN ~= Ease.Now.tufts then
			sow()
		end
	end)

	local still = GuiService.ReducedMotionEnabled -- "Reduce motion" in the Roblox menu
	GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
		still = GuiService.ReducedMotionEnabled
	end)
	local nextLeaf = 0
	local lying = true -- whether the carpet of grass is out
	local room = 1 -- share of the trees that may move in one frame; less of them when the device is late
	RunService.PreRender:Connect(function(dt)
		debug.profilebegin("Nature")
		local begun = os.clock()
		local camera = workspace.CurrentCamera.CFrame
		-- The carpet lies round your own feet, or in front of the camera when that is somewhere else.
		local me = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local focus = if me and (me.Position - camera.Position).Magnitude < 60 then me.Position else camera.Position + camera.LookVector * 12
		local now = workspace:GetServerTimeNow() % 7200 -- the same gust reaches everybody
		table.clear(parts)
		table.clear(frames)
		gather(focus)
		FAR = if Ease.Indoors then LIBRARY else OUTSIDE -- in there only the lanterns swing
		if math.abs(focus.X) < 1800 and focus.Y - Land.height(focus.X, focus.Z) < 42 then
			lying = true
			grass(focus, camera.LookVector, dt, now)
		elseif lying then -- up on the square nobody is near the grass
			lying = false
			for _, t in tufts do
				t.i, t.k, t.there = math.huge, math.huge, false
				table.insert(parts, t.part)
				table.insert(frames, CFrame.new(0, -400, 0))
			end
		end
		local count = #parts
		room = if dt > 1 / 48 then math.max(0.3, room - 0.03) else math.min(1, room + 0.004)
		MOST = (if still then 0 else Ease.Now.sway * room) + count
		trees(camera, now)
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)

		-- Now and then the wind takes a leaf by itself.
		if not still and not Ease.Indoors and now > nextLeaf or nextLeaf - now > 60 then
			nextLeaf = now + 0.3 + math.random() * 0.6
			local tree = near[math.random(1, math.max(1, #near))]
			if tree and not tree.bush and tree.pieces then
				shed(Vector3.new(tree.x, tree.y + math.min(34, tree.tall * 0.6), tree.z), tree.color, Land.height(tree.x, tree.z), 1, 14)
			end
		end
		fall(dt, now)
		workspace:SetAttribute("NatureMs", (os.clock() - begun) * 1000)
		debug.profileend()
	end)
end

return Nature

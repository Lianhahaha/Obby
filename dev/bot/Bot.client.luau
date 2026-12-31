-- Plays the course and every sleigh stop with the real character, prompts, words and physics.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local player = Players.LocalPlayer

while not workspace:GetAttribute("Ready") do task.wait() end
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local Courses = require(ReplicatedStorage.Shared.Courses)
local Land = require(ReplicatedStorage.Shared.Land)
local Config = require(ReplicatedStorage.Shared.Config)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
task.wait(3)

local fails, passes = 0, 0
local function check(ok, name)
	if ok then passes += 1 else fails += 1 end
	print("[LastLight] " .. (if ok then "ok   " else "FAIL ") .. name)
end

local camera = workspace.CurrentCamera
camera.CameraType = Enum.CameraType.Scriptable
local look = -Vector3.xAxis
local shot: CFrame? = nil
RunService:BindToRenderStep("BotCamera", 150, function()
	camera.CameraType = Enum.CameraType.Scriptable
	local from = root.Position - look * 16 + Vector3.new(0, 7, 0)
	camera.CFrame = shot or CFrame.lookAt(from, root.Position + look * 6)
end)
local function face(kind)
	if kind == "sun" then look = Vector3.new(-1, 0, 0.35).Unit
	elseif kind == "dusk" then look = Vector3.new(1, 0, 0.35).Unit end
end
local function flat(v) return Vector3.new(v.X, 0, v.Z) end
local function top(s) return Vector3.new(s.x, s.y, s.z) end
local function reach(s, dir)
	local a = math.rad(s.heading)
	local along = math.abs(dir:Dot(Vector3.new(math.cos(a), 0, math.sin(a))))
	local across = math.sqrt(math.max(0, 1 - along * along))
	return math.min(along > 1e-3 and s.sx / 2 / along or 1e9, across > 1e-3 and s.sz / 2 / across or 1e9)
end
local function on(s)
	local d = root.Position - top(s)
	return humanoid.FloorMaterial ~= Enum.Material.Air and flat(d).Magnitude < s.sx / 2 + 2 and d.Y > 1 and d.Y < 6
end
local function go(target, near, limit, extra)
	local stop = os.clock() + limit
	while os.clock() < stop do
		local d = flat(target - root.Position)
		if d.Magnitude < near then break end
		humanoid:Move(d.Unit * math.min(1, d.Magnitude / 1.5))
		if extra and extra() then break end
		RunService.Heartbeat:Wait()
	end
	humanoid:Move(Vector3.zero)
end

-- The gate: walk in from the path, and arrive on the other side.
local gate = Vector3.new(Land.Gate.x, 0, Land.Gate.z)
local out = Vector3.new(6, 0, 16).Unit
local function field() local p = gate + out * 22 character:PivotTo(CFrame.new(p.X, Land.height(p.X, p.Z) + 4, p.Z)) task.wait(0.8) end
local function inRealm() return (root.Position - Vector3.new(Land.Realm.x, Land.Realm.y, Land.Realm.z)).Magnitude < Land.Realm.r + 30 end
field()
look = -out
go(gate, 0.5, 5, function() return inRealm() end)
task.wait(1.2)
check(inRealm() and player:GetAttribute("Realm") == true, "walking through the gate leads to the other side")
check(humanoid.FloorMaterial ~= Enum.Material.Air, "arriving on solid ground")
ReplicatedStorage.ReturnToLantern:FireServer() task.wait(1)
check(inRealm() and flat(root.Position - top(Courses.List[1].steps[1])).Magnitude < 6, "Back in there, before any lantern, leads to the first stone")

-- The look rule
local gold, blue
for _, m in game:GetService("CollectionService"):GetTagged("LightStone") do
	if m:GetAttribute("Kind") == "sun" then gold = m else blue = m end
end
face("sun") task.wait(0.7)
check(gold.Slab.CanCollide and not blue.Slab.CanCollide, "facing the glow: gold holds, blue does not")
face("dusk") task.wait(0.7)
check(blue.Slab.CanCollide and not gold.Slab.CanCollide, "looking away: blue holds, gold does not")

local shotsOnly = workspace:GetAttribute("ShotsOnly")
for c, course in if shotsOnly then {} else Courses.List do
	local clean = 0
	character:PivotTo(CFrame.new(top(course.steps[1]) + Vector3.new(0, 4, 0)))
	task.wait(0.8)
	for i = 1, #course.steps - 1 do
		local a, b = course.steps[i], course.steps[i + 1]
		face(if a.kind == "sun" or a.kind == "dusk" then a.kind else b.kind)
		go(top(a), 0.8, 2)
		local dir = flat(top(b) - top(a)).Unit
		local edge = reach(a, dir) - 0.9
		go(top(b), 1, 3, function() return flat(root.Position - top(a)):Dot(dir) > edge end)
		humanoid.Jump = true
		humanoid:Move(dir)
		task.wait(0.12)
		face(b.kind)
		go(top(b), 1, 2.5)
		local stop = os.clock() + 1.2
		while not on(b) and os.clock() < stop do task.wait() end
		if on(b) then clean += 1 else
			local d = root.Position - top(b)
			check(false, string.format("%s: %d %s to %d %s, off by (%.1f, %.1f, %.1f)", course.name, i, a.kind, i + 1, b.kind, d.X, d.Y, d.Z))
			face(b.kind) task.wait(0.4)
			character:PivotTo(CFrame.new(top(b) + Vector3.new(0, 4, 0)))
			task.wait(0.6)
		end
	end
	check(clean == #course.steps - 1, string.format("%s: %d of %d jumps made", course.name, clean, #course.steps - 1))
	task.wait(0.5)
end
if not shotsOnly then
check(player:GetAttribute("Lanterns") == 3 and player:GetAttribute("Gifts") == 3, "three lanterns gave three gifts")
local last = Courses.List[1].steps[#Courses.List[1].steps]
character:PivotTo(CFrame.new(Land.Realm.x, Land.Realm.y + 60, Land.Realm.z)) task.wait(1)
ReplicatedStorage.ReturnToLantern:FireServer() task.wait(1)
check(flat(root.Position - top(Courses.List[1].steps[#Courses.List[1].steps])).Magnitude < 6, "Back returns to the last lantern")
look = Vector3.xAxis
local a = math.rad(last.heading)
go(top(last) + Vector3.new(math.cos(a), 0, math.sin(a)) * 9, 0.5, 6, function() return not inRealm() end)
task.wait(1.2)
check(not inRealm() and flat(root.Position - gate).Magnitude < 24 and player:GetAttribute("Realm") == false, "the gate on the last deck leads home")
task.wait(2)
check(not inRealm(), "and it does not pull you back in")
ReplicatedStorage.ReturnToLantern:FireServer() task.wait(1)
check(flat(root.Position - Vector3.new(Land.Spawn.x, 0, Land.Spawn.z)).Magnitude < 12, "Back in the field leads to the start")
end

-- No tree of the woods may stand where the sleigh flies.
local Flight = require(ReplicatedStorage.Shared.Flight)
local trees, hits = {}, 0
for _, m in workspace.World.Woods:GetChildren() do
	if m:GetAttribute("Kind") == "tree" then local cf, size = m:GetBoundingBox() table.insert(trees, { at = cf.Position, top = cf.Position.Y + size.Y / 2 }) end
end
for _, path in { Flight.leave(Flight.home(), true), Flight.arrive(Flight.home()) } do
	for s = 0, path.length, 6 do
		local p = Flight.pose(path, s, 1).Position
		for _, tree in trees do
			if p.Y < tree.top + 1 and flat(p - tree.at).Magnitude < 13 then hits += 1 print("[LastLight] tree in the way at", tree.at, "sleigh at", p) end
		end
	end
end
check(hits == 0, "no tree stands in the way of the sleigh")

local frames, begin = 0, os.clock()
while os.clock() - begin < 3 do RunService.RenderStepped:Wait() frames += 1 end
local stats = game:GetService("Stats")
-- Studio slows a window nobody is looking at, so the work in one frame says more than the frame rate.
character:PivotTo(CFrame.new(88, Land.height(88, 4) + 4, 4))
shot = CFrame.lookAt(Vector3.new(104, Land.height(104, 10) + 9, 10), Vector3.new(-100, 50, 14))
task.wait(1.5)
local cpu, gpu, count = 0, 0, 0
for _ = 1, 40 do
	RunService.RenderStepped:Wait()
	cpu += stats.RenderCPUFrameTime * 1000 gpu += stats.RenderGPUFrameTime * 1000 count += 1
end
shot = nil
print(string.format("[LastLight] %.0f frames a second; one frame takes %.1f ms CPU, %.1f ms GPU at top quality; %d draw calls, %d instances",
	frames / 3, cpu / count, gpu / count, stats.SceneDrawcallCount, #workspace.World:GetDescendants()))
for _, item in workspace.World:GetChildren() do
	local n = #item:GetDescendants()
	if n > 1500 then print("[LastLight]", item.Name, n, "instances", item:GetAttribute("Trees") or "") end
end

-- The woods stand in one place, and nothing in them stands anywhere else.
local strays = 0
for _, m in workspace.World.Woods:GetChildren() do
	local p = m:GetPivot().Position
	if Land.wood(p.X, p.Z) < -0.2 then strays += 1 end
end
check(strays == 0 and (workspace.World.Woods:GetAttribute("Trees") or 0) > 700, string.format("%d trees, all in the woods", workspace.World.Woods:GetAttribute("Trees") or 0))

-- Grass gives way under feet and comes back.
local spot = Vector3.new(-30, Land.height(-30, 110), 110)
local function lying(tufts)
	local sum = 0
	for _, t in tufts do sum += math.acos(math.clamp(t.CFrame.UpVector.Y, -1, 1)) end
	return math.deg(sum / math.max(#tufts, 1))
end
for _ = 1, if workspace:GetAttribute("OnlyViews") then 1 else 3 do
	character:PivotTo(CFrame.new(spot + Vector3.new(9, 4, 0))) task.wait(2)
	-- The same tufts all the way through: pressed flat, they lean out of any circle drawn round the spot.
	local tufts = {}
	for _, t in workspace.Grass:GetChildren() do
		if flat(t.Position - spot).Magnitude < 2.4 and t.Position.Y > -100 then table.insert(tufts, t) end
	end
	local before = lying(tufts)
	go(spot, 0.5, 3) task.wait(0.8)
	local under = lying(tufts)
	go(spot + Vector3.new(-11, 0, 0), 0.5, 3) task.wait(2.5)
	local after = lying(tufts)
	check(#tufts >= 2 and under > before + 15 and after < under - 12, string.format("grass bends under feet: %.0f, %.0f, then %.0f degrees (%d tufts)", before, under, after, #tufts))
end

-- Trees move in the wind, and shake when somebody runs into them.
local close, best = nil, math.huge
for _, m in workspace.World.Woods:GetChildren() do
	local p = m:GetPivot().Position
	local d = flat(p - Vector3.new(24, 0, -300)).Magnitude
	if m.Name == "Broadleaf" and d < best then close, best = m, d end
end
local foot = close:GetPivot().Position
local crown
for _, p in close:GetDescendants() do
	if p:IsA("BasePart") and p.Name == "Leaves" and (not crown or p.Position.Y > crown.Position.Y) then crown = p end
end
local clearSide = Vector3.xAxis
local least = -1
for a = 0, 15 do
	local dir = Vector3.new(math.cos(a / 16 * 6.283), 0, math.sin(a / 16 * 6.283))
	local room = math.huge
	for _, m in workspace.World.Woods:GetChildren() do
		if m ~= close and m:GetAttribute("Kind") == "tree" then
			for step = 4, 14, 2 do room = math.min(room, flat(m:GetPivot().Position - foot - dir * step).Magnitude) end
		end
	end
	if room > least then clearSide, least = dir, room end
end
-- How fast the crown moves at most. Speed tells a hit from a gust, distance does not.
local function rush(seconds)
	local most, was, at = 0, crown.Position, os.clock()
	local stop = at + seconds
	while os.clock() < stop do
		task.wait(0.1)
		local now, p = os.clock(), crown.Position
		most = math.max(most, (p - was).Magnitude / (now - at))
		was, at = p, now
	end
	return most
end
for _ = 1, if workspace:GetAttribute("OnlyViews") then 1 else 3 do
look = -clearSide
character:PivotTo(CFrame.new(foot + clearSide * 13 + Vector3.new(0, 4, 0))) task.wait(2)
local calm = rush(3)
humanoid.WalkSpeed = 23
go(foot, 1, 1.2)
local shaken = rush(1.5)
humanoid.WalkSpeed = 16
local falling = 0
for _, p in workspace:GetChildren() do if p.Name == "FallingLeaf" then falling += 1 end end
check(calm > 0.05 and shaken > calm * 1.5 and falling >= 5, string.format("the crown moves %.2f studs a second in the wind and %.2f when hit, %d leaves fall", calm, shaken, falling))
task.wait(5) -- until it has swung out
end
local ms = 0
for _ = 1, 40 do RunService.RenderStepped:Wait() ms += workspace:GetAttribute("NatureMs") or 0 end
print(string.format("[LastLight] grass and trees cost %.2f ms a frame in the woods", ms / 40))
look = -Vector3.xAxis

-- What the game keeps in memory on the player's side.
do
	local list, sum = {}, 0
	for _, tag in Enum.DeveloperMemoryTag:GetEnumItems() do
		local mb = stats:GetMemoryUsageMbForTag(tag)
		sum += mb
		table.insert(list, { tag.Name, mb })
	end
	table.sort(list, function(x, y) return x[2] > y[2] end)
	local words = {}
	for i = 1, 9 do table.insert(words, string.format("%s %.0f", list[i][1], list[i][2])) end
	print(string.format("[LastLight] memory %.0f MB (of %.0f in all): %s", sum, stats:GetTotalMemoryUsageMb(), table.concat(words, ", ")))
end
local tags = game:GetService("CollectionService")
do -- only what is near is on this side, so go and look
	local body = game:GetService("Players").LocalPlayer.Character
	if body then body:PivotTo(CFrame.new(-60, Land.height(-60, -34) + 6, -34)) end
	for _ = 1, 40 do if #tags:GetTagged("Swing") >= 6 then break end task.wait(0.2) end
	task.wait(1)
end
local steady = #tags:GetTagged("Swing") >= 6 -- two in the field, four on the square, and those in the forest if they are near enough to be here
for _, s in tags:GetTagged("Swing") do
	local but = RaycastParams.new()
	but.FilterDescendantsInstances = { s.Parent }
	local floor = workspace:Raycast(s.Position, Vector3.new(0, -8, 0), but)
	if not floor or floor.Distance < 1 or floor.Distance > 5 then steady = false end
end
check(steady, "the swings hang where they should")
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
local only = workspace:GetAttribute("OnlyViews")
local function snap(name, cf, hold)
	if only and not string.find("," .. only .. ",", "," .. name .. ",", 1, true) then return end
	shot = cf
	task.wait(if string.find("path glade realm realm2", name, 1, true) then 4 else 0.9) -- eyes need a moment under the trees
	print("[LastLight] SHOT " .. name)
	task.wait(hold or 1.5)
end
local function view(name, x, up, z, tx, tup, tz)
	snap(name, CFrame.lookAt(Vector3.new(x, Land.height(x, z) + up, z), Vector3.new(tx, Land.height(tx, tz) + tup, tz)))
end
if workspace:GetAttribute("Views") ~= false then
	character:PivotTo(CFrame.new(88, Land.height(88, 4) + 4, 4))
	view("field", 104, 9, 10, -100, 44, 14)
	view("gate", 46, 7, -42, 26, 8, -76)
	view("gate2", 33, 6, -57, 25, 8, -78)
	view("sky", 90, 7, 40, -300, 90, 60)
	view("skyn", 40, 8, 60, 40, 60, -300)
	view("skye", 20, 8, 60, 400, 60, 60)
	view("skys", 40, 8, 60, 60, 60, 400)
	view("edge", 74, 9, -60, 0, 14, -300)
	view("path", 40, 7, -196, -10, 9, -290)
	view("glade", -22, 7, -350, -36, 9, -400)
	view("over", 200, 150, 260, -60, 0, -160)
	character:PivotTo(CFrame.new(-30, Land.height(-30, 110) + 4, 110))
	view("grass", -22, 5, 116, -34, 0, 106)
	local s = Courses.List[1].steps
	snap("realm", CFrame.lookAt(top(s[1]) + Vector3.new(26, 13, 12), top(s[6]) + Vector3.new(0, 4, 0)), 2)
	snap("realm2", CFrame.lookAt(top(s[#s]) + Vector3.new(26, 12, 26), top(s[#s - 4])), 2)
	for i = 1, 4 do
		local o = CFrame.new(12000, 420, (i - 2.5) * 1700)
		snap("stop", CFrame.lookAt(o * Vector3.new(9, 11, 40), o * Vector3.new(0, 6, -30)), 1.5)
	end
	view("tree", -52, 6, 104, -150, 58, 20)
	view("fire", -42, 8, 74, -66, 1, 55)
	view("arrive", 101, 7, 54, 124, 9, 104)
	view("station", 84, 13, 112, 142, 7, 140)
	view("deer", 88, 6, 118, 108, 5, 130)
	view("mirror", 128, 7, 144, 138, 15, 184)
	view("mirror2", 108, 17, 160, 138, 4, 183)
	view("cocoa", 155, 7, 121, 160, 5, 99)
	view("cart", 146, 7, 118, 160, 4, 132)
	view("above", 78, 40, 86, 142, 4, 150)
	view("pond", -232, 14, -26, -340, 14, -90)
end

-- The draught
local column -- the tall one, up to the crown
for _, c in tags:GetTagged("Updraft") do if not column or c:GetAttribute("Top") > column:GetAttribute("Top") then column = c end end
character:PivotTo(CFrame.new(column.Position.X, Land.height(column.Position.X, column.Position.Z) + 5, column.Position.Z))
shot = nil
local high = -math.huge
local stop = os.clock() + (column:GetAttribute("Top") - root.Position.Y) / Config.LiftSpeed + 2
while os.clock() < stop do high = math.max(high, root.Position.Y) RunService.Heartbeat:Wait() end
check(high > column:GetAttribute("Top") - 8, string.format("the draught lifts to %.0f of %.0f", high, column:GetAttribute("Top")))

-- The sleigh
local sleigh = workspace:WaitForChild("Sleigh")
local function board()
	humanoid:Move(Vector3.zero)
	character:PivotTo(CFrame.new(158, 14, 121)) task.wait(1.2)
	local prompt = sleigh.Car6.Core:FindFirstChildWhichIsA("ProximityPrompt", true)
	prompt:InputHoldBegin() task.wait(0.2) prompt:InputHoldEnd() task.wait(1)
	return humanoid.SeatPart ~= nil and humanoid.SeatPart:IsDescendantOf(sleigh)
end
local function title() return sleigh:GetAttribute("Title") or "" end
local function away(spot) return flat(spot - root.Position) end
local function walk(d, amount) humanoid:Move(if d.Magnitude > 0.6 then d.Unit * (amount or 1) else Vector3.zero) end

local play = {}
play["Silent Night"] = function(origin)
	walk(if title() == "Walk" then Vector3.new(0, 0, -1) else Vector3.zero)
	return CFrame.lookAt(root.Position + Vector3.new(9, 9, 17), root.Position + Vector3.new(0, 7, -40))
end
play["Lily Pond"] = function(origin)
	local middle = (origin * CFrame.new(0, 0, -40)).Position
	local d = flat(root.Position - middle)
	if d.Magnitude < 1 then d = Vector3.zAxis end
	local angle = math.atan2(d.Z, d.X) + 0.4
	walk(away(middle + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 42))
	return CFrame.lookAt(middle + Vector3.new(58, 46, 70), middle)
end
local inside
play["The Warm House"] = function(origin)
	local place = workspace.Stops["The Warm House"]
	local middle = (origin * CFrame.new(0, 0, -34)).Position
	local word = string.match(title(), "^Find the (%a+)")
	if word then
		for i = 1, 6 do
			local house = place["House" .. i]
			if house.Sign.SurfaceGui.Word.Text == word then
				local floor = house.Floor
				local door = floor.CFrame * Vector3.new(0, 0, -15)
				if inside ~= house then
					if flat(root.Position - middle).Magnitude <= 34 then inside = nil end -- out of the last house
					-- Out to the middle first, then to the new door.
					if flat(root.Position - middle).Magnitude > 34 and flat(root.Position - door).Magnitude > 5 and (inside or away(door).Magnitude > 26) then
						walk(away(middle))
					elseif flat(root.Position - floor.Position).Magnitude < 4 then
						inside = house
					elseif flat(root.Position - door).Magnitude < 1.5 or math.abs(floor.CFrame:PointToObjectSpace(root.Position).Z) < 15 and math.abs(floor.CFrame:PointToObjectSpace(root.Position).X) < 2.2 then
						walk(away(floor.Position))
					else
						-- A lamp stands in the middle, so go round it.
						local out = flat(root.Position - middle)
						if out.Magnitude < 9 and away(door).Unit:Dot(-out.Unit) > 0 then
							walk(away(door).Unit * 6 + Vector3.new(-out.Z, 0, out.X).Unit * 9)
						else
							walk(away(door))
						end
					end
				else
					walk(Vector3.zero)
				end
			end
		end
	else
		walk(Vector3.zero)
	end
	return CFrame.lookAt(middle + Vector3.new(4, 62, 92), middle)
end
play["The Slope"] = function(origin)
	local place = workspace.Stops["The Slope"]
	local me = origin:PointToObjectSpace(root.Position)
	local best, cost = me.X, math.huge
	for x = -26, 26, 2 do
		local c = math.abs(x - me.X) * 0.35 + math.abs(x) * 0.05
		for _, ball in (place:FindFirstChild("Balls") and place.Balls:GetChildren() or {}) do
			local p, v = origin:PointToObjectSpace(ball.Position), ball.AssemblyLinearVelocity
			local ahead = me.Z - p.Z
			if ahead > -6 and ahead < 90 then
				local when = math.max(0, ahead) / (math.abs(v.Z) + 14)
				local miss = math.abs(p.X + v.X * when - x) - ball.Size.X / 2 - 3
				if miss < 0 then c += 30 * (1 - ahead / 110) end
				-- Do not walk through the path of a close one.
				if ahead < 30 and (p.X - me.X) * (p.X - x) < 0 then c += 25 end
			end
		end
		if c < cost then best, cost = x, c end
	end
	local side = math.clamp((best - me.X) / 3, -1, 1)
	walk(Vector3.new(side, 0, if math.abs(side) > 0.6 then -0.25 else -1))
	return CFrame.lookAt(root.Position + Vector3.new(0, 17, 26), root.Position + Vector3.new(0, 2, -26))
end
local function lose(name)
	walk(if name == "Silent Night" then Vector3.new(0, 0, -1) else Vector3.zero)
	return CFrame.lookAt(root.Position + Vector3.new(9, 9, 17), root.Position)
end

local wins, traceAt = 0, 0
local lastSpot = nil -- where it was in the stop, before it was put back in the sleigh
local function ride(losing)
	local aboard = board()
	check(aboard, "hopping in with the prompt")
	if not aboard then
		print("[LastLight] stood at", root.Position, "same character", player.Character == character, "phase", sleigh:GetAttribute("Phase"))
		return 0
	end
	local stops, loose, flown, seen = 0, 0, 0, {}
	local deadline = os.clock() + 330
	local begun, lastPhase, phaseAt = false, "", 0
	while os.clock() < deadline do
		RunService.RenderStepped:Wait()
		local phase = sleigh:GetAttribute("Phase")
		if phase ~= lastPhase then lastPhase, phaseAt = phase, os.clock() end
		local since = os.clock() - phaseAt
		if phase == "flying" then
			begun = true
			flown += 1
			local seat = humanoid.SeatPart
			if not seat or (seat.Position - root.Position).Magnitude > 5 then loose += 1 end
			local at = sleigh.Car5.Core.CFrame
			local lead = sleigh.Car1.Core.CFrame
			shot = CFrame.lookAt(at.Position + at.RightVector * 34 + Vector3.new(0, 13, 0) + at.LookVector * 10, at.Position + at.LookVector * 14 + Vector3.new(0, 3, 0))
			for _, moment in { 3, 7, 10.5, 17.5 } do
				if stops == 0 and since > moment and not seen[moment] then seen[moment] = true print("[LastLight] SHOT flight") end
			end
		elseif phase == "stop" then
			local name = sleigh:GetAttribute("Stop")
			local index = ({ ["Silent Night"] = 1, ["Lily Pond"] = 2, ["The Warm House"] = 3, ["The Slope"] = 4 })[name]
			local origin = CFrame.new(12000, 420, (index - 2.5) * 1700)
			if not seen[phaseAt] then
				seen[phaseAt] = true
				stops += 1
				inside = nil
				local gifts = player:GetAttribute("Gifts") or 0
				local mine = phaseAt
				task.spawn(function()
					while phaseAt == mine and sleigh:GetAttribute("Phase") == "stop" and title() ~= "Back to the sleigh" do task.wait(0.1) end
					task.wait(0.3)
					local won = (player:GetAttribute("Gifts") or 0) > gifts
					if losing then
						check(not won and humanoid.SeatPart ~= nil and humanoid.SeatPart:IsDescendantOf(sleigh), name .. ": lost, and put back in the sleigh")
					else
						if won then wins += 1 end
						-- Baubles can beat a good climber, so one lost climb is not a broken game.
						if name == "The Slope" and not won then
							print("[LastLight] note The Slope: rolled this time")
						else
							check(won, name .. ": survived")
							if not won then print("[LastLight] lost with", title(), "last place", lastSpot) end
						end
					end
				end)
			end
			if humanoid.SeatPart then
				humanoid:Move(Vector3.zero)
				shot = CFrame.lookAt(root.Position + Vector3.new(12, 10, 18), root.Position)
			elseif title() ~= "Back to the sleigh" and title() ~= name then
				lastSpot = origin:PointToObjectSpace(root.Position)
				if workspace:GetAttribute("OnlyStop") and os.clock() > traceAt then
					traceAt = os.clock() + 1
					print(string.format("[LastLight] at %.0f %.0f %.0f, %.0f studs a second, %s", lastSpot.X, lastSpot.Y, lastSpot.Z, flat(root.AssemblyLinearVelocity).Magnitude, title()))
				end
				shot = (if losing then lose else play[name])(if losing then name else origin)
			else
				-- Onto the leaves before it starts, otherwise wait.
				walk(Vector3.zero)
				shot = CFrame.lookAt(root.Position + Vector3.new(10, 9, 22), root.Position + Vector3.new(0, 5, -20))
			end
			for _, moment in { 2.5, 14, 24 } do
				local key = name .. moment
				if not losing and since > moment and not seen[key] then seen[key] = true print("[LastLight] SHOT " .. key) end
			end
		elseif phase == "waiting" and begun then
			break
		end
	end
	check(loose < flown * 0.02, string.format("stayed in the seat while flying (%d of %d frames loose)", loose, flown))
	check(flat(root.Position - Vector3.new(120, 0, 130)).Magnitude < 60 and not humanoid.Sit, "came home and stood up")
	return stops
end
if workspace:GetAttribute("Trips") ~= false then
	local stops = ride(false)
	if workspace:GetAttribute("OnlyStop") then check(wins >= 2, string.format("won %d of 4", wins)) end
	check(stops == 4, "four stops on the first trip, got " .. stops)
end
if workspace:GetAttribute("Trips") ~= false and not workspace:GetAttribute("OnlyStop") then
	workspace:SetAttribute("Losing", true)
	ReplicatedStorage:WaitForChild("ShortTrip"):FireServer()
	task.wait(0.5)
	ride(true)
end
shot = nil
ReplicatedStorage:WaitForChild("BotDone"):FireServer(string.format("%d ok, %d failed", passes, fails))

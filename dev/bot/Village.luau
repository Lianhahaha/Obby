-- Walks the whole tree village on foot. Run in the client while the game is playing (dev/live/live.py run).
local Players, RS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Plan, Land = require(RS.Shared.TreePlan), require(RS.Shared.Land)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
local base = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z)
local function on(a, r, y) return base + Vector3.new(math.cos(a) * r, y, math.sin(a) * r) end
local out, bad = {}, 0
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false) -- or every stool on the way ends the walk
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight end
local function go(name, target, slack)
	local stop = os.clock() + 5
	while os.clock() < stop do
		local d = Vector3.new(target.X - root.Position.X, 0, target.Z - root.Position.Z)
		if d.Magnitude < 1.6 then break end
		human.WalkSpeed = 34 human:MoveTo(target) Run.Heartbeat:Wait()
	end
	human:MoveTo(root.Position)
	local d = target - Vector3.new(root.Position.X, feet(), root.Position.Z)
	local ok = Vector3.new(d.X, 0, d.Z).Magnitude < 2 and math.abs(d.Y) < (slack or 1.4)
	workspace:SetAttribute("Village", name .. "\n" .. table.concat(out, "\n")) if not ok then bad += 1 table.insert(out, string.format("FAIL %s: off by %.1f, %.1f, %.1f", name, d.X, d.Y, d.Z)) character:PivotTo(CFrame.new(target + Vector3.new(0, 5, 0))) task.wait(0.6) end
end
local fast = Run.PreSimulation:Connect(function() human.WalkSpeed = 40 end) -- after Move.luau sets it, before the step
local foot = on(Plan.Foot, 72, 0)
character:PivotTo(CFrame.new(foot.X, Land.height(foot.X, foot.Z) + 5, foot.Z)) task.wait(1)
local R = Plan.Stair.r
go("landing", on(Plan.Foot, R, Plan.Landing))
local span = Plan.Foot - Plan.Open - (Plan.Stair.land / 2 - 0.3) / R
for i = 1, 12 do local t = 1 - i / 12 go("stairs " .. i, on(Plan.Open + span * t, R, Plan.Ring.y - (Plan.Ring.y - Plan.Landing) * t), 2) end
go("square", on(Plan.Houses[1].angle, 38, Plan.Ring.y))
-- Once round the square, on the lane between the stalls and the tables.
for i = 1, 20 do local a = Plan.Houses[1].angle - i * math.pi / 10 go("square " .. i, on(a, if i > 16 and i < 20 then 47.6 else 38.6, Plan.Ring.y)) end -- round the stairwell
-- Out over every bridge to its house, and back.
for _, h in Plan.Houses do
	local p = Plan.beside(h, 0, 0, Plan.Deck.front + 2) local porch = base + Vector3.new(p[1], p[2], p[3])
	go(h.name .. " lane", on(h.angle, 42, Plan.Ring.y)) go(h.name .. " gap", on(h.angle, Plan.Ring.outer - 2, Plan.Ring.y))
	go(h.name .. " over", porch, 2.4) go(h.name .. " back", on(h.angle, Plan.Ring.outer - 4, Plan.Ring.y), 2.4)
	go("square", on(h.angle, 38.6, Plan.Ring.y))
	local n = Plan.Houses[_ % 5 + 1]
	if _ == 1 then go("out round the stairwell", on(h.angle, 48, Plan.Ring.y)) end
	for k = 1, 4 do local a = h.angle + math.pi * 0.4 * k / 4 go("square to " .. n.name, on(a, if _ == 1 then 47.6 else 38.6, Plan.Ring.y)) end
end
do local h = Plan.Houses[1] go("square", on(h.angle, 40, Plan.Ring.y)) go("lane", on(h.angle, Plan.Ring.outer - 2, Plan.Ring.y)) end
local sagged = 0
for i = 1, 6 do
	local h = Plan.Houses[(i - 1) % 5 + 1]
	local function at(x, z) local p = Plan.beside(h, x, 0, z) return base + Vector3.new(p[1], p[2], p[3]) end
	if i > 1 then
		local g = Plan.Houses[i - 1] local p = Plan.beside(g, -Plan.Deck.side + 1, 0, Plan.Walk) local q = Plan.beside(h, Plan.Deck.side - 1, 0, Plan.Walk)
		local a, b = base + Vector3.new(p[1], p[2], p[3]), base + Vector3.new(q[1], q[2], q[3])
		go(g.name .. " way out", a) -- a bridge is entered through its gap, not across the rail
		local mid = a:Lerp(b, 0.5) go("bridge " .. i, mid - Vector3.new(0, (b - a).Magnitude * 0.045, 0), 3.2)
		task.wait(0.4) sagged = math.max(sagged, mid.Y - (b - a).Magnitude * 0.045 - feet())
	end
	if i > 1 then go(h.name .. " way in", at(Plan.Deck.side - 2, Plan.Walk)) end
	go(h.name .. " porch", at(0, Plan.Walk))
	if i < 6 then go(h.name .. " door", at(0, -4.6)) go(h.name .. " inside", at(0, -1.4)) go(h.name .. " porch", at(0, Plan.Walk)) end
end
-- Walk straight at the rails. Nobody may get over one without jumping.
for _, h in Plan.Houses do
	local function at(x, z) local p = Plan.beside(h, x, 0, z) return base + Vector3.new(p[1], p[2], p[3]) end
	for _, x in { -11, 11 } do
		character:PivotTo(CFrame.new(at(x, -8) + Vector3.new(0, human.HipHeight + 1.2, 0))) task.wait(0.3)
		local stop, high = os.clock() + 0.8, -9
		while os.clock() < stop do human:MoveTo(at(x * 1.1, -22)) high = math.max(high, feet() - base.Y - h.y) Run.Heartbeat:Wait() end
		if high > 1.5 or feet() < base.Y + h.y - 2 then bad += 1 table.insert(out, string.format("FAIL over the rail of %s: %.1f high, then %.1f", h.name, high, feet() - base.Y - h.y)) end
	end
end
fast:Disconnect()
workspace:SetAttribute("Village", string.format("%d failed; a bridge sagged %.2f; nature %.2f ms\n%s", bad, sagged, workspace:GetAttribute("NatureMs") or -1, table.concat(out, "\n")))

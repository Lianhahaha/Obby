-- Uses everything on the playground and the pitch the way a player does. Run in the client while playing; the answer is in
-- workspace's attribute "Play".
local Players, RS, Run, Tags = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("CollectionService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Land = require(RS.Shared.Land)
local P, Q = Land.Play, Land.Pitch
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
local out, bad, good = {}, 0, 0
local function say(name, fine, more)
	workspace:SetAttribute("Play", name)
	if fine then good += 1 else bad += 1 table.insert(out, "FAIL " .. name .. ": " .. more) end
end
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight - P.y end
local function off(x, z) return math.sqrt((root.Position.X - P.x - x) ^ 2 + (root.Position.Z - P.z - z) ^ 2) end
local function stand() human.Sit = false human:ChangeState(Enum.HumanoidStateType.Jumping) task.wait(0.2) end
local function put(x, y, z) if human.Sit then stand() end character:PivotTo(CFrame.new(P.x + x, P.y + y + 5, P.z + z)) root.AssemblyLinearVelocity = Vector3.zero task.wait(0.7) end
local function push(x, z, time, done)
	local stop = os.clock() + time
	while os.clock() < stop and not done() do
		human:MoveTo(root.Position + Vector3.new(P.x + x - root.Position.X, 0, P.z + z - root.Position.Z).Unit * 8) Run.Heartbeat:Wait()
	end
	human:MoveTo(root.Position)
end
local function go(name, x, z, y)
	push(x, z, 3.5, function() return off(x, z) < 1.3 end)
	say(name, off(x, z) < 2.2 and math.abs(feet() - y) < 2.2, string.format("%.1f away, feet at %.1f not %.1f", off(x, z), feet(), y))
end
put(5, 0, -46)
go("way in", 3, -34, 0) go("foot of the steps", 11, -14.5, 0) go("up the steps", 11, 0, 7) go("over the bridge", -7, 2, 9)
push(-10, 12, 4, function() return human.Sit end)
say("sits on the long slide", human.Sit, "stands")
task.wait(3.5) say("long slide", feet() < 3.5 and root.Position.Z > P.z + 18, string.format("feet %.1f, z %.1f", feet(), root.Position.Z - P.z))
put(11, 7, 1) push(20, 2, 4, function() return human.Sit end) task.wait(3.2)
say("short slide", feet() < 3.5 and root.Position.X > P.x + 24, string.format("feet %.1f, x %.1f", feet(), root.Position.X - P.x))
put(-21, 0, 2) push(-8, 2, 9, function() return feet() > 8 and off(-10, 2) < 3 end)
say("ladder", feet() > 7.5, string.format("feet at %.1f", feet()))
local rock = CFrame.new(29, 0, 17) * CFrame.Angles(0, math.rad(60), 0)
local a, b = rock * Vector3.new(0, 0, -11), rock * Vector3.new(0, 0, 0)
put(a.X, 0, a.Z) local top = 0
push(b.X, b.Z, 7, function() top = math.max(top, feet()) return top > 7 end) say("boulder", top > 6, string.format("%.1f high", top))
local function post(i) return -22 + i * 2.9, -17 + math.sin(i * 1.3) * 1.6, 1.2 + math.sin(i / 8 * math.pi) * 2.4 end
local x, z, h = post(0) put(x, h, z)
for i = 1, 8 do x, z, h = post(i) human.Jump = true
	push(x, z, 2, function() return off(x, z) < 0.6 end)
	local land = os.clock() + 1.2
	repeat task.wait() until human.FloorMaterial ~= Enum.Material.Air or os.clock() > land
	human:MoveTo(root.Position) task.wait(0.35)
	say("post " .. i, off(x, z) < 1.8 and math.abs(feet() - h) < 1, string.format("%.1f away, feet at %.1f not %.1f", off(x, z), feet(), h))
	if feet() < h - 1 then put(x, h, z) end
end
for _, name in { "Playground", "Pitch" } do
	local n = 0
	for _, seat in workspace:FindFirstChild(name, true):GetDescendants() do
		if seat:IsA("Seat") then
			n += 1
			local model = seat:FindFirstAncestorWhichIsA("Model")
			if human.Sit then stand() end
			character:PivotTo(seat.CFrame * CFrame.new(0, 6, 0)) task.wait(0.15)
			seat:Sit(human) task.wait(0.35)
			say(name .. " seat " .. n .. " " .. model.Name, human.SeatPart == seat, "not seated")
			if model.Name == "Roundabout" and n % 3 == 0 then
				local from = seat.CFrame.LookVector task.wait(1.6)
				say("roundabout turns " .. n, from:Dot(seat.CFrame.LookVector) < 0.9, "it stands")
			elseif model.Name == "Seesaw" then
				task.wait(1.2) say("seesaw sinks " .. n, seat.Position.Y - P.y < 2.4, string.format("%.1f high, plank at %s", seat.Position.Y - P.y, tostring(model.Plank.CFrame.LookVector)))
			end
		end
	end
	say(name .. " has seats", n > 3, tostring(n))
end
stand()
local ball, board = Tags:GetTagged("Football")[1], Tags:GetTagged("Score")[1]
local function words() local s = "" for _, l in board:GetDescendants() do if l:IsA("TextLabel") then s ..= l.Text .. " " end end return s end
put(Q.x - P.x - 9, 0, Q.z - P.z) task.wait(1)
local from, before, rolled = ball.Position, words(), 0
local stop = os.clock() + 12
while os.clock() < stop and words() == before do
	human:MoveTo(root.Position + (Vector3.new(ball.Position.X + 2, 0, ball.Position.Z) - root.Position * Vector3.new(1, 0, 1)).Unit * 8)
	rolled = math.max(rolled, (ball.Position - from).Magnitude) Run.Heartbeat:Wait()
end
human:MoveTo(root.Position)
say("ball rolls", rolled > 8, string.format("%.1f", rolled)) say("goal counts", words() ~= before, string.format("%s, ball at %.1f %.1f", words(), ball.Position.X - Q.x, ball.Position.Z - Q.z))
task.wait(2.5) say("ball comes back", (ball.Position - from).Magnitude < 6, tostring(ball.Position))
require(player.PlayerScripts.PlayerModule):GetControls():Enable()
workspace:SetAttribute("Play", string.format("%d ok, %d failed\n%s", good, bad, table.concat(out, "\n")))

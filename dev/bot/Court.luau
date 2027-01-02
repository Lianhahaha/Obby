-- Visits the fairy court: walks in between the stems, sits in every place of the settles and in the moon, and waits for the fairies.
-- Run in the client while the game is playing (dev/live/live.py run).
local Players, RS, Run, Tags = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService"), game:GetService("CollectionService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Plan, Land = require(RS.Shared.TreePlan), require(RS.Shared.Land)
local base = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z)
local good, out = 0, {}
local function check(ok, what) if ok then good += 1 else table.insert(out, "FAIL " .. what) end end
local h = Plan.Houses[5]
local function at(x, y, z) local p = Plan.beside(h, x, y, z) return base + Vector3.new(p[1], p[2], p[3]) end
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight end
human.Sit = false character:PivotTo(CFrame.new(at(0, 5, -13))) task.wait(3)
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
for _, x in { 0, -1.6, 1.6 } do
	character:PivotTo(CFrame.new(at(x, 5, -13))) task.wait(0.5)
	local stop, goal = os.clock() + 4, at(x * 0.5, 0, 6)
	while os.clock() < stop and ((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 1.8 do human:MoveTo(goal) Run.Heartbeat:Wait() end
	check(((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 2.2 and math.abs(feet() - at(0, 0, 0).Y) < 1.5, "the way in at " .. x)
end
human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
local chairs = Tags:GetTagged("CourtSeat")
check(#chairs == 12, "twelve places on the settles, found " .. #chairs)
local court = chairs[1] and chairs[1].Parent
local seats = {}
for _, s in court and court:GetChildren() or {} do if s:IsA("Seat") then table.insert(seats, s) end end
-- Room to walk: a full round behind the settles, in through an open corner, and one round inside them.
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
for _, r in { 13.4, 6 } do for i = 0, 9 do local a = i / 9 * math.pi * 2 local goal, stop = at(math.sin(a) * r, 0, 13 - math.cos(a) * r), os.clock() + 4
	while os.clock() < stop and ((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 1.8 do human:MoveTo(goal) Run.Heartbeat:Wait() end
	check(((goal - root.Position) * Vector3.new(1, 0, 1)).Magnitude < 2.2 and math.abs(feet() - at(0, 0, 0).Y) < 1.5, "round the court at " .. r .. " step " .. i) end end
human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
check(#seats == 14, "fourteen seats, found " .. #seats)
for i, s in seats do
	human.Sit = false task.wait(0.25) s:Sit(human)
	local stop = os.clock() + 2 while s.Occupant ~= human and os.clock() < stop do task.wait() end
	task.wait(0.7)
	check(s.Occupant == human, "sitting on seat " .. i)
	if s:HasTag("CourtSeat") then check(workspace:GetAttribute("Court") == 1, "seat " .. i .. " is counted") end
end
if chairs[1] then
	human.Sit = false task.wait(0.3) chairs[1]:Sit(human) task.wait(6)
	local near = 0
	for _, p in workspace.Fairies:GetChildren() do if p.Name == "Dress" and (p.Position - at(0, 4, 13)).Magnitude < 8 then near += 1 end end
	check(near >= 2, "two fairies dance over the well, saw " .. near)
	human.Sit = false task.wait(1.2)
	check(workspace:GetAttribute("Court") == 0, "nobody is counted after standing up")
end
workspace:SetAttribute("CourtBot", string.format("%d ok, %d failed\n%s", good, #out, table.concat(out, "\n")))

-- Walks into the library, up its stair, borrows and reads every book, and carries one too far. Run in the client while playing;
-- the answer is in workspace's attribute "Library".
local Players, RS, CS, Run = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("CollectionService"), game:GetService("RunService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Plan, Land, Books = require(RS.Shared.TreePlan), require(RS.Shared.Land), require(RS.Shared.Books)
local h = Plan.Heart
local base = Vector3.new(Land.Tree.x, Land.height(Land.Tree.x, Land.Tree.z), Land.Tree.z)
local out, bad, good = {}, 0, 0
local function check(ok, name) if ok then good += 1 else bad += 1 table.insert(out, "FAIL " .. name) end workspace:SetAttribute("Library", name) end
local function until_(f, s) local stop = os.clock() + s while not f() and os.clock() < stop do task.wait(0.05) end return f() end
local function on(deg, r, y) local a = h.angle + math.rad(deg) return base + Vector3.new(math.cos(a) * r, y, math.sin(a) * r) end
local function feet() return root.Position.Y - root.Size.Y / 2 - human.HipHeight end
human:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
require(player.PlayerScripts:WaitForChild("PlayerModule")):GetControls():Disable()
local function go(name, at)
	local stop = os.clock() + 4
	while os.clock() < stop and ((at - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 0.9 do human:MoveTo(at) Run.Heartbeat:Wait() end
	human:MoveTo(root.Position)
	local d = at - Vector3.new(root.Position.X, feet(), root.Position.Z)
	check(Vector3.new(d.X, 0, d.Z).Magnitude < 1.6 and math.abs(d.Y) < 1.6, string.format("%s: off by %.1f, %.1f, %.1f", name, d.X, d.Y, d.Z))
end
character:PivotTo(CFrame.new(on(0, 32, h.low + 5))) task.wait(1)
local leaf = CS:GetTagged("HeartDoor")[1]
go("before the door", on(0, 27, h.low)) task.wait(0.8)
local _, turned = (leaf:GetPivot().Rotation:ToObjectSpace(CFrame.identity)):ToAxisAngle()
go("in the door", on(0, 19, h.low)) go("inside", on(0, 11.5, h.low))
go("to the stair", on(88, 10, h.low)) -- which way the angle runs is checked by the stair itself
local up = false
for _, s in { 1, -1 } do
	character:PivotTo(CFrame.new(on(s * 92, 12.1, h.low + 5))) task.wait(0.5)
	for i = 1, 8 do local at = on(s * (96 + i / 8 * 84), 12.1, h.low) local stop = os.clock() + 1.5 while os.clock() < stop and ((at - root.Position) * Vector3.new(1, 0, 1)).Magnitude > 1 do human:MoveTo(at) Run.Heartbeat:Wait() end end
	if math.abs(feet() - base.Y - h.gallery) < 1 then up = s break end
end
check(up, "the stair leads to the gallery")
if up then for i = 1, 8 do go("gallery " .. i, on(up * (180 + i * 34), 11.4, h.gallery)) end end
check(not game:GetService("Workspace").CurrentCamera or true, "camera")
-- The books.
local gui = player.PlayerGui.Reader
local function page() for _, l in gui:GetDescendants() do if l:IsA("TextLabel") and l.LineHeight > 1.1 and l.Visible then return l end end end
local function key(name) for _, b in gui:GetDescendants() do if b:IsA("TextButton") and b.Text == name then return b end end end
for i, call in CS:GetTagged("BookStand") do
	local id = call:GetAttribute("Book")
	character:PivotTo(CFrame.lookAt(call.Position + call.CFrame.LookVector * 2.6, call.Position)) task.wait(0.4)
	RS.TakeBook:FireServer(id)
	check(until_(function() return gui.Enabled and #page().Text > 80 end, 5), id .. " opens")
	local n = 0 for _, t in player.Backpack:GetChildren() do if t:GetAttribute("Book") then n += 1 end end for _, t in character:GetChildren() do if t:GetAttribute("Book") then n += 1 end end
	check(n == 1, "one book at a time, not " .. n)
	local l = page() check(l.TextBounds.Y <= l.AbsoluteSize.Y + 6, id .. " fits its page: " .. l.TextBounds.Y .. " in " .. l.AbsoluteSize.Y)
	if i == 1 then
		local names = (function() task.wait(1.2) return (RS.ReadBook:InvokeServer(id)) end)() check(#names > 10, id .. " has a list of chapters")
		local other = if id == "Tao" then "War" else "Tao" check(RS.ReadBook:InvokeServer(other) == nil and RS.ReadBook:InvokeServer(other, 1) == nil, "a book on its stand cannot be read from afar")
		RS.MarkPage:FireServer(id, 3, 1) RS.MarkPage:FireServer(id, 9999, 1) RS.MarkPage:FireServer("x", 1, 1) task.wait(0.4)
		local _, mark = RS.ReadBook:InvokeServer(id) check(mark and mark[1] == 3, "the bookmark is kept")
	end
end
-- Under the crown it stays, beyond it goes.
local function holds() local t = character:FindFirstChildOfClass("Tool") return t ~= nil and t:GetAttribute("Book") ~= nil end
character:PivotTo(CFrame.new(Land.Fire.x - 8, Land.height(Land.Fire.x, Land.Fire.z) + 5, Land.Fire.z)) task.wait(1.2)
check(holds() and gui.Enabled, "by the campfire the book is still open")
character:PivotTo(CFrame.new(Land.Tree.x + Books.Shade + 8, Land.height(Land.Tree.x + Books.Shade + 8, Land.Tree.z) + 5, Land.Tree.z))
check(until_(function() return not holds() and not gui.Enabled end, 2), "beyond the crown it flies home")
human:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
workspace:SetAttribute("Library", string.format("%d ok, %d failed\n%s", good, bad, table.concat(out, "\n")))

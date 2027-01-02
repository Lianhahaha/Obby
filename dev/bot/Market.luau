-- Uses everything on the market square with the real prompts, remotes and physics. Run in the client while the game is playing;
-- the answer is in workspace's attribute "Market".
local Players, RS, CS, PPS = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("CollectionService"), game:GetService("ProximityPromptService")
local player = Players.LocalPlayer
local character = player.Character
local human, root = character:WaitForChild("Humanoid"), character:WaitForChild("HumanoidRootPart")
local Shop = require(RS.Shared.Market) local Plan = require(RS.Shared.TreePlan)
local out, bad, good = {}, 0, 0
local function check(ok, name) if ok then good += 1 else bad += 1 table.insert(out, "FAIL " .. name) end workspace:SetAttribute("Market", name) end
local function has(name) return player:GetAttribute(name) end
local function put(at) if human.Sit then human.Sit = false task.wait(0.2) end character:PivotTo(CFrame.new(at)) root.AssemblyLinearVelocity = Vector3.zero task.wait(0.45) end
local function until_(f, seconds) local stop = os.clock() + seconds while not f() and os.clock() < stop do task.wait(0.05) end return f() end
local function use(prompt) prompt:InputHoldBegin() task.wait(0.12) prompt:InputHoldEnd() end
-- With streaming only what is near is here, and it may leave and come back: every prompt is looked up when it is needed.
local prompts = setmetatable({}, { __index = function(_, use)
	local found
	until_(function() for _, d in workspace.World:GetDescendants() do if d:IsA("ProximityPrompt") and d:GetAttribute("Use") == use then found = d return true end end return false end, 6)
	return found
end })
local function front(id) local at = prompts["shop:" .. id].Parent.CFrame return (at * CFrame.new(0, 0.5, -3)).Position end

-- Acorns: standing on one gives one. Only those within streaming reach can be counted here.
local before = has("Acorns")
local one = CS:GetTagged("Acorn")[1]
check(#CS:GetTagged("Acorn") >= Shop.Acorns / 5, "acorns lie about: " .. #CS:GetTagged("Acorn"))
put(one:GetPivot().Position + Vector3.new(0, 2, 0))
check(until_(function() return has("Acorns") > before end, 2), "an acorn is picked up")
-- Buying from far away must not work.
before = has("Acorns") RS.Buy:FireServer("cocoa") RS.Buy:FireServer("nonsense") RS.Buy:FireServer(7) task.wait(0.6)
check(has("Acorns") == before and not character:FindFirstChildOfClass("Tool"), "nobody buys from far away")
-- The wish.
put(Vector3.new(-150, 14 + Plan.Ring.y + 6, 20) + Vector3.new(0, 0, 38)) task.wait(1)
put(prompts.wish.Parent.Position + (prompts.wish.Parent.Position - Vector3.new(-150, prompts.wish.Parent.Position.Y, 20)).Unit * -7.6 + Vector3.new(0, 2, 0))
task.wait(1.5) -- the stamp of the square pays too
before = has("Acorns") use(prompts.wish)
check(until_(function() return has("Acorns") == before + Shop.wish(1) end, 2), "the first wish pays " .. Shop.wish(1))
before = has("Acorns") use(prompts.wish) task.wait(0.6)
check(has("Acorns") == before and has("Streak") == 1, "a second wish on the same day pays nothing")
-- Every stall: its panel opens, and everything it sells works.
local pocket = player.PlayerGui.Pocket
local sheet = pocket:FindFirstChildOfClass("CanvasGroup")
for _, stall in Shop.Stalls do
	put(front(stall.id)) use(prompts["shop:" .. stall.id])
	check(until_(function() return sheet.Visible end, 1.5), stall.title .. " opens")
	check(sheet.AbsolutePosition.Y >= -40 and sheet.AbsolutePosition.Y + sheet.AbsoluteSize.Y <= pocket.AbsoluteSize.Y + 60, stall.title .. " fits the screen")
	for _, g in stall.goods do
		if g.kind == "trail" then continue end
		before = has("Acorns")
		if before < g.price then continue end
		RS.Buy:FireServer(g.id)
		local t = until_(function() local t = character:FindFirstChildOfClass("Tool") return t and t:GetAttribute("Good") == g.id and t end, 2)
		check(t and has("Acorns") == before - g.price, g.name .. " is bought and in the hand")
		if t then
			if g.id == "balloon" then
				check(until_(function() return human.JumpHeight > 11 end, 1), "a balloon jumps higher")
			else
				task.wait(1.4) t:Activate()
				if g.id == "skylantern" then
					check(until_(function() return #CS:GetTagged("SkyLantern") > 0 end, 2), "a sky lantern is let go")
					local l = CS:GetTagged("SkyLantern")[1] if l then local y = l:GetPivot().Y task.wait(1) check(l:GetPivot().Y > y + 3, "and rises") end
				else
					check(until_(function() return workspace:GetServerTimeNow() - (has("SipAt") or 0) < 1 end, 1.5), g.name .. ": a sip or bite")
					if g.id == "latte" then check(until_(function() return human.WalkSpeed > 20 end, 1), "a latte walks faster") end
				end
			end
		end
		human:UnequipTools() task.wait(0.15)
	end
	put(front(stall.id) + (front(stall.id) - Vector3.new(-150, front(stall.id).Y, 20)).Unit * 21)
	check(until_(function() return not sheet.Visible end, 2), stall.title .. " closes when you leave")
end
-- Too dear: nothing happens.
put(front("lights")) before = has("Acorns") RS.Buy:FireServer("petals") RS.Buy:FireServer("gold") task.wait(0.6)
check(before >= 80 or (has("Acorns") == before and not has("Has_petals")), "nobody buys what they cannot pay") check(not has("Has_gold"), "the golden trail is not sold")
-- Bells under the feet.
local tile = CS:GetTagged("Chime")[4] put(tile.Position + Vector3.new(0, 3.5, 0))
check(until_(function() return tile.Material == Enum.Material.Neon or tile:FindFirstChildOfClass("Sound") ~= nil end, 1.5), "a tile rings")
-- The lines down.
for i, grip in CS:GetTagged("ZipLine") do
	put(grip.Position + Vector3.new(0, 0.6, 0)) use(grip:FindFirstChildOfClass("ProximityPrompt"))
	check(until_(function() return has("Zip") end, 1.5), "line " .. i .. " takes you")
	local low = math.huge
	local params = RaycastParams.new() params.FilterDescendantsInstances = { character }
	local hit
	while has("Zip") do local was = root.Position game:GetService("RunService").Heartbeat:Wait() local r = workspace:Raycast(was, root.Position - was + root.CFrame.LookVector, params) if r and r.Instance.CanCollide then hit = r.Instance:GetFullName() end end
	local d = (root.Position - grip:GetAttribute("To")) * Vector3.new(1, 0, 1)
	check(d.Magnitude < 8, string.format("line %d ends at its end, off by %.1f", i, d.Magnitude)) check(not hit, "line " .. i .. " runs through " .. tostring(hit))
	task.wait(0.8) check(human.Health > 0 and human.FloorMaterial ~= Enum.Material.Air, "line " .. i .. " puts you on your feet")
end
-- The wind lift reaches the square.
local base = Vector3.new(-150, require(RS.Shared.Land).height(-150, 20), 20)
local a, r = Plan.Lift.angle, Plan.Lift.r
put(Vector3.new(base.X + math.cos(a) * r, require(RS.Shared.Land).height(base.X + math.cos(a) * r, base.Z + math.sin(a) * r) + 5, base.Z + math.sin(a) * r))
check(until_(function() return root.Position.Y > base.Y + Plan.Ring.y + 6 end, 6), "the wind lifts you above the square")
local stop = os.clock() + 4
while os.clock() < stop and human.FloorMaterial == Enum.Material.Air or os.clock() < stop - 3.4 do human:MoveTo(Vector3.new(base.X + math.cos(a) * 50, root.Position.Y, base.Z + math.sin(a) * 50)) task.wait() end
check(math.abs(root.Position.Y - base.Y - Plan.Ring.y) < 7 and human.FloorMaterial ~= Enum.Material.Air, "and you step onto its boards")
-- A game against the owl. Discs are answered by the server.
local g = CS:GetTagged("Four")[1]
put(g.Player1.Position + Vector3.new(0, 3, 0)) g.Player1:Sit(human) task.wait(0.8)
check(human.SeatPart == g.Player1 and g.Words.TextLabel.Text:find("red") ~= nil, "sitting down starts a game: " .. g.Words.TextLabel.Text)
check(has("Stamps") >= 1, "the square is stamped: " .. tostring(has("Stamps")))
human.Sit = false task.wait(0.5) -- or the next bot is still tied to the chair
workspace:SetAttribute("Market", string.format("%d ok, %d failed\n%s", good, bad, table.concat(out, "\n")))

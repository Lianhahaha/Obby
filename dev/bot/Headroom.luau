-- Run on the server: no leaf of any tree hangs at head height, no tree stands in a path or a nook, and none near the way
-- the sleigh flies out. Trees outside the woods may come down to 12 studs.
local Land = require(game.ReplicatedStorage.Shared.Land)
local low, kinds, worst, many, close = {}, {}, math.huge, 0, 0
for _, m in workspace.World.Woods:GetChildren() do
	if m:GetAttribute("Kind") == "tree" then
		many += 1 kinds[m.Name] = (kinds[m.Name] or 0) + 1
		local at = m:GetPivot().Position
		if Land.clear(at.X, at.Z) < 0 then close += 1 end
		for _, p in m:GetChildren() do
			if p.Name == "Leaves" or p.Name == "Needles" then
				local room = p.Position.Y - p.Size.Y / 2 - Land.height(p.Position.X, p.Position.Z)
				worst = math.min(worst, room)
				if room < 15 then table.insert(low, m.Name .. " " .. math.floor(room)) end
			end
		end
	end
end
local tall = 0
for _, m in workspace.World.Woods:GetChildren() do if m:GetAttribute("Kind") == "bush" then tall = math.max(tall, m:GetAttribute("Tall")) end end
local o = {} for k, n in kinds do table.insert(o, k .. " " .. n) end
local rest, under, lane, least = 0, {}, 0, math.huge
for _, m in workspace.World:GetDescendants() do
	if m:GetAttribute("Kind") == "tree" and m.Parent ~= workspace.World.Woods then
		rest += 1
		local at = m:GetPivot().Position
		if Land.pathDistance(at.X, at.Z) < 4 then close += 1 end
		for _, p in m:GetChildren() do
			if p:IsA("BasePart") and at.X > 137 and math.abs(p.Position.Z - 130) - math.min(p.Size.X, p.Size.Z) / 2 < 9 then lane += 1 end
			if p.Name == "Leaves" or p.Name == "Needles" then
				local room = p.Position.Y - p.Size.Y / 2 - Land.height(p.Position.X, p.Position.Z)
				least = math.min(least, room)
				if room < 12 then table.insert(under, string.format("%s %.0f at %.0f %.0f", m.Name, room, at.X, at.Z)) end
			end
		end
	end
end
local more = string.format("%d trees elsewhere, lowest leaf %.1f, %d under 12, %d parts in the sleigh's lane\n%s\n", rest, least, #under, lane, table.concat(under, ", ", 1, math.min(#under, 14)))
return more .. string.format("%d trees (%s), lowest leaf %.1f studs up, %d under 15, %d in the way, tallest bush %.1f\n%s", many, table.concat(o, ", "), worst, #low, close, tall, table.concat(low, ", ", 1, math.min(#low, 10)))

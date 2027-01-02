-- Run on the server: no leaf of any tree hangs at head height (12 studs), no tree stands in a path, and none near the way
-- the sleigh flies out.
local Land = require(game.ReplicatedStorage.Shared.Land)
local close = 0
local rest, under, lane, least = 0, {}, 0, math.huge
for _, m in workspace.World:GetDescendants() do
	if m:GetAttribute("Kind") == "tree" then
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
return string.format("%d trees, lowest leaf %.1f, %d under 12, %d in the way, %d parts in the sleigh's lane\n%s", rest, least, #under, close, lane, table.concat(under, ", ", 1, math.min(#under, 14)))

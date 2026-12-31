-- Run on the server: no leaf of any forest tree hangs below 15 studs over the ground, and no tree stands in a path or a nook.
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
return string.format("%d trees (%s), lowest leaf %.1f studs up, %d under 15, %d in the way, tallest bush %.1f\n%s", many, table.concat(o, ", "), worst, #low, close, tall, table.concat(low, ", ", 1, math.min(#low, 10)))

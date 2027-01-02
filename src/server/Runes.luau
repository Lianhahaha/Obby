--!strict
-- Runes cut into stone and wood.
local Build = require(script.Parent.Build)

local Runes = {}
local V = Vector3.new

-- The old alphabet as strokes: x1, y1, x2, y2. The box is 1 tall and 0.7 wide.
Runes.Letters = {
	{ { -0.2, 0, -0.2, 1 }, { -0.2, 0.45, 0.3, 0.72 }, { -0.2, 0.72, 0.3, 1 } },
	{ { -0.3, 0, -0.3, 1 }, { -0.3, 1, 0.3, 0.68 }, { 0.3, 0.68, 0.3, 0 } },
	{ { -0.2, 0, -0.2, 1 }, { -0.2, 0.8, 0.25, 0.5 }, { 0.25, 0.5, -0.2, 0.2 } },
	{ { -0.2, 0, -0.2, 1 }, { -0.2, 1, 0.3, 0.74 }, { -0.2, 0.7, 0.3, 0.44 } },
	{ { -0.25, 0, -0.25, 1 }, { -0.25, 1, 0.25, 0.75 }, { 0.25, 0.75, -0.25, 0.5 }, { -0.25, 0.5, 0.3, 0 } },
	{ { 0.25, 1, -0.2, 0.5 }, { -0.2, 0.5, 0.25, 0 } },
	{ { -0.32, 0, 0.32, 1 }, { -0.32, 1, 0.32, 0 } },
	{ { -0.3, 0, -0.3, 1 }, { 0.3, 0, 0.3, 1 }, { -0.3, 0.65, 0.3, 0.35 } },
	{ { 0, 0, 0, 1 }, { 0, 0.5, -0.32, 1 }, { 0, 0.5, 0.32, 1 } },
	{ { 0.22, 1, -0.22, 0.68 }, { -0.22, 0.68, 0.22, 0.34 }, { 0.22, 0.34, -0.22, 0 } },
	{ { 0, 0, 0, 1 }, { 0, 1, -0.32, 0.68 }, { 0, 1, 0.32, 0.68 } },
	{ { -0.32, 0, -0.32, 1 }, { 0.32, 0, 0.32, 1 }, { -0.32, 1, 0.32, 0 }, { -0.32, 0, 0.32, 1 } },
	{ { 0, 1, -0.3, 0.68 }, { 0, 1, 0.3, 0.68 }, { -0.3, 0.68, 0.3, 0 }, { 0.3, 0.68, -0.3, 0 } },
} :: { { { number } } }

-- Letter n on a face that looks out along its -Z: a dark groove, and a line in it that may shine. Gives back the lines.
function Runes.carve(parent: Instance, face: CFrame, tall: number, n: number, color: Color3, shines: boolean): { Part }
	local lines = {}
	for _, s in Runes.Letters[n % #Runes.Letters + 1] do
		local a, b = V(-s[1], s[2] - 0.5, 0) * tall, V(-s[3], s[4] - 0.5, 0) * tall
		local d = b - a
		local at = face * CFrame.new((a + b) / 2) * CFrame.Angles(0, 0, math.atan2(d.Y, d.X))
		local groove = Build.part(parent, "Groove", V(d.Magnitude + tall * 0.12, tall * 0.17, 0.1), at, Color3.fromRGB(26, 22, 34), Enum.Material.Slate)
		local line = Build.part(parent, "Rune", V(d.Magnitude + tall * 0.03, tall * 0.075, 0.14), at, color, if shines then Enum.Material.Neon else Enum.Material.Slate)
		for _, p in { groove, line } do
			p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		end
		table.insert(lines, line)
	end
	return lines
end

return Runes

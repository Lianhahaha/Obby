--!strict
-- Every path is paved: rows of cut stone with a course of brick along both edges, and stone circles where paths meet.
-- The stones lie on the ground that is really there, measured from above, and people walk on the ground under them.
local Land = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Land)
local Build = require(script.Parent.Build)

local Paving = {}
local V, C = Vector3.new, Color3.fromRGB
local HALF, ROW = 3.7, 2.2
local STONES = { C(142, 134, 126), C(128, 122, 117), C(154, 144, 132), C(118, 114, 112), C(136, 124, 112) }
local BRICKS = { C(120, 78, 62), C(108, 70, 58), C(132, 88, 68) }
local MOSS = C(92, 100, 70)

function Paving.build(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Paving"
	folder.Parent = parent
	local random = Random.new(515)
	local see = RaycastParams.new()
	see.FilterType = Enum.RaycastFilterType.Include
	see.FilterDescendantsInstances = { workspace.Terrain }
	local count = 0

	local function lay(x: number, z: number, look: Vector3, wide: number, long: number, color: Color3, material: Enum.Material, up: number)
		local high = Land.height(x, z)
		local hit = workspace:Raycast(V(x, high + 12, z), V(0, -24, 0), see)
		local at, normal = if hit then hit.Position else V(x, high, z), if hit then hit.Normal else Vector3.yAxis
		local right = look:Cross(normal).Unit
		local cf = CFrame.fromMatrix(at + normal * (up - 0.25), right, normal)
		if Land.wood(x, z) > -0.1 then
			color = color:Lerp(MOSS, random:NextNumber(0.1, 0.5))
		end
		local p = Build.part(folder, "Paver", V(wide, 0.5, long), cf, color, material)
		p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = false, false, false, false
		count += 1
		if count % 700 == 0 then
			task.wait()
		end
	end
	local function round(x: number, z: number, edge: number): boolean
		for _, r in Land.Rounds do
			if (x - r.x) ^ 2 + (z - r.z) ^ 2 < (r.rings * ROW + edge) ^ 2 then
				return true
			end
		end
		return false
	end

	for _, r in Land.Rounds do
		lay(r.x, r.z, V(0, 0, -1), 2.4, 2.4, STONES[4], Enum.Material.Slate, 0.16)
		for ring = 1, r.rings do
			local far = ring * ROW
			local n = math.floor(far * math.pi * 2 / 2.5)
			for i = 1, n do
				local a = (i + ring * 0.5) / n * math.pi * 2
				local out = V(math.cos(a), 0, math.sin(a))
				lay(r.x + out.X * far, r.z + out.Z * far, out, math.pi * 2 * (far + ROW / 2) / n - 0.06, ROW - 0.08, STONES[random:NextInteger(1, #STONES)], Enum.Material.Slate, 0.16 + (i % 2) * 0.04) -- as wide as the outer edge needs, so no soil shows between them
			end
		end
		local far = (r.rings + 0.5) * ROW + 0.45
		local n = math.floor(far * math.pi * 2 / 1.9)
		for i = 1, n do
			local a = i / n * math.pi * 2
			local out = V(math.cos(a), 0, math.sin(a))
			if Land.pathDistance(r.x + out.X * far, r.z + out.Z * far, 0) > HALF + 0.5 then -- 0: from the paths alone
				lay(r.x + out.X * far, r.z + out.Z * far, out, 1.8, 0.8, BRICKS[i % 3 + 1], Enum.Material.Brick, 0.24)
			end
		end
	end

	for n, curve in Land.Curves do
		-- Walk the whole curve in even steps, whatever its corners are.
		local points = curve.points
		local left, row = 0, 0
		for i = 1, #points - 1 do
			local a, b = V(points[i][1], 0, points[i][2]), V(points[i + 1][1], 0, points[i + 1][2])
			local long = (b - a).Magnitude
			local look = (b - a).Unit
			local right = V(-look.Z, 0, look.X)
			while left < long do
				local mid = a + look * left
				left += ROW
				row += 1
				local _, bank = Land.water(mid.X, mid.Z)
				if bank < 0.6 or Land.trail(mid.X, mid.Z) < 3 then
					continue
				end
				-- Three stones in a row, never with their joints in line with the row before.
				local first = ({ 2.1, 3.1, 2.6, 1.8 })[row % 4 + 1] + random:NextNumber(-0.2, 0.2)
				local second = 2.5 + random:NextNumber(-0.3, 0.3)
				local x = -HALF
				for _, wide in { first, second, HALF * 2 - first - second } do
					local p = mid + right * (x + wide / 2)
					x += wide
					local taken, over = round(p.X, p.Z, 0), round(p.X, p.Z, 2.4)
					for other = 1, n - 1 do -- where two paths meet, the one that was there first keeps its stones
						if taken then
							break
						end
						local c = Land.Curves[other]
						if p.X > c.low[1] - 4 and p.X < c.high[1] + 4 and p.Z > c.low[2] - 4 and p.Z < c.high[2] + 4 then
							local gap = Land.near(c, p.X, p.Z)
							taken = gap < HALF - 0.9 -- a little over the edge, so no soil shows; those stones lie lower
							over = over or gap < HALF + 1.3						end
					end
					if not taken then
						lay(p.X, p.Z, look, wide - 0.1, ROW - 0.1, STONES[random:NextInteger(1, #STONES)], Enum.Material.Slate, if over then 0.07 else 0.12 + random:NextNumber(0, 0.05))
					end
				end
				for _, s in { -1, 1 } do
					local p = mid + right * s * (HALF + 0.42)
					if not round(p.X, p.Z, 1.75) and Land.pathDistance(p.X, p.Z, n) > HALF + 0.3 then
						lay(p.X, p.Z, look, 0.8, ROW - 0.08, BRICKS[(row + s) % 3 + 1], Enum.Material.Brick, 0.24)
					end
				end
			end
			left -= long
		end
	end
	folder:SetAttribute("Count", count)
end

return Paving

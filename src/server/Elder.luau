--!strict
-- The tree of the old forest: a thick stem with flat sides that bends on its way up, boughs that run out into points, and
-- long feathered leaves in flat tiers. Each kind is cut once from simple pieces and then only copied, so a whole forest
-- of them costs hardly more to draw than one.
local Models = game:GetService("ServerStorage"):WaitForChild("Nature")

local Elder = {}
local V = Vector3.new
Elder.Kinds = 3

local function cut(first: BasePart, others: { BasePart }, cross: boolean): PartOperation
	first.Parent = workspace
	for _, p in others do
		p.Parent = workspace
	end
	local whole = (if cross then first:IntersectAsync(others :: any, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic) else first:UnionAsync(others :: any, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Automatic)) :: PartOperation
	first:Destroy()
	for _, p in others do
		p:Destroy()
	end
	whole.Parent = nil
	return whole
end

-- A piece of wood with six flat sides, from one point to another, thinner at its end.
local function limb(a: Vector3, b: Vector3, r0: number, r1: number, turn: number): BasePart
	local axis = (b - a).Unit
	a -= axis * r0 * 0.24 -- so no gap opens where the wood bends
	b += axis * r1 * 0.24
	local long = (b - a).Magnitude
	local side = if math.abs(axis.X) > 0.9 then V(0, 0, 1) else V(1, 0, 0)
	local right = (side - axis * side:Dot(axis)).Unit
	local at = CFrame.fromMatrix((a + b) / 2, right, axis) * CFrame.Angles(0, turn, 0)
	local slabs: { BasePart } = {}
	for k = 0, 2 do
		local face = at * CFrame.Angles(0, k * math.pi / 3, 0)
		local block = Instance.new("Part")
		block.Anchored, block.Size, block.CFrame = true, V(r1 * 2, long, r0 * 3), face
		local wedges: { BasePart } = {}
		for _, s in { -1, 1 } do
			local w = Instance.new("WedgePart")
			w.Anchored, w.Size = true, V(r0 * 3, long, r0 - r1)
			w.CFrame = face * CFrame.new(s * (r1 + (r0 - r1) / 2), 0, 0) * CFrame.Angles(0, -s * math.pi / 2, 0)
			table.insert(wedges, w)
		end
		table.insert(slabs, cut(block, wedges, false))
	end
	return cut(table.remove(slabs, 1) :: BasePart, slabs, true)
end

-- Low and round, about forty-five studs wide and thirty-two tall; Forest.luau scales it.
function Elder.make(kind: number): Model
	local random = Random.new(300 + kind * 17)
	local n = random
	local m = Instance.new("Model")
	m.Name = "Elder" .. kind
	m.WorldPivot = CFrame.new()
	m:SetAttribute("Kind", "tree")
	m:SetAttribute("Tall", 32)
	m:SetAttribute("Wide", 5.4)

	local lean = n:NextNumber(0, 6.28)
	local function out(angle: number, far: number, high: number): Vector3
		return V(math.cos(angle) * far, high, math.sin(angle) * far)
	end
	-- The stem leans one way, then the other.
	local knee, fork, top = out(lean, 1.3, 8), out(lean + 2.6, 1, 14), out(lean + 1.2, 1.6, 20.5)
	local wood: { BasePart } = {
		limb(V(0, -2, 0), out(lean, 0.3, 2), 3.3, 2.5, 0.2),
		limb(out(lean, 0.3, 2), knee, 2.5, 2.05, 0.2),
		limb(knee, fork, 2.05, 1.6, 0.3),
		limb(fork, top, 1.6, 0.8, 0.1),
		limb(top, top + out(lean + 3.4, 1.8, 5), 0.8, 0.14, 0.1),
	}
	local tufts: { { any } } = { { top + V(0, 4.5, 0), 21, 0, 0.1 }, { top + V(0, 8.5, 0), 14, 0, 0.1 } } -- where, how wide, which way it leans out and how far
	for i = 0, 2 do
		local a = lean + i * 2.1
		table.insert(tufts, { top + out(a, 4.5, 3.6), 19, a, 0.5 })
	end
	local boughs = 5
	for i = 1, boughs do
		local a = lean + 0.9 + i * 6.283 / boughs + n:NextNumber(-0.25, 0.25)
		local low = 10.5 + i * 1.6
		local from = if low < 14 then knee:Lerp(fork, (low - 8) / 6) else fork:Lerp(top, (low - 14) / 6.5)
		local thick = 1.25 - i * 0.09
		local elbow = from + out(a, n:NextNumber(6.5, 8), n:NextNumber(4.2, 5.8))
		local tip = elbow + out(a + n:NextNumber(-0.5, 0.5), n:NextNumber(2, 4), n:NextNumber(4, 5.5))
		table.insert(wood, limb(from, elbow, thick, thick * 0.72, i))
		table.insert(wood, limb(elbow, tip, thick * 0.72, 0.12, i))
		table.insert(tufts, { elbow + out(a, 1.8, 5.8), n:NextNumber(17, 20), a, 0.5 })
		table.insert(tufts, { tip + out(a, 1, 0.5), n:NextNumber(17, 20), a, 0.6 })
	end
	local first = table.remove(wood, 1) :: BasePart
	local trunk = cut(first, wood, false)
	trunk.Name = "Trunk"
	trunk.UsePartColor = true
	trunk.Color, trunk.Material, trunk.MaterialVariant = Color3.fromRGB(206, 150, 112), Enum.Material.Wood, "Bark"
	trunk.Anchored, trunk.CanCollide, trunk.CanTouch, trunk.CanQuery = true, false, false, false
	trunk.Parent = m

	local from = (Models:FindFirstChild("FernTall") :: Model):FindFirstChild("Leaves") :: MeshPart
	for i, t in tufts do
		local p = from:Clone()
		p.Name = "Leaves"
		p.Size = from.Size * (t[2] / math.max(from.Size.X, from.Size.Z)) * V(1, 0.9, 1)
		-- Each tuft leans outward: its upper leaves reach for the light, the lower ones hang.
		p.CFrame = CFrame.new(t[1]) * CFrame.Angles(0, -t[3], 0) * CFrame.Angles(0, 0, -t[4]) * CFrame.Angles(0, i * 2.4, 0)
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
		local skin = p:FindFirstChildOfClass("SurfaceAppearance") :: any
		skin.Color = Color3.fromRGB(226, 226, 140)
		p.Parent = m
	end
	return m
end

return Elder

--!strict
-- The bench of the village. It stands in the fairy court and on the square.
local CollectionService = game:GetService("CollectionService")
local Build = require(script.Parent.Build)
local Fairy = require(script.Parent.Fairy)

local V, C = Vector3.new, Color3.fromRGB
local part, rod, ball, egg, small = Build.part, Build.rod, Build.ball, Build.egg, Fairy.small
local wood, metal, cloth = Enum.Material.Wood, Enum.Material.Metal, Enum.Material.SmoothPlastic
local HONEY, WALNUT, BRASS = C(186, 152, 112), C(88, 66, 54), C(196, 154, 86)

-- A long settle for three: a back of broad boards under a bowed rail, arms, and legs that stand a little apart.
-- Looks along -Z. What people could walk through is solid: the seat and the lowest board of the back.
export type Look = { tag: string?, left: Color3?, right: Color3? }
local WIDE = 9.6
local function settle(m: Instance, at: CFrame, random: Random, look: Look?)
	local L: Look = look or {}
	local half = WIDE / 2
	local function tone(): Color3
		return WALNUT:Lerp(HONEY, random:NextNumber(0.12, 0.3))
	end
	local board = part(m, "Seat", V(WIDE, 0.24, 2.3), at * CFrame.new(0, 1.42, 0), tone(), wood)
	board.CanTouch, board.CastShadow = false, false
	small(rod(m, "Seat", at * V(-half, 1.42, -1.15), at * V(half, 1.42, -1.15), 0.24, board.Color, wood))
	small(part(m, "Inlay", V(WIDE - 1.2, 0.07, 0.06), at * CFrame.new(0, 1.2, -1.02), BRASS, metal))
	for i = -1, 1 do
		small(part(m, "Cushion", V(2.94, 0.26, 1.9), at * CFrame.new(i * 3.02, 1.67, 0), Fairy.Cream, cloth))
		small(rod(m, "Cushion", at * V(i * 3.02 - 1.47, 1.67, -0.95), at * V(i * 3.02 + 1.47, 1.67, -0.95), 0.26, Fairy.Cream, cloth))
		local seat = Build.seat(m, "Sit", at * CFrame.new(i * 3.02, 1.85, -0.1), V(2, 0.2, 1.7))
		if L.tag then
			CollectionService:AddTag(seat, L.tag)
		end
	end
	local back = at * CFrame.new(0, 1.5, 1.08) * CFrame.Angles(math.rad(10), 0, 0)
	for i = 0, 2 do
		local plank = part(m, "Back", V(WIDE - 0.3, 0.64, 0.15), back * CFrame.new(0, 0.5 + i * 0.7, 0), tone(), wood)
		plank.CanTouch, plank.CastShadow, plank.CanCollide = false, i == 1, i == 0
	end
	local last: Vector3? = nil
	for i = -4, 4 do
		local x = i / 4 * (half - 0.1)
		local p = back * V(x, 2.5 + 0.46 * (1 - (i / 4) ^ 2), 0.04)
		if last then
			small(rod(m, "Rail", last, p, 0.27, WALNUT, wood))
			small(ball(m, "Rail", p, if i == 4 then 0.36 else 0.27, if i == 4 then BRASS else WALNUT, if i == 4 then metal else wood))
		else
			small(ball(m, "Rail", p, 0.36, BRASS, metal))
		end
		if math.abs(i) == 4 or i == 0 then
			small(rod(m, "Post", back * V(x, -0.3, 0.14), p, 0.24, WALNUT, wood))
		elseif i % 2 == 0 then
			small(rod(m, "Post", back * V(x, 2.1, 0.04), p, 0.12, BRASS, metal))
		end
		last = p
	end
	for _, side in { -1, 1 } do
		local x = side * (half - 0.05)
		small(rod(m, "Arm", at * V(x, 1.4, -0.92), at * V(x, 2.66, -0.98), 0.24, WALNUT, wood))
		small(part(m, "Arm", V(0.46, 0.17, 2.5), at * CFrame.new(x, 2.78, 0.12) * CFrame.Angles(math.rad(-3), 0, 0), board.Color, wood))
		small(rod(m, "Arm", at * V(x - 0.23, 2.71, -1.13), at * V(x + 0.23, 2.71, -1.13), 0.2, BRASS, metal))
		local pillow = at * CFrame.new(side * 3.7, 2.38, 0.66) * CFrame.Angles(math.rad(14), side * -0.2, side * 0.12)
		local color = if side < 0 then L.left or Fairy.Teal else L.right or C(176, 124, 70)
		small(part(m, "Pillow", V(1.3, 1.12, 0.2), pillow, color, cloth))
		small(egg(m, "Pillow", V(1.5, 1.3, 0.56), pillow, color, cloth))
		for _, z in { -1, 1 } do
			local top, foot = at * V(side * (half - 0.7), 1.34, z * 0.78), at * V(side * (half - 0.38), 0.02, z * 1.08)
			small(rod(m, "Leg", top, foot, 0.27, WALNUT, wood))
			small(rod(m, "Tip", foot:Lerp(top, 0.18), foot, 0.3, BRASS, metal))
		end
	end
end

return settle

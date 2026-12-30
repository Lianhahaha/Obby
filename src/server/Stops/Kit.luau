--!strict
-- What every stop shares. A stop is played toward -Z. The sleigh parks behind the entry.
local Build = require(script.Parent.Parent.Build)

local Kit = {}

export type Game = {
	players: () -> { Player }, -- still playing
	root: (Player) -> BasePart?,
	out: (Player, string) -> (), -- lost: back to the sleigh
	safe: (Player) -> (), -- made it: waits, cannot lose any more
	tell: (string, string, number) -> (), -- title, rule, seconds on the clock
	sound: (string, number) -> (),
}
export type Stop = {
	name: string,
	rule: string,
	build: (Model, CFrame) -> (),
	play: (Model, CFrame, Game) -> (),
}

local ICE_LIGHT = Color3.fromRGB(150, 196, 255)
Kit.Cold = ICE_LIGHT

function Kit.snow(parent: Instance, size: Vector3, cf: CFrame): Part
	return Build.part(parent, "Snow", size, cf, Build.Snow, Enum.Material.Snow)
end

-- A tree with nothing left on it. None grows in the lane where the sleigh lands and leaves.
function Kit.bareTree(parent: Instance, origin: CFrame, spot: Vector3, height: number, random: Random)
	if spot.Z > 42 and spot.Z < 82 then
		return
	end
	local at = origin * spot
	local dark = Color3.fromRGB(44, 42, 54)
	local function limb(from: Vector3, direction: Vector3, length: number, width: number, depth: number)
		local to = from + direction * length
		Build.rod(parent, "Bare", from, to, width, dark, Enum.Material.Wood).CanCollide = depth == 3
		if depth == 0 then
			return
		end
		for _ = 1, 2 do
			limb(to, (direction + random:NextUnitVector() * 0.75 + Vector3.new(0, 0.25, 0)).Unit, length * 0.68, width * 0.6, depth - 1)
		end
	end
	limb(at - Vector3.new(0, 1, 0), Vector3.yAxis, height * 0.36, height * 0.05, 3)
end

-- The same lamp again and again, until the fog takes it.
function Kit.lampRows(parent: Instance, origin: CFrame, x: number, from: number, to: number, step: number)
	for z = from, to, -step do
		for _, side in { -1, 1 } do
			Build.lamp(parent, origin * CFrame.new(side * x, 0, z), 11, ICE_LIGHT, 38)
		end
	end
end

-- Where players stand when they step off the sleigh.
function Kit.entry(origin: CFrame, index: number): CFrame
	local column, row = (index - 1) % 7, (index - 1) // 7
	return origin * CFrame.new((column - 3) * 4.5, 3.5, 36 + row * 5)
end

return Kit

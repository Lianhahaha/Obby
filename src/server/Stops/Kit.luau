--!strict
-- What every stop shares. A stop is played toward -Z. The sleigh parks behind the entry.
local Build = require(script.Parent.Parent.Build)
local Forest = require(script.Parent.Parent.Forest)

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

local LAMP = Color3.fromRGB(255, 206, 140)
Kit.Lamp = LAMP
local GRASS = Color3.fromRGB(74, 100, 72)

-- Flat meadow. The part is what people stand on; real grass grows just under and through it.
function Kit.grass(parent: Instance, size: Vector3, cf: CFrame): Part
	local p = Build.part(parent, "Meadow", size, cf, GRASS, Enum.Material.Grass)
	return p
end

-- Roblox draws land half a cell above what is filled, so this ends level with the meadow.
function Kit.blades(middle: CFrame, x: number, z: number)
	workspace.Terrain:FillBlock(middle * CFrame.new(0, -4.8, 0), Vector3.new(x, 6, z), Enum.Material.Grass)
end

-- None grows in the lane where the sleigh lands and leaves.
function Kit.tree(parent: Instance, origin: CFrame, spot: Vector3, random: Random)
	if spot.Z > 40 and spot.Z < 84 then
		return
	end
	Forest.any(parent, origin * spot, random, true)
end

-- The same lamp again and again, until the fog takes it.
function Kit.lampRows(parent: Instance, origin: CFrame, x: number, from: number, to: number, step: number)
	for z = from, to, -step do
		for _, side in { -1, 1 } do
			Build.lamp(parent, origin * CFrame.new(side * x, 0, z), 11, LAMP, 38)
		end
	end
end

-- Where players stand when they step off the sleigh.
function Kit.entry(origin: CFrame, index: number): CFrame
	local column, row = (index - 1) % 7, (index - 1) // 7
	return origin * CFrame.new((column - 3) * 4.5, 3.5, 36 + row * 5)
end

return Kit

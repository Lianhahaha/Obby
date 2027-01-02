-- Writes the heights of the land into dev/far/heights.json. Run from the top folder.
local fs, serde, process = require("@lune/fs"), require("@lune/serde"), require("@lune/process")
local Land = require("../../src/shared/Land")
local STEP, HALF, out = 10, 800, {}
for i = 0, HALF * 2 / STEP do
	for k = 0, HALF * 2 / STEP do table.insert(out, math.round(Land.height(i * STEP - HALF, k * STEP - HALF) * 100) / 100) end
end
fs.writeFile("dev/far/heights.json", serde.encode("json", out))

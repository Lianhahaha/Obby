--!strict
-- What a player can choose in the settings. The first value is not the default; "start" is. No Roblox types, so tests can read it.
export type Option = { id: string, name: string, start: string, values: { string }, words: { string } }
local Options = {}
Options.List = {
	{ id = "graphics", name = "Graphics", start = "auto", values = { "auto", "0", "1", "2", "3" }, words = { "Auto", "Potato", "Low", "Medium", "High" } },
	{ id = "music", name = "Music", start = "full", values = { "off", "soft", "full" }, words = { "Off", "Soft", "Full" } },
	{ id = "sounds", name = "Wind, birds and bells", start = "full", values = { "off", "soft", "full" }, words = { "Off", "Soft", "Full" } },
	{ id = "sway", name = "Trees and grass move", start = "on", values = { "off", "on" }, words = { "Off", "On" } },
	{ id = "wings", name = "Fairies and butterflies", start = "on", values = { "off", "on" }, words = { "Off", "On" } },
} :: { Option }

function Options.find(id: unknown): Option?
	for _, o in Options.List do
		if o.id == id then
			return o
		end
	end
	return nil
end

-- Whether this is something the menu could have sent.
function Options.fits(id: unknown, value: unknown): boolean
	local o = Options.find(id)
	return o ~= nil and type(value) == "string" and table.find(o.values, value) ~= nil
end

return Options

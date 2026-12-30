--!strict
-- Every number the game is tuned with. No Roblox types here, so tests can read it outside Studio.
return {
	-- Movement
	WalkSpeed = 16,
	SprintSpeed = 23,
	JumpHeight = 7.2,
	Gravity = 110,

	-- Land
	HalfSize = 800, -- studs from the middle to the edge of the terrain
	PlayRadius = 620, -- the invisible wall
	WaterLevel = -2,

	-- The sun sets toward -X. Looking = how much of the camera's flat direction points at it.
	LookSwitch = 0.06, -- dead zone around side-on, so the stones do not flicker
	LetGoDelay = 0.25, -- a stone that stops being real still holds this long

	-- The shared sun: 1 is high gold, 0 is the horizon
	SunHighClock = 17.15,
	SunLowClock = 17.8,
	BlueClock = 18.3,
	SunsetSeconds = 600,
	BlueHourSeconds = 60,
	LanternLift = 0.12,

	-- Updrafts
	LiftSpeed = 30,
	LiftRadius = 7,

	-- The kite
	GlideFall = -7,
	GlideSpeed = 30,

	Sounds = {
		Wind = "rbxassetid://5799870105",
		Birds = "rbxassetid://9112779493",
		Crickets = "rbxassetid://9112764573",
		Music = "rbxassetid://138251139320432",
		Lantern = "rbxassetid://9119447936",
	},

	Lines = {
		"You came further than you think.",
		"Nobody is waiting for you to hurry.",
		"The way back is lit too.",
		"You can look away. It will still be there.",
		"Some things only hold you in the dark.",
		"That was a hard one. Sit down a minute.",
		"The wind was going your way after all.",
		"Look how small the hill is from here.",
		"There. The whole field saw you do it.",
	},
}

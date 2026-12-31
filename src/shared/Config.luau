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

	-- The glow is toward -X. Looking = how much of the camera's flat direction points at it.
	LookSwitch = 0.06, -- dead zone around side-on, so the stones do not flicker
	LetGoDelay = 0.25, -- a stone that stops being real still holds this long

	-- The sleigh
	BoardSeconds = 20,
	StopsPerTrip = 3,
	TreeLightsAtStart = 44,

	-- Updrafts
	LiftSpeed = 30,
	LiftRadius = 7,

	-- Gliding
	GlideFall = -7,
	GlideSpeed = 30,

	-- Flying, switched on and off with F or the Fly button. Not in the games.
	FlySpeed = 46,
	FlyFast = 85, -- while running
	FlyTop = 330, -- the invisible wall is a little higher

	Sounds = {
		Wind = "rbxassetid://5799870105",
		Crickets = "rbxassetid://9112764573",
		Music = "rbxassetid://126051579124506",
		Lantern = "rbxassetid://9119447936",
		Bells = "rbxassetid://9114826222",
		Birds = "rbxassetid://9119383684",
		Splash = "rbxassetid://9120585252",
		Portal = "rbxassetid://9125647212",
	},

	Lines = {
		"You came further than you think.",
		"The way back is lit too.",
		"There. The whole field saw you do it.",
	},
}

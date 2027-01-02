--!strict
-- The sleigh: wait for riders, fly, stop somewhere, play, fly on, come home.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Flight = require(Shared.Flight)
local Land = require(Shared.Land)
local SleighModel = require(script.Parent.SleighModel)
local Progress = require(script.Parent.Progress)
local Stops = script.Parent.Stops
local Near = require(script.Parent.Near)
local Kit = require(Stops.Kit)

local Trip = {}

local STOPS: { Kit.Stop } = { require(Stops.SilentNight), require(Stops.LilyPond), require(Stops.WarmHouse), require(Stops.TheSlope) }

type Rider = { character: Model, seat: Seat, survived: number, state: "in" | "out" | "safe" }

local sleigh: Folder
local seats: { Seat } = {}
local riders: { [Player]: Rider } = {}
local tellOne: RemoteEvent

local function origin(index: number): CFrame
	return CFrame.new(12000, 420, (index - 2.5) * 1700)
end

local function dockAt(index: number): CFrame
	-- Parked along the back of the stop, looking toward -X.
	local p = origin(index) * CFrame.new(34, 0, 62)
	return CFrame.lookAt(p.Position, p.Position - Vector3.xAxis)
end

local function set(values: { [string]: any })
	for key, value in values do
		sleigh:SetAttribute(key, value)
	end
end

local function tell(title: string, rule: string, seconds: number)
	set({ Title = title, Rule = rule, EndsAt = workspace:GetServerTimeNow() + seconds, Length = seconds })
end

local function park(dock: CFrame)
	for index = 1, #Flight.Cars do
		(sleigh:FindFirstChild("Car" .. index) :: Model):PivotTo(Flight.parked(dock, index))
	end
end

local function humanoidOf(character: Model?): Humanoid?
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

-- A rider who left, died or came back as a new character is no longer on the trip.
local function present(player: Player): Rider?
	local rider = riders[player]
	if not rider then
		return nil
	end
	local humanoid = humanoidOf(rider.character)
	if player.Parent ~= Players or player.Character ~= rider.character or not humanoid or humanoid.Health <= 0 then
		riders[player] = nil
		if player.Parent == Players then
			player:SetAttribute("Riding", false)
		end
		return nil
	end
	return rider
end

local function sit(rider: Rider)
	local humanoid = humanoidOf(rider.character)
	if humanoid and rider.seat.Occupant ~= humanoid then
		rider.seat.Disabled = false
		rider.seat:Sit(humanoid)
	end
end

local function stand(rider: Rider, spot: CFrame)
	local humanoid = humanoidOf(rider.character)
	local weld = rider.seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
	rider.seat.Disabled = true
	if humanoid then
		humanoid.Sit = false
	end
	task.delay(0.15, function()
		if rider.character.Parent then
			rider.character:PivotTo(spot)
		end
	end)
end

local function fly(from: CFrame, to: CFrame, first: number, second: number, home: boolean, title: string, rule: string)
	for _, seat in seats do
		seat.Disabled = seat.Occupant == nil
	end
	set({ From = from, To = to, FirstLeg = first, SecondLeg = second, FromHome = home, Start = workspace:GetServerTimeNow() })
	set({ Phase = "flying" })
	for player in riders do
		Near.ask(player, to.Position)
	end
	tell(title, rule, first + second)
	task.wait(first + second - 0.5)
	park(to)
	task.wait(0.5)
	set({ Phase = "parked", Dock = to })
	task.wait(0.4)
end

local function playStop(index: number)
	local stop = STOPS[index]
	local place = (workspace:FindFirstChild("Stops") :: Instance):FindFirstChild(stop.name) :: Model
	local here = origin(index)

	local count = 0
	for player in riders do
		local rider = present(player)
		if rider then
			count += 1
			rider.state = "in"
			stand(rider, Kit.entry(here, count))
		end
	end
	set({ Phase = "stop", Stop = stop.name })
	tell(stop.name, stop.rule, 6)
	task.wait(6)

	local function playing(): { Player }
		local list = {}
		for player in riders do
			local rider = present(player)
			if rider and rider.state == "in" then
				table.insert(list, player)
			end
		end
		return list
	end
	local game_: Kit.Game = {
		players = playing,
		root = function(player)
			local character = player.Character
			return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
		end,
		out = function(player, reason)
			local rider = present(player)
			if rider and rider.state == "in" then
				rider.state = "out"
				tellOne:FireClient(player, reason, 5)
				sit(rider)
			end
		end,
		safe = function(player)
			local rider = present(player)
			if rider and rider.state == "in" then
				rider.state = "safe"
				rider.survived += 1
				tellOne:FireClient(player, "You made it. One gift for the tree.", 5)
				Progress.gift(player, 1)
			end
		end,
		tell = tell,
		sound = function(name, volume)
			-- Bells are a level that stays; the others are counted, so the same one can play again.
			set({ ["Sound" .. name] = if name == "Bells" then volume else (sleigh:GetAttribute("Sound" .. name) or 0) :: number + 1 })
		end,
	}
	local ok, problem = pcall(stop.play, place, here, game_)
	if not ok then
		warn("[Trip] " .. stop.name .. ": " .. tostring(problem))
	end
	set({ SoundBells = 0 })
	tell("Back to the sleigh", "It leaves with everybody.", 5)
	task.wait(5)
	for player in riders do
		local rider = present(player)
		if rider then
			sit(rider)
		end
	end
	task.wait(0.6)
end

local function trip()
	-- Wait at home until somebody is sitting in it.
	local home = Flight.home()
	riders = {}
	park(home)
	for _, seat in seats do
		seat.Disabled = false
	end
	set({ Phase = "waiting", Dock = home, Title = "", Rule = "", EndsAt = 0 })
	local board = (workspace:GetAttribute("BoardSeconds") or Config.BoardSeconds) :: number
	local leaves: number? = nil
	while true do
		task.wait(0.2)
		local taken = 0
		for _, seat in seats do
			if seat.Occupant then
				taken += 1
			end
		end
		set({ Aboard = taken })
		if taken == 0 then
			if leaves then
				leaves = nil
				set({ Title = "", Rule = "", EndsAt = 0 })
			end
		elseif not leaves then
			leaves = os.clock() + board
			tell("Leaving soon", "Call your friends over. There is room.", board)
		elseif os.clock() > leaves or taken == #seats then
			break
		end
	end

	for _, seat in seats do
		local occupant = seat.Occupant
		local player = if occupant then Players:GetPlayerFromCharacter(occupant.Parent :: Model) else nil
		if player then
			riders[player] = { character = player.Character :: Model, seat = seat, survived = 0, state = "in" }
			player:SetAttribute("Riding", true)
		end
	end

	local order = {}
	for i = 1, #STOPS do
		order[i] = i
	end
	Random.new():Shuffle(order)
	local only = workspace:GetAttribute("OnlyStop") :: number? -- tests play one stop again and again
	if only then
		order = table.create(#STOPS, only)
	end
	local amount = (workspace:GetAttribute("StopsPerTrip") or Config.StopsPerTrip) :: number
	local from, atHome = home, true
	for n = 1, amount do
		local index = order[n]
		fly(from, dockAt(index), if atHome then 13 else 5, 7, atHome, "Next stop", STOPS[index].name)
		playStop(index)
		from, atHome = dockAt(index), false
		if next(riders) == nil then
			break
		end
	end
	fly(from, home, 5, 7, false, "Going home", "Look for the tree.")
	local row = 0
	for player in riders do
		local rider = present(player)
		if rider then
			row += 1
			stand(rider, home * CFrame.new(-14, 4, 6 + row * 4))
			player:SetAttribute("Riding", false)
			tellOne:FireClient(player, string.format("You survived %d of %d stops.", rider.survived, amount), 7)
		end
	end
	task.wait(1.5)
end

-- On hold: the sleigh stands in its place to be looked at. Nobody can sit in it, and no stop is built.
local function rest()
	sleigh = SleighModel.build(workspace, Flight.home())
	for _, item in sleigh:GetDescendants() do
		if item:IsA("Seat") then
			item.Disabled = true
		end
	end
	set({ Phase = "closed", Dock = Flight.home(), Title = "", Rule = "", EndsAt = 0 })
end

function Trip.run()
	tellOne = Instance.new("RemoteEvent")
	tellOne.Name = "Tell"
	tellOne.Parent = ReplicatedStorage

	if not Config.SleighOpen then
		rest()
		return
	end
	local places = Instance.new("Folder")
	places.Name = "Stops"
	places.Parent = workspace
	for i, stop in STOPS do
		local place = Instance.new("Model")
		place.Name = stop.name
		stop.build(place, origin(i))
		place.Parent = places
		task.wait()
	end

	sleigh = SleighModel.build(workspace, Flight.home())
	for _, item in sleigh:GetDescendants() do
		if item:IsA("Seat") then
			table.insert(seats, item)
		elseif item:IsA("ProximityPrompt") then
			local car = item:FindFirstAncestorOfClass("Model") :: Model
			item.Triggered:Connect(function(player)
				local humanoid = humanoidOf(player.Character)
				if sleigh:GetAttribute("Phase") ~= "waiting" or not humanoid or humanoid.Sit then
					return
				end
				-- This cart first, then any free seat.
				for _, inside in { true, false } do
					for _, seat in seats do
						if seat:IsDescendantOf(car) == inside and not seat.Occupant then
							seat:Sit(humanoid)
							return
						end
					end
				end
			end)
		end
	end
	task.spawn(function()
		while true do
			local ok, problem = pcall(trip)
			if not ok then
				warn("[Trip] " .. tostring(problem))
				for player, rider in riders do
					if present(player) then
						stand(rider, CFrame.new(Land.Spawn.x, Land.height(Land.Spawn.x, Land.Spawn.z) + 4, Land.Spawn.z))
						player:SetAttribute("Riding", false)
					end
				end
				task.wait(3)
			end
		end
	end)
end

return Trip

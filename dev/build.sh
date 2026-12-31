#!/usr/bin/env bash
# Builds the game, and a second copy that plays itself for testing.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
lune run tests/courses.luau
rojo sourcemap default.project.json -o sourcemap.json
rojo build default.project.json -o build/LastLight.rbxlx
python3 - <<'P'
import json, os
d = json.load(open("default.project.json"))
t = d["tree"]
d["name"] = "Last Light Test"
t["Workspace"]["$attributes"]["AutoTest"] = True
if os.environ.get("SHOTS"):
    t["Workspace"]["$attributes"]["ShotsOnly"] = True
if os.environ.get("SHOTS") == "views":
    t["Workspace"]["$attributes"]["Trips"] = False
if os.environ.get("VIEWS"):
    t["Workspace"]["$attributes"]["OnlyViews"] = os.environ["VIEWS"]
if os.environ.get("SHOTS") == "trips":
    t["Workspace"]["$attributes"]["Views"] = False
if os.environ.get("SHOTS", "").isdigit():
    # One stop, four times: a single win or loss says little about a game with luck in it.
    t["Workspace"]["$attributes"].update(Views=False, OnlyStop=int(os.environ["SHOTS"]))
t["Workspace"]["$attributes"].update(BoardSeconds=4, StopsPerTrip=4)
t["ServerScriptService"]["Judge"] = {"$path": "dev/bot/Judge.server.luau"}
t["StarterPlayer"]["StarterPlayerScripts"]["Bot"] = {"$path": "dev/bot/Bot.client.luau"}
json.dump(d, open("test.project.json", "w"))
P
rojo build test.project.json -o build/LastLightRobot.rbxlx
rm test.project.json
rojo build dev/plugin.project.json -o build/LastLightDev.rbxm

"""Presses the keys a player presses to fly, in the running game, and checks where the body goes."""
import sys, time
from live import call, run
def keys(*steps):
    out = []
    for kind, key in steps:
        out.append({"action": "wait", "wait_time_ms": key} if kind == "wait" else {"action": kind, "key_code": key})
    call("user_keyboard_input", 30, datamodel_type="Client", actions=out)
def at():
    s = run("local p=game.Players.LocalPlayer local r=p.Character.HumanoidRootPart return string.format('%.2f %.2f %.2f %d %d', r.Position.X, r.Position.Y, r.Position.Z, p:GetAttribute('Flying') and 1 or 0, p.Character.Humanoid.FloorMaterial~=Enum.Material.Air and 1 or 0)", "Client", 10)
    return [float(v) for v in s.split()[:5]]
def put(x, y, z, pitch):
    run(f"local p=game.Players.LocalPlayer p.Character:PivotTo(CFrame.new({x},{y},{z})) local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Custom c.CFrame=CFrame.lookAt(Vector3.new({x+14},{y-14*pitch+2},{z}),Vector3.new({x},{y+2},{z})) task.wait(1) return 1", "Client", 10)
bad = 0
def say(name, fine, more):
    global bad
    bad += not fine
    print("ok  " if fine else "FAIL", name, more)
put(70, 14, 0, 0)
a = at(); keys(("keyPress", "F"), ("wait", 1800)); b = at(); time.sleep(1.5); c = at()
say("F takes off", b[3] == 1 and b[1] > a[1] + 5, f"{b[1] - a[1]:.1f} up")
say("and hovers", abs(c[1] - b[1]) < 0.3, f"drifts {c[1] - b[1]:.2f}")
keys(("keyDown", "W"), ("wait", 1500), ("keyUp", "W")); d = at()
way = ((d[0] - c[0]) ** 2 + (d[2] - c[2]) ** 2) ** 0.5
say("W flies ahead", way > 35, f"{way:.0f} studs")
keys(("keyDown", "LeftShift"), ("keyDown", "W"), ("wait", 1500), ("keyUp", "W"), ("keyUp", "LeftShift")); e = at()
fast = ((d[0] - e[0]) ** 2 + (d[2] - e[2]) ** 2) ** 0.5
say("Shift flies faster", fast > way * 1.3, f"{fast:.0f} studs")
keys(("keyDown", "Space"), ("wait", 1000), ("keyUp", "Space")); f = at()
say("Space rises", f[1] > e[1] + 20, f"{f[1] - e[1]:.0f} up")
keys(("keyDown", "C"), ("wait", 1000), ("keyUp", "C")); g = at()
say("C sinks", g[1] < f[1] - 20, f"{g[1] - f[1]:.0f}")
put(70, 40, 0, 0); keys(("keyDown", "C"), ("wait", 1800), ("keyUp", "C")); h = at()
say("touching the ground ends it", h[3] == 0 and h[4] == 1, h)
keys(("keyDown", "W"), ("wait", 1000), ("keyUp", "W")); i = at()
say("and one walks again", 6 < abs(i[0] - h[0]) + abs(i[2] - h[2]) < 45 and i[4] == 1, i)
keys(("keyPress", "F"), ("wait", 1200), ("keyPress", "F"), ("wait", 2500)); j = at()
say("F twice: up, then down on one's feet", j[3] == 0 and j[4] == 1, j)
print(bad, "failed")

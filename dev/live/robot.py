"""Plays the whole game with the robot in the open window, prints what it found, and takes the robot out again."""
import sys, time
from live import ROOT, call, quote, run, shot, text

OUT = "game:GetService('ServerScriptService'):FindFirstChild('Judge')", "game:GetService('StarterPlayer').StarterPlayerScripts:FindFirstChild('Bot')"
NAMES = "AutoTest BoardSeconds StopsPerTrip Views".split()
def clean():
    return run("for _, s in { %s, %s } do s:Destroy() end for _, n in { '%s' } do workspace:SetAttribute(n, nil) end return 'robot out'" % (OUT[0] + " or Instance.new('Folder')", OUT[1] + " or Instance.new('Folder')", "', '".join(NAMES)))
clean()
run("local a = Instance.new('Script') a.Name = 'Judge' a.Source = %s a.Parent = game:GetService('ServerScriptService') local b = Instance.new('LocalScript') b.Name = 'Bot' b.Source = %s b.Parent = game:GetService('StarterPlayer').StarterPlayerScripts" % (quote((ROOT / "dev/bot/Judge.server.luau").read_text()), quote((ROOT / "dev/bot/Bot.client.luau").read_text())))
run("workspace:SetAttribute('AutoTest', true) workspace:SetAttribute('BoardSeconds', 4) workspace:SetAttribute('StopsPerTrip', 4) workspace:SetAttribute('Views', %s)" % ("true" if "views" in sys.argv else "false"))
call("start_stop_play", 90, is_start=True)
seen, begin = set(), time.time()
try:
    while time.time() - begin < 900:
        time.sleep(4)
        try: lines = text(call("get_console_output", 20)).split("\n")
        except SystemExit: continue
        for l in lines:
            if ("[LastLight]" in l or "rror" in l) and l not in seen:
                seen.add(l)
                print(f"{time.time() - begin:4.0f}", l[:230], flush=True)
        if any("RESULT" in l for l in seen): break
finally:
    try: call("start_stop_play", 60, is_start=False)
    except SystemExit: pass
    time.sleep(3)
    print(clean())

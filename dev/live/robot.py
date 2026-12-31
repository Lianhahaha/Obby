"""Plays the whole game with the robot in the open window, prints what it found, and takes the robot out again."""
import sys, time
from live import ROOT, call, play, quote, run, text

OUT = "game:GetService('ServerScriptService'):FindFirstChild('Judge')", "game:GetService('StarterPlayer').StarterPlayerScripts:FindFirstChild('Bot')"
NAMES = "AutoTest BoardSeconds StopsPerTrip Views".split()
# Studio keeps the log of earlier runs, so every run signs its own lines.
TAG = "[LastLight %d]" % time.time()
def bot(name): return quote((ROOT / "dev/bot" / name).read_text().replace("[LastLight]", TAG))
def clean():
    return run("for _, s in { %s, %s } do s:Destroy() end for _, n in { '%s' } do workspace:SetAttribute(n, nil) end return 'robot out'" % (OUT[0] + " or Instance.new('Folder')", OUT[1] + " or Instance.new('Folder')", "', '".join(NAMES)))
clean()
run("local a = Instance.new('Script') a.Name = 'Judge' a.Source = %s a.Parent = game:GetService('ServerScriptService') local b = Instance.new('LocalScript') b.Name = 'Bot' b.Source = %s b.Parent = game:GetService('StarterPlayer').StarterPlayerScripts" % (bot("Judge.server.luau"), bot("Bot.client.luau")))
run("workspace:SetAttribute('AutoTest', true) workspace:SetAttribute('BoardSeconds', 4) workspace:SetAttribute('StopsPerTrip', 4) workspace:SetAttribute('Views', %s)" % ("true" if "views" in sys.argv else "false"))
run("print(%s)" % quote(TAG + " start"))
play(True)
seen, begin = set(), time.time()
try:
    while time.time() - begin < 900:
        time.sleep(4)
        try: lines = text(call("get_console_output", 20)).split("\n")
        except SystemExit: continue
        begun = [i for i, l in enumerate(lines) if TAG + " start" in l]
        if begun: lines = lines[begun[-1]:]
        elif not any(TAG in l for l in lines): continue
        for l in lines:
            if (TAG in l or "rror" in l) and l not in seen:
                seen.add(l)
                print(f"{time.time() - begin:4.0f}", l[:230], flush=True)
        if any(TAG in l and "RESULT" in l for l in seen): break
finally:
    try: play(False)
    except SystemExit: pass
    time.sleep(3)
    print(clean())

"""One open Studio window, kept up to date.
live.py sync            puts the scripts on disk into the place
live.py run 'luau' [Edit|Client|Server] [seconds]
live.py play | stop
live.py shot out.png ex,ey,ez tx,ty,tz [Edit|Client]
live.py log [words]
live.py click LocalPlayer.PlayerGui.Path... presses buttons of the running game, one after the other"""
import base64, json, pathlib, sys
from ask import ask
ROOT = pathlib.Path(__file__).resolve().parents[2]


def studio():
    reply = ask("tools/call", {"name": "list_roblox_studios", "arguments": {}}, 15)
    for s in json.loads(reply["result"]["content"][0]["text"])["studios"]:
        if s["name"].startswith(("LastLight", "Grove")) or "'s Place:" in s["name"]:
            return s["id"]
    sys.exit("no open Last Light window with MCP on")


ID = studio()


def call(tool, seconds=60, **args):
    reply = ask("tools/call", {"name": tool, "arguments": {"studio_id": ID, **args}}, seconds)
    if "result" not in reply:
        sys.exit(json.dumps(reply))
    return reply["result"]


def text(result):
    return "\n".join(c.get("text", "") for c in result["content"] if c["type"] == "text")


def run(code, where="Edit", seconds=60):
    return text(call("execute_luau", seconds + 10, code=code, datamodel_type=where, timeout=seconds))


def quote(s):
    eq = "="
    while f"]{eq}]" in s:
        eq += "="
    return f"[{eq}[\n{s}]{eq}]"


def sync():
    roots = {"src/shared": ("ReplicatedStorage", "Shared"), "src/server": ("ServerScriptService", "Server"), "src/client": ("StarterPlayer.StarterPlayerScripts", "Client")}
    head = '''local new = game:GetService("ServerStorage"):FindFirstChild("LiveNew") or Instance.new("Folder")
new.Name = "LiveNew" new.Parent = game:GetService("ServerStorage")
local function put(root, path, class, source)
	local at = new:FindFirstChild(root) or Instance.new("Folder", new) at.Name = root
	local names = string.split(path, "/")
	for i = 1, #names - 1 do local f = at:FindFirstChild(names[i]) or Instance.new("Folder", at) f.Name = names[i] at = f end
	local s = Instance.new(class) s.Name = names[#names] s.Source = source s.Parent = at
end\n'''
    run('local n = game:GetService("ServerStorage"):FindFirstChild("LiveNew") if n then n:Destroy() end')
    batch, size = head, 0
    for folder, (home, root) in roots.items():
        for f in sorted((ROOT / folder).rglob("*.luau")):
            name = str(f.relative_to(ROOT / folder))[:-5]
            kind = "ModuleScript"
            for end, k in ((".server", "Script"), (".client", "LocalScript")):
                if name.endswith(end):
                    name, kind = name[: -len(end)], k
            s = f.read_text()
            if size + len(s) > 60000:
                print(run(batch), end="")
                batch, size = head, 0
            batch += f'put("{root}", "{name}", "{kind}", {quote(s)})\n'
            size += len(s)
    print(run(batch), end="")
    # New copies, so nothing remembers the old code. The undo history of so many of them would fill the memory.
    print(run("local new = game:GetService('ServerStorage').LiveNew\n" + "".join(
        f"do local home = game:GetService('{h.split('.')[0]}'){'.' + h.split('.')[1] if '.' in h else ''} local old = home:FindFirstChild('{r}') if old then old:Destroy() end new['{r}'].Parent = home end\n" for h, r in roots.values()) + "new:Destroy() game:GetService('ChangeHistoryService'):ResetWaypoints() return 'synced'"))


def library():
    """The words of the old books, about a megabyte and a half. Only needed when dev/books.py has made them anew."""
    run("local s = game:GetService('ServerStorage') local o = s:FindFirstChild('Library') if o then o:Destroy() end local n = Instance.new('Folder') n.Name = 'Library' n.Parent = s")
    for f in sorted((ROOT / "src/library").rglob("*.luau")):
        run(f"local h = game:GetService('ServerStorage').Library local b = h:FindFirstChild('{f.parent.name}') or Instance.new('Folder', h) b.Name = '{f.parent.name}' local m = Instance.new('ModuleScript') m.Name = '{f.stem}' m.Source = {quote(f.read_text())} m.Parent = b")
    print(run("game:GetService('ChangeHistoryService'):ResetWaypoints() local n = 0 for _, m in game:GetService('ServerStorage').Library:GetDescendants() do if m:IsA('ModuleScript') then n += #m.Source end end return n .. ' letters'"))


def play(on):
    """Through Studio's test service: the play tool of the MCP server stays stuck for good after one failed start."""
    if on:
        return run("task.spawn(function() game:GetService('StudioTestService'):ExecutePlayModeAsync({}) end) return 'starting'", "Edit", 20)
    return run("game:GetService('StudioTestService'):EndTest('done') return 'stopped'", "Server", 20)


def shot(out, eye, at, where="Edit"):
    r = call("screen_capture", 40, capture_id="ScreenCapture_1", datamodel_type=where, camera_position=[float(v) for v in eye.split(",")], look_at_position=[float(v) for v in at.split(",")])
    for c in r["content"]:
        if c["type"] == "image":
            pathlib.Path(out).write_bytes(base64.b64decode(c["data"]))
            return
    print(text(r))


if __name__ == "__main__":
    what, *rest = sys.argv[1:]
    if what == "sync": sync()
    elif what == "library": library()
    elif what == "run": print(run(rest[0], *(rest[1:2] or ["Edit"]), int(rest[2]) if len(rest) > 2 else 60))
    elif what in ("play", "stop"): print(play(what == "play"))
    elif what == "shot": shot(*rest)
    elif what == "click":
        for path in rest:
            print(text(call("user_mouse_input", 20, datamodel_type="Client", actions=[{"action": "mouseButtonClick", "mouse_button": "left", "instance_path": path}, {"action": "wait", "wait_time_ms": 400}])))
    elif what == "log":
        t = text(call("get_console_output", 20))
        print("\n".join(l for l in t.split("\n") if not rest or any(w in l for w in rest)))

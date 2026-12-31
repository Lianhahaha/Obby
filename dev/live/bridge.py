"""Keeps one connection to the MCP server inside Roblox Studio and hands it the jobs in build/local/live."""
import glob, json, os, pathlib, queue, subprocess, threading, time

BOX = pathlib.Path(__file__).resolve().parents[2] / "build" / "local" / "live"
BOX.mkdir(parents=True, exist_ok=True)
DATA = os.path.expanduser("~/.var/app/org.vinegarhq.Vinegar/data")


def command():
    # StudioMCP has to run beside Studio, inside the same sandbox.
    pid = subprocess.run(["pgrep", "-f", "RobloxStudioBeta[.]exe /"], capture_output=True, text=True).stdout.split()[0]
    rows = subprocess.run(["flatpak", "ps", "--columns=instance,pid"], capture_output=True, text=True).stdout.split("\n")
    parents, at = set(), int(pid)
    while at > 1:
        parents.add(str(at))
        at = int(open(f"/proc/{at}/stat").read().rsplit(")", 1)[1].split()[1])
    box = next(r.split()[0] for r in rows if r and r.split()[1] in parents)
    exe = sorted(glob.glob(DATA + "/vinegar/versions/*/StudioMCP.exe"))[-1]
    return ["flatpak", "enter", box, "env", f"WINEPREFIX={DATA}/vinegar/prefixes/studio", "WINEDEBUG=-all",
            f"XDG_DATA_HOME={DATA}", f"HOME={os.path.expanduser('~')}", f"USER={os.environ['USER']}", DATA + "/vinegar/kombucha/bin/wine", exe]


log = open(BOX / "bridge.log", "a")
p = subprocess.Popen(command(), stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=log, text=True, bufsize=1)
waiting, count, lock = {}, 0, threading.Lock()


def read():
    for line in p.stdout:
        try:
            reply = json.loads(line)
        except ValueError:
            continue
        if reply.get("id") in waiting and ("result" in reply or "error" in reply):
            waiting.pop(reply["id"]).put(reply)
    os._exit(1)


def send(message):
    with lock:
        p.stdin.write(json.dumps(message) + "\n")
        p.stdin.flush()


def ask(method, params, seconds):
    global count
    count += 1
    mine = waiting[count] = queue.Queue()
    send({"jsonrpc": "2.0", "id": count, "method": method, "params": params})
    try:
        return mine.get(timeout=seconds)
    except queue.Empty:
        return {"error": f"no answer after {seconds} s"}


def work(path):
    job = json.loads(path.read_text())
    path.unlink()
    out = ask(job["method"], job["params"], job.get("seconds", 60))
    (BOX / (path.stem + ".part")).write_text(json.dumps(out))
    (BOX / (path.stem + ".part")).rename(BOX / (path.stem + ".out"))


threading.Thread(target=read, daemon=True).start()
ask("initialize", {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "last-light", "version": "1"}}, 30)
send({"jsonrpc": "2.0", "method": "notifications/initialized"})
while True:
    for path in sorted(BOX.glob("*.job")):
        threading.Thread(target=work, args=(path,), daemon=True).start()
        while path.exists():
            time.sleep(0.02)
    time.sleep(0.1)

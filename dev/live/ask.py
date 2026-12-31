"""ask.py METHOD PARAMS_JSON [SECONDS]: one question to the bridge, its answer on stdout."""
import json, pathlib, sys, time
BOX = pathlib.Path(__file__).resolve().parents[2] / "build" / "local" / "live"


def ask(method, params, seconds=60):
    name = str(time.time_ns())
    (BOX / (name + ".tmp")).write_text(json.dumps({"method": method, "params": params, "seconds": seconds}))
    (BOX / (name + ".tmp")).rename(BOX / (name + ".job"))
    end = time.time() + seconds + 5
    while time.time() < end:
        out = BOX / (name + ".out")
        if out.exists():
            text = out.read_text()
            out.unlink()
            return json.loads(text)
        time.sleep(0.05)
    (BOX / (name + ".job")).unlink(missing_ok=True)
    return {"error": "the bridge is not running"}


if __name__ == "__main__":
    print(json.dumps(ask(sys.argv[1], json.loads(sys.argv[2]), int(sys.argv[3]) if len(sys.argv) > 3 else 60)))

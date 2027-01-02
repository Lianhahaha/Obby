"""Puts the light and the streaming of default.project.json into the open place (live.py sync only brings scripts)."""
import json
from live import ROOT, run
tree = json.loads((ROOT / "default.project.json").read_text())["tree"]
def value(name, v):
    if isinstance(v, list):
        return ("Vector3.new(%s)" if name == "GlobalWind" else "Color3.new(%s)") % ",".join(map(str, v))
    return json.dumps(v)
def put(node, path):
    out = ["pcall(function() local o=%s o.%s=%s end)" % (path, k, value(k, v)) for k, v in node.get("$properties", {}).items()]
    for name, child in node.items():
        if isinstance(child, dict) and name[0] != "$" and "$className" in child:
            out += put(child, '%s[%s]' % (path, json.dumps(name)))
    return out
print(run("\n".join(put(tree["Lighting"], "game.Lighting") + put(tree["Workspace"], "workspace")) + "\nreturn 'light set'"))

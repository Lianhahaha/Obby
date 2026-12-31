"""make.py start NAME prompt [parts] [tris] [x,y,z] | make.py wait JOB : models from Studio's own generator"""
import sys
from live import call, text
if sys.argv[1] == "start":
    _, _, name, prompt, parts, tris, size = sys.argv
    x, y, z = map(float, size.split(","))
    a = {"segmentation": "explicit", "partNames": parts} if parts else {"segmentation": "none"}
    print(name, text(call("generate_mesh", 60, **{"async": True}, textPrompt=prompt, maxTriangles=int(tris), size={"x": x, "y": y, "z": z}, **a)))
else:
    print(text(call("wait_job_finished", 60, jobId=sys.argv[2], timeout=45)))

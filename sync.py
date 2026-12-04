import sys, time, pathlib, urllib.request, hashlib, re, os
name = sys.argv[1] if len(sys.argv)>1 else "agent.py"
if not re.fullmatch(r"[a-zA-Z0-9_-]+\.(py|ps1|json|txt|md)", name):
    sys.exit("Invalid filename")
root = pathlib.Path.home() / "LocalReverseAI"
root.mkdir(exist_ok=True)
dest = root / name
tmp = root / (name + ".download")
url = f"https://raw.githubusercontent.com/0xseanlee/schoollocalai/main/{name}?t={time.time_ns()}"
try:
    req = urllib.request.Request(url, headers={"Cache-Control":"no-cache", "User-Agent":"SchoolLocalAI"})
    with urllib.request.urlopen(req, timeout=30) as r:
        data = r.read(4*1024*1024+1)
    if len(data)>4*1024*1024:
        raise ValueError("File too large")
    tmp.write_bytes(data)
    os.replace(tmp,dest)
    print("SHA256:",hashlib.sha256(data).hexdigest(),flush=True)
    print("Downloaded",name,"Review before running.",flush=True)
finally:
    tmp.unlink(missing_ok=True)

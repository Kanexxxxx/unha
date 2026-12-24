import json, sys, time, urllib.request
U, P = "10773597787", "137970458750917"
version = sys.argv[1]; script = open(sys.argv[2]).read(); timeout = sys.argv[3] if len(sys.argv) > 3 else "300s"
def req(method, url, body=None):
    data = json.dumps(body).encode() if body is not None else None
    r = urllib.request.Request(url, data=data, method=method, headers={"x-api-key": "proxy-injected", "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(r, timeout=60) as resp: return resp.status, json.loads(resp.read() or b"{}")
    except urllib.error.HTTPError as e: return e.code, e.read().decode()
base = f"https://apis.roblox.com/cloud/v2/universes/{U}/places/{P}/versions/{version}/luau-execution-session-tasks"
for _ in range(12):
    code, task = req("POST", base, {"script": script, "timeout": timeout})
    if code != 429: break
    time.sleep(12)
print("create", code, task if code != 200 else task.get("path"))
if code != 200: sys.exit(1)
path = task["path"]
while True:
    time.sleep(5)
    code, t = req("GET", f"https://apis.roblox.com/cloud/v2/{path}")
    st = t.get("state") if isinstance(t, dict) else t
    if st in ("COMPLETE", "FAILED", "CANCELLED"):
        print("state", st)
        if isinstance(t, dict):
            if t.get("error"): print("error", json.dumps(t["error"], ensure_ascii=False))
            out = t.get("output", {}).get("results", [])
            for o in out: print(o if isinstance(o, str) else json.dumps(o, ensure_ascii=False, indent=1))
        break
code, logs = req("GET", f"https://apis.roblox.com/cloud/v2/{path}/logs")
if isinstance(logs, dict):
    for chunk in logs.get("luauExecutionSessionTaskLogs", []):
        for m in chunk.get("messages", []): print("LOG", m)

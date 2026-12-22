"""Run from the frpc host every minute. Never log URLs, headers or bodies."""
import concurrent.futures
import json
import pathlib
import subprocess
import time

BASE = "/sandbox-harness-platform-parallel-ali/"
ROUTES = {
    "https": "https://120.48.75.168" + BASE + "api/health",
    "frp": "http://120.48.75.168:8090" + BASE + "api/health",
    "task": "https://120.48.75.168" + BASE + "task-client/health",
    "english": "http://120.48.75.168:8082/student-theme.css",
    "english_tls": "https://120.48.75.168:8443/student-theme.css",
    "origin": "http://127.0.0.1" + BASE + "api/health",
    "english_local": "http://127.0.0.1:8082/student-theme.css",
}


def probe(name):
    cmd = ["curl", "--silent", "--max-time", "6", "--noproxy", "*",
           "--output", "/dev/null", "--write-out", "%{http_code}"]
    if name == "origin":
        cmd += ["-H", "Host: updream-lab.bilibili.co"]
    if name == "english_tls":
        cmd += ["-k", "--pinnedpubkey", pathlib.Path("/etc/frp-watch.pin").read_text().strip()]
    start = time.monotonic()
    r = subprocess.run(cmd + [ROUTES[name]], capture_output=True, timeout=9)
    return [r.stdout.decode() if not r.returncode else "curl-%d" % r.returncode,
            round(1000 * (time.monotonic() - start))]


def run():
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        results = dict(zip(ROUTES, pool.map(probe, ROUTES)))
    state = pathlib.Path("/var/lib/frp-watch/state.json")
    old = json.loads(state.read_text()) if state.exists() else {}
    now = int(time.time())
    failed = all(results[k][0] != "200" for k in ("frp", "english", "english_tls", "https"))
    healthy = all(results[k][0] == "200" for k in ("origin", "english_local"))
    count = old.get("count", 0) + 1 if failed and healthy else 0
    last = old.get("last", 0)
    action = "observe"
    # A routing outage alone must not break surviving connections.
    if count >= 3 and now - last >= 1800:
        status = subprocess.run(["systemctl","is-active","frpc"],capture_output=True).stdout.strip()
        if status == b"failed":
            last = now
            action = "start_failed_frpc"
    tmp = state.with_suffix(".tmp")
    tmp.write_text(json.dumps(dict(count=count,last=last)))
    tmp.replace(state)
    print(json.dumps(dict(http_ms=results, consecutive=count, action=action)),flush=True)
    if action == "start_failed_frpc":
        subprocess.run(["systemctl","start","frpc"],check=True)


if __name__ == "__main__":
    run()

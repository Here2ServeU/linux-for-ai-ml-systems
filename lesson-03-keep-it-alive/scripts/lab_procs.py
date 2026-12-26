#!/usr/bin/env python3
"""
Lesson 3 lab processes. You don't run this by hand: start_lab.sh does.

    python3 lab_procs.py server   # llm-serve: the model server you must keep alive
    python3 lab_procs.py burner   # embed-reindex: stuck in a loop, burns a full CPU core
    python3 lab_procs.py hog      # cache-warmer: holds the most memory, ignores SIGTERM

Each one renames itself (prctl), so ps, top and pgrep show the real name.
Sizes are scaled: 1 MB of memory here stands for 1 GB on a real server.
"""
import ctypes
import json
import os
import signal
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

MiB = 1024 * 1024
NAMES = {"server": "llm-serve", "burner": "embed-reindex", "hog": "cache-warmer"}
LAB = Path(os.environ.get("LAB_DIR", Path.home() / "slow-server"))
PORT = int(os.environ.get("LAB_PORT", "8000"))


def set_name(name: str) -> None:
    """Make ps/top/pgrep show `name` instead of python3 (Linux only)."""
    try:
        ctypes.CDLL(None).prctl(15, name.encode(), 0, 0, 0)  # PR_SET_NAME
    except Exception:
        pass


def log(name: str, msg: str) -> None:
    (LAB / "logs").mkdir(parents=True, exist_ok=True)
    with open(LAB / "logs" / f"{name}.log", "a") as f:
        f.write(time.strftime("%Y-%m-%d %H:%M:%S ") + msg + "\n")


def hold_memory(mib: int) -> bytearray:
    buf = bytearray(mib * MiB)
    for i in range(0, len(buf), 4096):  # touch every page so it really counts
        buf[i] = 1
    return buf


def burner_alive() -> bool:
    """Is a live (not zombie) embed-reindex process running?"""
    for stat in Path("/proc").glob("[0-9]*/stat"):
        try:
            data = stat.read_text()
        except OSError:
            continue
        comm = data[data.find("(") + 1: data.rfind(")")]
        state = data[data.rfind(")") + 2:][:1]
        if comm == NAMES["burner"] and state != "Z":
            return True
    return False


def run_server() -> None:
    name = NAMES["server"]
    weights = hold_memory(60)  # "60 GB" of model weights loaded in memory

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            start = time.time()
            if burner_alive():
                time.sleep(2.0)  # starved: something else is eating the CPU
            ms = int((time.time() - start) * 1000) + 40
            body = json.dumps({"model": "llama-3-8b", "answer": "Hello from llm-serve",
                               "latency_ms": ms, "weights_mb": len(weights) // MiB})
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write((body + "\n").encode())
            log(name, f"GET {self.path} {ms} ms")

        def log_message(self, *args):
            pass

    httpd = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)

    def stop(signum, _frame):
        log(name, f"got {signal.Signals(signum).name}: finishing requests, closing port {PORT}, bye")
        sys.exit(0)

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)
    log(name, f"started (pid {os.getpid()}), serving on 127.0.0.1:{PORT}")
    httpd.serve_forever()


def run_burner() -> None:
    name = NAMES["burner"]

    def stop(signum, _frame):
        log(name, f"got {signal.Signals(signum).name}: saving progress, exiting cleanly")
        sys.exit(0)

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)
    log(name, f"started (pid {os.getpid()}), re-indexing embeddings")
    log(name, "WARN retry loop: index shard 3 missing, retrying forever")
    n = 0
    while True:  # the bug: a retry loop with no sleep, 100% of one core
        n = (n * 31 + 7) % 1000003


def run_hog() -> None:
    name = NAMES["hog"]
    cache = hold_memory(240)  # "240 GB" held, more than the model itself

    def ignore(signum, _frame):
        log(name, f"got {signal.Signals(signum).name}: stuck flushing cache, ignoring it")

    signal.signal(signal.SIGTERM, ignore)
    signal.signal(signal.SIGINT, ignore)
    log(name, f"started (pid {os.getpid()}), holding {len(cache) // MiB} MB of cache")
    while True:
        time.sleep(3600)


def main() -> int:
    role = sys.argv[1] if len(sys.argv) > 1 else ""
    if role not in NAMES:
        print(__doc__)
        return 2
    set_name(NAMES[role])
    {"server": run_server, "burner": run_burner, "hog": run_hog}[role]()
    return 0


if __name__ == "__main__":
    sys.exit(main())

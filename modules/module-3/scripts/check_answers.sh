#!/usr/bin/env bash
# Module 3 grader. Run it from inside ~/slow-server:
#   bash check_answers.sh <cpu-name> <memory-name> <server-pid>
# Names are stored as sha256 fingerprints, so reading this file won't spoil them.

# Running = a live process with that exact name (zombies don't count).
alive() { ps -eo stat=,comm= | awk -v n="$1" '$2 == n && $1 !~ /^Z/ {f=1} END {exit !f}'; }

if [ "$#" -ne 3 ]; then
  echo "Usage: bash check_answers.sh <cpu-name> <memory-name> <server-pid>"
  echo "Example shape: bash check_answers.sh some-name other-name 12345"
  exit 2
fi

fp() { printf '%s' "$1" | sha256sum | cut -c1-16; }
A1=15c1f0fcc02e9bd2  # mission 1
A2=8102c99f9294ab84  # mission 2

score=0
ok()   { echo "  [OK]   $1"; score=$((score + 1)); }
miss() { echo "  [MISS] $1  -> $2"; }

echo "Checking your findings..."
[ "$(fp "$1")" = "$A1" ] && ok "Mission 1 · CPU" || miss "Mission 1 · CPU" "try: ps aux --sort=-%cpu | head -5  (or top, top line)"
[ "$(fp "$2")" = "$A2" ] && ok "Mission 2 · Memory" || miss "Mission 2 · Memory" "try: ps aux --sort=-rss | head -5  (or top, then press M)"

server_pid=$(ps -eo pid=,stat=,comm= | awk '$3 == "llm-serve" && $2 !~ /^Z/ {print $1; exit}')
if [ -z "$server_pid" ]; then
  miss "Mission 3 · PID" "llm-serve is not running: the model is down. Restart: bash start_lab.sh --reset (from the repo)"
elif [ "$3" = "$server_pid" ]; then
  ok "Mission 3 · PID"
else
  miss "Mission 3 · PID" "try: pgrep -a llm-serve"
fi

echo
echo "Score: $score / 3"

# The rescue. Not scored, but this is the real job.
if alive embed-reindex; then
  echo "  Rescue check: embed-reindex is still burning a core. Polite first: kill <its PID>"
else
  echo "  Rescue check: embed-reindex stopped. CPU is free."
fi
if alive cache-warmer; then
  echo "  Rescue check: cache-warmer still holds memory. Asked politely and it ignored you? Check, then kill -9 <its PID>"
else
  echo "  Rescue check: cache-warmer stopped. Memory is back."
fi
if [ -n "$server_pid" ]; then
  echo "  Rescue check: llm-serve is still up (PID $server_pid). Good: you kept the model alive."
fi

if [ "$score" -eq 3 ]; then
  echo
  echo "You found it, watched it, and knew which one to keep."
  if ! alive embed-reindex && ! alive cache-warmer; then
    echo "Server rescued. Ask the model again (time bash ask.sh), then clean up: bash stop_lab.sh"
  fi
fi

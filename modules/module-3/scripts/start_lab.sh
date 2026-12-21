#!/usr/bin/env bash
# Module 3 lab: start the slow server.
#   bash start_lab.sh           # start it (builds ~/slow-server)
#   bash start_lab.sh --reset   # stop everything and start fresh (practice again)
# Environment: LAB_DIR (default ~/slow-server), LAB_PORT (default 8000)

HERE="$(cd "$(dirname "$0")" && pwd)"
LAB="${LAB_DIR:-$HOME/slow-server}"
PORT="${LAB_PORT:-8000}"
alive() { ps -eo stat=,comm= | awk -v n="$1" '$2 == n && $1 !~ /^Z/ {f=1} END {exit !f}'; }

if [ "$(uname -s)" != "Linux" ]; then
  echo "This lab needs a Linux shell (it reads /proc). See setup/README.md."; exit 1
fi

if [ "${1:-}" = "--reset" ] && [ -f "$LAB/stop_lab.sh" ]; then
  bash "$LAB/stop_lab.sh" >/dev/null
fi

if alive llm-serve || alive embed-reindex || alive cache-warmer; then
  echo "The lab is already running. Practice again with:  bash start_lab.sh --reset"
  exit 1
fi

mkdir -p "$LAB/logs" "$LAB/.lab"
: > "$LAB/logs/llm-serve.log"; : > "$LAB/logs/embed-reindex.log"; : > "$LAB/logs/cache-warmer.log"
cp "$HERE/lab_procs.py" "$LAB/.lab/lab_procs.py"
cp "$HERE/check_answers.sh" "$HERE/stop_lab.sh" "$HERE/ask.sh" "$LAB/"

cat > "$LAB/README-FIRST.txt" <<EOF
Welcome to slow-server. Users say the model got slow, and the fan is screaming.

The model server (llm-serve) must stay up. Something else is hurting it.
Ask the model and time it:   time bash ask.sh

Three missions. Find first, change nothing yet:

  Mission 1 - CPU:     What is burning a full CPU core?       (its name)
  Mission 2 - Memory:  Which program holds the most memory?    (its name)
  Mission 3 - PID:     What is the model server's PID?         (a number)

Tools: ps aux --sort=-%cpu | head · top (press M for memory, q to quit)
       free -h · pgrep -a NAME · ps -o pid,stat,%cpu,rss,comm -p PID

Score your answers:
  bash check_answers.sh <cpu-name> <memory-name> <server-pid>

Then rescue it: stop the two troublemakers, polite first (kill PID),
force last (kill -9 PID) and only after checking. Do NOT stop llm-serve.
Score again, then clean up:  bash stop_lab.sh

Logs: $LAB/logs. Sizes are scaled: 1 MB of memory here = 1 GB.
EOF

start() {  # name role
  LAB_DIR="$LAB" LAB_PORT="$PORT" setsid nohup bash -c "exec -a $1 python3 '$LAB/.lab/lab_procs.py' $2" \
    >>"$LAB/logs/$1.log" 2>&1 < /dev/null &
}
start llm-serve server
start embed-reindex burner
start cache-warmer hog

for _ in $(seq 1 20); do
  if alive llm-serve && alive embed-reindex && alive cache-warmer \
     && grep -q 'holding' "$LAB/logs/cache-warmer.log" && grep -q 'serving' "$LAB/logs/llm-serve.log"; then
    echo "The slow server is running in $LAB"
    echo "Next:  cd $LAB && cat README-FIRST.txt"
    exit 0
  fi
  sleep 0.5
done
echo "Something didn't start. Read the logs:  tail $LAB/logs/*.log"
echo "Is port $PORT busy? Try:  LAB_PORT=8010 bash start_lab.sh --reset"
exit 1

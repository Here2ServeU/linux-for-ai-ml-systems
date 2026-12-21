#!/usr/bin/env bash
# Clean up the Module 3 lab: stop every lab process, polite first, force last.
#   bash stop_lab.sh

# Running = a live process with that exact name (zombies don't count).
alive() { ps -eo stat=,comm= | awk -v n="$1" '$2 == n && $1 !~ /^Z/ {f=1} END {exit !f}'; }

names="embed-reindex cache-warmer llm-serve"
for n in $names; do pkill -TERM -x "$n" 2>/dev/null && echo "  asked $n to stop (SIGTERM)"; done

for _ in $(seq 1 6); do  # wait up to 3 seconds for polite exits
  left=""; for n in $names; do alive "$n" && left="$left $n"; done
  [ -z "$left" ] && break
  sleep 0.5
done

for n in $left; do pkill -KILL -x "$n" 2>/dev/null && echo "  $n ignored SIGTERM: forced it (SIGKILL)"; done
for _ in $(seq 1 10); do still=""; for n in $names; do alive "$n" && still=1; done; [ -z "$still" ] && break; sleep 0.3; done
for n in $names; do
  if alive "$n"; then echo "  $n is still running. Check: pgrep -a $n"; exit 1; fi
done
echo "Lab stopped. Nothing left running. Practice again:  bash start_lab.sh --reset"

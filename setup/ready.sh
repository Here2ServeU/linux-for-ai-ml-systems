#!/usr/bin/env bash
# Ready for Python for AI/ML Systems? Looks at your own three labs. It changes nothing.
#   bash setup/ready.sh      run it at the end of Lesson 5, before you stop the lab
A="$HOME/ai-server"; J="$HOME/ai-job"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
todo=0
say() { if [ "$1" = 0 ]; then echo "  [OK]   $2  $3"; else echo "  [TODO] $2  $3"; echo "         see: $4"; todo=$((todo + 1)); fi; }
alive() { ps -eo stat=,comm= | awk -v n="$1" '$2 == n && $1 !~ /^Z/ {f=1} END {exit !f}'; }
fixed() { p=$(awk '/^model_path:/ {print $2}' "$A/configs/serve.yaml" 2>/dev/null); [ -n "$p" ] && [ -f "$A/$p" ] && [ ! -d "$A/models/old" ]; }
flight=""
if [ -f "$J/preflight.sh" ]; then flight=$(cd "$J" && set -a && { [ -f .env ] && . ./.env; set +a; bash preflight.sh 2>/dev/null; }); fi

echo "Ready for Python for AI/ML Systems?"; echo
[ -f "$A/README-FIRST.txt" ]; say $? 1 "find your way around a machine" "$ROOT/lesson-01-the-machine-under-your-model"
fixed; say $? 2 "find what's wrong, prove it, fix it" "$ROOT/lesson-02-find-what-is-wrong"
grep -q '\[GO\] *Space' <<<"$flight" && grep -q '\[GO\] *Owner' <<<"$flight"; say $? 3 "check space and owner before a run" "$ROOT/lesson-03-space-and-owner"
grep -q 'Score: 3 / 3' <<<"$flight"; say $? 4 "keep a key private, and get to GO" "$ROOT/lesson-04-secrets-and-the-pre-flight"
alive llm-serve && ! alive embed-reindex && ! alive cache-warmer; say $? 5 "rescue a slow server, with the model still up" "$ROOT/lesson-05-rescue-the-slow-server"
echo
if [ "$todo" -gt 0 ]; then echo "$todo to finish. Start with the first 'see' line."; exit 1; fi
echo "GREEN: you're ready for Python for AI/ML Systems."

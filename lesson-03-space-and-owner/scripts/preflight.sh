#!/usr/bin/env bash
# Lessons 3 and 4 pre-flight. Run it from inside ~/ai-job:
#   bash preflight.sh
# Three checks before one GPU hour: Space, Owner, Secret. GO only at 3 / 3.

cd "$(dirname "$0")" || exit 2
if [ ! -f configs/train.yaml ] || [ ! -f configs/disk.yaml ]; then
  echo "Run this inside your ai-job folder (make_job.py builds it)."; exit 2
fi

val() { grep -E "^$1:" "$2" | head -1 | awk '{print $2}'; }
score=0
go()    { echo "  [GO]    $1"; score=$((score + 1)); }
nogo()  { echo "  [NO-GO] $1"; shift; for h in "$@"; do echo "          try: $h"; done; }

echo "Pre-flight for $(val run_name configs/train.yaml)"
echo

# ---------------------------------------------------------------- 1. Space
disk=$(val disk_gb configs/disk.yaml)
archive=$(val archive configs/disk.yaml); archive="${archive/#\~/$HOME}"
steps=$(val total_steps configs/train.yaml)
every=$(val save_every configs/train.yaml)
ckpt=$(val checkpoint_gb configs/train.yaml)
count=$((steps / every))
need=$((count * ckpt))
used=$(du -sm . 2>/dev/null | awk '{print $1}')
free=$((disk - used))
pct=$((used * 100 / disk)); bars=$((pct / 5))
bar=$(printf '%*s' "$bars" '' | tr ' ' '#')$(printf '%*s' $((20 - bars)) '' | tr ' ' '-')
echo "  Disk: [$bar] $pct% used · ${used} GB used · ${free} GB free of ${disk} GB"
echo "  Run needs: $count checkpoints x ${ckpt} GB = ${need} GB"

lost=""
if [ ! -d checkpoints/run-07 ] && [ -n "$archive" ]; then
  if ! (cd "$archive/run-07" 2>/dev/null && sha256sum -c --quiet SHA256SUMS >/dev/null 2>&1); then
    lost=yes
  fi
fi
if [ -n "$lost" ]; then
  nogo "Space: run-07 was deleted, but the archive copy does NOT pass sha256sum -c. Data lost." \
       "this is why we prove before we delete. Practice again: python3 make_job.py --reset"
elif [ "$free" -ge "$need" ]; then
  go "Space: ${free} GB free >= ${need} GB needed"
else
  nogo "Space: only ${free} GB free, the run needs ${need} GB" \
       "du -sh * | sort -h   then   du -sh checkpoints/*   (what's eating it?)" \
       "is there a GOOD copy in $archive?   cd $archive/run-07 && sha256sum -c SHA256SUMS" \
       "repair the copy, prove it, THEN free the space"
fi

# ---------------------------------------------------------------- 2. Owner
owner_ok=yes; owner_hints=()
for f in datasets/*.jsonl; do
  mode=$(stat -c '%a' "$f")
  if [ $(( 8#$mode & 8#400 )) -eq 0 ]; then
    owner_ok=""; owner_hints+=("ls -l datasets   ($f is $(stat -c '%A' "$f"): the owner can't read it)" "chmod u+r $f   (or chmod 644)")
  fi
done
open=$(find . -perm -o+w ! -type l 2>/dev/null | head -3 | tr '\n' ' ')
if [ -n "$open" ]; then
  owner_ok=""; owner_hints+=("anyone can write to: $open-- never 777. Use chmod 644 for files, 755 for folders")
fi
if [ -n "$owner_ok" ]; then
  go "Owner: the job can read its data, and nothing is open to everyone"
else
  nogo "Owner: the job can't safely read its data" "${owner_hints[@]}"
fi

# ---------------------------------------------------------------- 3. Secret
sec_ok=yes; sec_hints=()
if grep -rqE 'hf_[A-Za-z0-9]{10,}' configs 2>/dev/null; then
  sec_ok=""; sec_hints+=("grep -rn hf_ configs   (a key is pasted into a config: move it to .env, then delete that line)")
fi
if [ ! -f .env ] || ! grep -qE '^HF_TOKEN=hf_' .env; then
  sec_ok=""; sec_hints+=("put the key in .env as one line:  HF_TOKEN=hf_...")
elif [ "$(stat -c '%a' .env)" != "600" ] && [ "$(stat -c '%a' .env)" != "400" ]; then
  sec_ok=""; sec_hints+=("ls -l .env is $(stat -c '%A' .env): lock it with  chmod 600 .env")
fi
envval=$(grep -E '^HF_TOKEN=' .env 2>/dev/null | head -1 | cut -d= -f2-)
if [ -z "${HF_TOKEN:-}" ]; then
  sec_ok=""; sec_hints+=("load it into the environment:  set -a; source .env; set +a   then check  echo \${HF_TOKEN:0:6}")
elif [ -n "$envval" ] && [ "$HF_TOKEN" != "$envval" ]; then
  sec_ok=""; sec_hints+=("HF_TOKEN in your shell doesn't match .env: source .env again")
fi
if ! grep -qx '.env' .gitignore 2>/dev/null; then
  sec_ok=""; sec_hints+=("add .env to .gitignore so it never reaches Git")
fi
if [ -n "$sec_ok" ]; then
  go "Secret: the key lives in the environment, .env is locked (600) and ignored by Git"
else
  nogo "Secret: the key isn't loaded safely" "${sec_hints[@]}"
fi

echo
echo "Score: $score / 3"
if [ "$score" -eq 3 ]; then
  echo "GO. Space, Owner, Secret all checked. Start the run:  bash train.sh"
  exit 0
fi
echo "NO-GO. Fix the lines above, then ask the pre-flight again."
exit 1

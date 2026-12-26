#!/usr/bin/env bash
# For course authors: does all five lessons in order, the way a student does, and checks what each page promises.
#   HOME=$(mktemp -d) bash tests/lessons.sh      it writes to $HOME, so give it an empty one
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ ! -e "$HOME/ai-server" ] && [ ! -e "$HOME/ai-job" ] || { echo "error: this HOME already has labs in it"; exit 1; }
[ "$(id -u)" != 0 ] || { echo "error: run this as a normal user, because root ignores permissions"; exit 1; }
ok() { echo "  [OK] $1"; }
has() { grep -qF -- "$2" <<<"$1" || { echo "  [FAIL] expected: $2"; echo "$1"; exit 1; }; }
# The PID of a program that is really running (a finished one can linger as a 'zombie')
pid() { ps -eo pid=,stat=,comm= | awk -v n="$1" '$3 == n && $2 !~ /^Z/ {print $1; exit}'; }
trap 'bash "$HOME/slow-server/stop_lab.sh" >/dev/null 2>&1 || true' EXIT

# Lesson 1
has "$(ls /var/lgo 2>&1 || true)" "No such file or directory"
(cd "$ROOT"/lesson-01-*/scripts && python3 make_server.py >/dev/null)
[ "$(cd /tmp && cd ~/ai-server && pwd)" = "$(cd ~ && cd ai-server && pwd)" ]
[ "$(cd ~/ai-server && ls -d */ | tr -d '\n')" = "checkpoints/configs/datasets/logs/models/" ]; ok "Lesson 1: the server is built, and both ways lead to it"

# Lesson 2
cd ~/ai-server
[ "$(du -ah models | sort -rh | head -3 | wc -l)" = 3 ]
[ -z "$(grep -rn error logs || true)" ]; has "$(grep -rin error logs)" "ERROR model file not found"; ok "Lesson 2: small letters find nothing, -i finds it"
[ "$(du -sh * | sort -h | tail -1 | awk '{print $2}')" = models ]
[ "$(find models -name '*.safetensors' -exec sha256sum {} + | awk '{print $1}' | sort | uniq -d | wc -l)" = 1 ]
sed -i 's/llama3-8b/llama-3-8b/' configs/serve.yaml; rm -r models/old
has "$(bash check_answers.sh models configs/serve.yaml models/old/llama-3-8b-backup/model.safetensors)" "Score: 3 / 3"; ok "Lesson 2: 3 / 3"

# Lesson 3
mkdir ~/locked && chmod 555 ~/locked
has "$(touch ~/locked/note.txt 2>&1 || true)" "Permission denied"
chmod u+w ~/locked && touch ~/locked/note.txt && rm -r ~/locked; ok "Lesson 3: locked out, then let back in without 777"
(cd "$ROOT"/lesson-03-*/scripts && python3 make_job.py >/dev/null)
cd ~/ai-job; has "$(bash preflight.sh || true)" "Score: 0 / 3"
(cd ~/ai-archive/run-07; has "$(sha256sum -c SHA256SUMS 2>&1 || true)" "step-7000.pt: FAILED"; cp ~/ai-job/checkpoints/run-07/step-7000.pt .; sha256sum -c --quiet SHA256SUMS)
rm -r checkpoints/run-07; chmod 644 datasets/train.jsonl
has "$(bash preflight.sh || true)" "Score: 2 / 3"; ok "Lesson 3: Space and Owner are GO, 2 / 3"

# Lesson 4
cd ~; printf 'DEMO_KEY=abc123\n' > .env && chmod 600 .env; set -a; source .env; set +a; [ "${DEMO_KEY:0:3}" = abc ]; rm ~/.env
mkdir -p ~/photos && echo "family photo" > ~/photos/one.jpg; cd ~/photos && sha256sum one.jpg > SHA256SUMS; cp -a ~/photos ~/photos-copy
cd ~/photos-copy; has "$(sha256sum -c SHA256SUMS)" "one.jpg: OK"; echo "family phoso" > one.jpg
has "$(sha256sum -c SHA256SUMS 2>&1 || true)" "one.jpg: FAILED"; cp ~/photos/one.jpg . && sha256sum -c --quiet SHA256SUMS
cd ~ && rm -r ~/photos ~/photos-copy; ok "Lesson 4: one wrong letter is caught"
cd ~/ai-job; echo "HF_TOKEN=$(grep hf_token configs/train.yaml | awk '{print $2}')" > .env; chmod 600 .env; sed -i '/^hf_token:/d' configs/train.yaml
set -a; source .env; set +a; [ "${HF_TOKEN:0:6}" = hf_T2S ]; has "$(bash preflight.sh)" "Score: 3 / 3"; has "$(bash train.sh)" "GO"; ok "Lesson 4: 3 / 3 and GO"
unset HF_TOKEN DEMO_KEY

# Lesson 5
cd "$ROOT"/lesson-05-*/scripts && bash start_lab.sh >/dev/null; cd ~/slow-server; pkill llm-serve; sleep 1
has "$(bash ask.sh 2>&1 || true)" "llm-serve is not answering on port"; [ -z "$(pid llm-serve)" ]; ok "Lesson 5: stop the wrong one, and the model is gone"
cd "$ROOT"/lesson-05-*/scripts && bash start_lab.sh --reset >/dev/null; cd ~/slow-server
has "$(bash "$ROOT/setup/ready.sh" || true)" "[TODO] 5"; ok "ready says no while the troublemakers run"
kill "$(pid embed-reindex)" "$(pid cache-warmer)"; sleep 2; has "$(tail -n 2 logs/*.log)" "ignoring it"; kill -9 "$(pid cache-warmer)"; sleep 1
has "$(bash check_answers.sh embed-reindex cache-warmer "$(pid llm-serve)")" "Score: 3 / 3"; ok "Lesson 5: 3 / 3, and the model is up"
has "$(bash "$ROOT/setup/ready.sh")" "GREEN: you're ready"; ok "ready is green"
echo "All five lessons: GREEN"

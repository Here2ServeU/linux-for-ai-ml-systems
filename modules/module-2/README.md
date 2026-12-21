# Module 2 · Feed the Model

**Core idea:** check three things before you spend one GPU hour.
Most training jobs that die at 97% were already doomed before they started.

**Memory hook:** Space. Owner. Secret.

| Check | The question | Tools |
|---|---|---|
| **Space** | Is there room for everything the run will write? | `df -h`, `du -sh`, checkpoint math |
| **Owner** | Can the job read its data and write its results? | `ls -l`, `chmod`, `chown` (never 777) |
| **Secret** | Is the API key loaded from the environment and kept private? | `export`, `.env`, `chmod 600`, `.gitignore` |

## Sections

| # | Section | The one idea |
|:-:|---|---|
| 2.1 | The Job That Died at 97% | It didn't die at 97%. It was doomed at 0%. Read the disk bar first. |
| 2.2 | Space: Disk Full Is a Choice | `df -h` (room left) + `du -sh` (who's using it), before you start. |
| 2.3 | Checkpoint Math, Then Owner | Checkpoints × size = space needed. Then `rwx` in plain English: `chmod`, `chown`, never 777. |
| 2.4 | Secret: Keys Live in the Environment | Not in configs, not in Git. `.env` + `chmod 600` + `export`. |
| 2.5 | Move Data Without Losing It | Copy, **prove** with `sha256sum -c`, then delete. Never the other way round. |
| 2.6 | Build It: The Pre-Flight | Ask the pre-flight, watch it refuse, fix Space, Owner, Secret, score 3 / 3. |

---

## Before you start: update the lab, check your machine

Already cloned the repo for Module 1? Get the Module 2 files:

```bash
cd ~/linux-for-ai-ml-systems && git pull
bash setup/doctor.sh
```

> Cloned before Dec 21, 2026 and `git pull` says the branches have diverged? The repo's
> history was cleaned up. Run this once: `git fetch && git reset --hard origin/main`
> (your lab folders in `~` are not touched).
> Your folder is still called `~/linux-for-ai-ml`? Rename it once: `mv ~/linux-for-ai-ml ~/linux-for-ai-ml-systems`

New here? Follow [setup/README.md](../../setup/README.md), then clone:

```bash
git clone https://github.com/Here2ServeU/linux-for-ai-ml-systems
cd linux-for-ai-ml-systems && bash setup/doctor.sh
```

## Try it: the small moves from each section

```bash
# 2.2 Space: how much room, and who's using it?
df -h ~
du -sh ~/* | sort -h

# 2.3 Checkpoint math: 8B params x 2 bytes (bf16) = 16 GB of weights.
# A training checkpoint also stores optimizer state: roughly 3x more.
# 10 saves x 6 GB = 60 GB. Do the math BEFORE the run, not at 97%.

# 2.3 Owner: read a permission string
touch demo.txt && ls -l demo.txt      # -rw-r--r--  owner rw, group r, others r
chmod 600 demo.txt && ls -l demo.txt  # -rw-------  only you
chmod u+x demo.txt && ls -l demo.txt  # add execute for the owner
# chown changes WHO owns it (needs sudo):  sudo chown $USER:$USER demo.txt
# Never chmod 777: it means "anyone on this machine can change this".

# 2.4 Secret: keys live in the environment
export DEMO_KEY=abc123 && echo ${DEMO_KEY:0:3}   # print only the start, never the whole key
printf 'DEMO_KEY=abc123\n' > .env && chmod 600 .env
set -a; source .env; set +a                       # load every line of .env into the environment

# 2.5 Move data without losing it: copy, prove, then delete
cp demo.txt /tmp/demo.txt
sha256sum demo.txt /tmp/demo.txt                  # same fingerprint = same bytes
rm demo.txt .env
```

---

## The lab: get run-08 to GO

### Step 1 · Build the job, read the briefing

```bash
cd ~/linux-for-ai-ml-systems/modules/module-2/scripts && python3 make_job.py
cd ~/ai-job && cat README-FIRST.txt
```

This builds a fine-tuning job in `~/ai-job` and an archive disk in `~/ai-archive`.
Run-08 will save **10 checkpoints × 6 GB**. Three things will stop it.

### Step 2 · Ask the pre-flight, watch it refuse

```bash
bash preflight.sh
```

```
  Disk: [##############------] 71% used · 71 GB used · 29 GB free of 100 GB
  Run needs: 10 checkpoints x 6 GB = 60 GB
  [NO-GO] Space: only 29 GB free, the run needs 60 GB
  [NO-GO] Owner: the job can't safely read its data
  [NO-GO] Secret: the key isn't loaded safely

Score: 0 / 3
```

Try the three fixes yourself first. The walkthrough is below.

<details>
<summary><b>Step 3 · Space: find it, check it, free it</b></summary>

```bash
du -sh * | sort -h                 # checkpoints is the biggest: 60M
du -sh checkpoints/*               # run-07: last week's finished run
cd ~/ai-archive/run-07 && sha256sum -c SHA256SUMS
```

```
step-7000.pt: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

The archive **looks** complete (10 files) but one copy died halfway. `cat COPY-LOG.txt` shows the network blip.
If you had deleted run-07 now, step-7000 would be gone forever. Repair, prove, then free:

```bash
cp ~/ai-job/checkpoints/run-07/step-7000.pt ~/ai-archive/run-07/
sha256sum -c SHA256SUMS            # every line OK now
cd ~/ai-job && rm -r checkpoints/run-07
```
</details>

<details>
<summary><b>Step 4 · Owner: give the job read access</b></summary>

```bash
ls -l datasets
```

```
--w------- 1 you you 8388608 ... train.jsonl
```

Nobody can read it, not even the owner. Add read for the owner (and read for the rest, never write):

```bash
chmod 644 datasets/train.jsonl     # -rw-r--r--
```

`chmod 777` makes the pre-flight say NO-GO again: anyone on the machine could change your training data.
</details>

<details>
<summary><b>Step 5 · Secret: move the token, lock the file</b></summary>

```bash
grep -rn hf_ configs               # configs/train.yaml:9:hf_token: hf_T2S...
```

Move it to `.env`, lock it, delete it from the config, load it:

```bash
echo "HF_TOKEN=$(grep hf_token configs/train.yaml | awk '{print $2}')" > .env
chmod 600 .env                     # -rw-------  only you
sed -i '/^hf_token:/d' configs/train.yaml
set -a; source .env; set +a
echo ${HF_TOKEN:0:6}               # hf_T2S  (never print the whole key)
cat .gitignore                     # .env is listed: it never reaches Git
```
</details>

<details>
<summary><b>Step 6 · Pre-flight again, score 3 / 3</b></summary>

```bash
bash preflight.sh
```

```
  [GO]    Space: 89 GB free >= 60 GB needed
  [GO]    Owner: the job can read its data, and nothing is open to everyone
  [GO]    Secret: the key lives in the environment, .env is locked (600) and ignored by Git

Score: 3 / 3
GO. Space, Owner, Secret all checked. Start the run:  bash train.sh
```

```bash
bash train.sh
```
</details>

### Practice again

```bash
cd ~/linux-for-ai-ml-systems/modules/module-2/scripts && python3 make_job.py --reset
```

Goal: GO in under 5 minutes, without losing a single checkpoint.

---

## Exercises (before Module 3)

1. **Read the disk bar** — `df -h ~`. What % is used? How many GB until full?
2. **Checkpoint math** — a 7B model, bf16, Adam: how big is one checkpoint? 20 saves?
3. **Translate 3 permission strings** — `-rw-------`, `-rwxr-xr-x`, `drwxr-x---`.
4. **Why never 777?** — explain it to a friend in one sentence.
5. **Secret hunt** — `grep -rnE 'hf_|sk-|AKIA' ~/your-project` finds pasted keys.
6. **Prove a copy** — copy a folder, then `sha256sum` both sides before you delete anything.

**Self-check (from memory):** *A training job is booked for tonight. What three things do you check first?*

<details><summary>Answer</summary>

Space (`df -h` + checkpoint math), Owner (`ls -l` the data), Secret (key in the environment, `.env` at `600`, not in Git).
</details>

**Next:** Module 3 moves from the file to the process: find it, watch it, stop it.

---

📚 Part of **Linux for AI-ML Systems**, a T2S course. Subscribe at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)** for access to all courses.

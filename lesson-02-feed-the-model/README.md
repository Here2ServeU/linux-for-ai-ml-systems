# Lesson 2: Feed the Model

Free, on your own computer · go at your own pace

> **Core idea:** Space. Owner. Secret.

**Before you start:** open your Linux terminal, and get the newest labs: `cd ~/linux-for-ai-ml-systems && git pull`
**Remember this?** What's your first question on any broken server? *(File problem, or process problem?)*
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

A training job runs all night. At 97% it dies, because the disk is full.
It didn't die at 97%. **It was doomed at 0%.** Nobody checked.

**Your station:** the second one. You **check before you run**.

```text
read the machine -> [CHECK BEFORE YOU RUN] -> rescue the process
```

**Three steps today:**

1. **Space:** is there room for everything it will write?
2. **Owner:** can the job read its data?
3. **Secret:** is the key loaded, and private?

## Your plan

| Section | The one idea |
|---|---|
| 1. The Job That Died at 97% | Read the disk bar first |
| 2. Space | How much is free, and who's using the rest? |
| 3. Checkpoint Math | Saves x size = the space you need |
| 4. Owner | Read a permission string. Never use 777 |
| 5. Secret | Keys live in the environment, not in files you share |
| 6. Move Data Without Losing It | Copy, prove, then delete |

---

## 1. The Job That Died at 97%

Look at the disk before anything else:

**Guess first:** how full is your disk?

```bash
df -h ~
```

**You should see** one line with `Size`, `Used`, `Avail` and `Use%`. `Avail` is the room you have left.

## New words

| Word | Plain words |
|---|---|
| **Checkpoint** | A saved copy of a model during training |
| **Permission** | Who may read, change or run a file |
| **Environment variable** | A setting a program can read, kept outside its files |

One more, for later in this lesson: **Pre-flight**: checks you do before you start.

## 2. Space

`df` says how much is left. `du` says who's using it:

```bash
du -sh ~/* | sort -h
```

**Guess first:** which folder will be last? *(The list goes from small to big, so the last one is the biggest.)*

## 3. Checkpoint Math

A run saves its work again and again. Do the math **before** you start:

```text
10 saves x 6 GB = 60 GB
```

A model with 8 billion numbers, at 2 bytes each, is 16 GB. A training checkpoint also keeps the optimizer's notes, so it can be
about three times bigger.

**Guess first:** you have 29 GB free, and the run needs 60 GB. When does it die? *(About halfway. But it was doomed from the start.)*

## 4. Owner

Make a file, and read its permissions:

```bash
cd ~ && touch demo.txt && ls -l demo.txt
```

**You should see** something like `-rw-r--r--` or `-rw-rw-r--`. After the first dash, read it in threes:

| `rw-` | `r--` | `r--` |
|---|---|---|
| **You** may read and write | **Your group** may read | **Everyone else** may read |

**Guess first:** what will the string look like when only you can read it?

```bash
chmod 600 demo.txt && ls -l demo.txt
```

**You should see** `-rw-------`.

| Command | Who can do what |
|---|---|
| `chmod 600` | Only you. Use it for secrets |
| `chmod 644` | You write, everyone reads. Use it for data |
| `chown` | Changes who owns the file. It needs `sudo` |
| `chmod 777` | **Never.** Anyone on the machine could change it |

## 5. Secret

A key opens your account. Never paste it in a settings file, and never save it in Git. Put it in the **environment**:

```bash
printf 'DEMO_KEY=abc123\n' > .env && chmod 600 .env
set -a; source .env; set +a
echo ${DEMO_KEY:0:3}
```

**Guess first:** how much of the key will you see?

**You should see** `abc`. It only shows the start. Never print a whole key.

The middle line loads every line of `.env` into the environment. In a Git project, list `.env` in `.gitignore`.

## 6. Move Data Without Losing It

**Copy, prove, then delete.** Never the other way around:

```bash
cp demo.txt /tmp/demo.txt
sha256sum demo.txt /tmp/demo.txt
```

**Guess first:** will the two fingerprints match?

**You should see** the same long string twice. The same fingerprint means the same bytes. Now it's safe to clean up:

```bash
rm demo.txt .env /tmp/demo.txt
```

---

## Lab

**Your job:** get a training job, run-08, from NO-GO to GO.

Build the job, and read its note:

```bash
cd ~/linux-for-ai-ml-systems/lesson-02-feed-the-model/scripts && python3 make_job.py
cd ~/ai-job && cat README-FIRST.txt
```

Now ask the pre-flight if you can start:

```bash
bash preflight.sh
```

**You should see** it refuse:

```text
  Disk: [##############------] 71% used · 71 GB used · 29 GB free of 100 GB
  Run needs: 10 checkpoints x 6 GB = 60 GB
  [NO-GO] Space: only 29 GB free, the run needs 60 GB
  [NO-GO] Owner: the job can't safely read its data
  [NO-GO] Secret: the key isn't loaded safely

Score: 0 / 3
```

Fix them in order. Try each one before you open the answer:

- [ ] **Space:** last week's run-07 is big. Is its copy in `~/ai-archive` good?
- [ ] **Owner:** let the job read its data. Not 777.
- [ ] **Secret:** move the token out of the settings file.

<details>
<summary><b>Space: find it, prove it, free it</b></summary>

```bash
du -sh * | sort -h
du -sh checkpoints/*
cd ~/ai-archive/run-07 && sha256sum -c SHA256SUMS
```

```text
step-7000.pt: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

The archive **looks** complete, with all 10 files. But one copy died halfway. `cat COPY-LOG.txt` shows why. If you had deleted
run-07 now, step-7000 would be gone forever. Repair it, prove it, then free the space:

```bash
cp ~/ai-job/checkpoints/run-07/step-7000.pt ~/ai-archive/run-07/
sha256sum -c SHA256SUMS
cd ~/ai-job && rm -r checkpoints/run-07
```

Run the last line only when every file says `OK`.
</details>

<details>
<summary><b>Owner: let the job read its data</b></summary>

```bash
ls -l datasets
```

```text
--w------- 1 you you 8388608 ... train.jsonl
```

Nobody can read it, not even you. Let the owner write, and everyone read:

```bash
chmod 644 datasets/train.jsonl
```
</details>

<details>
<summary><b>Secret: move the token, and lock the file</b></summary>

```bash
grep -rn hf_ configs
```

The token sits in `configs/train.yaml`. Move it to `.env`, lock it, delete it from the settings, and load it:

```bash
echo "HF_TOKEN=$(grep hf_token configs/train.yaml | awk '{print $2}')" > .env
chmod 600 .env
sed -i '/^hf_token:/d' configs/train.yaml
set -a; source .env; set +a
echo ${HF_TOKEN:0:6}
cat .gitignore
```

**You should see** `hf_T2S`, and `.env` in the ignore list. The token is fake. Treat a real one the same way.
</details>

## Break it, then fix it

Someone says, "Just use 777. It fixes everything." Try it, after your three fixes:

```bash
chmod 777 datasets/train.jsonl
bash preflight.sh
```

**You should see** `[NO-GO] Owner`, and `Score: 2 / 3`. Now anyone on the machine could change your training data.

Put it back:

```bash
chmod 644 datasets/train.jsonl
```

## Checkpoint

```bash
bash preflight.sh
```

**You should see:**

```text
  [GO]    Space: 89 GB free >= 60 GB needed
  [GO]    Owner: the job can read its data, and nothing is open to everyone
  [GO]    Secret: the key lives in the environment, .env is locked (600) and ignored by Git

Score: 3 / 3
```

Then start the run: `bash train.sh`

Want to go again? `cd ~/linux-for-ai-ml-systems/lesson-02-feed-the-model/scripts && python3 make_job.py --reset`. Try to reach GO in 5 minutes,
without losing one checkpoint.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `step-7000.pt: FAILED` | The archive copy is broken | Copy that file again, then prove it again |
| `Data lost` | You deleted before you proved the copy | Start over with `--reset`. On a real server, you couldn't |
| `[NO-GO] Secret` after you made `.env` | This terminal hasn't loaded it | Run `set -a; source .env; set +a` |
| `[NO-GO] Owner` after a `chmod` | The file is open to everyone | Use 644, not 777 |
| `already exists. Use --reset` | You already built this job | Keep going in `~/ai-job`, or add `--reset` |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Read your disk bar.** `df -h ~`. How many GB until it's full?
2. **Checkpoint math.** A run saves 20 times, at 14 GB each. How much room does it need? *(280 GB)*
3. **Translate three strings:** `-rw-------`, `-rwxr-xr-x`, `drwxr-x---`.
4. **Secret hunt.** `grep -rnE 'hf_|sk-|AKIA' ~/your-project` finds keys that someone pasted.
5. **Prove a copy.** Copy a folder, and take fingerprints on both sides before you delete anything.

## Self-check

1. A training job is booked for tonight. What three things do you check first?
2. Why never 777?

<details><summary>Answers</summary>

1. Space, with `df -h` and the checkpoint math. Owner, with `ls -l` on the data. Secret: the key is in the environment, `.env` is at 600, and it's not in Git.
2. Anyone on the machine could change the file.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "Before I spend one GPU hour, I check..."

## Your win

**You stopped a job that was going to fail.** Next: from the file to the process.

Go to **[Lesson 3: Keep It Alive](../lesson-03-keep-it-alive/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

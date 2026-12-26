# Lesson 3: Space and Owner

20 minutes · free, on your own computer

> **Core idea:** The job did not die at 97%. It was doomed at 0%.

**Before you start:** open your Linux terminal, and get the newest labs: `cd ~/linux-for-ai-ml-systems && git pull`
**Remember this?** Two files have the same fingerprint. What does that tell you? *(One is a copy.)*
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

You bake all day for a party. At the last tray, you find there is no room left in the fridge. A two-minute look that
morning would have saved the day.

**Your station:** the third one. You **check space and owner** before a run.

```text
know the house -> measure -> [CHECK SPACE + OWNER] -> lock the key -> rescue
```

**Three steps today:**

1. **Read the room left:** `df -h`
2. **Do the checkpoint math:** saves x size
3. **Check who may read and write:** `ls -l`

## Your 20 minutes

| Section | Time |
|---|:-:|
| 1. The Job That Died at 97% | 4 min |
| 2. Disk Full Is a Choice | 4 min |
| 3. Checkpoint Math, Then Owner | 5 min |
| 4. Lab and checkpoint | 7 min |

---

## 1. The Job That Died at 97% (4 min)

A training job ran all night. This is the end of its diary. Read it from the bottom **up**:

```text
02:10  step 1000   saved checkpoint 1       49 GB used of 100 GB
...
06:10  step 9000   saved checkpoint 9       97 GB used of 100 GB
06:28  step 9700   97% done, saving ...
06:28  ERROR       No space left on device
```

**Guess first:** when did this job really fail? *(Before it started. It needed 60 GB, and only 57 GB were free. Nobody did the math.)*

It didn't die at 97%. **It was doomed at 0%.** *(These are practice numbers.)*

## New words

| Word | Plain words |
|---|---|
| **Checkpoint** | A saved copy of training progress |
| **Permission** | Who can read, write or run a file |
| **Owner** | The user a file belongs to |

## 2. Disk Full Is a Choice (4 min)

`df` shows how much room is left:

**Guess first:** how full is your disk?

```bash
df -h ~
```

**You should see** a line with `Size`, `Used`, `Avail` and `Use%`. `Avail` is the room you have left.

`du` shows who used it:

```bash
du -sh ~/* | sort -h
```

The list goes from small to big, so the last one is the biggest.

## 3. Checkpoint Math, Then Owner (5 min)

**The math:**

```text
10 saves x 6 GB = 60 GB
```

A model with 8 billion numbers, at 2 bytes each, is 16 GB. A training checkpoint also keeps the optimizer's notes, so it can be
about three times bigger.

**Then the owner.** Make a file, and read its permissions:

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

Clean up: `rm demo.txt`

---

## Break it, then fix it

Take away your own right to write in a folder, then try to save there:

```bash
mkdir ~/locked && chmod 555 ~/locked
touch ~/locked/note.txt
```

**You should see:**

```text
touch: cannot touch '/home/you/locked/note.txt': Permission denied
```

Now give back **only what's needed**: let the owner write.

```bash
chmod u+w ~/locked
touch ~/locked/note.txt && ls ~/locked
rm -r ~/locked
```

**You should see** `note.txt`. You didn't need 777. You almost never do.

## Lab (7 min)

**Your job:** fix Space and Owner in a training job named run-08.

Build the job, and read its note:

```bash
cd ~/linux-for-ai-ml-systems/lesson-03-space-and-owner/scripts && python3 make_job.py
cd ~/ai-job && cat README-FIRST.txt
```

Now ask the pre-flight if it can start:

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

Fix the first two today. Try each one before you open the answer:

- [ ] **Space:** last week's run-07 is big. Is its copy in `~/ai-archive` good?
- [ ] **Owner:** let the job read its data. Not 777.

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

## Checkpoint

```bash
cd ~/ai-job && bash preflight.sh
```

**You should see** two of three:

```text
  [GO]    Space: 89 GB free >= 60 GB needed
  [GO]    Owner: the job can read its data, and nothing is open to everyone

Score: 2 / 3
```

`Secret` still says NO-GO. That's Lesson 4. Leave this folder as it is.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `step-7000.pt: FAILED` | The archive copy is broken | Copy that file again, then prove it again |
| `Data lost` | You deleted before you proved the copy | Start over with `--reset`. On a real server, you couldn't |
| `[NO-GO] Owner` after a `chmod` | The file is open to everyone, or still closed to you | Use 644, not 777 |
| `already exists. Use --reset` | You already built it | Keep going in `~/ai-job`, or add `--reset` |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Read your disk bar.** `df -h ~`. How many GB until it's full?
2. **Checkpoint math.** A run saves 20 times, at 14 GB each. How much room does it need? *(280 GB, plus some extra)*
3. **Translate three strings:** `-rw-------`, `-rwxr-xr-x`, `drwxr-x---`.

## Self-check

1. Why is 777 a bad fix?
2. You save 20 checkpoints of 5 GB. How much room?

<details><summary>Answers</summary>

1. It lets anyone on the machine change the file.
2. 100 GB, plus some extra.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "The job didn't die at 97%..."

## Your win

**Two of three checks are green.** Next: the secret key hiding in plain sight.

Go to **[Lesson 4: Secrets and the Pre-Flight](../lesson-04-secrets-and-the-pre-flight/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

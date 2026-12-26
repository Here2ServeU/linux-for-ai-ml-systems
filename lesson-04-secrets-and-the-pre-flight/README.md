# Lesson 4: Secrets and the Pre-Flight

20 minutes · free, on your own computer

> **Core idea:** Copy, prove, then delete. Never the other way round.

**Before you start:** open your Linux terminal, and get the newest labs: `cd ~/linux-for-ai-ml-systems && git pull`
**Remember this?** Why is 777 a bad fix? *(It lets anyone on the machine change the file.)*
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

You mail the only copy of a family photo. It never arrives. Next time, you make a copy, check it, and only then let go
of the first one.

**Your station:** the fourth one. You **lock the key**, and take off.

```text
know the house -> measure -> check space + owner -> [LOCK THE KEY] -> rescue
```

**Three steps today:**

1. **Keep keys in the environment,** not in code
2. **Lock the key file:** `chmod 600 .env`
3. **Prove each copy** with `sha256sum -c` before you delete

## Your 20 minutes

| Section | Time |
|---|:-:|
| 1. Keys Live in the Environment | 5 min |
| 2. Move Data Without Losing It | 4 min |
| 3. The Pre-Flight | 3 min |
| 4. Lab and checkpoint | 8 min |

---

## 1. Keys Live in the Environment (5 min)

A key opens your account. Never paste it in a settings file, and never save it in Git. Put it in the **environment**:

```bash
cd ~
printf 'DEMO_KEY=abc123\n' > .env && chmod 600 .env
set -a; source .env; set +a
echo ${DEMO_KEY:0:3}
```

**Guess first:** how much of the key will you see?

**You should see** `abc`. It only shows the start. Never print a whole key.

The middle line loads every line of `.env` into the environment. In a Git project, list `.env` in `.gitignore`.

Clean up: `rm ~/.env`

## New words

| Word | Plain words |
|---|---|
| **Environment variable** | A setting a program reads when it starts |
| **.env** | A private file for settings and keys |
| **.gitignore** | A list of files Git must skip |

## 2. Move Data Without Losing It (4 min)

**Copy, prove, then delete.** Make a tiny folder to move:

```bash
mkdir -p ~/photos && echo "family photo" > ~/photos/one.jpg
cd ~/photos && sha256sum one.jpg > SHA256SUMS
cp -a ~/photos ~/photos-copy
cd ~/photos-copy && sha256sum -c SHA256SUMS
```

**Guess first:** what will the last line say if the copy is good?

**You should see** `one.jpg: OK`. `SHA256SUMS` is a list of fingerprints. `-c` checks every file against the list.

Only now is it safe to delete the first one. Keep both for a minute. You'll break the copy next.

## 3. The Pre-Flight (3 min)

A pilot checks the same list before every flight, even after a thousand flights. Three questions, one answer:

| Check | The question |
|---|---|
| **Space** | Is there room for everything it will write? |
| **Owner** | Can the job read its data? |
| **Secret** | Is the key loaded, and private? |

**Guess first:** two are green, and one is red. Do you fly? *(No. Any NO-GO means NO-GO.)*

---

## Break it, then fix it

Change one letter in the copy, and check it again:

```bash
cd ~/photos-copy
echo "family phoso" > one.jpg
sha256sum -c SHA256SUMS
```

**You should see:**

```text
one.jpg: FAILED
sha256sum: WARNING: 1 computed checksum did NOT match
```

One letter, and the fingerprint is completely different. Your eyes could miss it. The check can't. Copy it again, and prove it:

```bash
cp ~/photos/one.jpg . && sha256sum -c SHA256SUMS
cd ~ && rm -r ~/photos ~/photos-copy
```

## Lab (8 min)

**Your job:** fix the Secret check, and run the full pre-flight.

Go back to your job from Lesson 3. *(No `~/ai-job`? Do the [Lesson 3 lab](../lesson-03-space-and-owner/README.md#lab-7-min) first.)*

```bash
cd ~/ai-job
```

- [ ] **Find** the token that someone pasted in a settings file.
- [ ] **Move** it to `.env`, and lock that file.
- [ ] **Remove** it from the settings, and load it into the environment.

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

Want to go again? `cd ~/linux-for-ai-ml-systems/lesson-03-space-and-owner/scripts && python3 make_job.py --reset`. Try to reach GO in 5 minutes.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `[NO-GO] Secret` after you made `.env` | This terminal hasn't loaded it | Run `set -a; source .env; set +a` |
| `HF_TOKEN` is empty | You removed the token before you copied it | Start over with `--reset` |
| `[NO-GO] Space` or `Owner` | Lesson 3 isn't finished | Go back and fix those two first |
| `FAILED` from `sha256sum -c` | The copy is different | Copy that file again. Don't delete the first one |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Secret hunt.** `grep -rnE 'hf_|sk-|AKIA' ~/your-project` finds keys that someone pasted.
2. **Ignore it.** Does your own project's `.gitignore` list `.env`?
3. **Prove a copy.** Copy a real folder, and take fingerprints on both sides before you delete anything.

## Self-check

1. A key was pushed to GitHub. Is deleting the line enough?
2. When is it safe to delete the original?

<details><summary>Answers</summary>

1. No. The history still has it. Replace the key.
2. After the copy's fingerprint matches.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "Copy, prove..."

## Your win

**Your job went from NO-GO to GO.** Next: a slow server with a screaming fan.

Go to **[Lesson 5: Rescue the Slow Server](../lesson-05-rescue-the-slow-server/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

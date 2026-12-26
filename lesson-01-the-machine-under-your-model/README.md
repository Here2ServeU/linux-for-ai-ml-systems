# Lesson 1: The Machine Under Your Model

Free, on your own computer · go at your own pace · free preview at [transformed2succeed.com](https://www.transformed2succeed.com/courses/linux-for-ai-ml-systems/)

> **Core idea:** File at rest. Process at work.

**Before you start:** finish [START-HERE.md](../START-HERE.md). Every line of the doctor should say `OK`.
**Never used a terminal?** That's fine. You type a sentence, press **Enter**, and read the answer.
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

Your AI model stops working. You log in to the server, and it's a black screen with a blinking light.
Where do you even look? You start with one question: **is it a file problem, or a process problem?**

**Your station:** the first one. You **read the machine**.

```text
[READ THE MACHINE] -> check before you run -> rescue the process
```

**Three steps today:**

1. **Look:** where am I, and what's here?
2. **Measure:** what's big, what's wrong, what's doubled?
3. **Prove it,** then fix it

## Your plan

| Section | The one idea |
|---|---|
| 1. File at Rest, Process at Work | A model is a file you can measure. When it runs, it's a process |
| 2. The House Map | Every folder has one job |
| 3. A Command Is a Sentence | A verb, how to do it, and what to do it to |
| 4. Nine Moves | Look around, read, then measure |
| 5. The Four-Question Checkup | Where am I, what's big, what's wrong, what's doubled? |

---

## 1. File at Rest, Process at Work

A model is a big file on a Linux computer. A model with 8 billion numbers, at 2 bytes each, is about **16 GB**. Pack each
number into 4 bits, and it's about 5 GB.

| | File at rest | Process at work |
|---|---|---|
| **What it is** | Saved on the disk | Running in memory |
| **What goes wrong** | Missing, misspelled, too big | Slow, stuck, crashed |
| **You look with** | `ls`, `du`, `grep` | `ps`, `top` (Lesson 3) |

**Guess first:** is "model file not found" a file problem, or a process problem? *(A file problem. Nothing is running yet.)*

## New words

| Word | Plain words |
|---|---|
| **File** | Data saved on the disk |
| **Process** | A program that's running now |
| **Path** | The address of a file, like `/home/you/notes.txt` |

One more, for later in this lesson: **Pipe** (`|`): sends one command's answer into the next command.

## 2. The House Map

Linux is one big house. The front door is `/`, and every room has one job:

| Room | Its job |
|---|---|
| `/home` | Your desk |
| `/etc` | The rule book: settings |
| `/var/log` | The diary: what happened, and what went wrong |
| `/dev` | The devices. The first NVIDIA GPU is `/dev/nvidia0` |
| `/proc` | The live feed: what's running now |

AI files often live in `~/.cache/huggingface` (downloads) or `/opt/models` (shared models). The `~` means your home folder.

**Guess first:** which room holds the most for you? Look inside three of them:

```bash
ls /
ls /etc | head -5
ls /var/log
```

**You should see** lists of names. Yours will differ from anyone else's.

A path that starts with `/` is the **full address**. It works from anywhere. A path without it starts from where you are now.

## 3. A Command Is a Sentence

| The verb | How | To what |
|---|---|---|
| `ls` | `-lh` | `/var/log` |
| List | in long form, with human sizes | the diary room |

**Guess first:** what does `du -sh /etc` say in plain words? Run it, and see:

```bash
du -sh /etc
```

*("How much disk does the rule book use? Give me one total, in a size I can read." A few "Permission denied" lines are normal.)*

You don't need to memorize flags. Ask: `ls --help`, or `man ls`. Press **q** to leave the manual.

## 4. Nine Moves

| Look around | Read | Save time |
|---|---|---|
| `pwd` where am I? | `cat` the whole file | **Tab** finishes a name |
| `ls` what's here? | `less` page by page | **Ctrl + C** stops anything |
| `cd` walk into a folder | `head` and `tail`, the first and last lines | |

Then **measure before you move anything**: `find` finds files, `du` and `df` measure disk, `grep` finds a word, and `file` tells
you what something is.

**Guess first:** what will `pwd` say after each line?

```bash
cd /tmp && pwd
cd ~ && pwd
```

**You should see** `/tmp`, then your home folder.

## 5. The Four-Question Checkup

Ask these on any server you've never seen:

| Question | Command |
|---|---|
| Where am I? | `pwd` and `ls -lh` |
| What's big? | `du -sh * \| sort -h` |
| What's wrong? | `grep -rn ERROR logs` |
| What's doubled? | `sha256sum file` |

The `|` is a **pipe**. It hands the answer on the left to the command on the right. Read this one from left to right:

```bash
du -ah ~ 2>/dev/null | sort -rh | head -3
```

"Measure everything in my home, put the biggest first, and show me three."

**Guess first:** what's the biggest thing in your home folder?

---

## Lab

**Your job:** map a server you've never seen, and find its three problems.

Build the server, and read its note:

```bash
cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py
cd ~/ai-server && cat README-FIRST.txt
```

It's small and safe. 1 MB here stands for 1 GB on a real server. Find these three things. Try each one before you open the answer:

- [ ] **Mission 1, disk:** which folder is eating the disk?
- [ ] **Mission 2, startup:** why won't the LLM server start?
- [ ] **Mission 3, duplicate:** which model file is wasted space?

<details>
<summary><b>Mission 1: what's eating the disk?</b></summary>

```bash
du -sh * | sort -h
du -ah models | sort -rh | head -5
```

**You should see** the biggest one last:

```text
8.0K  logs
12K   configs
8.9M  datasets
25M   checkpoints
39M   models
```

Then look inside `models`. `models/old/llama-3-8b-backup` is `17M`, the same size as the real model. Suspicious.
</details>

<details>
<summary><b>Mission 2: why won't the LLM server start?</b></summary>

```bash
grep -rn ERROR logs
ls models
grep -n model_path configs/*.yaml
```

```text
logs/server.log:6: ... ERROR model file not found: models/llama3-8b/model.safetensors
embed-mini  llama-3-8b  old
configs/serve.yaml:3:model_path: models/llama3-8b/model.safetensors
```

One missing dash: `llama3-8b`, not `llama-3-8b`. It's a file problem, not a process problem.
</details>

<details>
<summary><b>Mission 3: which file is a wasted copy?</b></summary>

```bash
find models -name '*.safetensors' -exec sha256sum {} +
```

Two lines share the fingerprint `4c7ff86c…`. The same fingerprint means the same bytes. On a real server, that's 16 GB of disk
doing nothing.
</details>

## Break it, then fix it

This server came broken. Fix the two things you found:

1. Change the wrong name in the settings file:

```bash
sed -i 's/llama3-8b/llama-3-8b/' configs/serve.yaml
```

2. Remove the copy. You proved it's a copy, so it's safe:

```bash
rm -r models/old
```

⚠️ **`rm` has no undo, and no trash can.** Measure, prove, then delete. Never the other way around.

## Checkpoint

Give your three answers, in order: the folder, the settings file and the copy.

```bash
bash check_answers.sh models configs/serve.yaml models/old/llama-3-8b-backup/model.safetensors
```

**You should see:**

```text
Score: 3 / 3
```

It also says that both fixes worked, and "You just diagnosed a server you had never seen."

Want to go again? `cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py --reset`. Try to finish in 5 minutes.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `No such file or directory` | That path isn't there, or you're in another folder | Run `pwd`, then `ls`. Let **Tab** finish the name |
| `already exists. Use --reset` | You already built this server | Keep going in `~/ai-server`, or add `--reset` |
| `Permission denied` | That room isn't yours | Normal outside your home folder. Skip it |
| The screen is stuck in a file | You're inside `less` or `man` | Press **q** |
| `[MISS]` on a mission | That answer isn't right yet | Run the command it suggests |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Tour the house.** `ls` each of `/`, `/etc`, `/var/log` and `/dev`. Say one job for each room.
2. **Translate three commands** into plain words: `ls -lh`, `du -sh`, `grep -rn`.
3. **Two ways home.** Run `cd /tmp`, then reach `~/ai-server` with a full address, and again step by step.
4. **Find by size.** `find ~ -size +5M` lists files over 5 MB.
5. **Your own computer.** Run `du -sh ~/* | sort -h`. Name the biggest thing. Do you still need it?

## Self-check

1. A model server won't start. What's your very first question?
2. Why take a fingerprint before you delete?

<details><summary>Answers</summary>

1. File problem, or process problem? Then `grep` the logs for `ERROR`, and `ls` what's really there.
2. Two files can have the same name or size, and still be different. The same fingerprint means the same bytes.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "A model is a file at rest, and a process..."

## Your win

**You fixed a server you had never seen.** Next: check three things before you spend one GPU hour.

Go to **[Lesson 2: Feed the Model](../lesson-02-feed-the-model/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

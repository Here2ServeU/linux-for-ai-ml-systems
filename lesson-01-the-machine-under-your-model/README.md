# Lesson 1: The Machine Under Your Model

20 minutes · free, on your own computer

> **Core idea:** A model is a file you can measure, and a process when it runs.

**Before you start:** finish [START-HERE.md](../START-HERE.md). Every line of the doctor should say `OK`.
**Never used a terminal?** That's fine. You type a sentence, press **Enter**, and read the answer.
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

You move into a house in the dark. You bump into everything. Then someone hands you a floor plan, and every room
makes sense.

**Your station:** the first one. You get to **know the house**.

```text
[KNOW THE HOUSE] -> measure -> check space + owner -> lock the key -> rescue
```

**Three steps today:**

1. **Know the two states:** a file sits still, a process does work
2. **Know the rooms:** `/home` is your desk, `/etc` is the rule book, `/var/log` is the diary
3. **Know the grammar:** program, flags, argument

## Your 20 minutes

| Section | Time |
|---|:-:|
| 1. File at Rest, Process at Work | 5 min |
| 2. The House Map | 5 min |
| 3. A Command Is a Sentence | 4 min |
| 4. Lab and checkpoint | 6 min |

---

## 1. File at Rest, Process at Work (5 min)

A model is a big file on a Linux computer. A model with 8 billion numbers, at 2 bytes each, is about **16 GB**. Pack each
number into 4 bits, and it's about 5 GB.

| | File at rest | Process at work |
|---|---|---|
| **What it is** | Saved on the disk | Running in memory |
| **What goes wrong** | Missing, misspelled, too big | Slow, stuck, crashed |
| **You look with** | `ls`, `du`, `grep` | `ps`, `top` (Lesson 5) |

**Guess first:** is "model file not found" a file problem, or a process problem? *(A file problem. Nothing is running yet.)*

That's your first question on any broken server, forever: **file problem, or process problem?**

## New words

| Word | Plain words |
|---|---|
| **File** | Something saved on disk |
| **Process** | A program that is running |
| **Path** | The address of a file, like `/home/you/notes.txt` |

One more, for later in this lesson: **Flag**: an option that changes how a command works, like `-lh`.

## 2. The House Map (5 min)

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

## 3. A Command Is a Sentence (4 min)

Read this one out loud, in plain words:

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

---

## Break it, then fix it

Type a path with one wrong letter:

```bash
ls /var/lgo
```

**You should see:**

```text
ls: cannot access '/var/lgo': No such file or directory
```

It names the path it looked for. Read that part first. Now let the computer spell it for you. Type `ls /var/lo`, press **Tab**,
then **Enter**. Tab finishes the name, so there's nothing to misspell. *(Two names start the same? Press Tab twice to see both.)*

## Lab (6 min)

**Your job:** build a practice server, and find your way around it.

```bash
cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py
cd ~/ai-server && ls
```

It's small and safe. 1 MB here stands for 1 GB on a real server.

- [ ] **Four rooms.** You see `checkpoints`, `configs`, `datasets`, `logs` and `models`. Look inside four of them with `ls`.
      Say one job for each.
- [ ] **File or process?** Is anything running yet, or is it all files at rest?

<details>
<summary><b>What each room is for</b></summary>

| Room | Its job |
|---|---|
| `models` | The models, ready to use |
| `checkpoints` | Copies saved during training |
| `datasets` | What the models learn from |
| `configs` | The settings |
| `logs` | The diary |

It's all files at rest. Nothing is running.
</details>

Don't fix anything yet. This server has three problems, and you'll hunt them in Lesson 2.

## Checkpoint

Reach the server two ways. First, by its **full address**, from far away:

```bash
cd /tmp
cd ~/ai-server && pwd
```

Then **step by step**, from your home folder:

```bash
cd ~
cd ai-server && pwd
```

**You should see** the same address both times. It ends in `/ai-server`.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `No such file or directory` | That path isn't there, or you're in another folder | Run `pwd`, then `ls`. Let **Tab** finish the name |
| `already exists. Use --reset` | You already built it | Keep going in `~/ai-server`, or add `--reset` |
| `Permission denied` | That room isn't yours | Normal outside your home folder. Skip it |
| The screen is stuck | You're inside `man` or `less` | Press **q** |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Tour the house.** `ls` each of `/`, `/etc`, `/var/log` and `/dev`. Say one job for each room.
2. **Translate three commands** into plain words: `ls -lh`, `du -sh`, `ls --help`.
3. **Model math.** A model has 7 billion numbers, at 2 bytes each. How big is the file? *(About 14 GB)*

## Self-check

1. When does a model become a process?
2. Where do you look for logs?

<details><summary>Answers</summary>

1. When a program loads the file and starts running it.
2. `/var/log`, or the app's own log folder.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "A model is a file at rest, and a process..."

## Your win

**You can find your way around any Linux machine.** Next: a server with three hidden problems.

Go to **[Lesson 2: Find What Is Wrong](../lesson-02-find-what-is-wrong/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

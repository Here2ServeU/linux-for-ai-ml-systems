# Lesson 2: Find What Is Wrong

25 minutes · free, on your own computer

> **Core idea:** Measure before you move anything.

**Before you start:** open your Linux terminal, and get the newest labs: `cd ~/linux-for-ai-ml-systems && git pull`
**Remember this?** What's your first question on any broken server? *(File problem, or process problem?)*
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

A closet will not shut. You could throw things out at random. Or you could look for the one giant box taking up the
space.

**Your station:** the second one. You **measure** before you touch anything.

```text
know the house -> [MEASURE] -> check space + owner -> lock the key -> rescue
```

**Three steps today:**

1. **Where am I?** `pwd` and `ls`
2. **What is big, and what is wrong?** `du` and `grep`
3. **What is doubled?** `sha256sum`

## Your 25 minutes

| Section | Time |
|---|:-:|
| 1. Nine Moves | 5 min |
| 2. The Four-Question Checkup | 5 min |
| 3. Pipes | 4 min |
| 4. Lab and checkpoint | 11 min |

---

## 1. Nine Moves (5 min)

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

## New words

| Word | Plain words |
|---|---|
| **Pipe** | Sends one command's answer to the next command |
| **Checksum** | A fingerprint for a file |
| **grep** | Finds words inside files |

One more, for later in this lesson: **du**: shows how much space things use.

## 2. The Four-Question Checkup (5 min)

Ask these on any server you've never seen:

| Question | Command |
|---|---|
| Where am I? | `pwd` and `ls -lh` |
| What's big? | `du -sh * \| sort -h` |
| What's wrong? | `grep -rn ERROR logs` |
| What's doubled? | `sha256sum file` |

**Guess first:** go to your practice server. Which folder will be the biggest?

```bash
cd ~/ai-server
du -sh * | sort -h
```

**You should see** the biggest one last. Did you guess it?

## 3. Pipes (4 min)

The `|` is a **pipe**. It hands the answer on the left to the command on the right. Build one a piece at a time:

```bash
du -ah models
du -ah models | sort -rh
du -ah models | sort -rh | head -3
```

**Guess first:** how many lines will the last one print?

| Piece | Plain words |
|---|---|
| `du -ah models` | Measure everything in `models` |
| `sort -rh` | Put the biggest first |
| `head -3` | Show me only three |

**You should see** three lines.

---

## Break it, then fix it

Look for errors, in small letters:

```bash
cd ~/ai-server
grep -rn error logs
```

**You should see** nothing. No errors? Look again, in capitals:

```bash
grep -rn ERROR logs
```

There it is. `grep` is picky: `error` and `ERROR` are different words to it. When you aren't sure, add `-i`, and it ignores
capitals:

```bash
grep -rin error logs
```

**No answer doesn't mean no problem.** Sometimes you asked the wrong question.

## Lab (11 min)

**Your job:** find the server's three problems, prove them, and fix them.

No `~/ai-server` yet? Build it first: `cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py`

```bash
cd ~/ai-server && cat README-FIRST.txt
```

Try each mission before you open the answer:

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

**Now fix it:**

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
| `[MISS]` on a mission | That answer isn't right yet | Run the command it suggests |
| `grep` finds nothing | Wrong capitals, or the wrong folder | Add `-i`, and check `pwd` |
| The screen is stuck in a file | You're inside `less` | Press **q** |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Find by size.** `find ~ -size +5M` lists files over 5 MB.
2. **Your own computer.** Run `du -sh ~/* | sort -h`. Name the biggest thing. Do you still need it?
3. **From memory.** Build the server again with `--reset`, and solve it without this page.

## Self-check

1. Two files have the same fingerprint. What does that tell you?
2. What does the pipe do?

<details><summary>Answers</summary>

1. They hold the same content, so one is a copy.
2. It passes the output of one command to the next.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "Before I move anything, I ask four questions..."

## Your win

**You found 3 problems on a server you had never seen.** Next: stop a job from failing before it starts.

Go to **[Lesson 3: Space and Owner](../lesson-03-space-and-owner/README.md)**.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

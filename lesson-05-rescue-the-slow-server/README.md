# Lesson 5: Rescue the Slow Server

30 minutes · free, on your own computer

> **Core idea:** Ask first. Force last.

**Before you start:** open your Linux terminal, and get the newest labs: `cd ~/linux-for-ai-ml-systems && git pull`
**Remember this?** When is it safe to delete the original? *(After the copy's fingerprint matches.)*
Type every command inside **Linux**, exactly as written. On Windows that's Ubuntu. On a Mac it's your `ailab` machine.

## The story

The party is too loud. You could cut the power to the whole street. Or you could ask one person to turn the music
down.

**Your station:** the fifth one. You **rescue** the server, politely.

```text
know the house -> measure -> check space + owner -> lock the key -> [RESCUE]
```

**Three steps today:**

1. **Find it:** `ps aux` and `pgrep`
2. **Watch it:** `top`, `free -h`, and `nvidia-smi` if there is a GPU
3. **Stop it:** `kill` asks, and `kill -9` forces

## Your 30 minutes

| Section | Time |
|---|:-:|
| 1. Meet the Process | 4 min |
| 2. Watch It Work | 4 min |
| 3. Stop It Safely | 4 min |
| 4. Keep It Running | 4 min |
| 5. Lab and checkpoint | 14 min |

---

## 1. Meet the Process (4 min)

A running model is a **process**. Each process has its own number, a **PID**.

**Guess first:** what's using the most CPU on your machine right now?

```bash
ps aux --sort=-%cpu | head -5
```

**You should see** a list, with the busiest one on top. The second column is the PID.

## New words

| Word | Plain words |
|---|---|
| **PID** | The ID number of a running program |
| **Signal** | A message sent to a program |
| **systemd** | The Linux tool that starts and restarts services |

## 2. Watch It Work (4 min)

| Command | What it shows |
|---|---|
| `top` | A live view. **P** sorts by CPU, **M** by memory, and **q** quits |
| `free -h` | The whole machine's memory. Read the `available` column |
| `nvidia-smi` | GPU memory and use. It only works with an NVIDIA GPU |

**Guess first:** how much of your memory is still available?

```bash
free -h
```

## 3. Stop It Safely (4 min)

Practice on a program that does nothing but sleep:

```bash
sleep 300 &
jobs
kill $!
```

**Guess first:** what will `jobs` say if you run it again?

The `&` runs it in the background. `$!` is the PID of the last background job. **You should see** `Running`, and later `Terminated`.

| Command | What it says | When |
|---|---|---|
| **Ctrl + C** | "Stop, please" | It's running in front of you |
| `kill PID` | "Please finish up and stop" (SIGTERM) | **Always first** |
| `kill -9 PID` | Pulls the plug (SIGKILL) | **Last,** and only after it said no |

**Ask first, force last.** A program that you ask can save its work. A program that you force can't, and it may leave
half-written files behind.

## 4. Keep It Running (4 min)

On a real server, nobody starts the model by hand. **systemd** does it, and brings it back after a crash.

**Guess first:** does your Linux have systemd? This tells you:

```bash
systemctl status cron
```

**You should see** `active (running)` and a `Main PID`. No systemd? That's normal in Codespaces. Read the example instead:
[systemd/llm-serve.service](systemd/llm-serve.service).

| Line in the example | Plain words |
|---|---|
| `Restart=on-failure` | Bring it back if it crashes |
| `TimeoutStopSec=30` | Ask, wait 30 seconds, then force. Polite first |

To read a service's diary, use `journalctl -u cron -n 20`.

---

---

## Break it, then fix it

Let's stop the **wrong** program on purpose. Start the slow server:

```bash
cd ~/linux-for-ai-ml-systems/lesson-05-rescue-the-slow-server/scripts && bash start_lab.sh
cd ~/slow-server
pkill llm-serve
sleep 1; bash ask.sh
```

**You should see:**

```text
llm-serve is not answering on port 8000
```

That was the model. On a real server, every user just lost it. What's missing?

```bash
pgrep -a llm-serve
```

Nothing. It's gone. Start it all again:

```bash
cd ~/linux-for-ai-ml-systems/lesson-05-rescue-the-slow-server/scripts && bash start_lab.sh --reset
```

**Check the name before you stop anything.** It takes two seconds.

## Lab (14 min)

**Your job:** stop the two troublemakers, and keep the model up.

The slow server is running from the last step. Read its note:

```bash
cd ~/slow-server && cat README-FIRST.txt
```

Three programs are running. One is the model you must keep alive. Ask it a question, and time it:

```bash
time bash ask.sh
```

**You should see** a `latency_ms` of about 2,000. That's two seconds for a hello. Find three things. Try each one first:

- [ ] **Mission 1, CPU:** what's burning a full CPU core?
- [ ] **Mission 2, memory:** which program holds the most memory?
- [ ] **Mission 3, PID:** what's the model server's PID?

<details>
<summary><b>Mission 1: what's burning a full CPU core?</b></summary>

```bash
ps aux --sort=-%cpu | head -5
tail logs/embed-reindex.log
```

`embed-reindex` is at almost 100%. That's one full core, all the time. Its diary says why: it's trying again and again, forever,
with no pause.
</details>

<details>
<summary><b>Mission 2: which program holds the most memory?</b></summary>

```bash
ps aux --sort=-rss | head -5
```

`cache-warmer` holds about 240 MB, more than the model itself. RSS is the memory it's really using, in KB.

In Codespaces, you may also see `node` near the top. That's the editor. Look at the three lab programs.
</details>

<details>
<summary><b>Mission 3: what's the model server's PID?</b></summary>

```bash
pgrep -a llm-serve
```

The first number is the PID. Yours will differ from anyone else's. **This is the one you must not stop.**
</details>

Now rescue it. Get the PIDs, and ask both troublemakers to stop. Put in **your** numbers:

```bash
pgrep -a embed-reindex
pgrep -a cache-warmer
kill PUT-THE-EMBED-REINDEX-PID-HERE
kill PUT-THE-CACHE-WARMER-PID-HERE
sleep 2
tail -n 2 logs/*.log
```

**You should see** two different answers:

```text
... got SIGTERM: saving progress, exiting cleanly
... got SIGTERM: stuck flushing cache, ignoring it
```

`embed-reindex` stopped politely. `cache-warmer` refused. You asked, you waited, and you checked. **Now** you may force it.
Look at the PID once more first:

```bash
pgrep -a cache-warmer
kill -9 PUT-THE-CACHE-WARMER-PID-HERE
```

⚠️ Check the PID every time. `kill -9` on the wrong number stops the model your users are waiting for.

## Checkpoint

Give your three answers. The last one is **your** model server's PID:

```bash
bash check_answers.sh embed-reindex cache-warmer PUT-THE-LLM-SERVE-PID-HERE
time bash ask.sh
```

**You should see:**

```text
Score: 3 / 3
```

Three rescue checks follow, and `latency_ms` is now about 40. Fast again.

**Now the finish line for the whole course.** Ask while the model is still up:

```bash
bash ~/linux-for-ai-ml-systems/setup/ready.sh
```

*(Or `make ready` in the course folder.)* **You should see:**

```text
Ready for Python for AI/ML Systems?

  [OK]   1  find your way around a machine
  [OK]   2  find what's wrong, prove it, fix it
  [OK]   3  check space and owner before a run
  [OK]   4  keep a key private, and get to GO
  [OK]   5  rescue a slow server, with the model still up

GREEN: you're ready for Python for AI/ML Systems.
```

A `[TODO]` line tells you which lesson to finish. Then clean up:

```bash
bash stop_lab.sh
```

Want to go again? `cd ~/linux-for-ai-ml-systems/lesson-05-rescue-the-slow-server/scripts && bash start_lab.sh --reset`. Try to finish in 5 minutes.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `No such process` | It already stopped, or the PID is wrong | Look again with `pgrep -a` |
| `cache-warmer` is still there | It ignored your polite request | That's the point. Check the PID, then `kill -9` |
| `[MISS]` on Mission 3 | That PID isn't the model's | Run `pgrep -a llm-serve`, and use the first number |
| `This lab needs a Linux shell` | You're in the Mac terminal or Git Bash | Open Ubuntu, or your `ailab` machine |
| `[TODO] 5` after you stopped the lab | `ready` looks for a running model | Run `ready` before `stop_lab.sh` |

Stuck for 15 minutes? Switch to [Codespaces](../setup/codespaces.md). It runs in your browser.

## Practice

1. **Your own machine.** `ps aux --sort=-%cpu | head -5`. What's on top? Should it be?
2. **Memory.** In `free -h`, what's the difference between `free` and `available`?
3. **Signals.** Start `sleep 600 &`, stop it with `kill`, and check with `jobs`.
4. **Read a unit.** Explain each line of [llm-serve.service](systemd/llm-serve.service) to a friend.

## Self-check

1. Why is `kill -9` the last move?
2. What brings a crashed service back?

<details><summary>Answers</summary>

1. The program gets no chance to save its work or clean up.
2. systemd, when the unit file has a `Restart=` rule.
</details>

## Teach it back

Say it to someone in one sentence, in your own words. Start with: "Find it, watch it, stop it, but..."

## Your win

**You can find, feed, and rescue a model server.** You finished the course.

**Next course:** [Python for AI/ML Systems](https://github.com/Here2ServeU/python-for-ai-ml-systems). You'll build something that
runs on a machine like this one.

---

📚 Part of **Linux for AI/ML Systems**, a T2S course. Get every course at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**.

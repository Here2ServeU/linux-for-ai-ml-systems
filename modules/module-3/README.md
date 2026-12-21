# Module 3 · Keep It Alive

**Core idea:** a running model is a process with a PID. Module 1 was the left box
(*file at rest*). This is the right box: *process at work*.

**Memory hook:** Find it. Watch it. Stop it. Polite first.

## Sections

| # | Section | The one idea |
|:-:|---|---|
| 3.1 | Meet the Process | `ps aux`, PIDs and `pgrep`: a model server is just a program running. |
| 3.2 | Watch It Work | `top` (press `M` for memory), `free -h`, `nvidia-smi`: CPU, memory, GPU. |
| 3.3 | Stop It Safely: Ask First, Force Last | `kill PID` (SIGTERM) asks. `kill -9 PID` (SIGKILL) forces. Ctrl-C, `&`, `jobs`, `fg`. |
| 3.4 | Keep It Running | `systemd`: start it, watch it (`status`, `journalctl`), bring it back (`Restart=`). |
| 3.5 | Build It: Rescue the Slow Server | Find the CPU burner and the memory hog, stop them politely, keep the model up. |

---

## Lab setup: get the repo, start the slow server

```bash
cd ~/linux-for-ai-ml-systems && git pull        # new here? clone it first: see setup/README.md
bash setup/doctor.sh
cd modules/module-3/scripts && bash start_lab.sh
cd ~/slow-server && cat README-FIRST.txt
```

> Cloned before Dec 21, 2026 and `git pull` says the branches have diverged? The repo's
> history was cleaned up. Run this once: `git fetch && git reset --hard origin/main`
> (your lab folders in `~` are not touched).
> Your folder is still called `~/linux-for-ai-ml`? Rename it once: `mv ~/linux-for-ai-ml ~/linux-for-ai-ml-systems`

Three programs are now running in the background. One of them is the model
server you must keep alive. Ask it a question and time it:

```bash
time bash ask.sh
```

```
{"model": "llama-3-8b", "answer": "Hello from llm-serve", "latency_ms": 2042, ...}
real    0m2.04s
```

Two seconds for a hello. Something is hurting it. Your three missions:

1. **CPU** — What is burning a full CPU core?
2. **Memory** — Which program holds the most memory?
3. **PID** — What is the model server's PID?

Try them yourself first. The walkthrough is below.

<details>
<summary><b>3.1 Mission 1 · What is burning a full CPU core?</b></summary>

```bash
ps aux --sort=-%cpu | head -5
```

```
USER   PID %CPU %MEM   RSS ... COMMAND
you   2318 99.6  0.2 18140 ... embed-reindex .../lab_procs.py burner
```

`embed-reindex` at ~100% means one full core, all the time. Read its diary:

```bash
tail logs/embed-reindex.log        # WARN retry loop: index shard 3 missing, retrying forever
```

A retry loop with no pause. On a real server, that's the screaming fan.
</details>

<details>
<summary><b>3.2 Watch it work: top, free -h and nvidia-smi</b></summary>

```bash
top                 # live view. P = sort by CPU, M = sort by memory, q = quit
free -h             # memory for the whole machine: look at "available"
nvidia-smi          # GPU memory and use (only if you have an NVIDIA GPU)
```
</details>

<details>
<summary><b>3.2 Mission 2 · Which program holds the most memory?</b></summary>

```bash
ps aux --sort=-rss | head -5       # RSS = memory really in use, in KB
```

`cache-warmer` holds ~240 MB, more than the model's own 60 MB of weights
(scaled: 240 GB vs 60 GB). In `top`, press `M` to see the same thing.

On Codespaces you may also see VS Code's own `node` processes near the top: that's
the editor, not this server. Look at the three lab programs.
</details>

<details>
<summary><b>3.2 Mission 3 · What is the model server's PID?</b></summary>

```bash
pgrep -a llm-serve
```

```
2316 llm-serve .../lab_procs.py server
```

Check your three answers (use your own PID):

```bash
bash check_answers.sh embed-reindex cache-warmer 2316
```

```
Score: 3 / 3
```
</details>

<details>
<summary><b>3.3 Try it · Background jobs and signals</b></summary>

```bash
sleep 300 &          # & runs it in the background
jobs                 # [1]+ Running  sleep 300 &
fg                   # bring it back to the front... then Ctrl-C (SIGINT) stops it
sleep 300 & kill $!  # $! = PID of the last background job. kill = SIGTERM: "please stop"
kill -l              # every signal. TERM (15) asks. KILL (9) can't be refused or cleaned up after.
```

**Ask first, force last.** SIGTERM lets a program save its work and exit cleanly.
SIGKILL pulls the plug: no cleanup, half-written files. Use it only after
SIGTERM was ignored, and only after you've checked it's the right PID.
</details>

<details>
<summary><b>3.4 Try it · Read a real service</b></summary>

```bash
systemctl status ssh 2>/dev/null || systemctl status cron   # Active? Main PID? last log lines
systemctl cat cron                                          # the unit file itself
journalctl -u cron -n 20                                    # its last 20 log lines
```

No systemd in your shell (Codespaces, some WSL setups)? Read the example unit for a model
server instead, line by line: [systemd/llm-serve.service](systemd/llm-serve.service).
`Restart=on-failure` brings it back; `TimeoutStopSec=30` is "polite first, force last" in config form.
</details>

<details>
<summary><b>3.5 Build It · Stop them safely: polite first</b></summary>

Use **your** PIDs from `pgrep -a embed-reindex` and `pgrep -a cache-warmer`:

```bash
kill <embed-reindex PID>           # SIGTERM
kill <cache-warmer PID>            # SIGTERM
sleep 2; pgrep -a cache-warmer     # still there?
tail -n 2 logs/*.log
```

```
==> logs/embed-reindex.log <==
... got SIGTERM: saving progress, exiting cleanly
==> logs/cache-warmer.log <==
... got SIGTERM: stuck flushing cache, ignoring it
```

`embed-reindex` stopped politely. `cache-warmer` refused. You asked, you waited, you checked
the PID. Now force it:

```bash
kill -9 <cache-warmer PID>
```

Leave `llm-serve` alone: it's the model your users are waiting on.
</details>

<details>
<summary><b>3.5 Build It · Score 3 / 3 and clean up</b></summary>

```bash
bash check_answers.sh embed-reindex cache-warmer <llm-serve PID>
time bash ask.sh                   # latency_ms: about 40. Fast again.
bash stop_lab.sh                   # stop everything the lab started
```

```
Score: 3 / 3
  Rescue check: embed-reindex stopped. CPU is free.
  Rescue check: cache-warmer stopped. Memory is back.
  Rescue check: llm-serve is still up. Good: you kept the model alive.
```
</details>

### Practice again

```bash
cd ~/linux-for-ai-ml-systems/modules/module-3/scripts && bash start_lab.sh --reset
```

Goal: find all three, rescue the server and clean up in under 5 minutes.
Port 8000 busy? `LAB_PORT=8010 bash start_lab.sh --reset` (and `LAB_PORT=8010 bash ask.sh`).

---

## Recap · Three moves, three modules, one course

| Module | Box | The move |
|---|---|---|
| 1 · The Machine Under Your Model | File at rest | **Find** it: `du`, `grep`, `sha256sum`. Measure, prove, then act. |
| 2 · Feed the Model | File, before it runs | **Check** it: Space, Owner, Secret before one GPU hour. |
| 3 · Keep It Alive | Process at work | **Rescue** it: find it, watch it, stop it, polite first. |

First question on any broken server, forever: **file problem, or process problem?**

## Exercises

1. **Your own machine** — `ps aux --sort=-%cpu | head -5`. What's on top? Should it be?
2. **Memory** — `free -h`. What's the difference between `free` and `available`?
3. **Signals** — start `sleep 600 &`, stop it with SIGTERM, check with `jobs`.
4. **Read a unit** — explain each line of [llm-serve.service](systemd/llm-serve.service) to a friend.
5. **Teach it** — why is `kill -9` the last move, not the first?

**Self-check (from memory):** *The model is slow and the fan is loud. What do you type first?*

<details><summary>Answer</summary>

`ps aux --sort=-%cpu | head` (or `top`): find it. Then read its log, ask it to stop (`kill PID`),
and force (`kill -9 PID`) only if it refuses. Never the model you're trying to save.
</details>

---

📚 Part of **Linux for AI-ML Systems**, a T2S course. Subscribe at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)** for access to all courses.

# Module 1 · The Machine Under Your Model

**Core idea:** a model is just a big file on a Linux computer. Learn to find it
and read it, and you can fix it.

**Memory hook:** File at rest. Process at work.

6 sections · 1 lab · free preview at
[transformed2succeed.com](https://www.transformed2succeed.com/courses/linux-for-ai-ml-systems/)

| # | Section | The one idea |
|:-:|---|---|
| 1.1 | File at Rest, Process at Work | 8B params × 2 bytes ≈ 16 GB (4-bit ≈ 5 GB): a model is a file you can measure, and a process when it runs. |
| 1.2 | The House Map: Every Room Has One Job | One tree from `/`. `/home` desk, `/etc` rule book, `/var/log` diary, `/dev` GPUs, `/proc` live feed. Absolute vs relative paths. |
| 1.3 | Talk to the Machine: A Command Is a Sentence | Program (verb), flags (how), argument (what). `--help` and `man`: look it up, don't memorise. |
| 1.4 | Nine Moves, Then Find, Inspect, Measure | `pwd ls cd cat less head tail Tab Ctrl-C`, then measure before you move: `find`, `du`/`df`, `grep`/`file`. |
| 1.5 | The Four-Question Checkup and Pipes | Where am I, what's big, what's wrong, what's doubled. `du -ah \| sort -rh \| head -3`. |
| 1.6 | Build It: Map a Server You've Never Seen | Find the disk hog, the path typo and the duplicate model. Fix it, score 3 / 3. |

Where AI files usually live: `~/.cache/huggingface` (downloads), `/opt/models` (shared models),
`/var/log` (what went wrong), `/dev/nvidia0` (the GPU).

---

## The lab: map a server you've never seen

### Step 1 · Get the lab, check your machine

Run this inside your Linux shell (no Linux yet? [setup/README.md](../../setup/README.md)):

```bash
git clone https://github.com/Here2ServeU/linux-for-ai-ml-systems
cd linux-for-ai-ml-systems && bash setup/doctor.sh
```

Codespaces users: the repo is already cloned. Just run the doctor.

### Step 2 · Build the server

```bash
cd modules/module-1/scripts && python3 make_server.py
cd ~/ai-server && cat README-FIRST.txt
```

This builds a small, realistic model server in your home folder: models,
checkpoints, a dataset, configs and logs. Your three missions:

1. **Disk** — What is eating the disk?
2. **Startup** — Why won't the LLM server start?
3. **Duplicate** — Which model file is wasted space?

Try them yourself first. The walkthrough is below.

<details>
<summary><b>Step 3 · Mission 1: what's eating the disk?</b></summary>

```bash
du -sh * | sort -h
du -ah models | sort -rh | head -5
```

You should see (biggest last):

```
8.0K  logs
12K   configs
8.9M  datasets
25M   checkpoints
39M   models
```

Then `39M models`, with `17M models/old/llama-3-8b-backup` near the top —
the same size as the real model. Suspicious.
</details>

<details>
<summary><b>Step 4 · Mission 2: why won't the LLM server start?</b></summary>

```bash
grep -rn ERROR logs
ls models
grep -n model_path configs/*.yaml
```

```
logs/server.log:6: ... ERROR model file not found: models/llama3-8b/model.safetensors
embed-mini  llama-3-8b  old
configs/serve.yaml:3:model_path: models/llama3-8b/model.safetensors
```

One missing dash: `llama3-8b` vs `llama-3-8b`. File problem, not a process problem.
</details>

<details>
<summary><b>Step 5 · Mission 3: which file is a wasted duplicate?</b></summary>

```bash
find models -name '*.safetensors' -exec sha256sum {} +
```

Two lines share the fingerprint `4c7ff86c…`. Same fingerprint = same bytes.
On a real server, that's 16 GB of disk doing nothing.
</details>

<details>
<summary><b>Step 6 · Fix it, then check your answers</b></summary>

```bash
sed -i 's/llama3-8b/llama-3-8b/' configs/serve.yaml
rm -r models/old
bash check_answers.sh models configs/serve.yaml models/old/llama-3-8b-backup/model.safetensors
```

```
Score: 3 / 3
You just diagnosed a server you had never seen.
```

⚠️ `rm` has no undo and no trash can. Only delete after you've **proved** it's a
copy, like you just did with `sha256sum`. Measure, prove, then delete.
</details>

### Practice again

```bash
cd ~/linux-for-ai-ml-systems/modules/module-1/scripts && python3 make_server.py --reset
```

Goal: solve all three in under 5 minutes.

---

## Exercises (before Module 2)

1. **Run the doctor** — `bash setup/doctor.sh` until every line says OK.
2. **Tour the house** — `ls` each of `/ /etc /var/log /dev`. One job per room.
3. **Translate 3 commands** — write `ls -lh`, `du -sh`, `grep -rn` as English.
4. **Absolute vs relative** — `cd /tmp`, then reach `~/ai-server` both ways.
5. **Biggest 3 files** — `du -ah ~ | sort -rh | head -3`
6. **Find by size** — `find ~ -size +5M` lists files over 5 MB.
7. **Break & fix** — `make_server.py --reset`, then solve all 3 again in 5 min.
8. **Teach it** — explain "file at rest, process at work" to a friend.

**Practice task (2 min):** run `du -sh ~/* | sort -h` on any Linux machine. Name the
biggest thing in your home folder and decide whether it's a file problem waiting to happen.

**Self-check (from memory):** *A model server won't start. What's your very first question?*

<details><summary>Answer</summary>

File problem or process problem? Then `grep` the logs for `ERROR` and `ls` what really exists.
</details>

**Next:** Module 2 reuses `du` from this lab in its pre-flight check.

---

📚 Part of **Linux for AI-ML Systems**, a T2S course. Subscribe at
**[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)** for access to all courses.

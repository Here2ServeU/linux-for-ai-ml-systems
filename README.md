# Linux for AI-ML Systems

**Every model is a file on a Linux machine. Learn to read the machine.**

A hands-on course by **Emmanuel Naweji** · Transformed 2 Succeed (T2S).
For beginners and working pros who build, train or serve AI models and want to
stop being scared of the server underneath.

These are the lab files for the course
**[Linux for Super Intelligence and Machine Learning Systems](https://www.transformed2succeed.com/courses/linux-for-ai-ml-systems/)**,
course 1 of 12 in *Zero to AI/ML Systems Engineering*. Module 1 is a free preview.

📚 **Part of the T2S course library at [transformed2succeed.com/membership](https://www.transformed2succeed.com/membership).**
Subscribe once and get access to **all** T2S courses.

> File at rest. Process at work.
> First question on any broken server: **file problem, or process problem?**

---

## The course

| Module | Title | You'll be able to | Status |
|:-:|---|---|:-:|
| 1 | [The Machine Under Your Model](modules/module-1) | Walk onto a server you've never seen and find 3 problems: disk, startup, duplicate | ✅ Ready |
| 2 | [Feed the Model](modules/module-2) | Check Space, Owner and Secret before you spend one GPU hour | ✅ Ready |
| 3 | [Keep It Alive](modules/module-3) | Find, watch and stop the processes around your model, polite first | ✅ Ready |

Every module: short sections, one idea each, and a lab that scores you **3 / 3** at the end.

| Module | Build the lab | Score it |
|:-:|---|---|
| 1 | `cd modules/module-1/scripts && python3 make_server.py` | `bash check_answers.sh ...` in `~/ai-server` |
| 2 | `cd modules/module-2/scripts && python3 make_job.py` | `bash preflight.sh` in `~/ai-job` |
| 3 | `cd modules/module-3/scripts && bash start_lab.sh` | `bash check_answers.sh ...` in `~/slow-server` |

Already cloned? Get the newest labs with `cd ~/linux-for-ai-ml-systems && git pull`.

> Cloned before Dec 21, 2026 and `git pull` says the branches have diverged? The repo's
> history was cleaned up. Run this once: `git fetch && git reset --hard origin/main`
> (your lab folders in `~` are not touched).
> Your folder is still called `~/linux-for-ai-ml`? Rename it once: `mv ~/linux-for-ai-ml ~/linux-for-ai-ml-systems`

## Start in 3 steps

**1. Get a Linux shell** (pick one — details in [setup/README.md](setup/README.md))

| Your computer | Quick start | Full guide |
|---|---|---|
| Any (browser only) | This repo → **Code → Codespaces → Create** | [codespaces.md](setup/codespaces.md) |
| Windows | `wsl --install -d Ubuntu-24.04` | [windows.md](setup/windows.md) |
| Mac | `brew install --cask multipass` then `multipass launch 24.04 --name ailab` | [mac.md](setup/mac.md) |
| Linux | Your normal terminal | [linux.md](setup/linux.md) |
| Chromebook | Settings → Developers → Linux | [chromebook.md](setup/chromebook.md) |

No need to install Python, Git or VS Code on Windows or macOS first. They come
with the Linux shell (VS Code is optional).

**2. Get the repo and check your machine**

```bash
git clone https://github.com/Here2ServeU/linux-for-ai-ml-systems
cd linux-for-ai-ml-systems && bash setup/doctor.sh
```

Every line should say `OK`.

**3. Start Module 1**

```bash
cd modules/module-1/scripts && python3 make_server.py
cd ~/ai-server && cat README-FIRST.txt
```

## What you need

- A Linux shell (Ubuntu 24.04 is what we test on)
- Git and Python 3.9+ *inside* that Linux shell (already on Codespaces and Ubuntu 24.04; nothing to install on Windows/macOS)
- VS Code is optional: every lab runs in a plain terminal
- About 1 GB free disk — labs are scaled down on purpose (1 MB here = 1 GB on a real server)
- No GPU needed

## Repo map

```
linux-for-ai-ml-systems/
├── setup/              # doctor.sh + how to get Linux on any computer
├── modules/
│   ├── module-1/       # The Machine Under Your Model: make_server.py, check_answers.sh
│   ├── module-2/       # Feed the Model: make_job.py, preflight.sh
│   └── module-3/       # Keep It Alive: start_lab.sh, check_answers.sh, stop_lab.sh, systemd/
├── docs/cheatsheet.md  # every command from the course on one page
├── .devcontainer/      # one-click Codespaces setup
└── .github/workflows/  # CI: runs every lab end to end on Ubuntu 24.04
```

## Share your win

Finished a module with **3 / 3**? Post it:

> *The 4-question server checkup: `pwd` · `du -sh * | sort -h` · `grep -rn ERROR logs` · `sha256sum`.
> I ran it on a server I'd never seen and found 3 problems. Try it.*

> *Before one GPU hour: Space, Owner, Secret. My pre-flight said NO-GO three times. Then GO.*

> *Slow model, screaming fan: find it, watch it, stop it. Polite first.*

## Get every course

This repo is one course in the **Transformed 2 Succeed (T2S)** membership.
Subscribe at **[transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)** to get:

- Full access to **all** T2S courses, not just this one
- New modules and courses as they're released

👉 **[Subscribe for access to all courses](https://www.transformed2succeed.com/membership)**

## License

Code: MIT. Course text and slides: © Emmanuel Naweji. See [LICENSE](LICENSE).

# Start here

You do this once. It costs nothing. Go slowly. You can't break your computer with anything on this page.

## 1. Get a Linux terminal

**The terminal is how you talk to the computer by typing. The mouse points. The terminal speaks.**

The servers that run AI are Linux, so this course is too. Pick your computer:

| Your computer | What you'll use | Follow this |
|---|---|---|
| **Windows 10 or 11** | Ubuntu inside Windows (WSL) | [windows.md](setup/windows.md) |
| **Mac** | A small Ubuntu machine (Multipass) | [mac.md](setup/mac.md) |
| **Linux** | Your own terminal | [linux.md](setup/linux.md) |
| **Chromebook** | The built-in Linux | [chromebook.md](setup/chromebook.md) |
| **Can't install anything?** | Your browser (GitHub Codespaces) | [codespaces.md](setup/codespaces.md) |

⚠️ The Mac terminal and Git Bash look like Linux, but they aren't. Some commands act differently there.

You **don't** need to install Python or Git on Windows or a Mac. They come with your Linux. You don't need a GPU either.

## 2. The Terminal Bridge

| Word | Plain words |
|---|---|
| **Folder** | A box |
| **File** | A paper in the box |
| **Command** | A sentence you type |
| **Prompt** | The computer asking "what next?" It ends in `$` |

Type after the `$`, then press **Enter**. Before you press it, guess what the computer will say:

| What you want | Type | You should see |
|---|---|---|
| Where am I? | `pwd` | Your home folder, like `/home/rosa` |
| What is here? | `ls` | A list, or nothing if it's empty |
| Walk into a box | `cd /tmp` | No message. The prompt changes |
| Go home | `cd ~` | No message. You're back |
| Stop! | **Ctrl + C** | A fresh, empty prompt |

- **No message is good news.** The terminal speaks up when something is wrong.
- **Made a typo?** You'll see `command not found`. Nothing broke. Type it again.

## 3. Get the course

In Codespaces, the course is already there. Skip the first two lines.

```bash
cd ~
git clone https://github.com/Here2ServeU/linux-for-ai-ml-systems
cd linux-for-ai-ml-systems && bash setup/doctor.sh
```

"Clone" means "download a copy". The doctor checks your machine.

**You should see:** `All 6 checks OK. You're ready.` A `[FAIL]` line tells you how to fix it.

**You're ready.** Go to **[Lesson 1: The Machine Under Your Model](lesson-01-the-machine-under-your-model/README.md)**.

## Stuck?

| You see | What it means | Do this |
|---|---|---|
| `[FAIL] Linux shell (found macOS...)` | You're in the Mac terminal | Open your Linux machine: `multipass shell ailab` |
| `[FAIL] Linux shell (found MINGW...)` | You're in Git Bash | Open **Ubuntu** from the Start menu |
| `git: command not found` | Git is missing | `sudo apt update && sudo apt install -y git` |
| `destination path ... already exists` | You already downloaded it | `cd ~/linux-for-ai-ml-systems && git pull` |
| `branches have diverged` | You cloned before Dec 21, 2026, and the history was cleaned up | Run once: `git fetch && git reset --hard origin/main`. Your lab folders are safe |
| Your folder is `~/linux-for-ai-ml` | The course has a longer name now | Rename it once: `mv ~/linux-for-ai-ml ~/linux-for-ai-ml-systems` |

**Stuck for 15 minutes?** Switch to [Codespaces](setup/codespaces.md). The course works the same there.

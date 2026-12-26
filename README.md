# Linux for AI/ML Systems

**Every model is a file on a Linux machine. Learn to read the machine.**

A hands-on course by **Emmanuel Naweji** · Transformed 2 Succeed (T2S). Plain, everyday words. Free, and safe to practice on.

## Start here

You need no IT experience. Never opened a terminal? Good, you're who this is for.

1. Follow **[START-HERE.md](START-HERE.md)**. You'll get a Linux terminal and download the course. Any computer works.
2. Open **[Lesson 1](lesson-01-the-machine-under-your-model/README.md)**. It's a free preview of the
   [full course](https://www.transformed2succeed.com/courses/linux-for-ai-ml-systems/).

## The promise

> By the end, you can walk onto a server you have never seen, find what is wrong, get a job ready to run, and keep a model alive.

## The one picture

**File at rest. Process at work.** First question on any broken server: **file problem, or process problem?**

| Station | What happens | Lesson |
|---|---|:-:|
| **1. Know the house** | Files, folders, and what a command says | 1 |
| **2. Measure** | What's big, what's wrong, what's doubled? | 2 |
| **3. Check space and owner** | Will it fit? Can it read its data? | 3 |
| **4. Lock the key** | Keep it private. Then GO | 4 |
| **5. Rescue** | Find it, watch it, stop it. Polite first | 5 |

## The journey: 5 lessons, 115 minutes

| Lesson | Title | Core idea | You do | Time |
|:-:|---|---|---|:-:|
| 1 | [The Machine Under Your Model](lesson-01-the-machine-under-your-model/README.md) | *A model is a file you can measure, and a process when it runs.* | Build a server, and find your way around | 20 min |
| 2 | [Find What Is Wrong](lesson-02-find-what-is-wrong/README.md) | *Measure before you move anything.* | Find its 3 problems, and fix them | 25 min |
| 3 | [Space and Owner](lesson-03-space-and-owner/README.md) | *The job did not die at 97%. It was doomed at 0%.* | Get two green checks before a run | 20 min |
| 4 | [Secrets and the Pre-Flight](lesson-04-secrets-and-the-pre-flight/README.md) | *Copy, prove, then delete. Never the other way round.* | Take a job from NO-GO to GO | 20 min |
| 5 | [Rescue the Slow Server](lesson-05-rescue-the-slow-server/README.md) | *Ask first. Force last.* | Rescue a slow server, with the model up | 30 min |

**20 + 25 + 20 + 20 + 30 = 115 minutes.** Setup is outside the clock. Tick each lesson off in [PROGRESS.md](PROGRESS.md).

## What this course is, and isn't

This course does not teach all of Linux. It teaches the Linux you need when an AI model lives on the machine.

**Not yet:** writing long shell scripts, networking in depth, users and groups for a big team, containers and the cloud.

## What you'll be able to do

- Find what's eating the disk, and prove a file is a copy before you delete it
- Read an error in a log, and fix the setting behind it
- Work out if a run will fit before it starts
- Keep a key out of your files, and out of Git
- Find a slow process, and stop it without hurting the others

## Check your work

| Lessons | Build the lab | Score it |
|:-:|---|---|
| 1, 2 | `cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py` | `bash check_answers.sh ...` in `~/ai-server` |
| 3, 4 | `cd ~/linux-for-ai-ml-systems/lesson-03-space-and-owner/scripts && python3 make_job.py` | `bash preflight.sh` in `~/ai-job` |
| 5 | `cd ~/linux-for-ai-ml-systems/lesson-05-rescue-the-slow-server/scripts && bash start_lab.sh` | `bash check_answers.sh ...` in `~/slow-server` |
| All | | `bash setup/ready.sh`, or `make ready` |

Watching a video that says `modules/module-1`? Those commands still work. Module 1 is Lessons 1 and 2, Module 2 is Lessons 3
and 4, and Module 3 is Lesson 5.

Keep the [cheat sheet](docs/cheatsheet.md) and the [glossary](GLOSSARY.md) open in a second tab.

## Where this course fits

This is **course 1 of 12**, and foundation 1 of 4:

| # | Course | |
|:-:|---|---|
| **1** | **Linux for AI/ML Systems** | **You are here** |
| 2 | [Python for AI/ML Systems](https://github.com/Here2ServeU/python-for-ai-ml-systems) | Build a Pet Shelter Helper |
| 3 | [DevOps for AI/ML Systems](https://github.com/Here2ServeU/devops-for-ai-ml-systems) | Save a model, test it and pack it |
| 4 | [Cloud for AI/ML Systems](https://github.com/Here2ServeU/cloud-for-ai-ml-systems) | Rent it, watch it, give it back |

## Share your win

Finished a lesson with **3 / 3**? Post it:

> *The 4-question server checkup: `pwd` · `du -sh * | sort -h` · `grep -rn ERROR logs` · `sha256sum`.
> I ran it on a server I'd never seen and found 3 problems. Try it.*

> *Before one GPU hour: Space, Owner, Secret. My pre-flight said NO-GO three times. Then GO.*

> *Slow model, screaming fan: find it, watch it, stop it. Polite first.*

## License

Code: MIT. Course text and slides: © Emmanuel Naweji. See [LICENSE](LICENSE).

**Get every course with the T2S membership: [transformed2succeed.com/membership](https://www.transformed2succeed.com/membership)**

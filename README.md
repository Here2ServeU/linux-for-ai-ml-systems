# Linux for AI/ML Systems

**Every model is a file on a Linux machine. Learn to read the machine.**

A hands-on course by **Emmanuel Naweji** · Transformed 2 Succeed (T2S). Plain, everyday words. Free, and safe to practice on.

## Start here

You need no IT experience. Never opened a terminal? Good, you're who this is for.

1. Follow **[START-HERE.md](START-HERE.md)**. You'll get a Linux terminal and download the course. Any computer works.
2. Open **[Lesson 1](lesson-01-the-machine-under-your-model/README.md)**. It's a free preview of the
   [full course](https://www.transformed2succeed.com/courses/linux-for-ai-ml-systems/).

## The promise

> By the end, you walk onto a server you've never seen, find what's wrong, check a job before it wastes a GPU hour, and
> rescue a slow model without stopping it.

## The one picture

**File at rest. Process at work.** First question on any broken server: **file problem, or process problem?**

| Station | What happens | Lesson |
|---|---|:-:|
| **1. Read the machine** | A model at rest is a file. Find it, measure it, prove it | 1 |
| **2. Check before you run** | Space, owner, secret. Then press go | 2 |
| **3. Rescue the process** | A model at work is a process. Find it, watch it, stop what's hurting it | 3 |

## The journey: 3 lessons

| Lesson | Title | Core idea | You do |
|:-:|---|---|---|
| 1 | [The Machine Under Your Model](lesson-01-the-machine-under-your-model/README.md) | *File at rest. Process at work.* | Find 3 problems on a server you've never seen |
| 2 | [Feed the Model](lesson-02-feed-the-model/README.md) | *Space. Owner. Secret.* | Take a training job from NO-GO to GO |
| 3 | [Keep It Alive](lesson-03-keep-it-alive/README.md) | *Find it. Watch it. Stop it. Polite first.* | Rescue a slow server, and keep the model alive |

Go at your own pace. Every lesson ends with a lab that scores you **3 / 3**. Tick each one off in [PROGRESS.md](PROGRESS.md).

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

| Lesson | Build the lab | Score it |
|:-:|---|---|
| 1 | `cd ~/linux-for-ai-ml-systems/lesson-01-the-machine-under-your-model/scripts && python3 make_server.py` | `bash check_answers.sh ...` in `~/ai-server` |
| 2 | `cd ~/linux-for-ai-ml-systems/lesson-02-feed-the-model/scripts && python3 make_job.py` | `bash preflight.sh` in `~/ai-job` |
| 3 | `cd ~/linux-for-ai-ml-systems/lesson-03-keep-it-alive/scripts && bash start_lab.sh` | `bash check_answers.sh ...` in `~/slow-server` |

Watching a video that says `modules/module-1`? Those commands still work. Module 1 is now Lesson 1.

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

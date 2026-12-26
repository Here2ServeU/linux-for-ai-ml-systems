# Course map

**Course 1 of 12** · Foundations 1 of 4 · 5 lessons · 115 minutes, labs included

## The one picture

File at rest. Process at work.

```text
know the house -> measure -> check space + owner -> lock the key -> rescue
```

**20 + 25 + 20 + 20 + 30 = 115 minutes.** Setup, in [START-HERE.md](START-HERE.md), is outside the clock.

## The lessons

| Lesson | Section | Time | What happens |
|---|---|:-:|---|
| **[1 The Machine Under Your Model](lesson-01-the-machine-under-your-model/README.md)** | File at Rest, Process at Work | 5 min | Work out a model's size: 8 billion numbers x 2 bytes is about 16 GB |
|  | The House Map | 5 min | Tour the main folders. Full addresses, and step by step |
|  | A Command Is a Sentence | 4 min | Read `ls -lh /var/log` as plain words. Use `--help` |
|  | Lab and checkpoint | 6 min | Build the practice server, and name its rooms |
| **[2 Find What Is Wrong](lesson-02-find-what-is-wrong/README.md)** | Nine Moves | 5 min | `pwd`, `ls`, `cd`, `cat`, `less`, `head`, `tail`, Tab and Ctrl + C |
|  | The Four-Question Checkup | 5 min | Where am I, what is big, what is wrong, what is doubled? |
|  | Pipes | 4 min | Build one pipe, a piece at a time |
|  | Lab and checkpoint | 11 min | Find the disk hog, the path typo and the duplicate |
| **[3 Space and Owner](lesson-03-space-and-owner/README.md)** | The Job That Died at 97% | 4 min | Read the log backward to the real cause |
|  | Disk Full Is a Choice | 4 min | `df -h` shows room left. `du -sh` shows who used it |
|  | Checkpoint Math, Then Owner | 5 min | 10 saves x 6 GB = 60 GB. Then read `rwx` in plain words |
|  | Lab and checkpoint | 7 min | Fix Space and Owner in run-08 |
| **[4 Secrets and the Pre-Flight](lesson-04-secrets-and-the-pre-flight/README.md)** | Keys Live in the Environment | 5 min | Move a fake key out of a settings file and into `.env` |
|  | Move Data Without Losing It | 4 min | Copy, compare fingerprints, then delete |
|  | The Pre-Flight | 3 min | Three questions, one answer: GO or NO-GO |
|  | Lab and checkpoint | 8 min | Fix Secret, and run the full pre-flight |
| **[5 Rescue the Slow Server](lesson-05-rescue-the-slow-server/README.md)** | Meet the Process | 4 min | Find a PID |
|  | Watch It Work | 4 min | Sort `top` by memory. Read free and available memory |
|  | Stop It Safely | 4 min | Ask, wait, and force only if you must |
|  | Keep It Running | 4 min | Read a systemd unit file and its `Restart=` line |
|  | Lab and checkpoint | 14 min | Stop the two troublemakers. Keep the model up. Then `ready` |

## The promise, and what proves it

> By the end, you can walk onto a server you have never seen, find what is wrong, get a job ready to run, and keep a model alive.

`bash setup/ready.sh` (or `make ready`) runs one check for each lesson.

| Lesson | What proves it |
|:-:|---|
| 1 | You reach `~/ai-server` by its full address, and step by step |
| 2 | `check_answers.sh` says 3 / 3 |
| 3 | `preflight.sh` marks Space and Owner as GO |
| 4 | `preflight.sh` says 3 / 3 and GO |
| 5 | 3 / 3, the model is still up, and `ready` is green |

## Where it leads

Next: [Python for AI/ML Systems](https://github.com/Here2ServeU/python-for-ai-ml-systems). Later:
[Zero to AI/ML Systems Engineering](https://github.com/Here2ServeU/zero-2-ai-systems-engineer) from Chapter 01, and every ARK lesson.

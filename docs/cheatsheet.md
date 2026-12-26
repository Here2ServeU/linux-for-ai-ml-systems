# Cheat sheet · Linux for AI/ML Systems

## The 4-question server checkup

| # | Question | Command |
|:-:|---|---|
| 1 | Where am I? | `pwd` · `ls -lh` |
| 2 | What's big? | `du -sh * \| sort -h` |
| 3 | What's wrong? | `grep -rn ERROR logs` |
| 4 | What's doubled? | `sha256sum file` |

## Nine moves cover most days

| Command | What it does |
|---|---|
| `pwd` | Where am I? |
| `ls -lh` | What's here? Long list, human sizes |
| `cd folder` · `cd ..` · `cd ~` | Walk in · step back · go home |
| `cat file` · `less file` | Read a file (`q` quits less) |
| `head` · `tail` · `tail -f` | First/last 10 lines · follow a live log |
| `Tab` | Auto-complete names |
| `↑` · `history` | Re-run what you typed before |
| `Ctrl-C` | Stop whatever is running |
| `man cmd` · `cmd --help` | The built-in manual |

## Find, inspect, measure

| Command | What it does |
|---|---|
| `find ~ -name '*.safetensors'` | Find files by name |
| `find ~ -size +5M` | Find files over 5 MB |
| `du -sh *` | Size of each thing here |
| `du -ah dir \| sort -rh \| head -5` | 5 biggest things in dir |
| `df -h` | Free space on each disk |
| `grep -rn WORD dir` | Every line with WORD, with file + line number |
| `file thing` | What type of file is this? |
| `sha256sum file` | Fingerprint: same bytes, same string |
| `sed -i 's/old/new/' file` | Search and replace inside a file |
| `rm -r dir` | Delete a folder. **No undo.** |

## Symbols

| Symbol | Meaning |
|---|---|
| `$` | The prompt. Never type it. |
| `# note` | A comment, ignored |
| `-lh` | Stacked flags (`-l -h`) |
| `~` | Your home folder |
| `*` | Wildcard: any name |
| `A \| B` | Pipe: A's output into B |
| `A && B` | Run B only if A worked |
| `'quotes'` | Keep a pattern in one piece |
| `2>/dev/null` | Hide error messages |

## The house map

`/` front door · `/home` your desk · `/opt` workshop · `/etc` rule book ·
`/var/log` diary · `/tmp` scratch paper · `/dev` devices (GPUs: `/dev/nvidia0`) ·
`/proc` live feed

---

## Lessons 3 and 4 · Before one GPU hour: Space, Owner, Secret

| Command | What it does |
|---|---|
| `df -h ~` | The disk bar: used, free, % full |
| `du -sh * \| sort -h` | Who's using the space (biggest last) |
| checkpoints × GB each | Space the run will need. Do this math first |
| `ls -l file` | Read the permission string: `-rw-r--r--` |
| `chmod 644 file` · `chmod 600 file` | Everyone reads / only you. Folders: `755` |
| `chmod u+r file` | Add read for the owner |
| `sudo chown user:group file` | Change who owns it |
| `chmod 777` | **Never.** Anyone on the machine could change it |
| `export KEY=value` | Put a value in the environment |
| `set -a; source .env; set +a` | Load every line of `.env` into the environment |
| `echo ${KEY:0:6}` | Check a key is loaded without printing all of it |
| `.gitignore` → `.env` | Secrets never reach Git |
| `cp -a src dst` · `rsync -a src/ dst/` | Copy, keeping times and permissions |
| `sha256sum -c SHA256SUMS` | Prove every copy matches. **Then** delete |

## Lesson 5 · Find it, watch it, stop it

| Command | What it does |
|---|---|
| `ps aux --sort=-%cpu \| head -5` | Top CPU users |
| `ps aux --sort=-rss \| head -5` | Top memory users (RSS, in KB) |
| `pgrep -a name` | PID + full command for a name |
| `top` | Live view. `P` CPU, `M` memory, `q` quit |
| `free -h` | Machine memory. Read the `available` column |
| `nvidia-smi` | GPU memory and use |
| `cmd &` · `jobs` · `fg` · `$!` | Background, list, bring back, last background PID |
| `kill PID` | SIGTERM: "please stop" (it can clean up) |
| `kill -9 PID` | SIGKILL: forced, no cleanup. **Last**, and check the PID first |
| `systemctl status name` | Running? Main PID? Last log lines |
| `journalctl -u name -f` | Follow a service's logs |
| `Restart=on-failure` | systemd brings it back if it crashes |

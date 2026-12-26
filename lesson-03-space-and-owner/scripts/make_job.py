#!/usr/bin/env python3
"""
Lessons 3 and 4 lab: build a training job that is NOT ready to run.

    python3 make_job.py            # build ~/ai-job (and its archive ~/ai-archive)
    python3 make_job.py --reset    # wipe both and rebuild (practice again)
    python3 make_job.py --dir /tmp/ai-job --archive /tmp/ai-archive

Sizes are scaled: 1 MB here stands for 1 GB on a real server.
Everything is deterministic, so every student sees the same numbers.

The job has three pre-flight failures:
  1. Space  - the run will write more checkpoints than the disk has room for
              (an old run is still on the disk, and its archive copy is broken)
  2. Owner  - the job is not allowed to read its own dataset
  3. Secret - the Hugging Face token is pasted into a config file
"""
import argparse
import hashlib
import os
import random
import shutil
import stat
import sys
from pathlib import Path

KiB = 1024
MiB = 1024 * KiB
SEED = 20261201  # fixed seed -> same bytes -> same sha256 for everyone
CKPT_SIZE = 6 * MiB - 4 * KiB  # one checkpoint: weights + optimizer state
FAKE_TOKEN = "hf_T2SlabFAKEtoken0000notARealKey9"

HERE = Path(__file__).resolve().parent


def blob(path: Path, size: int, seed: int) -> None:
    """Write `size` deterministic pseudo-random bytes (fully allocated on disk)."""
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(random.Random(seed).randbytes(size))


def text(path: Path, body: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(body.lstrip("\n"))


def jsonl(path: Path, size: int, seed: int) -> None:
    rng = random.Random(seed)
    words = ("linux model gpu disk file owner secret token train serve "
             "loss batch epoch weight layer checkpoint space key log").split()
    lines, total, i = [], 0, 0
    while total < size:
        sent = " ".join(rng.choice(words) for _ in range(rng.randint(8, 24)))
        line = f'{{"id": {i}, "text": "{sent}"}}\n'
        lines.append(line)
        total += len(line)
        i += 1
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("".join(lines)[:size])


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build(job: Path, archive: Path) -> None:
    # --- the base model ------------------------------------------------------
    blob(job / "models/llama-3-1b/model.safetensors", 2 * MiB - 16 * KiB, SEED)
    text(job / "models/llama-3-1b/config.json",
         '{\n  "architecture": "LlamaForCausalLM",\n  "params": "1B",\n  "dtype": "bfloat16"\n}\n')

    # --- the dataset (PROBLEM 2: nobody may read it) --------------------------
    train = job / "datasets/train.jsonl"
    jsonl(train, 8 * MiB, SEED + 1)
    jsonl(job / "datasets/eval.jsonl", 600 * KiB, SEED + 2)

    # --- last week's run, still on the disk (PROBLEM 1) -----------------------
    old = job / "checkpoints/run-07"
    sums = []
    for n, step in enumerate(range(1000, 11000, 1000)):
        f = old / f"step-{step}.pt"
        blob(f, CKPT_SIZE, SEED + 100 + n)
        sums.append(f"{sha256(f)}  step-{step}.pt\n")
    text(old / "SHA256SUMS", "".join(sums))

    # Its archive copy on the other disk. One copy died halfway: the archive
    # LOOKS complete (10 files) but step-7000.pt is cut short.
    arch = archive / "run-07"
    arch.mkdir(parents=True, exist_ok=True)
    for f in sorted(old.glob("step-*.pt")):
        shutil.copyfile(f, arch / f.name)
    broken = arch / "step-7000.pt"
    broken.write_bytes(broken.read_bytes()[: CKPT_SIZE // 2])
    shutil.copyfile(old / "SHA256SUMS", arch / "SHA256SUMS")
    text(arch / "COPY-LOG.txt", """
2026-12-01 23:58:10 copy run-07 -> ai-archive started
2026-12-02 00:03:41 copied step-1000.pt ... step-6000.pt
2026-12-02 00:04:12 WARN network blip during step-7000.pt (retried? unknown)
2026-12-02 00:06:55 copied step-8000.pt ... step-10000.pt
2026-12-02 00:06:55 copy finished: 10 files
""")

    # --- configs (PROBLEM 3: a secret pasted into a config) -------------------
    text(job / "configs/train.yaml", f"""
# Fine-tuning job: run-08
run_name: run-08
base_model: models/llama-3-1b/model.safetensors
dataset: datasets/train.jsonl
checkpoint_dir: checkpoints/run-08
total_steps: 10000
save_every: 1000
checkpoint_gb: 6
hf_token: {FAKE_TOKEN}
""")
    text(job / "configs/disk.yaml", f"""
# The volume this job lives on (scaled: 1 MB here = 1 GB for real)
disk_gb: 100
# The other disk, where finished runs are archived
archive: {archive}
""")
    text(job / ".gitignore", ".env\ncheckpoints/\n")

    # --- the job script itself ------------------------------------------------
    text(job / "train.sh", """
#!/usr/bin/env bash
# The training job. It refuses to start until the pre-flight says GO.
cd "$(dirname "$0")"
bash preflight.sh >/dev/null || { echo "NO-GO: run  bash preflight.sh  and fix what it reports."; exit 1; }
echo "GO: run-08 started. (In a real job, the GPU hours start now.)"
""")

    # --- the briefing ----------------------------------------------------------
    text(job / "README-FIRST.txt", """
Welcome to ai-job. Run-08 is booked on a GPU tonight. It is not ready.

Before you spend one GPU hour, check three things:

  1 - Space:  will 10 checkpoints x 6 GB fit on this disk?
  2 - Owner:  can the job read its dataset?
  3 - Secret: is the token loaded from the environment and kept private?

Ask the pre-flight first and watch it refuse:
  bash preflight.sh

Fix one thing at a time. Measure, prove, then act:
  - never delete data until you have PROVED a good copy exists (sha256sum -c)
  - never chmod 777
  - never paste a key into a file you might commit

When the pre-flight says GO with Score: 3 / 3, start the job:
  bash train.sh

Your archive disk is ~/ai-archive. Sizes are scaled: 1 MB here = 1 GB.
""")
    shutil.copyfile(HERE / "preflight.sh", job / "preflight.sh")

    # Last: lock the dataset (no read for anyone, owner can still fix it).
    os.chmod(train, 0o200)


def wipe(path: Path) -> None:
    # A dataset with no read bit is still deletable, but make sure dirs are writable.
    for p in path.rglob("*"):
        if p.is_dir():
            p.chmod(p.stat().st_mode | stat.S_IRWXU)
    shutil.rmtree(path)


def main() -> int:
    ap = argparse.ArgumentParser(description="Build the training job for Lessons 3 and 4.")
    ap.add_argument("--dir", default=str(Path.home() / "ai-job"),
                    help="where to build the job (default: ~/ai-job)")
    ap.add_argument("--archive", default=str(Path.home() / "ai-archive"),
                    help="the archive disk (default: ~/ai-archive)")
    ap.add_argument("--reset", action="store_true",
                    help="delete the existing job and archive, then rebuild")
    args = ap.parse_args()
    job = Path(args.dir).expanduser().resolve()
    archive = Path(args.archive).expanduser().resolve()

    for root, marker in ((job, "README-FIRST.txt"), (archive, "run-07")):
        if root.exists():
            if not args.reset:
                print(f"{root} already exists. Use --reset to rebuild it.")
                return 1
            if not (root / marker).exists():
                print(f"Refusing to delete {root}: it doesn't look like a lab folder.")
                return 1
            wipe(root)

    build(job, archive)
    print(f"Built your training job at {job}")
    print(f"Archive disk at {archive}")
    print(f"Next:  cd {job} && cat README-FIRST.txt")
    return 0


if __name__ == "__main__":
    sys.exit(main())

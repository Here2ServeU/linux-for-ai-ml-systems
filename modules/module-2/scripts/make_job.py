"""This lab moved to lesson-03-space-and-owner. The old path still works."""
import runpy
import sys
from pathlib import Path

real = Path(__file__).resolve().parents[3] / "lesson-03-space-and-owner/scripts/make_job.py"
sys.path.insert(0, str(real.parent))
runpy.run_path(str(real), run_name="__main__")

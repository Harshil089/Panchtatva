from __future__ import annotations

import subprocess
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent


def run(script_name: str) -> None:
    subprocess.run([sys.executable, str(ROOT / script_name)], check=True)


def main() -> None:
    for script in ["train_diabetes.py", "train_hypertension.py", "train_anemia.py", "export_onnx.py", "evaluate.py"]:
        print(f"\n>>> Running {script}")
        run(script)


if __name__ == "__main__":
    main()

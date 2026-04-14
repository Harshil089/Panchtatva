from __future__ import annotations

from pathlib import Path

import numpy as np
import onnxruntime as ort
import pandas as pd


ROOT = Path(__file__).resolve().parent
MODELS_DIR = ROOT / "models"

MODEL_CONFIG = {
    "diabetes": {
        "model": MODELS_DIR / "diabetes.onnx",
        "test_split": ROOT / "data" / "diabetes_test_split.csv",
        "label": "Outcome",
    },
    "hypertension": {
        "model": MODELS_DIR / "hypertension.onnx",
        "test_split": ROOT / "data" / "hypertension_test_split.csv",
        "label": "HTN",
    },
    "anemia": {
        "model": MODELS_DIR / "anemia.onnx",
        "test_split": ROOT / "data" / "anemia_test_split.csv",
        "label": "Anemia",
    },
}


def run_demo_inference(model_name: str, model_path: Path, split_path: Path, label_column: str) -> None:
    if not model_path.exists() or not split_path.exists():
        print(f"Skipping {model_name}: missing {model_path.name} or {split_path.name}")
        return

    session = ort.InferenceSession(model_path.as_posix(), providers=["CPUExecutionProvider"])
    sample = pd.read_csv(split_path).drop(columns=[label_column]).head(5).astype(np.float32)
    input_name = session.get_inputs()[0].name
    outputs = session.run(None, {input_name: sample.to_numpy()})
    predictions = np.array(outputs[0]).reshape(-1)
    probabilities = outputs[1]

    print(f"\n=== {model_name.title()} ONNX Verification ===")
    print(f"Model size: {model_path.stat().st_size / 1024:.2f} KB")
    for index, prediction in enumerate(predictions):
        probability = probabilities[index]
        if isinstance(probability, dict):
            score = float(probability.get(1, 0.0))
        else:
            score = float(np.array(probability).reshape(-1)[-1])
        print(f"Row {index + 1}: prediction={int(prediction)} probability={score:.4f}")


def main() -> None:
    for model_name, config in MODEL_CONFIG.items():
        run_demo_inference(
            model_name=model_name,
            model_path=config["model"],
            split_path=config["test_split"],
            label_column=config["label"],
        )


if __name__ == "__main__":
    main()

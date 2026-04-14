from __future__ import annotations

from pathlib import Path

import numpy as np
import onnxruntime as ort
import pandas as pd
from sklearn.metrics import (
    accuracy_score,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
    roc_auc_score,
)


ROOT = Path(__file__).resolve().parent
MODELS_DIR = ROOT / "models"

MODEL_CONFIG = {
    "Diabetes": {
        "model": MODELS_DIR / "diabetes.onnx",
        "split": ROOT / "data" / "diabetes_test_split.csv",
        "label": "Outcome",
    },
    "Hypertension": {
        "model": MODELS_DIR / "hypertension.onnx",
        "split": ROOT / "data" / "hypertension_test_split.csv",
        "label": "HTN",
    },
    "Anemia": {
        "model": MODELS_DIR / "anemia.onnx",
        "split": ROOT / "data" / "anemia_test_split.csv",
        "label": "Anemia",
    },
}


def parse_probability(raw_value: object) -> float:
    if isinstance(raw_value, dict):
        return float(raw_value.get(1, 0.0))

    array = np.array(raw_value).reshape(-1)
    return float(array[-1])


def evaluate_model(disease: str, config: dict[str, Path | str]) -> tuple[dict[str, float], np.ndarray]:
    model_path = Path(config["model"])
    split_path = Path(config["split"])
    label_column = str(config["label"])

    if not model_path.exists() or not split_path.exists():
        raise FileNotFoundError(
            f"Artifacts missing for {disease}. Train the model before running evaluate.py."
        )

    data = pd.read_csv(split_path)
    x_test = data.drop(columns=[label_column]).astype(np.float32)
    y_test = data[label_column].to_numpy()

    session = ort.InferenceSession(model_path.as_posix(), providers=["CPUExecutionProvider"])
    input_name = session.get_inputs()[0].name
    outputs = session.run(None, {input_name: x_test.to_numpy()})
    predictions = np.array(outputs[0]).reshape(-1).astype(int)
    probabilities = np.array([parse_probability(value) for value in outputs[1]])

    metrics = {
        "Accuracy": accuracy_score(y_test, predictions),
        "Precision": precision_score(y_test, predictions, zero_division=0),
        "Recall": recall_score(y_test, predictions, zero_division=0),
        "F1": f1_score(y_test, predictions, zero_division=0),
        "AUC": roc_auc_score(y_test, probabilities),
        "Model size (KB)": model_path.stat().st_size / 1024,
    }
    return metrics, confusion_matrix(y_test, predictions)


def main() -> None:
    rows = {}
    confusion_matrices = {}

    for disease, config in MODEL_CONFIG.items():
        metrics, matrix = evaluate_model(disease, config)
        rows[disease] = metrics
        confusion_matrices[disease] = matrix

    print("\n=== Unified ONNX Evaluation ===")
    print(pd.DataFrame(rows).T.round(4).to_string())

    print("\n=== Confusion Matrices ===")
    for disease, matrix in confusion_matrices.items():
        print(f"\n{disease}:")
        print(matrix)


if __name__ == "__main__":
    main()

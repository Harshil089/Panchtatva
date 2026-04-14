from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd
from onnxmltools.convert.common.data_types import FloatTensorType
from sklearn.ensemble import RandomForestClassifier
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    f1_score,
    precision_score,
    recall_score,
    roc_auc_score,
)
from sklearn.model_selection import RandomizedSearchCV, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import MinMaxScaler
from skl2onnx import convert_sklearn


RANDOM_STATE = 42
ROOT = Path(__file__).resolve().parent
MODELS_DIR = ROOT / "models"
MODELS_DIR.mkdir(exist_ok=True)
PREPROCESSING_PATH = ROOT / "preprocessing_params.json"
TEST_SPLIT_PATH = ROOT / "data" / "anemia_test_split.csv"
SEVERITY_RULES_PATH = ROOT / "data" / "anemia_severity_rules.json"
FEATURE_COLUMNS = [
    "Age",
    "Sex",
    "Hemoglobin",
    "PregnancyStatus",
    "DietScore",
    "BMI",
    "FatigueSymptom",
    "DizzinessSymptom",
]


def synthesize_dataset(rows: int = 2000) -> pd.DataFrame:
    rng = np.random.default_rng(RANDOM_STATE)
    age = rng.integers(12, 81, size=rows)
    sex = rng.integers(0, 2, size=rows)
    pregnancy = np.where(sex == 1, rng.binomial(1, 0.12, size=rows), 0)
    diet_score = rng.integers(0, 11, size=rows)
    bmi = np.clip(rng.normal(22.5, 4.0, size=rows), 14.5, 38.0)

    hemoglobin = (
        13.5
        - pregnancy * 1.1
        - (10 - diet_score) * 0.18
        - np.maximum(0, 20 - bmi) * 0.08
        - (age < 18) * 0.35
        + rng.normal(0, 1.3, size=rows)
    )
    hemoglobin = np.clip(hemoglobin, 5.5, 18.0)
    fatigue = (rng.random(rows) < np.clip((11.5 - hemoglobin) / 4, 0.05, 0.85)).astype(int)
    dizziness = (rng.random(rows) < np.clip((11.2 - hemoglobin) / 4.5, 0.04, 0.75)).astype(int)

    thresholds = np.where(pregnancy == 1, 11.0, np.where(sex == 1, 12.0, 13.0))
    labels = (hemoglobin < thresholds).astype(int)
    flip_mask = rng.random(rows) < 0.05
    labels[flip_mask] = 1 - labels[flip_mask]

    severity = []
    for hb, preg, is_female in zip(hemoglobin, pregnancy, sex):
        if preg == 1:
            if hb < 7:
                severity.append("severe")
            elif hb < 10:
                severity.append("moderate")
            elif hb < 11:
                severity.append("mild")
            else:
                severity.append("normal")
        elif is_female == 1:
            if hb < 8:
                severity.append("severe")
            elif hb < 11:
                severity.append("moderate")
            elif hb < 12:
                severity.append("mild")
            else:
                severity.append("normal")
        else:
            if hb < 8:
                severity.append("severe")
            elif hb < 11:
                severity.append("moderate")
            elif hb < 13:
                severity.append("mild")
            else:
                severity.append("normal")

    return pd.DataFrame(
        {
            "Age": age,
            "Sex": sex,
            "Hemoglobin": hemoglobin.round(2),
            "PregnancyStatus": pregnancy,
            "DietScore": diet_score,
            "BMI": bmi.round(2),
            "FatigueSymptom": fatigue,
            "DizzinessSymptom": dizziness,
            "Anemia": labels,
            "Severity": severity,
        }
    )


def metrics_row(y_true: pd.Series, predictions: np.ndarray, probabilities: np.ndarray) -> dict[str, float]:
    return {
        "Accuracy": accuracy_score(y_true, predictions),
        "Precision": precision_score(y_true, predictions, zero_division=0),
        "Recall": recall_score(y_true, predictions, zero_division=0),
        "F1": f1_score(y_true, predictions, zero_division=0),
        "ROC-AUC": roc_auc_score(y_true, probabilities),
    }


def save_preprocessing_params(scaler: MinMaxScaler, medians: dict[str, float]) -> None:
    payload = json.loads(PREPROCESSING_PATH.read_text()) if PREPROCESSING_PATH.exists() else {}
    payload["anemia"] = {
        "feature_order": FEATURE_COLUMNS,
        "medians": medians,
        "min": dict(zip(FEATURE_COLUMNS, scaler.data_min_.tolist())),
        "max": dict(zip(FEATURE_COLUMNS, scaler.data_max_.tolist())),
    }
    PREPROCESSING_PATH.write_text(json.dumps(payload, indent=2))


def save_severity_rules() -> None:
    payload = {
        "pregnant": {"mild": "<11", "moderate": "<10", "severe": "<7"},
        "female": {"mild": "<12", "moderate": "<11", "severe": "<8"},
        "male": {"mild": "<13", "moderate": "<11", "severe": "<8"},
    }
    SEVERITY_RULES_PATH.write_text(json.dumps(payload, indent=2))


def main() -> None:
    data = synthesize_dataset()
    data.to_csv(ROOT / "data" / "anemia_synth.csv", index=False)

    x_train, x_temp, y_train, y_temp = train_test_split(
        data[FEATURE_COLUMNS],
        data["Anemia"],
        test_size=0.4,
        stratify=data["Anemia"],
        random_state=RANDOM_STATE,
    )
    x_val, x_test, y_val, y_test = train_test_split(
        x_temp,
        y_temp,
        test_size=0.5,
        stratify=y_temp,
        random_state=RANDOM_STATE,
    )

    logistic_pipeline = Pipeline(
        [
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", MinMaxScaler()),
            ("classifier", LogisticRegression(max_iter=500, random_state=RANDOM_STATE)),
        ]
    )
    logistic_pipeline.fit(x_train, y_train)

    rf_pipeline = Pipeline(
        [
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", MinMaxScaler()),
            (
                "classifier",
                RandomForestClassifier(
                    n_estimators=200,
                    max_depth=10,
                    random_state=RANDOM_STATE,
                ),
            ),
        ]
    )
    search = RandomizedSearchCV(
        rf_pipeline,
        param_distributions={
            "classifier__max_depth": [6, 8, 10, 12, None],
            "classifier__min_samples_split": [2, 4, 6, 8],
            "classifier__min_samples_leaf": [1, 2, 3, 4],
            "classifier__max_features": ["sqrt", "log2", None],
        },
        n_iter=10,
        cv=5,
        scoring="roc_auc",
        random_state=RANDOM_STATE,
        n_jobs=-1,
        verbose=1,
    )
    search.fit(x_train, y_train)
    best_rf = search.best_estimator_

    logistic_probs = logistic_pipeline.predict_proba(x_test)[:, 1]
    logistic_preds = (logistic_probs >= 0.5).astype(int)
    rf_probs = best_rf.predict_proba(x_test)[:, 1]
    rf_preds = (rf_probs >= 0.5).astype(int)

    comparison = {
        "Logistic Regression": metrics_row(y_test, logistic_preds, logistic_probs),
        "Random Forest": metrics_row(y_test, rf_preds, rf_probs),
    }
    print("\n=== Anemia Model Comparison ===")
    print(pd.DataFrame(comparison).T.round(4).to_string())

    logistic_onnx = convert_sklearn(
        logistic_pipeline,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "anemia_logreg.onnx").write_bytes(logistic_onnx.SerializeToString())

    rf_onnx = convert_sklearn(
        best_rf,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "anemia.onnx").write_bytes(rf_onnx.SerializeToString())

    x_test.assign(Anemia=y_test.values).to_csv(TEST_SPLIT_PATH, index=False)
    save_preprocessing_params(
        scaler=logistic_pipeline.named_steps["scaler"],
        medians=x_train.median().to_dict(),
    )
    save_severity_rules()
    (ROOT / "data" / "anemia_metrics.json").write_text(json.dumps(comparison, indent=2))
    print(f"\nSaved anemia artifacts to {MODELS_DIR}")


if __name__ == "__main__":
    main()

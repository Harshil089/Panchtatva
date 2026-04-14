from __future__ import annotations

import json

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

from artifact_contract import (
    ROOT,
    build_model_manifest,
    build_preprocessing_config,
    publish_json,
    publish_model,
    upsert_model_manifest,
    upsert_preprocessing_config,
)


RANDOM_STATE = 42
MODELS_DIR = ROOT / "models"
MODELS_DIR.mkdir(exist_ok=True)
TEST_SPLIT_PATH = ROOT / "data" / "anemia_test_split.csv"
SEVERITY_RULES_PATH = ROOT / "data" / "anemia_severity_rules.json"
DATA_PATH = ROOT / "data" / "anemia.csv"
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


def build_dataset_from_actual_csv(raw_data: pd.DataFrame) -> pd.DataFrame:
    required_columns = {"Gender", "Hemoglobin", "Result"}
    missing = required_columns - set(raw_data.columns)
    if missing:
        raise ValueError(f"Anemia dataset is missing columns: {sorted(missing)}")

    rng = np.random.default_rng(RANDOM_STATE)
    sex = raw_data["Gender"].astype(int).clip(0, 1)
    hemoglobin = raw_data["Hemoglobin"].astype(float).clip(5.0, 18.5)
    age = np.clip(rng.normal(31, 14, size=len(raw_data)).round(), 12, 80).astype(int)
    pregnancy = ((sex == 1) & (age >= 18) & (age <= 45) & (rng.random(len(raw_data)) < 0.16)).astype(int)

    mch = raw_data["MCH"].astype(float) if "MCH" in raw_data.columns else pd.Series(22.0, index=raw_data.index)
    mchc = raw_data["MCHC"].astype(float) if "MCHC" in raw_data.columns else pd.Series(30.0, index=raw_data.index)
    mcv = raw_data["MCV"].astype(float) if "MCV" in raw_data.columns else pd.Series(82.0, index=raw_data.index)

    diet_score = np.clip(np.round(8.5 - (12.5 - hemoglobin) * 1.3 + rng.normal(0, 1.4, len(raw_data))), 0, 10).astype(int)
    bmi = np.clip(19 + (mcv - 80) * 0.11 + (mchc - 30) * 0.45 + rng.normal(0, 2.4, len(raw_data)), 14.5, 38.0)
    fatigue = (rng.random(len(raw_data)) < np.clip((11.8 - hemoglobin) / 4.2, 0.08, 0.88)).astype(int)
    dizziness = (rng.random(len(raw_data)) < np.clip((11.4 - hemoglobin) / 4.6, 0.05, 0.78)).astype(int)

    labels = raw_data["Result"].astype(int).clip(0, 1)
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


def load_training_dataset() -> pd.DataFrame:
    if DATA_PATH.exists():
        raw_data = pd.read_csv(DATA_PATH)
        if set(FEATURE_COLUMNS + ["Anemia"]).issubset(raw_data.columns):
            data = raw_data[FEATURE_COLUMNS + ["Anemia"]].copy()
            if "Severity" not in raw_data.columns:
                data["Severity"] = "normal"
            else:
                data["Severity"] = raw_data["Severity"]
            return data
        return build_dataset_from_actual_csv(raw_data)

    return synthesize_dataset()


def metrics_row(y_true: pd.Series, predictions: np.ndarray, probabilities: np.ndarray) -> dict[str, float]:
    return {
        "Accuracy": accuracy_score(y_true, predictions),
        "Precision": precision_score(y_true, predictions, zero_division=0),
        "Recall": recall_score(y_true, predictions, zero_division=0),
        "F1": f1_score(y_true, predictions, zero_division=0),
        "ROC-AUC": roc_auc_score(y_true, probabilities),
    }


def save_preprocessing_params(scaler: MinMaxScaler, medians: dict[str, float]) -> None:
    upsert_preprocessing_config(
        "anemia",
        build_preprocessing_config(
            feature_order=FEATURE_COLUMNS,
            medians=medians,
            mins=dict(zip(FEATURE_COLUMNS, scaler.data_min_.tolist())),
            maxs=dict(zip(FEATURE_COLUMNS, scaler.data_max_.tolist())),
            label_column="Anemia",
            notes=[
                "Anemia training features are app-aligned.",
                "If the source CSV only includes lab columns, missing app features are derived statistically from those lab values.",
            ],
        ),
    )


def save_severity_rules() -> None:
    payload = {
        "pregnant": {"mild": "<11", "moderate": "<10", "severe": "<7"},
        "female": {"mild": "<12", "moderate": "<11", "severe": "<8"},
        "male": {"mild": "<13", "moderate": "<11", "severe": "<8"},
    }
    publish_json(payload, SEVERITY_RULES_PATH, "knowledge_base/anemia_severity_rules.json")


def main() -> None:
    data = load_training_dataset()
    data.to_csv(ROOT / "data" / "anemia_app_ready.csv", index=False)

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
    local_model_path = MODELS_DIR / "anemia.onnx"
    app_model_path = publish_model(local_model_path, "anemia")
    upsert_model_manifest(
        "anemia",
        build_model_manifest(
            model_name="anemia",
            feature_order=FEATURE_COLUMNS,
            metrics=comparison["Random Forest"],
            local_model_path=local_model_path,
            app_model_path=app_model_path,
            top_factors=["Hemoglobin", "FatigueSymptom", "DietScore"],
            extras={"search_best_params": search.best_params_},
        ),
    )
    print(f"\nSaved anemia artifacts to {MODELS_DIR}")


if __name__ == "__main__":
    main()

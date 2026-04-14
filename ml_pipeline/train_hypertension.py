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
    publish_model,
    upsert_model_manifest,
    upsert_preprocessing_config,
)


RANDOM_STATE = 42
MODELS_DIR = ROOT / "models"
MODELS_DIR.mkdir(exist_ok=True)
TEST_SPLIT_PATH = ROOT / "data" / "hypertension_test_split.csv"
FEATURE_COLUMNS = [
    "Age",
    "Sex",
    "BMI",
    "SystolicBP",
    "DiastolicBP",
    "SmokingFreq",
    "AlcoholFreq",
    "SaltIntake",
    "PhysicalActivity",
    "FamilyHistory",
]


def synthesize_dataset(rows: int = 2000) -> pd.DataFrame:
    rng = np.random.default_rng(RANDOM_STATE)
    age = rng.integers(18, 81, size=rows)
    sex = rng.integers(0, 2, size=rows)
    bmi = np.clip(rng.normal(24 + age * 0.06, 4.5, size=rows), 16, 45)
    physical_activity = np.clip(180 - age * 1.4 + rng.normal(0, 25, size=rows), 0, 200)
    smoking = rng.integers(0, 4, size=rows)
    alcohol = rng.integers(0, 4, size=rows)
    salt = rng.integers(0, 4, size=rows)
    family_history = rng.integers(0, 2, size=rows)

    systolic_bp = (
        92
        + age * 0.68
        + bmi * 0.9
        + smoking * 2.2
        + alcohol * 1.6
        + salt * 2.4
        - physical_activity * 0.05
        + family_history * 5.5
        + rng.normal(0, 8, size=rows)
    )
    diastolic_bp = (
        58
        + age * 0.28
        + bmi * 0.52
        + smoking * 1.4
        + alcohol * 0.9
        + salt * 1.8
        - physical_activity * 0.02
        + family_history * 3.0
        + rng.normal(0, 6, size=rows)
    )

    systolic_bp = np.clip(systolic_bp, 80, 220)
    diastolic_bp = np.clip(diastolic_bp, 50, 130)
    labels = ((systolic_bp >= 130) | (diastolic_bp >= 80)).astype(int)

    flip_mask = rng.random(rows) < 0.05
    labels[flip_mask] = 1 - labels[flip_mask]

    return pd.DataFrame(
        {
            "Age": age,
            "Sex": sex,
            "BMI": bmi.round(2),
            "SystolicBP": systolic_bp.round(1),
            "DiastolicBP": diastolic_bp.round(1),
            "SmokingFreq": smoking,
            "AlcoholFreq": alcohol,
            "SaltIntake": salt,
            "PhysicalActivity": physical_activity.round(1),
            "FamilyHistory": family_history,
            "HTN": labels,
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
    upsert_preprocessing_config(
        "hypertension",
        build_preprocessing_config(
            feature_order=FEATURE_COLUMNS,
            medians=medians,
            mins=dict(zip(FEATURE_COLUMNS, scaler.data_min_.tolist())),
            maxs=dict(zip(FEATURE_COLUMNS, scaler.data_max_.tolist())),
            label_column="HTN",
            notes=["Hypertension training data is synthesized with rule-based correlations and 5% label noise."],
        ),
    )


def main() -> None:
    data = synthesize_dataset()
    data.to_csv(ROOT / "data" / "hypertension_synth.csv", index=False)

    x_train, x_temp, y_train, y_temp = train_test_split(
        data[FEATURE_COLUMNS],
        data["HTN"],
        test_size=0.4,
        stratify=data["HTN"],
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
    print("\n=== Hypertension Model Comparison ===")
    print(pd.DataFrame(comparison).T.round(4).to_string())

    logistic_onnx = convert_sklearn(
        logistic_pipeline,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "hypertension_logreg.onnx").write_bytes(logistic_onnx.SerializeToString())

    rf_onnx = convert_sklearn(
        best_rf,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "hypertension.onnx").write_bytes(rf_onnx.SerializeToString())

    x_test.assign(HTN=y_test.values).to_csv(TEST_SPLIT_PATH, index=False)
    save_preprocessing_params(
        scaler=logistic_pipeline.named_steps["scaler"],
        medians=x_train.median().to_dict(),
    )
    (ROOT / "data" / "hypertension_metrics.json").write_text(json.dumps(comparison, indent=2))
    local_model_path = MODELS_DIR / "hypertension.onnx"
    app_model_path = publish_model(local_model_path, "hypertension")
    upsert_model_manifest(
        "hypertension",
        build_model_manifest(
            model_name="hypertension",
            feature_order=FEATURE_COLUMNS,
            metrics=comparison["Random Forest"],
            local_model_path=local_model_path,
            app_model_path=app_model_path,
            top_factors=["SystolicBP", "DiastolicBP", "BMI"],
            extras={"search_best_params": search.best_params_},
        ),
    )
    print(f"\nSaved hypertension artifacts to {MODELS_DIR}")


if __name__ == "__main__":
    main()

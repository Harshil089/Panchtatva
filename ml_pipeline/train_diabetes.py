from __future__ import annotations

import json
from pathlib import Path

import numpy as np
import pandas as pd
import shap
from onnxmltools import convert_xgboost
from onnxmltools.convert.common.data_types import FloatTensorType
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    precision_score,
    recall_score,
    f1_score,
    roc_auc_score,
)
from sklearn.model_selection import RandomizedSearchCV, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import MinMaxScaler
from skl2onnx import convert_sklearn
from xgboost import XGBClassifier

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
SHAP_OUTPUT_PATH = ROOT / "data" / "shap_diabetes.json"
TEST_SPLIT_PATH = ROOT / "data" / "diabetes_test_split.csv"
ZERO_AS_MISSING = ["Glucose", "BloodPressure", "SkinThickness", "Insulin", "BMI"]
FEATURE_COLUMNS = [
    "Pregnancies",
    "Glucose",
    "BloodPressure",
    "SkinThickness",
    "Insulin",
    "BMI",
    "DiabetesPedigreeFunction",
    "Age",
]


def resolve_data_path() -> Path:
    candidates = [
        ROOT / "data" / "diabetes.csv",
        ROOT / "data" / "pima_indians_diabetes.csv",
    ]
    for candidate in candidates:
        if candidate.exists():
            return candidate

    raise FileNotFoundError(
        "Expected a diabetes dataset at ml_pipeline/data/diabetes.csv "
        "or ml_pipeline/data/pima_indians_diabetes.csv."
    )


def load_dataset() -> pd.DataFrame:
    data = pd.read_csv(resolve_data_path())
    missing_columns = set(FEATURE_COLUMNS + ["Outcome"]) - set(data.columns)
    if missing_columns:
        raise ValueError(f"Missing expected columns: {sorted(missing_columns)}")

    return data.copy()


def apply_class_conditional_imputation(df: pd.DataFrame) -> tuple[pd.DataFrame, dict[str, dict[str, float]]]:
    cleaned = df.copy()
    cleaned[ZERO_AS_MISSING] = cleaned[ZERO_AS_MISSING].replace(0, np.nan)
    medians: dict[str, dict[str, float]] = {}

    for outcome_value in sorted(cleaned["Outcome"].unique()):
        subset = cleaned.loc[cleaned["Outcome"] == outcome_value, ZERO_AS_MISSING]
        medians[str(int(outcome_value))] = subset.median().to_dict()
        for column in ZERO_AS_MISSING:
            cleaned.loc[
                (cleaned["Outcome"] == outcome_value) & cleaned[column].isna(),
                column,
            ] = medians[str(int(outcome_value))][column]

    cleaned[ZERO_AS_MISSING] = cleaned[ZERO_AS_MISSING].fillna(cleaned[ZERO_AS_MISSING].median())
    return cleaned, medians


def calculate_scale_pos_weight(y: pd.Series) -> float:
    positives = max(int(y.sum()), 1)
    negatives = max(len(y) - positives, 1)
    return negatives / positives


def build_xgb_search(scale_pos_weight: float) -> RandomizedSearchCV:
    estimator = XGBClassifier(
        objective="binary:logistic",
        eval_metric="logloss",
        n_estimators=200,
        max_depth=5,
        learning_rate=0.05,
        scale_pos_weight=scale_pos_weight,
        subsample=0.9,
        colsample_bytree=0.9,
        random_state=RANDOM_STATE,
    )

    search_space = {
        "max_depth": [3, 4, 5, 6, 7],
        "learning_rate": [0.01, 0.03, 0.05, 0.07, 0.1],
        "subsample": [0.7, 0.8, 0.9, 1.0],
        "colsample_bytree": [0.7, 0.8, 0.9, 1.0],
        "min_child_weight": [1, 3, 5, 7],
    }
    return RandomizedSearchCV(
        estimator=estimator,
        param_distributions=search_space,
        n_iter=10,
        cv=5,
        scoring="roc_auc",
        random_state=RANDOM_STATE,
        n_jobs=-1,
        verbose=1,
    )


def metrics_row(y_true: pd.Series, predictions: np.ndarray, probabilities: np.ndarray) -> dict[str, float]:
    return {
        "Accuracy": accuracy_score(y_true, predictions),
        "Precision": precision_score(y_true, predictions, zero_division=0),
        "Recall": recall_score(y_true, predictions, zero_division=0),
        "F1": f1_score(y_true, predictions, zero_division=0),
        "ROC-AUC": roc_auc_score(y_true, probabilities),
    }


def print_comparison_table(results: dict[str, dict[str, float]]) -> None:
    table = pd.DataFrame(results).T.round(4)
    print("\n=== Diabetes Model Comparison ===")
    print(table.to_string())


def save_preprocessing_params(
    medians: dict[str, dict[str, float]],
    global_medians: dict[str, float],
    scaler: MinMaxScaler,
) -> None:
    mins = dict(zip(FEATURE_COLUMNS, scaler.data_min_.tolist()))
    maxs = dict(zip(FEATURE_COLUMNS, scaler.data_max_.tolist()))
    config = build_preprocessing_config(
        feature_order=FEATURE_COLUMNS,
        medians=global_medians,
        mins=mins,
        maxs=maxs,
        label_column="Outcome",
        zero_as_missing=ZERO_AS_MISSING,
        class_conditional_medians=medians,
        app_feature_defaults=global_medians,
        notes=[
            "App inference uses global medians because the outcome label is unknown at runtime.",
            "Class-conditional medians are retained for auditability and offline retraining parity.",
        ],
    )
    upsert_preprocessing_config("diabetes", config)


def export_logistic_pipeline(model: Pipeline) -> None:
    onnx_model = convert_sklearn(
        model,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "diabetes_logreg.onnx").write_bytes(onnx_model.SerializeToString())


def export_xgboost_model(model: XGBClassifier) -> None:
    onnx_model = convert_xgboost(
        model,
        initial_types=[("float_input", FloatTensorType([None, len(FEATURE_COLUMNS)]))],
        target_opset=17,
    )
    (MODELS_DIR / "diabetes.onnx").write_bytes(onnx_model.SerializeToString())


def save_shap_summary(model: XGBClassifier, x_test: pd.DataFrame) -> list[dict[str, float | str]]:
    explainer = shap.TreeExplainer(model)
    sample = x_test.head(100)
    shap_values = explainer.shap_values(sample)
    if isinstance(shap_values, list):
        shap_values = shap_values[0]
    mean_abs_shap = np.abs(shap_values).mean(axis=0)
    indices = np.argsort(mean_abs_shap)[::-1][:3]
    payload = [
        {
            "feature": FEATURE_COLUMNS[index],
            "mean_abs_shap": float(mean_abs_shap[index]),
        }
        for index in indices
    ]
    publish_json(payload, SHAP_OUTPUT_PATH, "shap_diabetes.json")
    return payload


def save_test_split(x_test: pd.DataFrame, y_test: pd.Series) -> None:
    output = x_test.copy()
    output["Outcome"] = y_test.values
    output.to_csv(TEST_SPLIT_PATH, index=False)


def main() -> None:
    data = load_dataset()
    cleaned, medians = apply_class_conditional_imputation(data)
    features = cleaned[FEATURE_COLUMNS]
    labels = cleaned["Outcome"]

    x_train, x_temp, y_train, y_temp = train_test_split(
        features,
        labels,
        test_size=0.4,
        stratify=labels,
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

    scale_pos_weight = calculate_scale_pos_weight(y_train)
    xgb_search = build_xgb_search(scale_pos_weight)
    xgb_search.fit(x_train, y_train)
    best_xgb = xgb_search.best_estimator_

    logistic_probs = logistic_pipeline.predict_proba(x_test)[:, 1]
    logistic_preds = (logistic_probs >= 0.5).astype(int)

    xgb_probs = best_xgb.predict_proba(x_test)[:, 1]
    xgb_preds = (xgb_probs >= 0.5).astype(int)

    comparison = {
        "Logistic Regression": metrics_row(y_test, logistic_preds, logistic_probs),
        "XGBoost": metrics_row(y_test, xgb_preds, xgb_probs),
    }
    print_comparison_table(comparison)

    feature_importances = pd.Series(best_xgb.feature_importances_, index=FEATURE_COLUMNS)
    print("\n=== Diabetes XGBoost Feature Importances ===")
    print(feature_importances.sort_values(ascending=False).head(8).round(4).to_string())

    shap_payload = save_shap_summary(best_xgb, x_test)
    save_test_split(x_test, y_test)
    export_logistic_pipeline(logistic_pipeline)
    export_xgboost_model(best_xgb)
    save_preprocessing_params(
        medians,
        global_medians=cleaned[FEATURE_COLUMNS].median().to_dict(),
        scaler=logistic_pipeline.named_steps["scaler"],
    )

    metrics_path = ROOT / "data" / "diabetes_metrics.json"
    metrics_path.write_text(json.dumps(comparison, indent=2))
    local_model_path = MODELS_DIR / "diabetes.onnx"
    app_model_path = publish_model(local_model_path, "diabetes")
    upsert_model_manifest(
        "diabetes",
        build_model_manifest(
            model_name="diabetes",
            feature_order=FEATURE_COLUMNS,
            metrics=comparison["XGBoost"],
            local_model_path=local_model_path,
            app_model_path=app_model_path,
            top_factors=[item["feature"] for item in shap_payload],
            extras={"search_best_params": xgb_search.best_params_},
        ),
    )
    print(f"\nSaved diabetes artifacts to {MODELS_DIR}")


if __name__ == "__main__":
    main()

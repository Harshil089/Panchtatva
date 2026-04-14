from __future__ import annotations

import json
import shutil
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parent
APP_ROOT = ROOT.parent / "rural_health_ai"
APP_ASSETS_DIR = APP_ROOT / "assets"
APP_MODELS_DIR = APP_ASSETS_DIR / "models"

LOCAL_PREPROCESSING_PATH = ROOT / "preprocessing_params.json"
APP_PREPROCESSING_PATH = APP_ASSETS_DIR / "preprocessing_params.json"
LOCAL_MANIFEST_PATH = ROOT / "model_manifest.json"
APP_MANIFEST_PATH = APP_ASSETS_DIR / "model_manifest.json"

SCHEMA_VERSION = 2


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def _default_preprocessing_contract() -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "generated_at": utc_now(),
        "models": {},
    }


def _default_manifest() -> dict[str, Any]:
    return {
        "schema_version": SCHEMA_VERSION,
        "generated_at": utc_now(),
        "models": {},
    }


def _load_json(path: Path, default: dict[str, Any]) -> dict[str, Any]:
    if not path.exists():
        return default
    return json.loads(path.read_text())


def _json_safe(value: Any) -> Any:
    if isinstance(value, dict):
        return {str(key): _json_safe(item) for key, item in value.items()}
    if isinstance(value, list):
        return [_json_safe(item) for item in value]
    if isinstance(value, tuple):
        return [_json_safe(item) for item in value]
    if hasattr(value, "item"):
        return value.item()
    return value


def _write_json_both(local_path: Path, app_path: Path, payload: dict[str, Any]) -> None:
    local_path.parent.mkdir(parents=True, exist_ok=True)
    app_path.parent.mkdir(parents=True, exist_ok=True)
    serialized = json.dumps(_json_safe(payload), indent=2)
    local_path.write_text(serialized)
    app_path.write_text(serialized)


def upsert_preprocessing_config(model_name: str, config: dict[str, Any]) -> None:
    payload = _load_json(LOCAL_PREPROCESSING_PATH, _default_preprocessing_contract())
    payload["schema_version"] = SCHEMA_VERSION
    payload["generated_at"] = utc_now()
    payload.setdefault("models", {})
    payload["models"][model_name] = config
    _write_json_both(LOCAL_PREPROCESSING_PATH, APP_PREPROCESSING_PATH, payload)


def upsert_model_manifest(model_name: str, manifest: dict[str, Any]) -> None:
    payload = _load_json(LOCAL_MANIFEST_PATH, _default_manifest())
    payload["schema_version"] = SCHEMA_VERSION
    payload["generated_at"] = utc_now()
    payload.setdefault("models", {})
    payload["models"][model_name] = manifest
    _write_json_both(LOCAL_MANIFEST_PATH, APP_MANIFEST_PATH, payload)


def publish_model(local_model_path: Path, target_name: str) -> Path:
    APP_MODELS_DIR.mkdir(parents=True, exist_ok=True)
    app_model_path = APP_MODELS_DIR / f"{target_name}.onnx"
    shutil.copy2(local_model_path, app_model_path)
    return app_model_path


def publish_json(payload: Any, local_path: Path, app_relative_path: str) -> Path:
    serialized = json.dumps(_json_safe(payload), indent=2)
    local_path.parent.mkdir(parents=True, exist_ok=True)
    local_path.write_text(serialized)

    app_path = APP_ASSETS_DIR / app_relative_path
    app_path.parent.mkdir(parents=True, exist_ok=True)
    app_path.write_text(serialized)
    return app_path


def build_preprocessing_config(
    *,
    feature_order: list[str],
    medians: dict[str, float],
    mins: dict[str, float],
    maxs: dict[str, float],
    label_column: str,
    zero_as_missing: list[str] | None = None,
    class_conditional_medians: dict[str, dict[str, float]] | None = None,
    app_feature_defaults: dict[str, float] | None = None,
    notes: list[str] | None = None,
) -> dict[str, Any]:
    return {
        "feature_order": feature_order,
        "label_column": label_column,
        "imputation": {
            "strategy": "median",
            "medians": medians,
            "zero_as_missing": zero_as_missing or [],
            "class_conditional_medians": class_conditional_medians or {},
        },
        "normalization": {
            "strategy": "minmax",
            "min": mins,
            "max": maxs,
        },
        "app_feature_defaults": app_feature_defaults or medians,
        "notes": notes or [],
    }


def build_model_manifest(
    *,
    model_name: str,
    feature_order: list[str],
    metrics: dict[str, float],
    local_model_path: Path,
    app_model_path: Path,
    positive_class_index: int = 1,
    top_factors: list[str] | None = None,
    extras: dict[str, Any] | None = None,
) -> dict[str, Any]:
    return {
        "model_name": model_name,
        "feature_order": feature_order,
        "positive_class_index": positive_class_index,
        "local_model_path": str(local_model_path.relative_to(ROOT)),
        "app_model_asset": app_model_path.relative_to(APP_ROOT).as_posix(),
        "size_kb": round(local_model_path.stat().st_size / 1024, 2),
        "metrics": metrics,
        "top_factors": top_factors or [],
        "generated_at": utc_now(),
        "extras": extras or {},
    }

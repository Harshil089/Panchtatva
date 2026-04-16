#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "${ROOT_DIR}/ml_pipeline"
python3 -m pip install -r requirements.txt
python3 train_diabetes.py
python3 train_hypertension.py
python3 train_anemia.py
python3 export_onnx.py

mkdir -p "${ROOT_DIR}/rural_health_ai/assets/models"
cp models/*.onnx "${ROOT_DIR}/rural_health_ai/assets/models/"
cp preprocessing_params.json "${ROOT_DIR}/rural_health_ai/assets/"
cp model_manifest.json "${ROOT_DIR}/rural_health_ai/assets/"
if [ -f "${ROOT_DIR}/ml_pipeline/data/shap_diabetes.json" ]; then
  cp "${ROOT_DIR}/ml_pipeline/data/shap_diabetes.json" "${ROOT_DIR}/rural_health_ai/assets/"
fi

cd "${ROOT_DIR}/rural_health_ai"
flutter pub get
flutter build apk --release --split-per-abi

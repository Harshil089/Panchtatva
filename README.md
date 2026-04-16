# Panchtatva

## ML setup

Install the Python dependencies:

```bash
pip install -r requirements.txt
```

Run the full ML pipeline:

```bash
python3 ml_pipeline/train_all.py
```

That command will:

- train the diabetes, hypertension, and anemia models
- export ONNX files into `ml_pipeline/models/`
- verify ONNX inference and run evaluation scripts
- publish app-ready artifacts directly into `rural_health_ai/assets/`

The generated app assets include:

- `rural_health_ai/assets/models/diabetes.onnx`
- `rural_health_ai/assets/models/hypertension.onnx`
- `rural_health_ai/assets/models/anemia.onnx`
- `rural_health_ai/assets/preprocessing_params.json`
- `rural_health_ai/assets/model_manifest.json`
- `rural_health_ai/assets/shap_diabetes.json`
- `rural_health_ai/assets/knowledge_base/anemia_severity_rules.json`

Datasets expected by the pipeline:

- `ml_pipeline/data/diabetes.csv`
- `ml_pipeline/data/anemia.csv`

If `ml_pipeline/data/anemia.csv` is lab-only, the training script derives the missing app-facing features before fitting so the exported model still matches the mobile feature contract.

## End-to-end run

### 1. Run the Python pipeline and generate `.onnx` files

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
python3 ml_pipeline/train_all.py
```

This will generate:

- `ml_pipeline/models/diabetes.onnx`
- `ml_pipeline/models/hypertension.onnx`
- `ml_pipeline/models/anemia.onnx`
- updated `ml_pipeline/preprocessing_params.json`
- updated `ml_pipeline/model_manifest.json`

### 2. Copy models into Flutter assets

The training scripts already publish the generated models and JSON contracts directly into:

- `rural_health_ai/assets/models/`
- `rural_health_ai/assets/preprocessing_params.json`
- `rural_health_ai/assets/model_manifest.json`
- `rural_health_ai/assets/shap_diabetes.json`

If you ever need to copy them manually, use:

```bash
cp ml_pipeline/models/*.onnx rural_health_ai/assets/models/
cp ml_pipeline/preprocessing_params.json rural_health_ai/assets/
cp ml_pipeline/model_manifest.json rural_health_ai/assets/
cp ml_pipeline/data/shap_diabetes.json rural_health_ai/assets/
```

### 3. Run Flutter on first boot

From the Flutter app directory:

```bash
cd rural_health_ai
flutter pub get
flutter run --target lib/main.dart
```

If this is the first Android boot on a clean machine, also run:

```bash
flutter doctor
flutter devices
flutter run --target lib/main.dart -d <device-id>
```

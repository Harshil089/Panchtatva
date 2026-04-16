# Panchtatva

Panchtatva is an offline-first rural health screening assistant for Android. It combines on-device ML risk scoring for diabetes, hypertension, and anemia with local voice guidance, local retrieval-augmented health education, native-device OCR for lab reports, local explainability, and optional on-device LLM summaries when the phone has enough resources.

## Demo Setup In 5 Minutes

- Install Python 3.11+, Android Studio, Flutter, and an Android device or emulator.
- Create and activate a virtual environment, then install Python dependencies with `pip install -r requirements.txt`.
- Run `python3 ml_pipeline/train_all.py` to generate and publish ONNX models and preprocessing contracts into Flutter assets.
- In [rural_health_ai](/Users/harshilbuch/Panchtatva/rural_health_ai), run `flutter pub get`.
- Start the app with `flutter run` for debug or `flutter build apk --release --split-per-abi` for release packaging.

## Architecture

```text
                        +-----------------------------+
                        |        Python ML Pipeline   |
                        | train_* + export + eval     |
                        +-------------+---------------+
                                      |
                                      v
                  +-------------------------------------------+
                  |   Flutter Assets / Contracts / Models     |
                  | .onnx | preprocessing_params | snippets    |
                  +----------------+--------------------------+
                                   |
         +-------------------------+--------------------------+
         |                                                    |
         v                                                    v
+------------------------+                     +-----------------------------+
|   Flutter Presentation |                     | Native Android / On-device  |
| voice-first checkups   |                     | llama.cpp + OCR + device    |
| results / simulation   |                     | info / release packaging     |
+-----------+------------+                     +---------------+-------------+
            |                                                    |
            v                                                    v
   +-------------------+                             +------------------------+
   | Local Services    |                             | Local Persistence      |
   | ML + RAG + XAI    |                             | SQLCipher DB + updates |
   +-------------------+                             +------------------------+
```

## Project Overview

- `ml_pipeline/`: training, evaluation, ONNX export, preprocessing contracts, and artifact publishing.
- `rural_health_ai/`: Flutter Android app with voice-first flows, OCR, simulation, household management, campaign mode, FAQ, local LLM hooks, and report generation.
- `requirements.txt`: root Python dependency entrypoint.
- `build.sh`: one-command local model build plus APK build.

## Train The Models

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
python3 ml_pipeline/train_all.py
```

This generates:

- `ml_pipeline/models/diabetes.onnx`
- `ml_pipeline/models/hypertension.onnx`
- `ml_pipeline/models/anemia.onnx`
- `ml_pipeline/preprocessing_params.json`
- `ml_pipeline/model_manifest.json`
- `ml_pipeline/data/shap_diabetes.json`

The pipeline also publishes app-ready copies into:

- `rural_health_ai/assets/models/`
- `rural_health_ai/assets/preprocessing_params.json`
- `rural_health_ai/assets/model_manifest.json`
- `rural_health_ai/assets/shap_diabetes.json`

## Run The Flutter App

```bash
cd rural_health_ai
flutter pub get
flutter run
```

First launch flow:

- splash preloads ONNX models, knowledge base, update scan, and local AI capability
- onboarding explains offline, voice, and privacy behavior
- language selection persists English, Hindi, or Marathi
- home launches new checkup, FAQ, household, or campaign mode

## Build Release APK

Set signing environment variables first:

```bash
export KEYSTORE_PATH=/absolute/path/to/release.keystore
export KEY_ALIAS=release
export KEY_PASSWORD=your_key_password
export STORE_PASSWORD=your_store_password
```

Then build:

```bash
cd rural_health_ai
flutter build apk --release --split-per-abi
```

Release artifacts will be generated under:

- `rural_health_ai/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `rural_health_ai/build/app/outputs/flutter-apk/app-x86_64-release.apk`

## One-Command Local Build

```bash
bash build.sh
```

`build.sh` trains all three models, verifies/export them, publishes assets, and builds the split-per-ABI release APK.

## Offline Model Update Format

Drop a ZIP file named like `rural_health_update_v1.1.0.zip` into app documents or external storage. The ZIP should contain:

```json
{
  "version": "1.1.0",
  "models_updated": ["diabetes", "hypertension"],
  "improvements": "Improved accuracy for Indian population based on NFHS-5 data",
  "min_app_version": "1.0.0"
}
```

The archive may include one or more of:

- `diabetes.onnx`
- `hypertension.onnx`
- `anemia.onnx`
- `health_snippets.json`

## Hackathon Pitch Summary

Panchtatva turns an Android phone into an offline village health assistant. It screens for diabetes, hypertension, and anemia with explainable on-device intelligence, local voice guidance, and private encrypted storage. It is designed for ASHA workers and rural families where connectivity is unreliable but early detection matters.

## Feature Checklist

- [x] Offline-first Android Flutter app
- [x] Voice-first multilingual checkup flow
- [x] On-device ML screening for diabetes, hypertension, and anemia
- [x] Explainability with factor bars and natural-language summaries
- [x] Local RAG health knowledge base
- [x] Local LLM integration path with lite-mode fallback
- [x] OCR lab report scanning
- [x] Household and family tracking
- [x] Campaign screening mode
- [x] What-if lifestyle simulation
- [x] Safety alerts and confidence scoring
- [x] Local encrypted SQLCipher persistence
- [x] Offline model update mechanism
- [x] Demo/debug integration test screen

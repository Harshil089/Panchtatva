You are an expert Flutter developer and ML engineer. Build a complete, production-quality foundation for an offline-first multi-disease rural health AI assistant Android app. Do everything below in one pass — do not stop to ask clarifying questions.

---

## PART A: Python ML Training Pipeline

Create a complete Python project at `ml_pipeline/` with the following structure:

ml_pipeline/
├── data/                  # put sample CSVs here
├── train_diabetes.py
├── train_hypertension.py
├── train_anemia.py
├── export_onnx.py
├── evaluate.py
├── requirements.txt
└── preprocessing_params.json  # output: normalization stats

### Diabetes model (train_diabetes.py)
- Dataset: Pima Indians Diabetes Dataset (768 rows, 8 features: Pregnancies, Glucose, BloodPressure, SkinThickness, Insulin, BMI, DiabetesPedigreeFunction, Age → Outcome)
- Preprocessing: treat zero values in Glucose, BloodPressure, SkinThickness, Insulin, BMI as NaN → impute with class-conditional medians
- Train two models: Logistic Regression AND XGBoost (n_estimators=200, max_depth=5, learning_rate=0.05, scale_pos_weight=auto)
- Stratified 60/20/20 split
- Hyperparameter tuning: RandomizedSearchCV on XGBoost (10 iterations, 5-fold CV)
- Metrics on test set: Accuracy, Precision, Recall, F1, ROC-AUC — print a rich comparison table
- Feature importances: print top 8 features for XGBoost
- SHAP: compute SHAP values on 100 test samples, save top-3 feature names and mean |SHAP| per feature to `shap_diabetes.json`
- Export best model to `models/diabetes.onnx` using onnxmltools/skl2onnx
- Save preprocessing params (class-conditional medians, min-max scaler stats) to `preprocessing_params.json`

### Hypertension model (train_hypertension.py)
- Synthesize a realistic training dataset of 2000 rows using the following clinical rules + noise (since NHANES access requires registration):
  - Features: Age (18-80), Sex (0/1), BMI (16-45), SystolicBP (80-220), DiastolicBP (50-130), SmokingFreq (0-3), AlcoholFreq (0-3), SaltIntake (0-3), PhysicalActivity (0-200 mins/week), FamilyHistory (0/1)
  - Label logic: HTN = 1 if SystolicBP >= 130 OR DiastolicBP >= 80, adjusted with probabilistic noise (flip ~5% of labels)
  - Add realistic correlations: age positively correlated with BP, BMI with BP, etc.
- Same pipeline: LR + Random Forest (n_estimators=200, max_depth=10) with RandomizedSearchCV
- Same metrics and export to `models/hypertension.onnx`

### Anemia model (train_anemia.py)
- Synthesize 2000 rows using NFHS/WHO clinical thresholds:
  - Features: Age, Sex, Hemoglobin (g/dL), PregnancyStatus (0/1), DietScore (0-10), BMI, FatigueSymptom (0/1), DizzinessSymptom (0/1)
  - Label: Anemia = 1 if Hb < 12 (women) or Hb < 13 (men), or Hb < 11 (pregnant), adjusted with noise
  - Severity: also output mild/moderate/severe categories (store as separate JSON for rules)
- Same pipeline, export to `models/anemia.onnx`

### Export script (export_onnx.py)
- Verify each .onnx file loads correctly with onnxruntime
- Run inference on 5 test rows, print predictions with probabilities
- Print model size in KB

### Evaluate script (evaluate.py)
- Load all three .onnx models
- Run on test splits, print a unified evaluation table:
  Disease | Accuracy | Precision | Recall | F1 | AUC | Model size (KB)
- Also print confusion matrices

### requirements.txt
- All dependencies with pinned versions: numpy, pandas, scikit-learn, xgboost, lightgbm, onnxmltools, skl2onnx, onnxruntime, shap, matplotlib

---

## PART B: Flutter Project Setup

Create a complete Flutter project called `rural_health_ai/` targeting Android (minSdkVersion 24, targetSdk 34).

### pubspec.yaml — include ALL these dependencies with latest stable versions:
- sqflite, sqflite_sqlcipher (encrypted DB)
- riverpod (flutter_riverpod + hooks_riverpod)
- go_router
- flutter_tts
- speech_to_text
- onnxruntime (or ffi + onnxruntime native bindings)
- path_provider
- shared_preferences
- encrypt (AES for extra field encryption)
- google_mlkit_text_recognition (for OCR later)
- permission_handler
- lottie (animations)
- fl_chart (for SHAP bar charts and simulation charts)
- intl
- freezed + json_serializable (for models)
- dio (for optional sync)
- logger

### Project folder structure — create ALL directories and stub files:

lib/
├── main.dart
├── app.dart                         # GoRouter setup, ProviderScope
├── core/
│   ├── constants/
│   │   ├── app_colors.dart          # full color system: green/yellow/red risk colors, brand colors
│   │   ├── app_text_styles.dart     # all text styles
│   │   └── app_strings.dart        # all UI strings (English) — structured as a class with static consts
│   ├── utils/
│   │   ├── logger.dart
│   │   ├── extensions.dart          # useful extension methods
│   │   └── validators.dart
│   └── errors/
│       └── failures.dart
├── data/
│   ├── database/
│   │   ├── app_database.dart        # SQLCipher DB init, schema v1
│   │   ├── dao/
│   │   │   ├── checkup_dao.dart
│   │   │   └── household_dao.dart
│   │   └── models/
│   │       ├── checkup_entity.dart
│   │       └── household_entity.dart
│   ├── repositories/
│   │   ├── checkup_repository.dart
│   │   └── household_repository.dart
│   └── datasources/
│       └── local_data_source.dart
├── domain/
│   ├── entities/
│   │   ├── checkup.dart             # Freezed: all input fields + risk scores
│   │   ├── risk_result.dart         # Freezed: disease, probability, level (low/medium/high), top_factors
│   │   ├── recommendation.dart
│   │   └── household_member.dart
│   ├── usecases/
│   │   ├── calculate_risk_usecase.dart
│   │   ├── generate_explanation_usecase.dart
│   │   ├── save_checkup_usecase.dart
│   │   └── get_household_usecase.dart
│   └── repositories/
│       ├── i_checkup_repository.dart
│       └── i_household_repository.dart
├── ml/
│   ├── onnx_runner.dart             # loads .onnx from assets, runs inference via FFI
│   ├── preprocessor.dart            # feature engineering, imputation, normalization
│   ├── feature_builder.dart         # builds feature vector from CheckupInput domain entity
│   ├── imputer.dart                 # smart missing-value inference
│   └── models/
│       └── ml_result.dart
├── presentation/
│   ├── providers/
│   │   ├── checkup_provider.dart    # StateNotifier for active checkup session
│   │   ├── ml_provider.dart         # async risk inference provider
│   │   └── language_provider.dart
│   ├── screens/
│   │   ├── splash/
│   │   │   └── splash_screen.dart
│   │   ├── language/
│   │   │   └── language_selection_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── checkup/
│   │   │   ├── checkup_intro_screen.dart
│   │   │   ├── step1_basic_info_screen.dart
│   │   │   ├── step2_body_measures_screen.dart
│   │   │   ├── step3_vitals_screen.dart
│   │   │   ├── step4_lifestyle_screen.dart
│   │   │   ├── step5_symptoms_screen.dart
│   │   │   └── checkup_provider_scope.dart
│   │   ├── results/
│   │   │   ├── results_screen.dart
│   │   │   └── explanation_screen.dart
│   │   ├── simulation/
│   │   │   └── simulation_screen.dart
│   │   └── household/
│   │       └── household_screen.dart
│   └── widgets/
│       ├── risk_card.dart           # colored risk card widget (green/yellow/red + disease icon)
│       ├── voice_button.dart        # animated mic button with ripple
│       ├── step_progress_bar.dart
│       ├── pictogram_selector.dart  # grid of icon+label selectable tiles
│       ├── offline_badge.dart       # top bar badge showing offline/online status
│       └── shap_bar_chart.dart     # horizontal bar chart for feature importances
└── assets/
    ├── models/
    │   ├── diabetes.onnx
    │   ├── hypertension.onnx
    │   └── anemia.onnx
    ├── preprocessing_params.json
    ├── shap_diabetes.json
    └── knowledge_base/
        └── health_snippets.json     # stub: 20 curated health facts for diabetes, HTN, anemia

### Implement fully (not stubs) these files:

**app_colors.dart** — Define:
- riskLow = Color(0xFF2E7D32), riskMedium = Color(0xFFF57F17), riskHigh = Color(0xFFC62828)
- riskLowBg, riskMediumBg, riskHighBg (light versions)
- brandPrimary, brandSecondary, neutral shades
- All as static const

**checkup.dart (Freezed entity)** — Fields:
String id, DateTime timestamp, String householdId,
int? age, String? sex, double? weight, double? height,
double? systolicBP, double? diastolicBP,
double? glucose, double? hemoglobin,
int? smokingFreq, int? alcoholFreq, int? physicalActivityMins,
int? saltIntake, int? dietScore,
bool? fatigue, bool? dizziness, bool? frequentUrination, bool? blurredVision,
bool? isPregnant, int? numberOfChildren,
String? language,
— computed: double? get bmi => (weight != null && height != null) ? weight! / (height!/100)^2 : null

**risk_result.dart (Freezed)** — Fields:
String disease, double probability, RiskLevel level (enum: low/medium/high), List<String> topFactors, double confidence

**preprocessor.dart** — Implement:
- `Map<String, dynamic> loadParams(String jsonString)` — parses preprocessing_params.json
- `List<double> buildDiabetesFeatureVector(Checkup c, Map params)` — returns 8-element vector with imputation and normalization
- `List<double> buildHypertensionFeatureVector(Checkup c, Map params)` — 10-element
- `List<double> buildAnemiaFeatureVector(Checkup c, Map params)` — 8-element
- Each function handles null inputs gracefully using median imputation from params

**onnx_runner.dart** — Implement:
- `Future<void> loadModels()` — loads all 3 .onnx files from assets using path_provider
- `Future<List<double>> runInference(String modelName, List<double> features)` — wraps onnxruntime call
- Singleton pattern, lazy loading

**app_database.dart** — Implement:
- SQLCipher init with a device-derived key (use deviceId hash)
- Schema: CREATE TABLE checkups (all Checkup fields as columns, JSON blob for risk_results), CREATE TABLE households (id, name, village)
- Version 1 migration

**checkup_provider.dart** — StateNotifier<CheckupState>:
- CheckupState: currentStep (0-5), checkupData (Checkup), isLoading, error
- Actions: updateField(field, value), nextStep(), prevStep(), resetCheckup()

**ml_provider.dart** — AsyncNotifierProvider:
- Runs onnx_runner inference when checkup is complete
- Returns List<RiskResult>

**home_screen.dart** — Implement fully:
- AppBar with app title + offline badge
- Large welcome greeting in selected language
- Three big cards: "New Checkup" (heart icon), "My Reports" (clipboard icon), "Health Tips" (bulb icon)
- Each card navigates via GoRouter
- Mic FAB at bottom-right: tapping speaks "Say 'start checkup' to begin"

**step1_basic_info_screen.dart** — Implement fully:
- TTS speaks the question on screen load: "How old is the person?"
- Age input: big +/− stepper (min 1, max 110) + numeric display
- Gender selection: three large icon buttons (Male/Female/Other) with labels
- Voice input button that listens and parses "45 years" → sets age
- Progress bar at top (1/5)
- Back/Next buttons

**risk_card.dart** — Implement fully:
- Accepts: disease name, RiskResult
- Shows: disease icon (SVG or emoji), disease name, colored badge (Low/Medium/High) with background matching risk level, probability as a percentage bar, a "Explain" button
- Smooth color transitions

**offline_badge.dart** — Implement:
- Uses Connectivity package to detect status
- Shows green "Online" or amber "Offline" pill in AppBar
- Tapping shows a snackbar explaining what works offline

### android/ configuration:
- Set minSdkVersion 24
- Add RECORD_AUDIO, INTERNET, READ_EXTERNAL_STORAGE permissions in AndroidManifest.xml
- Configure SQLCipher ProGuard rules
- Set applicationId = com.ruralhealth.ai

### assets in pubspec.yaml:
- Register all model files, json files, knowledge_base folder

Finally, provide:
1. Full step-by-step instructions to run the Python pipeline and get the .onnx files
2. How to copy models into Flutter assets
3. `flutter run` command with any required flags for first boot

Make all code production quality — no TODO stubs in the critical files listed above. Use proper null safety, const constructors, and clean architecture patterns throughout.

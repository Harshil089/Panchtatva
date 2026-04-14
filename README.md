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

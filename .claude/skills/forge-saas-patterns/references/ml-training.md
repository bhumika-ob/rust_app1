# Training models on your own machine (free compute only)

## Decide first: do you need training?
| Need | Try first | Train when |
| --- | --- | --- |
| Predict a number or a yes/no from your data (no-show risk, churn, spam) | a rule or heuristic | you have ≥ a few thousand labelled rows and the rule is clearly beaten |
| Rank / recommend (templates, send times) | popularity or simple scoring | enough interaction data to learn from |
| Language tasks (tone, classification of text) | a prompt to a provider model, then RAG | evals show prompting fails AND local hardware can fine-tune a small model |
| Forecasting (RSVP curve, load) | moving averages / seasonality | history covers several cycles |

## What runs where (free)
| Your machine | Practical options |
| --- | --- |
| CPU only, 8–16 GB RAM | scikit-learn, LightGBM, XGBoost, CatBoost; small text classifiers (TF-IDF + logistic regression); sentence-embedding + classifier using a small pretrained embedding model |
| Apple Silicon, 16–32 GB | the above + MLX / PyTorch MPS fine-tunes of small models (≈ ≤ 3B parameters, LoRA) |
| NVIDIA GPU 8–12 GB VRAM | LoRA/QLoRA on ≈ 1–3B models; full fine-tune of small encoders (e.g. BERT-size) |
| NVIDIA GPU 16–24 GB VRAM | QLoRA on ≈ 7–8B models; batch inference |
Larger than this needs paid compute → out of scope; choose a smaller model,
classic ML, or prompting/RAG instead. Check each model's licence for
commercial use before training on it.

## Data rules
- Read-only from dev databases or exports; aggregate and de-identify.
- Consent: tenant data used only where your terms allow; never mix one
  tenant's private content into a shared model without opt-in.
- No leakage: split by time or by tenant; features must exist at prediction time.
- Document the dataset (DATASET.md) and keep the extraction script in the repo.

## Training hygiene
- Config file + fixed seeds; one script reproduces the model.
- Track runs locally (MLflow file store, or a runs.csv with params + metrics).
- Compare against the baseline on the same untouched test set.
- Class imbalance: stratified splits, class weights, threshold tuning on validation.
- Language models: LoRA/QLoRA with PEFT; small learning rate; evaluate on
  held-out prompts with the same rubric as the prompting baseline.

## Evaluation
- Task metrics + calibration (if probabilities are shown to users).
- Per-segment metrics (plan, language, region, device) — flag gaps > 5 points.
- Error analysis: 20–50 worst cases reviewed and written up.
- MODEL_CARD.md: intended use, out-of-scope use, data, metrics, limits, risks.

## Serving in the app
- Export a versioned artifact (ONNX / joblib / safetensors), load once at
  startup or in a worker, validate inputs, timeout + fallback to baseline.
- Log predictions (model version, latency, input hash, no PII) to monitor drift.
- Feature flag; shadow mode first (predict but don't act) to compare with reality.
- Retrain on a schedule or when drift metrics cross a threshold — same local script.

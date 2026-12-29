# FraudShield

FraudShield is an academic financial-fraud analysis project built with R, Shiny, and Tableau. It uses two datasets: PaySim (synthetic mobile-money transactions) and Credit Card Fraud (anonymized card transactions).

## Project scope

- **R:** data validation, feature engineering, model training, evaluation, and report generation.
- **Shiny:** interactive application for exploring reports, saved predictions, transactions, and local settings.
- **Tableau:** course visualization deliverables and dashboards.

## Repository structure

- `app.R` — Shiny application entry point.
- `R/` — data processing, feature engineering, model training, metrics, and app code.
- `R/modules/` — Shiny modules.
- `models/` — saved model artifacts (generated locally).
- `reports/` — analysis reports and generated CSV files.
- `scripts/` — validation, training, and Tableau-data preparation scripts.
- `tableau/` — Tableau workbook guide.
- `tests/` — project, data, model, metrics, and reproducibility tests.
- `www/` — CSS and JavaScript assets.

## Requirements

The project has been developed and checked with **R 4.4.1**. Keep the R version already configured for your environment.

The local training pipeline requires `randomForest`. XGBoost is optional: if it cannot be loaded, the training script skips it and reports only algorithms that actually ran. The Shiny application has additional packages; install only the dependencies needed for the feature you are running.

## Run the Shiny application

Open the repository root in RStudio and run:

```r
shiny::runApp()
```

The Transactions page displays saved model predictions; it is not a live transaction-scoring service. Settings are stored locally and do not automatically retrain models.

## Publish the Shiny application

The application can be published to shinyapps.io without changing the local R version. First register the account in the same R installation using the R command copied directly from the shinyapps.io **Tokens → With R** page. Never commit or share the token or secret.

After running the full local training pipeline and confirming that the generated model and prediction files are present, open the project root in RStudio and run:

```r
source("scripts/deploy_shinyapps.R")
```

The deployment helper checks the required app, model, report, and account files before calling `rsconnect::deployApp()`. It stops with a clear message if account registration or training outputs are missing. The public application URL becomes available only after shinyapps.io confirms a successful deployment:

`https://fraudshield-project.shinyapps.io/fraudshield/`

## Local datasets

The original CSV files are intentionally **not committed** to GitHub. Keep them on your computer and do not upload raw datasets or private transaction data to this repository.

The current local training runner uses these existing files:

- PaySim: `C:/Users/HP/Downloads/archive (10)/PS_20174392719_1491204439457_log.csv`
- Credit Card: `C:/Users/HP/Downloads/archive (11)/creditcard.csv`

If your files are in different locations, update the paths at the top of `scripts/run_local_training.R` and `scripts/run_local_tableau_prep.R`.

## Train the available models

From the repository root in RStudio, run:

```r
source("scripts/run_local_training.R")
```

The runner validates both datasets, then trains Logistic Regression and Random Forest for each dataset. This produces **four actual model results** when XGBoost is unavailable. If XGBoost can be loaded successfully, it is included as an additional algorithm; it is never counted as trained when it was skipped.

The PaySim evaluation uses a time-based split (training through step 355 and testing on later steps). Credit Card uses a seeded stratified split. Normal training rows are capped at 50,000 while fraud rows are retained. Metrics are evaluated on held-out test data.

Expected outputs include:

- `reports/dataset_validation.csv`
- `reports/all_models_comparison.csv`
- Per-model prediction CSV files under `reports/`
- Trained model artifacts under `models/`

The runner uses the active R installation and does not download datasets, change the R version, or bypass Windows security controls.

## Prepare Tableau data

After the source CSV paths are configured, run:

```r
source("scripts/run_local_tableau_prep.R")
```

This creates compact Tableau-ready CSV files under `reports/tableau/`:

- `dataset_quality.csv`
- `fraud_distribution.csv`
- `fraud_amounts.csv`
- `paysim_fraud_by_type.csv`
- `paysim_fraud_by_step.csv`
- `creditcard_fraud_by_hour.csv`

Use `reports/all_models_comparison.csv` for model comparisons after local training. See [tableau/TABLEAU_GUIDE.md](tableau/TABLEAU_GUIDE.md) for worksheet and dashboard instructions.

## Automated checks

GitHub Actions uses R 4.4.1 and runs project structure, syntax, data, metrics, and reproducibility checks on small test data. The workflow does not access the CSV files on your computer and does not perform full-data training.

A passing CI run confirms the automated checks only; it does not prove that the Shiny application has been launched on every computer or that local full-dataset training has completed.

## Evaluation and responsible use

- PaySim is synthetic; its results are not proof of real-world fraud-detection performance.
- PaySim and Credit Card results use different features and data characteristics. Avoid direct comparisons without explaining those differences.
- Fraud is a minority class. Interpret Precision, Recall, F1, and ROC AUC alongside Accuracy.
- FraudShield is an educational project, not a production fraud-prevention system. Do not use its outputs as the sole basis for real financial decisions.
- Follow each dataset's license and original terms.

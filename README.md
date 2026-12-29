# FraudShield

FraudShield is an academic project for exploring financial transaction fraud detection and analysis using R. It is designed for coursework in Data Science and Data Visualization.

## Project scope

The project works with two commonly used fraud-detection datasets:

- **PaySim** — a synthetic mobile-money transaction dataset.
- **Credit Card Fraud** — an anonymized credit-card transaction dataset.

The repository contains R code for data processing, feature engineering, model training, analysis, and a Shiny-based interface. Tableau is intended for the course's visualization deliverables; R is used for data preparation and analytical/model-related work.

## Repository structure

- `app.R` — Shiny application entry point.
- `R/` — UI/server code, data processing, feature engineering, model training, and algorithm implementations.
- `R/modules/` — Shiny application modules.
- `models/` — saved model artifacts.
- `reports/` — generated analysis outputs and figures.
- `www/` — static frontend assets such as CSS and JavaScript, where available.
- `tableau/` — guidance and supporting material for Tableau work, where available.
- `tests/` — test scripts, where available.

## Run locally

1. Use the R version and package versions supported by your project environment (the current project setup has been developed around R 4.4.x).
2. Install the packages required by the application and scripts, including `shiny`, `shinydashboard`, `plotly`, and `DT`.
3. Open the repository root as the working directory in R or RStudio.
4. Run the application:

```r
shiny::runApp()
```

If package installation or loading fails because of missing dependencies or Windows security controls, investigate the specific error before proceeding. Do not disable Windows security protections to work around package-loading errors.

## Data, evaluation, and responsible use

Use each dataset in accordance with its license and original terms. Fraud-detection metrics depend on dataset characteristics, class imbalance, feature availability, and evaluation methodology. PaySim is synthetic, so its results should not be treated as proof of real-world performance. Results from different datasets are not directly comparable without considering their different features and data-generation processes.

FraudShield is an educational and analytical project, not a production fraud-prevention service. Do not use its outputs as the sole basis for real financial decisions.

## Tableau

Tableau is intended for the course visualization deliverables. Use the prepared and validated project data when building Tableau worksheets and dashboards. Check the `tableau/` directory for any available project-specific guidance.

## Testing

Check the `tests/` directory for available test scripts. Test coverage and execution status must be verified in the target R environment before relying on results.


## Automated checks

The GitHub Actions workflow uses **R 4.4.1** and runs base-R checks for:

- Required project files and R syntax.
- Settings validation, including invalid values.
- Saving and reloading settings.
- Dataset schema validation and data-quality summaries.
- Fraud class distribution and feature-engineering outputs.
- Model evaluation metrics and invalid input handling.

The checks use small in-memory examples and do not require downloading the full datasets or installing the Shiny application packages. A passing CI run confirms these checks only; it does not prove that the complete Shiny app has been launched successfully on every computer.

## Tableau deliverables

The repository includes prepared CSV reports under `reports/`. See [tableau/TABLEAU_GUIDE.md](tableau/TABLEAU_GUIDE.md) for the recommended Tableau data sources, worksheets, dashboard layout, and interpretation notes. A Tableau workbook (`.twbx`) must be created and saved separately in Tableau Desktop.

## Current application scope

- **Overview:** summary metrics and report-based charts.
- **PaySim Analysis:** dataset quality, fraud distribution, transaction-type analysis, step trend, feature importance, and saved predictions.
- **Credit Card Analysis:** prediction summary, distribution, feature importance, and saved predictions.
- **Model Comparison:** available evaluation metrics and comparison chart.
- **Reports:** list and download generated CSV reports.
- **Transactions:** browse saved model predictions. This is not a live transaction-scoring form.
- **Settings:** save the preferred model label, threshold, default dataset, and displayed-row limit. These settings are persisted locally in `config/settings.rds`; they do not automatically retrain models.


## Reproducible model training

The training entry point is `scripts/train_models.R`. It rebuilds the PaySim and Credit Card Random Forest models from the original CSV datasets, using a fixed random seed (`42`), 300 trees, and a fraud threshold of 0.50. It also regenerates per-dataset metrics, feature-importance CSV files, prediction CSV files, and `reports/model_comparison.csv`.

Expected input files (the datasets are not committed to this repository):

- `data/raw/paysim.csv` — PaySim CSV with the required PaySim columns documented in `R/data_processing.R`.
- `data/raw/creditcard.csv` — Credit Card Fraud CSV with `Time`, `Amount`, `Class`, and `V1` through `V28`.

Install the training dependency in R 4.4.1:

```r
install.packages("randomForest")
```

Run from the repository root:

```sh
Rscript scripts/train_models.R
```

Optional custom input paths:

```sh
Rscript scripts/train_models.R path/to/paysim.csv path/to/creditcard.csv
```

The script saves the trained result objects to `models/paysim_random_forest.rds` and `models/creditcard_random_forest.rds`. Do not commit private or licensed raw datasets. GitHub Actions runs a small synthetic-data training test twice with the same seed and checks that predictions, metrics, and feature importance are identical. This automated test verifies the training pipeline's reproducibility; it does not retrain the full original datasets because those files are not stored in the repository.


## Use your existing local datasets and train all six models

The original CSV files are kept outside the repository and are not downloaded or committed. The local runner is configured for these existing files:

- PaySim: `C:/Users/HP/Downloads/archive (10)/PS_20174392719_1491204439457_log.csv`
- Credit Card: `C:/Users/HP/Downloads/archive (11)/creditcard.csv`

Open the FraudShield repository root in RStudio, keep the existing **R 4.4.1** installation active, and run:

```r
source("scripts/run_local_training.R")
```

The runner checks that both files exist, confirms the required R packages are installed, runs dataset preflight validation, trains Logistic Regression, Random Forest, and XGBoost on each dataset, and verifies that the six result rows and saved model files exist. It does not download datasets or change the R version.

Outputs are saved locally under `models/` and `reports/`, including `reports/dataset_validation.csv` and `reports/all_models_comparison.csv`. The PaySim test partition is time-based (step <= 355 for training and later steps for testing); Credit Card uses a seeded stratified split. The training script samples at most 50,000 normal training rows while retaining all fraud examples. Reported metrics are calculated on the held-out test partitions.

**Important:** GitHub Actions cannot directly read files from `C:/Users/HP/Downloads` on your computer. Full training using these exact files must run locally on your machine. The runner uses the R installation active in RStudio; it does not bypass Windows security or package-loading errors.


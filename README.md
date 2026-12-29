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


## Download the original datasets

The raw CSV files are deliberately excluded from Git history because together they exceed 600 MB. Download them directly to the expected local paths:

```sh
Rscript scripts/download_datasets.R
```

The downloader retrieves the full PaySim CSV from a pinned Hugging Face dataset revision and the ULB Credit Card Fraud CSV from its public Hugging Face dataset mirror. It checks minimum file sizes and required column names before accepting either file. The sources identify PaySim as CC BY-SA 4.0 and the Credit Card mirror as MIT; retain attribution and review the dataset cards and upstream terms before redistribution.

- PaySim source and dataset card: https://huggingface.co/datasets/kohdified/synthetic-financial-data
- Credit Card source and dataset card: https://huggingface.co/datasets/David-Egea/Creditcard-fraud-detection
- Original PaySim publication: Lopez-Rojas, E. A., Elmir, A., & Axelsson, S. (2016), *PaySim: A financial mobile money simulator for fraud detection*.

After both downloads finish, run validation and train all six models:

```sh
Rscript scripts/validate_datasets.R
Rscript scripts/train_all_models.R
```

The training command creates three algorithms for each dataset and writes the model artifacts and evaluation reports locally. The PaySim test partition is intentionally time-based (step <= 355 for training and later steps for testing); Credit Card uses a seeded stratified split. The training script samples at most 50,000 normal PaySim/Credit Card training rows while retaining all fraud examples to control memory and training time. The untouched test partition is used for the reported metrics.

## Dataset preflight validation

Before starting model training, validate that both raw datasets have the required columns, binary targets, sufficient examples from both classes, and usable numeric predictors:

```r
Rscript scripts/validate_datasets.R
```

The script writes `reports/dataset_validation.csv`. It checks the PaySim time-based split and reports row counts, class balance, missing values, duplicates, and predictor count. You can pass custom paths in the same order as the training script.

## Training and comparing three algorithms

The expanded training entry point is `scripts/train_all_models.R`. It trains **Logistic Regression**, **Random Forest**, and **XGBoost** separately for PaySim and Credit Card Fraud, then writes per-algorithm prediction files and comparison metrics.

Install the additional dependencies in R 4.4.1:

```r
install.packages(c("randomForest", "xgboost"))
```

Run from the repository root:

```sh
Rscript scripts/train_all_models.R
```

Optional custom dataset paths:

```sh
Rscript scripts/train_all_models.R path/to/paysim.csv path/to/creditcard.csv
```

Outputs include six model artifacts under `models/`, per-algorithm prediction CSV files, per-dataset comparison files, and `reports/all_models_comparison.csv`. Accuracy, precision, recall, specificity, F1, and rank-based ROC AUC are calculated from the held-out test partition. The runner requires both original datasets, which are not included in this repository. GitHub Actions parses the runner and checks the existing reproducibility test; it does not train all six models on the full datasets.

### Evaluation metrics and automated checks

The three-algorithm runner uses shared metric functions in `R/model_metrics.R`. ROC AUC is calculated from probability ranks (with average ranks for ties), so it does not require an additional package. The CI suite tests perfect, reversed, tied, and mixed rankings, as well as invalid inputs and the classification metrics. These unit tests do not replace training on the original full datasets.


### Shiny model comparison

The Shiny Model Comparison page reads `reports/all_models_comparison.csv` when it exists and shows each dataset/algorithm pair with its metric results, including ROC AUC. It falls back to the earlier Random Forest comparison report until the three-algorithm training output is available.


### Reproducible Tableau data exports

After placing both original CSV files in `data/raw/`, generate compact summary tables for Tableau with:

```sh
Rscript scripts/prepare_tableau_data.R
```

The script writes dataset quality, fraud distribution, transaction amounts, PaySim fraud by type and step, and Credit Card fraud by hour to `reports/tableau/`. These are aggregated analysis tables, not a packaged Tableau workbook; the workbook still needs to be assembled and saved in Tableau Desktop.

# FraudShield — Tableau Workbook Guide

Use the prepared CSV summaries in `reports/tableau/` and the model evaluation report in `reports/all_models_comparison.csv`. The Tableau workbook is a separate deliverable and is not yet included in this repository.

## 1. Generate the Tableau data

The original datasets stay on the local computer and are not uploaded to GitHub. From the FraudShield repository root in RStudio, run:

```r
source("scripts/run_local_tableau_prep.R")
```

If the CSV files are stored elsewhere, edit the two paths at the top of `scripts/run_local_tableau_prep.R`. The script verifies that all six output files were created.

After model training, export feature-importance files from the saved Random Forest models without retraining:

```r
source("scripts/export_feature_importance.R")
```


## 2. Data sources

Connect to each CSV as a separate Tableau data source. Do not join summary tables unless a valid common key has been confirmed.

| Analysis | File |
|---|---|
| Dataset quality | `reports/tableau/dataset_quality.csv` |
| Fraud distribution | `reports/tableau/fraud_distribution.csv` |
| Fraud amount analysis | `reports/tableau/fraud_amounts.csv` |
| PaySim fraud by transaction type | `reports/tableau/paysim_fraud_by_type.csv` |
| PaySim fraud over simulation steps | `reports/tableau/paysim_fraud_by_step.csv` |
| Credit-card fraud by hour | `reports/tableau/creditcard_fraud_by_hour.csv` |
| Model comparison | `reports/all_models_comparison.csv` (after local model training) |

The local training pipeline also exports these Random Forest feature-importance files:
- `reports/paysim_random_forest_feature_importance.csv`
- `reports/creditcard_random_forest_feature_importance.csv`

It generates held-out prediction CSVs for each model under `reports/`.

## 3. Recommended worksheets

### A — Fraud distribution
- Data source: `fraud_distribution.csv`.
- Use `Transaction_Type` as the category and `Count` as the measure.
- Show count labels and use thousands separators.

### B — PaySim fraud by transaction type
- Data source: `paysim_fraud_by_type.csv`.
- Use transaction type on Columns and fraud transactions on Rows.
- Add total transactions and fraud rate to Tooltip.

### C — PaySim fraud trend
- Data source: `paysim_fraud_by_step.csv`.
- Use `step` on Columns and `Fraud_Transactions` on Rows.
- Choose a line chart and sort step ascending.

### D — Credit-card fraud by hour
- Data source: `creditcard_fraud_by_hour.csv`.
- Plot fraud transactions by hour; add total transactions and fraud rate to Tooltip.

### E — Model comparison
- Data source: `all_models_comparison.csv`.
- Compare Accuracy, Precision, Recall, Specificity, F1, and AUC.
- Prefer a highlight table or grouped bars. Keep metric scales consistent and clearly identify dataset and algorithm.

### F — Feature importance
- Connect `paysim_random_forest_feature_importance.csv` and `creditcard_random_forest_feature_importance.csv` as separate data sources.
- Put Feature on Rows and MeanDecreaseGini (or the available importance measure) on Columns; sort descending.
- Clearly label the dataset and explain that feature importance describes the fitted Random Forest model, not causal influence.

## 4. Dashboard layout and interactivity

Build a polished dashboard with a clear title, short project description, and KPI strip. Suggested content:
1. KPI strip: total transactions, fraud transactions, and fraud rate. Keep PaySim and Credit Card KPIs clearly labelled rather than combining unlike datasets.
2. Fraud distribution.
3. PaySim fraud by transaction type.
4. PaySim fraud trend by simulation step.
5. Credit-card fraud by hour.
6. Model comparison and a selected feature-importance view.

Make the dashboard interactive:
- Add visible filters only for fields that exist in the relevant data source (for example, transaction type or simulation step).
- Turn the PaySim transaction-type chart into a filter for related PaySim views.
- Turn the Credit Card hour chart into a filter for related Credit Card views.
- Add informative tooltips with counts, totals, fraud rates, dataset names, and metric definitions where available.
- Use highlight or filter actions to let users select marks and explore related worksheets.
- Add dashboard navigation or a navigation button if model details and feature importance are placed on a second dashboard.
- Do not join the PaySim and Credit Card summary sources merely to create one filter; keep their analyses distinct.

Tableau supports filter, highlight, parameter, and navigation actions. See the official [Actions](https://help.tableau.com/current/pro/desktop/en-us/actions.htm) and [Create a Dashboard](https://help.tableau.com/current/pro/desktop/en-us/dashboards_create.htm) documentation.

Use clear titles, dataset labels, metric definitions, and source notes. Add a short instruction such as “Select a bar to filter related views” so viewers know the dashboard is interactive.

## 5. Interpretation notes

- PaySim is synthetic; do not present its metrics as proof of real-world performance.
- PaySim and Credit Card use different features and data characteristics. Avoid direct performance claims across datasets without explaining these differences.
- Fraud is a minority class. Include Precision, Recall, F1, and AUC rather than relying on Accuracy alone.
- Confirm column names and data types in Tableau's Data Source tab before building each worksheet.
- Do not infer transaction-level records from aggregated summaries.

## 6. Final workbook

Save the finished Tableau workbook as `FraudShield.twbx` in the project submission folder. Add a short explanation of the dashboard, its metrics, and the limitations of the datasets.

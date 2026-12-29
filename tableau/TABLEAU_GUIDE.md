# FraudShield — Tableau Workbook Guide

This guide describes how to build the course visualization deliverables in Tableau using the CSV reports committed under `reports/`. It does not claim that a Tableau workbook is already included.

## 1. Connect to the prepared files

In Tableau Desktop, choose **Connect → To a File → Text file** and connect to the relevant CSV:

| Analysis | CSV file |
|---|---|
| PaySim class distribution | `reports/paysim_fraud_distribution.csv` |
| PaySim data quality | `reports/paysim_quality_report.csv` |
| PaySim fraud by transaction type | `reports/paysim_fraud_by_type.csv` |
| PaySim fraud over simulation steps | `reports/paysim_fraud_by_step.csv` |
| PaySim fraud amount analysis | `reports/paysim_fraud_amounts.csv` |
| Model comparison | `reports/model_comparison.csv` |
| PaySim feature importance | `reports/paysim_feature_importance.csv` |
| Credit-card feature importance | `reports/creditcard_feature_importance.csv` |

Use the CSV files as separate data sources unless you have confirmed a valid common key. Do not join summary tables only because they share similarly named columns.

## 2. Recommended worksheets

### Worksheet A — Fraud distribution
- Data source: `paysim_fraud_distribution.csv`.
- Columns: `Transaction_Type`.
- Rows: `Count`.
- Marks: Bar.
- Show labels and format counts with thousands separators.

### Worksheet B — Fraud by transaction type
- Data source: `paysim_fraud_by_type.csv`.
- Columns: `type`.
- Rows: `Fraud_Transactions`.
- Add `Total_Transactions` to Tooltip.
- Use `Fraud_Rate_Percent` as a label or secondary view.

### Worksheet C — Fraud trend by step
- Data source: `paysim_fraud_by_step.csv`.
- Columns: `step`.
- Rows: `Fraud_Transactions`.
- Marks: Line.
- Sort step ascending.

### Worksheet D — Model comparison
- Data source: `model_comparison.csv`.
- Compare only metrics that are present in the file.
- Use a grouped bar chart or highlight table.
- Keep metric scales consistent (normally 0–1 or 0–100%, according to the stored values).

### Worksheet E — Feature importance
- Use either feature-importance CSV as its own data source.
- Rows: feature name.
- Columns: importance value.
- Sort descending and show the top features.

## 3. Dashboard layout

Suggested dashboard:
1. KPI strip: total transactions, fraud transactions, fraud rate (use the quality/distribution source and ensure definitions match).
2. Fraud distribution chart.
3. Fraud by transaction type.
4. Fraud trend by step.
5. Model comparison.
6. Feature importance.

Add clear titles, dataset names, metric definitions, and source-file notes. Use filters only when the underlying data source contains the required dimension.

## 4. Important interpretation notes

- PaySim is a synthetic mobile-money dataset; do not present its metrics as proof of real-world performance.
- Credit-card and PaySim results are based on different feature sets and data characteristics. Avoid direct performance claims across datasets without explaining these differences.
- Fraud is a minority class in typical fraud datasets. Include Precision, Recall, and F1 where available rather than relying on Accuracy alone.
- Confirm the CSV column names and values in Tableau's Data Source tab before building each worksheet.
- Do not infer missing rows or create transaction-level records from summary reports.

## 6. Regenerate Tableau summary data

When the original PaySim and Credit Card CSV files are available under `data/raw/`, run this from the repository root:

```sh
Rscript scripts/prepare_tableau_data.R
```

The script creates the following compact files in `reports/tableau/`:

- `dataset_quality.csv`
- `fraud_distribution.csv`
- `fraud_amounts.csv`
- `paysim_fraud_by_type.csv`
- `paysim_fraud_by_step.csv`
- `creditcard_fraud_by_hour.csv`

For the three-algorithm model comparison, use `reports/all_models_comparison.csv` after running `Rscript scripts/train_all_models.R`. It contains one row per dataset/algorithm pair and includes Accuracy, Precision, Recall, Specificity, F1, and ROC AUC. The older `reports/model_comparison.csv` is the Random Forest-only comparison.

The summary export script and model training script require the original raw datasets; the repository does not contain those source CSVs. The Tableau workbook itself must still be created and saved separately in Tableau Desktop.

## 7. Deliverable checklist

- [ ] Connect each CSV listed above.
- [ ] Build the recommended worksheets.
- [ ] Assemble one dashboard with consistent formatting.
- [ ] Add a short explanation of each metric.
- [ ] Verify filters, labels, and tooltips.
- [ ] Save the workbook as `FraudShield.twbx` in the project submission folder.

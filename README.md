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

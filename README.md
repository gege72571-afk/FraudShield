# FraudShield

FraudShield is an academic project for exploring financial transaction fraud detection using R.

## Project overview

The repository contains R code for data processing, feature engineering, model training, analysis, and a Shiny-based interface. The project includes work with PaySim and credit-card transaction datasets.

## Repository structure

- `app.R` — Shiny application entry point.
- `R/` — application UI/server, data processing, feature engineering, model training, and algorithm code.
- `R/modules/` — application modules.
- `models/` — saved model artifacts.
- `reports/` — generated analysis outputs and figures.
- `www/` — static frontend assets (CSS/JavaScript, where present).

## Run locally

1. Install R 4.4.1 or a compatible R 4.4 release.
2. Install the packages used by the application and scripts (including `shiny`, `shinydashboard`, `plotly`, and `DT`).
3. Open the repository root as the working directory in R or RStudio.
4. Run:

```r
shiny::runApp()
```

If dependencies or Windows security controls block package DLLs, resolve those environment issues before running the app. Do not disable Windows security protections to work around package-loading errors.

## Data and responsible use

Use the datasets in accordance with their licenses and original terms. Fraud detection results depend on dataset characteristics, class imbalance, feature availability, and evaluation methodology. Synthetic PaySim results should not be interpreted as proof of real-world performance. This project is for educational and analytical purposes and is not a production fraud prevention service.

## Tableau

Tableau can be used for the course visualization deliverables. See the `tableau/` directory for any available project guidance and exported data instructions.

## Testing

Check the `tests/` directory for available tests. Test coverage and execution status should be verified in the target R environment before relying on results.

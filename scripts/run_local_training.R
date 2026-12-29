# FraudShield: validate and train all six models using the user's existing local CSV files.
# Run this script from the FraudShield repository root in R/RStudio.
# No dataset download or R version change is performed.

paysim_path <- "C:/Users/HP/Downloads/archive (10)/PS_20174392719_1491204439457_log.csv"
creditcard_path <- "C:/Users/HP/Downloads/archive (11)/creditcard.csv"

if (!file.exists(paysim_path)) {
  stop("PaySim file not found: ", paysim_path)
}
if (!file.exists(creditcard_path)) {
  stop("Credit Card file not found: ", creditcard_path)
}

rscript_candidates <- c(
  file.path(R.home("bin"), "Rscript.exe"),
  file.path(R.home("bin"), "x64", "Rscript.exe")
)
rscript_candidates <- unique(rscript_candidates[file.exists(rscript_candidates)])
if (!length(rscript_candidates)) {
  stop("Rscript.exe was not found under the active R installation: ", R.home())
}
rscript <- rscript_candidates[[1]]

run_project_script <- function(script) {
  message("\n========== Running ", script, " ==========")
  status <- system2(
    command = rscript,
    args = c(script, shQuote(paysim_path), shQuote(creditcard_path)),
    stdout = "",
    stderr = ""
  )
  if (!identical(as.integer(status), 0L)) {
    stop(script, " failed with exit status ", status,
         ". Review the error above; no success is assumed.")
  }
}

message("Using R ", as.character(getRversion()))
message("PaySim: ", paysim_path)
message("Credit Card: ", creditcard_path)

required_packages <- c("randomForest", "xgboost")
missing <- required_packages[
  !vapply(required_packages, requireNamespace, quietly = TRUE,
          FUN.VALUE = logical(1))
]
if (length(missing)) {
  stop("Missing packages in this R installation: ",
       paste(missing, collapse = ", "),
       ". Install them in R 4.4.1 before training.")
}

run_project_script("scripts/validate_datasets.R")

comparison_path <- "reports/all_models_comparison.csv"
if (file.exists(comparison_path)) unlink(comparison_path)
run_project_script("scripts/train_all_models.R")

if (!file.exists(comparison_path)) {
  stop("Training ended without the expected comparison report: ", comparison_path)
}
comparison <- utils::read.csv(comparison_path, check.names = FALSE)
expected <- c(
  "paysim / Logistic Regression",
  "paysim / Random Forest",
  "paysim / XGBoost",
  "creditcard / Logistic Regression",
  "creditcard / Random Forest",
  "creditcard / XGBoost"
)
actual <- paste(comparison$Dataset, comparison$Algorithm, sep = " / ")
if (nrow(comparison) != 6L || !setequal(actual, expected)) {
  stop("The comparison report does not contain exactly the six expected model results.")
}
expected_model_files <- file.path("models", c(
  "paysim_logistic_regression.rds",
  "paysim_random_forest.rds",
  "paysim_xgboost.rds",
  "creditcard_logistic_regression.rds",
  "creditcard_random_forest.rds",
  "creditcard_xgboost.rds"
))
missing_models <- expected_model_files[!file.exists(expected_model_files)]
if (length(missing_models)) {
  stop("Missing newly trained model artifacts: ",
       paste(missing_models, collapse = ", "))
}

print(comparison)
message("\nSUCCESS: all six model rows and all six expected model artifacts were verified.")
message("Metrics: reports/all_models_comparison.csv")

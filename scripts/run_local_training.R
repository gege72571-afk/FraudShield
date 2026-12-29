# FraudShield: validate and train models using the user's existing local CSV files.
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

if (!requireNamespace("randomForest", quietly = TRUE)) {
  stop("Missing required package randomForest in this R installation.")
}
xgboost_available <- requireNamespace("xgboost", quietly = TRUE)
if (!xgboost_available) {
  message("XGBoost cannot be loaded in this R session and will be skipped. ",
          "The run will report only models that actually train.")
}

run_project_script("scripts/validate_datasets.R")

comparison_path <- "reports/all_models_comparison.csv"
if (file.exists(comparison_path)) unlink(comparison_path)
run_project_script("scripts/train_all_models.R")

if (!file.exists(comparison_path)) {
  stop("Training ended without the expected comparison report: ", comparison_path)
}
comparison <- utils::read.csv(comparison_path, check.names = FALSE)
base_algorithms <- c("Logistic Regression", "Random Forest")
expected_algorithms <- if (xgboost_available) {
  c(base_algorithms, "XGBoost")
} else {
  base_algorithms
}
expected <- as.vector(outer(
  c("paysim", "creditcard"), expected_algorithms,
  FUN = function(dataset, algorithm) paste(dataset, algorithm, sep = " / ")
))
actual <- paste(comparison$Dataset, comparison$Algorithm, sep = " / ")
if (nrow(comparison) != length(expected) || !setequal(actual, expected)) {
  stop("The comparison report does not contain exactly the model results expected ",
       "from the algorithms available in this R session.")
}

expected_names <- c(
  "paysim_logistic_regression.rds",
  "paysim_random_forest.rds",
  "creditcard_logistic_regression.rds",
  "creditcard_random_forest.rds"
)
if (xgboost_available) {
  expected_names <- c(expected_names, "paysim_xgboost.rds", "creditcard_xgboost.rds")
}
expected_model_files <- file.path("models", expected_names)
missing_models <- expected_model_files[!file.exists(expected_model_files)]
if (length(missing_models)) {
  stop("Missing newly trained model artifacts: ", paste(missing_models, collapse = ", "))
}

print(comparison)
message("\nSUCCESS: verified ", nrow(comparison), " actual model results and ",
        length(expected_model_files), " model artifacts.")
if (!xgboost_available) {
  message("XGBoost was skipped because Windows prevented it from loading; ",
          "this is not counted as a successful model.")
}
message("Metrics: reports/all_models_comparison.csv")

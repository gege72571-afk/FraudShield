# Lightweight repository checks; uses base R only.
root <- normalizePath(".", winslash = "/", mustWork = TRUE)

required_files <- c(
  "app.R",
  "R/ui.R",
  "R/server.R",
  "R/modules/transactions.R",
  "R/modules/settings.R",
  "www/css/style.css",
  "www/js/script.js",
  "README.md",
  "R/model_metrics.R",
  "scripts/train_all_models.R",
  "scripts/run_local_training.R",
  "scripts/validate_datasets.R",
  "scripts/prepare_tableau_data.R",
  "tests/test_model_metrics.R",
  "reports/all_models_comparison.csv"
)
missing <- required_files[!file.exists(file.path(root, required_files))]
if (length(missing)) {
  stop("Missing required project files: ", paste(missing, collapse = ", "))
}

r_files <- list.files(
  root,
  pattern = "\\.R$",
  recursive = TRUE,
  full.names = TRUE
)
if (!length(r_files)) stop("No R source files were found.")

parse_errors <- character()
for (file in r_files) {
  tryCatch(
    parse(file = file),
    error = function(e) {
      parse_errors <<- c(
        parse_errors,
        paste0(sub(paste0("^", root, "/?"), "", file), ": ", conditionMessage(e))
      )
    }
  )
}
if (length(parse_errors)) {
  stop("R syntax errors detected:\n", paste(parse_errors, collapse = "\n"))
}

ui <- paste(readLines(file.path(root, "R/ui.R"), warn = FALSE), collapse = "\n")
if (!grepl('href = "css/style\\.css"', ui)) {
  stop("R/ui.R does not reference www/css/style.css.")
}
if (!grepl('src = "js/script\\.js"', ui)) {
  stop("R/ui.R does not reference www/js/script.js.")
}

if (!grepl('tabName = "transactions"', ui) ||
    !grepl('tabName = "settings"', ui)) {
  stop("Transactions or Settings page is missing from the UI.")
}

server <- paste(readLines(file.path(root, "R/server.R"), warn = FALSE), collapse = "\n")
if (!grepl('output\\$transactions_table', server) ||
    !grepl('input\\$save_settings', server)) {
  stop("Transactions or Settings server handlers are missing.")
}

if (!grepl('all_models_comparison\\.csv', server) ||
    !grepl('Comparison_Label', server)) {
  stop("The comparison page does not load and distinguish all trained algorithms.")
}

# Credit Card page must use the full-dataset quality/distribution reports
# and expose the hourly fraud chart in both UI and server.
if (!grepl('creditcard_quality', server) ||
    !grepl('creditcard_distribution', server) ||
    !grepl('output\\$creditcard_hour_plot', server) ||
    !grepl('creditcard_hour_plot', ui)) {
  stop("Credit Card summary, distribution, or hourly chart is not fully wired.")
}
if (!grepl('recursive = TRUE', server)) {
  stop("The Reports page must include CSV files in nested report folders.")
}

# The local training pipeline must export both Random Forest importance files
# so the Tableau feature-importance worksheet has real source data.
training_script <- paste(
  readLines(file.path(root, "scripts/train_all_models.R"), warn = FALSE),
  collapse = "\\n"
)
if (!grepl("paysim_random_forest_feature_importance.csv", training_script) ||
    !grepl("creditcard_random_forest_feature_importance.csv", training_script) ||
    !grepl("randomForest::importance", training_script)) {
  stop("The training pipeline does not export both Random Forest feature-importance reports.")
}

importance_script <- paste(
  readLines(file.path(root, "scripts/export_feature_importance.R"), warn = FALSE),
  collapse = "\\n"
)
if (!grepl("paysim_random_forest_feature_importance.csv", importance_script) ||
    !grepl("creditcard_random_forest_feature_importance.csv", importance_script) ||
    !grepl("readRDS", importance_script)) {
  stop("The standalone feature-importance exporter is incomplete.")
}

app <- paste(readLines(file.path(root, "app.R"), warn = FALSE), collapse = "\n")
if (!grepl('R/modules/settings.R', app) ||
    !grepl('R/modules/transactions.R', app)) {
  stop("Transactions and Settings modules are not sourced by app.R.")
}

css <- readLines(file.path(root, "www/css/style.css"), warn = FALSE)
js <- readLines(file.path(root, "www/js/script.js"), warn = FALSE)
if (!length(css) || !length(js)) stop("Frontend CSS or JavaScript file is empty.")

# Exercise settings validation and persistence using base R only.
source(file.path(root, "R/modules/settings.R"))
defaults <- get_fraudshield_settings()
stopifnot(
  identical(defaults$model_type, "random_forest"),
  identical(defaults$dataset, "paysim"),
  identical(as.integer(defaults$results_limit), 1000L)
)

updated <- update_fraudshield_settings(
  defaults,
  list(threshold = 0.65, dataset = "creditcard", results_limit = 250L)
)
stopifnot(
  identical(updated$threshold, 0.65),
  identical(updated$dataset, "creditcard"),
  identical(updated$results_limit, 250L)
)

expect_invalid <- function(expr, label) {
  failed <- FALSE
  tryCatch(force(expr), error = function(e) failed <<- TRUE)
  if (!failed) stop("Expected invalid settings to be rejected: ", label)
}
expect_invalid(
  update_fraudshield_settings(defaults, list(threshold = 1)),
  "threshold"
)
expect_invalid(
  update_fraudshield_settings(defaults, list(results_limit = 10001)),
  "results_limit"
)
expect_invalid(
  update_fraudshield_settings(defaults, list(dataset = "unknown")),
  "dataset"
)

settings_file <- tempfile(fileext = ".rds")
save_fraudshield_settings(updated, settings_file)
reloaded <- load_fraudshield_settings(settings_file)
stopifnot(
  identical(reloaded$dataset, "creditcard"),
  identical(reloaded$threshold, 0.65),
  identical(reloaded$results_limit, 250L)
)
unlink(settings_file)

# Validate the published four-model comparison report.
comparison_report <- read.csv(
  file.path(root, "reports/all_models_comparison.csv"),
  check.names = FALSE
)
required_metrics <- c(
  "Dataset", "Algorithm", "Accuracy", "Precision",
  "Recall", "Specificity", "F1", "AUC"
)
if (!all(required_metrics %in% names(comparison_report))) {
  stop("The all-model comparison report is missing required columns.")
}
expected_pairs <- c(
  "PaySim / Logistic Regression",
  "PaySim / Random Forest",
  "Credit Card / Logistic Regression",
  "Credit Card / Random Forest"
)
actual_pairs <- paste(comparison_report$Dataset, comparison_report$Algorithm, sep = " / ")
if (nrow(comparison_report) != 4L ||
    !setequal(actual_pairs, expected_pairs)) {
  stop("The comparison report must contain the four verified dataset/model pairs.")
}
metric_columns <- c("Accuracy", "Precision", "Recall", "Specificity", "F1", "AUC")
metric_values <- as.matrix(comparison_report[metric_columns])
if (any(!is.finite(metric_values)) ||
    any(metric_values < 0 | metric_values > 1)) {
  stop("Comparison metrics must be finite values between 0 and 1.")
}

message("FraudShield repository checks passed: required files exist, R files parse, frontend assets are linked, and settings validation works.")

# FraudShield: validate raw datasets before model training.
# Usage:
#   Rscript scripts/validate_datasets.R [paysim.csv] [creditcard.csv]

args <- commandArgs(trailingOnly = TRUE)
paysim_path <- if (length(args) >= 1) args[[1]] else "data/raw/paysim.csv"
creditcard_path <- if (length(args) >= 2) args[[2]] else "data/raw/creditcard.csv"

source("R/data_processing.R")
source("R/feature_engineering.R")

validate_one <- function(path, dataset) {
  if (!file.exists(path)) {
    stop(dataset, " dataset not found: ", path,
         ". Place the original CSV in data/raw or pass its path.")
  }
  raw <- load_fraud_data(path, dataset)
  target <- if (dataset == "paysim") "isFraud" else "Class"
  y <- raw[[target]]
  if (length(unique(y)) != 2 || any(table(factor(y, levels = c(0, 1))) < 2)) {
    stop(dataset, " must contain at least two normal and two fraud rows.")
  }

  if (dataset == "paysim") {
    train_y <- y[raw$step <= 355]
    test_y <- y[raw$step > 355]
  } else {
    train_y <- y
    test_y <- y
  }
  if (dataset == "paysim" &&
      (length(unique(train_y)) < 2 || length(unique(test_y)) < 2)) {
    stop("PaySim time split (step <= 355 / > 355) must contain both classes.")
  }

  featured <- engineer_fraud_features(raw, dataset)
  predictors <- if (dataset == "paysim") {
    c("step", "amount", "oldbalanceOrg", "newbalanceOrig",
      "oldbalanceDest", "newbalanceDest", "log_amount",
      "origin_balance_change", "destination_balance_change",
      "origin_balance_error", "destination_balance_error",
      "origin_balance_zero", "destination_balance_zero",
      "origin_new_balance_zero", "destination_new_balance_zero",
      "amount_to_origin_balance", "amount_to_destination_balance", "step_index")
  } else {
    c("Time", paste0("V", 1:28), "Amount", "log_amount",
      "elapsed_day", "hour_of_day", "time_of_day_sin", "time_of_day_cos")
  }
  predictors <- intersect(predictors, names(featured))
  predictors <- predictors[vapply(featured[predictors], is.numeric, logical(1))]
  if (!length(predictors)) stop(dataset, ": no usable numeric predictors.")

  data.frame(
    Dataset = dataset,
    File = normalizePath(path, winslash = "/", mustWork = TRUE),
    Rows = nrow(raw),
    Columns = ncol(raw),
    Missing_Values = sum(is.na(raw)),
    Duplicate_Rows = sum(duplicated(raw)),
    Normal_Rows = sum(y == 0),
    Fraud_Rows = sum(y == 1),
    Fraud_Rate_Percent = round(mean(y == 1) * 100, 4),
    Numeric_Predictors = length(predictors),
    Status = "PASS",
    stringsAsFactors = FALSE
  )
}

results <- rbind(
  validate_one(paysim_path, "paysim"),
  validate_one(creditcard_path, "creditcard")
)
dir.create("reports", recursive = TRUE, showWarnings = FALSE)
write.csv(results, "reports/dataset_validation.csv", row.names = FALSE)
print(results)
message("Dataset validation passed. See reports/dataset_validation.csv.")

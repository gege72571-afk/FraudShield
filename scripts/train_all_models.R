# FraudShield: train and compare Logistic Regression, Random Forest and XGBoost.
# Usage:
#   Rscript scripts/train_all_models.R [paysim.csv] [creditcard.csv]
# Requires: randomForest, xgboost

args <- commandArgs(trailingOnly = TRUE)
paysim_path <- if (length(args) >= 1) args[[1]] else "data/raw/paysim.csv"
creditcard_path <- if (length(args) >= 2) args[[2]] else "data/raw/creditcard.csv"

source("R/data_processing.R")
source("R/feature_engineering.R")
source("R/model_training.R")

required_packages <- c("randomForest", "xgboost")
missing_packages <- required_packages[
  !vapply(required_packages, requireNamespace, quietly = TRUE, FUN.VALUE = logical(1))
]
if (length(missing_packages)) {
  stop("Install required packages: ", paste(missing_packages, collapse = ", "))
}

set.seed(42)
dir.create("models", recursive = TRUE, showWarnings = FALSE)
dir.create("reports", recursive = TRUE, showWarnings = FALSE)

safe_divide <- function(a, b) if (b == 0) 0 else as.numeric(a / b)

# Rank-based ROC AUC; handles tied probabilities without extra packages.
calculate_auc <- function(actual, probability) {
  actual <- as.integer(as.character(actual))
  positive <- sum(actual == 1)
  negative <- sum(actual == 0)
  if (positive == 0 || negative == 0) return(NA_real_)
  ranks <- rank(probability, ties.method = "average")
  as.numeric((sum(ranks[actual == 1]) - positive * (positive + 1) / 2) /
               (positive * negative))
}

score_predictions <- function(actual, probability, threshold = 0.5) {
  actual <- as.integer(as.character(actual))
  predicted <- as.integer(probability >= threshold)
  tp <- sum(actual == 1 & predicted == 1)
  tn <- sum(actual == 0 & predicted == 0)
  fp <- sum(actual == 0 & predicted == 1)
  fn <- sum(actual == 1 & predicted == 0)
  precision <- safe_divide(tp, tp + fp)
  recall <- safe_divide(tp, tp + fn)
  data.frame(
    Accuracy = safe_divide(tp + tn, length(actual)),
    Precision = precision,
    Recall = recall,
    Specificity = safe_divide(tn, tn + fp),
    F1 = safe_divide(2 * precision * recall, precision + recall),
    AUC = calculate_auc(actual, probability)
  )
}

train_dataset <- function(path, dataset) {
  message("Preparing ", dataset, " from ", path)
  raw <- load_fraud_data(path, dataset)
  data <- engineer_fraud_features(raw, dataset)
  target <- if (dataset == "paysim") "isFraud" else "Class"
  candidates <- if (dataset == "paysim") {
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
  predictors <- intersect(candidates, names(data))
  predictors <- predictors[vapply(data[predictors], is.numeric, logical(1))]
  if (!length(predictors)) stop(dataset, ": no numeric predictors available.")

  y <- as.integer(data[[target]])
  if (dataset == "paysim") {
    train_ids <- which(data$step <= 355)
    test_ids <- which(data$step > 355)
  } else {
    set.seed(42)
    train_ids <- unlist(lapply(0:1, function(cl) {
      ids <- which(y == cl)
      if (length(ids) < 2) stop(dataset, ": each class needs at least two rows.")
      sample(ids, max(1L, min(length(ids) - 1L, floor(0.8 * length(ids)))))
    }), use.names = FALSE)
    test_ids <- setdiff(seq_len(nrow(data)), train_ids)
  }
  if (!length(train_ids) || !length(test_ids) ||
      length(unique(y[train_ids])) < 2 || length(unique(y[test_ids])) < 2) {
    stop(dataset, ": train/test split must contain both classes.")
  }

  set.seed(42)
  fraud_ids <- train_ids[y[train_ids] == 1]
  normal_ids <- train_ids[y[train_ids] == 0]
  if (length(normal_ids) > 50000) normal_ids <- sample(normal_ids, 50000)
  selected <- c(normal_ids, fraud_ids)
  x_train <- as.data.frame(data[selected, predictors, drop = FALSE])
  x_test <- as.data.frame(data[test_ids, predictors, drop = FALSE])
  for (nm in predictors) {
    x_train[[nm]][!is.finite(x_train[[nm]])] <- 0
    x_test[[nm]][!is.finite(x_test[[nm]])] <- 0
  }
  train_y <- factor(y[selected], levels = c(0, 1))
  test_y <- y[test_ids]
  results <- list()

  # Logistic Regression
  logistic <- stats::glm(
    stats::reformulate(predictors, response = "target_value"),
    data = data.frame(target_value = train_y, x_train),
    family = stats::binomial()
  )
  p <- as.numeric(stats::predict(logistic, newdata = x_test, type = "response"))
  results[["Logistic Regression"]] <- list(model = logistic, probability = p)

  # Random Forest
  rf <- randomForest::randomForest(
    x = x_train, y = train_y, ntree = 300,
    importance = TRUE, keep.forest = TRUE
  )
  rf_prob <- stats::predict(rf, newdata = x_test, type = "prob")[, "1"]
  results[["Random Forest"]] <- list(model = rf, probability = as.numeric(rf_prob))

  # XGBoost
  xgb_train <- as.matrix(x_train)
  xgb_test <- as.matrix(x_test)
  dtrain <- xgboost::xgb.DMatrix(xgb_train, label = as.integer(as.character(train_y)))
  xgb <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", eval_metric = "aucpr",
                  max_depth = 6, eta = 0.1, subsample = 0.8,
                  colsample_bytree = 0.8, nthread = 1, seed = 42),
    data = dtrain, nrounds = 100, verbose = 0
  )
  xgb_prob <- as.numeric(stats::predict(xgb, xgboost::xgb.DMatrix(xgb_test)))
  results[["XGBoost"]] <- list(model = xgb, probability = xgb_prob)

  metric_rows <- lapply(names(results), function(algorithm) {
    item <- results[[algorithm]]
    if (length(item$probability) != length(test_y) ||
        any(!is.finite(item$probability))) {
      stop(dataset, " / ", algorithm, ": invalid prediction probabilities.")
    }
    metrics <- score_predictions(test_y, item$probability)
    metrics$Dataset <- dataset
    metrics$Algorithm <- algorithm
    metrics$Training_Rows <- length(selected)
    metrics$Test_Rows <- length(test_ids)
    metrics
  })
  comparison <- do.call(rbind, metric_rows)
  comparison <- comparison[, c("Dataset", "Algorithm", "Training_Rows",
                               "Test_Rows", "Accuracy", "Precision",
                               "Recall", "Specificity", "F1", "AUC")]

  for (algorithm in names(results)) {
    safe_name <- tolower(gsub("[^A-Za-z0-9]+", "_", algorithm))
    artifact <- list(
      dataset = dataset, algorithm = algorithm,
      model = results[[algorithm]]$model,
      predictors = predictors, threshold = 0.5,
      seed = 42, metrics = comparison[comparison$Algorithm == algorithm, ]
    )
    saveRDS(artifact, file.path("models", paste0(dataset, "_", safe_name, ".rds")))
    predictions <- data.frame(
      actual = test_y,
      fraud_probability = results[[algorithm]]$probability,
      predicted = as.integer(results[[algorithm]]$probability >= 0.5)
    )
    write.csv(predictions,
              file.path("reports", paste0(dataset, "_", safe_name, "_predictions.csv")),
              row.names = FALSE)
  }
  write.csv(comparison,
            file.path("reports", paste0(dataset, "_algorithm_comparison.csv")),
            row.names = FALSE)
  comparison
}

all_metrics <- rbind(
  train_dataset(paysim_path, "paysim"),
  train_dataset(creditcard_path, "creditcard")
)
write.csv(all_metrics, "reports/all_models_comparison.csv", row.names = FALSE)
message("All three algorithms trained. Models and comparison reports saved.")

# ============================================================
# FraudShield - XGBoost
# ============================================================

train_xgboost_model <- function(
    data,
    target = "isFraud",
    predictors = NULL,
    nrounds = 100,
    max_depth = 6,
    eta = 0.1) {

  if (!requireNamespace("xgboost", quietly = TRUE)) {
    stop("Package xgboost is required.")
  }

  if (!target %in% names(data)) {
    stop("Target column not found.")
  }

  if (is.null(predictors)) {
    predictors <- setdiff(names(data), target)
  }

  predictors <- predictors[
    vapply(data[predictors], is.numeric, logical(1))
  ]

  if (length(predictors) == 0) {
    stop("No numeric predictors available.")
  }

  train_data <- data[, c(target, predictors), drop = FALSE]
  train_data <- train_data[complete.cases(train_data), ]

  labels <- as.numeric(as.character(train_data[[target]]))

  if (!all(labels %in% c(0, 1))) {
    stop("Target must contain only 0 and 1.")
  }

  x <- as.matrix(train_data[, predictors, drop = FALSE])

  if (any(!is.finite(x))) {
    stop("Predictors contain non-finite values.")
  }

  dtrain <- xgboost::xgb.DMatrix(
    data = x,
    label = labels
  )

  model <- xgboost::xgb.train(
    params = list(
      objective = "binary:logistic",
      eval_metric = "aucpr",
      max_depth = max_depth,
      eta = eta,
      subsample = 0.8,
      colsample_bytree = 0.8
    ),
    data = dtrain,
    nrounds = nrounds,
    verbose = 0
  )

  model
}


predict_xgboost_fraud <- function(
    model,
    new_data,
    predictors,
    threshold = 0.5) {

  x <- as.matrix(new_data[, predictors, drop = FALSE])

  if (any(!is.finite(x))) {
    stop("Predictors contain non-finite values.")
  }

  probabilities <- predict(
    model,
    xgboost::xgb.DMatrix(x)
  )

  data.frame(
    fraud_probability = probabilities,
    prediction = as.integer(probabilities >= threshold)
  )
}
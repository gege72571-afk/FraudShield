# ============================================================
# FraudShield - Random Forest
# ============================================================

train_random_forest_model <- function(
    data,
    target = "isFraud",
    predictors = NULL,
    ntree = 300,
    mtry = NULL) {

  if (!requireNamespace("randomForest", quietly = TRUE))
    stop("randomForest package is required.")

  if (!target %in% names(data))
    stop("Target column not found.")

  if (is.null(predictors))
    predictors <- setdiff(names(data), target)

  predictors <- predictors[
    vapply(data[predictors], is.numeric, logical(1))
  ]

  if (length(predictors) == 0)
    stop("No numeric predictors available.")

  train_data <- data[, c(target, predictors), drop = FALSE]
  train_data <- train_data[complete.cases(train_data), ]

  train_data[[target]] <- factor(
    as.character(train_data[[target]]),
    levels = c("0", "1")
  )

  if (anyNA(train_data[[target]]) ||
      length(unique(train_data[[target]])) < 2)
    stop("Target must contain both classes: 0 and 1.")

  if (is.null(mtry))
    mtry <- max(1, floor(sqrt(length(predictors))))

  model <- randomForest::randomForest(
    formula = reformulate(predictors, response = target),
    data = train_data,
    ntree = ntree,
    mtry = mtry,
    importance = TRUE
  )

  model
}


predict_random_forest_fraud <- function(
    model,
    new_data,
    threshold = 0.5) {

  probabilities <- predict(
    model,
    newdata = new_data,
    type = "prob"
  )

  if (!"1" %in% colnames(probabilities))
    stop("Fraud probability column not found.")

  fraud_probability <- probabilities[, "1"]

  data.frame(
    fraud_probability = fraud_probability,
    prediction = as.integer(fraud_probability >= threshold)
  )
}
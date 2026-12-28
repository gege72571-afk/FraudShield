# FraudShield - Logistic Regression

train_logistic_model <- function(data, target = "isFraud",
                                 predictors = NULL) {

  if (!target %in% names(data))
    stop("Target column not found.")

  if (is.null(predictors)) {
    predictors <- setdiff(names(data), target)
  }

  predictors <- predictors[
    vapply(data[predictors], is.numeric, logical(1))
  ]

  if (length(predictors) == 0)
    stop("No numeric predictors available.")

  train_data <- data[, c(target, predictors), drop = FALSE]
  train_data <- na.omit(train_data)

  train_data[[target]] <- factor(
    train_data[[target]],
    levels = c(0, 1)
  )

  model <- glm(
    reformulate(predictors, response = target),
    data = train_data,
    family = binomial()
  )

  model
}


predict_logistic_fraud <- function(model, new_data,
                                   threshold = 0.5) {

  probabilities <- predict(
    model,
    newdata = new_data,
    type = "response"
  )

  data.frame(
    fraud_probability = probabilities,
    prediction = ifelse(probabilities >= threshold, 1, 0)
  )
}
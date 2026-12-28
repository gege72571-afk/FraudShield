
# ============================================================
# FraudShield - Fraud Detection
# ============================================================

detect_fraud <- function(
    model,
    new_data,
    model_type = c("random_forest", "xgboost", "logistic"),
    predictors = NULL,
    threshold = 0.5) {

  model_type <- match.arg(model_type)

  if (!is.data.frame(new_data) || nrow(new_data) == 0) {
    stop("Invalid transaction data.")
  }

  if (threshold <= 0 || threshold >= 1) {
    stop("Threshold must be between 0 and 1.")
  }

  if (model_type == "random_forest") {

    probabilities <- predict(
      model, newdata = new_data, type = "prob"
    )[, "1"]

  } else if (model_type == "xgboost") {

    if (is.null(predictors)) {
      stop("Predictors are required for XGBoost.")
    }

    probabilities <- predict(
      model,
      xgboost::xgb.DMatrix(
        as.matrix(new_data[, predictors, drop = FALSE])
      )
    )

  } else {

    probabilities <- predict(
      model, newdata = new_data, type = "response"
    )
  }

  if (any(!is.finite(probabilities))) {
    stop("Invalid prediction probabilities.")
  }

  data.frame(
    Fraud_Probability = probabilities,
    Prediction = ifelse(probabilities >= threshold, "Fraud", "Normal"),
    Risk_Level = ifelse(
      probabilities >= 0.8, "High",
      ifelse(probabilities >= threshold, "Medium", "Low")
    )
  )
}

# ============================================================
# End of Fraud Detection Module
# ============================================================

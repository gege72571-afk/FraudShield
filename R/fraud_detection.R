# ============================================================
# FraudShield - Fraud Detection
# ============================================================

detect_fraud <- function(model, new_data,
                         model_type = c("random_forest", "xgboost", "logistic"),
                         predictors = NULL, threshold = 0.5) {
  model_type <- match.arg(model_type)
  if (!is.data.frame(new_data) || nrow(new_data) == 0) stop("Invalid transaction data.")
  if (length(threshold) != 1 || !is.finite(threshold) || threshold <= 0 || threshold >= 1) {
    stop("Threshold must be between 0 and 1.")
  }

  if (model_type == "random_forest") {
    probability_matrix <- predict(model, newdata = new_data, type = "prob")
    class_names <- colnames(probability_matrix)
    fraud_class <- if ("Fraud" %in% class_names) "Fraud" else if ("1" %in% class_names) "1" else NULL
    if (is.null(fraud_class)) stop("Random Forest model has no identifiable Fraud/1 class.")
    probabilities <- probability_matrix[, fraud_class]
  } else if (model_type == "xgboost") {
    if (is.null(predictors)) stop("Predictors are required for XGBoost.")
    probabilities <- predict(model, xgboost::xgb.DMatrix(
      as.matrix(new_data[, predictors, drop = FALSE])))
  } else {
    probabilities <- predict(model, newdata = new_data, type = "response")
  }

  if (any(!is.finite(probabilities)) || any(probabilities < 0 | probabilities > 1)) {
    stop("Invalid prediction probabilities.")
  }
  data.frame(
    Fraud_Probability = as.numeric(probabilities),
    Prediction = ifelse(probabilities >= threshold, "Fraud", "Normal"),
    Risk_Level = ifelse(probabilities >= 0.8, "High",
                        ifelse(probabilities >= threshold, "Medium", "Low"))
  )
}

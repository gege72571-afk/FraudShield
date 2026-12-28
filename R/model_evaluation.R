
# ============================================================
# FraudShield - Model Evaluation
# ============================================================

calculate_fraud_metrics <- function(actual, predicted) {

  normalize_class <- function(x) {
    x <- as.character(x)

    x[x %in% c("0", "Normal")] <- "Normal"
    x[x %in% c("1", "Fraud")]  <- "Fraud"

    factor(x, levels = c("Normal", "Fraud"))
  }

  actual <- normalize_class(actual)
  predicted <- normalize_class(predicted)

  if (anyNA(actual) || anyNA(predicted)) {
    stop("Actual or predicted contains invalid class values.")
  }

  if (length(actual) != length(predicted)) {
    stop("Actual and predicted must have equal lengths.")
  }

  cm <- table(
    Actual = actual,
    Predicted = predicted
  )

  tn <- cm["Normal", "Normal"]
  fp <- cm["Normal", "Fraud"]
  fn <- cm["Fraud", "Normal"]
  tp <- cm["Fraud", "Fraud"]

  safe_divide <- function(x, y) {
    if (y == 0) return(0)
    as.numeric(x / y)
  }

  precision <- safe_divide(tp, tp + fp)
  recall <- safe_divide(tp, tp + fn)
  specificity <- safe_divide(tn, tn + fp)
  accuracy <- safe_divide(tp + tn, sum(cm))

  f1 <- safe_divide(
    2 * precision * recall,
    precision + recall
  )

  list(
    confusion_matrix = cm,
    metrics = data.frame(
      Accuracy = accuracy,
      Precision = precision,
      Recall = recall,
      Specificity = specificity,
      F1 = f1
    )
  )
}


evaluate_fraud_model <- function(
    actual,
    predicted,
    model_name = "Fraud Model") {

  result <- calculate_fraud_metrics(
    actual,
    predicted
  )

  result$model_name <- model_name
  result
}


save_evaluation_report <- function(
    results,
    file = "reports/model_evaluation.csv") {

  dir.create(
    dirname(file),
    recursive = TRUE,
    showWarnings = FALSE
  )

  metrics <- do.call(
    rbind,
    lapply(results, function(x) {
      data.frame(
        Model = x$model_name,
        x$metrics
      )
    })
  )

  write.csv(
    metrics,
    file,
    row.names = FALSE
  )

  metrics
}

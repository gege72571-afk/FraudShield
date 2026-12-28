
# ============================================================
# FraudShield - Transactions Module
# ============================================================

process_transaction <- function(
    model,
    transaction,
    model_type = "random_forest",
    predictors = NULL,
    threshold = 0.5) {

  if (!is.data.frame(transaction) || nrow(transaction) != 1) {
    stop("Provide exactly one transaction.")
  }

  result <- detect_fraud(
    model = model,
    new_data = transaction,
    model_type = model_type,
    predictors = predictors,
    threshold = threshold
  )

  result$Transaction_Amount <- if ("amount" %in% names(transaction)) {
    transaction$amount
  } else if ("Amount" %in% names(transaction)) {
    transaction$Amount
  } else {
    NA_real_
  }

  result
}


process_transactions_batch <- function(
    model,
    transactions,
    model_type = "random_forest",
    predictors = NULL,
    threshold = 0.5) {

  if (!is.data.frame(transactions) || nrow(transactions) == 0) {
    stop("Transaction dataset is empty.")
  }

  detect_fraud(
    model = model,
    new_data = transactions,
    model_type = model_type,
    predictors = predictors,
    threshold = threshold
  )
}


filter_fraud_transactions <- function(results) {

  if (!"Prediction" %in% names(results)) {
    stop("Prediction column not found.")
  }

  results[
    results$Prediction == "Fraud",
    ,
    drop = FALSE
  ]
}

# ============================================================
# End of Transactions Module
# ============================================================

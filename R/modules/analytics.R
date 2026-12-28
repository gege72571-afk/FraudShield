
# ============================================================
# FraudShield - Analytics Module
# ============================================================

get_fraud_summary <- function(data, dataset = "paysim") {

  target <- if (dataset == "paysim") "isFraud" else "Class"

  if (!target %in% names(data)) {
    stop("Target column not found.")
  }

  total <- nrow(data)
  fraud <- sum(data[[target]] == 1, na.rm = TRUE)
  normal <- sum(data[[target]] == 0, na.rm = TRUE)

  data.frame(
    Total_Transactions = total,
    Normal_Transactions = normal,
    Fraud_Transactions = fraud,
    Fraud_Percentage = round(fraud / total * 100, 4)
  )
}


get_fraud_amount_summary <- function(data, dataset = "paysim") {

  target <- if (dataset == "paysim") "isFraud" else "Class"
  amount <- if (dataset == "paysim") "amount" else "Amount"

  if (!all(c(target, amount) %in% names(data))) {
    stop("Required columns not found.")
  }

  aggregate(
    data[[amount]],
    by = list(
      Transaction_Type = ifelse(
        data[[target]] == 1, "Fraud", "Normal"
      )
    ),
    FUN = function(x) mean(x, na.rm = TRUE)
  )
}


get_fraud_trend <- function(data, dataset = "paysim") {

  if (dataset == "paysim") {
    if (!all(c("step", "isFraud") %in% names(data))) {
      stop("PaySim columns not found.")
    }

    time_column <- "step"
    target <- "isFraud"

  } else {
    if (!all(c("Time", "Class") %in% names(data))) {
      stop("Credit Card columns not found.")
    }

    time_column <- "Time"
    target <- "Class"
  }

  aggregate(
    data[[target]],
    by = list(Time = data[[time_column]]),
    FUN = function(x) sum(x == 1, na.rm = TRUE)
  )
}


get_top_fraud_transactions <- function(
    data,
    dataset = "paysim",
    top_n = 10) {

  target <- if (dataset == "paysim") "isFraud" else "Class"
  amount <- if (dataset == "paysim") "amount" else "Amount"

  if (!all(c(target, amount) %in% names(data))) {
    stop("Required columns not found.")
  }

  fraud_data <- data[data[[target]] == 1, , drop = FALSE]

  fraud_data <- fraud_data[
    order(fraud_data[[amount]], decreasing = TRUE),
    ,
    drop = FALSE
  ]

  head(fraud_data, top_n)
}

# ============================================================
# End of Analytics Module
# ============================================================

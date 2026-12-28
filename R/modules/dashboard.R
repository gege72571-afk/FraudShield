
# ============================================================
# FraudShield - Dashboard Module
# ============================================================

get_dashboard_metrics <- function(data, dataset = "paysim") {

  target <- if (dataset == "paysim") "isFraud" else "Class"

  if (!target %in% names(data) || nrow(data) == 0) {
    stop("Invalid dataset.")
  }

  total <- nrow(data)
  fraud <- sum(data[[target]] == 1, na.rm = TRUE)
  normal <- sum(data[[target]] == 0, na.rm = TRUE)

  data.frame(
    Total_Transactions = total,
    Fraud_Transactions = fraud,
    Normal_Transactions = normal,
    Fraud_Rate = round(fraud / total * 100, 4)
  )
}


get_dashboard_charts <- function(data, dataset = "paysim") {

  list(
    fraud_distribution = get_fraud_distribution(data, dataset),
    fraud_summary = get_fraud_summary(data, dataset)
  )
}


get_dashboard_data <- function(data, dataset = "paysim") {

  list(
    metrics = get_dashboard_metrics(data, dataset),
    charts = get_dashboard_charts(data, dataset),
    generated_at = Sys.time()
  )
}

# ============================================================
# End of Dashboard Module
# ============================================================

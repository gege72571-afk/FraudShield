
# ============================================================
# FraudShield - Data Processing Module
# Base R
# ============================================================

PAYSIM_REQUIRED_COLUMNS <- c(
  "step", "type", "amount",
  "oldbalanceOrg", "newbalanceOrig",
  "oldbalanceDest", "newbalanceDest", "isFraud"
)

CREDITCARD_REQUIRED_COLUMNS <- c(
  "Time", "Amount", "Class"
)

# ------------------------------------------------------------
# Load Dataset
# ------------------------------------------------------------

load_fraud_data <- function(path, dataset = c("paysim", "creditcard")) {

  dataset <- match.arg(dataset)

  if (!file.exists(path)) {
    stop("Dataset file not found: ", path)
  }

  data <- read.csv(path, stringsAsFactors = FALSE)

  prepare_fraud_data(data, dataset)
}

# ------------------------------------------------------------
# Validate and Prepare Dataset
# ------------------------------------------------------------

prepare_fraud_data <- function(data, dataset = c("paysim", "creditcard")) {

  dataset <- match.arg(dataset)

  if (!is.data.frame(data) || nrow(data) == 0) {
    stop("Input must be a non-empty data frame.")
  }

  required <- if (dataset == "paysim") {
    PAYSIM_REQUIRED_COLUMNS
  } else {
    CREDITCARD_REQUIRED_COLUMNS
  }

  missing <- setdiff(required, names(data))

  if (length(missing) > 0) {
    stop("Missing columns: ", paste(missing, collapse = ", "))
  }

  target <- if (dataset == "paysim") "isFraud" else "Class"

  if (is.factor(data[[target]])) {
    data[[target]] <- as.character(data[[target]])
  }

  if (!all(na.omit(unique(data[[target]])) %in% c("0", "1", 0, 1))) {
    stop("Target must contain only 0 and 1.")
  }

  if (anyNA(data[[target]])) {
    stop("Target contains missing values.")
  }

  data[[target]] <- as.integer(data[[target]])

  numeric_cols <- if (dataset == "paysim") {
    c("step", "amount", "oldbalanceOrg",
      "newbalanceOrig", "oldbalanceDest", "newbalanceDest")
  } else {
    c("Time", "Amount")
  }

  for (column in numeric_cols) {
    if (!is.numeric(data[[column]])) {
      stop("Column must be numeric: ", column)
    }

    if (any(!is.finite(data[[column]]))) {
      stop("Column contains non-finite values: ", column)
    }
  }

  if (dataset == "paysim") {
    data$type <- as.factor(data$type)
  }

  data
}

# ------------------------------------------------------------
# Data Quality Report
# ------------------------------------------------------------

get_data_quality_report <- function(data, dataset = c("paysim", "creditcard")) {

  dataset <- match.arg(dataset)

  target <- if (dataset == "paysim") "isFraud" else "Class"

  if (!target %in% names(data) || nrow(data) == 0) {
    stop("Invalid dataset or missing target.")
  }

  fraud <- sum(data[[target]] == 1, na.rm = TRUE)

  data.frame(
    Dataset = dataset,
    Rows = nrow(data),
    Columns = ncol(data),
    Missing_Values = sum(is.na(data)),
    Duplicate_Rows = sum(duplicated(data)),
    Normal_Transactions = sum(data[[target]] == 0, na.rm = TRUE),
    Fraud_Transactions = fraud,
    Fraud_Rate_Percent = round(fraud / nrow(data) * 100, 4)
  )
}

# ------------------------------------------------------------
# Missing Values
# ------------------------------------------------------------

get_missing_values <- function(data) {

  counts <- colSums(is.na(data))

  report <- data.frame(
    Column = names(counts),
    Missing_Count = as.integer(counts),
    Missing_Percent = round(counts / nrow(data) * 100, 4)
  )

  report[report$Missing_Count > 0, , drop = FALSE]
}

# ------------------------------------------------------------
# Fraud Distribution
# ------------------------------------------------------------

get_fraud_distribution <- function(data, dataset = c("paysim", "creditcard")) {

  dataset <- match.arg(dataset)
  target <- if (dataset == "paysim") "isFraud" else "Class"

  if (!target %in% names(data)) stop("Target column not found.")

  counts <- table(factor(data[[target]], levels = c(0, 1)))

  data.frame(
    Transaction_Type = c("Normal", "Fraud"),
    Count = as.integer(counts),
    Percentage = round(as.integer(counts) / nrow(data) * 100, 4)
  )
}

# ------------------------------------------------------------
# Fraud by Transaction Type
# ------------------------------------------------------------

get_fraud_by_type <- function(data) {

  if (!all(c("type", "isFraud") %in% names(data))) {
    stop("PaySim columns not found.")
  }

  result <- aggregate(
    isFraud ~ type,
    data = data,
    FUN = function(x) c(
      Total = length(x),
      Fraud = sum(x == 1)
    )
  )

  output <- data.frame(
    type = result$type,
    Total_Transactions = result$isFraud[, "Total"],
    Fraud_Transactions = result$isFraud[, "Fraud"]
  )

  output$Fraud_Rate_Percent <- round(
    output$Fraud_Transactions / output$Total_Transactions * 100, 4
  )

  rownames(output) <- NULL
  output
}

# ------------------------------------------------------------
# Fraud by Step
# ------------------------------------------------------------

get_fraud_by_step <- function(data) {

  if (!all(c("step", "isFraud") %in% names(data))) {
    stop("PaySim time columns not found.")
  }

  result <- aggregate(
    isFraud ~ step,
    data = data,
    FUN = function(x) c(
      Total = length(x),
      Fraud = sum(x == 1)
    )
  )

  output <- data.frame(
    step = result$step,
    Total_Transactions = result$isFraud[, "Total"],
    Fraud_Transactions = result$isFraud[, "Fraud"]
  )

  output$Fraud_Rate_Percent <- round(
    output$Fraud_Transactions / output$Total_Transactions * 100, 4
  )

  output[order(output$step), ]
}

# ------------------------------------------------------------
# Fraud Amount Analysis
# ------------------------------------------------------------

get_fraud_amounts <- function(data, dataset = c("paysim", "creditcard")) {

  dataset <- match.arg(dataset)

  target <- if (dataset == "paysim") "isFraud" else "Class"
  amount <- if (dataset == "paysim") "amount" else "Amount"

  if (!all(c(target, amount) %in% names(data))) {
    stop("Required columns not found.")
  }

  calculate <- function(class, statistic) {
    values <- data[[amount]][data[[target]] == class]
    if (length(values) == 0) return(NA_real_)
    statistic(values, na.rm = TRUE)
  }

  data.frame(
    Transaction_Type = c("Normal", "Fraud"),
    Average_Amount = c(
      calculate(0, mean),
      calculate(1, mean)
    ),
    Median_Amount = c(
      calculate(0, median),
      calculate(1, median)
    )
  )
}

# ============================================================
# End of Data Processing Module
# ============================================================

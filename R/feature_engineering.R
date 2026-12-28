
# ============================================================
# FraudShield - Feature Engineering
# ============================================================

safe_ratio <- function(numerator, denominator) {
  result <- numerator / denominator
  result[!is.finite(result)] <- NA_real_
  result
}


# ------------------------------------------------------------
# 1. PaySim Feature Engineering
# ------------------------------------------------------------

engineer_paysim_features <- function(data) {
  
  required <- c(
    "step", "type", "amount",
    "oldbalanceOrg", "newbalanceOrig",
    "oldbalanceDest", "newbalanceDest", "isFraud"
  )
  
  missing <- setdiff(required, names(data))
  
  if (length(missing) > 0) {
    stop("Missing columns: ", paste(missing, collapse = ", "))
  }
  
  out <- if (inherits(data, "data.table")) {
    data.table::copy(data)
  } else {
    data
  }
  
  numeric_cols <- c(
    "step", "amount", "oldbalanceOrg",
    "newbalanceOrig", "oldbalanceDest",
    "newbalanceDest"
  )
  
  for (column in numeric_cols) {
    if (!is.numeric(out[[column]])) {
      stop("Column must be numeric: ", column)
    }
  }
  
  # Transaction amount
  out$log_amount <- log1p(pmax(out$amount, 0))
  
  # Balance changes
  out$origin_balance_change <-
    out$oldbalanceOrg - out$newbalanceOrig
  
  out$destination_balance_change <-
    out$newbalanceDest - out$oldbalanceDest
  
  # Balance inconsistencies
  out$origin_balance_error <-
    out$oldbalanceOrg -
    out$amount -
    out$newbalanceOrig
  
  out$destination_balance_error <-
    out$oldbalanceDest +
    out$amount -
    out$newbalanceDest
  
  # Zero balance indicators
  out$origin_balance_zero <-
    as.integer(out$oldbalanceOrg == 0)
  
  out$destination_balance_zero <-
    as.integer(out$oldbalanceDest == 0)
  
  out$origin_new_balance_zero <-
    as.integer(out$newbalanceOrig == 0)
  
  out$destination_new_balance_zero <-
    as.integer(out$newbalanceDest == 0)
  
  # Amount ratios
  out$amount_to_origin_balance <- safe_ratio(
    out$amount,
    out$oldbalanceOrg
  )
  
  out$amount_to_destination_balance <- safe_ratio(
    out$amount,
    out$oldbalanceDest
  )
  
  # Simulation time index
  out$step_index <- as.numeric(out$step)
  
  out
}


# ------------------------------------------------------------
# 2. Credit Card Feature Engineering
# ------------------------------------------------------------

engineer_creditcard_features <- function(data) {
  
  required <- c("Time", "Amount", "Class")
  
  missing <- setdiff(required, names(data))
  
  if (length(missing) > 0) {
    stop("Missing columns: ", paste(missing, collapse = ", "))
  }
  
  out <- if (inherits(data, "data.table")) {
    data.table::copy(data)
  } else {
    data
  }
  
  if (!is.numeric(out$Time) ||
      !is.numeric(out$Amount)) {
    stop("Time and Amount must be numeric.")
  }
  
  # Transaction amount
  out$log_amount <- log1p(pmax(out$Amount, 0))
  
  # Time features
  seconds_in_day <- 86400
  seconds_in_hour <- 3600
  
  seconds_of_day <- out$Time %% seconds_in_day
  
  out$elapsed_day <- floor(
    out$Time / seconds_in_day
  )
  
  out$hour_of_day <- as.integer(
    floor(seconds_of_day / seconds_in_hour)
  )
  
  # Cyclical time features
  out$time_of_day_sin <- sin(
    2 * pi * seconds_of_day / seconds_in_day
  )
  
  out$time_of_day_cos <- cos(
    2 * pi * seconds_of_day / seconds_in_day
  )
  
  out
}


# ------------------------------------------------------------
# 3. Main Feature Engineering Function
# ------------------------------------------------------------

engineer_fraud_features <- function(
    data,
    dataset = c("paysim", "creditcard")) {
  
  dataset <- match.arg(dataset)
  
  if (!is.data.frame(data)) {
    stop("Input must be a data.frame or data.table.")
  }
  
  if (nrow(data) == 0) {
    stop("Dataset is empty.")
  }
  
  if (dataset == "paysim") {
    return(engineer_paysim_features(data))
  }
  
  engineer_creditcard_features(data)
}


# ------------------------------------------------------------
# 4. Get Engineered Feature Names
# ------------------------------------------------------------

get_engineered_feature_names <- function(
    dataset = c("paysim", "creditcard")) {
  
  dataset <- match.arg(dataset)
  
  if (dataset == "paysim") {
    return(c(
      "log_amount",
      "origin_balance_change",
      "destination_balance_change",
      "origin_balance_error",
      "destination_balance_error",
      "origin_balance_zero",
      "destination_balance_zero",
      "origin_new_balance_zero",
      "destination_new_balance_zero",
      "amount_to_origin_balance",
      "amount_to_destination_balance",
      "step_index"
    ))
  }
  
  c(
    "log_amount",
    "elapsed_day",
    "hour_of_day",
    "time_of_day_sin",
    "time_of_day_cos"
  )
}

# ============================================================
# End of Feature Engineering Module
# ============================================================
source("R/feature_engineering.R")

exists("engineer_fraud_features")

paysim_features <- engineer_fraud_features(
  paysim_test,
  dataset = "paysim"
)

dim(paysim_features)

dim(paysim_features)

paysim_features <- engineer_fraud_features(
  paysim_test,
  dataset = "paysim"
)

creditcard_features <- engineer_fraud_features(
  creditcard,
  dataset = "creditcard"
)

dim(creditcard_features)

all(
  get_engineered_feature_names("paysim") %in%
    names(paysim_features)
)

all(
  get_engineered_feature_names("creditcard") %in%
    names(creditcard_features)
)
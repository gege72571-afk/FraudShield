
# ============================================================
# FraudShield - Database Module
# ============================================================

connect_fraud_database <- function(
    db_path = "database/fraudshield.db") {

  if (!requireNamespace("DBI", quietly = TRUE) ||
      !requireNamespace("RSQLite", quietly = TRUE)) {
    stop("DBI and RSQLite packages are required.")
  }

  dir.create(
    dirname(db_path),
    recursive = TRUE,
    showWarnings = FALSE
  )

  con <- DBI::dbConnect(
    RSQLite::SQLite(),
    dbname = db_path
  )

  initialize_fraud_database(con)

  con
}


initialize_fraud_database <- function(con) {

  if (!DBI::dbIsValid(con)) {
    stop("Invalid database connection.")
  }

  DBI::dbExecute(con, "
    CREATE TABLE IF NOT EXISTS transactions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      transaction_type TEXT,
      amount REAL,
      fraud_probability REAL,
      prediction TEXT,
      risk_level TEXT,
      created_at TEXT DEFAULT CURRENT_TIMESTAMP
    )
  ")

  invisible(TRUE)
}


save_fraud_transaction <- function(con, transaction) {

  if (!DBI::dbIsValid(con)) {
    stop("Invalid database connection.")
  }

  required <- c(
    "transaction_type",
    "amount",
    "fraud_probability",
    "prediction",
    "risk_level"
  )

  if (!all(required %in% names(transaction))) {
    stop("Transaction columns are incomplete.")
  }

  transaction <- transaction[, required, drop = FALSE]

  if (nrow(transaction) == 0) {
    stop("No transaction data provided.")
  }

  if (!is.numeric(transaction$amount) ||
      any(!is.finite(transaction$amount)) ||
      any(transaction$amount < 0)) {
    stop("Invalid transaction amount.")
  }

  if (!is.numeric(transaction$fraud_probability) ||
      any(!is.finite(transaction$fraud_probability)) ||
      any(transaction$fraud_probability < 0 |
          transaction$fraud_probability > 1)) {
    stop("Invalid fraud probability.")
  }

  if (any(!transaction$prediction %in%
          c("Fraud", "Normal"))) {
    stop("Prediction must be Fraud or Normal.")
  }

  DBI::dbAppendTable(
    con,
    "transactions",
    transaction
  )

  invisible(TRUE)
}


get_fraud_transactions <- function(con, limit = 1000) {

  if (!DBI::dbIsValid(con)) {
    stop("Invalid database connection.")
  }

  if (length(limit) != 1 ||
      is.na(limit) ||
      !is.finite(limit) ||
      limit < 1) {
    stop("Invalid limit.")
  }

  DBI::dbGetQuery(
    con,
    paste(
      "SELECT * FROM transactions",
      "ORDER BY id DESC LIMIT",
      as.integer(limit)
    )
  )
}


get_database_statistics <- function(con) {

  if (!DBI::dbIsValid(con)) {
    stop("Invalid database connection.")
  }

  DBI::dbGetQuery(con, "
    SELECT
      COUNT(*) AS total_transactions,
      SUM(CASE WHEN prediction = 'Fraud'
          THEN 1 ELSE 0 END) AS fraud_transactions,
      SUM(CASE WHEN prediction = 'Normal'
          THEN 1 ELSE 0 END) AS normal_transactions,
      AVG(fraud_probability) AS average_fraud_probability
    FROM transactions
  ")
}


close_fraud_database <- function(con) {

  if (DBI::dbIsValid(con)) {
    DBI::dbDisconnect(con)
  }

  invisible(TRUE)
}

# ============================================================
# End of Database Module
# ============================================================


# ============================================================
# FraudShield - Helper Functions
# ============================================================

safe_divide <- function(x, y) {
  ifelse(y == 0, NA_real_, x / y)
}

format_percentage <- function(x, digits = 2) {
  paste0(round(x * 100, digits), "%")
}

format_number <- function(x) {
  format(x, big.mark = ",", scientific = FALSE)
}

check_required_columns <- function(data, columns) {

  missing <- setdiff(columns, names(data))

  if (length(missing) > 0) {
    stop(
      "Missing columns: ",
      paste(missing, collapse = ", ")
    )
  }

  invisible(TRUE)
}

save_csv_report <- function(data, filename) {

  dir.create(
    dirname(filename),
    recursive = TRUE,
    showWarnings = FALSE
  )

  write.csv(data, filename, row.names = FALSE)

  invisible(filename)
}

save_rds_model <- function(model, filename) {

  dir.create(
    dirname(filename),
    recursive = TRUE,
    showWarnings = FALSE
  )

  saveRDS(model, filename)

  invisible(filename)
}

load_rds_model <- function(filename) {

  if (!file.exists(filename)) {
    stop("Model file not found: ", filename)
  }

  readRDS(filename)
}

# ============================================================
# End of Helpers
# ============================================================

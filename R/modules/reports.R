
# ============================================================
# FraudShield - Reports Module
# ============================================================

generate_fraud_report <- function(
    data,
    dataset = "paysim",
    output_dir = "reports") {

  if (!is.data.frame(data) || nrow(data) == 0) {
    stop("Invalid dataset.")
  }

  dir.create(
    output_dir,
    recursive = TRUE,
    showWarnings = FALSE
  )

  summary <- get_fraud_summary(data, dataset)

  quality <- get_data_quality_report(data, dataset)

  distribution <- get_fraud_distribution(data, dataset)

  write.csv(
    summary,
    file.path(output_dir, paste0(dataset, "_summary.csv")),
    row.names = FALSE
  )

  write.csv(
    quality,
    file.path(output_dir, paste0(dataset, "_quality.csv")),
    row.names = FALSE
  )

  write.csv(
    distribution,
    file.path(output_dir, paste0(dataset, "_distribution.csv")),
    row.names = FALSE
  )

  invisible(list(
    summary = summary,
    quality = quality,
    distribution = distribution
  ))
}


export_fraud_report <- function(
    data,
    filename = "reports/fraud_report.csv") {

  dir.create(
    dirname(filename),
    recursive = TRUE,
    showWarnings = FALSE
  )

  write.csv(data, filename, row.names = FALSE)

  invisible(filename)
}

# ============================================================
# End of Reports Module
# ============================================================

# Prepare Tableau summary files from the user's existing local datasets.
# Run from the FraudShield repository root in R/RStudio:
#   source("scripts/run_local_tableau_prep.R")

paysim_path <- "C:/Users/HP/Downloads/archive (10)/PS_20174392719_1491204439457_log.csv"
creditcard_path <- "C:/Users/HP/Downloads/archive (11)/creditcard.csv"

if (!file.exists(paysim_path)) {
  stop("PaySim file not found: ", paysim_path)
}
if (!file.exists(creditcard_path)) {
  stop("Credit Card file not found: ", creditcard_path)
}

rscript_candidates <- c(
  file.path(R.home("bin"), "Rscript.exe"),
  file.path(R.home("bin"), "x64", "Rscript.exe")
)
rscript_candidates <- unique(rscript_candidates[file.exists(rscript_candidates)])
if (!length(rscript_candidates)) {
  stop("Rscript.exe was not found under the active R installation: ", R.home())
}

status <- system2(
  command = rscript_candidates[[1]],
  args = c("scripts/prepare_tableau_data.R",
           shQuote(paysim_path), shQuote(creditcard_path)),
  stdout = "",
  stderr = ""
)
if (!identical(as.integer(status), 0L)) {
  stop("Tableau data preparation failed with exit status ", status)
}

output_dir <- file.path("reports", "tableau")
expected <- c(
  "dataset_quality.csv",
  "fraud_distribution.csv",
  "fraud_amounts.csv",
  "paysim_fraud_by_type.csv",
  "paysim_fraud_by_step.csv",
  "creditcard_fraud_by_hour.csv"
)
missing <- expected[!file.exists(file.path(output_dir, expected))]
if (length(missing)) {
  stop("Missing Tableau output files: ", paste(missing, collapse = ", "))
}

message("SUCCESS: verified ", length(expected),
        " Tableau-ready CSV files in ", normalizePath(output_dir))

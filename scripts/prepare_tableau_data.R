# FraudShield: create compact Tableau-ready analysis tables.
# Usage:
#   Rscript scripts/prepare_tableau_data.R [paysim.csv] [creditcard.csv]
#
# Outputs are aggregated summaries; raw datasets are not modified.

args <- commandArgs(trailingOnly = TRUE)
paysim_path <- if (length(args) >= 1) args[[1]] else "data/raw/paysim.csv"
creditcard_path <- if (length(args) >= 2) args[[2]] else "data/raw/creditcard.csv"

source("R/data_processing.R")
source("R/feature_engineering.R")

paysim <- load_fraud_data(paysim_path, "paysim")
creditcard <- load_fraud_data(creditcard_path, "creditcard")

paysim_quality <- get_data_quality_report(paysim, "paysim")
creditcard_quality <- get_data_quality_report(creditcard, "creditcard")
quality <- rbind(paysim_quality, creditcard_quality)

paysim_distribution <- get_fraud_distribution(paysim, "paysim")
paysim_distribution$Dataset <- "PaySim"
creditcard_distribution <- get_fraud_distribution(creditcard, "creditcard")
creditcard_distribution$Dataset <- "Credit Card"
distribution <- rbind(paysim_distribution, creditcard_distribution)
distribution <- distribution[, c("Dataset", "Transaction_Type", "Count", "Percentage")]

paysim_amounts <- get_fraud_amounts(paysim, "paysim")
paysim_amounts$Dataset <- "PaySim"
creditcard_amounts <- get_fraud_amounts(creditcard, "creditcard")
creditcard_amounts$Dataset <- "Credit Card"
amounts <- rbind(paysim_amounts, creditcard_amounts)
amounts <- amounts[, c("Dataset", "Transaction_Type", "Average_Amount", "Median_Amount")]

paysim_by_type <- get_fraud_by_type(paysim)
paysim_by_step <- get_fraud_by_step(paysim)

creditcard_features <- engineer_fraud_features(creditcard, "creditcard")
creditcard_by_hour <- aggregate(
  Class ~ hour_of_day,
  data = creditcard_features,
  FUN = function(x) c(Total = length(x), Fraud = sum(x == 1))
)
creditcard_by_hour <- data.frame(
  Hour = creditcard_by_hour$hour_of_day,
  Total_Transactions = creditcard_by_hour$Class[, "Total"],
  Fraud_Transactions = creditcard_by_hour$Class[, "Fraud"]
)
creditcard_by_hour$Fraud_Rate_Percent <- round(
  creditcard_by_hour$Fraud_Transactions /
    creditcard_by_hour$Total_Transactions * 100, 4
)

output_dir <- file.path("reports", "tableau")
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

outputs <- list(
  dataset_quality = quality,
  fraud_distribution = distribution,
  fraud_amounts = amounts,
  paysim_fraud_by_type = paysim_by_type,
  paysim_fraud_by_step = paysim_by_step,
  creditcard_fraud_by_hour = creditcard_by_hour
)
for (name in names(outputs)) {
  write.csv(outputs[[name]], file.path(output_dir, paste0(name, ".csv")),
            row.names = FALSE)
}

message("Tableau summary files created in ", output_dir)

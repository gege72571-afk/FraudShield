# FraudShield: reproducible model training entry point.
# Usage: Rscript scripts/train_models.R [paysim.csv] [creditcard.csv]
# Defaults: data/raw/paysim.csv and data/raw/creditcard.csv
args <- commandArgs(trailingOnly = TRUE)
paysim_path <- if (length(args) >= 1) args[[1]] else "data/raw/paysim.csv"
creditcard_path <- if (length(args) >= 2) args[[2]] else "data/raw/creditcard.csv"
root <- normalizePath(".", winslash = "/", mustWork = TRUE)
source(file.path(root, "R/data_processing.R"))
source(file.path(root, "R/feature_engineering.R"))
source(file.path(root, "R/model_training.R"))
if (!requireNamespace("randomForest", quietly = TRUE)) stop("Install package randomForest first.")

train_one <- function(path, dataset) {
  message("Loading ", dataset, ": ", path)
  data <- engineer_fraud_features(load_fraud_data(path, dataset), dataset)
  result <- train_fraud_random_forest(data, dataset = dataset, seed = 42,
                                      ntree = 300, threshold = 0.5,
                                      save_model = TRUE)
  dir.create("reports", recursive = TRUE, showWarnings = FALSE)
  write.csv(result$metrics,
            file.path("reports", paste0(dataset, "_model_metrics.csv")),
            row.names = FALSE)
  importance <- as.data.frame(result$importance)
  importance$Feature <- rownames(importance)
  importance <- importance[, c("Feature", setdiff(names(importance), "Feature")), drop = FALSE]
  write.csv(importance,
            file.path("reports", paste0(dataset, "_feature_importance.csv")),
            row.names = FALSE)
  predictions <- result$predictions
  predictions$actual <- as.character(predictions$actual)
  predictions$predicted <- as.character(predictions$predicted)
  write.csv(predictions,
            file.path("reports", paste0(dataset, "_predictions.csv")),
            row.names = FALSE)
  data.frame(
    Dataset = if (dataset == "paysim") "PaySim" else "CreditCard",
    result$metrics, Training_Rows = result$settings$training_rows,
    Test_Rows = result$settings$test_rows, Seed = result$settings$seed,
    Trees = result$settings$ntree, Threshold = result$settings$threshold,
    check.names = FALSE
  )
}
comparison <- rbind(train_one(paysim_path, "paysim"),
                    train_one(creditcard_path, "creditcard"))
write.csv(comparison, "reports/model_comparison.csv", row.names = FALSE)
message("Training complete: models and reports have been regenerated.")

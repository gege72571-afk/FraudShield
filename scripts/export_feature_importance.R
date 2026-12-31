# FraudShield: export saved Random Forest feature importance for Tableau.
# Run from the repository root after model training:
#   source("scripts/export_feature_importance.R")
#
# This reads existing model artifacts; it does not retrain models or load datasets.

if (!requireNamespace("randomForest", quietly = TRUE)) {
  stop("The randomForest package is required to export feature importance.")
}

model_files <- c(
  paysim = "models/paysim_random_forest.rds",
  creditcard = "models/creditcard_random_forest.rds"
)

dir.create("reports", recursive = TRUE, showWarnings = FALSE)

for (dataset in names(model_files)) {
  model_path <- model_files[[dataset]]
  if (!file.exists(model_path)) {
    stop("Saved Random Forest model not found: ", model_path,
         ". Run scripts/run_local_training.R first.")
  }

  artifact <- readRDS(model_path)
  if (is.null(artifact$model)) {
    stop("The saved artifact does not contain a fitted model: ", model_path)
  }

  importance_matrix <- randomForest::importance(artifact$model)
  if (is.null(dim(importance_matrix)) || !nrow(importance_matrix)) {
    stop("No feature-importance values were returned for ", dataset, ".")
  }

  importance_table <- data.frame(
    Feature = rownames(importance_matrix),
    importance_matrix,
    row.names = NULL,
    check.names = FALSE
  )
  importance_columns <- setdiff(names(importance_table), "Feature")
  sort_column <- if ("MeanDecreaseGini" %in% importance_columns) {
    "MeanDecreaseGini"
  } else {
    importance_columns[[1]]
  }
  importance_table <- importance_table[
    order(importance_table[[sort_column]], decreasing = TRUE),
    ,
    drop = FALSE
  ]

  output_path <- file.path(
    "reports",
    paste0(dataset, "_random_forest_feature_importance.csv")
  )
  write.csv(importance_table, output_path, row.names = FALSE)
  message("Created ", output_path, " (", nrow(importance_table), " features).")
}

message("SUCCESS: both Random Forest feature-importance reports are ready for Tableau.")

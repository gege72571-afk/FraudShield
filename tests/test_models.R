# Base-R tests for fraud model evaluation metrics.
source(file.path("R", "model_evaluation.R"))

evaluation <- evaluate_fraud_model(
  actual = c("Normal", "Normal", "Fraud", "Fraud"),
  predicted = c("Normal", "Fraud", "Fraud", "Fraud"),
  model_name = "Test Model"
)
metrics <- evaluation$metrics
stopifnot(
  isTRUE(all.equal(metrics$Accuracy, 0.75)),
  isTRUE(all.equal(metrics$Precision, 2 / 3)),
  isTRUE(all.equal(metrics$Recall, 1)),
  isTRUE(all.equal(metrics$Specificity, 0.5)),
  isTRUE(all.equal(metrics$F1, 0.8))
)
stopifnot(identical(evaluation$model_name, "Test Model"))

invalid_rejected <- FALSE
tryCatch(
  calculate_fraud_metrics(c("Normal", "Fraud"), "Normal"),
  error = function(e) invalid_rejected <<- TRUE
)
stopifnot(invalid_rejected)

message("FraudShield model-evaluation tests passed.")

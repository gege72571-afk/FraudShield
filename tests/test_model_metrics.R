source(file.path("R", "model_metrics.R"))

actual <- c(0L, 0L, 1L, 1L)
stopifnot(
  isTRUE(all.equal(calculate_roc_auc(actual, c(0.1, 0.2, 0.8, 0.9)), 1)),
  isTRUE(all.equal(calculate_roc_auc(actual, c(0.8, 0.9, 0.1, 0.2)), 0)),
  isTRUE(all.equal(calculate_roc_auc(actual, c(0.5, 0.5, 0.5, 0.5)), 0.5)),
  isTRUE(all.equal(calculate_roc_auc(actual, c(0.1, 0.8, 0.4, 0.9)), 0.75))
)

# Large class counts must not overflow 32-bit integer arithmetic.
large_actual <- c(rep(0L, 50000L), rep(1L, 50000L))
large_probability <- seq(0, 1, length.out = length(large_actual))
stopifnot(
  isTRUE(all.equal(calculate_roc_auc(large_actual, large_probability), 1))
)

metrics <- score_fraud_probabilities(
  actual = actual,
  probability = c(0.1, 0.8, 0.4, 0.9),
  threshold = 0.5
)
stopifnot(
  isTRUE(all.equal(metrics$Accuracy, 0.5)),
  isTRUE(all.equal(metrics$Precision, 0.5)),
  isTRUE(all.equal(metrics$Recall, 0.5)),
  isTRUE(all.equal(metrics$Specificity, 0.5)),
  isTRUE(all.equal(metrics$F1, 0.5)),
  isTRUE(all.equal(metrics$AUC, 0.75))
)

single_class_auc <- calculate_roc_auc(c(0L, 0L), c(0.1, 0.2))
stopifnot(is.na(single_class_auc))

expect_error <- function(expr) {
  failed <- FALSE
  tryCatch(force(expr), error = function(e) failed <<- TRUE)
  stopifnot(failed)
}
expect_error(calculate_roc_auc(c(0, 1), c(0.1)))
expect_error(calculate_roc_auc(c(0, 2), c(0.1, 0.9)))
expect_error(calculate_roc_auc(c(0, 1), c(0.1, Inf)))
expect_error(score_fraud_probabilities(c(0, 1), c(0.1, 1.2)))
expect_error(score_fraud_probabilities(c(0, 1), c(0.1, 0.9), threshold = 1))

message("FraudShield ROC AUC and probability-metric tests passed.")

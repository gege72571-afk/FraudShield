# FraudShield - Shared classification metrics
safe_metric_divide <- function(numerator, denominator) {
  if (denominator == 0) return(0)
  as.numeric(numerator / denominator)
}

calculate_roc_auc <- function(actual, probability) {
  actual <- as.integer(as.character(actual))
  probability <- as.numeric(probability)
  if (length(actual) != length(probability) || !length(actual) ||
      anyNA(actual) || any(!actual %in% c(0L, 1L)) ||
      any(!is.finite(probability)) ||
      any(probability < 0 | probability > 1)) {
    stop("AUC requires matching binary labels and finite probabilities in [0, 1].")
  }
  # Convert counts to double before multiplication to prevent 32-bit integer overflow.
  positive <- as.numeric(sum(actual == 1L))
  negative <- as.numeric(sum(actual == 0L))
  if (!positive || !negative) return(NA_real_)
  ranks <- rank(probability, ties.method = "average")
  rank_sum <- sum(ranks[actual == 1L])
  auc_numerator <- rank_sum - positive * (positive + 1) / 2
  auc_denominator <- positive * negative
  as.numeric(auc_numerator / auc_denominator)
}

score_fraud_probabilities <- function(actual, probability, threshold = 0.5) {
  actual <- as.integer(as.character(actual))
  probability <- as.numeric(probability)
  if (length(actual) != length(probability) || !length(actual) ||
      anyNA(actual) || !all(actual %in% c(0L, 1L)) ||
      any(!is.finite(probability)) ||
      any(probability < 0 | probability > 1) ||
      length(threshold) != 1L || !is.finite(threshold) ||
      threshold <= 0 || threshold >= 1) {
    stop("Invalid labels, probabilities, or threshold.")
  }
  predicted <- as.integer(probability >= threshold)
  tp <- sum(actual == 1L & predicted == 1L)
  tn <- sum(actual == 0L & predicted == 0L)
  fp <- sum(actual == 0L & predicted == 1L)
  fn <- sum(actual == 1L & predicted == 0L)
  precision <- safe_metric_divide(tp, tp + fp)
  recall <- safe_metric_divide(tp, tp + fn)
  data.frame(
    Accuracy = safe_metric_divide(tp + tn, length(actual)),
    Precision = precision,
    Recall = recall,
    Specificity = safe_metric_divide(tn, tn + fp),
    F1 = safe_metric_divide(2 * precision * recall, precision + recall),
    AUC = calculate_roc_auc(actual, probability)
  )
}

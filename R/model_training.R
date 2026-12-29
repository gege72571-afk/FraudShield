# ==========================================
# FraudShield - Model Training
# Reproducible Random Forest training
# ==========================================

.fs_target <- function(x) {
  value <- as.character(x)
  allowed <- c("0", "1", "Normal", "Fraud")
  if (anyNA(value) || !all(value %in% allowed)) {
    stop("Target must contain only 0/1 or Normal/Fraud values.")
  }
  factor(ifelse(value %in% c("1", "Fraud"), "Fraud", "Normal"),
         levels = c("Normal", "Fraud"))
}

calculate_fraud_metrics <- function(actual, predicted) {
  actual <- factor(as.character(actual), levels = c("Normal", "Fraud"))
  predicted <- factor(as.character(predicted), levels = c("Normal", "Fraud"))
  if (length(actual) != length(predicted) || anyNA(actual) || anyNA(predicted)) {
    stop("Actual and predicted classes must be valid and have equal lengths.")
  }
  cm <- table(Actual = actual, Predicted = predicted)
  tn <- cm["Normal", "Normal"]; fp <- cm["Normal", "Fraud"]
  fn <- cm["Fraud", "Normal"]; tp <- cm["Fraud", "Fraud"]
  divide <- function(x, y) if (y == 0) 0 else as.numeric(x / y)
  precision <- divide(tp, tp + fp)
  recall <- divide(tp, tp + fn)
  specificity <- divide(tn, tn + fp)
  accuracy <- divide(tp + tn, sum(cm))
  f1 <- divide(2 * precision * recall, precision + recall)
  list(
    confusion_matrix = cm,
    metrics = data.frame(Accuracy = accuracy, Precision = precision,
                         Recall = recall, Specificity = specificity, F1 = f1)
  )
}

train_fraud_random_forest <- function(
    data, dataset = c("paysim", "creditcard"), split_step = 355,
    normal_cap = 50000, ntree = 300, threshold = 0.5, seed = 42,
    save_model = TRUE) {
  dataset <- match.arg(dataset)
  if (!is.data.frame(data) || nrow(data) < 4) stop("Training data must have at least four rows.")
  if (!requireNamespace("randomForest", quietly = TRUE)) stop("randomForest package is not available.")
  if (length(ntree) != 1 || !is.finite(ntree) || ntree < 1 ||
      length(normal_cap) != 1 || !is.finite(normal_cap) || normal_cap < 1 ||
      length(threshold) != 1 || !is.finite(threshold) ||
      threshold <= 0 || threshold >= 1) stop("Invalid training parameters.")

  if (dataset == "paysim") {
    target_col <- "isFraud"
    predictors <- c("step", "type", "amount", "oldbalanceOrg",
                    "oldbalanceDest", "log_amount",
                    "amount_to_origin_balance",
                    "amount_to_destination_balance", "step_index")
    if (!"step" %in% names(data)) stop("PaySim requires step column.")
  } else {
    target_col <- "Class"
    predictors <- c("Time", paste0("V", 1:28), "Amount",
                    "log_amount", "elapsed_day")
  }
  missing <- setdiff(c(target_col, predictors), names(data))
  if (length(missing)) stop("Missing columns: ", paste(missing, collapse = ", "))
  y <- .fs_target(data[[target_col]])

  if (dataset == "paysim") {
    train_idx <- which(data$step <= split_step)
    test_idx <- which(data$step > split_step)
  } else {
    set.seed(seed)
    train_idx <- unlist(lapply(levels(y), function(cl) {
      ids <- which(y == cl)
      if (length(ids) < 2) stop("Each CreditCard class needs at least two rows.")
      sample(ids, max(1L, min(length(ids) - 1L, floor(0.8 * length(ids)))))
    }), use.names = FALSE)
    test_idx <- setdiff(seq_len(nrow(data)), train_idx)
  }
  if (!length(train_idx) || !length(test_idx)) stop("Train/test split is empty.")
  if (length(unique(y[train_idx])) < 2 || length(unique(y[test_idx])) < 2) {
    stop("Both classes must be present in training and test partitions.")
  }

  set.seed(seed)
  fraud_idx <- train_idx[y[train_idx] == "Fraud"]
  normal_idx <- train_idx[y[train_idx] == "Normal"]
  if (!length(fraud_idx) || !length(normal_idx)) stop("Both classes must exist in training data.")
  if (length(normal_idx) > normal_cap) normal_idx <- sample(normal_idx, normal_cap)
  selected <- c(normal_idx, fraud_idx)

  train_x <- as.data.frame(data[selected, predictors, drop = FALSE])
  test_x <- as.data.frame(data[test_idx, predictors, drop = FALSE])
  train_y <- droplevels(y[selected])
  test_y <- y[test_idx]

  # Apply training-derived factor levels and safe numeric replacement.
  for (nm in names(train_x)) {
    if (is.numeric(train_x[[nm]])) {
      train_x[[nm]][!is.finite(train_x[[nm]])] <- 0
      test_x[[nm]][is.na(test_x[[nm]]) | !is.finite(test_x[[nm]])] <- 0
    } else {
      train_values <- as.character(train_x[[nm]])
      test_values <- as.character(test_x[[nm]])
      train_values[is.na(train_values)] <- "Unknown"
      levels_all <- unique(c(train_values, "Unknown"))
      test_values[is.na(test_values) | !test_values %in% levels_all] <- "Unknown"
      train_x[[nm]] <- factor(train_values, levels = levels_all)
      test_x[[nm]] <- factor(test_values, levels = levels_all)
    }
  }

  minority_n <- min(as.integer(table(train_y)))
  sampsize <- setNames(rep(minority_n, 2), levels(train_y))
  set.seed(seed)
  model <- randomForest::randomForest(
    x = train_x, y = train_y, ntree = as.integer(ntree),
    strata = train_y, sampsize = sampsize,
    replace = TRUE, importance = TRUE
  )
  probabilities <- predict(model, newdata = test_x, type = "prob")[, "Fraud"]
  predicted <- factor(ifelse(probabilities >= threshold, "Fraud", "Normal"),
                      levels = c("Normal", "Fraud"))
  evaluation <- calculate_fraud_metrics(test_y, predicted)

  result <- list(
    dataset = dataset, model = model,
    metrics = evaluation$metrics,
    confusion_matrix = evaluation$confusion_matrix,
    importance = randomForest::importance(model),
    predictions = data.frame(actual = test_y, predicted = predicted,
                             fraud_probability = as.numeric(probabilities)),
    settings = list(ntree = as.integer(ntree), threshold = threshold, seed = seed,
                    split_step = if (dataset == "paysim") split_step else NULL,
                    normal_cap = normal_cap,
                    training_rows = nrow(train_x), test_rows = nrow(test_x),
                    training_classes = table(train_y), test_classes = table(test_y),
                    predictors = predictors)
  )
  if (save_model) {
    dir.create("models", showWarnings = FALSE, recursive = TRUE)
    model_file <- if (dataset == "paysim") "models/paysim_random_forest.rds" else "models/creditcard_random_forest.rds"
    saveRDS(result, model_file)
  }
  invisible(result)
}

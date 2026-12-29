
# ==========================================
# FraudShield - Model Training
# Random Forest - No caret, xgboost or pROC
# ==========================================

.fs_target <- function(x) {
  x <- as.numeric(as.character(x))
  factor(
    ifelse(x == 1, "Fraud", "Normal"),
    levels = c("Normal", "Fraud")
  )
}


calculate_fraud_metrics <- function(actual, predicted) {
  
  actual <- factor(actual, levels = c("Normal", "Fraud"))
  predicted <- factor(predicted, levels = c("Normal", "Fraud"))
  
  cm <- table(Actual = actual, Predicted = predicted)
  
  TN <- cm["Normal", "Normal"]
  FP <- cm["Normal", "Fraud"]
  FN <- cm["Fraud", "Normal"]
  TP <- cm["Fraud", "Fraud"]
  
  precision <- if (TP + FP == 0) 0 else TP / (TP + FP)
  recall <- if (TP + FN == 0) 0 else TP / (TP + FN)
  specificity <- if (TN + FP == 0) 0 else TN / (TN + FP)
  accuracy <- (TP + TN) / sum(cm)
  
  f1 <- if (precision + recall == 0) {
    0
  } else {
    2 * precision * recall / (precision + recall)
  }
  
  list(
    confusion_matrix = cm,
    metrics = data.frame(
      Accuracy = as.numeric(accuracy),
      Precision = as.numeric(precision),
      Recall = as.numeric(recall),
      Specificity = as.numeric(specificity),
      F1 = as.numeric(f1)
    )
  )
}


train_fraud_random_forest <- function(
    data,
    dataset = c("paysim", "creditcard"),
    split_step = 355,
    normal_cap = 50000,
    ntree = 300,
    threshold = 0.5,
    seed = 42,
    save_model = TRUE) {
  
  dataset <- match.arg(dataset)
  
  if (!requireNamespace("randomForest", quietly = TRUE)) {
    stop("randomForest package is not available.")
  }
  
  if (dataset == "paysim") {
    
    target_col <- "isFraud"
    
    predictors <- c(
      "step", "type", "amount",
      "oldbalanceOrg", "oldbalanceDest",
      "log_amount",
      "amount_to_origin_balance",
      "amount_to_destination_balance",
      "step_index"
    )
    
    if (!"step" %in% names(data)) {
      stop("PaySim requires step column.")
    }
    
  } else {
    
    target_col <- "Class"
    
    predictors <- c(
      "Time", paste0("V", 1:28),
      "Amount", "log_amount", "elapsed_day"
    )
  }
  
  required <- c(target_col, predictors)
  missing <- setdiff(required, names(data))
  
  if (length(missing) > 0) {
    stop("Missing columns: ", paste(missing, collapse = ", "))
  }
  
  y <- .fs_target(data[[target_col]])
  
  # Split data
  if (dataset == "paysim") {
    
    train_idx <- which(data$step <= split_step)
    test_idx <- which(data$step > split_step)
    
  } else {
    
    set.seed(seed)
    
    train_idx <- unlist(lapply(
      levels(y),
      function(cl) {
        ids <- which(y == cl)
        sample(ids, floor(0.8 * length(ids)))
      }
    ))
    
    test_idx <- setdiff(seq_len(nrow(data)), train_idx)
  }
  
  # Select training rows
  set.seed(seed)
  
  fraud_idx <- train_idx[y[train_idx] == "Fraud"]
  normal_idx <- train_idx[y[train_idx] == "Normal"]
  
  if (!length(fraud_idx) || !length(normal_idx)) {
    stop("Both classes must exist in training data.")
  }
  
  if (length(normal_idx) > normal_cap) {
    normal_idx <- sample(normal_idx, normal_cap)
  }
  
  selected <- c(normal_idx, fraud_idx)
  
  train_x <- as.data.frame(
    data[selected, predictors, drop = FALSE]
  )
  
  test_x <- as.data.frame(
    data[test_idx, predictors, drop = FALSE]
  )
  
  train_y <- droplevels(y[selected])
  test_y <- y[test_idx]
  
  # Clean numeric missing/infinite values
  for (nm in names(train_x)) {
    
    if (is.numeric(train_x[[nm]])) {
      
      train_x[[nm]][!is.finite(train_x[[nm]])] <- 0
      test_x[[nm]][!is.finite(test_x[[nm]])] <- 0
      
    } else if (is.factor(train_x[[nm]])) {
      
      lv <- unique(c(levels(train_x[[nm]]), "Unknown"))
      
      train_values <- as.character(train_x[[nm]])
      test_values <- as.character(test_x[[nm]])
      
      train_values[is.na(train_values)] <- "Unknown"
      
      test_values[
        is.na(test_values) | !test_values %in% lv
      ] <- "Unknown"
      
      train_x[[nm]] <- factor(train_values, levels = lv)
      test_x[[nm]] <- factor(test_values, levels = lv)
    }
  }
  
  # Balanced sampling inside each tree
  minority_n <- min(table(train_y))
  
  sampsize <- setNames(
    rep(as.integer(minority_n), 2),
    levels(train_y)
  )
  
  set.seed(seed)
  
  model <- randomForest::randomForest(
    x = train_x,
    y = train_y,
    ntree = ntree,
    strata = train_y,
    sampsize = sampsize,
    replace = TRUE,
    importance = TRUE
  )
  
  # Predict fraud probability
  probabilities <- predict(
    model,
    newdata = test_x,
    type = "prob"
  )[, "Fraud"]
  
  predicted <- factor(
    ifelse(probabilities >= threshold, "Fraud", "Normal"),
    levels = c("Normal", "Fraud")
  )
  
  # Evaluate
  evaluation <- calculate_fraud_metrics(
    test_y,
    predicted
  )
  
  result <- list(
    dataset = dataset,
    model = model,
    metrics = evaluation$metrics,
    confusion_matrix = evaluation$confusion_matrix,
    importance = randomForest::importance(model),
    predictions = data.frame(
      actual = test_y,
      predicted = predicted,
      fraud_probability = probabilities
    ),
    settings = list(
      ntree = ntree,
      threshold = threshold,
      training_rows = nrow(train_x),
      test_rows = nrow(test_x),
      training_classes = table(train_y),
      test_classes = table(test_y),
      predictors = predictors
    )
  )
  if (save_model) {
    
    dir.create(
      "models",
      showWarnings = FALSE,
      recursive = TRUE
    )
    
    model_file <- if (dataset == "paysim") {
      "models/paysim_random_forest.rds"
    } else {
      "models/creditcard_random_forest.rds"
    }
    
    saveRDS(result, model_file)
  }

  invisible(result)
}

# ============================================================
# End of Model Training Module
# ============================================================

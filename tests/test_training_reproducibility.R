# Verify fixed-seed model training is reproducible.
source(file.path("R/data_processing.R"))
source(file.path("R/feature_engineering.R"))
source(file.path("R/model_training.R"))
if (!requireNamespace("randomForest", quietly = TRUE)) stop("randomForest is required.")

n <- 120L
d <- data.frame(
  step = rep(1:6, each = 20),
  type = rep(c("PAYMENT", "CASH_OUT", "TRANSFER"), length.out = n),
  amount = seq(10, 1200, length.out = n),
  oldbalanceOrg = seq(1500, 5000, length.out = n),
  newbalanceOrig = seq(1400, 3800, length.out = n),
  oldbalanceDest = seq(200, 1600, length.out = n),
  newbalanceDest = seq(250, 2000, length.out = n),
  isFraud = rep(c(0L, 1L), length.out = n)
)
d$isFraud[d$type == "TRANSFER" & seq_len(n) %% 2 == 0] <- 1L
featured <- engineer_fraud_features(prepare_fraud_data(d, "paysim"), "paysim")

fit <- function() train_fraud_random_forest(
  featured, dataset = "paysim", split_step = 3, ntree = 25,
  seed = 2026, save_model = FALSE
)
a <- fit()
b <- fit()
stopifnot(
  identical(a$predictions, b$predictions),
  identical(a$metrics, b$metrics),
  identical(a$importance, b$importance),
  a$settings$seed == 2026,
  a$settings$training_rows > 0,
  a$settings$test_rows > 0,
  all(is.finite(a$predictions$fraud_probability))
)
tmp <- tempfile(fileext = ".rds")
saveRDS(a, tmp)
again <- readRDS(tmp)
stopifnot(identical(again$predictions, a$predictions),
          identical(again$metrics, a$metrics))
unlink(tmp)
message("FraudShield training reproducibility tests passed.")

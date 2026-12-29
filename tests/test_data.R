# Base-R tests for data validation and feature engineering.
source(file.path("R", "data_processing.R"))
source(file.path("R", "feature_engineering.R"))

paysim_sample <- data.frame(
  step = c(1, 2, 3, 4),
  type = c("PAYMENT", "TRANSFER", "CASH_OUT", "PAYMENT"),
  amount = c(10, 200, 300, 25),
  oldbalanceOrg = c(100, 500, 300, 50),
  newbalanceOrig = c(90, 300, 0, 25),
  oldbalanceDest = c(0, 100, 50, 10),
  newbalanceDest = c(10, 300, 350, 35),
  isFraud = c(0, 1, 1, 0)
)
paysim_clean <- prepare_fraud_data(paysim_sample, "paysim")
stopifnot(is.factor(paysim_clean$type))
stopifnot(identical(paysim_clean$isFraud, c(0L, 1L, 1L, 0L)))
paysim_quality <- get_data_quality_report(paysim_clean, "paysim")
stopifnot(paysim_quality$Rows == 4L, paysim_quality$Fraud_Transactions == 2L)
paysim_distribution <- get_fraud_distribution(paysim_clean, "paysim")
stopifnot(identical(paysim_distribution$Count, c(2L, 2L)))
paysim_features <- engineer_fraud_features(paysim_clean, "paysim")
stopifnot(all(get_engineered_feature_names("paysim") %in% names(paysim_features)))

credit_sample <- data.frame(
  Time = c(100, 200, 300, 400),
  Amount = c(5, 10, 150, 20),
  Class = c(0, 0, 1, 0)
)
credit_clean <- prepare_fraud_data(credit_sample, "creditcard")
credit_features <- engineer_fraud_features(credit_clean, "creditcard")
stopifnot(all(get_engineered_feature_names("creditcard") %in% names(credit_features)))
stopifnot(all(credit_features$hour_of_day >= 0 & credit_features$hour_of_day < 24))

invalid_data <- paysim_sample
invalid_data$isFraud[1] <- 2
invalid_rejected <- FALSE
tryCatch(prepare_fraud_data(invalid_data, "paysim"),
         error = function(e) invalid_rejected <<- TRUE)
stopifnot(invalid_rejected)

message("FraudShield data and feature-engineering tests passed.")

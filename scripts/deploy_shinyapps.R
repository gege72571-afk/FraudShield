# FraudShield deployment helper for shinyapps.io
# Run from the FraudShield project root in RStudio after account setup.

account_name <- "fraudshield-project"
application_name <- "fraudshield"

if (!requireNamespace("rsconnect", quietly = TRUE)) {
  stop(
    "Package 'rsconnect' is required. Install its Windows binary with: ",
    'install.packages("rsconnect", type = "binary")'
  )
}

required_files <- c(
  "app.R",
  "R/ui.R",
  "R/server.R",
  "R/modules/settings.R",
  "R/modules/transactions.R",
  "www/css/style.css",
  "www/js/script.js",
  "models/paysim_random_forest.rds",
  "models/creditcard_random_forest.rds",
  "reports/paysim_random_forest_predictions.csv",
  "reports/creditcard_random_forest_predictions.csv",
  "reports/all_models_comparison.csv"
)

missing_files <- required_files[!file.exists(required_files)]
if (length(missing_files)) {
  stop(
    "Deployment files are missing: ",
    paste(missing_files, collapse = ", "),
    ". Run source('scripts/run_local_training.R') first and check the project folder."
  )
}

accounts <- rsconnect::accounts()
registered <- is.data.frame(accounts) &&
  nrow(accounts) > 0 &&
  any(accounts$name == account_name & accounts$server == "shinyapps.io")

if (!registered) {
  stop(
    "The shinyapps.io account '", account_name,
    "' is not registered in this R environment. ",
    "Finish rsconnect::setAccountInfo() first, then rerun this script."
  )
}

message("Deploying FraudShield to shinyapps.io...")
rsconnect::deployApp(
  appDir = ".",
  appName = application_name,
  account = account_name,
  server = "shinyapps.io",
  forceUpdate = TRUE,
  launch.browser = TRUE
)

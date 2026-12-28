
# ============================================================
# FraudShield - Settings Module
# ============================================================

FRAUDSHIELD_DEFAULT_SETTINGS <- list(
  model_type = "random_forest",
  threshold = 0.5,
  dataset = "paysim",
  results_limit = 1000,
  reports_directory = "reports",
  models_directory = "models",
  database_path = "database/fraudshield.db"
)


get_fraudshield_settings <- function() {
  FRAUDSHIELD_DEFAULT_SETTINGS
}


update_fraudshield_settings <- function(settings, updates) {

  if (!is.list(settings) || !is.list(updates)) {
    stop("Settings must be lists.")
  }

  allowed <- names(FRAUDSHIELD_DEFAULT_SETTINGS)

  if (any(!names(updates) %in% allowed)) {
    stop("Unknown setting provided.")
  }

  settings[names(updates)] <- updates

  if (!settings$model_type %in%
      c("random_forest", "xgboost", "logistic")) {
    stop("Invalid model type.")
  }

  if (length(settings$threshold) != 1 ||
      is.na(settings$threshold) ||
      settings$threshold <= 0 ||
      settings$threshold >= 1) {
    stop("Threshold must be between 0 and 1.")
  }

  if (!settings$dataset %in% c("paysim", "creditcard")) {
    stop("Invalid dataset.")
  }

  settings
}


save_fraudshield_settings <- function(
    settings,
    file = "config/settings.rds") {

  dir.create(
    dirname(file),
    recursive = TRUE,
    showWarnings = FALSE
  )

  saveRDS(settings, file)

  invisible(file)
}


load_fraudshield_settings <- function(
    file = "config/settings.rds") {

  if (!file.exists(file)) {
    return(get_fraudshield_settings())
  }

  readRDS(file)
}

# ============================================================
# End of Settings Module
# ============================================================

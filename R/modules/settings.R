# ============================================================
# FraudShield - Settings Module
# ============================================================

FRAUDSHIELD_DEFAULT_SETTINGS <- list(
  model_type = "random_forest",
  threshold = 0.5,
  dataset = "paysim",
  results_limit = 1000L,
  reports_directory = "reports",
  models_directory = "models",
  database_path = "database/fraudshield.db"
)

# Validate settings in one place so UI input and saved files follow
# the same rules.
validate_fraudshield_settings <- function(settings) {
  if (!is.list(settings)) {
    stop("Settings must be a list.", call. = FALSE)
  }

  required <- names(FRAUDSHIELD_DEFAULT_SETTINGS)
  missing <- setdiff(required, names(settings))
  unknown <- setdiff(names(settings), required)

  if (length(missing)) {
    stop("Missing settings: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  if (length(unknown)) {
    stop("Unknown settings: ", paste(unknown, collapse = ", "), call. = FALSE)
  }

  if (length(settings$model_type) != 1L ||
      is.na(settings$model_type) ||
      !settings$model_type %in% c("random_forest", "xgboost", "logistic")) {
    stop("Invalid model type.", call. = FALSE)
  }

  threshold <- settings$threshold
  if (length(threshold) != 1L || !is.numeric(threshold) ||
      is.na(threshold) || !is.finite(threshold) ||
      threshold <= 0 || threshold >= 1) {
    stop("Threshold must be a finite number between 0 and 1.", call. = FALSE)
  }

  if (length(settings$dataset) != 1L || is.na(settings$dataset) ||
      !settings$dataset %in% c("paysim", "creditcard")) {
    stop("Invalid dataset.", call. = FALSE)
  }

  limit <- settings$results_limit
  if (length(limit) != 1L || !is.numeric(limit) ||
      is.na(limit) || !is.finite(limit) ||
      limit != as.integer(limit) || limit < 10 || limit > 10000) {
    stop("Results limit must be a whole number between 10 and 10000.", call. = FALSE)
  }

  settings$threshold <- as.numeric(threshold)
  settings$results_limit <- as.integer(limit)
  settings
}

get_fraudshield_settings <- function() {
  FRAUDSHIELD_DEFAULT_SETTINGS
}

update_fraudshield_settings <- function(settings, updates) {
  if (!is.list(settings) || !is.list(updates)) {
    stop("Settings and updates must be lists.", call. = FALSE)
  }

  unknown <- setdiff(names(updates), names(FRAUDSHIELD_DEFAULT_SETTINGS))
  if (length(unknown)) {
    stop("Unknown setting provided: ", paste(unknown, collapse = ", "), call. = FALSE)
  }

  updated <- settings
  updated[names(updates)] <- updates
  validate_fraudshield_settings(updated)
}

save_fraudshield_settings <- function(settings, file = "config/settings.rds") {
  settings <- validate_fraudshield_settings(settings)
  dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
  saveRDS(settings, file)
  invisible(file)
}

load_fraudshield_settings <- function(file = "config/settings.rds") {
  if (!file.exists(file)) {
    return(get_fraudshield_settings())
  }

  loaded <- readRDS(file)
  # Merge with defaults to support settings files created by older versions.
  merged <- get_fraudshield_settings()
  if (!is.list(loaded)) {
    stop("Saved FraudShield settings are not a valid list.", call. = FALSE)
  }
  unknown <- setdiff(names(loaded), names(merged))
  if (length(unknown)) {
    stop("Saved settings contain unknown fields: ", paste(unknown, collapse = ", "), call. = FALSE)
  }
  merged[names(loaded)] <- loaded
  validate_fraudshield_settings(merged)
}

# ============================================================
# End of Settings Module
# ============================================================

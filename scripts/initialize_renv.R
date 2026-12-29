# Initialize renv for the FraudShield Shiny application.
# Run from the project root in RStudio using R 4.4.1.

project_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)

if (!file.exists(file.path(project_root, "app.R"))) {
  stop("Run this script from the FraudShield project root (app.R was not found).")
}

if (getRversion() != "4.4.1") {
  warning(
    "FraudShield is configured for R 4.4.1; current R is ",
    as.character(getRversion()),
    ". The lockfile will record the current R version."
  )
}

if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv", type = "binary")
}

if (!requireNamespace("renv", quietly = TRUE)) {
  stop("renv could not be installed. Resolve that before continuing.")
}

# Initialize the project without trying to install every package detected
# across the training, database, and deployment scripts.
# Preserve the existing R 4.4.1 user library as the source for the snapshot.
# This avoids forcing package copies into a new project library during setup.
source_libraries <- .libPaths()

if (!file.exists(file.path(project_root, "renv", "activate.R"))) {
  renv::init(
    project = project_root,
    bare = TRUE,
    restart = FALSE
  )
}

# Only the packages required to run the current Shiny UI are snapshotted.
# RSQLite and xgboost are intentionally excluded: neither is loaded by app.R
# or R/server.R for the current published dashboard.
app_packages <- c(
  "shiny",
  "shinydashboard",
  "plotly",
  "DT",
  "randomForest"
)

available_packages <- unique(unlist(
  lapply(source_libraries, function(lib) {
    if (dir.exists(lib)) {
      rownames(installed.packages(lib.loc = lib))
    } else {
      character()
    }
  }),
  use.names = FALSE
))

missing_packages <- setdiff(app_packages, available_packages)

if (length(missing_packages)) {
  stop(
    "These Shiny runtime packages are not installed: ",
    paste(missing_packages, collapse = ", "),
    ". Install their Windows binaries before snapshotting."
  )
}

renv::snapshot(
  project = project_root,
  library = source_libraries,
  packages = app_packages,
  prompt = FALSE,
  force = TRUE
)

lockfile <- file.path(project_root, "renv.lock")
if (!file.exists(lockfile)) {
  stop("renv.lock was not created.")
}

message(
  "FraudShield renv setup complete. Review and commit .Rprofile, ",
  "renv/activate.R, renv/settings.json, and renv.lock."
)

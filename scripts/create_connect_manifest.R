# Create a deployment manifest for Posit Connect Cloud.
# Run from the FraudShield project root in RStudio.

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
  "models/creditcard_random_forest.rds"
)

missing_files <- required_files[!file.exists(required_files)]
if (length(missing_files)) {
  stop(
    "Required application files are missing: ",
    paste(missing_files, collapse = ", ")
  )
}

# rsconnect 1.8.x may try to parse renv.lock even when .rscignore lists it.
# Build the manifest from a temporary copy without renv activation/lock files.
# The real project and its renv.lock remain untouched.
staging_dir <- tempfile("fraudshield-manifest-")
dir.create(staging_dir, recursive = TRUE)

on.exit_cleanup <- function() {
  unlink(staging_dir, recursive = TRUE, force = TRUE)
}

project_items <- list.files(
  ".",
  all.files = TRUE,
  no.. = TRUE
)
project_items <- project_items[
  !project_items %in% c(".git", "renv", ".Rprofile", "renv.lock", "manifest.json")
]

copied <- file.copy(
  from = project_items,
  to = staging_dir,
  recursive = TRUE,
  copy.mode = TRUE,
  copy.date = TRUE
)
if (length(copied) != length(project_items) || !all(copied)) {
  on.exit_cleanup()
  stop("Could not create the temporary deployment copy.")
}

previous_packrat_option <- getOption("rsconnect.packrat")
options(rsconnect.packrat = TRUE)

tryCatch(
  {
    # Use rsconnect's legacy dependency scanner to avoid renv snapshot prompts.
    rsconnect::writeManifest(appDir = staging_dir)
    staged_manifest <- file.path(staging_dir, "manifest.json")
    if (!file.exists(staged_manifest)) {
      stop("rsconnect did not create manifest.json in the temporary copy.")
    }
    if (!file.copy(staged_manifest, "manifest.json", overwrite = TRUE)) {
      stop("Could not copy manifest.json back to the project root.")
    }
  },
  finally = on.exit_cleanup()
)

message(
  "manifest.json created in the project root. Review it, then commit and push it ",
  "to GitHub before publishing app.R from Posit Connect Cloud."
)

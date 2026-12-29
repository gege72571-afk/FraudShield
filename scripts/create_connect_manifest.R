# Create the dependency manifest required by Posit Connect Cloud.
# Run from the FraudShield project root in RStudio before publishing from GitHub.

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

# Use rsconnect's Packrat-based dependency scanner for manifest generation.
# This deliberately bypasses renv.lock while keeping renv.lock in the repository.
create_manifest <- function() {
  old_packrat <- getOption("rsconnect.packrat")
  on.exit(options(rsconnect.packrat = old_packrat), add = TRUE)

  options(rsconnect.packrat = TRUE)
  rsconnect::writeManifest(appDir = ".")
}

create_manifest()
if (!file.exists("manifest.json")) {
  stop("Manifest generation did not create manifest.json.")
}

message(
  "manifest.json created. Commit and push it to the public GitHub repository ",
  "before publishing app.R from Posit Connect Cloud."
)

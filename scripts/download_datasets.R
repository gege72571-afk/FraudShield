# FraudShield: download the original public fraud datasets.
# Run from the repository root:
#   Rscript scripts/download_datasets.R
#
# Files are stored locally in data/raw/ and are intentionally git-ignored.
# Full training is run by .github/workflows/full-model-training.yml.
# PaySim is distributed under CC BY-SA 4.0 by the Hugging Face mirror.
# Credit Card Fraud is distributed under MIT by the Hugging Face mirror.

datasets <- list(
  paysim = list(
    url = "https://huggingface.co/datasets/kohdified/synthetic-financial-data/resolve/835d36a4506e938c34d66566bae18d887d2510f5/paysim.csv",
    path = "data/raw/paysim.csv",
    minimum_bytes = 400 * 1024^2,
    required = c("step", "type", "amount", "oldbalanceOrg",
                 "newbalanceOrig", "oldbalanceDest", "newbalanceDest",
                 "isFraud")
  ),
  creditcard = list(
    url = "https://huggingface.co/datasets/David-Egea/Creditcard-fraud-detection/resolve/main/creditcard.csv",
    path = "data/raw/creditcard.csv",
    minimum_bytes = 100 * 1024^2,
    required = c("Time", paste0("V", 1:28), "Amount", "Class")
  )
)

validate_download <- function(path, spec, dataset) {
  if (!file.exists(path)) stop(dataset, ": download did not create the expected file.")
  size <- file.info(path)$size
  if (is.na(size) || size < spec$minimum_bytes) {
    stop(dataset, ": file is unexpectedly small (", size,
         " bytes). Delete it and run the downloader again.")
  }
  header <- tryCatch(
    names(utils::read.csv(path, nrows = 2, check.names = FALSE)),
    error = function(e) stop(dataset, ": CSV header could not be read: ",
                             conditionMessage(e))
  )
  missing <- setdiff(spec$required, header)
  if (length(missing)) {
    stop(dataset, ": downloaded CSV is missing columns: ",
         paste(missing, collapse = ", "))
  }
  invisible(TRUE)
}

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

for (dataset in names(datasets)) {
  spec <- datasets[[dataset]]
  if (file.exists(spec$path) &&
      file.info(spec$path)$size >= spec$minimum_bytes) {
    message(dataset, ": existing file found; validating it.")
    validate_download(spec$path, spec, dataset)
    next
  }

  message("Downloading ", dataset, " to ", spec$path)
  temporary <- paste0(spec$path, ".download")
  if (file.exists(temporary)) unlink(temporary)
  status <- utils::download.file(
    url = spec$url, destfile = temporary,
    mode = "wb", method = "libcurl", quiet = FALSE
  )
  if (!identical(status, 0L)) {
    if (file.exists(temporary)) unlink(temporary)
    stop(dataset, ": download failed with status ", status)
  }
  validate_download(temporary, spec, dataset)
  if (file.exists(spec$path)) unlink(spec$path)
  if (!file.rename(temporary, spec$path)) {
    stop(dataset, ": could not move validated download into place.")
  }
  message(dataset, ": download and schema validation completed.")
}

message("Both datasets are present and their required CSV columns were verified.")

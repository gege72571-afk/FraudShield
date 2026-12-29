# Lightweight repository checks; uses base R only.
root <- normalizePath(".", winslash = "/", mustWork = TRUE)

required_files <- c(
  "app.R",
  "R/ui.R",
  "R/server.R",
  "R/modules/transactions.R",
  "R/modules/settings.R",
  "www/css/style.css",
  "www/js/script.js",
  "README.md"
)
missing <- required_files[!file.exists(file.path(root, required_files))]
if (length(missing)) {
  stop("Missing required project files: ", paste(missing, collapse = ", "))
}

r_files <- list.files(
  root,
  pattern = "\\.R$",
  recursive = TRUE,
  full.names = TRUE
)
if (!length(r_files)) stop("No R source files were found.")

parse_errors <- character()
for (file in r_files) {
  tryCatch(
    parse(file = file),
    error = function(e) {
      parse_errors <<- c(
        parse_errors,
        paste0(sub(paste0("^", root, "/?"), "", file), ": ", conditionMessage(e))
      )
    }
  )
}
if (length(parse_errors)) {
  stop("R syntax errors detected:\n", paste(parse_errors, collapse = "\n"))
}

ui <- paste(readLines(file.path(root, "R/ui.R"), warn = FALSE), collapse = "\n")
if (!grepl('href = "css/style\\.css"', ui)) {
  stop("R/ui.R does not reference www/css/style.css.")
}
if (!grepl('src = "js/script\\.js"', ui)) {
  stop("R/ui.R does not reference www/js/script.js.")
}

if (!grepl('tabName = "transactions"', ui) ||
    !grepl('tabName = "settings"', ui)) {
  stop("Transactions or Settings page is missing from the UI.")
}

server <- paste(readLines(file.path(root, "R/server.R"), warn = FALSE), collapse = "\n")
if (!grepl('output\\$transactions_table', server) ||
    !grepl('input\\$save_settings', server)) {
  stop("Transactions or Settings server handlers are missing.")
}

app <- paste(readLines(file.path(root, "app.R"), warn = FALSE), collapse = "\n")
if (!grepl('R/modules/settings.R', app) ||
    !grepl('R/modules/transactions.R', app)) {
  stop("Transactions and Settings modules are not sourced by app.R.")
}

css <- readLines(file.path(root, "www/css/style.css"), warn = FALSE)
js <- readLines(file.path(root, "www/js/script.js"), warn = FALSE)
if (!length(css) || !length(js)) stop("Frontend CSS or JavaScript file is empty.")

message("FraudShield repository checks passed: required files exist, R files parse, and frontend assets are linked.")

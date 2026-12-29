# ============================================================
# FraudShield - Main Application
# ============================================================

library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

# Load UI and Server
source("R/ui.R")
source("R/modules/settings.R")
source("R/modules/transactions.R")
source("R/server.R")

# Run Application
shinyApp(
  ui = fraud_ui,
  server = fraud_server
)
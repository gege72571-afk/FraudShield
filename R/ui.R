# ============================================================
# FraudShield
# User Interface - Shiny Dashboard
# ============================================================

library(shiny)
library(shinydashboard)
library(plotly)
library(DT)


# ============================================================
# Main UI
# ============================================================

fraud_ui <- dashboardPage(

  # ----------------------------------------------------------
  # 1. Header
  # ----------------------------------------------------------

  dashboardHeader(
    title = "FraudShield",
    titleWidth = 240
  ),


  # ----------------------------------------------------------
  # 2. Sidebar
  # ----------------------------------------------------------

  dashboardSidebar(

    width = 240,

    sidebarMenu(

      id = "sidebar",

      menuItem(
        "Overview",
        tabName = "overview",
        icon = icon("dashboard")
      ),

      menuItem(
        "PaySim Analysis",
        tabName = "paysim",
        icon = icon("chart-line")
      ),

      menuItem(
        "Credit Card Analysis",
        tabName = "creditcard",
        icon = icon("credit-card")
      ),

      menuItem(
        "Model Comparison",
        tabName = "comparison",
        icon = icon("balance-scale")
      ),

      menuItem(
        "Reports",
        tabName = "reports",
        icon = icon("file-alt")
      ),

      menuItem(
        "Transactions",
        tabName = "transactions",
        icon = icon("exchange-alt")
      ),

      menuItem(
        "Settings",
        tabName = "settings",
        icon = icon("cogs")
      ),

      menuItem(
        "About Project",
        tabName = "about",
        icon = icon("info-circle")
      )

    )
  ),


  # ----------------------------------------------------------
  # 3. Dashboard Body
  # ----------------------------------------------------------

  dashboardBody(

    tags$head(
      tags$link(rel = "stylesheet", type = "text/css", href = "css/style.css"),
      tags$script(src = "js/script.js")
    ),


    tabItems(


      # ======================================================
      # PAGE 1: OVERVIEW
      # ======================================================

      tabItem(

        tabName = "overview",

        h2("Fraud Detection Overview"),

        p(
          "Monitor financial transactions and analyze fraud detection performance."
        ),

        fluidRow(

          valueBoxOutput(
            "total_transactions",
            width = 3
          ),

          valueBoxOutput(
            "fraud_transactions",
            width = 3
          ),

          valueBoxOutput(
            "fraud_rate",
            width = 3
          ),

          valueBoxOutput(
            "model_accuracy",
            width = 3
          )

        ),

        fluidRow(

          box(

            title = "Fraud Distribution",
            status = "primary",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "overview_fraud_plot",
              height = "320px"
            )

          ),

          box(

            title = "Fraud by Transaction Type",
            status = "info",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "overview_type_plot",
              height = "320px"
            )

          )

        ),

        fluidRow(

          box(

            title = "Model Performance Comparison",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("overview_comparison_table")

          )

        )

      ),


      # ======================================================
      # PAGE 2: PAYSIM ANALYSIS
      # ======================================================

      tabItem(

        tabName = "paysim",

        h2("PaySim Dataset Analysis"),

        p(
          "Analysis of simulated mobile financial transactions."
        ),

        fluidRow(

          box(

            title = "Dataset Summary",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("paysim_summary")

          )

        ),

        fluidRow(

          box(

            title = "Normal vs Fraud Transactions",
            status = "primary",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "paysim_distribution_plot",
              height = "320px"
            )

          ),

          box(

            title = "Fraud by Transaction Type",
            status = "info",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "paysim_type_plot",
              height = "320px"
            )

          )

        ),

        fluidRow(

          box(

            title = "Fraud Transactions Over Time",
            status = "primary",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "paysim_step_plot",
              height = "320px"
            )

          ),

          box(

            title = "Feature Importance",
            status = "info",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "paysim_importance_plot",
              height = "320px"
            )

          )

        ),

        fluidRow(

          box(

            title = "Model Predictions",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("paysim_predictions_table")

          )

        )

      ),


      # ======================================================
      # PAGE 3: CREDIT CARD ANALYSIS
      # ======================================================

      tabItem(

        tabName = "creditcard",

        h2("Credit Card Dataset Analysis"),

        p(
          "Analysis of credit card transactions and fraud predictions."
        ),

        fluidRow(

          box(

            title = "Dataset Summary",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("creditcard_summary")

          )

        ),

        fluidRow(

          box(

            title = "Transaction Distribution",
            status = "primary",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "creditcard_distribution_plot",
              height = "320px"
            )

          ),

          box(

            title = "Fraud by Hour",
            status = "info",
            solidHeader = TRUE,
            width = 6,

            plotlyOutput(
              "creditcard_hour_plot",
              height = "320px"
            )

          )

        ),

        fluidRow(

          box(

            title = "Feature Importance",
            status = "info",
            solidHeader = TRUE,
            width = 12,

            plotlyOutput(
              "creditcard_importance_plot",
              height = "320px"
            )

          )

        ),

        fluidRow(

          box(

            title = "Model Predictions",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("creditcard_predictions_table")

          )

        )

      ),


      # ======================================================
      # PAGE 4: MODEL COMPARISON
      # ======================================================

      tabItem(

        tabName = "comparison",

        h2("Machine Learning Model Comparison"),

        p(
          "Compare the performance of fraud detection models."
        ),

        fluidRow(

          box(

            title = "Performance Metrics",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("comparison_metrics_table")

          )

        ),

        fluidRow(

          box(

            title = "Performance Visualization",
            status = "info",
            solidHeader = TRUE,
            width = 12,

            plotlyOutput(
              "comparison_plot",
              height = "400px"
            )

          )

        )

      ),


      # ======================================================
      # PAGE 5: REPORTS
      # ======================================================

      tabItem(

        tabName = "reports",

        h2("Project Reports"),

        p(
          "View and download the analysis reports generated by FraudShield."
        ),

        fluidRow(

          box(

            title = "Available Reports",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            DTOutput("reports_table")

          )

        ),

        fluidRow(

          box(

            title = "Download Report",
            status = "info",
            solidHeader = TRUE,
            width = 6,

            selectInput(
              "report_file",
              "Select Report",
              choices = NULL
            ),

            downloadButton(
              "download_report",
              "Download Selected Report",
              class = "btn-primary"
            )

          )

        )

      ),


      # ======================================================
      # PAGE 6: TRANSACTIONS
      # ======================================================

      tabItem(
        tabName = "transactions",
        h2("Transaction Predictions"),
        p("Saved test-set predictions from the trained PaySim and Credit Card models."),
        fluidRow(
          box(
            title = "Dataset",
            status = "primary",
            solidHeader = TRUE,
            width = 3,
            selectInput(
              "transactions_dataset",
              "Select dataset",
              choices = c("PaySim" = "paysim", "Credit Card" = "creditcard"),
              selected = "paysim"
            )
          )
        ),
        fluidRow(
          box(
            title = "Saved Predictions",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            DTOutput("transactions_table")
          )
        )
      ),

      # ======================================================
      # PAGE 7: SETTINGS
      # ======================================================

      tabItem(
        tabName = "settings",
        h2("Project Settings"),
        p("Save project preferences for the model type, fraud probability threshold used to display saved predictions, default dataset, and table row limit. Changing the model preference does not start or retrain a model."),
        fluidRow(
          box(
            title = "Detection Settings",
            status = "primary",
            solidHeader = TRUE,
            width = 6,
            selectInput(
              "setting_model_type",
              "Preferred model (saved preference only)",
              choices = c(
                "Random Forest" = "random_forest",
                "XGBoost" = "xgboost",
                "Logistic Regression" = "logistic"
              )
            ),
            sliderInput(
              "setting_threshold",
              "Fraud probability threshold",
              min = 0.05,
              max = 0.95,
              value = 0.5,
              step = 0.05
            ),
            selectInput(
              "setting_dataset",
              "Default dataset",
              choices = c("PaySim" = "paysim", "Credit Card" = "creditcard")
            ),
            numericInput(
              "setting_results_limit",
              "Maximum rows shown",
              value = 1000,
              min = 10,
              max = 10000,
              step = 10
            ),
            actionButton(
              "save_settings",
              "Save Settings",
              icon = icon("save"),
              class = "btn-primary"
            ),
            br(),
            br(),
            verbatimTextOutput("settings_status")
          )
        )
      ),

      # ======================================================
      # PAGE 8: ABOUT PROJECT
      # ======================================================

      tabItem(

        tabName = "about",

        h2("About FraudShield"),

        fluidRow(

          box(

            title = "Project Information",
            status = "primary",
            solidHeader = TRUE,
            width = 12,

            h3("FraudShield"),

            p(
              "FraudShield is a financial fraud detection project developed using R."
            ),

            p(
              "The project analyzes financial transaction datasets and applies machine learning algorithms to identify potentially fraudulent transactions."
            ),

            tags$hr(),

            h4("Project Objectives"),

            tags$ul(

              tags$li(
                "Analyze financial transaction datasets."
              ),

              tags$li(
                "Identify fraudulent transactions."
              ),

              tags$li(
                "Apply machine learning algorithms."
              ),

              tags$li(
                "Evaluate model performance."
              ),

              tags$li(
                "Visualize fraud detection results."
              )

            ),

            tags$hr(),

            h4("Technologies Used"),

            tags$ul(

              tags$li("R Programming"),

              tags$li("Shiny Dashboard"),

              tags$li("Random Forest"),

              tags$li("XGBoost (optional, when available in the environment)"),

              tags$li("Logistic Regression"),

              tags$li("Plotly"),

              tags$li("Tableau")

            )

          )

        )

      )

    )

  )

)
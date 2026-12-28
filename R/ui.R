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

      tags$style(HTML("

        .content-wrapper {
          background-color: #f4f6f9;
        }

        .main-header .logo {
          font-weight: bold;
          font-size: 20px;
        }

        .box {
          border-radius: 8px;
          border-top-width: 3px;
        }

        .small-box {
          border-radius: 8px;
        }

        .content-header h1 {
          font-weight: bold;
        }

        .main-sidebar {
          background-color: #202b3c;
        }

        .skin-blue .main-header .logo {
          background-color: #172337;
        }

        .skin-blue .main-header .navbar {
          background-color: #172337;
        }

        .skin-blue .sidebar-menu > li.active > a {
          border-left-color: #00c0ef;
        }

      "))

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

            title = "Feature Importance",
            status = "info",
            solidHeader = TRUE,
            width = 6,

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
      # PAGE 6: ABOUT PROJECT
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

              tags$li("XGBoost"),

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
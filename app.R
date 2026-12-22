
library(shiny)
library(shinydashboard)
library(plotly)
library(DT)

ui <- dashboardPage(
  
  dashboardHeader(title = "FraudShield"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Dashboard", tabName = "dashboard", icon = icon("dashboard")),
      menuItem("Transactions", tabName = "transactions", icon = icon("exchange-alt")),
      menuItem("Analytics", tabName = "analytics", icon = icon("chart-line")),
      menuItem("Reports", tabName = "reports", icon = icon("file-alt")),
      menuItem("Settings", tabName = "settings", icon = icon("cogs"))
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        body, .content-wrapper {
          background-color: #101827 !important;
          color: white !important;
        }
        .main-header .logo {
          background-color: #111827 !important;
          color: white !important;
          font-weight: bold;
        }
        .main-header .navbar {
          background-color: #111827 !important;
        }
        .main-sidebar {
          background-color: #111827 !important;
        }
        .box {
          background-color: #1e293b;
          color: white;
          border-top: 3px solid #38bdf8;
        }
      "))
    ),
    
    tabItems(
      
      tabItem(
        tabName = "dashboard",
        
        h2("Financial Fraud Detection Dashboard"),
        
        fluidRow(
          valueBox(1250, "Total Transactions", icon = icon("exchange-alt"), color = "blue"),
          valueBox(85, "Suspicious Transactions", icon = icon("exclamation-triangle"), color = "red"),
          valueBox("93.2%", "Detection Accuracy", icon = icon("shield-alt"), color = "green")
        ),
        
        fluidRow(
          box(
            title = "Transaction Overview",
            width = 12,
            plotlyOutput("transaction_plot")
          )
        )
      ),
      
      tabItem(tabName = "transactions", h2("Transactions Management")),
      tabItem(tabName = "analytics", h2("Fraud Analytics")),
      tabItem(tabName = "reports", h2("Reports Center")),
      tabItem(tabName = "settings", h2("System Settings"))
    )
  )
)

server <- function(input, output, session) {
  
  output$transaction_plot <- renderPlotly({
    
    data <- data.frame(
      Day = 1:7,
      Transactions = c(120, 150, 180, 140, 210, 190, 250)
    )
    
    plot_ly(
      data,
      x = ~Day,
      y = ~Transactions,
      type = "scatter",
      mode = "lines+markers"
    ) %>%
      layout(
        paper_bgcolor = "#1e293b",
        plot_bgcolor = "#1e293b",
        font = list(color = "white"),
        title = "Weekly Transaction Activity"
      )
  })
}

shinyApp(ui = ui, server = server)


# ============================================================
# FraudShield
# Server Logic - Shiny Dashboard
# ============================================================

library(shiny)
library(shinydashboard)
library(plotly)
library(DT)


# ============================================================
# 1. Load Saved Results and Reports
# ============================================================

fraud_server <- function(input, output, session) {

  # Project directories
  models_dir  <- "models"
  reports_dir <- "reports"

  # Load saved model results
  load_result <- function(path) {

    if (!file.exists(path)) {
      return(NULL)
    }

    tryCatch(
      readRDS(path),
      error = function(e) {
        warning(paste("Could not load:", path, e$message))
        NULL
      }
    )
  }

  paysim_result <- load_result(
    file.path(models_dir, "paysim_random_forest.rds")
  )

  creditcard_result <- load_result(
    file.path(models_dir, "creditcard_random_forest.rds")
  )


  # Load CSV report safely
  load_report <- function(filename) {

    path <- if (grepl("^reports[/\\\\]", filename)) {
      filename
    } else {
      file.path(reports_dir, filename)
    }

    if (!file.exists(path)) {
      return(NULL)
    }

    tryCatch(
      read.csv(path, check.names = FALSE),
      error = function(e) NULL
    )
  }


  # Empty table when data is unavailable
  empty_table <- function(message = "No data available") {
    data.frame(
      Information = message,
      check.names = FALSE
    )
  }


  # ==========================================================
  # 2. Helper Functions
  # ==========================================================

  # Extract metric from saved model result
  get_metric <- function(result, metric_name) {

    if (is.null(result) || is.null(result$metrics)) {
      return(NA_real_)
    }

    metrics <- result$metrics

    if (is.data.frame(metrics) || is.matrix(metrics)) {

      metric_column <- match(
        tolower(metric_name),
        tolower(colnames(metrics))
      )
      if (!is.na(metric_column)) {
        return(as.numeric(metrics[1, metric_column]))
      }

      metric_row <- match(
        tolower(metric_name),
        tolower(rownames(metrics))
      )
      if (!is.na(metric_row)) {
        return(as.numeric(metrics[metric_row, 1]))
      }

    } else {

      if (!is.null(names(metrics)) &&
          metric_name %in% names(metrics)) {

        return(as.numeric(metrics[[metric_name]]))
      }
    }

    NA_real_
  }


  # Extract predictions
get_predictions <- function(result, dataset = NULL) {

  if (is.null(result)) {
    return(NULL)
  }

  predictions <- result$predictions

  # The training pipeline stores held-out predictions as CSV files,
  # while model RDS artifacts contain the fitted model and metrics.
  if (is.null(predictions) && !is.null(dataset)) {
    prediction_file <- file.path(
      reports_dir,
      paste0(dataset, "_random_forest_predictions.csv")
    )
    if (file.exists(prediction_file)) {
      predictions <- tryCatch(
        read.csv(prediction_file, check.names = FALSE),
        error = function(e) NULL
      )
    }
  }

  if (is.null(predictions)) {
    return(NULL)
  }

  predictions <- as.data.frame(predictions)
  names(predictions) <- tolower(names(predictions))

  for (col in intersect(c("actual", "predicted"), names(predictions))) {
    values <- as.character(predictions[[col]])
    values[values == "0"] <- "Normal"
    values[values == "1"] <- "Fraud"

    predictions[[col]] <- factor(
      values,
      levels = c("Normal", "Fraud")
    )
  }

  predictions
}

  # Extract feature importance
  get_importance <- function(result) {

    if (is.null(result)) {
      return(NULL)
    }

    importance_data <- result$importance

    # Random Forest importance is available on the fitted model object.
    if (is.null(importance_data) &&
        !is.null(result$model) &&
        requireNamespace("randomForest", quietly = TRUE)) {
      importance_data <- tryCatch(
        randomForest::importance(result$model),
        error = function(e) NULL
      )
    }

    if (is.null(importance_data)) {
      return(NULL)
    }

    importance <- as.data.frame(importance_data)

    if (nrow(importance) == 0) {
      return(NULL)
    }

    if (!"Feature" %in% names(importance)) {
      importance$Feature <- rownames(importance)
    }

    rownames(importance) <- NULL

    importance
  }


  # Find a suitable numeric column
  find_numeric_column <- function(data, preferred = character()) {

    if (is.null(data) || nrow(data) == 0) {
      return(NULL)
    }

    available <- names(data)[
      vapply(data, is.numeric, logical(1))
    ]

    preferred_match <- preferred[
      preferred %in% available
    ]

    if (length(preferred_match) > 0) {
      return(preferred_match[1])
    }

    if (length(available) > 0) {
      return(available[1])
    }

    NULL
  }


  # Feature importance plot
  importance_plot <- function(result) {

    data <- get_importance(result)

    if (is.null(data)) {
      return(plotly_empty())
    }

    value_column <- find_numeric_column(
      data,
      c("MeanDecreaseAccuracy", "MeanDecreaseGini", "Importance")
    )

    if (is.null(value_column)) {
      return(plotly_empty())
    }

    data <- data[order(
      data[[value_column]],
      decreasing = TRUE
    ), , drop = FALSE]

    data <- head(data, 10)

    plot_ly(
      data,
      x = data[[value_column]],
      y = ~Feature,
      type = "bar",
      orientation = "h"
    ) %>%
      layout(
        xaxis = list(title = value_column),
        yaxis = list(title = ""),
        margin = list(l = 130)
      )
  }


  # General report plot. Prefer fraud counts when a report contains
  # both total and fraud transactions, and preserve numeric step values.
  report_plot <- function(data, title = "") {

    if (is.null(data) || nrow(data) == 0) {
      return(plotly_empty())
    }

    preferred_values <- c(
      "Fraud_Transactions", "Fraud_Count", "Count",
      "Fraud_Rate_Percent", "Percentage", "Total_Transactions"
    )
    numeric_column <- find_numeric_column(data, preferred_values)

    if (is.null(numeric_column)) {
      return(plotly_empty())
    }

    preferred_x <- c("Transaction_Type", "type", "Hour", "step")
    matching_x <- preferred_x[preferred_x %in% names(data)]
    x_column <- if (length(matching_x) > 0) {
      matching_x[1]
    } else {
      category_columns <- names(data)[
        vapply(
          data,
          function(x) is.character(x) || is.factor(x),
          logical(1)
        )
      ]
      if (length(category_columns) > 0) category_columns[1] else names(data)[1]
    }

    plot_ly(
      x = as.character(data[[x_column]]),
      y = data[[numeric_column]],
      type = "bar"
    ) %>%
      layout(
        title = title,
        xaxis = list(title = x_column),
        yaxis = list(title = numeric_column)
      )
  }


  # Build a comparison table
  build_comparison <- function() {

    # Prefer the latest six-model comparison report; retain the
    # original Random Forest report as a backward-compatible fallback.
    saved_comparison <- load_report("all_models_comparison.csv")
    if (is.null(saved_comparison)) {
      saved_comparison <- load_report("model_comparison.csv")
    }

    if (!is.null(saved_comparison)) {
      if (all(c("Dataset", "Algorithm") %in% names(saved_comparison))) {
        saved_comparison$Comparison_Label <- paste(
          saved_comparison$Dataset,
          saved_comparison$Algorithm,
          sep = " / "
        )
      }
      return(saved_comparison)
    }

    data.frame(
      Dataset = c("PaySim", "Credit Card"),
      Accuracy = c(
        get_metric(paysim_result, "accuracy"),
        get_metric(creditcard_result, "accuracy")
      ),
      Precision = c(
        get_metric(paysim_result, "precision"),
        get_metric(creditcard_result, "precision")
      ),
      Recall = c(
        get_metric(paysim_result, "recall"),
        get_metric(creditcard_result, "recall")
      ),
      F1 = c(
        get_metric(paysim_result, "f1"),
        get_metric(creditcard_result, "f1")
      )
    )
  }


  # ==========================================================
  # 3. Reports
  # ==========================================================

  # Dataset validation and Tableau preparation create these reports.
  # Keep PaySim-specific views separate from the combined dataset files.
  validation_report <- load_report("dataset_validation.csv")
  paysim_quality <- if (!is.null(validation_report) &&
                        "Dataset" %in% names(validation_report)) {
    validation_report[
      tolower(validation_report$Dataset) == "paysim",
      ,
      drop = FALSE
    ]
  } else {
    NULL
  }
  creditcard_quality <- if (!is.null(validation_report) &&
                            "Dataset" %in% names(validation_report)) {
    validation_report[
      tolower(validation_report$Dataset) == "creditcard",
      ,
      drop = FALSE
    ]
  } else {
    NULL
  }

  distribution_report <- load_report("reports/tableau/fraud_distribution.csv")
  paysim_distribution <- if (!is.null(distribution_report) &&
                             "Dataset" %in% names(distribution_report)) {
    distribution_report[
      distribution_report$Dataset == "PaySim",
      ,
      drop = FALSE
    ]
  } else {
    NULL
  }
  creditcard_distribution <- if (!is.null(distribution_report) &&
                                 "Dataset" %in% names(distribution_report)) {
    distribution_report[
      distribution_report$Dataset == "Credit Card",
      ,
      drop = FALSE
    ]
  } else {
    NULL
  }

  paysim_by_type <- load_report("reports/tableau/paysim_fraud_by_type.csv")
  paysim_by_step <- load_report("reports/tableau/paysim_fraud_by_step.csv")
  paysim_amounts <- load_report("reports/tableau/fraud_amounts.csv")
  creditcard_by_hour <- load_report("reports/tableau/creditcard_fraud_by_hour.csv")

  comparison_data <- build_comparison()


  # ==========================================================
  # 4. Overview Value Boxes
  # ==========================================================

  output$total_transactions <- renderValueBox({

    total <- NA_real_

    if (!is.null(paysim_quality) &&
        nrow(paysim_quality) > 0) {

      candidates <- c("Rows", "Total_Rows", "Total_Transactions")

      selected <- intersect(
        candidates,
        names(paysim_quality)
      )

      if (length(selected) > 0) {
        total <- as.numeric(paysim_quality[[selected[1]]][1])
      }
    }

    valueBox(
      if (is.na(total)) "Unavailable" else
        format(total, big.mark = ",", scientific = FALSE),
      "PaySim Transactions",
      icon = icon("exchange-alt"),
      color = "blue"
    )
  })


  output$fraud_transactions <- renderValueBox({

    predictions <- get_predictions(paysim_result, "paysim")

    fraud_count <- NA_real_

    if (!is.null(predictions) &&
        "actual" %in% names(predictions)) {

      fraud_count <- sum(
        as.character(predictions$actual) == "Fraud",
        na.rm = TRUE
      )
    }

    valueBox(
      if (is.na(fraud_count)) "Unavailable" else
        format(fraud_count, big.mark = ","),
      "Fraud in Test Predictions",
      icon = icon("exclamation-triangle"),
      color = "red"
    )
  })


  output$fraud_rate <- renderValueBox({

    rate <- NA_real_

    if (!is.null(paysim_distribution) &&
        "Percentage" %in% names(paysim_distribution)) {

      fraud_row <- which(
        grepl(
          "fraud",
          as.character(paysim_distribution[[1]]),
          ignore.case = TRUE
        )
      )

      if (length(fraud_row) > 0) {
        rate <- as.numeric(
          paysim_distribution$Percentage[fraud_row[1]]
        )
      }
    }

    valueBox(
      if (is.na(rate)) "Unavailable" else
        paste0(round(rate, 3), "%"),
      "Fraud Percentage",
      icon = icon("chart-pie"),
      color = "yellow"
    )
  })


  output$model_accuracy <- renderValueBox({

    accuracy <- get_metric(
      paysim_result,
      "accuracy"
    )

    valueBox(
      if (is.na(accuracy)) "Unavailable" else
        paste0(round(accuracy * 100, 2), "%"),
      "PaySim Model Accuracy",
      icon = icon("bullseye"),
      color = "green"
    )
  })


  # ==========================================================
  # 5. Overview Charts
  # ==========================================================

  output$overview_fraud_plot <- renderPlotly({

    report_plot(
      paysim_distribution,
      "Normal vs Fraud"
    )
  })


  output$overview_type_plot <- renderPlotly({

    report_plot(
      paysim_by_type,
      "Fraud by Transaction Type"
    )
  })


  output$overview_comparison_table <- renderDT({

    datatable(
      comparison_data,
      options = list(
        pageLength = 5,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  # ==========================================================
  # 6. PaySim Analysis
  # ==========================================================

  output$paysim_summary <- renderDT({

    data <- paysim_quality

    if (is.null(data)) {
      data <- empty_table(
        "PaySim quality report not found"
      )
    }

    datatable(
      data,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  output$paysim_distribution_plot <- renderPlotly({

    report_plot(
      paysim_distribution,
      "PaySim Fraud Distribution"
    )
  })


  output$paysim_type_plot <- renderPlotly({

    report_plot(
      paysim_by_type,
      "Fraud by Transaction Type"
    )
  })


  output$paysim_step_plot <- renderPlotly({

    report_plot(
      paysim_by_step,
      "Fraud Transactions by Step"
    )
  })


  output$paysim_importance_plot <- renderPlotly({

    importance_plot(paysim_result)
  })


  output$paysim_predictions_table <- renderDT({

    data <- get_predictions(paysim_result, "paysim")

    if (is.null(data)) {
      data <- empty_table(
        "PaySim predictions are unavailable"
      )
    }

    datatable(
      head(data, 1000),
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  # ==========================================================
  # 7. Credit Card Analysis
  # ==========================================================

  output$creditcard_summary <- renderDT({

    data <- creditcard_quality
    if (is.null(data) || nrow(data) == 0) {
      data <- empty_table("Credit Card dataset quality report is unavailable")
    }

    datatable(
      data,
      options = list(pageLength = 5, scrollX = TRUE),
      rownames = FALSE
    )
  })


  output$creditcard_distribution_plot <- renderPlotly({

    if (is.null(creditcard_distribution) ||
        !all(c("Transaction_Type", "Count") %in% names(creditcard_distribution))) {
      return(plotly_empty())
    }

    plot_ly(
      creditcard_distribution,
      x = ~Transaction_Type,
      y = ~Count,
      type = "bar",
      marker = list(color = c("#2E86AB", "#D9534F"))
    ) %>%
      layout(
        title = "Credit Card Normal vs Fraud (Full Dataset)",
        xaxis = list(title = ""),
        yaxis = list(title = "Number of Transactions")
      )
  })

  output$creditcard_hour_plot <- renderPlotly({

    if (is.null(creditcard_by_hour) ||
        !all(c("Hour", "Fraud_Transactions") %in% names(creditcard_by_hour))) {
      return(plotly_empty())
    }

    plot_ly(
      creditcard_by_hour,
      x = ~Hour,
      y = ~Fraud_Transactions,
      type = "bar",
      marker = list(color = "#D9534F")
    ) %>%
      layout(
        title = "Credit Card Fraud by Hour",
        xaxis = list(title = "Hour of Day", dtick = 1),
        yaxis = list(title = "Fraud Transactions")
      )
  })


  output$creditcard_importance_plot <- renderPlotly({

    importance_plot(creditcard_result)
  })


  output$creditcard_predictions_table <- renderDT({

    data <- get_predictions(creditcard_result, "creditcard")

    if (is.null(data)) {
      data <- empty_table(
        "Credit Card predictions are unavailable"
      )
    }

    datatable(
      head(data, 1000),
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  # ==========================================================
  # 8. Model Comparison
  # ==========================================================

  output$comparison_metrics_table <- renderDT({

    datatable(
      comparison_data,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  output$comparison_plot <- renderPlotly({

    data <- comparison_data

    if (is.null(data) || nrow(data) == 0) {
      return(plotly_empty())
    }

    metric_names <- intersect(
      c(
        "Accuracy",
        "Precision",
        "Recall",
        "F1",
        "Specificity",
        "AUC"
      ),
      names(data)
    )

    if (length(metric_names) == 0) {
      return(plotly_empty())
    }

    dataset_column <- if ("Comparison_Label" %in% names(data)) {
      "Comparison_Label"
    } else {
      names(data)[1]
    }

    plot <- plot_ly()

    for (metric in metric_names) {

      plot <- add_bars(
        plot,
        x = as.character(data[[dataset_column]]),
        y = as.numeric(data[[metric]]),
        name = metric
      )
    }

    plot %>%
      layout(
        barmode = "group",
        title = "Model Performance Metrics",
        xaxis = list(title = "Dataset / Algorithm"),
        yaxis = list(
          title = "Metric Value",
          rangemode = "tozero"
        )
      )
  })


  # ==========================================================
  # 9. Reports Page
  # ==========================================================

  available_reports <- reactive({

    if (!dir.exists(reports_dir)) {
      return(character(0))
    }

    list.files(
      reports_dir,
      pattern = "\\.csv$",
      recursive = TRUE,
      full.names = FALSE
    )
  })


  observe({

    files <- available_reports()

    updateSelectInput(
      session,
      "report_file",
      choices = files
    )
  })


  output$reports_table <- renderDT({

    files <- available_reports()

    if (length(files) == 0) {

      return(
        datatable(
          empty_table("No reports found"),
          options = list(dom = "t")
        )
      )
    }

    report_info <- data.frame(
      Report = files,
      Type = "CSV",
      Status = "Available"
    )

    datatable(
      report_info,
      options = list(
        pageLength = 10,
        scrollX = TRUE
      ),
      rownames = FALSE
    )
  })


  output$download_report <- downloadHandler(

    filename = function() {
      req(input$report_file)
      basename(input$report_file)
    },

    content = function(file) {

      req(input$report_file)
      selected_report <- as.character(input$report_file)

      validate(
        need(
          length(selected_report) == 1L &&
            !is.na(selected_report) &&
            selected_report %in% available_reports(),
          "Selected report is not available."
        )
      )

      source_file <- file.path(reports_dir, selected_report)

      validate(
        need(
          file.exists(source_file),
          "Selected report does not exist."
        )
      )

      copied <- file.copy(
        source_file,
        file,
        overwrite = TRUE
      )

      validate(
        need(copied, "The selected report could not be copied.")
      )
    }
  )


  # ==========================================================
  # 10. Transactions and Settings
  # ==========================================================

  # Show only saved predictions; this page does not claim to score
  # newly entered transactions or retrain models.
  output$transactions_table <- renderDT({

    dataset <- input$transactions_dataset
    result <- if (identical(dataset, "creditcard")) {
      creditcard_result
    } else {
      paysim_result
    }

    predictions <- get_predictions(result, dataset)

    if (is.null(predictions)) {
      predictions <- empty_table(
        paste(dataset, "saved predictions are unavailable")
      )
    } else if ("fraud_probability" %in% names(predictions)) {
      # Reapply the user-selected threshold to stored probabilities.
      threshold <- settings_state()$threshold
      predictions$predicted <- ifelse(
        predictions$fraud_probability >= threshold,
        "Fraud",
        "Normal"
      )
    }

    limit <- tryCatch(
      as.integer(settings_state()$results_limit),
      error = function(e) 1000L
    )

    datatable(
      head(predictions, max(1L, limit)),
      options = list(pageLength = 10, scrollX = TRUE),
      rownames = FALSE
    )
  })

  settings_state <- reactiveVal(
    tryCatch(
      load_fraudshield_settings(),
      error = function(e) get_fraudshield_settings()
    )
  )

  observe({
    current <- settings_state()
    updateSelectInput(session, "setting_model_type",
      selected = current$model_type)
    updateSliderInput(session, "setting_threshold",
      value = current$threshold)
    updateSelectInput(session, "setting_dataset",
      selected = current$dataset)
    updateSelectInput(session, "transactions_dataset",
      selected = current$dataset)
    updateNumericInput(session, "setting_results_limit",
      value = current$results_limit)
  })

  settings_status <- reactiveVal(
    "Settings are loaded. Save to apply changes for this project."
  )

  output$settings_status <- renderText({
    settings_status()
  })

  observeEvent(input$save_settings, {
    current <- settings_state()
    updates <- list(
      model_type = input$setting_model_type,
      threshold = input$setting_threshold,
      dataset = input$setting_dataset,
      results_limit = as.integer(input$setting_results_limit)
    )

    tryCatch({
      updated <- update_fraudshield_settings(current, updates)
      save_fraudshield_settings(updated)
      settings_state(updated)
      settings_status(paste(
        "Settings saved successfully at",
        normalizePath(
          "config/settings.rds",
          winslash = "/",
          mustWork = FALSE
        )
      ))
    }, error = function(e) {
      settings_status(paste(
        "Could not save settings:",
        conditionMessage(e)
      ))
    })
  })


  # ==========================================================
  # 11. End Server
  # ==========================================================

}

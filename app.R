library(shiny)
source("R/models.R", local = TRUE)
source("R/report.R", local = TRUE)
study <- evaluate()
ui <- fluidPage(
  tags$head(tags$style(HTML("
    body{background:#f1f6f7;color:#17334a;font:16px/1.5 system-ui,sans-serif}
    .container-fluid{max-width:1150px;padding:24px}
    .panelbox,header{padding:22px;margin-bottom:18px;border-radius:16px;background:white}
    header{background:#16334a;color:white}header small{color:#8ee6d4;letter-spacing:2px}
    h1{font-size:clamp(24px,4vw,36px);margin:9px 0;font-weight:700}
    h2{font-size:19px;font-weight:650;margin:0 0 12px}
    .btn{background:#00766d;color:white;border:0;padding:10px 18px}
    .btn:hover{background:#15554e;color:white}.scroll{overflow:auto}.shiny-plot-output{overflow:hidden}.shiny-plot-output img{max-width:100%}
    .form-group{width:100%!important}th{color:#00766d}table{font-size:15px}
    @media(max-width:600px){.row{margin:0 -12px}.container-fluid,.panelbox{padding:12px}}
  "))),
  tags$header(tags$small("UCI   /   COIMBRA     +     R"),
    h1("Breast cancer classification"),
    "116 records  ·  52 controls  ·  64 cases  ·  five held-out folds"),
  fluidRow(
    column(4, div(class = "panelbox", h2("Explore a decision rule"),
      selectInput("model","Confusion matrix", colnames(study$scores), selected = "SVM"),
      sliderInput("cut","Positive if score reaches", min = .05, max = .95, value = .5, step = .05),
      textOutput("summary"), br(), downloadButton("pdf","PDF report"), " ",
      downloadButton("csv","CSV"))),
    column(8, div(class = "panelbox",h2("Out-of-fold performance"),
      div(class = "scroll",tableOutput("scores")),
      "Positive = case (2). AUC uses all thresholds. NA means no positive predictions."))),
  fluidRow(column(6,div(class = "panelbox",plotOutput("roc",height = "330px"))),
           column(6,div(class = "panelbox",plotOutput("matrix",height = "330px")))),
  div(class = "panelbox",plotOutput("importance",height = "310px"),
      "Mean across five training folds. Importance reflects predictive associations only."),
  tags$footer("For teaching only. These scores are not validated clinical risks. ",
              a("UCI dataset · CC BY 4.0",href = "https://doi.org/10.24432/C52P59"))
)
server <- function(input, output, session) {
  tab <- reactive(metrics(study, req(input$cut)))
  output$scores <- renderTable(tab(), digits = 3, striped = TRUE)
  output$summary <- renderText({
    m <- confusion(study$y,study$scores[,req(input$model)],req(input$cut))
    sprintf("%d of 64 cases detected. %d of 52 controls flagged.",m[2,2],m[1,2])
  })
  output$roc <- renderPlot(plot_roc(study))
  output$matrix <- renderPlot(plot_matrix(study, req(input$model), req(input$cut)))
  output$importance <- renderPlot(plot_importance(study))
  output$pdf <- downloadHandler("coimbra.pdf", function(file) report(study,file,input$cut,input$model))
  output$csv <- downloadHandler("metrics.csv", function(file) {
    write.csv(data.frame(Threshold = input$cut,tab()),file,row.names = FALSE)
  })
}
shinyApp(ui, server)

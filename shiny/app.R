# Transbronchial biopsy cluster and clinical outcomes (LANDSCAPE)
# Assigns one biopsy to one of the 6 clusters (Figure 2) from 7 lesions.
# Needs cluster_lookup.csv and cluster_profiles.csv in the same folder.
# Deploy: rsconnect::deployApp(appDir = ".", appName = "LANDSCAPE_TBB_cluster")

library(shiny)

lut  <- read.csv("cluster_lookup.csv")
prof <- read.csv("cluster_profiles.csv")

lesions <- c(cap = "Capillary lesion (mononuclear cells and/or neutrophils)",
             hyp = "Pneumocyte hyperplasia",
             neu = "Neutrophils in alveoli",
             fib = "Fibrin in alveoli",
             op  = "Organizing pneumonia",
             B   = "B grade",
             A   = "A grade")
choices <- list(c(Absent = 0, Present = 1))[rep(1, 5)]
choices <- c(choices, list(c(B0 = 0, "B1 or higher, or not specified" = 1), c(A0 = 0, "A1 or higher" = 1)))
names(choices) <- names(lesions)

cl_names <- c("No lesion", "Cellular rejection", "Organizing pneumonia",
              "Bronchiolitis", "Capillary lesions", "Alveolar lesions")

hr <- data.frame(
  cluster = 1:6,
  g_hr = c(1, 1.24, 1.72, 1.23, 3.26, 2.04), g_lo = c(NA, .72, 1.08, .64, 1.91, 1.16),
  g_hi = c(NA, 2.15, 2.75, 2.33, 5.55, 3.61), g_p = c("", ".445", ".024", ".536", "<.001", ".014"),
  d_hr = c(1, 1.02, 1.24, 1.09, 3.61, 1.32), d_lo = c(NA, .55, .71, .55, 2.11, .67),
  d_hi = c(NA, 1.89, 2.15, 2.14, 6.17, 2.59), d_p = c("", ".955", ".444", ".808", "<.001", ".422"))

forest <- function(est, lo, hi, p, k, title) {
  par(mar = c(4, 14, 2, 1), cex = .8)
  y <- 6:1
  col <- ifelse(1:6 == k, "#e8401a", "navy")
  plot(est, y, xlim = c(0, 7), ylim = c(.5, 6.5), pch = 15, cex = 2, col = col,
       yaxt = "n", xlab = "Hazard ratio", ylab = "", main = title)
  segments(lo, y, hi, y, col = col, lwd = 2)
  abline(v = 1, lty = 2)
  lab <- ifelse(is.na(lo), "Cluster 1  Reference",
                sprintf("Cluster %d  %.2f (%.2f-%.2f)  p %s", 1:6, est, lo, hi, p))
  axis(2, at = y, labels = lab, las = 1, tick = FALSE, font = ifelse(1:6 == k, 2, 1))
}

ui <- fluidPage(
  titlePanel("Transbronchial biopsy cluster and clinical outcomes"),
  div(style = "border:2px solid #e8401a;border-radius:8px;padding:10px 14px;margin-bottom:15px",
      "Warning: the histological clusters presented here were derived from a single-center cohort and have not yet been externally validated. Cluster assignment and associated prognostic estimates are not currently generalizable beyond this cohort. Results are provided for informational and educational purposes only, and should not be used to guide clinical decisions at other institutions."),
  fluidRow(lapply(names(lesions)[1:4], function(k)
    column(3, radioButtons(k, lesions[[k]], choices[[k]], selected = 0, inline = TRUE)))),
  fluidRow(lapply(names(lesions)[5:7], function(k)
    column(3, radioButtons(k, lesions[[k]], choices[[k]], selected = 0, inline = TRUE)))),
  div(style = "border:2px solid #e8401a;border-radius:10px;padding:10px 16px;margin:10px 0",
      h3(textOutput("cluster")), p(textOutput("basis"))),
  fluidRow(column(4, plotOutput("fg", height = 320)),
           column(4, plotOutput("fd", height = 320)),
           column(4, plotOutput("profile", height = 320))),
  p(em("Derivation cohort: 4,820 transbronchial biopsies, Hôpital Foch. ",
       "Hazard ratios from time-dependent Cox models, cluster 1 as reference."))
)

server <- function(input, output) {
  hit <- reactive({
    x <- sapply(names(lesions), function(k) as.integer(input[[k]]))
    lut[apply(lut[, names(lesions)], 1, function(r) all(r == x)), ]
  })
  output$cluster <- renderText({
    k <- hit()$cluster
    sprintf("This biopsy belongs to cluster %d: %s", k, cl_names[k])
  })
  output$basis <- renderText({
    h <- hit()
    if (h$n_cohort > 0)
      sprintf("%d biopsies of the cohort share this exact lesion combination. All belong to cluster %d.",
              h$n_cohort, h$cluster)
    else
      sprintf("This combination was never seen in the cohort. Cluster %d is the closest by profile. Interpret with caution.",
              h$cluster)
  })
  output$fg <- renderPlot(with(hr, forest(g_hr, g_lo, g_hi, g_p, hit()$cluster, "Graft loss")))
  output$fd <- renderPlot(with(hr, forest(d_hr, d_lo, d_hi, d_p, hit()$cluster, "Death")))
  output$profile <- renderPlot({
    k <- hit()$cluster
    v <- unlist(prof[k, names(lesions)])
    par(mar = c(4, 15, 3, 1), cex = .8)
    barplot(rev(v), names.arg = rev(lesions), horiz = TRUE, las = 1, xlim = c(0, 100),
            col = "#e8401a", border = NA, xlab = "% of biopsies in the cluster",
            main = sprintf("Lesion profile of cluster %d (n = %d)", k, prof$n[k]))
  })
}

shinyApp(ui, server)

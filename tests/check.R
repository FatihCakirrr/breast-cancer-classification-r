source("R/models.R")
source("R/report.R")
d <- read_coimbra()
stopifnot(nrow(d) == 116, sum(d$Classification == "2") == 64, !anyNA(d))
y <- factor(c(1,1,2,2,2))
r <- list(y = y, scores = cbind(example = c(.2,.7,.6,.8,.1)))
m <- metrics(r)
stopifnot(m$Sensitivity == 2/3, m$Specificity == .5, m$Accuracy == .6,
          is.na(metrics(r, .95)$Precision), roc_curve(y, rep(0,5))$auc == .5,
          roc_curve(y, as.numeric(y))$auc == 1, roc_curve(y,-as.numeric(y))$auc == 0)
test <- d[1:2,features]
test$Age <- c(NA,1e6)
a <- prepare(d[-(1:2),], test)
stopifnot(abs(mean(a$x[,"Age"])) < 1e-10,
          isTRUE(all.equal(unname(a$z[1,"Age"]),
                  (median(d$Age[-(1:2)])-mean(d$Age[-(1:2)]))/sd(d$Age[-(1:2)]))))
run <- evaluate(d)
stopifnot(identical(run, evaluate(d)), all(table(run$fold,run$y) >= 10),
          identical(dim(run$scores),c(116L,5L)), all(is.finite(as.matrix(metrics(run)[,-1]))))
for (i in 1:5) {
  s <- run$scores[,i]
  diff <- outer(s[run$y == "2"],s[run$y == "1"],"-")
  stopifnot(abs(roc_curve(run$y,s)$auc - mean((diff > 0) + .5*(diff == 0))) < 1e-10)
}
path <- tempfile(fileext = ".pdf")
report(run,path)
stopifnot(file.size(path) > 2000)
unlink(path)
source("app.R")
shiny::testServer(server, {
  session$setInputs(cut = .5, model = "SVM")
  first <- tab()
  stopifnot(grepl("cases",output$summary), grepl("SVM",output$scores))
  session$setInputs(cut = .9, model = "Forest")
  stopifnot(all(tab()$Sensitivity <= first$Sensitivity), identical(tab()$AUC, first$AUC))
})
message("All checks passed")

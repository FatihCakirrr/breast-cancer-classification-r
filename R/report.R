ink <- "#17334A"
teal <- "#007D75"
palette5 <- c("#77559C", teal, "#C05221", "#99700A", "#245CD1")
plot_roc <- function(run) {
  par(mar = c(4,4,3,1), fg = ink, col.axis = ink, col.lab = ink, col.main = ink)
  plot(0:1, 0:1, type = "n", main = "ROC  /  held-out folds",
       xlab = "False positive rate", ylab = "True positive rate")
  grid(col = "#E1E9ED")
  abline(0, 1, col = "grey65", lty = 2)
  for (i in seq_len(ncol(run$scores))) {
    r <- roc_curve(run$y, run$scores[,i])
    lines(r$x, r$y, col = palette5[i], lwd = 2, lty = i)
  }
  legend("bottomright", colnames(run$scores), col = palette5, lwd = 2,
         lty = 1:5, bty = "n", cex = .85)
}

plot_matrix <- function(run, model, threshold) {
  m <- confusion(run$y, run$scores[,model], threshold)
  par(mar = c(4,5,3,1), col.main = ink, col.lab = ink)
  plot.new()
  plot.window(c(0,2), c(0,2), xaxs = "i", yaxs = "i")
  title(main = paste(model, "/", threshold), xlab = "Predicted", ylab = "Observed")
  axis(1, c(.5,1.5), c("Control","Case"), tick = FALSE)
  axis(2, c(.5,1.5), c("Case","Control"), las = 1, tick = FALSE)
  for (i in 1:2) for (j in 1:2) {
    rect(j-1,2-i,j,3-i,col = if (i == j) teal else "#FAE4D7", border = "white", lwd = 4)
    text(j-.5,2.5-i,m[i,j],cex = 1.7,font = 2,col = if (i == j) "white" else ink)
  }
}

plot_importance <- function(run) {
  par(mar = c(4,8,3,1))
  barplot(sort(run$importance), horiz = TRUE, las = 1, col = teal, border = NA,
          xlab = "Mean decrease in OOB accuracy", main = "Forest permutation importance")
}

report <- function(run, path, threshold = .5, model = "SVM") {
  pdf(path, width = 10, height = 8, title = "Coimbra | Classification report")
  on.exit(dev.off())
  layout(matrix(c(1,1,2,3), 2, byrow = TRUE), heights = c(.9,1))
  par(mar = rep(0,4))
  plot.new()
  label <- function(x,y,s,...) text(x,y,s,adj = 0,col = ink,...)
  label(.02,.91,"Coimbra   /   Model comparison",cex = 1.65,font = 2)
  label(.02,.79,sprintf("Stratified 5-fold CV     |     n = %d     |     positive = 2     |     threshold = %.2f     |     seed = %d",
                         length(run$y),threshold,run$seed))
  tab <- metrics(run, threshold)
  x <- seq(.02,.88,length.out = ncol(tab))
  rect(.01,.59,1,.7,col = ink,border = NA)
  text(x,.645,names(tab),col = "white",adj = 0,font = 2)
  for (i in 1:5) {
    y <- .64 - i*.09
    if (i %% 2) rect(.01,y-.045,1,y+.045,col = "#E6F3F0",border = NA)
    label(x,y,c(tab$Model[i],sprintf("%.3f",as.numeric(tab[i,-1]))))
  }
  label(.02,.065,"Educational use only. Internal validation on a small sample. Scores are not clinical risks.",font = 2,cex = .9)
  label(.02,-.005,"Patricio et al. (2018) / UCI Breast Cancer Coimbra / doi.org/10.24432/C52P59 / CC BY 4.0",cex = .85)
  plot_roc(run)
  plot_matrix(run, model, threshold)
}

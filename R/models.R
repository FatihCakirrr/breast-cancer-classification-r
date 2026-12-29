features <- c("Age","BMI","Glucose","Insulin","HOMA","Leptin",
              "Adiponectin","Resistin","MCP.1")
read_coimbra <- function(path = "dataR2.csv") {
  d <- read.csv(path)
  stopifnot(setequal(names(d), c(features, "Classification")),
            ncol(d) == 10, all(vapply(d, is.numeric, logical(1))),
            all(d$Classification %in% 1:2), !any(is.infinite(as.matrix(d))))
  d$Classification <- factor(d$Classification, levels = 1:2)
  stopifnot(min(table(d$Classification)) >= 5)
  d
}

prepare <- function(train, test) {
  for (name in features) {
    med <- median(train[[name]], na.rm = TRUE)
    if (!is.finite(med)) stop("No training values for ", name)
    train[[name]][is.na(train[[name]])] <- med
    test[[name]][is.na(test[[name]])] <- med
  }
  x <- scale(train[features])
  if (any(!is.finite(x))) stop("Constant training feature")
  z <- scale(test[features], center = attr(x, "scaled:center"),
             scale = attr(x, "scaled:scale"))
  list(x = x, z = z, y = train$Classification)
}

score_models <- function(train, test) {
  a <- prepare(train, test)
  x <- a$x
  z <- a$z
  y <- a$y
  tree <- rpart::rpart(y ~ ., data = data.frame(y, x), method = "class",
                       control = rpart::rpart.control(xval = 0))
  forest <- randomForest::randomForest(x, y, ntree = 500, mtry = 4, importance = TRUE)
  nb <- e1071::naiveBayes(x, y)
  svm <- e1071::svm(x, y, kernel = "radial", cost = 1, scale = FALSE, probability = TRUE)
  votes <- class::knn(x, z, y, k = 5, prob = TRUE)
  fraction <- attr(votes, "prob")
  scores <- cbind(
    CART = predict(tree, as.data.frame(z), type = "prob")[,"2"],
    Forest = predict(forest, z, type = "prob")[,"2"],
    KNN = ifelse(votes == "2", fraction, 1 - fraction),
    Bayes = predict(nb, z, type = "raw")[,"2"],
    SVM = attr(predict(svm, z, probability = TRUE), "probabilities")[,"2"]
  )
  stopifnot(all(is.finite(scores)), all(scores >= 0 & scores <= 1))
  list(scores = scores, importance = randomForest::importance(forest, type = 1, scale = FALSE)[,1])
}

evaluate <- function(d = read_coimbra(), seed = 123) {
  set.seed(seed)
  y <- d$Classification
  fold <- integer(nrow(d))
  for (group in levels(y)) {
    ids <- which(y == group)
    fold[ids] <- sample(rep(1:5, length.out = length(ids)))
  }
  fits <- lapply(1:5, function(i) score_models(d[fold != i,], d[fold == i, features]))
  ids <- unlist(lapply(1:5, function(i) which(fold == i)))
  scores <- do.call(rbind, lapply(fits, "[[", "scores"))[order(ids),,drop = FALSE]
  list(y = y, scores = scores, fold = fold, seed = seed,
       importance = rowMeans(sapply(fits, "[[", "importance")))
}

roc_curve <- function(y, s) {
  o <- order(s, decreasing = TRUE)
  pos <- y[o] == "2"
  ends <- !duplicated(s[o], fromLast = TRUE)
  x <- c(0, cumsum(!pos)[ends] / sum(!pos))
  z <- c(0, cumsum(pos)[ends] / sum(pos))
  list(x = x, y = z, auc = sum(diff(x) * (head(z,-1) + tail(z,-1)) / 2))
}

confusion <- function(y, s, threshold) {
  table(Observed = factor(y, 1:2), Predicted = factor(1 + (s >= threshold), 1:2))
}

metrics <- function(run, threshold = 0.5) {
  stopifnot(length(threshold) == 1, threshold >= 0, threshold <= 1)
  out <- t(apply(run$scores, 2, function(s) {
    m <- confusion(run$y, s, threshold)
    tp <- m[2,2]
    c(Accuracy = sum(diag(m))/sum(m), Sensitivity = tp/sum(m[2,]),
      Specificity = m[1,1]/sum(m[1,]),
      Precision = if (sum(m[,2])) tp/sum(m[,2]) else NA_real_,
      F1 = 2*tp/(sum(m[2,]) + sum(m[,2])), AUC = roc_curve(run$y, s)$auc)
  }))
  data.frame(Model = rownames(out), out, row.names = NULL)
}

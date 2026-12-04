library(leaps)

train <- read.csv("data/processed 2/train_data.csv", fileEncoding = "latin1")
test <- read.csv("data/processed 2/test_data.csv", fileEncoding = "latin1")
predictors <- c("company_names", "fuel_types", "capacity_unit",
                "horse_power", "total_speed", "performance",
                "seats", "torque", "capacity_value")

train <- train[, c("cars_prices", predictors)]
test <- test[, c("cars_prices", predictors)]
categorical <- c("company_names", "fuel_types", "capacity_unit")
for (col in categorical) {
  counts <- table(train[[col]])
  common <- names(counts[counts >= 10])
  if (length(common) < 2) {
    common <- names(counts)
  }
  train[[col]][!train[[col]] %in% common] <- "Other"
  test[[col]][!test[[col]] %in% common] <- "Other"

  levelsTrain <- unique(c(train[[col]], "Other"))
  train[[col]] <- factor(train[[col]], levels = levelsTrain)
  test[[col]] <- factor(test[[col]], levels = levelsTrain)
}
xTrain <- model.matrix(cars_prices ~ ., data = train)[, -1, drop = FALSE]
xTest <- model.matrix(cars_prices ~ ., data = test)[, -1, drop = FALSE]
keep <- apply(xTrain, 2, sd) > 0
xTrain <- xTrain[, keep, drop = FALSE]
xTest <- xTest[, keep, drop = FALSE]
yTrain <- train$cars_prices
yTest <- test$cars_prices
stopifnot(
  identical(colnames(xTrain), colnames(xTest)),
  !anyNA(xTrain), !anyNA(xTest),
  !anyNA(yTrain), !anyNA(yTest)
)
set.seed(445)
foldID <- sample(rep(1:10, length.out = nrow(train)))
sizes <- seq_len(ncol(xTrain))
cvErrors <- matrix(NA_real_, nrow = nrow(train), ncol = length(sizes))
predict_subset <- function(fit, size, x) {
  b <- coef(fit, id = size)
  columns <- names(b)[-1]
  as.numeric(b[1] + x[, columns, drop = FALSE] %*% b[-1])
}
for (fold in 1:10) {
  validation <- foldID == fold
  fit <- regsubsets(
    x = xTrain[!validation, , drop = FALSE],
    y = yTrain[!validation],
    nvmax = length(sizes),
    method = "forward"
  )
  for (size in sizes) {
    pred <- predict_subset(fit, size, xTrain[validation, , drop = FALSE])
    cvErrors[validation, size] <- (yTrain[validation] - pred)^2
  }
}
cvMSE <- colMeans(cvErrors)
bestSize <- which.min(cvMSE)
finalFit <- regsubsets(
  x = xTrain,
  y = yTrain,
  nvmax = length(sizes),
  method = "forward"
)
testPred <- predict_subset(finalFit, bestSize, xTest)
testMSE <- mean((yTest - testPred)^2)
print(data.frame(
  model = "Forward stepwise",
  size = bestSize,
  cvRMSE = sqrt(cvMSE[bestSize]),
  testMSE = testMSE,
  testRMSE = sqrt(testMSE)
))
print(coef(finalFit, id = bestSize))
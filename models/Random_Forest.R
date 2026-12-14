# DSCI 445 Vehicle Price Prediction
# Random Forest Regression
# Added following presentation feedback

library(randomForest)

set.seed(445)

# --------------------------------
# Load Data
# --------------------------------

train_path <- "data/processed 2/train_data.csv"
test_path <- "data/processed 2/test_data.csv"

train <- read.csv(train_path, fileEncoding = "latin1")
test <- read.csv(test_path, fileEncoding = "latin1")

# Use the same nine predictors as the other models

predictors <- c(
  "company_names",
  "fuel_types",
  "capacity_unit",
  "horse_power",
  "total_speed",
  "performance",
  "seats",
  "torque",
  "capacity_value"
)

train <- train[, c("cars_prices", predictors)]
test <- test[, c("cars_prices", predictors)]

# --------------------------------
# Categorical Preprocessing
# --------------------------------

categorical <- c(
  "company_names",
  "fuel_types",
  "capacity_unit"
)

for (col in categorical) {

  counts <- table(train[[col]])

  common <- names(counts[counts >= 10])

  if (length(common) < 2) {
    common <- names(counts)
  }

  train[[col]][!train[[col]] %in% common] <- "Other"
  test[[col]][!test[[col]] %in% common] <- "Other"

  levelsTrain <- unique(c(train[[col]], "Other"))

  train[[col]] <- factor(
    train[[col]],
    levels = levelsTrain
  )

  test[[col]] <- factor(
    test[[col]],
    levels = levelsTrain
  )
}

# --------------------------------
# Create Numeric Predictor Matrices
# --------------------------------

xTrain <- model.matrix(
  cars_prices ~ .,
  data = train
)[, -1, drop = FALSE]

xTest <- model.matrix(
  cars_prices ~ .,
  data = test
)[, -1, drop = FALSE]

keep <- apply(xTrain, 2, sd) > 0

xTrain <- xTrain[, keep, drop = FALSE]
xTest <- xTest[, keep, drop = FALSE]

yTrain <- train$cars_prices
yTest <- test$cars_prices

stopifnot(
  identical(colnames(xTrain), colnames(xTest)),
  !anyNA(xTrain),
  !anyNA(xTest),
  !anyNA(yTrain),
  !anyNA(yTest)
)

# --------------------------------
# 10-Fold Cross-Validation
# --------------------------------

set.seed(445)

foldID <- sample(
  rep(1:10, length.out = nrow(xTrain))
)

# Try different numbers of predictors per split

mtryValues <- unique(c(
  3,
  floor(sqrt(ncol(xTrain))),
  9
))

mtryValues <- mtryValues[
  mtryValues >= 1 &
  mtryValues <= ncol(xTrain)
]

cvRMSE <- numeric(length(mtryValues))

for (j in seq_along(mtryValues)) {

  foldMSE <- numeric(10)

  for (k in 1:10) {

    trainFold <- foldID != k
    validFold <- foldID == k

    rfCV <- randomForest(
      x = xTrain[trainFold, , drop = FALSE],
      y = yTrain[trainFold],
      mtry = mtryValues[j],
      ntree = 200
    )

    predictions <- predict(
      rfCV,
      newdata = xTrain[validFold, , drop = FALSE]
    )

    foldMSE[k] <- mean(
      (yTrain[validFold] - predictions)^2
    )
  }

  cvRMSE[j] <- sqrt(mean(foldMSE))
}

bestMtry <- mtryValues[which.min(cvRMSE)]

# --------------------------------
# Final Random Forest
# --------------------------------

set.seed(445)

rfFit <- randomForest(
  x = xTrain,
  y = yTrain,
  mtry = bestMtry,
  ntree = 500,
  importance = TRUE
)

rfPred <- predict(
  rfFit,
  newdata = xTest
)

testMSE <- mean((yTest - rfPred)^2)

testRMSE <- sqrt(testMSE)

# --------------------------------
# Results
# --------------------------------

cat("\n========================\n")
cat("RANDOM FOREST RESULTS\n")
cat("========================\n")

cat("\nBest mtry:\n")
print(bestMtry)

cat("\nCV RMSE:\n")
print(min(cvRMSE))

cat("\nTest MSE:\n")
print(testMSE)

cat("\nTest RMSE:\n")
print(testRMSE)

cat("\nVariable Importance:\n")
print(importance(rfFit))

# --------------------------------
# Variable Importance Plot
# --------------------------------

varImpPlot(
  rfFit,
  main = "Random Forest Variable Importance"
)
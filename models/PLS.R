# DSCI 445 - Cars Project
# PLS Model
# Written By Joey Huggins

# DIRECTIONS TO RUN THIS CODE
# This project uses an RStudio Project file (aka project-9.Rproj).
# to keep file paths consistent and compatible across computers.
# If you run into a file loading error follow these steps below:
#  1. Close your current RStudio session.
#  2. Open the "project-9.Rproj" file in the root Project-9 folder.
#  3. Run this script again.

library(pls)
set.seed(445)

# Data Prep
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

# Creates numeric predictor matrices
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

trainData <- data.frame(price = yTrain, xTrain)
testData <- data.frame(xTest)

# PLS
maxComp <- min(ncol(xTrain), nrow(xTrain) - 1)
plsModel <- plsr(price ~ ., data = trainData, scale = TRUE,
                 ncomp= maxComp, validation = "CV", segments = 10)

# Cross validation MSE for each component count
plsCV <- as.numeric(MSEP(plsModel, estimate = "CV")$val)[-1]

bestComp <- which.min(plsCV)

plsPred <- as.numeric(predict(plsModel, newdata = testData, ncomp = bestComp))

# Evaluation
cvRMSE <- sqrt(plsCV[bestComp])
testMSE <- mean((yTest - plsPred)^2)
testRMSE <- sqrt(testMSE)

cat("\n========================\n")
cat("PLS RESULTS\n")
cat("========================\n")

cat("\nBest Components:\n")
print(bestComp)

cat("\nCV RMSE:\n")
print(cvRMSE)

cat("\nTest MSE:\n")
print(testMSE)

cat("\nTest RMSE:\n")
print(testRMSE)

if (bestComp == maxComp) {
  cat("Note: PLS selected all available componets.\n")
}

validationplot(plsModel, val.type = "RMSEP")
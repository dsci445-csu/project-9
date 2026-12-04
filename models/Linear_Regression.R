library(caret)

set.seed(445)

train <- read.csv("data/processed 2/train_data.csv")
test <- read.csv("data/processed 2/test_data.csv")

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

categorical <- c(
  "company_names",
  "fuel_types",
  "capacity_unit"
)

for (col in categorical) {

  counts <- table(train[[col]])

  common <- names(counts[counts >= 10])

  if(length(common) < 2) {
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

# Linear Regression

lm_fit <- lm(
  cars_prices ~ .,
  data = train
)

# 10-fold CV

set.seed(445)

foldID <- sample(rep(1:10, length.out = nrow(train)))

index <- lapply(1:10, function(i) {
  which(foldID != i)
})

ctrl <- trainControl(
  method = "cv",
  number = 10,
  index = index
)

cv_fit <- train(
  cars_prices ~ .,
  data = train,
  method = "lm",
  trControl = ctrl
)

# Test Predictions

pred <- predict(
  lm_fit,
  newdata = test
)

testMSE <- mean(
  (test$cars_prices - pred)^2
)

testRMSE <- sqrt(testMSE)

cat("\nCV RMSE:\n")
print(cv_fit$results$RMSE)

cat("\nCV R2:\n")
print(cv_fit$results$Rsquared)

cat("\nTEST RMSE:\n")
print(testRMSE)

cat("\nCOEFFICIENTS:\n")
print(summary(lm_fit)$coefficients)
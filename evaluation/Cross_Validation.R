# This R script will utilize 10-fold cross validation using the two datasets:
# "cars_training" and "cars_testing".
# It will give us the test mean squared error (MSE)
# This needs to be applied to all 8 models that are created.
# Whichever has the lowest MSE is our strongest model. sorta.

# THis is "Model Assessment" and "Model Comparison" in the Google Doc

# This tests the success of all of our models.

# DSCI 445 - Model Evaluation and Comparison
# This script runs all eight model scripts, collects their
# cross-validation and test-set results, and creates a comparison table.

#
# DSCI 445 - Model Evaluation and Comparison
#
# Runs all eight model scripts and compares their performance.
# Cross-validation RMSE is reported as a model-selection metric.
# Test RMSE is the primary metric for comparing final model performance.
#
# All models are evaluated on the same held-out test dataset.

# Make sure the working directory is the project root.
if (!file.exists("project-9.Rproj")) {
  stop("Please open the project-9.Rproj file and run this script from the project root.")
}

# Confirm that the final data files are available.
if (!file.exists("data/processed 2/train_data.csv") ||
    !file.exists("data/processed 2/test_data.csv")) {
  stop("The final training and testing CSV files could not be found in data/processed 2/.")
}

# List of model scripts.
model_files <- c(
  "Linear Regression" = "models/Linear_Regression.R",
  "Best Subset" = "models/Best_Subset.R",
  "Forward Stepwise" = "models/Forward_Stepwise.R",
  "Backward Stepwise" = "models/Backward_Stepwise.R",
  "Ridge Regression" = "models/Ridge.R",
  "Lasso Regression" = "models/Lasso.R",
  "Principal Components Regression" = "models/PCR.R",
  "Partial Least Squares" = "models/PLS.R"
)

# Check that every model script exists.
missing_files <- model_files[!file.exists(model_files)]

if (length(missing_files) > 0) {
  stop(
    paste(
      "The following model scripts are missing:",
      paste(missing_files, collapse = ", ")
    )
  )
}

# Function to run one model and extract its results.
run_model <- function(model_name, file_path) {

  cat("\n====================================\n")
  cat("Running:", model_name, "\n")
  cat("====================================\n")

  # Use a separate environment so model objects do not overwrite
  # objects created by other model scripts.
  model_env <- new.env(parent = globalenv())

  source(file_path, local = model_env)

  # Extract cross-validation and test results.
  if (model_name == "Linear Regression") {

    cv_rmse <- as.numeric(model_env$cv_fit$results$RMSE[1])
    test_mse <- as.numeric(model_env$testRMSE)^2

  } else if (model_name %in% c(
    "Best Subset",
    "Forward Stepwise",
    "Backward Stepwise"
  )) {

    cv_rmse <- sqrt(
      model_env$cvMSE[model_env$bestSize]
    )

    test_mse <- as.numeric(model_env$testMSE)

  } else if (model_name == "Ridge Regression") {

    cv_rmse <- sqrt(min(model_env$ridgeCV$cvm))
    test_mse <- as.numeric(model_env$testMSE)

  } else if (model_name == "Lasso Regression") {

    cv_rmse <- sqrt(min(model_env$lassoCV$cvm))
    test_mse <- as.numeric(model_env$testMSE)

  } else if (model_name == "Principal Components Regression") {

    cv_rmse <- sqrt(
      model_env$pcrCV[model_env$bestComp]
    )

    test_mse <- as.numeric(model_env$testMSE)

  } else if (model_name == "Partial Least Squares") {

    cv_rmse <- sqrt(
      model_env$plsCV[model_env$bestComp]
    )

    test_mse <- as.numeric(model_env$testMSE)

  } else {
    stop(paste("No extraction rule was written for:", model_name))
  }

  # Return one standardized row.
  data.frame(
    Model = model_name,
    CV_RMSE = cv_rmse,
    Test_MSE = test_mse,
    Test_RMSE = sqrt(test_mse)
  )
}

# Run all eight models and combine their results.
results_list <- lapply(
  names(model_files),
  function(model_name) {
    run_model(model_name, model_files[[model_name]])
  }
)

model_results <- do.call(rbind, results_list)

# Rank models from lowest to highest test RMSE.
model_results <- model_results[
  order(model_results$Test_RMSE),
]

# Add a ranking column based on test RMSE.
model_results$Rank <- seq_len(nrow(model_results))

# Put the rank column first.
model_results <- model_results[
  , c("Rank", "Model", "CV_RMSE", "Test_MSE", "Test_RMSE")
]

# Round results for readability.
model_results$CV_RMSE <- round(model_results$CV_RMSE, 2)
model_results$Test_MSE <- round(model_results$Test_MSE, 2)
model_results$Test_RMSE <- round(model_results$Test_RMSE, 2)

# Display the final comparison table.
cat("\n\nFINAL MODEL COMPARISON\n")
print(model_results, row.names = FALSE)

cat("\nRanking is based on Test RMSE.\n")
cat("CV RMSE is reported as a supplementary model-selection metric.\n")
cat("CV RMSE values may differ in calculation across modeling methods.\n")

# Save the comparison table.
dir.create("evaluation/results", showWarnings = FALSE)

write.csv(
  model_results,
  "evaluation/results/model_comparison.csv",
  row.names = FALSE
)

cat("\nResults saved to evaluation/results/model_comparison.csv\n")

# Identify the model with the lowest test RMSE.
best_model <- model_results$Model[1]
best_rmse <- model_results$Test_RMSE[1]

cat("\nBest-performing model based on test RMSE:", best_model, "\n")
cat("Best test RMSE:", best_rmse, "\n")

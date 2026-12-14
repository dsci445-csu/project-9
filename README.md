# DSCI 445 - Vehicle Price Prediction

## Project Overview

This project was completed for DSCI 445: Statistical Machine Learning
at Colorado State University.

Our goal was to compare statistical learning methods for predicting
vehicle prices using vehicle specifications and performance characteristics.

We also investigated which vehicle characteristics were most useful
for predicting price.

## Group Members

- Harrison Eaton
- Halle Hablutzel
- Abdul Alenazi
- Joey Huggins

## Research Question

Which statistical learning method provides the most accurate predictions
of vehicle prices using vehicle specifications and performance characteristics?

## Dataset

We used the Cars Datasets (2025) dataset by Abdul Malik, available on Kaggle.

Dataset source:
https://www.kaggle.com/dsv/12502275

The original dataset contained 1,218 observations and 11 variables.

Our response variable was:

`cars_prices`

The nine predictors used in our models were:

- company_names
- fuel_types
- capacity_unit
- horse_power
- total_speed
- performance
- seats
- torque
- capacity_value

The dataset includes both numerical and categorical vehicle characteristics.

## Data Cleaning

The original dataset required preprocessing before modeling.

Cleaning steps included:

1. Standardizing column names.
2. Removing four duplicate observations.
3. Standardizing manufacturer names.
4. Converting numerical variables stored as text.
5. Handling values containing ranges.
6. Separating engine and battery capacity into numeric values and units.
7. Removing observations with missing values.

The final cleaned dataset contained 1,204 observations.

We used a reproducible 75/25 train-test split with a random seed of 445.

- Training observations: 903
- Testing observations: 301

The prepared datasets are located in:

`data/processed 2/train_data.csv`

`data/processed 2/test_data.csv`

The combined cleaned dataset is:

`data/processed 2/cleaned_cars.csv`

### Reproducibility Note

The repository includes the cleaned training and testing datasets
used for all final model results.

The original data cleaning script documents the preprocessing
workflow. However, some individual cleaned values differ between
the current cleaning script and the saved modeling datasets due
to revisions made during data preparation.

For exact reproduction of the reported model results, use the
committed train_data.csv and test_data.csv files located in:

- data/processed 2/train_data.csv
- data/processed 2/test_data.csv

All nine modeling scripts were successfully tested using these
files from a fresh GitHub clone, and their reported test errors
were reproduced.

The final paper and presentation were also successfully knitted
from the fresh clone.

## Statistical Learning Methods

We evaluated nine statistical learning methods.

### Traditional Regression

1. Linear Regression

### Model Selection

2. Best Subset Selection
3. Forward Stepwise Selection
4. Backward Stepwise Selection

### Regularization

5. Ridge Regression
6. Lasso Regression

### Dimension Reduction

7. Principal Components Regression (PCR)
8. Partial Least Squares (PLS)

### Nonlinear Regression

9. Random Forest Regression

Random Forest was added following feedback from our presentation
to investigate whether nonlinear relationships could improve
prediction accuracy.

## Model Evaluation

We used 10-fold cross-validation during model development and tuning.

Final model performance was evaluated using the same 301 held-out
test observations.

Our evaluation metrics were:

- Mean Squared Error (MSE)
- Root Mean Squared Error (RMSE)

Lower test RMSE indicates better predictive performance.

The model comparison results are located in:

`evaluation/results/model_comparison.csv`

Ridge Regression achieved the lowest test RMSE of approximately $407,757.

Random Forest achieved a test RMSE of approximately $413,984.

Although Random Forest improved slightly over ordinary linear regression,
it did not outperform Ridge Regression.

## Repository Structure

### data/

Contains the original dataset, cleaning scripts, and processed datasets.

Important files:

- `data/raw/unclean_cars.csv`
- `data/finalButMessyclean.R`
- `data/processed 2/cleaned_cars.csv`
- `data/processed 2/train_data.csv`
- `data/processed 2/test_data.csv`
- `data/newEDA.Rmd`
- `data/newEDA.pdf`

The `data/cleaning drafts/` folder contains earlier development versions
of the cleaning scripts.

### models/

Contains the nine statistical learning models:

- `Linear_Regression.R`
- `Best_Subset.R`
- `Forward_Stepwise.R`
- `Backward_Stepwise.R`
- `Ridge.R`
- `Lasso.R`
- `PCR.R`
- `PLS.R`
- `Random_Forest.R`

### evaluation/

Contains model evaluation and comparison materials.

Important files:

- `evaluation/Cross_Validation.R`
- `evaluation/results/model_comparison.csv`

### paper/

Contains the project paper written in R Markdown.

- `Project-9 PaperDraft.Rmd`
- `Project-9 PaperFinal.Rmd`

### slides/

Contains the reproducible presentation.

- `Slides.Rmd`
- `Slides.pdf`

## Software Requirements

The project was developed using R and RStudio.

The following R packages are used across the project:

- tidyverse
- janitor
- caret
- glmnet
- leaps
- pls
- randomForest
- knitr
- rmarkdown
- here
- ggplot2
- scales

Install missing packages in the R console:

```r
install.packages(c(
  "tidyverse",
  "janitor",
  "caret",
  "glmnet",
  "leaps",
  "pls",
  "randomForest",
  "knitr",
  "rmarkdown",
  "here",
  "ggplot2",
  "scales"
))
```

A working LaTeX installation is also required to produce PDF documents
from R Markdown.

## Reproducing the Project

### Step 1: Clone the Repository

Clone the GitHub repository:

https://github.com/dsci445-csu/project-9

### Step 2: Open the RStudio Project

Open:

`project-9.Rproj`

This establishes the project directory for running the scripts.

All commands below should be run from the project root.

### Step 3: Load the Prepared Data

The cleaned training and testing datasets are included in the repository.

They can be loaded using:

```r
train <- read.csv(
  "data/processed 2/train_data.csv",
  fileEncoding = "latin1"
)

test <- read.csv(
  "data/processed 2/test_data.csv",
  fileEncoding = "latin1"
)
```

These are the datasets used for the final model comparisons.

The original cleaning workflow is documented in:

`data/finalButMessyclean.R`

The prepared datasets are provided so that the modeling analysis can
be reproduced without rerunning the exploratory cleaning drafts.

### Step 4: Run the Models

From the project root, run:

```r
source("models/Linear_Regression.R")

source("models/Best_Subset.R")

source("models/Forward_Stepwise.R")

source("models/Backward_Stepwise.R")

source("models/Ridge.R")

source("models/Lasso.R")

source("models/PCR.R")

source("models/PLS.R")

source("models/Random_Forest.R")
```

Each script fits its respective model and calculates evaluation results.

The scripts should be run individually to keep each model's output clear.

Some scripts use the same R variable names, so running another model
may overwrite objects from a previous model.

### Step 5: Review Model Results

The final model comparison table is stored in:

`evaluation/results/model_comparison.csv`

The table contains:

- Model name
- Cross-validation RMSE
- Test MSE
- Test RMSE
- Model ranking

The models are ranked according to test RMSE.

### Step 6: Reproduce the Exploratory Analysis

Open:

`data/newEDA.Rmd`

Knit the document to reproduce the exploratory analysis.

The existing PDF is available at:

`data/newEDA.pdf`

### Step 7: Reproduce the Final Paper

Open:

`paper/Project-9 PaperFinal.Rmd`

Knit the document to PDF using RStudio.

The paper includes:

- Research question and motivation
- Dataset description
- Data preprocessing
- Exploratory analysis
- Statistical learning methods
- Model evaluation
- Results comparison
- Discussion and limitations
- Conclusion
- References

### Step 8: Reproduce the Presentation

Open:

`slides/Slides.Rmd`

Knit the document using RStudio.

The existing presentation PDF is available at:

`slides/Slides.pdf`

## Results and Limitations

Ridge Regression produced the lowest test RMSE among the nine methods.

However, prediction errors remained relatively large.

One important limitation was the wide range of vehicle prices in the
dataset, including extremely expensive luxury and performance vehicles.

Because RMSE squares prediction errors, large mistakes on expensive
vehicles can have a substantial effect on the overall result.

The dataset also lacked potentially useful predictors such as:

- Model year
- Mileage
- Vehicle condition
- Trim level
- Vehicle history

Future improvements could include:

- Log-transforming vehicle prices
- Investigating prediction errors by price range
- Comparing models using mean absolute error
- Adding more vehicle characteristics
- Testing additional nonlinear methods

These improvements would need to be evaluated rather than assumed
to improve prediction accuracy.

## References

Malik, A. (2025). Cars Datasets (2025). Kaggle.
https://www.kaggle.com/dsv/12502275

James, G., Witten, D., Hastie, T., and Tibshirani, R. (2021).
An Introduction to Statistical Learning: With Applications in R.
Springer.
https://www.statlearning.com/
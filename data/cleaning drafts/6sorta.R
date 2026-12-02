library(tidyverse)
library(janitor)


# ============================================
#           LOAD THE DATASET
# ============================================
# 1. Load
raw_cars <- read_csv("data/raw/unclean_cars.csv")

# ============================================
#           PART 1: EARLY CLEANING
# ============================================
# 1. Adjust Column Names
cleaned_cars <- raw_cars %>%
    # Standardize column names
    clean_names() %>%
    # Rename performance column
    rename(performance = performance_0_100_km_h)

# 2. Change all column names into snake case for raw data too, just to make code cleaner
raw_cars <- raw_cars %>%
    clean_names()

# 3. Remove Duplicate Rows
cleaned_cars <- cleaned_cars %>%
    distinct()

# ============================================
#           PART 2: CHECKING DATA
# ============================================

# --------Categorical Columns: Variations--------
# 1. Company Names
print(count(raw_cars, company_names, sort=TRUE), n=50)
# 2. Fuel Types...if possible...
print(count(raw_cars, fuel_types, sort=TRUE), n=50)

# --------------Numeric Columns--------------
# 1. Units/ 2. Strange Entries
columns_to_check <- c("cc_battery_capacity", "horse_power", "total_speed", "performance_0_100_km_h", "cars_prices", "torque")
expected_units <- c("cc", "hp", "km/h", "sec", "$", "Nm")
for (i in seq_along(columns_to_check)) {
    col_name <- columns_to_check[i]
    unit <- expected_units[i]
    cat(sprintf("Checking %s (Expected: '%s')\n", toupper(col_name), unit))
    bad_rows <- raw_cars %>%
    mutate(
        has_unit = if (unit == "$") {
            str_detect(.data[[col_name]], fixed("$"))
        } else {
            str_detect(.data[[col_name]], regex(unit, ignore_case = TRUE))
        }
        ) %>%
    filter(!has_unit & !is.na(.data[[col_name]])) %>%
    count(.data[[col_name]], sort= TRUE)
    print(bad_rows, n = Inf)
    cat("\n")
}
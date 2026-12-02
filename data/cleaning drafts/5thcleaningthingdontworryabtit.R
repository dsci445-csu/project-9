library(tidyverse)
library(janitor)

# --------Load the Dataset--------
raw_cars <- read_csv("data/raw/unclean_cars.csv")

# --------Part 1: Early Data Cleaning--------

# Simplify All Column Names for All Future Data Reference
adj_raw_cars <- raw_cars %>%
    # Standardize column names
    clean_names() %>%
    # Rename performance column
    rename(performance = performance_0_100_km_h)

# Data Changes to cleaned_cars
#   1. Count and Remove Duplicate Rows 
cleaned_cars <- adj_raw_cars %>%
    distinct()
cat("Duplicate rows removed: ", (nrow(adj_raw_cars)-nrow(cleaned_cars)))
#   2. Count and Remove NA Values
rows_before_na <- nrow(cleaned_cars)
cleaned_cars <- cleaned_cars %>%
  filter(
    !(
      if_any(everything(), is.na) |
      if_any(where(is.character), ~ . == "N/A")
    )
  )
cat("Rows with NA values removed: ", (rows_before_na- nrow(cleaned_cars)))


# --------Part 2: Checking Categorical Data--------
# 1. Company Names
print(count(adj_raw_cars, company_names, sort=TRUE), n=50)
# 2. Fuel Types...if possible...
print(count(adj_raw_cars, fuel_types, sort=TRUE), n=50)

# --------Part 3: Checking Numerical Data--------
# 1. Units/ 2. Strange Entries
columns_to_check <- c("cc_battery_capacity", "horse_power", "total_speed", "performance", "cars_prices", "torque")
expected_units <- c("cc", "hp", "km/h", "sec", "$", "Nm")
for (i in seq_along(columns_to_check)) {
    col_name <- columns_to_check[i]
    unit <- expected_units[i]
    cat(sprintf("Checking %s (Expected: '%s')\n", toupper(col_name), unit))
    bad_rows <- cleaned_cars %>%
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
cleaned_cars %>%
  filter(!seats %in% as.character(0:100)) %>%
  distinct(seats) %>%
  print(n = Inf, width = Inf)

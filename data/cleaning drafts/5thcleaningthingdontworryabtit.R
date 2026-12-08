library(tidyverse)
library(janitor)

# --------Load the Dataset--------
raw_cars <- read_csv(
  "data/raw/unclean_cars.csv",
  locale = locale(encoding = "Windows-1252")
)

# --------Part 1: Early Data Cleaning--------

# Simplify All Column Names for All Future Data Reference
adj_raw_cars <- raw_cars %>%
    # Standardize column names
    clean_names() %>%
    # Rename performance column
    rename(performance = performance_0_100_km_h)

# Data Changes to clean_cars
#   1. Remove Duplicate Rows 
clean_cars <- adj_raw_cars %>%
    distinct()
#   2. Remove NA Values
clean_cars <- clean_cars %>%
  filter(
    !(
      if_any(everything(), is.na) |
      if_any(where(is.character), ~ . %in% c("N/A", "-", "–"))
    )
  )

# --------Part 2: Checking Categorical Data--------
# 1. Company Names
print(count(clean_cars, company_names, sort=TRUE), n=50)
# 2. Fuel Types
print(count(clean_cars, fuel_types, sort=TRUE), n=50)
# 3. Engines
print(count(clean_cars, engines, sort=TRUE), n=50)
# 4. Cars Names
print(count(clean_cars, cars_names, sort=TRUE), n=50)

# --------Part 3: Checking Numerical Data--------
# 1. Units
columns_to_check <- c("cc_battery_capacity", "horse_power", "total_speed", "performance", "cars_prices", "torque")
expected_units <- c("cc", "hp", "km/h", "sec", "$", "Nm")

        # All Columns except seats
for (i in seq_along(columns_to_check)) {
    col_name <- columns_to_check[i]
    unit <- expected_units[i]
    cat(sprintf("Checking %s (Expected: '%s')\n", toupper(col_name), unit))
    bad_rows <- clean_cars %>%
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

        # Checking Seats
clean_cars %>%
  filter(!seats %in% as.character(0:100)) %>%
  distinct(seats) %>%
  print(n = Inf, width = Inf)

# Ranges
cols_with_ranges <- clean_cars %>%
    select(where(is.character)) %>%
    summarise(across(everything(), ~ any(str_detect(., "[-–]"), na.rm=TRUE))) %>%
    pivot_longer(everything(), names_to = "column_name", values_to = "contains_range") %>%
    filter(contains_range == TRUE) %>%
    pull(column_name)
cat("Columns that contain ranges:", paste(cols_with_ranges, collapse = ", "), "\n\n")

# --------Part 4: Cleaning Data--------

# 1. Categorical Columns: Variations
clean_cars <- clean_cars %>%
    mutate(
        company_names = str_to_title(str_trim(company_names))
    )

# 2. Units
        #cc_battery_capacity
        # Fixing all kWhs
clean_cars <- clean_cars %>%
    mutate(
        # Standardize whitespace
        cc_battery_capacity = str_squish(cc_battery_capacity),

        # Standardize kwh/KWH spelling to kWh
        cc_battery_capacity =
            str_replace_all(
                cc_battery_capacity,
                regex("kwh", ignore_case = TRUE),
                "kWh"
            ),

        # Remove descriptive text
        cc_battery_capacity =
            str_replace_all(
                cc_battery_capacity,
                regex("\\(|\\)|Battery|Standard Range|Long Range|Base Model|Higher End Model|Estimate|Electric", ignore_case = TRUE),
                ""
            ),

        # Remove estimates (~ Symbol)
        cc_battery_capacity =
            str_replace_all(cc_battery_capacity, "~", ""),

        # Clean extra spaces
        cc_battery_capacity = 
            str_squish(cc_battery_capacity)
    )

# check
bad_rows <- clean_cars %>%
  filter(
    str_detect(cc_battery_capacity, regex(",|-|/", ignore_case = TRUE))
  ) %>%
  count(cc_battery_capacity, sort = TRUE)
print(bad_rows, n = Inf)


# Checking for /
col_names <- c("engines", "cc_battery_capacity", "horse_power", "performance", "cars_prices", "fuel_types", "torque")
for (col_name in col_names) {

  matches <- clean_cars %>%
    filter(str_detect(.data[[col_name]], fixed("/"))) %>%
    distinct(.data[[col_name]])

  if (nrow(matches) > 0) {

    cat(sprintf(
      "Checking %s (%d unique entries containing '/')\n",
      toupper(col_name),
      nrow(matches)
    ))

    print(matches, n = Inf)
    cat("\n")
  }
}

 # Checking if a row has two columns containing / within
 col_names <- c("engines", "cc_battery_capacity", "horse_power", "performance", "cars_prices", "fuel_types", "torque")
rows_with_multiple_slashes <- clean_cars %>%
  mutate(
    slash_count = rowSums(
      across(
        all_of(col_names),
        ~ str_detect(.x, fixed("/"))
      ),
      na.rm = TRUE
    )
  ) %>%
  filter(slash_count >= 2)

print(rows_with_multiple_slashes, n = Inf, width=Inf)
write.csv(
  rows_with_multiple_slashes,
  "data/raw/rows_with_slashes",
  row.names = FALSE
)

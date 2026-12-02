library(tidyverse)
library(janitor)

# ---------------------------------------
#           Load the Data Set
# ---------------------------------------
# 1. Load
raw_cars <- read_csv("data/raw/unclean_cars.csv")
# 2. Standardize all into snake case for raw data too
raw_cars <- raw_cars %>%
    clean_names()

# ---------------------------------------
#           Column Names
# ---------------------------------------
cleaned_cars <- raw_cars %>%
    # Standardize column names
    clean_names() %>%
    # Rename performance column
    rename(performance = performance_0_100_km_h)


# ---------------------------------------
#           Duplicate Rows
# ---------------------------------------
cleaned_cars <- cleaned_cars %>%
    distinct()


# ---------------------------------------
#           Categorical Columns: Variations and Spellings
# ---------------------------------------
# 1. Company Names
print(count(raw_cars, company_names, sort=TRUE), n=50)
cleaned_cars <- cleaned_cars %>%
    mutate(
        company_names = str_to_title(str_trim(company_names))
    )
# 2. Fuel Types...if possible...
print(count(raw_cars, fuel_types, sort=TRUE), n=50)


# ---------------------------------------
#           Numerical Columns: Units, Value Ranges, Type Conversion, Out of Range
# ---------------------------------------
# 1. Units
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

# 2. Values that are Ranges
cols_with_ranges <- raw_cars %>%
    select(where(is.character)) %>%
    summarise(across(everything(), ~ any(str_detect(., "-"), na.rm=TRUE))) %>%
    pivot_longer(everything(), names_to = "column_name", values_to = "contains_range") %>%
    filter(contains_range == TRUE) %>%
    pull(column_name)
cat("Columns that contain ranges:", paste(cols_with_ranges, collapse = ", "), "\n\n")
   # Helper function to find median of a range
parse_range_median <- function(val_str) {
    if (is.na(val_str) || !str_detect(val_str, "-")) {
        return(parse_number(val_str))
    }
    parts <- str_split(val_str, "-", simplify = TRUE)
    min_val <- parse_number(parts[,1])
    max_val <- if (ncol(parts) >1 && parts[,2] != "") {
        parse_number(parts[,2])
    } else {min_val}
    return((min_val + max_val) / 2)
}

# 3. Data Type Conversion
# 4. Out of Range Values
out_of_range_preview <- raw_cars %>%
    mutate(
        temp_hp = parse_number(horse_power),
        temp_price = parse_number(cars_prices),
        temp_seats = parse_number(seats)
    ) %>%
    filter(temp_hp <=0 | temp_hp > 2000 | temp_price <= 0 | temp_seats > 12 | temp_seats < 1)
cat("Rows with maybe out of range: \n")
print(out_of_range_preview)

# Clean it all

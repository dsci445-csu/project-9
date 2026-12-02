library(tidyverse)
library(janitor)

raw_cars <- read_csv("data/raw/unclean_cars.csv")


# -----------------------------------
# Standardize Column Names (eg: Cars Names -> cars_names)
# -----------------------------------

raw_cars <- raw_cars %>%
    # Standardize column names (snake case)
    clean_names()

# -----------------------------------
# Checking for Problems in the Data
# -----------------------------------

# Duplicate Rows
num_dupes <- sum(duplicated(raw_cars))
cat("Num dupes: ", num_dupes)

# Categorical Variations & Spelling
print(count(raw_cars, company_names, sort=TRUE), n=50)
# Nissan and NISSAN, Kia and KIA, TOYOTA and Toyota, Volvo and VOLVO
# Need to convert all company_names to snake case
print(count(raw_cars, fuel_types, sort=TRUE), n=50)
# Bro this category is absolutely fucked
# Perhaps do this one last?
print(count(raw_cars, cars_names, sort=TRUE), n=50)
print(count(raw_cars, engines, sort=TRUE), n=50)
# I will leave cars_names and engines alone.

# Columns that Contain Ranges
cols_with_ranges <- raw_cars %>%
    select(where(is.character)) %>%
    summarise(across(everything(), ~ any(str_detect(., "-"), na.rm=TRUE))) %>%
    pivot_longer(everything(), names_to = "column_name", values_to = "contains_range") %>%
    filter(contains_range == TRUE) %>%
    pull(column_name)
cat("Columns that contain ranges:", paste(cols_with_ranges, collapse = ", "), "\n\n")

# Columns with Values that are Out of Range
# this one is broken, i think because of NA values
out_of_range_preview <- raw_cars %>%
    mutate(
        temp_hp = parse_number(horse_power),
        temp_price = parse_number(cars_prices),
        temp_seats = parse_number(seats)
    ) %>%
    filter(temp_hp <=0 | temp_hp > 2000 | temp_price <= 0 | temp_seats > 12 | temp_seats < 1)
cat("Rows with maybe out of range: \n")
print(out_of_range_preview)

# Checking for all common units

# -----------------------------------
# Cleaning and Fixing
# -----------------------------------

# Convert ranges to their median

#
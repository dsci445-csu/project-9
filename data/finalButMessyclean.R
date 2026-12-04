library(tidyverse)
library(janitor)

# !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# THIS IS THE OFFICIAL CODE THAT CLEANED AND SPLIT THE DATA
# I STILL NEED TO FINISH uncluttering THIS

# THE OTHER FILES ARE PREVIOUS UNFINISHED VERSIONS
#   
# ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!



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

#   3. Ranges
cols_with_ranges <- raw_cars %>%
    select(where(is.character)) %>%
    summarise(across(everything(), ~ any(str_detect(., "-"), na.rm=TRUE))) %>%
    pivot_longer(everything(), names_to = "column_name", values_to = "contains_range") %>%
    filter(contains_range == TRUE) %>%
    pull(column_name)
cat("Columns that contain ranges:", paste(cols_with_ranges, collapse = ", "), "\n\n")

#   4. Outliers
# capacity_value
cleaned_cars %>%
  arrange(desc(capacity_value)) %>%
  select(
    company_names,
    cars_names,
    capacity_value,
    capacity_unit
  ) %>%
  head(10) %>%
  print(width = Inf)

cleaned_cars %>%
  arrange(capacity_value) %>%
  select(
    company_names,
    cars_names,
    capacity_value,
    capacity_unit
  ) %>%
  head(10) %>%
  print(width = Inf)

# horse_power
cleaned_cars %>%
  arrange(desc(horse_power)) %>%
  select(
    company_names,
    cars_names,
    horse_power
  ) %>%
  head(10) %>%
  print(width = Inf)

cleaned_cars %>%
  arrange(horse_power) %>%
  select(
    company_names,
    cars_names,
    horse_power
  ) %>%
  head(10) %>%
  print(width = Inf)

# performance
cleaned_cars %>%
  arrange(desc(performance)) %>%
  select(
    company_names,
    cars_names,
    performance
  ) %>%
  head(10) %>%
  print(width = Inf)

cleaned_cars %>%
  arrange(performance) %>%
  select(
    company_names,
    cars_names,
    performance
  ) %>%
  head(10) %>%
  print(width = Inf)

# cars_prices
cleaned_cars %>%
  arrange(desc(cars_prices)) %>%
  select(
    company_names,
    cars_names,
    cars_prices
  ) %>%
  head(10) %>%
  print(width = Inf)

# torque
cleaned_cars %>%
  arrange(desc(torque)) %>%
  select(
    company_names,
    cars_names,
    torque
  ) %>%
  head(10) %>%
  print(width = Inf)

# seats
cleaned_cars %>%
  arrange(desc(seats)) %>%
  select(
    company_names,
    cars_names,
    seats
  ) %>%
  head(10) %>%
  print(width = Inf)

# ============================================
#           PART 3: CLEANING DATA
# ============================================

# --------Categorical Columns: Variations--------
cleaned_cars <- cleaned_cars %>%
    mutate(
        company_names = str_to_title(str_trim(company_names))
    )

# --------------Numeric Columns--------------
#   1. Units/ 2. Strange Values
# horse_power:
cleaned_cars <- cleaned_cars %>%
  mutate(
    horse_power =
      horse_power %>%
      str_trim() %>%
      # Standardize horsepower units
      str_replace_all(regex("hp", ignore_case = TRUE), "hp")
  ) %>%
  mutate(
    # Save misplaced engine-size value
    cc_battery_capacity =
      case_when(
        horse_power == "2488 cc" &
          (is.na(cc_battery_capacity) | cc_battery_capacity == "") ~ "2488 cc",
        TRUE ~ cc_battery_capacity
      ),

    # Remove the incorrect horsepower entry
    horse_power =
      case_when(
        horse_power == "2488 cc" ~ NA_character_,
        TRUE ~ horse_power
      )
  )

# cc_battery_capacity:
cleaned_cars <- cleaned_cars %>%
  mutate(
    
    # Standardize whitespace
    cc_battery_capacity = str_squish(cc_battery_capacity),
    
    # Convert placeholder dashes to N/A
    cc_battery_capacity = na_if(cc_battery_capacity, "-"),

    # Standardize kWh spelling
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
        regex(
          "\\(|\\)|Battery|Standard Range|Long Range|Base Model|Higher End Model|Estimate",
          ignore_case = TRUE
        ),
        ""
      ),
    
    # Remove ~ symbol
    cc_battery_capacity =
      str_replace_all(cc_battery_capacity, "~", ""),
    
    # Clean extra spaces
    cc_battery_capacity =
      str_squish(cc_battery_capacity),
    
    # Identify unit
    capacity_unit = case_when(
      str_detect(cc_battery_capacity, regex("cc", ignore_case = TRUE)) ~ "cc",
      str_detect(cc_battery_capacity, regex("kWh", ignore_case = TRUE)) ~ "kWh",
      TRUE ~ NA_character_
    ),
    
    # Remove unit text from value column
    capacity_value =
      cc_battery_capacity %>%
      str_remove_all(regex("cc", ignore_case = TRUE)) %>%
      str_remove_all(regex("kWh", ignore_case = TRUE)) %>%
      str_squish()
  )
# cars_prices
cleaned_cars <- cleaned_cars %>%
  mutate(
    # Address the two weird values
    cars_prices = str_replace(cars_prices, "\\\\x80", "$"),
    cars_prices = na_if(cars_prices, "N/A (Concept Only)"),
  )

#   3. Values with Ranges or "N/A"
collapse_values <- function(x) {

  if(is.na(x) || x == "N/A") {
    return(NA_real_)
  }

  x <- gsub(",", "", x)

  nums <- stringr::str_extract_all(
    x,
    "\\d+\\.?\\d*"
  )[[1]]

  nums <- as.numeric(nums)

  mean(nums)
}

range_cols <- c(
  "capacity_value",
  "horse_power",
  "performance",
  "cars_prices",
  "torque"
)

for(col in range_cols){

  # Convert to UTF-8 where possible
  cleaned_cars[[col]] <-
    iconv(cleaned_cars[[col]],
          from = "",
          to = "UTF-8",
          sub = "")

  # Replace common dash variants
  cleaned_cars[[col]] <-
    gsub("[–—−]", "-", cleaned_cars[[col]])
}

for(col in range_cols) {
  cleaned_cars[[col]] <-
    sapply(cleaned_cars[[col]], collapse_values)
}

# seats
parse_seats <- function(x){

  if(is.na(x)){
    return(NA_real_)
  }

  # Handle 2+2 vehicles
  if(x == "2+2"){
    return(4)
  }

  # Extract every number from the string
  nums <- stringr::str_extract_all(x, "\\d+")[[1]]

  nums <- as.numeric(nums)

  if(length(nums) == 0){
    return(NA_real_)
  }

  # Single seat count
  if(length(nums) == 1){
    return(nums)
  }

  # Range or corrupted separator
  mean(nums)
}

cleaned_cars <- cleaned_cars %>%
  mutate(
    seats = sapply(seats, parse_seats)
  )

# total_speed
cleaned_cars$total_speed <-
  sapply(cleaned_cars$total_speed, collapse_values)

cleaned_cars$total_speed <-
  as.numeric(cleaned_cars$total_speed)

# 3. Outliers
cleaned_cars <- cleaned_cars %>%
  mutate(
    capacity_value = case_when(
      cars_names == "ALPHARD EXECUTIVE LOUNGE" ~ 2975,
      TRUE ~ capacity_value
    )
  )

#=========================================================
# VALIDATION CHECKS AFTER UNIT CLEANING
#=========================================================
summary(
  cleaned_cars[
    c(
      "capacity_value",
      "horse_power",
      "performance",
      "cars_prices",
      "torque"
    )
  ]
)
sapply(
  cleaned_cars[
    c(
      "capacity_value",
      "horse_power",
      "performance",
      "cars_prices",
      "torque"
    )
  ],
  class
)

# capacity value
cleaned_cars %>%
  arrange(desc(capacity_value)) %>%
  select(
    company_names,
    cars_names,
    capacity_value,
    capacity_unit
  ) %>%
  head(10) %>%
  print(width = Inf)

# cars_prices
cleaned_cars %>%
  arrange(desc(torque)) %>%
  select(
    company_names,
    cars_names,
    torque
  ) %>%
  head(10) %>%
  print(width = Inf)

summary(cleaned_cars$seats)

class(cleaned_cars$seats)

sort(unique(cleaned_cars$seats))

# removing missing values --------------------
# Number of rows before removing missing values
nrow(cleaned_cars)

# Remove rows containing any missing values
cleaned_cars <- na.omit(cleaned_cars)

# Number of rows after removing missing values
nrow(cleaned_cars)

# Confirm all missing values are gone
colSums(is.na(cleaned_cars))


#=========================================================
# FINAL VALIDATION OF NUMERIC VARIABLES
#=========================================================

numeric_cols <- c(
  "capacity_value",
  "horse_power",
  "total_speed",
  "performance",
  "cars_prices",
  "torque",
  "seats"
)

summary(cleaned_cars[numeric_cols])

sapply(cleaned_cars[numeric_cols], class)

sapply(cleaned_cars[numeric_cols], function(x) sum(is.na(x)))


sort(unique(cleaned_cars$seats))

summary(cleaned_cars$seats)

cleaned_cars %>%
  arrange(desc(seats)) %>%
  select(company_names, cars_names, seats) %>%
  head(10) %>%
  print(width = Inf)


numeric_cols <- c(
  "capacity_value",
  "horse_power",
  "total_speed",
  "performance",
  "cars_prices",
  "torque",
  "seats"
)

summary(cleaned_cars[numeric_cols])

sapply(cleaned_cars[numeric_cols], class)

sapply(cleaned_cars[numeric_cols], function(x) sum(is.na(x)))


# train and test split
set.seed(445)
n <- nrow(cleaned_cars)
train_indices <- sample(
  1:n,
  size = 0.75 * n
)
train_data <- cleaned_cars[train_indices, ]
test_data <- cleaned_cars[-train_indices, ]

# validation that the split worked
nrow(train_data)
nrow(test_data)

nrow(train_data) / nrow(cleaned_cars)
nrow(test_data) / nrow(cleaned_cars)


# write the final data
write.csv(
  train_data,
  "data/processed 2/train_data.csv",
  row.names = FALSE
)

write.csv(
  test_data,
  "data/processed 2/test_data.csv",
  row.names = FALSE
)

# also write the cleaned (nonsplit) data
write.csv(
  cleaned_cars,
  "data/processed 2/cleaned_cars.csv",
  row.names = FALSE
)


# Libraries
install.packages("tidyverse")
install.packages("janitor")
library(tidyverse)
library(janitor)

# Read Dataset
raw_data <- read_csv("data/raw/unclean_cars.csv")

# Data Inspection
glimpse(raw_data)
summary(raw_data)

clean <- raw_data %>%
    # Standardize column names (snake case)
    clean_names() %>%
    # Remove duplicate rows
    distinct()


# ==========================================
# THESE ARE JUST NOTES
# ==========================================
colSums(is.na(clean_data))
# there is one NA in cc/battery capacity

# Inconsistent Categorical Levels
unique(clean_data$column_name)
table(clean_data$column_name)

# Detect and handle extreme outlires
# use boxplots like (geom_botplot()) or histograms to 
# spot values that are not possible
head(clean_data)


# ==========================================
# PHASE 1: AUTOMATED INSPECTION
# ==========================================

print("--Checking for Columns with Ranges--")
# Scan all character columns for a hyphen
cols_with_ranges <- clean %>%
    select(where(is.character)) %>%
    summarise(across(everything(), ~ any(str_detect(., "-"), na.rm=TRUE))) %>%
    pivot_longer(everything(), names_to = "column_name", values_to = "contains_range")
    filter(contains_range == TRUE) %>%
    pull(column_name)

print(cols_with_ranges)


print("--Inspecting Unique Categorical Values--")
# Generate frequency tables for character columns to spot typos/inconsistencies
categorical_summary <- clean %>%
    select(where(is.character)) %>%
    pivot_longer(everything(), names_to = "column", value_to = "value") %>%
    count(column, value, sort=TRUE)

print(categorical_summary, n=30) # Prints top 30 most common variations across text columns
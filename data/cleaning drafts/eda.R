library(tidyverse)
raw_cars <- read_csv("data/raw/unclean_cars.csv")
cleaned_cars <- read_csv("data/processed 2/cleaned_cars.csv")

# ------Dataset Overview
glimpse(cleaned_cars)
summary(cleaned_cars)
dim(cleaned_cars)
colnames(cleaned_cars)

num_removed <- nrow(raw_cars) - nrow(cleaned_cars)


# ------Summary Statistics
numeric_columns 
numeric_columns %>%
  summarise(across(
    everything(),
    list(
      mean = mean,
      median = median,
      sd = sd,
      min = min,
      max = max
    )
  )) %>%
  print(width = Inf)


# ------Distribution Plots
numeric_columns <- c(
  "capacity_value",
  "horse_power",
  "total_speed",
  "performance",
  "cars_prices",
  "torque",
  "seats"
)

for(col in numeric_columns){
  print(
    ggplot(cleaned_cars,
           aes(x = .data[[col]])) +
      geom_histogram(
        bins = 30,
        fill = "steelblue",
        color = "black"
      ) +
      labs(title = paste("Distribution of", col))
  )

}


# ------Boxplots for Outlier Detection
for(col in numeric_columns){
  print(
    ggplot(cleaned_cars,
           aes(y = .data[[col]])) +
      geom_boxplot(fill = "orange") +
      labs(title = paste("Boxplot of", col))
  )
}


# ------Categorical Variable Frequencies
categorical_columns <- c(
    "company_names",
    "cars_names",
    "engines",
    "fuel_types",
    "capacity_unit"
)
for (col in categorical_columns){
    p <- cleaned_cars %>%
        count(.data[[col]], sort = TRUE) %>%
        slice_head(n = 15) %>%
        ggplot(
        aes(
            x = reorder(.data[[col]], n),
            y = n
        )
        ) +
    geom_col(fill = "steelblue") +
    coord_flip()

    print(p)
}


# ------Correlation Analysis 
numeric_data <- cleaned_cars %>%
  select(where(is.numeric))

cor_matrix <- cor(numeric_data)

round(cor_matrix, 2)

# ------Relationship with Price
ggplot(
    cleaned_cars,
    aes(horse_power, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")

ggplot(
    cleaned_cars,
    aes(total_speed, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")

ggplot(
    cleaned_cars,
    aes(performance, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")

ggplot(
    cleaned_cars,
    aes(seats, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")

ggplot(
    cleaned_cars,
    aes(torque, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")

ggplot( # this one is complicated
    cleaned_cars,
    aes(capacity_value, cars_prices)
    ) +
    geom_point(alpha = 0.6) +
    geom_smooth(method = "lm")


# Price by Manufacturer
cleaned_cars %>%
  ggplot(
    aes(
      reorder(company_names, cars_prices, median),
      cars_prices
    )
  ) +
  geom_boxplot() +
  coord_flip()

# Pair Plot

# Price Distribution (Target Variable)

# Final EDA Summary


#[TEAM NOTE: Insert the final EDA figures and summarize 
#the patterns visible in them. At minimum, consider 
#including the distribution of vehicle prices, 
#price by manufacturer, relationships between price 
#and numerical predictors, and a correlation plot for 
#numerical variables. Describe only patterns that are 
#supported by the final figures

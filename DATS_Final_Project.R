# Read in datasets
fifa21 <- read.csv("players_fifa21.csv")
fifa22 <- read.csv("players_fifa22.csv")
fifa23 <- read.csv("players_fifa23.csv")

library(dplyr)
library(infer)
library(ggplot2)

# Filter dataset to only the variables we will be using
fifa21 <- fifa21 %>%
  select(ID, Name, FullName, Age, Height, Weight, Nationality, Overall, Potential)
fifa22 <- fifa22  %>%
  select(ID, Name, FullName, Age, Height, Weight, Nationality, Overall, Potential)
fifa23 <- fifa23 %>%
  select(ID, Name, FullName, Age, Height, Weight, Nationality, Overall, Potential)

# Range for numeric variables: Age
range(fifa21$Age, na.rm = TRUE)
range(fifa22$Age, na.rm = TRUE)
range(fifa23$Age, na.rm = TRUE)

# Range for numeric variables: Height
range(fifa21$Height, na.rm = TRUE)
range(fifa22$Height, na.rm = TRUE)
range(fifa23$Height, na.rm = TRUE)

# Range for numeric variables: Weight
range(fifa21$Weight, na.rm = TRUE)
range(fifa22$Weight, na.rm = TRUE)
range(fifa23$Weight, na.rm = TRUE)

# Range for numeric variables: Overall 
range(fifa21$Overall, na.rm = TRUE)
range(fifa22$Overall, na.rm = TRUE)
range(fifa23$Overall, na.rm = TRUE)

# Range for numeric variables: Potential
range(fifa21$Potential, na.rm = TRUE)
range(fifa22$Potential, na.rm = TRUE)
range(fifa23$Potential, na.rm = TRUE)

# No. of Observations for eacvariable 
colSums(!is.na(fifa21))
colSums(!is.na(fifa22))
colSums(!is.na(fifa22))

# Checks if there are any missing values in dataset
any(is.na(fifa21))
any(is.na(fifa22))
any(is.na(fifa23))

any(duplicated(fifa21))
any(duplicated(fifa22))
any(duplicated(fifa23))

sum(duplicated(fifa21))
fifa21[duplicated(fifa21), ]

# No. of Observations for each variable 
colSums(!is.na(fifa21))
colSums(!is.na(fifa22))
colSums(!is.na(fifa23))   

# Any missing values?
any(is.na(fifa21))
any(is.na(fifa22))
any(is.na(fifa23))

# Any duplicate rows?
any(duplicated(fifa21))
any(duplicated(fifa22))
any(duplicated(fifa23))

# Checks how many duplicate rows?
sum(duplicated(fifa21))
sum(duplicated(fifa22))
sum(duplicated(fifa23))

# View the duplicate rows (use the same object you tested)
fifa21[duplicated(fifa21), ]
fifa22[duplicated(fifa22), ]
fifa23[duplicated(fifa23), ]

#Removes all duplciate rows in the dataframe
fifa21 <- fifa21[!duplicated(fifa21), ]
fifa22 <- fifa22[!duplicated(fifa22), ]
fifa23 <- fifa23[!duplicated(fifa23), ]

# Re-checks for duplicate values
sum(duplicated(fifa21))
sum(duplicated(fifa22))
sum(duplicated(fifa23))


# Early Visual Exploration 

fifa21_summary <- fifa21 %>%
  group_by(Nationality) %>%
  summarise(
    Players = n()
  )

fifa22_summary <- fifa22 %>%
  group_by(Nationality) %>%
  summarise(
    Players = n()
  )

fifa23_summary <- fifa23 %>%
  group_by(Nationality) %>%
  summarise(
    Players = n()
  )

top_countries <- fifa21_summary %>%
  top_n(10, Players)

ggplot(top_countries, aes(x = reorder(Nationality, -Players), y = Players)) +
  geom_bar(stat = "identity", fill = "chartreuse4") +
  labs(
    x = "Country",
    y = "Number of Players",
    title = "Top 10 Countries by Number of FIFA Players",
    caption = "Source: Kaggle"
  ) +
  theme_minimal()


#EDA:


f21 <- fifa21 %>% mutate(Year = "FIFA 21")
f22 <- fifa22 %>% mutate(Year = "FIFA 22")
f23 <- fifa23 %>% mutate(Year = "FIFA 23")


fifa_all <- bind_rows(f21, f22, f23)


ggplot(fifa_all, aes(x = Height)) +
  geom_histogram(binwidth = 1, fill = "purple", alpha = 0.8) +
  facet_wrap(~ Year, ncol = 3, scales = "free_y") +
  labs(
    title = "Distribution of Player Heights Across FIFA 21–23",
    x = "Height (cm)",
    y = "Players"
  ) +
  theme_minimal()

f21_ <- fifa21 %>% mutate(Year = "FIFA 21")
f22_ <- fifa22 %>% mutate(Year = "FIFA 22")
f23_ <- fifa23 %>% mutate(Year = "FIFA 23")


fifa_all2 <- bind_rows(f21_, f22_, f23_)


ggplot(fifa_all2, aes(x = Weight)) +
  geom_histogram(binwidth = 1, fill = "blue", alpha = 0.8) +
  facet_wrap(~ Year, ncol = 3, scales = "free_y") +
  labs(
    title = "Distribution of Player Weights Across FIFA 21–23",
    x = "Weight (kg)",
    y = "Players"
  ) +
  theme_minimal()
# This creates ONE clean table you can copy directly to your poster
library(dplyr)

# Combine datasets
fifa21$version <- "FIFA 21"
fifa22$version <- "FIFA 22"
fifa23$version <- "FIFA 23"
fifa_all <- rbind(fifa21, fifa22, fifa23)

# Create summary
poster_table <- fifa_all %>%
  group_by(version) %>%
  summarise(
    # Height
    `Height Mean (cm)` = round(mean(Height, na.rm = TRUE), 1),
    `Height Median (cm)` = median(Height, na.rm = TRUE),
    `Height IQR (cm)` = IQR(Height, na.rm = TRUE),
    
    # Weight  
    `Weight Mean (kg)` = round(mean(Weight, na.rm = TRUE), 1),
    `Weight Median (kg)` = median(Weight, na.rm = TRUE),
    `Weight IQR (kg)` = IQR(Weight, na.rm = TRUE)
  )

# View it
print(poster_table, width = Inf)


library(dplyr)
library(ggplot2)
library(knitr)
library(gridExtra)

# Combine datasets
fifa21$version <- "FIFA 21"
fifa22$version <- "FIFA 22"
fifa23$version <- "FIFA 23"
fifa_all <- rbind(fifa21, fifa22, fifa23)

# 1. IDENTIFY OUTLIERS 

identify_outliers <- function(data, var_name, dataset_name) {
  q1 <- quantile(data[[var_name]], 0.25, na.rm = TRUE)
  q3 <- quantile(data[[var_name]], 0.75, na.rm = TRUE)
  iqr <- IQR(data[[var_name]], na.rm = TRUE)
  
  lower_bound <- q1 - 1.5 * iqr
  upper_bound <- q3 + 1.5 * iqr
  
  outlier_indices <- which(data[[var_name]] < lower_bound | 
                             data[[var_name]] > upper_bound)
  n_outliers <- length(outlier_indices)
  
  data.frame(
    Dataset = dataset_name,
    Variable = var_name,
    Lower_Bound = round(lower_bound, 1),
    Upper_Bound = round(upper_bound, 1),
    N_Outliers = n_outliers,
    Percent = round((n_outliers / nrow(data)) * 100, 2)
  )
}

outlier_table <- rbind(
  identify_outliers(fifa21, "Height", "FIFA 21"),
  identify_outliers(fifa21, "Weight", "FIFA 21"),
  identify_outliers(fifa22, "Height", "FIFA 22"),
  identify_outliers(fifa22, "Weight", "FIFA 22"),
  identify_outliers(fifa23, "Height", "FIFA 23"),
  identify_outliers(fifa23, "Weight", "FIFA 23")
)

print("OUTLIER SUMMARY:")
kable(outlier_table)

# CATEGORICAL VARIABLE PROPORTIONS

# Top 10 nationalities
top_10_nations <- fifa21 %>%
  count(Nationality, sort = TRUE) %>%
  mutate(Percentage = round((n / sum(n)) * 100, 2)) %>%
  head(10)

print("TOP 10 NATIONALITIES:")
kable(top_10_nations)

# Visualization
fifa_all %>%
  filter(Nationality %in% top_10_nations$Nationality) %>%
  count(version, Nationality) %>%
  ggplot(aes(x = reorder(Nationality, -n), y = n, fill = version)) +
  geom_bar(stat = "identity", position = "dodge") +
  labs(title = "Top 10 Nationalities Across FIFA Versions",
       x = "Nationality", y = "Number of Players") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))



# By FIFA version
p1 <- ggplot(fifa_all, aes(x = version, y = Height, fill = version)) +
  geom_boxplot(outlier.color = "red") +
  labs(title = "Height by FIFA Version", y = "Height (cm)") +
  theme_minimal() + theme(legend.position = "none")

p2 <- ggplot(fifa_all, aes(x = version, y = Weight, fill = version)) +
  geom_boxplot(outlier.color = "red") +
  labs(title = "Weight by FIFA Version", y = "Weight (kg)") +
  theme_minimal() + theme(legend.position = "none")

grid.arrange(p1, p2, ncol = 2)


library(dplyr)
library(ggplot2)

# Calculate proportions and percentages for FIFA 21
fifa21_summary <- fifa21 %>%
  group_by(Nationality) %>%
  summarise(Players = n()) %>%
  mutate(
    Proportion = Players / sum(Players),      # Out of 1
    Percentage = (Players / sum(Players)) * 100  # Out of 100
  ) %>%
  arrange(desc(Percentage))

# Get top 10 countries
top_countries <- fifa21_summary %>%
  slice_head(n = 10)

# View the data
print(top_countries)

# Bar chart with percentages


find_outliers <- function(df, var) {
  x <- df[[var]]
  q1 <- quantile(x, 0.25, na.rm = TRUE)
  q3 <- quantile(x, 0.75, na.rm = TRUE)
  iqr <- q3 - q1
  lower <- q1 - 1.5 * iqr
  upper <- q3 + 1.5 * iqr
  
  outliers <- df %>%
    filter(x < lower | x > upper)
  
  list(
    variable = var,
    lower_bound = lower,
    upper_bound = upper,
    n_outliers = nrow(outliers),
    outlier_rows = outliers
  )
}

library(tidymodels)
library(tidyverse)
library(infer)
set.seed(66)

fifa_all <- bind_rows(
  mutate(fifa21, Version = "FIFA21"),
  mutate(fifa22, Version = "FIFA22"),
  mutate(fifa23, Version = "FIFA23")
)

age_summary <- fifa_all |>
  group_by(Age) |>
  summarize(
    mean_overall = mean(Overall, na.rm = TRUE),
    n = n()
  ) |>
  filter(n>=100) |>
  arrange(desc(mean_overall))

age_summary  

peak_age <- age_summary |>
  slice(1) |>
  pull(Age)


peak_mean <- fifa_all |>
  filter(Age == peak_age) |>
  summarize(mean_overall = mean(Overall, na.rm = TRUE)) |>
  pull(mean_overall)

peak_age
peak_mean

mu0 <- 75

null_dist <- fifa_all |>
  filter(Age == peak_age) |>
  specify(response = Overall) |>
  hypothesize(null = "point", mu = mu0) |>
  generate(reps = 10000, type = "bootstrap") |>
  calculate(stat = "mean")

p_value <- null_dist |>
  get_p_value(obs_stat = peak_mean, direction = "two_sided")

peak_age
peak_mean
p_value

null_dist |>
  ggplot(aes(x = stat)) +
  geom_histogram(bins = 30, fill = "skyblue", color = "black") +
  geom_vline(xintercept = peak_mean, color = "red", linewidth = 1.2) +
  labs(
    title = "Bootstrap Null Distribution of Mean Overall Rating",
    subtitle = "Vertical line = Observed mean overall rating at age 34(69.50)",
    x = "Bootstrap Mean Overall Rating under H0: u = 75",
    y = "Count"
  ) +
  theme_minimal(base_size = 14)


# Poster-ready analysis: How does Height relate to Overall?
# Uses datasets: 'fifa 21', 'fifa 22', 'fifa 23'
# Produces: correlation, linear model, diagnostics, scatterplot+fit, bootstrap CI for slope,
# and permutation null-distribution histogram with observed slope and bootstrap CI.

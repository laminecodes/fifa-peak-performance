# FIFA Peak Performance Analysis

An R analysis of FIFA 21, 22, and 23 player data. It asks three questions:

1. At what age do players reach their peak overall rating?
2. How does player height relate to overall rating?
3. Which nationalities have the most players, and how consistent is that over time?

*Team project (Group 5) for DATS 1001 at The George Washington University, Fall 2025. Presented as a research poster: "Peak Age, Height, and Performance: A FIFA 21–23 Analysis."*
*Team: Lamine Diaby (data lead), Yonas Wouhibe (data cleaning), Solomon Meshesha (data documentation), Jordan Alonge (data visualization)*

## Data

Three public Kaggle datasets: [FIFA 21](https://www.kaggle.com/datasets/cashncarry/fifa-21-players-teams-full-database), [FIFA 22](https://www.kaggle.com/datasets/cashncarry/fifa-22-complete-player-dataset), [FIFA 23](https://www.kaggle.com/datasets/cashncarry/fifa-23-complete-player-dataset). We kept nine variables: ID, Name, FullName, Age, Height, Weight, Nationality, Overall, and Potential.

| Release | Rows | Duplicate rows removed | Players kept |
|---|---|---|---|
| FIFA 21 | 19,020 | 107 | 18,913 |
| FIFA 22 | 19,260 | 104 | 19,156 |
| FIFA 23 | 18,539 | 119 | 18,420 |
| **Total** | | | **56,489 player records** (27,529 unique players) |

The selected columns have no missing values.

## Method

1. **Cleaning:** selected the nine variables, checked value ranges, missing values, and duplicate rows, then removed exact duplicates.
2. **Exploratory analysis:** height and weight histograms and boxplots for each release, a mean / median / IQR summary table, IQR outlier counts, and the top 10 nationalities by share of players.
3. **Peak age:** combined all three releases, computed the mean overall rating at each age (ages with at least 100 player records), and found the age with the highest mean. We then ran a bootstrap hypothesis test with the `infer` package (10,000 resamples) to check whether the mean rating at that age equals 75, the rating where FIFA's Gold tier starts.
4. **Height vs. rating:** Pearson correlation, a simple linear regression of Overall on Height, and a bootstrap 95% confidence interval for the slope.

## Results

**Average rating rises with age and peaks at 34.**

| Age | 25 | 28 | 30 | 32 | 34 | 36 |
|---|---|---|---|---|---|---|
| Mean overall | 67.6 | 68.6 | 68.9 | 69.0 | **69.5** | 68.6 |

Ages 30 to 35 all average between 68.9 and 69.5. In the bootstrap test, the observed mean at age 34 (69.5) sits far below every resampled mean under the null hypothesis of 75 (p < 0.001). Even at their peak age, players average well below the Gold tier.

![Bootstrap null distribution](bootstrap_null_distribution.png)

**Height has almost no relationship with rating.** Pearson r = 0.035, slope = 0.035 rating points per cm, R² ≈ 0.001. The link is statistically significant (p < 0.001) only because the sample is so large: height explains about 0.1% of the variation in overall rating. Because this is observational data, other factors like position, pace, and technical skill could drive the small association.

![Height vs. overall rating](height_vs_overall_scatter.png)

Player heights are centered around 180 cm and look nearly identical across the three releases. Outliers are rare: under 0.15% of players fall outside the IQR bounds for height (161–201 cm) and about 0.35% for weight (55–95 kg).

![Height distribution by release](height_distribution.png)

**England has the most players.** In FIFA 21, 9.1% of players are English, followed by Germany (6.3%), Spain (5.7%), and France (5.4%). Shares drop after the top five, with Japan, the Netherlands, the United States, and China PR at about 2–3% each. The top five stay the same in FIFA 22 and 23, and England's share holds at 8.8–9.1%.

## Limitations

- **Survivorship bias in the age peak.** Players still in the game at 33 or 34 tend to be the stronger ones, because weaker players retire or drop out. That pushes up the average at older ages. A follow-up check (not part of the original project) followed the same players from FIFA 21 to FIFA 23. On average, ratings rose for players who were 26 or younger in FIFA 21 and fell for players who were 27 or older. So the age-34 peak describes who is still playing, not when a typical player is at their best. Tracking the same players across releases (the merge on player ID from our proposal, which covers 10,716 players) is the better way to answer the question.
- The ratings are EA Sports' game ratings, not measures of real match performance.
- The data only covers players EA Sports includes in the game, so some leagues and countries are underrepresented.
- Pooling three releases counts many players two or three times in the age analysis.

## Repository contents

| File | Description |
|---|---|
| `DATS_Final_Project.R` | Data cleaning, exploratory analysis, and the peak-age bootstrap test |
| `data-proposal.qmd` / `data-proposal.pdf` | Data proposal: datasets, data dictionary, data quality, merge plan, research questions |
| `project.Rproj` | RStudio / Posit Cloud project file |
| `*.png` | Charts from the poster |

The code for the height correlation and scatterplot isn't in `DATS_Final_Project.R`, which ends at that section's header. The height results above come from the poster and were re-checked against the data.

## How to run

1. Download the three datasets from Kaggle and save them in the project folder as `players_fifa21.csv`, `players_fifa22.csv`, and `players_fifa23.csv`.
2. Open `project.Rproj` in RStudio or Posit Cloud.
3. Install the packages: `install.packages(c("dplyr", "ggplot2", "infer", "knitr", "gridExtra", "tidymodels", "tidyverse"))`
4. Run `DATS_Final_Project.R`.

## Tools

R · dplyr · ggplot2 · infer · tidymodels · Quarto · Posit Cloud

# Chicago Traffic Crash Injury Analysis (2021–2025)

Course: STAT 385 | University of Illinois Urbana-Champaign | Summer 2026

## Project Overview

This project examines factors associated with traffic crash injuries in Chicago using publicly available data from the Chicago Data Portal. The goal is to understand how weather, lighting, time of day, posted speed limit, and crash type are related to whether a crash results in an injury.

The project includes exploratory data analysis, logistic regression, statistical hypothesis testing, and an interactive R Shiny dashboard.

## Dataset

- **Source:** City of Chicago Data Portal – Traffic Crashes - Crashes
- **Time Period:** 2021–2025
- **Total Crashes Analyzed:** 547,840
- **Crashes Involving Injuries:** 85,477
- **Overall Injury Rate:** 15.6%

## Methodology

- Cleaned and preprocessed traffic crash records
- Created a binary outcome indicating whether a crash involved at least one injury
- Conducted exploratory data analysis and visualized injury rates across crash conditions
- Applied logistic regression to evaluate relationships between crash characteristics and injury risk
- Used likelihood-ratio tests to assess the contribution of each predictor

## Key Findings

- Crash type had the strongest association with injury risk.
- Crashes involving pedestrians and cyclists had particularly high injury rates.
- Higher posted speed limits were associated with higher injury rates.
- Weather, lighting, and time of day were also statistically significant overall, although their contributions were smaller.
- The results demonstrate statistical associations rather than causal relationships.

## Interactive Dashboard

An R Shiny dashboard allows users to explore traffic crash data through:

- Interactive filters for date, speed limit, weather, lighting, and crash type
- Summary statistics and injury rates
- Searchable crash records and summary tables
- Interactive visualizations of injury rates
- Geographic visualization of crash locations

## Technologies Used

- R
- tidyverse
- ggplot2
- lubridate
- Shiny
- Plotly
- Leaflet
- DT
- R Markdown
- Quarto

## Project Deliverables

- Statistical analysis and research report
- Research presentation
- Interactive Shiny dashboard
- R source code

## Limitations

The dataset includes only reported crashes and may contain reporting errors. Due to the large sample size, statistical significance does not necessarily indicate practical significance. Additional factors, such as driver behavior and vehicle type, were not included in the analysis.

## Author

Zhiyou Liu

University of Illinois Urbana-Champaign

B.S. in Statistics, Minor in Computer Science

August 2026

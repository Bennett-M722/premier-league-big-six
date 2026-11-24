# What determines success in the Premier League?

[Download the full report (HTML)](report.html?raw=true) · [View the R code](analysis.R)

Open the downloaded report in your browser to explore the interactive charts.

Across the five seasons from 2021–22 through 2025–26, did England's traditional Big Six earn the most points? I used match results to compare clubs across seasons, then explored how home advantage, shots and halftime leads related to match outcomes.

Manchester City, Arsenal and Liverpool finished well ahead of the field on total points. Aston Villa and Newcastle both earned more points than Tottenham. The number of seasons each club played matters because promotion and relegation change how many matches a club can play.

- Follow a club's position and cumulative performance through a season. [Team Season Explorer](https://bmislock7.shinyapps.io/EPL_Project_Shiny_App_1/)
- Compare win, draw and loss rates by venue, halftime score and shot difference. [Match Outcomes Lab](https://bmislock7.shinyapps.io/EPL_Shiny_App_2/)

Bennett Mislock · University of Virginia · R, ggplot2, Plotly and Shiny. [Match data](https://football-data.co.uk/englandm.php)

![Total Premier League points across five seasons, led by Manchester City, Arsenal and Liverpool.](points-by-club.png)

The R script expects the five season CSVs in its working directory. From 2025–26 back to 2021–22, their filenames are `E0.csv`, `E0 (1).csv`, `E0 (2).csv`, `E0 (3).csv` and `E0 (4).csv`.

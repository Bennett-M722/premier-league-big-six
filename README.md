# What determines success in the Premier League?

[Read the full report](report.md) · [View the R code](analysis.R) · [Browse the match data](data/)

For interactive charts, [download the HTML report](https://github.com/Bennett-M722/premier-league-big-six/raw/refs/heads/main/report.html) and open the saved file in your browser.

Across the five seasons from 2021–22 through 2025–26, did England's traditional Big Six earn the most points? I used match results to compare clubs across seasons, then explored how home advantage, shots and halftime leads related to match outcomes.

Manchester City, Arsenal and Liverpool finished well ahead of the field on total points. Aston Villa and Newcastle both earned more points than Tottenham. The number of seasons each club played matters because promotion and relegation change how many matches a club can play.

- Follow a club's position and cumulative performance through a season. [Team Season Explorer](https://bmislock7.shinyapps.io/EPL_Project_Shiny_App_1/)
- Compare win, draw and loss rates by venue, halftime score and shot difference. [Match Outcomes Lab](https://bmislock7.shinyapps.io/EPL_Shiny_App_2/)

Bennett Mislock · University of Virginia · R, ggplot2, Plotly and Shiny. [Match data](https://football-data.co.uk/englandm.php)

![Total Premier League points across five seasons, led by Manchester City, Arsenal and Liverpool.](points-by-club.png)

To run the analysis, open R from the repository root and run `source("analysis.R")`. The script reads 1,900 matches from the five season files in [data/](data/), from `2021-22.csv` through `2025-26.csv`.

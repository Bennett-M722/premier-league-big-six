# What Determines Success in the Premier League?

Bennett Mislock

[Download the interactive HTML report](https://github.com/Bennett-M722/premier-league-big-six/raw/refs/heads/main/report.html) and open it in your browser to see the chart tooltips. The two Shiny apps are linked below.

## Introduction — The Premier League’s Uneven Playing Field

I am a very big fan of the English Premier League (or EPL), which is one of the most popular soccer leagues in the world. The English Premier League is a 20-club competition in which teams earn three points for a win, one for a draw and zero for a loss. The Premier League does not have “playoffs”, but the team with the most points at the end of the season is crowned champion, and the three teams with the least amount of points are relegated and replaced. “Success” is determined by how many points a team has and how high it finishes in the league standings. Not all clubs enter the competition with the same resources, histories, or expectations.

In the Premier League, there is a group of clubs known as the “Big Six”, namely Arsenal, Chelsea, Liverpool, Manchester City, Manchester United, and Tottenham. These clubs are much more popular than the rest of the clubs in the EPL, and have had more success than the rest of the teams in the EPL. According to an article by Deloitte, “The ‘big six’ clubs…account[ed] for almost three-quarters (73%) of clubs’ collective commercial revenue (in 2026).” This project examines whether the “Big Six” have truly had the most success in the EPL. The project also seeks to answer these questions: across five completed seasons, which clubs consistently earned points, and which observable match statistics distinguish stronger performances?

All visualizations in this project draw on Football-Data.co.uk match results from 2021–22 through 2025–26. The analysis moves from league-wide comparisons to individual match patterns and interactive club investigations. Additionally, The visualizations describe associations rather than demonstrating causal effects.

## Part I — Who Wins?

### Who Earned the Most Premier League Points?

Have the Big Six clubs accumulated the most points across these five Premier League seasons? This graph compares the total points earned by each club from 2021–22 through 2025–26. It is important to note that clubs competing in fewer Premier League seasons have had fewer opportunities to accumulate points, which may contribute to differences in overall totals.

![Total points earned by each club across five seasons](points-by-club.png)

For the most part, the Big Six have dominated in terms of total points accumulated. Manchester City, Arsenal, and Liverpool each earned at least 80 more points than any club outside the Big Six over the five seasons. However, Aston Villa and Newcastle both earned more points than Tottenham, which shows that clubs outside the Big Six can still achieve considerable success.

While total points provide a good measure of long-term success, they do not tell the entire story. Looking at each club’s final league position across individual seasons can help us better understand which teams have performed consistently, which have improved or declined, and how promotion and relegation influence the league’s competitive landscape.

### Which Clubs Consistently Finish Near the Top?

Some clubs consistently finish near the top of the standings, while others experience fluctuations. This heat-map examines the final league positions of each club over the past five seasons, highlighting which teams have maintained their success and which have experienced various highs and lows.

![League finishes by club and season](figures/league-finishes.png)

Manchester City has had a long period of success, winning the Premier League three consecutive seasons from 2021–22 through 2023–24 and finishing in the top three in all five seasons. Sunderland was a particularly surprising high finisher, as they were just promoted in 2025 and finished the league in seventh place. This is particularly impressive given that promoted clubs often do poorly in the more challenging Premier League. Similarly, Bournemouth finishing in sixth place in 2025-26 was a surprise, well ahead of Big Six clubs Tottenham and Chelsea. Tottenham finished in seventeenth two seasons in a row, which is very poor for a Big Six team. These results demonstrate that although clubs like Manchester City and Arsenal have maintained long periods of success, smaller clubs can still outperform expectations, and even established clubs can struggle any given year.

Now that we have seen which teams have had success and how their performances have changed over the past five seasons, we will explore match driven statistics and more specific determinants of success.

## Part II — What Happens on the Pitch?

### Does Playing at Home Increase a Team’s Chances of Winning?

One factor that may influence a club’s success is home-field advantage. Playing at home allows teams to compete in a familiar stadium in front of thousands of their own supporters. But how much of an advantage does this actually provide? This dumbbell plot compares each club’s home and away win percentages over the past five seasons. Each team has two dots representing its home and away win percentages, connected by a line. The greater the distance between the dots, the larger the difference between the team’s performance at home and away.

![Home and away win rates by club](figures/home-and-away.png)

Some clubs have particularly big home field advantages, like Manchester United and Newcastle. Two of the smaller clubs, Watford and Ipswich, actually performed better away, which is a surprising result, although both clubs played fewer Premier League seasons than many of the other teams. Chelsea had a surprisingly small home field advantage. One might expect larger, more established clubs to benefit more from playing in front of their home supporters, but these results suggest that this is not necessarily the case. Overall, most clubs won a greater percentage of their matches at home, although the size of this advantage varied considerably.

While playing at home appears to be associated with winning more frequently, it is far from the only factor that contributes to a team’s success. Next, we will examine whether attacking performance is associated with scoring more goals.

### Does Taking More Shots Lead to More Goals?

Another factor that may influence a club’s success is its attacking performance. Generally, we would expect teams that score more goals to win more matches, but does taking more shots actually lead to more goals? This interactive Plotly graph explores the relationship between average shot attempts and goals scored per game. Each bubble represents a club in a particular season. The size of each bubble represents shots on target per game, with larger bubbles indicating more shots on target. By hovering over each bubble, readers can also view additional statistics such as shooting accuracy, points per game, and goals scored.

![Shots and goals per match for 100 club-seasons, with larger bubbles indicating more shots on target](figures/shots-and-goals.png)

Big Six clubs tend to average more shot attempts, shots on target, and goals scored per game than other clubs. Particularly successful teams, such as Manchester City in 2021–22 and Liverpool in 2023–24, generated high numbers of shots and goals. On the other hand, Norwich in 2021–22 and Southampton in 2024–25, both of which finished last in their respective seasons, had relatively low attacking output. The graph shows a clear positive relationship between shot attempts and goals scored. Additionally, teams with more shots on target generally appear to score more goals, suggesting that both the quantity and accuracy of shooting are important. These results indicate that attacking performance is closely associated with success, although taking more shots does not always guarantee more goals or wins.

## Part III — The Importance of Consistency

### How Does a Premier League Season Unfold?

So far, we have examined which clubs have been successful and some of the statistics associated with that success. However, another important factor is consistency throughout an entire season. Do successful clubs maintain strong performances throughout the year, or are they able to weather the storm through ups and downs? This animated graph compares Liverpool, Arsenal, Nottingham Forest, and Tottenham during the 2024–25 season. It tracks each club’s cumulative points relative to the league average after the same number of matches played. Teams above zero have accumulated more points than the average Premier League club, while teams below zero have accumulated fewer.

![Animated comparison of cumulative points during a season](figures/season-progress.gif)

All of these teams started out accumulating more points than average until match 15, when Tottenham fell below league average. Liverpool and Arsenal consistently performed above the league average, gradually separating themselves from much of the competition. Nottingham Forest also maintained a strong performance despite not being part of the traditional Big Six. Although even successful teams experience stretches of weaker results, they typically maintain strong performance throughout the entire season. Long periods of stagnation or poor play, like Tottenham had from match 16 to 23 to the end, can be hard to salvage. This suggests that sustained success depends not just on winning individual matches, but on consistently earning points throughout the season.

### Explore a Club’s Journey

While the previous animation compared four clubs during a single season, the following interactive Shiny app allows readers to explore the performances of every Premier League club across all five seasons. Readers can select individual clubs and seasons to examine how their league position, cumulative points, goals, and shots change throughout the year. This allows us to investigate whether successful teams maintain their performance throughout a season, or whether fluctuations in their results lead to changes in their position in the standings.

**[Open the Team Season Explorer in a separate tab](https://bmislock7.shinyapps.io/EPL_Project_Shiny_App_1/)**

Similar to the previous animation, this Shiny app demonstrates the importance of consistency throughout a Premier League season. Teams that finish near the top of the standings generally maintain strong performances throughout the year. On the other hand, mid-table teams often experience greater fluctuations in their league position, moving up and down the standings as they alternate between stronger and weaker stretches of results. For example, if we compare Chelsea 2025-26 to Arsenal 2025-26, Arsenal stayed at the top nearly all season, whereas Chelsea fluctuated throughout the season and ended up finishing mid table at tenth. Overall, these patterns suggest that sustained performance is an important characteristic of successful Premier League clubs.

## Part IV — Why Do Individual Matches End Differently?

### How Often Does a Halftime Lead Turn Into a Win?

Having explored the importance of consistency across an entire season, we can now look at what happens within individual matches. Specifically, how much does a team’s position at halftime influence the final result? The visualization on the left is an alluvial diagram showing how matches progress from halftime to full-time outcomes. The width of each flow represents the number of matches that ended in a particular result. The chart on the right provides the corresponding percentages, making it easier to compare outcomes. Importantly, both visualizations are from the home team’s perspective, examining how often home teams win, draw, or lose after leading, tying, or trailing at halftime.

![Full-time outcomes by halftime result](figures/halftime-outcomes.png)

Home teams leading at halftime went on to win 75.3% of their matches, showing the importance of establishing an early lead. However, comebacks are not impossible. Home teams trailing at halftime managed to win 12.2% of their matches, compared to just 7.9% of matches in which the home team led at halftime but ultimately lost. Interestingly, home teams tied at halftime were also more likely to win (36.5%) than lose (28.8%). Overall, these results suggest that a team’s position at halftime is strongly associated with its chances of winning, although a halftime lead does not guarantee victory and teams can still recover from an early deficit.

### What Match Conditions Are Associated With Winning?

Our final Shiny app allows readers to explore how different match conditions are associated with winning, drawing, or losing. Readers can filter matches by season, home or away perspective, halftime status, and shot differential. The app then compares the outcome percentages for matches meeting the selected conditions with those of a reference group that includes all shot differentials. This allows us to investigate how shooting performance relates to match outcomes, and whether this relationship changes depending on the circumstances of a match.

**[Open the Match Outcomes Lab in a separate tab](https://bmislock7.shinyapps.io/EPL_Shiny_App_2/)**

The Shiny app reveals a strong relationship between shot differential and match outcomes. Teams that substantially outshoot their opponents generally have much higher win percentages than teams that attempt fewer shots. Interestingly, this relationship remains apparent even when examining only matches that were tied at halftime. Among these matches, teams that finish with significantly more shots than their opponents are much more likely to win than teams that are outshot. Generating attacking opportunities is closely associated with success, even when neither team has established a lead by halftime. This visualization reinforces the importance of attacking performance.

## Conclusion

The Premier League has long been dominated by the Big Six, and our analysis of the past five seasons largely reinforces this narrative. Historically successful clubs tend to accumulate more points and consistently finish near the top of the standings. However, this dominance is far from guaranteed. Clubs such as Aston Villa, Newcastle, and Nottingham Forest have shown that teams outside the Big Six can compete at a high level, while historically successful clubs like Tottenham have recently experienced disappointing seasons. These exceptions show that reputation and resources alone do not guarantee success.

One of the most important findings from this analysis is the significance of consistency. Great teams do not simply win individual matches or experience occasional stretches of strong performances. Instead, they pick up points throughout an entire season, avoiding prolonged periods of stagnation. Our match-level visualizations also revealed several factors associated with success. Most clubs win more frequently at home than away, although this advantage varies considerably by team. Additionally, teams that generate more shots and shots on target tend to score more goals, while teams that substantially outshoot their opponents are more likely to win.

Ultimately, what separates Premier League winners from the rest is not simply historical prestige or any single statistic, but the ability to sustain strong performances throughout an entire season. This is also a key part of what makes the Premier League so compelling to me: every match matters, unexpected teams can outperform expectations, and even the most established clubs must continually prove themselves on the pitch every week.

## Data and Sources

- [Football-Data.co.uk — England/Premier League results](https://www.football-data.co.uk/englandm.php). Match-level data for five seasons, 2021–22 through 2025–26.

- [https://www.deloitte.com/uk/en/services/consulting/research/annual-review-of-football-finance-premier-league-clubs.html](https://www.deloitte.com/uk/en/services/consulting/research/annual-review-of-football-finance-premier-league-clubs.html) (cited in the introduction)

- AI prompts and disclosures are included in the third submission file

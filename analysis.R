# I want to specify at the beginning, all of my coding was done in an RMD file before I realized we needed to submit a .R file, 
# so everything has been transferred from there. If there are any issues, I can resubmit with the RMD file.
# This .R file goes in order of graphs in the report, and all of the shiny app code is in here too.

library(tidyverse)
library(plotly)
library(lubridate)
library(gganimate)
library(gifski)
library(ggalluvial)
library(patchwork)
library(shiny)

# Cleaning Data and Creating Relevant Data frames
# First, let's load all of our data and create a data frame with all of our observations. 
# We also only keep the relevant variables from our original csv files.

Season_25_26 <- read.csv("data/2025-26.csv")
Season_24_25 <- read.csv("data/2024-25.csv")
Season_23_24 <- read.csv("data/2023-24.csv")
Season_22_23 <- read.csv("data/2022-23.csv")
Season_21_22 <- read.csv("data/2021-22.csv")


# STEP 1: Put all five seasons into one list
seasons <- list(
  "2021-22" = Season_21_22,
  "2022-23" = Season_22_23,
  "2023-24" = Season_23_24,
  "2024-25" = Season_24_25,
  "2025-26" = Season_25_26
)

# STEP 2: Select the variables we need
keep_cols <- c(
  "Date", "HomeTeam", "AwayTeam",
  "FTHG", "FTAG", "FTR",
  "HTHG", "HTAG", "HTR",
  "HS", "AS", "HST", "AST",
  "HC", "AC", "HF", "AF",
  "HY", "AY", "HR", "AR", "Referee"
)

matches <- bind_rows(
  Season_21_22 %>% mutate(Season = "2021-22"),
  Season_22_23 %>% mutate(Season = "2022-23"),
  Season_23_24 %>% mutate(Season = "2023-24"),
  Season_24_25 %>% mutate(Season = "2024-25"),
  Season_25_26 %>% mutate(Season = "2025-26")
) %>%
  select(all_of(keep_cols), Season)

dim(matches)
glimpse(matches)
matches %>% count(Season)


# Next, We will calculate total points for each team, in order to create our first graph: 

# Create a dataset with one row per team per match
team_matches <- bind_rows(
  
  # Home teams
  matches %>%
    transmute(
      Season,
      Date,
      Team = HomeTeam,
      Opponent = AwayTeam,
      Venue = "Home",
      GoalsFor = FTHG,
      GoalsAgainst = FTAG,
      ShotsFor = HS,
      ShotsAgainst = AS,
      ShotsOnTargetFor = HST,
      Points = case_when(
        FTR == "H" ~ 3,
        FTR == "D" ~ 1,
        TRUE ~ 0
      )
    ),
  
  # Away teams
  matches %>%
    transmute(
      Season,
      Date,
      Team = AwayTeam,
      Opponent = HomeTeam,
      Venue = "Away",
      GoalsFor = FTAG,
      GoalsAgainst = FTHG,
      ShotsFor = AS,
      ShotsAgainst = HS,
      ShotsOnTargetFor = AST,
      Points = case_when(
        FTR == "A" ~ 3,
        FTR == "D" ~ 1,
        TRUE ~ 0
      )
    )
)


# We also will calculate a season standings table:
league_table <- team_matches %>%
  group_by(Season, Team) %>%
  summarise(
    Played = n(),
    Points = sum(Points),
    GF = sum(GoalsFor),
    GA = sum(GoalsAgainst),
    .groups = "drop"
  ) %>%
  mutate(
    GD = GF - GA,
    
    # Account for 2023-24 point deductions
    Deduction = case_when(
      Season == "2023-24" & Team == "Everton" ~ 8,
      Season == "2023-24" & Team == "Nott'm Forest" ~ 4,
      TRUE ~ 0
    ),
    TablePoints = Points - Deduction
  ) %>%
  group_by(Season) %>%
  arrange(
    desc(TablePoints),
    desc(GD),
    desc(GF),
    .by_group = TRUE
  ) %>%
  mutate(Position = row_number()) %>%
  ungroup()

# Finally, We create a new dataframe, total_points, which uses our league table to count how many points each EPL 
# team has over the past 5 seasons

big_six <- c("Arsenal", "Chelsea", "Liverpool",
             "Man City", "Man United", "Tottenham")

total_points <- league_table %>%
  group_by(Team) %>%
  summarise(
    TotalPoints = sum(Points),
    SeasonsPlayed = n(),
    .groups = "drop"
  ) %>%
  mutate(
    Group = if_else(Team %in% big_six, "Big Six", "Other clubs")
  )


# Graph 1: Total Points per Club
plot1 <- ggplot(total_points, aes(x = TotalPoints, y = reorder(Team, TotalPoints), fill = Group)) +
  geom_col(width = 0.7) +
  geom_text(
    aes(label = paste0(TotalPoints, " (", SeasonsPlayed, " seasons)")),
    hjust = -0.1,
    size = 5
  ) +
  scale_fill_manual(values = c(
    "Big Six" = "#1F6883",
    "Other clubs" = "#BAC6CE"
  )) +
  
  scale_x_continuous(expand = expansion(mult = c(0, 0.3))) +
  labs(
    title = "Who Earned the Most Premier League Points?",
    subtitle = "2021-22 through 2025-26",
    x = "Total Points",
    y = NULL,
    fill = NULL,
    caption = "Source: Football-Data.co.uk | Points earned from match results"
  ) +
  
  theme_minimal() +
  theme(legend.position = "top",
        panel.grid.major.y = element_blank(),
        
        plot.title = element_text(size = 20, face = "bold"),
        plot.subtitle = element_text(size = 16),
        axis.title.x = element_text(size = 16),
        axis.text.x = element_text(size = 13),
        axis.text.y = element_text(size = 13),
        legend.text = element_text(size = 15))


plot1

ggsave("graph1_total_points.png",
       plot1, width = 11, height = 10, dpi = 300)


# Graph 2: League Position Heatmap
# Preparing the heatmap data

# Rank teams by number of top-six finishes
team_order <- league_table %>%
  group_by(Team) %>%
  summarise(
    TopSix = sum(Position <= 6),
    AvgPosition = mean(Position),
    .groups = "drop"
  ) %>%
  arrange(desc(TopSix), AvgPosition) %>%
  pull(Team)

# Prepare heatmap data
heatmap_data <- league_table %>%
  select(Season, Team, Position) %>%
  complete(Team, Season) %>%
  mutate(
    Team = factor(Team, levels = rev(team_order)),
    Season = factor(Season, levels = names(seasons)),
    Finish = case_when(
      is.na(Position) ~ "Not in EPL",
      Position <= 6 ~ "Top 6",
      Position >= 18 ~ "Relegation",
      TRUE ~ "7th-17th"
    )
  )

# The graph itself
plot2 <- ggplot(heatmap_data, aes(x = Season, y = Team, fill = Finish)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(
    aes(label = if_else(is.na(Position), "-", as.character(Position))),
    size = 4
  ) +
  
  scale_fill_manual(
    values = c(
      "Top 6" = "cornflowerblue",
      "7th-17th" = "khaki",
      "Relegation" = "salmon",
      "Not in EPL" = "grey80"
    ),
    breaks = c("Top 6", "7th-17th",
               "Relegation", "Not in EPL")) +
  labs(
    title = "Which Clubs Consistently Finish Near the Top?",
    subtitle = "Premier League finishing positions, 2021-22 through 2025-26",
    x = "Season",
    y = NULL,
    fill = NULL,
    caption = "Source: Football-Data.co.uk") +
  
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    legend.position = "top",
    plot.title = element_text(size = 20, face = "bold"),
    plot.subtitle = element_text(size = 15),
    axis.text.x = element_text(size = 12, face = "bold"),
    axis.text.y = element_text(size = 12),
    legend.text = element_text(size = 12)
  )

plot2

ggsave("graph2_position_heatmap.png",
       plot2, width = 11, height = 10, dpi = 300)



# Graph 3: Home vs Away Win Percentages
# Calculate home and away win percentages for each team
home_advantage <- team_matches %>%
  group_by(Team, Venue) %>%
  summarise(
    WinPct = mean(Points == 3) * 100,
    .groups = "drop"
  ) %>%
  group_by(Team) %>%
  mutate(
    Advantage = WinPct[Venue == "Home"] -
      WinPct[Venue == "Away"]
  ) %>%
  ungroup()

team_matches %>%
  group_by(Venue) %>%
  summarise(
    WinPct = mean(Points == 3) * 100
  )

# The Actual Graph:
plot3 <- ggplot(home_advantage,
                aes(x = WinPct,
                    y = reorder(Team, Advantage))) +
  geom_line(aes(group = Team), color = "grey65", linewidth = 1) +
  geom_point(aes(color = Venue), size = 3.5) +
  scale_color_manual(
    values = c("Home" = "steelblue",
               "Away" = "coral"),
    breaks = c("Home", "Away")
  ) +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title = "Does Playing at Home Increase a Team's Chance of Winning?",
    subtitle = "Home vs. away win percentages, 2021-22 through 2025-26",
    x = "Win Percentage",
    y = NULL,
    color = NULL,
    caption = "Source: Football-Data.co.uk"
  ) +
  theme_minimal() +
  theme(
    legend.position = "top",
    panel.grid.major.y = element_blank(),
    plot.title = element_text(size = 20, face = "bold"),
    plot.subtitle = element_text(size = 15),
    axis.title.x = element_text(size = 15),
    axis.text.x = element_text(size = 12),
    axis.text.y = element_text(size = 11),
    legend.text = element_text(size = 13)
  )

plot3

ggsave("graph3_dumbbell_plot.png",
       plot3, width = 11, height = 10, dpi = 300)


# Graph 4: Do more shots translate to more wins?
# Calculate attacking statistics for each team-season
shooting_data <- team_matches %>%
  group_by(Season, Team) %>%
  summarise(
    ShotsPerMatch = mean(ShotsFor),
    ShotsOnTargetPerMatch = mean(ShotsOnTargetFor),
    GoalsPerMatch = mean(GoalsFor),
    PointsPerGame = mean(Points),
    ShotAccuracy = 100 * sum(ShotsOnTargetFor) / sum(ShotsFor),
    .groups = "drop"
  ) %>%
  mutate(
    Group = if_else(Team %in% big_six,
                    "Big Six", "Other clubs"))

# Plotly Plot
plot4 <- plot_ly(
  shooting_data,
  x = ~ShotsPerMatch,
  y = ~GoalsPerMatch,
  size = ~ShotsOnTargetPerMatch,
  color = ~Group,
  colors = c("cornflowerblue", "khaki"),
  sizes = c(5, 60),
  type = "scatter",
  mode = "markers",
  text = ~paste0(
    "<b>", Team, " (", Season, ")</b>",
    "<br>Shots per Match: ", round(ShotsPerMatch, 1),
    "<br>Shots on Target: ", round(ShotsOnTargetPerMatch, 1),
    "<br>Shot Accuracy: ", round(ShotAccuracy, 1), "%",
    "<br>Goals per Match: ", round(GoalsPerMatch, 2),
    "<br>Points per Game: ", round(PointsPerGame, 2)
  ),
  hoverinfo = "text"
) %>%
  layout(
    title = "Does Taking More Shots Lead to More Goals?",
    xaxis = list(title = "Average Shots Attempted per Match"),
    yaxis = list(title = "Average Goals Scored per Match")
  )

plot4

saveRDS(plot4, "graph4_plotly.rds")


# Animated Visualization (Graph 5), team performance of 4 teams over a given season (use this graph to talk about consistency)
animation_matches <- team_matches
animation_matches$Date <- dmy(animation_matches$Date)


# Calculate cumulative points for all 20 clubs
season_data <- animation_matches %>%
  filter(Season == "2024-25") %>%
  arrange(Team, Date) %>%
  group_by(Team) %>%
  mutate(
    MatchNumber = row_number(),
    CumPoints = cumsum(Points)
  ) %>%
  ungroup()

# Calculate league average after each match number
league_average <- season_data %>%
  group_by(MatchNumber) %>%
  summarise(
    AvgPoints = mean(CumPoints),
    .groups = "drop"
  )

# Compare selected teams to league average
animation_data <- season_data %>%
  left_join(league_average, by = "MatchNumber") %>%
  filter(Team %in% c(
    "Liverpool", "Arsenal",
    "Nott'm Forest", "Tottenham"
  )) %>%
  mutate(
    PointsAboveAvg = CumPoints - AvgPoints)


# The Animated Plot
plot5 <- ggplot(
  animation_data,
  aes(x = MatchNumber,
      y = PointsAboveAvg,
      color = Team,
      group = Team)
) +
  geom_hline(
    yintercept = 0,
    color = "grey60",
    linetype = "dashed"
  ) +
  geom_line(linewidth = 1.5) +
  scale_color_manual(values = c(
    "Liverpool" = "mediumpurple4",
    "Arsenal" = "steelblue",
    "Nott'm Forest" = "forestgreen",
    "Tottenham" = "yellow2"
  )) +
  scale_x_continuous(breaks = seq(0, 38, 5)) +
  labs(
    title = "Who Pulled Away from the Pack?",
    subtitle = "2024-25 Season | Match {round(frame_along)}",
    x = "Matches Played",
    y = "Points Above / Below League Average",
    color = NULL,
    caption = "Source: Football-Data.co.uk"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(size = 20, face = "bold"),
    plot.subtitle = element_text(size = 15),
    axis.title = element_text(size = 14),
    legend.text = element_text(size = 12)
  ) +
  transition_reveal(MatchNumber)

plot5


animation5 <- animate(
  plot5,
  nframes = 100,
  fps = 10,
  width = 1000,
  height = 650,
  end_pause = 15,
  renderer = gifski_renderer()
)

anim_save("graph5_points_race.gif", animation5)


# Shiny App 1 (Graph 6), comparing performance metrics by team and season
# First we need to save the data frames we have already created

saveRDS(list(matches = matches,
       team_matches = team_matches,
       league_table = league_table),
  "epl_data.rds")


## First we create a database which calculates weekly standings for every team 

# Load our existing data
data <- readRDS("epl_data.rds")

matches <- data$matches
team_matches <- data$team_matches
league_table <- data$league_table

# Convert dates to the Date class
team_matches$Date <- dmy(team_matches$Date)

# Number weeks from the beginning of each season
team_matches <- team_matches %>%
  group_by(Season) %>%
  mutate(Week = floor(as.numeric(Date - min(Date)) / 7) + 1) %>%
  ungroup()

# Calculate weekly league standings
weekly_table <- team_matches %>%
  group_by(Season, Team, Week) %>%
  summarise(
    Pts = sum(Points),
    GF = sum(GoalsFor),
    GA = sum(GoalsAgainst),
    Shots = sum(ShotsFor),
    Played = n(),
    .groups = "drop") %>%
  group_by(Season) %>%
  complete(Team, Week,
           fill = list(Pts = 0, GF = 0, GA = 0,Shots = 0, Played = 0)) %>%
  
  ungroup() %>%
  group_by(Season, Team) %>%
  arrange(Week, .by_group = TRUE) %>%
  mutate(CumPoints = cumsum(Pts),
         CumGF = cumsum(GF),
         CumGA = cumsum(GA),
         CumShots = cumsum(Shots),
         CumPlayed = cumsum(Played),
         GD = CumGF - CumGA) %>%
  ungroup() %>%
  group_by(Season, Week) %>%
  arrange(desc(CumPoints), desc(GD),
          desc(CumGF), Team, .by_group = TRUE) %>%
  mutate(Position = row_number()) %>%
  ungroup()


## Next we define the User Interface

ui <- fluidPage(
  
  titlePanel("Premier League Team Season Explorer"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "season", "Select Season:",
        choices = sort(unique(team_matches$Season)),
        selected = "2024-25"),
      
      selectInput(
        "club", "Select Club:",
        choices = sort(unique(team_matches$Team))),
      
      selectInput(
        "metric", "Select Performance Metric:",
        choices = c("League Position" = "Position",
                    "Cumulative Points" = "CumPoints",
                    "Goals Scored" = "CumGF",
                    "Shots Attempted" = "CumShots")),
      
      # Season summary underneath dropdowns
      tags$hr(),
      h3("Season Summary"),
      tableOutput("summary")),
    
    mainPanel(div(style = "background-color: lightblue;
                 padding: 15px;
                 text-align: center;",
                  
                  h3("Final League Position"),
                  h1(textOutput("final_position", inline = TRUE))),
              
              h3("Performance Throughout the Season"),
              plotOutput("trend", height = "400px"))))


## Finally we create the body of the app

server <- function(input, output, session) {
  
  # Update club choices when the season changes
  observeEvent(input$season, {
    clubs <- sort(unique(
      team_matches$Team[
        team_matches$Season == input$season]))
    
    updateSelectInput(
      session, "club",
      choices = clubs,
      selected = if (input$club %in% clubs) input$club else clubs[1])
  })
  
  
  # Display the selected team's final league position
  output$final_position <- renderText({
    
    final <- league_table %>%
      filter(Season == input$season,
             Team == input$club)
    
    req(nrow(final) == 1)
    
    paste0(final$Position, " / 20")
  })
  
  # Filter matches for selected club and season
  selected_matches <- reactive({
    req(input$club, input$season)
    
    team_matches %>%
      filter(Team == input$club,
             Season == input$season)
  })
  
  # Filter weekly standings for selected club
  selected_weeks <- reactive({
    req(input$club, input$season)
    
    weekly_table %>%
      filter(Team == input$club,
             Season == input$season,
             CumPlayed > 0) %>%
      arrange(Week)
  })
  
  # Season summary
  output$summary <- renderTable({
    
    d <- selected_matches()
    
    data.frame(
      Statistic = c("Points", "Wins", "Draws", "Losses",
                    "Goals For", "Goals Against"),
      Value = c(
        sum(d$Points),
        sum(d$Points == 3),
        sum(d$Points == 1),
        sum(d$Points == 0),
        sum(d$GoalsFor),
        sum(d$GoalsAgainst)))
  })
  
  # Main performance chart
  output$trend <- renderPlot({
    
    d <- selected_weeks()
    
    metric_label <- switch(
      input$metric,
      "Position" = "League Position",
      "CumPoints" = "Cumulative Points",
      "CumGF" = "Cumulative Goals",
      "CumShots" = "Cumulative Shots")
    
    p <- ggplot(
      d,
      aes(x = Week, y = .data[[input$metric]])) +
      geom_line(color = "steelblue", linewidth = 1.2) +
      geom_point(color = "steelblue", size = 2) +
      labs(
        title = paste(input$club, "-", input$season),
        x = "Week of Season",
        y = metric_label) +
      theme_minimal(base_size = 13) +
      theme(
        axis.text.y = element_text(size = 16),
        axis.text.x = element_text(size = 13),
        axis.title.y = element_text(size = 15),
        axis.title.x = element_text(size = 15))
    
    # Lower league positions are better
    if (input$metric == "Position") {
      p <- p + scale_y_reverse(
        limits = c(20, 1),
        breaks = c(1, 5, 10, 15, 20))}
    
    p})}

app1 <- shinyApp(ui, server)



# Graph 7 (comparing half time results with full time results, alluvial plot)
# Data Prep
flow_data <- matches %>%
  count(HTR, FTR, name = "Matches") %>%
  mutate(
    Halftime = recode(
      HTR,
      "H" = "Leading",
      "D" = "Tied",
      "A" = "Trailing"
    ),
    Fulltime = recode(
      FTR,
      "H" = "Win",
      "D" = "Draw",
      "A" = "Loss"
    ),
    Halftime = factor(Halftime, levels = c("Leading", "Tied", "Trailing")),
    Fulltime = factor(Fulltime, levels = c("Win", "Draw", "Loss"))
  )

flow_summary <- flow_data %>%
  group_by(Halftime) %>%
  mutate(
    Total = sum(Matches),
    Percentage = round(100 * Matches / Total, 1),
    Label = paste0(Percentage, "%")
  ) %>%
  ungroup()

# Actual Graph:
plot7_alluvial <- ggplot(
  flow_data,
  aes(axis1 = Halftime, axis2 = Fulltime, y = Matches)
) +
  geom_alluvium(
    aes(fill = Halftime),
    width = 0.28,
    alpha = 0.8
  ) +
  geom_stratum(
    width = 0.35,
    fill = "white",
    color = "grey40",
    linewidth = 1
  ) +
  geom_text(
    stat = "stratum",
    aes(label = after_stat(stratum)),
    size = 6
  ) +
  scale_fill_manual(
    values = c(
      "Leading" = "lightblue",
      "Tied" = "khaki",
      "Trailing" = "salmon"
    )
  ) +
  scale_x_discrete(
    limits = c("Halftime", "Full Time"),
    expand = c(0.08, 0.08)
  ) +
  labs(
    x = NULL,
    y = NULL,
    caption = "Source: Football-Data.co.uk | Home team's perspective"
  ) +
  theme_minimal(base_size = 14) +
  theme(
    legend.position = "none",
    panel.grid = element_blank(),
    axis.text.y = element_blank(),
    axis.ticks.y = element_blank(),
    axis.title.y = element_blank(),
    axis.text.x = element_text(size = 18, face = "bold"),
    plot.caption = element_text(size = 11),
    plot.margin = margin(10, 10, 10, 10)
  )

plot7_pct <- ggplot(
  flow_summary,
  aes(x = Fulltime, y = Halftime)
) +
  geom_tile(
    fill = "white",
    color = "grey70",
    linewidth = 0.8
  ) +
  geom_text(
    aes(label = Label),
    size = 6
  ) +
  scale_y_discrete(
    limits = c("Trailing", "Tied", "Leading")
  ) +
  labs(
    title = "Percentages",
    x = "Full Time",
    y = NULL
  ) +
  theme_minimal(base_size = 14) +
  theme(
    panel.grid = element_blank(),
    axis.text.x = element_text(size = 13, face = "bold"),
    axis.text.y = element_text(size = 13, face = "bold"),
    plot.title = element_text(size = 16, face = "bold", hjust = 0.5),
    axis.title.x = element_text(size = 15),
    plot.margin = margin(20, 10, 20, 10)
  )


plot7_alluvial <- plot7_alluvial +
  theme(plot.margin = margin(10, 40, 10, 10))

plot7_pct <- plot7_pct +
  theme(plot.margin = margin(10, 5, 10, 10))


combined_plot7 <- plot7_alluvial + plot7_pct +
  plot_layout(widths = c(3.2, 1.4)) +
  plot_annotation(
    title = "How Often Does a Halftime Lead Turn Into a Win?",
    subtitle = "Premier League match results, 2021-22 through 2025-26",
    theme = theme(
      plot.title = element_text(size = 18, face = "bold"),
      plot.subtitle = element_text(size = 15)
    )
  )

combined_plot7

ggsave("graph7_alluvial_and_chart.png",
       combined_plot7, width = 12, height = 8, dpi = 300)


# Graph 8: Shiny App 2 comparing match outcomes based on different metrics
# Load our existing data
data <- readRDS("epl_data.rds")
matches <- data$matches

# Create one observation for each team's perspective
outcomes <- bind_rows(
  
  # Home team perspective
  matches %>%
    transmute(
      Season,
      Venue = "Home",
      ShotDiff = HS - AS,
      Halftime = recode(HTR,
                        "H" = "Leading",
                        "D" = "Tied",
                        "A" = "Trailing"),
      Outcome = recode(FTR,
                       "H" = "Win",
                       "D" = "Draw",
                       "A" = "Loss")),
  
  # Away team perspective
  matches %>%
    transmute(
      Season,
      Venue = "Away",
      ShotDiff = AS - HS,
      Halftime = recode(HTR,
                        "H" = "Trailing",
                        "D" = "Tied",
                        "A" = "Leading"),
      Outcome = recode(FTR,
                       "H" = "Loss",
                       "D" = "Draw",
                       "A" = "Win"))) %>%
  mutate(
    Outcome = factor(Outcome,
                     levels = c("Win", "Draw", "Loss")))


outcomes <- outcomes %>%
  mutate(
    ShotCategory = case_when(
      ShotDiff <= -5 ~ "5+ fewer shots",
      ShotDiff < 0 ~ "1-4 fewer shots",
      ShotDiff == 0 ~ "Equal shots",
      ShotDiff < 5 ~ "1-4 more shots",
      ShotDiff >= 5 ~ "5+ more shots"))



# USER INTERFACE

ui <- fluidPage(
  
  titlePanel("Premier League Match Outcomes Lab"),
  
  sidebarLayout(
    
    sidebarPanel(
      selectInput(
        "season", "Select Season:",
        choices = c("All seasons",
                    sort(unique(outcomes$Season)))
      ),
      
      radioButtons(
        "venue", "Team Perspective:",
        choices = c("Home", "Away"),
        selected = "Home",
        inline = TRUE
      ),
      
      selectInput(
        "halftime", "Halftime Status:",
        choices = c("Any", "Leading",
                    "Tied", "Trailing")
      ),
      
      selectInput(
        "shot_category",
        "Shot Attempts Compared With Opponent:",
        choices = c(
          "5+ fewer shots",
          "1-4 fewer shots",
          "Equal shots",
          "1-4 more shots",
          "5+ more shots"
        ),
        selected = "5+ more shots"
      ),
      
      tags$hr(),
      
      h3("Outcome Percentages"),
      tableOutput("rates_table"),
      helpText("All = all shot differentials; Selected = chosen shot category."),
    ),
    
    mainPanel(
      h3("Observed Match Outcomes"),
      plotOutput("outcome_plot", height = "500px")
    )
  )
)


# SERVER
server <- function(input, output, session) {
  
  # Filter by season, venue, and halftime result
  baseline <- reactive({
    
    d <- outcomes %>%
      filter(Venue == input$venue)
    
    if (input$season != "All seasons") {
      d <- d %>%
        filter(Season == input$season)
    }
    
    if (input$halftime != "Any") {
      d <- d %>%
        filter(Halftime == input$halftime)
    }
    
    d
  })
  
  # Apply the shot differential slider
  
  selected <- reactive({
    baseline() %>%
      filter(ShotCategory == input$shot_category)
  })
  
  
  # Calculate observed outcome percentages
  
  rates <- reactive({
    
    bind_rows(
      baseline() %>%
        mutate(Group = "All shot differentials"),
      
      selected() %>%
        mutate(Group = "Selected shot category")
    ) %>%
      group_by(Group) %>%
      summarise(
        Matches = n(),
        Win = mean(Outcome == "Win"),
        Draw = mean(Outcome == "Draw"),
        Loss = mean(Outcome == "Loss"),
        .groups = "drop"
      )
  })
  
  # Show sample sizes
  output$sample_size <- renderText({
    paste0(
      "Selected: ", nrow(selected()),
      " matches | Reference: ", nrow(baseline()),
      " matches"
    )
  })
  
  # Stacked percentage chart
  output$outcome_plot <- renderPlot({
    
    validate(
      need(nrow(selected()) > 0,
           "No matches meet these conditions.")
    )
    
    plot_data <- rates() %>%
      pivot_longer(
        cols = c(Win, Draw, Loss),
        names_to = "Outcome",
        values_to = "Percentage"
      ) %>%
      mutate(
        Outcome = factor(
          Outcome,
          levels = c("Win", "Draw", "Loss")
        ),
        Group = factor(
          Group,
          levels = c("Selected shot category",
                     "All shot differentials")
        )
      )
    
    ggplot(plot_data,
           aes(x = Group, y = Percentage, fill = Outcome)) +
      geom_col(
        width = 0.6,
        position = position_stack(reverse = TRUE)
      ) +
      geom_text(
        aes(label = if_else(
          Percentage >= 0.05,
          scales::percent(Percentage, accuracy = 1),
          ""
        )),
        position = position_stack(vjust = 0.5, reverse = TRUE),
        size = 4
      ) +
      coord_flip() +
      scale_fill_manual(values = c(
        "Win" = "steelblue",
        "Draw" = "khaki",
        "Loss" = "salmon"
      )) +
      scale_y_continuous(labels = scales::percent) +
      labs(
        x = NULL,
        y = "Percentage of Matches",
        fill = NULL
      ) +
      theme_minimal(base_size = 14) +
      theme(
        legend.position = "bottom",
        panel.grid.major.y = element_blank()
      )
  })
  
  # Table with exact percentages
  
  output$rates_table <- renderTable({
    
    r <- rates()
    
    all <- r %>%
      filter(Group == "All shot differentials")
    
    selected <- r %>%
      filter(Group == "Selected shot category")
    
    validate(
      need(nrow(all) == 1 && nrow(selected) == 1,
           "No matches meet these conditions.")
    )
    
    data.frame(
      Statistic = c("Matches", "Win", "Draw", "Loss"),
      All = c(
        all$Matches,
        scales::percent(all$Win, accuracy = 0.1),
        scales::percent(all$Draw, accuracy = 0.1),
        scales::percent(all$Loss, accuracy = 0.1)
      ),
      Selected = c(
        selected$Matches,
        scales::percent(selected$Win, accuracy = 0.1),
        scales::percent(selected$Draw, accuracy = 0.1),
        scales::percent(selected$Loss, accuracy = 0.1)
      )
    )
    
  }, rownames = FALSE, width = "100%")
  
}

app2 <- shinyApp(ui, server)
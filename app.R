# title: Chicago Traffic Crash Injuries
# author: Zhiyou Liu
# date: 2026-08-08



library(shiny)
library(tidyverse)
library(lubridate)
library(DT)
library(plotly)
library(leaflet)

## How are weather, lighting, time of day, speed limit, and crash type
## related to whether a crash causes an injury?


crashes <- read_csv("Traffic_Crashes.csv", show_col_types = FALSE) |>
  rename_with(tolower) |>
  select(
    crash_date,
    posted_speed_limit,
    weather_condition,
    lighting_condition,
    first_crash_type,
    injuries_total,
    crash_hour,
    latitude,
    longitude
  ) |>
  mutate(
    crash_date = mdy_hms(crash_date),
    injury_crash = injuries_total > 0,
  ) |>
  filter(
    year(crash_date) >= 2021,
    year(crash_date) <= 2025,
    !is.na(injuries_total)
  )
  


ui <- fluidPage(
  titlePanel("Chicago Traffic Crash Dashboard"),
  sidebarLayout(
    sidebarPanel(
      dateRangeInput("date", "Date:", min(as.Date(crashes$crash_date)), max(as.Date(crashes$crash_date))),
      sliderInput("speed", "Speed Limit:",
                  min(crashes$posted_speed_limit, na.rm = TRUE),
                  max(crashes$posted_speed_limit, na.rm = TRUE),
                  range(crashes$posted_speed_limit, na.rm = TRUE)),
      selectInput("weather", "Weather:", c("All", sort(unique(crashes$weather_condition)))),
      selectInput("lighting", "Lighting:", c("All", sort(unique(crashes$lighting_condition)))),
      selectInput("type", "Crash Type:", c("All", sort(unique(crashes$first_crash_type))))
    ),
    
    mainPanel(
      tabsetPanel(
        tabPanel("Overview",
                 h3("Total Crashes"), textOutput("total"),
                 h3("Injury Crashes"), textOutput("injuries"),
                 h3("Injury Rate"), textOutput("rate")),
        
        tabPanel("Data Explorer",
                 h3("Crash Records"), DTOutput("table1"),
                 h3("Injury by Crash Type"), DTOutput("table2")),
        
        tabPanel("Results/Findings",
                 h3("Injury Rate by Hour of Day"), plotlyOutput("plot1"),
                 h3("Injury Rate by Posted Speed Limit"), plotlyOutput("plot2"),
                 leafletOutput("map", height = 500)),
        
        tabPanel("About the Project",
                 h3("Research Question:"),
                 p("How are weather, lighting, time of day, speed limit, and crash type related to whether a crash causes an injury?"),
                 h3("Data:"), p("Traffic Crashes - Crashes, from City of Chicago Data Portal"))
      )
    )
  )
)


server <- function(input, output) {
  
  filtered <- reactive({
    x <- crashes |>
      filter(as.Date(crash_date) >= input$date[1], as.Date(crash_date) <= input$date[2],
             posted_speed_limit >= input$speed[1], posted_speed_limit <= input$speed[2])
    
    if (input$weather != "All")
      x <- x |> filter(weather_condition == input$weather)
    
    if (input$lighting != "All")
      x <- x |> filter(lighting_condition == input$lighting)
    
    if (input$type != "All")
      x <- x |> filter(first_crash_type == input$type)
    
    x
  })
  
  output$total <- renderText(nrow(filtered()))
  output$injuries <- renderText(sum(filtered()$injury_crash))
  output$rate <- renderText(paste0(round(mean(filtered()$injury_crash) * 100, 1), "%"))
  
  output$table1 <- renderDT({
    filtered() |>
      select(crash_date, weather_condition, lighting_condition,
             posted_speed_limit, first_crash_type, injuries_total) |>
      datatable(filter = "top")
  })
  
  output$table2 <- renderDT({
    filtered() |>
      group_by(first_crash_type) |>
      summarise(
        crashes = n(),
        injury_crashes = sum(injury_crash),
        injury_rate = round(mean(injury_crash) * 100, 1)
      ) |>
      datatable()
  })
  
  output$plot1 <- renderPlotly({
    ggplotly(filtered() |>
               group_by(crash_hour) |>
               summarise(rate = mean(injury_crash) * 100) |>
               ggplot(aes(crash_hour, rate)) +
                geom_line() +
                geom_point() +
                labs(x = "Hour of Day (24H)", y = "Injury Rate %")
             )
  })
  
  output$plot2 <- renderPlotly({
    ggplotly(filtered() |>
               group_by(posted_speed_limit) |>
               summarise(n = n(), rate = mean(injury_crash) * 100) |>
               filter(n >= 100) |>
               ggplot(aes(posted_speed_limit, rate)) +
                geom_line() +
                geom_point() +
                labs(x = "Posted Speed Limit (With 100+ Crashes)", y = "Injury Rate %")
             )
  })
  
  output$map <- renderLeaflet({
    x <- filtered() |>
      filter(!is.na(latitude), !is.na(longitude), latitude != 0, longitude != 0)
    
    if (nrow(x) > 5000)
      x <- slice_sample(x, n = 5000)
    
    leaflet(x) |>
      addTiles() |>
      addCircleMarkers(
        lng = ~longitude,
        lat = ~latitude,
        radius = 3,
        popup = ~paste("Injuries:", injuries_total),
        clusterOptions = markerClusterOptions()
      )
  })
  
  
}


# Run the application 
shinyApp(ui, server)

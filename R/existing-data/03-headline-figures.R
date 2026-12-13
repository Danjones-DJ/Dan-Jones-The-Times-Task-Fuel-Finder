df = read_csv("dist/historical-petrol-price-ts.csv")


# Put the first and last weeks side by side
# This will have NA's
# Similarly, any stations that don't have a price in both the first and last weeks won't show up
# For this analysis I only want to include stations that have values in both the first and last weeks
# So, this is fine - as I want real average increase per stations
# Stations will have repeated prices in a week due to the time scale of the historic data
# So will summarise too.

# Filter to see absolute change since start of series
first_week = min(df$week)
last_week  = max(df$week)

df2 = df %>%
  filter(week == first_week | week == last_week) %>%
  group_by(site_id, week) %>%
  summarise(price = mean(price), .groups="drop") %>%
  mutate(period = if_else(week == last_week, "last", "first")) %>%
  select(-week) %>%
  pivot_wider(names_from = period, values_from = price) %>% 
  drop_na() %>%
  mutate("Change in pence" = last - first)

range(df2$`Change in pence`)

# See which has positive vs negative change
df2 %>% filter(`Change in pence` <= 0) 
df2 %>% filter(`Change in pence` > 0) 

# How many?
df2 %>% filter(`Change in pence` <= 0) %>% nrow()
df2 %>% filter(`Change in pence` > 0) %>% nrow()

df2 %>% filter(`Change in pence` <= 0) %>% summarise(mean_negative_change = mean(`Change in pence`))
df2 %>% filter(`Change in pence` > 0) %>% summarise(mean_positive_change = mean(`Change in pence`))

# # Maybe a plot to show dist of changes
# # Bar plot?
# ci = classInt::classIntervals(df2$`Change in pence`, n=10, style="jenks")

df2 %>% 
  summarise(
    mean_price_change = mean(`Change in pence`),
    max_price_change = max(`Change in pence`),
    min_price_change = min(`Change in pence`)
  )


# Headline figure: 50 L tank cost, then vs now, for petrol (no historic diesel data). This is the anchor and everything else hangs off it.
headline = df2 %>%
  summarise(
    stations = n(),
    avg_price_first = mean(first),
    avg_price_last  = mean(last)
  ) %>%
  mutate(
    tank_first  = round(avg_price_first * 50 / 100, 2),
    tank_last   = round(avg_price_last * 50 / 100, 2),
    tank_change = tank_last - tank_first
  )

# Save output
headline_text = paste0(
  "50L tank of unleaded (E10): £", headline$tank_first, " (w/c ", as.Date(first_week), ") vs £",
  headline$tank_last, " (w/c ", as.Date(last_week), "), +£", headline$tank_change,
  " (", round(100 * headline$tank_change / headline$tank_first, 1), "%)",
  " across ", headline$stations, " forecourts with prices in both weeks"
)

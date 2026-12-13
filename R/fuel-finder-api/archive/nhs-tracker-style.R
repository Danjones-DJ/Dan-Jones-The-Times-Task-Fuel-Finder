source("packages.R")

# Idea; average eprson wnats to know where their cheapest source of fuel is! county level league tables

# Load data
df = read_rds("data/fuelfinder-raw.rds")
uk_geo = st_read("data/uk-caua.geojson")

# Transform nice and steady
uk_geo = uk_geo %>% st_transform(27700) %>% select(CTYUA24NM)

df2 = df %>% 
  st_as_sf(coords = c("longitude", "latitude"), crs = 4326, remove = FALSE) %>%
  st_transform(st_crs(uk_geo)) %>%
  st_join(uk_geo, join = st_intersects)

df3 = df2 %>% filter(fuel_type %in% c("E10", "E5", "B7_STANDARD", "B7_PREMIUM")) %>%
  select(fuel_type, CTYUA24NM, price, trading_name, brand_name) %>%
  st_drop_geometry() %>%
  group_by(fuel_type, trading_name, CTYUA24NM) %>%
  summarise(average_price = mean(price)) %>%
  pivot_wider(names_from = fuel_type, values_from = average_price) 





# station_ranks = 
df4 = df3 %>%
  group_by(CTYUA24NM) %>%
  mutate(across(c(B7_PREMIUM, B7_STANDARD, E10, E5), min_rank, .names = "{.col}_rank")) %>%
  ungroup() %>%
  arrange(CTYUA24NM, E10_rank)

# Output table (ranks not prices)
df5 = df4 %>% 
  select(CTYUA24NM, trading_name, B7_PREMIUM_rank:E5_rank) %>%
  rename("City" = CTYUA24NM,
         "Petrol station" = trading_name,
         "Premium diesel rank" = B7_PREMIUM_rank,
         "Standard diesel rank" = B7_STANDARD_rank,
         "Unleaded petrol rank" = E10_rank,
         "Super unleaded petrol rank" = E5_rank
         )

df5

create_ranked_fuel able


write_csv(df5, "dist/ranked-fuel-prices-by-you.csv", na="")






# claude viz 


fuel_table <- r2d3(
  data       = df5,
  script     = "fuel_table.js",
  container  = "div",          # HTML table, not an SVG
  d3_version = 6,
  height     = 650,
  options    = list(
    default_area = "Aberdeen City",
    default_fuel = "Unleaded petrol rank"   # or "Super unleaded petrol rank", "Standard diesel rank", "Premium diesel rank"
  )
)

fuel_table

# To save as a standalone page:
# htmlwidgets::saveWidget(fuel_table, "fuel_table.html", selfcontained = TRUE)

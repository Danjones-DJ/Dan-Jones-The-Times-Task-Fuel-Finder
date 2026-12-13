# Goal of this script is to generate some headline figures from the data
# In the case of petrol, mainly just want to know the changes

# Load data from 01 script
df_raw = read_csv("dist/weekly-petrol-data.csv")

# Check recency/dates of data
range(df_raw$week) # Earliest week is W/C Feb 2nd 2026, latest week is W/C Sept 28th 2026
# Writing this code on 11th Dec, so historic data is out of date

# Very likely I can fill in the time since end of sept with fuel finder api, so... will do that

# Load/get latest ff data
# source("R/fuel-finder-api/run_ff.R")
ff_raw = read_csv("dist/fuel-finder-fueldata.csv")
# Clean/get in consistent format
ff = ff_raw %>%
  filter(fuel_type == "E10") %>% # historic data is just petrol
  mutate(week = floor_date(price_last_updated, unit = "week", week_start = 1)) %>% # same weekly format
  select(site_id = node_id, fuel_type, price, week, postcode, longitude, latitude) # rename join id to make life easier

# Filter historic data to be in same exact format to let me bind rows in a mo
weekly_petrol = df_raw %>%
  mutate(week = floor_date(datetime, unit = "week", week_start = 1)) %>%
  select(site_id, fuel_type, price, week, postcode, longitude=lon, latitude=lat) 

# Append(wrong word?) data
petrol_df = bind_rows(weekly_petrol, ff) 

# Create summary 
petrol_df_final = petrol_df %>%
  group_by(week, site_id) %>%
  summarise(price = mean(price), .groups = "drop") %>%
  group_by(week) %>%
  summarise("Average petrol price (pence)" = mean(price))  

# For datawrapepr area fill
petrol_df_final$helper = 125

# Filter and save each
write_csv(petrol_df, "dist/historical-petrol-price-ts.csv", na="")
message("Saved: dist/historical-petrol-price-ts.csv")

weekly_petrol_price = petrol_df_final %>% select(week, `Average petrol price (pence)`, helper)
write_csv(weekly_petrol_price, "dist/weekly-petrol-price_ts.csv", na="")
message("Saved: dist/weekly-petrol-price_ts.csv")










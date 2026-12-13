# Goal of this code is to load and handle the data as provided.

# Load data
e10 = read_csv("data/e10.csv")
stations = read_csv("data/stations.csv")

# # Do some quick data cleanliness checks
# View(e10)
# # Data in long form
# View(stations)
# # Data in wide format

# skim(e10)
# # Date ranges from 1964... to 2026-10-01
# # Price ranges from 1.30 to 1000 -> Clearly some data issues
# # 100% complete rate :)
# 
# 
# skim(stations)
# # Not 100% complete rate
# # Additional info for each station
# # The important info is all there (id, trading_name, long/lat, and motorway and supermarket binary vars)
# # Assuming the long/lat and postcode info are correct then the NAs seem insignif

# Cleaning
# Align the e10 data with the data from email - mentioned data goes back to Feb 2026
# Filter those that are before this using datetime
e10_clean = e10 %>% filter(datetime >= ymd_hms("2026-01-01 00:00:00"))

# skim(e10_clean)
# # Date/time period looks better, but still issues with price

# plot(e10_clean$price) 
# # Notice a single value at 1000, lots of values close to 0
# # Data has 347k rows, so cost of dropping sus rows should be minimal
# # Could assume that the data close to 0 is inputted in £ by mistake

# nrow(e10_clean) # 347608
# nrow(e10_clean %>% filter(price < 400 & price > 100)) # 347496

# Feel confident in this amount of data post filter so will actively not make the (likely reasonable) assumption of £ input


# Happy with this (for now) 
e10_clean_filtered = e10_clean  %>%
  filter( price < 400 & price > 100) %>% # Remove suspiciously high or low values as above
  arrange(datetime) # Easier on my eyes in console

# Now to smooth / aggregate info a bit will use weeks instead of days
# Absolutely could use days or even hours, and maybe in a dash would be nice to do hourly petrol price (Definitely poss. with fuel finder)

E10 = e10_clean_filtered %>%
  mutate(week = floor_date(datetime, unit = "week", week_start = 1)) %>% # week start = 1 = monday (2 = tues, 3 = weds etc)
  filter(week >= ymd_hms("2026-02-01 00:00:00")) %>% # Run this filter again just to be sure as probably have data from last week of jan
  left_join(stations %>% select(site_id, trading_name, motorway, supermarket, postcode, lat, lon), by = join_by(site_id)) # Join

# Save
write_csv(E10, "dist/weekly-petrol-data.csv", na="")
message("Saved cleaned E10 data @: dist/weekly-petrol-data.csv")











source("packages.R")
source("R/fuel-finder-api/fetch_all_stations.R")
source("R/fuel-finder-api/fetch_all_prices.R")

# Get stations
st = fetch_all_stations()
# Get prices
pr = fetch_all_prices()

# Join
# left_join(pr, st) %>% skim()


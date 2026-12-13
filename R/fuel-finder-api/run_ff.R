source("packages.R")
source("R/fuel-finder-api/set_params.R")
source("R/fuel-finder-api/fetch_all_stations.R")
source("R/fuel-finder-api/fetch_all_prices.R")
source("R/fuel-finder-api/run_merge_map.R")
source("R/fuel-finder-api/create_ranked_fuel.R")
source("R/fuel-finder-api/merge_station_prices.R")

# When writing these functions, because of time limit for task I did not add the
# functionality of only add "new" data when scraping, but by the nature of fuel prices / this api, 
# a fresh scrape isn't too intensive. 

# Make flourish map
fmap = run_merge_map()

# Make ranked prices table
frank = created_ranked_fuel()

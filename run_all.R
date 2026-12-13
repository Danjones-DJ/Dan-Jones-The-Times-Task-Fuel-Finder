source("packages.R")
source("R/fuel-finder-api/run_ff.R")
source("R/existing-data/run_historic_data_analysis.R")


# Outputs from API call

# dist/[date]-fuel-finder-flourish-map.csv
# Mean fuel price per county/UA, using each station's latest price
# Uses "Premium diesel", "Standard diesel", "Unleaded petrol", "Super unleaded petrol" / pence per litre
# For a Flourish projection map (counties/UAs)

# dist/ranked-fuel-prices-by-you.csv
# One row per station: price for each of the 4 fuel types and its rank within its county/UA (1 = cheapest)
# Uses pence per litre and a rank. Stations missing any of the 4 fuels dropped
# For Datawrapper table ranking table

# dist/ranked-petrol-prices-by-you.csv
# One row per station: unleaded petrol price only, with county/UA
# Uses "Unleaded petrol (pence)" / pence per litre
# For Datawrapper table ranking table

# Outputs from historical data provided
# dist/weekly-petrol-price_ts.csv
# Average E10 petrol price per week (mean of all price readings in that week)
# Uses "Average petrol price (pence)" / pence per litre;

message(headline_text)
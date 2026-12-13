# Get stations
st = fetch_all_stations()

# Get prices
pr = fetch_all_prices()

# Merge 
FuelFinder_raw = left_join(pr, st, by = join_by(node_id))

# Save to dist
write_csv(FuelFinder_raw, "dist/fuel-finder-fueldata.csv")

message("Fuel finder current data saved to dist/fuel-finder-fueldata.csv")
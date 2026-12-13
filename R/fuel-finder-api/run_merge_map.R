run_merge_map = function(
    postcode_lookup = read_rds("data/uk_counties.rds") %>% distinct(postcode_join, .keep_all = TRUE),
    flourish_boundaries = read_csv("data/boundaries_flourish.csv"),
    FuelFinder_raw = read_csv("dist/fuel-finder-fueldata.csv")
) {
  # Join boundaries
  FuelFinder_Flourish = FuelFinder_raw %>%
    mutate(postcode_join = gsub("\\s+", "", toupper(postcode))) %>%
    left_join(postcode_lookup, by = "postcode_join") %>%
    left_join(flourish_boundaries %>% rename("flourish_id" =ID)) %>%
    mutate(week = floor_date(price_last_updated, unit = "week", week_start = 1))
  
  
  FuelFinder_Flourish_Final = FuelFinder_Flourish %>%
    group_by(flourish_id, fuel_type, Name) %>%
    summarise(mean_price = mean(price)) %>%
    pivot_wider(names_from = fuel_type, values_from = mean_price) %>%
    rename(
      "Premium diesel" = B7_PREMIUM,
      "Standard diesel" = B7_STANDARD,
      "Unleaded petrol" = E10,
      "Super unleaded petrol" = E5
    ) %>%
    select(-HVO, -B10)
  
  latestDate = max(FuelFinder_Flourish$week)
  file_name = paste0("dist/", latestDate, "-fuel-finder-flourish-map.csv")
  # Save as csv to dist, easy open in Flourish
  write_csv(FuelFinder_Flourish_Final, file_name, na="")
  message("Saved Flourish-ready fuel-finder output at: ", file_name)
  return(FuelFinder_Flourish_Final)
}
  
  




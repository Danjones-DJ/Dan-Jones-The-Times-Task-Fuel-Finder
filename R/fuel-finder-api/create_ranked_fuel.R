created_ranked_fuel = function(
    df = read_csv("dist/fuel-finder-fueldata.csv"),
    uk_geo = st_read("data/uk-caua.geojson")
) {
  # Transform co-ord system to match
  uk_geo = uk_geo %>% st_transform(27700) %>% select(CTYUA24NM)
  
  # Add week each price was last updated (not used to filter)
  df = df %>%
    mutate(week = floor_date(price_last_updated, unit = "week", week_start = 1)) 
  
  # Ditto, and then filter using long/lat such that we only keep the points within the given counties and ua
  df2 = df %>% 
    st_as_sf(coords = c("longitude", "latitude"), crs = 4326, remove = FALSE) %>%
    st_transform(st_crs(uk_geo)) %>%
    st_join(uk_geo, join = st_intersects)
  
  # Then filter/select only whats needed
  df3 = df2 %>% filter(fuel_type %in% c("E10", "E5", "B7_STANDARD", "B7_PREMIUM")) %>%
    select(node_id, fuel_type, CTYUA24NM, price, trading_name, brand_name, postcode) %>%
    st_drop_geometry() 
  
  # Format such that 1 row = 1 station, it's county/au, and 4x fuel types
  df4 = df3 %>%
    group_by(fuel_type, node_id, trading_name, postcode, CTYUA24NM) %>%
    summarise(average_price = mean(price), .groups = "drop") %>%
    pivot_wider(names_from = fuel_type, values_from = average_price) 
  
  # Create rankings for each WITHIN each county/ua (not overall uk)
  df5 = df4 %>%
    group_by(CTYUA24NM) %>%
    mutate(across(c(B7_PREMIUM, B7_STANDARD, E10, E5), min_rank, .names = "{.col}_rank")) %>%
    ungroup() %>%
    arrange(CTYUA24NM, E10_rank)
  
  # Output table (ranks not prices)
  df6 = df5 %>%
    select(-node_id) %>%
    rename("CUA" = CTYUA24NM,
           "Petrol station" = trading_name,
           "Postcode" = postcode,
           # Prices
           "Premium diesel (pence)" = B7_PREMIUM, 
           "Standard diesel (pence)" = B7_STANDARD, 
           "Unleaded petrol (pence)" = E10, 
           "Super unleaded petrol (pence)" = E5, 
           # Ranks
           "Premium diesel rank" = B7_PREMIUM_rank,
           "Standard diesel rank" = B7_STANDARD_rank,
           "Unleaded petrol rank" = E10_rank,
           "Super unleaded petrol rank" = E5_rank
    )
  
  df6_full = df6 %>% drop_na()
  df6_pet = df6 %>% select(CUA, `Petrol station`, Postcode, `Unleaded petrol (pence)`, `Unleaded petrol rank`) %>% drop_na()
  
  # Save for datawrapper/flourish
  write_csv(df6_full, "dist/ranked-fuel-prices-by-you.csv", na="")
  message("Saved dist/ranked-fuel-prices-by-you.csv")
  write_csv(df6_pet, "dist/ranked-petrol-prices-by-you.csv", na="")
  message("Saved dist/ranked-petrol-prices-by-you.csv")
  
  return(list(
    "All fuel ranked (dropped NA)" = df6_full,
    "Just petrol ranked" = df6_pet
  ))
}
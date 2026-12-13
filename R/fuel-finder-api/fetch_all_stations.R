fetch_all_stations = function(ub = 25) {
  
  # Get todays data for file naming
  todayDate = Sys.Date()
  
  # Helper function (1 page/batch)
  fetch_pageof_stations = function(batchnumber = 1) {
    # Station info response
    pfs_resp = request(station_data_url) %>%
      req_url_query(`batch-number` = batchnumber) %>%
      req_auth_bearer_token(access_token) %>%
      req_error(is_error = function(resp) {
        if (batchnumber > 1 && resp_status(resp) == 404) return(FALSE)
        resp_is_error(resp)
      }) %>%
      req_perform()
    
    # Stop if this batch is past the final page
    if (resp_status(pfs_resp) == 404) return(tibble())
    
    # Format from JSON
    pfs_data = resp_body_json(pfs_resp)
    if (length(pfs_data) == 0) return(tibble())
    
    # After we have this, we want to turn it into a nice table
    stations_all = tibble(station = pfs_data) %>%
      unnest_wider(station) %>%
      unnest_wider(location)
    
    # Filter useful variables
    stations = stations_all %>%
      select(node_id, trading_name, brand_name, postcode, longitude, latitude, amenities)
    
    return(stations)
  }
  
  # Begin/run
  message("Collecting station batch: 1")
  stations = fetch_pageof_stations(1)
  
  for (i in 2:ub) {
    b = fetch_pageof_stations(i)
    message("Collecting station batch: ", i)
    if (nrow(b) == 0) break
    stations = bind_rows(stations, b)
  }
  
  # Save output
  filename = paste0("dist/fuel-finder-stations-", todayDate, ".csv")
  message("Saved stations @: ", filename)
  write_csv(stations, filename)
  
  # Return
  return(stations)
}
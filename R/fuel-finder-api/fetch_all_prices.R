fetch_all_prices = function(ub = 25) {
  # Get todays data for file naming
  todayDate = Sys.Date()
  
  # Helper function (1 page/batch)
  fetch_pageof_prices = function(batchnumber = 1) {
    # Price response
    prices_resp = request(price_data_url) %>%
      req_url_query(`batch-number` = batchnumber) %>%
      req_auth_bearer_token(access_token) %>%
      # If batch is empty need to let is respond 404 instead of failing quietly
      req_error(is_error = function(resp) {
        if (batchnumber > 1 && resp_status(resp) == 404) return(FALSE)
        resp_is_error(resp)  # Enables the above :)
      }) %>%
      req_perform()
    
    # Stop if this batch is past the final page
    if (resp_status(prices_resp) == 404) return(tibble())
    
    # Format from JSON
    prices_data = resp_body_json(prices_resp)
    if (length(prices_data) == 0) return(tibble())
    
    # After we have this, we want to turn it into a nice table like we do for stations
    prices_all = tibble(prices = prices_data) %>%
      unnest_wider(prices) %>%
      unnest_longer(fuel_prices, simplify = FALSE) %>%
      unnest_wider(fuel_prices)
    
    prices  = prices_all %>% select(node_id, fuel_type, price, price_last_updated)
    
    return(prices)
    
  }
  
  # Similar process, loop through
  prices = fetch_pageof_prices(1)
  message("Collecting prices batch: 1")
  
  for (i in 2:ub) {
    message("Collecting prices batch: ", i)
    b = fetch_pageof_prices(i)
    if (nrow(b) == 0) break
    
    prices = bind_rows(prices, b)
  }
  
  # Save output
  filename = paste0("dist/fuel-finder-prices-", todayDate, ".csv")
  message("Saved prices @: ", filename)
  write_csv(prices, filename)
  
  # Return
  return(prices)
}
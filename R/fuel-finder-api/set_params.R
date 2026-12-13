
# API links
token_url = "https://www.fuel-finder.service.gov.uk/api/v1/oauth/generate_access_token"
price_data_url = "https://www.fuel-finder.service.gov.uk/api/v1/pfs/fuel-prices"
station_data_url = "https://www.fuel-finder.service.gov.uk/api/v1/pfs"

# Created a throw-away API key in this case
# Otherwise would do the usethis::edit_r_environ() and reset route

CLIENT_ID = Sys.getenv("FF_CLIENT_ID")
CLIENT_SECRET = Sys.getenv("FF_CLIENT_SECRET")

# Token response
token_resp = request(token_url) %>%
  req_body_form(
    grant_type = "client_credentials", # Grant access for client credentials
    client_id = CLIENT_ID, 
    client_secret = CLIENT_SECRET,
    scope = "fuelfinder.read" # Scope for access
  ) %>% 
  req_perform() # Make request

# Get JSON
token_data = resp_body_json(token_resp) # Handle JSON

# Get Access token for API / need this for running scrapers
access_token = token_data$data$access_token # Grab access token from above

library(httr2)     # Fuel Finder API requests (access token, paginated batches)
library(dplyr)     # Data wrangling (filter, mutate, joins, summarise)
library(tidyr)     # Unnesting API JSON and pivoting to wide tables
library(tibble)    # Building tables from API responses
library(readr)     # Reading and writing CSVs (and the postcode lookup .rds)
library(lubridate) # Dates and grouping prices into weeks
library(sf)        # Matching stations to counties/UAs
library(skimr)     # Data checks in 01-clean-data.R (commented out)
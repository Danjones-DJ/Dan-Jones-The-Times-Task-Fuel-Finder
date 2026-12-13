source("packages.R")

# Format data to have MSOA, LAD, Country ----------------------------------

# Grab saved data from Fuel Finder
ff_raw = read_rds("data/fuelfinder-raw.rds")

# To get postcode up to lad use ONS lookup
# https://open-geography-portalx-ons.hub.arcgis.com/datasets/f9c8996d451f44b79ab97ddd369ad5db/about
lookup_raw = read_csv("data/PCD_OA21_LSOA21_MSOA21_LAD_FEB24_UK_LU.csv")

postcode_districts_raw = read_csv("data/Postcode districts.csv")

# Lookup
lookup = lookup_raw %>% select(pcds, msoa21cd, msoa21nm, ladcd, ladnm)

# Filter and format 1 row per station
ff = ff_raw %>% select(fuel_type, price, postcode, longitude, latitude, trading_name) %>%
  pivot_wider(names_from = fuel_type, values_from = price)

# PDs
postcode_districts = postcode_districts_raw %>% select("district" = Postcode, `Town/Area`)

# Join and filter to England and Wales where naming is consistent
table_data_raw = left_join(ff, lookup, by = c("postcode" = "pcds")) 

table_data = table_data_raw %>% 
  filter(str_detect(ladcd, "^[EW]")) %>%
  mutate(
    postcode_search = str_to_upper(str_remove_all(postcode, "[^A-Za-z0-9]")),
    district = str_sub(postcode_search, 1, -4)
  ) %>%
  left_join(postcode_districts)

# table_data %>% skim()

# Intro text --------------------------------------------------------------

# tktk

# Input a postcode --------------------------------------------------------

pc = "nw3 5hg"
pc = str_to_upper(str_remove_all(pc, "[^A-Za-z0-9]"))
pc_district = str_sub(pc, 1, -4)

# Filter the dataset ------------------------------------------------------
table_data %>% filter(district == pc_district) 


# Average prices in that district ------------------------------------------

plot_data = table_data %>%
  filter(district == pc_district) %>%
  pivot_longer(E5:HVO, names_to = "fuel_type", values_to = "price", values_drop_na = TRUE)

ggplot(plot_data, aes(x = price, y = fuel_type)) +
  geom_line(aes(group = fuel_type), colour = "grey70") +
  geom_point(aes(colour = trading_name), size = 3) +
  labs(x = "Price (p/litre)", y = NULL, colour = NULL)

# Return dynamic sentence

# Report simlpe summary statistics, including aggregated comparisons

# Plot 1
# Description 1
# Plot 2
# Description 2
# Plot 3
# Description 3







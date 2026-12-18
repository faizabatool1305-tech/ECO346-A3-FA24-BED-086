
# ECO346 Assignment 3
# Student Registration: FA24-BED-086

# Install required packages
packages <- c(
  "tidyverse",
  "sf",
  "ggplot2",
  "scales",
  "viridis",
  "cartogram"
)

# Install packages if not already installed
new_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(new_packages) > 0) {
  install.packages(new_packages)
}

# Load packages
library(tidyverse)
library(sf)
library(ggplot2)
library(scales)
library(viridis)
library(cartogram)


# Question 1: Read World Bank Remittances Data

# World Bank remittances data
remit_url <- paste0(
  "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/",
  "external/wb_remittances_raw/",
  "API_BX.TRF.PWKR.DT.GD.ZS_DS2_en_csv_v2_11345.csv"
)

# Read the raw CSV file
remit_raw <- read_csv(
  remit_url,
  skip = 4,
  show_col_types = FALSE
)

# View first six rows
head(remit_raw)

# View column names
names(remit_raw)


# Question 1: Reshape data into country-year format

remit_long <- remit_raw %>%
  pivot_longer(
    cols = matches("^\\d{4}$"),
    names_to = "year",
    values_to = "remittances"
  ) %>%
  mutate(
    year = as.integer(year)
  )

# View first six rows
head(remit_long)

# Check the structure
glimpse(remit_long)

# Check total number of rows
nrow(remit_long)



# Remove unnecessary empty column
remit_long <- remit_long %>%
  select(-`...71`)

# Read country metadata directly from GitHub
metadata_url <- paste0(
  "https://raw.githubusercontent.com/rafi-amiruddin/DVTE/main/data/",
  "external/wb_remittances_raw/",
  "Metadata_Country_API_BX.TRF.PWKR.DT.GD.ZS_DS2_en_csv_v2_11345.csv"
)

# Read metadata file
metadata <- read_csv(
  metadata_url,
  show_col_types = FALSE
)

# View first six rows
head(metadata)

# Check column names
names(metadata)



# Remove unnecessary empty column from metadata
metadata <- metadata %>%
  select(-`...6`)

# Join remittances data with metadata
remit_joined <- remit_long %>%
  left_join(metadata, by = "Country Code")

# Check how many country codes matched
matched_codes <- remit_joined %>%
  filter(!is.na(Region)) %>%
  distinct(`Country Code`)

cat("Matched country codes:", nrow(matched_codes), "\n")

# Remove aggregates with missing Region
remit_countries <- remit_joined %>%
  filter(!is.na(Region))

# Count remaining economies
total_economies <- remit_countries %>%
  distinct(`Country Code`) %>%
  nrow()

cat("Economies remaining:", total_economies, "\n")

# Count economies with a 2023 remittances value
economies_2023 <- remit_countries %>%
  filter(year == 2023, !is.na(remittances)) %>%
  distinct(`Country Code`) %>%
  nrow()

cat("Economies with 2023 values:", economies_2023, "\n")


# Question 1.2: Read the world map

map_url <- paste0(
  "/vsicurl/https://raw.githubusercontent.com/",
  "rafi-amiruddin/DVTE/main/data/geo/world_ne110.gpkg"
)

world_map <- st_read(map_url, quiet = TRUE)

# Check map information
print(world_map)

# Check column names
names(world_map)

# Check first six rows
head(world_map)



# Question 1.2: Prepare 2023 remittances data

remit_2023 <- remit_countries %>%
  filter(year == 2023, !is.na(remittances)) %>%
  select(`Country Code`, remittances) %>%
  distinct(`Country Code`, .keep_all = TRUE)

# Join using ISO_A3
map_iso <- world_map %>%
  left_join(remit_2023,
            by = c("ISO_A3" = "Country Code"))

# Join using ISO_A3_EH
map_iso_eh <- world_map %>%
  left_join(remit_2023,
            by = c("ISO_A3_EH" = "Country Code"))

# Join using ADM0_A3
map_adm0 <- world_map %>%
  left_join(remit_2023,
            by = c("ADM0_A3" = "Country Code"))

# Count map units receiving a value
count_iso <- sum(!is.na(map_iso$remittances))
count_iso_eh <- sum(!is.na(map_iso_eh$remittances))
count_adm0 <- sum(!is.na(map_adm0$remittances))

# Display results
cat("ISO_A3:", count_iso, "\n")
cat("ISO_A3_EH:", count_iso_eh, "\n")
cat("ADM0_A3:", count_adm0, "\n")


# Question 1.3: First anti-join

# Map units without remittance values
missing_map <- world_map %>%
  anti_join(remit_2023,
            by = c("ISO_A3_EH" = "Country Code"))

# Display missing map units
missing_map %>%
  st_drop_geometry() %>%
  select(ADMIN, ISO_A3, ISO_A3_EH, ADM0_A3)

# Count missing map units
cat("Map units without values:", nrow(missing_map), "\n")


# Second anti-join: Countries without a map unit

missing_countries <- remit_2023 %>%
  anti_join(
    world_map,
    by = c("Country Code" = "ISO_A3_EH")
  )

# Display unmatched countries
print(missing_countries)

# Count unmatched countries
cat("Countries without map units:",
    nrow(missing_countries), "\n")

print(missing_countries, n = Inf)



# Correct Kosovo's country code
world_map_fixed <- world_map %>%
  mutate(
    ISO_A3_EH = if_else(
      ADMIN == "Kosovo",
      "XKX",
      ISO_A3_EH
    )
  )

# Repeat the join using corrected ISO_A3_EH
map_final <- world_map_fixed %>%
  left_join(
    remit_2023,
    by = c("ISO_A3_EH" = "Country Code")
  )

# Count final map units receiving values
final_matches <- sum(!is.na(map_final$remittances))

cat("Final map units receiving values:",
    final_matches, "\n")


# Question 1.4: Find focus country

countries_url <- paste0(
  "https://raw.githubusercontent.com/",
  "rafi-amiruddin/DVTE/main/data/countries.csv"
)

countries <- read_csv(
  countries_url,
  show_col_types = FALSE
)

# Display the 86th country
focus_country <- countries %>%
  slice(86)

print(focus_country)


# Find Haiti's 2023 remittance value
haiti_value <- remit_2023 %>%
  filter(`Country Code` == "HTI")

print(haiti_value)

# Check whether Haiti has a map unit
haiti_map <- map_final %>%
  filter(ISO_A3_EH == "HTI")

cat("Does Haiti have a map unit?",
    nrow(haiti_map) > 0, "\n")

# Display Haiti's map information
haiti_map %>%
  st_drop_geometry() %>%
  select(ADMIN, ISO_A3_EH, remittances)


# Q1.5: Create the 2023 remittances map

# Convert map to Equal Earth projection
world_equal <- st_transform(map_final, crs = "ESRI:8857")

# Create the map
map_2023 <- ggplot(world_equal) +
  geom_sf(aes(fill = remittances), color = "white", linewidth = 0.1) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Personal Remittances Received (% of GDP), 2023",
    subtitle = "Source: World Bank",
    caption = "Projection: Equal Earth (ESRI:8857)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )

# Display the map
print(map_2023)



# Create the 2023 remittances map
map_2023 <- ggplot(world_equal) +
  geom_sf(aes(fill = remittances),
          color = "white",
          linewidth = 0.1) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Personal Remittances Received (% of GDP), 2023",
    subtitle = "Source: World Bank",
    caption = "Projection: Equal Earth (EPSG:8857)"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )

# Display the map
print(map_2023)


# Update map caption to identify missing data
map_2023 <- map_2023 +
  labs(
    caption = "Projection: Equal Earth (EPSG:8857) | Grey = No data"
  )

# Display updated map
print(map_2023)

# Save map as SVG
ggsave(
  filename = "figures/Figure1_2023_Remittances_EqualEarth.svg",
  plot = map_2023,
  width = 12,
  height = 7,
  units = "in"
)
# Q2: Check continent names
sort(unique(world_map$CONTINENT))



# Q2: Remove Antarctica and ocean areas
world_no_antarctica <- world_map %>%
  filter(!CONTINENT %in% c(
    "Antarctica",
    "Seven seas (open ocean)"
  ))

# Web Mercator area percentages
area_mercator <- world_no_antarctica %>%
  st_transform(3857) %>%
  mutate(area_km2 = as.numeric(st_area(geom)) / 1000000) %>%
  st_drop_geometry() %>%
  group_by(CONTINENT) %>%
  summarise(total_area = sum(area_km2)) %>%
  mutate(Web_Mercator = total_area / sum(total_area) * 100) %>%
  select(CONTINENT, Web_Mercator)

# Equal Earth area percentages
area_equal <- world_no_antarctica %>%
  st_transform(8857) %>%
  mutate(area_km2 = as.numeric(st_area(geom)) / 1000000) %>%
  st_drop_geometry() %>%
  group_by(CONTINENT) %>%
  summarise(total_area = sum(area_km2)) %>%
  mutate(Equal_Earth = total_area / sum(total_area) * 100) %>%
  select(CONTINENT, Equal_Earth)

# Combine both results
continent_comparison <- left_join(
  area_mercator,
  area_equal,
  by = "CONTINENT"
) %>%
  mutate(
    Web_Mercator = round(Web_Mercator, 1),
    Equal_Earth = round(Equal_Earth, 1)
  )

print(continent_comparison)


# Q2: Convert map to Web Mercator
world_mercator <- st_transform(map_final, crs = 3857)

# Create Web Mercator map
map_mercator <- ggplot(world_mercator) +
  geom_sf(aes(fill = remittances),
          color = "white",
          linewidth = 0.1) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Web Mercator (2023)",
    subtitle = "Source: World Bank",
    caption = "Projection: EPSG:3857 | Grey = No data"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )

# Display map
print(map_mercator)


# Remove Antarctica for the Web Mercator map
map_no_antarctica <- map_final %>%
  filter(ADMIN != "Antarctica")

# Convert to Web Mercator
world_mercator <- st_transform(
  map_no_antarctica,
  crs = 3857
)


map_mercator <- ggplot(world_mercator) +
  geom_sf(
    aes(fill = remittances),
    color = "white",
    linewidth = 0.1
  ) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Personal Remittances Received (% of GDP), 2023",
    subtitle = "Source: World Bank",
    caption = "Projection: Web Mercator (EPSG:3857) | Grey = No data"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )

print(map_mercator)

install.packages("patchwork")

library(patchwork)


# Equal Earth map without Antarctica
world_equal_compare <- st_transform(
  map_no_antarctica,
  crs = 8857
)

map_equal_compare <- ggplot(world_equal_compare) +
  geom_sf(aes(fill = remittances),
          color = "white",
          linewidth = 0.1) +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Equal Earth",
    caption = "EPSG:8857 | Grey = No data"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )


# Place maps side by side
map_comparison <- map_mercator + map_equal_compare +
  plot_layout(ncol = 2, guides = "collect") +
  plot_annotation(
    title = "Personal Remittances Received (% of GDP), 2023",
    subtitle = "Source: World Bank"
  )

# Display comparison
print(map_comparison)


# Give each map a short title
map_mercator_clean <- map_mercator +
  labs(
    title = "Web Mercator",
    subtitle = NULL,
    caption = NULL
  )

map_equal_clean <- map_equal_compare +
  labs(
    title = "Equal Earth",
    subtitle = NULL,
    caption = NULL
  )

# Improve individual map titles
map_mercator_clean <- map_mercator_clean +
  theme(plot.title = element_text(
    face = "bold", hjust = 0.5, size = 12
  ))

map_equal_clean <- map_equal_clean +
  theme(plot.title = element_text(
    face = "bold", hjust = 0.5, size = 12
  ))


map_comparison <- map_mercator_clean + map_equal_clean +
  plot_layout(ncol = 2, guides = "collect") +
  plot_annotation(
    title = "Personal Remittances Received (% of GDP), 2023",
    subtitle = "Source: World Bank",
    caption = "Grey = No data | Web Mercator: EPSG:3857 | Equal Earth: EPSG:8857"
  )

print(map_comparison)

ggsave(
  "figures/Figure2_Projection_Comparison.svg",
  plot = map_comparison,
  width = 14,
  height = 7,
  units = "in"
)



# Q3: Calculate changes from 2013 to 2023

remit_change <- remit_countries %>%
  filter(year %in% c(2013, 2023)) %>%
  select(`Country Name`, `Country Code`, year, remittances) %>%
  pivot_wider(
    names_from = year,
    values_from = remittances
  ) %>%
  filter(!is.na(`2013`), !is.na(`2023`)) %>%
  mutate(
    change = `2023` - `2013`
  )

# Number of countries with data in both years
total_change <- nrow(remit_change)

# Number of countries where remittances decreased
falling_countries <- remit_change %>%
  filter(change < 0)

number_falling <- nrow(falling_countries)

# Country with the largest increase
largest_rise <- remit_change %>%
  slice_max(change, n = 1)

# Country with the largest decrease
largest_fall <- remit_change %>%
  slice_min(change, n = 1)

# Haiti's change
haiti_change <- remit_change %>%
  filter(`Country Code` == "HTI")

# Display results
cat("Countries with data in both years:", total_change, "\n")
cat("Countries with falling remittances:", number_falling, "\n")

print(largest_rise)
print(largest_fall)
print(haiti_change)


# Join 2013-2023 changes to the world map
map_change_data <- world_map_fixed %>%
  left_join(
    remit_change %>%
      select(`Country Code`, change),
    by = c("ISO_A3_EH" = "Country Code")
  ) %>%
  filter(ADMIN != "Antarctica")

# Convert to Equal Earth projection
world_change <- st_transform(
  map_change_data,
  crs = 8857
)

# Find equal positive and negative colour limits
max_change <- max(abs(world_change$change), na.rm = TRUE)

# Create the change map
map_change <- ggplot(world_change) +
  geom_sf(
    aes(fill = change),
    color = "white",
    linewidth = 0.1
  ) +
  scale_fill_gradient2(
    low = "#B2182B",
    mid = "white",
    high = "#2166AC",
    midpoint = 0,
    limits = c(-max_change, max_change),
    name = "Change\n(percentage points)",
    na.value = "grey80"
  ) +
  labs(
    title = "Change in Personal Remittances Received, 2013–2023",
    subtitle = "Source: World Bank",
    caption = "Projection: Equal Earth (EPSG:8857) | Grey = No data"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    panel.grid = element_blank()
  )

# Display map
print(map_change)

# Count countries with available change values
sum(!is.na(map_change_data$change))

# Check the range of changes
range(map_change_data$change, na.rm = TRUE)

# Check Haiti's mapped change
map_change_data %>%
  st_drop_geometry() %>%
  filter(ADMIN == "Haiti") %>%
  select(ADMIN, change)


# Save Q3 change map as SVG
ggsave(
  filename = "figures/Figure3_Remittances_Change.svg",
  plot = map_change,
  width = 12,
  height = 7,
  units = "in"
)

# Verify saved file
file.exists("figures/Figure3_Remittances_Change.svg")



# BONUS: Read population data

wdi_url <- paste0(
  "https://raw.githubusercontent.com/",
  "rafi-amiruddin/DVTE/main/data/",
  "wdi_multi.csv"
)

wdi_data <- read_csv(
  wdi_url,
  show_col_types = FALSE
)

# Check column names
names(wdi_data)

# View first six rows
head(wdi_data)



# Select population data for 2023
population_2023 <- wdi_data %>%
  filter(year == 2023, !is.na(pop)) %>%
  select(iso3, country, pop) %>%
  distinct(iso3, .keep_all = TRUE)

# Check population data
cat("Countries with 2023 population data:",
    nrow(population_2023), "\n")

# View first six rows
head(population_2023)

# Check Haiti's population
population_2023 %>%
  filter(iso3 == "HTI")



# Join population data to the world map
dorling_data <- map_final %>%
  left_join(
    population_2023,
    by = c("ISO_A3_EH" = "iso3")
  ) %>%
  filter(
    ADMIN != "Antarctica",
    !is.na(pop)
  )

# Check the combined data
cat("Map units with population data:",
    nrow(dorling_data), "\n")

# Check Haiti
dorling_data %>%
  st_drop_geometry() %>%
  filter(ADMIN == "Haiti") %>%
  select(ADMIN, pop, remittances)


# Transform map to Equal Earth projection
dorling_projected <- st_transform(
  dorling_data,
  crs = 8857
)

# Create Dorling cartogram
dorling_map <- cartogram::cartogram_dorling(
  dorling_projected,
  weight = "pop",
  k = 1
)

# Draw cartogram
map_dorling <- ggplot(dorling_map) +
  geom_sf(
    aes(size = pop, fill = remittances),
    shape = 21,
    color = "white",
    linewidth = 0.2
  ) +
  scale_size_area(max_size = 15, name = "Population") +
  scale_fill_viridis_c(
    option = "viridis",
    name = "Remittances\n(% of GDP)",
    na.value = "grey80"
  ) +
  labs(
    title = "Dorling Cartogram: Remittances and Population, 2023",
    subtitle = "Circle size represents population",
    caption = "Source: World Bank | Grey = No remittance data"
  ) +
  theme_void()

print(map_dorling)

ggsave(
  "figures/Figure4_Dorling_Cartogram.svg",
  plot = map_dorling,
  width = 12,
  height = 7,
  units = "in"
)

file.exists("figures/Figure4_Dorling_Cartogram.svg")

world_map %>%
  filter(ISO_A3 != ISO_A3_EH) %>%
  mutate(
    matches_iso = ISO_A3 %in% remit_2023$`Country Code`,
    matches_eh = ISO_A3_EH %in% remit_2023$`Country Code`
  ) %>%
  st_drop_geometry() %>%
  filter(!matches_iso, matches_eh) %>%
  select(ADMIN, ISO_A3, ISO_A3_EH)

# Web Mercator area shares
area_mercator <- world_map %>%
  filter(CONTINENT != "Antarctica") %>%
  st_transform(3857) %>%
  mutate(area_km2 = as.numeric(st_area(geom)) / 1000000) %>%
  st_drop_geometry() %>%
  group_by(CONTINENT) %>%
  summarise(total_area = sum(area_km2)) %>%
  ungroup() %>%
  mutate(Web_Mercator = total_area / sum(total_area) * 100) %>%
  filter(CONTINENT != "Seven seas (open ocean)") %>%
  select(CONTINENT, Web_Mercator)

# Equal Earth area shares
area_equal <- world_map %>%
  filter(CONTINENT != "Antarctica") %>%
  st_transform(8857) %>%
  mutate(area_km2 = as.numeric(st_area(geom)) / 1000000) %>%
  st_drop_geometry() %>%
  group_by(CONTINENT) %>%
  summarise(total_area = sum(area_km2)) %>%
  ungroup() %>%
  mutate(Equal_Earth = total_area / sum(total_area) * 100) %>%
  filter(CONTINENT != "Seven seas (open ocean)") %>%
  select(CONTINENT, Equal_Earth)

# Final comparison table
continent_comparison <- left_join(
  area_mercator, area_equal, by = "CONTINENT"
) %>%
  mutate(
    Web_Mercator = round(Web_Mercator, 1),
    Equal_Earth = round(Equal_Earth, 1)
  )

print(continent_comparison)
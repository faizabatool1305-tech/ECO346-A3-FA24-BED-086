
# ECO346 Assignment 3 – FA24-BED-086

**Course:** Data Visualization Techniques for Economists (ECO346)  
**University:** COMSATS University Islamabad, Lahore Campus  
**Semester:** Fall 2026  
**Section:** B  
**Student Registration:** FA24-BED-086  
**Focus Country:** Haiti (HTI)

## 1. From a Raw World Bank File to a World Map

### 1.1 Data Preparation

The original World Bank remittances dataset was reshaped from wide to long format, so each row represents one country-year observation. Country metadata was joined using the country code, and aggregates were removed because they do not have a region value.

- Economies matched with metadata: **217**
- Economies remaining after removing aggregates: **217**
- Economies with available remittance values in 2023: **174**

### 1.2 Matching Countries with the World Map

The number of map units receiving a 2023 remittance value using each country-code key was:

| Matching Key | Map Units with Values |
|---|---:|
| ISO_A3 | 141 |
| ISO_A3_EH | 143 |
| ADM0_A3 | 142 |

**Best matching key:** ISO_A3_EH, because it matched the highest number of map units.

### 1.3 Anti-Joins and Key Correction

The two anti-joins identified map units without remittance values and World Bank economies without corresponding map units.

The two large countries missed by ISO_A3 but matched by ISO_A3_EH were:

- Norway: ISO_A3 = -99; ISO_A3_EH = NOR
- France: ISO_A3 = -99; ISO_A3_EH = FRA

Kosovo was recovered by recoding its ISO_A3_EH value from -99 to XKX.

**Final map units receiving remittance values: 144**

**Explanation (under 80 words):**

ISO_A3 misses Norway and France because their codes are recorded as -99 in the map dataset, while ISO_A3_EH provides their correct country codes. Many other map units have no value because the World Bank does not report separate 2023 remittance observations for every territory, island or disputed area. Some map units therefore cannot be matched with the available country-level data.

### 1.4 Focus Country: Haiti

My assigned focus country is **Haiti (HTI)**.

- 2023 remittances: **19.18% of GDP**
- Map presence: **Yes**
- Matching key: **ISO_A3_EH**

Haiti is present in the world map, and its 2023 remittance value was successfully matched.

### 1.5 Equal Earth Map

**Figure 1:** Personal Remittances Received (% of GDP), 2023.

Source: World Bank.  
Projection: Equal Earth (EPSG:8857).  
Grey areas represent missing data.

![Figure 1](figures/Figure1_2023_Remittances_EqualEarth.svg)

## 2. Projections Change What a Map Says

### 2.1 Continental Area Comparison

The following table compares each continent's share of total mapped area under Web Mercator and Equal Earth projections. Antarctica is excluded.

| Continent | Web Mercator (%) | Equal Earth (%) |
|---|---:|---:|
| Africa | 10.2 | 22.2 |
| Asia | 14.4 | 23.1 |
| Europe | 31.1 | 17.1 |
| North America | 34.6 | 18.1 |
| Oceania | 3.3 | 6.3 |
| South America | 6.4 | 13.2 |

### 2.2 Projection Comparison Map

**Figure 2:** Personal Remittances Received (% of GDP), 2023, comparing Web Mercator and Equal Earth.

Source: World Bank.  
Projections: Web Mercator (EPSG:3857) and Equal Earth (EPSG:8857).  
Grey areas represent missing data.

![Figure 2](figures/Figure2_Projection_Comparison.svg)

### 2.3 Interpretation (under 100 words)

Web Mercator distorts the relative sizes of continents, making Europe appear much larger and Africa much smaller. Europe accounts for 31.1% of total mapped area under Web Mercator, compared with 17.1% under Equal Earth. Africa accounts for only 10.2% under Web Mercator but 22.2% under Equal Earth. Equal Earth is more suitable for choropleth maps when geographical area comparisons matter because it preserves relative area more accurately.

## 3. Mapping Change

### 3.1 Changes in Remittances, 2013–2023

Changes were calculated as the 2023 value minus the 2013 value, in percentage points of GDP.

- Countries with values in both years: **167**
- Map units with a calculated change: **141**
- Countries showing a fall: **72**
- Largest increase: **Nicaragua (NIC), approximately +16.34 percentage points**
- Largest decrease: **Armenia (ARM), approximately -13.32 percentage points**
- Haiti's change: **approximately +7.23 percentage points**

Haiti's remittances increased from approximately 12.0% of GDP in 2013 to 19.2% in 2023.

### 3.2 Change Map

**Figure 3:** Change in Personal Remittances Received, 2013–2023.

Source: World Bank.  
Projection: Equal Earth (EPSG:8857).  
Blue represents increases, red represents decreases, and grey represents missing data.

![Figure 3](figures/Figure3_Remittances_Change.svg)

### 3.3 Interpretation (under 80 words)

The diverging colour scale uses zero as its midpoint because zero represents no change in remittances. Blue shows increases, red shows decreases, and white represents values near zero. Equal positive and negative scale limits ensure that changes of equal magnitude in opposite directions have comparable colour intensity. If the two sides were unequal, one direction could appear visually stronger than the other, creating a misleading comparison.

## 4. Bonus: Dorling Cartogram

**Figure 4:** Dorling Cartogram of Remittances and Population, 2023.

Circle size represents population, while circle colour represents remittances as a percentage of GDP.

Source: World Bank.  
Grey circles represent missing remittance data.

![Figure 4](figures/Figure4_Dorling_Cartogram.svg)

### Bonus Interpretation (under 80 words)

The Dorling cartogram shows the relationship between population size and remittances received as a percentage of GDP in 2023. Larger circles represent countries with larger populations, while circle colours show their remittance levels. It highlights how remittances can be especially important relative to GDP in smaller countries, even when their populations are low. This provides a different perspective from the conventional world map, which does not emphasize population size.

## 5. Data Sources and Tools

**Data sources:**
- World Bank personal remittances received (% of GDP).
- World Bank country metadata.
- World map: `world_ne110.gpkg`.
- Country list: `countries.csv`.
- Population data: `wdi_multi.csv` (bonus).

**Repository data source:**  
https://github.com/rafi-amiruddin/DVTE

**Tools and packages:**
- R and RStudio
- tidyverse
- sf
- ggplot2
- scales
- viridis
- patchwork
- cartogram

## 6. Repository Structure

```text
ECO346-A3-FA24-BED-086/
│
├── code/
│   └── assignment3.R
│
├── figures/
│   ├── Figure1_2023_Remittances_EqualEarth.svg
│   ├── Figure2_Projection_Comparison.svg
│   ├── Figure3_Remittances_Change.svg
│   └── Figure4_Dorling_Cartogram.svg
│
└── README.md
```
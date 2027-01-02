# Loading
library(tidyverse)
injuries2025 <- readxl::read_xlsx("xlsxFiles/neiss2025.xlsx")
injuries2024 <- readxl::read_xlsx("xlsxFiles/neiss2024.xlsx")
injuries2023 <- readxl::read_xlsx("xlsxFiles/neiss2023.xlsx")
injuries2022 <- readxl::read_xlsx("xlsxFiles/neiss2022.xlsx")
injuries2021 <- readxl::read_xlsx("xlsxFiles/neiss2021.xlsx")

injuries <- bind_rows(injuries2025, 
                      injuries2024, 
                      injuries2023, 
                      injuries2022, 
                      injuries2021) |>
  mutate(
    Narrative_1 = toupper(Narrative_1)
  )


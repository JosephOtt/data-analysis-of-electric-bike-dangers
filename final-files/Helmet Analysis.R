# Filter injuries dataset for only the bike-related injuries, create variables for bike type, helmet status, and presence of drugs/alcohol. Turn non-recorded/miscellaneous values to NA. Create variable for year & month of report. Remove unnecessary variables.
all_bikes <- injuries |>
  filter(
    ((Product_1 %in% c(3215, 5040, 5045)) | 
       (Product_2 %in% c(3215, 5040, 5045)) | 
       (Product_3 %in% c(3215, 5040, 5045))),
    if_else(
      condition = 
        (Product_1 == 3215) |
        (Product_2 == 3215) |
        (Product_3 == 3215),
      true = str_detect(Narrative_1, "BIKE|BICYCLE"),
      false = TRUE
    )
  ) |>
  mutate(
    Bike_Type = if_else(
      condition =
        ((Product_1 == 5040) | 
           (Product_2 == 5040) | 
           (Product_3 == 5040)),
      true = 0, # MANUAL
      false = 1 # ELECTRIC
    ),
    Helmeted = if_else(
      condition = (
        (str_detect(Narrative_1, "HELMET")) &
          !str_detect(
            Narrative_1, paste(helmet_unknown_words, collapse = "|")
          )
      ),
      true = if_else(
        condition = str_detect(
          Narrative_1, paste(helmet_no_words, collapse = "|")
        ),
        true = 0, # UNHELMETED
        false = 1 # HELMETED
      ),
      false = NA # UNKNOWN
    ),
    Age = if_else(
      condition = Age > 120,
      true = 1,
      false = Age
    ),
    Age = if_else(
      condition = Age == 0,
      true = NA,
      false = Age
    ),
    Sex = if_else(
      condition = Sex == 0,
      true = NA,
      false = Sex
    ),
    Sex = if_else(
      condition = Sex == 2,
      true = 0,
      false = Sex
    ),
    Body_Part = if_else(
      condition = Body_Part == 87,
      true = NA,
      false = Body_Part
    ),
    Diagnosis = if_else(
      condition = Diagnosis == 71,
      true = NA,
      false = Diagnosis
    ),
    Race = if_else(
      condition = Race == 0,
      true = NA,
      false = Race
    ),
    Race = if_else(
      condition = Race == 3,
      true = NA, # OTHER
      false = Race
    ),
    Race = if_else(
      condition = Hispanic == 1,
      true = 3, # HISPANIC
      false = Race
    ),
    Disposition = if_else(
      condition = Disposition %in% c(4, 8),
      true = 0, # "BAD", 1 = "GOOD"
      false = Disposition
    ),
    Disposition = if_else(
      condition = Disposition %in% c(0, 1),
      true = Disposition,
      false = NA # "OTHER"
    ),
    Location = if_else(
      condition = Location == 0,
      true = NA,
      false = Location
    ),
    Inebriated = if_else(
      condition = (Alcohol == 1) | (Drug == 1),
      true = 1,
      false = 0
    ),
    Year = as.numeric(substr(Treatment_Date, 1, 4)),
    Month = as.numeric(substr(Treatment_Date, 6, 7))
  ) |>
  select(
    -Other_Race, -Other_Diagnosis, -Other_Diagnosis_2, -Alcohol, -Drug, -Stratum, -PSU, -Weight, -Treatment_Date, -Hispanic, -CPSC_Case_Number, -Product_1, -Product_2, -Product_3, -Narrative_1, -Body_Part_2, -Diagnosis_2, -Fire_Involvement
  )

# Filter cleaned dataset for reports that note the helmet status of the patient and handle NA. handle_na() is from handle_NA.R
all_helmets <- all_bikes |>
  filter(!is.na(Helmeted))

imputed_helmets <- handle_na(all_helmets)

# Calculate Point Estimate of proportion of manual cyclists w/ helmets minus electric cyclists w/ helmets
# Point Estimate: 0.0379
manu_helms <- imputed_helmets |>
  filter(Bike_Type == 0) |>
  pull(Helmeted)
elec_helms <- imputed_helmets |>
  filter(Bike_Type == 1) |>
  pull(Helmeted)

point_helm_vs_biketype <- mean(manu_helms) - mean(elec_helms)

# Bootstrapping
boot_helmvsbiketype <- data.frame(Diff_Prop = rep(NA, B))
size_manu = length(manu_helms)
size_elec = length(elec_helms)

for(i in 1:B){
  cat(i, "/", B, "\n")
  set.seed(i)
  
  manu_samp <- sample(
    x = manu_helms,
    size = size_manu,
    replace = TRUE
  )
  elec_samp <- sample(
    x = elec_helms,
    size = size_elec,
    replace = TRUE
  )
  
  boot_helmvsbiketype$Diff_Prop[i] <- mean(manu_samp) - mean(elec_samp)
}

# Plot sampling distribution
num_bins = signif(sqrt(nrow(boot_helmvsbiketype)), 1)
lower = floor(min(boot_helmvsbiketype$Diff_Prop)*100)/100
upper = ceiling(max(boot_helmvsbiketype$Diff_Prop)*100)/100

ggplot(
  data = boot_helmvsbiketype,
  mapping = aes(
    x = Diff_Prop
  )
) +
  geom_histogram(
    bins = num_bins
  ) +
  geom_vline(
    xintercept = quantile(boot_helmvsbiketype$Diff_Prop, c(.025, .975)),
    color = "red",
    linewidth = 1
  ) +
  geom_vline(
    xintercept = point_helmvsbiketype,
    color = "magenta",
    linewidth = 1
  ) +
  annotate(
    "text",
    x = quantile(boot_helmvsbiketype$Diff_Prop, .025) - .015,
    y = 1000,
    label = paste(
      "Lower Bound", "\n", 
      signif(quantile(boot_helmvsbiketype$Diff_Prop, .025)[[1]], 3)
    ),
    color = "red",
    size = 4
  ) +
  annotate(
    "text",
    x = quantile(boot_helmvsbiketype$Diff_Prop, .975) + .015,
    y = 1000,
    label = paste(
      "Upper Bound", "\n",
      signif(quantile(boot_helmvsbiketype$Diff_Prop, .975)[[1]], 3)
    ),
    color = "red",
    size = 4
  ) +
  annotate(
    "text",
    x = point_helmvsbiketype - .013,
    y = 1200,
    label = paste(
      "Point Estimate", "\n",
      signif(point_helmvsbiketype, 3)
    ),
    color = "magenta",
    size = 4
  ) +
  theme_classic() +
  scale_x_continuous(
    "Sample Proportions",
    breaks = seq(lower, upper, .01)
  ) +
  coord_cartesian(xlim = c(lower, upper)) +
  labs(
    title = "Difference in Sample Proportions of Helmeted Manual Cyclists and E-Cyclists",
    y = "Count"
  )

# Read issues tab for "Change Model in Table 1?"
# Find AOR of Dispostion against Bike_Type & Helmeted
model_disp_vs_biketype_helm <- glm(
  formula = Disposition ~ Bike_Type + Helmeted, 
  family = binomial, 
  data = imputed_helmets
  )

aor_biketype_helm = exp(
  coefficients(
    summary(model_disp_vs_biketype_helm)
    )["Bike_Type", 1]
  ) # 0.790

# Find COR of Disposition against Bike_Type alone
model_disp_vs_biketype <- glm(
  formula = Disposition ~ Bike_Type, 
  family = binomial, 
  data = imputed_helmets
)

aor_biketype = exp(
  coefficients(
    summary(model_disp_vs_biketype)
  )["Bike_Type", 1]
) # 0.793

# Not included in report: Create model of everything, find NPV & AOR. train_test() is from train_test.R
train <- train_test(df = imputed_helmets)[[1]]
test <- train_test(df = imputed_helmets)[[2]]

model_disp <- glm(
  formula = Disposition ~ ., 
  family = binomial, 
  data = train
  )

npv <- test |>
  mutate(
    Model_Pred = round(
      predict(model_disp, test, type = "response")
      ),
    Model_Correct = Model_Pred == Disposition
  ) |>
  summarize(
    True_Negatives = sum(
      Model_Pred == 0 & Model_Correct),
    All_Negatives = sum(Model_Pred == 0),
    NPV = True_Negatives/All_Negatives
  ) |>
  pull(NPV) # 0.462

aor_all = exp(
  coefficients(
    summary(model_disp)
  )["Bike_Type", 1]
) # 0.900

# Not included in report: Create model of all but Helmeted, find AOR. train_test() is from train_test.R
model_disp_minus_helm <- glm(
  formula = Disposition ~ . - Helmeted, 
  family = binomial, 
  data = train
  )

aor_minus_helm = exp(
  coefficients(
    summary(model_disp_minus_helm)
  )["Bike_Type", 1]
) # 0.898


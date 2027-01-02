# Take original dataset, consider only ebike rides
only_ebikes <- injuries |>
  filter(
    (
      (Product_1 %in% c(3215, 5045)) | 
        (Product_2 %in% c(3215, 5045)) | 
        (Product_3 %in% c(3215, 5045))
    ) &
      # Before 2024, ebikes were lumped into 3215 with all other 
      # micromobility options, so we'll pull them out now
      if_else(
        condition = (
          (Product_1 == 3215) | 
            (Product_2 == 3215) | 
            (Product_3 == 3215)
        ),
        true = if_else(
          condition = (
            str_detect(Narrative_1, "BIKE") |
              str_detect(Narrative_1, "BICYCLE")
          ),
          true = TRUE,
          false = FALSE
        ), 
        false = TRUE
      )
  )

# Detect if a given case is ebike-related, then find the proportion of ebike cases per year
injuries_ebikeprop_year <- injuries |>
  mutate(
    ebike = CPSC_Case_Number %in% only_ebikes$CPSC_Case_Number,
    Year = as.numeric(substr(Treatment_Date, 1, 4))
  ) |>
  select(
    ebike, Year
  )

# And summarize
year_prop_summary <- injuries_ebikeprop_year |>
  group_by(Year) |>
  summarize(
    Prop = mean(ebike)
  ) |>
  ungroup() |>
  mutate(
    Diff = Prop - lag(Prop)
  )

# Plot this change
ggplot(
  data = year_prop_summary,
  mapping = aes(
    x = Year,
    y = Prop
  )
) +
  geom_point() +
  geom_line(
    stat = "smooth",
    method = "lm",
    color = "blue",
    linewidth = 1, 
    alpha = 0.4
  ) +
  geom_line(
    data = subset(year_prop_summary, Year < 2025),
    stat = "smooth",
    method = "lm",
    color = "red",
    fullrange = TRUE,
    linewidth = 1,
    alpha = 0.4
  ) +
  annotate(
    "text",
    x = 2023,
    y = 0.004,
    label = paste(
      "('21 to '25)", "\n", "Linear Trendline", "\n"
    ),
    color = "blue",
    size = 4
  ) +
  annotate(
    "text",
    x = 2024,
    y = 0.0025,
    label = paste(
      "('21 to '24)", "\n", "Linear Trendline", "\n"
    ),
    color = "red",
    size = 4
  ) +
  labs(
    title = "Proportion of Electric Bike Reports Over Time",
  ) +
  theme_classic() +
  scale_y_continuous(
    "Proportion",
    limits = ~range(.x, 0),
    breaks = seq(0, .006, .001)
  )

# Calculate correlation of time & proportion from 2021 -> 2024
cor(year_prop_summary$Prop[1:4], year_prop_summary$Year[1:4])

# Analyze difference in proportion between years
# Create version of injuries_ebikeprop_year that only has 2021 -> 2024
injuries_ebike_21 <- (injuries_ebikeprop_year |>
                        filter(
                          Year == 2021
                        ))$ebike
injuries_ebike_22 <- (injuries_ebikeprop_year |>
                        filter(
                          Year == 2022
                        ))$ebike
injuries_ebike_23 <- (injuries_ebikeprop_year |>
                        filter(
                          Year == 2023
                        ))$ebike
injuries_ebike_24 <- (injuries_ebikeprop_year |>
                        filter(
                          Year == 2024
                        ))$ebike
injuries_ebike_25 <- (injuries_ebikeprop_year |>
                        filter(
                          Year == 2025
                        ))$ebike

size21 = length(injuries_ebike_21)

size22 = length(injuries_ebike_22)

size23 = length(injuries_ebike_23)

size24 = length(injuries_ebike_24)

size25 = length(injuries_ebike_25)

# Find distribution of difference between 21->24
# Point Estimate: 0.000773
point_rate_21to24 = mean(
  head(
    x = year_prop_summary$Diff, 
    n = length(year_prop_summary$Diff) - 1
  ), na.rm = TRUE
) 

# Create sample proportions. We won't be using boot_25 yet, but we'll need it later, so we're making it now.
B = 10000
boot_21 <- data.frame(Prop = rep(NA, B))
boot_22 <- data.frame(Prop = rep(NA, B))
boot_23 <- data.frame(Prop = rep(NA, B))
boot_24 <- data.frame(Prop = rep(NA, B))
boot_25 <- data.frame(Prop = rep(NA, B))

for(i in 1:B){
  cat(i, "/", B, "\n")
  set.seed(i)
  
  samp_prop_21 <- sample(
    x = injuries_ebike_21,
    size = size21,
    replace = TRUE
  )
  samp_prop_22 <- sample(
    x = injuries_ebike_22,
    size = size22,
    replace = TRUE
  )
  samp_prop_23 <- sample(
    x = injuries_ebike_23,
    size = size23,
    replace = TRUE
  )
  samp_prop_24 <- sample(
    x = injuries_ebike_24,
    size = size24,
    replace = TRUE
  )
  samp_prop_25 <- sample(
    x = injuries_ebike_25,
    size = size25,
    replace = TRUE
  )
  
  boot_21$Prop[i] = mean(samp_prop_21)
  boot_22$Prop[i] = mean(samp_prop_22)
  boot_23$Prop[i] = mean(samp_prop_23)
  boot_24$Prop[i] = mean(samp_prop_24)
  boot_25$Prop[i] = mean(samp_prop_25)
}
rate_21to22 <- boot_22 - boot_21
rate_22to23 <- boot_23 - boot_22
rate_23to24 <- boot_24 - boot_23
rate_24to25 <- boot_25 - boot_24

rate_21to24 <- data.frame(
  Rate = rowMeans(
    bind_cols(rate_21to22, rate_22to23, rate_23to24)
    )
  )
rate_24to25 <- data.frame(Rate = rate_24to25$Prop)

# Plot
num_bins_21to24 = signif(
  sqrt(
    nrow(rate_21to24)
    ), 
  1
  )
lower_rate_21to24 = floor(
  min(rate_21to24$Rate)*50000
  )/50000
upper_rate_21to24 = ceiling(
  max(rate_21to24$Rate)*50000
  )/50000

ggplot(
  data = rate_21to24,
  mapping = aes(
    x = Rate
  )
) +
  geom_histogram(
    bins = num_bins_21to24
  ) +
  geom_vline(
    xintercept = quantile(rate_21to24$Rate, c(.025, .975)),
    color = "magenta",
    linewidth = 1
  ) +
  geom_vline(
    xintercept = point_rate_21to24,
    color = "red",
    linewidth = 1
  ) +
  annotate(
    "text",
    x = quantile(rate_21to24$Rate, .025) - 4.5e-05,
    y = 250,
    label = paste(
      "Lower Bound (\u03b1 = 0.95)", "\n",
      signif(quantile(rate_21to24$Rate, .025), 3)
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = quantile(rate_21to24$Rate, .975) + 4.5e-05,
    y = 250,
    label = paste(
      "Upper Bound (\u03b1 = 0.95)", "\n",
      signif(quantile(rate_21to24$Rate, .975), 3)
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = mean(point_rate_21to24) - 3.8e-05,
    y = 320,
    label = paste(
      "Point Estimate", "\n",
      signif(point_rate_21to24, 3)
    ),
    color = "red",
    size = 4
  ) +
  labs(
    title = "Difference in Sample Proportions of Electric Bike Reports Between Years \n(2021 through 2024)",
    x = "Proportion Difference",
    y = "Count"
  ) +
  scale_x_continuous(
    breaks = seq(
      signif(lower_rate_21to24, 1), 
      signif(upper_rate_21to24, 1), 
      5e-05)
  ) +
  coord_cartesian(xlim = c(lower_rate_21to24, upper_rate_21to24)) +
  theme_classic()

# Find distribution of difference between 24->25
# Point estimate: 0.00219
point_rate_24to25 <- mean(injuries_ebike_25) - mean(injuries_ebike_24)

# Plot
num_bins_24to25 = signif(
  sqrt(
    nrow(rate_24to25)
    ), 
  1
  )
lower_24to25 = floor(
  min(rate_24to25$Rate)*10000
  )/10000
upper_24to25 = ceiling(
  max(rate_24to25$Rate)*10000
  )/10000

ggplot(
  data = rate_24to25,
  mapping = aes(
    x = Rate
  )
) +
  geom_histogram(
    bins = num_bins_24to25
  ) +
  geom_vline(
    xintercept = quantile(rate_24to25$Rate, c(.025, .975)),
    color = "magenta",
    linewidth = 1
  ) +
  geom_vline(
    xintercept = point_rate_24to25,
    color = "red",
    linewidth = 1
  ) +
  annotate(
    "text",
    x = quantile(rate_24to25$Rate, .025) - 2.2e-4,
    y = 200,
    label = paste(
      "Lower Bound (\u03b1 = 0.95)", "\n",
      signif(quantile(rate_24to25$Rate, .025), 3)
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = quantile(rate_24to25$Rate, .975) + 2.2e-4,
    y = 200,
    label = paste(
      "Upper Bound (\u03b1 = 0.95)", "\n",
      signif(quantile(rate_24to25$Rate, .975), 3)
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = point_rate_24to25 + 1.6e-4,
    y = 350,
    label = paste(
      "Point Estimate", "\n",
      signif(point_rate_24to25, 3)
    ),
    color = "darkred",
    size = 4
  ) +
  labs(
    title = "Difference in Sample Proportions of Electric Bike Reports Between Years \n(2024 to 2025 only)",
    x = "Proportion Difference",
    y = "Count"
  ) +
  scale_x_continuous(
    breaks = seq(
      lower_24to25,
      upper_24to25,
      1e-4
    )
  ) +
  coord_cartesian(xlim = c(lower_24to25, upper_24to25)) +
  theme_classic()

# Find distribution of difference between 21->24 and 24->25
# Point Estimate: 0.00143
point_rate_diff <- last(year_prop_summary$Diff) - mean(
  head(
    x = year_prop_summary$Diff, 
    n = length(year_prop_summary$Diff) - 1
  ), na.rm = TRUE
) 

# Bootstrapping
diff_rate_21to25 <- rate_24to25 - rate_21to24

# Plot
num_bins_rate = signif(
  sqrt(
    nrow(diff_rate_21to25)
    ), 
  1
  )
lower_rate = floor(
  min(diff_rate_21to25$Rate)*10000
  )/10000
upper_rate = ceiling(
  max(diff_rate_21to25$Rate)*10000
  )/10000

ggplot(
  data = diff_rate_21to25,
  mapping = aes(
    x = Rate
  )
) +
  geom_histogram(
    bins = num_bins_rate
  ) +
  geom_vline(
    xintercept = quantile(
      diff_rate_21to25$Rate, 
      c(.025, .975)
      ),
    color = "magenta",
    linewidth = 1
  ) +
  geom_vline(
    xintercept = point_rate,
    color = "red",
    linewidth = 1
  ) +
  annotate(
    "text",
    x = quantile(diff_rate_21to25$Rate, 0.025) - 2.5e-04,
    y = 150,
    label = paste(
      "Lower Bound (\u03b1 = 0.95)", "\n",
      signif(
        quantile(diff_rate_21to25$Rate, 0.25), 3
        )
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = quantile(diff_rate_21to25$Rate, 0.975) + 2.5e-04,
    y = 150,
    label = paste(
      "Upper Bound (\u03b1 = 0.95)", "\n",
      signif(
        quantile(diff_rate_21to25$Rate, 0.975), 3
        )
    ),
    color = "magenta",
    size = 4
  ) +
  annotate(
    "text",
    x = point_rate_diff + .00018,
    y = 350,
    label = paste(
      "Point Estimate", "\n",
      signif(point_rate_diff, 3)
    ),
    color = "darkred",
    size = 4
  )  +
  labs(
    title = "Difference in Sample Rate (2024 -> 2025 vs. 2021 -> 2024)",
    x = "Rate Difference",
    y = "Count"
  ) +
  scale_x_continuous(
    breaks = seq(
      lower_rate,
      upper_rate,
      5e-04
    )
  ) +
  coord_cartesian(xlim = c(lower_rate, upper_rate)) +
  theme_classic()
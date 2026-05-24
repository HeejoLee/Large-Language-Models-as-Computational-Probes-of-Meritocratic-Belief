library(haven)
library(dplyr)
library(tidyr)
library(survey)
library(broom)

wvs <- read_dta("C:/Users/leehj/OneDrive - The Pennsylvania State University/meritocracy/WVS_Cross-National_Wave_7_stata_v6_0.dta")

wvs_kr_us <- wvs %>%
  filter(B_COUNTRY %in% c(410, 840)) %>%
  select(B_COUNTRY, Q110, Q106, Q108, W_WEIGHT) %>%
  mutate(
    across(c(Q110, Q106, Q108, W_WEIGHT), as.numeric),
    across(c(Q110, Q106, Q108), ~ ifelse(.x < 0, NA, .x)),
    perception = ifelse(!is.na(Q110), 11 - Q110, NA),
    normative = Q106,
    prescription = Q108,
    weight = W_WEIGHT,
    country = case_when(
      B_COUNTRY == 410 ~ "South Korea",
      B_COUNTRY == 840 ~ "United States"
    )
  ) %>%
  filter(!is.na(country), !is.na(weight), weight > 0)

# Weighted means
wvs_summary <- wvs_kr_us %>%
  group_by(country) %>%
  summarise(
    perception_mean = weighted.mean(perception, weight, na.rm = TRUE),
    normative_mean = weighted.mean(normative, weight, na.rm = TRUE),
    prescription_mean = weighted.mean(prescription, weight, na.rm = TRUE),
    n_perception = sum(!is.na(perception)),
    n_normative = sum(!is.na(normative)),
    n_prescription = sum(!is.na(prescription)),
    .groups = "drop"
  )

print(wvs_summary)

# Survey design for item-level t-tests
wvs_design <- svydesign(
  ids = ~1,
  weights = ~weight,
  data = wvs_kr_us
)

# Weighted t-tests by item
ttest_perception <- svyttest(perception ~ country, design = wvs_design)
ttest_normative <- svyttest(normative ~ country, design = wvs_design)
ttest_prescription <- svyttest(prescription ~ country, design = wvs_design)

ttest_results <- bind_rows(
  tidy(ttest_perception) %>% mutate(question_type = "Perception"),
  tidy(ttest_normative) %>% mutate(question_type = "Normative"),
  tidy(ttest_prescription) %>% mutate(question_type = "Prescription")
) %>%
  select(question_type, estimate, statistic, p.value, parameter, conf.low, conf.high)

print(ttest_results)

# Explicit South Korea - United States mean differences
mean_diff_table <- wvs_summary %>%
  pivot_longer(
    cols = c(perception_mean, normative_mean, prescription_mean),
    names_to = "question_type",
    values_to = "mean"
  ) %>%
  mutate(
    question_type = case_when(
      question_type == "perception_mean" ~ "Perception",
      question_type == "normative_mean" ~ "Normative",
      question_type == "prescription_mean" ~ "Prescription"
    )
  ) %>%
  pivot_wider(names_from = country, values_from = mean) %>%
  mutate(
    kr_minus_us = `South Korea` - `United States`
  )

print(mean_diff_table)

# Long format for regression
wvs_long <- wvs_kr_us %>%
  select(country, weight, perception, normative, prescription) %>%
  pivot_longer(
    cols = c(perception, normative, prescription),
    names_to = "question_type",
    values_to = "meritocracy_score"
  ) %>%
  filter(!is.na(meritocracy_score)) %>%
  mutate(
    country = factor(country, levels = c("United States", "South Korea")),
    question_type = factor(
      question_type,
      levels = c("normative", "perception", "prescription")
    )
  )

# Survey design for regression
wvs_long_design <- svydesign(
  ids = ~1,
  weights = ~weight,
  data = wvs_long
)

# Weighted regression
wvs_reg <- svyglm(
  meritocracy_score ~ country * question_type,
  design = wvs_long_design
)

summary(wvs_reg)

wvs_reg_table <- tidy(wvs_reg, conf.int = TRUE) %>%
  select(term, estimate, std.error, statistic, p.value, conf.low, conf.high)

print(wvs_reg_table)
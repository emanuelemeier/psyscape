# =============================================================================
# STUDY 1 — Residual Infection-Related Fear, Health Anxiety, and
#           Place Avoidance in Shared Service Environments
#
# Paper: "Shared but Feared: A Vulnerability-Sensitive Account of Consumer
#         Responses to Post-Crisis Service Environments"
#
# Design:  Cross-sectional survey, N = 425 (after response-time exclusion)
# Test:    SEM mediation model — Fear → Health Anxiety → Place Avoidance
#          Estimator: ML, FIML for missing data, bootstrapped SE (B = 5000)
#          Covariates: age, gender (binary), risk-taking (health/security, social)
# H3:      Multi-group SEM — medical vulnerability moderates Fear → PersonalAnx
#
# Input:   data/data_anonymised.csv
# Outputs: output/tables/*, output/figures/*, output/models/*
# =============================================================================


# -----------------------------------------------------------------------------
# 0. SETUP
# -----------------------------------------------------------------------------

options(stringsAsFactors = FALSE)
set.seed(1234)

packages <- c(
  "dplyr", "tidyr", "tibble", "purrr", "ggplot2",
  "psych", "effectsize", "apaTables",
  "lavaan", "flextable", "officer"
)
to_install <- packages[!vapply(packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(to_install)) install.packages(to_install)
invisible(lapply(packages, library, character.only = TRUE))

dir.create("output/tables",  showWarnings = FALSE, recursive = TRUE)
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("output/models",  showWarnings = FALSE, recursive = TRUE)


# -----------------------------------------------------------------------------
# 1. DATA LOADING AND CLEANING
# -----------------------------------------------------------------------------

data_raw <- read.csv("data/data_anonymised.csv")

message(sprintf("Raw N = %d", nrow(data_raw)))

# Gender factor
data_raw <- data_raw %>%
  mutate(
    gender = factor(
      Q12,
      levels = c(1, 2, 3, 4),
      labels = c("Homme", "Femme", "Non-binaire/transgenre", "Ne souhaite pas répondre")
    )
  )

# Response-time exclusion (< 300 s = implausibly fast, < 5 min)
db <- data_raw %>% filter(tp > 300)
message(sprintf("N after tp > 300 filter = %d (excluded: %d)",
                nrow(db), nrow(data_raw) - nrow(db)))

# Randomisation check: does exclusion differ by gender?
tmp_gender <- data_raw %>%
  filter(gender %in% c("Homme", "Femme")) %>% droplevels()
chi_tp <- chisq.test(table(tmp_gender$gender, tmp_gender$tp > 300))
message(sprintf("Chi-sq gender × tp filter: χ²(1) = %.3f, p = %.3f",
                chi_tp$statistic, chi_tp$p.value))

message("\nCondition distribution:")
print(table(db$Cond, useNA = "ifany"))


# -----------------------------------------------------------------------------
# 2. ITEM DEFINITIONS
# -----------------------------------------------------------------------------

# --- Q6: Avoidance of public service environments (5 items used; 1–5 scale)
# Adapted from Meier & Dubousson (2023)
# Full 7-item battery; 5 place-avoidance items selected a priori
items_PlaceAvoidance <- c("Q6_1", "Q6_3", "Q6_5", "Q6_6", "Q6_7")
labels_PlaceAvoidance <- c(
  "Avoid public transport",
  "Avoid large stores",
  "Avoid bars/restaurants",
  "Avoid public spaces",
  "Avoid queues"
)

# --- Q3: Residual infection-related fear (5 items; 1–5 scale)
# Adapted from Kira et al. (2021) — infection dimension only
# Other dimensions retained for robustness
items_fear_infection <- paste0("Q3_", 1:5)
items_fear_economic  <- paste0("Q3_", 6:8)
items_fear_isolation <- paste0("Q3_", 9:11)

# --- Q17: Health anxiety — Fear of Illness and Virus Evaluation (FIVE; Cottin et al., 2021)
# Personal (contamination/illness concerns): Q17_1–Q17_4  [4 items, α ≈ .87]
# Interpersonal (social limitations/disruptions): Q17_5–Q17_8 [4 items, α ≈ .79]
# (Additional subscales measured but not focal)
items_Anxiety_personal      <- c("Q17_1", "Q17_2", "Q17_3", "Q17_4")
items_Anxiety_interpersonal <- c("Q17_5", "Q17_6", "Q17_7", "Q17_8")
items_Anxiety_limitations   <- c("Q17_9",  "Q17_10", "Q17_12", "Q17_14", "Q17_15", "Q17_16")
items_Anxiety_economic      <- c("Q17_11", "Q17_13", "Q17_17", "Q17_18")

# --- Q4: Risk-taking — DOSPERT (Blais & Weber, 2006); 1–7 scale
items_risk_health  <- c("Q4_2", "Q4_4", "Q4_5", "Q4_6", "Q4_9",  "Q4_10")
items_risk_social  <- c("Q4_1", "Q4_3", "Q4_7", "Q4_8", "Q4_11", "Q4_12")

# --- Q5: Shopping value (not focal in Study 1; computed for completeness)
items_Shopping_Uti  <- paste0("Q5_", 1:11)
items_Shopping_Hedo <- paste0("Q5_", 12:24)


# -----------------------------------------------------------------------------
# 3. COMPOSITE SCALE SCORES
# -----------------------------------------------------------------------------

db <- db %>%
  mutate(
    # Fear of infection (focal; 5 items, 1–5)
    fear_infection  = rowMeans(across(all_of(items_fear_infection)), na.rm = TRUE),
    fear_economic   = rowMeans(across(all_of(items_fear_economic)),  na.rm = TRUE),
    fear_isolation  = rowMeans(across(all_of(items_fear_isolation)), na.rm = TRUE),

    # Health anxiety subscales (1–5)
    Anxiety_personal      = rowMeans(across(all_of(items_Anxiety_personal)),      na.rm = TRUE),
    Anxiety_interpersonal = rowMeans(across(all_of(items_Anxiety_interpersonal)), na.rm = TRUE),
    Anxiety_limitations   = rowMeans(across(all_of(items_Anxiety_limitations)),   na.rm = TRUE),
    Anxiety_economic      = rowMeans(across(all_of(items_Anxiety_economic)),       na.rm = TRUE),

    # Place avoidance (5-item index; 1–5)
    PlaceAvoidance = rowMeans(across(all_of(items_PlaceAvoidance)), na.rm = TRUE),

    # Risk-taking (1–7)
    risk_taking_HealthSecurity = rowMeans(across(all_of(items_risk_health)), na.rm = TRUE),
    risk_taking_Social         = rowMeans(across(all_of(items_risk_social)), na.rm = TRUE),

    # Shopping value (1–5)
    shop_utilitarian = rowMeans(across(all_of(items_Shopping_Uti)),  na.rm = TRUE),
    shop_hedonic     = rowMeans(across(all_of(items_Shopping_Hedo)), na.rm = TRUE),

    # Medical vulnerability (Q10): 1 = Yes, 2 = No
    objective_risk = case_when(
      Q10 == 1 ~ "Yes",
      Q10 == 2 ~ "No",
      TRUE     ~ NA_character_
    ),

    # COVID-19 exposure (Q8): 1 = Yes, 2 = No; value 6 treated as NA
    covid_binary = case_when(
      Q8 == 1 ~ 1L,
      Q8 == 2 ~ 0L,
      TRUE    ~ NA_integer_
    ),

    # Age (collapsed to 3 ordinal groups matching paper)
    # Paper: 48.7% ≤40, 40.2% 41–60, 6.8% ≥61
    age_group = case_when(
      Q13 %in% c(1, 2, 3) ~ "≤40",
      Q13 %in% c(4, 5)    ~ "41–60",
      Q13 %in% c(6, 7)    ~ "≥61",
      TRUE ~ NA_character_
    ),
    age_group = factor(age_group, levels = c("≤40", "41–60", "≥61")),
    age_ord   = as.numeric(age_group)  # 1, 2, 3 (used as covariate in SEM)
  )

message("\nAge group distribution (paper reports 48.7% / 40.2% / 6.8%):")
print(prop.table(table(db$age_group)) * 100)


# -----------------------------------------------------------------------------
# 4. INTERNAL CONSISTENCY (CRONBACH'S ALPHA)
# -----------------------------------------------------------------------------
# Expected from paper: PlaceAvoidance α = .89, fear_infection α ≈ .90,
# Anxiety_personal α ≈ .87, Anxiety_interpersonal α ≈ .79,
# Risk_Health α ≈ .60, Risk_Social α ≈ .67

scale_list <- list(
  PlaceAvoidance        = items_PlaceAvoidance,
  fear_infection        = items_fear_infection,
  Anxiety_personal      = items_Anxiety_personal,
  Anxiety_interpersonal = items_Anxiety_interpersonal,
  Anxiety_limitations   = items_Anxiety_limitations,
  Anxiety_economic      = items_Anxiety_economic,
  Risk_HealthSecurity   = items_risk_health,
  Risk_Social           = items_risk_social
)

alpha_tbl <- purrr::map_dfr(names(scale_list), function(nm) {
  a <- psych::alpha(db[, scale_list[[nm]]], warnings = FALSE, check.keys = TRUE)
  tibble(scale = nm, n_items = length(scale_list[[nm]]),
         alpha = round(a$total$raw_alpha, 3))
})
message("\nCronbach's alpha:")
print(alpha_tbl)
write.csv(alpha_tbl, "output/tables/alphas_study1.csv", row.names = FALSE)


# -----------------------------------------------------------------------------
# 5. DESCRIPTIVE STATISTICS AND CORRELATIONS (TABLE 1)
# -----------------------------------------------------------------------------
# Paper Table 1: M and SD for 7 variables + correlation matrix

vars_table1 <- c(
  "fear_infection", "Anxiety_personal", "Anxiety_interpersonal",
  "PlaceAvoidance", "risk_taking_HealthSecurity", "risk_taking_Social", "age_ord"
)
labels_table1 <- c(
  "Fear of infection",
  "Health anxiety (personal)",
  "Health anxiety (interpersonal)",
  "Place avoidance",
  "Risk-taking (health/security)",
  "Risk-taking (social)",
  "Age (ordinal)"
)

message("\nDescriptive statistics (Table 1):")
desc <- psych::describe(db[, vars_table1])[, c("n", "mean", "sd", "min", "max")]
print(round(desc, 2))

# APA correlation table → .doc
db_t1 <- db[, vars_table1]
colnames(db_t1) <- labels_table1
apaTables::apa.cor.table(
  db_t1,
  filename     = "output/tables/Table1_Descriptives_Correlations.doc",
  table.number = 1
)
message("Saved: output/tables/Table1_Descriptives_Correlations.doc")


# -----------------------------------------------------------------------------
# 6. SEM — MAIN MEDIATION MODEL (H1/H2) WITH COVARIATES
# -----------------------------------------------------------------------------
# Model: Fear_lat → AnxP_lat → Avoid_lat  (H1: personal pathway)
#        Fear_lat → AnxI_lat → Avoid_lat  (H2: interpersonal < personal)
#
# Reported fit: χ²(198) = 516.48, CFI = .916, TLI = .905,
#               RMSEA = .064 [.057, .070], SRMR = .099
#
# Key paths (Table 2):
#   Fear → AnxP:    β = .34, SE = .048, p < .001, CI [.12, .31]  ← note: CI in paper may be bootstrap CI on unstd.
#   Fear → AnxI:    β = .23, SE = .031, p < .001, CI [.06, .18]
#   AnxP → Avoid:   β = .23, SE = .093, p = .003,  CI [.11, .47]
#   AnxI → Avoid:   β = .03, SE = .104, p = .676,  CI [-.16, .25]
#   Fear → Avoid (direct): β = .23, SE = .049, p < .001
#   Indirect (personal):   β = .08, SE = .020, p = .005, CI [.02, .10]
#   Total:                 β = .32, SE = .048, p < .001
#
# Sample: restricted to Homme/Femme only (N = 397) — paper: "N = 397"

db_sem <- db %>%
  filter(gender %in% c("Homme", "Femme")) %>%
  droplevels() %>%
  mutate(gender_bin = if_else(gender == "Femme", 1L, 0L))

message(sprintf("\nSEM sample (Homme/Femme): N = %d", nrow(db_sem)))

model_study1 <- '
  # --- Measurement model ---
  Fear_lat  =~ Q3_1  + Q3_2  + Q3_3  + Q3_4  + Q3_5
  AnxP_lat  =~ Q17_1 + Q17_2 + Q17_3 + Q17_4
  AnxI_lat  =~ Q17_5 + Q17_6 + Q17_7 + Q17_8
  Avoid_lat =~ Q6_1  + Q6_3  + Q6_5  + Q6_6  + Q6_7

  # --- Structural paths ---
  AnxP_lat  ~ a1*Fear_lat
  AnxI_lat  ~ a2*Fear_lat

  Avoid_lat ~ b1*AnxP_lat + b2*AnxI_lat + cprime*Fear_lat +
              age_ord + gender_bin +
              risk_taking_HealthSecurity + risk_taking_Social

  # --- Indirect and total effects ---
  ind_personal      := a1 * b1
  ind_interpersonal := a2 * b2
  total             := cprime + ind_personal + ind_interpersonal
'

fit_study1 <- sem(
  model_study1,
  data      = db_sem,
  estimator = "ML",       # ML required for bootstrap (not MLR)
  missing   = "fiml",
  se        = "bootstrap",
  bootstrap = 5000
)

message("\n=== Study 1 SEM Results ===")
summary(fit_study1, standardized = TRUE, fit.measures = TRUE, ci = TRUE)

saveRDS(fit_study1, "output/models/sem_study1.rds")

# --- Publication table (Table 2) ---
lab_sem <- c(
  Fear_lat   = "Fear of infection",
  AnxP_lat   = "Personal health anxiety",
  AnxI_lat   = "Interpersonal health anxiety",
  Avoid_lat  = "Place avoidance",
  age_ord    = "Age",
  gender_bin = "Gender (female = 1)",
  risk_taking_HealthSecurity = "Risk-taking (health/security)",
  risk_taking_Social         = "Risk-taking (social)"
)

pe1 <- parameterEstimates(fit_study1, standardized = TRUE, ci = TRUE, boot.ci.type = "perc")

tab2 <- pe1 %>%
  filter(
    (op == "~"  & lhs %in% c("AnxP_lat", "AnxI_lat", "Avoid_lat")) |
    (op == ":=" & lhs %in% c("ind_personal", "ind_interpersonal", "total"))
  ) %>%
  mutate(
    lhs_lab = dplyr::recode(lhs, !!!lab_sem, .default = lhs),
    rhs_lab = dplyr::recode(rhs, !!!lab_sem, .default = rhs),
    Effect = case_when(
      op == "~"  ~ paste0(lhs_lab, " \u2190 ", rhs_lab),
      op == ":=" ~ dplyr::recode(lhs,
        ind_personal      = "Indirect (via personal anxiety)",
        ind_interpersonal = "Indirect (via interpersonal anxiety)",
        total             = "Total effect",
        .default          = lhs)
    ),
    Beta = round(std.all, 2),
    SE   = round(se, 3),
    p    = case_when(
      is.na(pvalue) ~ NA_character_,
      pvalue < .001 ~ "< .001",
      TRUE          ~ sprintf("%.3f", pvalue)
    ),
    CI = sprintf("[%.2f, %.2f]", ci.lower, ci.upper),
    Block = case_when(
      op == ":="                                                   ~ "Indirect & total",
      rhs %in% c("Fear_lat", "AnxP_lat", "AnxI_lat")             ~ "Main paths",
      TRUE                                                         ~ "Covariates"
    )
  ) %>%
  select(Block, Effect, Beta, SE, p, CI) %>%
  arrange(factor(Block, levels = c("Main paths", "Covariates", "Indirect & total")), Effect)

ft2 <- flextable(tab2) %>% autofit()
doc2 <- officer::read_docx() %>%
  officer::body_add_par(
    "Table 2. Structural paths and indirect effects (standardised β, bootstrap 95% CI).",
    style = "heading 2"
  ) %>%
  flextable::body_add_flextable(ft2)
print(doc2, target = "output/tables/Table2_SEM_Study1.docx")
message("Saved: output/tables/Table2_SEM_Study1.docx")


# --- SEM path diagram (optional) ---
if (requireNamespace("tidySEM", quietly = TRUE)) {
  L     <- tidySEM::get_layout(fit_study1, layout_algorithm = "layout_as_tree")
  p_sem <- tidySEM::graph_sem(fit_study1, layout = L, standardized = TRUE)
  ggplot2::ggsave("output/figures/Fig1_SEM_path_diagram.png",
                  p_sem, width = 10, height = 7, dpi = 300)
  message("Saved: output/figures/Fig1_SEM_path_diagram.png")
}


# -----------------------------------------------------------------------------
# 7. H3 — MULTI-GROUP SEM: MEDICAL VULNERABILITY AS MODERATOR
# -----------------------------------------------------------------------------
# Test: does the Fear_lat → AnxP_lat path (a1) differ between
#       medically vulnerable (Q10 = 1, N = 44) and non-vulnerable (Q10 = 2, N = 352)?
#
# Paper result: Δχ²(1) = 0.32, p = .57 → H3 not supported
# Group estimates: β = .17 (no vulnerability) vs β = .22 (vulnerable), Δβ = .05, p = .57

db_h3 <- db_sem %>%
  mutate(
    objective_risk = factor(trimws(as.character(objective_risk)),
                            levels = c("No", "Yes"))
  ) %>%
  filter(!is.na(objective_risk))

message(sprintf("\nH3 sample: No = %d, Yes = %d",
                sum(db_h3$objective_risk == "No"),
                sum(db_h3$objective_risk == "Yes")))

# Constrained model (a1 equal = no moderation)
model_H3_equal <- '
  Fear_lat  =~ Q3_1  + Q3_2  + Q3_3  + Q3_4  + Q3_5
  AnxP_lat  =~ Q17_1 + Q17_2 + Q17_3 + Q17_4
  AnxI_lat  =~ Q17_5 + Q17_6 + Q17_7 + Q17_8
  Avoid_lat =~ Q6_1  + Q6_3  + Q6_5  + Q6_6  + Q6_7

  AnxP_lat  ~ a1*Fear_lat
  AnxI_lat  ~ a2*Fear_lat
  Avoid_lat ~ b1*AnxP_lat + b2*AnxI_lat + cprime*Fear_lat +
              age_ord + gender_bin + risk_taking_HealthSecurity + risk_taking_Social
'

# Free model (a1 differs by group)
model_H3_free <- '
  Fear_lat  =~ Q3_1  + Q3_2  + Q3_3  + Q3_4  + Q3_5
  AnxP_lat  =~ Q17_1 + Q17_2 + Q17_3 + Q17_4
  AnxI_lat  =~ Q17_5 + Q17_6 + Q17_7 + Q17_8
  Avoid_lat =~ Q6_1  + Q6_3  + Q6_5  + Q6_6  + Q6_7

  AnxP_lat  ~ c(a1_no, a1_yes)*Fear_lat
  AnxI_lat  ~ a2*Fear_lat
  Avoid_lat ~ b1*AnxP_lat + b2*AnxI_lat + cprime*Fear_lat +
              age_ord + gender_bin + risk_taking_HealthSecurity + risk_taking_Social

  diff_a1 := a1_yes - a1_no
'

fit_H3_equal <- sem(model_H3_equal, data = db_h3,
                    group = "objective_risk", group.equal = "loadings",
                    missing = "fiml", estimator = "ML")

fit_H3_free  <- sem(model_H3_free,  data = db_h3,
                    group = "objective_risk", group.equal = "loadings",
                    missing = "fiml", estimator = "ML")

h3_lr <- anova(fit_H3_equal, fit_H3_free)

message("\n=== H3 Likelihood-ratio test ===")
print(h3_lr)
# Expected: Δχ²(1) = 0.32, p = .57

pe_h3 <- parameterEstimates(fit_H3_free, standardized = TRUE, ci = TRUE)

a1_by_group <- pe_h3 %>%
  filter(op == "~", lhs == "AnxP_lat", rhs == "Fear_lat") %>%
  select(group, est, se, z, pvalue, std.all, ci.lower, ci.upper)
message("\na1 by group (expected: .17 / .22):")
print(a1_by_group)

diff_a1 <- pe_h3 %>%
  filter(op == ":=", lhs == "diff_a1") %>%
  select(est, se, z, pvalue, ci.lower, ci.upper)
message("\ndiff_a1 (expected: .05, p = .57):")
print(diff_a1)

saveRDS(fit_H3_free, "output/models/sem_H3_free.rds")


# =============================================================================
# END OF STUDY 1
# =============================================================================
message("\nStudy 1 complete. Outputs in output/")

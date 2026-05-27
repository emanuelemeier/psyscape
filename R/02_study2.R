# =============================================================================
# STUDY 2 — Servicescape Experiment: Store Density × Sanitary Signals
#
# Paper: "Shared but Feared: A Vulnerability-Sensitive Account of Consumer
#         Responses to Post-Crisis Service Environments"
#
# Design:  2 (Density: High vs. Low) × 2 (Sanitary signals: Present vs. Absent)
#          between-subjects, N = 425 (same filtered sample as Study 1)
#
# H4: Store density → shopping satisfaction (direct −; indirect via crowding)
# H5: Density × Signals interaction attenuates negative density effect

# Estimator: ML + bootstrap (B = 5000) for main SEM and exploratory moderation
#            Effect coding (−.5 / +.5) for experimental predictors
#
# Input:   db object from 01_study1.R (must be sourced first)
# =============================================================================


# -----------------------------------------------------------------------------
# 0. SETUP
# -----------------------------------------------------------------------------

if (!exists("db")) {
  message("'db' not found — sourcing Study 1 script first...")
  source("R/01_study1.R")
}

extra_pkgs <- c("lavaan", "dplyr", "ggplot2", "tibble", "flextable", "officer")
invisible(lapply(extra_pkgs, library, character.only = TRUE))


# -----------------------------------------------------------------------------
# 1. EXPERIMENTAL CONDITION CODING
# -----------------------------------------------------------------------------
# Condition labels: HDNS = High Density / No Signals
#                   HDYS = High Density / Yes Signals
#                   LDNS = Low Density  / No Signals
#                   LDYS = Low Density  / Yes Signals
#
# Paper reports (after tp>300 filter):
#   HDNS: N = 72 | HDYS: N = 125 | LDNS: N = 94 | LDYS: N = 134

db2 <- db %>%
  mutate(
    Cond = as.character(Cond),

    density  = case_when(
      Cond %in% c("HDNS", "HDYS") ~ 1L,
      Cond %in% c("LDNS", "LDYS") ~ 0L,
      TRUE ~ NA_integer_
    ),
    signals  = case_when(
      Cond %in% c("HDYS", "LDYS") ~ 1L,
      Cond %in% c("HDNS", "LDNS") ~ 0L,
      TRUE ~ NA_integer_
    ),

    # Effect coding (−.5 = reference, +.5 = treatment)
    # Preferred over dummy coding for 2×2 experimental designs:
    # main effects represent averages across the other factor level
    density_ec  = ifelse(density == 1,  0.5, -0.5),
    signals_ec  = ifelse(signals == 1,  0.5, -0.5),
    densXsig_ec = density_ec * signals_ec,

    density_f = factor(density, levels = c(0, 1), labels = c("Low", "High")),
    signals_f = factor(signals, levels = c(0, 1), labels = c("Absent", "Present"))
  )

stopifnot(!any(is.na(db2$density)), !any(is.na(db2$signals)))

message("\nCondition N after tp filter (paper: HDNS=72, HDYS=125, LDNS=94, LDYS=134):")
print(table(db2$Cond))


# -----------------------------------------------------------------------------
# 2. SCALE CONSTRUCTION — STUDY 2 OUTCOMES
# -----------------------------------------------------------------------------

rev_17 <- function(x) ifelse(is.na(x), NA_real_, 8L - x)

db2 <- db2 %>%
  mutate(
    Q1_3_rev = rev_17(Q1_3),  # Perceived crowding item (reversed)
    Q1_7_rev = rev_17(Q1_7),  # Return intention item (reversed)

    # Perceived crowding: 4 items, 1–7 (α ≈ .93 reported in paper)
    # Adapted from Eroglu et al. (2022)
    perceived_crowding    = rowMeans(cbind(Q1_1, Q1_2, Q1_3_rev, Q1_4), na.rm = TRUE),

    # Shopping satisfaction: 2 items, 1–7 (r ≈ .71)
    # Adapted from Eroglu et al. (2022)
    shopping_satisfaction = rowMeans(cbind(Q1_5, Q1_6), na.rm = TRUE),

    # Return intention: 2 items (not focal, computed for completeness)
    return_intention      = rowMeans(cbind(Q1_7_rev, Q1_8), na.rm = TRUE)
  )

# Quick alpha check
invisible({
  a_crowd <- psych::alpha(db2[, c("Q1_1","Q1_2","Q1_3_rev","Q1_4")], warnings=FALSE)
  a_sat   <- psych::alpha(db2[, c("Q1_5","Q1_6")], warnings=FALSE)
  message(sprintf("Alpha – Perceived crowding: %.3f (paper: ~.93)",
                  a_crowd$total$raw_alpha))
  message(sprintf("Alpha/r – Shopping satisfaction: %.3f (paper: ~.71)",
                  a_sat$total$raw_alpha))
})


# -----------------------------------------------------------------------------
# 3. MANIPULATION CHECK
# -----------------------------------------------------------------------------
# Paper: Density → crowding β = .85, p < .001 (strong confirmation)
#        Signals → crowding β = .13, p = .003
#        Interaction n.s. (p = .085)

mc <- lm(perceived_crowding ~ density_f * signals_f, data = db2)
message("\nManipulation check ANOVA:")
print(anova(mc))

cell_means <- db2 %>%
  group_by(density_f, signals_f) %>%
  summarise(
    n        = sum(!is.na(perceived_crowding)),
    M_crowd  = round(mean(perceived_crowding,    na.rm = TRUE), 2),
    SD_crowd = round(sd(perceived_crowding,      na.rm = TRUE), 2),
    M_sat    = round(mean(shopping_satisfaction, na.rm = TRUE), 2),
    SD_sat   = round(sd(shopping_satisfaction,   na.rm = TRUE), 2),
    .groups  = "drop"
  )

message("\nCell means (paper reports LDNS/LDYS M_sat ≈ 4.69/4.63; HDNS ≈ 3.46, HDYS ≈ 4.22):")
print(cell_means)
write.csv(cell_means, "output/tables/study2_cell_means.csv", row.names = FALSE)


# -----------------------------------------------------------------------------
# 3b. PRIMARY FACTORIAL ANALYSIS — 2 × 2 ANOVA ON SHOPPING SATISFACTION
# -----------------------------------------------------------------------------
# Reviewer 2: for a fully-crossed 2 × 2 design the primary inferential test is a
# two-way ANOVA. We report Type III tests using orthogonal (sum-to-zero)
# contrasts; the SEM (Section 5) is retained as a complementary mediation test.
# Paper: density            F(1, 412) = 31.34, p < .001, eta2p = .07
#        signals            F(1, 412) =  5.73, p = .017, eta2p = .01
#        density × signals  F(1, 412) =  7.78, p = .006, eta2p = .02

aov_sat <- lm(shopping_satisfaction ~ density_f * signals_f, data = db2,
              contrasts = list(density_f = contr.sum, signals_f = contr.sum))

# Type III tests via marginal single-term deletion (base R; equivalent to
# car::Anova(type = 3) under orthogonal contrasts)
anova_sat <- drop1(aov_sat, ~ density_f * signals_f, test = "F")
message("\n2 x 2 ANOVA (Type III) on shopping satisfaction:")
print(anova_sat)

# Partial eta-squared: SS_effect / (SS_effect + SS_error)
sse   <- sum(residuals(aov_sat)^2)
eta_p <- anova_sat[["Sum of Sq"]] / (anova_sat[["Sum of Sq"]] + sse)
anova_tab <- data.frame(
  term           = rownames(anova_sat),
  df             = 1L,
  SS             = round(anova_sat[["Sum of Sq"]], 3),
  F              = round(anova_sat[["F value"]], 2),
  p              = signif(anova_sat[["Pr(>F)"]], 3),
  partial_eta_sq = round(eta_p, 3)
)
anova_tab <- anova_tab[!is.na(anova_tab$F), ]
message("\nPartial eta-squared (SS_effect / (SS_effect + SS_error)):")
print(anova_tab[, c("term", "partial_eta_sq")])
write.csv(anova_tab, "output/tables/study2_anova_satisfaction.csv", row.names = FALSE)
message("Saved: output/tables/study2_anova_satisfaction.csv")


# -----------------------------------------------------------------------------
# 4. FIGURE 3 — Satisfaction × Density × Signals
# -----------------------------------------------------------------------------

plot_dat <- db2 %>%
  group_by(density_f, signals_f) %>%
  summarise(
    M_sat = mean(shopping_satisfaction, na.rm = TRUE),
    SE    = sd(shopping_satisfaction, na.rm = TRUE) / sqrt(sum(!is.na(shopping_satisfaction))),
    .groups = "drop"
  )

fig3 <- ggplot(plot_dat,
               aes(x = density_f, y = M_sat,
                   group = signals_f, linetype = signals_f)) +
  geom_line(linewidth = 0.9, colour = "black") +
  geom_point(size = 3,       colour = "black") +
  geom_errorbar(aes(ymin = M_sat - SE, ymax = M_sat + SE),
                width = .06, colour = "black") +
  scale_linetype_manual(
    values = c("solid", "dashed"),
    name   = "Sanitary signals",
    labels = c("Absent", "Present")
  ) +
  labs(x = "Store density", y = "Shopping satisfaction (M ± SE)") +
  theme_classic(base_size = 12)

ggplot2::ggsave("output/figures/Fig3_Satisfaction_Interaction.png",
                fig3, width = 7, height = 5, dpi = 300)
message("Saved: output/figures/Fig3_Satisfaction_Interaction.png")


# -----------------------------------------------------------------------------
# 5. MAIN SEM: H4 AND H5
# -----------------------------------------------------------------------------
# Model:
#   Crowding =~ Q1_1 + Q1_2 + Q1_3_rev + Q1_4
#   Sat      =~ Q1_5 + Q1_6
#   Crowding ~ a*density_ec + aS*signals_ec + aInt*densXsig_ec
#   Sat      ~ b*Crowding + c*density_ec + cS*signals_ec + cInt*densXsig_ec
#
# Paper results:
#   Density → Crowding (a):   β = .85, p < .001  (manipulation check confirmed)
#   Signals → Crowding (aS):  β = .13, p = .003
#   Crowding → Sat (b):       β = −.04, p = .715  (H4 indirect NOT supported)
#   Density → Sat direct (c): β = −.41, p < .001
#   Density × Signals (cInt): β = .27,  p = .003  (H5 SUPPORTED)
#   Indirect (density via crowding): β = −.04, 95% CI [−.72, .45] n.s.
#
# Fit (CFA step): χ²(20) = 58.50, CFI = .973, TLI = .956, RMSEA = .067

model_study2 <- '
  # --- Measurement ---
  Crowding =~ Q1_1 + Q1_2 + Q1_3_rev + Q1_4
  Sat      =~ Q1_5 + Q1_6

  # --- Structural ---
  Crowding ~ a*density_ec + aS*signals_ec + aInt*densXsig_ec
  Sat      ~ b*Crowding + c*density_ec + cS*signals_ec + cInt*densXsig_ec

  # --- Randomization constraint (uncorrelated by design) ---
  density_ec ~~ 0*signals_ec

  # --- Indirect and total effect of density on Sat via Crowding ---
  ind := a * b
  tot := c + ind
'

fit_study2 <- sem(
  model_study2,
  data      = db2,
  estimator = "ML",
  missing   = "fiml",
  se        = "bootstrap",
  bootstrap = 5000
)

message("\n=== Study 2 Main SEM (H4/H5) ===")
summary(fit_study2, standardized = TRUE, fit.measures = TRUE, ci = TRUE)

saveRDS(fit_study2, "output/models/sem_study2_main.rds")

# Parameter table
tab_s2 <- parameterEstimates(fit_study2, standardized = TRUE, ci = TRUE) %>%
  filter(op %in% c("~", ":=")) %>%
  select(lhs, op, rhs, est, se, z, pvalue, ci.lower, ci.upper, std.all)

write.csv(tab_s2, "output/tables/study2_sem_paths.csv", row.names = FALSE)
message("Saved: output/tables/study2_sem_paths.csv")


# -----------------------------------------------------------------------------
# 6. EXPLORATORY ANALYSIS: FEAR × SIGNALS MODERATION (Figure 4)
# -----------------------------------------------------------------------------
# Research question: Does residual infection-related fear moderate the effect
# of sanitary signals on shopping satisfaction?
#
# Paper result: β(interaction) = .10, p = .042
# Simple slopes: effect of signals larger at +1SD fear than at −1SD fear
#
# Method: composite fear score (mean Q3_1–Q3_5) mean-centred;
#         interaction = signals_ec × fear_c
# Estimator: MLR (robust) — more stable than bootstrap for moderation
#            with unequal cell sizes

db2_mod <- db2 %>%
  mutate(
    fear_c       = as.numeric(scale(fear_infection, center = TRUE, scale = FALSE)),
    int_sig_fear = signals_ec * fear_c
  )

model_fear_mod <- '
  # --- Measurement ---
  Crowding =~ Q1_1 + Q1_2 + Q1_3_rev + Q1_4
  Sat      =~ Q1_5 + Q1_6

  # --- Structural ---
  Crowding ~ density_ec + signals_ec + densXsig_ec

  Sat ~ density_ec + signals_ec + densXsig_ec + Crowding +
        fear_c + int_sig_fear

  density_ec ~~ 0*signals_ec
'

fit_fear_mod <- sem(
  model_fear_mod,
  data      = db2_mod,
  estimator = "MLR",    # robust ML (Huber-White SE); stable for interaction terms
  missing   = "fiml",
  fixed.x   = FALSE
)

message("\n=== Exploratory: Fear × Signals moderation ===")
summary(fit_fear_mod, standardized = TRUE, fit.measures = TRUE, ci = TRUE)

# Key interaction term (paper: β = .10, p = .042)
pe_mod <- parameterEstimates(fit_fear_mod, standardized = TRUE, ci = TRUE)
message("\nKey moderation term (expected: β = .10, p = .042):")
print(pe_mod %>%
  filter(op == "~", lhs == "Sat",
         rhs %in% c("signals_ec", "fear_c", "int_sig_fear")) %>%
  select(rhs, std.all, se, z, pvalue, ci.lower, ci.upper))

saveRDS(fit_fear_mod, "output/models/sem_study2_fear_moderation.rds")


# --- Simple slopes ---
pe_raw  <- parameterEstimates(fit_fear_mod, standardized = FALSE)
b_sig   <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "signals_ec"]
b_int   <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "int_sig_fear"]
sd_fear <- sd(db2_mod$fear_c, na.rm = TRUE)

slopes <- tibble(
  fear_level            = c("Low fear (−1 SD)", "Mean fear (0)", "High fear (+1 SD)"),
  fear_c                = c(-sd_fear, 0, sd_fear),
  effect_signals_on_Sat = round(b_sig + b_int * fear_c, 3)
)
message("\nSimple slopes (effect of sanitary signals on Sat by fear level):")
print(slopes)
write.csv(slopes, "output/tables/study2_simple_slopes.csv", row.names = FALSE)


# --- Figure 4: Interaction plot ---
b_den  <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "density_ec"]
b_dxs  <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "densXsig_ec"]
b_crw  <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "Crowding"]
b_f    <- pe_raw$est[pe_raw$lhs == "Sat" & pe_raw$op == "~" & pe_raw$rhs == "fear_c"]

newdat <- expand.grid(
  density_ec = c(-0.5, 0.5),
  signals_ec = c(-0.5, 0.5),
  fear_c     = c(-sd_fear, sd_fear),
  Crowding   = 0                    # fixed at mean for net structural effect
) %>%
  as_tibble() %>%
  mutate(
    densXsig_ec  = density_ec * signals_ec,
    int_sig_fear = signals_ec * fear_c,
    density_lab  = ifelse(density_ec < 0, "Low density",       "High density"),
    signals_lab  = ifelse(signals_ec < 0, "Signals absent",    "Signals present"),
    fear_level   = ifelse(fear_c < 0,     "Low fear (−1 SD)",  "High fear (+1 SD)"),
    Sat_hat      = b_den*density_ec + b_sig*signals_ec + b_dxs*densXsig_ec +
                   b_crw*Crowding + b_f*fear_c + b_int*int_sig_fear
  )

fig4 <- ggplot(newdat,
               aes(x = signals_lab, y = Sat_hat,
                   group = fear_level, linetype = fear_level)) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2.5) +
  facet_wrap(~ density_lab) +
  scale_linetype_manual(
    values = c("Low fear (−1 SD)" = "dashed", "High fear (+1 SD)" = "solid")
  ) +
  labs(
    x        = NULL,
    y        = "Predicted satisfaction (relative scale)",
    linetype = NULL,
    caption  = "Crowding fixed at mean. Estimates from MLR SEM structural component."
  ) +
  theme_minimal(base_size = 11) +
  theme(legend.position = "right")

ggplot2::ggsave("output/figures/Fig4_Fear_Signals_Moderation.png",
                fig4, width = 8, height = 5, dpi = 300)
message("Saved: output/figures/Fig4_Fear_Signals_Moderation.png")


# =============================================================================
# END OF STUDY 2
# =============================================================================
message("\nStudy 2 complete. Outputs in output/")

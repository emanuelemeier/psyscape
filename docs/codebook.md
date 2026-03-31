# Codebook — Post-Crisis Servicescapes: Anonymised Dataset and Replication Package

**Dataset:** `data/data_anonymised.csv`  
**Rows:** 476 (raw Qualtrics export, before response-time exclusion)  
**Columns:** 95  
**Separator:** comma (UTF-8)  
**Missing values:** empty string `""`

---

## Anonymisation

The following columns were **removed** from the raw Qualtrics export before sharing:

| Removed column | Reason |
|---|---|
| `Q31` | Researcher/collector name — direct identifier |
| `Q11` | Free-text medical condition description — sensitive quasi-identifier |
| `Progress` | Qualtrics admin metadata |
| `Finished` | Qualtrics admin metadata |
| `DistributionChannel` | Qualtrics admin metadata |

`Adjusted Pumps` was renamed to `Adjusted_Pumps` (space removed for R compatibility).  
A sequential `participant_id` (1–476) was added; it has no link to the original Qualtrics response ID.

---

## Exclusion criterion

The paper reports a final analytic sample of **N = 425** after excluding responses completed in fewer than 300 seconds (`tp < 300`). This filter is applied in the R scripts, not in the dataset itself, so the shared file retains all 476 rows.

---

## Variable dictionary

### Administrative

| Variable | Type | Values | Description |
|---|---|---|---|
| `participant_id` | integer | 1–476 | Sequential anonymous ID (added post-hoc) |
| `Cond` | string | HDNS, HDYS, LDNS, LDYS | Study 2 experimental condition assignment |
| `tp` | integer | seconds | Survey completion time. Exclusion threshold: tp ≤ 300 |

**Condition codes:**  
- `HDNS` = High Density / No Sanitary signals (n = 87 raw; 72 after exclusion)  
- `HDYS` = High Density / Yes Sanitary signals (n = 142 raw; 125 after exclusion)  
- `LDNS` = Low Density / No Sanitary signals (n = 103 raw; 94 after exclusion)  
- `LDYS` = Low Density / Yes Sanitary signals (n = 144 raw; 134 after exclusion)

---

### Study 1 — Focal constructs

#### Q6 — Place Avoidance of Public Service Environments
**Source:** Adapted from Meier & Dubousson (2023)  
**Scale:** 1–5 (1 = Not at all important, 5 = Extremely important)  
**Items used in analysis:** Q6_1, Q6_3, Q6_5, Q6_6, Q6_7 (5 items; α = .89)  
**Composite score:** mean of 5 items

| Variable | Item label (translated) |
|---|---|
| Q6_1 | Avoiding public transport |
| Q6_2 | (measured, not included in focal composite) |
| Q6_3 | Avoiding large stores |
| Q6_4 | (measured, not included in focal composite) |
| Q6_5 | Avoiding bars and restaurants |
| Q6_6 | Avoiding crowded public spaces |
| Q6_7 | Avoiding queues |

---

#### Q3 — Residual Infection-Related Fear
**Source:** Adapted French version of Kira et al. (2021) multidimensional COVID-19 impact scale  
**Scale:** 1–5 (1 = Never, 5 = Very often)  
**Focal subdimension:** infection fear (items Q3_1–Q3_5; 5 items; α ≈ .90)

| Variable | Subdimension | Item (translated) |
|---|---|---|
| Q3_1 | Infection fear | Feared getting infected with COVID-19 |
| Q3_2 | Infection fear | Feared transmitting COVID-19 to others |
| Q3_3 | Infection fear | Feared dying from COVID-19 |
| Q3_4 | Infection fear | Feared being hospitalised due to COVID-19 |
| Q3_5 | Infection fear | Worried about being exposed to COVID-19 in public |
| Q3_6 | Economic fear | Feared losing income due to COVID-19 |
| Q3_7 | Economic fear | Feared job loss |
| Q3_8 | Economic fear | Feared economic consequences |
| Q3_9 | Isolation fear | Feared being isolated from others |
| Q3_10 | Isolation fear | Feared disruption to daily routines |
| Q3_11 | Isolation fear | Feared loss of social contact |

*Note: Q3_6–Q3_11 were measured for robustness analyses; the focal construct uses Q3_1–Q3_5 only.*

---

#### Q17 — Health Anxiety (FIVE scale)
**Source:** Adapted from Cottin et al. (2021) — Fear of Illness and Virus Evaluation (FIVE)  
**Scale:** 1–5 (1 = Strongly disagree, 5 = Strongly agree)

**Subdimensions used in SEM:**
- Personal health anxiety (contamination/illness concerns): Q17_1–Q17_4 (4 items; α ≈ .87)
- Interpersonal health anxiety (social limitations/disruptions): Q17_5–Q17_8 (4 items; α ≈ .79)

| Variable | Subdimension | Item (translated) |
|---|---|---|
| Q17_1 | Personal | I am afraid of becoming seriously ill |
| Q17_2 | Personal | I worry about contracting an infectious disease |
| Q17_3 | Personal | I am concerned about my physical health |
| Q17_4 | Personal | I am afraid that a disease could affect my health permanently |
| Q17_5 | Interpersonal | I am afraid of transmitting an illness to someone else |
| Q17_6 | Interpersonal | I worry about infecting others |
| Q17_7 | Interpersonal | I am concerned about the health of people around me |
| Q17_8 | Interpersonal | I am afraid of causing harm to others by being ill |
| Q17_9 | Limitations | Being ill prevents me from doing what I enjoy |
| Q17_10 | Limitations | Illness affects my social life |
| Q17_11 | Economic | I worry about medical expenses |
| Q17_12 | Limitations | I feel limited in my activities when I am not well |
| Q17_13 | Economic | I am concerned about the financial cost of being ill |
| Q17_14 | Limitations | Illness disrupts my usual schedule |
| Q17_15 | Limitations | Being ill makes it difficult to maintain social relationships |
| Q17_16 | Limitations | I feel isolated when I am unwell |
| Q17_17 | Economic | I worry about the impact of illness on my financial stability |
| Q17_18 | Economic | I am concerned about losing income due to illness |

---

#### Q4 — Risk-Taking Attitudes (DOSPERT)
**Source:** Adapted from Blais & Weber (2006) — Domain-Specific Risk-Taking Scale  
**Scale:** 1–7 (1 = Extremely unlikely, 7 = Extremely likely)

**Subdimensions (6 items each; α ≈ .60 and .67):**

| Variable | Subdimension |
|---|---|
| Q4_1, Q4_3, Q4_7, Q4_8, Q4_11, Q4_12 | Social risk-taking |
| Q4_2, Q4_4, Q4_5, Q4_6, Q4_9, Q4_10 | Health/security risk-taking |

---

#### Q7 — Shopping Value Orientations
**Source:** Adapted shopping value scale  
**Scale:** 1–5  
**Used for:** robustness/descriptive purposes

| Variables | Construct |
|---|---|
| Q7_1–Q7_4 | Shopping value items |

---

### Study 2 — Experimental outcomes

#### Q1 — Study 2 Outcome Items
**Scale:** 1–7 (1 = Strongly disagree, 7 = Strongly agree)  
**Reverse-coded items:** Q1_3 and Q1_7 → recoded as `8 − x`

| Variable | Construct | Direction |
|---|---|---|
| Q1_1 | Perceived crowding | Forward |
| Q1_2 | Perceived crowding | Forward |
| Q1_3 | Perceived crowding | **Reverse** (Q1_3_rev = 8 − Q1_3) |
| Q1_4 | Perceived crowding | Forward |
| Q1_5 | Shopping satisfaction | Forward |
| Q1_6 | Shopping satisfaction | Forward |
| Q1_7 | Return intention | **Reverse** (Q1_7_rev = 8 − Q1_7) |
| Q1_8 | Return intention | Forward |

**Composites:**
- `perceived_crowding` = mean(Q1_1, Q1_2, Q1_3_rev, Q1_4); 4 items; α ≈ .93
- `shopping_satisfaction` = mean(Q1_5, Q1_6); 2 items; r ≈ .71
- `return_intention` = mean(Q1_7_rev, Q1_8); computed but not focal

---

#### Q5 — Shopping Motivations / Hedonic-Utilitarian Value
**Scale:** 1–5  
**Variables:** Q5_1–Q5_24 (24 items)

| Variables | Subdimension |
|---|---|
| Q5_1–Q5_11 | Utilitarian shopping value |
| Q5_12–Q5_24 | Hedonic shopping value |

---

### Demographics and covariates

| Variable | Values | Description |
|---|---|---|
| `Q8` | 1 = Yes, 2 = No, 6 = anomalous (treated as NA) | Prior COVID-19 infection |
| `Q9_1` | open-ended (not used in focal analyses) | COVID-19 sequelae (non-identifying) |
| `Q10` | 1 = Yes, 2 = No | Medically relevant health condition (H3 grouping variable) |
| `Q12` | 1 = Man, 2 = Woman, 3 = Non-binary/transgender, 4 = Prefer not to say | Gender identity |
| `Q13` | 1–7 ordinal age brackets | Age group |

**Age coding in analyses:**  
`age_ord` = 1 (≤40), 2 (41–60), 3 (≥61), derived from Q13 (1–3 → 1; 4–5 → 2; 6–7 → 3)  
Paper sample: 48.7% ≤40, 40.2% 41–60, 6.8% ≥61

**Gender in SEM:**  
Analyses restricted to respondents identifying as Man or Woman (N = 397 after tp filter).  
`gender_bin` = 1 (Woman), 0 (Man)

---

### BART measures (Balloon Analogue Risk Task)

| Variable | Description |
|---|---|
| `Pumps` | Total number of balloon pumps (raw) |
| `Adjusted_Pumps` | Adjusted pump count (excluding popped balloons) — preferred risk measure |
| `total_win` | Total earnings in the BART task |

*These measures were used in correlational robustness analyses in Study 1.*

---

## Computed variables (created in R scripts, not in dataset)

The following variables are derived in the R analysis scripts and are **not** stored in the CSV:

| Derived variable | Formula | Used in |
|---|---|---|
| `fear_infection` | rowMeans(Q3_1:Q3_5) | Study 1 |
| `Anxiety_personal` | rowMeans(Q17_1:Q17_4) | Study 1 |
| `Anxiety_interpersonal` | rowMeans(Q17_5:Q17_8) | Study 1 |
| `PlaceAvoidance` | rowMeans(Q6_1, Q6_3, Q6_5, Q6_6, Q6_7) | Study 1 |
| `risk_taking_HealthSecurity` | rowMeans(Q4_2,4,5,6,9,10) | Study 1 |
| `risk_taking_Social` | rowMeans(Q4_1,3,7,8,11,12) | Study 1 |
| `Q1_3_rev` | 8 − Q1_3 | Study 2 |
| `Q1_7_rev` | 8 − Q1_7 | Study 2 |
| `perceived_crowding` | rowMeans(Q1_1, Q1_2, Q1_3_rev, Q1_4) | Study 2 |
| `shopping_satisfaction` | rowMeans(Q1_5, Q1_6) | Study 2 |
| `density_ec` | −.5 (Low) / +.5 (High) | Study 2 |
| `signals_ec` | −.5 (Absent) / +.5 (Present) | Study 2 |
| `densXsig_ec` | density_ec × signals_ec | Study 2 |
| `fear_c` | fear_infection − mean(fear_infection) | Exploratory moderation |
| `int_sig_fear` | signals_ec × fear_c | Exploratory moderation |
| `age_ord` | 1/2/3 from Q13 | Study 1 SEM covariate |
| `gender_bin` | 1=Woman, 0=Man from Q12 | Study 1 SEM covariate |

# Post-Crisis Servicescapes: Anonymised Dataset and Replication Package

## Citation

> Meier, E., Dubosson, M., & Fragnière, E. (2026). *Shared but Feared: A Vulnerability-Sensitive Account of Consumer Responses to Post-Crisis Service Environments*. Manuscript submitted for publication, *Journal of Retailing and Consumer Services*.  
> Data and analysis scripts: https://doi.org/10.5281/zenodo.19347830 (concept DOI — always resolves to the latest version)

---

## Overview

This repository contains the anonymised dataset, analysis scripts, and codebook for a two-study paper examining how residual infection-related fear shapes consumer responses to shared service environments in a post-pandemic context.

**Study 1** (correlational, N = 425) tests a structural equation mediation model in which residual fear of infection predicts avoidance of public service environments through differentiated forms of health anxiety (personal vs. interpersonal).

**Study 2** (2 × 2 between-subjects experiment, N = 425) examines how store density (high vs. low) and sanitary signals (present vs. absent) influence perceived crowding and shopping satisfaction, and whether individual-level residual fear moderates the effect of sanitary signals.

The shared dataset contains the full anonymised sample (N = 476). The analytic sample used in the paper (N = 425) is obtained through a documented exclusion criterion (responses completed in ≤ 300 seconds), implemented in the R scripts.

---

## Repository structure

```
├── data/
│   └── data_anonymised.csv        # Anonymised dataset (476 rows × 95 cols)
│
├── docs/
│   └── codebook.md                # Variable dictionary, scale sources, coding rules
│
├── R/
│   ├── 01_study1.R                # Study 1: SEM mediation + multi-group H3
│   └── 02_study2.R                # Study 2: 2×2 ANOVA + experimental SEM + moderation
│
├── output/                        # Created by R scripts at runtime
│   ├── figures/
│   ├── tables/
│   └── models/
│
├── renv.lock                      # Package versions for reproducibility
└── README.md                      # This file
```

---

## Data

**File:** `data/data_anonymised.csv`  
**Format:** CSV, comma-separated, UTF-8  
**Rows:** 476 (raw Qualtrics responses)  
**Columns:** 95 (see `docs/codebook.md` for full variable dictionary)

The analytic sample used in the paper is **N = 425** after excluding responses completed in fewer than 300 seconds (`tp > 300`). This filter is applied in the R scripts; all 476 rows are retained in the shared file to allow replication of the exclusion step.

### Anonymisation steps applied

The following were removed from the raw export:
- `Q31` — researcher/collector name (direct identifier)
- `Q11` — free-text medical condition description (sensitive quasi-identifier)
- `Progress`, `Finished`, `DistributionChannel` — Qualtrics admin metadata

A sequential `participant_id` (1–476) was added; it has no link to the original Qualtrics response ID.

---

## Analysis scripts

Scripts should be run in order. Study 2 script sources Study 1 to inherit the filtered `db` object.

```r
source("R/01_study1.R")   # ~5–15 min (bootstrap B = 5000)
source("R/02_study2.R")   # ~3–8 min
```

### Requirements

- R ≥ 4.2.0
- Key packages: `lavaan`, `dplyr`, `tidyr`, `psych`, `ggplot2`, `apaTables`, `flextable`, `officer`, `effectsize`
- Run `renv::restore()` to install the exact package versions used (see `renv.lock`)

### Outputs generated

| File | Description |
|---|---|
| `output/tables/alphas_study1.csv` | Cronbach's alpha for all Study 1 scales |
| `output/tables/Table1_Descriptives_Correlations.doc` | APA correlation table (Table 1 in paper) |
| `output/tables/Table2_SEM_Study1.docx` | SEM structural paths and indirect effects (Table 2) |
| `output/tables/study2_cell_means.csv` | Cell means by condition (Study 2) |
| `output/tables/study2_anova_satisfaction.csv` | 2 × 2 ANOVA (Type III) on shopping satisfaction (Study 2) |
| `output/tables/study2_sem_paths.csv` | Study 2 SEM parameter estimates |
| `output/tables/study2_simple_slopes.csv` | Simple slopes for fear × signals interaction |
| `output/figures/Fig3_Satisfaction_Interaction.png` | Density × signals on satisfaction (Figure 3) |
| `output/figures/Fig4_Fear_Signals_Moderation.png` | Simple slopes plot (Figure 4) |
| `output/models/sem_study1.rds` | Fitted lavaan object — Study 1 main SEM |
| `output/models/sem_H3_free.rds` | Fitted lavaan object — H3 multi-group model |
| `output/models/sem_study2_main.rds` | Fitted lavaan object — Study 2 main SEM |
| `output/models/sem_study2_fear_moderation.rds` | Fitted lavaan object — fear moderation model |

---

## Key analytical decisions documented in scripts

| Decision | Rationale |
|---|---|
| ML estimator + bootstrap (Study 1) | Required for bootstrapped indirect effects in lavaan |
| MLR estimator (Study 2 moderation) | More stable than ML+bootstrap for interaction terms with unequal cell sizes |
| Effect coding (±.5) for Study 2 predictors | Main effects represent marginal means; standard for 2×2 experimental designs |
| FIML for missing data (both studies) | Handles Qualtrics partial-completion patterns without listwise deletion |
| Gender restricted to Man/Woman (Study 1 SEM) | N too small in other categories for stable SEM estimation (N = 397 retained) |
| Q1 reverse coding: 8 − x (not 6 − x) | Q1 items use a 1–7 response format; reverse formula is 8 − x |


---

## Reuse notes

This dataset reflects a specific post-pandemic context (COVID-19) and operationalizes vulnerability through infection-related fear. While the broader theoretical framework concerns vulnerability-sensitive appraisal, vulnerability is operationalized here through infection-related fear in a post-pandemic context.

---

## Licence

Data and scripts are released under the Creative Commons Attribution 4.0 International Licence (CC BY 4.0).  
You are free to use, adapt, and redistribute the material in any medium or format, provided appropriate credit is given.  
No additional restrictions apply.  
See: https://creativecommons.org/licenses/by/4.0/

---

## Contact

Emanuele Meier — School of Management Fribourg (HEG-FR), HES-SO University of Applied Sciences and Arts Western Switzerland — emanuele.meier@hefr.ch

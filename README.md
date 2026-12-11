# NHS Waiting Times: Early Warning and Patient Matching System

A data-driven system that helps reduce NHS waiting times in England. It **predicts** waiting lists 6 weeks ahead, **warns early** at week 12 (before the 18-week target is missed), and **fairly matches** patients to nearby hospitals with spare capacity, helping the poorest areas first.

**Live website (for patients):** https://karan1372001.github.io/NHS-Waiting-Times-Early-Warning/


## The problem

The NHS promises that patients start treatment within **18 weeks** of referral (target: 92%). In reality only about **6 in 10** patients are treated in time. Hospitals usually find out too late, when patients have already passed 18 weeks.

## The solution: 3 outputs

| Output | Who it is for | What it does |
|---|---|---|
| **1. The Engine** (Python, SQL, R) | Analysts | Cleans 36 months of NHS data, forecasts waiting lists, flags at-risk hospitals and matches patients |
| **2. Power BI dashboard** | Hospital managers | Overview, Before vs After test, Early Warning (red/orange/green) and a What-If slider |
| **3. D3.js website** | Patients | Type a postcode and see nearby hospitals on a map, with the nearest low-risk hospital suggested |

## Key results

- **Forecasting:** XGBoost was the most accurate model (WAPE **3.19%** vs 3.45% for the simple baseline)
- **Early warning:** 141 NHS trusts checked: **29 High**, **43 Medium**, **69 Low** risk; **871,878** patients at 12–18 weeks
- **Fair matching:** **14,378** patients could move to a nearby hospital (within 50 km) with shorter waits, poorest areas first
- **Before vs After test** (replayed on real data, Apr 2023 – Mar 2026):

| Scenario | Avg % treated within 18 weeks | Extra patients treated in time per month |
|---|---|---|
| Before (actual NHS) | 58.6% | – |
| After (warning + matching) | 58.9% | about 16,800 |
| After (+ 10% extra treatment) | 59.4% | about 51,000 |

**Honest finding:** the system improves results every month, but on its own it does not reach the 92% target. Extra treatment capacity helps more than moving patients.

- **R analysis:** hospitals with more doctors per 1,000 patients perform better (ρ = 0.43, p < 0.001); area poverty showed no significant link (ρ = 0.08, p = 0.37)

## Project structure

```
notebooks/     Python notebooks 01–10 (data cleaning → forecasting → warning → matching → impact test)
sql/           PostgreSQL queries (Q1–Q7)
r_analysis/    R statistics and charts
powerbi/       Power BI dashboard (.pbix)
d3_map/        Patient website (index.html, hospitals.json, matches.json)
```

## How to run

1. Download the NHS England RTT monthly files (Apr 2023 – Mar 2026) into `data_raw/`
2. Run notebooks `01` to `10` in order (Python 3, pandas, scikit-learn, XGBoost)
3. For SQL: create a PostgreSQL database `nhs_waiting`, run notebook `08`, then `sql/queries.sql`
4. For R: open the `.Rproj` file in RStudio and run `r_analysis/analysis.R`
5. Open `powerbi/NHS_Dashboard.pbix` in Power BI Desktop
6. The website runs online (link above). To run it locally: `cd d3_map` then `python -m http.server 8000`

## Data sources

- NHS England: Referral to Treatment (RTT) Waiting Times statistics
- postcodes.io: postcode to location lookup
- English Indices of Deprivation (IMD) for the poverty ranking

## Tools

Python · PostgreSQL · R · Power BI · D3.js · HTML/CSS/JavaScript · GitHub Pages

---

**Author:** Karan Desai, MSc Computer Science with Advanced Practice, Teesside University
**Supervisor:** Dr Josiah Balota

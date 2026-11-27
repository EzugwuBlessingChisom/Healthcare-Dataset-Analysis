# Healthcare-Dataset-Analysis
End-to-end healthcare analysis of 49,903 hospital admissions (2019-2024) using Excel, SQL Server and Power BI. Covers data cleaning, billing, length of stay, insurers and test results, with a written report, a dashboard and SQL queries


# Hospital Admissions and Billing Analysis, May 2019 to May 2024

**Prepared by:** [Ezugwu Blessing Chisom] | **Date:** 26 November 2026 |
**Audience:** Hospital operations and finance managers; hiring managers reviewing this portfolio
**Tools:** Excel (cleaning), SQL Server (analysis), Power BI (dashboard)

---

## Executive summary

Across 49,903 hospital admissions between May 2019 and May 2024, billing came to $1.28 billion, or $25,606 per admission. No medical condition, insurer, age group, gender or admission type stood out from the rest. Every category lands within about 2–3% of its peers on volume, cost and length of stay. Significance tests found no real difference in billing between conditions (p = 0.15), insurers (p = 0.80) or age groups (p = 0.88). The average stay is 15.5 days however the patient arrives.

Four things in the dashboard come from the data, not from hospital behaviour:

- The sharp drop at the end of the admissions trend is a May 2024 that contains only seven days.
- The "Top 10 hospitals" ranking reflects how often a name repeats. There are 38,062 distinct hospital names across 49,903 rows.
- "Total Patients" counts admissions. The data has no patient ID.
- The cleaning step appears to have removed about 5,000 more rows than the exact duplicates, which cuts the dataset by roughly 9%.

I recommend against allocating budget or capacity by condition, insurer or age group using this data alone. Fix the four data issues before the dashboard is shared, and audit the 290 bills under $1,000.

---

## Background and objective

I built this project to practise a full analyst workflow: clean a messy hospital dataset in Excel, query it in SQL Server, and present it in Power BI. The raw file had inconsistent name casing, stray punctuation in hospital names and negative bills.

The question I set out to answer:

> **Which conditions, insurers, patient groups and hospitals drive admissions, billing and length of stay, and where should management look first?**

The honest answer turned out to be "nowhere in particular", and the reasons are worth reading (Findings 1–6 and Limitations).

---

## Data sources

| Source | Origin | Period | Rows | Notes |
|---|---|---|---|---|
| `RAW` sheet | Healthcare admissions dataset, 15 columns. **[Add original source link here]** | Admissions 8 May 2019 to 7 May 2024 | 55,500 | Untouched copy of the original |
| `CLEAN` sheet | Built from `RAW` in Excel | Same | 49,903 | 17 columns: adds `Age Group` and `Length of Stay` |
| `[Cleaned Healthcare Dataset]` | `CLEAN` loaded into SQL Server | Same | 49,903 | Used by every query in this repo |
| Power BI report | Connected to the SQL table | Same | 49,903 | Two dashboard pages (Figures 1 and 2) |

Discharge dates run to 6 June 2024, so the last few weeks of admissions are still being discharged at the edge of the data.

---

## Methodology

### Cleaning (Excel)

The cleaning log recorded these steps:

| Issue | Rows affected | Action |
|---|---|---|
| Names in mixed upper and lower case | Not recorded | `PROPER()` |
| Stray spaces and punctuation in hospital names | Not recorded | `TRIM()` plus Find and Replace |
| Exact duplicate rows | Not recorded | Remove Duplicates |
| Empty rows left in the working file | 5,501 | Not copied to `CLEAN` |
| Negative billing amounts | 96 | Excluded: a negative bill is not a valid admission cost |
| Billing decimals | All | Rounded to 2 places |
| Date columns | All | Checked: both are true dates |
| Length of Stay missing | 49,903 | Added: discharge date minus admission date (1 to 30 days) |
| Age Group missing | 49,903 | Added: 18–35, 36–50, 51–65, 65+ |

**A note on the row counts.** 55,500 − 5,501 − 96 = 49,903, so the log adds up. When I re-checked the raw sheet independently, I found only 534 exact duplicate rows in the raw data. Removing duplicates on *name + admission date* instead removes about 5,500 rows. That matches the 5,501 in the log, so I believe the log's "empty rows" were rows deleted by a narrower duplicate check. I could not confirm which columns Remove Duplicates used. See Limitation 1.

### Analysis (SQL Server)

Eight queries answer the business questions. Each one filters out nulls, groups by one dimension and aggregates admissions, billing or length of stay. The full code is in [`sql/healthcare_analysis_queries.sql`](sql/healthcare_analysis_queries.sql) and in Appendix A1.

### Dashboard (Power BI)

Two pages with slicers for admission date, admission type, insurance provider and gender. The measure definitions were not saved with this project. From the numbers, "Total Patients" appears to count rows, so I call it **admissions** throughout this report.

### Assumptions

- One row is one admission, not one patient.
- Billing is in US dollars and covers the full stay.
- Negative bills are errors, not refunds.
- Length of stay is discharge date minus admission date, so a same-day discharge would be 0. The data contains no 0-day stays (minimum is 1 day).

---

## Findings

### Dashboard overview

![Dashboard page 1: KPIs, patients by condition, billing by insurer, trend and length of stay by age group](images/dashboard-page-1.png)

*Figure 1. Overview page. Source: cleaned dataset, 8 May 2019 to 7 May 2024.*

![Dashboard page 2: admission type, test results by condition, length of stay by gender and billing per hospital](images/dashboard-page-2.jpg)

*Figure 2. Breakdown page. Source: cleaned dataset, 8 May 2019 to 7 May 2024. The hospital table is filtered to the top 10.*

The four headline numbers:

| Metric | Value |
|---|---|
| Admissions | 49,903 |
| Total billing | $1,277,798,965 ($1.28bn) |
| Average bill per admission | $25,606 (median $25,593) |
| Average length of stay | 15.50 days (median 15, range 1 to 30) |

---

### Finding 1: All six conditions have almost the same number of admissions

Arthritis is the most common condition, but only just.

**Table 1. Admissions and billing by medical condition**

| Condition | Admissions | Share | Total billing | Average bill |
|---|---|---|---|---|
| Arthritis | 8,430 | 16.9% | $215.08M | $25,514 |
| Diabetes | 8,366 | 16.8% | $215.09M | $25,710 |
| Hypertension | 8,301 | 16.6% | $212.09M | $25,550 |
| Cancer | 8,277 | 16.6% | $209.27M | $25,284 |
| Obesity | 8,275 | 16.6% | $213.81M | $25,838 |
| Asthma | 8,254 | 16.5% | $212.44M | $25,738 |

*Source: cleaned dataset, May 2019 to May 2024.*

The gap between the top and bottom condition is 176 admissions, or 2.1%. Diabetes tops total billing, but it beats Arthritis by under $11,000 on a base of $215 million. Obesity has the highest average bill and Cancer the lowest, a difference of $554 (2.2%). A one-way ANOVA on billing by condition gives p = 0.15, so I can't call any of these differences real.

**So what:** Ranking conditions by volume or cost would produce a list, but not a signal. Nothing here justifies prioritising one condition.

![Health-Dataset-Analysis]
(./OVERVIEW OF HEALTHCARE DASHBOARD.png)
(./OVERVIEW OF HEALTHCARE DASHBOARD.png)


---

### Finding 2: Medicare leads on billing, but only because it has more admissions

**Table 2. Billing by insurance provider**

| Provider | Admissions | Total billing | Average bill |
|---|---|---|---|
| Medicare | 10,038 | $257.75M | $25,678 |
| Cigna | 10,069 | $257.64M | $25,588 |
| Blue Cross | 9,987 | $256.54M | $25,688 |
| United Healthcare | 9,984 | $254.19M | $25,459 |
| Aetna | 9,825 | $251.67M | $25,616 |

*Source: cleaned dataset, May 2019 to May 2024.*

Medicare is $6.1M (2.4%) ahead of Aetna. Most of that gap is volume: Aetna has 213 fewer admissions than Medicare, while the average bill differs by $62. Each insurer covers about 20% of admissions. Billing by insurer is statistically indistinguishable (p = 0.80).

**So what:** No insurer is more expensive per patient. If management wants to negotiate rates, this data gives no reason to start with any one of them.

---

### Finding 3: Patients stay about 15.5 days, however they arrive

**Table 3. Average length of stay by admission type**

| Admission type | Admissions | Avg. length of stay (days) |
|---|---|---|
| Emergency | 16,360 | 15.60 |
| Elective | 16,795 | 15.51 |
| Urgent | 16,748 | 15.39 |

*Source: cleaned dataset, May 2019 to May 2024.*

Emergency stays are the longest, by 0.2 days over Urgent. That is five hours, and it is not significant (p = 0.10). Admission types are split almost exactly in thirds (32.8%, 33.7%, 33.6%). Length of stay by age group (15.41 to 15.58 days) and by gender (15.49 vs 15.51) is just as flat.

**So what:** Planning bed capacity by admission type would not change much. A 15.5-day average is long for a general hospital, so it is worth checking how discharge dates are recorded.

---

### Finding 4: Admissions have been flat since 2020, and the late drop is a data artefact

**Table 4. Admissions by year**

| Year | Admissions | Note |
|---|---|---|
| 2019 | 6,616 | Partial: starts 8 May |
| 2020 | 10,142 | |
| 2021 | 9,864 | |
| 2022 | 9,914 | |
| 2023 | 9,913 | |
| 2024 | 3,454 | Partial: ends 7 May |

*Source: cleaned dataset.*

From 2020 to 2023, admissions held at about 9,900 per year (monthly median 829). The steep drop at the right edge of the Figure 1 trend line is May 2024, which has 190 admissions because the data stops on 7 May. The line also starts mid-month in May 2019.

Seasonality is mild. February looks low (3,025 admissions over four years) because it has fewer days. Per day, the calendar months range from 26.5 (October) to 28.3 (June) admissions, a spread of about 7% with no clear seasonal pattern.

**So what:** There is no growth or decline to report. The dashboard should exclude or flag partial months, or a reader will take the drop for a real fall in admissions.

---

### Finding 5: Test results split into thirds in every condition

**Table 5. Test results by medical condition (% of admissions)**

| Condition | Abnormal | Inconclusive | Normal |
|---|---|---|---|
| Arthritis | 34.46 | 33.07 | 32.47 |
| Diabetes | 33.76 | 32.95 | 33.29 |
| Hypertension | 32.71 | 33.50 | 33.79 |
| Cancer | 33.71 | 33.18 | 33.12 |
| Obesity | 33.99 | 32.88 | 33.12 |
| Asthma | 32.58 | 32.88 | 34.54 |

*Source: cleaned dataset. Rows sum to 100%.*

Overall, 33.5% of results are abnormal, 33.4% normal and 33.1% inconclusive. Arthritis has the most abnormal results (34.5%) and Asthma the fewest (32.6%). A chi-square test gives p = 0.19, so the variation is consistent with chance.

**So what:** A one-in-three inconclusive rate is high, and it is the same in every condition. In a real hospital I would expect conditions to differ sharply (for example, more abnormal results in Cancer than in Asthma). It is worth asking how this field was recorded.

---

### Finding 6: People aged 65+ make up the biggest group, but cost the same as everyone else

**Table 6. Admissions and average bill by age group**

| Age group | Admissions | Share | Average bill | Avg. length of stay |
|---|---|---|---|---|
| 65+ | 14,649 | 29.4% | $25,545 | 15.58 |
| 18–35 | 13,041 | 26.1% | $25,612 | 15.41 |
| 51–65 | 11,168 | 22.4% | $25,689 | 15.57 |
| 36–50 | 11,045 | 22.1% | $25,594 | 15.43 |

*Source: cleaned dataset. Patients are aged 18 to 85.*

The SQL query for "highest average billing" returns 51–65 at $25,689. The lowest is 65+ at $25,545. The gap is $144, or 0.6%. Billing is also unrelated to the patient's age (correlation −0.001) and to length of stay (correlation −0.004). Gender is split 50.0% / 50.0%.

The age groups are not equal in width. The 65+ band spans 20 years (66 to 85) against 15 to 18 for the others, so its larger count partly reflects a wider band.

**So what:** The bill does not rise with age or with a longer stay. In real hospital data, a longer stay almost always costs more. I would check how the billing field was produced before using it for any financial decision.

---

### Finding 7: The "Top 10 hospitals" ranking measures name frequency, not hospital size

**Table 7. Top 10 hospital names by total billing**

| Rank | Hospital | Admissions | Total billing |
|---|---|---|---|
| 1 | Smith Ltd | 70 | $1,812,862 |
| 2 | Smith LLC | 68 | $1,563,270 |
| 3 | Smith PLC | 59 | $1,519,573 |
| 4 | Brown Inc | 51 | $1,507,517 |
| 5 | Johnson PLC | 49 | $1,390,627 |
| 6 | Smith Inc | 54 | $1,350,709 |
| 7 | Johnson Inc | 52 | $1,349,798 |
| 8 | Johnson LLC | 48 | $1,300,313 |
| 9 | Williams LLC | 44 | $1,265,667 |
| 10 | Johnson Ltd | 38 | $1,157,531 |
| | **Top 10 total** | | **$14,217,868** |

*Source: cleaned dataset. Matches the filtered table in Figure 2.*

The 49,903 admissions are spread across **38,062 distinct hospital names**. The typical name appears once (median 1, mean 1.3). A real hospital system does not look like that. The top 10 names hold $14.2M, or 1.1% of total billing. The names are also built from common surnames and company suffixes (Smith, Johnson, LLC, Ltd), so the leaders are simply the names that happen to repeat most.

**So what:** The ranking tells management nothing about which hospital is the busiest or most expensive. I would remove it from the dashboard until the hospital field is mapped to a proper hospital ID.

---

## Recommendations

Listed by priority. Owners and timings are suggestions for a real team.

1. **Re-run duplicate removal on all columns** and re-check the 49,903 total. *Owner: data analyst. Timing: before the next dashboard refresh. Metric: rows removed that differ in any field should be zero.* (Methodology note, Limitation 1)
2. **Do not set budget or capacity by condition, insurer or age group from this data.** The differences are 2–3% and not statistically significant. *Owner: finance and operations managers. Metric: re-test once real data is loaded.* (Findings 1, 2, 3, 6)
3. **Fix the dashboard so it cannot mislead.** Relabel "Total Patients" to "Admissions", flag partial months (May 2019, May 2024) or exclude them, and remove the "Top 10 hospitals" table until it uses a hospital ID. *Owner: report author. Timing: next release. Metric: no partial-month dips on any trend visual.* (Findings 4, 7)
4. **Audit the 290 bills under $1,000.** The smallest is $9.24 and 21 are under $100. These are valid positive numbers, so cleaning kept them, but they look too small for a 15-day stay. *Owner: finance. Metric: count of low bills confirmed or corrected.* (Finding 6)
5. **Add a patient ID, a hospital ID and a cost breakdown** (room, medication, procedure) to the source data. Without them the analysis can't show repeat admissions, hospital performance or what drives cost. *Owner: data owner. Metric: share of rows with valid IDs.* (Findings 6, 7)
6. **Check how test results and discharge dates are recorded.** One-third inconclusive in every condition and a 15.5-day average stay both look unusual. *Owner: clinical data lead.* (Findings 3, 5)

---

## Limitations

1. **Possible over-aggressive duplicate removal.** Only 534 rows are exact duplicates, yet 5,597 rows were removed in total (5,501 dedupe plus 96 negative bills). My reproduction suggests the dedupe key was name + admission date. Names are not unique (40,276 distinct names across 49,903 rows), so people with the same name and admission date but a different doctor, hospital or condition may have been dropped. If those are genuine admissions, the true total is nearer 54,900 and every total in this report is about 9% low. Proportions would barely move, because the data is so evenly spread.
2. **No patient ID.** "Patients" and "admissions" can't be separated. Repeat visits and namesakes look the same.
3. **Hospital field is unreliable.** 38,062 names for 49,903 rows, plus punctuation cleaning that may have merged or altered some names.
4. **Partial periods.** May 2019 starts on the 8th and May 2024 ends on the 7th. Yearly comparisons involving 2019 and 2024 are not like-for-like.
5. **Very uniform data.** Almost every split is within 2–3%, and billing is unrelated to age or length of stay. This is unusual for real hospital data, so the findings may describe the dataset more than the real world. Treat the conclusions as a demonstration of method.
6. **Association only.** This is observational data, so it shows association, not cause.
7. **Small bills retained.** 290 bills under $1,000 remain in the data. They shift the average by a negligible amount but may be errors.
8. **No DAX saved.** The Power BI measure definitions are not in this repo, so I inferred what the KPI cards count.

---


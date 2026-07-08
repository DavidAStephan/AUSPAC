# ABS 6354.0 Job Vacancies, Australia — vacancy count (SA)

File: abs_6354_job_vacancies_via_fred.csv  (columns: observation_date, LMJVTTUVAUQ647S)

- **What:** Total job vacancies, Australia, seasonally adjusted, persons. Quarterly 1979Q2–2023Q4.
- **Provenance:** This is ABS 6354.0 as republished by the OECD Main Economic Indicators and served by
  FRED series `LMJVTTUVAUQ647S`. It was pulled from FRED (`fredgraph.csv?id=LMJVTTUVAUQ647S`) on
  2026-07-08 because the ABS SDMX API (api.data.abs.gov.au) was unreachable from the build environment
  (HTTP 000). When ABS API access is available, replace with a direct ABS 6354 pull and re-run
  estimate_beveridge.m — the numbers should be identical (same underlying series).
- **Caveats baked into the estimator:**
  - The ABS job-vacancies survey was **SUSPENDED 2008Q3–2009Q3** (blank rows) — dropped from the sample.
  - The post-COVID vacancy spike (2021–2022, record highs) is handled with COVID dummies + a
    robustness sample excluding 2020Q2–2021Q4.

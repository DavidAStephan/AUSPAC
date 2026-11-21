# hh_accounts_jun2026/ — ABS household sector accounts, June quarter 2026 releases

Downloaded 2026-11-19 with `curl` from abs.gov.au (the principal: "you download everything you need"), for the household framework
review (`research/model_build/programmes/close_out_2026-11-13/specs/a3/HH_FRAMEWORK.md`). The folder holds ONLY the downloaded
workbooks, unedited; scripts that read it live elsewhere and are run with `python3 -I`.

| file | ABS table | content |
|---|---|---|
| `5206020_Household_Income.xlsx` | 5206.0 Table 20 | Household income account, current prices (trend, s.a., original), $m, from 1959Q3 |
| `5232033.xlsx` | 5232.0 Table 33 | Household capital account: saving, capital transfers, gross fixed capital formation, NET LENDING, $m, from 1988Q3 |
| `5232034.xlsx` | 5232.0 Table 34 | Financial assets and liabilities of households: amounts outstanding and net transactions by instrument, original, $m |
| `5232035.xlsx` | 5232.0 Table 35 | Household balance sheet, original, $bn |
| `5232036.xlsx` | 5232.0 Table 36 | Analytical measures: real and neutral holding gains, errors and omissions, original, $bn |
| `5232003.xlsx` | 5232.0 Table 3 | National capital account (cross-check) |
| `5232051.xlsx`, `5232052.xlsx` | 5232.0 Tables 51, 52 | Deposits and lending split by household; housing loans by type of lender |

URLs: `https://www.abs.gov.au/statistics/economy/national-accounts/australian-national-accounts-finance-and-wealth/jun-2026/<file>` and
`.../australian-national-accounts-national-income-expenditure-and-product/jun-2026/5206020_Household_Income.xlsx`.
The older `abs_5232_*.xlsx` files in this directory are the December 2025 vintage and are left as they are (model builders read them).
Reader: `research/model_build/programmes/close_out_2026-11-13/tools/a3/hh_account.py` (asserts every identity; report in
`evidence/a3/hh/account/HH_ACCOUNT_REPORT.txt`).

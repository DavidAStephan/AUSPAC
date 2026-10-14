<!-- model-sha1: 4bc3108374265e8e011e04e33a209db5669aad59 | written: 2026-10-15 -->
# SCOPING SP.F — taxes in the consumption equation the references' way (after-tax income)

The principal (2026-10-15): "scope moving to the references' approach". Record 4bc310837426 (SPEL1). No model change in this note.

## How the references do it (read from the papers)

- **FR-BDF** (wp736 §4.6.1): the target is long-run output × the expected ratio of household **disposable** income to output, plus a real-rate
  gap. Taxes have no term of their own: the government block sets each receipt by an effective tax rate on its base (§5, simulation mode),
  household disposable income nets them, and a tax change moves the expected disposable-income ratio and so the target.
- **ECB-BASE** (WP 2315 eq. 5, App. B.79–B.80): the target is a weighted sum of permanent **disposable** labour, transfer and property
  incomes plus wealth. Personal income taxes and social contributions are subtracted by income type (rates from the government block). The
  rule-of-thumb households spend current disposable labour and transfer income, so a tax change also hits consumption at once.
- Neither has a separate tax term in the consumption target.

## How AUSPAC does it today

- Permanent income is **pre-tax** (private potential income). A separate term `au_c_tw_tau = −0.2387` on `AU_TAU_PAYG_GAP` sits in the target,
  with its own expectation term `pe_c_tau`; ported by value from the archived reference.
- `AU_TAU_PAYG_GAP = 0.92 · own lag + 0.05 · Y_GAP(−1) + shock` (`consumption_joint.mod:2202`): an automatic stabiliser (bracket creep). It also
  raises budget revenue (`AU_B_G`, base share 0.47) and lowers after-tax labour income (`AU_WT_H_REAL_GAP`, −0.4).
- ⚠ **Its history is SYNTHETIC**: `blocks/consumption.m:294–302` builds it from the output gap through its own law with zero innovations. The
  model holds no observed tax data, so the −0.2387 cannot be tested as things stand.
- ⚠ **The label is wrong**: the paper calls it the "payroll (PAYG) tax-rate gap". Australian payroll tax is a state tax on employers; PAYG
  withholding is employees' personal income tax, which is what the variable represents.

## Data that make it testable (on disk, read by nothing)

ABS 5206 household income account (`data/abs_rba/abs_5206_household_income.xlsx`, seasonally adjusted): income tax payable `A2302931V`, gross
disposable income `A2302939L`, compensation of employees `A2302915V`. Measured 1995Q1–2026Q2: household income tax / (GDI + tax) averages
**0.157** (sd 0.013; 0.136 in 2009 after the 2000s tax cuts, 0.177–0.180 in 2023–25 with bracket creep); income tax / COE averages 0.249.

**Size of the change.** If the target reads after-tax income, a 1-point rise in the tax rate on all household income lowers permanent income by
1/(1 − 0.157) ≈ **1.19 %**; if the PAYG rate applies to labour income only (about 60 % of pre-tax household income), about **0.7 %**. The ported
loading is 0.24, so the references' approach makes a persistent income-tax change roughly **3–5 times** more powerful for consumption. Under
the FR-BDF form, a temporary change is discounted by its expected persistence (it enters through the present value of the income ratio).

## Stages (lean, as SP.E)

- **A (Tier 0, data; ~10 min MATLAB):** (A1) build the observed household tax-rate gap from ABS 5206; (A2) re-estimate the tax law
  (persistence, output-gap loading) against the ported 0.92 / 0.05; (A3) PAC-consistent host on the SP.D2 grid with the OBSERVED tax gap: the
  target loading free, and imposed at the after-tax value — t against −0.2387 and against the theory value; BIC.
- **B (design, chosen on A's result):**
  - **B1, FR-BDF form**: the tax enters the household income ratio whose present value the target takes (after-tax income ratio); the
    separate term and `pe_c_tau` go; the belief companion and the h-vector are re-minted. The cleanest match, and the larger change.
  - **B2, minimal**: keep the state, set its target loading (and the matching belief weight) to the after-tax value; one coefficient.
  - In either: the history from ABS 5206 instead of the synthetic law; the label fixed to "personal income tax (PAYG) rate gap".
- **C (simulation):** add a tax-shock arm (`res_c_taupayg`, +1 pp) to the R0 knock-out; read consumption and GDP against the record before any
  build, with bars preregistered from that read.
- **Battery:** clone pilot + R0 bars + mini; one live landing battery; the landing examples. No sentinel, no PHASE set.

## Risks to name now

- Raising the tax loading 3–5× strengthens the automatic stabiliser through consumption on EVERY demand shock (the gap moves with the output gap):
  the monetary and fiscal consumption cells will move, and A3 may not support it.
- B1 changes the belief companion: the SP.D1/SP.D4 class of re-mint, with the expectation-cushion effect measured in §1.-819.
- The fiscal block's revenue and transfer legs read the same state; a history change (synthetic → observed) moves the launch and the
  calibration.

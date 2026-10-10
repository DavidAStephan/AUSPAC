<!-- model-sha1: 77c2f1ad926877221eadcebe3f44e65c5fc63d2f | written: 2026-10-10, BEFORE any Tier-0 run -->
# PREREG DW1 — the dwelling real rates' inflation deflator (DISCLOSURES line 11's "separate, unbuilt candidate")

## The problem (stated)

Three dwelling-block terms deflate the nominal rate by **headline** CPI inflation, `AU_PI_GAP`. All three are faithful ports of
the archived reference, whose terms read `pi_au_gap`:
- `AU_UC_TREND` (`(AU_I_GAP(-1) - AU_PI_GAP(-1))/100`);
- `AU_DLN_PH` (`au_alpha_ph_r*((AU_I_GAP(-1) - AU_PI_GAP(-1))/100)`);
- `AU_UC_H_GAP` (`-AU_PI_GAP/100`).

With the nominal rate held, an imported-fuel rise lifts headline inflation, which lowers the perceived real rate, and dwelling
investment rises. DISCLOSURES 11 records +0.31 % @Q3 on a 10 % fuel rise held 8 quarters (R0, via house prices).

## Candidates (Tier 0 measures both; R0 on a scratch copy of the generated joint, probe-only, no pilot)

- **VE (the class form):** each `AU_PI_GAP` read in the three terms becomes the belief layer's expected-inflation state
  `AU_BS_PI_GAP`, at the same lag. FR-BDF and ECB-MC deflate real rates by expected, not realised, inflation, and AUSPAC's expected
  inflation is its insulated belief VAR.
- **VX (ex-energy):** each read becomes
  `(AU_PI_GAP - au_cpi_w_en*(AU_PI_AU_EN - AU_PIBAR))/(1 - au_cpi_w_en)`, the CPI-excluding-energy gap, at the same lag.

## Statistics, fixed now

- **Purpose:** on the comparator arm `oil_10pct_8q_ruleoff` (R0, `ir_probe` comp route), the dwelling-investment statistic is
  max over h1..h12 of 100·dlog AU_IH (shocked minus no-shock).
  - **Control:** the record's value; it must be > 0 for the bar to measure anything.
  - **Bar:** the candidate's statistic ≤ 0.5 × the control (at least half the spike removed).
- **Side 1 (monetary):** on the class arm `eps_i` (100 bp, R0), the dwelling-investment trough (min h1..h20) keeps its sign. Its
  move against the record is reported. If it moves more than 25 % of the record's trough, that is a STOP for ruling, not a kill.
- **Side 2 (no-shock):** max |candidate − record| on the R0 no-shock path, Q1–Q200, for dwelling investment and GDP (% of level).
  This is REPORTED at Tier 0. A build must carry a projection normalisation so that C-Q1 ≤ 1e-6, or its value must be disclosed and
  ruled.
- **Not predicted:** the size of either candidate's effect (memory: predict nothing from one equation).

## What follows

- **If neither candidate passes the purpose bar:** the item stays disclosed; nothing is built.
- **If one passes:** the build goes through `auspac/blocks/dwelling.mod` (never the generated joint), with the normalisation,
  then the clone pilot, the mini and the landing battery.

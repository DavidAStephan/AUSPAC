<!-- model-sha1: 8c272d6b012ac495c2ea22320988279c78708cde | repo-head: 44f25fe1 | flags:  | written: 2026-10-13 -->
# Programme SP — simulation properties (opened 2026-10-13, register §1.-803)

The principal's priority (2026-10-13): simulation properties first, forecasting performance last. Items chosen: (1) the monetary
unemployment under-response; (2) the commodity history's numeraire. Prefix SP; ledger Phase SP; SYNTHESIS A63.

Rules carried from programme RI: one MATLAB at a time under `caffeinate` (and the lid open: the Mac suspended overnight on 10-12);
judge by report tokens and mtimes; a re-judgement of a killed result is the principal's; never reopen a closed item without a ruling;
comparator bands warn, walls block; prereg before any run with its control measured; gap form for new terms; clone chain (register,
.gitignore, whole archive, one commit after apply) then live chain; on a KILL revert and run the record pilot.

## SP.A — the monetary unemployment under-response (item 1) — RULED (R210 test, R211 close)

Tier 0 (`evidence/sp_a/`, no model file changed):
- `sp_a_hours_law.txt` (data only): the hours law's slope on the lagged output gap is 0.018 (t 0.35) full sample and 0.090 (t 1.93)
  ex-2020/21, against the reference's hand-calibrated 0.50 (t −9.7 / −8.8 against it); long-run gain 0.05 / 0.31 against 1.25.
- `sp_a_hours_knob.txt` (R0): at those values, and at slope 0, unemployment, GDP, heads and CPI are identical to four decimals —
  `AU_H_GAP` is READ BY NO EQUATION (a reporting dead end). The heads target takes the hours split from θ_h = 0.323 (R138), which the
  AU hours estimate matches. RI.D's "hours carry the adjustment" read the dead equation.
- `sp_a_speeds_knob.txt` (R0, R210's re-test): the AU native joint fit of the employment host (EC 0.047, L1 0.19, dy 0.44; the
  block's own ANCHOR TEST) turns the monetary u peak WRONG-SIGNED (−0.17 @Q18); the conditional fit lowers it (0.064); dy 0.44 alone
  reaches the band's edge (+0.109, Okun 0.29) but flips negative by Q10 and worsens eps_g u and the eps_s lobe.
R211: closed by measurement; disclosure 1 stands with this evidence. Filed (not a row): the dead hours law's reporting inconsistency.

## SP.B — the commodity numeraire (item 2; R204 filed (a), §1.-781)

The history of `AU_PCOM_L` is the A$ RBA index (GRCPAIAD, `auspac/data/build_dbase.m:152`) while the simulation drives it by foreign
variables only (`AU_DPCOM` on the US and China gaps, `AU_PCOM_BAR` a random walk) and the price equations convert it to A$ with
`AU_E_L` — a US$ object. The build: rebuild the history on the US$ index (GRCPAIUSD, already in `data/model_data_quarterly.csv`,
read by nothing) and re-estimate everything estimated or normalised on that history (the mining target constant, the import target
constant, `au_pcom_norm`, the fiscal launch constants, the launch). **Not in this row:** converting the A$ income objects (mining cash
flow, outward income, GNI) — that is CN1's mechanism, PARKED by R207/R209.
Steps: SP.B0 Tier 0 (data: the two indices, their implied rate, which estimates and constants move; R0 diagnostic on a clone) →
SP.B1 prereg → clone chain (pilot, C-Q1 REPORTED, recalibration + Check RC, mini, landing battery) → live chain → hand acts.

## SP.C — firms choose TOTAL HOURS; hours per worker cyclical; heads the residual (R212, the principal, 2026-10-13)

The principal: "rebuild the model so that firms choose total hours instead of heads employment, their actual margin. then we add the
cyclical hours equation, with heads employment the residual." Purpose: GDP per hour worked as a model object, and a labour block whose
margins match the AU data (`evidence/sp_c/sp_c0_hours_data.txt`, HP cycles 1993–2026 ex-2020/21: hours per worker +0.33 on impact,
leading heads by about 2 quarters; heads +0.24 on impact, +0.60 over a year; total hours +1.13 over a year; GDP per hour PROCYCLICAL on
impact, +0.43, and −0.13 cumulated). Defaults proposed to the principal: market sector only (AU_N_MKT's host becomes a total-hours host
AU_L_MKT, its target = trend market hours + the FULL cyclical requirement, the θ_h split leaving the target); the aggregate hours-per-worker
gap applied to it (only mining hours exist by sector), disclosed; an estimated cyclical hours-per-worker equation; heads = hours /
(trend hours × exp(hours gap)); total hours and GDP per hour added to every scenario output; NO income feedback in this row (wages stay
per head; the hours→income channel is a separate decision). Built after SP.B lands, on its record. Step 1: the dependency inventory
(every tool keyed to the employment host's names), then the spec, Tier 0 estimates, prereg, clone chain.

### SP.C C0 Tier 0 on the dd history (`evidence/sp_c/sp_c0_estimates.txt`; OLS, indicative, not the PAC NLS)
Market total hours lL = log AU_N_MKT + (AU_LSUP_L − AU_NSUP_L) + AU_H_GAP; trend lL* = AU_NSTAR_MKT_L + trend hours. Single-equation ECM,
target = trend + c + g·Y_GAP(−1): HEADS γ 0.048 (t 1.56) full / 0.064 (t 2.35) ex-2020/21, half-life 10.5 q; HOURS γ 0.087 (t 2.02) /
**0.123 (t 3.36)**, half-life 5.3 q, R² 0.77 vs 0.71 — total hours error-correct about twice as fast and better identified (R212's
premise). Hours per worker on the model's gaps: full sample impact +0.297 (t 4.76), lag −0.206 (t −3.14), ρ 0.69, long-run 0.29;
ex-2020/21 impact +0.054 (t 0.63), long-run 0.34. Static split ex-COVID: hours gap 0.212, heads 0.687, total market hours 0.899 per unit
Y_GAP (hours share 0.24). Next: C1 (R0 build in a clone) with its prereg; the speeds of the hours host from the PAC NLS in the block.

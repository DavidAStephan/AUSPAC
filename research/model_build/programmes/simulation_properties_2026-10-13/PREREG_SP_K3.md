<!-- model-sha1: 67308d348c000df8de021dc7c35d8633f887a752 | repo-head: 1c68b7e | flags:  | written: 2026-10-16 -->
# PREREG SP.K3 Tier 0 — business investment's financing cost: do Australian corporate spreads help the host? (principal: "Do both", R263)

Written 2026-10-16 before the run. Record 67308d348c00. Scoping: `SCOPING_SP_K3_cost_of_capital.md`. **Tier 0 only: no model change, and nothing here
reopens R-B3** (§1.-89/-101): whether a gap-form spread channel may be BUILT is the principal's question, asked with this result.

**Correction to the scoping note.** `FILRLBWAV` (large business, weighted average) ENDS 2019Q3 — the file runs to 2026-04, the series does not. The
continuous lending rate is `FILRSBVRT` (small business, variable, term; 1996-04..2026-04).

**Data (`tools/sp_k3_spreads.py` → `evidence/sp_k3/spreads_q.csv`).** Quarterly averages of monthly F5/F3, of daily F2. In PERCENT PER QUARTER
(the unit of AU_I10Y_GAP and AU_RKB_GAP; annual/4), demeaned on the host sample:
- SL = FILRSBVRT/4 − i10y/4 (the 10-year yield from the model's history: i10y/4 = AU_I10Y_GAP + its mean, so SL's gap = FILRSBVRT/4 − AU_I10Y_GAP, demeaned);
- SL_LB = FILRLBWAV/4 − i10y/4, to 2019Q3 (a check);
- SB = the BBB 10-year spread (`data/au_corporate_spreads_q.csv`, 2005Q1–2024Q4) extended to 2026Q2 with F3 FNFYBBB10M − F2 FCMYGBAG10D;
  control C-S: the rebuilt spread vs the file on the overlap (2013Q3–2024Q4), max |diff| reported (bar 0.05 pp annual).

**Measures (`tools/sp_k3_t0.m`, `evidence/sp_k3/sp_k3_t0.txt`, token `SP_K3 T0: DONE`).** The live host (target O + HAT since SP.K4b; L1 0.33 held, L2
and the final-demand accelerator free, as SP.K4b's Tier 0), EC profiled on the K0b grid. The spread enters the FINANCING RATE as the model carries it:
a spread S adds 0.7032·φ·S to the user-cost law (AU_RKB_GAP's I10Y loading, with its own AR), which feeds the belief HAT (ρ 0.694, σ_w) and so the
target; φ is the spread's weight relative to the government yield (FR-BDF: bank lending 0.35, BBB 0.14 of the WACC). The regressor is
EC·w_hat·ΔHAT_S(−1), linear in φ (ΔHAT_S built from S on history with zero start). Also a DIRECT form (S(−1) as a raw host regressor). Ex-2020/21
primary, full sample beside; per spread: φ (t vs 0), BIC against the record on the SAME sample, the EC optimum.

**Reading rules (fixed now).** A spread is a candidate iff φ > 0 (a higher spread raises the user cost), |t| ≥ 1.96 and BIC improves by ≥ 2 on its
sample. A significant φ < 0 is reported as wrong-signed, never adopted. Any candidate goes to the principal TOGETHER with the R-B3 question; no clone
before that ruling. The cost of equity is not measured (no data in the repo).

## Addendum A (2026-10-16, after the data build, BEFORE the Tier 0) — C-S failed; the BBB spread is rebuilt from raw yields
C-S: the F3 − F2 rebuild differs from `data/au_corporate_spreads_q.csv` by up to 0.84 pp (mean 0.20) on 2013Q2–2024Q4; that file is a recorded
provenance gap (`data/PROVENANCE_GAPS.md:12`: "not byte-reproducible", its CGS-10y vintage unknown). So the BBB spread is built exactly as SL is: the raw
F3 FNFYBBB10M yield (2005–2026) less the model's OWN 10-year yield history, SB gap = FNFYBBB10M/4 − AU_I10Y_GAP, demeaned (one government yield for
every spread, the one the model's user cost reads). The file and the F2 rebuild are no longer used; the rule is unchanged.

## Addendum B (2026-10-16, after the run) — no candidate
`evidence/sp_k3/sp_k3_t0.txt` (grid check 1.7e-18; record EC 0.07, L1 0.33). (The header's "annual pp" spread statistics are printed ×100 too large — sd 1.33,
not 132.63 — a print-scaling slip; the regressors are in percent per quarter as specified.) Through the user cost → HAT → target, ex-2020/21:
SL (small-business variable − 10y, 1998Q1–2026Q2, T 114) φ −0.70 (t −0.57), BIC −665.61 vs the record's −670.06; SLB (large business, to 2019Q3, T 87)
φ +0.99 (t 0.22), BIC −522.68 vs −527.10; SB (BBB − 10y, 2005Q3–2026Q2, T 84) φ +1.23 (t 0.81), BIC −491.67 vs −495.34. The direct form is the same
(|t| ≤ 0.94); the full sample the same. **No spread is a candidate** (none significant; every BIC worse by about 4). The R-B3 question does not arise:
there is nothing to build. The cost of equity remains unmeasured (no data).

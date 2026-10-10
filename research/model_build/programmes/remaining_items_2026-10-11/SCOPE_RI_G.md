<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 | repo-head: c415a4dc | flags:  | written: 2026-10-11 -->
# RI.G — forecast skill and post-COVID re-estimation: SCOPE (written before any RI.G run)

**Where it stands.** The pre-registered T2 headline (`research/forecasting/forecast_evaluation_2026-10-01/PREREG.md` §7; REPORT.md §1)
is INCOMPLETE: 25 of 43 headline origins ran, all pre-COVID; 3 of 16 cells beat AR(BIC) (1 significant), 0 of 16 beat no-change. R200
(§1.-772/-773) DISCLOSED that the model is not re-estimated on samples ending 2020–22 and ran the 18 missing headline origins at T1 on the
record's estimates (composite printed beside the headline, never in its place). The headline sample (PREREG §3) is 2010Q1–2017Q4 (32)
and **2021Q4–2024Q2 (11, every one a sample ending after the pandemic)**.

## 1. Failure classes (from REPORT.md §3, §1.-762, §1.-773; every one to be RE-MEASURED on the record 56c8b9d48061 in G0)

| class | what fails | origins (when last measured) | where measured | kind |
|---|---|---|---|---|
| F1 | the backward solver ("Newton failed", masked by Dynare 7.0 arm64) in the pilot gate's replication, the 200-q re-fit or step 9 | 16 T2 origins on 3ccc44b8 (7 pre-COVID, 2022Q2–2024Q2); `solve_algo` 9 rescued the pre-COVID ones only | REPORT.md §3.1 | solver — partly addressed since by IR4's `auspac_simul_bw` fallback (R180), which let T0/T1 run at 2010Q3/2011Q1 |
| F2 | the pilot gate's WALL 1 (history replication, 1e-6): `AU_S_GAP` misses by 1.03e-6–1.54e-6 | 8 T2 origins 2020Q2–2022Q1 | REPORT.md §3.2; 2021Q4/2022Q1 again in §1.-773 | a correctness wall, never relaxed |
| F3 | `AU_REST_DEM` ≤ 0 at the launch quarter (negative in the data; extrapolated geometrically) | 2019Q2–2020Q1 (all tiers; 2020Q2 at T0/T1) | REPORT.md §3.3 | data at the launch; NOT a headline origin (the outcome window touches 2020–21) |
| F4 | **the re-estimated nominal layer explodes in its own history replication**: `PILOT: ABORTED` at `auspac_simul_bw`, every backward solver fails in period 74–75; largest residuals on the price-level chain (`AU_PQ_NM_CYC` 129, `AU_P_QNM_L` 128, `AU_P_X_L` 102) | 2022Q2 on 8234b53d3a93 (DB4.1); on the IR4 record the eight post-COVID builds passed the gate and six then diverged in prices within 6–12 q of the launch (§1.-727) | `evidence/db4/postcovid_divergence.md` | estimation: the estimates fitted through 2020–22 (wage lag 0.526 → 0.630, rule smoothing 0.952 → 0.981, dwelling lag 0.567 → 0.557 before the abort) |
| (F5) | `fiscal.m`'s mining-share sanity wall under the ABS reference year | 14 origins | REPORT.md §3.4 | RESOLVED by A2 (real-time reference year) |

Reading: F1 and F4 are one family on the post-COVID origins — the backward model built on estimates that include the pandemic quarters
is numerically or dynamically unstable — and F2 is a precision miss of the same replication. Only an estimation treatment addresses the
cause; a solver fallback (F1) or a wider WALL 1 (F2, never) would address symptoms.

## 2. The candidate (to be pre-registered in PREREG_RI_G.md after G0/G1)

**The pandemic-quarter treatment that already exists for one host, generalised.** Row LB1 (R153, §1.-708) estimates the market employment
host's legs on the ex-2020Q1–2021Q4 sample EXACTLY, with one free dummy per excluded quarter on a GENERATED estimation copy of the block
(`auspac/blocks/employment_xcovid_nls.m`); the dummies never reach the joint model. Candidate: the same device for every coefficient the
pilot ESTIMATES (R89 rows and native estimates) whose sample covers 2020Q1–2021Q4, disclosed per block in its report (estimate with and
without the treatment printed side by side). It applies at every sample end, including the record's (2026Q2): control C1 (T2 at 2026Q2
reproduces the record) requires the record to be built by the same estimator, so the candidate is a MODEL row (the record's estimates
move) and lands only through the clone chain and a landing battery.

## 3. Steps

- **G0 (control, measured before any build):** T2 at the 11 post-COVID headline origins and 2020Q2–2021Q3 on the record 56c8b9d48061;
  which class each fails in. A bar is set only after this.
- **G1 (diagnosis, 2022Q2 clone):** knock-out of the moved estimates (each reset to the record's value) to find which one(s) make the
  replication explode — measured, not predicted. If one block carries it, the candidate is narrowed to it (smaller blast radius).
- **G2 (prereg + clone):** PREREG_RI_G.md (purpose = post-COVID headline origins that run T2 WALLS PASS; control = G0's count; side tests =
  the record's landing battery D0–D5 and the per-block estimates' moves); build in a clone; T2 at the post-COVID origins in the clone.
- **G3 (landing):** clone landing battery → live chain → hand acts (as every model row).
- **G4 (re-score):** T2 at all 58 origins on the landed record; `tools/score.py` UNCHANGED, benchmarks (AR(BIC), RW, BVAR) UNCHANGED,
  the §7 wording and claim rules UNCHANGED; REPORT.md amended with a dated addendum (the 2026-10-01 headline kept as history).

## 4. Not in scope

The scorer, its benchmarks and the claim rules (fixed by PREREG §14); a real-time-vintage test; R158's RBA comparison (DB4.5, PARKED by
the principal 2026-10-11); the unemployment launch dive (R145/DB4.2, a launch convention); F3's `AU_REST_DEM` (a data property at
non-headline origins, disclosed).

## 5. What is not predicted

Whether the treatment restores stability (G1 measures which estimate carries the explosion first); whether any headline cell improves —
the result is reported as it comes, under the unchanged scorer.

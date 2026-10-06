# W1–W5 ECB-MC Gap-Closure — Empirical Issues Uncovered (for later analysis)

**Status:** the W1–W5 ECB-form channels are built and **IMPOSED LIVE** on `main` (3-regime BK-gated). This ledger records the empirical tensions found when the FLAGged speeds were checked against the project's own AU estimators — **three of the five live channels are AU-rejected on the current data.** The impositions are kept (ECB theory targets, per the project's coefficient policy "IMPOSE theory targets"); this document is the honest caveat ledger and the re-analysis backlog.

Date: 2026-06-20 · Branch: `ecbmc-gap-closure-w1-w5` → merged to `main` · Sources: `data/pac_blocks/results_*.txt` (vetted AU estimators).

---

## Summary

| Issue | Channel (live param) | Imposed value | AU-data verdict | Source | Severity |
|---|---|---|---|---|---|
| 1 | **W1 house-price LEVEL cointegration** `beta_phy`, `beta_phuc` | 0.50, −2.0 | **REJECTED** — LR income loading wrong-signed + insignificant | `results_houseprice_ecm.txt` | **HIGH** (biggest live channel) |
| 2 | **W5 sovereign debt→10y premium** `phi_db`, `phi_df` | 0.02, 0.01 | **REJECTED / NEGLIGIBLE** — AAA; AGS tracks global rates | `results_sovereign_premium.txt` | MED |
| 3 | **W4 GDP-deflator activity Phillips** `theta_yed` | 0.4286 (report-only) | **FLAT** (expected; confirms design) | `results_cpi_phillips.txt` | LOW (settled) |
| 4 | **W2 deposit rate** `omega_dep`, `spread_dep` | 0.70, −0.15 (report-only) | **NOT ESTIMATED** — no AU deposit-rate series locally | (mortgage-anchor proxy) | MED |
| 5 | **W3 trend-hours / participation** `lambda_h`, `phi_lfp` | 0.10, 0.50 | **COVID-DOMINATED** — project calibrates | `estimate_lfp_hours.m` | LOW |

The impositions deepen the 100bp monetary trough from baseline `−0.272%/−0.428%` (VAR/HYBRID) to `−0.296%/−0.456%`; **~0.020pp of that deepening is the imposed W1 house-price channel (Issue 1)** — so Issue 1 is the one with real IRF consequence.

---

## Issue 1 — W1 house-price LEVEL cointegration — ✅ **RESOLVED 2026-06-20** (re-scoped, re-estimated, reverted)

★ **RESOLUTION.** A full re-scoping (`research/blocks/households/HOUSE_PRICE_RESPEC_SCOPING_2026-06-20.md`) showed the theory link is the **rent / user-cost arbitrage** (`P = Rent/uc`, Poterba; exactly PEER-A's spec) — and AUSPAC already produces rent (`p_Qdw_level`), which W1.1 ignored. A new estimator (`estimate_houseprice_usercost.m`) tested it on the RPPI **extended to 2024Q4** (ABS 6432 mean-price splice, overlap-growth corr 0.93, `build_house_price_extended.m`). Verdict: the arbitrage is **directionally correct** (all signs right, vs the income form's wrong sign; levels user-cost loading `theta_uc≈0.08/pp`) but it is a **TREND, not a cyclical-gap, relationship** — at the business-cycle (gap) frequency that `ph_eq` operates, **neither rent nor user cost is significant** (gap-form `b_rent` t=0.96, `b_uc` t=−1.29) even with the 2022–24 rate-hike included. So a cyclical level target (income OR rent/user-cost) is genuinely not AU-identified; AUSPAC's gap form de-trends away exactly where the link lives. **Action taken:** `beta_phy=beta_phuc=a_ih_uc=0` (the cyclical imposition retired); `dln_ph` reverts to trend (gap-form λ≈0.22, t=−5.4 AU-confirmed) with the **estimated** cyclical drivers `alpha_ph_r` (real-rate) + `alpha_ph_hd` (scarcity) + momentum. **Deferred** (not dropped): the user-cost-in-LEVELS relation (`theta_uc≈0.08/pp` — falling rates → higher SS price-rent ratio) belongs in the **trending-levels** house-price block (the levels migration), tied to the rent AUSPAC produces; plus a credit/serviceability term + expected-capital-gain are the next refinements. The original (pre-resolution) analysis is retained below for the record.

**What's imposed.** `ph_eq = beta_phy·(wt_H + tr_H + prop_H real income gaps) + beta_phuc·uc_h_gap`, and `dln_ph` error-corrects to `ph_eq` (`−lambda_ph·(ph_gap − ph_eq)`). ECB basis: `DE_OS_RPPD` = real disposable income / housing stock + composite real user cost (App E 446–448). This is the audit's #1 substantive gap ("house price has no income/stock level anchor").

**AU evidence (`results_houseprice_ecm.txt`, n=115, 1993Q2–2021Q4).**
> *"Engle-Granger long-run income/rate loadings were insignificant (income wrong-signed) on the 115q sample; the EC SPEED `lambda_ph` is significant (t≈−4.4) so prices DO mean-revert to the fundamental trend; cyclical income+real-rate enter short-run."*

So AU data identifies the **error-correction speed** (`lambda_ph=0.19` — house prices revert to a trend) but **NOT the income/user-cost cointegrating LEVEL** — the income loading even comes out wrong-signed. Imposing `beta_phy=+0.50` is imposing a positive income elasticity against a wrong-signed insignificant estimate.

**The tension.** The imposed level target is what produces most of the live monetary-IRF deepening; if the AU rejection is real (not small-sample), that deepening is mis-attributed.

**Why it might still be right (and worth keeping imposed for now).**
- 115q (1993–2021) is short for a LEVEL cointegration; AU house-price LR relations are notoriously hard to identify.
- The wrong sign likely reflects **omitted controls** — the existing test used *aggregate* income, not the ECB form of income **per dwelling stock**, and had no credit-supply / LVR / mortgage-availability control (a first-order AU house-price driver).
- RBA MARTIN and the ECB/FR-BDF family all use an income/stock + user-cost anchor — the *theory* is standard.

**Later analysis (priority — this is the highest-value re-estimation).**
1. Re-estimate the LR cointegration in the **proper ECB form**: real house price on real disposable income **per dwelling stock** (`dwelling_data_quarterly.csv`) + a composite user cost — not aggregate income.
2. Add a **credit-supply / serviceability** control (real mortgage credit, max-LVR, or the serviceability rate).
3. Test on the **longer spliced sample** (`house_price_history_long.csv` / `house_price_spliced.csv` back to 1959).
4. If still rejected after (1)–(3): demote to a documented divergence — revert `beta_phy`/`beta_phuc` to 0 (the scaffold is already wired to do this), keeping the demand-pressure `hd_gap` as the AU substitute.

---

## Issue 2 — W5 sovereign debt→10y premium (`phi_db=0.02`, `phi_df=0.01`) — AU-REJECTED / NEGLIGIBLE — MED

**What's imposed.** `cp_gap = −phi_db·(w_G − w_G_ss) − phi_df·b_G` added to `i_10y` (ECB `DE_CP_10Y → DE_YRB_10Y`, App E 297–359). Govt debt → sovereign yield → whole retail-rate cascade.

**AU evidence (`results_sovereign_premium.txt`, n=50, 2013Q2+).**
> `kappa_sov` (level, controlling AU 2y) = **−0.0079 (t=−0.87)** — wrong-signed, insignificant; the AU 2y explains 92% of the 10y. Spread spec +0.0053 (t=0.67), right-signed but insignificant (~0.5 bp per pp of net debt/GDP). *"VERDICT: DATA-REJECTED / NEGLIGIBLE… Australia is AAA: AGS yields track global rates, not AU debt levels… keep kappa_sov=0."*

**The tension.** The imposed `phi_db=0.02` is ~4× the (insignificant) point estimate, on a 2013–2021 sample where net debt moved only 11→22% and AGS yields are globally driven. It introduces a fiscal-debt→borrowing-cost→activity loop with no in-sample support.

**Why it might still matter later.** Sovereign-premium effects are **tail/nonlinear** — invisible in a low-debt AAA sample but real in a fiscal-stress scenario. The channel (ECB `DE_CP_10Y`) is structurally correct.

**Later analysis.**
1. Re-estimate on a **longer / cross-country panel** (the premium is identified across debt regimes, not in AU's narrow in-sample range).
2. Consider a **nonlinear high-debt threshold** (Govt Stage 3.4) rather than a linear loading.
3. If AU stays AAA, calibrate `phi_db` down to the ~0.5 bp/pp data point (`≈0.005`) and disclose; retain the imposed value only as a **scenario lever** for fiscal-stress analysis.

---

## Issue 3 — W4 GDP-deflator activity Phillips (`theta_yed=0.4286`) — ~~AU-FLAT~~ **AU-UNIDENTIFIED** — LOW (settled; evidence corrected 2026-08-11)

**What's imposed.** `theta_yed=0.4286` (ECB `DE_A_YED` output-gap slope) in the **report-only** `piQ_phil_rep` — a benchmark, not a live channel.

> **⚠ THE EVIDENCE LINE BELOW WAS CORRECTED 2026-08-11. THE "AU-FLAT" READING IS WITHDRAWN.**
> ~~`kappa_pi=−0.015 (t=−0.27)` — flat/insignificant~~ is superseded twice over. (i) The estimator
> that produced it aligned two differently-dated artefacts **by length** and misdated every
> L2-sourced price leg by five quarters; date-aligned, the same specification gives **−0.0517
> (t=−1.06)**. (ii) More importantly the negative sign is a **COVID artefact**. 2020Q1–2021Q2
> paired a collapsing output gap with the inflation surge that followed, and those six quarters
> alone flip the sign. The ladder now shipped in `results_cpi_phillips.txt`:
>
> | specification | `kappa_pi` | t | N |
> |---|---|---|---|
> | full sample, 6 COVID dummies (2020Q1–2021Q2) | **+0.0878** | 1.28 | 126 |
> | full sample, no dummies (**the row this Issue quoted**) | −0.0517 | −1.06 | 126 |
> | pre-COVID only (to 2019Q4), no dummies | +0.0758 | 0.94 | 106 |
> | 2020Q1 onward only, no dummies | −0.2065 | **−2.17** | 20 |
>
> The **only significant row is the twenty-observation subsample that does the flipping.** On the
> lagged-price-leg design a companion VAR must use, the same COVID control gives **+0.1397
> (t=2.07)** — the two designs are different objects, but they agree on the point at issue.
> Adjudicated in `research/model_build/expectations_pac/var_expectations_2026-08-10/R2_KAPPA_PI_ADJUDICATION.md`.

**AU evidence, corrected.** `results_cpi_phillips.txt`: the direct CPI-Phillips output-gap slope is **not separately identified** on AU data — insignificant at every sample cut, and negative only when COVID is left uncontrolled. `results_wage_phillips.txt`: slack enters significantly via **wages** (`u_hat` −0.34, t=−2.96).

**Verdict: still not a problem, but for a different reason than this Issue originally gave.** AUSPAC routes the activity slope through the wage Phillips + belief companion and keeps `piQ` a pure aggregation identity. That design was justified here by an *empirical flatness finding*; the honest justification is **non-identification of the direct slope**, not flatness. The reporting var keeps the ECB 0.4286 as the comparison benchmark.

**⚠ This Issue is cited elsewhere as corroboration.** Anything that leant on "the AU CPI Phillips curve is genuinely flat" as an established empirical fact must be re-read against the ladder above, not against this Issue's original evidence line.

**Later analysis.** None required. The earlier suggestion to *"optionally set `theta_yed=−0.015` so the reporting var displays the AU (flat) slope"* is **withdrawn** — that number is the uncontrolled, misdated estimate, and setting a reporting benchmark to it would publish the artefact.

---

## Issue 4 — W2 deposit rate (`omega_dep=0.70`, `spread_dep=−0.15`) — NOT AU-ESTIMATED — MED

**What's imposed.** Calibrated deposit-rate cascade (report-only `i_dep`, ECB `DE_HH_L_DEP`), by analogy to the **estimated** mortgage anchor (`omega_lh=0.88`, `spread_lh=0.69`, `eps_lh` 0.088 — `results_mortgage_anchor.txt`).

**The issue.** No AU cash-rate or retail deposit-rate series is in the local data pipeline (`extended_dataset.csv` carries only `au_urate`, `au_i10`), so the pass-through is calibrated, not estimated.

**Later analysis.**
1. Download **RBA F1 (cash rate) + F4 (retail deposit rates)**; estimate the deposit-rate pass-through (mirror `estimate_mortgage_anchor.m`).
2. Then wire the deposit rate into a nominal household-interest-income identity (workflow **W7.2**) — the net-saver income channel (the reason the deposit rate matters for AU, with its large offset/deposit balances). This is gated on the SFC backbone (workflow W6).

---

## Issue 5 — W3 trend-hours + participation (`lambda_h=0.10`, `phi_lfp=0.50`) — COVID-DOMINATED — LOW

**What's imposed.** Hours `h_gap` error-corrects to a trend-hours target `h_star_gap` (report-only); participation `lfp_gap` enters the **live** `u_gap` via `phi_lfp=0.50` (a calibrated *re-activation* of a channel the base model deliberately gated).

**AU evidence (`estimate_lfp_hours.m`).** AU participation/hours series are *"trend/COVID-dominated; the JobKeeper episode (2020Q2–2021Q1) dominates and destabilises the OLS → CALIBRATE."* The project already calibrates `rho_h`/`alpha_h_y`/`alpha_lfp_u` for the same reason.

**The tension.** `phi_lfp=0.50` un-gates participation into the wage-slack `u_gap` against weak AU evidence; the base model used heads-only unemployment deliberately. (Live effect is small, ~0.004pp.)

**Later analysis.**
1. Re-estimate on a **COVID-excluded / dummy-controlled** sample.
2. Settle the spec question: should **measured (participation-adjusted)** or **heads-only** unemployment drive the wage Phillips? (ECB uses participation-inclusive; AUSPAC base used heads-only.)
3. Source a clean **ABS 6202 average-hours** series and define the trend-hours target `h_star_gap` empirically (it is currently a calibrated exogenous AR(1)).

---

## Re-analysis priority

1. **Issue 1 (house-price LR cointegration)** — highest value: it's the biggest live channel, the #1 substantive ECB gap, and the rejection may be a spec/sample artifact (per-dwelling income + credit control + longer sample untested).
2. **Issue 4 (deposit rate)** — cleanest data add (RBA F1/F4); unlocks the W7.2 net-saver income channel.
3. Issues **2 / 3 / 5** are lower priority — AAA-quiescent / settled / COVID-limited respectively; keep imposed-and-disclosed.

**Cross-reference:** the channels and their ECB constructs are detailed in `ECBMC_APPENDIX_EF_vs_LIVE_MAIN_2026-06-20.md` (gap audit) and `ECBMC_GAP_CLOSURE_WORKFLOW_2026-06-20.md` (build workflow). The `au_pac.mod` parameter comments point here by issue number.

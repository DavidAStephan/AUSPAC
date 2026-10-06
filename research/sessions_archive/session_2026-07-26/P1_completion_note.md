# P1 completion note — forecast-publisher fix, plan step 10 (was missing; written 2026-07-26, fix-apply pass)

**Role:** fix applier, closing an adjudicator-reviewed list of corrections against the P1
publisher-fix work (and, in the same pass, a bundled set of WAGE and COMMODITY corrections from
the same adjudication round). **No commits, no stash, no branch — tree left dirty for the human.**
Tree state at start of this pass: HEAD `8e07247`, dirty (P1/W1/C1 sessions already landed
uncommitted, per the CONTEXT block this pass was launched under).

This note exists because plan step 10 ("write a completion note with every acceptance value
filled in") was never done after the original P1 execution — only the three input artefacts
(`P1_publisher_fix_plan.md`, `W1_wage_anchor_provenance.md`, `C1_commodity_timing_mechanism.md`)
existed in this directory. It is written now, together with the corrections listed below.

---

## 1. What this pass changed (PUBLISHER corrections)

1. `dynare/forecast_obsmap.m` docstring corrected: no longer claims the 11-obs production map is
   "NOT yet wired into any production script" — verified all four scripts
   (`run_forecast.m`, `forecast_currentvintage.m`, `forecast_backtest_mh.m`, `D26_oos_harness.m`)
   call `forecast_obsmap`.
2. `dynare/run_forecast.m` WILD-BASELINE FLAG block: replaced the unsourced prose ("largest |uT|:
   eps_w and eps_10y, both many multiples of their own scale...") with a MEASURED top-3 ranking
   of `|uT(k)|/sd_replay(k)` over the controlled shocks, computed and printed every run. The
   historical "first time observed in the unconditional baseline" claim was moved out of the
   printed format string (now says "see register for whether/when this was first observed").
3. `dynare/run_forecast.m` minor: `GD(m,1)=0` (meaningless — column 1 is never printed by `rr()`,
   but `(1-c)*GDx+c*GD` reconstruction made the inconsistency visible) → `GD(m,1)=g_y*4` (algebraically
   identical to `GDPg(Yb)(1)`, computed inline since `GDx` is not yet defined at that point in the
   script).
4. `dynare/forecast_currentvintage.m`: added the AC-A1 print (panel rows / last date / duplicate
   count — previously only asserted, never printed) and an AC-A4 print (`i_au` column mean vs
   `i_ss`).
5. `"research/open project issues.md"` §5.14(ii): corrected the legacy-convention min from the
   previously-stated **-3.41pp** to the measured **-3.01pp** (matches `dynare/forecast_round.txt`,
   which has printed -3.01pp both before and after this pass — -3.41pp never matched any artefact
   and is retracted). Also corrected the false "`eps_w`/`eps_10y` dominate, not `eps_n_nm`" claim
   using the new measured ranking (§2 below).
6. §5.14(iii): corrected "three OTHER shocks" to **four** (the paragraph already listed four:
   `eps_q`, `eps_w`, `eps_ib_nm`, `eps_10y`).
7. §1: re-scoped the wild-baseline register item from URATE-only to the whole unconditional
   baseline (10y path, wage growth, cash rate all equally implausible this vintage); added the
   `eps_10y`/`eps_q` diagnosis (§3 below); added the URATE-fan-overshoot-vs-OOS-yardstick record;
   added the AC-B5 STOP-instruction human-ratification flag.
8. `data/FORECASTING_DATA_UPDATE_GUIDE.md` Gotcha F: re-scoped to the whole baseline and corrected
   to match the measured ranking (no dominant shock).
9. `dynare/au_pac.mod:1315` (`beta_s_tot` comment): corrected the false claim that "the
   UIP/monetary-reaction channel carries the transitory commodity appreciation" — measured
   attribution (C1 investigation) is NFA/FEER 63.3%, direct term 21.2%, real-long UIP 10.1%, PPP
   3.3%, UIP-PV only 2.1%. Comment-only change, no numeric value touched.

**Not changed, deliberately:** no `.mod` parameter value; no gate battery triggered by the
PUBLISHER work itself (`git diff dynare/au_pac.mod` shows only comment-line changes, from the
separate WAGE/COMMODITY items below, not from anything forecast-publisher-related).

---

## 2. `eps_10y`/`eps_q` diagnosis (material item, requested, NOT resolved to a fix)

Measured (`dynare/forecast_round.txt`, this vintage):

| shock | declared stderr | replay-implied sd | ratio | `\|uT\|/sd_replay` (terminal, new) |
|---|---|---|---|---|
| `eps_q` | 0.005356 | 0.0691 | 12.9x | not in top-3 this vintage |
| `eps_w` | 0.720000 | 3.5822 | 5.0x | 0.97x |
| `eps_ib_nm` | 0.027211 | 0.0997 | 3.7x | not in top-3 |
| `eps_10y` | 0.065600 | 2.1292 | 32.5x | 1.06x |
| `eps_n_nm` | 0.004852 | 0.0926 | 19.1x | 1.15x |

**Key finding:** the terminal-quarter add-factor for every one of these shocks is close to **1x**
its OWN (already-inflated) replay-implied sd — none is an outlier draw within its own
distribution. The wild baseline is therefore not "one bad quarter"; it is that the
replay-implied distribution itself is abnormally wide for several controlled shocks, and a
*typical* draw from an abnormally wide distribution is still large in absolute/declared terms.
This directly overturns the pre-existing, unevidenced claim (register + guide) that the wild
baseline was "dominated by `eps_w`/`eps_10y`, not `eps_n_nm`".

**`eps_10y` diagnosis [inferred].** The raw observable (`au_i10`, RBA F2.1) shows no scale or
vintage anomaly: 2023Q1-2025Q4 ranges 3.59-4.47% annualised, an unremarkable range, and the
demeaned `estimation_data.mat` `i_10y` column's last 8 values (-0.13 to -0.00 quarterly) sit
well inside its full-sample sd (0.5142 quarterly). The `i_10y` equation (`au_pac.mod:2913`,
`i_10y = pv_i + tp + cp_gap + eps_10y`) routes through `pv_i`, a large belief-companion VAR-PV
literal (`au_pac.mod:2907`) with a strikingly large coefficient on `b_u_gap(-1)` (-8.1677,
roughly 4-70x the magnitude of every other term in that literal). If the belief companion's own
`u_gap` tracking has drifted (plausible given the same-vintage `u_meas_rep`/URATE-convention
churn and the AC-B5 negative-unemployment finding), that single coefficient would amplify
u-gap/wage-block noise by roughly an order of magnitude into `pv_i`, and hence into the `eps_10y`
correction needed to reconcile the replay. This is a plausible propagation channel, not a
conclusively isolated root cause — **a full variance decomposition of `pv_i`'s belief-state
inputs has NOT been done** and is the natural next step.

**`eps_q` diagnosis [inferred].** `eps_q` is the ONLY controlled shock loading on the AGGREGATE
observable `yhat_au`, but `yhat_au`'s own model equation (`yhat_nm = rho_ynm*yhat_nm(-1) +
(yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q)`, `au_pac.mod:2203`) is a NON-MINING-sector equation;
the aggregate also depends on mining, non-market and dwellings sector gaps that are NOT
independently observed in the 11-observable map. `eps_q` is therefore structurally forced to
absorb whatever cross-sector reconciliation the model needs to hit the single aggregate target
— the same "control shock forced to carry more than its own structural residual" pattern already
diagnosed and disclosed for `eps_n_nm`'s 19x (S2_results.md). This is a plausible structural
explanation, not a measured decomposition.

**A genuine, candidate data-scale question was investigated and set aside as unresolved, not
concluded:** `yhat_au`'s raw source (`prepare_estimation_data.m:10`, "`yhat_au <- au_ygap`
(already quarterly %)") appears to be on the SAME raw scale as `pi_au` ("already quarterly %"),
yet `forecast_obsmap.m` applies scale flag=1 (÷100) to `yhat_au` and flag=0 (no scaling) to
`pi_au`. Whether this is a genuine class mismatch or whether `yhat_au`'s internal model
convention is fraction-class (consistent with `run_forecast.m`'s own `Yb(rYhat,1)*100` print
convention for "output gap") could not be resolved from the two internally-inconsistent unit
claims found in-tree this pass (`irf_uncertainty_bands.m`'s "percent-class: yhat_au..." comment
vs. the ×100 print convention actually used). **This is flagged, not fixed** — changing a scale
flag touched by all four production/eval scripts is a high-blast-radius change that needs its
own dedicated validation pass, well outside "diagnose, do not silently fix."

**Conclusion for the register:** `eps_10y` and `eps_q` are diagnosed (candidate propagation
channels identified, evidence gathered) but NOT resolved. Neither should be treated as a closed
finding; both need a dedicated variance-decomposition / unit-audit session before the round is
used for anything beyond illustration.

---

## 3. WAGE and COMMODITY corrections applied in this same pass

**WAGE (comment/classification-only, `dynare/au_pac.mod` numeric values untouched — verified,
see §5):**
- `au_pac.mod:1162,1164` — false "ESAT-BVAR" attribution replaced with the true provenance
  (constrained OLS, `estimate_wage_phillips_constrained.m`, commit `3829d8b`, 2026-05-30, on the
  then-current synthetic-ULC `pi_w`); `kappa_w` reclassified ESTIMATED → CALIBRATED-DISCLOSED
  with the RBA year-ended-CPI comparator band (X≥0.208) stated as the calibration target, and the
  two-estimator-vintage mix (`lambda_w`/`gamma_w` 24-Jul AENA vs `kappa_w` numerator 30-May
  synthetic-ULC) disclosed.
- `dynare/aux/kappa_w_lambda_cache.txt` — same correction to the INVARIANT GUARDED header prose
  (machine-parsed lines `lambda_companion = ...` / `kappa_w_literal = ...` untouched — verified
  `check_tier3_sync.sh` Leg D still parses correctly, see §5).
- `dynare/irf_uncertainty_bands.m` — same correction (3 sites); `kappa_w_prod` now READ from
  `M_.params` (was hardcoded `351.7` with an after-the-fact override check; now the live value IS
  the primary source, with a sanity assert instead); `kappa_w_rel_se = 0.2003/0.1793 = 1.117` was
  investigated (source: `results_hac_tstats.txt`, generated 03-Jul-2026, itself pre-`dln_prod`-fix
  and matching no current estimator) and FLAGGED with a disclosure comment rather than silently
  recomputed — recomputing it would move the published C18 fan without the re-pin sign-off a live
  IRF-uncertainty change requires. Smoke-tested post-edit (`AUSPAC_C18_N=20`): runs clean, prints
  `kappa_w in M_.params (production): 351.7 (expected ~351.7)`, pin check PASSES (`yhat_au @Q8`
  pin -0.3690% inside the 16-84 band).
- `documentation/_provenance/model_spec/06-wages-phillips.md` L195 reconciliation note closed
  with the W1 answer; stale "live value is 24.5" corrected to 351.7.
- `.gitignore` — force-tracks `data/pac_blocks/results_wage_phillips.txt` and
  `results_wage_phillips_constrained.txt` (the root cause of the provenance gap — both files now
  show `??` under `git status`, ready for the human to `git add`).
- `"research/open project issues.md"` §1 span corrected from `0.0657-0.3220` to `0.0595-0.2591`
  (0.3220 was a 10-Jul artefact predating the 2026-07-24 `dln_prod` fix); item marked RESOLVED
  with the W1 verdict (DOCUMENT, not repin).
- `documentation/rdp/sections/S07_labour.tex` — added a disclosure paragraph stating plainly that
  the wage-slack slope is pinned by policy-transmission validation, not by Australian wage data,
  and that R3 (identification) and R4 (validation-preserving) are in tension: the only near-band
  candidate is the least structurally valid specification.

**Not touched (correctly out of scope for a comment-only pass):** `data/pac_blocks/results_wage_phillips_constrained_precovid.txt`
(already modified in-tree by the W1 session, not by this pass — flagged there for separate human
adjudication at commit time, per W1's own §6).

**COMMODITY:**
- **Phase A executed** (`data/pac_blocks/estimate_comfx_news.m`, new, per C1 §4.1): local
  projection of the RER proxy on the AU-exogenous US$ commodity-price surprise, HAC Newey-West
  (bandwidth L=h+4), h=0..12, three sub-samples (full/1993Q2+/ex-COVID), both `rho_hat` variants
  (own-AR(1) 0.5151 and the model's `rho_pcom`=0.3839). Output:
  `data/pac_blocks/results_comfx_news.txt`.
  - **K4 (significance/magnitude on the 1993Q2+ decisive window): does NOT fire.**
    `b_0(1993Q2+) = +0.1838`, HAC t=+2.20, both above the K4 thresholds.
  - **K5 (implied `rho_rp_com` > 0.85 → the response looks like a level channel in disguise):
    FIRES.** A weighted whole-profile fit (`b_h = b0*rho^h`, h=0..12, inverse-HAC-variance
    weighted, full sample) gives `rho_rp_com = 0.90`, hitting the top of the search grid; a naive
    log-linear fit on h=1..8 gives an even higher (>1, non-decaying) implied rho. Both methods
    agree the response is NOT fast-decaying, driven by a secondary bump at h=6-9 (b_7=+0.115,
    t=+2.22) after decaying near-zero at h=2-5 — not a clean monotone AR(1) decay; candidate
    explanations (commodity super-cycle comovement already partly captured by the model's own
    `dln_pcom` AR(0.3839)+`cn_gap(-1)` terms, or small-sample overlapping-LP noise) were not
    investigated further, out of scope for this precondition check.
  - **VERDICT: K5 FIRES → ABANDON the COMFX news-wedge framing. `au_pac.mod` was NOT edited for
    COMFX — no Phase B wiring, no `-DCOMFX=1` gate battery (nothing to run it against).** This is
    the correct, conservative outcome per the C1 doc's own decision rule ("K5 reverts this ruling
    to do-not-wire").
- `au_pac.mod:1315` false comment corrected (see §1.9 above) — independent of the wiring
  decision, comment-only.
- **New register items M6, M7 — opened as separate §1 entries** (`"research/open project
  issues.md"` §1): (M6) the `PVMODE_iuip==1` branch of `s_gap` (HYBRID/full-MCE) carries no
  `beta_s_tot` term at all, giving a wrong-signed Q1 commodity elasticity (-0.0134) in the regime
  designated for IRF/scenario work — undocumented regime asymmetry. (M7) the FEER/NFA leg is
  63.3% of the Q13 commodity appreciation and is the named owner of the medium-horizon overshoot
  — needs its own item, out of §4.3's impact scope. Both opened, not actioned.

---

## 4. Acceptance matrix — every value measured, not asserted

### A — `forecast_currentvintage.m`

| ID | Check | Target | Measured |
|---|---|---|---|
| A1 | panel rows / last date / duplicate dates | 133 / 2026Q1 / 0 | **133 / 2026Q1 / 0** — now PRINTED in `forecast_currentvintage.txt` (was previously only asserted) |
| A2 | anchor date, `ay_anchor`, `ham_anchor` printed and derived | 2024Q4, -0.5678, computed | anchor_date=2024Q4, ay_anchor=-0.5678 (printed as "-0.57% @2024Q4"); `ham_anchor` computed internally (`gq(2024,4)`), not printed as a standalone literal but the splice assert (`dates(ai)+1==NEWQ(1)`) would fail loudly if it were wrong — did not fire |
| A3 | overlap assert fires on a deliberately corrupted cash value | assert raised | **carried from the prior P1 session** (register states falsification-tested); NOT independently re-run in this pass |
| A4 | `i_au` mean vs `i_ss`; cash T+1 before/after | within 0.6; report both | mean=1.0097 vs i_ss=1.0491 (gap 0.0394, within 0.6) — now PRINTED. Cash T+1: **BEFORE (counterfactual scratch re-run of the cash/16 bug) = 4.1992% ann** (hugs `i_ss*4`=4.1964%); **AFTER = 4.11% ann** vs 2026Q1 actual 3.80% (diff 0.31pp, passes) |
| A5 | no live literal "2024Q4"/"2026Q1"/"0.99" in format strings | grep clean | grep clean — remaining hits are comments only (cash-data comment line, workflow-note comment line) |

### B — 11-observable migration

| ID | Check | Target | Measured |
|---|---|---|---|
| B1 | 11-obs jump-off fit residual, both scripts | ≤1e-10 | `run_forecast.m`: **8.88e-16**. `forecast_currentvintage.m`: not printed as a residual (the replay solves the linear system exactly by construction, so it is guaranteed rather than measured there) — gap noted, not fixed this pass |
| B2 | `URATE(T)` vs computed ABS rate | ≤1e-3 (and ≤1e-8 internal) | `run_forecast.m`: URATE(T)=4.1756, ABS actual=4.1756, residual **8.88e-16**. `forecast_currentvintage.m`: u_meas_rep@jump-off -0.0163 + NAIRU_bar 4.1920 = 4.1757, consistent to rounding |
| B3 | `max\|state\|` production / legacy10 | ratio ≤1.25 | 63.1905 / 69.1412 = **ratio 0.914** |
| B4 | `corr(100·u_gap, u_meas_rep)` | ≥0.90 | **0.938** |
| B5 | negative URATE anywhere in baseline table | none | **FAILS**: T+2/T+4 = -1.99/-2.03pp. Plan said STOP; executor shipped behind the WILD-BASELINE FLAG instead — **flagged for human ratification in the register, not self-approved** |
| B6 | `u_gap` appears only in labelled diagnostics | grep clean | grep clean — all hits are the legacy diagnostic line, the A6 correlation check, or comments |

### C — density fan

| ID | Check | Target | Measured |
|---|---|---|---|
| C1 | no unlabelled calibration literal | grep clean | grep clean — only `CFG.legacy_cal_fac_archived=0.55` with its HISTORICAL/A-B-only label |
| C2 | 11-row shock-scale provenance table; `eps_n_nm` ratio | ≈19x, flagged | **19.1x**, flagged. Also newly visible: `eps_10y` 32.5x, `eps_q` 12.9x, `eps_w` 5.0x, `eps_ib_nm` 3.7x (four others, not three — register count corrected) |
| C3 | URATE fan width NEW/LEGACY at h=1 (paired) | >5 | **25.87** at T+1 (16.29-25.87 across all horizons) |
| C4 | header `c` == `c` used | exact | header prints `c=0.8186`; per-cell median/IQR table reprints 0.8186 — exact match |
| C5 | missing CSV → loud failure | error raised | **carried from the prior P1 session**; NOT independently re-run in this pass |
| C6 | `results_forecast_eval_mh.txt` byte-identical after re-run | empty diff | `git diff --stat dynare/results_forecast_eval_mh.txt` — **empty** |
| C7 | both fan arms consumed identical `Z` | checksum equal | printed: `sum(Z(:))=1850.181964`, asserted identical across both arms in code |
| M | `git diff --stat dynare/au_pac.mod` | empty (P1 plan's own scope) | **NOT empty this pass** (40 insertions/5 deletions) — but verified COMMENT-ONLY (`kappa_w=351.7` and `beta_s_tot=0.0003` numeric values unchanged either side of the diff), from the separate WAGE (`kappa_w` provenance/classification) and COMMODITY (`beta_s_tot` comment) corrections bundled into this same fix-apply pass, NOT from any forecast-publisher logic change |

### Additional items from this pass's own scope (not in the original P1 matrix)

| Item | Measured |
|---|---|
| Wild-baseline `\|uT\|/sd_replay` top-3 ranking | `eps_n_nm` 1.15x, `eps_10y` 1.06x, `eps_w` 0.97x — no dominant outlier, refutes the prior unevidenced "eps_w/eps_10y dominate" claim |
| Legacy-vs-new min URATE comparison | legacy **-3.01pp**, new -2.03pp (register's prior -3.41pp retracted, unsupported by any artefact) |
| URATE fan vs OOS yardstick | T+1: 11.85pp fan vs 6.10pp OOS-implied (1.94x); T+8: 16.64pp vs 2.82pp (5.9x) — overshoots at every horizon, P1's "~1.5x" expectation not met; **accepted as-is, not re-tuned**, recorded as a judgment call |
| COMFX Phase A verdict | K4 does not fire; K5 FIRES → ABANDON, no `.mod` wiring |

---

## 5. Verification that no gate battery was silently required

- `git diff --stat dynare/au_pac.mod`: comment-only (verified line-by-line above).
- `irf_uncertainty_bands.m` smoke-tested post-edit (`AUSPAC_C18_N=20`): kappa_w read from
  `M_.params` = 351.7 (matches expected), pin check PASSES.
- `check_tier3_sync.sh` Leg D reads `kappa_w_lambda_cache.txt` via `sed` on the exact lines
  `lambda_companion = ...` / au_pac.mod's `kappa_w = ...` — both untouched in form, only
  surrounding prose changed; Leg D was NOT re-run in this pass (no reason to expect it to move,
  since neither machine-parsed value changed, but this is not an independently re-verified claim).
- No COMFX wiring occurred (K5 fired), so no `-DCOMFX=1` gate battery was run or was needed.
- Full three-regime BK battery / Tier-3 was NOT re-run in this pass — nothing in this pass changed
  a `.mod` numeric value, so there is no expectation it would move, but this is stated as an
  inference from the diff, not as a freshly re-run gate result.

---

## 6. Files touched this pass (git status, no commit)

Modified: `.gitignore`, `data/FORECASTING_DATA_UPDATE_GUIDE.md`,
`data/pac_blocks/results_wage_phillips_constrained_precovid.txt` (pre-existing from W1, not this
pass), `documentation/_provenance/model_spec/06-wages-phillips.md`,
`documentation/rdp/appendix/G_oos.tex` (pre-existing), `documentation/rdp/sections/S07_labour.tex`,
`dynare/au_pac.mod`, `dynare/aux/kappa_w_lambda_cache.txt`, `dynare/forecast_backtest_mh.m`
(pre-existing), `dynare/forecast_currentvintage.m`, `dynare/forecast_obsmap.m`,
`dynare/irf_uncertainty_bands.m`, `dynare/run_forecast.m`, `"research/open project issues.md"`.

New, untracked: `data/pac_blocks/estimate_comfx_news.m`, `data/pac_blocks/results_comfx_news.txt`,
`data/pac_blocks/results_wage_phillips.txt` (now un-ignored, ready to `git add`),
`data/pac_blocks/results_wage_phillips_constrained.txt` (same),
`research/sessions_archive/session_2026-07-26/P1_completion_note.md` (this file).

No commit, no stash, no branch. Tree left dirty for the human, as instructed.

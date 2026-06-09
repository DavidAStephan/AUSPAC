# NEXT-SESSION WORKPLAN — s_gap re-spec + the sectoral-mapping audit method (2026-06-09)

> **One-line status:** `main` (merge `5d06467`) PASSES the full non-monetary gate **10/10** (BK-safe,
> monetary preserved). The "non-monetary blow-up" the project had called an *intrinsic resonance needing a
> re-architecture* was actually **path-B (one real structural fix) + three sectoral disaggregation/mapping
> errors** — each hiding behind a coefficient the code had flagged *insignificant* or *unused*. This plan
> continues that exact logic on the remaining FX (s_gap) specification and the broader follow-up list.

---

## 0. READ FIRST (in this order)
1. This file.
2. Memory `project_var_fix_implementation.md` (the full blow-by-blow; the ★★★ 10/10 block at the end).
3. Repo docs: `VAR_FIX_IMPLEMENTATION_2026-06-08.md`, `CURE_NONMONETARY_INVESTIGATION_2026-06-08.md`,
   `PATHB_REARCHITECTURE_PLAN_2026-06-08.md`.
4. The 4 fix commits on `main`: `cb044c8` (path-B merge), `6bfb524` (fiscal I-O), `1481854` (export split),
   `3135b54` (mining psi_qm=0), `5d06467` (final merge).

## 1. THE GATE RECIPE (run after EVERY edit)
```
# Full non-monetary gate (the 10/10 bar). PASS = "GATE PASSED.", nonmon=1.
NONMON=1 /Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare -batch "check_bk_var"
# Production (monetary-only) gate: default (no NONMON).  REGIME=1/2 hybrid: check_bk.m.
```
Toolchain: MATLAB R2026a + Dynare 7.0-arm64 (`matlab` NOT on PATH; check_bk_var.m has the addpath).
Bands (check_bk_var.m): yhat_au<2%, s_gap<6%, all 5 non-mon shocks {eps_g,eps_pcom,eps_q,eps_q_us,eps_wdr}
× {yhat_au,s_gap}, all mean-reverting; monetary SANE; backward=1, max|eig(T)|≤1, max|SS|<1e-8.
Diagnostics: `dynare/trace_pcom.m` (channel decomposition — COPY THIS for any breaching pair),
`dynare/diag_resonance2.m` (Schur modal), `dynare/audit_norm.m` (shock-size audit), `dynare/diag_eig_mode.m`.

---

## 2. THE METHOD (the logic to keep following)
This is what worked — apply it to ANY remaining/returning breach:
1. **Gate** (NONMON=1) → note which pair(s) breach and the magnitude.
2. **TRACE the channel**: copy `dynare/trace_pcom.m`, point it at the breaching shock, and print the peak of
   the candidate drivers (the yhat_dom expenditure components, the sector gaps q_m_gap/yhat_nm/yhat_nmk_gap,
   s_gap and its terms, the relevant levels). Find WHICH variable carries the breach.
3. **Diagnose the ECONOMIC mis-mapping** — the recurring root cause is: *the demand side mis-attributing
   SUPPLY-CONSTRAINED sector output to a DEMAND shock*, OR a shared/mis-scaled coefficient. Look for:
   - a coefficient flagged *insignificant / unused / verbatim* in the code (these hid every culprit so far:
     `psi_qm`, the I-O `w_nm_g`, the full-base export elasticity);
   - a supply-constrained sector (mining, govt own-production) responding to a demand/price shock;
   - one parameter doing double duty across two economic channels.
4. **Fix it economically** (route to the correct sector / split the coefficient / zero the spurious
   supply-response), NOT by tuning to "just pass".
5. **Gate** → confirm the pair clears, BK holds, monetary preserved, and SS=0. Commit per fix with the
   before/after IRF numbers in the message.

The 4 solved instances (the template):
- govt OWN-PRODUCTION counted as market demand → route 88.6% (`w_nm_g`) out of the market gap.
- world-demand elasticity on supply-constrained mining exports → split resource (→capacity) vs non-resource (→demand).
- commodity PRICE driving mining UTILISATION → `psi_qm=0` (supply-constrained; channel runs via investment→capacity).

---

## 3. IMMEDIATE TASK — re-specify the s_gap (exchange-rate) equation  ✅ DONE (2026-06-09, commit 833b0dc, branch sgap-respec)
> **OUTCOME:** Split `alpha_s` -> `alpha_s_uip=0.15` (UIP, restored) + `alpha_s_pi=0.05` (PPP, kept). Monetary
> s_gap -0.13% -> **-0.385%** (target ~-0.39%). A TRACE (`trace_sgap.m`) showed restoring UIP turns on a 2nd
> commodity-appreciation channel (commodity -> AU inflation -> RBA hike -> pv_i_uip +18.5 vs +2.6 monetary),
> revealing `beta_s_tot=0.003` was DOUBLE-COUNTING (it had absorbed the suppressed monetary-reaction appreciation
> when UIP was amputated). Re-balanced **beta_s_tot 0.003 -> 0.0012** to hold the commodity appreciation at the
> ratified gate magnitude (eps_pcom->s_gap **-5.414%**, magnitude-NEUTRAL vs main's -5.55%). Gate **10/10 PASS**,
> BK-safe, SS=0, monetary preserved. Adversarially verified (3 lenses: sign-logic SOUND, completeness SOUND,
> calibration flagged a disclosure blocker -> ADDRESSED: commit + code comment now disclose the structural fix is
> done but the ABSOLUTE commodity magnitude is open -> see new §4.0). NOT merged to main; NOT pushed.

## 3-ARCHIVE. ORIGINAL TASK SPEC — re-specify the s_gap (exchange-rate) equation
**Why:** the two FX "amputations" (`beta_s_tot`, `alpha_s`) were investigated 2026-06-09 (branch
`amputation-review`, NOT merged). Findings:
- `beta_s_tot=0.003` is **the correct value** (restoring the original 0.0624 → commodity→s_gap **−137%**,
  absurd; 0.003 → realistic −5.5%, correct sign). **KEEP ~0.003.**
- `alpha_s=0.05` is **entangled and is a symptom**, not a clean answer. The live equation (`au_pac.mod:2389`):
  ```
  s_gap = rho_s*s_gap(-1) - alpha_s*pv_i_uip + alpha_s*(pi_au_gap - pi_us_gap) - beta_s_tot*pcom_gap + eps_s
  ```
  **`alpha_s` multiplies BOTH the UIP term AND the inflation-differential term** (a restriction). Restoring
  `alpha_s=0.15` makes the commodity→AU-inflation→s_gap term dominate → eps_pcom→s_gap **+9.15%** (AUD
  *depreciates* on a commodity boom — economically BACKWARDS — and gate fails). The amputation to 0.05 keeps
  the commodity→s_gap correctly signed/in-band BUT understates the monetary→FX response
  (s_gap −0.13% vs the realistic −0.39%).

**The fix (do this):**
1. **Split `alpha_s` into two parameters**: `alpha_s_uip` (on `-...*pv_i_uip`) and `alpha_s_pi` (on
   `+...*(pi_au_gap - pi_us_gap)`). Declare both (params block ~:330s + assignments ~:1135).
2. Set `alpha_s_uip ≈ 0.15` (restore the genuine UIP/FX strength → realistic monetary→AUD), and SWEEP
   `alpha_s_pi` (start small / 0) so the commodity→inflation→s_gap term does NOT flip the commodity-currency
   sign. Target: monetary s_gap ≈ −0.39% (realistic) AND eps_pcom→s_gap stays a SMALL APPRECIATION (negative,
   in band).
3. **Check the commodity-inflation SIGN**: economically a commodity boom → terms-of-trade gain → AUD
   APPRECIATES (the `-beta_s_tot*pcom_gap` term). The inflation-differential term currently fights it
   (depreciation). Confirm the sign/magnitude is right; a commodity boom should net-appreciate the AUD.
4. Gate (NONMON=1) — must stay 10/10 with the better monetary FX. **Watch:** `alpha_s` feeds the MONETARY
   channel (s_gap under eps_i), so re-check monetary after every change; and `pv_i_uip` is the tamed
   belief-VAR object (lambda_i_belief=0.1) — don't disturb that.
5. Commit. Optionally then revisit whether `beta_s_tot` can rise slightly (toward a stronger, still-realistic
   commodity-currency) once the inflation term no longer fights it.

**SS note:** all the s_gap terms are gaps (=0 at SS), so splitting `alpha_s` is SS-preserving. Belief regen
not needed (s_gap basis unchanged; pv_i_uip literal unchanged).

---

## 4. OTHER FOLLOW-UPS (same method; priority order)
0. **★ NEW — commodity-currency MAGNITUDE calibration (deferred OUT of the s_gap commit 833b0dc).**
   ✅ **DIAGNOSED 2026-06-09 (`UNITS_SCALE_RECONCILIATION_2026-06-09.md`, probe_units2.m):** the −5.41% is REAL,
   NOT a scale artifact. `paper_irf_peaks.txt` (−2.8977%) was generated at the IDENTICAL shock (R*10.0) and regime
   (REGIME=0 VAR) on **Jun 6 (pre-cure)**; the cure (path-B + sectoral mapping + s_gap re-spec) roughly DOUBLED
   the commodity→AUD appreciation. So −5.41% is the genuine post-cure value, controlled by `beta_s_tot=0.0012`
   (UIP-alone, beta→0, gives ≈ −2.9% ≈ the old paper number). REMAINING DECISION (user): KEEP −5.41% (disclosed
   honest value) / re-calibrate beta_s_tot to an AU empirical anchor (needs ratification) / regen paper VAR numbers
   first then decide. NOT a units bug. **✅ DECIDED 2026-06-09 (user): KEEP beta_s_tot=0.0012 / −5.41% as the
   honest post-cure value (retains the genuine direct terms-of-trade channel; zeroing it would mis-attribute ALL
   commodity-currency to the rate channel). The −5.4% being high-vs-empirical is downstream of the strong
   commodity→inflation→RBA→UIP pass-through, NOT beta_s_tot; revisit there if ever needed. Paper to be regenerated
   at the live model state (§4.7).** — original framing below:
0-orig. The s_gap
   re-spec fixed the STRUCTURAL double-counting but is MAGNITUDE-NEUTRAL on the commodity pair: the gate-scale
   eps_pcom->s_gap = **-5.414%** is ~1.9× the paper's documented hybrid value (s_gap **-2.88% @Q8**,
   `AUSPAC_WORKING_PAPER.md:1473` / `paper_irf_peaks.txt`) and ~3.8× the ~1.4% DSGE benchmark cited in the
   `beta_s_tot` comment. This is entangled with §4.2 (units/scale: the gate's *100 and the eps_pcom=10% norm) —
   the -5.4% vs -2.88% gap may be a SCALE artifact, not a real over-response. RESOLVE BY: (a) reconcile the
   gate-scale vs the paper/`paper_irf_peaks.txt` scale FIRST (do §4.2); then (b) if a genuine over-response
   remains, either re-run `data/pac_blocks/estimate_rer_commodity.m` (alt drivers/lags/rho/orthogonalization) or
   justify the magnitude on AU commodity-transmission grounds — and obtain USER RATIFICATION of the
   commodity-exporter feature trade-off (per `CURE_NONMONETARY_INVESTIGATION_2026-06-08.md`). `beta_s_tot=0.0012`
   is a WORKING value, not final. (Adversarial-review blocker, addressed by disclosure; tracked here.)
1. **Hysteresis — revisit.** ✅ **RESOLVED 2026-06-09 (user: NO hysteresis; ECB-BASE/ECB-MC are LR-neutral).**
   DO NOT restore it. The explicit switches are already OFF (`lambda_hyst=0` au_pac.mod:1446 — CES real-wage→
   trend-labour channel; path-B `-(yhat_au-yhat_au(-1))` cancellation in `dln_y_star_nm` au_pac.mod:2044).
   VERIFIED LR-neutral (`hyst_check.m`): a temporary 100bp monetary shock leaves potential ln_QN −0.607% @Q40 →
   −0.297% @Q200 → −0.002% @Q1000 → **−0.000% @Q2000** (and ln_Q likewise; govt identically →0). So NO permanent
   hysteresis — the slow ~150q-half-life dip is the endogenous CAPITAL channel (investment dip → capital →
   potential, then rebuilds), which is ECB-BASE-consistent (ECB-BASE has endogenous capital in potential). gap
   yhat_au + employment trend ln_N_star revert fast. No edit. (Note: the −0.6% @Q40 potential dip is larger/slower
   than the pre-cure model's; legitimate capital dynamics, not hysteresis. A faster/more-exogenous potential block
   would be a separate DESIGN choice, not required for neutrality.)
2. **Units/scale reconciliation.** ✅ **RESOLVED 2026-06-09 (`UNITS_SCALE_RECONCILIATION_2026-06-09.md`).** The
   model is MIXED-SCALE: prices/rates/commodity (pi_au, piQ, i_gap, pcom_gap, dln_pcom) are PERCENT/q (anchored by
   i_ss=1.0491, pi_ss_au=0.625, au_pac.mod:1048); real quantities (yhat_au, s_gap, ln_Q, dln_*) are FRACTIONS.
   **The GATE `*100` is CORRECT** (it reports only the fraction gaps yhat_au/s_gap → percent); bands 2%/6% are
   sound, NO gate rescaling needed. The legacy "+72.9% govt" was the pre-cure blow-up (now +0.23%); "−1.4%
   monetary" was pre-path-B (now −0.36%) — model-state, not scale. **ONE REAL BUG FOUND:** the IRF chart/table
   generators (`gen_var_irf_charts.m:37,47`, `extract_var_table72.m:15`) `*100` EVERY variable, so the
   already-percent inflation/price rows are 100× over-stated (e.g. commodity pi_au reported +80.89, TRUE +0.81%/q
   = the paper text's +0.80%). FIX (reporting-only, gated): per-variable scale map — ×100 only the fraction vars;
   i_10y + dln_* need per-var confirmation first. **→ user DEFERRED the fix into §4.7 (do it WITH the paper regen).**
3. **Shock-experiment normalization.** ⏳ **AUDITED 2026-06-09 (`audit_norm.m`); ONE user decision open.**
   Characterized: eps_i (100bp ✓), eps_pcom (tgt 10 → +17% CUMULATIVE commodity price level; report as "10%
   boom"), eps_wdr (+1% world demand → yhat_au +1.8%, a large export multiplier — note for paper), eps_q (1%
   gap ✓ post-fix). **eps_g = a PERMANENT +6.65% govt-spending expansion** (dln_g is a persistent AR(0.85)
   growth-GAP → the level ratchets; ≈ +1.6% of GDP permanent), NOT a transitory impulse. DECISION (user, for the
   paper): (a) report eps_g AS a permanent fiscal expansion (state +6.65% govt / +1.6%GDP), or (b) ALSO/instead
   show a standard transitory +1%-of-GDP impulse. MINOR FIX: `audit_norm.m` still uses eps_q_us tgt=1.0 (stale)
   vs the gate's 0.01 — sync. (Folds into §4.7 paper experiment-design.)
4. **rho_pcomgap=0.60.** ✅ **CONFIRMED 2026-06-09 (`probe_45.m`).** Commodity-price gap peaks +10.2 on a 10%
   shock, half-life ~2-3q from peak, fully reverts by ~Q20 (≈5y); the dln_pcom AR(0.42) layer decays in ~1q.
   Sensible persistence for a commodity-price GAP (transitory spike); the downstream effects are persistent via
   capacity (§4.5), not via the price gap. No change.
5. **Mining capacity → exports.** ✅ **CONFIRMED 2026-06-09 (`probe_45.m`).** commodity → mining investment
   surges immediately (ib_m_hat≈pcom_gap) → mining capacity ln_QN_m builds SLOWLY (≈0 for ~6q, peak +0.34% @Q21,
   then depreciates) → resource exports rise lagged (ln_x_eq +0.17% @Q21). q_m_gap≈0 throughout (confirms the
   psi_qm=0 supply-constraint cure — channel runs via capacity, not utilisation). Economically sound gestation
   lag. No change.
6. **REGIME=1/2 (O2 hybrid)** — the path-B + mapping changes are REGIME-independent (host equations). Re-run
   `check_bk.m` to confirm O2 still solves; the edim count may have shifted (expected; O2 is a diagnostic,
   production is REGIME=0/VAR).
7. **Paper update.** ✅ **DONE 2026-06-09 (Stage-0 fix `65dd9c6` + refresh `cf90d5f`; PDF rebuilds clean).** The
   whole `AUSPAC_WORKING_PAPER.md` (~120 targeted edits) refreshed to the post-cure production model. ★ HEADLINE
   THESIS REVERSAL (discovered during the refresh): the cure changed the MONETARY response too — it is now
   MODERATE & CENTRAL in the RBA suite (real-GDP −0.58%, output gap −0.36% @Q5; was the pre-cure −2.35%/−1.40%),
   NOT "strong/upper-end"; and ALL non-monetary IRFs are PRODUCTION-GRADE (10/10), NOT "a disclosed limitation".
   Also: IRF-generator 100× fix (per-variable scale map); dims 264/65/488; s_gap split eq; beta_s_tot 0.0012 (OLS
   0.0624 labelled); rho_pcomgap 0.60; psi_qm 0; commodity −5.41%/+4.00%; §7.3 regime table regen (compare_irf:
   VAR/O2 real-side identical, full-MCE catastrophic s_gap −99% / real gap tamed to −0.72%); monetary-CPI honestly
   recast (port repaired the ERPT machinery, but monetary CPI −0.001%/q is small under the flat AU Phillips).
   Adversarially verified (4-check workflow; 4 blockers fixed). Durable record:
   `dynare/{paper_numbers_manifest,paper_reframe_spec}_2026-06-09.md`. **★★ ENTIRE §4 QUEUE NOW CLOSED.**

---

## 5. STATE / SAFETY
- **`main`** = the 10/10 model (merge `5d06467`). Key live params: `rho_ynm=0.30` (path-B gap AR),
  `lambda_qn=0.10` (unused, legacy), `w_nm_g=0.886` (fiscal I-O, now LIVE), `w_x_res=0.513` (export split,
  now LIVE), `psi_qm=0.0` (mining supply), `beta_s_tot=0.003`, `alpha_s=0.05`. CORE: `au_pac.mod:1863`
  (`yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q)`).
- **main is ahead of origin/main by ~22 — NOT pushed.** Push is the user's call.
- **Recoverable legacy:** Architecture B (`var-exp-fix-impl`), path-B intermediate (`path-b-rearch`),
  the s_gap experiment (`amputation-review`), the legacy edim==5 hybrid (git history).
- **Standing coefficient policy:** impose theory targets, estimate/calibrate dynamics, calibrate where
  unidentified. Branch-isolate, gate every edit, commit per verified step. Keep `main` production.

## 6. READY-TO-PASTE PROMPT
> Continue the AUSPAC non-monetary work. Read `NEXT_SESSION_sgap_and_mapping_audit.md` first, then memory
> `project_var_fix_implementation.md`. `main` PASSES the full non-monetary gate 10/10 — the "blow-up" was
> sectoral disaggregation/mapping errors (govt own-production, mining export/utilisation supply-constraints),
> not an intrinsic resonance. THIS SESSION: re-specify the s_gap exchange-rate equation (`au_pac.mod:2389`) —
> split the shared `alpha_s` into `alpha_s_uip` (UIP) and `alpha_s_pi` (inflation differential) so the genuine
> UIP/FX strength (realistic monetary→AUD ≈ −0.39%) can be restored WITHOUT flipping the commodity→AUD sign
> (a commodity boom must net-APPRECIATE the AUD); keep `beta_s_tot≈0.003`. Use the method in §2 (trace →
> diagnose the economic mis-mapping → fix → gate). Gate with `NONMON=1 ... check_bk_var` after every edit;
> must stay 10/10, BK-safe, monetary preserved, SS=0. Branch off main, commit per verified step, don't push.

# Actual vs. trend capital in potential output — the issue, the cross-model evidence, and the verdict

**Date:** 2026-06-25. **Question (from the user):** Should potential output read the ACTUAL
(endogenous, demand-driven) capital stock, or a TREND/equilibrium capital? Concern: "every other
model uses actual capital, not potential." Test case: "if the government did a permanent increase
in investment, shouldn't that raise the capital stock and potential output?"

**Verdict up front:** Keep ACTUAL capital in potential (AUSPAC's current `lambda_kcyc=1` / PEER-B-ARCH).
It is the universal convention among production-function semi-structural models (FR-BDF, ECB-BASE,
ECB-MC, peer AU models industry block), it is what AUSPAC was explicitly built on (PEER-B), it correctly
makes permanent investment raise potential, and the model is already long-run neutral. The
`lambda_kcyc=0` (trend-capital) alternative I prototyped would make AUSPAC a deliberate outlier and
is **not recommended**. The transitory potential "hump" after a monetary shock is the *genuine,
standard* capacity channel — not hysteresis (it reverts).

---

## 1. The two philosophies

**(A) Production-function potential with ACTUAL capital.** Potential output is a Cobb-Douglas/CES
production function `Y* = f(A*, K_actual, L_trend)` in which TFP and the labour bundle are replaced by
trends/equilibria (trend efficiency, trend hours, trend participation, NAIRU) but **capital is left at
its actual, endogenous, investment-accumulated level**. Consequences:
- A *permanent* investment increase → permanently higher K → permanently higher potential. ✓
- A *temporary* demand shock that lowers investment → temporarily lower K → a *transitory* dip in
  measured potential, which reverts as capital rebuilds (long-run neutral).

**(B) Trend/equilibrium-capital (or statistical-filter) potential.** Potential uses a smooth capital
(trend, equilibrium K*, or an HP filter of output), insulated from demand-driven cyclical capital.
- A permanent capital increase may or may not raise potential (depends on whether the "trend" captures
  it); a temporary demand shock gives no potential dip. Cleaner demand/supply dichotomy, but it breaks
  the direct "more capital = more capacity" link.

## 2. Cross-model evidence — what the references actually do

Verified against the PDFs in `references/` and the live PEER-B code `references/8.potentblock.txt`.

| Model | Capital in potential | Perm. ↑K → ↑potential? | Temp. K-dip → transitory potential dip? | Citation |
|---|---|---|---|---|
| **ECB-BASE / (RE)BASE** | **ACTUAL K** (Cobb-Douglas; `k_t` is the only un-starred term) | **YES — explicit** | YES (small for pure demand shocks) | eq.(41) p.30 `y*=a*+α·k+(1−α)(hpe*+lfpr*+wap*+log(1−u*))`; (RE)BASE p.26 *"Business investment directly improves the capital stock and therefore lifts potential GDP"* |
| **ECB-MC** (wp3119) | **ACTUAL K** (only employment de-trended) | YES | YES | eq.(33) p.42, `k_t` unstarred; *"aggregated capital stock and trend employment"* |
| **FR-BDF** (wp736) | **ACTUAL K — deliberately** | **YES — one-for-one** | YES, assumed minor | eq.(43) p.40 CES in actual `K_t`; **fn.32 p.40** *"We use the actual level of capital services because we assume that capital does not deviate much from its long run level"* |
| **PEER-B** | **ACTUAL K × trend utilisation** (equilibrium-K block commented out) | YES | YES (smoothing on utilisation, not the stock) | `8.potentblock.txt` L255-257 `kt_serv_*_trend=kt_*(-1)·sf·cu_*_star`; L287-293 gva_trend reads it; `kt_eq`/`gva_eq` commented out |
| **PEER-A** (industry CES) | **ACTUAL K(-1)** × trend capital-productivity | YES (industry level) | YES (industry); HP-filtered out of headline | `gagst=[…ckag·(kag(-1)·…)…]`; but headline `GDPAT="Potential GDP (HP Filter Based)"` |
| **RBA-DSGE, DSGE-AUS** | **No domestic potential object** (Rotemberg; marginal-cost Phillips) | n/a (K is a steady-state factor) | n/a (no flex-price comparator) | NKPC on `mc`, not a gap |

**Synthesis:** The prevailing practice among production-function semi-structural models is **ACTUAL
capital in potential — unanimously.** The genuine split is *production-function-potential models
(actual K) vs. DSGE marginal-cost models (no domestic potential object at all)* — NOT "actual K vs.
trend K." **Nobody** in this set puts a trend/equilibrium/HP capital inside the *structural*
production-function potential. Equilibrium K* exists in FR-BDF/ECB/PEER-B only as the *investment
target*, never as the capital argument of potential. The closest thing to a demand-insulated potential
is PEER-A's *headline* HP-filter `GDPAT` (a statistical, not structural, object).

**Correction to a prior belief:** AUSPAC's notes (and the 2026-06-09 hysteresis mandate `62e5262`)
characterized "ECB-BASE = exogenous supply, capital doesn't enter potential." **That is wrong.**
ECB-BASE's potential is a production function that reads actual capital; what is filtered/exogenous is
only the output-gap and NAIRU *series* in the WAPRO satellite, not capital's role in potential. The
labour-hysteresis removal that mandate performed (lambda_hyst=0, de-trending the labour input) was
nonetheless correct — every model de-trends labour. Only the *capital* characterization was mistaken.

## 3. Where AUSPAC sits — and the answer to the government-investment question

AUSPAC = **de-trended labour + ACTUAL capital** = exactly the FR-BDF / ECB-BASE / ECB-MC / PEER-B
convention. Potential reads actual capital in every sector: public `ln_K_g`, mining `ln_K_m`,
dwellings `ln_K_dw`, and non-mining `ln_K_nm`. The design comment cites the source directly
(au_pac.mod:2072): *"PEER-B file 8: gva_trend uses actual capital × trend utilisation."*

**Two distinct capital→potential channels (probe `probe_capital.m`, VAR, ×100):**

**(A) Government investment → public capital → non-market potential** (`kappa_qk_g`, au_pac.mod:2088).
The user's exact example. A govt-investment impulse raises public capital `ln_K_g` (+0.12 @Q40) and
non-market potential `ln_QN_nmk` (+0.015 @Q40). **This works, and is independent of `lambda_kcyc`**
(+0.015 under kc=1, +0.016 under kc=0 — a *separate* channel reading `ln_K_g`, not `ln_K_nm`). So
permanent investment → capital → potential is in the model and robust either way.

**(B) Business capital → non-mining potential** (`ln_K_nm` in the CES, au_pac.mod:2152). This is the
only channel `lambda_kcyc` gates. Under a monetary shock, business capital dips the same either way
(−0.13 @Q40), but non-mining potential `ln_QN_nm` falls −0.046 under kc=1 vs **0** under kc=0.

**Long-run behaviour:** business capital `ln_K_nm` is pinned to effective labour `ln_Leff_cyc` in the
long run (`ib_hat = ln_Leff_cyc − sigma_nm·rKB_hat`, au_pac.mod:1793; the user-cost leg reverts at
rho_uc_tr=0.95<1). So actual capital converges to the labour-implied equilibrium, and **kc=0 and kc=1
agree for all permanent shocks** (TFP→GDP = 1.0000 under both; `hyst_check.m` shows ln_QN→0 by Q1000
under both). They differ **only** in the transitory capacity dip.

## 4. The transitory "hump" is the standard feature, not hysteresis

The −0.05% (non-mining) / −0.26% (aggregate, forward regimes) potential dip after a 100bp tightening,
which prompted the original "hysteresis" concern, is the **genuine capacity channel that every
production-function model has**: less capital now ⇒ less productive capacity now, recovering as capital
rebuilds. It is:
- **Long-run neutral** — reverts to −0.000% by Q1000 (`hyst_check.m`); trend labour `ln_N_star` never
  moves (the labour-hysteresis channel `lambda_hyst=0` is dead). It is NOT permanent hysteresis.
- **Explicitly endorsed by the references** — FR-BDF fn.32 accepts it ("capital does not deviate much");
  ECB-(RE)BASE p.26 states it as a feature.
- **Modest per sector** — business capital dips only ~0.13% for 100bp (consistent with FR-BDF's "doesn't
  deviate much"); the potential contribution is α·ΔK ≈ 0.046%. The aggregate looked alarming only because
  it was read at a single horizon (Q81) before reversion.

## 5. Verdict and recommendation

1. **Keep ACTUAL capital in potential (`lambda_kcyc=1`).** It is the unanimous production-function
   convention, matches AUSPAC's PEER-B basis, correctly delivers permanent-investment→potential, and is
   long-run neutral. The user's instinct was right; my kc=0 proposal was misled by the (now-corrected)
   "ECB-BASE exogenous supply" belief.
2. **Do NOT adopt `lambda_kcyc=0`.** It would put AUSPAC alone among structural models in using a
   demand-insulated potential (only PEER-A's *statistical* HP-headline does that). **The `lambda_kcyc`
   switch prototyped during this investigation was REVERTED (2026-06-25, user decision) — the model
   keeps its correct actual-capital potential with no dead knob.** The kc=0 experiment was *technically*
   clean (non-mining hump eliminated, TFP→GDP still 1.0000, all 3-regime BK + identity gates pass) but
   *conceptually* an outlier, hence not adopted. Production was never changed (default had been kc=1).
3. **The original "hysteresis" concern is resolved:** the model is long-run neutral; the transitory
   capacity dip is the correct, standard feature, not a regression.
4. **If anything is worth a follow-up,** it is whether AUSPAC's business-capital is *too cyclically
   volatile* (making the dip larger than FR-BDF's "doesn't deviate much" presumes). That is an
   *investment-dynamics* question (the monetary→investment elasticity / PAC speed), entirely separate
   from the actual-vs-trend-capital definition — and the per-sector dips (~0.13%) look modest, so this
   is likely a non-issue.

### Sources
- `references/ecb-base.pdf` eq.41 p.30, p.33; `ecb-re-base.pdf` p.25-26 · `references/wp736.pdf`
  (=FR-BDF.pdf) eq.43 p.40, fn.32 p.40 · `references/ecb-mc.pdf` eq.33 p.42 · `references/peerb.pdf` +
  `references/8.potentblock.txt` L233-311 · `references/AUS-M_Short Overview.pdf` + equation listing ·
  `references/dsge-aus.pdf` eq.8 p.10, `references/rba-dsge.pdf` eq.A4/A9 p.47.
- AUSPAC: au_pac.mod:2152 (ln_QN_nm CES), 2088 (public capital→non-market potential), 1793 (ib_hat
  labour-pinned), 2072 (PEER-B citation). Kept diagnostics: `dynare/hyst_check.m` (VAR LR-neutrality),
  `dynare/hyst_check_fwd.m` (MCE/HYBRID LR-neutrality). The kc-switch probes (probe_kcyc.m,
  probe_capital.m) were removed when the switch was reverted; their numbers are recorded in §3 above.

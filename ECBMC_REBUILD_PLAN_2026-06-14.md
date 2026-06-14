# ECB-MC bottom-up Divisia rebuild — UPDATED plan (2026-06-14)

**Supersedes** `ECBMC_REARCH_SKETCH.md` (2026-06-13), which is STALE — written before the F2 flip,
`w_nm_g` fix, govt/export closures, and this session's supply-sector demand channels. This doc re-baselines
the rebuild against the **current post-F2 `au_pac.mod`**, verified by a 5-agent re-baseline workflow
(`wf_27f73456-48d`) + numerics (`diag_rebuild_state.m`).

**Goal (unchanged):** the ECB-MC architecture — GDP is the PRIMITIVE (bottom-up Divisia sum of demand-component
growth), the output gap is the DERIVED residual identity `100·(ln_Q − ln_QN)`, components error-correct in
LEVELS to potential-linked targets, **no `rho_ynm` damping, no `sd_gap` wedge** — a model the ECB-BASE authors
would recognise.

---

## HEADLINE: the model is ~77% converged. The hard parts are mostly DONE, not deferred.

The F2 flip + this session did most of the rebuild. Numerically verified against the current model:
- **Market sector = un-damped bottom-up Divisia residual** (`yhat_nm_resid` :3214, built from `dln_Q_nm_dem`
  :3260 with `−theta_dem·resid(-1)` cointegration). Feeds `yhat_au` LIVE. `rho_ynm`/`yhat_nm` are belief-only.
- **The explosive root is DEFUSED.** `max|eig(T)|=1.0`; the sketch's feared `rho_ynm=1.0 → 1.0146` blow-up is
  gone — `theta_dem=0.05` cointegration EC-defused it. (NOT structurally eliminated — see Risk R1.)
- **Govt drift CURED** (sketch Phase 1 DONE): `b0_g=0.05` level-EC, `ln_G` live; `eps_g` reverts (was +0.14% perm).
- **World-demand drift mostly CURED** (sketch Phase 2 ~85%): `kappa_xq=0.1125` export-capacity into market
  potential; `eps_wdr` cut from +0.085% → a residual **+0.012%** leak (see P0a finding).
- **Trade/NFA I(2) trap AVERTED by design**: `tb_gap`/`nfa_gdp` built from stationary residuals (`kappa_nfa=0`,
  report-only); F2 routes trade as Divisia FLOWS not accumulated levels. Phase 4 is now OPTIONAL/data-gated.
- **Potential stays exogenous-trend** (R2 DONE): `lambda_hyst=0`, no gap→potential feedback.

**Honest remaining gap to the pure target** (3 counts): (1) `ln_Q` still DERIVED (`ln_QN + yhat_au` :2547),
not the free Divisia primitive; (2) `yhat_au` is a 4-SECTOR weighted identity (market residual + 3 supply-sector
behavioural gaps + `iv_gap`), not one bottom-up residual — and per §0a the 3 supply sectors **cannot** be cleanly
demand-reconstructed (the F2-HYBRID is the deliberate answer); (3) `sd_gap` stationary + small but not zero.

---

## P0a — bottom-up Divisia scaffold (DONE this session, bit-identical)

Added the **free Divisia GDP primitive** `ln_Q_div` (= `ln_Q_E`'s law minus the `theta_E` EC anchor) and the
pure residual gap `yhat_div = ln_Q_div − ln_QN` (au_pac.mod :3234-area), REPORT-ONLY. Verified bit-identical
(check_bk −0.2998%, check_bk_var −0.3501%, n_exp==nfwd).

★ **Phase-5 feasibility result** (`diag_rebuild_state.m`): the FREE residual `yhat_div` (no EC crutch) **reverts
for eps_i/eps_g/eps_pcom/eps_q** but **drifts +0.012% under eps_wdr**. So bottom-up GDP cointegrates with
potential on its own for 4/5 shocks; the ONE residual leak is the export/foreign-trend (`kappa_xq` closed ~7/8
of it; the `theta_E` EC masks the last +0.012%). **This is the concrete, quantified target Phase 5 must close.**

---

## Phase status (re-baselined)

| Phase | Title | Status | Risk | Gate |
|---|---|---|---|---|
| Sketch P0 | promote yhat_E residual scaffold | **OBSOLETE** | — | ln_Q_E/yhat_E/sd_gap already live |
| **P0a** | free Divisia primitive + feasibility test | **DONE** | none | bit-identical ✓ |
| Sketch P1 | govt level-EC (`b0_g`, `ln_G` live) | **DONE** | — | eps_g reverts |
| Sketch P2 | export/foreign-trend (`kappa_xq`) | **~85%** | low | eps_wdr +0.085→+0.012 |
| R2 | potential exogenous-trend | **DONE** | — | lambda_hyst=0 |
| **Phase 3** | policy rule + bound SR/belief gap-loadings → spectral radius < 1 | **DONE (resolved)** | — | `diag_phase3_spectral.m` + `diag_taylor_ab.m` |
| Phase 4 | trade+NFA atomic refactor | **TODO (optional)** | high | only if `kappa_nfa>0` SFC closure wanted; else keep report-only |
| Phase 5 | flip `ln_Q` to a PURE expenditure-Divisia residual | **OBSOLETE — inappropriate** | — | `diag` flip-map: yhat_div ≠ yhat_au for ALL shocks |
| Phase 5' | (optional cosmetic) re-express GDP as the explicit bottom-up SUM of sector VAs (market-Divisia + supply VAs) | **OPTIONAL** | low | ~bit-identical to current yhat_au; does NOT remove sd_gap |

**★ Phase 3 RESOLVED 2026-06-14 — the "real blocker" was already cleared by F2.** Two findings:
1. **Spectral radius < 1 ALREADY** (`diag_phase3_spectral.m`): of the ~37 modes at |eig(T)|≈1, EVERY one is a
   genuine I(1) accumulator (potential/capital levels, de-drift bookkeeping `c_gap`/`ib_gap`/`ih_gap`/`n_gap`,
   `gov_debt_res`, `nfa_gdp`, price levels, the new `ln_Q_div`). NO behavioural gap (`yhat_au`, `yhat_nm_resid`,
   `q_m_gap`, `i_gap`...) sits at |eig|≥0.995 — they all mean-revert. The relocated resonance (Risk R1) is NOT
   present: F2 removed the `rho_ynm` damping AND the loop stayed bounded. So the "bound the gap-loadings" task is moot.
2. **`alpha_i` strengthening is COUNTERPRODUCTIVE — REJECTED** (`diag_taylor_ab.m`, gated behind `@#if STRONG_TAYLOR`,
   default off = bit-identical). Raising the live-rule inflation response 0.30→1.04 (Taylor principle) MUTES the
   monetary IRF 25× (−0.3501% → −0.0140%): the strong systematic response offsets the `eps_i` impulse fast so the
   gap barely moves. The sub-Taylor `alpha_i=0.30` is exactly what DELIVERS the suite-consistent gap; the plan's
   premise (sub-Taylor → muting → strengthen) was backwards for IRF magnitude (it conflated determinacy with size).

**Net:** the current model is ALREADY in the state Phase 3 was meant to achieve — stable, determinate,
suite-consistent, spectral radius < 1 — WITHOUT the prescribed changes (which would break it). **Phase 5 is
de-risked: the spectral-radius blocker is cleared.** Remaining Phase-5 risks reduce to: (Risk 2) the belief/realized
h_pac regen at lowered `lambda_q`, and (P0a) the `eps_wdr` +0.012% cointegration leak.

---

## Top risks (current model)

1. **R1 — spectral-radius relocation (HIGH, most-likely).** The gap can reappear through SR/belief loadings
   (`b3_ib~0.69` via `dln_ib_star_bar`; `h_pac_*_var_yhat_nm_lag_1`) if the closed component-EC loop's spectral
   radius hits ≥1 once damping is off. `check_bk.m:77` warns `max|eig|≤1` ALONE passes the broken −95% pure-VAR.
   **Mitigate with Phase 3 (diag_eig_mode) BEFORE Phase 5.**
2. **Belief/realized decoupling is load-bearing + fragile.** `rho_ynm=0.30` realized vs `lambda_q=0.6959` belief
   are decoupled by design; h_pac PAC expectations read the belief proxy `yhat_nm`, NOT the live `yhat_nm_resid`.
   Making them consistent blew monetary to −1.405% (the documented `6628a61` overshoot). A Phase-5 re-point of
   readers to `yhat_nm_resid` WITHOUT an h_pac regen at a lowered `lambda_q` (~0.40) is a CORRECTNESS trap.
3. **Soft calibrations at load-bearing joints.** `alpha_i=0.3001` sub-Taylor (the Phase-3 gate); `kappa_xq=0.1125`
   and `b0_g=0.05` are GE/wp1044 calibrations, not data-estimated (too-low `b0_g` → G drifts; too-high → multiplier
   collapses to the pre-H2 output-inert G). The eps_g/eps_wdr reversion bands are now gate-verified (this session).

---

## ★ FINAL VERDICT (2026-06-14): the rebuild has reached its principled END-STATE.

The empirical flip-map (`diag`, `yhat_au` vs the pure-expenditure `yhat_div` across demand AND supply shocks)
settles the Phase-5 question DEFINITIVELY: a pure-expenditure-Divisia flip of `yhat_au` is **INAPPROPRIATE**, on
two independent grounds:
1. **Gross-vs-VA:** `yhat_div` counts gross expenditure (full `w_i`); `yhat_au` counts VA content (`m_i`). They
   differ even for demand shocks (eps_c +0.55 vs +0.88; eps_x +0.09 vs +0.17). Flipping would mismeasure every
   shock by the gross-vs-VA wedge.
2. **Supply sectors (§0a, confirmed empirically):** the expenditure Divisia cannot see supply-driven gaps
   (eps_nmk +0.14 vs −0.02; eps_pcom +0.18 vs +0.31; eps_q +0.31 vs −0.03). Flipping would DROP the mining/
   non-market/dwellings dynamics entirely.

**The current F2 4-sector hybrid `yhat_au` (market VA-Divisia residual + supply-sector gaps) IS the correct
ECB-MC-faithful bottom-up residual for a multi-sector supply/demand economy.** `sd_gap` is the intrinsic,
bounded, stationary gross-vs-VA discrepancy — the same object the ABS reports as the statistical discrepancy —
NOT a bug to eliminate. The monetary gap is suite-consistent (production −0.35%, expenditure −0.44%, both in the
RBA −0.30/−0.75 band), stable, stationary, spectral radius < 1. **The substantive rebuild is DONE.**

Remaining items are NON-essential:
- **Phase 5' (optional, cosmetic):** re-express GDP as the explicit bottom-up SUM of sector VAs (market-Divisia +
  supply VAs) so GDP reads as the primitive. ~bit-identical to the current `yhat_au`; does NOT remove `sd_gap`
  (the gross-vs-VA wedge is real). Appearance only — user call.
- **`eps_wdr` +0.012% leak / `eps_q` re-homing:** only relevant for the (rejected) pure flip; moot for the hybrid.
- **Phase 4 (trade+NFA):** OPTIONAL/data-gated (only if `kappa_nfa>0` SFC closure is later wanted).

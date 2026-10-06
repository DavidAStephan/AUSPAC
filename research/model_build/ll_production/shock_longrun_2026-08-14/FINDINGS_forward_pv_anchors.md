# The REGIME=1/2 permanent-shock long-run failures — diagnosis and fix (forward-PV cycle anchors)

<!-- model-sha1: f46af8e25a466638bfbd1143f9436061f55cff5a | repo-head: c5dab9c | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->
<!-- NOTE: this sha1 is the POST-fix au_pac.mod; the REGIME=0 COMPILED model is bit-identical to the
     pre-fix build (A4 below) — the hash moved because the .mod gained PVMODE-guarded blocks. -->

## What was broken

`research/blocks/industry/mining_pac_2026-08-14/STANDARD_SHOCKS.txt` (2026-08-14 11:10 vintage) showed, for the two
permanent shocks, extended here to Q1200 (`longrun_diag_run.m`; all values settled, drift ≈ 0):

| shock | REGIME=0 | REGIME=1 pre-fix | REGIME=2 pre-fix | theory |
|---|---|---|---|---|
| `eps_pop_bar` +1% → GDP @Q1199 | **+1.001%** | **+1.546%** | +1.192% | +1.00% |
| `eps_tot_perm` +10% → GDP @Q1199 | **+0.751%** | **−0.031%** | +0.538% | regime-invariant |
| `eps_pop_bar` → `ln_rw_level` @Q1199 | −0.000 | **−1.894** | −0.000 | 0 |
| `eps_tot_perm` → `ln_C` @Q1199 | +0.001 | **−0.318** (perm ToT gain → C permanently LOWER) | −0.001 | — |

REGIME=1 broke long-run homogeneity on the population shock by +55%, and the three regimes disagreed
on the *destination* of a permanent shock (not the transition — the destination). Register P6 gap:
no gate exercises commodity (or population) shocks in REGIME=1/2, so nothing saw it.

## Root cause — parked residual gaps, priced only by the forward regimes

1. **All three regimes leave small permanent residual gaps after a permanent shock.** The labour
   block has no long-run closure (`a_n_u = 0`, annotated "tautological w/ u_gap=-ln_n"; the NAIRU
   leg was removed from the wage PC; `lambda_hyst=0` is a closed ruling), so the fixed point of
   `u_gap` after a permanent shock is **path-dependent**: it parks at +0.04pp (pop) / −0.05pp
   (commodity), and the Taylor rule then parks `i_gap` at ∓2.6–3.5bp — *in every regime, including
   production*. R0's headline +1.001 is itself potential +1.039 netted against a parked output gap
   of −0.038.
2. **The belief-VAR PV literals price only the cycle.** Every `b_*` state is a stationary gap, so a
   parked (permanent) component contributes exactly zero to `pv_i`, `pv_u_gap`, `pv_i_uip`,
   `pv_r_lh_gap` in REGIME=0. The parked residuals are economically inert there.
3. **The naive forward recursions priced cycle PLUS parked component.** `pv_i = (1−κ)i_au + κ·pv_i(+1)`
   converges to the parked `i_gap`; `pv_u_gap` to the parked `u_gap`. Two amplifiers then scale bp
   into percent:
   - **wage block:** fixed point requires `kappa_w·pv_u_gap + lambda_rw_lvl·ln_rw_level ≈ 0`, and
     `kappa_w/lambda_rw_lvl = 417.24/0.055 ≈ 7.6e3` — a parked 2.5bp `u_gap` forced the real-wage
     LEVEL to −1.9% forever (REGIME=1 only; REGIME=2 keeps the belief `pv_u_gap`).
   - **rate/capital chain:** parked `i_gap` → `pv_i` → `i_10y` (plus the `chi_i10y_*` premium legs
     reading the parked gap) → WACC → `uc_k_gap` → `rKB_hat` → `ib_hat` → capital → the capacity
     ratchets integrate it into potential permanently (REGIME=1 and 2).

   Measured decomposition at Q1199 (pop, pre-fix): `uc_k_gap` R0 −0.004 / R2 −0.028 / R1 −0.088;
   `ln_K_nm` R0 +1.14% / R2 +1.95% / R1 +3.93%.

## The fix (this change)

**Cycle-anchor the four forward PVs so they price the same object their belief-VAR twins price.**
In the `PVMODE_*==1` branches only, each PV prices its argument relative to a slow AR anchor of the
realized value (`rho_pv_anchor = 0.995`, half-life ≈ 138q — calibrated, disclosed: ≫ the cycle, so
cyclical pricing is intact; < 1, so parked components are fully extracted at any fixed point):

- `pv_i` prices `i_au − pv_anchor_i`, `pv_anchor_i` ← AR(0.995) on `i_gap` (fixed point: `pv_i = ibar`,
  matching the belief branch's 1:1 `ibar` pass-through);
- `pv_i_uip` prices the UIP differential minus `pv_anchor_uip`;
- `pv_r_lh_gap` prices the real lending-rate gap minus `pv_anchor_rlh`;
- `pv_u_gap` prices `u_gap − pv_anchor_ugap`.

Four new endo (REGIME=1: 416→420; REGIME=2: 430→433 — `pv_anchor_ugap` is PVMODE_ugap-gated and
REGIME=2 keeps the belief branch) + one parameter (`rho_pv_anchor`), all inside `@#if PVMODE_*==1`
guards, with SS-exact zeros added to `steady_state_model`. **The REGIME=0 build is untouched:
430/92/734 and bit-identical paths (A4).**

This is doctrine-aligned, not a fudge: the insulated-belief-VAR ruling is "beliefs are the cycle;
the EC pins the level". The forward regimes were violating that by pricing the parked component —
an object that is itself a path-dependent artifact of the open labour block, not a model-consistent
equilibrium value the agent should trade on.

## Acceptance (`acceptance_check.py`, all PASS)

| test | pre-fix | post-fix |
|---|---|---|
| A1 pop → GDP @Q1199, R0 / R1 / R2 | +1.001 / **+1.546** / +1.192 | +1.001 / **+0.964** / **+1.001** |
| A2 ToT → GDP @Q1199, R1−R0 / R2−R0 | **−0.78** / −0.21 | **+0.013** / **+0.0001** |
| A3 R1 `ln_rw_level` @Q1199 (pop / ToT) | −1.894 / +2.758 | +0.025 / −0.051 |
| A4 R0 paths vs pre-fix | — | max abs diff **0.000e+00** (bit-identical) |

REGIME=2 now matches REGIME=0 to 4–5 decimals on every real state checked (`u_gap`, `i_gap`,
`uc_k_gap`, `ln_K_nm`, `ln_C`); the R2 `nfa_gdp` wedge (+0.32) collapsed to −0.0001. R1 sits within
0.04 (pop) / 0.013 (ToT) of R0 — residual = genuine MCE-transition differences parking the open
integrators slightly differently, no longer amplified. R1's permanent-ToT consumption is +0.001
(was −0.318): a permanent ToT gain no longer makes households permanently poorer in MCE.

## What this deliberately does NOT fix (left for adjudication)

The parked residual gaps themselves (±2–5bp `u_gap`, ∓3bp `i_gap`, −0.04% output gap, in ALL
regimes) are untouched — they are the accepted price of the current labour-block design. The
theory-clean alternative — an integral closure forcing `u_gap → 0` at any fixed point (e.g. a
cumulated-u_gap leg in `n_hat`) — would make all three regimes hit theory long-runs *exactly*, but
it re-litigates adjacent closed ground (`lambda_hyst=0`, `lambda_rw_lvl=0.055`), changes the
production regime, and churns every pin for a ≤4bp effect. Recorded here so the option is not lost.

Known side-effects to keep in mind (both are the price of the SLOW anchor, disclosed not hidden):
1. `pv_anchor_uip` partially absorbs *very persistent transitory* differentials — under
   `eps_ibar_us` (λ=0.985, half-life 46q) the R1/R2 FX response is somewhat damped relative to the
   pre-fix build (measured in the regenerated STANDARD_SHOCKS.txt). At `rho_pv_anchor = 0.995` the
   ≤40q cyclical pricing is essentially intact (monetary-shock gate troughs moved <0.011,
   §11.1 ordering preserved).
2. **The anchor corrects the DESTINATION, not the medium-run transition.** Post-fix REGIME=1 GDP
   under `eps_pop_bar` still humps to +1.26 @Q120 / +1.37 @Q200 before converging to +0.96 by
   Q1199 (the parked pricing is extracted at the anchor's ~138q half-life); under `eps_tot_perm`
   it dips to +0.14 @Q300 before recovering to +0.77. REGIME=2 is much cleaner (pop hump ≤ +1.09).
   A faster anchor would shrink the hump at the cost of cyclical pricing — `rho_pv_anchor`
   sensitivity is an open question, recorded in the register entry.

## Evidence files

- `longrun_diag_run.m` — all-endo Q1200 IRFs per regime, permanent shocks, normalised at Q1199
- `longrun_regime{0,1,2}.mat` (post-fix), `longrun_regime0_prefix.mat` (pre-fix R0 baseline)
- `attribute_excess.py` — the cross-regime divergence attribution that located the parked states
- `acceptance_check.py` — A1–A4 above
- `diag_run.log` (pre-fix), `diag_run_postfix.log` (post-fix)

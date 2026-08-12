# Beveridge Curve / Search-and-Matching Labour Block — Design Note

**Date:** 2026-07-07 (variant 2 added 2026-07-08)
**Branch:** `feat/beveridge-curve` (NOT merged — for review)
**Status:** Implemented, gated OFF by default, BK-verified in all three regimes.
**Two variants now exist** — see §6 for the PEER-A buffer-stock variant (`BEVERIDGE=2`), which is the
recommended one. §1–§5 below describe the original DMP variant (`BEVERIDGE=1`).
**Motivation:** The author of PEER-A advised that AUSPAC should carry an *unmet labour demand*
(Beveridge) channel to (1) improve labour-market adjustment dynamics and (2) prevent the measured
unemployment rate from going negative in large simulations. AUSPAC previously had **no** vacancies /
matching / Beveridge structure — unemployment was a pure linear accounting identity
`u_gap = -ln_n_level + phi_lfp*lfp_gap` with no floor.

---

## 1. What was added

A DMP/Pissarides search-and-matching layer, styled on PEER-A's `C10` vacancy equation, bolted onto the
all-gaps core. Everything is behind a new preprocessor gate:

```
@#ifndef BEVERIDGE
@#define BEVERIDGE = 0   // 0 = OFF (DEFAULT, bit-identical) ; 1 = ON
@#endif
```

**When `BEVERIDGE=0` (default): the model is byte-for-byte the production model.** No new variables,
equations, shocks or parameters enter any regime. Verified: HYBRID gate max|eig| and the full monetary
IRF are identical to the pre-change model.

### New endogenous variables (all mean-zero gaps, SS=0 except the level reporter)
| var | meaning |
|---|---|
| `v_gap` | log-deviation of **vacancies** = firms' unmet labour demand |
| `theta_gap` | labour-market **tightness** gap = ln(V/U) = `v_gap - u_hat_bev` |
| `f_gap` | **job-finding rate** gap from the matching function |
| `u_hat_bev` | log-deviation of the **unemployed count** = `u_gap / u_ss` |
| `u_meas_bev` | report-only **convex** measured-u LEVEL (pp), floored at 0 (SS = `u_star_ss`) |

### New parameters (calibrated; DMP consensus + PEER-A C10)
| param | value | role |
|---|---|---|
| `xi_match` | 0.50 | matching-fn elasticity on unemployment (Petrongolo–Pissarides) |
| `rho_v` | 0.85 | vacancy-gap persistence (backward AR → stationary → BK-safe) |
| `a_v_y` | 0.60 | output(labour-demand) gap → vacancy posting |
| `a_v_w` | 0.30 | real-wage drag on vacancy posting |
| `sep_ss` | 0.09 | steady-state quarterly separation rate (flow-balance anchor) |
| `kappa_theta` | **0.00** | **ACTIVATION KNOB #1**: tightness → wage curve |
| `b_f_n` | **0.00** | **ACTIVATION KNOB #2**: job-finding → employment-ECM speed |

### New shock
`eps_v` (vacancy-posting innovation), `stderr 0.02` (placeholder — not estimated).

### Equations (see `@#if BEVERIDGE == 1` block after `u_meas_rep` in `au_pac.mod`)
```
u_hat_bev  = u_gap / (u_star_ss/100);                          // rate-gap -> log-unemployment
v_gap      = rho_v*v_gap(-1) + a_v_y*yhat_nm(-1)
                            - a_v_w*rw_gap(-1) + eps_v;         // job creation / unmet demand
theta_gap  = v_gap - u_hat_bev;                                // tightness V/U
f_gap      = (1 - xi_match)*theta_gap;                         // Cobb-Douglas matching
u_meas_bev = nairu_rep * exp(100*u_gap / nairu_rep);           // convex u level, floored at 0
```
Beveridge curve = the endogenous downward-sloping locus of `(u_hat_bev, v_gap)`: a demand expansion
raises `v_gap` and lowers `u_hat_bev` → tightness up, unemployment down, moving along the curve.

### Two feedback legs (gated, OFF by default via the knobs)
- **Wage curve** (`pi_w`): `+ kappa_theta * theta_gap` — unmet labour demand raises wages *beyond* the
  pure `u_gap` slack (the standard DMP tightness→wage channel).
- **Employment ECM** (`diff(ln_n_level_nm)`): `+ b_f_n * f_gap(-1)` — the job-finding rate speeds
  hiring/adjustment (matching governs the labour-market adjustment rate). `f_gap` is **lagged** so no
  contemporaneous algebraic loop is created.

With both knobs at 0, the block is **purely recursive/diagnostic** — it computes vacancies, tightness,
matching and the convex u level as read-offs but feeds nothing back, so the estimated model's IRFs are
unchanged. Dial the knobs up to activate the two channels.

---

## 2. On "stop unemployment going negative"

The hard floor lives in `u_meas_bev = nairu_rep * exp(100*u_gap/nairu_rep)`, which is convex, equals
`NAIRU + gap` to first order near steady state, and asymptotes to **0 as the gap → −∞** — it can never
print negative. **Caveat, stated plainly:** production runs solve at `order=1` (linear perturbation),
where this expression *linearises* and the floor does **not** bind. The floor is a faithful nonlinear
reporting object that only bites under `order>=2` / `occbin` simulation. If a genuinely binding linear
floor is wanted, that requires an occbin/piecewise or 2nd-order solve — flagged as a follow-up, not done
here. The linear Beveridge channel (points via `kappa_theta`/`b_f_n`) is what delivers the *adjustment*
improvement (point 1); the convex reporter is the *non-negativity* guard (point 2) for nonlinear sims.

---

## 3. Verification (all runs on this branch)

| Config | Gate | Result |
|---|---|---|
| `REGIME=2, BEVERIDGE=0` (default) | check_bk (HYBRID) | **PASS**, max|eig|=1.087547, monetary IRF identical to production |
| `REGIME=2, BEVERIDGE=1`, knobs=0 | check_bk | **PASS**, max|eig|=1.087547, IRF **bit-identical** (recursive) |
| `REGIME=2, BEVERIDGE=1`, `kappa_theta=2, b_f_n=0.05` | check_bk | **PASS**, max|eig|=1.087621; yhat trough −0.398% (vs −0.387%), pi_w peak −0.075% (vs −0.107%) |
| `REGIME=0, BEVERIDGE=1`, knobs=0 | check_bk_var | **PASS**, full non-monetary battery reverts |
| `REGIME=1, BEVERIDGE=1`, knobs=0 | check_bk | **PASS**, max|eig|=2.0577 |

Activating the feedback (row 3) is stable and moves IRFs sensibly: the matching/hiring channel deepens
the monetary output trough slightly and the tightness leg reshapes the wage response.

---

## 4. Open items / choices for review

1. **Activation defaults.** Knobs ship at 0 (block present + observable, feedback dialable) so nothing in
   the estimated model moves until you choose values. If you want the channels live by default, set
   `kappa_theta` / `b_f_n` (tested-stable at 2 / 0.05) and re-run the gates.
2. **Estimation.** `xi_match, rho_v, a_v_y, a_v_w, sep_ss, eps_v(stderr)` are calibrated placeholders. AU
   vacancy data (ABS 6354.0 Job Vacancies) would let us estimate the vacancy equation and the matching
   elasticity, and pin the Beveridge slope against the observed U–V scatter.
3. **Belief-VAR seam.** The two feedback legs touch belief-minted equations (`pi_w`, `ln_n_level_nm`).
   With knobs=0 there is no seam (terms are exactly 0). If activated, `v_gap`/`theta_gap`/`f_gap` are NOT
   in the belief companion, so under REGIME=0 the PV forecasts won't "see" them — same documented seam
   class as `a_n_rw`/`ln_rw_level`. Regenerating the companion to include tightness is a follow-up if the
   channels go live in production.
4. **Non-negativity floor.** Binds only at order≥2 / occbin (see §2). Decide whether a hard linear floor
   is needed or whether the nonlinear reporter suffices.

## 5. How to toggle
```
# production (unchanged):
matlab ... -batch "check_bk"
# with the Beveridge block:
DYN_FLAGS="-DREGIME=2 -DBEVERIDGE=1" matlab -sd dynare -batch "check_bk"
DYN_FLAGS="-DREGIME=0 -DBEVERIDGE=1" matlab -sd dynare -batch "check_bk_var"
```

---

## 6. Variant 2 — PEER-A buffer-stock (`BEVERIDGE=2`) — ADDED 2026-07-08, RECOMMENDED

Motivation: the IRFs of variant 1 (§Part-1 of the review) exposed two problems — the free-floating
vacancy equation gave a **counter-cyclical vacancy sign** (vacancies *rose* after a monetary
contraction, because the weak output-gap term let the DMP real-wage term dominate), and the activated
feedback **rang** (underdamped ~10q cycle). Investigation of PEER-A showed its vacancies are structured
completely differently: PEER-A has an **equilibrium vacancy rate v\*** (a logistic trend consistent with
`u=u*`) and defines **labour demand = employment + net vacancies** (`NEBD = NEBT + (nv − rvast·nlf/100)`),
so near full employment excess demand shows up as vacancies rather than jobs — a *buffer* that damps
employment/unemployment volatility. There is no explicit matching function; job-finding is implicit
(LTU exit rates). Variant 2 ports that structure.

### Equations (gated `@#if BEVERIDGE == 2`)
```
vstar_gap = -bev_slope * u_star_gap;                       // equilibrium vacancy rate v* (moves with NAIRU)
v_gap     = vstar_gap + kappa_buf*(n_hat - ln_n_level) + eps_v;   // vacancies = UNMET DEMAND = desired - filled
theta_gap = v_gap - u_hat_bev;                             // tightness (shared)
f_gap     = (1 - xi_match)*theta_gap;                      // worker job-finding rate (shared)
q_gap     = -xi_match*theta_gap;                           // firm vacancy-FILLING rate (falls with tightness)
// employment ECM gains:  + b_fill_n * q_gap(-1)           // filling friction buffers hiring
```
The key line is `v_gap = kappa_buf*(n_hat − ln_n_level)`: vacancies are the shortfall of filled
employment (`ln_n_level`) below notional labour demand (`n_hat`, the employment-ECM target). A monetary
contraction lowers desired employment `n_hat` → the gap goes negative → **vacancies fall** (right sign).
`n_hat`/`ln_n_level` are lag-determined, so the block stays recursive/BK-safe. The buffer works through
`q_gap`: in a boom the market tightens, `q_gap<0` (hard to fill), so `+b_fill_n·q_gap(-1)` slows hiring
and holds the excess as vacancies → employment and unemployment move less → unemployment can't overshoot
toward 0 (**point 2, delivered at order 1 — no occbin needed**). Linear ⇒ it damps busts symmetrically too.

### New parameters
| param | value | role |
|---|---|---|
| `bev_slope` | 5.0 | Beveridge slope: `vstar_gap = −bev_slope·u_star_gap` (only bites under NAIRU shocks) |
| `kappa_buf` | 1.0 | how much unmet demand becomes vacancies (structural, not a feedback knob) |
| `b_fill_n` | **0.00** | ACTIVATION KNOB: filling friction → employment-ECM speed (buffer). 0 ⇒ ECM bit-identical |

Shared with variant 1: `xi_match` (0.5), `kappa_theta` (0.0, tightness→wage), `eps_v`, and the
`u_hat_bev`/`theta_gap`/`f_gap`/`u_meas_bev` objects.

### Verification (+100bp eps_i, REGIME=2)
| variable | OFF | v2 knobs=0 | v2 buffer-live (`b_fill_n=0.10`) |
|---|---:|---:|---:|
| yhat_au (output gap) | −0.0155 | −0.0155 | −0.0159 |
| pi_w (wage %/q) | −0.4282 | −0.4282 | −0.4282 |
| **u_meas_rep (unemp gap, pp)** | **0.3925** | 0.3925 | **0.1826** |
| **ln_n_level (employ gap)** | **−0.0053** | −0.0053 | **−0.0024** |
| theta_gap (tightness) | — | −0.1011 | −0.0489 |

- `check_bk` **PASS** at `BEVERIDGE=2` (REGIME=2); monetary IRF **bit-identical** to production when
  `b_fill_n=0` (recursive). Variants 0 and 1 still PASS after the refactor.
- **Buffer works**: activating `b_fill_n=0.10` **halves** the unemployment response (0.39→0.18 pp) and the
  employment fall (−0.0053→−0.0024), *smoothly* — no ringing (contrast variant 1). Figure
  `dynare/irf_bev2_test.png`.
- **Sign fixed**: tightness `theta_gap` is correctly negative (slack) in the downturn; with the buffer
  live, vacancies `v_gap` fall in the downturn (right cyclical sign).

### Trade-offs / open items (variant 2)
1. `v_gap` is small in magnitude because AUSPAC's employment ECM is fast (`b0_n=0.50`), so the
   desired-minus-filled gap closes quickly. Tightness is therefore driven mostly by unemployment, not
   vacancies. Raising `kappa_buf` or slowing the ECM would give vacancies more weight — calibration.
2. `bev_slope` only bites under NAIRU shocks (u_star_gap≠0); untested against data. ABS 6354 vacancy data
   would let us estimate `bev_slope`, `kappa_buf`, `b_fill_n` and the `v*` trend.
3. Verdict: **variant 2 is the better model** — right sign, structural unemployment buffering at order 1,
   well-behaved dynamics, and faithful to PEER-A. Variant 1 (DMP) is retained for comparison. Recommend
   variant 2 as the basis if this goes forward.

### Toggle
```
DYN_FLAGS="-DREGIME=2 -DBEVERIDGE=2" matlab -sd dynare -batch "check_bk"   # PEER-A buffer
```

---

## 7. Estimation against ABS data — 2026-07-08 (`data/pac_blocks/estimate_beveridge.m`)

Data: ABS 6354.0 job vacancies (count, SA) obtained via OECD/FRED `LMJVTTUVAUQ647S` (the ABS SDMX API
was unreachable from the build env — see `data/abs_rba/abs_6354_job_vacancies_README.md`) + ABS 6202
unemployment/employment from `extended_dataset.csv`. Quarterly 1993Q1–2023Q4; ABS vacancy survey
**suspended 2008Q3–2009Q3** (dropped); COVID dummies 2020Q2/Q3 + an ex-2020/21 robustness sample.
HP(1600) trends (project convention).

| param | old | **estimated** | detail |
|---|---:|---:|---|
| `bev_slope` | 5.00 | **0.188** | `d ln(vr_trend)/d(u_trend) = −0.188` (se 0.009, R²=0.79; full-sample −0.194, t=−18.4) |
| `kappa_buf` | 1.00 | **4.13** | cyclical ln-vacancy gap on the employment gap (t=3.3; ex-COVID 6.44) |
| `rho_v` (v1) | 0.85 | **0.674** | AR(1) of the HP-vacancy gap (t=10.2) |
| `eps_v` std | 0.02 | **0.089** | vacancy-gap innovation (log) |
| `xi_match` | 0.50 | 0.50 (calibrated) | needs hires-flow data to estimate |
| `b_fill_n` | 0.00 | **0.00 (calibrated)** | see below |

Notes / honest caveats:
- **`bev_slope` was hugely miscalibrated** (5.0 → 0.188). The placeholder implied a 1pp NAIRU rise cuts
  equilibrium vacancies ~500%; the data says ~19%. Well-identified.
- **`kappa_buf`**: vacancies are ~4× as cyclically volatile (in log) as the employment gap. The RHS uses
  the raw employment gap as a proxy for the model's ECM gap `(n_hat−ln_n_level)`; if that ECM gap is
  smaller (fast ECM, `b0_n=0.5`), `kappa_buf` should scale up to reproduce the observed vacancy-gap std
  (0.126) — a calibration refinement.
- **`b_fill_n` is NOT identified by reduced-form data.** Regressing `dlnE` on `q_gap(-1)` gives −1.51
  (t=−3.3), but that is the *wrong sign for a buffer* and reflects **procyclicality** (easy filling / low
  tightness coincides with downturns where employment is falling), not the structural filling friction.
  Clean identification needs matching-flow (hires/vacancy) data we don't have. So `b_fill_n` stays a
  **calibrated knob** (default 0); to activate the buffer set a small POSITIVE value (`0.10` halves the
  +100bp monetary unemployment response, smoothly — §6). **Do not plug in the −1.51 reduced-form value**
  (it would flip the buffer into an amplifier).

Verified: `check_bk` PASS for `BEVERIDGE=1` and `=2` with the estimated params (REGIME=2); still recursive
/ bit-identical core at knobs=0. Results: `data/pac_blocks/results_beveridge.{mat,txt}`. Re-run:
`matlab -batch estimate_beveridge` (from `data/pac_blocks/`).

---

## 8. OccBin unemployment-floor prototype — 2026-07-08 (`dynare/prototype_bev_occbin.m`)

Prototypes the state-dependence (response depends on distance from u*) that the order-1 solve cannot
show, via an **occasionally-binding unemployment floor** — the mirror image of the ELB. Constraint:
`u >= u_floor` (2% here), which binds in **booms** (the ELB binds in busts). Method mirrors the ELB QP in
`forecast_optcontrol.m`: take the linear BEVERIDGE=2 (REGIME=0) IRFs, and impose the floor with a
buffer **wedge** = a negative employment shock `eps_n_nm` (holds employment down → u up → excess demand
piles into vacancies **automatically** via the buffer identity `v_gap = kappa_buf*(n_hat−ln_n_level)`).
Solved with a toolbox-free Guerrieri–Iacoviello guess-and-verify on the causal (lower-triangular Toeplitz)
wedge multiplier.

**Result** (`prototype_bev_occbin.png`): same expansionary shock, two starting states —
| start | unconstrained u trough | floored | binds | vacancy absorption |
|---|---:|---:|---:|---:|
| **TIGHT** (u₀=3.0%) | 0.50% (absurd) | **2.00%** | 4 q | +0.068 (big) |
| **SLACK** (u₀=6.0%) | 3.50% | 3.50% | 0 q | 0 (linear) |

Near full employment the floor clips u and the demand is parked in vacancies; from a slack start the
same shock is purely linear. That is the "distance from u*" state-dependence, and it is a genuine
nonlinearity (not an order-1 artifact). The buffer-stock formulation makes it clean — vacancies are the
built-in shadow variable, so no extra accounting is needed (the DMP variant would need a bolt-on).

**What this prototype is / isn't:**
- IS: a working demonstration of the mechanism on the real estimated model IRFs, with a proper GI solve.
- Simplifications (for a follow-on productionisation): the backdrop u₀ is a constant offset (stylised
  current cyclical position), not a fully model-consistent initial state; the wedge uses the causal
  (backward/VAR) engine so agents **don't anticipate** the floor (limited-info) — the anticipated-shock
  (forward-guidance) version would use the dense stacked-time multiplier like the ELB forward engine; and
  it runs as an external OccBin on the IRFs, not yet integrated into `forecast_optcontrol.m`. Productionising
  = add `u_gap ≥ u_floor` as a second inequality block alongside the ELB in that harness.
- `u_floor` (2%) and the shock size are illustrative, not estimated.

Re-run: `matlab -sd dynare -batch prototype_bev_occbin`.

---

## 9. Production setup — 2026-07-08 (v2 default + u-floor in the optimal-control QP)

Two changes to make the branch production-ready:

**(a) Model default flipped to `BEVERIDGE = 2`** (PEER-A buffer). Because the activation knobs ship at 0
(`kappa_theta=b_fill_n=0`), the block is **recursive** → the core is **bit-identical** to the pre-block
production model in every regime; it only adds the vacancy/tightness/convex-u diagnostic objects. Verified:
`check_bk` (REGIME=2) and `check_bk_var` (REGIME=0) PASS with the monetary IRF unchanged (yhat −0.3873%,
max|eig| 1.087547); `run_forecast.m` runs clean; no tooling pins model dimensions (grep-checked).

**(b) The u-floor is merged into `forecast_optcontrol.m` as a second inequality alongside the ELB.**
Both constraints are **linear in the policy path e** and stack into the *same* quadprog:
```
ELB:      4*i_ss + iL0 + AI*e >= elb_ann     (bound on the INSTRUMENT — always feasible)
u-floor:  u_ss   + gU0 + AU*e >= u_floor      (bound on an OUTCOME — feasible only at medium horizon)
```
New multiplier `AU` (eps_i → u_gap, ×100) + baseline `gU0` are built in both the backward (causal
Toeplitz) and forward (dense anticipated-shock) engines; `solve_oc` stacks `[ELB; u-floor]` into one QP.
Config: `CFG.u_floor` (level %, −Inf=off), `CFG.u_floor_start` (default 4), `CFG.u_floor_window` (20);
sweep hook `OC_UFLOOR=`. Default **off** → bit-identical to the prior harness.

Key economic point exposed by the build: unlike the ELB (a bound on the instrument, always attainable),
the u-floor bounds an **outcome policy moves only with a lag**, so it is enforced over a **medium-term
window** (`u_floor_start`, near-term u is jump-off-determined) and the QP **falls back gracefully** if
infeasible. On the current optcontrol jump-off (the known wild-baseline **data-vintage artifact** — u
prints ~0.3% near-term) the floor demands absurd tightening; on a refreshed vintage it binds gently in
boom scenarios. This is the *policy* floor (the CB holds u ≥ floor); the *structural* near-term floor
(labour market absorbs into vacancies, no policy needed) is the OccBin prototype (§8) — complementary lenses.

Verify: `matlab -sd dynare -batch forecast_optcontrol` (off) ; `OC_UFLOOR=2.0; forecast_optcontrol` (on).

### Merge-readiness checklist
- [x] `check_bk` REGIME 0/1/2 PASS with `BEVERIDGE=2`
- [x] monetary IRF bit-identical (recursive at knobs=0)
- [x] `run_forecast.m` + `forecast_optcontrol.m` run clean on the v2 default
- [x] u-floor off = bit-identical; on = converges + binds (both constraints in one QP)
- [x] no model-dimension pins broken (grep)
- [ ] recommended final pre-merge: `check_estimation_vintage` (should be 9/9 EXACT — the new vars are
      recursive/downstream so estimated PAC coefficients are unaffected, but confirm) and a paper/dims re-pin.

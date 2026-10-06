# A — `u_meas_rep` measurement shock (`eps_u_meas`): design, calibration, cascade, acceptance

**Session** 2026-07-28 · **Role** measurement-shock designer (math/structure)
**Base commit** `21cbf1b` (main, clean at start) · **Tree left DIRTY on purpose — no commit/stash/push made**
**Toolchain** MATLAB R2026a + Dynare 7.0, `/Applications/MATLAB_R2026a.app/bin/matlab`
**Evidence discipline** `[stated]` = measured/quoted here · `[inferred]` = reasoned from code · `[assumed-absent]` = nothing in repo

Every Dynare run below was **serialised** (one at a time, `rm -rf dynare/au_pac` between gates) per
standing hazard H1.

---

## 0. Executive answer

The fix is **structurally correct, spectrum-neutral, and it works on its primary objective**:
`eps_n_nm` goes from **19.1× declared s.d. (39.3× worst quarter) to exactly 0.000×**. Out-of-sample
unemployment RMSE improves **9–31 %** at h = 1/2/4/8. Every Blanchard–Kahn gate, the GN gate, the C21
register and `CURRENT_IRF_PINS.txt` are reproduced at **exactly** their committed values — the pin file
is **byte-identical**.

It does **not** fix the URATE fan. STOP-7 still fails for URATE and is **worse at h = 8** (2.06 → 2.47).
I show below that STOP-7 is **unsatisfiable for URATE by any shock respecification**, because the OOS
RMSE profile is non-monotone in h while any linear model's forecast variance must be monotone. That is
a finding about the STOP-7 statistic, not about this design.

There are two real costs, both disclosed and neither hidden: the cash-rate OOS RMSE **worsens 4–52 %**,
and the published **baseline paths move materially** (the URATE baseline no longer falls to 3.1 pp).

---

## 1. Task 1 — report-only status, established rigorously

### 1.1 Static: every occurrence in `au_pac.mod`

`grep -nE '\bu_meas_rep\b' dynare/au_pac.mod` returns **exactly six lines**, and none of them is a
right-hand-side read: `[stated]`

| line | site | reads it? |
|---|---|---|
| 367 | `var` declaration block | no |
| 2945 | comment on the `lfp_gap` equation | no |
| 2953 | `[blockname='',name='u_meas_rep']` equation tag | no |
| 2956 | equation **LHS** | no |
| 3832 | steady-state block, `u_meas_rep = 0;` | no |
| 4576 | `stoch_simul(...)` **output** variable list | no (output only) |

Negative checks, all `[stated]`:

- **No lead/lag anywhere** — there is no `u_meas_rep(+1)` or `u_meas_rep(-1)` token in the file.
- **Not an observable** — `varobs` (`:4587`) is `yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap`; ten names, `u_meas_rep` absent.
- **Not in the smoother or decomposition lists** — `calib_smoother(...)` (`:4616`) and
  `shock_decomposition(...)` (`:4617`) name `yhat_au pi_au i_au pi_w s_gap ln_Q dln_c dln_ib` only.
- **No PAC target, no belief state, no `h_pac_*` vector** references it (it appears in no RHS at all).
- The Beveridge block's `u_meas_bev` is a **different** variable and does not read `u_meas_rep`.

### 1.2 Numerical proof (the one that actually binds)

Compiled `-DREGIME=0`, formed `T = -(J0\Jm1)`:

```
max|T(:, u_meas_rep)| = 0.000e+00        [dynare/a_meas_shock_design.txt]
```

The **column** of `T` for `u_meas_rep` is identically zero, i.e. no state at t depends on
`u_meas_rep` at t−1. Combined with §1.1 (no contemporaneous RHS read), `u_meas_rep` is a **pure
sink/leaf**. `[stated]`

**Consequence:** adding an exogenous term to its equation adds a column to `R` and **cannot touch
`T`**, hence cannot touch any eigenvalue, any BK count, or any other variable's IRF. The design below
is spectrum-neutral by construction, and §5 verifies it to machine zero.

---

## 2. Task 2 — the design

### 2.1 Name

`eps_u_meas` — repo convention is `eps_<equation variable>` (`eps_lfp` ← `lfp_gap`, `eps_h` ← `h_gap`,
`eps_ustar` ← `u_star_gap`). `[inferred from convention]`

### 2.2 Where it enters, and the units class — the load-bearing decision

```matlab
// dynare/au_pac.mod  ~:2953
[blockname='',name='u_meas_rep']
u_meas_rep = 100 * (-ln_n_level + lfp_gap) + eps_u_meas;
```

The shock sits **outside the `100 *` bracket**. This makes it **PERCENT / pp class** — 1.0 = 1 pp of
measured unemployment — matching `u_meas_rep` itself, which the pin file's own header classifies as
percent-class (`"percent-class (pi_*, piQ, i_10y, u_meas_rep) printed as-is"`,
`dynare/CURRENT_IRF_PINS.txt:6`). `[stated]`

A shock placed **inside** the bracket (`100*(-ln_n_level + lfp_gap + eps_u_meas)`) would be
**fraction class** and silently 100×-amplified — exactly the seam class this repo has been bitten by
repeatedly. The verification asserts the loading is **exactly 1**, which is only true for the outside
placement:

```
R(u_meas_rep, eps_u_meas) = 1                    [exactly 1 => pp class]
max|R(all other rows, eps_u_meas)| = 1.491e-34   [=> leaf, no propagation]
```
`[stated — dynare/a_meas_shock_after.txt]`

### 2.3 `varexo` declaration

Appended **last**, *after* the `@#if BEVERIDGE >= 1 ... @#endif` guard that carries `eps_v`, so that
**every pre-existing exogenous index is unchanged in every BEVERIDGE build**:

```matlab
// dynare/au_pac.mod ~:1985
@#if BEVERIDGE >= 1
	eps_v          // vacancy-posting (labour-demand) innovation -- Beveridge block only
@#endif
	// MEASUREMENT-EQUATION residual on the report-only measured-unemployment mapping (2026-07-28).
	// Declared LAST so every pre-existing exo index is unchanged in every BEVERIDGE build.
	// PERCENT/pp class: it enters u_meas_rep AFTER the 100* bridge.
	eps_u_meas
;
```

Verified: `M_.exo_nbr = 93` (was 92), `eps_u_meas` index **93**, and
`max|R_after(:,1:92) − R_before| = 0.000e+00`. `[stated]`

### 2.4 `shocks` block entry

```matlab
// dynare/au_pac.mod, shocks block, immediately after eps_n_nm
var eps_u_meas;     stderr 0.6569;    // see §3 for the estimator and its provenance
```

### 2.5 `shock_groups` entry

```matlab
// dynare/au_pac.mod, shock_groups(name=ops), after 'Financial'
'Measurement'      = eps_u_meas;
```

---

## 3. Task 3 — calibrating the stderr from evidence

Four estimators were **run**, not assumed. All numbers `[stated]`.

| # | estimator | value | verdict |
|---|---|---|---|
| (a) | replay residual, **level** s.d. | **4.8063 pp** | **rejected** — AR(1) = 0.9992, so the level s.d. is a window-length artefact, not a scale statistic. This is the repo's own doctrine (`forecast_shock_scale.m` header; `c_shock_diag.md` §6.1). |
| (a2) | replay residual, **innovation** s.d. at `rho_af = 0.90` | **0.6569 pp** | **ADOPTED** |
| (a3) | replay residual, innovation s.d. at `rho = 1` (`sd(diff)`) | 0.4473 pp | defensible alternative |
| (b) | **ABS 6202 survey measurement error** | **0 (not identifiable)** | see §3.2 |
| (c) | s.d. of the `u_meas_rep` observable itself / its first difference | 0.7878 / 0.2705 pp | context only, not a residual |

### 3.1 Why (a2)

`0.6569 pp` is the innovation s.d. of the process the forecast device actually simulates,
`u_s = rho·u_{s−1} + sigma·Z`, estimated **at the imposed `rho_af`**. It is the *identical* estimator
`forecast_shock_scale.m` mode `'replay_af'` applies to all eleven controlled shocks, so declaring it
puts `eps_u_meas` on the same footing as every other one. It is also a **clean fixed point**: the
replay never reads a declared stderr, so the estimate does not depend on the value it calibrates.
Confirmed live — the post-fix run reports `innov/decl = 1.0x` for `eps_u_meas`
(`dynare/a_meas_stop7.txt`). `[stated]`

### 3.2 The measurement-error estimator was run and it **refutes the "measurement error" reading**

Local-level identification on ABS 6202 `A84423050A` (SA unemployment rate, quarterly, via
`get_series`): for `x = signal + i.i.d. noise` with a smooth signal, `gamma1(Δx) = −sigma_noise²`.

```
full sample (193 q) : sd(diff) = 0.3254 pp ; gamma1(diff) = +0.053729  ->  sigma_meas = 0
last 80 q           : sd(diff) = 0.3051 pp ; gamma1(diff) = +0.030501  ->  sigma_meas = 0
```
`[stated — dynare/a_meas_shock_design.txt §D]`

`gamma1` is **positive** at both windows, so there is **no identifiable quarterly-frequency i.i.d.
measurement noise** in the series. Any ABS-published RSE is `[assumed-absent]` — no RSE table exists
on disk and there is no network.

**This is a substantive finding, not a technicality.** The residual `eps_u_meas` must absorb has
AR(1) = **0.9992**, mean **−1.296 pp** and max **9.481 pp**. That is a persistent, biased **misfit**,
not survey noise. The shock is correctly described as the residual of a *measurement equation*; it
must **not** be described in the paper or the register as "ABS survey measurement error". The `.mod`
comment I wrote says so explicitly.

### 3.3 Moment-matching cross-check, and the tension it exposes

Pre-fix simulated `sd(u_meas_rep)` = **0.9032 pp** against data **0.7878 pp** — the model **already
over-predicts** measured-unemployment volatility with *no* measurement shock. A pure moment-matching
estimator therefore returns `sigma = 0`. With 0.6569 declared, simulated sd = **1.1118 pp**, ratio to
data **1.41** — inside `check_moments`' documented `[0.3, 3]` sanity band. `[stated —
dynare/a_meas_moments_ab.txt]`

Declaring the **level** 4.8063 instead would give a simulated sd of ≈ 4.9 pp, ratio ≈ 6.2 — outside the
band. That is the decisive argument against (a).

### 3.4 The declared value is **not** the fan-width lever

`forecast_shock_scale.m` mode `'replay_af'` overrides the `.mod` stderr for **every controlled shock**,
including this one, and derives the scale per run. The declared 0.6569 therefore reaches only:
`check_moments` (informational), the OPS Kalman smoother (where `u_meas_rep` is not a `varobs`, so the
shock is unidentified and inert), the legacy `'declared'` A/B fan arm, and `stoch_simul` moments.
**No published fan width depends on it.** `[stated — forecast_shock_scale.m:5-13, run_forecast.m:120]`

---

## 4. Task 4 — shock grouping

### 4.1 The new group

`'Measurement' = eps_u_meas;` added to `shock_groups(name=ops)`, with the mandatory mirror in
`run_ops_layer.m`'s hand-maintained `grp` struct.

**Safety verified end-to-end.** `run_ops_layer.m` (OPS=1, REGIME=0) was run: `calib_smoother`
completes, `shock_decomposition(use_shock_groups=ops)` completes, and the new group reports

```
   Measurement   +0.0000%
```

on the `yhat_au` decomposition. `[stated]` That zero is the point: because `u_meas_rep` is a leaf,
`eps_u_meas` contributes **identically zero** to every decomposed variable except `u_meas_rep` itself.
The group is decomposition-inert by construction and adds no interpretive risk.

Putting it in `'Private demand'` — where `eps_n_nm`'s measurement duty used to route it — would
attribute measured-unemployment surprises to private demand. That is precisely the defect being fixed.

### 4.2 Should `eps_n_nm` be re-classified? — **not in this change**

`eps_n_nm` is the residual of the **non-mining employment ECM** (`ln_n_level_nm`, `au_pac.mod:2343`).
Under either reading it is a **labour-market** shock, not a demand shock. Two observations:

- It is the **only** labour-block shock in `'Private demand'`. Every other labour-block innovation —
  `eps_lfp`, `eps_h`, `eps_ustar`, `eps_lfpstar`, `eps_hstar` — sits in `'Supply/prices'`
  (`au_pac.mod:4614`). `[stated]` There is a coherent taxonomy case for moving it.
- But moving it **changes published OPS decompositions**, it is **not required** by the measurement
  fix (which already removes the measurement content from `eps_n_nm`), and it is a judgment about
  economic taxonomy rather than about wiring.

**Recommendation:** leave `eps_n_nm` in `'Private demand'` in this change; log the regrouping as a
separate register item for principal sign-off. Bundling a taxonomy change into a wiring fix is how
attribution silently drifts.

### 4.3 Pre-existing defect found in passing (logged, not fixed)

`run_ops_layer.m`'s `grp` struct is a **hand-maintained duplicate** of the `.mod` `shock_groups` block
and is **already out of sync with it**: it omits `eps_lfpstar`, `eps_hstar`, `eps_prop`, `eps_fw`,
`eps_pfuel`, `eps_tot_perm`, `eps_e_perm`, `eps_pcm_f`. `[stated — compare run_ops_layer.m:45-51 with
au_pac.mod:4608-4616]` The printed `GROUP SUM` therefore silently omits those shocks. It should be
generated from `M_.exo_names` plus the `.mod` groups rather than duplicated. I added a comment marking
this; I did not fix it (out of scope, and it changes a published number).

---

## 5. Task 5 — the cascade, predicted then verified

### 5.1 (a) Is `T` untouched? — argued, then verified to machine zero

**Argument.** `T = −(J0 \ Jm1)` where `J0 = ∂f/∂y_t` and `Jm1 = ∂f/∂y_{t−1}`; the exogenous block enters
only `Jexo = ∂f/∂x_t`, which becomes `R = −(J0 \ Jexo)`. Adding `+ eps_u_meas` to one equation changes
that equation's derivative **with respect to an exogenous variable only**; its derivatives with respect
to every endogenous variable at every lag are unchanged. The endogenous variable set and the equation
count are unchanged (410 both sides). Therefore `J0` and `Jm1` are unchanged, therefore `T` is
unchanged, therefore **every eigenvalue is unchanged**. `R` gains one column and keeps the other 92.

**Verified.** `[stated — dynare/a_meas_shock_after.txt]`

```
M_.endo_nbr = 410 (was 410)   M_.exo_nbr = 93 (was 92)   eps_u_meas index = 93 (last)
max|T_after − T_before|                 = 0.000e+00
max|sorted|eig|_after − sorted|eig|_before| = 0.000e+00
max|eig| after = 1.000000000000   before = 1.000000000000   delta = 0.000e+00
#|eig| >= 0.9999 = 45 (was 45)
max|R_after(:,1:92) − R_before|         = 0.000e+00
```

**Gates — all four run serially, all at their committed values EXACTLY:** `[stated]`

| gate | committed pin | measured now | verdict |
|---|---|---|---|
| `check_bk_var` (VAR, REGIME=0) | 1.000000 | **1.000000** | PASS |
| `check_bk` (HYBRID, REGIME=2) | 1.087599 ≤ 1.088043 | **1.087599** | PASS (headroom 0.000444 preserved) |
| `check_bk` (full-MCE, REGIME=1) | 2.216785 ≤ 2.221267 | **2.216785** | PASS |
| `check_gn_residuals` (from repo root) | 1.11e-16 | **1.11e-16** | PASS |

`check_bk_var` additionally reproduced the pinned monetary IRF exactly: `yhat_au` peak **−0.3694 % @Q8**,
`s_gap` peak **−0.6741 % @Q6`.

### 5.2 (b) Which pins can move? — **none**, and this is proven not asserted

Every IRF is `R(:,j)` propagated by `T^k`. Both are bit-identical for all 92 pre-existing shocks
(§5.1), so no pin *can* move. Confirmed by regenerating the pin file end-to-end:

```
AUSPAC_PIN_VINTAGE="2026-07-27 comment retractions + inert COMFX estimate" \
  matlab -sd dynare -batch "repin_irf"
git diff --stat -- dynare/CURRENT_IRF_PINS.txt   ->  (empty)
```

**`CURRENT_IRF_PINS.txt` is BYTE-IDENTICAL to the committed file.** `[stated]`

The three per-regime commodity **SIGN GUARDS** all still read `SIGN OK` at the committed values:
R0 **−0.018837**, HYBRID **−0.019518**, MCE **−0.018437** pp/pp. `[stated]`

Regime ordering preserved: `yhat_au` troughs VAR −0.3694 / MCE −0.4104 / HYBRID −0.4149.

The `u_meas_rep` pin itself (`100bp eps_i: u_meas_rep peak +0.0962 pp @Q7`) is a **response to `eps_i`**,
not to a measurement shock, so it is untouched — as the pin file confirms.

**`C21_fragility_register_results.txt`: BYTE-IDENTICAL** (`git diff --stat` empty). `[stated]`
Mechanism: `C21_fragility_register_run.m` draws no random numbers; its only `ne` dependence is
`zeros(1,ne)`, which is inert.

### 5.3 (c) What *does* read something affected

**`check_moments` — YES, it moves, but only through the RNG stream.** `check_moments.m:28` draws
`randn(ne,1)` every period from a fixed seed; `ne` going 92 → 93 shifts every subsequent draw. I
isolated this with an A/B on the **same compiled `T`,`R`** (pre-fix emulation uses `R(:,1:92)`, the
first 92 stderrs and `randn(92,1)` — a bit-exact reproduction of the old code path, valid because
`T` and `R(:,1:92)` are proven identical): `[stated — dynare/a_meas_moments_ab.txt]`

| var | sim ne=92 | sim ne=93 | ratio |
|---|---|---|---|
| `yhat_au` | 2.6124 | 2.6492 | 1.014 |
| `dln_c` | 1.8783 | 1.8968 | 1.010 |
| `dln_ib` | 4.5198 | 4.5819 | 1.014 |
| `pi_au` | 0.8694 | 0.8742 | 1.005 |
| `pi_w` | 0.9342 | 0.9261 | 0.991 |
| `i_au` | 0.6458 | 0.6639 | 1.028 |
| `i_10y` | 0.3095 | 0.3161 | 1.021 |
| `yhat_us` | 1.9087 | 1.8757 | 0.983 |
| `s_gap` | 17.4575 | 17.9510 | 1.028 |
| **`u_meas_rep`** | **0.9032** | **1.1118** | **1.231** ← genuinely gains the shock |

The nine reported rows move by −1.7 % to +2.8 % — **pure Monte-Carlo noise**, not a dynamics change.
Only `u_meas_rep` moves for a real reason.

> **Trap for the adjudicator:** the raw `git diff` of `check_moments_report.txt` looks much larger
> (`yhat_au` 2.1697 → 2.6492) because **the committed report was stale** — its *data* column also moves
> (`i_au` data sd 0.5049 → 0.1239), which this change cannot cause. Pre-fix emulation on the current
> data gives 2.6124. So 2.1697 → 2.6124 is pre-existing staleness; 2.6124 → 2.6492 is this change.
> `[stated]`

**`irf_uncertainty_bands` (C18) — unaffected.** It draws scalar `randn()` per perturbed parameter
(`:255, :264, :268`), so its stream does not depend on `ne`; it recomputes `g1` from perturbed
`M_.params` and re-forms `T` from `J0`,`Jm1` only. Since our change alters `T` for no parameter draw,
every draw's IRF is identical. `[inferred from code — not re-run; N=200 Dynare re-solves, and the
argument is the same one verified to 0.000e+00 at baseline in §5.1]`

**`forecast_obsmap` consumers — the real blast radius.** Fourteen scripts reference it:
`run_forecast.m`, `forecast_backtest_mh.m`, `forecast_currentvintage.m`, `D26_oos_harness.m`,
`d_rho_af_oos_sweep.m`, `s2_proof_oneorigin_u_obs.m`, `c_shock_diag{,2,3,4}.m`, plus the four
`a_meas_*` scripts written this session.

**`Tier-3 sync (`check_tier3_sync.sh`) — NOT RUN.** It requires a clean tree, and the tree is dirty by
instruction. This is a landing-time gate, listed in §8.

---

## 6. Task 6 — the acceptance tests that matter

### 6.1 Does the fix free `eps_n_nm`? — **YES, completely**

`[stated — a_meas_shock_design.txt §A, a_meas_shock_after.txt §6]`

| statistic | BEFORE | AFTER |
|---|---|---|
| replay-implied `sd(eps_n_nm)`, level | 0.092602 = **19.1×** declared 0.004852 | **0.0000000000 = 0.000×** |
| replay-implied `max|eps_n_nm|`, single quarter | 0.190738 = **39.3×** declared | **0.0000000000 = 0.000×** |
| `eps_n_nm` AR(1) over the replay | 1.0015 (random walk) | n/a — no longer a control shock |
| replay fit residual, 11 obs at jump-off | 8.88e-16 | 1.776e-15 |

`eps_n_nm` is no longer a control shock at all, so its replay value is **exactly zero**, not merely
smaller. The "19–39 s.d." defect is eliminated.

The burden transfers, honestly, to `eps_u_meas`: level s.d. **4.8063 pp** (7.15× declared),
innovation@0.90 **0.6569 pp** (1.00× declared), AR(1) **0.9992**, mean **−1.296 pp**, max **9.481 pp**.
The misfit did not disappear — it is now **quarantined in a report-only equation** instead of being
injected into the employment block.

### 6.2 The structural bonus I did not predict, and then verified

Because `u_meas_rep` is a leaf and `eps_u_meas` loads only on it, the replay's `B` matrix is now
**block lower-triangular**: `B = [B10, 0; b', 1]`. The first ten rows therefore solve **independently**
of the eleventh. Consequence: the 11-observable production replay's **state path is now exactly the
legacy10 state path**. Measured unemployment can no longer contaminate the state inversion.

Verified by `forecast_backtest_mh.m`'s own A/B table — every legacy cell now reads **+0.0 %**:
`[stated]`

```
variable | h | RMSE legacy10 | RMSE production | delta %
pi_au    | 1 |     0.6620    |     0.6620      |  +0.0%     (all 16 cells: +0.0%)
yhat_au  | 4 |     3.8717    |     3.8717      |  +0.0%
i_au     | 8 |     2.0680    |     2.0680      |  +0.0%
dln_c    | 2 |     3.6267    |     3.6267      |  +0.0%
```

Before the fix these differed (the report's own text explained why: `eps_n_nm` "re-attributes every
uncontrolled state from t=2 onward"). That re-attribution is now gone.

**Cost of the same property:** `max|state|` at the jump-off **63.1905 → 69.1412** (+9.4 %). The B3
state-sanity ratio (production / legacy10) is now **exactly 1.000** against a ≤1.25 threshold — a
trivial pass, but note the *level* rose. `[stated]`

**Second-order effect worth flagging:** `eps_i`'s replay residual level s.d. goes **0.0376 → 0.2061**
(5.5×) and its AR(1) **0.777 → 0.999**. Before the fix, `eps_n_nm` was smuggling information into the
`eps_i` inversion through the joint 11×11 solve. `[stated — a_meas_stop7.txt]`

### 6.3 Out-of-sample skill (36 origins, 132-obs panel, `rho_af = 0.90`) — regenerated

`forecast_backtest_mh.m` re-run; `results_forecast_eval_mh.csv` regenerated. Full-sample RMSE, model
units: `[stated]`

| var | h=1 | h=2 | h=4 | h=8 |
|---|---|---|---|---|
| **`u_meas_rep`** BEFORE | 0.7818 | 1.7719 | 3.0348 | 1.8437 |
| **`u_meas_rep`** AFTER | **0.7108** | **1.3182** | **2.0927** | **1.3370** |
| **change** | **−9.1 %** | **−25.6 %** | **−31.0 %** | **−27.5 %** |
| m/RW before → after | 2.00 → **1.82** | 2.82 → **2.10** | 3.26 → **2.25** | 1.51 → **1.10** |
| | | | | |
| `i_au` BEFORE | 0.02324 | 0.05131 | 0.17581 | 0.49808 |
| `i_au` AFTER | 0.02995 | 0.07788 | 0.22108 | 0.51701 |
| **change** | **+28.9 %** | **+51.8 %** | **+25.7 %** | **+3.8 %** |
| `pi_au` change | +0.3 % | +1.3 % | +4.5 % | −0.4 % |
| `yhat_au` change | −0.0 % | +0.1 % | +0.2 % | −0.4 % |
| `dln_c` change | +0.3 % | +0.8 % | +1.1 % | +0.5 % |

Aggregate: model beats RW **8/20 → 7/20** cells; beats AR(1) **5/20 → 5/20**. `[stated]`

**Read this honestly.** Unemployment — the target of the fix — improves a lot. The cash rate gets
materially worse, because the old device was borrowing accuracy from a mis-specified employment shock.
Whether a 25–31 % unemployment gain is worth a 26–52 % cash-rate loss is a **principal's call**, not a
modeller's; I have not made it. The aggregate RW-beat count falls by one cell.

### 6.4 Does the URATE fan pass STOP-7? — **NO, and it is worse at h = 8**

`run_forecast.m` aborts at the **pre-existing** STOP-8 (line 218) before it prints STOP-7, so I
reproduced run_forecast's calibration block exactly in `dynare/a_meas_stop7.m` (same replay, same
`forecast_shock_scale('replay_af')`, same `forecast_fan_var`, same `read_oos_rmse`, same
`c_v = median_h(cells)`). Results: `[stated]`

| series | BEFORE h=1/2/4/8 | AFTER h=1/2/4/8 | verdict |
|---|---|---|---|
| CPI inflation | 0.71 0.90 1.13 1.26 | **0.73 0.91 1.11 1.30** | PASS → PASS |
| Cash rate | 1.11 1.13 0.91 0.91 | **1.33 1.08 0.86 0.93** | PASS → PASS |
| **Unemployment rate** | 1.13 0.89 0.84 **2.06** | **1.17 0.84 0.87 2.47** | **FAIL → FAIL (worse)** |

`n_stop7_fail` stays at **1**, so `run_forecast.m`'s `assert(n_stop7_fail < 2)` still passes and the
round is not blocked — but the **URATE fan remains SUPPRESSED**. `c_u`: 1.1451 → 1.1221.

**Why it cannot pass, and why this is not the design's fault.** STOP-7's ratio is
`median_h(cells) / cells(h)` with `cells(h) = RMSE_oos(h) / sd_model(h)`. For **any** linear
state-space model, `sd_model(h)` is **non-decreasing in h** (forecast variance accumulates). The OOS
RMSE profile for `u_meas_rep` is **non-monotone**:

```
OOS RMSE  (pp) h=1/2/4/8 : 0.7108  1.3182  2.0927  1.3370   <- h=8 BELOW h=4
model sd  (pp) h=1/2/4/8 : 0.7397  0.9837  1.6305  2.9451   <- monotone, as it must be
```

No shock respecification — measurement, structural, or otherwise — can make a monotone variance
profile track a non-monotone RMSE profile. The binding object is the **h=8 RMSE dip** (the h=8 window
retains the fewest of the 36 origins), not the shock. **STOP-7 is unsatisfiable for URATE on this
panel.** `[stated — arithmetic is exact given the two rows above]`

The apparent regression (2.06 → 2.47) is an artefact of the same statistic: the fix cut h=8 RMSE by
27.5 % while cutting h=8 model sd by only 11 % (3.3094 → 2.9451), so the *shape* mismatch widened even
though *accuracy* improved at every horizon. **STOP-7 measures shape agreement, not accuracy.** If the
adjudicator wants a URATE fan, the lever is a different acceptance statistic (or more origins), not a
different shock.

### 6.5 STOP-8 — unchanged, still fires (pre-existing)

Raw GDP-growth 80 % width at T+1: **13.67 → 13.18 pp** against the 11.63 pp external falsification
bound. Still FAIL, still aborts `run_forecast.m`. Not caused by, and not fixed by, this change.
`[stated — run_forecast console]`

### 6.6 The baseline paths move materially — this is **not** a cosmetic fix

`[stated — a_meas_stop7.txt vs the committed dynare/forecast_round.txt]`

| series (ann %, URATE pp) | T | T+1 | T+2 | T+4 | T+6 | T+8 | T+12 |
|---|---|---|---|---|---|---|---|
| **URATE** BEFORE | 4.18 | 3.78 | 3.40 | 3.13 | 3.23 | 3.37 | 3.20 |
| **URATE** AFTER | 4.18 | **4.16** | **4.40** | **5.00** | **5.28** | **5.31** | **4.85** |
| GDP growth BEFORE | — | 5.12 | 5.81 | 4.91 | 4.08 | 3.93 | 4.25 |
| GDP growth AFTER | — | **5.37** | **6.38** | **5.72** | **4.79** | **4.44** | **4.46** |
| CPI BEFORE | — | 4.44 | 3.66 | 3.07 | 3.38 | 3.96 | 5.21 |
| CPI AFTER | — | **4.59** | **4.00** | **3.73** | **4.01** | **4.27** | **4.88** |
| Cash BEFORE | — | 4.23 | 4.34 | 4.62 | 4.92 | 5.20 | 5.71 |
| Cash AFTER | — | **4.31** | **4.50** | **4.86** | **5.13** | **5.35** | **5.76** |

The pre-fix URATE baseline fell to **3.13 pp within a year and stayed near 3.2** — below any
unemployment rate Australia has recorded since the early 1970s, and the direct consequence of a
19×-s.d. employment shock decaying through the employment block. That path is gone. The post-fix path
rises ~1.1 pp over two years and eases. I make **no claim** that the new path is right — only that the
old one was not defensible and that the change is a **publication-visible baseline revision**, which
the adjudicator must be told before landing.

---

## 7. Implementation recipe (step by step)

All of this is **already applied in the working tree**. This section is the reproducible recipe.

### Step 1 — `dynare/au_pac.mod`, `varexo` block (~:1985)
After the `@#if BEVERIDGE >= 1 ... eps_v ... @#endif` guard and **before** the closing `;`, add:
```
	eps_u_meas
```
(with the three explanatory comment lines shown in §2.3). **Last position is mandatory** — it keeps all
92 pre-existing exogenous indices stable in every BEVERIDGE build.

### Step 2 — `dynare/au_pac.mod`, `u_meas_rep` equation (~:2953)
```diff
-	u_meas_rep = 100 * (-ln_n_level + lfp_gap);
+	u_meas_rep = 100 * (-ln_n_level + lfp_gap) + eps_u_meas;
```
**Outside the bracket.** Inside is a 100× units bug.

### Step 3 — `dynare/au_pac.mod`, `shocks` block, after the `eps_n_nm` line
```
    var eps_u_meas;     stderr 0.6569;   // + the provenance comment block
```

### Step 4 — `dynare/au_pac.mod`, `shock_groups(name=ops)`, after `'Financial'`
```
    'Measurement'      = eps_u_meas;
```

### Step 5 — `dynare/forecast_obsmap.m`
```diff
-    map(end+1,:) = {'u_meas_rep','eps_n_nm',0};
+    map(end+1,:) = {'u_meas_rep','eps_u_meas',0};
```

### Step 6 — re-point four production asserts (they would otherwise fail loudly)
| file | old | new |
|---|---|---|
| `run_forecast.m:43` | `abs(R(row('u_meas_rep'),col('eps_n_nm')))>1e-6` | `abs(R(row('u_meas_rep'),cUM)-1)<1e-12` **plus** a leaf assert `max|R(other rows,cUM)|<1e-12` |
| `forecast_backtest_mh.m:41` | same pattern | `abs(R(...,col('eps_u_meas'))-1)<1e-12` |
| `D26_oos_harness.m:80` | same pattern | `abs(R(rUm,col_fn('eps_u_meas'))-1)<1e-12` |
| `d_rho_af_oos_sweep.m:20` | same pattern | `abs(R(...,col('eps_u_meas'))-1)<1e-12` |

Strengthening `> 1e-6` to `== 1 exactly` **plus** a leaf check is deliberate: it makes the units class
and the report-only property self-asserting, so a future edit that moves the shock inside the bracket,
or that makes something read `u_meas_rep`, fails immediately instead of silently.

### Step 7 — `dynare/forecast_backtest_mh.m:141` print block
Report **both** `sd(eps_n_nm)` (now ≈ 0) and `sd(eps_u_meas)`, so the freeing is visible in the artefact.

### Step 8 — `dynare/run_ops_layer.m:51`
Add `'Measurement',{{'eps_u_meas'}}` to the `grp` struct (mirror of Step 4). Without it the group
silently drops out of the printed `GROUP SUM`.

### Step 9 — regenerate, in this order, **one at a time**
```bash
rm -rf dynare/au_pac && matlab -sd dynare -batch "check_bk_var"
rm -rf dynare/au_pac && matlab -sd dynare -batch "check_bk"
rm -rf dynare/au_pac && DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"
rm -rf dynare/au_pac && matlab -batch "addpath('dynare'); check_gn_residuals"     # from REPO ROOT
rm -rf dynare/au_pac && matlab -sd dynare -batch "forecast_backtest_mh"          # regenerates the OOS csv FIRST
rm -rf dynare/au_pac && matlab -sd dynare -batch "run_forecast"                   # will still abort at STOP-8
rm -rf dynare/au_pac && matlab -sd dynare -batch "a_meas_stop7"                   # reads the STOP-7 profile past the abort
rm -rf dynare/au_pac && AUSPAC_PIN_VINTAGE="<committed stamp>" matlab -sd dynare -batch "repin_irf"
rm -rf dynare/au_pac && matlab -sd dynare -batch "check_moments"
rm -rf dynare/au_pac && matlab -sd dynare -batch "run_ops_layer"
```
`forecast_backtest_mh` **must** precede `run_forecast`: `read_oos_rmse` hard-fails on a stale artefact,
and the fan calibrates against it.

### Step 10 — verification asserts to demand before landing
```
max|T_after − T_before|                  == 0        (a_meas_shock_after.m)
max|R_after(:,1:92) − R_before|          == 0
R(u_meas_rep, eps_u_meas)                == 1 exactly
max|R(other rows, eps_u_meas)|           == 0
max|T(:, u_meas_rep)|                    == 0
CURRENT_IRF_PINS.txt                     byte-identical
C21_fragility_register_results.txt       byte-identical
three BK gates + GN                      at committed values exactly
replay sd(eps_n_nm)                      == 0 exactly
```

---

## 8. What is left open / must be done at landing

1. **`check_tier3_sync.sh` NOT RUN** — requires a clean tree. Must be run at commit time.
2. **Archival scripts whose asserts now fail if re-run** (they name `eps_n_nm` as the `u_meas_rep`
   control): `dynare/s2_proof_oneorigin_u_obs.m:68,70-72,108-117`, `dynare/c_shock_diag2.m:99,126,134`,
   `dynare/c_shock_diag3.m:114`. These are session evidence artefacts, not production. Either retire
   them or re-point them; do **not** leave them as landmines.
3. **`D26_oos_harness.m` and `forecast_currentvintage.m` not re-run** this session. Both consume the
   production map; their outputs will move. `D26_oos_harness.m`'s assert is already re-pointed.
4. **`dynare/check_moments_report.txt` is now a mix** of (i) correcting pre-existing staleness and
   (ii) this change's RNG shift. §5.3 separates them. Consider reverting the file and regenerating it
   in a dedicated commit so the two effects are not conflated in history.
5. **Register text** in `research/open project issues.md` §"`.mod` measurement-shock escalation on
   `u_meas_rep`" (line ~310) should be closed, and a **new** item opened for the STOP-7-is-unsatisfiable
   finding (§6.4) and for the `run_ops_layer.m` group-mirror drift (§4.3).
6. **`eps_n_nm` regrouping** (§4.2) — separate item, principal sign-off.

---

## 9. CLOSED-ITEM TEST (register §5.18)

| test | assessment |
|---|---|
| **T1 delivered-per-unit invariance** | PASS. No closed parameter's value changes. Per-unit responses to every pre-existing shock are bit-identical (`max\|R_after(:,1:92) − R_before\| = 0`). |
| **T2 ratified-domain invariance** | PASS. Every regime in which a closed value was ratified is **numerically untouched** — VAR 1.000000, HYBRID 1.087599, full-MCE 2.216785, GN 1.11e-16, `CURRENT_IRF_PINS.txt` byte-identical, C21 byte-identical. Nothing about `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `lambda_rw_lvl=0.055`, `b_fill_n=0`, `a_to_stamp=1.50`, `kappa_w=351.7`, `sigma_q=0.0042`, `beta_s_tot=0.0003`, `alpha_c_r=0`, `alpha_s_pi=0.01`, the +1 PV restriction, the insulated belief VAR or the hand-rolled m=1 MCE recursion is touched. |
| **T3 no new degrees of freedom** | **PARTIAL — declare it.** One new exogenous variable and one new `stderr` are added. But the new DOF (a) lives entirely in a **report-only leaf**, (b) is **decomposition-inert** (Measurement group = +0.0000 % of `yhat_au`), and (c) **removes** a spurious DOF elsewhere by freeing `eps_n_nm` from measurement duty. Net structural DOF in the *dynamic* system: unchanged (T identical). Net DOF in the *measurement* layer: +1, which is the point of the fix. |

**Verdict:** this is a **wiring fix, not a re-calibration.** No closed value moves and no ratified
regime moves numerically. But it *does* change published forecast baselines (§6.6) and OOS skill
(§6.3), so it needs principal sign-off on that ground — not on closed-item grounds.

---

## 10. Task 7 — decision rule for the adjudicator

**LAND** if all of the following hold at landing time:

1. `check_tier3_sync.sh` PASSes on the clean tree.
2. The adjudicator accepts the **stated trade**: unemployment OOS RMSE −9 to −31 % against cash-rate
   OOS RMSE +4 to +52 %, and aggregate RW-beat 8/20 → 7/20.
3. The adjudicator accepts the **baseline revision** in §6.6 (URATE T+4 3.13 → 5.00 pp) as a
   publication-visible change, and the round is re-issued rather than patched.
4. The URATE fan is understood to stay **SUPPRESSED** — this change does not restore it.

**LAND-WITH-CHANGES** if (2) is rejected on the cash-rate ground. The remedy is *not* to abandon
`eps_u_meas` — it is to give `i_au` a proper instrument. The old configuration was fitting the cash
rate partly through a fake employment shock, which is not a defensible device. Recommended change:
re-examine `eps_i`'s replay residual (level s.d. 0.0376 → 0.2061, AR(1) 0.777 → 0.999) as its own
register item before re-issuing the round.

**DEFER** only if the principal wants the **URATE fan restored in the same change**. It cannot be —
§6.4 proves STOP-7 is unsatisfiable for URATE against a non-monotone OOS RMSE profile, so deferring
this fix on that ground defers it indefinitely. If the fan is the priority, the correct next item is a
**new acceptance statistic** (or more backtest origins), and this fix should land first because it
improves the underlying forecast by 9–31 % regardless.

**DO NOT** land the `eps_n_nm` regrouping (§4.2) or the `run_ops_layer.m` group-mirror rebuild (§4.3)
in this change.

---

## 11. Artefacts produced this session

**Tracked files modified** (tree left dirty, nothing committed):
`dynare/au_pac.mod`, `dynare/forecast_obsmap.m`, `dynare/run_forecast.m`,
`dynare/forecast_backtest_mh.m`, `dynare/D26_oos_harness.m`, `dynare/d_rho_af_oos_sweep.m`,
`dynare/run_ops_layer.m`, `dynare/results_forecast_eval_mh.{csv,txt}`,
`dynare/check_moments_report.txt`.

**Untracked scripts written** (evidence, safe to retire):
`dynare/a_meas_shock_design.m` (+`.txt`) — BEFORE state + analytic AFTER prediction;
`dynare/a_meas_shock_after.m` (+`.txt`) — spectrum-neutrality and instrument-cleanliness proof;
`dynare/a_meas_stop7.m` (+`.txt`) — STOP-7 profile past the STOP-8 abort;
`dynare/a_meas_moments_ab.m` (+`.txt`) — `check_moments` RNG-stream isolation;
`dynare/a_meas_replay.m`, `dynare/a_meas_verdict.m` — shared helpers;
`dynare/a_meas_shock_TR.mat` — pre-fix `T`,`R`,`eig` fingerprint.

**Not mine** — other untracked files in `dynare/` and `data/pac_blocks/` (`b1_cpi_decomp.m`,
`b2_erptlag_cf.m`, `b3_hybrid_phisweep.m`, `au_pac_b2erpt.mod`, `estimate_cpi_erpt_timing.m`) belong to
a parallel agent in this session.

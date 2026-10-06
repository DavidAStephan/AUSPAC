# SESSION REPORT — 2026-07-28 · FINAL VERIFIER

**Base commit** `21cbf1b` (main, unchanged). **Nothing was committed, stashed, pushed or branched.
The working tree is left DIRTY.**
**Toolchain** MATLAB R2026a + Dynare 7.0 (`/Applications/MATLAB_R2026a.app/bin/matlab`).
**Serialisation** every Dynare invocation in this pass ran alone, with `rm -rf dynare/au_pac`
between runs, per standing hazard H1.
**Evidence discipline** `[stated]` = measured or quoted first-hand in this pass · `[inferred]` =
reasoned from code I read · `[assumed-absent]` = nothing in the repo addresses it.

**Everything numeric below that is labelled `[stated]` was re-measured by the verifier, not taken
from the implementers' reports.** Where my measurement disagrees with a report, the report is
corrected here and the correction is flagged `★`.

---

## 0. Verdicts

| item | disposition | why |
|---|---|---|
| **A — `u_meas_rep` measurement shock (`eps_u_meas`)** | **LANDED IN THE WORKING TREE, PROVISIONAL ON PRINCIPAL SIGN-OFF** | Structurally correct and spectrum-neutral; every gate, pin and sign guard reproduces exactly. But it materially moves the published baseline and trades unemployment OOS accuracy for cash-rate OOS accuracy. That trade is a principal's call. |
| **B — commodity → CPI pass-through** | **DEFERRED, correctly** | Diagnosis is measured and localised. The remedy adds a parameter, a state and an equation, so it fails §5.18 T3 and is a specification change. Nothing was landed. Verified: `phi_pc` appears **0** times in `dynare/au_pac.mod` and 3 times in the untracked variant `dynare/au_pac_b2erpt.mod`. `[stated]` |
| **URATE density fan** | **`urate_fan_cleared = false`** | STOP-7 fails at h = 8 both before (2.06) and after (2.47). Section 3. |

---

## 1. Independent spot-checks — all four gates, re-run serially by the verifier

Each was launched from a clean `dynare/au_pac/`, one at a time. `[stated]`

| gate | command | committed pin | **measured now** | verdict |
|---|---|---|---|---|
| VAR (REGIME=0) | `matlab -sd dynare -batch "check_bk_var"` | 1.000000 | **1.000000** | PASS |
| HYBRID (REGIME=2) | `matlab -sd dynare -batch "check_bk"` | 1.087599 ≤ 1.088043 | **1.087599** | PASS — headroom **0.000444** unchanged |
| full-MCE (REGIME=1) | `DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"` | 2.216785 ≤ 2.221267 | **2.216785** | PASS |
| GN identity | `matlab -batch "addpath('dynare'); check_gn_residuals"` (from repo root) | 1.11e-16 | **1.11e-16** | PASS (all five blocks sum to 1.000000000000000) |

`assert_ss_resid` returned **4.441e-16** on every one of those runs.
`check_bk_var` also reproduced its pinned monetary IRF exactly: `yhat_au` peak **−0.3694 % @Q8**,
`s_gap` peak **−0.6741 % @Q6**; `nonmon_ok = 1` across all six non-monetary shocks.
HYBRID reproduced `yhat_au` peak **−0.4149 %**, full-MCE **−0.4104 %**.

### 1.1 Commodity sign guard — all three regimes, unchanged elasticities

I regenerated `dynare/CURRENT_IRF_PINS.txt` end-to-end (`matlab -sd dynare -batch "repin_irf"`) and
diffed it against the committed file. `[stated]`

```
REGIME=0   10% eps_pcom: s_gap IMPACT elasticity -0.018837 pp/pp   [SIGN OK]
HYBRID     10% eps_pcom: s_gap IMPACT elasticity -0.019518 pp/pp   [SIGN OK]
full-MCE   10% eps_pcom: s_gap IMPACT elasticity -0.018437 pp/pp   [SIGN OK]
```

All three at their committed values, all three reading `SIGN OK`.

**Every numeric line in the regenerated pin file is byte-identical to the committed file.** The only
diff was **3 lines of cosmetic vintage-label text** (the `AUSPAC_PIN_VINTAGE` environment string
defaults to `2026-07-25`; the committed file carries the 2026-07-27 label). I restored the committed
file with `git checkout --` so the tree does not carry a spurious label regression. `[stated]`

Regime ordering preserved: `yhat_au` troughs VAR **−0.3694** < MCE **−0.4104** < HYBRID **−0.4149**.

### 1.2 Closed items — none moved

Re-grepped at their definition sites in `dynare/au_pac.mod`. `[stated]`

| parameter | line | value | required |
|---|---|---|---|
| `beta_s_tot` | 1406 | **0.0003** | 0.0003 ✓ |
| `kappa_nfa` | 4432 | **0.00** | 0 ✓ |
| `kappa_w` | 1235 | **351.7** | 351.7 ✓ |
| `sigma_q` | 1134 | **0.0042** | 0.0042 ✓ |
| `alpha_c_r` | 1358 | **0** | 0 ✓ |
| `lambda_hyst` | 1797 | **0** | 0 ✓ |
| `b_fill_n` | 1307 | **0.00** | 0 ✓ |
| `a_to_stamp` | 4389 | **1.50** | 1.50 ✓ |
| `alpha_s_pi` | 1402 | **0.01** | 0.01 ✓ |
| `theta_cost` | 1646 | **0** | 0 ✓ |
| `lambda_rw_lvl` | 1339 | **0.055** | 0.055 ✓ |

Corroborated structurally: `git diff dynare/au_pac.mod` is **four hunks** — the `varexo`
declaration, the `u_meas_rep` equation, the `shocks`-block entry and the `shock_groups` entry.
**No hunk touches a parameter assignment.** `[stated]`

---

## 2. Item A — the measurement shock, verified independently

### 2.1 What it is

```matlab
// dynare/au_pac.mod:1993   (varexo block, declared LAST, after the @#if BEVERIDGE guard)
	eps_u_meas

// dynare/au_pac.mod:2970
u_meas_rep = 100 * (-ln_n_level + lfp_gap) + eps_u_meas;

// dynare/au_pac.mod:4508
var eps_u_meas;     stderr 0.6569;

// dynare/au_pac.mod:4644   (shock_groups(name=ops))
'Measurement'      = eps_u_meas;
```

The shock sits **outside** the `100 *` bracket, making it **percent/pp class** (1.0 = 1 pp of
measured unemployment) and matching `u_meas_rep` itself. Inside the bracket it would have been
fraction class and silently 100×. This is the load-bearing units decision and it is verified by the
loading test below, which only returns exactly 1 for the outside placement.

### 2.2 Verifier's own measurements (`dynare/v_final_verify.m`, written this pass)

Built `T = −(J0\Jm1)`, `R = −(J0\Jexo)` from `au_pac.dynamic_g1` at REGIME=0, exactly as
`run_forecast.m` does. `[stated]`

```
V1  max|T(:, u_meas_rep)|                    = 0.000e+00     -> pure leaf, no state reads it
V2  R(u_meas_rep, eps_u_meas)                = 1             |dev from 1| = 0.000e+00
    max|R(all other rows, eps_u_meas)|       = 1.491e-34     -> loads on nothing else
V3  M_.exo_nbr = 93 ; eps_u_meas index = 93 ; declared LAST = 1
    declared stderr: eps_u_meas = 0.656900 ; eps_n_nm = 0.004852
```

Because the column of `T` is identically zero and the shock enters only through `Jexo`, adding it
**cannot** change `T`, any eigenvalue, or any other variable's impulse response. Section 1 confirms
that to the printed precision of every gate and pin. `[stated]`

### 2.3 Site audit

`grep -n eps_u_meas dynare/au_pac.mod` returns **exactly six lines**: 1993 (declaration), 2960 and
2640-block comments, 2970 (equation RHS), 4508 (`shocks`), 4644 (`shock_groups`). `[stated]`

- **NOT in `'Private demand'`.** That group line (`au_pac.mod:4637`) is unchanged by the diff and
  contains `eps_c, eps_ih, eps_iv, eps_q, eps_q_dw, eps_y_nmk, eps_nmk, eps_ib_nm, eps_n_nm,
  eps_m_ne, eps_m_e, eps_ph` — no `eps_u_meas`. `[stated]`
- It is in its own new `'Measurement'` group, mirrored in `run_ops_layer.m`. I ran the OPS layer
  first-hand; the group is decomposition-inert, as designed: `[stated]`

```
F2 GROUPED decomposition of yhat_au (mean contribution over last 20 q):
   Monetary -21.8990% | Commodity -2.6858% | ForeignFX -4.8771% | Fiscal -10.7126%
   SupplyPrices +25.3330% | PrivDemand -27.0277% | Financial +1.4580% | Measurement +0.0000%
```

### 2.4 Did `eps_n_nm`'s replay magnitude actually fall? — YES, to exactly zero

A/B on the **identical compiled `(T,R)`**, changing only the observable/shock map. This is an exact
emulation of the pre-fix device because `T` and `R(:,1:92)` are proven identical. `[stated]`

| statistic | **BEFORE** (`u_meas_rep ← eps_n_nm`) | **AFTER** (`u_meas_rep ← eps_u_meas`) |
|---|---|---|
| replay-implied `sd(eps_n_nm)` | **0.092602 = 19.09× declared 0.004852** | **0.000000000000 = 0.0000×** |
| replay-implied `max\|eps_n_nm\|` | **0.190738 = 39.31× declared** | **0.000000000000 = 0.0000×** |

`eps_n_nm` is no longer a control shock at all, so its replay value is exactly zero, not merely
smaller. **The 19–39 s.d. defect is eliminated, and the report's before/after figures are confirmed
to 4 significant figures.**

**The burden transferred, honestly.** `eps_u_meas` now carries the residual, and it is large and
persistent: `[stated]`

```
level sd = 4.8063 pp (7.32x its declared 0.6569)   AR(1) = 0.9992
innovation sd @rho_af=0.90 = 0.6569 pp (1.00x)     sd(diff) = 0.4473
mean = -1.2961 pp                                   max|.| = 9.4806 pp
```

That is a **persistent, biased misfit** of the measurement mapping, not survey noise. The `.mod`
comment says so explicitly, which is correct: the implementer ran a local-level identification on
ABS 6202 and got `gamma1(diff)` **positive** at both windows (+0.054 over 193 q, +0.031 over 80 q),
so `sigma_meas = 0` — no identifiable quarterly-frequency survey noise. **The shock must never be
described as "ABS survey measurement error" in the paper or the register.** `[stated, quoted from
dynare/a_meas_shock_design.txt; I did not re-run the estimator]`

### 2.5 ★ One report claim needs a precision correction

The A report says the production replay's "state path is now **exactly** the legacy10 state path".
My own measurement: `[stated]`

```
max|y0_production - y0_legacy10|                            = 5.140e+00
argmax                                                      = u_meas_rep   (|d| = 5.1396)
max|y0_production - y0_legacy10| EXCLUDING the u_meas_rep row = 1.791e-12
```

The claim is **right in substance and slightly overstated in form**: the `u_meas_rep` row itself of
course differs (it now carries the data value), and the remaining 409 rows agree to **1.8e-12**, the
linear-solve tolerance, not to exactly 0. The block-triangularity argument holds. `max|state|` at the
jump-off rose **63.1905 → 69.1412**, and the production value now equals the legacy10 value exactly.

### 2.6 What it costs — regenerated and confirmed

`forecast_backtest_mh.m` re-run by the verifier; `results_forecast_eval_mh.csv` reproduces the
implementer's file with **only the generation timestamp differing** — every RMSE and ratio is
identical. `[stated]`

| variable | h=1 | h=2 | h=4 | h=8 |
|---|---|---|---|---|
| `u_meas_rep` RMSE **before** | 0.7818 | 1.7719 | 3.0348 | 1.8437 |
| `u_meas_rep` RMSE **after** | **0.7108** | **1.3182** | **2.0927** | **1.3370** |
| change | **−9.1 %** | **−25.6 %** | **−31.0 %** | **−27.5 %** |
| `i_au` change | +28.9 % | +51.8 % | +25.7 % | +3.8 % |

Aggregate: model beats RW **8/20 → 7/20**, beats AR(1) **5/20 → 5/20** (the 7/20 figure is printed
by the regenerated artifact and I reproduced it). All sixteen legacy A/B cells now read **+0.0 %**,
the block-triangularity consequence.

**The published baseline moves materially.** The pre-fix URATE baseline fell to **3.13 pp** within a
year and sat near 3.2 — below anything Australia has recorded since the early 1970s, and a direct
consequence of a 19× employment shock decaying through the employment block. The post-fix path is
**4.18 → 4.16 → 4.40 → 5.00 → 5.28 → 5.31 → 4.85 pp** at T, T+1, T+2, T+4, T+6, T+8, T+12
(reproduced first-hand). GDP growth, CPI and cash all shift too. **This is a publication-visible
baseline revision, not a cosmetic fix, and that is why the landing is provisional.** `[stated]`

---

## 3. ★ THE URATE FAN QUESTION — answered explicitly

### `urate_fan_cleared = false`

The measurement shock does **not** let the URATE density fan pass STOP-7. Reconstructed by the
verifier in `dynare/v_stop7_before.m` — same replay, same `forecast_shock_scale('replay_af')`, same
`forecast_fan_var`, same `read_oos_rmse`, same `c_v = median_h(cells)` as `run_forecast.m:181–191`.
Band is **[0.67, 1.50]** at h = 1/2/4/8. `[stated]`

| series | **BEFORE** h=1/2/4/8 | **AFTER** h=1/2/4/8 | verdict |
|---|---|---|---|
| CPI inflation | 0.71 0.90 1.13 1.26 | **0.73 0.91 1.11 1.30** | PASS → PASS |
| Cash rate | 1.11 1.13 0.91 0.91 | **1.33 1.08 0.86 0.93** | PASS → PASS |
| **Unemployment rate** | 1.13 0.89 0.84 **2.06** | **1.17 0.84 0.87 2.47** | **FAIL → FAIL, and worse at h = 8** |

`c_u` moves 1.1451 → 1.1221. `n_stop7_fail` stays at **1**, so `run_forecast.m`'s
`assert(n_stop7_fail < 2)` still passes and the round is not blocked *by STOP-7* — but the URATE fan
remains **SUPPRESSED** by the pre-registered branch at `run_forecast.m:275`.

*(Reconciliation note for anyone re-running this: emulating the "before" arm on the 93-shock model
requires zeroing `eps_u_meas`'s fan scale. It is uncontrolled in that arm, and `forecast_fan_var`
gives every uncontrolled shock its declared stderr, which adds exactly 0.6569² to `Var(u_meas_rep)`
at every horizon — once only, since `u_meas_rep` is a leaf. Without that correction the h=8 model sd
reads 3.3740 instead of the true pre-fix 3.3094 and the profile reads 1.25/0.83/0.74/1.76. The
corrected emulation reproduces the implementer's before-table exactly.)*

### 3.1 What remains, and ★ a correction to the report's reason

The measured inputs: `[stated]`

```
OOS RMSE u_meas_rep (pp) h=1/2/4/8 : 0.7108  1.3182  2.0927  1.3370   <- NON-monotone (h=8 below h=4)
model sd (pp)          h=1/2/4/8 : 0.7397  0.9837  1.6305  2.9451   <- monotone, as it must be
cells = RMSE/sd                  : 0.9609  1.3400  1.2835  0.4540
ratios = median(cells)/cells     : 1.168   0.837   0.874   2.472
```

**The A report claims STOP-7 is "unsatisfiable for URATE by any shock respecification". That claim
is too strong, and I am recording the correction rather than adopting it.** Two things are true and
one is not:

1. **TRUE, and it is the important part.** A common rescale of every shock's s.d. is **exactly
   inert** in STOP-7, because the ratio is `median_h(cells)/cells(h)` and a common factor cancels in
   both. Verified numerically: at ×0.5, ×1, ×2 and ×10 the ratio profile is identical to all four
   printed digits (1.1678 / 0.8374 / 0.8743 / 2.4719). **Declaring a different stderr is not a
   lever.** `[stated]`
2. **TRUE, and decisive for this design.** The one lever a *measurement* shock has is its own
   magnitude, and because `u_meas_rep` is a leaf that lever adds a **constant-in-h variance floor**.
   I swept it over σ ∈ [0, 20] pp at 0.0001 resolution: **no value passes.** As σ grows the h = 8
   cell repairs (2.47 → ≈1.00) but h = 1 blows through the ceiling (1.17 → 1.86 > 1.50) and h = 4
   falls through the floor (0.87 → 0.63 < 0.67). `[stated]`
3. **NOT TRUE as stated.** The *feasible set* over admissible fan shapes is **non-empty**. Searching
   all non-decreasing model-sd profiles (the only structural restriction a linear state-space
   forecast variance imposes) against the measured RMSE profile, 152 469 of 6.94 M grid points pass.
   Feasibility requires **sd(8)/sd(4) ≤ 1.427** — the model is at **1.806** — together with
   sd(1)/sd(4) ∈ [0.241, 0.758] (at 0.454) and sd(2)/sd(4) ∈ [0.442, 1.000] (at 0.603). `[stated]`

**The correct statement is therefore narrower and more useful than the report's:** STOP-7 for URATE
fails on the *shape* of the fan, not its scale; the binding requirement is that the h = 4 → h = 8
fan-width growth fall from 1.81× to at most 1.43×; and **no measurement shock can deliver that**,
because a leaf shock can only add a flat variance floor, which repairs h = 8 at the cost of h = 1
and h = 4. The lever, if the principal wants a URATE fan, is the persistence mix of the *structural*
shocks feeding `−100·ln_n_level + lfp_gap`, a per-horizon `c`, or a different acceptance statistic —
**not** a different measurement-shock design and **not** a different declared stderr.

### 3.2 Do not overstate the fix

The measurement shock improves unemployment OOS accuracy at **every** horizon (−9 % to −31 %) and
frees `eps_n_nm` completely. It does **not** clear the URATE fan, and the h = 8 STOP-7 ratio gets
**worse** (2.06 → 2.47) because accuracy improved faster than fan width shrank, widening the shape
mismatch. STOP-7 measures shape agreement, not accuracy. Both statements are true simultaneously and
neither should be quoted without the other.

**STOP-8 is unchanged and still fires** (raw GDP-growth 80 % width at T+1 = 13.18 pp vs the 11.63 pp
model-free bound), so the unconditional round remains BLOCKED for reasons that predate and are
unaffected by this change.

---

## 4. Item B — commodity → CPI pass-through: deferred, and what it means for COMFX

### 4.1 Deferral verified

`phi_pc` occurs **0 times** in `dynare/au_pac.mod` and 3 times in the untracked measurement variant
`dynare/au_pac_b2erpt.mod`. `omega_pc = 0.2162` and `b_sr_pm = 0.5494` are at their committed
values. Nothing landed. `[stated]`

The B pass independently cross-validated item A: its `ERPTLAG=0` builds reproduced
`max|eig| = 1.000000 / 1.087599 / 2.216785`, `pi_au` Q1 `+0.11163`, `s_gap` Q1 elasticity
`−0.018837` and `s_gap` peak `−4.2112 % @Q13` on the modified `au_pac.mod`. That is an independent
second measurement of item A's spectrum-neutrality, from an agent that had no stake in it.

### 4.2 What was ruled

- **The flip is 100 % the FX route.** An exact, self-asserting GE decomposition gives
  `∂pi_au(Q1)/∂e_level(Q1) = +0.095601` pp/pp, constant to 6 dp across four `beta_s_news` settings;
  **86 %** of it runs `b_sr_pm → pi_m_ne → omega_pc → pi_c → pi_au_core`.
- **"The model's ERPT is too fast" is CONFIRMED, but only downstream of the border.** A fresh 8-lag
  distributed lag on this repo's own data gives `g_0` = **0.5027** (full, t = −17.06) and **0.4815**
  (1993Q2+, t = −12.99), so the committed `b_sr_pm = 0.5494` is **not rejected** at 1.6–1.8 HAC se.
  The consumer-price impact ERPT of 0.0956 sits **5.6 σ** (full) / **14.6 σ** (1993Q2+) above the
  data. The defect is one term: `pi_c` applies the **long-run I-O import cost share
  `omega_pc = 0.2162` contemporaneously, with zero distribution lag.**
- **The remedy is designed, gate-safe, and still deferred.** A Koyck pipeline (`phi_pc`, LR- and
  SS-preserving) silences K6 in all three regimes and *improves* HYBRID headroom
  0.000444 → 0.000461, monotonically. It nonetheless **fails §5.18 T3** (new parameter, new state,
  new equation), moves the R0 monetary→CPI pin −19.1 % and full-MCE −28 %, shifts three trough
  quarters, and forces a belief-VAR decision. **DEFER is the right call.**

I confirmed the empirical figures are faithfully transcribed from
`data/pac_blocks/results_cpi_erpt_timing.txt` (0.5027 / t −17.06; 0.4815 / t −12.99; LP headline CPI
1993Q2+ impact +0.0290 / t +3.70 / N 130). `[stated]` I did not re-estimate them.

### 4.3 ★ What this implies for the COMFX verdict — the conditional in the task does NOT hold

The task asked me to record, *if the CPI work concluded K6 encoded an unverified prior*, what that
implies for the COMFX verdict as a separate future question.

**It did not so conclude, and I will not manufacture the implication.** The B pass ran the test that
could have overturned K6 — a local projection of AU consumer-price inflation on the world US$
commodity surprise, the exact empirical counterpart of `eps_pcom`, with the AUD free to appreciate
endogenously — and got an **impact response of +0.0290 %/q per pp, HAC t = +3.70** on headline CPI
in the decisive 1993Q2+ window (+0.0303, t = +3.79 full sample). A *negative* impact CPI response,
which is what COMFX activation produces (−0.0074), is rejected at **4.6–5.0 σ**.

**K6 encodes a verified prior. COMFX stays dead on K6. §5.20's disposition survives this pass
intact, and §4.3 stays NOT CLOSED, impact-only.**

What *has* changed is the **status of the blocker**, and this is the genuinely new content for the
COMFX file. Before this pass, "COMFX flips the CPI pin" was a measured fact with no named mechanism.
It now has one: the flip is 86 % a single contemporaneous term in `pi_c`, and under the Koyck
pipeline K6 **goes silent in all three regimes** (`pi_au` Q1 `+0.0588 / +0.0592 / +0.0660`).

**That does not revive COMFX**, for three reasons that must travel together with the observation:

1. K3 (the Q4 elasticity constraint) is **untested** under the fix.
2. `rho_rp_com` remains **UNIDENTIFIED** (§5.20; HAC se 0.20–0.41), so the block's persistence has
   no empirical anchor regardless of what happens to K6.
3. The fix itself is unlanded and needs sign-off, so conditioning a COMFX revival on it would stack
   two unratified changes.

The correct future framing is: **§5.20's "separate, larger project" is now a scoped work item, not
a gesture.** COMFX may be *re-examinable* after the CPI-timing fix lands and K3 is re-tested — but
that is a new adjudication with its own criteria, not a reopening of §5.20, and **the default stays
OFF until it happens.** Do not re-propose COMFX on the strength of this paragraph alone.

### 4.4 One item flagged for the record

The B pass also found that the committed pin `10% eps_pcom: pi_au peak +0.112 @Q1` is ~100 % the two
`delta_*_pcom` legs, one of which (`delta_energy_pcom`, t = 1.85) is insignificant and estimated on
seasonally-contaminated Original data — the pin is real but thinly founded — and that at COMFX = 0
the model is 2.26 σ **too small** on that same impact response. The model errs in both directions at
impact and the pin survives by cancellation. Logged, not acted on.

---

## 5. Documentation sweep and PDF rebuild

**A published number did change** — the exogenous-shock count — so I swept `documentation/rdp/` and
rebuilt once.

### 5.1 Model dimensions: 92 → 93 exogenous shocks

`M_.exo_nbr` measured at **93** (was 92); the declared `varexo` token count is 93 including the
BEVERIDGE-gated `eps_v`. Corrected in **seven** places: `main.tex:17` (abstract),
`sections/S01_intro.tex:37`, `sections/S02_overview.tex:286`, `sections/S07_labour.tex` (the
`405/92/657` core-dimensions claim), `sections/S12_conclusion.tex` (body + header comment; the
header also carried a stale **668** parameter count against the body's 657, now reconciled), and
`appendix/B_equations.tex:75`. `[stated]`

### 5.2 A new documented equation

`u_meas_rep` had **no numbered equation** in the paper, yet now carries a declared shock. I added
`\label{eq:umeasrep}` in `sections/S07_labour.tex` with the leaf property, the pp units class, the
declared 0.6569, the 19.1× motivation, and the explicit statement that the residual is **misfit, not
survey error** (with the `gamma1(diff) > 0` evidence). `sections/S02_overview.tex` cross-references
it.

### 5.3 OOS appendix and tables — the pre-existing ρ_af = 0.50 debt is now cleared too

`appendix/G_oos.tex` and both OOS tables were already flagged **"!! STALE AS OF 2026-07-27 !!"**
(cells measured at the superseded ρ_af = 0.50) and carried a reader-visible vintage warning. I
regenerated both tables from freshly re-run sources (`forecast_backtest_mh.m`, `D26_oos_harness.m`)
and rewrote the appendix. This closes register §1 owed item **(e)**.

Substantive changes to what the paper now says: `[stated]`

- Quarterly: RW **7/20**, AR(1) **5/20**; legacy-4 **7/16** and **5/16**.
- **The model no longer shows any apparent unemployment win.** RW ratios are 1.82 / 2.10 / 2.25 /
  1.10 at h = 1/2/4/8; the old h = 8 "win" of 0.90 is gone, which is consistent with the appendix's
  own prior diagnosis that it was an `eps_n_nm` add-factor artefact.
- **The ρ_af = 0 sensitivity has reversed sign in interpretation.** It used to *improve* h = 8; it
  now makes every horizon much worse (RMSE 4.32 / 3.99 / 1.49 / 2.67). With a dedicated measurement
  residual the persistent add-factor is *carrying* the unemployment forecast. Stated explicitly in
  both the appendix and the regenerated artifacts.
- **The comparability section now has a trivial answer**: all sixteen legacy cells are +0.0 %.
- Annual: RW **3/9**, AR(1) **2/9** (was 1/9 and 0/9).
- The appendix now records the STOP-7 URATE suppression and its profile.
- Both tables and the appendix carry a **PROVISIONAL** banner: the underlying `.mod` edit is
  uncommitted, and if the landing is rejected these must be reverted with it.

### 5.4 `check_moments` figures in S04

`sections/S04_supply.tex` cited `std(yhat_au) = 2.1697 ≈ std(yhat_nonfarm) = 2.1628`, farm weather
+0.0069, farm-gap std 7.96. Refreshed to **2.6492 / 2.6387 / 0.0104 / 8.13** with the provenance
split written into the file: **(i)** the committed `check_moments_report.txt` predated the current
132-obs/2026Q1 panel — pre-existing staleness, which alone moves 2.1697 → 2.6124 — and **(ii)**
`check_moments.m` draws `randn(ne,1)` per period, so `ne` 92 → 93 shifts the fixed-seed stream,
moving 2.6124 → 2.6492 (+1.4 %, Monte-Carlo noise, not a dynamics change). The qualitative claim is
unchanged. The larger raw `git diff` on that report — including its **data** column
(`i_au` data sd 0.5049 → 0.1239, which this change cannot cause) — is pre-existing staleness.

### 5.5 PDF

`documentation/rdp/build.sh` run once after the final edit:

```
Build successful: /Users/davidstephan/Documents/AUSPAC/documentation/rdp/main.pdf
grep -ic 'undefined|multiply.defined' on the fresh build log -> 0
```

**Zero undefined references.** `[stated]`

---

## 6. Stale claims I found and fixed in code that PRINTS into published artifacts

These were not in either implementer's report and are a real defect class: **regenerated artifacts
were making false statements about the model.** All are string/comment fixes with no numerical
effect; each affected file was re-run afterwards and its artifact regenerated. `[stated]`

| file | what it printed | fixed to |
|---|---|---|
| `dynare/forecast_backtest_mh.m:107` | `results_forecast_eval_mh.txt` header: *"controlled by eps_n_nm (R(u_meas_rep,eps_n_nm)=-64.4)"* | prints the live `R(u_meas_rep,eps_u_meas)` and the leak bound, self-asserting |
| `dynare/forecast_backtest_mh.m:175` | *"The 11th shock (eps_n_nm) ... re-attributes every uncontrolled state from t=2 onward"* | states the block-triangular property and keeps the old behaviour as history |
| `dynare/forecast_backtest_mh.m:151` | a **broken sentence** left by the landing edit (*"The u_meas_rep / is largely the rho_af^h*uT transient..."*), and a claim now sign-reversed | rewritten; the ρ_af = 0 sign reversal is now stated |
| `dynare/D26_oos_harness.m:297,331` | *"controlling shock is eps_n_nm ... zero impact on the other ten observables"* (which was false even then) | `eps_u_meas`, with the leaf property stated — now actually true |
| `dynare/forecast_obsmap.m:6` | header docstring still said *"controlled by eps_n_nm"* | corrected |
| `dynare/run_forecast.m:9`, `d_rho_af_oos_sweep.m:18`, `forecast_backtest_mh.m:37,41` | stale `u_meas_rep<-eps_n_nm` comments; one assert **message** that no longer described its own test | corrected; the assert now tests `B11(end,end) == 1` exactly |
| `dynare/s2_proof_oneorigin_u_obs.m:68` | asserted on the `eps_n_nm` loading as if it were the production instrument | annotated as a historical S2 proof; assert retained (it is still a true model property) and its message corrected |

---

## 7. Files touched this pass, and the tree state

**Modified by the implementers (item A), verified by me:**
`dynare/au_pac.mod`, `dynare/forecast_obsmap.m`, `dynare/run_forecast.m`,
`dynare/forecast_backtest_mh.m`, `dynare/D26_oos_harness.m`, `dynare/d_rho_af_oos_sweep.m`,
`dynare/run_ops_layer.m`, `dynare/check_moments_report.txt`,
`dynare/results_forecast_eval_mh.{csv,txt}`.

**Modified by the verifier this pass:** the seven stale-string sites in §6;
`documentation/rdp/{main.tex, preamble-adjacent sections}` — specifically
`sections/{S01_intro,S02_overview,S04_supply,S07_labour,S12_conclusion}.tex`,
`appendix/{B_equations,G_oos}.tex`, `tables/tab_oos_{quarterly,annual}.tex`,
`documentation/rdp/main.pdf`, and `research/open project issues.md`.
**Restored to HEAD:** `dynare/CURRENT_IRF_PINS.txt` (regeneration was numerically byte-identical;
only a cosmetic vintage label differed).

**New untracked verifier scripts:** `dynare/v_final_verify.m`, `dynare/v_stop7_before.m`.

**NO commit, NO stash, NO push, NO branch was made. The tree is left DIRTY, deliberately.**

---

## 8. Owed at commit time

1. **Human commit.** Nothing here was committed.
2. **★ The four-leg Tier-3 (`dynare/aux/check_tier3_sync.sh`) on the resulting clean tree.** It
   git-mutates the tree so it cannot run before the commit. **LOAD-BEARING this cycle**, unlike the
   last two: a model equation changed (`u_meas_rep`), an exogenous variable was added, and a
   declared stderr was added. Last full PASS 9/9 at `4e3d4db`.
3. **Principal sign-off on item A's trade**, before or with the commit: unemployment OOS RMSE
   −9 %/−26 %/−31 %/−27 % against cash-rate OOS RMSE +29 %/+52 %/+26 %/+4 %, RW-beat 8/20 → 7/20,
   and a publication-visible URATE baseline revision (3.13 pp → ~5.3 pp at T+8). If the answer is
   no, the RDP edits in §5 and both OOS tables revert with it.
4. **The CPI-timing item's four-step scope** (§4.2 and register §4.8) — estimate `phi_pc` by
   minimum distance with the full joint HAC covariance, settle the belief-VAR regen, full
   `repin_irf` + RDP resweep, re-run `diag_sgap_loop.m` and give the principal **notice** that the
   `alpha_s_pi = 0.01` closure's evidence base has moved in the safe direction. **Notice, not a
   reopening.**
5. **`eps_n_nm`'s shock-group taxonomy** — it is the only labour-block shock in `'Private demand'`
   while every other labour innovation sits in `'Supply/prices'`. Not required by this fix; logged
   for separate sign-off because moving it changes published OPS decompositions.
6. **`run_ops_layer.m`'s `grp` struct is a hand-maintained mirror of the `.mod` `shock_groups`
   block and is already out of sync with it** (missing `eps_lfpstar`, `eps_hstar`, `eps_prop`,
   `eps_fw`, `eps_pfuel`, `eps_tot_perm`, and the Commodity/FX permanents), so its printed
   `GROUP SUM` silently omits them. It should be generated from `M_.exo_names` plus the `.mod`
   groups. Commented, not fixed — it changes a published number.

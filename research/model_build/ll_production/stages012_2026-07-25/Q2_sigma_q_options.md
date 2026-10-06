# Q2 — `sigma_q` metric ambiguity: quantified options menu

**Role:** SIGMA_Q QUANTIFIER (math/structure), Stage 1.
**Date:** 2026-07-25. **Repo state at run:** `main` @ `e6cfa91`, tree clean; no tracked file edited.
**Scope:** quantify, do not decide. Nothing here is a recommendation and nothing may be landed
from this document — see §7 (Landing constraint).

**Parked flag being quantified:** `dynare/au_pac.mod:1066`, `sigma_q = 0.0042` (status IMPOSED),
pinned by the sustained-gap inversion `sigma_q = LR*(1-lambda_q)/25`, `LR* = 0.3250 %`. The named
alternative is the shock-IRF trough metric (live pin `-0.3694 %`; belief companion reaches only
`~-0.19 %`, ~51 %).

All MATLAB in `research/model_build/ll_production/stages012_2026-07-25/scratch_q2_*.m`; raw logs `q2_*.log` in the same
directory. Every counterfactual is an **in-memory `M_.params` override** — no `.mod` numeral was
touched and the tree is clean.

---

## 0. Headline numbers (all reproduced from source this session)

| Object | Value | Class |
|---|---|---|
| Sustained-gap LR at `sigma_q = 0.0042` | **0.324977 %** | [stated] — reproduced |
| Inversion at `LR* = 0.3250 %` | **0.00420030** | [stated] — reproduced |
| Belief-companion monetary trough at 0.0042 | **-0.188429 % @Q5** | [stated] — reproduced |
| Live REGIME=0 trough (pin) | **-0.3694 % @Q8** | [stated] — reproduced bit-exact |
| Trough ratio | **51.00 %** | [stated] |
| Trough-matching `sigma_q`, **frozen** live target | **0.00827053** (1.969×) | [stated] |
| Trough-matching `sigma_q`, **fixed point** (live target moves) | **0.00799017** (1.903×) | [stated] |
| Sustained-gap LR implied by the fixed point | **0.61824 %** (+90.2 %) | [stated] |
| `max|eig(T)|`, REGIME=0, every candidate 0.0042–0.0090 | **1.0000000000**, 0 explosive | [stated] |
| `max|eig|`, REGIME=2, every candidate 0.0042–0.0120 | **1.0876**, `n_exp = nfwd = 3` | [stated] |
| REGIME=1 (full-MCE) | `sigma_q` **completely inert** | [stated] |
| **`lambda_companion` (the `kappa_w` calibration basis) at the fixed point** | **0.05662** vs 0.09800 (**-42 %**) | [stated] |
| **`kappa_w · lambda` at the fixed point, `kappa_w` frozen** | **19.91** vs target 34.32 (Leg D ±1 %) | [stated] |

---

## 1. Verification of the two numbers from source (Task 1)

### 1.1 The sustained-gap inversion — reproduces exactly

Units chain from `A1_sigma_q_iv_design.md` §1.4, re-derived and re-checked:

```
au_irate = cash/4          =>  100bp p.a.  ==  0.25 in b_i_gap units   [stated, data/build_dataset.m:86]
b_yhat_nm is FRACTION class, b_i_gap is PERCENT class
LR belief gap (%) per sustained 100bp  =  100 * sigma_q * 0.25 / (1 - lambda_q)  =  25*sigma_q/(1-lambda_q)
```

With `lambda_q = 0.6769` (`au_pac.mod:1065`):

- `LR(0.0042) = 25 × 0.0042 / 0.3231 = 0.324977 %` — matches the in-file "~-0.33 %" and the
  documented `LR* = 0.3250 %`. **Reproduced.**
- Inversion `sigma_q = 0.3250 × 0.3231 / 25 = 0.00420030` — the committed `0.0042` is this number
  rounded to 2 s.f. **Reproduced.**

### 1.2 The trough ratio — reproduces to 0.7 %

I rebuilt the 9-state belief companion **from the `au_pac.mod` belief-block equations directly**
(states `b_yhat_nm, b_q_m_gap, b_yhat_nmk_gap, b_yhat_dw_gap, b_i_gap, b_pi_au_gap, b_u_gap,
b_yhat_us, b_g_gap`, in model units with the explicit `100*b_u_gap` bridge), not from the pilot's
Python. `eps_i` normalised to a 0.25 impact on `b_i_gap`:

- Companion trough `= -0.188429 % @Q5` (Q1 = impact). A1 §4(G) reports `-0.1897 @4`; the 0.7 %
  and one-quarter difference is horizon indexing plus the pilot's estimator-vintage weights (A1
  labels the pilot "indicative only"). **Reproduced within tolerance.**
- Live comparator: my REGIME=0 exact `T,R` run reproduces `CURRENT_IRF_PINS.txt` **bit-exact** —
  `yhat_au -0.3694 @Q8`, `ln_Q -0.4074 @Q9`, `s_gap -0.674 @Q6`, `u_gap +0.1127 @Q7`,
  `pi_au -0.0640 @Q4`, `piQ -0.0875 @Q4`, `pi_w -0.1275 @Q5`, `pi_c -0.0815 @Q4`,
  `i_10y +0.019 @Q2`, `d2y_gap -0.182 @Q9`. **Baseline verified.**
- **Ratio = 0.188429 / 0.3694 = 51.00 %.** A1's "~51 %" **confirmed.**

### 1.3 The rebuilt companion IS the production companion — three independent checks

This matters, because everything in §2–§5 is computed on it.

1. **PV h-vector literals.** `h = (1-beta)·e'·(I - beta·Phi)^{-1}·Phi` on my companion reproduces
   the committed `au_pac.mod` literals **to all 12 printed decimals** for `pv_u_gap` (L2685),
   `pv_i` (L2869), `pv_i_uip` (L2904) and `pv_r_lh_gap` (L2829) — every state, every object. (The
   single exception is `pv_i_uip`'s `b_yhat_us` entry, which carries the subtracted US leg my
   9-state block does not contain.)
2. **`kappa_w` calibration basis.** The exact-Lyapunov slope of `pv_u_gap` on `u_gap` on my
   companion gives `lambda_exact = 0.09800361`, `corr = 0.665915` — **identical to
   `dynare/aux/kappa_w_lambda_cache.txt`** (`lambda_companion = 0.09800361`, `lambda_corr =
   0.665915`).
3. **`max|eig(Phi)| = 0.945000`** (the `rho_dw` root), invariant in `sigma_q`.

[stated] — the object being perturbed below is the production belief companion, not a proxy.

### 1.4 The exact trough-matching `sigma_q` — two answers, and the second is the right one

The naive calculation holds the live target fixed at `-0.3694`. But **the live trough is itself a
function of `sigma_q`** (the belief states reach the live model through the `pv_*` legs), and it
moves the *wrong* way: raising `sigma_q` makes the live monetary trough **shallower**.

| Definition | `sigma_q` | multiple of 0.0042 | companion trough | live trough at that value |
|---|---|---|---|---|
| naive (live target frozen at -0.3694) | **0.00827053** | 1.969× | -0.36940 % | **-0.356069 %** (overshoot) |
| **fixed point** (companion trough == live trough at the same `sigma_q`) | **0.00799017** | 1.903× | **-0.356988 %** | **-0.356988 %** |

**State the fixed point, 0.00799017, as "the trough-matching value".** The naive 0.00827053
does not actually match anything — at that value the live trough has already moved to -0.35607.
[stated] — bisection to 1e-9 on the exact REGIME=0 state space.

**Regime caveat on the trough metric.** The trough target is not unique: the pins give
`yhat_au` troughs VAR `-0.3694` | MCE `-0.4104` | HYBRID `-0.4149`. Measured this session:

- **REGIME=1 (full-MCE): `sigma_q` is completely inert** — `yhat_au -0.4104 @Q7`, `ln_Q -0.4934
  @Q10`, `s_gap -0.594 @Q3`, `u_gap +0.0578 @Q6`, **bit-identical at `sigma_q` = 0.0042 / 0.00799
  / 0.0090 / 0.0120**. Under REGIME=1 all `PVMODE_*` = 1, the `@#if` belief block at L1925 is not
  declared, and `sigma_q` does not exist in the model. **The MCE trough cannot be matched by
  `sigma_q` at any value.** [stated]
- **REGIME=2 (HYBRID): near-inert** — `yhat_au -0.4149 → -0.4127` (+0.5 %) and `ln_Q -0.5579 →
  -0.5648` (-1.2 %) between 0.0042 and 0.00799. [stated]

So the trough metric is **only** definable against the REGIME=0 target, and it is not
regime-invariant. The sustained-gap metric, by contrast, is a belief-internal object and is
identical in every regime the belief block exists in.

---

## 2. The CHANGE case as a counterfactual (Task 2)

Method: `dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast`, then per candidate set
`M_.params(sigma_q)`, rebuild `dynamic_g1` at `oo_.dr.ys`, form `T = -(J0\Jm1)`, `R = -(J0\Jexo)`
— the exact `repin_irf.m` recipe. Steady state is unaffected (all belief gaps are 0 at SS):
`assert_ss_resid` returns **4.441e-16 at every candidate**. Forward regimes via `resol`.

### 2.1 Stability

| Regime | metric | 0.0042 | 0.0059 | 0.00799 | 0.00827 | 0.0090 | 0.0120 |
|---|---|---|---|---|---|---|---|
| 0 (VAR) | `max|eig(T)|` | 1.0000000000 | 1.0000000000 | 1.0000000000 | 1.0000000000 | 1.0000000000 | — |
| 0 | `#|eig| > 1+1e-6` | 0 | 0 | 0 | 0 | 0 | — |
| 2 (HYBRID) | `max|eig|` / `n_exp` vs `nfwd` | 1.0876 / 3=3 | 1.0876 / 3=3 | 1.0876 / 3=3 | 1.0876 / 3=3 | 1.0876 / 3=3 | 1.0876 / 3=3 |
| 1 (full-MCE) | `max|eig|` / `n_exp` vs `nfwd` | 2.21679 / 11=11 | 2.21679 / 11=11 | 2.21679 / 11=11 | 2.21679 / 11=11 | 2.21679 / 11=11 | 2.21679 / 11=11 |

**Stability is not a constraint here.** `sigma_q` is a backward-block parameter; it touches no
forward root. `resol` returns `info = 0` throughout. The REGIME=1 `max|eig| = 2.21679` matches the
memory note that the gate went 2.058 → 2.217. [stated]

### 2.2 REGIME=0 headline pin deltas

Baseline = `CURRENT_IRF_PINS.txt` (reproduced exactly). 100bp `eps_i` = 0.25.

| Pin | 0.0042 (=pin) | 0.0059 | **0.00799 (fixed pt)** | 0.0090 | Δ at fixed pt |
|---|---|---|---|---|---|
| `yhat_au` trough | **-0.3694 @Q8** | -0.3638 @Q8 | **-0.3570 @Q8** | -0.3537 @Q8 | **+3.4 % shallower** |
| `ln_Q` trough | **-0.4074 @Q9** | -0.3981 @Q9 | **-0.3879 @Q8** | -0.3840 @Q8 | **+4.8 % shallower, Q9→Q8** |
| `u_gap` peak | +0.1127 @Q7 | +0.1123 | **+0.1118 @Q7** | +0.1116 | -0.8 % |
| `pi_au` peak | -0.0640 @Q4 | -0.0665 | **-0.0696 @Q4** | -0.0711 | **+8.8 % deeper** |
| `piQ` peak | -0.0875 @Q4 | -0.0908 | **-0.0949 @Q4** | -0.0969 | +8.5 % deeper |
| `pi_w` peak | -0.1275 @Q5 | -0.1439 @Q5 | **-0.1674 @Q6** | -0.1794 @Q6 | **+31.3 % deeper, Q5→Q6** |
| `pi_c` peak | -0.0815 @Q4 | -0.0849 | **-0.0890 @Q4** | -0.0909 | +9.2 % deeper |
| `d2y_gap` peak | -0.1820 @Q9 | -0.1828 | **-0.1837 @Q9** | -0.1841 | +0.9 % |
| `wealth_gap` peak | -0.8443 @Q16 | -0.8478 @Q15 | **-0.8521 @Q15** | -0.8539 | +0.9 %, Q16→Q15 |
| `ln_c_level` peak | -1.7750 @Q20 | -1.7445 @Q19 | **-1.7083 @Q19** | -1.6931 @Q18 | -3.8 % |
| `ln_N` peak | -0.1348 @Q8 | -0.1339 | **-0.1327 @Q8** | — | -1.6 % |
| `yhat_nm` peak | -0.1575 @Q4 | -0.1573 | **-0.1571 @Q4** | -0.1570 | -0.3 % |
| `dln_ib` peak | -0.2646 @Q4 | -0.2645 | **-0.2643 @Q4** | — | -0.1 % |

Non-monetary shocks are near-inert: `10% eps_pcom → yhat_au +0.2461 → +0.2516 @Q39`, `ln_Q
+0.5993 → +0.6032 @Q43`, `s_gap -4.211 @Q13 → -4.332 @Q14`; `1pp eps_q_us → yhat_au +0.042957 →
+0.042956 @Q4`; `1pp eps_g → yhat_au` invariant to 6 s.f. [stated]

**The direction is the awkward one.** Doubling `sigma_q` to match the trough makes the *live*
trough **shallower**, not deeper — the metric is self-defeating at first order. What it does
instead is rotate transmission from quantities into **prices**: wage inflation deepens 31 %,
CPI/deflator ~9 %.

### 2.3 Two headline pin lines would **flip sign** under `repin_irf.m`'s reporting convention

`repin_irf.m` reports `s_gap` and `i_10y` with `pk` = **abs-max over 200 quarters**, not a
windowed trough (verified at `repin_irf.m:67-70`). Both series have a late opposite-signed lobe
that grows with `sigma_q` and overtakes the early extremum:

| `sigma_q` | `s_gap` @Q6 | `s_gap` abs-max | `i_10y` @Q2 | `i_10y` abs-max |
|---|---|---|---|---|
| **0.0042** | **-0.6741** | **-0.6741 @Q6** | **+0.0191** | **+0.0191 @Q2** |
| 0.0050 | -0.6679 | **+0.6725 @Q18** | +0.0191 | **-0.0194 @Q12** |
| 0.0059 | -0.6610 | +0.7564 @Q18 | +0.0191 | -0.0216 @Q12 |
| 0.00799 | -0.6449 | **+0.9371 @Q18** | +0.0191 | **-0.0268 @Q11** |
| 0.0090 | -0.6371 | +1.0179 @Q17 | +0.0191 | -0.0291 @Q10 |

Crossover is between 0.0042 and 0.0050 for both (≈0.0045–0.0046). The **economics** are milder
than the pin line suggests — the Q6 FX trough only shallows 4 %, and the `i_10y` impact is
literally unchanged — but the *published pin string* would change from `s_gap peak -0.674% @Q6`
to `s_gap peak +0.937% @Q18` and from `i_10y peak +0.019 @Q2` to `i_10y peak -0.027 @Q11`.
Anything citing those pins (paper §7/§11, the regime tables) would need re-reading, and the
crossover is a **reporting-convention artefact sitting on top of a real amplification** of the
UIP late lobe (via `pv_i_uip`'s +3.54 `b_yhat_nm` loading). [stated]

### 2.4 CAVEAT — this is the FIRST-ORDER effect only, and it is not a bound

**Stated explicitly, as required.** The `h_pac_*` PV weights and the five `pv_*` literals were
generated under `sigma_q = 0.0042` from the frozen companion vintage
(`dynare/aux/build_pv_var.m`, `regen_hpac.m`, `aux/aux_*.mod`). Overriding `M_.params` changes the
belief **state paths** but leaves those **frozen loadings** untouched. A real promotion requires a
full belief regen (`build_pv_var` → `patch_pv` → `regen_hpac` → `patch_hpac` → `check_belief_sync`
→ four-leg Tier-3).

Because §1.3 established that my companion reproduces the committed literals exactly, I can
**quantify what the regen would do**. At the fixed point 0.00799 vs 0.0042, the PV h-loadings move:

| Object | `b_yhat_nm` | `b_u_gap` | `b_i_gap` | `b_g_gap` | `b_pi_au_gap` |
|---|---|---|---|---|---|
| `pv_u_gap` | **-25.3 %** | **-29.2 %** | +39.8 % | -26.5 % | +39.8 % |
| `pv_i` | -22.9 % | **-28.0 %** | **-39.4 %** | -24.5 % | +23.9 % |
| `pv_i_uip` | -14.3 % | -19.1 % | -26.7 % | -15.9 % | +30.8 % |
| `pv_r_lh_gap` | -20.8 % | -20.8 % | -28.5 % | -20.8 % | +56.5 % |

These are **an order of magnitude larger than the §2.2 pin deltas** (3–9 %), and they run in the
**opposite direction** (higher `sigma_q` damps the belief system, shrinking the discounted sums).
Worse, for the three rate PVs the frozen-h peak response to `eps_i` is essentially *unchanged* by
`sigma_q` (0.019088 → 0.019088 for `pv_i`; 0.053936 → 0.053936 for `pv_i_uip`; 0.035367 →
0.035367 for `pv_r_lh_gap`) while the regenerated-h peak falls **~27 %** (`pv_i_uip` 0.0539 →
0.0395; `pv_r_lh_gap` 0.0354 → 0.0253). **For those three objects the entire effect lives in the
regen, and the first-order counterfactual reports zero.**

**Conclusion of the caveat:** §2.2 is not a lower bound, an upper bound, or a signed
approximation of the true effect of promoting a new `sigma_q`. It is the frozen-literal slice
only. The full effect is **not signable without running the regen**.

---

## 3. Doctrinal analysis: what does each metric actually mean? (Task 3)

### 3.1 Metric A — sustained-gap LR (the current pin)

*Object:* the belief VAR's own steady-state output gap under a **permanently held** `b_i_gap =
0.25`, with `b_pi_au_gap` held at 0 — i.e. `25·sigma_q/(1-lambda_q)`. It makes the agents'
forecasting rule reproduce a stated long-run rate-transmission elasticity.

**Finding: this metric has no live counterpart, and `LR* = 0.3250 %` was never measured off the
live model.** Two pieces of evidence:

1. **The live model is exactly long-run neutral.** Measured this session on the REGIME=0 exact
   state space over 2000 quarters: cumulative `yhat_au` response to 100bp `eps_i` = **1.02e-13**
   against a cumulative `i_gap` of **5.853** — i.e. the DC gain from a rate gap to the output gap
   is **zero to machine precision**, at every `sigma_q` tested. [stated] (Consistent with the
   project's LR-neutrality doctrine, `lambda_hyst = 0`.) You therefore cannot hold `i_gap` at
   0.25 forever in the live model — the rule plus the real anchors force it back — so there is no
   live "sustained gap" for the belief block to be consistent *with*.
2. **The provenance chain stops at prose.** A1 §1.4 records `LR* = 0.3250 %` as `[inferred] —
   this is how the calibration was solved`, reconstructed to reproduce the in-file "~-0.33 %".
   I found no live-model measurement of 0.325 % anywhere in the repo. [assumed-absent — searched
   `research/`, `dynare/*.txt`, the `.mod` comment block.]

So Metric A is **belief-internal and self-referential**. That is not automatically wrong — it is
the same class of object as `kappa_w`'s `lambda_companion` (§4) — but it should not be described
as "consistency with the live economy's long-run rate transmission", because the live economy's
long-run rate transmission is **zero**.

### 3.2 Metric B — shock-IRF trough

*Object:* the belief companion's deepest `b_yhat_nm` response to the same 100bp `eps_i` that
produces the live `yhat_au` trough. It matches the **dynamic profile** at the peak of transmission.

Strengths: it is a genuine live comparator, it is what the PAC h-vectors actually integrate over,
and it is the horizon where forecast errors are largest.

Weaknesses, quantified: (i) the target is regime-specific and **undefined under REGIME=1**, where
`sigma_q` does not exist (§1.4); (ii) it is a fixed-point problem, not an inversion (§1.4); (iii)
matching the trough forces the sustained gap to **0.61824 %**, i.e. **+90.2 %** against the
current target; (iv) it makes the *live* trough shallower, so the match is achieved by moving both
sides toward each other (§2.2); and (v) it detonates the `kappa_w` invariant (§4).

### 3.3 Metric C — DC gain / long-run neutrality (neither document considered this)

*Object:* the only long-run statistic that is well-defined for **both** systems: cumulative output
response ÷ cumulative rate response.

| | DC gain (% per %·q) |
|---|---|
| **Live REGIME=0** | **0.0000** (1.0e-13, machine zero — at every `sigma_q`) |
| Belief companion, `sigma_q = 0.0042` | **-1.3775** |
| Belief companion, `sigma_q = 0.0059` | -1.9830 |
| Belief companion, `sigma_q = 0.00799` | **-2.7699** |
| Belief companion, `sigma_q = 0.0090` | -3.1680 |

[stated]. **The belief VAR is not superneutral and the live model is.** On this metric the
transmission-consistent `sigma_q` is **zero**, monotonically — the exact opposite direction from
Metric B. Note this is close to what the unrestricted data actually said (HAC OLS 0.0016,
t = 0.10; the information-augmented projections span [-0.011, +0.002]) — A1 §4. Whether the
belief block *should* be superneutral is a modelling question outside this brief, but the fact
that all three metrics point in three different directions is the substantive content of the
flag: **there is no `sigma_q` that is "consistent with the live economy" without first choosing
which frequency consistency is required at.**

### 3.4 Is there a value that does tolerably on both A and B? — the trade-off curve

Proportional errors: `LRerr = LR(s)/0.3250 - 1`; `TRerr = |companion trough| / |live trough at s| - 1`.

| Candidate | `sigma_q` | mult. | LR % | LR err | companion trough | live trough | trough ratio | trough err | `lambda_comp` | `kappa_w·lambda` (351.7) | Leg D ±1 %? |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **A — current pin** | 0.0042 | 1.00× | 0.3250 | **0.0 %** | -0.1884 | -0.3694 | 0.510 | **-49.0 %** | 0.098004 | 34.468 | **PASS** (+0.43 %) |
| **C1 — split, LR-leaning** | 0.0050 | 1.19× | 0.3869 | +19.0 % | -0.2241 | -0.3668 | 0.611 | -38.9 % | 0.086874 | 30.554 | FAIL (-11.0 %) |
| **C2 — equal proportional error** | **0.0057934** | 1.38× | **0.4483** | **+37.9 %** | -0.25946 | -0.36420 | **0.7124** | **-28.8 %** | 0.077342 | 27.201 | FAIL (-20.7 %) |
| **C3 — split, trough-leaning** | 0.0070 | 1.67× | 0.5416 | +66.7 % | -0.3131 | -0.3602 | 0.869 | -13.1 % | 0.065084 | 22.890 | FAIL (-33.3 %) |
| **B — trough fixed point** | **0.00799** | 1.90× | **0.6182** | **+90.2 %** | -0.3570 | -0.3570 | **1.000** | **0.0 %** | 0.056624 | 19.915 | FAIL (-42.0 %) |
| B′ — trough, frozen target | 0.00827 | 1.97× | 0.6399 | +96.9 % | -0.3694 | -0.3561 | 1.037 | +3.7 % | 0.054447 | 19.149 | FAIL (-44.2 %) |

C2 is the geometric mean `sqrt(0.0042 × 0.00799017) = 0.0057934`, the value that equalises the
two proportional errors. **The curve is unforgiving:** the two metrics are a factor 1.90 apart,
so any compromise carries ~±30 % error on both. There is no "tolerable on both" value in any
useful sense — the honest reading is that these are two different targets, not two noisy
measurements of one target.

**Leg D admissible band.** Holding `kappa_w = 351.7` and requiring `kappa_w·lambda` within Leg D's
±1 % band around 34.32, the admissible interval is `sigma_q ∈ [0.004163, 0.004294]` — **-0.9 % /
+2.2 % around the current value**. Measured points: 0.004160 → 34.680 (just above band);
0.004300 → 33.945 (just below). [stated] **Any material move in `sigma_q` — in either direction —
requires a `kappa_w` re-pin as a mechanical consequence.**

---

## 4. Consistency with the `kappa_w` flag (Task 4)

### 4.1 The two flags are structurally the same question

| | `sigma_q` | `kappa_w` |
|---|---|---|
| Companion-space / sustained pin | belief LR = 0.3250 % per sustained 100bp | `kappa_w · lambda_companion = 34.32`, `lambda_companion = 0.09800361` (exact Lyapunov, belief PV on belief `u`) |
| Realised / impact-space pin | live REGIME=0 trough -0.3694 % | live REGIME=0 realised slope `kappa_w · lambda_model = 37.4973`, `lambda_model = 0.106617` |
| Gap between the two | **-49 %** | **+8.8 %** |
| Regime-invariant? | companion metric yes, trough metric **no** (-0.3694 / -0.4104 / -0.4149; inert in R1) | companion metric yes (belief VAR insulated); realised metric **no** (37.50 / 42.77 / 27.71 for R0/R2/R1) |
| Is the realised pin a fixed point? | **yes** — the live trough moves with `sigma_q` (§1.4) | **yes** — `kappa_w` moves the live wage Phillips, hence the live `u_gap` process, hence `lambda_model` |
| Current status | companion-space pin held | companion-space pin held |

Both flags are the identical doctrinal choice: **pin to a belief-internal object, or pin to the
live model's realised behaviour.** Both realised-space pins are fixed points, not inversions.
Both realised-space pins require choosing a regime; both companion-space pins do not.

### 4.2 But they are not independent — `sigma_q` mechanically moves the `kappa_w` basis

`lambda_companion` is a functional of the *same* companion `Phi` that `sigma_q` sits in. Measured:

| `sigma_q` | `lambda_companion` | `corr` | `kappa_w·lambda` @351.7 | `kappa_w` needed for 34.32 |
|---|---|---|---|---|
| **0.0042** | **0.09800361** | 0.665915 | **34.4679** | 350.19 |
| 0.0050 | 0.08687427 | 0.622493 | 30.5537 | 395.05 |
| 0.0059 | 0.07615822 | 0.576333 | 26.7848 | 450.64 |
| 0.0070 | 0.06508390 | 0.523433 | 22.8900 | 527.32 |
| **0.00799** | **0.05662392** | 0.478750 | **19.9146** | **606.10** |
| 0.00827 | 0.05444749 | 0.466562 | 19.1492 | 630.33 |

[stated] — exact Lyapunov, replicating `diag_pv_u_scale.m`'s exact mode; the 0.0042 row
reproduces `kappa_w_lambda_cache.txt` to all 8 decimals.

**Adopting any trough-matching `sigma_q` collapses `lambda_companion` by ~42 %, fails Leg D by a
factor of ~1.7, and forces `kappa_w` from 351.7 to ~606 (+72.4 %) to hold the 34.32 invariant.**
That is not a side effect to note in passing; it is larger than every pin delta in §2.2 combined,
and it fires an existing committed gate.

### 4.3 What a consistent doctrine implies, under each possible `kappa_w` ruling

**Ruling 1 — `kappa_w` KEEPS the companion-space pin** (stays 351.7 against `lambda_companion`;
the +8.8 % realised gap stays disclosed-but-unclosed; Leg D continues to guard the *calibration
basis*, as its header says).

> Doctrine: *the calibration basis is the belief companion's own internal object; the live
> realised value is allowed to differ, because the live model has channels the companion does not.*
>
> **Consistent implication for `sigma_q`: KEEP 0.0042** — the sustained-gap (companion-space) pin.
> Zero action, zero regen, Leg D untouched. Fully self-consistent; the only obligation is to
> correct the *description* of `LR*` (§3.1: it is not a live long-run elasticity, because the
> live long-run elasticity is exactly zero).

**Ruling 2 — `kappa_w` is RE-PINNED to the realised REGIME=0 slope** (`kappa_w → 34.32/0.106617 =
321.90`, i.e. **-8.5 %**; the Leg D invariant is redefined onto `lambda_model`).

> Doctrine: *the pin is the live model's realised behaviour in the production regime.*
>
> **Consistent implication for `sigma_q`: MOVE to the trough fixed point, 0.00799017** — the
> realised/impact-space pin, REGIME=0 target.
>
> **But under Ruling 2 the two flags cannot be settled separately.** `sigma_q → 0.00799` shifts
> `pv_u_gap`'s loadings by -25 to -29 % (§2.4), which moves `lambda_model` too, which moves the
> re-pinned `kappa_w`, which moves the live `u_gap` process, which moves the live trough, which
> moves the trough-matching `sigma_q`. Ruling 2 therefore requires a **joint fixed point in
> (`sigma_q`, `kappa_w`)**, solved inside a single belief regen, with `check_belief_sync` and all
> four Tier-3 legs re-run. Neither number can be banked alone.
>
> Ruling 2 also has to answer the regime question `sigma_q` cannot: the realised slope is 37.50 /
> 42.77 / 27.71 across R0/R2/R1, so "realised" means "realised in REGIME=0" by fiat — and in
> REGIME=1 `sigma_q` does not exist at all, so no realised-space `sigma_q` pin can hold there.

**Mixed rulings.** `kappa_w` companion-space + `sigma_q` trough is **arithmetically self-defeating**:
it breaks the very Leg D invariant that the `kappa_w` ruling elected to preserve (34.47 → 19.91,
-42 %). `kappa_w` realised-space + `sigma_q` sustained-gap is merely doctrinally incoherent, not
arithmetically broken — it leaves `sigma_q` at 0.0042, `lambda_companion` at 0.09800361, and Leg D
passing on a basis the `kappa_w` ruling has just declared not to be the pin.

---

## 5. Second-order / regen obligations if anything moves

Non-negotiable sequence for any promotion (from the existing tooling, not invented here):

1. `dynare/aux/build_pv_var.m` → `patch_pv.m` — regenerate all five `pv_*` literals. Expect the
   moves in §2.4 (-14 % to -29 % on dominant loadings).
2. `dynare/aux/regen_hpac.m` → `patch_hpac.m` — regenerate the six `h_pac_*` vectors from the six
   `aux/aux_*.mod` generators. Their `sigma_q` literals live in the aux `.mod` files and must be
   moved in lockstep (they are the frozen companion vintage).
3. `dynare/aux/diag_pv_u_scale.m --cache` — re-pin `kappa_w_lambda_cache.txt`; **`kappa_w` itself
   must be re-derived** (§4.2), this is not optional.
4. `check_belief_sync.m` Tier 1a, then `check_tier3_sync.sh` all four legs (A h_pac diff, B
   `kappa_c_gn`, C PV-literal guard, D `lambda`/`kappa_w·lambda`).
5. `repin_irf.m` end-to-end re-pin, then the paper's `s_gap` / `i_10y` / `pi_w` citations (§2.3).
6. Note `kappa_pi_belief` is already ADJUDICATED-DEFERRED to "the next deliberate belief regen"
   (register §5.9 Phase 2) — it would ride along.

---

## 6. Evidence-class summary

| Claim | Class |
|---|---|
| `LR(0.0042) = 0.324977 %`; inversion at `LR*=0.3250` → `0.00420030` | [stated] — reproduced |
| Companion trough `-0.188429 @Q5`; ratio 51.00 % vs live `-0.3694` | [stated] — reproduced (0.7 % from A1's pilot figure) |
| My 9-state companion reproduces the committed `pv_*` literals to 12 dp and `lambda_companion` to 8 dp | [stated] — verified this session |
| Trough-matching `sigma_q`: naive 0.00827053, **fixed point 0.00799017** | [stated] |
| REGIME=0 `max|eig(T)| = 1.0` and 0 explosive roots at every candidate; SS resid 4.4e-16 | [stated] |
| REGIME=2 `n_exp = nfwd = 3`, `max|eig| = 1.0876`, invariant to `sigma_q ≤ 0.012` | [stated] |
| REGIME=1 IRFs bit-identical across `sigma_q` → parameter inert under full-MCE | [stated] |
| §2.2 pin deltas | [stated] — first-order, frozen literals |
| `s_gap` / `i_10y` pin-line sign flip between 0.0042 and 0.0050 | [stated] — under `repin_irf.m`'s abs-max convention |
| §2.4 PV h-loading shifts of -14 % to -29 % under regen | [stated] — computed on the validated companion |
| "The first-order counterfactual is not a bound on the true effect" | [inferred] — from the frozen-h vs regen-h peak comparison |
| Live DC gain = 0 to machine precision at every `sigma_q` | [stated] |
| "`LR* = 0.3250 %` has no live-model measurement in the repo" | [assumed-absent] — searched `research/`, `dynare/*.txt`, the `.mod` block |
| `lambda_companion(sigma_q)` table and the +72.4 % `kappa_w` consequence | [stated] |
| §4.3 doctrinal implications | [inferred] — my reading of the two pins' structure |

---

## 7. Landing constraint (restated)

This session may **BANK** a value. It may not **LAND** one. No `.mod` numeral was changed; every
run above overrode `M_.params` in memory and restored it. Any landed change must ride the next
deliberate belief regen (§5), because the `h_pac` PV weights and the companion vintage were all
derived under `sigma_q = 0.0042` — and, per §4.2, must carry a `kappa_w` re-pin with it.

**No decision is made or recommended in this document.**

# B / M7 — The NFA/FEER leg and the medium-horizon commodity appreciation: defect or property?

**Date:** 2026-07-26 · **Role:** M7 diagnostician (math/structure)
**Model state:** HEAD `4e3d4db`, tree CLEAN on entry, `dynare/au_pac.mod` untouched by this pass.
**Register:** §1 M7 item; §4.3; §5.17; §5.18; §5.19.
**Sign convention used throughout:** elasticities and `s_gap` responses are quoted
**APPRECIATION-POSITIVE** (`= −100 × s_gap`) unless the line says "model sign". Model sign:
`s_gap` UP = DEPRECIATION (`au_pac.mod:1436`); a commodity boom drives `s_gap` NEGATIVE. The pin
file quotes model sign; this document quotes appreciation-positive, matching the M6/C1 deliverables.
**Tree state on exit:** dirty with **six new untracked diagnostic scripts** + this report. No commit,
no stash, no branch. `au_pac.mod` NOT edited. No tracked file modified (`git status`: 13 untracked,
0 modified; three of the untracked files — `dynare/a_comfx_activate_measure.m`,
`dynare/c_shock_diag*.m`, `data/pac_blocks/estimate_comfx_decay_test.m` — are **not mine**, they are
a concurrent agent's).

---

## 0. Verdict up front

**It is a DEFECT, it is REGIME=0-specific, it is formally rejected by evidence already in the
repository, and `alpha_s_nfa` cannot fix it alone.**

Four findings, in descending order of consequence:

1. **The attribution is CONFIRMED for REGIME=0 (63.31%, exact) and CORRECTED for the forward
   branch. The brief's "91.5% post-M6" is a PRE-M6 number.** Post-M6 the Q13 NFA/FEER share is
   **78.09% (HYBRID)** and **84.25% (full-MCE)**. The `.mod`'s "~78%" is right; the brief's and
   `M6_diagnosis.md` §3's 91.5% describes the model *before* `beta_s_tot` was wired into that branch.

2. **The overshoot is REAL in REGIME=0 and is formally rejected**, not merely "large": the model's
   Q8–Q16 commodity→RER elasticity is **11.4× (full sample) / 15.0× (1993Q2+)** the in-repo local
   projection, and the model-implied LP coefficient is **+9.2 HAC standard errors** above the
   estimate. **In the forward regimes it is 2.4–3.4× and is NOT rejected** (|t| ≤ 2.1 through
   h = 14). So "overshoot" is the right framing for REGIME=0 and the *wrong* framing for the two
   regimes CLAUDE.md designates for IRF/scenario work — there the honest finding is exactly what the
   brief anticipated: **mis-SHAPED, not mis-scaled.**

3. **Mechanism named and quantified.** The FEER leg is *simultaneously* a stabilising **feedback**
   (measured zero-frequency loop gain **L = 1.175**, cutting the cumulative `eps_s` response by
   54%; sub-block dominant root 0.950 → 0.966) and a commodity **forcing** channel (an exogenous
   ToT term inside `tb_gap`). The two roles are **separable and were never separated**: the
   stabilisation evidence was collected under `eps_i`, where the ToT forcing is identically zero.
   Proof, measured: killing the ToT leg (`w_x_res = 0`) leaves the monetary `s_gap` swing
   **bit-identical** (1.2690 → 1.2690 in R0; 0.6238 → 0.6238 in R2) while flipping the Q13
   commodity elasticity from +0.855 to −0.999.

4. **`alpha_s_nfa = 0.002` has no ratified provenance, and the cited evidence does not exist in the
   form cited.** `diag_sgap_loop.m` — cited at `au_pac.mod:1402` for "the sweep shows the NFA/reval
   leg is STABILISING" — is recoverable at `c1ef051^` and **sweeps only `alpha_s_pi` × `kappa_w`.
   `alpha_s_nfa` appears in no configuration of it, and `nfa_reval` in none either.** The comment's
   own wording is "`alpha_s_nfa` **left** at 0.002". Same class of defect as §5.15 and §5.17: a
   load-bearing calibration claim in the `.mod` cited to an artefact that never supported it.

---

## 1. TASK 1 — Independent verification of the attribution

### 1.1 Method and normalisation, stated

- **Shock normalisation:** `eps_pcom` scaled to a **10pp impact** (`pcom_gap(1) = 10.000`,
  `dln_pcom(1) = 10.000`). Absolute target size ⇒ invariant to `M_.Sigma_e` (the pin-scaling hazard
  does not bite; nothing here is quoted "1 s.d.").
- **REGIME=0:** exact `T`/`R` from `au_pac.dynamic_g1` at `oo_.dr.ys`
  (`T = −(J0\J−1)`, `R = −(J0\Jexo)`), then `Y(:,1) = R·e`, `Y(:,t) = T·Y(:,t−1)`. No Dynare IRF
  object involved; deterministic, machine-precision.
- **REGIME=1 / REGIME=2:** Dynare `stoch_simul` decision rule, `oo_.irfs.*_eps_pcom` × `10/σ_pcom`.
- **Attribution scheme:** decompose the `s_gap` equation term-by-term into its five flow legs at
  each date, using the *realised* GE paths of every argument, then accumulate through the branch's
  own inertia: `C_k(T) = Σ_j ρ_s^{T−j} F_k(j)` in the `PVMODE_iuip==0` branch, and
  `C_k(T) = F_k(T)` in the `PVMODE_iuip==1` branch (**that branch has no `ρ_s·s_gap(−1)` term, so
  the flows ARE the level** — no accumulation step exists to perform).
- **Closure check:** the five legs sum to the actual `s_gap` path to machine precision at every
  horizon (residual **−4.44e−15** in R0, **4.73e−13** in R2, **1.48e−12** in R1).
- **Pin cross-check (method validation):** the runs reproduce the committed pins exactly —
  R0 `s_gap` peak **−4.2112% @Q13**, Q1/Q2/Q4 **−0.1884 / −0.5810 / −1.6935 pp**, impact elasticity
  **−0.018837**; R2 peak **−0.940 pp @Q11**, Q1/Q2/Q4 **−0.1952 / −0.4124 / −0.6807**, impact
  **−0.019518**; R1 peak **−0.880 pp @Q11**, Q1/Q2/Q4 **−0.1844 / −0.3838 / −0.7156**, impact
  **−0.018437**. All ten match `CURRENT_IRF_PINS.txt` to the printed digit.
  [stated — `dynare/m7_feer_diag_out.txt`, `dynare/m7_feer_regime_out.txt`]

### 1.2 REGIME=0 — CONFIRMED, 63.31%

`ρ_s`-accumulated cumulative contribution to the appreciation (pp):

| q | UIP-PV | PPP | `beta_s_tot` | real-long | **NFA/FEER** | SUM | actual | NFA share |
|---|---|---|---|---|---|---|---|---|
| 1 | −0.0000 | −0.1116 | +0.3000 | 0.0000 | **0.0000** | 0.1884 | 0.1884 | **0.0%** |
| 4 | +0.0705 | −0.0113 | +1.0427 | +0.1504 | **+0.4412** | 1.6935 | 1.6935 | **26.1%** |
| 8 | +0.1046 | +0.1570 | +1.1829 | +0.5033 | **+1.5125** | 3.4603 | 3.4603 | **43.7%** |
| **13** | +0.0890 | +0.1410 | +0.8908 | +0.4242 | **+2.6662** | 4.2112 | 4.2112 | **63.31%** |
| 16 | +0.0669 | +0.0713 | +0.6950 | +0.2376 | **+3.0054** | 4.0762 | 4.0762 | **73.7%** |
| 20 | +0.0365 | −0.0254 | +0.4798 | −0.0116 | **+3.0147** | 3.4940 | 3.4940 | **86.3%** |

**Q13 shares: NFA/FEER 63.31 · `beta_s_tot` 21.15 · real-long UIP 10.07 · PPP 3.35 · UIP-PV 2.11.**
The brief's REGIME=0 figures (63.3 / 21.2 / 10.1 / 3.3 / 2.1) are **CONFIRMED to 2dp**.
[stated]

**The accounting attribution is not an artefact of the accounting scheme.** A true GE counterfactual
agrees: setting `alpha_s_nfa = 0` moves Q13 from **0.8551 → 0.2047** and the peak from
**−4.2112% @Q13 → −1.4883% @Q7**. The GE contribution of the leg (0.8551 − 0.2047 = 0.6504 pp/pp,
i.e. 76% of the response) exceeds its accounting share (63.3%) because the leg also feeds itself
through the trade block; the accounting figure is therefore the *conservative* read.

### 1.3 Forward branch — the brief's 91.5% is CORRECTED to 78.09% (HYBRID) / 84.25% (full-MCE)

Flow attribution (= level, no `ρ_s` in this branch), post-M6, 10pp `eps_pcom`:

| | Q1 | Q4 | Q8 | **Q13** | Q20 | Q13 NFA share |
|---|---|---|---|---|---|---|
| **REGIME=2 (HYBRID)** NFA/FEER | 0.0000 | +0.2870 | +0.5973 | **+0.7229** | +0.6282 | **78.09%** |
| REGIME=2 total | 0.1952 | 0.6807 | 0.8862 | **0.9258** | 0.7405 | |
| **REGIME=1 (full-MCE)** NFA/FEER | 0.0000 | +0.2853 | +0.5979 | **+0.7302** | +0.6654 | **84.25%** |
| REGIME=1 total | 0.1844 | 0.7156 | 0.8606 | **0.8667** | 0.7366 | |

REGIME=2 Q13 shares: **NFA/FEER 78.09 · `beta_s_tot` 15.96 · real-long 3.33 · UIP-PV 1.37 ·
PPP 1.25.** REGIME=1 Q13: **NFA/FEER 84.25 · `beta_s_tot` 17.05 · UIP-PV 0.51 · PPP 0.10 ·
real-long −1.91.**

**Where 91.5% came from, and why it must be retired.** `research/blocks/trade_fx/m6_2026-07-26/M6_diagnosis.md` §3
computes the REGIME=2 Q13 total as **+0.78525** with NFA **+0.71887** → 91.5%. That total has **no
`beta_s_tot` slice** — it is the **pre-M6** model. Post-M6 the same branch carries
`− beta_s_tot·pcom_gap` (+0.1478 at Q13), the total becomes 0.9258, and the share falls to 78.09%.
Both numbers are correct for their own model version; **only the 78% figure describes HEAD.**
`au_pac.mod:1430` ("direct `beta_s_tot` ~15%, NFA/FEER ~78%") is therefore **right**, and
`au_pac.mod:3085`'s inline claim that the NFA leg "delivers 91.5% of this branch's own Q13 commodity
response" is **stale by one commit** and should be corrected to 78.1% (REGIME=2) / 84.3%
(REGIME=1). Register §1's M7 entry and §5.18's "M7 is … strengthened … 91.5% … against 63.3% in R0"
need the same correction. [stated]

**The qualitative claim in §5.18 survives the correction**: the forward branch remains *more*
FEER-dominated than REGIME=0 (78–84% vs 63%), because it lacks `ρ_s` and therefore gives the direct
leg a smaller cumulative footprint. Only the number was wrong.

---

## 2. TASK 2 — Is the overshoot real? Evidence, not assertion

The register's §4.3 comparator (0.0624) is a *contemporaneous* regression on a persistent regressor
with **DW = 0.49**; it is not a horizon-h object and cannot adjudicate Q8–Q16. `results_comfx_news.txt`
gives `b_h = ∂ s_proxy_{t+h} / ∂ u_t` (u = the AU-exogenous US$ commodity growth surprise), which is
an impulse response but is normalised per *surprise*, not per contemporaneous commodity gap — so it
is not comparable to the model's `apprec_h / pcom_gap_h` either. **The missing object was the
companion LP on the commodity gap itself**, which I built.

### 2.1 New in-repo evidence: `data/pac_blocks/m7_rer_horizon_lp.m`

Same data and sourcing as `estimate_comfx_news.m` / `estimate_rer_commodity.m` (`GRCPAIUSD` US$
world commodity index via `get_series`; RBA F11 TWI `pre2009` col 15 spliced with `exchange` col 3;
n = 176, 1982Q3–2026Q2). Two LPs at every h = 0…16, HAC Newey–West L = h+4, each controlling on its
own lag and on `u_{t−1}, u_{t−2}`:

```
s_proxy_{t+h}   = a + b_h^s    · u_t + c1·u_{t−1} + c2·u_{t−2} + d·s_proxy_{t−1}   + e
pcom_gap_{t+h}  = a + b_h^pcom · u_t + c1·u_{t−1} + c2·u_{t−2} + d·pcom_gap_{t−1}  + e
elast_h(data)   = b_h^s / b_h^pcom
```

`elast_h` is the RER appreciation per unit of *contemporaneous* commodity gap along the same shock's
path — **exactly the model's `apprec_h / pcom_gap_h`**. This normalisation is what neutralises the
model-vs-data difference in commodity persistence, which a raw IRF comparison would confound.

Two `pcom_gap` constructions were run. **The HP1600 gap is unusable as a denominator** —
`b_h^pcom` crosses zero at h ≈ 7 and goes negative, so the ratio explodes (this is itself
informative: the two-sided HP filter forces reversion far faster than the model's
`lambda_pcom = 0.10` EC). The **AR(0.92) accumulator** — the construction
`estimate_rer_commodity.m` already uses and which the register's own 0.0624 comparator is built on —
retains `b_h^pcom` ≈ 0.66–1.01 through h = 16 and is the usable denominator. All numbers below use it.

### 2.2 The measured comparison

| h (=Q−1) | Q | model R0 | model MCE | model HYB | data `b_h^s` | HAC se | model-R0 implied `b^s` | **t vs data: R0** | MCE | HYB |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 1 | 0.0188 | 0.0184 | 0.0195 | +0.2030 | 0.0799 | +0.0190 | **−2.30** | −2.31 | −2.29 |
| 3 | 4 | 0.1378 | 0.0582 | 0.0554 | +0.0103 | 0.1087 | +0.2100 | +1.84 | +0.72 | +0.68 |
| 5 | 6 | 0.2658 | 0.0797 | 0.0779 | +0.0385 | 0.0661 | +0.3568 | **+4.82** | +1.04 | +1.00 |
| 7 | 8 | 0.4153 | 0.1033 | 0.1064 | +0.1149 | 0.0517 | +0.4197 | **+5.90** | −0.20 | −0.14 |
| 9 | 10 | 0.5824 | 0.1302 | 0.1383 | +0.0988 | 0.0494 | +0.4301 | **+6.71** | −0.05 | +0.07 |
| **12** | **13** | **0.8551** | 0.1760 | 0.1880 | +0.0490 | 0.0608 | +0.5831 | **+8.78** | +1.17 | +1.30 |
| 15 | 16 | 1.1353 | 0.2291 | 0.2398 | −0.0457 | 0.0492 | +0.4658 | **+10.40** | +2.84 | +2.93 |

**Q8–Q16 window (h = 7…15) summary**, both windows:

| | data elasticity | model R0 | model full-MCE | model HYBRID |
|---|---|---|---|---|
| full sample (n=176) | **+0.0673** | 0.7677 = **11.4×**, t = **+9.17** | 0.1626 = 2.4×, t = +1.25 | 0.1720 = 2.6×, t = +1.37 |
| 1993Q2+ (n≈125) | **+0.0513** | 0.7677 = **15.0×**, t = **+8.94** | 0.1626 = 3.2×, t = +1.39 | 0.1720 = 3.4×, t = +1.51 |

The t-statistic is deliberately conservative: it charges the model **no** uncertainty of its own,
treats `b_h^pcom` as known, and uses the **mean** individual HAC se for the window rather than
`se/√9` (adjacent-h LP residuals are near-perfectly correlated, so averaging buys essentially no
precision — using `se/√9` would triple the t-stats). [stated — `dynare/m7_model_vs_data_out.txt`]

### 2.3 A second, assumption-free check: the model against ITSELF

`theta_rer_com = 0.107` is the **estimated** cointegrating `ln TWI ~ ln pcom` LEVELS elasticity
(t = 6.74) and is the model's own **permanent** commodity→RER elasticity. Measured: `eps_tot_perm`
= 10pp delivers total appreciation converging to **+1.024 pp** at Q200, i.e. elasticity **0.102 ≈
`theta_rer_com`** ✔ (the FEER re-plumb works as designed).

**REGIME=0's TRANSITORY Q13 elasticity is 0.8551 = 7.99× the model's own PERMANENT elasticity**
(Q8: 3.88×). For any forward-looking RER — and for FEER logic too — a *temporary* terms-of-trade
high must move the real exchange rate **less** than a *permanent* one at every horizon. REGIME=0
inverts that by a factor of eight. This check needs no external regression, no data vintage, and no
choice of filter; it is internal to the calibration. **The forward regimes give 1.76× (HYBRID Q13
0.188 / 0.107)** — over, but of the right order.

*(Aside, flagged not actioned: the permanent-shock path itself is non-monotone — total appreciation
+0.82 pp at Q1, turning **NEGATIVE** (−0.59 / −0.83 / −0.46 pp) at Q8/Q13/Q20 before converging to
+1.02 pp. A permanent commodity boom therefore net-**depreciates** the AUD through years 2–5. This
is a consequence of the `nfa_bar` netting switching the FEER leg off for `pcom_bar` while the
transitory legs still fire; it is small (0.083 elasticity) and is a separate item, not M7's.)*

### 2.4 Answer to the question as the brief posed it

The brief asked me to say so if the medium-horizon response is in line and only the impact is
too small. **The answer splits by regime, and both halves must be stated:**

- **REGIME=0 (production VAR): mis-SCALED *and* mis-shaped.** 11.4–15.0× the data over Q8–Q16,
  rejected at t ≈ +9. "Overshoot" is the correct word. The profile also rises monotonically
  (0.019 → 1.227 over Q1→Q17) where the data fall (0.201 → 0.05 and flat), so it is mis-shaped as
  well — but the *scale* error alone is decisive.
- **full-MCE and HYBRID: mis-SHAPED, not mis-scaled.** 2.4–3.4× the point estimate but **not
  rejected** at any h ≤ 14 (|t| ≤ 2.1); marginal at h = 15–16 (t = 2.2–2.9). The impact is 10×
  too small and rejected in the *other* direction (t = −2.3 at h = 0); the medium horizon is
  moderately too large. The "area" is roughly right and the **phase is wrong** — precisely C1 §1.1's
  diagnosis, now with formal inference attached, and now known to be the *only* live defect in the
  two regimes CLAUDE.md designates for IRF/scenario work.

**Consequence for the register.** §4.3 is described as "impact only" with M7 owning the medium
horizon. That partition is right for REGIME=0 and **wrong for the forward regimes**, where the two
halves are one defect and only §4.3's instrument (a fast, transient channel) can fix it. M7's
scope should be narrowed in the register to **"REGIME=0's medium-horizon scale error"**.

---

## 3. TASK 3 — Mechanism: how a lagged stabiliser comes to deliver most of a Q13 response

### 3.1 The propagation chain, quantified end to end

`alpha_s_nfa·(nfa_gdp(−1) − nfa_bar(−1))` is `(−1)`-dated and contributes **exactly 0** at Q1
(measured, all three regimes). It gets to 63% of Q13 through five multiplicative stages:

| # | stage | equation | gain |
|---|---|---|---|
| **S1** | commodity price persistence | `pcom_level = pcom_level(−1) + dln_pcom − λ_pcom·(pcom_level(−1) − pcom_bar(−1))`, `λ_pcom = 0.10` | root **0.90**; `pcom_gap` peaks at **13.03 @Q3** on a 10pp shock and is still **4.93 @Q13** |
| **S2** | ToT windfall into the trade balance | `tb_gap ⊃ + w_x_res·w_x·pcom_gap` | `0.513 × 0.25 =` **+0.12825 pp of GDP per pp** |
| **S3a** | foreign-owner income leakage (opposing) | `inc_out_gap = φ_fo·w_qn_m·(pcom_level + 100·q_m_gap)`, entering `nfa_gdp` with a minus | `0.70 × 0.118 =` **−0.08260 pp of GDP per pp** |
| **S3b** | **net accrual** | S2 − S3a | **+0.04565 pp of GDP per pp = 36% of the gross ToT leg** |
| **S4** | NIIP integration | `nfa_gdp = (1−θ_nfa)·nfa_gdp(−1) + …`, `θ_nfa = 0.05` | root **0.95**, half-life 13.5q; long-run stock multiplier **1/θ_nfa = 20** |
| **S5** | NIIP → RER, **including the `ρ_s` level-inertia amplifier** | `s_gap = ρ_s·s_gap(−1) − α_s_nfa·(…)`, `ρ_s = 0.775` | flow 0.002 ⇒ **level elasticity `α_s_nfa/(1−ρ_s)` = 0.008889 fraction/pp = 0.889 pp of RER per 1pp-of-GDP NIIP** |

**Closed-form static gain of the whole FEER route** (for a sustained commodity gap):

```
G_FEER = (w_x_res·w_x − φ_fo·w_qn_m) × (1/θ_nfa) × (α_s_nfa/(1−ρ_s)) × 100
       = 0.04565 × 20 × 0.0088889 × 100
       = 0.8116  pp of appreciation per pp of sustained commodity gap
```

Verified against simulation: the measured FEER slice at Q13 is 2.6662 pp / 4.925 pp = **0.541 pp/pp**,
which is 67% of the static 0.812 — the correct fraction for a gap only part-way through its own
integral. **Compare `theta_rer_com = 0.107` (estimated) and the LP window 0.0673 / 0.0513: the FEER
leg *alone* has a static gain 7.6× the estimated TOTAL permanent commodity→RER elasticity.**

### 3.2 The decomposition of `nfa_gdp` itself

`(1−θ_nfa)`-accumulated contributions to `nfa_gdp` (pp of GDP; sums close to machine precision):

| q | tb VOLUME legs | **tb ToT (`pcom_gap`)** | **−`inc_out_gap`** | FX reval | SUM | actual |
|---|---|---|---|---|---|---|
| 1 | +0.0245 | **+1.2825** | **−0.8260** | −0.0848 | 0.3963 | 0.3963 |
| 8 | +1.0747 | **+9.3027** | **−5.9915** | −1.3168 | 3.0692 | 3.0692 |
| **13** | +1.2251 | **+10.7269** | **−6.9087** | −1.3128 | **3.7305** | 3.7305 |
| 20 | +0.1279 | +9.9928 | −6.4359 | −0.6231 | 3.0617 | 3.0617 |

Three readings, all load-bearing:

- **The FX revaluation leg is a STABILISER, not an amplifier** (−1.31 at Q13, opposing). It is not
  the culprit. Killing it (`nfa_reval = 0`) makes the overshoot **worse**: Q13 elasticity
  0.8551 → **1.1982**, peak −4.211 → **−5.936 @Q14**. Do not touch it.
- **The medium-horizon commodity→FX response is the DIFFERENCE OF TWO LARGE GROSS LEGS** (+10.73
  and −6.91), netting +3.82 = 36% of the gross. Elasticity of the net to `φ_fo` is
  **−1.81** and to `w_x_res·w_x` is **+2.81**: a 10% error in the foreign-ownership share moves the
  entire medium-horizon commodity→FX response by ~18%. Measured confirmation: `φ_fo = 0` gives Q13
  **2.0542** and peak **−10.378 @Q15**. This is a genuine fragility and belongs in C21's register.
- **The forcing is EXOGENOUS to `s_gap`.** `w_x_res = 0` flips Q13 from +0.855 to **−0.999**
  (net depreciation, because the income-outflow leg then dominates) in R0, and from +0.188 to
  **−0.243** in R2.

### 3.3 Stabiliser behaving as designed, or feedback amplifying beyond intent?

**Both roles are real; they are separable; and only one of them was ever calibrated.**

**(a) As a feedback it is a strong, well-behaved NEGATIVE loop — no runaway.** The
`(s_gap, nfa_gdp)` sub-block with all other legs held exogenous is

```
A = [ ρ_s                 −α_s_nfa                    ]  = [  0.775000  −0.002000 ]
    [ nfa_reval·100·(ρ_s−1)   (1−θ_nfa) − nfa_reval·100·α_s_nfa ]    [ −10.125000   0.860000 ]
```

eigenvalues **0.966013, 0.668987**; with `α_s_nfa = 0` they are **0.950000, 0.775000**. So the
coupling moves the dominant root 0.950 → 0.966 (half-life 13.5q → 20.0q) — a real slowing, but far
from instability. Measured zero-frequency gain: a 1pp `eps_s` depreciation impulse has cumulative
`Σ s_gap` of **0.044444** with the leg off (exactly `0.01/(1−ρ_s)`, the pure AR(1) static gain) and
**0.020436** with it on — a **54.0% reduction**, i.e. a negative-feedback **loop gain L = 1.175**.
That is *strong* damping for a leg the `.mod` calls "small".

**(b) The stabilisation claim in the `.mod` REPRODUCES first-hand.** Monetary (100bp `eps_i`)
`s_gap` swing (max − min, pp), REGIME=0:

| `α_s_nfa` | 0 | 0.0005 | 0.001 | **0.002 (committed)** | 0.003 | 0.004 |
|---|---|---|---|---|---|---|
| swing | 1.4212 | 1.3784 | 1.3382 | **1.2690** | 1.2043 | 1.1458 |

Removing the leg **does** worsen the swing, by **+12.0%**. In R2 the effect is much smaller
(0.6238 → 0.6444, +3.3%). Register §4 constraint (4) is therefore **honoured on the substance** —
the direction is right and I confirmed it independently.

**(c) But the roles are separable, and the stabilisation evidence cannot see the forcing.**
`α_s_nfa` multiplies a variable that is *simultaneously* an endogenous function of `s_gap`
(feedback: trade volumes + `nfa_reval`) and an exogenous function of `pcom_gap` (forcing: the ToT
leg and the income-outflow leg). Under `eps_i` the ToT forcing is **identically zero**, so the
sweep that established stabilisation was blind to the forcing role by construction. Decisive
measurement: **`w_x_res = 0` leaves the monetary swing bit-identical (1.2690 → 1.2690 in R0;
0.6238 → 0.6238 in R2) while collapsing the commodity response.** The stabilisation number is
therefore not evidence about the size of the commodity channel, in either direction.

**(d) And the stabilisation criterion is MONOTONE, so it cannot pin an interior value.** The swing
falls monotonically in `α_s_nfa` across the whole sweep, so the criterion argues for the *largest*
feasible value — at `α_s_nfa = 0.004` the swing is best (1.1458) and the Q13 commodity elasticity is
**1.4698 = 23× the LP window**. **A monotone criterion cannot have chosen 0.002 and did not.**

**(e) The cited artefact does not contain the sweep.** `dynare/diag_sgap_loop.m` was deleted at
`c1ef051` and recovered from `c1ef051^`. Its configuration list is, verbatim,
`{'pi=0.01 kw=17', 'pi=0.01 kw=25', 'pi=0.01 kw=34', 'pi=0.01 kw=50', 'pi=0.02 kw=34',
'pi=0.01 kw=70'}` — **six rows, all `alpha_s_pi` × `kappa_w`. `alpha_s_nfa` appears nowhere in it;
`nfa_reval` appears nowhere in it.** `au_pac.mod:1402`'s own wording is "`alpha_s_nfa` **left** at
0.002". **`α_s_nfa = 0.002` was never chosen against an alternative by any artefact in the
repository or in its history.** Applying §5.18's corollary in exact reverse: *the closed-item rule
protects a value against being re-argued; it does not protect a `0.002` that was never argued at
all.*

**(f) The peak target that makes −4.211% look ratified has no empirical provenance either.**
`dynare/sweep_beta_sgap.m` (also recovered from `c1ef051^`) targets "the ratified ~−5.5%" /
"PCOM `s_gap` ~ −5% … sensible commodity-currency" with **no source cited for the −5% band**; it was
run at `alpha_s_uip = 0.15` (now **0.0185**, an 8× difference) and its `beta_s_tot` grid is
`[0.0008 … 0.0030]` — which **does not contain the current 0.0003**. This is stated **narrowly and
does not reopen `beta_s_tot`'s closed value**: the point is only that *"−4.211% is inside the
ratified band"* cannot be offered as a defence of M7's target, because the band itself is a stylised
judgment with no artefact behind it, while the LP window built this session is measured.

### 3.4 The root cause, stated once

> **`s_gap`'s `PVMODE_iuip==0` branch is an AR(1) in LEVELS with `ρ_s = 0.775`, so every flow
> coefficient in it has an effective LEVEL elasticity `4.444 ×` its written value. None of the five
> was ever calibrated against a level elasticity. `α_s_nfa = 0.002` therefore delivers
> `0.002/(1−0.775) = 0.889 pp` of real appreciation per 1pp-of-GDP NIIP deviation in REGIME=0, and
> `0.200 pp` in the forward branch, which has no `ρ_s`. The same number means two different
> economic things in the two branches, by a factor of 4.44.**

Level elasticities implied by the current calibration (`1/(1−ρ_s) = 4.4444`):

| leg | coefficient | REGIME=0 level elasticity | forward-branch level elasticity |
|---|---|---|---|
| `alpha_s_uip` | 0.0185 | 0.0822 | 0.0185 |
| `alpha_s_pi` | 0.01 | 0.0444 | 0.01 |
| `beta_s_tot` | 0.0003 | 0.001333 (= **0.1333 pp/pp**) | 0.0003 (= 0.03 pp/pp) |
| `alpha_s_rlong` | 0.02 | 0.0889 | 0.02 |
| **`alpha_s_nfa`** | **0.002** | **0.008889 (= 0.889 pp per pp of GDP)** | **0.002 (= 0.200 pp/pp)** |

Two corollaries, both flagged rather than actioned:

- **`beta_s_tot`'s REGIME=0 level elasticity is 0.1333 pp/pp — right inside the in-repo data band
  [0.0624, 0.1656] and close to `theta_rer_com = 0.107`.** In the forward branch it is 0.03, below
  the band. **This is stated as documentation of what M6's T1 test does and does not guarantee, not
  as a re-litigation**: T1 (identical delivered-per-unit, same regressor, same date) is satisfied
  *at the flow level* and correctly certified M6, but it does **not** imply identical economic
  content when one branch carries `ρ_s` and the other does not. Register §5.18's three-part test
  should gain a note to that effect. `beta_s_tot` stays **0.0003**.
- **`α_s_nfa` is the only leg whose `ρ_s`-amplified level elasticity is indefensible**, which is
  what makes a single-leg fix the correctly-scoped one (see §5).

---

## 4. TASK 4 — Confronting the constraints

**`kappa_nfa = 0` is not touched, proposed, mentioned as a candidate, or implied anywhere in this
document.** The NFA→wealth leg stays off. Everything above and below concerns the *`s_gap`* leg
`−α_s_nfa·(nfa_gdp(−1) − nfa_bar(−1))`, which is live and is a different channel.

**`alpha_s_nfa = 0.002` calibrated as stabilising — confronted directly:**

| the claim | status |
|---|---|
| "removing it worsens the swing" | **TRUE, reproduced first-hand**: monetary `s_gap` swing 1.2690 → 1.4212 (+12.0%) in R0, 0.6238 → 0.6444 (+3.3%) in R2. §3.3(b), full sweep shown. |
| "per `diag_sgap_loop.m`" | **FALSE as provenance.** The recovered artefact sweeps only `alpha_s_pi` × `kappa_w`; `alpha_s_nfa` and `nfa_reval` appear in no configuration. §3.3(e). |
| the criterion can justify **0.002 specifically** | **NO.** It is monotone in `α_s_nfa` over [0, 0.004] and argues for the largest value, which is 23× the data at Q13. §3.3(d). |
| the stabilisation evidence bears on the commodity channel | **NO.** It was collected under `eps_i`, where the commodity forcing is identically zero; `w_x_res = 0` leaves the swing bit-identical. §3.3(c). |
| the loop is "amplifying beyond intent" | **NO, not as a feedback.** Dominant sub-block root 0.950 → 0.966; loop gain 1.175 in the *negative*-feedback direction. It is a strong, correctly-signed stabiliser. §3.3(a). |

**Net position:** the stabilising *direction* is established and I do not dispute it. The
stabilising *level* is not, and cannot be, established by that criterion. Any change to
`α_s_nfa` therefore trades a **measured** loss of monetary FX damping against a **measured** gain in
commodity-horizon fit, and must be adjudicated on that trade explicitly — which §5 does.

---

## 5. TASK 5 — If a fix: exact equations, deltas, gates. If not: exact wording.

Both are specified, because the honest recommendation is **a fix that is scoped smaller than the
defect, plus disclosure for the residual**.

### 5.1 FIX-A — the only defensible parameter change: re-normalise the FEER leg to a LEVEL elasticity, REGIME=0 branch only

**Exact edit.** One line, `dynare/au_pac.mod:3075` (the `PVMODE_iuip == 0` branch of
`[blockname='',name='s_gap']` — cite the branch, not the line; it drifted once during M6):

```
    - alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
```
becomes
```
    - (1 - rho_s) * alpha_s_nfa * (nfa_gdp(-1) - nfa_bar(-1))
```

- **No parameter value changes. No new parameter, variable, state, equation or units bridge.**
- The `PVMODE_iuip == 1` branch (`:3081`) is **NOT** edited ⇒ **REGIME=1 and REGIME=2 are
  bit-identical**, their pins do not move, and the two tightest gates in the repo
  (HYBRID 1.087599 ≤ 1.088043, with only 0.000444 headroom; full-MCE 2.216785 ≤ 2.221267) are
  **untouched by construction**, exactly as M6's T2 guarantee ran in the other direction.
- Numerically in REGIME=0 this is `α_s_nfa = 0.002 × (1 − 0.775) = 0.00045`, i.e. a REGIME=0
  level elasticity of **0.200 pp per pp of GDP — identical to what the forward branch already
  delivers**, and identical to what M6's own T1 logic would have demanded had T1 been stated in
  level rather than flow space.

**Adjudication class — stated plainly, not disguised.** This **PASSES T1** (`nfa_gdp(−1)−nfa_bar(−1)`,
date `t−1`, minus sign, unchanged; only the normalisation space changes) and **PASSES T3** (no new
degrees of freedom), but **FAILS T2** — REGIME=0 is the domain in which 0.002 was *left*, and
REGIME=0 moves. **It must therefore be adjudicated as a genuine re-calibration, not as a wiring
fix.** §3.3(e)–(f) is the argument that this is legitimate: there is no ratified domain to protect,
because the value was never ratified anywhere.

**Measured effect — all numbers below are EXACT deterministic model output, not estimates. The
"band" on each is machine precision, except where marked NOT MEASURED.**
[stated — `dynare/m7_fixA_pins_out.txt`, `dynare/m7_lobe_check.m`]

Commodity fit:

| | committed | **FIX-A** | `α_s_nfa = 0` |
|---|---|---|---|
| elasticity Q1 | 0.0188 | **0.0188** (unchanged) | 0.0188 |
| Q4 | 0.1378 | **0.1029** | 0.0924 |
| Q8 | 0.4153 | **0.2321** | 0.1753 |
| Q13 | 0.8551 | **0.3542** | 0.2047 |
| `s_gap` peak | **−4.2112% @Q13** | **−1.9470% @Q9** | −1.4883% @Q7 |
| Q8–Q16 window elasticity | 0.7677 | **0.3279** | 0.1971 |
| **t vs LP, full / 1993Q2+** | **+9.17 / +8.94** | **+3.41 / +3.45** | +1.70 / +1.82 |
| monetary damping retained | 100% | **25.3%** | 0% |
| monetary `s_gap` swing | 1.2690 | **1.3827** | 1.4212 |

**FIX-A cuts the rejection statistic by 63% but does NOT clear it.** Only `α_s_nfa = 0` clears
(t = 1.70/1.82), at the cost of 100% of the damping. The residual after FIX-A is owned by the *other*
`ρ_s`-amplified legs — see §5.2 for why they must not be touched.

Every affected pin, exact (REGIME=0 block; blank ⇒ unchanged to the printed digit):

| pin | committed | **FIX-A** |
|---|---|---|
| 10% `eps_pcom`: `s_gap` peak | −4.211% @Q13 | **−1.947% @Q9** |
| 10% `eps_pcom`: `s_gap` Q1 / Q2 / Q4 | −0.1884 / −0.5810 / −1.6935 | **−0.1884 / −0.5133 / −1.2646** |
| 10% `eps_pcom`: `s_gap` IMPACT elasticity | −0.018837 | **−0.018837 (UNCHANGED — the leg is (−1)-dated; the §5.19 sign guard is unaffected)** |
| 10% `eps_pcom`: `yhat_au` peak | +0.246% @Q39 | **+0.158% @Q19** |
| 10% `eps_pcom`: `ln_Q` peak | +0.599% @Q43 | **+0.444% @Q33** |
| 10% `eps_pcom`: `ph_gap` peak | −0.254% @Q10 | **−0.120% @Q50** |
| 10% `eps_pcom`: `wealth_gap` peak | −0.321% @Q74 | **−0.196% @Q62** |
| 10% `eps_pcom`: `prop_H_real_gap` peak | +0.410% @Q5 | **+0.432% @Q6** |
| 10% `eps_pcom`: `dln_ib` peak | +0.665% @Q2 | +0.666% @Q2 |
| 10% `eps_pcom`: `pi_au` peak | +0.112 @Q1 | +0.112 @Q1 (UNCHANGED) |
| 10% `eps_pcom`: `piQ` peak | +1.409 @Q1 | +1.409 @Q1 (UNCHANGED) |
| 100bp `eps_i`: `s_gap` peak | −0.674% @Q6 | **−0.721% @Q6** |
| 100bp `eps_i`: `yhat_au` peak | −0.369% @Q8 | **−0.373% @Q8** |
| 100bp `eps_i`: `ln_Q` peak | −0.407% @Q9 | **−0.411% @Q9** |
| 100bp `eps_i`: `pi_au` peak | −0.0640 @Q4 | **−0.0654 @Q4** |
| 100bp `eps_i`: `piQ` peak | −0.0875 @Q4 | **−0.0895 @Q4** |
| 100bp `eps_i`: `pi_c` peak | −0.0815 @Q4 | **−0.0833 @Q4** |
| 100bp `eps_i`: `pi_w` peak | −0.1275 @Q5 | −0.1275 @Q5 |
| 100bp `eps_i`: `d2y_gap` peak | −0.182% @Q9 | −0.182% @Q9 |
| 100bp `eps_i`: `i_10y` peak | +0.019 @Q2 | +0.019 @Q2 |
| 100bp `eps_i`: `u_gap` peak | +0.1127 @Q7 | **+0.1133 @Q8 (QUARTER MOVES)** |
| 100bp `eps_i`: `u_meas_rep` peak | +0.0962 @Q7 | **+0.0967 @Q7** |
| 1pp `eps_q_us`: `s_gap` peak | −0.551% @Q18 | **−0.295% @Q15** |
| 1pp `eps_q_us`: `pi_au` peak | −0.0073 @Q12 | **−0.0040 @Q12** |
| 1pp `eps_q_us`: `ln_Q` peak | +0.079% @Q46 | **+0.062% @Q36** |
| 1pp `eps_q_us`: `yhat_au` peak | +0.043% @Q4 | +0.043% @Q4 |
| regime ordering `yhat_au` troughs | VAR −0.3694 \| MCE −0.4104 \| HYB −0.4149 | **VAR −0.3731** \| MCE −0.4104 \| HYB −0.4149 — **ordering PRESERVED** (gap widens) |
| all HYBRID / full-MCE pin lines | — | **BIT-IDENTICAL** |
| **NOT MEASURED, will move, must be re-pinned** | `eps_g`, `eps_pQ_nm`, `eps_tp` conditional blocks; supply-side multipliers; year-ended CPI −0.143 @Q4 (expect ≈ −0.146, RBA band −0.10…−0.25 not threatened); C18 fan; C21 fragility register | — |

Gates:

| gate | committed | predicted | basis |
|---|---|---|---|
| `check_bk_var` (VAR) | 1.000000 | **1.000000** | measured `max|eig(T)|` = **1.000000000** at `α_s_nfa` ∈ {0.002, 0.00045, 0.0005, 0.001, 0} — the unit roots are the trending levels and are untouched |
| `check_bk` (HYBRID) | 1.087599 ≤ 1.088043 | **1.087599, BIT-IDENTICAL** | edited branch is excised by the preprocessor at `PVMODE_iuip == 0`… i.e. absent from REGIME=2's build |
| `-DREGIME=1 check_bk` (full-MCE) | 2.216785 ≤ 2.221267 | **2.216785, BIT-IDENTICAL** | same |
| `check_gn_residuals` | 1.11e-16 | 1.11e-16 **[inferred]** — no GN/PAC coefficient or `h_pac_*` vector is touched; must still be run |
| `repin_irf` / `derive_*_pins` self-asserts | PASS | must re-run; the REGIME=0 block will diff |

Falsification check on the one real risk. `alpha_s_pi = 0.01` exists because at 0.05 "the
depreciation lobe pushed peak `|pi_au|` POSITIVE" (`au_pac.mod:1402`). FIX-A gives back 75% of the
FEER damping, so does it re-open that failure mode? **No, measured:** under 100bp `eps_i`,
`pi_au` lobes are **−0.0640 @Q4 / +0.0365 @Q13** at BASE and **−0.0654 @Q4 / +0.0394 @Q13** under
FIX-A (`α_s_nfa = 0`: −0.0659 / +0.0405). The negative lobe stays dominant in every case
(|max|/|min| 0.570 → 0.602). `pi_c` −0.0833/+0.0535 and `piQ` −0.0895/+0.0523 behave the same way.
**The failure mode does not re-open; the positive lobe grows 8% and that growth should be
disclosed.**

### 5.2 FIX-B — renormalise the WHOLE `ρ_s` branch by `(1−ρ_s)`: SPECIFIED AND REJECTED

The theoretically complete version writes the branch as
`s_gap = ρ_s·s_gap(−1) + (1−ρ_s)·[ … all five legs … ] + eps_s`, making every coefficient a level
elasticity in both branches — the ECB-BASE / FR-BDF ECM normalisation. **Reject, on two independent
grounds:**

1. **It makes §4.3 much worse.** The impact contribution becomes `(1−ρ_s)·β_s_tot·pcom_gap`
   = 0.0675 pp against a PPP offset of 0.0251 pp ⇒ Q1 elasticity ≈ **0.0042**, i.e. the impact
   undershoot goes from 3.3× to **≈15×**. The register's live item is the impact gap; FIX-B trades
   the medium horizon for a fivefold worsening of it.
2. **It re-litigates a closed value in substance.** `β_s_tot`'s delivered content in REGIME=0 —
   the domain where 0.0003 *was* used and pinned — would fall 4.44×. That is a T1 failure wearing
   a normalisation's clothes, precisely what §5.18 forbids.

`α_s_rlong` (level elasticity 0.0889, a defensible real-UIP loading) and `α_s_pi` (0.0444, itself a
damping recalibration and load-bearing) are likewise left alone. **`α_s_nfa` is the only leg whose
`ρ_s`-amplified level elasticity is indefensible, which is exactly why FIX-A is the correctly-scoped
intervention even though it does not fully close the gap.**

### 5.3 Document-as-property — required REGARDLESS of whether FIX-A lands

Even if FIX-A ships, REGIME=0's window elasticity is 0.328 against a data 0.067 (t = 3.4) and the
forward regimes sit at 2.4–3.4×. The residual is a **property of the `ρ_s` level-inertia
architecture** and cannot be removed without re-litigating closed values. It must be disclosed.

**(i) `au_pac.mod`, at `alpha_s_nfa`'s calibration site (`:1442–1444`), replacing the current
"Calibrated small (unidentified on AU, like gamma_x); reversion-neutral" gloss:**

> `alpha_s_nfa` — FEER/NIIP competitiveness loading on `s_gap`. **The coefficient is NOT the
> elasticity.** In the `PVMODE_iuip==0` branch `s_gap` is an AR(1) in levels with `rho_s = 0.775`,
> so this leg's effective LEVEL elasticity is `alpha_s_nfa/(1-rho_s) = 0.00889` fraction per pp of
> GDP = **0.889 pp of real appreciation per 1pp-of-GDP NIIP deviation**. The `PVMODE_iuip==1`
> branch carries no `rho_s`, so the same 0.002 there delivers **0.200 pp/pp** — the same number
> means two different economic things in the two branches, by a factor 1/(1-rho_s) = 4.44. Quote
> the level elasticity, never the coefficient. **PROVENANCE (2026-07-26, M7):** 0.002 was never
> swept. `diag_sgap_loop.m` (deleted at `c1ef051`, recoverable from `c1ef051^`), which this comment
> previously cited, sweeps only `alpha_s_pi` x `kappa_w`; `alpha_s_nfa` appears in no configuration
> of it. The stabilisation claim it is cited for is TRUE and was re-measured first-hand (monetary
> `s_gap` swing 1.2690 at 0.002 vs 1.4212 at 0) but the criterion is MONOTONE in `alpha_s_nfa` and
> therefore cannot pin an interior value — at 0.004 the swing is better still (1.1458) and the Q13
> commodity elasticity reaches 1.470, 23x the reduced form. **CONSEQUENCE, measured:** this leg
> carries **63.3%** of the Q13 appreciation after a 10pp `eps_pcom` in REGIME=0 and **78.1%
> (HYBRID) / 84.3% (full-MCE)** post-M6, and the resulting Q8-Q16 elasticity is **11.4x
> (full sample) / 15.0x (1993Q2+)** the in-repo local projection in REGIME=0 (rejected, t = +9.2)
> and **2.4-3.4x** in the forward regimes (NOT rejected, |t| <= 2.1). The static gain is
> `(w_x_res*w_x - phi_fo*w_qn_m) * (1/theta_nfa) * (alpha_s_nfa/(1-rho_s)) * 100 = 0.812` pp per pp
> of sustained commodity gap, i.e. **7.6x the ESTIMATED permanent elasticity
> `theta_rer_com = 0.107`** — a transitory commodity high moves the model's RER 8x more than a
> permanent one, which is backwards. See `research/sessions_archive/session_2026-07-27/B_m7_feer.md`.

**(ii) `au_pac.mod`, the `PVMODE_iuip==1` branch comment (`:3085`) — factual correction:**
replace "one of which (NFA/FEER) delivers **91.5%** of this branch's own Q13 commodity response"
with "**78.1% (REGIME=2) / 84.3% (REGIME=1)**; the 91.5% figure in `M6_diagnosis.md` §3 is the
**PRE-M6** share, computed on a branch that carried no `beta_s_tot` slice."

**(iii) `au_pac.mod`, at `beta_s_tot` (`:1404–1421`) — narrow addition, value NOT reopened:**
add that the "ratified band ~−5%" has **no empirical provenance** in the repository —
`sweep_beta_sgap.m` (recoverable from `c1ef051^`) describes the target as "sensible", was run at
`alpha_s_uip = 0.15` against the current 0.0185, and its grid `[0.0008 … 0.0030]` does not contain
0.0003. **`beta_s_tot` stays 0.0003; only the *status of the target* is corrected**, so that
"−4.211% is inside the ratified band" is not usable as a defence.

**(iv) RDP — the abstract is the load-bearing location, and it currently publishes the number
unqualified.** `documentation/rdp/main.tex:24–26` reads "*a 10 per cent commodity boom lifts the
output gap by 0.246 per cent at Q39 while appreciating the Australian dollar by 4.2 per cent*". Both
figures are REGIME=0. Required treatment:
- **if FIX-A lands:** 4.2 → **1.9 per cent**, and 0.246 per cent at Q39 → **0.158 per cent at Q19**.
- **if it does not:** append to the abstract "*(backward-VAR regime; the financial-forward and
  model-consistent regimes give 0.9 per cent)*", and add to the model-limitations section
  (§10.3.x, beside the existing UIP limitation the C17 sweep serves):

> **Medium-horizon commodity→exchange-rate response.** The backward-VAR regime's commodity
> appreciation is carried predominantly (63 per cent of the Q13 response) by the FEER/NIIP
> stabiliser rather than by a fast asset-market channel, and its Q8–Q16 elasticity of 0.77 exceeds a
> local projection of the real TWI on the AU-exogenous US-dollar commodity surprise by a factor of
> 11–15 (HAC t = 9.2). The financial-forward and model-consistent regimes, which carry no `rho_s`
> level inertia in the exchange-rate equation, give 0.16–0.17 and are not rejected by the same
> projection. Commodity exchange-rate scenarios should therefore be run in the forward regimes; the
> backward-VAR commodity appreciation profile should be read as an upper bound. The impact response
> is too small in all three regimes (0.019 against 0.18–0.20 in the projection); the impact and
> medium-horizon errors are one phase-shift defect, not two.

**(v) Register:** narrow M7's scope to "REGIME=0's medium-horizon scale error"; correct 91.5% → 78.1%
in the §1 M7 entry and in §5.18; record that §4.3's "impact only" partition holds for REGIME=0 but
not for the forward regimes, where impact and medium horizon are one defect; open a `φ_fo` /
`w_x_res` net-accrual fragility line for C21 (elasticity of the whole medium-horizon commodity→FX
response to `φ_fo` is −1.81).

---

## 6. TASK 6 — Decision rule for the adjudicator

Apply in order. Each branch is decidable from numbers already in this document; none requires
further analysis.

**R0 — Retire the two stale numbers unconditionally.** `91.5%` → **78.1% (R2) / 84.3% (R1)** in
`au_pac.mod:3085`, register §1 M7 and §5.18. Comment-only, no gates, no re-pin. **Do this whatever
else is decided**; it is a factual error of the §5.15/§5.17 class and this pass has already
established the replacement values.

**R1 — Is the medium-horizon response too large?** **YES in REGIME=0** (11.4–15.0×, HAC t = +9.2,
and 8.0× the model's own estimated permanent elasticity), **NO-NOT-REJECTED in the forward
regimes** (2.4–3.4×, |t| ≤ 2.1). Do not re-adjudicate this without new data: the test is built from
series already in the repository and reproduced the committed pins exactly. **"Property, nothing to
see" is not available for REGIME=0.**

**R2 — Does the disclosure package (§5.3, items i–v) ship?** **YES, unconditionally, and it can
ship in a comment-only commit with no gate battery and no re-pin.** It is the minimum honest
response even if FIX-A is refused, because (a) the RDP abstract currently publishes 4.2 per cent
with no qualification, and (b) `α_s_nfa = 0.002` has no provenance at all.

**R3 — Does FIX-A ship?** Decide on this rule, not on taste:

- **SHIP IF** the principal accepts that (i) `α_s_nfa` has no ratified provenance to protect
  (§3.3e), (ii) losing 74.7% of the leg's monetary FX damping (swing 1.2690 → 1.3827, with the
  `pi_au` sign test still passing: −0.0654 vs +0.0394) is an acceptable price for cutting the
  rejection statistic from +9.2 to +3.4, and (iii) a full REGIME=0 re-pin cascade — including the
  RDP abstract's two headline numbers, `10% eps_pcom: s_gap peak` −4.211 → −1.947 @Q9, and
  `100bp eps_i: u_gap` peak *quarter* Q7 → Q8 — is worth spending. The forward regimes, both gates
  with real headroom risk, and the impact-elasticity sign guard are **bit-identical**, so the
  blast radius is confined to REGIME=0.
- **DO NOT SHIP IF** the principal's priority is pin stability, or if the "adjudicated as a
  re-calibration not a wiring fix" classification (§5.1) is not accepted. In that case take R2 alone
  and record M7 as **DIAGNOSED-NOT-ACTIONED**, with FIX-A's exact edit, exact deltas and exact gate
  predictions on file so the decision is a one-line change whenever it is taken.
- **DO NOT SHIP α_s_nfa = 0** even though it is the only setting that clears the test
  (t = 1.70/1.82). It surrenders 100% of a stabiliser whose direction *is* established, and the
  register has already recorded the lesson against imposing a fit target over a live mechanism
  (§5.11 / ECB-MC audit: "never impose a stylized fact against a significant estimate").

**R4 — Do NOT expect FIX-A to close M7.** At FIX-A the window elasticity is 0.328 vs a data 0.067
(t = +3.4). The residual is owned by `β_s_tot`'s and `α_s_rlong`'s own `ρ_s`-amplified level
elasticities, and FIX-B — the complete renormalisation — is **rejected** because it worsens §4.3's
impact undershoot from 3.3× to ≈15× and re-litigates a closed value in substance (§5.2). **M7
therefore closes as PARTIALLY ACTIONED + DOCUMENTED, not as SOLVED, under either branch of R3.**
Anyone who later proposes closing the residual must first re-open §4.3's impact channel (COMFX or a
successor), because the impact and medium-horizon errors are one phase shift and fixing the second
alone shrinks a response that is already too small at the front.

**R5 — Sequencing, if R3 ships.** Comment-only R0+R2 first, as its own commit (no gates). Then
FIX-A as a second commit with the full battery: `check_bk_var` (expect 1.000000), `check_bk`
(expect **bit-identical** 1.087599 — if it moves at all, STOP: the branch-excision premise is
wrong), `-DREGIME=1 check_bk` (expect bit-identical 2.216785), `check_gn_residuals` (1.11e-16),
`repin_irf` + `derive_nominal_pins` + `derive_supply_pins`, `irf_uncertainty_bands` (C18),
`C21_fragility_register_run.m`, `check_tier3_sync.sh`, then the RDP/table/chart re-pin batch
including **the abstract**. Heed the register's `DYN_FLAGS` composition trap: run every non-default
gate, then **re-run at the default and confirm the per-regime report diffs are empty before
committing**.

---

## 7. Artifacts and reproduction

New, untracked, in the working tree (mine):

| file | what it does |
|---|---|
| `/Users/davidstephan/Documents/AUSPAC/dynare/m7_feer_diag.m` | REGIME=0 exact `T`/`R`: baseline profile, five-leg `ρ_s`-accumulated attribution, `nfa_gdp` four-way decomposition, analytic FEER sub-block eigenvalues, 15-config counterfactual sweep with the monetary-swing metric, measured `eps_s` loop gain, permanent-vs-transitory consistency check → `dynare/m7_feer_diag_out.txt` |
| `/Users/davidstephan/Documents/AUSPAC/dynare/m7_feer_regime.m` | REGIME=1 and REGIME=2 flow attribution + `α_s_nfa`/`θ_nfa`/`w_x_res` sweep with `max|eig|` against each regime's `check_bk` band → `dynare/m7_feer_regime_out.txt` |
| `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/m7_rer_horizon_lp.m` | the new data-side comparator: paired local projections of the RER gap AND the commodity gap on the same AU-exogenous surprise, h = 0…16, HAC NW, three sub-samples, two gap constructions → `data/pac_blocks/m7_rer_horizon_lp_out.txt` |
| `/Users/davidstephan/Documents/AUSPAC/dynare/m7_model_vs_data.m` | the formal test: model-implied LP coefficient vs the estimate, per horizon and over the Q8–Q16 window, all three regimes → `dynare/m7_model_vs_data_out.txt` |
| `/Users/davidstephan/Documents/AUSPAC/dynare/m7_fixA_pins.m` | FIX-A: exact REGIME=0 pin deltas, `max|eig|`, window t-stat, damping-retention arithmetic → `dynare/m7_fixA_pins_out.txt` |
| `/Users/davidstephan/Documents/AUSPAC/dynare/m7_lobe_check.m` | falsification check that FIX-A does not re-open the `alpha_s_pi` FX–CPI failure mode |

Reproduce:
```
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m7_feer_diag"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m7_feer_regime"
/Applications/MATLAB_R2026a.app/bin/matlab -batch "run('/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/m7_rer_horizon_lp.m')"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m7_model_vs_data"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m7_fixA_pins"
/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "m7_lobe_check"
git show c1ef051^:dynare/diag_sgap_loop.m     # the provenance finding, §3.3(e)
git show c1ef051^:dynare/sweep_beta_sgap.m    # the "-5% band" finding, §3.3(f)
```

**Method validation:** every model run reproduces committed pins exactly (ten cross-checks listed in
§1.1); every decomposition closes to machine precision (≤ 1.5e−12); the analytic static-gain formula
in §3.1 is confirmed against the simulated FEER slice.

**Not done, deliberately:** `au_pac.mod` not edited; no gate run with any counterfactual `.mod`;
no `repin_irf`; `eps_g` / `eps_pQ_nm` / `eps_tp` / supply-side / C18 / C21 deltas under FIX-A not
measured (flagged NOT MEASURED in §5.1); `kappa_nfa` untouched and unproposed.

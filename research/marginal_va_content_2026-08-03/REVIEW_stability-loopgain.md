<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# REVIEW — MARGINAL_SPEC, adversarial math review, lens: **stability / loop gain**

**Reviewer role:** refute. No MATLAB run, no `.mod` edit, no commit. Every derivation below was
worked from `dynare/au_pac.mod` at the stamped sha and from
`dynare/aux/model_object.json` via `model_facts.py` (`--check` = FRESH at the stamp). Every
number is reproducible from the arithmetic shown.

## VERDICT: **REVISE — do not execute this spec as written.**

The loop-gain objection the spec anticipated is **not** the objection that lands. On pure
transmission gain the spec is right and I could not break it: the dominant contemporaneous
loop is *negative* feedback and the change makes it **more** damped, and the pQ/n reader
uplift is ~1.16× against a documented ~8× wall. That part survives (§S).

Four other things do not survive, one of them decisive on my own lens:

| # | finding | class | severity |
|---|---|---|---|
| **F1** | The change **breaks an exact identity property** — market and non-market potential currently cancel *exactly* out of `ln_Q`. After the add-on, measured GDP falls when potential rises with demand unchanged. Wrong-signed supply channel; a **new** sd_gap source. | correctness | high (structural), low (magnitude) |
| **F2** | Almost the whole of consumption's excluded slice `s_c = 0.154` **is dwellings**, and dwellings is the one "inelastic" sector the model itself documents as demand-responsive (`beta_dw_c=0.053`, `rho_dw=0.945`, LR 0.964). The v1 scope is inverted: it excludes exports, where the premise holds, and includes consumption, where it fails. | premise | high |
| **F3** | The HYBRID eigenvalue band has **0.0405 % of level** slack left. The two most recent members of *this exact change class* (demand-side reader changes) each displaced the binding jumper root by **+0.049 %** and **+0.042 %** — each more than the whole remaining slack — and `check_bk.m` records a standing prohibition on a **third widening** without a root-displacement analysis first. Rollback trigger #1 then mandates revert. | stability | **decisive** |
| **F4** | The harness cannot detect what it exists to detect. W3.ii's FAIL threshold is **15× the effect**; W3.v runs REGIME=0 only, reports no period/damping, and the IRF test stops at Q40 — so the project's documented **BK-invisible cycle** mode is invisible to it. The equation being edited is documented as having an *"all-real spectrum"* that the add-on puts at risk. | test design | high |

---

## 0. What I verified mechanically before arguing

| claim | result |
|---|---|
| E1–E8 old-text blocks appear **exactly once** in the current `au_pac.mod` | **all 8 = 1** (python exact-substring count) |
| `model_facts.py --check` | `FRESH mod_sha1=83f4a59f… head=98e6558` |
| Check H (a) `Σ w_j m_j + C4 = w_qn_nm` | `0.5830000000000652` vs `0.583`, dev **6.5e-14** ✓ |
| Check H (b) `Σ w_j n_j` (with the `n_ib*(1-w_ib_m)` C4 form) | `0.184900201…` vs `0.1849` ✓ |
| `Σ_d o_d_c = m_c` (E6–E8 telescoping premise) | `0.019269286217+0.066003340801+0.442641765016 = 0.527914392034` **exact** ✓ |
| `yhat_au` hits in `CURRENT_IRF_PINS.txt` = 11; `yhat_nm_dem`/`sd_gap` = 0 | ✓ |
| eps_i `yhat_au` peak `-0.377% @Q8` (spec's rollback #9 anchor) | matches `CURRENT_IRF_PINS.txt:9` ✓ (**but see D4** — it is hardcoded, against pin doctrine) |
| `ln_QN_nmk == ∫ dln_y_star_nmk` (E5's bracket must cancel exactly) | re-derived from `:2621` vs `:2748`-block — **consistent** ✓ |
| `dln_c` SS `= g_c = g_y` (`:1188`, `:3934`); `dln_y_star_nm` SS `= g_qnm` (`:4093`) ⇒ bracket SS = 0 | ✓ BGP claim §1.3(a) holds |

So the spec is *mechanically* clean. The problems are in the economics and in the tests.

---

## 1. The loop-gain question, answered with algebra (my lens)

### 1.1 Notation

From the compiled object:

```
a ≡ w_c·(m_c_marg − m_c) = 0.55·(0.624015133947 − 0.527914392034) = 0.052855408052
b ≡ w_c·(n_c_marg − n_c) = 0.55·(0.120428143229 − 0.101881743820) = 0.010200519675
D_c = m_c+n_c+omega_pc = 0.845996135854 ;  uplift m_c_marg/m_c = 1.182038495945
```

### 1.2 The exact GDP identity — the thing the change breaks (**F1**)

Substituting `yhat_nm_dem` (`:3534`, `kappa_mqc = 0` compiled) and `ln_Q_nmk` (`:2720`) +
`yhat_nmk_dem` (`:3585`) into `ln_Q` (`:2778`):

```
w_qn_nm·ln_QN_nm + yhat_nm_dem  = ln_Q_nm_dem  + w_qn_nm ·eps_q
w_qn_nmk·ln_Q_nmk               = ln_Q_nmk_dem + w_qn_nmk·eps_nmk
⇒ ln_Q = w_qn_m·ln_Q_m + ln_Q_nm_dem + ln_Q_nmk_dem + w_qn_dw·ln_Q_dw + iv_gap
         + w_qn_ag·ln_Q_ag + w_qn_nm·eps_q + w_qn_nmk·eps_nmk
```

**Market and non-market potential cancel EXACTLY out of measured GDP.** [stated: algebra
from `:2778`, `:3534`, `:3585`, `:2720`.] GDP's market and non-market components are purely
demand-determined; potential reaches GDP *only* through the `theta_dem`/`theta_dem_nmk`
error-correction drains. This is a real and valuable structural property of the model — and
nothing in the spec notices it exists.

The add-on injects `−a·(dln_y_star_nm − g_qnm) − b·(dln_y_star_nmk − g_y)` into that
accumulator, and those terms **do not cancel**. Writing `x` = `ln_Q_nm_dem` deviation,
`P` = market-potential own-unit deviation, `θ = theta_dem`:

```
δx_t = (1−θ)·δx_{t−1} − a·ΔP_t          (δ = post-change minus baseline)
```

so measured GDP acquires `−a·[decayed cumulation of ΔP]`, half-life `ln0.5/ln0.95 = 13.5 q`.

**Consequences.**

1. **Wrong-signed supply channel.** A positive market-supply shock with demand unchanged
   currently leaves `ln_Q` unmoved on impact (correct — GDP is demand-determined here).
   After the change it **falls** by up to `a·δP = 0.0529·δP`. The equivalent statement in
   gap space: `∂yhat_nm_dem/∂P` goes `−0.583 → −0.635855` (**×1.09066**); nmk
   `−0.1849 → −0.195101` (×1.05517). Neither ratio appears anywhere in the spec, which
   discusses only the 1.182× demand uplift.
2. **A new sd_gap source, in the wrong direction.** `sd_gap = ln_Q_E − ln_Q`; `ln_Q_E`
   does not move under a demand-neutral supply shock, so `sd_gap` gains `+a·[…]`. The
   change **manufactures** statistical discrepancy out of supply shocks while removing it
   from demand shocks.
3. **It re-opens the capital-deepening loop the model deliberately broke.** `au_pac.mod:2703`:
   *"ib_hat keys off THIS (exogenous) instead of potential, so capital can't chase its own
   output contribution -> the deepening loop is broken (k*->0)"*. The add-on routes
   capital-inclusive potential straight back into the demand accumulator, i.e. into
   `ln_Q_nm_dem` → `yhat_nm_dem` → the `b3_ib` accelerator. The repo has already diagnosed
   and fixed this exact hazard once; the spec reintroduces it and never cites `:2703`.

**Magnitude, honestly.** Small. From `check_trend_consistency_report.txt` (KX table),
`eps_gprod +1%` at Q200 gives `dem = +0.694`, `pot = +0.803` GDP-units ⇒ own-unit
divergence ≈ `0.109/0.583 = 0.187 pp`, so the add-on moves the THETA0 wedge by
`a·0.187 ≈ 0.010`. For `eps_wdr` the KX table gives `pot = +0.0946`, `dem = +0.0818` ⇒
add-on ≈ `+0.0012`. So F1 is an **architectural** defect (an exact property destroyed, a
sign inverted, a closed loop reopened), not a numerical blow-up. I state that plainly
rather than overselling it. But "small and wrong" in a model whose stated dominant failure
mode is staleness-by-accretion is still a reason not to land it in this form.

### 1.3 Contemporaneous loop gain — **the spec's stability case survives, and is stronger than it claims**

`diff(ln_c_level)` (`:2219`) reads `yhat_au` **contemporaneously**, four times:

```
∂dln_c/∂yhat_au = b3_c − b_HtM − b_HtM_tr − b_HtM_pr
                = 0.0265 − 0.32 − 0.05 − 0.05 = −0.3935
```

(`wt_H_real_gap`/`tr_H_real_gap`/`prop_H_real_gap` read `yhat_au(-1)` — lagged, `:3781` ff.,
so they do not enter the contemporaneous loop.) Two other components close contemporaneously:
`diff(ln_ih_level)` at `+b3_ih = 0.2179` (`:2270`) and `dln_g` at `phi_g = −0.1` (`:3439`).
`dln_ib`, `dln_ig`, `dln_x`, `iv_stock` are all lagged.

```
L ≡ ∂ln_Q/∂yhat_au
  = w_c·(m_c+n_c)·(−0.3935) + w_ih·(m_ih+n_ih)·(0.2179) + w_gc·(m_g+w_nm_g)·(−0.1)
BASELINE : 0.3463878·(−0.3935) + 0.0406403·0.2179 + 0.1754335·(−0.1) = −0.144991
POST     : 0.4094443·(−0.3935) + …                                    = −0.169804
simultaneity multiplier 1/(1−L):  0.873369  →  0.854844   (−2.1 %)
```

**The contemporaneous loop is negative feedback, and the change makes it more damped, not
less.** [stated: algebra from compiled parameters.] This is the opposite of what a naive
"1.3× amplification" reading would predict, and it is because Australia's hand-to-mouth
block (`b_HtM = 0.32`) enters as `b_HtM·(wt_H_real_gap − yhat_au)`. The spec did not derive
this; it should, because it is its best stability argument.

### 1.4 The pQ/n reader claim — survives quantitatively

Consumption is 90 % of the eps_i demand fall [stated, tasking / adding-up report], so the
`yhat_nm_dem` response to eps_i scales by ≈ `1 + 0.9·0.182 = 1.164`. The readers
`a_pQ_y, a_n_y, b2_pQ, b5_n, b3_ib` all read `yhat_nm_dem/w_qn_nm` with an **unchanged**
divisor, so each sees ~1.16× on the monetary shock, against the measured ~8× joint wall.
**Two orders of margin. Survives.** One caveat the spec should state: the 8× sweep scaled
the *reader coefficients*; scaling the *gap* is equivalent only for shocks whose gap is
consumption-dominated. It is for eps_i; it is not for eps_wdr or eps_pcom.

### 1.5 The new capital→GDP→capital loop — small DC gain, **but bad phase**

New path: `yhat_nm_dem` → `b3_ib` (`:2354`) → `ln_ib_level_nm` → `dln_k` (`:2503`, PIM) →
`dln_k_nm` (`:2589`) → `dln_y_star_nm` (`:2608`, `alpha_nm = 0.35`) → **(new)** `−a` into
`ln_Q_nm_dem` → `yhat_nm_dem`.

```
gap g → ib level (b3_ib/w_qn_nm)·g = 1.1835·g → K_nm level ≈ 1.1835·g (LR)
      → ln_QN_nm level 0.35·1.1835·g = 0.4142·g → GDP −a·0.4142·g = −0.0219·g
open-loop DC gain of the new loop ≈ −0.0219   (negative = damping)
```

2.2 % negative feedback is nowhere near a resonance. **But the sign is not the risk — the
phase is.** `au_pac.mod:2350-2353` records that the *level* form of this very accelerator
"closed `dln_ib -> ln_Q_nm_dem -> resid -> b3_ib` and needed `theta_dem=0.15` to damp; the
growth form is loop-safe at `theta_dem=0.05` (**all-real spectrum**, evidence/gapfix/
v_gf_005)" [stated]. The add-on inserts a *long-lagged* (capital, K/Y ≈ 18 q) negative
feedback into a loop that was deliberately engineered to an **all-real** spectrum. Long-lag
negative feedback is precisely how a monotone response becomes a slow oscillation. This is
the project's documented **BK-invisible cycle** mode, and §1.6 of the spec does not mention
that this loop exists.

### 1.6 Judgement on loop gain

**Not reckless. Marginal, not safe.** The gain increases are small (contemporaneous: more
damped; readers: 1.16× vs an 8× wall; new capital loop: 2.2 % DC). The residual risk is
concentrated in (i) the all-real-spectrum property of the ib/gap loop and (ii) the
razor-thin HYBRID band — neither of which the spec's tests can see. See F3/F4.

---

## 2. F2 — the premise is inverted for the only component in v1

The motivating story is: mining, agriculture and dwelling services are inelastic, so a
marginal demand dollar concentrates in the elastic remainder. For mining and agriculture
this is verified in the tasking (`psi_qm = 0`; `yhat_ag_gap` is pure weather AR(1)). For
dwellings it is **false, and `au_pac.mod` says so**:

> `:3483` — *"mining reads foreign activity only and ag is weather; **dwellings DOES carry a
> lagged `beta_dw_c` demand feed, so 'demand-blind' is true of mining and ag, not of
> dwellings**"* [stated].

`yhat_dw_gap = rho_dw·yhat_dw_gap(-1) + psi_dw·ph_gap(-1) + beta_dw_c·yhat_nm_dem(-1)`
(`:2408`), with `beta_dw_c = 0.053`, `rho_dw = 0.945` ⇒ LR elasticity to the market gap
`0.053/0.055 = 0.9636`; `ln_Q_dw = ln_QN_dw + yhat_dw_gap` (`:2769`) ⇒ GDP loading
`w_qn_dw·0.9636 = 0.089425` per unit of sustained market gap.

**Which sector is `s_c`?** `s_c = 1 − m_c − n_c − omega_pc = 0.154004`. Dwelling-services
VA is `w_qn_dw/GDP = 0.0928` and is essentially all household consumption (imputed + actual
rent), so its content per $ of HFCE is `0.0928/0.55 = 0.1687` — **larger than the entire
`s_c` residual**. [inferred, from compiled weights; falsifiable against `build_io_bridge`.]
Whatever the basis reconciliation, dwellings dominates `s_c` and leaves essentially nothing
for mining/agriculture/product taxes inside consumption.

So: **v1 excludes exports — where mining and agriculture actually sit and where the premise
is true — and applies the uplift to consumption, where the excluded slice is the one sector
the model already routes demand into.** That is the scope decision exactly backwards
relative to the economics. §1.5's export exclusion is well argued *on the export side*; the
consumption inclusion is not argued at all, it is assumed.

**How much is double-counted?** Less than the LR elasticity suggests, because `theta_dem`
drains `yhat_nm_dem`. Simulating a unit `dln_c` impulse (market gap decaying at `1−θ=0.95`,
dwellings at `rho_dw=0.945`):

| horizon | dwellings GDP contribution per unit `dln_c` impulse | as extra content per own-unit C |
|---|---|---|
| Q4 | 0.00486 | 0.0088 |
| Q8 | 0.00783 | 0.0142 |
| Q19 (peak) | **0.01028** | **0.0187** |
| Q40 | 0.00698 | 0.0127 |

So the model already recovers ~**12 %** of `s_c` at the peak, and the true elastic
denominator for consumption should be ≈ `D_c + 0.019 = 0.865`, giving `m_c_marg = 0.6104`
(uplift **1.156**, not 1.182). Not fatal arithmetic — but the *justification* for the
uplift is falsified even though the *number* only moves 2 %.

**On absorption (the spec's §2.2).** I tried to break the no-double-count claim and
**failed** — it survives, but the spec's arithmetic is wrong in the safe direction. The
model's import equation has `beta_m_ne = 1` (unit elasticity, `:` iad block), so realised
marginal import absorption is the **average** content `omega_pc = 0.2162`, not the priced
`omega_pc/D_c = 0.2556`. Total realised absorption per marginal C dollar:

```
0.744443 (VA, marginal) + 0.2162 (imports, model) + 0.0187 (dwellings, peak) = 0.97934 ≤ 1
```

The spec's `0.744 + 0.224 = 0.968` omits dwellings and uses a Q8 import reading. Correct
ceiling statement: absorption peaks at ≈ 0.979 around Q19 and never exceeds 1. **§2.2's
conclusion survives; its proof should be re-stated.**

### 2.1 Delivery will fall short of the §2.1 prediction

The predicted Q8 improvement (`−0.2303 → ≈−0.165`) assumes the bracket carries the whole
consumption impulse, i.e. `pgd = 0`. Under eps_i investment collapses, capital falls,
`dln_y_star_nm` falls, so `pgd < 0` and the bracket `(dln_c−g_c) − pgd` is **smaller** in
magnitude than `(dln_c−g_c)`. With market potential down ~0.05–0.10 % cumulated at Q8
against consumption down ~1.03 % own-units, the delivered uplift is ≈ 93 % of the predicted
one [inferred]. Rollback trigger #7 and the "≥60 % of predicted" adjudication should
survive that, but §2.1's number is an **upper bound**, and the spec presents it as a point
prediction.

---

## 3. F3 — the decisive stability finding: the HYBRID band is already spent

`dynare/gates/check_bk_report_regime2.txt` (current):

```
max|eig| = 1.088581   [band <= 1.089022]      remaining slack = 0.000441  (0.0405 % of level)
```

`dynare/gates/check_bk.m:89-118` [stated, verbatim]:

> `eig_band = max(1./disc)*(1+1.9e-3);`
> *"HEADROOM RE-BASED TWICE on 2026-08-02 (gap re-point adoptions, register §1.-4) … the
> 5-reader level re-point displaced the HYBRID jumper root 1.087599 → 1.088134 (+0.049 % of
> level) … the ECB-BASE growth-form ib accelerator … moved it 1.088134 → 1.088592 (+0.042 %
> further) … New remaining slack = 0.000430 (0.0396 %).*
> *⚠ TWO adjudicated displacements in one day means the **ROOT-DISPLACEMENT MECHANISM** (why
> demand-side reader changes move the beta_uip jumper root) **deserves its own scoped
> analysis before any third widening** — register §1.-4 still-open list. **A further
> +0.04 %-of-level displacement still FAILS this gate.***
> *⚠ TIGHT BOUND, NOT A LOOSE SANITY CHECK … Do not assume this band has slack it does not
> have."*

The proposed change **is a demand-side reader change** — the same class, and structurally
larger than either precedent: it rescales the consumption→VA transmission by 18.2 % *and*
adds a term that did not previously exist in the demand accumulator (`dln_y_star_nm`,
capital-inclusive). Both precedents consumed **more than the entire remaining slack**. The
prior for a third displacement of ≥ +0.04 % of level is therefore high, and the mechanism
is by the gate's own admission **unexplained**, so it cannot be predicted or bounded from
here.

Then spec rollback trigger #1 — *"Any BK gate FAIL … in ANY of the three regimes at chi=1"*
— mandates immediate revert. **The most likely outcome of executing W4 as written is: burn
a full three-regime battery, a `repin_irf` cycle, a Check H re-pin and a paper Check F
fire, then revert.**

The spec must not be executed until the register's own precondition is met.

**BLOCKING B1:** run the owed **root-displacement analysis** (register §1.-4, `check_bk.m:100`)
*before* any `.mod` edit, and predict the HYBRID displacement. If it cannot be predicted, the
spec must carry an explicit adjudication rule distinguishing "band artefact, adjudicate a
widening with root-displacement evidence" from "genuine determinacy loss" — because
`bk_ok = (n_exp == nfwd)` is the real determinacy test and the band is a *tripwire*, and the
spec currently conflates them under one rollback trigger.

**BLOCKING B2:** REGIME=1 (full-MCE) `pac_expectation_pac_ib_nm` is a **forward jumper**
(`:2334`). The path `E_t[·] → dln_ib → dln_k → dln_k_nm → dln_y_star_nm` already reaches
`yhat_au` contemporaneously through `ln_QN` (`:2506`, `:2388`); the add-on adds a **second**
contemporaneous route from that same forward-jumper-fed object into `ln_Q` itself, raising
the gain of that path from `−0.583` to `−0.635855`. That is a 9.07 % gain increase on a loop
that contains a jumper, in the regime with 11 explosive roots. The harness (W3) runs
**REGIME=0 only**. No margin is measured in REGIME=1 or 2 anywhere in the spec.

---

## 4. F4 — the harness cannot detect the failures it exists to detect

### D1. W3.ii's FAIL threshold is 15× the effect — it is a null test

The a-priori effect is `a·(δ_c − Δpot)`. From `check_trend_consistency_report.txt`, the
model's own worst supply-shock demand/potential divergence is `0.109/0.583 = 0.187` own-log-pp
per +1 % shock (`eps_gprod`, Q200) ⇒ expected effect ≈ `0.0529·0.187 = 0.010`. The spec's
threshold is **0.15**. For it to fire, consumption would have to diverge from market
potential by `0.15/0.052855 = 2.84` own-log-pp per +1 % permanent shock — an order of
magnitude outside anything the model produces. **W3.ii as specified will pass regardless of
what the change does.** Calling it "the decisive harness measurement" is not supportable.

Also: the rule *"FAIL-flag if any row changes class SETTLED→DRIFTING"* grandfathers
`eps_tot_perm`, which is **already** DRIFTING (`+2.783e-04 %/q` at THETA0, wedge `+0.3675`)
and is the row where `δ_c − Δpot` is largest and growing. A worsening drift slope on that
row is invisible.

**Required replacement (D1'):** compute the prediction *inside* the harness from the same
run — extract `δ_c` (cumulated `ln_c_level` deviation) and `Δpot` (cumulated
`ln_QN_nm_cyc`), form `a·(δ_c − Δpot)`, and **FAIL if |realised Δwedge − predicted| > 0.02**.
That tests the mechanism rather than a loose magnitude. Add: for DRIFTING rows, FAIL if
|slope| grows by > 25 % vs baseline.

### D2. W3.v cannot see a BK-invisible cycle — the documented failure mode

W3.v reports: unit-root count, max modulus, max modulus excluding unit roots, distance-to-1.
It reports **no argument, no period, no damping-per-cycle**, and W3.iii's IRF table stops at
**Q40**. Nothing in the harness looks at H=200 paths under the *production* configuration
(`theta_dem = 0.05`); test (ii)'s H=200 runs only at THETA0 and only for permanent shocks.

A weakly-damped 60-quarter cycle excited by eps_i would therefore show as: modulus
0.985 (< the 0.999 flag), Δ vs baseline +0.010 (< the +0.02 flag), Q40 IRF looking fine.
**Undetected.** This is verbatim the mode CLAUDE.md/memory warns about ("always check the
spectrum + H=200 component paths, not just max|eig|"), and §1.5 above shows the change adds
exactly the long-lag negative feedback that produces it, into an equation whose comment
(`:2352`) advertises an **all-real spectrum** as its safety property.

The `0.999` absolute threshold is additionally a landmine: the unit-root test is
`|abs(λ)−1| < 1e-6`, so any root at 0.9995 counts as "non-unit". With `1−theta_dem = 0.95`,
`rho_dw = 0.945` and 45 unit roots plus near-unit cointegrating roots in REGIME=0, the
baseline largest non-unit modulus is **unmeasured** and may already exceed 0.999. A threshold
must never be written before its baseline is measured.

**Required replacement (D2') — the FAIL thresholds the spec should use:**

*Spectrum, all three regimes (not REGIME=0 only):*
1. Report every `λ` with `|λ| ≥ 0.90`. For each **complex** pair report period
   `T = 2π/|arg λ|` (quarters) and per-cycle damping `Dmp = |λ|^T`.
2. **FAIL** if any non-unit `|λ| > 1 + 1e-8`.
3. **FAIL** if the *count of complex pairs with `|λ| ≥ 0.90` increases* vs baseline — this is
   the direct test of the `:2352` all-real-spectrum property.
4. **FAIL** if any complex pair with `T ≥ 12 q` has `Dmp > 0.50` where the baseline had none,
   or an existing such pair's `Dmp` rises by `> 0.05`.
5. **HARD STOP** (not auto-revert) if the HYBRID binding jumper root is displaced by more
   than **+0.0405 % of its level** (the measured remaining slack) — with the
   root-displacement analysis attached, per §3.
6. All absolute thresholds set **from the measured baseline**, never pre-written.

*Paths:* H=200 under the **production** configuration for `eps_i` and `eps_ib`, for
`yhat_nm_dem`, `yhat_au`, `sd_gap`, `ln_ib_level_nm`, `ln_K_nm`, `ln_QN_nm_cyc`. **FAIL** if
the number of sign changes after Q40 increases, if `|path(Q100)| > 0.05·peak`, or if the last
local extremum moves beyond Q80.

**Do all three regimes need testing? Yes — and W3 currently tests one.** REGIME=2 is where
the binding constraint lives (§3); REGIME=1 is where the forward jumper enters the amplified
loop (B2). A REGIME=0-only margin report is the least informative of the three.

### D3. A missing test that would catch F1 directly

Add: **assert the potential-cancellation**, or measure and disclose its loss. Concretely,
run `eps_lambdaN_LR`, `eps_wdr`, `eps_ib` under the production configuration and report
`sd_gap` at Q1…Q40. **FAIL if `max|sd_gap|` rises for any pure-supply shock.** The current
harness measures the sd_gap benefit on eps_i only and never checks whether the change
*creates* sd_gap elsewhere — i.e. it cannot detect that the objective function got worse in
aggregate.

### D4. Smaller test-design defects

- **Inconsistent tiers:** W3(vi) hard-asserts `≤1e-12` while rollback trigger #3 uses the
  `1e-9` NOISE tier for the same fact. Pick one. And the chi=0 bitwise expectation is not
  guaranteed: `dln_y_star_nm` newly appears in the `dln_Q_nm_dem` *incidence pattern* even
  though its Jacobian entry is exactly `0.0`, which can reorder Dynare's block/QZ arithmetic.
  A 1e-12 trip should require written diagnosis, not automatic rollback — a false revert
  costs a full battery cycle.
- **Pin doctrine:** rollback trigger #9 hardcodes `−0.377 %`. I verified it currently matches
  `CURRENT_IRF_PINS.txt:9`, so it is not stale — but CLAUDE.md: *"Never hardcode pin values
  into scripts or doc headers — read them from the pin file."* The harness must read it.
- **THETA0 feasibility:** test (ii) sets `theta_dem = theta_dem_nmk = 0` and re-solves. The
  current gate records `n_unit 45 → 50` in that configuration. The spec never asserts BK
  feasibility *in the THETA0 configuration post-change* before trusting its H=200 numbers.
  Add `expl_theta0 == 0` and `n_unit` delta as asserts, as the existing gate does.
- **Check H (h) re-pin scope:** correct as far as it goes, but `check_weight_closure.py`'s
  `check_b` uses the `n_ib*(1−w_ib_m)` C4 form (`:460`). If a marginal add-on is ever
  extended to the `ib` leg, (b)'s formula must be re-derived, not just re-hashed. Worth a
  note in the checker.

---

## 5. Repair paths (constructive, ranked)

**R-A (recommended). Replace the potential reference with the realised supply-only
aggregate.** The economically exact reference for "how much of this demand impulse must the
elastic sectors absorb" is *how much the inelastic sectors actually moved*, not how much
potential moved:

```
sog_t ≡ [ w_qn_m·Δln_Q_m + w_qn_dw·Δln_Q_dw + w_qn_ag·Δln_Q_ag
          − (w_qn_m+w_qn_dw+w_qn_ag)·g ] / (w_qn_m+w_qn_dw+w_qn_ag)
leg_c = w_c·m_c·(dln_c−g_c) + chi·w_c·(m_c_marg−m_c)·[ (dln_c−g_c) − sog_t ]
```

Properties, all verified from the model: (i) the permanent-uniform-shift protection is
**preserved** — under a uniform δ all three sectors move δ and the bracket vanishes;
(ii) it injects only *realised* sector output, which is **already inside `ln_Q`**, so the
exact potential-cancellation of §1.2 survives and F1 disappears; (iii) it **automatically
nets the dwellings response** — if dwellings expands, the bracket shrinks and the uplift
self-limits, dissolving F2's double-count without any new parameter; (iv) `q_m_gap`,
`yhat_ag_gap`, `yhat_dw_gap` and `ln_QN_dw` are all predetermined at `t`, so **no new
contemporaneous simultaneity** and no new forward-jumper coupling — which removes B2 and
materially lowers the F3 root-displacement risk; (v) it is *additive* in the sense the
additive-vs-renorm ruling intends (you subtract what the excluded sectors did), which is a
stronger answer to §1.4 than the one the spec gives.

**R-B (second best).** Keep the add-on but reference `Δln_Leff_cyc` (`:2704`, exogenous
effective labour supply) instead of `dln_y_star_nm`, citing the `:2703` precedent that put
`ib_hat` on the exogenous anchor precisely to break the deepening loop. Removes the capital
loop and B2; F1's injection remains but is exogenous-driven and bounded.

**R-C (scope).** Before *any* wiring: decompose `s_j` into {mining, dwellings, agriculture,
net product taxes, basis residual} in `build_io_bridge`. Two facts depend on it and neither
is currently known: (a) `s_c ≈ dwellings` (F2); (b) product taxes sitting inside `s_c` make
`D_c` too small and the uplift **anti-conservative** — the spec's open question 5 claims the
basis mismatch is "absorbed conservatively (larger D_c ⇒ smaller uplift)", but the tax wedge
sits *outside* `D_c` and pushes the uplift the **other** way. As scoped, v1's only live
component is the one where the premise fails; with exports excluded on economics and
ib/gi/ih/g excluded on measurement, there is no defensible v1 until `s_c` is decomposed.

---

## 6. WHAT SURVIVED MY ATTACK

I tried to break each of these and could not:

1. **§1.2 — the blanket ×1.3023 rescale is correctly rejected.** Re-derived independently:
   `Σ w_j m_j` would become `w_qn_nm·1.3023`, leaving a permanent `0.3023·w_qn_nm·δ` wedge
   under a uniform shift, drained only by `theta_dem`. Exactly the 3c28165b defect. Correct.
2. **§1.3(a) BGP.** Verified from the SS block: `dln_c` SS `= g_c = g_y` (`:1188`, `:3934`),
   `dln_y_star_nm` SS `= g_qnm` (`:4093`), `dln_y_star_nmk` SS `= g_y` (`:4094`) ⇒ both
   brackets are identically 0 at SS; `:4117` unchanged. No `/100` bridge needed — both factors
   are fraction-class log-growth deviations. Correct.
3. **§1.3(b) self-closing under permanent uniform shifts.** Re-derived: the cumulated add-on
   is `a·(δ_c − Δpot)`, identically 0 for `δ_c = Δpot`, for **any** `m_c_marg`. The Check H
   (a)/(b) closures genuinely do not transfer. Correct, and it is the spec's best result.
4. **§2.2 no-double-counting.** Survives, and by more margin than claimed: the model's
   `beta_m_ne = 1` import equation absorbs at the **average** content 0.2162, below the
   priced 0.2556, so peak total absorption is ≈ 0.979, not the claimed 0.968 and not > 1.
   (The stated arithmetic should be corrected to include dwellings; the conclusion holds.)
5. **§1.6 pQ/n loop-gain claim.** Quantified independently: ~1.16× on the eps_i gap against a
   ~8× wall. Correct.
6. **The contemporaneous simultaneity is safer after the change, not riskier.**
   `L: −0.144991 → −0.169804`, multiplier `0.8734 → 0.8548`. Derived here, not in the spec.
7. **E5's nmk mirror is internally consistent.** I re-derived `ln_QN_nmk = ∫ dln_y_star_nmk`
   from `:2621` vs the `:2748` block; the bracket cancels exactly against `yhat_nmk_dem`'s
   potential term. Treating both mirrors is required and correctly specified.
8. **E6–E8 division-satellite ripple.** `Σ_d o_d_c = m_c` holds exactly
   (`0.019269286217 + 0.066003340801 + 0.442641765016 = 0.527914392034`), so the telescoping
   `Σ_d tilt_d = (1−theta_dem)·Σ_d tilt_d(−1)` and the `yhat_sat_sum_rep == 0` trap survive.
   Promoting the three tilt equations into Check H (h) is the right call.
9. **All E1–E8 old-text blocks appear exactly once**, and the pin-file claims (11 / 0 / 0 and
   the `−0.377 % @Q8` anchor) are accurate at this vintage.
10. **§1.5's export exclusion.** The economics is right: resource export volumes are
    price-rationed (`b_xres = 0`), so marginal domestic content of export demand is not above
    average. This is the one place the additive-vs-renorm ruling was applied correctly.

---

## 7. Blocking conditions before any `.mod` edit

1. **B1** — root-displacement analysis for the HYBRID `beta_uip` jumper root (register §1.-4),
   with a predicted displacement and an adjudication rule separating band-tripwire from
   determinacy loss. Remaining slack is **0.0405 % of level**; the two precedents in this
   change class each exceeded it.
2. **B2** — a REGIME=1 and REGIME=2 stability-margin report, not REGIME=0 only.
3. **B3** — decompose `s_c` (dwellings vs mining vs ag vs net product taxes). Do not calibrate
   `D_c` against an undecomposed residual; the tax component pushes the uplift the wrong way.
4. **B4** — resolve F1: adopt R-A or R-B, or carry an explicit, disclosed statement that
   measured GDP now responds to potential with coefficient `−0.052855` where it responds `0`
   today, plus the D3 pure-supply-shock sd_gap test to bound the cost.
5. **B5** — replace the W3.ii threshold (D1') and the W3.v spectrum/path tests (D2'), and add
   D3. As written the harness cannot fail.

Conditions 1–3 are prerequisites to *designing*; 4–5 are prerequisites to *running*.

---

### Provenance

All parameter values via `dynare/aux/model_facts.py` / `model_object.json` at
`mod_sha1 = 83f4a59f8ce966a61bf98355cb849151986c2eca` (FRESH). Equation text cited by
`au_pac.mod:line`. Gate figures from `dynare/gates/check_bk_report*.txt` and
`dynare/gates/check_trend_consistency_report.txt` as committed; per CLAUDE.md a gate report is
not proof the gate ran — these should be re-run before adoption. No MATLAB was run, no file in
`dynare/` was modified, nothing was committed.

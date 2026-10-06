# The `_star` accumulator contract, audited across every PAC block

<!-- model-sha1: 785d917401a045a928c35b93eeee078f73bbb9f7 | repo-head: 73a0898e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Follow-on from register §1.-62, which fixed the standard-shock battery to report `ln_IB` rather
than `ln_ib_level` and flagged that the corrected object reads BI/GDP ≈ 6.2, above the family
envelope. This pass asks *why* `ln_IB` is that large, and finds that the excess is not an economic
property of the investment block at all.

Reproduce: `matlab -sd dynare -batch "addpath('<here>'); ib_decomp"` (and `ib_decomp2`,
`nom_close`, `star_audit`). Each writes its `.txt` beside itself. All runs REGIME=0, 100bp `eps_i`
normalised on `i_au` Q1 = 0.25, except where noted.

---

## 1. The contract

`au_pac.mod:1998-1999`, the comment above the `LT_IB` / `LT_IH` trend declarations, states it:

> `// expenditure quantity levels -> trending I(1) (bit-identical via +g_* offset on each _star accumulator).`
> `// C trends at g_c=g_y (LT_Y); business inv at g_ib (LT_IB); housing inv at g_ih (LT_IH).`

**Bit-identical via the `+g_*` offset.** A `_star` accumulator exists so a de-drifted PAC object can
be re-trended into an I(1) level that a deflator can multiply (`ln_IBN`, `share_ib_nom`). Its
contents are supposed to be the deterministic BGP drift and nothing else.

Two testable consequences:

- **Inertness.** A trend accumulator must not respond to a purely cyclical shock.
- **Mirror.** The re-trended level must be the running sum of the flow the rest of the model reads:
  `Δ ln_X ≡ dln_x`. This is what makes the expenditure components sum to GDP.

## 2. Result: three of the four expenditure stars violate both

`star_audit.txt`, TEST 1 — star response to 100bp `eps_i`, % :

| star | peak | @Q | Q10 | Q40 | verdict |
|---|---|---|---|---|---|
| `ln_C_star`  | −0.0589 | 12 | −0.0572 | 0.0021 | MOVES |
| `ln_IB_star` | **−1.9729** | 3 | −1.3889 | −0.0599 | MOVES |
| `ln_IH_star` | −0.0022 | 13 | −0.0021 | −0.0000 | MOVES |
| `ln_N_star`  | 0.0000 | — | 0.0000 | 0.0000 | **INERT — contract held** |

TEST 2 — mirror, `max |Δ ln_X − dln_x|` over Q2–Q200:

| level | flow | max residual | construction |
|---|---|---|---|
| `ln_G` | `dln_g` | 2.0e-19 | `X(-1) + flow` |
| `ln_IG` | `dln_ig` | 3.0e-19 | `X(-1) + flow` |
| `ln_x_level` | `dln_x` | 2.3e-18 | `X(-1) + flow` |
| `ln_m_level` | `dln_m` | 5.3e-18 | `X(-1) + flow` |
| `ln_ib_m_level` | `dln_ib_m` | 9.6e-19 | `X(-1) + flow` |
| `ln_N` | `dln_n` | 6.3e-18 | `star + cyclical` — see §4 |
| `ln_IH` | `dln_ih` | **1.3e-05** | `star + cyclical` |
| `ln_C` | `dln_c` | **4.3e-04** | `star + cyclical` |
| `ln_IB` | `dln_ib` | **1.2e-02** | `star + cyclical` |

The line falls on the construction. Components built as a running sum of their own flow **cannot**
drift. The `star + cyclical` ones can, and three of four do.

## 3. Why, mechanically

Cumulating a first difference telescopes. Each broken star reduces to a level term:

| star | forcing (`au_pac.mod`) | cumulant | class |
|---|---|---|---|
| `ln_IB_star` | `−sigma_nm*(rKB_hat − rKB_hat(-1))` (:2790) | `−sigma_nm·rKB_hat` | **stationary** |
| `ln_C_star` | `kappa_inc*(pv_yh − pv_yh(-1))`, `kappa_inc = 1` (:2770) | `pv_yh` | **stationary** |
| `ln_IH_star` | `kappa_ih_inc*(pv_yh − pv_yh(-1))`, 0.03 (:2797) | `0.03·pv_yh` | **stationary** |

Verified numerically for IB: `ln_IB_star ≡ −sigma_nm·rKB_hat`, max residual **6.9e-18** over
Q1–Q200 (`ib_decomp.txt`). `pv_yh` is a PV of belief-VAR gap states (`b_g_gap`, `b_yhat_nm`,
`b_u_gap`, …, :2753) and is likewise stationary.

**A trend accumulator whose contents revert is carrying a cycle.** The `.mod` comment at :2789
cites exactly that reversion as evidence of harmlessness — *"lambda_hyst=0 keeps only the neutral
user-cost term so `ln_IB` reverts"*. Reversion was the test that was applied; magnitude was not.
`lambda_hyst = 0` was set to kill the hysteresis term sitting immediately beside it; the user-cost
term survived the cull because it reverts.

## 4. The control: `ln_N_star` is correct

`dln_n_star_bar = dln_pop_bar + dln_emprate + dln_lfp_star + share_n_nmk*nmk_trend
− lambda_hyst*sigma_ces*rw_gap` (:2711). Every live term is a genuine trend-growth object —
`dln_pop_bar` is an AR(1) in a *growth rate* (:3317), `dln_lfp_star` is Δ trend participation
(:2723), `dln_emprate` is the NAIRU-implied employment-rate growth (:2717), `nmk_trend` is AR(1)
(:2433). Cumulating any of them gives a permanent level shift, which is what a trend is.

Confirmed both ways: exactly inert to `eps_i` (0.0000 at every horizon), and under a +1% permanent
population shock `ln_N_star` shifts to **+1.0000%** at Q200 and Q399 (`star_audit.txt` TEST 3).

⚠ `ln_N`'s mirror residual (6.3e-18) is *not* evidence of a contract held — it is exact only
because `dln_n_star_bar` happens to be inert under this shock. Employment is not an expenditure
component and no GDP identity reads `dln_n` as its contribution, so the mirror obligation does not
apply to it. `ln_N_star` passes on the **inertness** test, which is the one that applies.

⚠ `ln_P_star` (:2614) was flagged MOVES by TEST 1 and is a **false positive**: `pibar_au` is an
endogenous inflation anchor by design (:2332, de-anchors on lagged inflation surprises), so
cumulating it is the intended object. It is a price, has no flow to mirror against, and is outside
this family. `ln_P = ln_P_star + pQ_level` (:2617) was **not examined** this pass.

## 5. What it costs — business investment

`ib_decomp.txt`. Loading on `rKB_hat` by horizon:

| | Q4 | Q8 | Q12 | Q20 |
|---|---|---|---|---|
| `ln_IB_star` | −0.5366 | −0.5366 | −0.5366 | −0.5366 |
| `ln_ib_level` | −0.147 | −0.722 | −0.851 | −0.917 |
| **`ln_IB`** | −0.683 | −1.258 | −1.388 | −1.453 |

`ln_ib_level` plateaus at 0.72–0.92 across Q8–Q20, bracketing the structural CES stock elasticity
`theta_kq = sigma_nm/(1−alpha_nm) = 0.8255` that XM-B1 installed. **The cyclical leg already
delivers the entire structural response, PAC-damped as designed.** The star adds another 0.5366
undamped at every horizon — 1.65× the structural elasticity.

At Q10: `ln_IB` −3.533 = star −1.389 + cyclical −2.144.

⚠ Do not read the Q30/Q40 ratios in `ib_decomp.txt` (−1.15, −1.64) as elasticities — they are
ratios of two series decaying at different rates. The `.mod`'s long-run algebra at :2231 was **not**
independently re-derived; a quick steady-state pass holding output fixed gave 0.64, which ignores
the capital→potential feedback and is not a refutation.

### Family conformance

`ib_decomp2.txt` — expenditure-share reconciliation at the GDP trough:

| | 100bp `eps_i` (Q9) | 100bp `eps_tp` (Q9) |
|---|---|---|
| Σ components using `ln_ib_level` | **99.8%** of trough | **98.0%** |
| Σ components using `ln_IB` | **128.4%** | **144.1%** |

Peak BI/GDP ratio: `ln_IB` **5.56**, `ln_ib_level` **3.39**. Family envelope from
`research/comparators/investment_family_check_2026-08-18/`: FR-BDF 3.1 (WP1044) / 4.3 (2019), ECB-BASE ≈4–5,
ECB-(RE)BASE 5.0, MARTIN ≈1.0.

**On the object that enters GDP, AUSPAC's business investment is inside the family envelope,
between the two FR-BDF vintages.** The out-of-family reading is produced entirely by the star leg.

Worth noting against the intuition that AUSPAC is over-rate-sensitive: ECB-BASE's user-cost
elasticity is **unit** (Cobb-Douglas), above AUSPAC's effective 0.8255
(`INVESTMENT_EQ_SCOPING_AUSPAC_VS_FRBDF_ECBBASE_2026-06-23.md:34,63`). The genuine family
divergence is the one §1.-58 A3 already identified — AUSPAC prices the *realized lagged*
user-cost gap at near-unit long-run gain (`rho_rKB_aux = 0.162`), the family prices *expected*
financing cost over the capital's life — and it is second-order next to the star leg.

## 6. It propagates into the nominal block

`nom_close.txt`. `share_E_sum_nom` (:2583) is the model's own expenditure closure check; its
comment says the sum should equal the statistical discrepancy. pp of GDP:

```
                                 Q4       Q6       Q8      Q12      Q16     peak    @Q
share_E_sum_nom (closure chk)  -0.1557  -0.0633  -0.0882  -0.2822  -0.3484  -0.3501  15
  share_ib_nom                 -0.2620  -0.2830  -0.3228  -0.3681  -0.3195  -0.3681  12
  phantom inside it            -0.2490  -0.2049  -0.1848  -0.1737  -0.1359  -0.2565   3
sd_gap (stat discrepancy)      -0.0001  -0.0001  -0.0001  -0.0001   0.0000  -0.0001   8
```

Closure is off by up to **0.35pp of GDP** while `sd_gap` — the thing it is allowed to differ by —
is ~1e-4. At Q4 the phantom is −0.249 of `share_ib_nom`'s −0.262: **95% of the reported nominal
business-investment share deviation is investment that does not happen.** `ln_IBN` inherits it
directly (−3.80 @Q10, of which −1.39 is phantom) while `ln_YEN` is built from `ln_Q` on the
production side and is clean, so nominal components and nominal GDP rest on inconsistent real
objects.

⚠ Netting the phantom out does **not** zero the closure (Q4: −0.156 → +0.093). `ln_C` and `ln_IH`
mirrors are also broken, and deflator aggregation may contribute. The remainder was not
decomposed.

## 7. Why no guard caught it

Two guards touched this chain and both answered a different question.

- **`check_structural_claims.py` (Check E)** inspected it and deliberately whitelisted it. Header,
  verbatim (`dynare/aux/check_structural_claims.py:19-22`): *"A first draft of this script tested
  mere readership and produced two false positives: `ln_IB` and `ln_IH` are read (by
  `share_ib_nom`, `ln_IBN`, then `share_E_sum_nom`) but that closure is entirely nominal reporting
  and terminates, so their 'feeds no dynamics' comments are correct."* Correct answer to *does it
  contaminate dynamics*; no answer to *is the reported quantity right*.
- **`check_nl.m`** gates `share_VA_sum_nom`, the **production**-side closure (peak 0.058 here,
  fine). The **expenditure**-side closure `share_E_sum_nom` is computed, listed in `stoch_simul`,
  and gated by nothing.

Same shape as the §1.-62 lesson and the §1.-49 / §1.-53 / §1.-55 class: a plausible name attached
to the wrong object, surviving because every test asked whether it destabilises rather than
whether it is the right quantity. Related: Check J ratchets channels loaded at *zero*; nothing
looks at a channel loaded *too heavily*.

## 8. Cross-check: how ECB-MC does it (wp3119 Appendix E)

Read directly off `references/ecb-mc.pdf` App E — the German DE block, the actual coded model
(`pdftotext -layout`). Scope: the three PAC expenditure blocks (BUSINESS, CONSUMPTION,
RESIDENTIAL) and the CLOSURE/GDP identity. Not an exhaustive read of the appendix.

**First, the honest framing: ECB-MC has no `_star` construct at all.** It works in *levels* with
`diff(log(·))` inside the equations, so there is no de-drifting step and therefore nothing to
re-trend. AUSPAC's `_star` legs are an artefact of its de-drifted (`dd`) architecture and have no
direct ECB-MC counterpart, so the family cannot tell us what belongs *inside* a star leg. It tells
us something better — what the family refuses to let the user cost do.

**(1) One object per component, used by everything.** `DE_BU_ITR` is simultaneously the LHS of the
behavioural equation, the GDP expenditure component (`diff(log(DE_YER))` reads
`log(DE_BU_ITR/DE_BU_ITR(-1))`), the nominal base (`DE_BU_ITN = DE_BU_ITR*DE_BU_ITD`), the
aggregate (`DE_ITR = DE_GO_ITR+DE_BU_ITR+DE_HH_IHR`) and the capital PIM input (`DE_SKFR`). Same
for `DE_HH_COR` and `DE_HH_IHR`. The mirror property is guaranteed because there is nothing to
mirror — which is exactly the guarantee AUSPAC's `ln_G`/`ln_IG`/`ln_x_level`/`ln_ib_m_level` have
and `ln_IB` does not.

**(2) The user cost reaches investment exactly once, through the ECM target.**

```
DE_BU_OITR  = DE_BU_Y_ITR*DE_YER*(DE_H_Q_YER/100+DE_BU_D_ITR/100)
DE_BU_Y_ITR = DE_BU_Y_MIBR/(DE_BU_U_ITR/400)          <- desired K/Y, unit-elastic in the user cost
```

and it enters the investment equation only via
`de_ecm_pac_business*(log(DE_BU_OITR(-1)) − log(DE_BU_ITR(-1)))` — **damped once, by the EC
speed.** That is precisely AUSPAC's `ln_ib_level` leg. There is no second copy anywhere.

**(3) Their trend objects are growth rates that feed only the growth-neutrality correction, and
are exogenous.** `DE_BU_OITR_T = DE_T_Q_YER_100 + DE_T_BU_Y_Q_ITR_100` appears in exactly one
place — `pac_business_pac_growth_neutrality_correction*DE_BU_OITR_T(-1)`, inside the PAC equation —
and both of its components are **pure random walks driven only by a residual add-factor**
(`DE_T_BU_Y_Q_ITR_100 = DE_T_BU_Y_Q_ITR_100(-1) + res_DE_T_BU_Y_Q_ITR_100`). Consumption is the
same shape: `pac_consumption_pac_growth_neutrality_correction*DE_H_Q_YER400(-1)`, where
`DE_H_Q_YER` adjusts at 0.05 toward **trend** GDP growth `DE_T_Q_YER = 100*Δlog(DE_T_YER)`. No
trend object is ever added to the level of a reported, GDP or nominal component.

**(4) ★ The decisive one.** ECB-MC *defines* an endogenous, user-cost-bearing trend —

```
DE_T_BU_Y_Q_ITR = 0.95*DE_T_BU_Y_Q_ITR(-1) + 0.05*log(DE_BU_Y_ITR/DE_BU_Y_ITR(-1)) + res_...
```

a 0.95-smoothed growth rate of the desired capital-output ratio, which carries the user cost. **It
is read by nothing.** The variable actually used everywhere is its `_100` twin, the pure random
walk. The family wrote down almost exactly the object AUSPAC put in its star leg — a smoothed
growth rate of user-cost-driven desired capital — and declined to wire it in.

**AUSPAC already carries ECB-MC's trend handling, in the right place.**
`kappa_c_gn*(dln_y_star(-1) − g_y)` (`:2134`) is the direct analogue of
`pac_consumption_pac_growth_neutrality_correction*DE_H_Q_YER400(-1)`: both load a **lagged trend
growth rate** into the PAC equation. `kappa_pac_ib`/`kappa_pac_ih`/`kappa_pac_n` (`:4128-4130`) do
the same job analytically for the other blocks. So the growth-neutrality obligation is discharged
*inside the PAC block*, and the `_star` leg is not carrying it.

**Verdict: the proposed fix is family-conformant; the status quo is not.** Stripping
`−sigma_nm*Δ rKB_hat` from `dln_ib_star_bar` leaves the user cost reaching business investment
exactly once, through the ECM target, damped by the EC speed — ECB-MC's arrangement precisely.
Keeping it has no precedent in any of the three PAC expenditure blocks.

⚠ Parameterisations still differ and this cross-check does not touch them: ECB-MC's target is a
*level* (`desired K/Y × GDP × (g+δ)`) with **unit** user-cost elasticity; AUSPAC's `ib_hat` is a
de-drifted gap target at `sigma_nm` plus the `theta_kq` Tobin-q leg. The *topology* — user cost →
target → ECM → investment, once — is what matches.

## 9. Proposed fix — scoped, NOT implemented

Make the star legs honour the stated contract: carry `g_*` and nothing else.

- **IB (recommended first, unambiguous):** drop the `sigma_nm` term from `dln_ib_star_bar`
  (:2790), leaving `lambda_hyst*kappa_ib_y*yhat_au` = 0. Then `ln_IB_star` is pure trend,
  `Δ ln_IB ≡ dln_ib`, and `ln_IB`'s deviation is identically `ln_ib_level` — the guarantee
  `ln_G`/`ln_IG`/`ln_x_level`/`ln_ib_m_level` get by construction.
- **IH:** same edit on `kappa_ih_inc` (:2797). Immaterial on monetary shocks (−0.9036 vs −0.9053)
  but the contract violation is identical.
- **C:** same edit on `kappa_inc` (:2770). ⚠ `kappa_inc = 1` is a deliberate permanent-income
  pass-through and may be an intended economic statement rather than a slip. 27× smaller than IB.
  **Adjudication-gated — do not bundle with IB.**

No gate, dynamic, or estimated coefficient moves: these objects genuinely feed no dynamics, which
Check E verified transitively. But it **is pin-moving** — `CURRENT_IRF_PINS.txt` reports `ln_IB`
across ~10 shocks, and so do the ECB matrix, RDP §11.1, the standard-shock battery and every
nominal share. Full §3 battery required.

**Cheap guard to add with it:** assert `Δ ln_X == dln_x` for all seven expenditure components. It
is MATLAB-free-able off the equation list, it is a correctness assertion rather than a comparator,
and it would have failed on day one for all three.

## 10. Bearing on §1.-62's inference

§1.-62 read the mismatch as *"the family check used the understated object, so BI is really ≈6.2
and above family"*. The measurement points the other way: the family check used the object that
enters GDP and closes the expenditure sum to 99.8%. Its verdict — ratio 3.8, conformant — stands,
reached on the right object. §1.-58's contradictory 6.7 is the reading that carries the phantom.

What is owed is therefore not a re-opened conformance verdict but a decision on whether
`−sigma_nm*Δ rKB_hat` belongs in `dln_ib_star_bar`.

## 11. Also corrected

§1.-58 A3 records the `eps_tp` chain as *"user-cost base 7.6% × CES −0.5366 → LR −4.1%, dynamics
overshoot to −5.31"*. Measured (`ib_decomp2.txt`): at the `ln_IB` peak Q8, `rKB_hat` = 4.046% and
4.046 × 0.5366 = **2.171 = exactly `ln_IB_star`**. The −4.1 is a star-leg number. The gap to −5.31
is not overshoot — it is the PAC leg's −3.14, the structural response A3's arithmetic omitted.

## 12. Secondary observations

- `sigma_ibm = 0`: mining investment is rate-inert (`ln_ib_m_cyc` is identically 0.0000 at every
  horizon on `eps_i`). The behavioural user-cost channel therefore reaches 79% of business
  investment (`w_ib_nm`), while the star leg applies `−sigma_nm` across 100%.
- The battery's consumption row reports `ln_C` while GDP reads `dln_c`; wedge −0.081pp / 11% at
  Q10, part of which is the rent leg that *is* in `dln_c`. Same class, not chased.

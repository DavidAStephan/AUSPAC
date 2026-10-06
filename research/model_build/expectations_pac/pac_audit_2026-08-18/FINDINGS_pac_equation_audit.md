# All six PAC blocks — specification audit

<!-- model-sha1: 93ed879f6dc8eb98b9476e8f92a18ebcf28c5cce | repo-head: e03dc517 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

Prompted by the IH defect closed at register §1.-53 (`e6655252`): the dwelling PAC expectation
anchored on the income part of its target's forcing term instead of the whole thing, and the tell
was that it took the **opposite sign** to REGIME=1's exact forward solution. This audit asks
whether the same class of error sits in any of the other five blocks.

**Read-only: `au_pac.mod` was not modified.** Artefacts: `pac_expectation_audit.m`,
`results_pac_audit_R0.txt`, `results_pac_audit_R1.txt`.

---

## 0. The six blocks, and the two different correctness criteria

| block | target | persistence | production expectation |
|---|---|---|---|
| consumption | `c_hat` | `rho_c_aux` = **0** (static) | frozen h-vector `h_pac_c_*` |
| housing inv | `ih_hat` | `rho_ih_aux` 0.699 | **analytical κ form** |
| business inv nm | `ib_hat` | `rho_ib_aux` 0.694 | **analytical κ form** |
| employment nm | `n_hat` | `rho_n_aux` 0.743 | frozen h-vector `h_pac_n_nm_*` |
| VA price nm | `piQ_hat` | `rho_pQ_aux` 0.334 | frozen h-vector `h_pac_pQ_nm_*` |
| mining inv | `ib_m_hat` | **none — static definition** | frozen h-vector `h_pac_ib_m_*` |

The IH criterion — *the anchor must equal the target's full AR forcing term* — applies **only to
the two κ-form blocks**. For the four h-vector blocks the expectation is minted by a belief
companion, so the criterion is instead *does the companion's target law match the live one*.
Both are checked below.

## 1. The κ-form blocks: both now correct  ✅

```
ib_hat = ρ·ib_hat(-1) + (1−ρ)·(ln_QN_nm_cyc − σ_nm·rKB_hat)
  pac  = κ_pac_ib·(ln_QN_nm_cyc − σ_nm·rKB_hat − ib_hat)     ← anchor == forcing term ✅

ih_hat = ρ·ih_hat(-1) + (1−ρ)·ln_Leff_cyc + a_ih_uc·uc + a_ih_hd·hd + a_ih_ph·ph − a_ih_pnew·relp
  pac  = κ_pac_ih·(ln_Leff_cyc − ih_hat) + κ_pac_ih·(…legs…)/(1−ρ)   ← fixed at §1.-53 ✅
```

`a_ih_y == (1−ρ_ih_aux)` and `(1−ρ_ib_aux)` multiplies BI's whole bracket, both exactly — so both
anchors now reproduce their target's forcing term. Both κ gains are built from their own block's
`b0` and `rho_*_aux`. **No further κ-form defect found.**

## 2. The decisive test, generalised: approximation vs REGIME=1's exact solution

R1 solves `pac_expectation = (1−b0)·β·pac_expectation(+1) + b0·Δtarget` forward, i.e. it computes
the true discounted sum. R0 substitutes the κ form or a frozen h-vector. Comparing the *same
variable* across regimes is the diagnostic that caught IH.

| block | R0 (approximation) | R1 (exact) | target R0 vs R1 |
|---|---|---|---|
| consumption | −0.0412 @Q6 | −0.0763 @Q2 | −0.329 / −0.417 |
| **housing inv** (κ) | **−0.1089 @Q5** | **−0.1342 @Q4** | −0.582 / −0.614 |
| **business inv** (κ) | **−0.0889 @Q3** | **−0.1256 @Q3** | −0.916 / −1.816 |
| **employment** | **−0.1203 @Q12** | **−0.0567 @Q5** | −0.385 / −0.340 |
| VA price | −0.0098 @Q6 | −0.0245 @Q2 | −0.071 / −0.136 |
| mining inv | ~0 | ~0 | inert |

**No block now takes the wrong sign at its peak** — the IH sign flip was the only one, and it is
fixed. But the two κ blocks track R1 far better than the three live h-vector blocks:

- **κ blocks:** same peak quarter (ib exactly Q3; ih Q5 vs Q4), ratio 0.71–0.81.
- **h-vector blocks:** peak **4–7 quarters late** in every case, and each disagrees in *sign*
  with R1 at some horizon (consumption at Q4: R0 −0.0403 vs R1 **+0.0101**; employment at Q12:
  R0 −0.1203 vs R1 **+0.0196**; VA price at Q12: R0 −0.0025 vs R1 **+0.0146**).

⚠ **Attribution caveat, and it matters.** R1 differs from R0 in more than the PAC expectations —
all PV objects go forward — so the *targets* differ too and part of each expectation gap is
inherited rather than caused by the approximation. Business investment is the clear example: its
target is 2× deeper in R1, so most of its expectation gap is inherited, not a fidelity problem.

**That caveat is what makes employment the standout.** Its target paths are nearly identical
across regimes (−0.385 vs −0.340, 13% apart) while its expectation differs by **2.1×** and peaks
**7 quarters later**. Almost nothing is inherited; the gap is the approximation itself.

## 3. Employment: a concrete object mismatch in the companion  **[OPEN — recommend a register item]**

```
live      n_hat = ρ·n_hat(-1) + a_n_y·(yhat_nm_dem / w_qn_nm) + a_n_pop·dln_pop_bar
                                + a_n_rw·(ln_rw_level/100)          [a_n_i = a_n_pi = a_n_u = 0]
satellite n_hat = ρ·n_hat(-1) + a_n_y·yhat_nm         + a_n_pop·dln_pop_bar
```

Three distinct divergences, none of which any guard currently reports:

1. **The income driver is a different object *and* a different scale.** Live divides by
   `w_qn_nm` = 0.583, so its effective loading is 0.257/0.583 = **0.441**; the satellite's is
   **0.257** — 1.72× smaller. And `yhat_nm_dem` (the demand-side accumulator) is not `yhat_nm`.
2. **`rho_pop`: satellite 0.95 vs live 0.5579.** `dln_pop_bar` is unit-loaded (`a_n_pop` = 1) in
   both, so the companion propagates population shocks with far more persistence than the live
   model does. This is one of the 43 divergences invisible to Check N (§4).
3. **`ln_rw_level` is absent** from the companion (`a_n_rw` = −0.0159 — small, and adjudicated
   MISSING-OK).

(1) and (2) are the plausible drivers of the 2.1× / 7-quarter discrepancy. Neither is measured.

## 4. A guard defect: Check N S1 was blind to 265 satellite parameters  **[FIXED]**

Check N S1's documented job is "shared parameter names must hold the same value in satellite and
`au_pac.mod`" — it is what catches the `rho_pcomgap` 0.745-vs-0.90 class. Its parser
(`check_satellite_fidelity.py:130`) is:

```python
m = re.match(r"^\s*(IDENT)\s*=\s*([-+0-9.eE]+)\s*;\s*$", line)
```

anchored `^…$`, so **a line holding more than one assignment matches nothing and every parameter
on it is skipped silently.** The satellites declare parameters in aligned multi-assignment rows,
so this is the normal case, not an edge case:

| satellite | visible to Check N | **hidden** |
|---|---|---|
| aux_consumption | 17 | **51** |
| aux_business_inv_nm | 16 | **46** |
| aux_employment_nm | 17 | **44** |
| aux_housing_inv | 15 | **42** |
| aux_pQ_nm | 23 | **39** |
| aux_business_inv_m | 18 | **37** |
| **total** | | **265** |

Re-running the comparison over the hidden set finds **43 live-vs-satellite divergences** (the
guard, once fixed, reports 40 findings across 14 distinct parameters). Triaged:

- **Verified benign — unit conventions, checked not assumed:**
  `a_c_i` sat −0.011456 vs live −1.145585 (ratio exactly 0.01 — the live value is *display space*,
  `/100` in the equation; the satellite absorbs the bridge). `beta_u_belief` sat 9.90 vs live
  0.099 (ratio exactly 100 — live is `beta_u_belief*(100*b_u_gap)` with a visible bridge and a
  "NATIVE percent-units" comment; effective loading 9.9 both sides). `a_ih_i`/`a_ih_pi` nonzero in
  the housing companion against 0 live — deliberate per §1.-50, the companion lacks `uc_h_gap` so
  it routes the user cost through the retired-in-live legs.
- **Verified benign — `_belief` name collisions.** Four parameters diverge from the *bare* live
  name but match the live `_belief` twin **exactly**: `alpha_i` 0.0441 = `alpha_i_belief`,
  `lambda_q_us` 0.8954 = `lambda_q_us_belief`, `psi_qm_wd` 0.0467 = `psi_qm_wd_belief`,
  `rho_qm` 0.6301 = `rho_qm_belief`. The satellites drop the suffix, so Check A cannot see the
  pair and Check N sees an apparent divergence. Same documented class as `beta_pc_m`/`gamma_oil`.
- **Genuinely unexplained — five, now pinned `/!\ OPEN`:** `w_qn_nm` 0.6043 vs 0.583 (a
  **weight**, which should agree; suspected stale against the 2026-08-03 rescale), `rho_pop`
  0.95 vs 0.5579 (§3), `rho_wtH` 0.5 vs 0.766, `alpha_wtH_u` 0.3 vs 0, and `a_c_y` 0.0 vs 1.0
  (§5). None had been adjudicated, because the guard never presented them. **FIXED 2026-08-18** (same commit as this document). Two changes to `numeric_assignments`:
the line regex now accepts N assignments per line instead of exactly one (still requiring the
whole line to be assignments, so model equations cannot match), and `%` line comments are
stripped — the satellites use MATLAB-style `%` on precisely the rows carrying `a_c_y`, `a_c_i`,
`a_c_pi` and `rho_c_aux`, so without that the fix would have left the most interesting
parameters hidden.

Verified by **positive control**: planting a satellite `a_n_pop` of 0.42 on a multi-assignment line in
`aux_employment_nm.mod` is now caught (`S1 VALUE DIVERGENCE 'a_n_pop'`), where the old parser
passed silently. Satellite restored afterwards.

The guard now surfaces **40 findings across 14 parameters**, all adjudicated into
`satellite_fidelity_pin.txt` (69 pinned divergences, up from 25). Nine are VERIFIED benign;
five are marked `/!\ OPEN` — pinned only to keep the ratchet failing on the next *new* case,
each carrying an owed adjudication. **An OPEN entry is not a clearance.**

## 5. Consumption: the companion carries no income aggregate  **[OPEN, unmeasured]**

Live `c_hat` is **static** (`rho_c_aux` = 0) and its income content is
`a_c_y·(QN aggregate)/norm_c_inc` + (`a_c_yh`·yh_ratio_hat + `a_c_yh·a_c_pv`·(pv_yh − yh_ratio_hat))
which with `a_c_yh = a_c_pv = 1` collapses to **pv_yh**. So live income content = QN aggregate +
pv_yh, both unit-loaded.

The satellite sets its **`a_c_y` to 0.0** (live: 1.0), so the entire income aggregation it writes out
(`(1−phi_fo)·w_qn_m·q_m_gap + w_qn_nm·yhat_nm + …`) is **multiplied by zero** — the wired-but-
weightless pattern Check J exists to catch, except Check J only scans `h_pac_*`/`pv_*` vectors in
`au_pac.mod`, not satellites. The companion's income channel is `yh_ratio_hat` alone.

`c_hat:ln_QN_cyc`, `:ln_QN_g`, `:ln_QN_m_cyc` and `:pv_yh` are all adjudicated MISSING-OK — but
under a **generic batch note** ("Satellites are deliberately SIMPLIFIED approximations …
Adjudicated 2026-08-13") that records no measurement. Dropping a *unit-loaded* income driver from
the object that computes the expectation is exactly the IH shape, and the observed sign
disagreement at Q4 (R0 −0.0403 vs R1 +0.0101) is consistent with it. **Unmeasured either way.**

## 6. Also noted

- **`ib_m_hat` has no AR term at all** — `theta_ibm_cf·(cf_ibm_gap/100) − sigma_ibm·(i_gap/100) +
  ln_Leff_cyc`, a static definition. With `sigma_ibm = 0` the rate leg is dead, and the whole
  mining expectation measures ~0 on a monetary shock in both regimes. Consistent with the
  §1.-46 `kind='dl'` ruling; nothing new.
- **`h_pac_ih_*` and `h_pac_ib_nm_*` are dead** in every regime (the κ forms are live), which is
  what keeps the pinned `aux_housing_inv:b0_ih` 0.2974-vs-0.5397 hazard latent. §1.-53 makes the
  κ form *more* load-bearing, so that latent hazard is now more consequential if h_pac_ih is ever
  revived — the pin already says "sync FIRST".
- GN identity holds exactly for all five kappa/h-vector blocks (max dev 2.22e-16).

## 7. Recommendation

Nothing here warrants changing `au_pac.mod` on this evidence. In priority order:

1. ~~Fix the Check N S1 regex~~ **DONE** — but five divergences it exposed are pinned `/!\ OPEN`
   and still need adjudicating: `w_qn_nm` (0.6043 vs 0.583 — a weight, suspected stale against the
   2026-08-03 rescale), `rho_pop`, `rho_wtH`, `alpha_wtH_u`, `a_c_y`.
2. **Measure the employment companion** against the live `n_hat` — the income object/scale and
   `rho_pop`. It is the one block where the expectation gap is demonstrably not inherited.
3. **Measure the consumption omission** (satellite `a_c_y` of 0.0 against a live 1.0) rather than
   leave it on a batch adjudication.
4. Leave the κ blocks alone — both verified correct.

# Steps 2 and 3 — the parity harness, and mining in dl form

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 5042eedc | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-20 -->

Executes **Steps 2 and 3 of `research/sessions_archive/NEXT_SESSION_dd_twin_build.md`**, following the Step 1
Design II package in `DESIGN_II_RATIFICATION.md` beside this file. Register §1.-72.
Production (`dynare/au_pac.mod`, its gates, pins, the RDP) is **untouched**; the pin file is
**read**, never regenerated.

---

## 1. Step 2 — the parity harness exists, and it misses informatively

The twin needed a monetary experiment, so it needed a policy-rate process.
`blocks/policy.{mod,m}` supplies the **realized** rate law as an AR(2) pair mirroring
production's `var_i_gap` / `var_i_gap_lag` (Fix-C), estimated by `dyn_ols`:
`L1 = 0.3611`, `L2 = 0.3015`. It is cherrypicked, so `AU_I_GAP` is endogenous in the joint
model and a 100bp innovation propagates instead of being a one-quarter blip.

**Disclosed up front: this is not a Taylor rule.** The twin has no output gap, inflation or
unemployment for a rule to respond to. Production's rule *reacts* to the downturn a tightening
causes and therefore damps it; the twin's rate path is a pure exogenous AR. That is a
missing-block difference, not a form-change difference, and it is one of the reasons the twin
under-responds below.

`parity/monetary_irf.m` compares the twin-R0 consumption response against the certified ll R0
answer. **Both sides are read, never assumed**: the shock convention (`100bp eps_i = 0.25/q`)
and the certified `ln_C` peak (`−0.7276%`) are parsed out of `dynare/pins/CURRENT_IRF_PINS.txt`
at run time.

| | value |
|---|---|
| certified ll R0 `ln_C` peak | **−0.7276 %** |
| twin-R0 `AU_HH_COR` peak | **−0.008155 % @Q6** |
| twin as a share of certified | **1.12 %** |
| WALL P1 — sign matches | **PASS** |
| WALL P2 — relative peak miss < 1e-2 | **FAIL, 0.9888** |
| WALL P3 — peak quarter exact | **UNAVAILABLE** (see below) |

This is the expected outcome and the prompt said so: the point was to stand the harness up and
measure the gap, not to pass it with one behavioural block.

### The attribution, which is the actual deliverable

The twin has **exactly one** monetary channel into consumption: the kind-ll component of the
composite PAC target. The rate gap does not enter the error-correction term at all —
`pac_target_nonstationary()` resolves to the trend alone — so the whole response runs through
`a_c_i · pe_i_gap`, the forward-expectation leg Design II exists to preserve. The effective
loading on `AU_I_GAP(-1)` in the host is `h1_igap + a_c_i·h2_igap = −2.2157e-04`.

**Missing blocks — the miss is theirs, and each closes as its block migrates:**

- the host's **direct** rate leg `b2_c·i_gap(-1)` (production `b2_c = −0.0137`). Not ported: it
  is a host regressor rather than target content, and it arrives with the host's full spec.
- the **Taylor rule** (above).
- **general equilibrium**: no income, employment, wealth, house-price or FX response exists in
  the twin, so none of production's indirect consumption channels can fire.
- the **other five PAC blocks and trade**: absent, so there is no demand feedback onto
  household income at all.
- a **belief/realized persistence wedge**: the agents' perceived rate law (the consumption
  block's `var_model`, AR(1) 0.5099) is a different spec from the realized one (AR(2) summing
  to 0.6626). Agents understate how long the gap lasts, damping the forward channel further.
  Production makes the same split deliberately; the twin's wedge is an artefact of two
  reduced-form fits and closes when the nominal block brings a rule.
- the **companion is reduced**: 2 states against production's 24. The frozen vector's dominant
  gap loading is `yh_ratio_hat` (+0.1130, 54.6% of the expectation) and the twin carries no
  income-ratio state, so the largest forward channel is simply absent.

**Form change: none identified in this leg.** The composite target reproduces the frozen ll gap
loadings bit for bit (Step 1, gate WALL 5), so the dd form is not what makes this number small
— the missing model is. This is not conformance evidence for production in either direction (R6).

### A registry gap, flagged not fixed

The pin file's regime-ordering components table carries `ln_C` **magnitudes** but no peak
quarter. §6's parity wall asks for peak-quarter exactness, so that leg is reported
**UNAVAILABLE, not passed** — an unguarded claim must show up as a visible gap rather than
silence (the Check P discipline). `repin_irf` could emit it. Not acted on: `dynare/` is out of
scope.

---

## 2. Step 3 — mining, and the finding that Design II is per-block

Production's mining investment target is

```
ib_m_hat = theta_ibm_cf*(cf_ibm_gap/100) − sigma_ibm*(i_gap/100) + ln_Leff_cyc
```

and **`sigma_ibm = 0`**, checked against the compiled model. The rate leg is dead, so mining's
target carries **no stationary gap content**. Declaring a kind-ll component there would wire a
channel multiplied by zero — precisely the **Check J** failure mode the production battery
exists to catch, and the class that has already bitten three times (`uc_h_gap`, `beta1_tp`,
`b_s_gap`).

> **Ruling for the migration plan: the belief-layer design is PER-BLOCK, not a blanket.**
> Design II where the production target genuinely carries gap content — consumption's does,
> with `a_c_i`, `a_c_pi`, `a_c_yh` and `a_c_PAYG` all nonzero. A simple target where it does
> not. Checking `sigma_*`-class loadings against the compiled model is now a precondition for
> each remaining block, not an afterthought.

So `blocks/mining.{mod,m}` ships a **simple `kind = dl` target**, and the kind is **declared**:
Dynare infers `dd` for any nonstationary target over a `var_model`
(`+pac/+update/parameters.m:145-152`), and §1.-46 already ruled that `dl` can never be inferred.

**Coefficient policy.** The commodity elasticity is **imposed** at production's effective
value: `theta_ibm_cf·(1−s_rent_m) = 1.9898 × 0.5 = 0.99490` per percent of `pcom_level`, and
since `pcom_level` is percent-class the elasticity with respect to `log(pcom)` is 100× the
`/100`-bridged coefficient. That bridge is written out in one visible place. The constant, the
two drifts and the host speeds are estimated:

| object | twin | production comparator | reading |
|---|---|---|---|
| `au_mining_tar_const` (dyn_ols) | 5.5898 | — | — |
| `au_ib_m_o_drift` / `au_pcom_drift` | 0.00996 / 0.01001 | — | ~1%/q, mutually consistent |
| `au_ecm_pac_mining` (nls) | 0.0444 | `b0_ibm` = 0.1269 | slower; a different object (EC onto a commodity-only target) |
| `au_ib_m_pac_L1` (nls) | 0.2061 | `b1_ibm` = 0.0742 | same sign, larger |
| `au_ib_m_pcom_sr` (nls) | 0.1231 | `b3_ibm` = 0.0986 | same order |

Comparators, never walls; nothing tuned toward them.

**What stays outside the target, disclosed:** `ln_Leff_cyc`, production's third driver (desired
mining capital scales with effective labour supply). The twin has no supply block. Per the F1b
note in `au_pac.mod` the error-correction term pins the drivers the companion does not carry,
so the twin's mining EC pins the commodity trend alone. This closes when the supply side
migrates.

**Two PAC blocks now coexist** through `cherrypick` + `aggregate` in one joint model — probe
1b's toy result, confirmed on the real thing. The data bridge gained mining GFCF (cvm) and log
RBA commodity prices, both read-only, and the demand identity became
`AU_YER = AU_HH_COR + AU_IB_M + AU_REST_DEM`.

---

## 3. Parity exercise 2 — permanent ToT parking: ALL WALLS PASS

These **are** walls, not comparators: they are long-run identities, so a failure is a stop.
Shock size read from the pin file (`eps_pcom = 10%`), applied as a permanent log-level shift.

| wall | claim | measured |
|---|---|---|
| T1 | the commodity shock is permanent (an I(1) level shift must not decay) | 1.665e-16 |
| T2 | mining investment **parks** | 1.037e-07 over the last 20 quarters |
| T3 | long-run elasticity = the **imposed** `theta_ibm` | 0.994900 vs 0.994900, diff **4.9e-07** |
| T4 | consumption does **not** park (negative control) | 0.000e+00 |
| T5 | GDP inherits at the observed mining share | 0.028593 vs 0.027842 |

T3 is the block's homogeneity identity: the error-correction term hands the long run to the
target, so a permanent terms-of-trade gain shows up one-for-one at the imposed elasticity.
T4 is the control that makes the rest meaningful — the twin's consumption block has no
commodity channel, so a nonzero parked consumption response would mean the blocks are coupled
in a way nothing in the code says.

The certified `10% eps_pcom: dln_ib peak +0.473% @Q2` is printed as a **comparator only**:
production's `dln_ib` is total business investment and the twin carries only the mining leg.
No gate flag is computed from it, which is the 2026-08-18 ruling's own test for which kind of
number it is.

---

## 4. Four further findings, all measured

1. **An O-target and its single driver cannot both be companion members.** They are the same
   series up to an affine map, so the two equations' residuals are perfectly collinear, the
   cross-equation covariance is singular, and `sur` dies on `chol` (`sur.m:161`). Declare one;
   estimate equation-by-equation with `dyn_ols`. Production does not hit this because its
   mining target has three drivers and its companion splits the commodity price into
   `pcom_bar` and `pcom_gap`.
2. **`dyn_ols` cannot read a single-equation model.** `get_ast` does
   `ast = tmp.abstract_syntax_tree` and `loadjson_` collapses a one-element array to a struct,
   so `getEquationsByTags` rejects it with *"the first argument must be a cell array of
   structs"*. A block that would otherwise hold exactly one estimated equation needs a second
   real one — which is why `blocks/policy.mod` uses production's own AR(2) pair rather than a
   filler.
3. **Only cherrypicked parameters reach the joint model.** A block's *perceived* companion law
   stays behind in the estimation `.mod`, so `au_i_gap_ar_L1` and `au_ib_m_o_drift` are absent
   from `M_` at simulation time. Added `dd_twin/pval_block.m`. Both times this was hit it
   killed a parity script **after** its walls had been evaluated and **before** its token was
   written — exactly what the token discipline exists to expose, and it did.
4. ⚠ **The long-horizon baseline is not a balanced growth path.** WALL T5 originally read the
   mining share of GDP at Q240 and got **0.3091** against a data share of **0.0278** — an order
   of magnitude out. It is not a units bug: each block drifts at its own estimated rate while
   `AU_REST_DEM` is held fixed, so GDP composition drifts over a 240-quarter run. The wall now
   reads the impact quarter and the drift is disclosed in the report. **Read long-horizon
   shares at the launch point, never the terminal one.** Growth consistency across blocks
   arrives with the supply side. Note that the identity wall could never have caught this:
   `AU_REST_DEM` is built as a residual, so the identity holds by construction whatever the
   composition does.

---

## 4b. Step 4 opened — non-mining business investment, and the per-block ruling in use

The §1.-72 ruling's precondition was applied before choosing a form: production's
`ib_hat = rho_ib_aux*ib_hat(-1) + (1-rho_ib_aux)*(ln_QN_nm_cyc(-1) - sigma_nm*rKB_hat(-1))`
carries **`sigma_nm = 0.5366`**, live and nonzero, so unlike mining this target *does* carry
stationary gap content and `blocks/business_inv.{mod,m}` gets a **composite** target: a kind-dd
trending accelerator scale plus a kind-ll user-cost gap at the imposed `-sigma_nm/100`.

**Substituted, disclosed, untuned:** observed GDP stands in for production's `ln_QN_nm_cyc` (the
de-drifted *potential* non-market output — a production-function object the twin has no supply
block for), so the twin's investment target inherits demand cycles production's does not; and a
real 10y gap stands in for production's real WACC. The scale driver is read at a lag, matching
production and keeping the accelerator loop recursive rather than simultaneous.

**A second parity leg.** The pin file's components table also certifies `ln_IB peak = −2.1568%`,
so the monetary exercise now compares business investment too:

| | certified ll R0 | twin R0 | sign | relative miss |
|---|---|---|---|---|
| consumption | −0.7276 % | −0.008155 % @Q6 | PASS | 0.9888 |
| business investment | −2.1568 % | −0.001575 % @Q11 | PASS | 0.9993 |

The investment leg **locates the missing channel precisely**, which is more useful than its
magnitude. None of the twin's response comes from a rate channel, because there is none:
mining's target is commodity-only (`sigma_ibm = 0`) and non-mining investment's user-cost gap is
driven by its own residual alone. **There is no term structure in the twin.** Production's 10y
rises +0.2062pp on the same shock (same pin table) and that is what moves its investment. This
closes with the financial/FX block, and it is the single most load-bearing missing channel the
harness has identified.

What the response *does* come through is worth recording as a positive result: the
investment target is built on observed GDP, GDP carries consumption through the demand identity,
and consumption falls on the shock — so the blocks are genuinely coupled and the sign propagates
(WALL P4 passes). The chain is real but second-order, inheriting consumption's already
1.12%-of-certified response scaled by the consumption share of GDP.

## 5. Gate state and what is next

`gates/pilot_gate_report.txt` — **PILOT GATE: ALL PASS**, five walls, eight replication series
now (`AU_HH_COR`, `AU_HH_OCOR_L`, `AU_YER`, `AU_IB_M`, `AU_IB_M_O`, `AU_PCOM_L`, `AU_IB_NM`,
`AU_IB_NM_O`) at worst 8.704e-13 against a 1e-6 wall. Every date is derived from the data.

**Still open, in the prompt's order:** Step 4 continues — `ih`, `n_nm`, `pQ_nm`, then trade (the
paused Phase-5 I(2) blocker gets `trend_component_model` on the `wdr` trend), financial/FX (port
the `fx_ok` sign wall from day one, and note the term-structure finding above makes this the
highest-value remaining block), fiscal. Step 5 — the belief layer, **gated on checkpoint 1**,
which is the principal's call on the Step 1 package.

**Not claimed anywhere above:** any parity pass. One exercise misses by 98.9% with the miss
fully attributed, the other passes walls that are internal identities rather than comparisons
against production. Nothing here is conformance evidence for the production model, or the
reverse (R6).

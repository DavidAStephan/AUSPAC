# PORT SPEC — `ih` (housing / dwelling investment), M2 shared-core fan-out, STAGE 1

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 70cbc41a | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-26 -->

Executes STAGE 1 of `research/model_build/dd_twin_port/WORKFLOW_dd_twin_BELIEF_CORE_FANOUT.md` for the `ih` block.
Read-only: no MATLAB was run, `dynare/` was not touched, and no twin source was edited.

**This block is not like the other four.** The port was already executed by hand, measured, and
**reverted by its own acceptance test**; the working sources are `dd_twin/CORE_proof/*.ported`
and the measurement is `dd_twin/CORE_proof/README.txt`. So §§1–7 below mostly **point at those
files as the answer**, and the work of this spec is §A (why the overshoot happened), §B (is
there a port-faithful fix), §C (why `AU_U_GAP` flipped) and §8 (what an implementer changes).

---

## §0 THE INSTRUMENT THIS SPEC IS BUILT ON — and it is validated to 5e-17

Everything quantitative below comes from a **MATLAB-free reimplementation of Dynare's own PAC
h-vector formula**, `hVectors.m` / `buildGmatrixWithAlphaAndBeta.m` / `a2alpha.m` /
`buildGmatrix.m` / `iota.m` in
`/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab/pac-tools/` (Brayton–Tinsley (A.84),
`kind ll`). It was **validated twice before being used for anything**:

| test | result |
|---|---|
| reproduce production's 20 frozen `h_pac_ih_var_*` literals (`dynare/au_pac.mod:1010-1027,1136,1142,1148`) from `dynare/aux/aux_housing_inv.mod`'s companion + parameters | **max abs err 4.66e-17** `[stated]` |
| reproduce the twin's three minted `h_pac_ih_component*` values (`dd_twin/blocks/dwelling_block_report.txt`) from `dd_twin/model/consumption_joint.mod`'s companion | **max abs err 1.6e-11** (= the printed precision of the SUR-estimated ARs) `[stated]` |
| reproduce the **reverted run's** measured effective loadings | `AU_IH_HAT` **0.329513** (README: 2.58×), `AU_Y_GAP` **0.195159** (README quotes `+0.195159` to six dp), `AU_U_GAP` **negative** (README: "flipped") — **all three exact** `[stated]` |

`kind` was not assumed: `ll` matches, `dl` and `dd` are off by 2.7e-01. `[stated]`

⚠ **Stated limit.** The reconstruction re-uses the *current* SUR estimates of `au_ih_o_ar_L1`
(0.1070250504) and `au_hd_gap_ar_L1` (0.9869850406). Both are structurally unreachable from
`AU_IH_HAT` in the twin's companion, so they cannot move any number in §A–§C; but a real re-run
re-estimates them in a two-equation SUR and they will differ in the last digits. `[inferred]`

---

## §A — IS THE 2.58× / 3.02× OVERSHOOT THE `w_qn_*` WEIGHT SPLIT? **NO. THE RECORDED HYPOTHESIS IS WRONG.**

`dd_twin/CORE_proof/README.txt` records: *"The overshoot is consistent with AU_Y_GAP standing in
for yhat_nm while yhat_nmk_gap and yhat_dw_gap are unbuilt, so the aggregate carries weight
production splits four ways — M3 content."*

### A.1 The split predicts EXACTLY 1.00× on `ih_hat`, and `ih_hat` is 49.30 % of the block's weight

`ih_hat` enters production's companion **only through its own AR(ρ)** — nothing in
`aux_housing_inv.mod`'s 20-equation companion reads `ih_hat`, and `ρ = rho_ih_aux = 0.699` is
the value the twin ports (`dwelling.m.ported` asserts `rho + a_ih_y == 1`). `[stated]`
Consequently `h(ih_hat) = w · G(ρ; b0, b1, b2, β)` in **both** models, a function of the PAC
weights alone. **The `w_qn_*` split cannot touch it.** Verified numerically: rebuild production's
h with the split collapsed exactly as the twin collapses it (full `a_ih_y` on the aggregate) but
the **satellite's** PAC weights, and `h(ih_hat)` lands at **1.00× the frozen literal**. `[stated]`

**A hypothesis that predicts 1.00 where 2.58 was measured, on the loading carrying half the
block, is refuted.** `[stated]`

### A.2 What the 2.58× actually is: production's frozen `h_pac_ih` was minted at a **stale discount**

| object | value | source |
|---|---|---|
| `b0_ih` in the compiled **live** model | **0.5397** | `dynare/au_pac.mod:3937` (via `model_facts.py`) `[stated]` |
| `b0_ih` in the **satellite that generated `h_pac_ih_*`** | **0.2974** | `dynare/aux/aux_housing_inv.mod:117` `[stated]` |
| `b1_ih` live / satellite | 0.2910 / **0.0609** | `au_pac.mod:3938` / `aux_housing_inv.mod:118` `[stated]` |
| twin `au_ecm_pac_ih` / `au_ih_pac_L1` | **0.5397 / 0.2910** — the LIVE values, ported under rule P61 | `dd_twin/blocks/dwelling_block_report.txt` `[stated]` |

Recompute production's own h vector at production's own **live** `b0_ih`/`b1_ih`, changing
nothing else:

```
h(ih_hat)  frozen 0.12757480   ->  regenerated at live b0  0.32951324     (2.58x)
```

**0.32951324 is the twin's measured `AU_IH_HAT` effective loading to eight significant
figures.** `[stated]` The twin did not overshoot. It minted **exactly** what production's own
companion mints once the discount is production's live one.

⭑⭑⭑ **This is already on the record as a known hazard, and the register predicted this exact
failure.** `dynare/aux/satellite_fidelity_pin.txt:60` (Check N, `VALUE-OK | aux_housing_inv.mod:b0_ih`):

> */!\ LATENT HAZARD, adjudicated not benign. `b0_ih` is the ONE satellite coefficient that
> enters the h-vector (it sets the discount `delta=(1-b0)*beta_pac`). The satellite is at the
> PRE-PROMOTION 0.2974 while the live model runs 0.5397. It does not bite TODAY only because
> `h_pac_ih_*` is adjudicated DEAD in every regime (2026-07-04 T3 audit) … **If `h_pac_ih` is
> ever revived, THIS MUST BE SYNCED FIRST or the vector is minted at the wrong discount.*** `[stated]`

**Check B revived it — as a comparator.** Check B scores `ih` against a vector the register has
adjudicated **dead** and **minted at the wrong discount**. That is a defect in the *measurement*,
not in the twin. `[stated]`

### A.3 What the 3.02× on `yhat_nm` actually is: an **aggregation**, and the twin is right to 2 %

Production's `var_ih` loads the **four-sector VA-weighted combination**, which by
`def_yhat_au` (`aux_housing_inv.mod:128`) **is** the aggregate gap `yhat_au`. `AU_Y_GAP` is the
twin's aggregate gap, so it legitimately carries all four sectoral loadings at once. Compare it
against what it actually stands for, at production's live discount:

```
                                twin V2      production (regen at live b0)   ratio
AU_Y_GAP  vs yhat_nm ALONE      0.199482     0.122424                        1.63   <- Check B's STATE map
AU_Y_GAP  vs 4-SECTOR SUM       0.199482     0.195455                        1.02   <- what it stands for
          (yhat_nm 0.122424 + yhat_nmk_gap 0.030183 + yhat_dw_gap 0.019682 + q_m_gap 0.023166)
```
`[stated]`

So the split *does* explain why `AU_Y_GAP` reads high **against `yhat_nm` alone** — but the
honest aggregate-vs-aggregate number is **1.02×**, not 3.02×, and 1.63 of the remaining 3.02 is
`Check B's STATE map`, not the model. Two distinct instrument artefacts (stale discount ×2.58,
one-of-four map ×1.63) multiply to the 3.02 that was read as a modelling error. `[stated]`

### A.4 The whole vector, once the comparator is production's own live discount

**TWIN (V2, §B.3) vs PRODUCTION's `h_pac_ih` REGENERATED at `b0_ih=0.5397`, `b1_ih=0.2910`:**

| twin state | production | twin EFF | production h | ratio |
|---|---|---:|---:|---:|
| `AU_IH_HAT` | `ih_hat` | 0.329513 | 0.329513 | **1.00** |
| `AU_Y_GAP` | 4-sector sum | 0.199482 | 0.195455 | **1.02** |
| `AU_I_GAP` | `i_gap` | −0.003647 | −0.003563 | **1.02** |
| `AU_PI_GAP` | `pi_au_gap` | 0.001991 | 0.001860 | **1.07** |
| `AU_U_GAP` | `u_gap` (×100 bridge) | 0.001404 | 0.001879 | **0.75** |

`[stated]` **Every mapped state inside 0.75–1.07×.** The `ih` belief port is, on the evidence,
essentially exact. What is not exact is the comparator.

---

## §B — IS THERE A PORT-FAITHFUL FIX AVAILABLE NOW?

### B.1 The proposed fix — `a_ih_y*w_qn_nm*AU_Y_GAP` — is REFUSED

It scores extremely well. Scored exactly as `check_belief_fidelity.py` scores (same `H_FLOOR`,
same `RATIO_OK`, same `STATE`/`BRIDGE` maps, same weights):

| variant | REPRODUCED | right-signed | wrong-signed |
|---|---:|---:|---:|
| pin / today | 1.13 % | 1/1 | 0 |
| **V0** `.ported` as built (`a_ih_y` full, no rate leg) | **0.00 %** | 4/5 | **1** |
| **V4** weighted `a_ih_y*0.6043`, no rate leg | 24.95 % | 4/5 | **1** |
| **V3** weighted `a_ih_y*0.6043` **+** rate/inflation pair | **26.08 %** | 5/5 | **0** |
| **V2** full `a_ih_y` **+** rate/inflation pair (§B.3) | 1.13 % | **5/5** | **0** |

`[stated]` V3 is the only variant that meets this block's stated acceptance. **I refuse it**, on
four grounds that are all prior to the score:

1. **It contradicts production's equation.** `var_ih` loads the **full** `a_ih_y` on the
   combination, and the combination **is** the aggregate gap (`def_yhat_au`,
   `aux_housing_inv.mod:128`). Multiplying by `w_qn_nm` does not "omit the unbuilt members
   without reallocating their weight" — it **discards 40 % of production's own income
   elasticity**, because the twin's `AU_Y_GAP` already contains mining, non-market and dwellings.
2. **It breaks a restriction production imposes exactly.** `a_ih_y = 1 − rho_ih_aux = 0.3010`
   is a **unit long-run gap elasticity** (`au_pac.mod:4009`, and `dwelling.m.ported`
   `assert(abs(rho + a_ih_y - 1) < 1e-12)`). Under the weighted form the long-run elasticity
   becomes 0.6043 and the assert must be deleted — a port that has to delete production's own
   restriction to land is not a port. `[stated]`
3. **It is incoherent with the shared core, which already made the opposite choice.**
   `belief_core_eqns.inc`'s `AU_PI_GAP` maps the *identical* four-sector combination onto
   `AU_Y_GAP` at the **full** `kappa_pi_belief`, and says why: *"Production's four-sector
   VA-weighted gap combo equals the aggregate gap by `def_yhat_au`, so with nmk/dw not yet built
   the mapped leg is `kappa_pi_belief*AU_Y_GAP` — exact in the aggregate, industry distribution
   lost (M3 restores it)."* `[stated]` Weighting `var_ih` and not `b_pi_au_gap` is arbitrary;
   weighting both is a much larger change nobody has ratified.
4. **§A.3 measures the aggregate mapping as CORRECT to 2 %.** The weighted form would take a
   1.02× leg and move it to 0.63×.

**The only argument for V3 is that it scores better. That is the definition of tuning to a
scoreboard, and the standing rule (register §1.-163/-164) forbids it. REFUSED.** `[stated]`

### B.2 The port-faithful defect that IS real: the `.ported` build DELETED a leg of `var_ih`

`dwelling.mod.ported` writes the target law as
`AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1) + au_ih_hat_y*AU_Y_GAP(-1) + res_b_ihhat;`
and justifies the omission in its own comment:

> *"with `a_ih_i = a_ih_pi = a_ih_u = 0` in the compiled model, so the rate/inflation/slack legs
> are DEAD BY PRODUCTION'S OWN VALUES and are not written (writing them would be decoration)."*

**That reads the LIVE model's parameter values for a BELIEF equation, and the register says it
is the wrong reading.** `dynare/aux/satellite_fidelity_pin.txt:57` (Check N, adjudicated
2026-08-14, register §1.-50(a)):

> *"DELIBERATE… Live `a_ih_i` is RETIRED to 0 (XM-H1) because the live housing target routes the
> rate through the composite `uc_h_gap`. **The companion does NOT carry `uc_h_gap`, so it
> reproduces the same channel through the legs the live model retired: `a_ih_i = -0.004966` is  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.
> the live `a_ih_uc = -0.4966` in the satellite's own units.** Divergent by construction, and
> the register records it."* — and `:58` for `a_ih_pi`: *"the signed pair of `a_ih_i`, same
> argument."* `[stated]`

So in the **belief** object the workflow names as the target law
(`dynare/aux/aux_housing_inv.mod:170-171`), those legs are **live, not dead**:
`a_ih_i = -0.004966`, `a_ih_pi = +0.003132`, `a_ih_u = 0.0` (`aux_housing_inv.mod:110`). `[stated]`  [superseded] — the SATELLITE's value, quoted DELIBERATELY because the satellite-vs-compiled divergence IS the finding (Check N's class). Production is READ-ONLY.

⭑ And **the twin already carries that exact number**: `a_ih_uc_w = a_ih_uc/100 = -0.004966`
(`dwelling_block_report.txt`, "imposed (disclosed)"), which is `a_ih_i` to six decimals — the
same object by two routes. The `.ported` build moved `AU_I_GAP` out of the target's components
into companion-membership only and **did not carry the loading across**. That is a port error,
and correcting it is a **port**, not a tune. It happens also to repair §C's sign flip; the
justification is prior to and independent of that. `[stated]`

### B.3 **V2 — THE RECOMMENDED TARGET LAW.** Port `var_ih` verbatim, whole

```
AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1)
          + au_ih_hat_y *AU_Y_GAP(-1)      // a_ih_y  on the 4-sector combo == aggregate gap
          + au_ih_hat_i *AU_I_GAP(-1)      // a_ih_i  = -0.004966  (== live a_ih_uc/100)
          + au_ih_hat_pi*AU_PI_GAP(-1)     // a_ih_pi = +0.003132  (the signed pair)
          + res_b_ihhat;                   // a_ih_u = 0 EXACTLY -> not written
```

This is `aux_housing_inv.mod:171` term-for-term, with the satellite's own values, in the twin's
namespace. It is §1.-173's own lesson — **port the equation, not a subset of its terms.**

⚠ **Disclosed, and it does NOT score better:** V2 = V1 (`a_ih_i` alone) on every headline
number; adding `a_ih_pi` moves `AU_PI_GAP` from 0.36× to 2.37× against the frozen literal (1.07×
against the correctly-discounted one, §A.4). I recommend V2 anyway, because the term is in
production's equation and its value is adjudicated deliberate. **Fidelity, not score.** `[stated]`

---

## §C — WHY DID `AU_U_GAP` FLIP SIGN? **A GENUINE CONSEQUENCE OF THE DELETED LEG. REPAIRABLE NOW.**

Not a bridge error, not an artefact of the overshoot.

**The bridges are correct and were checked.** `AU_U_GAP` is PERCENT and `AU_Y_GAP` FRACTION;
`bc_okun_map = okun_coeff*(w_okun_m+w_okun_nm+w_okun_nmk)*100 = -11.43` carries the visible ×100
(`belief_core_vals.inc`), matching the satellite's `okun_coeff = -0.1143` on fraction-class gaps.
`bc_beta_u_belief = 0.048` on a percent `AU_U_GAP` equals the satellite's `-4.80` on a fraction
`u_gap` and `au_pac.mod:2097`'s `-beta_u_belief*(100*b_u_gap)` — Check N pin `:63` adjudicates
the same pair as *"UNIT CONVENTION, not drift"*. Check B's own bridge is `u_gap ×100`. All three
agree. `[stated]`

**The mechanism.** Production's `h(u_gap) = +0.017216` is generated almost entirely by the
`a_ih_i` route: `u_gap ↑ → i_gap ↓` (contemporaneous, `-beta_u_belief`) `→ ih_hat ↑` (because
`a_ih_i < 0`). Kill that one leg and nothing else, and the residual route (`i_gap → yhat_nm` via
`-sigma_q → ih_hat` via `a_ih_y`) has the **opposite** sign. Measured on production's own
companion: `[stated]`

```
production h(u_gap), satellite as-is                     +0.017216   (frozen literal)
production h(u_gap), a_ih_i = a_ih_pi = 0 (compiled)     +0.002745   at satellite b0
production h(u_gap), a_ih_i = a_ih_pi = 0, live b0/b1    -0.000723   <-- NEGATIVE
twin .ported (V0, no rate leg)                           -0.001207   <-- the measured flip
twin V2   (rate leg restored)                            +0.001404   <-- production's sign
```

The sign of `h(u_gap)` is governed by the `a_ih_i` leg and **not** by the discount: it is
negative at either `b0` once the leg is gone, positive at either `b0` once it is back. `[stated]`
So the flip is exactly what the twin's own equation implied, and **V2 repairs it now** —
`AU_U_GAP` returns to production's sign and Check B's `ih` sign count goes **1/1 → 5/5 with zero
disagreements**. `[stated]`

⚠ The magnitude stays at 0.08× *against the frozen literal* and 0.75× against the correctly
discounted one — because `h(u_gap)` collapses 9× when the discount is corrected. That is §A.2
again, not a separate defect.

---

## §1 THE TARGET LAW, VERBATIM, WITH `file:line` AND COMPILED VALUES

`dynare/aux/aux_housing_inv.mod:170-171` `[stated]`:

```
[name = 'var_ih']
ih_hat = rho_ih_aux*ih_hat(-1)
       + a_ih_y*(w_qn_m*q_m_gap(-1) + w_qn_nm*yhat_nm(-1)
                 + w_qn_nmk*yhat_nmk_gap(-1) + w_qn_dw*yhat_dw_gap(-1))
       + a_ih_i*i_gap(-1) + a_ih_pi*pi_au_gap(-1) + a_ih_u*u_gap(-1) + eps_var_ih;
```

| parameter | **satellite** (generated the frozen h) | **compiled live** | port value | why |
|---|---:|---:|---:|---|
| `rho_ih_aux` | 0.699 | 0.699 (`au_pac.mod:4007`) | **0.699** | agree |
| `a_ih_y` | 0.3010 | 0.3010 (`:4009`) | **0.3010** | agree; `= 1 − rho` exactly |
| `a_ih_i` | **−0.004966** (`aux:110`) | 0.0 (`:4046`) | **−0.004966** | Check N pin `:57` — DELIBERATE, `= a_ih_uc/100` |
| `a_ih_pi` | **+0.003132** (`aux:110`) | 0.0 (`:4047`) | **+0.003132** | Check N pin `:58` — signed pair |
| `a_ih_u` | 0.0 | 0.0 (`:4049`) | **not written** | zero in BOTH ⇒ writing it is Check J's invented weight |
| `w_qn_m/nm/nmk/dw` | 0.118 / **0.6043** / 0.1849 / 0.0928 | 0.118 / **0.5830** / 0.1849 / 0.0928 (`:1524-27`) | **collapsed to `AU_Y_GAP`** | Check N pin `:69` — `0.6043 = w_qn_nm + w_qn_ag`, benign; and the combo **is** `yhat_au` |
| `b0_ih` / `b1_ih` / `b2_ih` (PAC weights) | **0.2974 / 0.0609 / 0** | **0.5397 / 0.2910 / 0** | twin ports the **LIVE** pair (P61) | Check N pin `:60` — LATENT HAZARD, see §A.2 |

**Dead legs, named:** `a_ih_u` (zero in satellite *and* compiled — a true dead leg).
**Blocked objects, with the milestone that owns each** (all from `belief_core_decl.inc`, which
names them itself): `yhat_nmk_gap` → **M3**; `yhat_dw_gap` → **M3**; `piQ` → **DATA** (no
non-mining VA deflator; the twin's `AU_PQ` is `au_cpi`, `build_dbase.m:57`); `pi_m` → **M4**;
`ibar` / `pibar_us` / `pi_us_gap` → **weightless by decision**, `|h| < 0.1 %` in every block.
`[stated]` **`q_m_gap` is NOT blocked** — `AU_QM_GAP` is in the core and in the companion; it is
simply not reachable from `AU_IH_HAT` once the four-sector combo is collapsed (§7 risk 3).

---

## §2 UNIT BRIDGE FOR EVERY TERM, DERIVED

| term | production units | twin units | bridge | derivation |
|---|---|---|---|---|
| `a_ih_y*(combo)` | log-dev **fraction** → `ih_hat` log level | `AU_Y_GAP` **fraction** | **none** | both fraction class; `au_pac.mod:2192`'s live form writes `ln_Leff_cyc(-1)*a_ih_y`, also a log level |
| `a_ih_i*i_gap(-1)` | `i_gap` **percent/q**; `a_ih_i = a_ih_uc/100 = −0.4966/100` | `AU_I_GAP` **percent/q** | **none — the /100 is already inside `a_ih_i`** | `au_pac.mod:2192` writes the live leg as `(i_gap(-1)/100)*a_ih_i`, i.e. the bridge is explicit there and pre-multiplied in the satellite. The twin's existing `a_ih_uc_w = −0.004966` carries it the same way (`dwelling_block_report.txt`). **Do not add a second /100** |
| `a_ih_pi*pi_au_gap(-1)` | `pi_au_gap` **percent/q**, same convention | `AU_PI_GAP` **percent/q** | **none** | signed pair of the above |
| `a_ih_u*u_gap(-1)` | — | — | — | zero, not written |
| Check B's comparison of `AU_U_GAP` | production `u_gap` **fraction** | `AU_U_GAP` **percent** | **×100** | `BRIDGE_CONST` in `check_belief_fidelity.py`; consistent with `bc_okun_map = −11.43` and `bc_beta_u_belief = 0.048` |

⚠ **`rKB_hat` is `×uc_k_ss`, never `×100` (register §1.-163).** It does not arise in this block —
`ih` carries no `rKB_hat` loading and `dwelling.mod` declares no `AU_RKB_GAP` — recorded so the
next reader can see it was checked rather than forgotten. `[stated]`

---

## §3 BELIEF-VS-LIVE SPLIT AND THE ZIMIC RENAME

**Already correct in `dwelling.mod.ported` — do not change it.** `[stated]`

- **What the mint sees (BELIEF):** `[name='AU_IH_TARGET'] AU_IH_TARGET = AU_IH_O + au_ih_hat_w*AU_IH_HAT;`
- **What the joint model runs (LIVE):**
  `[name='AU_IH_TARGET_LIVE', rename='AU_IH_TARGET_tmp->AU_IH_TARGET'] AU_IH_TARGET_tmp = AU_IH_O + a_ih_uc_w*AU_I_GAP + a_ih_hd_w*AU_HD_GAP;`
- **Why they differ BY DESIGN:** production's live `ih_hat` (`au_pac.mod:2192`) carries
  `a_ih_uc*uc_h_gap(-1) + a_ih_hd*hd_gap(-1) + a_ih_ph*ph_gap(-1) − a_ih_pnew*(…)`, which the
  companion (`aux_housing_inv.mod:171`) does not; production insulates the two at
  `au_pac.mod:2072` ("INSULATED BELIEF VAR"). `[stated]`
- **The cost of getting it wrong is measured:** P48/P49 — consumption exploded to **+3.35 %
  @Q60** and PARITY walls 1/2/3 failed when a belief target leaked into the live one
  (`consumption.mod:283`). `[stated]`
- **The core is likewise belief-only:** `belief_core_eqns.inc` says so at the top and again on
  `AU_PIBAR` (production's live `pibar_au` at `:2335` additionally loads `omega_pibar*pi_au(-1)`;
  the companion's does not).

⚠ **V2 narrows the belief/live gap in the right direction, not the wrong one.** Restoring
`a_ih_i` to the belief target makes the *belief* target carry the rate channel the *live* target
already carries via `a_ih_uc_w` — which is what production does on both sides. It is not a leak:
the two equations stay separate objects behind the rename.

---

## §4 CHERRYPICK DECISION, PER STATE

**Already correct in `dwelling.m.ported` — do not change it.** `[stated]`

```
cherrypick('dwelling', …, {'AU_DWL_PAC', 'AU_DWL_TARGET', 'AU_IH_TARGET_LIVE', 'AU_IH_HAT'}, false);
```

| state | cherrypicked? | why |
|---|---|---|
| `AU_IH_HAT` | **YES** | ⛔ its companion law is its **ONLY** law (the `AU_YH_RATIO` case). Left out, `aggregate()` resolves it exogenous-from-dbase and the channel is dead while every wall stays green |
| `AU_IH_TARGET_LIVE` | **YES** | the LIVE target, via the Zimic rename — never the belief form |
| `AU_DWL_PAC`, `AU_DWL_TARGET` | YES | unchanged |
| `AU_I_GAP`, `AU_PI_GAP`, `AU_U_GAP`, `AU_Y_GAP`, `AU_QM_GAP`, `AU_S_GAP`, `AU_S_GAP_LAG`, `AU_G_GAP`, `AU_YHAT_US`, `AU_DPCOM`, `AU_PIBAR` | **NO — never** | shared-core states. `belief_core_eqns.inc`: *"NONE of these equations may be cherrypicked: the joint model must keep its LIVE laws, and the mint must see these."* Each has a live law elsewhere (policy, prices, supply, financial, fiscal) |
| `AU_HD_GAP` | **NO** | perceived-vs-realised wedge is structural (§1.-96); realised law lives in `blocks/supply.mod` because `AU_KH` does |
| `AU_IH_O` | NO (comes via `AU_DWL_TARGET`) | unchanged |

⚠ **V2 changes nothing here.** `AU_I_GAP` and `AU_PI_GAP` gain a loading *inside* `AU_IH_HAT`
but remain non-cherrypicked core states, which is right — they are not defined only by the
companion.

---

## §5 DBASE HISTORY AND ITS VARIATION ASSERT

**`dwelling.m.ported` already does this — with ONE change required for V2 (§8).** `[stated]`

1. `dbase = belief_core_dbase(dbase, pprod);` builds the core states the dbase lacks
   (`AU_S_GAP_LAG` as a pure lag of `AU_S_GAP`; `AU_G_GAP` as a cumulated, de-meaned
   government-demand gap with the visible `g_g/100` bridge) and **asserts `std > 0` on each**,
   because *"a constant series here would be a silent wired-but-weightless channel, so it is an
   ERROR, not a warning"*. `[stated]`
2. `AU_IH_HAT` is a **constructed** companion state, so PAC's NLS needs a series
   (`pac.estimate.init → dynamic_set_auxiliary_series` fails with a bare
   `dseries::subsref: Unknown public method` otherwise). `dwelling.m.ported` runs the state's own
   law forward on observed forcing (the `AU_Q_GAP` idiom) and asserts
   `std(dbase.AU_IH_HAT.data(isfinite(...))) > 0`. `[stated]`
3. **Coefficients are `set_param_value`'d from `pprod` (the compiled model), never typed**, and
   `dwelling.m.ported` asserts `rho_ih_aux + a_ih_y == 1` to 1e-12.

---

## §6 `pe_eval_names.m` CONSEQUENCES

**`pe_eval_names.m.ported` is already correct.** `[stated]` The diff is:

```
- 'pe_ih_o', 'pe_ih_igap', 'pe_ih_hd', 'AU_IH_TARGET',
+ 'pe_ih_o', 'pe_ih_hat', 'AU_IH_TARGET',
```

- `pe_ih_hat` is the new component's auxname — a **DEFINITIONAL** series (a `pe_*` object is a
  linear identity in lagged states), so it belongs. `pe_ih_igap` / `pe_ih_hd` no longer exist and
  leaving them would evaluate a name that is gone.
- ⛔ **`AU_IH_HAT` must NOT be added.** It is an **AR state**, not a definitional series; it must
  be *observed* but must not be *evaluated*. `[stated]`
- `AU_IH_TARGET` stays: the rename keeps that name live in the joint model.
- ⚠ **`gates/pilot_gate.m` is hand-maintained and must follow the component set.**
  `pilot_gate.m.ported` already replaces dwelling's two WALL-6 rows with
  `{'component2','AU_IH_HAT','au_ih_hat_w'}`; without it WALL 6 tests a component that no longer
  exists and the pilot **dies inside `pval()`**. `[stated]`

---

## §7 NUMBERED, FALSIFIABLE PREDICTIONS — WITH A KILL CLAUSE

Recommended build = **V2** (§B.3). Scored exactly as `check_belief_fidelity.py` scores.

| # | prediction | kill if |
|---|---|---|
| **P1** | `h_pac_ih_component2_var_AU_IH_HAT_lag_1` mints **0.3295132** (±1e-5), i.e. `AU_IH_HAT` eff = **2.58×** the frozen literal and **1.00×** production regenerated at live `b0_ih` | outside ±1 % ⇒ my reconstruction of the twin's PAC weights is wrong and §A collapses |
| **P2** | `AU_U_GAP` eff is **POSITIVE**, ≈ **+0.001404** comparable (×100 bridge) | still negative ⇒ §C's mechanism is wrong; **KILL** — revert and re-open (c) |
| **P3** | Check B `ih`: right-signed **5/5**, wrong-signed **0** | wrong-signed ≥ 1 ⇒ **KILL**, ratchet fires, revert |
| **P4** | Check B `ih` REPRODUCED = **1.1274913838 %**, bit-identical to `belief_fidelity_pin.txt`'s `ih` row, so the ratchet's `rep < pc − 1e-8` does **not** fire | REPRODUCED **falls** ⇒ **KILL**, revert |
| **P5** | `AU_Y_GAP` eff ≈ **0.199482** ⇒ **3.09×** vs `yhat_nm` (`scale`), **1.02×** vs the four-sector sum | outside ±3 % of 0.199482 ⇒ the aggregate mapping is not what §A.3 measured |
| **P6** | `AU_I_GAP` eff ≈ **−0.003647**, ratio **1.25×**, verdict `ok` — it is the sole contributor to REPRODUCED | verdict ≠ `ok` ⇒ REPRODUCED falls to 0 ⇒ **KILL** |
| **P7** | STATES PRESENT rises **1.1 % → 82.4 %** (README's measured figure; V2 adds no new mapped state over V0) | below 80 % ⇒ a companion member failed to wire |
| **P8** | WALL 6 on the dwelling channel rises from **8.158e-04** toward **≈4.4** (README) | still < 1e-2 ⇒ the component is wired and weightless — Check J's class, **KILL** |
| **P9** | ⚠ **TOTALGAP GETS WORSE.** Predicted here so it cannot be spun later (workflow §5): the twin's live speeds were estimated against a weightless companion | *not* a kill — R2: TOTALGAP is recorded, not gating |

**⛔ THE KILL CLAUSE.** If **P2, P3, P4, P6 or P8** fails, **revert the block** exactly as
2026-08-26 did, restore `dd_twin/CORE_proof/` as the record, and report. `ih` is **not** a block
to land red: R3's whole purpose is that only a *new* defect turns a guard red, and — see §8.3 —
`belief_fidelity_verdicts.txt` **cannot** adjudicate a `scale`, `SIGN` or REPRODUCED-fall row.

---

## §8 WHAT CHANGES FROM THE `.ported` SOURCES

**Verdict: land the block, but NOT as-was. Two edits to `dwelling.mod.ported`, one to
`dwelling.m.ported`. `pe_eval_names.m.ported` and `pilot_gate.m.ported` are correct as they
stand.** `[stated]`

### 8.1 `dd_twin/CORE_proof/dwelling.mod.ported` → `dd_twin/blocks/dwelling.mod`

**(a) parameter block** — add two, beside `au_ih_hat_rho` / `au_ih_hat_y` / `au_ih_hat_w`:
```
au_ih_hat_i      = -0.004966;  // = aux_housing_inv.mod:110 a_ih_i; SET by dwelling.m
au_ih_hat_pi     =  0.003132;  // = aux_housing_inv.mod:110 a_ih_pi; SET by dwelling.m
```

**(b) the `[name='AU_IH_HAT']` equation** — replace
```
AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1) + au_ih_hat_y*AU_Y_GAP(-1) + res_b_ihhat;
```
with
```
AU_IH_HAT = au_ih_hat_rho*AU_IH_HAT(-1) + au_ih_hat_y*AU_Y_GAP(-1)
          + au_ih_hat_i*AU_I_GAP(-1) + au_ih_hat_pi*AU_PI_GAP(-1) + res_b_ihhat;
```

**(c) the comment above it must be rewritten.** As written it asserts *"`a_ih_i = a_ih_pi =
a_ih_u = 0` in the compiled model, so the rate/inflation/slack legs are DEAD BY PRODUCTION'S OWN
VALUES"*. That is **false for the belief object** — Check N pin `:57-58` adjudicates the
divergence DELIBERATE and identifies `a_ih_i` as the live `a_ih_uc` in the satellite's units.
Replace with the §B.2 reading, cite `aux_housing_inv.mod:110` and
`dynare/aux/satellite_fidelity_pin.txt:57-58`, and keep the true statement that **`a_ih_u = 0` in
both** and is therefore not written.

**(d) NOTHING ELSE CHANGES.** Keep: the `belief_core_*.inc` includes; the 15-member
`var_model(... structural, eqtags=[...])`; the single `component AU_IH_HAT; kind ll;`; the
`AU_IH_TARGET` / `AU_IH_TARGET_LIVE` Zimic pair; the removal of the bare `AU_I_GAP` AR(1);
`au_ih_hat_w = 1.0` as a **named** parameter so WALL 6 can read it. `[stated]`

### 8.2 `dd_twin/CORE_proof/dwelling.m.ported` → `dd_twin/blocks/dwelling.m`

**(a)** after the two existing `set_param_value` calls, add
```matlab
set_param_value('au_ih_hat_i',  <a_ih_i  read from aux_housing_inv.mod>);
set_param_value('au_ih_hat_pi', <a_ih_pi read from aux_housing_inv.mod>);
```
⚠ **These two are NOT in `model_object.json`** — that object carries the *compiled* `a_ih_i = 0`,
which is the wrong value for the belief equation. They must be read from the satellite (or, if
that is not machinable, written as literals **with a pinned assert against
`aux_housing_inv.mod:110`**, in the spirit of `bc_ok`). ⛔ **Do not** `pprod('a_ih_i')` — that
silently reinstates 0 and re-creates the exact defect this spec exists to fix. `[stated]`

**(b)** the `AU_IH_HAT` **history construction must match the new equation**, or the NLS reads a
series the equation cannot generate:
```matlab
ihh(t) = rho_ihh*ihh(t-1) + a_ihh*f_ihh(t-1) + a_i_ihh*dbase.AU_I_GAP.data(t-1) ...
                                             + a_pi_ihh*dbase.AU_PI_GAP.data(t-1);
```
guarding non-finite forcing the same way the existing loop does, and keeping the
`std(...) > 0` assert unchanged.

**(c) NOTHING ELSE CHANGES.** Keep `bc_ok`'s five-coefficient assert, the
`belief_core_dbase(dbase, pprod)` call, the `rho + a_ih_y == 1` assert, the reduced SUR
(`{'au_ih_o_drift','au_ih_o_ar_L1','au_hd_gap_ar_L1'}` over `{'AU_IH_O','AU_HD_GAP'}` — dropping
`au_i_gap_ar_L1`, since estimating a ported law is the §1.-136 violation), the report loop, and
the cherrypick list. `[stated]`

### 8.3 ⛔ THE HONEST STATEMENT ABOUT CHECK B, AND WHERE I STOP

- **V2 passes Check B's ratchet.** REPRODUCED bit-identical (1.1274913838 %), right-signed
  1 → 5, wrong-signed 0 → 0. `[stated]`
- **V2 does NOT meet this block's stated acceptance,** which requires REPRODUCED to **RISE**.
  It cannot rise by any port-faithful route, because 81 % of the scored weight is
  `ih_hat` (49.30 %) + `yhat_nm` (24.95 %) + `u_gap` (6.65 %) and all three are pinned outside
  the 2× band **by the comparator, not by the twin** (§A.2, §A.3, §C). `[stated]`
- **`belief_fidelity_verdicts.txt` cannot excuse this.** `check_belief_fidelity.py` consults
  `verdicts()` **only inside the `if ec == 0.0` INERT branch**. A `scale` verdict, a `SIGN`
  verdict and a REPRODUCED fall have **no adjudication path at all**. So the option "land as-was
  and adjudicate `ih` EXPECTED-until-M3" **is not available** — the file would have no effect and
  the guard would go red on V0 regardless. `[stated]` (V2 does not need it: it passes.)
- **I do not propose weakening Check B, and I make no change to it.** Two things it could
  legitimately be told, and **both are the principal's call, not ours**:
  1. its `ih` comparator is a vector the register has adjudicated **dead** and **minted at the
     wrong discount** (`satellite_fidelity_pin.txt:60`);
  2. its `STATE` map compares the twin's **aggregate** `AU_Y_GAP` against **one of four**
     sectoral loadings, so a correct aggregation reads as a 1.63× error.

  Either would change what a tier scores on. **I stop here and hand both up.** `[stated]`
- **Meanwhile, everything about V2 is honest:** it passes the ratchet on its own terms, fixes a
  real sign defect, restores a deleted term of production's equation, and raises STATES PRESENT
  1.1 % → 82.4 %. Its REPRODUCED stays at 1.13 % and **that number should be reported, not
  spun.**

---

## RISKS AND WHAT I COULD NOT SETTLE

1. **`[inferred]` — the two SUR-estimated ARs will move.** `au_ih_o_ar_L1` and
   `au_hd_gap_ar_L1` are re-estimated in a two-equation SUR after `au_i_gap_ar_L1` leaves. Both
   are structurally unreachable from `AU_IH_HAT`, so no §A–§C number depends on them; but P1/P5
   tolerances assume they do not enter, and if the mint disagrees, check that first.
2. **`[inferred]` — I did not run MATLAB.** Every number is from an offline reimplementation of
   Dynare's `hVectors.m`, validated to 4.7e-17 against production's frozen literals and 1.6e-11
   against the twin's own minted values, and it reproduces all three of the reverted run's
   headline numbers exactly. That is strong, but it is **not** a compile: it assumes the ported
   `var_model` list, `kind ll`, and that `pac_model(discount = au_beta_discount_ih = 0.98)`
   survives (the dwelling block currently emits `WARNING: Parameter(s) au_beta_discount_ih not
   used in the model` in every pilot log — I could not determine whether Dynare falls back to a
   default discount, and **P1 is the test that catches it**).
3. **`[stated]` — three companion members mint EXACTLY zero for this block.** `AU_QM_GAP`,
   `AU_S_GAP`, `AU_S_GAP_LAG` are unreachable from `AU_IH_HAT` in the twin's core (nothing in the
   core routes them into `AU_Y_GAP`), where production reaches `q_m_gap` **directly** through
   `w_qn_m` (4.65 % of the block's weight) and `s_gap` through `pi_m`. **Check B does not see
   this**: none of the three is in its `STATE` map, so they report as `EXTRA` rather than as
   Check J's wired-and-weightless class. I flag it rather than fix it — the faithful repair is
   `pi_m` (**M4**) and a sectoral `q_m_gap` (**M3**), and *adding* a `w_qn_m*AU_QM_GAP` term
   would double-count mining, which is already inside `AU_Y_GAP`.
4. **`[inferred]` — `a_ih_pi = +0.003132` is internally inconsistent inside production.** If it
   is truly the signed pair of `a_ih_i` on a real user cost it should be `+0.004966`;
   `aux_housing_inv.mod:110`'s own comments show `a_ih_i` was updated from `−0.003132` to
   `−0.004966` (2026-08-14) while `a_ih_pi` was left at the old T2.7 value. I port **what the
   satellite says**, not what consistency suggests, and record the observation for production.
   ⛔ Not ours to change — `dynare/` is read-only.
5. **`[assumed-absent]` — I could not find a machine-readable route to the satellite's
   parameters.** `model_facts.py` answers from `model_object.json`, which is the **compiled**
   model and therefore carries `a_ih_i = 0`. §8.2(a) is written to force the implementer to
   confront this rather than reach for `pprod`.
6. **`[stated]` — where the recipe does NOT transfer.** §A.2 is specific to `ih`: the discount
   staleness is a *housing-satellite* defect (`satellite_fidelity_pin.txt:60` says `b0_ih` is
   "the ONE satellite coefficient that enters the h-vector"). The other four blocks in the
   fan-out must **each** be checked against their own Check N pin rows before their Check B
   ratios are read as model error. §A.3, by contrast, **does** transfer: any block whose target
   law loads the four-sector VA combination (`c`, `pQ_nm`, `n_nm` via Okun) will read high
   against `yhat_nm` alone for the same reason, and `c`'s current 3.91× on `AU_Y_GAP` looks like
   the identical artefact.
7. **`[stated]` — the deepest unsettled question, handed up.** Check B compares the twin's LIVE
   port against production's FROZEN BELIEF artefact. For `ih` those two are **not the same
   model**, and the register already knew (`satellite_fidelity_pin.txt:60`). Until that is ruled
   on, `ih`'s REPRODUCED is bounded above by ~1.13 % no matter how faithful the port is, and any
   number that beats it will have been bought by tuning.

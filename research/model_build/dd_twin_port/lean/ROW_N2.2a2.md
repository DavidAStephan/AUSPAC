# ROW N2.2a2 — THE WAGE BLOCK'S FIFTH CANDIDATE, MEASURED. Measure only; N2.2b UNBLOCKED.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ THAT STAMP IS PRODUCTION'S (dynare/au_pac.mod, REGIME=0). THIS DOCUMENT'S CLAIMS ARE AGAINST THE
     dd-form TWIN: dd_twin/model/consumption_joint.mod 8a0a94e621fc. Both recorded so neither is mistaken. -->

<!-- Closes N2.2a's OWN stated gap (§1.-474): "NONE of the four fixes the REAL WAGE ... N2.2b needs a FIFTH
     candidate on the WAGE BLOCK", under N2.2a's kill clause "a candidate proposed without the measurement".
     ⛔ MEASURE ONLY — no model change, no battery, no probe run. Everything here is read from L106A's
     report plus the four regime .mod files. Measurement: ROW_N2_2a2/n22a2_wage_block_measure.py -->

## 1. The question

N2.2a ruled all four of its channel switches out for the real wage: the three that improve its decay *ratio* all
make its Q200 **level worse**, and Okun is stabilising. It stopped there because naming a fifth candidate without a
measurement is its own kill clause. This row supplies the measurement.

## 2. ⭐ WHERE the real wage fails — and it is not where N2.3's object failed

| regime | `real_wage` LR3 FAIL |
|---|---|
| R0 | **0 / 8** |
| HY | **0 / 8** |
| MCE | **7 / 8** |

In R0 and HY every arm lands at 0.0000–0.0026 — at most **0.26× the floor**. In MCE seven of eight fail, up to
**0.1597 (16× the floor)**. ⚠ **This is a genuinely different pattern from N2.3's `AU_W_G_GAP`** (R0 2 · HY 3 ·
MCE 6), so the two objects do **not** share a cause and must not be collapsed into "the slow forward mode".

## 3. ⭐⭐ NO WAGE COEFFICIENT CAN BE THE FIX — both sides of the gearing are locked

At the wage equation's fixed point (every `diff(·)` deviation → 0):

```
rw* · au_ecm_pac_w = − au_w_kappa · pv* / 100      ⇒   rw* = −52.70 · pv*
```

The real wage gap parks at **52.7×** whatever the wage-slack PV parks at. **Both coefficients are locked:**

| coefficient | value | why it cannot move |
|---|---|---|
| `au_ecm_pac_w` | 0.055 | == production `lambda_rw_lvl` — a **CLAUDE.md CLOSED ITEM**, "do not re-litigate" |
| `au_w_kappa` | 289.8781 | == production `kappa_w`, a **pinned normalisation constant** guarded by Tier-3 **Leg D** (`kappa_w × lambda_companion = 34.32`, 1 % band) |

⇒ **The fifth candidate is not a wage coefficient.** ⚠ And this also retires the obvious "strengthen the wage ECM"
proposal before anyone spends a battery on it.

## 4. ⭐⭐⭐ THE ONE REGIME-VARYING, UNLOCKED OBJECT IN THE CHAIN

The `AU_W` equation is **byte-identical across `consumption_joint{,_hyb,_mce}.mod`** (md5 of the equation line,
verified). The only input that differs by regime is `AU_PV_U`:

- **R0 / HY** — a **frozen 14-term backward PV literal** over lagged states. No anchor.
- **MCE** — a forward recursion referenced to a drive-off no-shock path, which introduces a second object that
  **exists in the MCE file alone**:

```
AU_PV_U        = 0.02·(au_pvu_live·(AU_U_GAP − X_AU_UREF)/100 − AU_PV_ANCHOR_U) + 0.98·AU_PV_U(+1)
AU_PV_ANCHOR_U = 0.995·AU_PV_ANCHOR_U(−1) + 0.005·au_pvu_live·(AU_U_GAP − X_AU_UREF)/100
```

`AU_PV_ANCHOR_U` is an **AR(0.995) — half-life 138.3 q**, and its whole job is to extract the parked component of
the referenced slack so that `AU_PV_U` returns to zero.

| ρ | half-life | extracted by Q200 |
|---|---|---|
| **0.995 (live)** | **138.3 q** | **63.3 %** |
| 0.99 | 69.0 q | 86.6 % |
| 0.985 | 45.9 q | 95.1 % |
| 0.95 | 13.5 q | 100.0 % |

⇒ **THE FIFTH CANDIDATE IS `AU_PV_ANCHOR_U`'s ρ = 0.995** — the only MCE-only, unlocked object standing between a
byte-identical wage equation and a ×52.7 amplifier, in a failure that is MCE-only.

## 5. ⚖⚖ THE CANDIDATE'S OWN RATIONALE IS A FIXED-POINT ARGUMENT, AND R70 REPLACED THE FIXED POINT

Production states the calibration at `dynare/au_pac.mod:1938`:

> `rho_pv_anchor = 0.995;` — **CALIBRATED (disclosed): slow enough to leave ≤40q cyclical pricing intact, fast
> enough that parked components are fully extracted *at any fixed point*.**

**Clause (b) is a t→∞ argument.** R70 (§1.-468) makes **Q200 the only scoreable horizon**, where clause (b) is
**63.3 % true, not true**. ⚠ And the two clauses now nearly **collide**: ≥95 % extraction by Q200 requires a
half-life ≤ **46 q**, against clause (a)'s "≫ 40 q".

⭐ **That collision is this row's sharpest product.** The calibration was coherent when the horizon was the fixed
point. Under R70 it is over-determined, and **which clause yields is a modelling decision, not a measurement.**

## 6. ⚠⚠ THIS CANDIDATE IS NOT NEW — IT IS A STANDING REFERRAL TO THE PRINCIPAL, TWICE RETURNED

**It must not be presented as a discovery.** Row 10.2r's own decision table (`research/model_build/dd_twin_port/lean/ROW_10.2r.md`) lists it
as candidate **(c) adaptive/fast anchor (ρ 0.90)**: *"cleared the spread wall at §1.-339, but it is a 15× half-life
divergence on a coefficient, **returned to the principal**"* — **not taken, on the ground that it moves a production
coefficient.** §1.-339 measured the sweep **{0.995, 0.95, 0.90} = 138.3 / 13.5 / 6.6 q**, pre-stated in the probe
header, and found the effect **monotone in persistence**.

⛔ **§1.-339's binding instruction, which this row adopts verbatim:** *"No value between 0.95 and 0.90 was searched,
**deliberately** — hunting the largest ρ that clears the wall would be **tuning toward it**, which clause 4 forbids;
if (iii) is taken, **the value must be chosen on modelling grounds, not on this sweep's bracket.**"*

⇒ **This row proposes NO value.** It supplies the horizon arithmetic (§4) a modelling choice needs, and returns the
decision.

## 7. ⚠ WHAT IS *NOT* ESTABLISHED — the cross-arm test is suggestive only

Across the 8 MCE arms, `real_wage@Q200` against `AU_U_GAP@Q200`:

| sample | fit | R² |
|---|---|---|
| all 8 arms | `+0.00572 − 5.35·U_GAP` | **0.2440** |
| excl. `eps_pibar_au` | `+0.00508 + 20.23·U_GAP` | **0.8698** |

`eps_pibar_au` is the only LR3 arm that shocks the inflation anchor, which reaches the wage equation through a
**separate** term (`au_w_anchor·AU_PIBAR/100`) and shifts `AU_PQ` permanently (+1.96 %) — a second channel the
other seven lack. ⚠⚠ **That mechanism is real, but the exclusion was prompted by the residual, not registered in
advance. R² = 0.87 is suggestive corroboration, NOT a confirmed attribution** — and on all 8 arms the fit is
**R² = 0.24**, which on its own would support nothing.

⇒ **The structural case does not rest on the regression** and is stated without it: the failure is MCE-only, the
wage equation is byte-identical across regimes, both gearing coefficients are locked, and the anchor is the single
MCE-only unlocked object in the chain. ⚠ **The quantitative link from the anchor's 36.7 % un-extracted residual to
the measured Q200 levels is `[unverified]`** — closing it needs the anchor's own path, which the LR report does not
carry (it prints three points, not a path).

## 8. What N2.2b must pre-register if the candidate is taken

- **Acceptance in LEVELS** (§1.-474): `real_wage` Q200 inside 0.010 on ≥ 6 of 8 MCE arms. A decay-ratio improvement
  alone does not count — on a parked object a ratio measures approach-to-park.
- **The value chosen on modelling grounds, with the clause it yields on named** (§6), never from a wall-clearing
  bracket.
- **The reach:** every arm moves `AU_U_GAP`, so all 14 LR arms are in scope with a predicted sign each.
- **The R0/HY control:** the anchor exists in MCE only, so **R0 and HY must be byte-identical**. Any movement there
  is a build defect, not a result — the cleanest control available to this row.
- ⚠ **`consumption_joint_mce.mod` is GENERATED by `build_joint_mce.m`** — the change goes in the builder, never the
  `.mod`.
- ⚠ **Cyclical cost must be measured, not assumed away:** clause (a) exists because a faster anchor contaminates
  ≤40 q pricing. D2/D3 class cells are the test, and they are full-battery objects.

## 9. An alternative that is NOT proposed, because it is unmeasured

A third route exists in principle — re-specify the **reference** so the parked component of
`(AU_U_GAP − X_AU_UREF)` is zero by construction, leaving nothing for the anchor to extract and moving no
coefficient. ⛔ **It is named here only so it is not lost, and explicitly NOT proposed**: N2.2a's kill clause forbids
proposing an unmeasured candidate, and this one has not been measured. ⚠ Note also that §1.-334's ARM Z found the
anchor's *initial condition* was not the cause of the `pf_termpe` refusal — a different symptom, but a reason not to
assume reference/initialisation changes are free.

# ROW N2.2b — SHORTEN THE MCE WAGE-SLACK ANCHOR. PRE-REGISTRATION (written before any build).
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-19
     ⚠ PRODUCTION's stamp. Claims here are against the dd-form twin: dd_twin/model/consumption_joint.mod 8a0a94e621fc. -->

<!-- workflow §3 Phase N2 row N2.2b. Candidate named with a measurement by N2.2a2 (§1.-476).
     ⚖ PRINCIPAL RULING, 2026-09-19: "Take it, value on R70 grounds" — the candidate, twice returned
     (§1.-334 R21, §1.-339), is TAKEN, and its value is to be chosen from R70's horizon arithmetic and
     NOT from §1.-339's wall-clearing bracket {0.995, 0.95, 0.90}. Recorded before the value was fixed. -->

## 1. The object

`AU_PV_ANCHOR_U`'s smoothing ρ, in the **MCE build only**. Today it is production's `rho_pv_anchor = 0.995`
(half-life 138.3 q), read from `dynare/au_pac.mod` at build time by `build_joint_mce.m:295-298`.

## 2. ⭐ THE VALUE, CHOSEN ON MODELLING GROUNDS — the rule stated BEFORE the number

Production's disclosed calibration (`au_pac.mod:1938`) has two clauses:

> **(a)** slow enough to leave ≤40q cyclical pricing intact · **(b)** fast enough that parked components are fully
> extracted **at any fixed point**

R70 replaces the fixed point with **Q200** as the only scoreable horizon, so **(b) must now bind at Q200**, where
0.995 is **63.3 % extracted**. The rule this row adopts:

> **ρ is the SLOWEST value that extracts ≥ 90 % of a parked component within R70's scoring horizon.**

⭐ **"Slowest" is doing deliberate work**: it concedes the *minimum* clause (a) must give up, and it is the exact
opposite of hunting the fastest value that clears a wall. ρ ≤ 0.10^(1/200) = 0.988553 ⇒ **ρ_w = 0.9885**.

| | half-life | extracted @Q200 | vs the 40 q cycle |
|---|---|---|---|
| 0.995 (production) | 138.3 q | 63.3 % | 3.46× |
| **0.9885 (this row)** | **59.9 q** | **90.1 %** | **1.50×** |

⚠ **Clause (a) is weakened and this row says so**: 1.50× the cycle is not "≫". That is the cost of the ruling, it is
disclosed here rather than discovered later, and P5 measures it.

## 3. ⛔ THE BINDING SELF-DENIAL — one value, one build

**If P1 fails at ρ_w = 0.9885, this row REVERTS. It does not try a faster ρ.** Searching downward until the wall
clears is precisely what §1.-339 forbade ("hunting the largest ρ that clears the wall would be tuning toward it").
A second value would need a *new modelling ground*, not a failed measurement. Workflow stop rule: one build, one
adjudicated fix, then revert from the snapshot.

## 4. The change — surgical, and NOT what a naive read would do

⚠⚠ `rho_pv_anchor` drives **TWO** anchors in `build_joint_mce.m`: `AU_PV_ANCHOR_UIP` (ROW 9.2, `:267-268`) and
`AU_PV_ANCHOR_U` (ROW 10.2, `:305-306`). **Changing it globally would move the FX/UIP anchor too** — and the FX
pins are kill-clause objects. This row therefore introduces a **wage-specific** `rho_pv_anchor_w` used at `:305-306`
only; `AU_PV_ANCHOR_UIP` keeps production's 0.995, untouched.

⚠ `dynare/au_pac.mod` is **READ-ONLY** — production's value is not edited. ⚠ `consumption_joint_mce.mod` is
**GENERATED**; the change goes in `build_joint_mce.m`.

## 5. Reach — every LR arm moves `AU_U_GAP`, so every arm is in scope

All 14 LR arms and 10 class arms are reached. Registered sign, uniform: a faster anchor extracts the parked slack
sooner ⇒ `AU_PV_U` returns sooner ⇒ **`real_wage`@Q200 moves TOWARD zero on every MCE arm.** Any MCE arm whose
`real_wage`@Q200 moves *away* from zero falsifies the mechanism N2.2a2 identified.

## 6. Predictions

- **P1 — PRIMARY, IN LEVELS (§1.-474).** `real_wage` Q200 inside 0.010 on **≥ 6 of 8 MCE arms** (today **1 of 8**).
  ⚠ Stated in levels because a decay-ratio improvement can mean "parked sooner at a wrong level".
- **P2 — THE CONTROL, and the cleanest this row has.** The anchor is **MCE-only**, so **R0 and HY must come back
  BYTE-IDENTICAL**. Any movement in R0/HY is a **build defect, not a result**, and stops the row.
- **P3 — FX.** `AU_PV_ANCHOR_UIP` is untouched, so `fx_phase_pin` and `fx_q1_pos_pin` must **not move**, and D2's FX
  cells must stay in the bands row 8.4 landed.
- **P4 — the outlier improves least.** `eps_pibar_au` carries a second wage channel (`au_w_anchor·AU_PIBAR/100`
  plus a permanent `AU_PQ` shift), so it should be the last MCE arm to come inside — and it may not.
- **P5 — the cyclical cost is MEASURED, not assumed.** Clause (a) is weakened 3.46× → 1.50×, so D2/D3 class cells
  may move. Prediction: they move but stay inside their bands. ⚠ A cell leaving its band on the wrong side is a
  kill (D3), not a disclosure.

## 7. Kill clauses

Workflow N2.2b's own — **D3; any harness wall; a change that only passes by widening a floor** — plus the common
set: a **NEW D0 failure**, a lost class sign (D3 clause 3′), a shrinking wall-row set, R70's settlement clause on
any row the change reaches, and **P2's byte-identity control**.

## 8. What this row cannot show

- ⚠ It cannot confirm N2.2a2's quantitative link (`[unverified]` there): if P1 passes, that is consistent with the
  anchor being the carrier but does not prove the 36.7 % residual was the whole of it.
- ⚠ It does **not** touch `AU_W_G_GAP` (§1.-475) — a different failure distribution, a different cause. If the debt
  rows move, that is information about N2.3's P2, not a result of this row's claim.
- It measures MCE. R0/HY are controls here, not subjects.

---

# BUILD RECORD — 2026-09-19 (written before the battery's numbers were known)

`research/model_build/programmes/dd_form_production_2026-09-16/apply_N2_2b.py --root .` · snapshot `research/model_build/dd_twin_port/lean/snap_N2.2b/`
(`build_joint_mce.m` 8ffdd292cb7e, `consumption_joint_mce.mod` 5be5cc7943708c).

- **Both anchors asserted exactly once**; dry-run clean; `--root` supported so a clone smoke cannot write the
  real tree (memory `feedback_apply_script_clone_path`).
- **Apply → revert round-trip is BYTE-IDENTICAL** on a scratch clone. ⚠ The first draft was **not**: it appended a
  local helper function, which changed the file's trailing bytes *and* risked breaking a `function` file. Caught by
  the round-trip check, not by inspection — the env read is now inlined and no helper is added.
- **Rebuilt and verified against the GENERATED artefact**, which is the only thing that matters here:

```
2654c2654
< AU_PV_ANCHOR_U =  0.995 *AU_PV_ANCHOR_U(-1)+(1-0.995 )*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;
> AU_PV_ANCHOR_U =  0.9885*AU_PV_ANCHOR_U(-1)+(1-0.9885)*au_pvu_live*(AU_U_GAP-X_AU_UREF)/100;
```

**A ONE-LINE diff in `consumption_joint_mce.mod`**, and `AU_PV_ANCHOR_UIP` still reads production's **0.995** —
the FX anchor is untouched, as §4 requires.
- `consumption_joint.mod` unchanged (`8a0a94e621fc`); `consumption_joint_hyb.mod` not rebuilt. ⇒ **P2's
  precondition holds structurally**, before any solve: the only files modified are `build_joint_mce.m` and the
  generated MCE `.mod`.
- ⚠ `pf_setup_cache`'s key hashes `consumption_joint_mce.mod`'s bytes (`pf_exhibit_setup.m:150-152`), so this
  change is a **guaranteed cache MISS** and the MCE setup recomputes. Expected and correct; it costs a cold run.
- `dynare/` untouched — production's `rho_pv_anchor = 0.995` is **not** edited.

---

# ADJUDICATION — 2026-09-19. ⛔ **REVERTED.** Mini battery `MINI_N22b` (249 s, 5 arms × 3 regimes, T = 200).

Arms: the default one-per-wall set **plus `eps_c`**, N2.2a's own subject. All three regimes solved
(R0 19 s · MCE 194 s · HY 240 s; MCE reference relres 1.633e-15, HY 9.022e-16). Comparison is against
`L106A`'s archived 14-arm report over the **537 rows both contain**.

## P2 — THE CONTROL PASSES PERFECTLY, and it is the one unambiguous success

| regime | shared rows | changed |
|---|---|---|
| **R0** | 179 | **0** |
| **HY** | 179 | **0** |

**Byte-identical, both regimes, every row.** The anchor is MCE-only and the build touched nothing else. ⭐ This is
what makes the MCE differences below *attributable*: they cannot be numerical drift, a cache artefact or a build
slip, because the same pipeline reproduced R0 and HY exactly.

## ⛔ P1 — FAILED, AND THE REGISTERED FALSIFICATION CLAUSE FIRED

MCE `real_wage` at Q200 on the two LR3 arms in the set (floor 0.010):

| arm | L106A | N2.2b | change | |
|---|---|---|---|---|
| **`eps_c`** | −0.078649 | **−0.098832** | **−0.020183** | ⛔ **AWAY from zero, 26 % worse** |
| `eps_s` | +0.046472 | +0.040911 | +0.005561 | toward zero, still **4.1× outside** |

**0 of 2 inside the floor**; P1 required ≥ 6 of 8. And §5 registered the kill in advance:

> *"Any MCE arm whose `real_wage`@Q200 moves **away** from zero falsifies the mechanism N2.2a2 identified."*

`eps_c` did exactly that. ⇒ **Per §3's binding self-denial the row REVERTS and does NOT try a faster ρ.**

## The change is ADVERSE in MCE, not merely insufficient

Of 179 shared MCE rows, **170 moved**; of those, **121 moved AWAY from zero and 49 toward it**. A faster anchor is
a **live and powerful** channel — it is simply not a *corrective* one.

## ⭐⭐ THE SCIENTIFIC RESULT: ELIMINATING ALTERNATIVES IDENTIFIES A SUSPECT, NOT A CAUSE

N2.2a2's structural argument was sound about **location** — the failure is MCE-only, the `AU_W` equation is
byte-identical across regimes, both sides of the ×52.7 gearing are locked, and the anchor is the one MCE-only
unlocked object. All of that still holds. **But "the only thing you are allowed to change" is not "the thing that
causes it", and direct intervention refutes the causal step.**

⭐ N2.2a2 §7 flagged precisely this as `[unverified]` — *"the quantitative link from the anchor's 36.7 %
un-extracted residual to the measured Q200 levels"*. **It is now resolved NEGATIVE.** The discipline of not
claiming it is what makes this a clean result instead of a retraction.

**Why a faster anchor can make things worse.** At true convergence the anchor tracks the parked slack, so
`(slack − anchor) → 0` and `AU_PV_U → 0` **for any ρ**. ρ sets only *how fast*. But the wage feeds the whole model,
so a faster anchor changes the **equilibrium path** of `AU_U_GAP` itself — and on `eps_c` the new path carries a
larger parked slack. The effect is general-equilibrium and **non-monotone**, not a mechanical lag being removed.
⇒ **The parked real wage is not an anchor-lag artefact.**

## Predictions vs measured

| # | prediction | outcome |
|---|---|---|
| P1 | `real_wage` inside 0.010 on ≥ 6 of 8 MCE arms | ⛔ **FAILED** — 0 of 2 tested; `eps_c` moved away |
| P2 | R0/HY byte-identical | ✅ **MET EXACTLY** — 0 of 179 changed in each |
| P3 | FX pins do not move | `[unverified]` — full-battery objects; the mini runs no D2/D5 leg |
| P4 | `eps_pibar_au` improves least | **UNTESTED** — it is not in the mini set. ⚠ The LR4 arm `eps_pibar_perm` is a *different* arm and its large `real_wage` gain (−7.99 → −5.88, still 118× its floor) does **not** test P4 |
| P5 | D2/D3 cells stay in band | `[unverified]` — full-battery objects |

## Revert, verified

`apply_N2_2b.py --revert` then rebuild. `build_joint_mce.m` **8ffdd292cb7e** and `consumption_joint_mce.mod`
**5be5cc7943708c** — **both byte-identical to `snap_N2.2b/`**; `dd_twin/model/` clean. The live LR report was
restored to `L106A`'s (the mini had overwritten it); `check_lr_neutrality.py` reads **D0 OPEN — 383 standing, no
new failure**, i.e. exactly the pre-row state. `lr_pin.txt` never touched. `dynare/` untouched.

## What N2.2b needs next — and the honest position is that the options are now narrow

1. ⛔ **Not a faster ρ.** Measured adverse; a second value would be tuning (§1.-339).
2. **The reference re-specification** N2.2a2 §9 named but did not propose is now the *only* structural candidate
   left inside the wage block — and this row's finding cuts **both ways**: it shows the anchor's *speed* is not the
   carrier, which is consistent with the *reference* being what is wrong, but it equally shows that GE feedback can
   swamp a local fix. ⚠ It remains **unmeasured**, so it stays unproposed.
3. ⚖ **The disclosure route is now live and should be put to the principal**: both sides of the ×52.7 gearing are
   locked, the one unlocked object is measured adverse, and no further wage-block candidate has been measured.
   **If nothing remains, the 7 MCE `real_wage` rows are a disclosed OUTSIDE with a fully documented mechanism** —
   which is a legitimate Phase N2 exit, not a failure to fix.

# PRE-REGISTRATION — T13: THE GOVERNMENT-DEFLATOR CASCADE

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-01 -->
<!-- twin at writing: endo 324 (aux 65) | exo 112 | param 680 | mod_sha1 3db420df5733,
     COVERAGE 128/377. Written BEFORE any edit. §A delegation as quoted in TRANCHE 1's §0. -->

## §0 A DEFERRAL OF MY OWN, REVISED — STATED FIRST BECAUSE IT IS A REVERSAL

`FINDINGS_T9_BLOCKER_STRUCTURE.md` §5 and register §1.-240 said this cascade was **scoped
and not executed**, on the ground that a LIVE three-block chain on a PARTIAL host "is worth
one night's delay". **That deferral was mine, not the principal's, and I am revising it with
capacity remaining**, for three reasons stated plainly:

1. **There is no night's delay to be had** — I am the one working the night, and the
   principal's instruction was *"keep going until you run out of context or hit a §B stop
   condition."* Holding licensed work back while 90 % of the budget remains is not that.
2. **No fence covers it.** §A's fences are `dynare/` read-only, `theta_dem`, the DEFECT
   ratchet, K6's registry, the sealed record, the ULC/W3e packets, closed items, and never
   tuning into a band. This row touches none of them, and §A licenses implementing the
   agent's own recommendations.
3. **What the deferral actually bought was the scoping**, and the scoping is now this
   prereg. Delaying past that buys nothing further.

⛔ **What does NOT change:** the disclosure. `pi_w_nmk` and `pi_g` are **LIVE** in production
and sit on a wage host adjudicated **PARTIAL**; the morning packet says so, this prereg says
so, and the block report will say so. The revision is about the timing, not the caveat.

## §1 THE CASCADE — FOUR EQUATIONS, ONE BLOCK

```
pi_w_nmk (:2452)  ->  pi_g (:3107)  ->  p_Qg_level (:2117)  ->  ln_GN (:2921)
```

| production | twin | form |
|---|---|---|
| `pi_w_nmk` | `AU_PI_W_NMK` | `au_rho_wnmk*AU_PI_W_NMK(-1) + (1−au_rho_wnmk)*100*diff(log(AU_W)) + res_AU_PI_W_NMK` |
| `pi_g` | `AU_PI_G` | `au_rho_pg*AU_PI_G(-1) + au_alpha_pg*(AU_PI_W_NMK − au_prod_pub) + (1−au_rho_pg−au_alpha_pg)*AU_PIBAR + res_AU_PI_G` |
| `p_Qg_level` | `AU_P_QG_L` | `AU_P_QG_L(-1) + (AU_PI_G − AU_PIBAR) + au_piss_au` |
| `ln_GN` | `AU_GN_L` | `log(AU_G) + AU_P_QG_L/100` |

**Home: `prices.mod`, all four.** It already carries `AU_W` (varexo), `AU_PIBAR` (from the
shared belief core include) and `au_piss_au`; it needs **one** new varexo, `AU_G`, a
`build_dbase.m:328` series and therefore cold-safe. ⚠ `AU_PIBAR` here is the **belief** form
and is not cherrypicked, so the joint model takes the LIVE law from the policy block — the
identical standing `AU_P_IB_L` / `AU_P_M_L` / `AU_P_STAR_L` already have, and they are
adjudicated PORT on it.

**New parameters, all READ from production via `pprod` and asserted to 1e-12, never typed:**
`au_rho_wnmk` = 0.1957, `au_alpha_pg` = 0.54, `au_rho_pg` = **0**, `au_prod_pub` = **0**.
⛔ The two zeros are **written OUT, not folded away** (trap 11, and the same reason the tilts
keep their zero-weighted `au_theta_dem` leg): the equation then keeps production's shape and
a later move of either constant is visible instead of silent.
**New residuals:** `res_AU_PI_W_NMK`, `res_AU_PI_G`.

## §2 UNITS — TWO BRIDGES IN OPPOSITE DIRECTIONS IN ONE CHAIN [stated]

This is the tranche's one real hazard and it is named in advance.

- Production's `pi_w`, `pi_w_nmk`, `pi_g`, `pibar_au`, `pi_ss_au` and `p_Qg_level` are all
  **PERCENT** (%/q). Rows 2 and 3 are therefore all-percent with **no bridge anywhere**.
- ⛔ **The twin has NO variable holding production's `pi_w`.** `AU_W` is the wage **LEVEL**
  and `wages.mod:49` says so in its own words — *"this LHS is `diff(log(AU_W))`, i.e.
  `pi_w/100`"*. Row 1 therefore needs a visible **×100**. ⭐ **This is not a new pattern:**
  `prices.mod:506` already writes `100*(diff(log(AU_W)) − diff(AU_PROD_TR)) − AU_PIBAR`, so
  the bridge has an in-file precedent and the tranche follows it rather than inventing one.
- Row 4 needs the usual **/100** the other way, percent deflator into a log level.

## §3 PREDICTIONS

- **P1 — INERT.** Nothing in the twin reads any of the four (`PORTED UNWIRED`), so
  `diff_legs` shows **0 moves, 0 flips, 0 verdict transitions** on 136 legs; triple
  **0.0005 / 0.0072 / 0.0066** three walls PASS; PILOT GATE ALL PASS; TIER 1 PASS;
  TOTALGAP 99; INSIDE 12. *Band: exact.* ⚠ **This is the prediction most at risk in the
  tranche**, because unlike T9's earlier rows this chain adds **exogenous shocks** to the
  model, and a new varexo changes the shock ordering the batteries index into. If a leg
  moves, K1 fires.
- **P2 — DIMS.** `endo 324 → 328`, `aux 65`, **`exo 112 → 114`**, **`param 680 → 684`**.
  *Band: exact.* ⚠ The RDP §2 sentence goes stale on **three** counts this time, not one;
  Check I and Check U will both fire and both are corrected in the same commit.
- **P3 — COVERAGE.** `128 → 132/377` (35.0 %); `UNADJUDICATED 132 → 128`. *Band: exact.*
- **P4 — THE BLOCKER LIST SHORTENS.** Re-running the §2A closure, `p_Qg_level` leaves the
  blocker set, so the VA-deflator family drops from nine members to eight and the rows it
  held (`share_g_nom`, `share_ig_nom`, `ln_GN`) lose one blocker each. *Band: `p_Qg_level`
  absent from the blocker list; the family-B ceiling unchanged or higher, never lower.*
- **P5 — THE CHAIN MOVES END TO END.** `std` of all four > 1e-6, and `AU_P_QG_L` accumulates
  (range > 1e-4). *A floor, not evidence — T13-C1 is the correctness test.*

## §4 CONTROLS

- **T13-C1 (must PASS).** Each row satisfies its own written law on history to **1e-12**:
  rows 1–3 by direct re-evaluation of the recursion, row 4 by the **growth decomposition**
  (`Δ AU_GN_L − Δlog(AU_G) − Δ AU_P_QG_L/100`), which is level-base invariant exactly as
  T9B-C1 was and for the same reason. ⛔ Not `== 0` for row 4 — it runs through `log()` and a
  divide (trap 57, learned in tranche 2).
- **T13-C2 (must be able to FAIL — the two bridges, structurally).** A regexp over
  `prices.mod`'s **code lines** asserts row 1 carries a visible `100*diff(log(AU_W))` **and**
  row 4 a visible `/100`. ⛔ Built by **concatenation, never `sprintf`** (trap 56, learned in
  tranche 2 the hard way). Both directions of the perturbation are to be measured before the
  control is trusted.
- **T13-C3 (must PASS, and it is a restriction not a threshold).** The four new parameters
  equal production to 1e-12, **and `au_rho_pg == 0` and `au_prod_pub == 0` exactly** — so if
  production ever moves either, this control fires and the "written out at zero" reasoning is
  re-derived instead of outliving its evidence (the E-C1b pattern).
- **T13-C4 (must PASS).** Both new residuals are **exactly zero on history** by construction
  (the histories are generated by the laws themselves — the `AU_TAU_GST_LIVE` convention this
  block already uses), so `calibrateresiduals` has nothing to absorb and the seam is visible.

## §5 KILL CLAUSES

- **K1 — P1 fails.** Any leg moves in `diff_legs`, or any wall/token leaves its class ⇒
  **revert the whole cascade** and record which row and which path. ⚠ Given the new varexo,
  the first suspect is the shock ordering, and the attribution must say so explicitly rather
  than blaming the economics.
- **K2 — T13-C1 or C2 fails.** A law or bridge error. Fix within the tranche only if the
  cause is nameable from the diff; otherwise revert and record. ⛔ No tolerance widening;
  1e-12 is an identity wall. ⚠ Trap 57 applies to row 4 only, and it is pre-registered there,
  not discovered afterwards.
- **K3 — T13-C3 fires** (production moved `rho_pg` or `prod_pub` off zero). Then the whole
  cascade's simplification is void — **stop, do not land**, and re-derive §1's forms.
- **K4 — COVERAGE moves by anything other than +4**, or `p_Qg_level` does not leave the
  blocker list. Stop and reconcile before committing.
- **K5 — a NEW PF abort.** The chain adds shocks; a PF abort that resists one attribution
  pass is a §B **STOP**, not a kill, and the ladder ends with a STOP_REPORT.

## §6 ACCEPTANCE

Block check on `prices` clean; FULL battery `T13A` 0 aborts (ABORT lines first, then MTIMES);
P1–P5 scored; C1–C4 reported with their numbers and C2 measured in both perturbation
directions; `diff_legs` against the snapshot taken before the edit; sweep 13 PASS + A GREEN;
Check W re-frozen from the T13A set alone with `--register=` after **reading** what moved;
coherence probe unchanged; **the RDP §2 dimension sentence corrected in the same commit** on
all three counts; the §2A closure re-run to show `p_Qg_level` gone; register entry; push.

---

# RESULTS — SCORED, ON BATTERY `T13A` (2026-09-01)

`zsh dd_twin/run_step.sh T13A`, **0 aborts**, every token in its baseline class; the `prices`
block was block-checked first and came back clean on the first attempt.

| | prediction | result |
|---|---|---|
| **P1** | INERT — ⚠ *"the prediction most at risk, because this chain adds exogenous shocks"* | ⭐ **HELD.** `diff_legs`: **136 legs, no leg changed — verdict, peak quarter or value. IDENTICAL** — with **two new varexo in the model**. Triple **0.0005 / 0.0072 / 0.0066**, three walls PASS; PILOT GATE ALL PASS; TIER 1 PASS; TOTALGAP 99/99; INSIDE 12/12 |
| **P2** | `endo 324→328`, `exo 112→114`, `param 680→684` | **HELD exactly.** `endo 328 (orig_endo 263, aux 65) \| exo 114 \| param 684`; `mod_sha1 3db420df5733 → 4d9098d33ceb` |
| **P3** | `COVERAGE 128 → 132` | **HELD exactly.** `132/377 = 35.0 %`; `UNADJUDICATED 128` |
| **P4** | `p_Qg_level` leaves the blocker list; family-B ceiling unchanged or higher | ⭐ **HELD, with an internal consistency check for free.** `p_Qg_level` is now `PORT → AU_P_QG_L` and is **absent from the blocker list**; the VA family is down from nine members to **eight**. And the four ceilings are **UNCHANGED at 36.9 / 45.4 / 41.1 / 52.5 %** — because the four rows moved from *reachable* to *covered*: 128 + 11 = 139 and 132 + 7 = 139. **§1.-240's closure arithmetic is self-consistent across a landing**, which nothing tested until now |
| **P5** | the chain moves end to end | **HELD.** `std` = 6.5431e-01 / 3.6178e-01 / 2.9730e+01 / 6.2493e-01; `range(AU_P_QG_L)` = 1.0204e+02 |

**T13-C1** = `8.171e-16` (wall 1e-12) across all four laws including row 4's growth
decomposition. **T13-C2** present on both bridges and **measured to FIRE in three
directions**: the ×100 deleted → 0, the ×100 folded into a parameter → 0, the /100 folded to
`*0.01` → 0. **T13-C3** port `0.0e+00`; **T13-C3b** production's two zeros asserted live.
**T13-C4** both residuals exactly `0` on history.

## ⭐ THREE GUARDS FIRED AFTER THE BATTERY, AND ALL THREE WERE RIGHT

None of them was silenced; each got an adjudication with a reason.

1. **Check X: 3 OPEN** — `au_rho_pg`, `au_prod_pub`, `beta_ct`. The zero-loaded ratchet
   demanded that the tranche's two deliberately-written zeros be justified **in the pass that
   introduces them** (rule P33 K6, which forbids exactly the opposite). Adjudicated
   **EXPECTED** in `twin_structure_pin.txt` with the reason that makes them safe: they are
   production's own zeros **and CONTROL T13-C3b asserts that against the compiled production
   model on every run**, so the adjudication is a control rather than a promise and cannot go
   stale silently. `beta_ct` stays OPEN, correctly — it is the G24 debt.
2. **Check T: FAIL** — it caught the tranche's own new prose. *"the twin has NO VARIABLE
   HOLDING production's `pi_w`"* reads as an absence claim about `AU_W`, which is the class
   Check T exists for. Adjudicated **SCOPED** in `twin_claims_pin.txt`: it is a **units**
   statement about `pi_w` not existing as a variable, not a claim about `AU_W`'s drivers.
   ⭐ The guard was right to ask — the sentence is one rewording away from being false.
3. **Check U / Check W: FAIL** — the RDP dimension sentence and the frozen record, both
   expected and both pre-registered. The RDP sentence moved on **three** counts this time and
   has now been corrected **three times in one session** (317/252 → 321/256 → 324/259 →
   328/263), every time by a guard and never by the warning written beside it.

## THE FROZEN-RECORD DRIFT, READ BEFORE RE-FREEZING

Three reports, and **all of it dimension bookkeeping**: `pf_phase0` (324→328 endo, 112→114
exo, 259→263 comparison set), `pf_phase2` (328→332 in the MCE extension plus `AUX_*`
renumbering), `rb3a_probe` (366→370). ⭐ **`pf_monetary_irf`, `pf_e2_e3` and `pf_gates_twin`
show ZERO non-stamp drift** — the PF solve is bit-stable across this landing, unlike the T9B
set where three added variables shifted the stacked Newton residuals at 1e-16. Re-frozen from
the T13A set alone, `--register=§1.-241`; **Check W PASS**.

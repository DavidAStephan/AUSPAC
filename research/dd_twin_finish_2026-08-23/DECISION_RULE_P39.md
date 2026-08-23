# DECISION RULE — PASS 39 (closing DONE criterion 4: the four guard gaps)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit or run.** ⛔ **NOT EDITED AFTER THE RUN.**

---

## §0 WHY THIS PASS EXISTS, AND WHY IT IS NOT STAGE 7

The cutover executed at §1.-130. ⭑⭑ **The port is SIX of SEVEN, not seven**, and the barrier is
**not** the paper:

* **§6's completion trigger is *"when all seven of §1 hold"*** — and **none of the seven is the
  RDP rewrite.** Stage 7 is real work (8,138 lines across `S01…S12`) but it is **outside the
  definition of DONE**. ⚠ §2 step 7 says *"if every **stage** is DONE"*, which conflicts; **§1 is
  the authority** and says so in its own heading (*"the most important section here"*).
* **DONE(4) GUARD PARITY is NOT met, read strictly.** It names **three** verdicts — (a) analogue
  running, (b) re-pointed, (c) recorded retirement — and **four guards have none of them**, because
  §1.-126 gave them a fourth, **(d) OPEN**, rather than force a false retirement.

**So the only route to DONE is to close those four.** ⛔ **And "close" must not mean "re-label".**
Moving an item from (d) to (c) is legitimate **only** if the question genuinely stops existing, and
the verdict must name **what** stops existing and be **checkable**.

## §1 THE FOUR, AND THE COURSE FOR EACH

| id | guard | course |
|---|---|---|
| **OPEN-2** | a twin `check_length_alignment` — *no estimator may align two differently-dated artefacts by LENGTH* | **BUILD.** The question survives: the twin estimates every block on `build_dbase.m`'s dbase over per-block ranges. |
| **OPEN-3** | a twin Tier-3 **LEG D** — the `kappa_w` lambda-drift class | ⭑ **RETIRE — measured, not assumed.** See §2. |
| **OPEN-4** | a twin **C21 fragility register** | **BUILD.** |
| **OPEN-5** | a twin **`irf_uncertainty_bands`** (the C18 fan) | **BUILD, from OPEN-4's own sweep.** |

## §2 OPEN-3 RETIRES, AND THE EVIDENCE IS ALREADY IN HAND

Leg D re-derives *"the belief-companion lambda that `kappa_w` was normalised against"* and asserts
it has not drifted. It guards **a hand-calibrated transmission normalisation constant sitting on a
PV/belief-companion aggregate**.

**Measured:** `grep -c kappa_w dd_twin/model/consumption_joint.mod` = **0**. The only three hits in
`dd_twin/blocks/wages.mod` are **comments describing production's Phillips curve**. Production needs
`kappa_w` because its wage equation loads **`pv_u_gap`**, a PV aggregate that must be normalised to
an effective slope. **The twin's wage host loads `AU_U_GAP` DIRECTLY**, at an **ESTIMATED**
`au_w_slack = −0.0022195593` (§1.-75). And the twin's whole IMPOSED set (29) is elasticities,
shares, discounts, homogeneity restrictions and ported target weights — **no member of the `kappa_w`
class**.

> **RETIREMENT VERDICT.** ⛔ **What stops existing: the PV-aggregate normalisation constant, and
> with it the calibration basis that could drift.** The twin has no `pv_*` aggregate in a
> behavioural equation and therefore nothing to normalise; its slack leg loads the gap directly at
> an estimated coefficient. ⭑ **Falsifier, so this can be refuted rather than believed:** if any
> twin equation ever loads a PV/companion aggregate through a hand-calibrated constant — i.e. if
> `kappa_*` appears in `consumption_joint.mod`, or a parameter is tagged IMPOSED with a
> companion-moment justification — this retirement is **void** and Leg D must be ported.

## §3 WHAT GETS BUILT

**`dd_twin/aux/check_twin_alignment.py` — CHECK Y** (OPEN-2). Static, MATLAB-free. Flags any twin
estimator that (i) computes an offset from a **difference of lengths** and uses it to index, or
(ii) asserts a length the code just forced. ⚠ **It must carry a control that FAILS**, because the
twin may well be clean today and a guard that has never fired on anything is the §1.-121 class.

**`dd_twin/probes/fragility_probe.m` — the twin's C21 + C18** (OPEN-4 and OPEN-5, one sweep).
Perturb each estimated host speed and AR lag **one at a time**, ± a fixed relative step, re-run the
**backward** monetary simulation, and record per draw: does it still solve; do the parity-1 **sign**
walls hold; does the consumption IRF still revert. **The distribution of peak responses across draws
IS the C18 fan**, so OPEN-5 falls out of OPEN-4's sweep rather than needing its own machinery.

⚠⚠ **THE FRAGILITY REGISTER IS A DIAGNOSTIC, NOT A WALL, AND MUST SAY SO.** Production's C21 is a
register — it *records* fragility. A twin analogue that computed a pass/fail flag would be a **new
blocking test invented at the last minute**, which is precisely what driver §0 forbids in the other
direction. It reports; it does not gate.

## §4 PREDICTIONS

* **P-1** CHECK Y finds **zero** length-alignment defects in the twin, and its injected control
  **fires**. (The twin's estimators are `dseries`-based and date-aware.)
* **P-2** The fragility sweep: **every** ±10 % one-at-a-time draw still **solves**.
* **P-3** **Every** draw keeps the parity-1 **sign** walls. ⭑ Genuinely open — §1.-77 measured that a
  *half-port* destabilises, so sign robustness under coefficient perturbation is not obvious.
* **P-4** The consumption peak's fan is **asymmetric**: the spread from the EC-speed perturbations
  exceeds that from the AR-lag perturbations. ⭑ Genuinely open.
* ⭑ **P-5 — WITHHELD.** I will not predict which parameter the response is *most* sensitive to.
  §1.-125 measured that the peak **quarter** is not ordered by `ec`; whether the peak **magnitude**
  is, is a different question and I do not know it.

## §5 KILL CLAUSES

* **K1** A new guard has no visible-failing control → it does not ship.
* **K2** Any of the eleven battery tokens moves → **S-1**. ⚠⚠ **The parity record is now SEALED**,
  so a moved token is a **Check W FAILURE**, not a note. This pass must touch **no** battery report.
* **K3** Check T/U/V/W/X goes red → revert, halt.
* **K4** A gap turns out already covered → **RE-STATEMENT**, said to be one. ⚠ **K4 has now fired in
  four consecutive passes and five times overall** (`check_gn_residuals`, Check E, and here
  Leg D). **Check the artefact before claiming a gap.**
* **K5** Writes confined to `dd_twin/aux/`, `dd_twin/probes/`, `research/dd_twin_finish_2026-08-23/`,
  the three record files, `dd_twin/*.log`.
* **K6** ⛔ **THE FRAGILITY REGISTER MAY NOT COMPUTE A BLOCKING FLAG.** It records.
* **K7** ⛔ **NO (d)→(c) MOVE WITHOUT A NAMED, CHECKABLE "WHAT STOPS EXISTING" AND A FALSIFIER.**
  Re-labelling to reach DONE would be the exact defect this whole driver exists to prevent, and it
  would be *my* defect, at the last step, where it is most tempting.

## §6 MAY / MAY NOT

**MAY**: create `dd_twin/aux/check_twin_alignment.py` and `dd_twin/probes/fragility_probe.m` (+
runner, report); write under `research/dd_twin_finish_2026-08-23/`; update the three record files.

**MAY NOT**: touch production; touch `dd_twin/model/`, `dd_twin/blocks/`, `dd_twin/gates/`,
`dd_twin/parity/`, or **any battery report** (the record is sealed); pay any debt; invent a new
blocking wall; commit, push, branch or stash.

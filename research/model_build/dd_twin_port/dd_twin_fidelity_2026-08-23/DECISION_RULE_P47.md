# DECISION RULE P47 — STAGE 1: the constructibility inventory, derived and not typed

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: c81d1a27 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**PRE-REGISTERED BEFORE ANY EDIT OR RUN.** First rule of the FIDELITY driver
(`research/sessions_archive/NEXT_SESSION_dd_twin_FIDELITY.md`). Successor to `DECISION_RULE_P46`
(`research/paper_rdp/dd_twin_rdp_2026-08-23/`), which is **not** edited.

## §0 BASELINE, VERIFIED THIS SESSION BEFORE THIS RULE WAS WRITTEN

- Check W PASS — the 11 frozen reports match the live reports **line for line**, and the 11
  verdict tokens match. The record is SEALED.
- CHECK T PASS · Check U PASS · CHECK V PASS · CHECK X **2 OPEN/FAIL** (`S1:AU_PIW_GAP`,
  `S3:AU_PIW_GAP` — the designed unpaid debt) · CHECK Y PASS.
- The two §1.-133 stage-1 tokens verbatim:
  `SHOCK BATTERY (6 shocks + 1 null port): TIER 1 STRUCTURAL MISS on 10 leg(s); TIER 2 PHASE
  MISS on 71; 81 of 83 TIER-3 COMPARATORS OUTSIDE BAND; 25 UNATTRIBUTED` ·
  `PHASE ATTRIBUTION: 20 of 25 LOCALISED (I 12 / H-up 2 / H-speed 3 / S 3); 5 MULTI-SOURCE; 0 OPEN`.
- Production anchor `git hash-object dynare/au_pac.mod` = `81152876c356c591092d579de017fe671ace2b20`
  — matches the certified anchor. Twin `consumption_joint.mod` = `e74c964f62c3…`. Tree CLEAN.

## §0b THE PRINCIPAL'S STEER, RECEIVED AT SESSION START — recorded, not yet ruled

> *"It would be good to have a properly working model in the new dd form/PF solver that
> recreated production model first, then we re-estimated as we go. otherwise it will be hard to
> know if what we changed was correct!"*

This bears directly on the §2 ruling and is **broader** than the driver's narrow question (which
proposed porting only the belief companions, keeping natively-estimated speeds — non-negotiable 3).
The steer reads as: **fidelity-first — recreate production in the dd/PF container, then
re-estimate incrementally with production as the known-good reference.** Per §4's ordering the
ruling is still put AFTER stage 1, with the inventory as evidence, and the scope question
(companions only vs full recreate-first) is put explicitly at stage 2. **No speed, lag or
short-run coefficient is touched under this rule** — P47 is read-only.

## §1 WHAT THIS RULE GOVERNS

**Stage 1 only**: for each of production's six belief companions
(`esat_consumption`, `esat_business_inv` [nm], `esat_business_inv_m`, `esat_housing_inv`,
`esat_employment`, `esat_pQ`), derive:

1. the companion's **state list** — from `dynare/aux/aux_<block>.mod` (production's own
   companion units), cross-checked against the twin's generated `_design2` mint units, which
   `make_design2.m` asserts against the production source on every run;
2. per state, the **h-vector loading it carries** in the frozen production vectors (so the
   inventory is weighted — a state nothing loads is not an obstacle), from
   `dynare/aux/*` frozen literals as reproduced bit-for-bit by `pilot_gate` WALL 5/5b;
3. per state, the twin verdict, one of:
   - **CONSTRUCTIBLE-TODAY** — the compiled twin (`auspac/aux/auspac_model_object.json`)
     carries the state or an exact deterministic transform of objects it carries;
   - **NAMED-WORK** — constructible from twin objects plus a *named, sized* addition
     (e.g. "needs a household-income identity: N eqs, reads X, Y");
   - **NOT-CONSTRUCTIBLE** — the economics does not exist in the twin and cannot be built
     without importing a production block wholesale (that is stage-5 material, not stage 1).
4. the mapping table production-name → twin-name used for (3), **read from the parity
   harness's existing map** (the object that already adjudicated "2 of 15 certified columns
   have no twin counterpart"), never invented ad hoc.

**Output**: `research/model_build/dd_twin_port/dd_twin_fidelity_2026-08-23/CONSTRUCTIBILITY_INVENTORY.md`, with a
per-companion table and a machine-derived appendix (the script + raw listing), stamped.

## §2 METHOD CONSTRAINTS

- **Derived, never typed**: every state name, loading and twin-presence verdict comes out of a
  script reading `aux_*.mod` / mint `.txt` outputs / `twin_model_object.json`. Hand-typing a
  state list is K2.
- The classification CONSTRUCTIBLE-TODAY vs NAMED-WORK vs NOT is a judgment **per state**, but
  the *facts* it rests on (does the twin carry the object; what would the transform read) are
  cited to compiled objects.
- Read-only throughout: **no `.mod` edited, no MATLAB solve run, no battery run.** The compiled
  artefacts already on disk are the evidence; `twin_model_object.json`'s currency is asserted
  against `consumption_joint.mod`'s hash before use (K4 if it cannot be).

## §3 PREDICTIONS

- **P47-A.** The six companion state lists derived from `dynare/aux/aux_*.mod` will agree
  exactly with the state lists in the twin's `_design2` mint units — the generator's own
  assertion has been doing this job since §1.-76. A disagreement is a finding, not a
  typo-fix.
- **P47-B.** `yh_ratio_hat` (the 54.6 % consumption gap loading, §1.-134(5)) will come out
  **NOT-CONSTRUCTIBLE or NAMED-WORK with a large size** — it needs the household-income
  identity chain the twin never built.
- **P47-C ⭑ (the one I genuinely do not know).** Whether **`u_gap`** — production's
  unemployment-gap state, loaded by several companions — is CONSTRUCTIBLE-TODAY in the twin.
  The twin has a supply block and a NAIRU-adjacent history (§1.-82: "T6's pass ≠ NAIRU debt
  paid"), and I do not know whether the compiled twin carries an unemployment gap the
  companion could read, or only employment objects. **I am not predicting an answer; I am
  registering that this single verdict materially sizes the consumption experiment.**
- **P47-D.** At least one of the six companions will come out **fully constructible today**
  (every state it loads with nonzero weight mapped CONSTRUCTIBLE-TODAY) — my candidate is
  mining (`esat_business_inv_m`, the SIMPLE/dl block whose target carries no stationary gap).
- **P47-E.** No battery token, guard verdict, or sealed file moves. (Read-only stage.)

## §4 KILL CLAUSES — symptom only, no self-diagnosis (non-negotiable 6)

- **K1.** Any of the eleven sealed tokens, the two stage-1 tokens, or the six guard verdicts
  moves during this stage → **S-1: stop and diagnose.**
- **K2.** The derivation cannot proceed without hand-typing a companion state list or an
  h-loading → **stop and diagnose** (do not type it and continue).
- **K3.** The production-side companion read disagrees with the `_design2` mint's read of the
  same companion → **stop and diagnose** (this is P47-A failing; it may be a real generator
  finding).
- **K4.** `twin_model_object.json` cannot be established current against
  `consumption_joint.mod` at `e74c964f62c3` → **stop and diagnose**; do not classify against
  a stale object.
- **K5.** This stage fails twice with different approaches → **S-4: a third attempt needs a
  ruling.**

## §5 EXPECTED EFFECT ON THE BATTERY

**None.** All eleven sealed tokens, both stage-1 tokens, and all six guard verdicts are
predicted byte-identical after this stage. Any motion is K1.

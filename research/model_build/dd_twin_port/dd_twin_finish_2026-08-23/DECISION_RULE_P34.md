# DECISION RULE — PASS 34 (dd-twin driver STAGE 3: re-point / re-scope the consumer-side checks)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**Pre-registered BEFORE any edit.** ⛔ **NOT EDITED AFTER THE RUN.** Stage 2 closed PARTIAL at
§1.-126. The six consumer-side checks are driver §4 STAGE 3's list.

---

## §0 THE COSTING, RUN FIRST AS THE DRIVER REQUIRES

`python3 dd_twin/aux/check_repoint_readiness.py`: **0 of 4 model-object consumers are BLOCKED on a
missing key** — the twin object is schema-compatible and a re-point is a *path edit*. ⚠⚠ **The
SEMANTIC question is not**, and the report itself lists it per check so a one-line re-point cannot
become a silent content change.

## §1 THE SIX, AND WHAT EACH ACTUALLY NEEDS — measured, not assumed

| check | measured fact | course |
|---|---|---|
| `check_appendix_tables` | RDP consumer (Appendix C/D would describe 240 twin params, not 735) | **DEFER to STAGE 7** — driver §4 STAGE 3 forbids moving it now |
| `check_paper_dims` (I) | RDP consumer; the paper still describes production | **DEFER to STAGE 7** |
| `check_appendix_b` | RDP consumer + reads the compiled equation JSON | **DEFER to STAGE 7** |
| `check_zero_loaded` (J) | **S1's question is vacuous on the twin**: 26 of 27 h-vectors carry **≤1 nonzero non-constant loading** (diagonal companions, §1.-97), so "weightless vs the largest same-class loading in the same vector" is undefined — the only nonzero *is* the largest. **S2 transfers directly**: 95 exactly-zero compiled parameters, **all 95 read by an equation**, of which **94 are `h_pac_*` structural zeros** and exactly **one** is substantive (`au_i10y_i1`). | **RE-SCOPE: S1 verdict recorded, S2 BUILT as X-S4** |
| `check_target_convention` (M) | **The twin has ZERO `AU_*_HAT` names.** Its EC targets carry **two** suffixes — `_TARGET` (7) and `_O` (3) — and the bijection *`_TARGET` ⟺ composite (>1 expectation term)*, *`_O` ⟺ simple (=1)* holds with **0 violations**. | **RE-SCOPE: BUILT as X-S5** |
| `check_satellite_fidelity` (N) | no `aux_*.mod` in the twin (verified, 0 files) | **RETIREMENT VERDICT WRITTEN** |

## §2 WHAT GETS BUILT — two new sections of CHECK X

* **X-S4 EXACTLY-ZERO LIVE PARAMETERS** — Check J **Section 2** re-scoped. Ratcheted, and it must
  **separate the two populations**: `h_pac_*` zeros are **structural** (a diagonal companion makes
  every off-diagonal h exactly zero by construction, so a bare count is noise — production's own
  Check J made the same design choice for the same reason), while a **non-`h_pac_*`** zero is a
  candidate "built and multiplied by zero" and is adjudicated individually with a reason.
* **X-S5 EC-TARGET SUFFIX BIJECTION** — Check M **Section 1** re-scoped. Production asserts `_hat`
  ⟺ the six PAC blocks; the twin's equivalent is `X_TARGET` ⟺ the host carries a **composite**
  (multi-component) PAC expectation and `X_O` ⟺ **simple**. Asserted **in both directions**, which
  is what stops a suffix drifting into a generic "target-ish" marker — direction (b) is the one
  with teeth, exactly as Check M's own docstring says of its own.

**BOTH NEED A VISIBLE-FAILING CONTROL** (driver §0 non-negotiable 6).

## §3 ⚠ WHAT MAY NOT BE CLAIMED

**Check J S1 is NOT being ported, and the verdict must say why in a falsifiable way rather than
"it does not apply".** The honest statement is that the twin already answers the question **better**:
`pilot_gate` **WALL 6** compares declared kind-ll components in **CONTRIBUTION units**
(`|h| × std(state)`), which `check_zero_loaded.py`'s own docstring names as *"the honest metric …
which needs MATLAB"* and explicitly declines to compute. ⭑ **The twin implements the metric
production documents itself as unable to do.** And **X-S1** (§1.-126) closes the remaining case
both miss — *"the coefficient is fine but the state never moves"*.

⚠ **That claim is checkable and must be checked, not asserted**: WALL 6 must be confirmed present
and green in `pilot_gate_report.txt`, in contribution units, with its inline negative control.

## §4 PREDICTIONS

* **P-1** X-S4 reports **94 structural `h_pac_*` zeros and exactly 1 substantive** (`au_i10y_i1`),
  and the substantive one is adjudicated **EXPECTED** — the Taylor rule became **AR(1)** at §1.-79,
  so the second-lag EH coefficient `au_i10y_i1` on `AU_I_GAP(-1)` is legitimately zero, and the
  block report already discloses it (`financial_block_report.txt:14`, "weight on i_gap_{t-1}").
* **P-2** X-S5 reports **7 `_TARGET` / 3 `_O` / 0 violations**, both directions.
* **P-3** WALL 6 is present and green in `pilot_gate_report.txt` **in contribution units** with its
  inline negative control. ⭑ Genuinely open — I have read that it exists, **not** re-verified its
  units and control this pass, and §3's whole verdict rests on it.
* **P-4** No battery token moves; Checks T/U/V/W stay green; Check X's token stays
  `2 OPEN/FAIL` (the two `AU_PIW_GAP` entries), because X-S4/X-S5 add no new OPEN item.
* **P-5** Stage 3 exits **DONE**: all six carry a recorded verdict and the two that moved are green.

## §5 KILL CLAUSES

* **K1** A new section has no visible-failing control → it does not ship.
* **K2** Any of the eleven battery tokens moves → **S-1**: revert, halt, report.
* **K3** Check T, U, V or W goes red → revert, halt, report.
* **K4** A "finding" already disclosed elsewhere is **downgraded to a re-statement and said to be
  one**. ⚠ This clause has now fired in **two** consecutive passes (P32 partially on `AU_PIW_GAP`;
  P33 on **two of five** claimed guard gaps, both of which turned out better-covered than the test
  I would have built). **Check the artefact before claiming a gap.**
* **K5** Writes confined to `dd_twin/aux/`, `dd_twin/probes/`, `research/dd_twin_finish_2026-08-23/`,
  the three record files, and `dd_twin/*.log`.
* **K6** No ratchet entry may be seeded `EXPECTED` without a reason; an unpaid debt is seeded `OPEN`.
* **K7** No typed absolute tolerance on an unmeasured floor.
* ⭑ **K8 — NEW.** X-S4 may **not** be built so that its ratchet counts the 94 structural zeros as
  the interesting quantity. A ratchet dominated by a population that is zero **by construction**
  is a ratchet that will never fire on the population it was built for — the vacuous class again,
  and the third distinct instance in this chain. The two populations are **counted separately**.

## §6 MAY / MAY NOT

**MAY**: extend `dd_twin/aux/check_twin_structure.py` and its pin; write under
`research/dd_twin_finish_2026-08-23/`; update the three record files.

**MAY NOT**: re-point any RDP consumer (Stage 7); **fix `au_i10y_i1` or `AU_PIW_GAP`**; touch
production, `dd_twin/model/`, `dd_twin/blocks/`, `dd_twin/gates/`, `dd_twin/parity/`, any tolerance,
default, wall or existing ratchet pin; commit, push, branch or stash.

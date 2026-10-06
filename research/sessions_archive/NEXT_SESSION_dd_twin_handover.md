# ⛔ [SUPERSEDED 2026-08-23 by `research/sessions_archive/NEXT_SESSION_dd_twin_FINISH.md`] — the three items it
# reserved to the principal were DELEGATED on 2026-08-23; FINISH carries them as decided
# courses with their evidence. Kept as the record of what was open at that moment.

# ⛔ NEXT SESSION — THE HANDOVER. Stage 6's preparation is COMPLETE; what is left is three rulings and the cutover itself.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1: e74c964f62c3 | repo-head: 2a1429b3 (WORKING TREE DIRTY — §1.-119..123 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23 -->

**How to invoke:** *"read and implement research/sessions_archive/NEXT_SESSION_dd_twin_handover.md"*.
Supersedes `NEXT_SESSION_dd_twin_cutover.md` (marked superseded in place). Standing driver:
`research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md` (ledger current as of §1.-123).

**Read first:** register **§1.-123, -122, -121, -120, -119** — then
`research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md` (**the open rulings live there**)
and `FINDINGS_P29.md` §5. `dd_twin/README.md` — the newest trap blocks are this chain's.

---

## §1 ⛔⛔ NOTHING BELOW STARTS UNTIL THESE THREE ARE RULED

They are stated together because two of them interact, and because a delegate must not take any
of them silently.

### (a) PHASE — memo §7 item 4
4 of 4 peak-quarter walls fail in parity 1 (`P3` Q30/Q10, `P5q` Q15/Q11, `P7q` Q11/Q7,
`P10` Q37/Q5); §6.2 does not wall phase at all. §1.-120 left it **BLOCKING and RED** as TIER 2.
⚠ It is red **because the memo that ruled the walls contained a false claim** — *"PHASE is exact
on both investment legs"*, false when written (`git show 6d4a5587`). Three courses, none taken:
**(a)** leave it blocking and red — the honest default, and what ships today; **(b)** demote it
alongside magnitude — consistent with option C's logic but a **second** weakening that must be
ruled, not inferred; **(c)** **chase** it — the peak quarter is set by *estimated speeds*, not by
absent belief content, which makes it the only parity dimension with a plausible route to green.

### (b) THE SOLVER-EXTENSION STAGING — §1.-116's "the staging is itself a ruling"
§1.-122 supplies the three facts the ruling needs: **no published number moves** (`relres`
bit-identical on all four live solves, `TOL_REL` not binding anywhere — ratios 0.001–0.011);
**one gate flag does** (1 of 4 flips `ok` at unchanged accuracy, and `pf_gates_twin.m:58` gates
on `d.ok`); **the control gap is closable** (`outer_max = 1` fires). ⭑ So the cost of extending
is a **gate-semantics rewrite**, not an accuracy loss — every site testing `d.ok` re-pointed at
`d.relres` against its wall, or the wrapper synthesising `ok` from `relres`.

### (c) ⛔ THE CUTOVER ITSELF — driver §4 items 2, 4, 5
Swap to the post-cutover gate list and retire Tier-3 Leg A; the RDP migration rewrite; hand
production's role over in one recorded register entry with the ll model archived as the certified
reference vintage. **This is the project's terminal act.** Preparation is done (§2); the act is
not delegable.

---

## §2 WHAT IS ALREADY BUILT AND WAITING — do not rebuild it

* **The parity record is FROZEN and HASHED.** `dd_twin/parity/frozen_parity_record/` + `MANIFEST.txt`
  (11 reports, SHA-256 each, the twin `.mod` hash, each report's verdict token at freeze time).
  Guard: `python3 dd_twin/aux/check_frozen_parity.py` (**Check W**).
  ⛔ **AT CUTOVER, SEAL IT**: `python3 dd_twin/aux/freeze_parity_record.py --seal`, in the **same
  commit** as the handover register entry. Sealing flips drift from a NOTE to a **FAILURE**, which
  is what makes the record evidence rather than a copy (§1.-68's accepted trade).
  ⚠ Until then, refresh it after any battery re-run — but **read what moved first**; never refresh
  to make a NOTE quiet.
* **The twin has a MODEL OBJECT.** `matlab -batch "addpath('dd_twin/aux'); export_twin_model_object"`
  → `dd_twin/aux/twin_model_object.json` (129 endo / 49 aux / 47 exo / 240 param), to production's
  own schema. `python3 dd_twin/aux/check_repoint_readiness.py` costs item 2's re-point per check:
  **4 of 6 schema-READY (a path edit)**, `check_target_convention` reads `au_pac.mod` directly
  (larger), `check_satellite_fidelity` **collapses** by scoping §6.
  ⚠⚠ **Schema-ready is NOT semantically ready** and the tool lists the difference per check.
* **Guards to run every session**: `check_twin_irf.py` (**U**, 4 sections), `check_frozen_parity.py`
  (**W**), `check_twin_claims.py` (**T**), `check_provenance.py` (**V**).

---

## §3 ⚠ NOT STARTED, AND EACH FOR A STATED REASON

* **§3(6) `hosts_real` under the per-equation rule** — the previous driver gates it on *"measure
  only if the principal asks"*. Not asked. ⚠ Course (b) is **not** reopened by a numerical result:
  §1.-109's D3 objection is an *economics* objection.
* **The RDP migration rewrite** — premature. Paper prose describing a migration that has not
  happened manufactures exactly the stale claims §1.-119 spent a pass undoing.
* ⛔ **D1's ECONOMICS DEBT — the gap-identified, circular NAIRU (§1.-76). STILL UNPAID.**
  §1.-105 dissolved the *"+6 % boom"* as *evidence* for it; the debt itself is untouched, and
  **nothing in §1.-119..123 goes near it.** Do not let stage 6's completion read as D1's.

---

## §4 THE CAVEATS THAT SHIP WITH EVERY TWIN LEVEL EXHIBIT — now four, one halved

1. **A change in WALL T7 under this convention is NOT a change in the model.**
2. **The passing point's neighbourhood is THIN — HALVED at §1.-121**, not retired: `pf_legb_probe`
   LEG C (`PESTAR` at 2T = 520) **now converges** under the per-equation rule; LEG D (its own fixed
   point at T = 200) is bit-identical and still does not.
3. **The convention hard-codes a fitted mis-specification** into every forward exercise.
4. **`res_decay` = 1.0** — now **ruled explicitly** (§1.-120), no longer a default nobody chose.
   The per-block-EC-speed variant is named and unmeasured.

⚠ **And one that is not about the convention**: the twin ships with **NO BLOCKING TEST THAT ITS
RESPONSES ARE THE RIGHT SIZE** (§1.-120, ruled). Magnitude is a comparator on both parity
exercises; the 1e-2 / 5e-2 bands are printed and enforce nothing.

---

## §5 METHOD THAT EARNED ITS PLACE IN §1.-119..123 — carry it in

* ⭑⭑ **DERIVE, DON'T RESTATE.** Sixteen stale claims at §1.-119, and every one that had gone stale
  *twice* was typed. The fix that lasts is a returned value and a `fileread`, not a better sentence.
* ⚠⚠⚠ **KNOWING A CLASS EXISTS DOES NOT PROTECT YOU FROM IT; ONLY A MECHANICAL CHECK DOES.**
  §1.-119 found that a report's attribution paragraph decides rulings — and one pass later I read a
  different paragraph in the same report and put it in a decision memo unchecked.
* ⭑ **RETROSPECTIVE CONTROLS BEAT PLANTED ONES.** Check U's sections 3 and 4 are validated against
  untouched historical tree states; section 3 catches the §1.-97 fossil that took five sessions to
  find by hand.
* ⚠⚠ **CHECK IT WAS MEASURED IN *THIS* CONFIGURATION — INCLUDING THE SOLVER AND THE SEED.**
  §1.-121: a control pinned a tolerance the adopted solver overrides unconditionally.
  §1.-122: a probe reproduced the *call* but not the *warm start*, and diverged.
* ⚠⚠⚠ **A MENTION IS NOT A READ** (§1.-123), and **a verdict from evidence never gathered is worse
  than no verdict.**
* ⭑ **A PREDICTION WITHHELD CAN DO MORE WORK THAN ONE MADE** — five consecutive passes. What made
  the last one useful was fixing the *reading* in advance rather than the number.
* **A guard that throws on the very defect it detects reports nothing at all.** Guard both sides.

## §6 Standing traps and hard rules — unchanged

Judge by report **tokens**, never exit codes; ⚠ a shell `&&` chain that short-circuits leaves no
report at all. MATLAB segfaults at teardown. ⚠ **Judge a report only after its run has settled** —
a mid-write read shows a truncated, tokenless file (§1.-119). Never `run()` twin scripts — call BY
NAME with CWD = `dd_twin/model/`. ⛔ **Run `rb3a_probe` BEFORE the PF battery, never after** — it
leaves `consumption_joint_mce.mod` in its counterfactual state (§1.-119). `dynatol.f` is a
**stopping** rule; `d.relres` is the **correctness** test. Print `d.ok`/`iter`/`tolf`/`absres`/`fp`
for **every** solve an item needs. **Never commit/push/branch/stash unless asked.** One change at a
time. Comparator bands WARN, gate walls BLOCK. Register entry per session, memory updated, roadmap
ledger updated.

**Battery tokens** — ⚠ **two changed at §1.-120 BY DESIGN** (the ruling; they now name the demoted
tier-3 count, and a bare `WALLS PASS` is forbidden):
`PF PHASE-0 PROBE: PASS` · `PF PHASE-2 PROBE: PASS` · ⭑ `PF PARITY … TIER 1 STRUCTURAL WALLS PASS;
8 of 8 TIER-3 COMPARATORS OUTSIDE BAND` · `PF E2/E3: ALL WALLS PASS` · `PF GATES … WALLS MISS —
MEASURED, ATTRIBUTED` · `PILOT GATE: ALL PASS` · ⭑ `PARITY 1 … TIER 1 STRUCTURAL PASS; TIER 2 PHASE
MISS; 7 of 7 TIER-3 COMPARATORS OUTSIDE BAND` · `PARITY 2 … ALL WALLS PASS` · `PARITY 3 … WALLS
PASS` · `CUTOVER PACKAGE … ALL WALLS PASS` · `RB3A PROBE: KILL at K2`.

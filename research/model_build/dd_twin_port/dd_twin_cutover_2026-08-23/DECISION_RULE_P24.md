# DECISION RULE P24 — the twin's IRF/claim guard, and the prose the §1.-118 flip left behind

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 2a1429b3 (CLEAN) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-23, BEFORE any edit or run -->

**Pre-registered. Not to be edited after the run** — a clause that turns out wrong is
recorded in its successor (§1.-115/-117 method). Driver:
`research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md` §3(1). Register chain §1.-118.

---

## §0 What this pass is, and what it deliberately is NOT

**IS**: the driver's ranked-first actionable item — (a) a **targeted** correction of the
twin's *live* prose claims that the §1.-118 convention flip and the §1.-88 trend flip left
stale, and (b) a **mechanical guard** so the next re-pin is caught by a check rather than by
a grep. Prose and guard only.

**IS NOT**: a wall ratification (that is §2 of the driver, the principal's, and this pass
prepares its memo without choosing anything); not a stopping-rule extension (§3(2)); not a
negative-control re-exercise (§3(3)); not a `res_decay` ruling (§3(4)); not the thin-
neighbourhood probe (§3(5)); not `hosts_real` (§3(6)). **No default, tolerance, wall,
window or convention is touched.**

### 0.1 The predicate this rule ranges over — stated, per §1.-115

The objects are: the **eleven battery reports** listed in the driver §7, the **generators**
that write them (`dd_twin/parity/*.m`, `dd_twin/gates/*.m`, `dd_twin/model/pf_exhibit_setup.m`),
and `dd_twin/parity/twin_baseline.m`. It does **not** range over `dd_twin/probes/*.m`
(each probe report is the dated record of its own pass — history, never touched), over
register entries, over `FINDINGS_*.md`, or over superseded drivers.

### 0.2 Provenance check on every threshold quoted (§1.-111 ×5, rule P16 §0.3)

No threshold is imported. The only numeric tests below are **identity** tests against this
session's own K0 snapshot (`research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/pre/`), taken before any edit
with all eleven driver-§7 tokens verified present.

---

## §1 K0 — the reproduction control, taken BEFORE any edit

Recorded: eleven reports copied to `pre/`; all eleven driver-§7 tokens read and matched,
including the flipped `PARITY 2 ... ALL WALLS PASS`. **[stated]**

---

## §2 The change

**C1 — correct the stale live claims at the GENERATOR** (never at the report; §1.-102's
"tags live in the generator"). Every correction is one of:
  * **DERIVE** a number the generator was typing (the repo's own "recomputed every run
    rather than asserted" pattern), or
  * **RESTATE** a status/default claim to what the source now does, keeping the superseded
    text as a dated `[superseded]` clause where it carries history worth keeping.

**C2 — build `dd_twin/aux/check_twin_irf.py` (CHECK U)**, MATLAB-free, two sections:
  * **S1 EXHIBIT NUMBERS** — an **explicit claim registry** (Check P's doctrine: explicit,
    so a false positive is impossible and an unguarded claim is a visible registry gap).
    Each entry names a claim site, a regex with one capturing group, and the authoritative
    report + quantity it must equal. Tolerance: half a unit in the last published digit.
  * **S2 DECLARED DEFAULTS** — each prose claim of the form "default X" about a twin option,
    resolved against the **live assignment parsed from the source**. This is the class that
    actually bit: `twin_baseline.m` said `DEFAULT 'none'` eighty lines above `res_carry =
    'hosts'`.

---

## §3 KILL CLAUSES — any one fires, the change is reverted, not adjudicated

* **K1 TOKEN.** Any of the eleven driver-§7 tokens changes ⇒ KILL.
* **K2 NUMBER.** Any **numeric** field in any regenerated report differs from its `pre/`
  counterpart ⇒ KILL. This pass changes prose; a moved number means it changed behaviour.
  (Run stamps and `iter`/timing lines are exempt and named as such when they differ.)
* **K3 REGISTRY.** Check U must exit 0 against the corrected tree. If it does not, the
  registry is wrong and is fixed before anything ships — a guard that fails on correct
  material is worse than none.
* **K4 ACCURACY REGRESSION (CLAUSE 10, imported from §1.-117 by name).** Any solve's
  achieved `relres` worse than its `pre/` value by more than one order ⇒ KILL. A token-only
  check is blind to a solve three orders looser and still inside its wall.
* **K5 VISIBLE-FAILING CONTROL.** Check U must be **seen to FAIL** on a deliberately
  corrupted claim, for **each** of its two sections, before it is believed (§1.-56: a control
  that does not visibly fail proves nothing). If either section cannot be made to fail, that
  section does not ship.

---

## §4 PREDICTIONS, recorded before the run

* **P-A** The regenerated reports differ from `pre/` in **prose lines and run stamps only** —
  zero numeric differences. *(This is C1's whole warrant: if it is false, the "prose-only"
  claim was false.)*
* **P-B** The price-leg magnitude, typed as `3.6% of certified` at `monetary_irf.m:244`,
  is **~42%** when derived (report line 50 reads -0.031641 vs -0.0748 = 0.4230). Predicted
  derived value **42.3 % ± 0.2 pp**.
* **P-C** `prices miss sign` (`monetary_irf.m:455`) is contradicted by WALL P8 in the same
  report; deriving it will make that clause say **phase**, not sign.
* **P-D** Check U's S2 will find **at least four** stale default claims before the fix and
  **zero** after.
* **P-E** ⚠ **WITHHELD, deliberately** (§1.-118's P-JJ1 device): I do **not** predict how many
  S1 registry entries the corrected tree carries, because the registry is being written in the
  same pass it is being run against, and a number predicted from material I am authoring is
  not evidence. What the registry *covers* is stated in the memo instead.

---

## §5 EXIT

Exit is: eleven tokens unchanged, zero numeric diffs, Check U green with both negative
controls seen firing, the ⛔ stage-6 wall memo written and **STOPPED at** — no wall chosen.
Anything less is reported as what it is.

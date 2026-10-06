<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 6 (ledger 5.6c) — MAKE THE PF INJECTION SHAPE-AWARE (probe-only)
Tag: L45P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/model/pf_solve_twin.m, dd_twin/probes/pf_class_shocks_probe.m, dd_twin/probes/pf_class_shocks_report.txt, research/model_build/dd_twin_port/lean/ROW_5.6c.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6c/

## Object
§1.-347 found the `level`/`decay` arms **NOT DELIVERABLE**: `eps_ustar` arms A and B came out
**byte-identical**, because `pf_solve_twin.m:129-131` injects into **row `a.mlP+1` only**. Two edits:
1. **`pf_solve_twin.m`** — the injection gains an OPTIONAL `a.shape` (per-quarter multiplier on
   `a.shock`). ⛔ **~50 CALL SITES INCLUDING EVERY WALL-BEARING PF EXHIBIT** (`pf_gates_twin`,
   `pf_monetary_irf`, `pf_e2_e3`, `pf_solve_ramp/_fp/_pereq`); absent `a.shape` the behaviour must be
   **byte-identical to today** — the P51-A idiom, third use.
2. **`pf_class_shocks_probe.m`** — forward `sh.kind`/`sh.decay` as that shape, reusing
   `shock_run_arm.m`'s OWN kind semantics verbatim, never a second definition of a shock kind.
⚠ **The terminal condition is the real open question.** PESTAR is derived ONCE on the **no-shock** path
(`pf_exhibit_setup:27`), so a PERMANENT shock is solved against a terminal condition not its own.
**Whether the arms converge is MEASURED, not predicted; a refusal is the finding** and curing it is the
clause-4 offence. This row promises a correct injection and an honest measurement — not a D-table line.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐⭐ BACKWARD COMPAT, two ways: (a) with no `a.shape` the code path is today's exactly; (b) for a `res` arm an EXPLICIT shape `[1,0,0,…]` gives a path **byte-identical** to the unshaped run (max abs diff **0.000e+00**) | (b) is the strong form — it proves the new branch and the old compute the same thing, not merely that the old still runs |
| P2 | ⭐ **C2 STOPS FIRING**: `eps_ustar` arm A and arm B now DIFFER, `max\|A−B\|` > 0 | if they still match, the shape is not reaching the solver and the edit is inert — the §1.-347 finding would stand unrepaired |
| P3 | the `level` shape reproduces `shock_run_arm`'s own `level` semantics: injected column equals `a.shock` in **every** quarter `1..Tn` | a shape that decays, truncates or doubles-counts is a different shock again |
| P4 | ⚠ **MEASURED, not predicted**: each `level`/`decay` arm reported CONVERGED or REFUSED with its relres, against a terminal condition derived on the NO-SHOCK path | a refusal is the finding, **filed and never cured** (clause 4) |
| P5+P6 | `eps_pQ_nm`'s `maxit` stop **unchanged** (a `res` arm, so its shape is today's); `mod_sha1` UNCHANGED `737d70bf9331`; `dynare/` clean; no pin/wall/ratchet; 0 of 145 legs move | a move in `eps_pQ_nm` would mean the `res` path was not preserved — P1(b) failing by another route |

## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/pf_class_shocks_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐⭐ **MET, both forms** | (a) the `else` branch is the deleted line **verbatim** (12 insertions, 1 deletion); (b) the strong form — `eps_i` with **no** `a.shape` against an explicit `[1;0;…;0]`: `max\|diff\|` over 11 legs = **0.000e+00** exactly, relres and iter identical. Both branches genuinely exercised |
| P2+P3 | ⭐ **MET** | C2 STOPS FIRING: `max\|A−B\|` = **1.135e+00** where L44P measured exactly 0, so the shape reaches the solver. And `level` arm `eps_wdr`, checked on the **built `oo.exo_simul` column**: `max\|injected − a.shock\|` = **2.116e-16** across all 200 quarters |
| P4 | ⚠ **MEASURED: all CONVERGE** | `eps_ustar` A 7.310e-16, B 8.315e-16, `eps_pop_bar` B 6.939e-16, `eps_wdr` 3.638e-13, all iter 5; `eps_pop_bar` A skipped (structural-zero base) |
| P5+P6 | **MET** | `eps_pQ_nm` unchanged (iter 201, relres 2.301e-11); `mod_sha1` `737d70bf9331`; `dynare/` clean; both FX pins byte-identical; 0 of 145 legs move |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND.** Pins: none. **Settles:**
1. ⭐⭐ **THE L44P SHAPE-BLINDNESS IS REPAIRED, PROVABLY INERT ON ~50 CALL SITES.** P1(b) is the evidence
   that matters: an explicit Q1 shape and no shape give **bit-identical** paths, so the new branch and
   the old compute the same thing, not merely coexist.
2. ⚠ **THE PERMANENT ARMS CONVERGE — AND THAT IS ALL P4 SAYS.** ⛔ **A first draft claimed the
   convergence showed the terminal condition was not distorting the paths (citing `ln_C`/`ln_X` still
   rising at Q200). The verifier struck it, rightly:** `pf_solve_twin.m:196-200` pins `PE_{T+1}` =
   PESTAR — **an expectation term, never a level** — so nothing was pinned to a level and my evidence
   refutes a mechanism PESTAR does not have. Nor does convergence help: **a PF solve converges to
   whatever terminal it is given.** ⇒ **THE TERMINAL-MISMATCH QUESTION STAYS OPEN**: `PE_{T+1}` sits at
   the *no-shock* value while a permanent arm's host target drifts differently at T, and `pf_termpe.m`
   says a wrong terminal PE decays backward at `(1−ec)β` over 4–14 quarters — **visible inside the
   window**. Filed as row **`5.6d`** (solve each permanent arm at T and 2T, compare the T-window).
3. ⚠ **2 OF 11 LEGS ARE UNQUOTABLE (trap 4):** a "peak" at Q200 is the **window boundary**, not a turning point. The probe now flags every boundary peak per arm, so **row 5.2 cannot quote one as an extremum**. Not cured — the fix is a longer horizon, 5.2's call.
4. ⭐ **A STALE DISCLOSURE IN THIS ROW'S OWN FRESH REPORT** — the per-arm note still read "INJECTED as a Q1-only PF impulse … not cured" **after this row cured it**, minutes old. Corrected with `[superseded]`. ⚠ A disclosure is an assertion and rots like any other.
5. ⭐⭐⭐ **THE PATTERN, NOW THREE FOR THREE.** §1.-345 read an ordering as attribution; §1.-347 read a
   tautology as a measurement; this row read convergence as evidence about a terminal condition. Each
   time the *result* survived while the *framing* claimed more than the evidence could bear, and each
   time a fresh reader caught it. ⇒ **Name the mechanism a claim must rule out, then check the evidence
   can see that mechanism at all.**
⚠ **Token naming:** the report's `P2=FAIL` is **row 5.6's** P2 (`eps_pQ_nm` still stops at `maxit`), not this row's; EXPECTED-FAIL until settled. **Next:** `5.6b` (HY), `5.6d`, `4b-M1`, `3.8C`, `M10`.

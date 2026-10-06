<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-07 -->
# ROW 7 (ledger 5.6b) — THE HYBRID EXHIBIT GOES MULTI-SHOCK (probe-only)
Tag: L46P (PROBE-ONLY — no `.mod` change, no battery owed; the 4c-H1/L36P precedent)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 10cca76e
Files: dd_twin/probes/hyb_class_shocks_probe.m, dd_twin/probes/hyb_class_shocks_report.txt, research/model_build/dd_twin_port/lean/ROW_5.6b.md
Snapshot: research/model_build/dd_twin_port/lean/snap_5.6b/

## Object
The last piece §7.6(1) needs: R0 has the shock set, PF got it at §1.-347/-348, **HY has only `eps_i`**
(`hyb_monetary_irf.m` is 803 lines and hardcodes it). With this done, 5.2 waits only on `5.6d`.
**The 5.6c dividend, and why this row is small.** `pf_solve_ramp` reaches **`pf_solve_twin`** through
`pf_solve_pereq`, and HY maps through the **same `pf_map_twin`** as PF (`hyb_monetary_irf.m:181`) — so
§1.-348's optional `a.shape` **already reaches the HY solver**. This row asserts that rather than
assuming it (P2). No edit to `pf_solve_twin`, `pf_solve_ramp` or `pf_map_twin` is needed or made.
**Same design as 5.6: a NEW REPORTING-ONLY probe beside the walled exhibit**, which is wall-bearing
(eight sign legs, `fx_ok`, the terminal classification) and **WRITES two HY pin rows**. ⛔ **This probe
writes NO pin and adds NO wall.** ⚠ `consumption_joint_hyb.mod` is **generated and gitignored** — the
probe reads and compiles it, **never regenerates it**, and asserts it byte-unchanged.

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | ⭐ CONTROL: for `eps_i` the probe reproduces `hyb_monetary_irf_report.txt`'s own numbers on object-identical legs | different physics on the one shock that already has a walled HY exhibit ⇒ the generalisation is wrong, and nothing else in the report can be trusted |
| P2 | ⭐ the 5.6c shape reaches the HY solver **through `pf_solve_ramp`**: `eps_ustar` arm A and arm B **DIFFER** (`max\|A−B\|` > 0) | identical arms would mean the ramp path drops `a.shape` — §1.-347's collapse would be alive in HY while repaired in PF, the worst case because it would look fixed |
| P3 | ⛔ **NO pin written, NO wall added**: `fx_phase_pin.txt` and `fx_q1_pos_pin.txt` byte-identical, both `HY` rows untouched | the walled exhibit owns those rows; a probe that writes one has silently taken a wall |
| P4 | ⚠ **MEASURED, not predicted**: per-arm CONVERGED/REFUSED with relres under the HY regime | HY is a different regime with its own terminal handling — **a refusal is the finding, never cured** (clause 4) |
| P5 | `consumption_joint_hyb.mod` byte-identical across the run; `mod_sha1` `737d70bf9331`; `dynare/` clean; 0 of 145 legs move | the probe must consume the generated HY model, never re-mint it |
| P6 | ⚠ trap 4 carried forward: every leg whose argmax lands on the LAST quarter is flagged as a **window boundary, not a peak** | a boundary quoted as an extremum is what row 5.2 must not inherit |
## VERDICT — 2026-09-07 (numbers from `dd_twin/probes/hyb_class_shocks_report.txt`)
| # | MET? | evidence |
|---|---|---|
| P1 | ⭐ **MET** | worst \|diff\| **3.276e-05** < 1e-4 on four legs whose object-identity was **verified against `hyb_monetary_irf.m`'s source text**; `i_10y` and `yhat_au` **excluded with printed reasons** (×4 annualisation; different variable+transform). ⚠ the exclusions are conservative, not convenient — the excluded `i_10y` would have MATCHED at 4×0.101583 |
| P2 | ⭐ **MET** | `eps_ustar` A against B through `pf_solve_ramp`: `max\|A−B\|` = **1.142418**. §1.-348's `a.shape` survives the ramp path — asserted, not assumed |
| P3 | **MET** | `fx_phase_pin.txt` / `fx_q1_pos_pin.txt` git-clean entry to exit; the probe's only `fopen` is its report |
| P4 | ⚠ **MEASURED** | **9 CONVERGED, 1 REFUSED (`eps_c`), 1 SKIPPED** (`eps_pop_bar` A, structural-zero base) — see finding 3 |
| P5+P6 | **MET** | `consumption_joint_hyb.mod` hash `d953e60ac85b` entry = exit (never regenerated); `mod_sha1` `737d70bf9331`; `dynare/` clean; 0 of 145 legs move; trap-4 boundary peaks flagged per arm (`eps_tot_perm` 7 of 11) |

**Clause line:** clauses 1–5 **NOT MEASURED** (probe-only). ⚖ **LAND.** Pins: none. **Settles:**
1. ✅ **HY NOW HAS THE SHOCK SET, SO §7.6(1)'s "THREE REGIMES" EXISTS** — R0, PF (§1.-347/-348), HY (here). ⇒ **row 5.2 now waits only on `5.6d`.**
2. ⭐ **THE 5.6c REPAIR REACHES HY, AND THE ROW PROVES IT RATHER THAN ASSUMING IT.** `a.shape` was
   *expected* to carry down the ramp; P2 measures that it does (**1.142418**, against exactly 0 before
   5.6c) — and the arms share exo, impulse, guess and options, so only the shape differs. Had it not
   carried, §1.-347's collapse would be alive in HY while repaired in PF: **the worst case, because it
   would have looked fixed.**
3. ⚠ **NEW: `eps_c` REFUSES ON THE HY RAMP PATH** — STALLED then DIVERGED at rung **T=100**.
   ⛔ **A first draft called this "regime-specific, where it converges under PF". The verifier struck
   it and was right — the two solves are NOT like-for-like and the contrast confounds REGIME with
   SOLVER PATH:** PF ran ONE direct `pf_solve_twin(T=200)` warm-started from `oo0.endo_simul` with
   PESTAR fixed and `dynatol` stopping; HY ran `pf_solve_ramp`, which **discards `opt.guess`** and
   climbs rungs 50/100/150/200 through `pf_solve_pereq`. **The refusal is at a horizon PF never
   solved.** ⚠ Only one suspect is eliminated: `eps_c`'s two-pass normalisation leaves the sweep's only
   non-zero error (**0.414 %**), but it is **identical in the PF probe**, so it cannot distinguish
   them; **the ramp path is not eliminated and is exactly what differs.** ⇒ honest statement: *`eps_c`
   refuses on the HY ramp path; PF used a different path; the factor is unknown.* **What settles it**
   (filed `5.6e`): `eps_c` under HY via a direct `pf_solve_twin(200)`, or under PF via `pf_solve_ramp`.
4. ⚠ **A HARNESS TRAP FOR THE NEXT READER:** on a refused arm `pf_solve_ramp` returns `oo` at **the
   failed rung's shorter horizon**, not at T, so indexing `mlP+(1:T)` crashes. Guarded by reporting
   REFUSED and skipping that arm's legs — clause 4 applied to the probe's own code.
5. ⭐⭐⭐ **FOURTH FRAMING OVER-CLAIM, HUNTED ON PURPOSE.** The verifier brief named the three prior instances and asked for a fourth; it found one. **Pre-tasking a fresh reader to look for the pattern works** — do it on every row from here.
**Next:** `5.6d` (then 5.2 unblocks), `5.6e`, `4b-M1`, `3.8C`, `M10`; `eps_pQ_nm`/PF still open.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: edb52c32cefd (pre-build) | repo-head: 3f49b2e2 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# ROW B2a — THE CONSUMPTION LITERAL `AU_PV_YH` ALONE READS THE INSULATED BELIEF STATES (a LIVE change to a landed row)
Tag: L67A (L66A is ROW_B2.md's declared, never-minted tag)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/blocks/consumption.mod, dd_twin/blocks/consumption.m, dd_twin/blocks/belief_state_arrival.m, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_B2a.py, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/simulation/estimation/consumption/model.inc, dd_twin/simulation/estimation/consumption/exogenous.inc
Snapshot: research/model_build/dd_twin_port/lean/snap_B2a/
## Object
Row B2 (§1.-392) reverted: its two split dry runs put 3 of 4 kills and clause 2 on the WAGE literal alone and measured the
CONSUMPTION literal alone clean. `apply_B2a.py` applies **exactly apply_B2.py's consumption-side edits, imported, not
re-typed** (6 anchors): `AU_PV_YH`'s eleven belief slots read `AU_BS_*`, coefficients and bridges byte-identical, the
realised `AU_YH_RATIO`/`AU_DPCOM` terms live; the zero histories move above `AU_PV_YH`'s (ruling **R31**). `AU_PV_U` stays on
live states — the wage-curve substitution stands, disclosed, until the FX legs it compensates for exist. Stage 8a / T16's
landed claim *"the states read are LIVE, not belief — inherited"* is removed for this literal. Not Phase 3's budget.
**Evidence the predictions stand on:** B2's split A (`ROW_B2_evidence/splitA_stdout.txt`, `splitA_diff_legs.txt`) — the same
edits, same harness. A full battery has never run on them.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | 386 / 134 / 738 unchanged, `mod_sha1` moves; PILOT ALL PASS with C-T16b/e re-pointed ⇒ an abort names a broken history |
| P2 | ⭐ clause 3: **no kill, 0 flips** (split A); every consumption leg within **±5 %** of HEAD (split A max 3.6 %, `eps_tot_perm`); `eps_i` CPI within ±1 % |
| P3 | clause 2: TOTALGAP **103**, INSIDE **22**; Check Z **42** — the one new finding is S7's FRAGILE `eps_wdr/dwelling_investment_pct` crossing into the knife-edge band (ratio 0.895 → ~0.953), adjudicated by a re-note in the landing commit, never silently |
| P4 | clause 1: `fx_ok` ×3 TRUE, `FX_Q1_POS_PIN` as `L65B` (Q1 is lag-proof); ⚠ **named risk: PF `fx_phase` ratio 0.0143 vs tol 0.02** (the least headroom of the six FX walls); PF phase-2, BGP walls pass |
| P5 | history probe (R31's ground, re-measured on this build): consumption IRF dependence ≤ 5.2e-3, CPI ≤ 2.1e-2 on responses ~1e-4 ⇒ larger means R31's ground is weaker for B2a than B2 measured |
| P6 | T6 median within ±0.005 of 0.3229 (R29, quoted) |
## Controls — each with what would make it fire
- **C1** `ROW_B2_evidence/b2_literal_check.py` restricted to `AU_PV_YH` (block and `--joint`): eleven slots renamed with
  HEAD's exact coefficient, realised terms unchanged; and `AU_PV_U` byte-identical to HEAD (fires if the wage literal moved).
- **C2** consumption.m's C-T16b (coefficients re-derived from the belief VAR) and C-T16e (history = the `.mod`'s own terms,
  now on `AU_BS_*`), each an assert in the pilot.
- **C3** the history probe's own C1 (the displaced start reached the model).
## Kill clauses
Clause 1 · 2 · 3 · 4 · 5. Revert: file copy from `snap_B2a/`.
## VERDICT — battery `L67A` (dry run first, 164 s: clause 3 PASS; battery vs dry-run CSV compared equal by `cmp` before the dry-run copy was pruned — not archived); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B2a_evidence/`
| # | MET? + evidence |
|---|---|
| P1 | **MET** — `endo 386 (aux 66) \| exo 134 \| param 738 \| mod_sha1 3f741049191c`; PILOT ALL PASS, C-T16b 4.90e-13, C-T16e and the history line printed (`L67A_pilot.log:632-634`) |
| P2 | **MET** — clause 3 PASS, no `t1b` change, no argmax flip; consumption legs max 3.63 % (`eps_tot_perm` +0.2673 → +0.2576); `eps_i` CPI +0.043 % / +0.049 % |
| P3 | **MET** — TOTALGAP 103, INSIDE 22; Check Z 42 → **41** after the S7 re-note in `equivalence_pin.txt` (`eps_wdr/dwelling_investment_pct` DORMANT → ACTIVE, ratio 0.948608 → 0.952966, sign −, argmax unchanged; its ratio/sign fields were already stale at 0.894794/+) |
| P4 | **MET on every wall; MISS AS WRITTEN on HY's pin state** — `fx_ok` ×3 TRUE; R0 `FX_Q1_POS_PIN` HOLDS; PF "RE-PIN candidate" as at HEAD; ⚠ **HY moved HOLDS → "RE-PIN candidate"** (−3.455935e-02 → −3.457877e-02, a stronger impact appreciation, not rewritten, not a breach) — Q1 is lag-proof in R0 but not in the forward HY regime, which P4 did not say; `fx_phase` PF 0.014279 (tol 0.02), HY 0.244447 (pin 0.243354 ± 0.02) HOLD; PF phase-2, BGP walls PASS. ⚠ HY's two **C-H2** lines (pin field == printed measurement) went true → **false** (`hyb_monetary_irf_report.txt:137,147`) — they gate nothing (only C-H10 voids, true), but the HY `fx_phase` rise (+0.0011, mechanism `[inferred]`: the consumption response feeds the forward FX path) is UPWARD, which the NO-GROW ratchet's writer refuses (`repin_hy_row.m` R3), so that C-H2 prints false on every later battery until ruled; the HY `fx_q1` re-pin (a tightening) is owed to an armed run |
| P5 | **MET** — history-probe worst **6.31e-05** (B2 with the wage literal: 2.05e-2) — R31's ground is far stronger for this literal |
| P6 | **MET** — T6 median **0.327** (0.3229 at HEAD, +0.004, inside ±0.005; generator run to scratch) |
**Controls.** C1 ✅ `b2a_literal_check_output.txt` (block and `--joint`: eleven slots exact, `AU_PV_U` identical to HEAD) · C2 ✅
(pilot asserts) · C3 ✅ (history probe C1: the displaced start reached the model, 3.9e-1).
**Guards (`L67A_guards.log`):** as `L65B` except Check Z (paid, P3), Check O FAIL → PASS (L65B's sweep ran before its token), Check Q 6 → 5
hard-stale / 27 → 28 drift-only (the model moved), and **Check U FAIL** on four prose numbers the model move made stale — `README.md` §6.2 (business inv −2.1377 → −2.1378,
GDP −0.4217 → −0.4172) and `S02_overview.tex` (pop multiplier 0.797 → 0.798, sector VA 0.0079 → 0.0078) — restated; U PASS.
`coverage_map_pin.txt`'s `pv_yh` "SECOND REASON … LIVE states" sentence marked `[superseded]` (row stays PARTIAL on `pi_m`, `piQ`; `b_g_gap` inert).
⚠ **Not in the header, corrected here:** `Files:` omits `README.md`, `S02_overview.tex`, `equivalence_pin.txt`, `coverage_map_pin.txt`
(post-battery restatements/re-notes), `ROW_B2_evidence/b2_literal_check.py` (`--only`), and `consumption/endogenous.inc` (seven
core names `AU_PV_YH` no longer reads left it; the picked `pe_*` lines still read them; joint model unaffected; snapshot added).
**Clause line:** 1 PASS · 2 PASS (S7 adjudicated) · 3 PASS · 4 clean · 5 Check H PASS. ⚖ **LAND.** `AU_PV_U` stays on live states.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: f0d889d0778b (pre-build) | repo-head: 1654160e | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# ROW B1 — PRODUCTION'S 12 INSULATED BELIEF LAWS AS JOINT-MODEL STATES, READ BY NOTHING (a null by construction)
Tag: L64A (L63A is ROW_3.2.md's declared, never-minted tag — skipped so no token is ambiguous)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/aux/make_belief_core.py, dd_twin/blocks/belief_state_decl.inc, dd_twin/blocks/belief_state_eqns.inc, dd_twin/blocks/belief_state_arrival.m, dd_twin/blocks/consumption.mod, dd_twin/blocks/consumption.m, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/simulation/estimation/consumption/endogenous.inc, dd_twin/simulation/estimation/consumption/exogenous.inc, dd_twin/simulation/estimation/consumption/model.inc
Snapshot: research/model_build/dd_twin_port/lean/snap_B1/
## Object
Scope memo §3 option 1, first row (`SCOPE_BELIEF_STATES_2026-09-11.md`; BS1 §1.-389). `make_belief_core.py` now also emits
`belief_state_{decl,eqns}.inc`: production's 12 `b_*` laws (`au_pac.mod:2074-2110`) as `AU_BS_*`, each in the belief
core's unit class (so a later literal re-point is a pure rename), coefficients as **literals** (the compiled values,
`repr`), realised inputs on the twin's **live** `AU_DPCOM`/`AU_PI_M`/`AU_PIBAR`; `piQ`'s α_pc = −0.0002 leg dropped (DATA);
each law owns a `res_bs_*` (four have no production innovation — never fired). `consumption.mod` includes both files;
`consumption.m` cherrypicks the 12, asserts arrival (C2), sets **zero** histories. **Nothing reads `AU_BS_*`.**
⚠ **Two facts in the session prompt are corrected here, before any run:** (i) the "§1.-305 floor, 0.46 on `AU_E_L`" was
**RETRACTED** the same day (a `dynare()` tolerance reset): two compiles are bit-identical, a null edit 3.9e-13, a
`dynatol.f` jitter 2.0e-05 @Q200 — that jitter is this row's floor; (ii) "param unchanged" holds only because the laws
are literals (the joint model carries 5 `bc_*`, not the ~30 these laws use).
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | export: endo **374 → 386** (aux 66), exo **122 → 134**, param **738** unchanged; `mod_sha1` moves ⇒ other counts = an unnamed declaration or a `bc_*` leak |
| P2 | PILOT GATE ALL PASS; `C-B1 ARRIVAL` printed in the pilot log ⇒ a pilot abort names the history or cherrypick defect |
| P3 | ⭐ **THE NULL:** every scored leg of `equivalence_legs.csv` (and `biphasic_legs.csv`) moves by **≤ 1e-9** (predicted: the added laws are block-recursive and linear) ⇒ 1e-9 < \|Δ\| ≤ 2.0e-05·max(1,\|twin\|) falsifies P3 but keeps the null inside the measured floor; **> that ⇒ STOP (§6: B1 is not a null)** |
| P4 | clause 3: no kill, 0 sign flips; TOTALGAP **103**, INSIDE **22**, Check Z **41** — all exact; T6 median **0.3229** |
| P5 | clause 1 as `L62A`: `fx_ok` ×3 TRUE, `fx_phase` ×3 HOLD, `FX_Q1_POS_PIN` HOLDS ×3, PF phase-2 PASS, BGP walls PASS, no `pf_termpe` refusal |
| P6 | guards as HEAD's except those a new `mod_sha1` moves (named at the sweep). ⚠ **Correcting prompt §2.5: X-S2 will NOT list `AU_BS_*`** — it strips `@#` lines (`check_twin_structure.py:189`) so it cannot see included names, and each state is read by its own law. Check S is blind to includes too |
## Controls — each with what would make it fire
- **C1** `ROW_B1_evidence/b1_check.py [--joint] --negative`: each law's coefficients, evaluated (linear), equal
  production's SIGNED slot for slot after the class bridges (32 nonzero slots; the two production zeros `a2_i`, `psi_qm`
  zero on both sides); the only differences allowed are the `piQ` slot and `pibar_au`'s α_pc share; `--joint` re-reads
  the aggregated `.mod` and asserts 12 `AU_BS_*` endogenous, 0 varexo, 12 `res_bs_*`. **Negative:** a planted missing
  `/100` on `AU_BS_YHAT_NM`'s `yhat_us` leg must be reported (pre-run: FIRED).
- **C2** `belief_state_arrival.m` (tag + LHS + `endogenous.inc`; expected set from the DECLARATION file). **Negative:**
  after the battery, a scratch `cherrypick()` without `AU_BS_U_GAP` — whose NAME survives in `AU_BS_I_GAP`'s law, so a
  name test would pass — must make it raise.
- **C3 NULL:** `ROW_B1_evidence/b1_null.py` — max \|Δtwin\| over every leg of both CSVs vs HEAD, and every verdict.
## Kill clauses
Clause 1 (PILOT, BGP, `fx_ok` ×3, `fx_phase` ×3, PF solvability, `pf_termpe`, identities) · 2 · 3 (`clause3_scan.py`) ·
4 · 5. Row-specific STOP: C3 beyond the floor. Revert: file copy from `snap_B1/` + rm of the three new files.
## VERDICT — battery `L64A` (dry run first, 155 s: clause 3 PASS, both CSVs byte-identical); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_B1_evidence/`
| # | MET? + evidence |
|---|---|
| P1 | **MET** — `endo 386 (aux 66) \| exo 134 \| param 738 \| mod_sha1 edb52c32cefd` (`L64A.done`); was 374/122/738 `f0d889d0778b` |
| P2 | **MET** — PILOT GATE ALL PASS; `C-B1 ARRIVAL` and the zero-history line printed (`dryrun/pilot.log:650-651`); WALL 1 worst 6.523e-08 = HEAD's |
| P3 | **MET, exactly** — `b1_null.py`: 3264 numeric fields, worst \|d\| **0.000e+00**, 0 text changes; `diff_legs.py` IDENTICAL (145 legs). Report-level numbers that moved: `pf_phase2_report.txt:275` LEG C (a report-only T=200 vs T=400 horizon comparison) 7.161e-13 → 1.003e-12 and its horizon-step table, at float order; `pf_phase0` moved only in stamps/counts/wall time. ⚠ `hyb_monetary_irf_report.txt` gained a 7-line FX Q1 DECOMPOSITION block + one reworded R0/PF line — **not B1's:** the instrument row 3.2 committed (b648ad50) ran in a battery for the first time; its numbers equal `ROW_3_2_evidence/M0_hyb_monetary_irf_report_HEAD_model.txt:92-93` |
| P4 | **MET** — clause 3 PASS (0 flips); TOTALGAP 103, INSIDE 22, Check Z 41; T6 **median 0.323 (×1.38)**, the generator run to scratch on the battery's CSV (`magnitude_scope_B1_scratch.txt`), identical to HEAD's report bar stamps |
| P5 | **MISS AS WRITTEN, clause 1 unaffected** — "`FX_Q1_POS_PIN` HOLDS ×3" misread HEAD: PF reads "RE-PIN candidate" (`pf_monetary_irf_report.txt:69`) at HEAD AND here, not rewritten; R0/HY HOLD. `fx_ok` TRUE ×3; `FX_PHASE_PIN` HOLDS ×3; PF phase-2 PASS; BGP walls PASS; no pin moved; `pf_termpe` lines identical to HEAD (its only `REFUSED` is the trend-off NEGATIVE CONTROL's, `pf_phase2_report.txt:131-133`, by design) |
| P6 | **MET, one guard moved and was paid** — sweep = HEAD's except **Check U FAIL**: `S02_overview.tex:359-360` quoted the twin triple 374/308/122 → restated 386/320/134 (Check U PASS; Check I PASS, 4 twin-scoped claims). X-S2 held at 0 and did **not** list `AU_BS_*`, as re-predicted |
**Controls.** C1 ✅ `b1_check.py --joint --negative`: of 32 nonzero slots, **30 equal SIGNED + the 2 declared** (`piQ` 0 vs −0.0002,
`pibar_au` −0.0193 vs −0.0191), in the generated `.inc` AND the aggregated `.mod`; 12 `AU_BS_*` endogenous, 0 varexo,
12 `res_bs_*`; the planted `/100` FIRED. C2 ✅ `b1_c2_negative.m` through Dynare's own `cherrypick()`: full list PASSES, list
without `AU_BS_U_GAP` RAISES — and the dropped file still carries the NAME (in `AU_BS_I_GAP`) **and lists it in `endogenous.inc`**,
so neither a name test nor the endogenous list could have seen it; only the tag/LHS legs do. First trial aborted (cherrypicking
the PAC host needs `M_.pac` from a full block run) → list narrowed to the 12 tags, said in the script. C3 ✅ (P3).
⚠ **Not in the header, corrected here:** `Files:` omits `documentation/rdp/sections/S02_overview.tex` (the Check U restatement
prompt §2.5 named) — `check_stage` post-battery fails S1 on exactly that one file.
⚖ **Verifier note (a) checked against the code and NOT upheld:** `AU_PQ` is `au_cpi` (`build_dbase.m:186`) and `diff(log(AU_PQ)) = AU_PI_AU/100
+ res` with `AU_PI_AU` the CPI composite (joint `:2412`, `:2484`), so live `AU_PIBAR` blends lagged CPI inflation as production's `pibar_au` blends `pi_au(-1)`. Note (b) stands: `psi_qm = 0`, so only `AU_BS_PI_GAP` reads live `AU_DPCOM`.
**Clause line:** 1 PASS · 2 PASS · 3 PASS · 4 clean · 5 Check H PASS. ⚖ **LAND.** Nothing reads `AU_BS_*`; B1b fires them, B2 reads them.

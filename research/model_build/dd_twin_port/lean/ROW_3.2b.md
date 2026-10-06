<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c (pre-build) | repo-head: d90b909d | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# ROW 3.2b — ROW 3.2 RE-BUILT ON THE INSULATED BELIEF STATES (Phase 3's LAST revert)
Tag: L68A (armed `DD_TWIN_REPIN_RULED="R25a:fx_q1_pos_pin.txt,R30:fx_q1_pos_pin.txt"`)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/blocks/financial.mod, dd_twin/blocks/financial.m, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_3_2b.py, dd_twin/probes/w32b_uip_probe.m, dd_twin/probes/run_w32b_uip_probe.m, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/simulation/estimation/financial/model.inc, dd_twin/simulation/estimation/financial/endogenous.inc, dd_twin/simulation/estimation/financial/exogenous.inc, dd_twin/simulation/estimation/financial/parameter-values.inc, dd_twin/aux/fx_q1_pos_pin.txt
Snapshot: research/model_build/dd_twin_port/lean/snap_3.2b/
## Object
`apply_3_2b.py` = `apply_3_2.py` (§1.-386) with the literal's eleven BELIEF slots on `AU_BS_*` (B1/B1b/B2a), the realised
`(AU_I_US−AU_IBAR_US)`, `AU_PI_US_GAP`, `AU_PI_M`, `AU_DPCOM` live; `AU_S_GAP`'s UIP leg `−au_s_uip*AU_I10Y_GAP` → `−au_s_uip*(100*AU_PV_I_UIP)`,
`au_s_uip` PORTED 0.0185; history C3's floor re-derived for zero belief histories (1e-4; ceiling 6 unchanged).
⛔ **PRE-REGISTERED BEFORE ANY RUN: a dry-run clause-3 KILL is Phase 3's revert #3 — it re-parks Phase 3 and the completion
workflow goes to its Exit with a finding** (`WORKFLOW_dd_twin_COMPLETION_2026-09-08.md` Tier 3).
**Pre-registration measurement** (`ROW_3_2b_evidence/b32b_openloop_output.txt`; open-loop on the landed B2a model, C1 1.7e-15):
the method reproduces 3.2's own CLOSED-loop RER at the certified quarter on every leg within 1–10 % (`eps_i` −0.524 vs −0.514,
`eps_g` +0.0524 vs +0.0537, `eps_ustar` +0.200 vs +0.190, `eps_pop_bar` +0.183 vs +0.173) — so its 3.2b column is a forecast:
`eps_g` −0.00075 (the M11 kill gone), `eps_i` −0.481 (36 % of cert), but ⛔ `eps_ustar` **−0.0007** and `eps_pop_bar` **−0.0001**
against HEAD's +0.0268/+0.0262: the belief literal replaces the 10y shortcut that carries their right sign, and belief states
barely move on permanent supply shocks — production carries those legs by `alpha_s_nfa` (3.7), which the twin lacks.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | 386 → **387** endo (`AU_PV_I_UIP`), exo 134, param 738 (`au_s_uip` re-valued, not added); PILOT ALL PASS, financial C1–C7/C13b/C16 ⇒ an abort names a construction defect |
| P2 | ⭐ `eps_i/RER` **−0.48 ± 0.05 @Q7–Q9** (was −0.128; 3.2 gave −0.526) ⇒ near −0.13: the belief rate path is not reaching the literal |
| P3 | `eps_g/RER` at Q17 within **±0.005** of HEAD's −0.0007 (t1b 1 → 1 or a knife-edge both < 1e-2); `eps_g/exports_pct` and `eps_pibar_au/exports_pct` NOT killed (3.2's two other kills rode the same u_gap overshoot `[inferred]`) |
| P4 | ⛔ **NAMED KILL RISK, ~even odds:** `eps_ustar/RER` −0.0007 ± 0.002 and `eps_pop_bar/RER` −0.0001 ± 0.002 at their certified quarters (HEAD +0.027 each, t1b 1): a sign below zero is a clause-3 KILL (\|before\| > 1e-2, no exemption) |
| P5 | clause 2: TOTALGAP ≤ 103, INSIDE ≥ 22 (leavers named) |
| P6 | clause 1 (battery only): R0/PF `FX_Q1_POS_PIN` BREACH at the price leg alone → re-pinned under R25a, HY under R30, each once; `fx_ok` ×3 TRUE; ⚠ `fx_phase` ×3 **unarmed** — HY (0.244 vs 0.243 ± 0.02) and PF (0.014 vs tol 0.02) are the named risks |
## Controls — each with what would make it fire
- **C1** `w32b_uip_probe.m` via `--probe` (eps_g, eps_i, eps_pibar_au): the PARSED literal reproduces the compiled `AU_PV_I_UIP`
  (< 1e-10) and the `AU_S_GAP` legs sum to dS (< 1e-10) — fires on a term the parse or the leg list misses.
- **C2** financial.m's own asserts (C2 law sweep, C3 band, C4 finite, C7 the five bridges now on `AU_BS_*`, C13b, C16).
- **C3** `repin_ruled_row.m` refuses anything outside its token (its 18/18 control stands, row 3.2); stamped once per regime.
## Kill clauses
Clause 1 · 2 · 3 · 4 · 5. Revert: file copy from `snap_3.2b/`; the w32b probe kept as instrument, declared.
## VERDICT — the dry run (`--probe run_w32b_uip_probe.m`, 199 s); NO battery spent (`L68A` unused, R25a/R30 unspent); evidence `ROW_3_2b_evidence/`
| # | MET? + evidence |
|---|---|
| P1 | **MET (pilot)** — 387 endo / 134 exo (`dryrun/pilot.log:6115`); PILOT ALL PASS; financial C1–C7, C13b, C16 printed; C3's re-derived floor was needed (sd 0.0026, below 3.2's old 0.05) |
| P2 | **MET** — `eps_i/RER` **−0.480 @Q8**, argmax −0.493 @Q7 (was −0.128; 36 % of cert); the probe: `AU_BS_I_GAP(-1)` carries 110 % of dS @Q7 |
| P3 | **MET** — `eps_g/RER` −0.00070 → −0.00076 @Q17 (t1b 1 → 1); `eps_g/exports_pct` 0 → 0, `eps_pibar_au/exports_pct` 1 → 1: **all three of 3.2's kills are gone**; the eps_g split @Q17 is 66 % price leg, 18 % `AU_BS_I_GAP` |
| P4 | ⛔ **MET — THE NAMED KILL, BOTH LEGS:** `eps_ustar/RER` +0.02676 → **−0.00061** @Q10 and `eps_pop_bar/RER` +0.02615 → **−0.000083** @Q11, t1b 1 → 0, \|before\| > 1e-2 ⇒ **CLAUSE-3 KILL (2)**; argmaxes +0.0029/+0.0027 @Q19 keep the certified sign |
| P5 | **MET** — TOTALGAP 103 (DEFECT 41 → 39, UNPORTED 62 → 64), INSIDE 22; Check Z 41 → 40 · P6 **NOT MEASURED** (no battery) |
**Controls.** C1 ✅ probe C1 ≤ 2.8e-17, C2 ≤ 5.7e-16 on all six shocks run (`dryrun/` and `diag/` reports). C2 ✅ (pilot). C3 not exercised (no battery).
⚠ **An instrument finding, display only:** `clause3_scan.py` prints `twin_at_cert_peak` through string slices — `[:12]` in the kill
row (`:288`), `[:11]` in the watch row (`:323`) and the knife-edge text (`:187`) — so a value in scientific notation loses its
exponent: `eps_pop_bar/RER` printed **−8.311425917** is **−8.31e-05** (`biphasic_legs.csv`; `eps_c/RER`'s "−2.33" is −2.33e-05).
The kill logic reads the CSV's `t1b_sign_ok` and the full float and is unaffected. Not listed above: two TOWARD moves
(`eps_wdr/RER` t1b 0 → 1, `eps_c/RER` argmax). `apply_3_2b.py`'s C3 comment "~300x below" is wrong as run: sd 0.0026 is 26× the 1e-4 floor.
⭐⭐⭐ **WHAT THIS SETTLES.** Reading the belief states removes the realised-for-belief substitution M11 found — the `eps_g` kills
go — and keeps the payload. What kills now is the **other** half of the swap: the retired shortcut `−au_s_uip·AU_I10Y_GAP` was the
only term giving the permanent-supply RER legs their certified sign (HEAD @Q10 `eps_ustar`: dS +0.02676 = shortcut +0.02793 + price
−0.00117, ToT/`s_bar` 0; `eps_pop_bar` @Q11: +0.02615 = +0.02688 − 0.00073 — `b32b_openloop_paths.csv`); the belief states barely move on
those shocks, and production carries them through `alpha_s_nfa` (ledger row 3.7: 77–82 % of its certified depreciation) — a leg the
twin lacks. The pre-registration forecast (open-loop, calibrated to 1–10 % on 3.2's own closed loop) called both values to ±0.001.
**Clause line:** 1 NOT MEASURED (pilot PASS) · 2 PASS · 3 **TRIPPED (2)** · 4 clean · 5 not measured. ⚖ **REVERT — PHASE 3's REVERT #3,
as pre-registered: Phase 3 RE-PARKS and the completion workflow goes to its Exit.** `financial.mod`/`.m` restored from `snap_3.2b/`
(== HEAD); the `w32b` probe kept as instrument. Filed for the principal: 3.2b re-lands only once these two legs do not flip. The R8 route is measured-refused (§1.-344: 0 of 2
eligible; HEAD today 71 %/80 % of certified); that porting 3.7 (NFA) suffices in the twin is `[inferred]`, unmeasured (M4: 6.6/9.9 % of L35B's gap).

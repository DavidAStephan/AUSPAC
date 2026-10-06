<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: edb52c32cefd (pre-build) | repo-head: d6a41254 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-11 -->
# ROW B2 — RE-POINT THE TWO LANDED PV LITERALS ONTO THE INSULATED BELIEF STATES (a LIVE change to landed rows)
Tag: L66A
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 2e6547d5fb1a
Files: dd_twin/blocks/consumption.mod, dd_twin/blocks/consumption.m, dd_twin/blocks/wages.mod, dd_twin/blocks/wages.m, dd_twin/blocks/belief_state_arrival.m, dd_twin/probes/b2_history_probe.m, dd_twin/probes/run_b2_history_probe.m, research/model_build/dd_twin_port/ecb_ladder_2026-09-02/apply_B2.py, dd_twin/model/consumption_joint.mod, dd_twin/model/consumption_joint_pf.mod, dd_twin/model/consumption_joint_mce.mod, dd_twin/simulation/estimation/consumption/model.inc, dd_twin/simulation/estimation/consumption/exogenous.inc, dd_twin/simulation/estimation/wages/model.inc, dd_twin/simulation/estimation/wages/exogenous.inc, dd_twin/simulation/estimation/wages/endogenous.inc
Snapshot: research/model_build/dd_twin_port/lean/snap_B2/
## Object
`apply_B2.py` (11 anchors): `AU_PV_YH` (→ `AU_HH_TARGET_LIVE`; landed at stage 8a/T16) and `AU_PV_U` (→ the wage curve;
landed at 4a-B3/`L37C`) read each of their eleven BELIEF slots from `AU_BS_*` — a pure rename, coefficients and bridges
byte-identical; the REALISED terms production itself reads stay live (`AU_YH_RATIO`, `AU_DPCOM`, `AU_PI_M`). Histories move
ABOVE `AU_PV_YH`'s (zero: the certificate's construction, B1b); `wages.mod` swaps the eleven now-unread live varexo for
`AU_BS_*`. **What the landed rows claimed and what changes:** both literals' own comments and `coverage_map_pin.txt`
said *"the states read are LIVE, not belief — inherited, not introduced"* — true until B1; B2 removes it (both rows stay
PARTIAL on `piQ`). ⚖ **Budget:** not a Phase-3 FX row, so Phase 3's three-revert count does not move; a revert is budgeted.
**Pre-registration measurement** (`ROW_B2_evidence/b2_openloop_output.txt`, open-loop on the landed B1b model, C1 3.8e-18):
the consumption-target change is ≤ 0.039 % (100·log) on every shock against consumption peaks 0.17–1.94 %; the WAGE curve loses its
realised-slack drive on every non-monetary shock — live −κ·ΔPV_U up to 0.19 %/q (`eps_ustar`, `eps_pop_bar` @Q2), 0.08
(`eps_s`), 0.049 (`eps_c`), 0.026 (`eps_pibar_au`), 0.025 (`eps_g`) → ≈ 0 on belief; only `eps_i` keeps it (−0.085 vs −0.101:
the belief rate is fired). ⚠ Open-loop cannot see the closed-loop response.
## Predictions
| # | prediction (band); ⇒ what else would produce it |
|---|---|
| P1 | 386 / 134 / 738 unchanged; `mod_sha1` moves; PILOT ALL PASS with C-T16b/e and wages C1–C7/C5b re-pointed ⇒ an abort names a broken history/control |
| P2 | ⭐ **mechanism:** `eps_ustar` and `eps_pop_bar` CPI legs (cert ≈ +0.001, twin −0.08/−0.28, CERT-NEGLIGIBLE) shrink by **≥ 50 %** in \|twin\| ⇒ less means another channel drives them |
| P3 | `eps_i` legs move least: consumption and both CPI legs within **±15 %** of HEAD ⇒ more means the belief rate path is not what the literal carried |
| P4 | every t1b = 1 consumption leg keeps its sign; \|Δ\| ≤ 25 % of HEAD's twin value |
| P5 | clause 3: **no kill.** Named risks, `--watch`ed: `eps_g/cpi_inflation_yy_pp` (tcp −0.056), `eps_s/consumption_pct` (−0.055), `eps_wdr/unemployment_rate_pp` (−0.017), `eps_g/real_exchange_rate_pct` (−0.0007: knife-edge if it stays < 1e-2), `eps_pibar_au/cpi_inflation_qtr_pp` (+0.165) |
| P6 | clause 2: TOTALGAP ≤ 103, INSIDE ≥ 22 (INSIDE leavers named); Check Z not grown unadjudicated; T6 median quoted |
| P7 | clause 1: `fx_ok` ×3, `fx_phase` ×3, `FX_Q1_POS_PIN` as `L65B` (Q1 is lag-proof; `fx_phase` rides inflation via `au_s_pi`); PF phase-2, BGP pass |
| P8 | history probe: worst relative dependence of the eps_i/c/g/s/ustar IRFs on a one-s.d. `AU_BS_*` start **< 1e-2** ⇒ ≥ 1e-2: zeros are material, a construction ruling is owed before landing |
## Controls — each with what would make it fire
- **C1** `b2_literal_check.py [--joint] --negative`: HEAD vs working, evaluated — eleven slots renamed with HEAD's exact
  coefficient, realised terms unchanged, no live belief slot left; negative: one slot planted LIVE must be reported.
- **C2** the in-block controls re-pointed, not relaxed: consumption C-T16b/C-T16e (coefficients re-derived from the belief
  VAR, history built from the same terms the `.mod` runs), wages C2/C5b/C7 (law sweep, literals by name, bridges on `AU_BS_*`).
- **C3** `b2_history_probe.m` via `--probe`: its C1 (the displaced start reached the model) must PASS or P8 is vacuous.
## Kill clauses
Clause 1 · 2 · 3 · 4 · 5. Revert: file copy from `snap_B2/` (+ rm of the two new probe files unless kept as instrument).
## VERDICT — the dry run (`clause3_dryrun.sh --probe run_b2_history_probe.m`, 169 s); NO battery spent (`L66A` unused); evidence `ROW_B2_evidence/`
| # | MET? + evidence |
|---|---|
| P1 | **MET (pilot)** — PILOT GATE ALL PASS with C-T16b/e and wages C1–C7/C5b re-pointed; scored `.mod` 3e234ec6571a |
| P2 | **MET** — `eps_ustar`/`eps_pop_bar` CPI legs collapse 80–90 % and cross TOWARD the certificate (qtr −0.086 → +0.017, −0.081 → +0.016; y/y −0.297 → +0.030, −0.278 → +0.029; cert +0.001…+0.004) |
| P3 | **MISS** — `eps_i` consumption shrinks 2.6 %, but both CPI legs shrink 17.6 % / 17.2 % in \|twin\| (band ±15 %) |
| P4 | **MISS** — `eps_s/consumption_pct` flips at its certified quarter (−0.0553 → +0.0033); others ≤ 9.9 % |
| P5 | ⛔ **FALSIFIED — CLAUSE-3 KILL (4)**: `eps_g/cpi_inflation_yy_pp` (INVERTED, −0.0562 → +0.0015) and `eps_s/consumption_pct` (both NAMED), `eps_c/govt_consumption_pct` (−0.0138 → +0.0030) and `eps_c/govt_investment_pct` (−0.0156 → +0.0035) (NOT named); `eps_g/RER` knife-edge (−0.00072 → +0.00014, both < 1e-2, not a kill) |
| P6 | ⛔ **clause 2 TRIPPED** — TOTALGAP 103 → 107, INSIDE 22 → 18 (leavers `eps_g/business_investment`, `eps_pop_bar/dwelling_investment`, `eps_s/govt_consumption`, `eps_s/govt_investment`); Check Z 41 → 49 |
| P7 | **NOT MEASURED** (no battery) · P8 **MISS** — worst relative dependence **2.05e-2** (> 1e-2), on `eps_c`'s CPI IRF whose own size is 1.6e-4 (absolute 3.3e-6); consumption ≤ 5.2e-3 |
⭐⭐⭐ **THE KILL IS ATTRIBUTED, BY MEASUREMENT (two diagnostic dry runs, same harness):** **A** — `AU_PV_YH` re-pointed ALONE:
clause 3 **PASS**, 0 flips, TOTALGAP 103 / INSIDE 22, consumption legs ≤ 3.6 %, `eps_i` CPI 0.0 %; Check Z +1 (S7: FRAGILE
`eps_wdr/dwelling_investment_pct` marked DORMANT at live ratio 0.953 — informational, a re-note). **B** — `AU_PV_U` ALONE: KILL (3)
= both `eps_c` govt legs and `eps_g/cpi_yy`, TOTALGAP 107 / INSIDE 18. `eps_s/consumption_pct` is a CONJUNCTION: −0.0553 → −0.0370
(A) / −0.0148 (B) / +0.0033 (both), near-additive, B ~69 % of the move. ⇒ the WAGE literal ALONE carries 3 of the 4 kills and
clause 2; the 4th needs both. Its first-round change is the removed
realised-slack drive (open-loop, above). Why that drive propped those signs up is `[inferred]`: on `eps_g` production's CPI
falls with an appreciation the twin does not have (M12: RLONG/UIP/NFA legs absent), so the slack channel was compensating.
**Clause line:** 1 NOT MEASURED (pilot PASS) · 2 TRIPPED · 3 TRIPPED (4) · 4 clean · 5 not measured. ⚖ **REVERT** (file copy from
`snap_B2/`; the two history-probe files kept as instrument). Not Phase 3's budget. **NEXT: row B2a — `AU_PV_YH` alone, measured clean.**

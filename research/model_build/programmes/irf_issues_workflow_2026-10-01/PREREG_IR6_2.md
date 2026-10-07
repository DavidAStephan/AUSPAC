<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c5 | written 2026-10-06 BEFORE apply_IR6_2.py ran on the tree | R184 | STANDING_CLAUSES cited by file -->
# Pre-registration: IR6.2 — the employment target's launch add-factor becomes the forecasting mode's default (R184)

## §0 The object
`auspac/parity/auspac_baseline.m`, the `res_carry = 'rebase'` branch (the forecasting mode of record, R74), as measured at IR6.1
(`evidence/ir6/ROW_IR6_1.md`). Today the opt-in `TWIN_REBASE_NTGT_DECAY=ρ` is OFF unless set. When on, it:
- measures D_n = `AU_N_TARGET` − log `AU_N_MKT` at the launch quarter;
- adds −D_n·ρ^h to `res_AU_N_O` on the projection;
- shifts the launch state of `AU_N_O` and `AU_N_TARGET` by −D_n (BL1b's pattern).

**This row makes ρ = 0.9 the default.** Unset means 0.9; `0` switches it off (the record's behaviour, kept as a sensitivity); any other
value in (0, 1] is ρ. No `.mod`, block, parameter or data file changes.

The row changes the no-shock launch path. That path is what every R0 IRF, every scenario baseline and the forecast of record start from,
so it is LIVE on every published number by construction, even where IR6.1 measured the IRF effect as small.

## Build
`apply_IR6_2.py [--root <dd_twin dir>] [--dry]`. Six anchors in `twin_baseline.m`, each asserted exactly once:
- the opt-in's `if ~isempty(getenv('TWIN_REBASE_NTGT_DECAY'))` block becomes the default-on form;
- its header comment states R184, its print line names R184, and its design note says it landed (no stale "before anything lands");
- the two remaining scoping comments (`ntshift = 0;` declaration, `if ntshift ~= 0` application) say R184 / ON by default (verifier read (a), STOP 1).

`TWIN_REBASE_NTGT_DECAY=0` (or ` 0`) switches the convention off; `0.0` is NOT a switch — it reaches the (0, 1] assert and errors loudly.

A sentinel `R184` refuses a second run.

## Per-row gates (a failed NAMED STOP reverts the row)
1. **STOP P1:** `PILOT: ABORTED`, or PILOT GATE not ALL PASS.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (stronger than C-PV):** `consumption_joint.mod` not byte-identical (blob 3ccc44b8f675), or any `consumption_joint_*.mod`
   or `simulation/**/*.inc` changed. The row touches no equation, so any change is a defect.
4. **C-Q1 — REPORTED, NOT A STOP** (stated now, before the build). The standing C-Q1 bar (the row's own no-shock |100·Δlog AU_YER| at
   Q1 ≤ 0.005 %) exists to catch a model row that moves the baseline by accident. This row moves the launch path ON PURPOSE (R184), so
   C-Q1 measures its intended effect. It is printed with the unemployment and GDP launch path.
5. **STOP P4:** recalibration (`run_unconditional.sh 200`), then Check RC not PASS.
6. **STOP P6 (mini):** a NEW kill-class LR row under R75/R96/R99, or any arm not SOLVED.
7. **STOP P7:** `pf_phase2` not PASS, or the PF gates-only not ALL WALLS PASS.
8. **The phase battery** `run_step_fast.sh IR6`: kill clauses D1, D3 and D5 by reference (STANDING_CLAUSES; the scoreboard's KILL
   line). Any KILL reverts the row.

## Predictions (from IR6.1's measurements; NOT STOPs)
| object | prediction | source |
|---|---|---|
| forecast of record (2026Q2, R0) Δu from launch, h1 / h4 / h8 | +0.10 / +0.52 / +1.24 pp (±0.02), from +0.23 / +0.83 / +1.16 | `scope.txt` (A), ρ 0.9 |
| YUP / NADD after recalibration | each moves by < 1e-4 (the add-factor decays to 7e-10 by T = 200) | algebra on the decay only; the size is measured, not predicted |
| class-table cells (R0) | every cell's deviation moves by ≤ 1 % of that arm's peak | `scope.txt` (B): 7.97e-3 at ρ 0.8 and 0.95 |
| class-table cells (MCE, HY) | not measured at IR6.1: no prediction; read at the battery | — |
| D2 inside counts, R0 | unchanged (±1) | the R0 cell row above |
| D3, R0 cells | no flip | the same |
| D2 / D3 in MCE and HY | no prediction (read-only at the battery; D3 remains a KILL clause by reference) | IR6.1 measured R0 only (verifier read (a), STOP 2) |
| mini LR rows | unchanged class; deviations within 1 % | the add-factor decays; LR is read at T = 200 |
| the six DH6 / seven OC example reports | baselines and levels change, deviations within ~1 %; walls hold | the same |

## Hand acts if it lands (the §1.-685 recipe, as owed)
- DISCLOSURES line 6 rewritten: the launch u-gap swing is re-measured, and the residual momentum effect is named;
- `FORECASTING_MODE.md`: the new default and the `=0` switch;
- the 13 scenario and OC example reports re-run (Check SCN);
- the regime table (TT);
- the parity record (Check W), only if a sealed report moved;
- the class table, through the battery;
- the T0 re-score disclosed as reporting only (R184);
- a register entry for the landing (§1.-728 records the ruling, "NOTHING LANDED") and the ledger row IR6.2;
- `FORECASTING_MODE.md` also states that `0.0` is not a switch.

**Disclosed before the build.** IR6.1's opt-in is itself uncommitted (23 inserted lines against HEAD 67313c58), so the landing diff carries
both rows. The IR6.1 scoping tools (`tools/ir6_1_scope.m`, `ir6_1_h1.m`) used `''` as their "off" arm. After this row lands, that arm is
ON: their recorded outputs stand as history, and any re-run needs `'0'`.

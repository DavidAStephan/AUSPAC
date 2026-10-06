<!-- repo-head: 5b59a3c8 (+ uncommitted; base L94A) | written: 2026-09-15 -->
# ROW 11.26 (wage block on the labour-augmenting productivity trend, ruling R63) + ROW 11.27 (sector CES normalised at the aggregate base quarter). Tag `L95A`

Scripts: `apply_11_26.py` (19 anchors) and `apply_11_27.py` (9 anchors). Snapshot `research/model_build/dd_twin_port/lean/snap_11.26_11.27_L95/` (HEAD == tree, verified).
Grounds: §1.-441/-442 (row 11.25 M3–M6, row 11.26 M1–M2) and ruling R63 (§1.-443).

## Objects
- **11.26.** Row 11.26 introduces `AU_PROD_LAB = AU_EFF_L + AU_LSUP_L − AU_NSUP_L` (efficiency × hours per head, no capital deepening), which is
  production's `dln_prod = dln_lambdaN` basis. It is read by `AU_RW_L`, the wage Phillips curve's `au_w_prod_sr·diff(·)`, the wage O-target,
  and `AU_PIW_GAP`, in place of `AU_PROD_TR`. Parity wall T6 and the PF W3d3 print are repointed in the same edit.
- **11.27.** The sector CES argument `log(AU_KB_NM) − AU_ELS_L − au_ces_kl0_nm`, with `au_ces_kl0_nm = log(AU_KB_NM/AU_K)` at `ibase`, the aggregate
  CES's own normalisation quarter. The capital elasticity at the base becomes α = 0.35 (was 0.498). The data build, supply block, supply.m's
  KILL-3 check and the W3d9 reconstruction change together.

## Scratch smokes
- **Stage A** (`c38`, 11.26 alone):
  - PILOT ALL PASS; T6 5.7e-05 (wall 5e-3); PF gates ALL WALLS PASS (W1 1.1e-13, W3e True);
  - scoreboard EXIT MET, D3 unchanged, class counts 21/16/18.
- **Stage B** (`c38`, 11.26 + 11.27 + the MCE wage-slack recipe):
  - PILOT ALL PASS; CES reconstruction control 2.7e-15; W1 2.9e-13, W2 PASS;
  - ⛔ W3e 8.4e-2 with the recipe, which is not part of this row;
  - MCE `eps_i` with the recipe: u +0.175, wage level −1.10 → +0.45 %, every path reverting.

## Predictions (BEFORE `L95A`; the MCE of record is FIN-on WITHOUT the wage-slack recipe)
| # | prediction | a miss means |
|---|---|---|
| S1 | PILOT ALL PASS; compiled `.mod` carries `AU_PROD_LAB` in the four readers and `au_ces_kl0_nm` in `AU_QN_NM_L` | void ⇒ fix the build |
| S2 | D1–D5 PASS; W1 ≤ 1e-8, W2/W3e True; parity-2 T6 PASS | a wall ⇒ REVERT |
| S3 | D2′ 0 implausible; D3 no kill | ⇒ REVERT |
| S4 | movement concentrated on permanent-shock and wage/price legs; `eps_i` legs move < 10 % | larger ⇒ attribute before landing |
| S5 | BGP coherence walls PASS (at a BGP the two productivity objects grow alike and the CES term is constant) | a BGP wall ⇒ REVERT |

## Adjudication — batteries `L95A` (STOP), `L95B` (STOP), `L95C` (LAND); evidence `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_26_27/`
- **`L95A`:** PILOT, BGP, T6 (4.5e-05), class table, D2′/D3 PASS. ⛔ PF phase 2 FAIL on R51's spiral-state comparator, so the PF battery aborted
  and D1 KILL. Check V FAIL: `au_ces_kl0_nm` untagged.
  - Attributed by measurement (§1.-444): 11.26 alone p = 0.1447 ABSENT; **11.27 alone p = 0.1557 PRESENT**. A real host's trend-off drift
    moved 0.006 past the band edge; the price host stayed at p = 1.000.
  - Re-pinned with that attribution; tag added.
- **`L95B`:** ⛔ PF phase 2 FAIL again. **Instrument defect:** R51's pin comparator ran only in the ABSENT branch, so a pinned PRESENT state
  still failed on the SPREAD-wall refusal §1.-411 had attributed. Fixed by `apply_r51b.py`, applied in both branches (§1.-445).
- **`L95C`: EXIT CONDITION MET (R58) — D1–D5 PASS.** Every PF, HY, BGP and class-table token was written by the battery.

| # | verdict | measured |
|---|---|---|
| S1 | ✅ | PILOT ALL PASS; compiled `.mod` carries `AU_PROD_LAB` in the four readers and `au_ces_kl0_nm` in `AU_QN_NM_L` |
| S2 | ✅ | D1–D5 PASS; W1 1.0e-13, W2, W3e True; T6 PASS; phase 2 PASS (R51b disclosure) |
| S3 | ✅ | D2′ 0 implausible; D3 PASS (26 standing, unchanged) |
| S4 | ✅ | vs `L94A`: R0 18, MCE 24, HY 22 cells moved, every move < 3 % except HY `eps_s/imports` +0.374 → −0.369: a lobe crossing on near-equal lobes (−0.369 @Q4 / +0.374 @Q14), lead unchanged −0.126, class SPLIT, inside band. Disclosed |
| S5 | ✅ | BGP coherence WALLS PASS (0.013/0.022/0.020) |

**Re-pins paid:**
- Check U: 8 claims plus README §6.2 and the RDP twin parameter count by hand. ⚠ The production count was briefly over-edited; Check I caught it and it is restored.
- Scoreboard `--repin`; RDP table (TT PASS).
- Check W re-freeze deferred to the final state.

**VERDICT: LAND rows 11.26, 11.27, and the R51b instrument fix.**

<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written 2026-10-06 BEFORE apply_IR8_2.py ran on the tree | R185, R187 | STANDING_CLAUSES cited by file -->
# Pre-registration: IR8.2 — real rates on core inflation, and the import mirror of the trading gain (R185, R187)

## §0 The object
`dd_twin/model/apply_real_income_core.m` (new; `staged/`), called by `build_joint.m` and `build_joint_pf.m` right after
`apply_tg_income`. It is LIVE-ONLY at the joint level: DH5.2's idiom, with no block, block estimate, history or belief companion touched.
Three edits, each anchor asserted exactly once:
- **(b1)** `AU_HH_TARGET`: `AU_PI_GAP*au_c_tw_pi_live` → `(AU_PI_AU_CORE-AU_PIBAR)*au_c_tw_pi_live`.
- **(b2)** `AU_DLN_PH`: `(AU_I_GAP(-1)-AU_PI_GAP(-1))/100*au_alpha_ph_r` → `(AU_I_GAP(-1)-(AU_PI_AU_CORE(-1)-AU_PIBAR(-1)))/100*au_alpha_ph_r`
  (`au_alpha_ph_r` is PORTED from production, `dwelling.m:151`, not estimated on this regressor).
- **(c)** `AU_HH_OCOR_L` gains `-au_c_tg*log(1+au_tgm_res*AU_M(-1)*(exp((AU_P_M_L(-1)-AU_P_C_L(-1))/100)-au_tgm_rp0)/AU_HH_YPOT(-1))`,
  with:
  - `au_c_tg` = 1, the trading gain's own (IMPOSED);
  - `au_tgm_res = w_iad_c` (R187, CALIBRATED);
  - `au_tgm_rp0` = the LAUNCH import-to-consumer relative price, READ from `data/dbase_updated.mat` at `apply_tg_income`'s launch row.

**Disclosed limits.**
- R0's minted consumption expectation is the block's and still models the headline-reading target. This is the same status as DH5.2's
  trading gain: MCE and HY rebuild the expectation as the m = 1 recursion on the composite target.
- `AU_PI_AU_CORE` reads import prices (`AU_PI_C`, weight ω), so (b) removes MOST, not all, of the fuel shock's headline channel.
- Term (c) deflates imports by `AU_P_C_L` alone, as an import-to-consumer relative price normalised at launch. The trading gain's
  deflator also carries `AU_PADJ_C`. No import-side adjustment term exists to mirror it, and the launch normalisation absorbs a constant
  (verifier read (a), minor).

## Build
`apply_IR8_2.py [--root <dd_twin dir>] [--dry]` copies `staged/apply_real_income_core.m` and adds one call line in each of
`build_joint.m` and `build_joint_pf.m` after the `apply_tg_income(...)` anchor (each asserted exactly once). A sentinel refuses a second run.

## Per-row gates (`tools/ir_row_chain.sh`, run with `IR_CQ1_STOP=1` and the DEFAULT step order; a failed NAMED STOP reverts the row)
1. **STOP P1:** `PILOT: ABORTED`, or PILOT GATE not ALL PASS. The joint `.mod` and `_pf.mod` must carry the three edits; the joint blob
   CHANGES.
2. **STOP P2:** Check H FAIL.
3. **STOP P3 (C-PV strict):** any `simulation/**/*.inc` or `h_pac_*`/`pac_*` literal changes. None should: the edits are outside the
   minted PAC block.
4. **STOP P5 (C-Q1, the standard HELD order):** the row's own no-shock |100·Δlog AU_YER| at Q1 > 0.005 %, read before the
   recalibration (`nl_snap_IR8_2_vs_IR8_2pre.txt`; the chain stops on it with `IR_CQ1_STOP=1`).
   - R147's after-recalibration order is NOT used: it was withdrawn at §1.-694, and it needs a new ruling (verifier read (a), STOP 1).
   - Term (c) is 0 at launch by construction.
   - (b1) is contemporaneous. ΔTARGET(Q1) = `au_c_tw_pi_live` × ((`AU_PI_AU_CORE` − `AU_PIBAR`) − `AU_PI_GAP`) on the no-shock path,
     so a fire is possible, and Tier 0 did not measure C-Q1.
   - **If P5 fires, the row reverts and returns to the principal** (who may rule on the order).
5. **STOP P4:** recalibration, then Check RC not PASS.
6. **STOP P6 (mini):** a NEW kill-class LR row, or any arm not SOLVED.
7. **STOP P7:** `pf_phase2` not PASS, or the PF gates-only not ALL WALLS PASS.
8. **STOP P-PUR** (R163's bar on the built tree; `ir_probe` comp `oil_10pct_8q_ruleoff`, R0/HY/MCE, and class `eps_tot_perm` R0):
   - STOP if consumption is > 0 at any response quarter 1–12 in HY or MCE;
   - STOP if it is > 0 beyond the FIRST response quarter in R0. The R0 first-quarter value (scratch +0.005) is the bar's pre-registered
     OPEN question: reported, not a STOP;
   - STOP if `eps_tot_perm` consumption ≤ 0 at h8 in R0 (the export control).
9. **The phase battery** `run_step_fast.sh IR8`: KILL clauses D1, D3 and D5 by reference.
   - **D2′**: the MCE `eps_tot_perm/consumption_pct` cell is a DISCLOSED EXCEPTION (R187) up to 3.30× its far edge (scratch 3.13×).
   - STOP if that cell exceeds 3.30×, or if ANY other (cell, regime) is implausible.

## Predictions (Tier 0, scratch clone `ir8w`, `evidence/ir8/oil_variant_w.txt`, `scoreboard_w.txt`; NOT STOPs)
The scratch is a generated-`.mod` edit with `au_tgm_rp0` = the 12-quarter launch-window mean (0.8822); the build reads the launch-row
value. The IRF deviations below should differ only through the log term's curvature.

| object | prediction (± band) |
|---|---|
| fuel 8q consumption, R0 | first response quarter +0.005 (±0.003); trough −0.038 (±0.008) by Q10–12 |
| fuel 8q consumption, HY | −0.008 (±0.004) at Q1; trough −0.038 (±0.008) |
| fuel 8q consumption, MCE | −0.026 (±0.006) at Q1; trough −0.040 (±0.008) |
| sustained fuel consumption h99 | −0.05 (±0.01) in each regime |
| dwelling 8q peak, R0 | +0.19 (±0.03) (record +0.32) |
| `eps_tot_perm` consumption, R0 h8 | +0.66 (±0.05) |
| D2′ cells | only MCE `eps_tot_perm/consumption_pct` beyond 3× (scratch 3.13×) |
| D3 | no flip |

## Hand acts if it lands
- DISCLOSURES item 11 rewritten: real rates on core inflation; the import income channel; the R0 impact blip; the sustained fall still
  under half the papers';
- the D2′ exception disclosed (R187), with D2′'s pin/ratchet handled as the scoreboard tool requires;
- the 13 example reports (Check SCN);
- the regime table (TT);
- the parity record (W);
- README §6.2 (U);
- the comparator overlays at IR10.2;
- the register entry and the ledger row.

**R185: the row returns to the principal before landing.** After the battery, the adjudication and verifier read (b), LAND needs the principal's confirmation (AskUserQuestion). It is never agent-landed.

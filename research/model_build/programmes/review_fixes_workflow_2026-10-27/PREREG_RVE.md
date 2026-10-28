<!-- model-sha1: 66a8577367429b5cfe6525977230deaa725ed535 | written 2026-10-28 before any run -->
# PREREG RVE — batch E: R364 (RV2.3 re-land), R365 (RV1.3 + the planted W3E-R control), R366 (forward 10-year neutral-rate leg), R367 (dead-end deletions), R370 (MCE dwelling expected inflation)

The principal's rulings of register §1.-1059 ("Implement your recommendations"). Apply `apply_RVE.py` (anchors asserted once, `--root` required);
chain `tools/rve_chain.sh` (clone → apply → ROW SCREEN → live → landing battery RVEL1 → examples → sector probe → sweep). Record 66a857736742 (RV2BL1).

## What changes
1. **R364** `supply.mod`: AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB (E8, apply_RV2A.py's text); `pilot_gate.m` WALL 7 restated for the identity;
   `lr_pin.txt` gains LR3 eps_pibar_au R0 AU_W_G_GAP OPEN under R350/R364 (LR_VAL −0.050239, the RV2AL1 bisect's value).
2. **R365** `pf_solve_auspac.m`: RV1.3, AU_PV_I_UIP(T+1) = D(T) inside the terminal fixed point; `opt.uip_pin0` restores the 0 pin for ONE solve.
   `pf_gates_auspac.m`: W3E-R's negative control = the T* permanent re-solved with the 0 pin (control path on the fixed point), v2 against
   the T* solve must FIRE at ≥ 2e-2; the T*−60 truncation control (R287) is REPORTED. (Fixed on the way: apply_RV2A.py's RV1.3 edit put a
   comment on the `hasfp` line that commented out `pu_tau0 = NaN; pu_g0 = NaN;` — harmless in the default ecbmc wage-slack build, a NameError
   in the PV build; corrected here.)
3. **R366** `build_joint_mce.m`: Form A (MCE, HY) += (1/40)·Σ_{h=0}^{39}(AU_IBAR(+h) − au_iss_dom).
4. **R370** `build_joint_mce.m`, full MCE only: in AU_UC_TREND and AU_DLN_PH, DW1's (AU_BS_PI_GAP(−1) + X_AU_PIWEDGE_L) → AU_PI_GAP.
5. **R367** delete AU_UC_H_GAP, AU_DLN_IH_L1, AU_TAU_PROP_GAP (AU_UC_H_GAP was its only reader; res_AU_TAU_PROP_GAP, au_rho_tau_prop with it),
   au_c_eg_h, and the block-only au_ih_uc / au_ih_ph / au_ih_pnew / a_ih_hd_w; dwelling.m's ports, the STEP B 100x guard, C2's AU_DLN_IH_L1
   pair, C3 (the retired law) go with them (the a_ih_uc/100 = a_ih_i cross-check kept, on the reference's value); dwelling_deflator.m,
   pilot_gate.m's replication list, apply_dwelling_expected_inflation.m's third anchor, phase_attribution.m's IH node (now the live target),
   pf_ih_regressor_drift_probe.m (retired, self-asserting). REPORTING-ONLY notes on 17 financial-account equations (Check T adjudicates).
   **S4 (wages.mod AU_PV_U) is NOT moved:** wages.m estimates the wage curve on the block literal's history (wages.m:182, :328) and
   apply_wage_slack.m asserts it rewrites that literal, so moving it would re-estimate the wage block — the opposite of the dynamics-neutral
   change the recommendation assumed. wages.mod states the joint's R74 form instead.

## Bars (set now)
- **C1 (declarations):** the joint loses exactly {AU_TAU_PROP_GAP, AU_UC_H_GAP, AU_DLN_IH_L1} (endogenous), {res_AU_TAU_PROP_GAP} (exogenous),
  {au_c_eg_h, au_rho_tau_prop} (parameters); nothing is added. Dimensions 491/188/780 → 488/187/778.
- **Row screen RVE (S1–S6):** pilot ALL PASS (WALL 7 restated); Check RC PASS; S4 R0 panel: R0 moves come from RV2.3 only (R365, R366, R370 are
  forward-only, R367 is unread) — as RV2AL1's screen: 0 sign flips; S5 R0 LR: the R364 row may print FAIL (pinned OPEN); no other new R0 row;
  S6: PF gates ALL WALLS PASS with the **planted control FIRING (v2 ≥ 2e-2)** and the witness invariant (< 1e-2); Check MF PASS.
- **Live:** blob = the clone's.
- **Landing battery RVEL1:** NO KILL. D0's only change allowed: the R364 row, OPEN-KNOWN under its owner.
- **No numeric prediction** for the forward regimes (R366, R370, RV1.3); the class table is read and disclosed after the battery.

## Addendum A (12:05, after the first screen attempts; the bars above unchanged in kind)
Three compile consequences of R367/R370, each a "declared but unused" Dynare error, fixed in `apply_RVE.py` before any number was read:
(1) dwelling.mod no longer declares AU_PITAR_EFF and AU_I_LH (read only by AU_UC_H_GAP); (2) the joint no longer declares X_AU_PIWEDGE
(the contemporaneous DW1 wedge, read only by AU_UC_H_GAP) — `apply_dwelling_expected_inflation.m` declares X_AU_PIWEDGE_L alone and
`auspac_baseline.m` keys DW1's fill on it; (3) full MCE drops X_AU_PIWEDGE_L's declaration after R370 removes its two readers there.
**C1 is restated accordingly:** varexo removed = {res_AU_TAU_PROP_GAP, X_AU_PIWEDGE} (188 → 186). Screen S1–S5 on attempt 3: pilot ALL PASS,
Check RC PASS (YUP −0.0862001, RV2.3's level, as RV2AL1), R0 panel 0 sign / 1 band in / 3 moves (RV2.3's), R0 LR the two pinned rows (AU_IB,
and AU_W_G_GAP −0.050239 now OPEN under R364).

## Addendum B (12:40): R365's planted control DOES NOT FIRE — RV1.3 + R365 leave the batch, to the principal
PF gates alone in the clone (RV1.3 + R365 + the rest of batch E; `evidence/rve/r365_planted_control_pf_gates_report.txt`): the planted
terminal wedge (the record's UIP-PV 0 pin in the T* permanent) moves v2 by **1.56e-2**, below the control's 2e-2 firing bar, so the gate is
VOID (WALL W3e false only through the control). Everything else held: the witness 1.75e-5 against 1e-2 (invariant), K5a PASS with both
negatives firing, the truncation control (REPORTED) 3.35e-4, Check MF PASS. The measurement says the witness DOES see the record's
contamination above the wall's own bar (1.56e-2 > 1e-2) — but lowering the firing bar to 1e-2 (or re-sizing the plant) after reading the
number is a change of a gate's control on a result, the principal's act. **Batch E proceeds as RV2.3 + R366 + R367 + R370** (`apply_RVE.py
--no-r365`): the record's solver and its working truncation control. The R370 map change (pf_x_drop.m) stays — it is R370's, not R365's.

## Addendum C (2026-10-28 14:40) -- RVEL1 KILL at D5, R366 reverted, batch E re-run as RVEL2

RVEL1 (battery key 90a7dd6f…, joint e473b01992e9): D0 OPEN with no new failure, D1/D2′/D3/D4 PASS, **D5 FAIL (KILL): HY monetary
exhibit TIER 1**. The exhibit's own compile invariant voided the run (`hyb_monetary_irf.m:158`): `AUX_ENDO_LEAD count = 76 (want
H-2=38)`. 76 = 2×38: R366's neutral-rate leg puts a second H-1-lead chain (`AU_IBAR(+1..+39)`) into Form A beside the `AU_I_GAP` chain,
and the invariant hard-codes one chain. Nothing in the HY run was adjudicated (the void stops it). The attribution is exact (R366 is the
only row that touches `build_joint_mce.m`'s financial equation; R370's edit is MCE-only and adds no lead), so no bisect is run.

Restating the invariant as (chains)×(H−2) after it fired would be a bar change after the result -- the principal's act, not the
delegate's. **R366 is reverted** (`apply_RVE.py --no-r366`; the apply reproduces the live tree byte-for-byte on a HEAD export, 17/17
files) and goes to the principal with that question. The R0 joint model is unchanged by the revert (R366 is forward-only), so the clone
screen and the live pilot/export/recalibration of RVEL1 stand (joint e473b01992e9, YUP −0.0862001489296, Check UP PASS).
**RVEL2** = R364 + R367 + R370, landing battery only (`tools/rve_tail.sh`). Its bars are this prereg's, unchanged. The R0 IRF rows
cannot differ from RVEL1's (same joint); the MCE/HY rows will differ by R366's removal. Evidence: `evidence/rve/RVEL1_hyb_monetary_irf_report.txt`.

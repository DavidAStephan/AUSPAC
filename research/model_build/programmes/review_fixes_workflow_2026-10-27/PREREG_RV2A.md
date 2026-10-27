<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: c62c887c | flags:  | written: 2026-10-27 -->
# PREREG RV2A — batch A: the US-block bridges (RV2.2) and the two-stock business capital identity (RV2.3, E8)

Written 2026-10-27 before any run. Rulings it rests on (provisional, under the principal's overnight delegation, register §1.-1050):
R354 = RVQ2 option (a), fix both US bridges; R355 = E7 (the demand accumulator's raw mining growth) DISCLOSED, not built. E8 needs no
ruling: SP.KS (§1.-1047, build_dbase.m:675-676) disclosed the two-mining-capital-laws inconsistency and named this fix as its follow-up row.
RVQ1 (E1, the A$ commodity conversion) is NOT in this batch: it touches the landed SP.H5R design (R288/R289) and goes to the principal.

## Objects, read from the compiled model before any run
- `AU_PI_US_GAP = λ·AU_PI_US_GAP(−1) + κ·AU_YHAT_US(−1)/100` and `AU_I_US = AU_IBAR_US + α·AU_PI_US_GAP(−1) + β·AU_YHAT_US(−1)/100` (consumption_joint.mod
  :2440, :2446): AU_YHAT_US is PERCENT (belief_core_decl.inc), the two left sides %/q, so the /100 makes β = 0.5 act as 0.005 pp per 1 % gap.
  Histories: financial.m builds both laws on AU_YHAT_US and then overlays the SP.M7 data, the residuals being data minus law (:518-543).
- `AU_PCM_F_L = AU_PCM_F_L(−1) + β_us·(AU_PIBAR_US(−1) − π_ss)/100 + …` (:2377): the leg is IDENTICALLY ZERO on history (mining.m asserts it) and on
  the default projection; only a US-trend-inflation scenario reaches it.
- `AU_KB = (1 − δ_k)·AU_KB(−1) + AU_IB_M + AU_IB_NM + res_AU_KB` (:3031) while the mining stock has its own PIM at δ_k_m (`AU_KM_L`, :2299/:2320);
  on history AU_KB = AU_KB_NM + the ABS mining stock = AU_KB_NM + exp(AU_KM_L) (build_dbase.m:689, SP.DN3).

## Build (`apply_RV2A.py`, clone first)
Remove the three /100 (laws and history builders together); AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB; WALL 7 restated (res_AU_KB is now an
aggregation residual: wall 1e-6 $bn on the whole window, against SP.KS's depreciation-wedge legs).

## Reachable shocks (pre-registered)
RV2.2: none of the twelve class-table arms moves the US gap, US trend inflation or the US rate directly; they reach the US block only if
an AU shock feeds AU_YHAT_US (it does not: exogenous AR) — so the class table should move only through the NO-SHOCK path (the launch US gap
now loads the US rate 100×), which differencing removes to first order. RV2.3: every arm that moves AU_IB_M (eps_tot_perm first; eps_i, eps_s,
eps_g through mining investment) now depreciates that capital at δ_k_m = 0.0154 instead of 0.0134: potential output lower by a small amount
on a mining boom. No outcome is predicted beyond those reach statements (memory: predict nothing from one equation).

## Bars and kills (the screen, then the landing battery RV2AL1)
- Pilot ALL PASS including the restated WALL 7 (res_AU_KB < 1e-6 $bn everywhere) and WALL 1.
- C1: the declaration diff of the joint model is EMPTY (no variable, exogenous or parameter added or removed).
- Check RC PASS after recalibration (the US rule's launch residual changes the no-shock path).
- Screen: no SIGN change in the R0 panel, no new R0 LR FAIL row against lr_pin, PF gates ALL WALLS PASS (W3e).
- Landing battery: every wall; D0 no NEW failing row; D3 no new sign; class-table cells outside eps_tot_perm/eps_s/eps_i/eps_g mining legs move
  by < 1e-3 (the reach statement above) — a larger move is read and attributed before landing.
- On a kill: revert the batch, run the record pilot, re-screen each row alone (bisection), record the kill.

## Addendum A (2026-10-28 00:17, after the screen; nothing here changes a bar)
The batch as first applied also carried RV1.3 (the UIP PV's fixed-point terminal, `pf_solve_auspac.m`). **The row screen STOPPED at S6**: W3e's
witness stayed INVARIANT (1.76e-5, bar 1e-2) but its in-gate negative control (R287, truncation T*−60 vs T*) DID NOT FIRE (3.45e-4 < 2e-2), so the
gate reported VOID. S1–S5 passed: pilot ALL PASS with the restated WALL 7; Check RC; R0 panel 0 sign / 1 band (eps_tot_perm policy rate out→IN) /
3 moves (eps_s government consumption and investment, eps_tot_perm dwellings, all < 0.01); R0 LR the standing R96-family AU_IB row at its pinned
value plus one knife-edge R96-family row, eps_pibar_au AU_W_G_GAP −0.0496 → −0.0502 (tol 0.05), to be disclosed as SPNKL1 disclosed its sibling.
**Bisection** (the clone with the record's `pf_solve_auspac.m`, setup cache cleared): W3e witness 2.53e-3, negative control FIRES 3.38e-2, ALL WALLS
PASS. **Attribution: RV1.3.** It cuts the horizon sensitivity ~140-fold, which removes exactly the terminal contamination the negative control
uses to prove the wall can fail. RV1.3 leaves the batch and is PARKED on a control-design question for the principal (restate W3E-R's negative
control so it can fire on the fixed-point solver); the batch lands as RV2.2 + RV2.3 (`apply_RV2A.py --no-rv13`, `tools/rv2a_live.sh`).
Because S1–S5 never touch the PF solver, the clone's screen stands for the reduced batch.

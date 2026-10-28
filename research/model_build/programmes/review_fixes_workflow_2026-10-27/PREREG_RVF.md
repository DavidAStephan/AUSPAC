<!-- written 2026-10-28 before any run; the record is batch E's landing (RVEL1) -->
# PREREG RVF — batch F: R368 (the A$ commodity price at the total real exchange rate) + R369 (the mining companion re-minted in A$)

The principal's rulings of register §1.-1059. Apply `apply_RVF.py` (anchors asserted once, `--root` required); chain `tools/rvf_chain.sh`
(clone of the live tree AFTER batch E landed → apply → ROW SCREEN → launch-path read → live → landing battery RVFL1 → examples → sector probe → sweep).

## What changes
1. **R368** `simulation/identities/model.inc`: AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W. The wedge AU_XUSD_W is built in
   `financial.m` net of AU_S_BAR (`build_dbase.m` no longer builds it): on history AU_PCOM_AUD_L is still the data; AU_PCOM_AUD_EQ becomes
   data − AU_S_GAP/100 (the A$ price at the equilibrium rate — before, data + (AU_S_BAR − AU_S_GAP)/100, AU_S_BAR counted twice) and AU_PCOM_AUD_BAR
   likewise; au_pcom_aud_norm (their mean) and every launch constant reading them move with it. `pf_gates_auspac.m` K5a: + AU_S_BAR.
2. **R369** `mining.mod`: the companion's target law prices θ_ibm·(PCOM_GAP + PCOM_BAR − θ_rer·(PCOM_BAR − norm) + S_GAP/100)(−1), with a belief member
   AU_S_GAP = ρ_s·AU_S_GAP(−1) (rho_s 0.775 ported; its UIP/NFA/commodity legs omitted — the companion has no rate or NFA state); `mining.m` reads
   the three constants; the BGP1 slot prices cf_load·(1−s_rent)·(AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100)(−1). The minted h-vector gains
   h_pac_mining_var_AU_S_GAP_lag_1 and its other loadings move; SP.DN8-P2 skips exactly this re-mint run.

## Bars (set now)
- **C1:** the joint gains exactly one parameter, h_pac_mining_var_AU_S_GAP_lag_1; no variable or shock is added or removed.
- **Row screen RVF (S1–S6):** pilot ALL PASS (WALL 1 incl.: the identity holds on history); Check RC PASS; S4 R0 panel printed (eps_tot_perm and eps_s
  are the arms this reaches); S5 R0 LR printed and every FAIL row diffed against lr_pin (SPH5L1's eps_pibar_au AU_NFA_GDP rows must NOT return);
  S6 PF gates ALL WALLS PASS (K5a with the AU_S_BAR term; W3e witness < 1e-2; the planted control FIRES).
- **Launch trigger → STOP to the principal** (the SP.H2aR5 lesson, SP.NK's bar): |YUP| more than twice the record's, or the GDP or consumption level
  at Q1–Q4 of the baseline launch path moving more than 1 pp from the record (`launch_comp.m` in both trees).
- **Landing battery RVFL1:** NO KILL; D0 with no NEW row (SPH5L1's NFA rows are the named risk); D2′ read for MCE eps_tot_perm consumption against
  SP.H5's ceiling 3 × 0.24 = 0.72 (record +0.852, OPEN since R289; disclosed either way).
- **No numeric prediction** of the responses (a GE model); the class table is read against RVEL1's and disclosed.

## Addendum A (2026-10-28 20:20) -- the first screen aborted on an apply omission (no measurement)
The first RVF screen ABORTED in S1's pilot at `mining.m:150`: STEP L1's control C1 asserts the companion law's literal text
`AU_IB_M_O = theta_ibm*(AU_PCOM_GAP(-1) + AU_PCOM_BAR(-1))`, which R369 rewrites. The control's purpose (the belief law still carries
theta_ibm: the L1 unfold left the companion alone) is unchanged by R369, so `apply_RVF.py` now restates the asserted literal as R369's law,
exactly; the `theta_ibm*AU_PCOM_L == 0` half is unchanged. Pre-flight on a HEAD export with the apply: every `count(l1_code, ...)`
literal in mining.m holds against the applied mining.mod (2/2); only mining.m reads the old law text; only financial.m reads AU_XUSD_W.
Nothing was estimated or simulated (`evidence/rvf/attempt1_l1c1_abort/`). Bars and predictions unchanged.

## Addendum B (2026-10-28 20:45) -- the launch trigger's instrument crashed (no measurement); resumed at the trigger
The second RVF screen PASSED (S1–S6: PF gates ALL WALLS PASS, W3E-R witness 1.83e-5, the planted control 1.96e-2 FIRES, Check MF PASS;
C1 adds exactly h_pac_mining_var_AU_S_GAP_lag_1; R0 panel 2 sign / 2 band / 14 moves, all on the commodity and exchange-rate arms). The
launch trigger then printed "FIRES" without measuring: `rvf_chain.sh` called `launch_comp` without Dynare on the path (both runs died at
`launch_comp.m:3`), and the parser met no LC rows (KeyError). An incomplete artefact is not a measurement. `tools/rvf_resume.sh` resumes AT
the trigger on the same screened clone (joint e8eeaa56ced8, asserted), adds Dynare and `dynare_config` as `sp_d_clone.sh` does, and STOPs
as INCOMPLETE (never as FIRES) if a launch log carries no LC rows. The trigger's bars are unchanged.

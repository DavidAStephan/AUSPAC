<!-- written 2026-10-28 before any E2 run; the record is batch E's landing (RVEL2: R364 + R367 + R370) -->
# PREREG RVE2 — batch E2: R365 + R371 (RV1.3 with its planted control at the wall's bar) and R366 + R372 (the neutral-rate leg with a read invariant)

The principal's rulings of 2026-10-28 on the two RVEL1 questions ("On those two questions, implement what u recommend"; register §1.-1061).
Apply `apply_RVE2.py` (R365/R366 text = `apply_RVE.py`'s verbatim but for R371's bar; anchors asserted once, `--root` required);
chain `tools/rve2_chain.sh` (clone → apply → ROW SCREEN RVE2 → C1 → live apply → landing battery RVEL3 → examples → sector probe → sweep).

## What changes
1. **R365 / RV1.3** (`pf_solve_auspac.m`): the forward UIP PV's own fixed-point terminal, AU_PV_I_UIP(T+1) = AU_I_GAP − (AU_I_US − AU_IBAR_US) at T,
   iterated with the other terminals; `opt.uip_pin0` restores the record's 0 pin for the control only.
2. **R365 + R371** (`pf_gates_auspac.m`): W3E-R's negative control is the PLANTED terminal wedge (the 0 pin in the T* permanent), and it must
   fire at **the wall's own bar, v2 ≥ 1e-2** (R371; it was 2e-2 in R365, where it measured 1.56e-2 and did not fire — evidence
   `evidence/rve/r365_planted_control_pf_gates_report.txt`). The T*−60 truncation control (R287) stays, REPORTED.
3. **R366** (`build_joint_mce.m`): Form A (MCE and HY) gains (1/40)·Σ_{h=0}^{39}(AU_IBAR(+h) − au_iss_dom).
4. **R372** (`hyb_monetary_irf.m`): the compile invariant's AUX_ENDO_LEAD expectation is READ from the generated file (Σ over endogenous
   series of (longest lead − 1)), with a negative control (one H−1 chain dropped from the expectation must be rejected).

## Predictions and bars (bars unchanged from PREREG_RVE.md; nothing below is a new bar except R371's, which the principal set)
- **C1:** the R0 joint `consumption_joint.mod` is byte-identical to RVEL2's (E2 touches forward-regime code only). Any difference: STOP.
- **S1–S5:** identical to the record's (same R0 model). R0 class panel: 0 rows move.
- **S6 PF gates:** ALL WALLS PASS; W3E-R witness < 1e-2; planted control v2 ≈ 1.56e-2 ≥ 1e-2 — FIRES (measured with the same code, R365's run);
  K5a PASS; truncation control REPORTED (≈ 3e-4).
- **HY exhibit:** compile invariants true with AUX_ENDO_LEAD 76 = 76 READ (chains AU_I_GAP, AU_IBAR), negative control (38) rejected.
- **Battery RVEL3:** D0 no new failure; D1 PASS; D2′ PASS; D3 no new disagreement; D5 every wall. The forward 10-year and the MCE/HY rows the
  UIP terminal reaches move; they are read, not predicted (predict nothing from one equation). Comparator bands are warnings.
- A KILL: revert the row it attributes to (RV1.3 or R366), record pilot, report.

## Addendum A (2026-10-28 16:55) -- the first screen aborted on an apply defect (no measurement)
The first RVE2 screen passed S1–S5 exactly as predicted (R0 panel 0/0/0 over 208 cells; C1 null; the LR mini's three R0 rows are the
record's pinned rows) and then ABORTED at S6: `pf_gates_auspac.m:746` would not parse — R371's report string read "the wall's bar", and the
apostrophe closes a MATLAB single-quoted string. Nothing in S6 ran, so nothing was measured. Fixed in `apply_RVE2.py` ("the wall bar"); all
four changed files parse (`checkcode`, 0 SYNER) and the check catches the defect on the broken file (2 SYNER at L746). Both chains
(`rve2_chain.sh`, `rvf_chain.sh`) now run this syntax check on every changed .m right after the clone apply. Bars and predictions unchanged.

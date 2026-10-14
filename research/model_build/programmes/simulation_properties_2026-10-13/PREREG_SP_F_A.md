<!-- model-sha1: 4bc3108374265e8e011e04e33a209db5669aad59 | written: 2026-10-15 -->
# PREREG SP.F stage A — the consumption tax loading on OBSERVED Australian tax data (R228; Tier 0, no model change)

Written 2026-10-15 before the run. The principal (R228): "ok run stage A". Scope: `SCOPING_SP_F_after_tax_income.md` (§1.-830). Record
4bc310837426. Tool `tools/sp_f_a.m`, output `evidence/sp_f/sp_f_a.txt`, token `SP_F A: DONE`. Data `evidence/sp_f/abs5206_tax.csv` (ABS 5206,
seasonally adjusted: income tax A2302931V, GDI A2302939L, COE A2302915V).

## Measures

- **Observed tax-rate gap.** Primary: τ_COE = income tax / COE (the model's PAYG gap acts on a COE base: its revenue leg's base share is
  0.47 ≈ COE/GDP). Alternative: τ_ALL = income tax / (GDI + income tax). Each as a deviation from its 1997Q2–2026Q2 mean (the model's state
  is a stationary gap with mean zero); a linearly detrended variant is printed for robustness.
- **A1** the observed gaps' level, sd and AR(1), against the model's synthetic history of AU_TAU_PAYG_GAP (sd, correlation).
- **A2** the tax law τ_t = c + ρ τ_{t−1} + α Y_GAP_{t−1}, full and ex-2020/21: t of ρ against the ported 0.92 and of α against 0.05.
- **A3** the consumption host, PAC-consistent (the SP.D2 h grid, `evidence/sp_e/sp_d_pacnls_H.mat`, asserted to equal the live h at the
  record point), COVID dummies, the live short-run legs, with the state's history REPLACED by the observed gap and every pe_* rebuilt from it
  (equation.evaluate). The tax loading L enters both the target (EC · L · τ_{t−1}) and the expectation (L · pe_c_tau), so it is one regressor
  with one coefficient: (i) L fixed at the ported −0.2387; (ii) L FREE; (iii) L imposed at the after-tax values −0.7 (labour income taxed) and
  −1.19 (all household income). Reported: L with t against 0, against −0.2387 and against each after-tax value; EC; BIC across (i)–(iii) and
  against the synthetic-history baseline (whose BIC is NOT comparable — different regressor history — and is printed for reference only).
  Long-run supplement: DOLS of ln C − OCOR_L on the rate gaps and the observed tax gap.

## Reading rules (no model change here)

- **References' approach supported:** L free is significant (|t vs 0| ≥ 1.96) AND does not reject the after-tax value (|t| < 1.96) → recommend B
  (B1 or B2) with the observed history.
- **Current calibration supported:** L free does not reject −0.2387 and rejects the after-tax value → recommend B2 at the ported loading with
  the observed history and the label fixed (the history fix alone).
- **Not identified:** L free insignificant against 0 → the loading stays a calibration; recommend only the history and label fixes, and the
  principal chooses the loading on theory (disclosed).
A2 is read the same way for the tax law's persistence and output-gap loading.

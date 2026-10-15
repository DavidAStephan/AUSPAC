<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | written: 2026-10-15 -->
# PREREG SP.J Tier 0 — terms-of-trade gains in the consumption target's HISTORY (R237 "go to SP.J"; no model change)

Written 2026-10-15 before the run. Record 88479fdc3db3. Plan §1.-838; diagnosis §1.-821. Tool `tools/sp_j_t0.m`, `evidence/sp_j/sp_j_t0.txt`,
token `SP_J T0: DONE`.

**The defect.** consumption.m's dyn_ols writes AU_HH_OCOR_L's history as the fitted const + log YPOT(−1) of the BLOCK's equation, which has no
terms-of-trade gains (TG) or import-cost (TGM) term; the joint model's equation has both, so on history the inverted residual res_AU_HH_OCOR
cancels them (§1.-821) and the target the consumption host error-corrects to, on history, excludes the gains the simulation adds.

**Tier 0.** The history rebuilt the joint model's way: OCOR_L_J = OCOR_L + (TG − TGM) − mean(TG − TGM) (the constant re-centred on the sample, as
the re-estimated constant would), the target likewise, every pe_* rebuilt from the modified history (equation.evaluate). Measured: (1) the
history residual implied for the OCOR equation and its correlation with TG, record vs J; (2) the PAC-consistent profile (the h grid
`evidence/sp_g/sp_d_pacnls_H.mat`; COVID dummies, the live legs): EC, its LR interval, BIC, record vs J, and the fit at the live speed;
(3) the long-run DOLS of ln C − OCOR_L (record vs J).

**Reading rules.** J is supported if the residual's correlation with TG falls below 0.3 in absolute value (the purpose) and the host fit is not
worse by more than 2 BIC at the live speed. A changed speed estimate is reported, not adopted (the speed is R223's ruling).

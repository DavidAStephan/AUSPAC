<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 0e6c329e | written: 2026-10-27 -->
# PREREG SP.LD5a — hold the launch real exchange rate (RULING R346, register §1.-1031)

Written before any build. SP.LD4 (§1.-1030): the real exchange-rate gap is −22.5 at the launch and decays at ρ_s 0.775 once the history residual is zero, so
the baseline projects the A$ ≈ 17 % lower in six quarters, lifting export and non-fuel import price inflation ≈ 4 %/q. R346 (principal): hold the launch
real exchange rate — the SP.LD2a/LD3a rule (an error correction on a launch gap starts at zero) and the RBA's own forecast convention (the exchange rate
unchanged). **Build (`apply_SP_LD5a.py`, auspac_baseline.m only):** in the 'rebase' branch after SP.LD3a's block, two constant add-factors on the projection:
res_AU_S_GAP += (1 − au_s_rho)·S_GAP_launch (the gap's persistence decay offset, so the gap holds its launch value absent shocks), and res_AU_E_L +=
au_lambda_ppp·G_ppp, G_ppp = AU_PCM_AUD_L − AU_PQ_NM_CYC − AU_S_BAR at the launch (the PPP leg's launch gap). AUSPAC_REBASE_RER=0 disables.
**Read (no outcome predicted):** YUP; the R0 launch volume path; the ΔAU_E_L / S_GAP split (`sp_ld4_fx.m`) and the price-law launch inflation
(`sp_ld3_gaps.m`) against the control, same chain; the row screen (W3e; LR rows vs lr_pin; the R0 panel — the exchange-rate shock eps_s reads the same
residual, so its deviation cells are watched for any SIGN change). Lands provisionally on a pass; then the landing battery and hand acts.

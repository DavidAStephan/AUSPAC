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

## v1 (permanent hold) — clone 2026-10-26 23:06–23:51 (evidence/sp_ld5a/clone_v1_permanent_hold/) — screen PASS, NOT LANDED (new long-run failures)
**Fixed:** ΔAU_E_L Q1–Q6 +0.2, +0.1, 0.0 … (was +6.5, +4.6, +3.2 …); S_GAP held ≈ −22; launch inflation exports +1.09..+0.82 (was +4.43..+2.21), non-fuel imports
+1.07..+0.69 (+4.51..+2.43), business-investment deflator +0.76 (+1.09), fuel −3.8 %/q (reverting from its spike); W3e 1.78e-3. **Broke:** (1) the R0 LR mini
fails NEW rows after the temporary inflation-target shock — AU_NFA_GDP +0.387 at T (tol 0.05, moving), AU_X −0.0123, RER −0.0198 (R315's external slow
mode, healed at SPH2AR5L1; none in lr_pin, so the landing battery would read them as NEW failures) and AU_IB −0.0156 (pin −0.0122); (2) the steady-state
demand scalar flips, YUP −0.062 → **+0.013** (MUP −0.027), and the launch becomes a boom (consumption +0.91 / +1.14 / +0.89 %/q, GDP +0.55 / +0.81 / +0.84);
(3) the R0 panel: 24 moves, 2 band exits (permanent terms-of-trade policy rate 0.156 → 0.115; world-demand exports 0.349 → 0.322), 3 signs in near-zero cells;
terms-of-trade GDP +0.74 → +0.58. **Reading:** holding a 22 % RER gap FOREVER sets an equilibrium with a permanently overvalued A$ — the external block
drifts and the steady state re-scales. The RBA's convention holds the exchange rate over a 2–3-year forecast horizon, not for ever. Back to the principal.

## RULING R347 (principal, 2026-10-27; options: decaying hold ~3-year / slower / disclose): v2 = a DECAYING hold before any v2 run
Both add-factors × 0.92^(t−1) over the projection (half-life ≈ 8 quarters — the A$ held near its launch level through the RBA's forecast horizon, the gap
then closing gradually; the long run is the model's own). Same chain, same reads; **bar for landing: no NEW R0 LR FAIL row against lr_pin** (diff every FAIL
row, the M8 lesson), W3e true, no sign change in a cell above 0.05 in the R0 panel.

## v2 (decaying hold, R347) — clone 2026-10-27 06:20–07:03 (evidence/sp_ld5a/clone/) — ALL LANDING BARS MET; live = the clone to every digit; LANDED PROVISIONAL
ΔAU_E_L Q1–Q6 +0.20, +0.54, +0.78, +0.93, +1.02, +1.07 (≈ 4.5 % in six quarters, was ≈ 17 %); S_GAP −22.3 → −17.7 by Q6. Launch inflation: exports +0.91..+1.14 %/q (was +4.43..+2.21), non-fuel imports +1.04..+1.25 (+4.51..+2.43). **YUP −0.0619 (unchanged; v1 flipped it).** Launch volumes: GDP +0.22 / −0.34 / +0.30 % (control +0.34 / +0.11 / +0.96), exports +0.25 / −1.13 % (the A$ no longer falls), consumption +0.00 / −0.71, imports −1.30 / −2.16. Screen: **no new R0 LR FAIL row** (AU_IB −0.0122 = its pin); W3e 2.96e-3; the R0 panel 6 moves, one sign in a cell below 0.05 (consumption-shock RER +0.022 → −0.023), one band exit (world-demand exports 0.349 → 0.316). Live: Check RC PASS, YUP_REF −0.0619137406425 = the clone's, joint blob unchanged.

## Landing battery SPLD5AL1 — 2026-10-27 07:11–08:26 (`auspac/ledger/SPLD5AL1.done`) — NO KILL
D0 OPEN, the same 12 standing rows as SPLD3AL1, each within 1e-4 of its pin (MCE eps_pibar_au AU_KB_NM −0.0258 vs −0.0256; LR4 AU_KB_NM +0.0741 = pin);
none new. D1 PASS (terminal fixed point relres 1.3e-14). D2 25 / 23 / 24 (was 26 / 23 / 25): the world-demand (+1 % permanent) exports cell leaves its band
in all three regimes (R0 0.349 → 0.316, MCE 0.341 → 0.310, HY 0.347 → 0.317) — the exit the screen predicted; MCE holds 23 because the permanent
terms-of-trade policy-rate cell enters (0.219 → 0.226). D2′ PASS; D3 PASS (5 standing, ratcheted); D4 disclosed, anticipation PASS; D5 PASS (every wall).
Responses: monetary GDP −0.283 / −0.344 / −0.362 → −0.278 / −0.333 / −0.350 (R0 / MCE / HY); unemployment +0.081 / +0.103 / +0.105 → +0.080 / +0.101 / +0.101;
fiscal GDP +1.19 → +1.20; cost-push GDP −0.146 → −0.142; terms-of-trade GDP unchanged. The PF step logged 4,839 solves (SPLD3AL1 985) with the same
failed sub-steps (466 vs 461) and ran in 46 minutes (SPLD3AL1 92): more, shorter solves; no wall moved.

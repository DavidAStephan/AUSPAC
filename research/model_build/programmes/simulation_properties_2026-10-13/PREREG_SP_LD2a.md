<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 56f1d1e3 | written: 2026-10-25 -->
# PREREG SP.LD2a — launch-rebase the non-fuel import-price star (RULING R343, register §1.-1021)

Written before any build. SP.LD2 (§1.-1020): the launch dive is the non-fuel import-price law error-correcting at the launch toward a star ≈ 56 % away
(the data's relative-price trend, which the ported star does not carry). R343 (principal): re-base it at the launch, as RW1b/RW1c do for the VA price and
the real wage. **Build (`apply_SP_LD2a.py`, auspac/parity/auspac_baseline.m only):** in the 'rebase' branch, after RW1b's price-level rebase and outside the
demand loop (so YUP does not move a price law), the projection carries a constant add-factor res_AU_PI_M_NE = −au_pmne_ecm · G, where
G = AU_P_M_NE_STAR_L − AU_P_STAR_L − AU_P_M_NE_L at the LAUNCH quarter (RW1c's convention): the law's EC term reads no history distance at Q1 and the star is
re-based for the projection. Baseline construction only; no estimate, history (R272) or model equation changes; all regimes inherit it through the shared
baseline; AUSPAC_REBASE_PMNE=0 disables it. **Bars:** the joint .mod blob unchanged (C1 trivially); Check RC PASS; **read** YUP and the R0 launch path
against the control printed by the same tool (no outcome predicted; SP.LD2's law-history variant gave YUP −0.058 and a mild launch — this is a different
object, the history stays on data); the row screen (W3e true; the R0 panel — deviations should barely move, any SIGN change read; LR rows vs lr_pin).
Lands PROVISIONAL on a pass (batch rule); FORECASTING_MODE.md and DISCLOSURES 28 rewritten with the cause and the remedy.

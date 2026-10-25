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

## Attempt 1 — VOID (2026-10-25 18:13–18:42; evidence/sp_ld2a/attempt1_VOID_concurrent/)
Two copies of the clone chain ran CONCURRENTLY on the one clone (a background command stalled in its push and resumed after the chain had been restarted
by hand): the second truncated the shared log and reset/re-synced the clone in the middle of the first. Its readings (YUP −0.148 → −0.060, imports
−1.2 / −2.2 %, consumption +0.03 / −0.69 %, GDP +0.34 / +0.13 %) come from interleaved runs and are NOT a measurement. Every process of both chains was
stopped (own PIDs); the chain is re-run alone from a clean sync. One MATLAB at a time.

## Attempt 2 (2026-10-25 18:53–19:58, run alone; evidence/sp_ld2a/clone/) — ROW SCREEN SPLD2A PASS; live (evidence/sp_ld2a/live/) = the clone to every digit
C0: the control = the record (YUP −0.148441534517, launch path identical). C1: the joint .mod unchanged. Check RC PASS. **YUP −0.1484 → −0.0602** (MUP 0.052 → 0.006);
the R0 launch path Q1/Q2/Q3: imports −3.12/−5.53/−4.59 → −1.18/−2.19/−1.68 %; consumption −1.04/−2.87 → +0.03/−0.69 %; GDP −0.04/−1.20/+0.32 → +0.34/+0.13/+0.98 %;
non-mining investment −2.67/−3.92 → −1.57/−1.01 %. Screen: W3e 4.29e-3 (record 5.59e-3; control fires); PF gates PASS; LR mini: the pinned R0 eps_pibar_au AU_IB family
row only, Q(T) −0.0122 (−0.0104 on the record; pin −0.0099) — MOVING, for the batch battery's D0 to judge; R0 panel 14 moves (permanent terms-of-trade GDP
+0.86 → +0.76, inflation-target GDP +0.39 → +0.44, world-demand GDP +0.013 → +0.004), world-demand exports INTO the band (+0.334 → +0.349), one sign in a near-zero
cell (eps_c government investment +0.015 → −0.016). The deviations move because the nonlinear model's baseline composition changed. LANDED PROVISIONAL (R284).

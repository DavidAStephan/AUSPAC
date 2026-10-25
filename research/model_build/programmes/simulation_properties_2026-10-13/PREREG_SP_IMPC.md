<!-- model-sha1: 0b94a2132b132c7b086a3a21e0db281b89e0f399 | repo-head: 484ea8fe | written: 2026-10-25 -->
# PREREG SP.IMPC — re-centring the import target constant at the launch (RULING R341, register §1.-1017)

R341 (principal, 2026-10-25, "Yes" to §1.-995's question): re-centre au_imp_tar_const at the launch. §1.-995 flagged that the rule "sets how an ECM target
constant is anchored, which should be consistent across hosts": every host's target constant is a full-sample dyn_ols mean today. So the Tier 0 first
measures whether imports is an outlier or the first case of a pattern.
## Tier 0 (`tools/sp_impc_gaps.m`, the history only, no simulation)
For each of the eight level-target hosts (business investment, consumption, government consumption, dwellings, market hours, imports, mining
investment, the non-mining VA price), the EC gap TARGET − log(actual) on the history the baseline launches from (`auspac_baseline`): its full-sample
mean, its mean over the last 8 and last 20 quarters, and its value at the last history quarter, in per cent, beside the host's EC speed (a gap × speed is
the first quarter's pull). Bars: C0 the imports gap at the launch reproduces SP.YUP1's reading (the launch collapse's size) in sign. No outcome predicted
for the other hosts. The row's form (imports only, or a common rule) is decided on this measurement.

## Tier 0 result (evidence/sp_impc/sp_impc_gaps.txt)
Launch gaps (TARGET − log actual, %): business investment −22.3, consumption −14.0, government −14.2, dwellings −17.8, imports −17.5, mining −15.9;
market hours and the VA price 0.000 — those two hosts are ALREADY launch-anchored (IG5/RW1c). The six demand hosts' gaps are held by the baseline's
rebase add-factors (auspac_baseline.m 'rebase', mode 'T': the launch-window mean distance sits on each target's residual), so a constant's level
mostly cancels at the launch; what SP.YUP1 measured is the constant's reach into YUP (the steady-state demand scalar). Caveat: these histories' full-
sample mean gaps are not ≈ 0, so the target histories read here are not exactly the fitted ones — read as indicative. **Scope taken: imports only,
as R341 asked**; the other hosts stay on full-sample means (their launch distance is the rebase's), recorded for the principal.
## Addendum A — the row SP.IMPC (before any build)
**Build (`apply_SP_IMPC.py`, blocks/imports.m only):** AFTER the ROW E1-m speed regressions (which have no intercept, so the target's level would move
an R89-adopted speed), the constant and the fitted target history are shifted together by the launch-window mean distance
Dl = mean over the last 12 quarters of (log AU_M − AU_M_O) — the baseline rebase's own window. The estimated constant is printed beside the anchored one;
coefficient policy: an ANCHOR (calibrated, disclosed), no estimate overridden. **Bars:** pilot ALL PASS (log); C1 no declaration change; the parameter diff
= au_imp_tar_const only (+ YUP/NADD/MUP in the recalibration); the imports speeds unchanged. **Read (no bar, the purpose):** YUP (record −0.149;
SP.YUP1's revert gave −0.076) and the R0 baseline launch path Q1..Q5 (record: imports −3.1/−5.5/−4.6/−4.2 %, consumption −1.04/−2.88 %, GDP −0.04/−1.21 %),
against the control printed by the same tool in the same chain. **Screen (R284):** W3e true; R0 LR FAIL rows vs lr_pin; the R0 panel (deviations should
barely move — a constant anchor; any SIGN change is read). Lands PROVISIONAL if the screen passes (batch rule).

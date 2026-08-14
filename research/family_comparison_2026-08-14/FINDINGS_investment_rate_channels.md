# Why BI and dwellings are weak on the monetary shock — measured, three layers each

<!-- model-sha1: 0b2f00b152a60a469f68d3e59e3027cf02edd140 | repo-head: 7d91a01 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-14 -->

Question (family comparison follow-up): AUSPAC's 100bp monetary responses are IH −0.41% and
BI −0.76% (R0) against MARTIN's dwelling ≈−2% and ECB-BASE's BI ≈−3%, in an economy where
investment — especially dwellings — is believed highly rate-sensitive. Why?

Evidence: `x5_investment_rate_channel.m` → `x5_investment_rate_channel.txt` (flow-exact leg
decomposition, both equations, R0 100bp eps_i; legs sum to the actual paths exactly) and the
re-run `mon_decompose.py` long-rate split at the current vintage.

## Dwellings: a disclosed 7–9× under-loading, plus architecture cushioning

1. **The only rate channel into the housing target is the user-cost leg, and its loading is
   the legacy magnitude.** `a_ih_i = a_ih_pi = 0` (retired at XM-H1, correctly — rates belong
   in the user cost); everything runs through `a_ih_uc = −0.3132` on `uc_h_gap`. XM-H1's own
   adoption note (register, 2026-08-09) records: *size deliberately UNCHANGED — reproduces the
   magnitude the retired policy-rate leg carried* (T2.7's σ_h = 0.26, a 2026-06-11 estimate),
   and *"the family's implied sensitivity is 7–9× larger (ECB-BASE −0.16, 'economically
   important'; FR-BDF −0.071) — an open, disclosed divergence, deliberately not closed here."*
   **This exploration converts that disclosure into the measured headline: it is the primary
   reason dwellings are 5× weaker than MARTIN.**
2. **The channel arithmetic on the IRF** (cumulated pp): the user-cost leg contributes −0.28
   to the target @Q8 (uc_h_gap peaks +0.33: mortgage repricing at ω_LH = 1 plus the
   capital-gains reversal), house-price legs −0.13, scarcity ≈0 ⇒ `ih_hat` trough −0.43. The
   short-run decline (trough −0.41 @Q6) is majority-delivered by the `c_eg` house-price
   momentum leg (−0.68 @Q8), NOT by the target.
3. **The PAC architecture cushions it**: `pac_expectation_pac_ih` contributes +0.28 @Q8 /
   +0.68 @Q12 — with a mean-reverting target the expectation term prices the recovery and
   offsets half the trough. Family-standard behaviour (wp2965 finds the same damping), but it
   means any under-sized target loading is doubly under-delivered in the IRF.

## Business investment: the long end falls, and the EC is too slow to carry the target

1. **The WACC's anchor moves the WRONG WAY relative to the family.** On the 100bp hike the
   10-year yield FALLS −0.19pp annualised @Q5 (pin: −0.047 %/q), against ECB-BASE ≈+0.25 and
   FRB/US-type behaviour. Decomposed (identity-exact): expected-rates component `i_10y_eh`
   +0.10pp ann @Q2 (the belief VAR prices the hike dying quickly and the rule later
   UNDERSHOOTING — cash is −0.17pp @Q40), swamped by the counter-cyclical premium
   −400·pv_u_gap = **−0.24pp ann** as unemployment rises. The net inversion guts the financing
   channel at source: `uc_k_gap` tightens only +0.26pp ann on impact and fades within a year.
   (The premium's regime-invariance is the closed §1.-48 ruling; its SIZE on this experiment
   is a separate, now-measured question. [unverified vs data: AU event studies put the 10y
   response to a 100bp cash surprise clearly positive — worth a proper citation before any
   re-adjudication.])
2. **What tightening survives is amplified but then transmitted at b0_ib = 0.096.** `rKB_hat`
   rises ~+0.9–2.2 (×100) via `a_rKB_uc`, `ib_hat` falls −0.48 @Q4 (−σ_nm·rKB ≈ −0.51, the
   XM-B1 CES channel working as designed) — but the EC transmits 9.6%/q of a TRANSIENT target
   dip, so the EC leg's cumulated contribution is actually **positive** from Q8 (+0.33 @Q12):
   by then actual IB (−0.96, delivered by the b3_ib accelerator −0.35 and its own momentum
   −0.41) has overshot the shallow target and the EC pulls it back up.
3. Net: AUSPAC's BI decline is an ACCELERATOR response to the output cycle, not a
   financing-cost response. ECB-BASE's −3% is the converse: NFC financing costs rise ~+0.6pp
   ann and persist, and their investment demand transmits it. The §1.-49 composition gap
   (AUSPAC routes the monetary drag through C; the family routes it through investment) is
   the joint print of these two facts plus the consumption stack.

## RESOLUTION (same day, principal-directed "implement all, testing carefully")

All three candidates were taken to estimation/adjudication; two landed, one closed negative:

**(a) ADOPTED — `a_ih_uc` −0.3132 → −0.4966, the estimate not the family value.**
`x6_ih_usercost.m` (three specs, object-identity first): the model-consistent replay objects
are UNIDENTIFIED (spec A: t ≈ −0.05; spec B: uc coefficient +1.68, t 2.6 — the procyclical-rates
endogeneity that presumably killed the original attempt), while the data-built composite
(spec C) gives A_UC = −1.65 pp per percent of uc (OLS t −2.5, HAC −1.8/−1.9, stable ex-COVID).
Under "never impose a stylised fact against a significant estimate", the family value (~−8)
cannot be imposed over spec C; transcribed a_ih_uc = −1.65×(1−0.699) = −0.4966. The ~5×
remaining family divergence stays OPEN and disclosed at the assignment site. Satellite
`aux_housing_inv.mod` a_ih_i synced to the live magnitude (−0.004966 effective) and
`h_pac_ih` REGENERATED (rate loading −0.00175 → −0.00253).

**(b) ADOPTED — `chi_i10y_pv` 4.00 → 1.00 (calibrated-disclosed re-size).**
Diagnosis sharpened at provenance: the 4.00 reproduced PEER-B's ri10y −0.55·rnu_gap damping —
but that is PEER-B's ENTIRE reduced-form 10y equation, and AUSPAC stacked it on top of an
explicit EH term: the b2_c defect class again (reduced-form total transplanted as an
increment). The old calibration note's "yield-curve inversion of empirical size" conflated the
SLOPE inverting (empirically true) with the LEVEL falling (contradicted by the AU
high-frequency evidence — RBA RDP 2023-04 (Hambur–Haque): action surprises move the long end
positively but attenuated [magnitude range, not point-verified]). At 1.00 the 10y response is
small-positive and EH-dominated (+0.09pp ann peak vs −0.19 before). The §1.-21 identification
instrument remains OWED; flight-to-quality damping retained at quarter strength.

**(c) CLOSED NEGATIVE — `b0_ib` stands at 0.096.** `x7_b0ib_model_object.m`: on the replayed
model-consistent EC object the data wants 0.024 free (t 0.55) / 0.002 offset-form (t 0.18) —
SLOWER than live, not faster. The slow transmission is the AU data speaking; do not re-chase.

**Acceptance (all post-change):** three BK gates PASS (one ratchet adjudicated: R1 EIG_PIN
+7.59e-05 rel — the ih_hat law is forward-solved in R1; R2 unmoved since the premium reads the
backward belief literal); VAR-gate ToT pins inside tolerance without re-pinning; pop/tot legs
pass; C21 fragility unchanged (same 8 pre-existing counterfactuals — the ray survived the
damping reduction); GN sums exact; Checks N/M/E/I/J PASS. 100bp monetary IRF (R0):
**GDP −0.375 → −0.42 @Q8** (MARTIN −0.45, ECB −0.5/−0.6); **BI −0.76 → −1.73 @Q10** (toward
ECB ≈−3 — the financing channel now prints); **IH −0.41 → −0.46** (the estimate is modest;
family divergence disclosed); C −0.79 → −0.83 (GE); **i_10y −0.19pp → +0.09pp ann** (sign
fixed). The §1.-49 composition residual narrows from the investment side.

## POST-RESOLUTION INVESTIGATION (same day): "dwellings still look weak" — ACQUITTED by the episode test

Post-§1.-50 the IRF gap to MARTIN remains (IH −0.47 vs ≈−2). Three further findings close it
as a NON-DEFECT:

1. **The PAC expectation cushion self-cancels target strengthening.** The x5 re-run shows the
   1.6× stronger user-cost leg moved the target dip −0.43 → −0.59 @Q8, but the regenerated
   `h_pac_ih` cushion grew in step (+0.28 → +0.39 @Q8; +0.94 @Q12): with a mean-reverting
   target and b0_ih = 0.54, the expectation term prices the recovery, so transient rate shocks
   are structurally smoothed. This is the PAC architecture (family-shared; the +1 PV
   restriction is closed). MARTIN's distributed-lag dwelling equation has no such offset —
   the IRF-scale difference is substantially ARCHITECTURE, not loading.
2. **The 2022–24 episode test ACQUITS the dwelling channel** (the same conditional-sim design
   that convicted consumption): model-imputed dwelling drag from the 425bp tightening is
   **−1.99 pp by 2024Q4 — larger than the ENTIRE observed decline (−1.28% cumulative)**, in a
   window when record population growth and the construction backlog pushed the other way.
   MARTIN-scale sensitivity (4×) would impute ≈−8 pp against that −1.3 observed total —
   implausible. The model's SUSTAINED dwelling rate-sensitivity is at the plausible ceiling
   already; the model-imputed house-price drag (−6.2 pp) is likewise at/above what the
   population-confounded observed record (net RISING prices) can support.
3. **The remaining under-loaded lever is the Tobin-q price leg, and it is calibratable but
   NOT recommended.** `a_ih_ph` LR = 0.144 is the old INSIGNIFICANT `b_ph_ih` ratio carried
   into the target at XM-H3 (ratio imposed at FR-BDF's 4:1, LEVELS kept legacy); FR-BDF's
   γ₂ = 0.55 is strongly estimated (se 0.036), and no AU estimate blocks a family calibration
   (unlike a_ih_uc). But scaling it up would push the episode-imputed drag further ABOVE the
   observed envelope. Verdict: leave; re-open only if an AU house-price-supply estimate
   materialises. (`beta_phuc = 0`, the second uc reader in the house-price equation, stays
   retired for the same reason — the house-price episode response is already at the ceiling.)

**Bottom line:** dwellings' IRF-scale gap to MARTIN is real but survives every out-of-sample
test the consumption overshoot failed; making the block more rate-sensitive would OVERSHOOT
the 2022–24 record. Closed as accept-with-evidence.

## Candidates as originally posed (superseded by the resolution above)

(a) **Re-estimate `a_ih_uc` on AU data** rather than carrying T2.7's re-routed magnitude —
    the XM-H1 disclosure already anticipated this. Family anchors: ECB-BASE −0.16, FR-BDF
    −0.071 (their conventions; a proper AU estimate must fix the regressor object first —
    the §1.-49 lesson). Expected effect: IH toward MARTIN's ≈−2 and some of the §1.-49
    C-vs-investment composition gap closes from the investment side.
(b) **Adjudicate the counter-cyclical premium's size under the monetary experiment** (10y
    sign vs event-study evidence), respecting the closed §1.-48 regime-invariance ruling.
(c) **b0_ib = 0.096**: the estimate is what it is (coefficient policy), but the slow-EC +
    transient-target interaction is the measured reason the CES user-cost channel cannot
    deliver an ECB-sized BI response; any re-estimation should watch the estimation-object
    identity of ib_hat's regressor.

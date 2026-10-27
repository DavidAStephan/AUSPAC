<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 54067129 | flags:  | written: 2026-10-27 -->
# PREREG RV3 — Tier 0 for RV2.5/I2, RV3.4 and RV3.6 (written before any run; DIAGNOSTIC, no model change)

Tool `tools/rv3_tier0.m`, run on the record of the moment (after batch A's landing, if it lands), R0 then MCE, T = 200, SP.T1's consumption
decomposition (EC, momentum, Y-gap, wage bill, financial legs, expectation; target components) reused verbatim.

- **(A) I2.** `AU_I10Y_GAP` reads `AU_PV_I` in R0, whose literal includes `1.0·(AU_IBAR(−1) − au_iss_dom)`, and `(1/40)·Σ AU_I_GAP(+k) + AU_TP_GAP` in MCE. A
  `res_AU_IBAR` impulse (+0.25 %/q) is printed in both. What would show the asymmetry: R0's 10-year moves with AU_IBAR, MCE's does not
  (AU_I_GAP is the rate net of AU_IBAR). No size predicted. Ruling question RVQ5 goes to the principal either way: the forward form is the landed
  Form A (ROW 10.4, Check MF), so the delegation does not change it.
- **(B) RV3.4.** The imported-fuel arm with the rule and the FX law ON (the comparator holds both; this is a mechanism read, not a reproduction). Read:
  which consumption term carries the R0 response and which is missing in MCE. The answer is not predicted.
- **(C) RV3.6.** Government consumption held +1 % of GDP (an approximation of the comparator's G-pin: d at Q1 then au_ecm_pac_g·d per quarter).
  Read: which target component lifts MCE consumption (+0.57 % on the comparator's arm against the class's +0.10..+0.14).
- **C1 (each decomposition):** the identity closes in MCE (max |resid| printed; in R0 the expectation is the remainder by definition).
Bars: none beyond C1 — these are reads for the principal's rulings RVQ13 and RVQ15 (both recommended "disclose"; RVQ13 "measure first").

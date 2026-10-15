<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | written: 2026-10-15 -->
# PREREG SP.I Tier 0 — interest-rate transmission in the consumption host (R236 "go to SP.I"; no model change)

Written 2026-10-15 before the run. Record 88479fdc3db3. Plan §1.-838. Tool `tools/sp_i_t0.m`, output `evidence/sp_i/sp_i_t0.txt`, token `SP_I T0: DONE`.

**FR-BDF** (wp736 eq. 59 and §4.6.1): the target carries α1·(r_LH − (ī − π̄)), the REAL household bank LENDING rate against its anchor
(α1 −0.95, estimated); the short-run equation carries the CHANGE in that gap (a wealth effect, −0.71). **AUSPAC:** the target's real-rate term
on the POLICY-rate gap (au_c_tw_i_live = −au_c_tw_pi_live = −0.0115 per point, FR-BDF-calibrated, kept by ruling R155); no short-run rate leg;
the lending rate AU_I_LH enters only through the debt-service gap.

**Measures.** The real lending-rate gap rlh = (AU_I_LH − au_lh_anchor − AU_PITAR_EFF) − AU_PI_GAP (the debt-service gap's nominal leg, less the
inflation gap; %/q), and its nominal counterpart.
- **(a) the short-run leg** (I1): Δrlh_t and Δrlh_{t−1} added to the live host, at the live (EC, L1) and on the profile (the h grid
  `evidence/sp_g/sp_d_pacnls_H.mat`, asserted; COVID dummies): coefficient, t against 0, BIC against the record; the nominal variant beside it.
- **(b) the long-run term** (I2, R155's test carried): DOLS (±2, NW4, ex-2020/21) of ln C − OCOR_L on (i) the policy-rate and inflation gaps
  (the record's regressors; the anchor −0.0115 / +0.0115), (ii) the real lending-rate gap, (iii) the nominal lending-rate gap: coefficients
  against 0 and against the anchor; residual AR(1).

**Reading rules.** I1 is adopted iff its coefficient is significant (|t| ≥ 1.96) with the expected NEGATIVE sign at the live speed and the BIC
is not worse than the record's by more than 2; it then goes to the principal with an R0 test in the clone (a new leg is not a parameter switch).
I2 changes only on a ruling that carries R155's test (the anchor's t on the same sample).

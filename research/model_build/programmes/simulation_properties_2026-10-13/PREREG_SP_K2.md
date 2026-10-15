<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | repo-head: 371766d9 | written: 2026-10-15 -->
# PREREG SP.K2 Tier 0 — the business-investment target's scale: trend labour supply vs actual output (no model change)

Written 2026-10-15 after K0/K1 were read and before this run (plan §1.-852, principal "yes" to K0 → K1 → K2). Tool `tools/sp_k2_t0.m`,
output `evidence/sp_k/sp_k2_t0.txt`, token `SP_K2 T0: DONE`. It reuses K0b's h grid (`evidence/sp_k/sp_k_pacnls_H.mat`, asserted against the
live h at the record point) and K0's host, legs and samples (ex-2020Q1–2021Q4 primary, full sample beside it).

**The question.** FR-BDF (eq. 63/44) puts ACTUAL market value added q in the target, at unit elasticity; ECB-BASE puts actual GDP. The record's
target `AU_IB_NM_TARGET = AU_IB_NM_O + σ·RKB(−1)` scales on TREND labour supply (AU_ELS_L), so the error correction sees no cyclical output.
Write q = q̄ + q̂: the variants ADD the non-mining cyclical output to the record's target, so the trend part, the growth-neutrality term and the
two expectation components are unchanged (the ll component AU_IB_NM_HAT already carries the non-mining gap YHAT_NM; adding q̂ to the target
makes it FR-BDF's eq. 64 split, where the expectation is formed on the gap and trend components).
- **K2a** + q̂ at unit elasticity, q̂ = (log AU_Q_NM − AU_QN_NM_L − AU_QADJ_NM)(−1) = AU_YHAT_NM_DEM(−1)/w_qn_nm (the actual VA gap the
  accelerator reads, undone of its weight), re-centred to zero mean over the sample so the target's average level is unchanged;
- **K2b** + YHAT_NM(−1) at unit elasticity (the model's non-mining gap state, re-centred);
- **K2c** the elasticity free: EC·φ·q̂ is linear given EC (coefficient γ = EC·φ), φ = γ/EC reported with its delta-method s.e.
For each: the profile over the K0b grid (optimum, EC interval, record point), the legs (L2, a_y, a_k) at the optimum, BIC against the record's
form at its own optimum.

**Reading rule (fixed now).** A variant is a candidate iff its BIC beats the record's (each at its own profile optimum) by more than 2 AND,
for K2c, φ is significant against zero (|t| ≥ 1.96). Unit elasticity (K2a/b) is FR-BDF's imposed theory value; K2c says whether the data
reject it (t vs 1). A candidate goes to the principal together with K0/K1's verdicts and an R0 knock-out of the candidate set (parameter and
history switches, no clone). No outcome is predicted.

**Stated limit.** Adding q̂ to the target without re-minting the ll component's companion assumes the AU_IB_NM_HAT belief is the
expectation of the cyclical target; FR-BDF's split has the same structure. The record's double count (disclosure 34) is not addressed here.

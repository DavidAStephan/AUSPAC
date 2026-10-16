<!-- model-sha1: 101ee68e5c8c217441ede43f1e0279fd2fc3e3c5 | repo-head: 43f6b32 | flags:  | written: 2026-10-16 -->
# PREREG SP.K5 Tier 0 — the mining-investment host's speed on Australian data (principal: "keep working ... lean ... keep in mind ECB-BASE")

Written 2026-10-16 before the run. Record 101ee68e5c8c (SPK6EL1). Plan §1.-852 item K5. Tool `tools/sp_k5_mining.m`, output
`evidence/sp_k/sp_k5_mining.txt`, token `SP_K5 MINING: DONE`, run in a scratch copy (`tools/sp_k5_t0.sh`). No model change.

**The record's host** (consumption_joint.mod, AU_IB_M): Δln IB_M = EC·(O(−1) − ln IB_M(−1)) + L1·Δln IB_M(−1) + pe_mining + GN·ΔO(−1) + a_p·ΔAU_PCOM_L
+ res, target O = c + 1.99·(1 − 0.5)·AU_PCOM_L + AU_ELS_L (the commodity quasi-rent), kind dl. EC 0.1269, L1 0.0742, a_p 0.0986 are the archived
reference's (ported); the block's native fit (not PAC-consistent) gives EC 0.013 (t −29.5 against 0.127), L1 0.29 (t +2.4), a_p 0.034. Neither
FR-BDF nor ECB-BASE has a mining host; the reference class for the speed is ECB-MC's country business-investment PAC (EC 0.12–0.41).

**Measures.** PAC-consistent concentrated NLS: for each (EC, L1) on a grid (EC 0.002, 0.005, 0.01..0.30; L1 −0.40..0.60 by 0.05, and the record's
point) the block re-mints h (`pac.update.expectation('pac_mining')`, the driver in the base workspace); the joint's pe and growth-neutrality
histories are rebuilt; a_p by OLS; ex-2020Q1–2021Q4 dummies primary, full sample beside it. Controls C-H (block h = joint h at the record point),
C-V (h and E move with EC).

**Reading rules (fixed now).** EC: the 95 % LR interval; 0.1269 REJECTED iff outside it; if rejected and the interval excludes zero, the optimum
is the candidate; if it reaches the grid's lower edge the speed is unidentified and a calibration inside the interval goes to the principal.
L1 the same on its LR set. a_p adopted iff |t vs 0| ≥ 1.96; if insignificant and its anchor rejected, to the principal. Any candidate goes to the
principal with an R0 knock-out (parameter switch, h from the grid) BEFORE any clone; a clone then runs Check MF and the PF leg in the clone.

## Addendum A (2026-10-16, after the Tier 0, BEFORE the knock-out)
Tier 0 (`evidence/sp_k/sp_k5_mining.txt`; C-H 2.8e-17; T 115): EC interval 0.010..0.030 (optimum 0.02; record 0.1269 REJECTED, LR 107), L1 set
+0.15..+0.45 (optimum 0.30; record 0.0742 REJECTED), both interior and excluding zero — IDENTIFIED candidates; a_p 0.14 (t 1.27; anchor not rejected —
kept). Same on the full sample. R0 knock-out `tools/sp_k5_knockout.m` (h and GN from the K5 grid): control; EC 0.02; L1 0.30; EC 0.02 + L1 0.30.
Measured: mining investment AU_IB_M and total AU_IB peaks on eps_tot_perm, eps_s, eps_i, eps_wdr (permanent arms over Q1..200), GDP on eps_tot_perm and
eps_i, whether R0 solves. A diagnostic for the principal; no bar.

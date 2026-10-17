<!-- model-sha1: f81e1a31c3aa34e62c641a381ecfdb2c52ff2236 | repo-head: 9d6e35b | flags:  | written: 2026-10-17 -->
# PREREG SP.P0 Tier 0 — the core price host on Australian data, PAC-consistently, against FR-BDF 2026 (principal: "Start on P0 and P1")

Written 2026-10-17 before the run. Scoping `SCOPING_SP_P_price_equation.md` §3 P0. Record f81e1a31c3aa. Tool `tools/sp_p0_pacnls.m` via
`tools/sp_p0_t0.sh` (a scratch copy; the block driver prices.m in the base workspace, h re-minted per grid point with
`pac.update.expectation('pac_pq')`), output `evidence/sp_p/sp_p0_pacnls.txt`, token `SP_P0 PACNLS: DONE`. No model change.

**The record's host** (`consumption_joint.mod:2563`): Δln PQ = EC·(TARGET(−1) − ln PQ(−1)) + L1·Δln PQ(−1) + pe_pq_o + GN·ΔO(−1) + 0.01·pe_pq_hat
+ a_w·PIW_GAP/100 + a_rer·RER_PQ_GAP(−1) + a_y·YHAT_NM_DEM + a_uck·ΔRKB_GAP; EC 0.2577 and L1 0.3037 PORTED, a_w 0.3488 ported, a_y 0.1544
CALIBRATED (FR-BDF 0.09 bridged), a_rer 0.0067, a_uck 0.001878. **FR-BDF 2026** (eq. 16): β0 0.05, β1 0.20, β2 0.09 on the output gap; no wage leg.

**Measures.** (EC, L1) grid: EC 0.002, 0.005, 0.01..0.30, 0.35..0.60 by 0.05 and the record's; L1 −0.30..0.90 by 0.05 and the record's. The joint's
pe histories rebuilt per point (`equation.evaluate`); legs linear (concentrated); ex-2020Q1–2021Q4 dummies primary, full sample beside. Forms:
(R) all four legs free; (F) FR-BDF's set: the demand leg only; (N) the record's legs held at their values (only the speeds free). Per form: EC and L1
95 % LR sets, the record speeds' LR, BIC; each free leg with t vs 0 and t vs its record value. Controls: C-H (block h = joint h at the record point),
C-V (h varies over the grid).

**Reading rules (fixed now, the SP.L0 rules).** EC (L1): the record's value REJECTED iff outside the 95 % set; an interior set excluding zero = an
identified candidate (the optimum); a set reaching the grid's lower edge = unidentified (a calibration inside the set goes to the principal). A leg:
re-estimated iff |t vs 0| ≥ 1.96 and its record value is rejected; a significant wrong-signed leg (theory: wage +, demand +, rer sign per the
record's convention, user cost +) goes to the principal, never adopted. FR-BDF's set (F) is reported against (R) by BIC. Any candidate → the principal
with an R0 knock-out (h from the grid) BEFORE any clone; a clone runs Check MF and the PF leg FIRST (the price host is an MCE host, W3e).

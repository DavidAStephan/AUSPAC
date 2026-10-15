<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | repo-head: 371766d9 | written: 2026-10-15 -->
# PREREG SP.K0c Tier 0 — deterministic terms in the business-investment host (R241; no model change)

Written 2026-10-15 before the run. The principal's rulings on §1.-854's four items: **R240** L1 stays at FR-BDF's 0.33 (disclosed; the data's
−0.20 is not adopted); **R241** for EC, a_y and a_k: "try adding some linear trends, trend breaks, etc." / "a few linear trends, dummies,
breaks" / "trends, breaks, dummies" — the SP.D3b (R220) design carried to this host. Tool `tools/sp_k_detrm.m`, output
`evidence/sp_k/sp_k_detrm.txt`, token `SP_K DETRM: DONE`. It reuses the K0b h grid (`evidence/sp_k/sp_k_pacnls_H.mat`, asserted to belong to
the live record) and profiles EC with **L1 held at 0.33 (R240)**; L2, a_y, a_k linear (L2 does not enter h, C-L2).

**Why a target trend is theory, not only fit.** The record's target log I* = c + ELS(−1) + σ·RKB(−1) holds log(I*/output-scale) constant
(FR-BDF eq. 63's log I*/K* constant). ECB-BASE lets the capital-output share drift (an HP-filtered S_K, WP 2315 eq. 11 and fn 11); a falling
relative price of investment goods raises real investment relative to output. A target trend or broken trend is that drift.

**Specs** (each with the record's legs L2, a_y, a_k; EC-scaled regressors are TARGET shifts, their coefficient is the shift itself):
- D0 none; **D1 COVID dummies 2020Q1–2021Q4 (the K0 primary; the comparison base)**; D2 D1 + host constant (a drift in growth);
- D3 D1 + target trend; D4 D1 + target step, date SEARCHED over 2000Q1–2022Q4 (sup-LR reported against Andrews' 5 % value ≈ 8.85 for one
  break, 15 % trimming); D4a/D4b the same step FIXED at 2008Q4 (GFC) and 2013Q1 (the mining-boom peak, non-mining weakness after it);
- D5 D1 + target trend + target trend BREAK (searched date); D6 D1 + host-growth step (searched date);
- D7 D1 + impulse dummies for the D1 optimum's outliers (|residual| > 3 s.e.; the quarters named).
For each: T, BIC, residual AR(1), the EC optimum and 95 % LR interval at L1 0.33 (does it now exclude zero? reach the grid edge?), the
record point's LR, L2 / a_y / a_k with t against zero and against the anchor, the deterministic coefficients with t. Under the BIC-preferred
spec the K1 accelerator forms (FR-BDF 2026's final demand ex-BI, ΔY_GAP(−1), ECB-BASE θ) are re-run.

**Reading rules (fixed now).** A deterministic term enters iff BIC improves on D1 by more than 2 AND its coefficient is significant
(|t| ≥ 1.96; a searched break must also clear the sup-LR 5 % value). Under the chosen spec EC, a_y and a_k are read by K0's rules (EC: the
interval decides rejection / identification; a leg is adopted iff |t vs 0| ≥ 1.96, else it goes to the principal with its anchor test). The
principal then rules on EC, a_y, a_k with this table beside §1.-854's knock-out; a deterministic term that lands needs its own clone (the
target's history changes). No outcome is predicted.

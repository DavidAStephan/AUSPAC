<!-- model-sha1: 67308d348c000df8de021dc7c35d8633f887a752 | repo-head: 1c68b7e | flags:  | written: 2026-10-16 -->
# PREREG SP.L2 Tier 0 — the dwelling target's composition against ECB-BASE and FR-BDF 2026 (principal: "Do both", 2026-10-16)

Written 2026-10-16 before the run. Record 67308d348c00 (SPL1L1). Tool `tools/sp_l2_t0.m`, output `evidence/sp_l/sp_l2_t0.txt`, token `SP_L2 T0: DONE`;
the live record and the L0 h grid (`evidence/sp_l/sp_l0_pacnls_H.mat`; the target's legs do not enter h). No model change.

**The record.** TARGET = O + a_uc·UC_H_GAP(−1) + a_hd·HD_GAP(−1) + a_ph·PH_GAP(−1) − a_pnew·(p_IH − p_C)(−1)/100, O = κ + ELS_L(−1)
(`consumption_joint.mod:2496-2499`; a_uc −0.4966, a_hd 0.301, a_ph 0.0434, a_pnew 0.1736, all ported). The PAC expectation forecasts O (dd) and
AU_IH_HAT (ll), a belief on the sector output gaps, the rate gap and the inflation gap (`:2502`) — NOT the four legs: the SP.K4b inconsistency
(ECB-BASE WP 2315 eq. 14: the expectation is the PV of the SAME target's changes). **ECB-BASE**: target on output, the user cost (−0.16) and the
relative house price (+1.06). **FR-BDF 2026**: on the PV of household disposable income, relative new (−1.43) and existing (+0.38) house prices, the
centred real user cost.

**Measures.** (EC, L1) profiled on the L0 grid for each form; a_y held at 0.218 (R261), a_c (DLN_PH(−1)) free; ex-2020Q1–2021Q4 dummies primary, full
sample beside. Control C-T: the target rebuilt from its components equals AU_IH_TARGET's history (max |diff| < 1e-9).
(A) the record target; (B) the four legs FREE (coefficient γ_k = EC·a_k, a_k = γ_k/EC at the optimum: t vs 0 and vs the record loading);
(C) the composite O + AU_IH_HAT (the ECB-BASE PAC structure, the SP.K4b form); (D) O + HAT + the four legs free;
(E) A + φ·S_Y, S_Y = ln YER − ELS_L demeaned (ECB-BASE's output scale); (F) A + φ·S_I, S_I = ln HH_DIR − ELS_L demeaned (FR-BDF's income scale;
HH_DIR is real compensation, the model's household-income object) — φ free (t vs 0 and vs 1) and at 1; each scale object's history drift (pp/q).
BIC per form (linear parameters counted; the speeds are profiled in every form).

**Reading rules (fixed now).** C is a candidate (the PAC-consistent structure) if its BIC is no worse than A's by more than 2 (SP.K4b's standard: the
data indifferent → theory decides); it then goes to the principal with an R0 knock-out, then a clone with the PF leg FIRST (the K6 lesson: an unsmoothed
output term broke W3e; HAT is smoothed). A leg in B is a re-estimation candidate iff |t vs 0| ≥ 1.96 AND its record loading is rejected (|t vs anchor| ≥
1.96); a significant WRONG-signed leg (theory: uc −, hd +, ph +, pnew −) goes to the principal, never adopted. A scale (E/F) is a candidate only if its
object is stationary (|drift| < 0.01 pp/q) and BIC improves by ≥ 2; φ imposed at 1 unless the free estimate rejects 1. Every candidate goes to the principal
before any clone.

## Addendum A (2026-10-16, after the first run, BEFORE reading any form) — the control C-T failed on a constant
The first run's C-T: AU_IH_TARGET's history = O + Σ a_k·leg_k − 0.16896 EXACTLY (sd 0, 1997Q3–2026Q2; `evidence/sp_l/sp_l2_t0_run1.txt`); the legs'
loadings reproduce exactly (OLS of TARGET − O on the legs returns the record loadings). So forms B, C, D (built on O, which lacks the intercept)
were missing a constant EC·0.169 that A carries — B's EC 0.18 and hd −9.3 are that artefact, not a reading. Fix (applies to every form): a free
constant column in the host regression (EC × the target's intercept), counted in BIC. The reading rules are unchanged.

## Addendum B (2026-10-16, after the run, BEFORE any ruling)
`evidence/sp_l/sp_l2_t0.txt` (C-T: a constant −0.16896, sd 2.5e-16; T 115). Ex-2020/21, each form with (EC, L1) profiled and a free constant:
A record BIC −696.70 (EC 0.07, interval 0.02–0.13; the landed 0.05 inside, LR 0.44); **C O + HAT −696.63 (EC 0.07, same interval) — within 2: a
CANDIDATE under the rule** (full sample −726.12 vs −726.29). B legs free −682.06: uc −0.06 (t −0.04), ph +0.07 (t 0.20), pnew (as a loading on −relprice)
−0.68 (t −0.38) — insignificant, record loadings not rejected; **hd −9.86 (t −3.53; full sample −8.71, t −2.34) — significant and WRONG-signed (theory +)
→ the principal, not adopted**. E output scale: S_Y drifts +0.050 pp/q (non-stationary), φ_Y −1.69 (t −0.86), BIC −692.66 — no candidate. F income
scale: S_I drifts +0.163 pp/q, φ_I −1.59 (t −3.93, wrong-signed), BIC −699.75 — no candidate (non-stationary; wrong sign). R0 knock-out (record,
`evidence/sp_l/sp_l2_ko_*.txt`): the four legs off → dwellings on +100 bp −0.81 → −0.77, on FX −0.29 → −0.27, on G / consumption unchanged; hd off alone
→ no change. C itself needs an equation change (HAT into the target), so its responses need a clone (PF leg first).

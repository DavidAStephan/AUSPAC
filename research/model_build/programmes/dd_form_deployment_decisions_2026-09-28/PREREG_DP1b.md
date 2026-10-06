<!-- model: record L165A 44b24ff0677f (DP3 + DP5) | written 2026-09-28 BEFORE apply_DP1.py re-ran | R138 + R143 -->
# Pre-registration: DP1b — θ_h = 0.323 re-lands under R143

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 0955470c980d (v24, R143). R8 block status: EMPTY (§1.-323/-324).

## §0 The object
PREREG_DP1.md §0 unchanged (one literal, `apply_DP1.py`, ESTIMATED S3 0.3230, t 2.05; live-only; C-PV strict, no allowance). What
changed since DP1's revert (§1.-680): **R143** (§1.-687) — LR4/eps_pibar_perm/HY/{AU_K, AU_KB_NM} are slow-mode family rows, disclosed
within 3 × tol or no worse than the record's LR_REF; and the tree now carries DP3 and DP5 (L165A).

## Per-row gates — PREREG_DP1's P1–P7, unchanged, with P6 read under R143
P6 STOPs on a NEW kill-class row as mini_score.py reports it (which now applies R143); the two ruled rows are disclosures, reported with
their Q100/Q160/Q200 numbers. Any OTHER new LR row, or those two beyond their caps, still STOPs.

## Predictions (Tier 0 on L165A, R0, `evidence/dp1b/tier0_allarms.txt`; NOT STOPs)
| arm (R0) | record L165A | θ_h 0.323 |
|---|---|---|
| eps_i u-gap peak | +0.311 @Q11 | +0.231 ± 0.01 @Q12 (band +0.11..+0.22: 0.01 outside) |
| eps_g u-gap impact | −0.551 @Q2 | −0.551 ± 0.005 (unchanged) |
| eps_g policy-rate peak | +0.372 | +0.280 ± 0.01 (band +0.22..+0.28: at the edge) |
| eps_c policy rate (D3 +) | +0.217 | +0.161 (holds) |
| eps_s policy rate (D3 −) | −0.355 | −0.307 (holds) |
| **eps_s unemployment (D3 AGREE+, standing −)** | −0.594 @Q17 | **+0.570 @Q3 — REGAINS** (a lobe crossing) |
- Tier-0 sign changes: 6 — eps_s/unemployment (rate and gap: the REGAIN above), eps_c/dwelling, eps_s/imports, eps_ustar A/CPI,
  eps_pop_bar B/CPI (lobe swaps; none on a class AGREE row — eps_s imports SPLIT, the others unbanded). **No D3 row predicted LOST in R0.**
- The mini: the two R143 rows are expected as family disclosures (DP1: +0.0595 / +0.1235); every other LR row as on L165A.
- W3E-R: HH_COR ρ1 within ±4e-4 of 0.98628, N_MKT within ±1e-3 of 0.98328 (L165A values).

## Kill clauses at DP7b: STANDING_CLAUSES @ 0955470c980d; D0–D5.

---
## §5 OUTCOME (2026-09-28): LANDED PROVISIONAL — register §1.-688
Every STOP passed; the two R143 rows disclosed (+0.0593 / +0.1232 @T). Miss: HH_COR ρ1 0.98549 vs 0.98628 ± 4e-4.

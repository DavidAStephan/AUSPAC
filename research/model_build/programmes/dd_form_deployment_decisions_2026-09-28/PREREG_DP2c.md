<!-- model: record L166A, joint blob 5c887c9bd23f | written 2026-09-29 BEFORE apply_DP2.py re-ran | R139 + R144 + R147 -->
# Pre-registration: DP2c — the mining re-weight, re-run under R147 (C-Q1 scored after the recalibration)

Clauses: dd_twin/aux/STANDING_CLAUSES.md @ 0955470c980d. R8 block status: EMPTY.

**Everything in PREREG_DP2b.md stands** — the rule and value (ε_mining(Q100) 0.0663 → φ_fo_w_qn_m 0.046410, measured on THIS tree,
`evidence/dp2/tier0.txt`, model 5c887c9bd23f), the apply script, R144's allowance, every prediction and every STOP — with ONE change:

**R147 (register §1.-693):** P5 (C-Q1) is scored on the RECALIBRATED no-shock path: the chain runs `CQ1_AFTER_RECAL=1`, so step 5
(`run_unconditional.sh 200` + Check RC) runs before step 4, and C-Q1 compares the post-row no-shock projection under its own fresh
calibration with the pre-row projection under its own. **The bar is unchanged: |100·Δlog AU_YER| at Q1 ≤ 0.005 %.** A failure still reverts.

Disclosed from DP2b (§1.-689): with the calibration HELD the Q1 effect was +0.0054 %; the recalibrated reading is new and not predicted.

<!-- model-sha1: 2ef81f8c041234f1c1a64baea6ea997fca2238c2 | repo-head: efa19e3 | flags:  | written: 2026-10-18 -->
# PREREG SP.W1 — the wage lag calibrated 0.14 and a consumer-price indexation leg (principal R276: "calibrate at 0.14; add indexation")

Written 2026-10-18 before the run. Record SPP6BL1 (4c66024e). The wage law (`consumption_joint.mod` AU_W): Δln W = λ·Δln W(−1) + (1−λ)·π̄/100 + (1−λ)·Δprod − κ·PV_U/100
− rw·ΔRW(−1) − ecm·RW(−1) + spill. **Change:** λ = 0.14 CALIBRATED (R276; the ex-2020/21 estimate on the VA-price history is 0.142, t 1.72), and an indexation leg
γ·(π_CPI(−1) − π̄)/100 with π_CPI = 100·Δln AU_PQ (the CPI, ABS 6401 — the same actual series AU_PIBAR adapts to), the price weights λ + γ + (1−λ−γ) = 1 (dynamic
homogeneity kept: the anchor weight becomes 1−λ−γ; productivity stays 1−λ). FR-BDF 2026: β1 0.25 on (π_C,t−1 − π̄); ECB-BASE: δ 0.14 on π^C.
**Tier 0 (`tools/sp_w1_t0.py`, `evidence/sp_w/sp_w1_t0.txt`; MATLAB-free, the live dbase):** OLS of γ with λ held at 0.14 and the other legs held (wages.m's
frame), 1995Q1–2026Q2 ex-2020/21 primary, full sample beside; also (λ, γ) jointly as a comparator. **Rule (fixed now):** γ adopted iff 0 < γ̂ and |t| ≥ 1.96;
if insignificant or wrong-signed, γ is CALIBRATED at ECB-BASE's 0.14 (the closer reference; FR-BDF's 0.25 beside) unless the estimate's 95 % interval excludes it,
in which case the principal decides. Then a lean clone (pilot, C1 one new parameter, P1, Check RC, the PF leg, the mini incl. eps_pibar_au, eps_pQ_nm) and the
landing battery.

## Addendum A (2026-10-18, after the Tier 0) — gamma adopted
`evidence/sp_w/sp_w1_t0.txt`: ex-2020/21, lambda held 0.14: **gamma 0.276 (s.e. 0.123, t 2.25; 95 % 0.04–0.52)** — adopted by the rule (FR-BDF 0.25 not
rejected, t 0.21; ECB-BASE 0.14 not rejected, t 1.11); jointly lambda 0.173 (t 2.00), gamma 0.275 (t 2.23); full sample gamma 0.108 (t 0.70). `apply_SP_W1.py`:
wages.mod reads AU_PQ (the CPI) and carries + au_w_index·diff(log(AU_PQ(−1))) with au_w_anchor = 1 − λ − γ; wages.m sets λ = 0.14 (CALIBRATED, R276) and
re-estimates γ every pilot by the rule above (falling back to 0.14 if not significant). Clone `tools/sp_w1_clone.sh`.

## Addendum B (2026-10-18, written while the clone runs, after its pilot and before any battery result) — the Tier 0 frame was wrong; the rule calibrates gamma at 0.14
The clone pilot's wages report: the in-block OLS gives **gamma +0.1727, t 1.48** (lambda held 0.14; ex-2020/21, T 118), not the Tier 0's +0.2762 (t 2.25).
By the rule fixed in the header (insignificant, 95 % interval about −0.06..+0.40 contains 0.14), **gamma is CALIBRATED at ECB-BASE's 0.14**; the clone
carries lambda 0.14, gamma 0.14, anchor 0.72 (P1 printed it). **Cause, measured:** the two frames read identical data (every wage-frame series in the clone's
and the record's `dbase_updated.mat` differs by 0) and identical held coefficients, but `wages.m` REBUILDS `AU_PV_U` from the belief states (ROW 4a-B3;
report: sd 0.000716) while `sp_w1_t0.py` read the `AU_PV_U` stored in `dbase_updated.mat`, a different object (sd 0.000194). The lambda-only fit shows the
same gap (Tier 0 frame +0.179; block +0.1424). The Tier 0 measured the wrong object; Addendum A's "adopted" is withdrawn and the block's own estimate,
which the rule was always to be applied to, governs. Nothing else in the plan changes. Disclosure 30 will say: lambda and gamma both calibrated at 0.14
(ECB-BASE), gamma's estimate +0.17 (t 1.48) on the actual CPI. Filed, not acted on: `dbase_updated.mat`'s `AU_PV_U` is not the wage block's object —
any tool reading it as the wage law's slack term reads something else.

## Addendum C (2026-10-18, after the clone's mini, before any T=300 run or landing battery) — one non-family LR row tips; the T = 300 test first
The clone (pilot ALL PASS, C1, P1, Check RC, PF leg ALL WALLS PASS with the W3e witness 9.20e-03 vs the record's 8.88e-03 under its 1e-2 bar, HY TIER 1, Check MF)
ran the mini (9 arms × 3 regimes, `evidence/sp_w/clone_w1/clone_mini.log`): 553 PASS, 11 FAIL. Against `auspac/aux/lr_pin.txt`: every pinned-open MCE row is at
or inside its pinned value (AU_G −0.0113 vs −0.0117; AU_K −0.0194 vs −0.0292; AU_KB_NM −0.0356 vs −0.0558; K_over_YSTAR −0.0127 vs −0.0191; eps_pibar_perm AU_KB_NM
+0.0731 vs +0.0924); R0 RER −0.0188 = the pin. **Two rows tip:** HY eps_pibar_au RER −0.0227 (record −0.0215, CONVERGING) — an R96-family row within its
R99 cap max(3 × 0.01, 0.0215) = 0.03: disclosed, not a kill; and **HY eps_pibar_au AU_IB −0.0126 (record −0.0117, CONVERGING), FAIL MOVING** — AU_IB is NOT in
R96_OBJS (`check_lr_neutrality.py:72-73`), so at the landing battery's D0 it would be a NEW failure, a kill. Its path is non-monotone (Q100 −0.0095, Q160 −0.0298,
Q200 −0.0126), the slow-capital-mode pattern of R143/R203. **Test (fixed now, the R203 precedent):** the eps_pibar_au arm in HY at T = 300 on the clone AND on a
scratch copy of the record (`tools/sp_w1_t300.sh`), reading AU_IB, AU_KB_NM, AU_K, RER. If AU_IB passes (|dev@T300| ≤ tol 0.01) on the clone, the row is a slow row
still converging at T = 200 and the case goes to the principal for an R203-style re-judgement before the live battery; if it fails at T = 300, the row is a real
long-run deviation and goes to the principal as a kill candidate with a rework proposal (R272). No landing battery runs before the principal rules.
**Result (`evidence/sp_w/clone_w1/t300.log`, T = 300, HY eps_pibar_au):** clone AU_IB **−0.0011** PASS, AU_K +0.0026, AU_KB_NM +0.0030, RER −0.0033 (all PASS);
record AU_IB −0.0009, AU_K +0.0008, AU_KB_NM +0.0002, RER −0.0030 (all PASS). The AU_IB row is a slow row converging after T = 200 on both models (clone at
T = 300 within 0.0002 of the record). By this addendum's rule: **to the principal for an R203-style re-judgement before the live battery.**

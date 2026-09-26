<!-- model-sha1: bd5a45a58922 (the record, L149A) | written 2026-09-26 | register §1.-621 onward -->
# NL rows: pre-registrations and results (SCOPE.md §3; ruling R101)

## NL0 — the wedge probe (no model change) — DONE
`nl0_wedge_probe.m` → `nl0_wedge_probe.txt`. R0, T = 200. The exact object is computed ex post from the same simulated inputs:
- **A1, dwelling capital:** the dynamic wedge is negligible, at most ~3 % of the response. What matters is structural: the linear chain
  and the exact `AU_KH` are two live, disagreeing objects, 0.31 log pts apart over history. **Convert.**
- **A2, mining capital:** on eps_tot_perm the linear stock over-accumulates ~11 % at Q40 (+0.433 vs +0.391); the two converge by Q200.
  **Convert.**
- **B1, the unemployment gap:** the linear form overstates every response by ~4 % (eps_g Q1 −0.570 vs −0.549), and by 0.03 pp at most on
  the no-shock path. **Convert** (R101(c)).

## NL1-A1 — dwelling capital: the level object reads the exact stock — pre-registration (before the build)
- **Change** (`apply_NL1A1.py`):
  - `supply.mod`: `AU_KDW_L = AU_KDW_L(-1) + AU_K_DW_G + au_g_y/100` becomes `AU_KDW_L = log(AU_KH)`. The exact PIM stock, same δ_h, is
    already live and read by potential and `AU_HD_GAP`.
  - `supply.m`: its history becomes `log(AU_KH)` (built by `build_dbase`, above supply in the pilot).
  - `build_sector_layer.m` then re-inverts `AU_QADJ_DW` on that history, so dwelling VA at launch is unchanged (R101(e)).
  - **Left alone deliberately:** `AU_K_DW_G`, the growth-gap state the demand accumulators read. Row A3 owns it, and it is where the
    baseline's non-closure once lived (N1.6).
  - F2 prose: the stale "ALL FIVE ARE UNWIRED" comment and message (AU_Q_DW reads AU_KDW_L).
- **Reach:** `AU_Q_DW` → the market-GVA residual `AU_Q_NM` → the market demand gap and every reader of it. Every shock that moves dwelling
  investment reaches it.
- **Bars:** pilot ALL PASS by its log; Check H (identity histories) on the new history; mini on the default four LR arms plus eps_i (any
  new LR FAIL reverts); the NL1 phase battery (a new D0 failure, a lost D3 sign, any D5 wall or an implausible cell reverts).
  **Prediction: none.** The probe says the dynamic wedge is small; the row removes a duplicate object and is judged on the walls.

### NL1-A1 RESULT — ✅ LANDED PROVISIONAL (R97; scored at the NL1+NL2 phase battery; register §1.-621)
Build **620a886c6708**.
- Pilot ALL PASS (by its log). **Check H PASS** on the new history. Calibration fresh (YUP −0.007275 → −0.007189).
- **Mini: 0 new failures.** The 4 rows it flagged are exactly the record's pinned eps_i rows (MCE/HY NFA/GDP, AU_X), equal to ~1e-5.
- The chain's stop rule was fixed to count only rows the pin does not already carry (`mini_newfails.py`).
- NL1 has one row, so its battery is merged with NL2's (R97: one battery per phase; attribution by bisection if it kills).

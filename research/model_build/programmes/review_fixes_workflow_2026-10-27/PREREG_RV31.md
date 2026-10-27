<!-- model-sha1: 66a8577367429b5cfe6525977230deaa725ed535 | written 2026-10-28 before the run -->
# PREREG RV3.1 — Tier 0: is a long-rate leg in the exchange-rate law AU-significant? (RVQ10)

**Question (workflow RV3.1, ruling RVQ10).** The reference's `s_gap` law carried a lagged real long-rate differential
(`archive/au_pac.mod:2878`, `alpha_s_rlong` = 0.02 on a FRACTION `s_gap`); its port was reverted at row 8.3 (§1.-417) and
disclosure 24 says term-premium shocks barely move the AUD. RVQ10: build the leg if the AU estimate is significant and row 8.3's
walls hold, else disclose. This Tier 0 is the measurement only. Diagnostic, no model change, no battery owed.

**Frame (the block's own, `feedback_tier0_in_the_block_frame`).** `auspac/data/dbase_updated.mat` as the live pilot (07:3x, model
66a857736742) left it; the block's OLS range 1995Q1..2026Q2; the law's fixed terms at the compiled values (au_s_uip 0.0185,
au_s_tot 3, au_s_pi 0.2, au_s_nfa 1.125e-4). LHS y = AU_S_GAP less the fixed terms; the law has no constant.

**Control (measured on the record before any added leg).** OLS of y on AU_S_GAP(-1) alone must reproduce the block's printed native
estimate `au_s_rho native +0.979791` (financial_block_report.txt:62) to |Δ| ≤ 1e-4. If it does not, the frame is wrong: STOP, report,
no ruling.

**Legs (all lagged one quarter as in the reference; %/q, the model's rate unit; US 10-year = FRED GS10, quarterly mean, /4).**
- D_A (the reference's object, real): (AU_I10Y_GAP − AU_PI_GAP) − (US10_gap − AU_PI_US_GAP), US10_gap = GS10/4 demeaned over the range.
- D_B (real, both 10-year rates HP-detrended, λ 1600, symmetric construction).
- D_C (nominal): AU_I10Y_GAP − US10_gap.
- AU_TP_GAP alone: reported for its history's sd only (R303 holds TP at its steady state on history, so no estimate is possible).

**Bar (set now).** "AU-significant" = on D_A, the coefficient is NEGATIVE (a higher AU long rate appreciates the AUD; AU_S_GAP < 0 is
an appreciation) with Newey–West (4 lags) |t| ≥ 1.96. D_B and D_C are robustness reads, printed, not the bar.

**Decision.** Significant ⇒ RVQ10 provisionally "build" and the build row (clone, the 8.3 walls: HY baseline solvable, MCE eps_s sign,
RI.B's RER late/peak ≤ 1e-2) is the batch-D candidate. Not significant ⇒ RVQ10 provisionally "disclose" (line 24 states the estimate).
No prediction of the estimate is made (`feedback_predict_nothing_from_one_equation`).

**Frame correction (10:12, before any estimate was read; the bar is unchanged).** The first run on `dbase_updated.mat` gave the control
0.981646 (|Δ| 1.9e-3, CONTROL FAILED, kept as `evidence/rv3/rv31_tier0_dbase_updated_CONTROL_FAILED.txt`); so did the block's own
database dumped AT the OLS (clone pilot, an env-guarded `save` after `financial.m:1106`, clone only; pilot ALL PASS, blob 66a857736742).
dyn_ols's own record (`oo_.ols.AU_S_GAP`) showed why: its sample is **1995Q2..2026Q2, 125 obs** (the range's first quarter is spent on
the lag), and on that sample this LHS reproduces 0.979791 exactly. The Tier 0 now runs on dyn_ols's sample and the dumped frame.

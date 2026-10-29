<!-- model-sha1: 3915c7383beb1e2604c4bb96f53b089383c14286 | written 2026-10-29 before any batch-H run -->
# PREREG RVH — batch H: R374, the live hours target is the current-quarter CES conditional labour demand

The principal, 2026-10-29, on the diagnosis of §1.-1068 (employment flat for six quarters after a rate rise): "Labour-demand target"
(ruling R374). Apply `apply_RVH.py`; chain `tools/rvh_chain.sh` (clone → apply → syntax → ROW SCREEN RVH → C1 → PURPOSE Tier 0 in the clone
→ launch trigger → live → landing battery RVHL1 → examples → sector probe → sweep).

## What changes
- The LIVE `AU_L_HAT` (joint model; `apply_live_n_target.m`, new form `ld`, now the default of `build_joint.m` / `build_joint_pf.m`):
  `au_nlive*au_n_mkt_w*(AU_Y_GAP − au_ces_sigma*AU_RW_L) + au_l_hat_pop/(1−au_l_hat_rho)*AU_DPOP_BAR(−1) + res_b_lhat` — the long run of the
  retired smoother (loadings 1 and −σ, N1.14b) without its partial adjustment (ρ 0.743) and without its extra lag. The host still
  error-corrects on `AU_L_TARGET(−1)`.
- The BELIEF `AU_L_HAT` (employment.mod, the Okun map on AU_U_GAP) and so `pe_l_hat` and the minted h-vector are UNCHANGED.
- MCE (`build_joint_mce.m`): the referenced form reads `X_AU_YGAPREF(+1)` / `X_AU_RWREF(+1)` (the fill puts the reference at t−1 in column t).
- `au_n_rw` leaves the joint model (the `ld` form reads −au_ces_sigma directly).

## Measured before (`evidence/emp_mon/emp_mon_tier0.txt`, record 3915c7383beb)
R0 +100 bp: employment −0.003 % at Q4, −0.012 % at Q6, −0.095 % at Q12; unemployment +0.003 pp at Q4 (4 % of its +0.077 peak at Q12).

## Bars
- **C1:** var and varexo sets unchanged; parameters: exactly `au_n_rw` removed.
- **Screen RVH:** S1–S6 PASS (pilot, Check RC, PF gates ALL WALLS PASS with the planted control firing, Check MF).
- **PURPOSE (the row's own test, calibrated on its control):** R0 +100 bp, unemployment gap at Q4 ≥ 25 % of its own peak. The record
  measures 4 % (fails); FR-BDF 2026's line is at 37 % (h = 3 of a 0.126 peak) and FR-BDF 2019's at 28 %. Below 25 %: STOP to the principal,
  nothing lands.
- **Launch trigger → STOP:** |YUP| more than twice the record's, or GDP or consumption at Q1–Q4 more than 1 pp from the record.
- **Landing battery RVHL1:** NO KILL. Shocks the current-quarter real-wage read reaches, named in advance (row 12.7's lesson, §1.-450):
  eps_pQ_nm (cost push), eps_s (exchange rate), eps_tot_perm, eps_g — D3 judges their signs; a new disagreement is a kill.
- **Not predicted:** the size of the unemployment peak and the class-table cells (read, not bars).

## Addendum A (2026-10-29 11:40) -- quick solves first, at the principal's request ("just do a var/mce solve"); one spec in all regimes
The first chain was stopped in its screen (no measurement read). Quick solves on the clone (`evidence/rvh_quick/`):
- **R0** (`r0_clone.txt`): +100 bp employment −0.044 % at Q4 (record −0.003), trough −0.156 % at Q8; unemployment +0.040 pp at Q4 = 31 %
  of its +0.128 peak at Q8 (record 4 %, peak +0.077 at Q12). The PURPOSE bar is met on the clone.
- **MCE, record** (`mce_record.txt`): already prompt — unemployment +0.067 pp at Q4, peak +0.100 at Q8 (model-consistent expectations
  front-load the smoothed target).
- **MCE, clone, first form** (`mce_clone.log`): the referenced form read the reference at `(+1)`; Dynare made the exogenous lead an auxiliary
  its initialiser could not set, and the drive-off reference solve diverged. **Changed** to read the reference at t with the marker
  `au_l_ref_t = 1`, which the two fill sites (`pf_solve_auspac.m`, `condition_path_surprise.m`) read; without the marker both are
  byte-identical to before. Re-solved (`mce_clone.txt`): no-shock and shocked relres ≤ 2.2e-14; unemployment +0.213 pp at Q4, peak +0.219
  at Q5, a dip to +0.007 at Q10 and a second rise to +0.058 at Q14 — the market-hours host's underdamped roots (disclosure 44), exposed by a
  prompt target.
- **The principal ruled one specification in every regime** ("wouldnt it be more in line with other models to have one spec across
  equations and all that changes is the expectations formulation?"; then "yes please, land now"): R374 applies to R0, HY and MCE.
Bars unchanged. The apply now includes the MCE fill change; its code equals the clone's tested code (comments aside).

## Addendum B (2026-10-29 13:55) -- RVHL1 KILL at D3; reverted
Screen RVH PASS (S6 ALL WALLS PASS, Check MF PASS); C1 PASS; PURPOSE MET (u at Q4 = 31 % of its peak +0.128 at Q8); launch trigger PASS
(consumption −0.26 % at Q4, GDP −0.10 %). **RVHL1:** D0 13 standing, no new; D1, D2′, D5 PASS; **D3 FAIL (KILL): MCE eps_tot_perm
dwelling investment +0.059 % at Q3 (was −0.065 %; class −)**. Waived by standing rules but material: **eps_s (10 % appreciation)
unemployment −0.69 / −0.94 / −0.70 pp (R0 / MCE / HY; was +0.35 / +0.33 / +0.35; class +) while GDP falls −1.10 %** (R59 waiver), and
eps_eff_bar CPI flips at its peak (R77 waiver). The named risk of this prereg — the current-quarter real-wage read reaching the price and
exchange-rate shocks (row 12.7, §1.-450) — is what fired: the CES leg −σ·AU_RW_L now acts in the quarter at full long-run weight.
Reverted (`git checkout -- auspac`; record pilot, export and recalibration re-run; joint 3915c7383beb). Evidence `evidence/rvh/`
(RVHL1_class_table_report.txt, chain.log; auspac/ledger/RVHL1.done kept as the kill record).

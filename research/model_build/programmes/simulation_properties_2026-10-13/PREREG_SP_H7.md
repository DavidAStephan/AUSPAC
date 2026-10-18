<!-- model-sha1: 2ef81f8c041234f1c1a64baea6ea997fca2238c2 | repo-head: efa19e3 | flags:  | written: 2026-10-18 -->
# PREREG SP.H7 — AU_W becomes compensation per EMPLOYEE (audit H7; principal R277 under R272)

Written 2026-10-18 before any MATLAB run. Built on the record after SP.W1 and SP.H4 (the apply script is independent of SP.H4's and composes with it
in either order, checked on scratch copies). The stamp above is the record at writing.

## The object
`AU_W = AU_COE ./ AU_N` (`build_dbase.m:253`): COE over ALL employed persons, the self-employed included, although COE pays only employees and owner
managers of incorporated enterprises (OMIEs; SNA employees of their company). The comment beside it already calls it "compensation PER EMPLOYEE";
it is not. The audit (H7, HIGH) also flagged per head vs per hour. **Per head stays:** FR-BDF and ECB-BASE both model compensation per employee, and
AUSPAC's real-wage gap and price ULC are per head (`AU_PROD_LAB` = output per person employed). The defect is the denominator.

**Data (done, MATLAB-free):** `data/build_lfs_employee_shares_q.py` reads ABS 6291.0.55.001 EQ05 (employed persons by industry division × status in
employment of main job, Feb 1991–Feb 2026, released 26 March 2026; `data/abs_rba/lfs_status_in_employment/EQ05.xlsx`) → `data/lfs_employee_shares_by_sector_q.csv`:
share_j = (employees + OMIEs) / employed for tot, mkt, m (B), ag (A), nmk (O+P+Q), Original and SA (log quarter-of-year means removed; effects ≤ 0.5 %,
agriculture ≤ 2 %). **Control C-T PASSED:** EQ05's totals equal Table 08's (`6291008.xlsx`) at all 141 mid-quarter months (0.000 thousand) and the employee
shares agree to 4e-10. Shares 1991Q1 → 2026Q1: all 0.852 → 0.916, market 0.851 → 0.904, mining 0.984 → 0.995, agriculture 0.384 → 0.673, non-market 0.968 → 0.952.

## Tier 0 (`tools/sp_h7_t0.py`, `evidence/sp_h7/sp_h7_t0.txt`; record dbase, the all-industry share)
The real-wage gap's object, before its constant: RW_unadj = log(COE/N) − log P_NM − PROD_LAB (the record: the UNADJUSTED wage share) vs RW_adj = RW_unadj − log s_E
(per employee: the ADJUSTED wage share, AMECO/ECB-BASE). 1995Q1–launch: unadjusted trend **+12.1 pp**, sd 0.045, ADF t −0.46, AR1 0.974 (half-life 26 q);
adjusted trend **+4.4 pp**, sd 0.032, ADF t −1.31, AR1 0.919 (half-life 8 q). Ex-2020/21 the same ordering (+11.0 vs +3.3 pp; 38 vs 9.5 q). Neither ADF rejects at
5 % (−2.88); on every statistic the per-employee object is the nearer to the stationary level the wage law's EC (`au_ecm_pac_w` 0.055, closed) pulls to.
−log s_E falls 0.069 from 1995Q1 to launch: that is the drift the record's wage gap carries from compositional change in employment.

## The change (`apply_SP_H7.py`)
1. `emp_division_shares.m` returns `esh_{ag,m,nmk,mkt}` (nearest LFS quarter outside 1991Q1–2026Q1, as the heads shares) and `esh` = Σ_j heads share_j × esh_j.
2. `build_dbase.m`: `AU_W = AU_COE ./ (AU_N .* esh)`; the dbase carries `AU_ESH_{M,NMK,AG,MKT}`; C-COE asserts AU_COE = AU_W × Σ_j N_j esh_j on history (1e-12 relative).
   The COE history is unchanged; AU_PIW_GAP (wage inflation, demeaned) is re-derived from the new AU_W in the same file.
3. Joint model (identities): `AU_COE = AU_W·(Σ_j AU_N_j·AU_ESH_j) + res_AU_COE`; sector `AU_COE_j = AU_W·AU_N_j·AU_ESH_j` (they still sum to AU_COE less its
   residual); four new exogenous `AU_ESH_*`, held at launch forward (`auspac_baseline.m:153-155`), disclosed.
4. `wages.m`: the AU_RW_L formula is unchanged and so becomes the log adjusted wage share (comment). Every coefficient the pilot estimates re-estimates on the new
   history under its own standing rule (the wage target constant by OLS; λ_w calibrated 0.14 and γ_w by the SP.W1 rule; the EC 0.055 closed). The price block's ULC
   (log W − PROD_TR) becomes ECB-BASE's ULC (compensation per employee over output per person employed) and its constant re-fits.

**Algebra (chooses what to measure):** log W falls by log esh relative to the record: a level (absorbed by the re-fitted constants) plus a −0.07 drift over the
sample, i.e. wage growth per employee is about 0.05 pp/q slower than per employed person. Forward, esh is flat, so the steady state of W growth is unchanged.
Dynamics change through (i) the re-estimated wage and price coefficients, (ii) the wage gap's history (its launch value and the RW_REB rebase), (iii) the
sector COE weights in the income side (mining GOS for the resource-revenue gap; GOS_DIST).

## Bars (fixed now)
- **Pilot (clone):** `PILOT: OK`; C-COE passes; the shares function's range asserts pass.
- **P1 (clone vs record dbase):** `AU_COE`, `AU_N`, every `AU_N_*` byte-identical; log AU_W(record) − log AU_W(clone) = log esh at every quarter (1e-12);
  `AU_ESH_*` within (0, 1] and equal to the CSV's SA shares inside 1991Q1–2026Q1.
- **C1 decl_diff:** only the four `AU_ESH_*` added (exogenous); nothing else added or removed.
- **Measured and reported, no bar:** the wage block (λ, γ estimate and t, au_wage_tar_const, the AU_RW_L launch value), the price block's ULC constant and estimates
  with R89 status, the household-income and resource-revenue launch values.
- **Check RC; the PF leg + Check MF; the mini** (R96 rows incl. eps_pibar_au, eps_pQ_nm, the wage and employment shocks); then the landing battery `SPH7L1`, D0–D5 as
  the programme scores them. NO KILL → the live chain's hand acts. A KILL → to the principal, with a rework proposal (R272), not a return to per employed person.

## Addendum A (2026-10-18, after the first clone pilot) — a build defect, not a measurement
The first clone pilot ABORTED in build_joint's aggregate(): "An equation tag must be followed by an equation". The apply script's model.inc comment on
the new AU_COE identity contained "[superseded 2026-10-18]"; square brackets anywhere in an .inc line are read as an equation tag (the known Dynare 7.0
trap). The comment is reworded without brackets; no bar, value or plan changes; the clone is re-run from scratch.

## Addendum B (2026-10-18, after the second clone pilot) — a second build omission, caught by WALL 1
The re-run pilot completed but its gate FAILED on WALL 1 (history replication, a correctness wall): worst AU_IV_L 2.96e-3, AU_U_GAP 7.6e-4, AU_PI_GAP
3.0e-4 against 1e-6. `auspac/data/build_sector_layer.m:229` still built the sector COE histories as AU_W × sector heads (the old per-person identity),
so the history's income side no longer matched the joint identities. apply_SP_H7.py now multiplies each sector piece by its AU_ESH_* (and the probe
`probes/scale_map_check.m` checks the new identity, so it cannot go stale). No bar, value or plan changes; the clone is re-run from scratch. If WALL 1
still fails, that is a stop and the row goes back to scoping.

<!-- model-sha1: 8a4325e931fd0b4c9b6187e88db5a7262c43ff26 | repo-head: 6c36705d | flags:  | written: 2026-10-21 -->
# PREREG SP.M1a — the household balance-sheet gaps on data (R291 item 6; audit M1; RULING R293; SCOPING_SP_M1_balance_sheets.md)

Written 2026-10-21 before any run; on top of SP.M3 (batched, R284).

## Data (`data/build_household_bs_q.py` → `data/household_bs_q.csv`; raw RBA E2 + ABS 5206)
Units from the archive's definitions (archive/au_pac.mod :3357-3392, :4089-4126): AU_D2Y_GAP a FRACTIONAL deviation of debt/income (kappa_debt "debt ~30 % of
housing value"; d2y_ss is "4x annual debt/income" and is NOT changed), AU_FWSTOCK_GAP and AU_WEALTH_GAP fractional, AU_DSR_GAP in pp of income.
d2y = log(BHFDDIT/100); fw = log(BHFADIFA/100); wealth = log((BHFADIT − BHFDDIT)/100) (net worth / income); dsr = 100·(A2302926A + A2302927C)/A2302939L (5206
interest payable over gross disposable income — rebuilt from the raw file, replacing data/au_household_dsr_q.csv whose provenance is disputed). **R293:** each
gap = the series minus its HP(1600, two-sided, sparse solve with the first-order condition asserted < 1e-9) trend; linear-trend gaps reported. Measured:
HP gap sd d2y 0.017, fw 0.033, wealth 0.037, dsr 0.70 pp; last values −0.002, +0.018, +0.004, −0.24. E2 ends 2025Q4 (carried flat to the launch, disclosed);
5206 to 2026Q2.

## The row (`apply_SP_M1a.py`)
`fiscal.m` STEP F: after the F7 recursion, AU_D2Y_GAP, AU_DSR_GAP, AU_FWSTOCK_GAP, AU_WEALTH_GAP = the data gaps on the window (seeded at the data one quarter
before it); residuals = data minus each law on data lags (res_AU_D2Y, res_AU_DSR, res_AU_FW — they were zero — and a NEW **res_AU_WEALTH** added to the wealth
law in `fiscal.mod`, which had none). Steady states, coefficients, the forward model unchanged but for the one residual. Not in this row: deposits and the
deposit rate (need RBA F4), transfers (M1c), the government accounts (M1b), the turnover driver AU_TO_GAP (no data concept fixed).

## Bars (fixed now)
Clone + apply (on the SP.M3 clone after its screen): pilot ALL PASS; C1 varexo adds exactly {res_AU_WEALTH}; P1 the four histories = the data gaps on 1995Q1..
the data's end (1e-10, ≥ 120 q), each law with its residual holds to 1e-10; REPORTED the residuals' means/sds, the consumption block's estimates that move
(its target reads AU_WEALTH_GAP and AU_DSR_GAP), YUP; then the ROW SCREEN (R284). A KILL → the principal with an R272 rework.

## Addendum A (2026-10-21, after the landing battery SPM1L1) — the bars the clone did not print, run late
The clone's P1 (`tools/sp_m1a_clone.sh`) checked the four histories against the data (0.0 over 123–125 q) but not the second bar, nor the REPORTED items.
Run afterwards on the live `auspac/data/dbase_updated.mat`, independently in Python against the JOINT model's own equations (consumption_joint.mod, the
parameter values compiled there): each law plus its residual holds on history to **3.5e-18 (debt), 1.3e-15 (debt service), 6.9e-18 (financial wealth),
1.4e-17 (net worth) over 124 q, 1995Q3..2026Q2** (and, for the batch, transfers 5.6e-17 and the mortgage rate 0.0). REPORTED: the residuals' means/sds as
printed by fiscal.m (debt −0.0003/0.0084, debt service −0.2138/1.2775 pp, financial wealth +0.0049/0.0207, net worth −0.0002/0.0219); **no consumption-block
estimate moved** (consumption_block_report.txt differs from the record only in Dynare's generation stamps — the block's estimation does not read these
histories); YUP −0.0589656 (record SPM4L1) → −0.0589659 after SP.M3 → −0.0570659 after SP.M1a (clone) → −0.0570663 live after SP.M1c: the launch
calibration moves +0.0019 with M1a (the household gaps' launch values change; NADD 1.419e-4 → 1.403e-4). The bars are met; the late run is disclosed here.

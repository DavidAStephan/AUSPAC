<!-- model-sha1: 6780f56a54b538fda0d0698442de2ae69da18e5c | repo-head: fc36b8ae | flags:  | written: 2026-10-20 -->
# PREREG SP.H2c — the CPI food and energy components and the consumption deflator on actual data (audit H2; R272, R277; principal 2026-10-20 "finish the rest of H2 and move on to H3")

Written 2026-10-20 before any run. Record 6780f56a54b5 (SPH2BL1). Scoping `SCOPING_SP_H2_H3_deflators.md` (H2c). The business-investment and import deflators
stay PARKED on their laws (R282/R283, §1.-919); this row does not reopen them.

## Data
`data/build_cpi_components_q.py` → `data/abs_cpi_components_q.csv`: ABS 6401 CPI, eight capitals, original — all groups 10001, food 20001, electricity 40055,
automotive fuel 40081, gas 115524. The quarterly dataflow ABS:CPI(1.1.0) ends 2025Q3; ABS:CPI(2.0.0)'s quarterly growth is spliced on to 2026Q2, the splice the
model panel's headline CPI already carries (control C1: the headline splice reproduces `manual_data_quarterly.csv`'s au_cpi to its 2-decimal rounding).
Energy = 0.50 fuel + 0.35 electricity + 0.15 gas, the definition production estimated the energy law on (`data/pac_blocks/estimate_cpi_components.m:33`).
The consumption deflator: the 5206 HFCE IPD A2303940R (`get_series`, as `build_sector_layer.m`'s IG7a add-factor reads it).

## Tier 0 (`tools/sp_h2c_t0.py` → `evidence/sp_h2c/sp_h2c_t0.txt`; record pilot, 1995Q1..launch)
food: corr 0.20, sd law/data 0.58/1.02 %/q, drift data − law +16.0; energy: corr 0.28, 2.99/3.47, drift +34.4; consumption deflator: corr 0.45, 0.36/0.41,
drift −1.0; the law aggregate AU_PI_AU against CPI: corr 0.37, drift +4.2 (res_AU_PQ_C carries it); CONTROL 100·Δlog AU_PQ vs the spliced CPI: corr 1.000,
drift 0.0.

## The row (`apply_SP_H2c.py`)
H2a/H2b's pattern in `prices.m`: each law's history is replaced by the data, the level re-accumulates from the law's own seed, the residual on history = data
minus the law on data lags (zero in simulation).
1. **Food and energy** (STAGE 2): AU_PI_AU_FOOD = 100·Δlog food; AU_PI_AU_EN = the energy composite; AU_P_FOOD_L, AU_P_EN_L re-accumulate (the launch EC
   disequilibrium stays exactly zero, EF-C4); residuals **res_AU_PI_AU_FOOD** and **res_AU_PI_AU_EN** are ADDED to the two laws (`prices.mod`; varexo) — the
   laws had none (scoping). EF-C3 subtracts them.
2. **Consumption deflator** (STAGE 3a): AU_PI_C = 100·Δlog HFCE IPD; AU_P_C_L re-accumulates; res_AU_PI_C = (data − the law on data lags) + the ROW N3.3
   level-EC term it already carries; AG-C1 subtracts the data part, AG-C5 asserts the sum. AU_PI_AU_CORE = AU_PI_C on history, unchanged in form.
3. The CPI aggregate AU_PI_AU stays an identity over its components (no residual); the data CPI's wedge stays in res_AU_PQ_C (REPORTED, sd before/after).
Laws, coefficients and the forward model unchanged but for the two residual declarations.

## Bars (fixed now)
Clone of the live tree + `apply_SP_H2c.py` (`tools/sp_h2c_clone.sh`): pilot ALL PASS; C1 varexo adds exactly {res_AU_PI_AU_FOOD, res_AU_PI_AU_EN}, nothing
else; P1 (dbase): AU_PI_AU_FOOD, AU_PI_AU_EN, AU_PI_C equal their data on 1995Q1..launch to 1e-10 (≥ 120 quarters each); REPORTED the residuals' means and
sds and res_AU_PQ_C's sd; then the ROW SCREEN (R284: Check RC; R0 panel a report; R0 LR no new failure; PF gates ALL WALLS PASS incl. W3E-R v2, Check MF).
On a PASS the row is applied to the live tree and batched with SP.H3 for one landing battery (R284). A KILL → the principal with an R272 rework.
Measured, not predicted: the launch values of the three inflation rates; YUP; the R0 panel's CPI rows (eps_s, eps_i, eps_tot_perm, eps_pQ_nm).

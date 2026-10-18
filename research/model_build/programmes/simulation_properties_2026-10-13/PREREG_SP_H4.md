<!-- model-sha1: 2ef81f8c041234f1c1a64baea6ea997fca2238c2 | repo-head: efa19e3 | flags:  | written: 2026-10-18 -->
# PREREG SP.H4 — market total hours on the Labour Account's hours actually worked (audit H4; principal R277 under R272)

Written 2026-10-18 before any MATLAB run. Record at writing: SPP6BL1 (4c66024e). SP.H4 is built on the SP.W1 record; its clone starts only after SP.W1 lands
or is reverted. The stamp above is the record at writing.

## The object
`AU_L_MKT` is the employment PAC host, market total hours (ROW SP.C1, R212). The history is now market heads (Labour Account heads shares × LFS AU_N, IG5-D)
× the ALL-INDUSTRY hours per worker (`build_dbase.m:1416-1422`): no market-sector hours were in the repo (audit H4, HIGH). The ABS Labour Account
(6150.0.55.003, June 2026 release) publishes **hours actually worked in all jobs by ANZSIC division**, SA, 1994Q3–2026Q2.

**Data (done, MATLAB-free):** `data/build_labour_account_hours_q.py` reads the release's cubes DO001 (total), DO002 (A), DO003 (B), DO016–DO018 (O, P, Q)
from `data/abs_rba/labour_account_2026q2/` → `data/abs_labour_account_hours_by_division_q.csv` (MEASURE HAW hours, M19 employed persons).
**Control C-E PASSED:** the cubes' employed persons equal `data/abs_labour_account_emp_by_division_q.csv`, which the model reads now (768 cells,
max relative difference 1.2e-14), so the two files are one vintage and one concept. C-H: A+B+O+P+Q < TOTAL in every quarter.

## Tier 0 (`tools/sp_h4_t0.py`, `evidence/sp_h4/sp_h4_t0.txt`)
rel = log(market hours share / market heads share) = log(market hours per worker / all-industry hours per worker):
mean **+0.0271**, trend +0.31 pp over the sample, sd detrended 0.0038; +0.0249 at 2019Q4, **+0.0350 at launch** (health and education part-time growth lowers the
all-industry hours per worker; the market's does not fall with it). Growth of actual vs proxy market hours: corr 0.972, sd(diff) 0.386 %/q (ex-2020/21 0.921,
0.317 %/q). The proxy is a level shift plus noise of about 0.3–0.4 %/q in growth, and a 1 pp drift since 2019.

## The change (`apply_SP_H4.py`)
1. `emp_division_shares.m` returns `hrel_mkt` (above), with the same quarters and the same nearest-quarter hold outside 1994Q3–2026Q2 as the heads shares.
2. `build_dbase.m`: `AU_HMKT_REL_L = hrel`; `AU_L_MKT = AU_N_MKT·exp(h + rel)` (the actual market hours up to the LFS/LA heads level the heads already carry);
   `AU_LSTAR_MKT_L = NSTAR_MKT + h_trend + rel`. C1 becomes |log L − log N − h − rel| < 1e-12; |rel| < 0.10 asserted.
3. Joint model (identities): new exogenous `AU_HMKT_REL_L`; `AU_N_MKT = AU_L_MKT/exp(AU_HRS_TR_L + AU_H_GAP + AU_HMKT_REL_L)` (heads stay the data heads);
   `AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L + AU_HMKT_REL_L`. Forward the exogenous is held at its launch value (`auspac_baseline.m:153-155`, every
   exogenous level is), disclosed.

**Algebra, used to choose what to measure (not to predict outcomes):** rel enters both the host and its O-target driver, so it cancels in the O-target
distance; the O-target constant moves by the sample mean of Δrel (≈ 0), and at launch the target–host distance is unchanged. Held flat forward, rel adds no
dynamics. **The model can change only through the re-estimated employment coefficients** (the host's growth now carries Δrel), and through whatever reads them.

## Bars (fixed now)
- **Pilot (clone):** `PILOT: OK`; build_dbase's SP.C1/SP.H4 C1 and the |rel| bound pass; employment E2 (free O-target scale within 5 % of 1) passes.
- **P1 (clone vs record dbase):** `AU_N_MKT`, `AU_N`, `AU_L_TOT`, `AU_N_M`, `AU_N_NMK`, `AU_N_AG` byte-identical; `AU_HMKT_REL_L` equal to the Tier 0's rel on
  1994Q3–2026Q2 (1e-12) and flat outside it; log AU_L_MKT − log AU_L_MKT(record) = rel exactly (1e-12).
- **C1 decl_diff:** only `AU_HMKT_REL_L` added (an exogenous); no parameter or endogenous added or removed.
- **Measured and reported, no bar:** the employment host's estimates (record: au_ecm_pac_l 0.5034, au_l_pac_L1 0.7980, au_l_dy 0.2314, au_l_ygap_sr −0.0396,
  au_hrs_tar_const 0.00432) with their t-statistics, and each coefficient's R89 status (estimated or ported) before and after. If a coefficient changes
  status (crosses |t| 1.96), that is reported as such, not adjudicated here.
- **Check RC; the PF leg + Check MF; the mini** (the R96 rows with the employment shocks and eps_pQ_nm, eps_pibar_au): walls block, R99 caps apply.
- **Landing battery** (`run_step_fast.sh SPH4L1`): D0–D5 as the programme scores them (R96/R99 caps, D3 with the R77 lead-lobe and R50 lobe-crossing exemptions,
  D2 inside counts, beyond-2× cells). NO KILL → the live chain's hand acts (repins, guard sweep, disclosures, paper S07 data table, Amendment, register,
  commit). A KILL → to the principal; under R272 the proposal is a rework (calibrate the moved coefficient), not a return to the proxy.

## Not in this row
The wage host's per-head vs per-hour concept (audit H7) is the next row; the heads' own LFS-vs-Labour-Account level difference is unchanged (shares only, as IG5-D).

## Addendum A (2026-10-18, after the first clone pilot) — a build defect, not a measurement
The first clone pilot ABORTED at Dynare preprocessing of the joint model: `AU_HMKT_REL_L` was used in two identities but absent from the joint varexo
list. The apply script had written it to `simulation/identities/exogenous.inc` with a trailing `//` comment; no other exogenous.inc line carries one, and
build_joint's aggregation dropped the line [inferred from the joint file: the two equations present, the declaration absent]. The comment is removed (the
explanation stays in model.inc); apply_SP_H7.py gets the same fix. No bar, value or plan changes; the clone is re-run from scratch.

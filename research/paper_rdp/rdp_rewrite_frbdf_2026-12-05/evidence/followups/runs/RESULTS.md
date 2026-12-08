<!-- model-sha1: f6c35d675e6fd0d808635965351f474a02b0323e | repo-head: f5ca2c6 | flags:  | written: 2026-12-08 -->
# Follow-ups to the five fixes: two monetary-policy measurements, the unemployment-identity gap, and a baseline fix (programme RW, 2026-12-08)

Model of record: `auspac/model/consumption_joint.mod`, git hash-object **f6c35d675e6f** (HEAD 1069aef3d). **This work edited no file under `auspac/`, `data/`,
`archive/` or `documentation/`** (another agent's concurrent edits are listed under Housekeeping). Every MATLAB run was one process at a time under `caffeinate -ims`, in the Tier D workspace
`~/AUSPAC_devws` (outside the repo), with the workspace joint asserted byte-identical to the live record. Candidate (B) was applied only to the
WORKSPACE copy of `auspac_baseline.m` (and to a copy in `patch/`). Each run is judged by the token its report prints. The machine ran on
battery throughout (50 % at the start, `pmset -g batt`).

**Null controls.** Tier D `FU_NULL` (R0 class panel against the live record, then the 4-arm R0 LR mini): **0 sign, 0 band, 0 move over 208
cells**; LR 89 PASS / 3 FAIL, the record's own three (AU_KB_NM under eps_eff_bar and eps_pop_bar_B; AU_NFA_GDP under eps_s)
(`logs/DEV_FU_NULL_20261208_140329.log`, token `DEV FU_NULL: DONE`). The Tier D DEV_SET null-set `au_hh_kl=0.1550` (hash changed, value
unchanged): 0 sign / 0 move over 31 cells, max |path difference| 0.0001 in R0 and MCE.

## PART 1: two unmeasured items in the monetary-policy response (eps_i, 100 bp, the class-table shock). DONE

Probe `fu_p1_probe.m` (runner `fu_run_p1.sh`; report `fu_p1_report.txt`, paths `fu_p1_paths.csv`, log `logs/fu_p1.log`; token
**`FU P1: DONE -- model f6c35d675e6f (asserted byte-identical), launch 2026Q2`**). It runs the class table's eps_i arm (0.25 %/q on
res_AU_I_GAP + res_bs_i_gap, class_table_report.txt:25) in R0 at T = 200 and MCE at T = 100 (dev_panel's MCE route). It reproduces the
record: R0 consumption -0.2985 @Q13 and business investment -1.3806 @Q14 (class table); MCE consumption -0.3226 @Q10 and business
investment -1.2427 @Q12 (dev panel record). The MCE counterfactuals are Tier D (`fu_run_tierd.sh a_mce`: DEV_MCE=1, DEV_CERTS=eps_i,
DEV_SWEEP; log `logs/DEV_FU_AMCE_20261208_141942.log`, token **`DEV FU_AMCE: DONE`**; paths `tierd/FU_AMCE_paths.txt`, table
`tierd/FU_AMCE_consumption_table.txt` from `fu_tierd_paths_table.py`).

### (a) The debt-service / mortgage cash-flow channel in the consumption response

**Where household interest flows enter the model** [stated: model_facts and consumption_joint.mod].
- **The direct terms are zero.** The consumption equation (:2513) carries the debt-service-ratio gap and the deposit-income gap,
  `au_c_dsr*(AU_DSR_GAP - AU_DSR_GAP(-1))` and `au_c_dep*(...)`, with **au_c_dsr = au_c_dep = 0** (model_facts; assigned :1366, :1365).
  Nothing else reads AU_DSR_GAP or AU_DEP_INC_GAP, so their contribution is exactly zero. They move (AU_DSR_GAP +0.82 at Q8 after the
  shock) and are multiplied by zero.
- **Interest flows do not enter disposable income in the target.** With `au_hh_np` = 1, AU_YH_DIS_REP (:3401) reduces to the non-property
  income AU_HH_YNP (:3416: labour income, transfers, payroll tax) plus constants; property income cancels out of it.
- **They enter through the household balance sheet (the three-asset account, au_hh3_on = 1).**
  - :3422 `AU_HH_RL = AU_HH_RL(-1) + au_hh_kl*(AU_I_LH - AU_HH_RL(-1))`: the effective rate on the debt stock, speed au_hh_kl 0.155
    toward the mortgage rate AU_I_LH (:2816).
  - :3425: the same for deposits (`AU_HH_RD`, au_hh_kd 0.121).
  - :3428 net lending AU_HH_NLF carries `+4*au_hh_dd*AU_HH_RD/100 - 4*au_hh_dl*AU_HH_RL/100` (dd 1.429, dl 2.501: the deposit and debt
    stocks per unit of annual non-property income).
  - :3431 net liquid assets AU_HH_NLA accumulate NLF/4.
  - :2528 the consumption target reads `au_hh3_on*au_hh_gn*AU_HH_NLA(-1)` (gn 0.0095).
  This is the only route from the cash rate to household interest cash flows. AU_HH_RL and AU_HH_RD are read by NLF alone.

**Counterfactual** (diagnostic). `au_hh_kl = 0` freezes the rate paid on the debt stock at its launch value in both the no-shock and the
shocked run, so interest paid does not respond; `au_hh_kd = 0` does the same for interest received.
- R0: set in memory on the compiled record, so the joint, launch calibration and baseline are the record's.
- MCE: Tier D DEV_SET against the null-set.

**Consumption, 100*dlog AU_HH_COR (%), R0** [stated: fu_p1_report.txt (a)].

| variant | trough | @ | value at the null's trough Q13 | share of the null trough | Q8 | Q20 | Q40 | Q60 | Q80 |
|---|---|---|---|---|---|---|---|---|---|
| null (the record) | -0.2985 | Q13 | -0.2985 | | -0.2364 | -0.2607 | -0.1777 | -0.0758 | -0.0249 |
| interest paid frozen (kl = 0) | -0.2907 | Q13 | -0.2907 | **2.6 %** | -0.2347 | -0.2395 | -0.1336 | -0.0312 | +0.0128 |
| interest received frozen (kd = 0) | -0.3013 | Q13 | -0.3013 | -0.9 % | -0.2370 | -0.2685 | -0.1953 | -0.0938 | -0.0400 |
| both frozen | -0.2935 | Q13 | -0.2935 | 1.7 % | -0.2353 | -0.2473 | -0.1513 | -0.0498 | -0.0035 |

**The debt-service channel's contribution (null minus kl = 0), R0 and MCE** (pp of consumption, and its share of the null's response in
that quarter).

| quarter | R0 | share | MCE (Tier D grid) | share |
|---|---|---|---|---|
| Q4 | -0.0001 | 0.1 % | -0.0033 | 1.7 % |
| Q8 | -0.0017 | 0.7 % | -0.0078 | 2.5 % (MCE grid trough -0.3154) |
| Q12 | -0.0062 | 2.1 % | -0.0131 | 4.2 % |
| Q13 (R0 trough) | -0.0078 | 2.6 % | | |
| Q20 | -0.0211 | 8.1 % | -0.0228 | 9.8 % |
| Q24 | -0.0286 | 12.1 % | -0.0260 | 13.2 % |
| Q40 | -0.0441 | 24.8 % | -0.0293 | 24.1 % |
| Q60 | -0.0446 | 59 % | -0.0253 | 30 % |
| Q80 | -0.0377 | 151 % | -0.0208 | 37 % |

(Tier D's R0 column equals the in-memory probe's to 0.0001.) The MCE trough is -0.3226 @Q10, between the grid's Q8 and Q12, so its share
there is between 2.5 and 4.2 %.

**Reading** [stated for the numbers; the mechanism sentence is inferred from the account's equations].
- The household interest cash-flow channel accounts for **about 2.6 % of the R0 consumption trough and 2.5-4 % of the MCE trough**. Net of
  the interest received on deposits, which partly offsets it, the share is 1.7 % (R0) and about 1.6 % (MCE, Q8).
- It is a **persistence** channel: a quarter of the response at Q40 in both regimes. In R0 it keeps consumption below baseline at Q80,
  where without it consumption would be slightly above.
- It is small at the trough because the effective rate on the debt stock moves slowly. AU_HH_RL rises +0.008 pp at Q1, +0.05 at Q4 and
  peaks +0.105 at Q12, against the mortgage rate's +0.14 at Q8. Its effect also passes through a stock (NLA) that reaches the target with
  weight 0.0095: the target term is -0.004 % of the consumption target at Q8 and -0.019 % at Q24. That weight, `au_hh_gn`, is CALIBRATED
  (consumption_joint.mod:2451: "the RBA state-panel values fail wall W3e"), so the channel's size is a calibration, not an estimate.
- The paper's sentence "In AUSPAC that channel works through household income and balance sheets" (W01_intro.tex:14) is half right on these
  numbers. The channel works through the balance sheet only: interest flows are not in the income the consumption target reads. Not edited
  (the paper is another agent's).

### (b) Business investment split into mining and non-mining

Level-weighted contributions 100*(X_j^shock - X_j^base)/IB^base, pp of business investment. They sum to the percent change of AU_IB
(identity :3218, checked to 1e-6); the class leg is the log change, and the gap between the two columns is the log approximation only.
Farm investment (AU_IB_AG*exp(AU_GSC)) does not respond (0.0000 at every quarter).

| regime | quarter | class leg (100 dlog IB) | sum of parts (%) | mining | non-mining | mining share | non-mining share |
|---|---|---|---|---|---|---|---|
| R0 | Q4 | -0.3653 | -0.3646 | -0.0733 | -0.2913 | 20.1 % | 79.9 % |
| R0 | Q8 | -0.9863 | -0.9815 | -0.1000 | -0.8814 | 10.2 % | 89.8 % |
| R0 | Q12 | -1.3404 | -1.3314 | -0.0956 | -1.2359 | 7.2 % | 92.8 % |
| R0 | **Q14 (trough)** | **-1.3806** | -1.3711 | **-0.0870** | **-1.2841** | **6.3 %** | **93.7 %** |
| R0 | Q20 | -1.1350 | -1.1285 | -0.0550 | -1.0735 | 4.9 % | 95.1 % |
| MCE | Q4 | -0.6228 | -0.6208 | -0.0898 | -0.5310 | 14.5 % | 85.5 % |
| MCE | Q8 | -1.1193 | -1.1130 | -0.1217 | -0.9913 | 10.9 % | 89.1 % |
| MCE | **Q12 (trough)** | **-1.2427** | -1.2350 | **-0.1179** | **-1.1171** | **9.5 %** | **90.5 %** |
| MCE | Q20 | -0.9815 | -0.9767 | -0.0831 | -0.8936 | 8.5 % | 91.5 % |

- Non-mining investment carries 94 % (R0) and 90 % (MCE) of the trough.
- Mining's part is largest early: 15-20 % at Q4, and it peaks at Q8-Q9. The mining target is commodity cash flow in Australian dollars with
  no interest-rate term (paper W05b), so its part is consistent with the exchange-rate appreciation lowering A$ cash flow [inferred; not
  decomposed].
- Mining is back to zero by about Q40 in R0 (+0.001).

## PART 2: why the published unemployment rate exceeds the model's identity. DONE

**Method.** `p2_ugap_wedge.py` (MATLAB-free; report `p2_ugap_wedge_report.txt`, history `p2_ugap_wedge_history.csv`, token `P2 WEDGE: DONE`)
reads the database the baseline inverts (`auspac/data/dbase_updated.mat`, 1993Q1-2026Q2), the LFS file the history is built from
(`data/labour_macro_series.csv`) and the ABS 6202 workbook (employed total SA, A84423043C). It recomputes the identity's residual from the
identity itself and splits it exactly. `p2_lfp_law_ols.py` (report `p2_lfp_law_ols.txt`) estimates the participation law on the same history.

**The algebra** [stated: code and an exact numerical check].
- The identity (consumption_joint.mod:3491, with :3575 and :3476 substituted) is
  U_id = UBAR + 100(1-UBAR/100)(1-exp(N_LEVEL - phi*LFP_GAP)) = 100 - 100 N / exp(NSUP_L + phi*LFP_GAP).
  **The NAIRU cancels exactly** (checked: 6.4e-14 pp).
- The data are built so that NSUP_L + LFP_GAP = log LF exactly (build_dbase.m:871 builds trend heads as LF*exp(LFPR_TR)/LFPR, :526 the
  participation gap as log LFPR - LFPR_TR; checked against the CSV labour force to 8.9e-16 relative).
- The published rate is U_obs = 100(1 - N_LFS/LF) (6202 quarterly means).
- So, exactly, **res = P + E + J**, where
  - P = 100 (N/LF)[exp((1-phi) LFP_GAP) - 1]: the identity counts **phi = 0.5** of the participation gap (`au_phi_lfp`, model_facts 0.5,
    consumption_joint.mod:2099), while the data's labour force contains all of it;
  - E = 100 (N - N_LFS)/LF: the model's employment `AU_N` is the manual panel's `au_employment` (build_dbase.m:211; growth-spliced onto an
    older level in data/refresh_vintage.m:28-32), not the current 6202 vintage;
  - J = U_obs - 100(1 - N_LFS/LF): mean of monthly ratios against the ratio of quarterly means.
  The three sum to the residual to 6.6e-14 pp, and the recomputed residual equals the dbase's `res_AU_U_GAP` (supply.m:280) to 1.1e-14.

**The decomposition over 1993Q1-2026Q2 (134 quarters, pp)** [stated: p2_ugap_wedge_report.txt §1].

| part | mean | s.d. | min | max | share of var(res) |
|---|---|---|---|---|---|
| res (the identity residual) | -0.019 | 0.349 | -0.869 | +0.598 | 1 |
| P, participation half-weight | -0.021 | 0.350 | -0.869 | +0.595 | **1.011** |
| E, employment source | +0.003 | 0.012 | -0.029 | +0.076 | -0.003 |
| J, quarterly averaging | 0.000 | 0.0004 | -0.001 | +0.004 | 0.000 |

corr(res, LFP_GAP) = 0.9993. With phi = 1 (the LFS accounting u = 1 - N/LF) the residual would be E + J only: s.d. 0.012, max 0.076 pp.

**By year** (annual means, pp; the full table is in the report §2). The residual follows the participation gap through the cycle: +0.48 (1995),
-0.46 (1999), -0.48 (2004), +0.52 (2008), -0.54 (2016), +0.36 (2024), +0.22 (2026). The last eight quarters:

| quarter | res | P | E | LFP_GAP % | N (m) | N_LFS (m) |
|---|---|---|---|---|---|---|
| 2024Q3 | +0.500 | +0.524 | -0.024 | +1.091 | 14.4087 | 14.4122 |
| 2024Q4 | +0.479 | +0.455 | +0.024 | +0.945 | 14.4768 | 14.4732 |
| 2025Q1 | +0.395 | +0.319 | +0.076 | +0.664 | 14.5134 | 14.5019 |
| 2025Q2 | +0.397 | +0.424 | -0.027 | +0.883 | 14.5847 | 14.5888 |
| 2025Q3 | +0.326 | +0.332 | -0.006 | +0.692 | 14.6073 | 14.6082 |
| 2025Q4 | +0.232 | +0.185 | +0.047 | +0.386 | 14.6423 | 14.6351 |
| 2026Q1 | +0.215 | +0.182 | +0.033 | +0.380 | 14.7204 | 14.7153 |
| 2026Q2 | +0.230 | +0.197 | +0.033 | +0.412 | 14.7539 | 14.7488 |

At the 2026Q2 launch, 0.197 of the 0.230 pp is the participation half-weight and 0.033 the employment-source difference (the model's
employment is 5,000 persons above the current LFS vintage).

**Where each ingredient comes from** [stated: file:line].

| ingredient | builder | source |
|---|---|---|
| U_obs (`AU_U_OBS`, = `AU_U` on history, R308) | build_dbase.m:490-492, :628-629 | data/labour_macro_series.csv `unemployment_rate_sa`, built by data/build_labour_macro_series.py (quarterly mean of 6202 A84423050A) |
| LF, LFPR | build_dbase.m:496-497 | same file, 6202 A84423047L and A84423051C |
| NAIRU `AU_UBAR` | build_dbase.m:500 (two-sided HP 1e5 on the rate) | cancels from the residual |
| trend participation `LFPR_TR`, gap `AU_LFP_GAP` | build_dbase.m:510 (detrend_cyc: broken trend, COVID shift, cyclical term), :526, :568 | same file |
| trend heads `AU_NSUP_L` | build_dbase.m:871 | LF*exp(LFPR_TR)/LFPR, so NSUP_L + LFP_GAP = log LF |
| employment `AU_N` | build_dbase.m:211 | data/manual_data_quarterly.csv `au_employment` (6202 A84423043C, growth-spliced, data/refresh_vintage.m:28-32) |
| industry employment | build_dbase.m:1686-1689 (emp_division_shares.m shares of AU_N) | sums to AU_N to 3.6e-15: the aggregation adds nothing |
| the identity and its history residual | consumption_joint.mod:3491 (blocks/supply.mod:742); supply.m:270-282 (R308) | |

**Verdict** [stated for the arithmetic; the classification is a judgement].
- **(ii), a definitional inconsistency, carries the residual.** The identity weights the participation gap at phi = 0.5 ("production's
  half-weight on participation, a disclosed hybrid", supply.mod:739-741). The data define the participation gap and trend heads so that the
  labour force is trend heads x exp(LFP_GAP), which is phi = 1. Half the participation gap is therefore left in the residual: 101 % of its
  variance and 0.197 of the 0.230 pp at launch.
- **(iii), a small measurement mismatch, adds the rest.** The model's employment series (an older vintage, growth-spliced) differs from the
  current LFS level by -4,100 to +11,500 persons over the last eight quarters: +0.033 pp at launch, s.d. 0.012 pp over history, AR(1) 0.24, i.e. noise.
- **Not (i).** The identity is exact (ROW NL3-B1), with no linearisation. The averaging term J is at most 0.004 pp.
- **Not the NAIRU or any trend object.** UBAR cancels exactly, and NSUP_L/LFPR_TR enter only through LF, which they reproduce exactly.
- **Not (iv), a code bug.** The residual was ruled: R308 (§1.-956), "rate on data, residual in identity ... zero in simulation". phi = 0.5 is
  the ported reference's calibration (supply.m:211 reads it, :254 asserts the reference still has 0.5; register: "phi_lfp CALIBRATED (AU lfp
  feedback weak/COVID-dominated)"). What R308 did not examine is that the residual it zeroes in simulation is persistent (below), so zeroing
  it is a level jump at Q1 [inferred from R308's text, which records the size (s.d. 0.35, max 0.87) and not the persistence].

**Persistence** (OLS AR(1) on history, `p2_ugap_wedge_report.txt` §3; the decay a carried add-factor would use).

| residual | AR(1), full sample | ex 2020-21 | 2010 on |
|---|---|---|---|
| u-gap identity residual | **0.872** (s.e. 0.043; half-life 5.0 q) | 0.932 (0.033) | 0.824 (0.071) |
| of which P | 0.871 | | |
| of which E | 0.278 | | |
| LFP_GAP itself | 0.869 (the law's ported rho_lfp is 0.85) | | |
| participation gap-law residual (:3578) | -0.053 (0.087) | +0.267 (0.087) | |
| hours-per-worker gap-law residual (:3581) | -0.255 (0.085) | -0.036 (0.077) | |

**This revises Run A's reading of two of its three "launch residuals"** [stated: numbers above]. The two gap-law residuals have no positive
persistence on history, so zero is the AR forecast of their next value. The Q1 movements Run A attributed to "dropping" them (-0.207 pp hours
per worker, -0.043 pp participation) are those laws' own reversion: hours per worker were 0.30 % above trend at launch with an output gap of
-1.3 %. Only the identity residual is a persistent level whose zeroing is an artefact.

**The participation law on history** (`p2_lfp_law_ols.txt`; relevant to candidate (A)). The coefficient on the lagged unemployment gap is
-0.021 (t -0.4, full sample), -0.049 (t -1.1, ex 2020-21) and -0.135 (t -2.9, 2000 on ex 2020-21; Newey-West). The ported -0.15 is rejected
at 5 % in the first two samples (t +2.8, +2.3). The value -0.075 is rejected in none (t +1.2, +0.6, -1.3).

## PART 3: two candidate fixes, designed and measured. NOT LANDED

### The candidates

**(A) Fix the cause: au_phi_lfp 1 with au_alpha_lfp_u -0.075.** At phi = 1 the identity is the LFS accounting the data are built on, and
the history residual falls to the employment-source term (s.d. 0.35 -> 0.012 pp; +0.033 at launch, AR(1) 0.28, i.e. noise, so R308's
"zero in simulation" stops mattering). Alpha is halved so that phi*alpha, and with it the participation loop gain phi*alpha/(1-rho) = -0.5
(the "1.5x damper", register line 3835), stays at the reference's value. AU_LFP_GAP is read only by the identity (:3491) and its own law
(:3578), so the unemployment dynamics are unchanged by construction; only the participation gap's own path halves.
- Exact diff: **`patch/candA_supply_build_dbase.diff`**; patched copies `patch/supply_candA.m`, `patch/build_dbase_candA.m`.
- `supply.m`: two `assignp` lines after the labour port's assert; the reference values are still read and asserted.
- `supply.m` control C1 arm B: it asserted the wedge was LIVE (s.d. > 0.05), which fails at phi = 1 (s.d. 0.0124), so it is turned into
  "small and non-zero".
- `build_dbase.m`: a comment only. Its local `au_phi_lfp = 0.5` must STAY: it builds m9_id, on which the CES base quarter is chosen (R308 [superseded] (a local history-builder value, not the model parameter, which is 1)
  Addendum A, :845-852), and moving it would re-normalise potential.
- Measured here by setting the two parameters in memory on the compiled record (variant VA1). VA0 (phi 1 with alpha -0.15) is shown as
  the diagnostic of why alpha must move with phi.

**(B) Carry the residual: res_AU_U_GAP held at its launch value, decaying at its own AR(1).** A block in auspac_baseline.m's 'rebase'
section, after R184.
- Add-factor G*rho^h, h = 1..T, so that Q1 is the AR(1) one-step forecast.
- rho is the OLS AR(1), without a constant, of the inverted residual up to the launch. It is derived inside the function, never typed:
  0.8678 at 2026Q2 (1995Q3-2026Q2), 0.860-0.869 at the eight launches.
- AUSPAC_REBASE_UGAP=0 disables it; AUSPAC_REBASE_UGAP_RHO overrides it (sensitivity only).
- The two gap-law residuals are NOT carried: their own AR(1) is -0.05 / -0.26 (full sample), so the data give no persistence to carry
  (Part 2).
- Exact diff: **`patch/candB_auspac_baseline.diff`**; patched copy `patch/auspac_baseline_candB.m`; DEV_PATCH form
  `fu_patch_baseline_ugap.py`.
- Variants VBx / VB10 use rho 0.932 (ex 2020-21) and 0.824 (2010 on).

**Runs.** `fu_p3_probe.m` (runner `fu_run_p3.sh`, report `fu_p3_report.txt`, panel differences `fu_p3_panel_diffs.csv`, log
`logs/fu_p3.log`; token **`FU P3: DONE -- model f6c35d675e6f (asserted byte-identical), launch 2026Q2`**); `fu_p3b_probe.m` (runner
`fu_run_p3b.sh`, report `fu_p3b_report.txt`; token **`FU P3B: DONE`**). Both run in the workspace with candidate (B) applied to the
WORKSPACE baseline (V0 = the block switched off = the live function; V0 reproduces Run A's 4.4475 -> 4.064466). Tier D: see "Tier D"
below. checkcode: no messages on fu_p3b_probe.m; fu_p1/fu_p3 only "unused value" / "preallocate" / "extra comma" warnings.

### 1. The 2026Q2 baseline (R0, no shock), unemployment rate, per cent

| variant | 2026Q2 (launch) | Q1 | Q2 | Q3 | Q4 | Q8 | Q12 | Q20 | Q40 | change at Q1 |
|---|---|---|---|---|---|---|---|---|---|---|
| V0 the record | 4.4475 | 4.0645 | 3.9028 | 3.8244 | 3.8484 | 4.3316 | 4.4945 | 4.2069 | 4.1339 | **-0.3830** |
| (B) rho 0.868 (derived) | 4.4475 | 4.2638 | 4.0843 | 3.9954 | 4.0064 | 4.4103 | 4.5123 | 4.2034 | 4.1352 | **-0.1837** |
| (B) rho 0.932 | 4.4475 | 4.2785 | 4.1114 | 4.0334 | 4.0535 | 4.4747 | 4.5705 | 4.2361 | 4.1433 | -0.1690 |
| (B) rho 0.824 | 4.4475 | 4.2537 | 4.0668 | 3.9724 | 3.9795 | 4.3816 | 4.4939 | 4.1998 | 4.1349 | -0.1938 |
| (A) phi 1, alpha -0.075 | 4.4475 | 4.2322 | 4.0527 | 3.9633 | 3.9746 | 4.3880 | 4.5020 | 4.2019 | 4.1349 | **-0.2153** |
| VA0 phi 1, alpha -0.15 | 4.4475 | 4.2134 | 4.0340 | 3.9570 | 3.9851 | 4.4048 | 4.4411 | 4.1596 | 4.1491 | -0.2341 |

- The policy rate is lower under both candidates, because unemployment is higher for the first three years: at Q8 -0.29 (B) and -0.27 (A)
  against -0.20 pp annualised, at Q12 -0.44 / -0.42 against -0.33, at Q20 -0.35 / -0.33 against -0.27; by Q28 the gap is under 0.05 pp.
- The output gap barely moves (at most 0.03 pp).
- Under (A) the participation gap unwinds through the identity at its law's 0.85: 0.41 % at launch, 0.33 % at Q1, 0.13 % at Q8.
- What remains of the first-quarter fall (-0.18 to -0.22 pp) is the model's own forecast of the two gap laws, whose residuals the data say
  should be forecast at zero:
  - hours per worker 0.30 % above trend at launch fall to 0.08 % at Q1 with the output gap at -1.5 %;
  - the participation gap's own reversion;
  - employment growth against trend (Run A §3).

### 2. The long run (T = 800 no-shock pass; fu_p3b_report.txt)

**The real balanced path is unchanged** [stated]. At Q800, candidate minus V0:

| | (B) | (A) |
|---|---|---|
| AU_U, AU_U_GAP | +4.5e-7 | +5.5e-7 |
| AU_Y_GAP | -6.6e-9 | -2.8e-9 |
| AU_I_GAP | -1.1e-7 | -3.9e-7 |
| AU_PI_GAP | +6.8e-8 | +8.5e-8 |
| AU_S_GAP | +2.2e-6 | +1.7e-6 |
| AU_NFA_GDP | -5.1e-5 | -8.8e-7 |
| real GDP, relative | -1.5e-9 | +5.3e-9 |

- **Nominal levels shift once and stay shifted**: -0.36 % (B) and -0.27 % (A) in every price, wage and nominal-income level from about
  Q200. The trend price level AU_P_STAR_L moves -0.100 (B) and -0.075 (A) and is constant from Q400 (d800 - d600 = -4.5e-6 / -7.9e-6).
- Perceived trend inflation is unchanged (5e-9).
- This is the disclosed nominal-level unit root (D3): a few years of higher unemployment lower the price level, and nothing brings it back.
  It is a level, not a drift. The largest "changes from Q600 to Q800" are nominal $ levels whose constant relative shift grows in absolute
  terms with the level itself: 0.36 % x (1 - x600/x800) = 0.0033, as printed.
- Under (A) AU_LFP_GAP's terminal level differs by +1.0e-4. The terminal u-gap is +0.020 pp and the participation gap's steady state is
  alpha/(1-rho) x that, halved under (A). The unemployment rate itself is unchanged.
- The rebase scalars (YUP, NADD) calibrate the terminal state, and that state is unchanged, so neither candidate should move them
  [inferred from the T = 800 read; unconditional_close.m was not run].

### 3. The first-quarter change at the eight launches of Run A (AUSPAC_LAUNCH; the 2026Q2 calibration scalars, as Run A)

| launch | U launch | dU Q1 V0 | dU Q1 (B) | dU Q1 (A) | dU Q1 VA0 | u-gap residual at launch | rho (B, real time) | U Q4 V0 | U Q4 (B) | U Q4 (A) |
|---|---|---|---|---|---|---|---|---|---|---|
| 2023Q2 | 3.6140 | -0.7066 | -0.4446 | -0.4288 | -0.3589 | +0.3047 | 0.8597 | 3.1267 | 3.3314 | 3.3372 |
| 2024Q2 | 4.0521 | -0.1800 | +0.0734 | +0.0943 | +0.1227 | +0.2944 | 0.8606 | 4.7018 | 4.8980 | 4.9059 |
| 2024Q4 | 4.0064 | -0.6012 | -0.1855 | -0.2141 | -0.1870 | +0.4790 | 0.8678 | 3.7385 | 4.0677 | 4.0280 |
| 2025Q2 | 4.1713 | -0.3816 | -0.0370 | -0.0214 | -0.0110 | +0.3967 | 0.8686 | 3.8740 | 4.1479 | 4.1444 |
| 2025Q3 | 4.3006 | -0.4318 | -0.1490 | -0.1495 | -0.1507 | +0.3257 | 0.8681 | 3.6632 | 3.8875 | 3.8755 |
| 2025Q4 | 4.2520 | -0.2314 | -0.0300 | -0.0740 | -0.0741 | +0.2323 | 0.8669 | 3.8632 | 4.0225 | 3.9816 |
| 2026Q1 | 4.2271 | -0.4742 | -0.2881 | -0.3191 | -0.3197 | +0.2146 | 0.8671 | 3.5390 | 3.6864 | 3.6559 |
| 2026Q2 | 4.4475 | -0.3830 | -0.1837 | -0.2153 | -0.2341 | +0.2297 | 0.8678 | 3.8484 | 4.0064 | 3.9746 |
| **mean** | | **-0.424** | **-0.156** | **-0.166** | -0.152 | +0.310 | | | | |

- Both candidates remove about 0.26 pp of the mean 0.42 pp first-quarter fall.
- The first-quarter change is no longer a fall at every launch: 2024Q2 now rises.
- The launches with the largest remaining falls (2023Q2, 2026Q1) are those with a large launch-quarter hours residual (Run A). That is
  growth momentum in the hours host, not a level artefact.

### 4. Do the class-panel responses change? (R0, every class arm, the record report's impulses, T = 200; max |path difference| over Q1..Q160 against V0)

| variant | cells | max abs path difference | where | peak moved > 10 % | peak sign changes |
|---|---|---|---|---|---|
| (B) | 208 | **2.7e-3** | eps_tot_perm business investment (peak +2.397, -0.09 %) | 1 | 1 |
| (A) | 208 | **2.2e-3** | eps_tot_perm business investment (+2.397, -0.06 %) | 1 | 1 |
| VA0 (phi 1 without alpha) | 208 | 0.199 | eps_s business investment; unemployment peaks 4-13 % smaller | 68 | 4 |

- The single flagged cell under (A) and (B) is the same lobe swap: eps_wdr dwelling investment, two lobes of -0.0130 (Q12) and +0.0130
  (Q35), max |d| 3e-5 (`fu_p3_panel_flags.txt`).
- Every other peak moves by less than 0.2 %.
- **Both candidates leave the impulse responses unchanged.** Changing phi alone (VA0) does not: it doubles the participation feedback
  (loop gain -0.5 -> -1.0), so the unemployment responses shrink.

### 5. Tier D (the standard dev-loop form of the same question)

- **(B), R0** (`fu_run_tierd.sh b`: DEV_PATCH = fu_patch_baseline_ugap.py on the workspace baseline, joint untouched; log
  `logs/DEV_FU_B_20261208_145025.log`, token **`DEV FU_B: DONE`**). Against the record:
  - 1 sign, 0 band, 1 move over 208 cells, all the eps_wdr dwelling lobe swap (-0.0130 -> +0.0130);
  - otherwise max |peak difference| 2.0e-3, eps_tot_perm business investment (`tierd/FU_B_screen_diff.txt` against the null's screen);
  - LR mini 89 PASS / 3 FAIL: the null's three rows, values equal to 1e-5.
- **(A), R0 + MCE** (`fu_run_tierd.sh a_fix`: DEV_MCE=1 against the cached record, with the DEV_SET null-set `au_phi_lfp=0.50` first). [superseded] (the pre-landing value)
  Log `logs/DEV_FU_AFIX_20261208_145346.log`, token **`DEV FU_AFIX: DONE`**; peaks `tierd/DEV_FU_AFIX_*_v{1,2}.csv`; grid paths
  `tierd/FU_AFIX_paths.txt`; differences `tierd/FU_AFIX_diff.txt`.
  - Null-set: 0 sign, 0 move, 0 peak-quarter over 403 cells.
  - (A): 1 sign / 1 move / 1 peak-quarter, all the eps_wdr dwelling lobe swap.
  - R0, otherwise: max |peak difference| 1.7e-3 (eps_pop_bar_B unemployment +0.9936 -> +0.9919).
  - **MCE:** max |peak difference| 2.7e-3 (eps_tot_perm business investment +2.4837 -> +2.4809); largest relative move 1.05 % (eps_ustar_A,
    ten-year rate); grid-path max |difference| 3.0e-3 (R0 2.2e-3).
  - LR mini 89 PASS / 3 FAIL, the null's three rows.
  So (A) leaves the MCE responses unchanged too. HY was not run.

checkcode on the patched copies (`patch/supply_candA.m`, `patch/auspac_baseline_candB.m`) gives no message the live files do not already
give (line numbers shift; the copy's file-name message is an artefact of the copy).

## Recommendation

**Candidate (A)** [a judgement on the measurements above]. The cause is a fixable inconsistency, and (A) removes it:
- the identity becomes the accounting the data are built on, and the history residual falls from s.d. 0.35 to 0.012 pp;
- the unemployment dynamics and every R0 class response are unchanged (max 2.2e-3);
- the real long run is unchanged;
- it needs no add-factor, no decay parameter and no launch-specific rule;
- the halved participation coefficient is not rejected by any estimate, where the reference's -0.15 is rejected in two of three samples.

What it costs:
- a ruling, because both parameters are the ported reference's calibration (supply.m:211-213) and the participation gap's own response
  halves;
- a model landing (pilot, rebase recalibration, light battery).

**Candidate (B)** is the baseline-only fallback. It gives the same first-quarter result (mean fall 0.156 against 0.166 pp) without
touching the model, but it treats the symptom with an exogenous approximation (an AR(1) forecast) of a residual that is really
(1-phi) x the participation gap. It also reverses R308's "zero in simulation", which needs a ruling.

Neither candidate removes the rest of the first-quarter fall (about 0.16 pp on average, 0.18-0.22 at 2026Q2). That remainder is the
hours-per-worker and participation laws' own forecasts and employment momentum, which the data's residual persistence supports (Part 2).

## Landing checklist (nothing here was done)

**Files in `auspac/` that would change.**
- (A)
  - `auspac/blocks/supply.m` (the diff: two assignp lines after the labour port's assert; control C1 arm B turned from "must fire" to
    "small and non-zero"; one report line).
  - `auspac/data/build_dbase.m` (a comment only; its local `au_phi_lfp = 0.5` must stay, because it selects the CES base quarter, R308 [superseded] (a local history-builder value, not the model parameter, which is 1)
    Addendum A).
  - Optionally `auspac/blocks/supply.mod`: the placeholders at :368-370 and the "half-weight" comment at :739-741, so the prose is not stale.
  - Then the generated files: `auspac/model/consumption_joint.mod` (pilot + build_joint), the MCE/HY joints at the battery,
    `auspac/blocks/supply_block_report.txt`, `auspac/aux/auspac_model_object.json` (export leg), and `auspac/parity/rebase_calibration.txt`
    (re-run `unconditional_close.m` / `run_unconditional.sh`; the joint hash changes, so Check RC reads STALE until then).
- (B)
  - `auspac/parity/auspac_baseline.m` only (the diff). Optionally a `desc` field naming the carry and its rho, so reports describe the
    baseline they ran.
  - `auspac/FORECASTING_MODE.md` (a paragraph beside R184's).

**Tools that read the baseline.** 157 files under `auspac/` call or mention `auspac_baseline` (`baseline_readers.txt`); most are
historical probes. The live consumers:
- the batteries: `probes/class_table_probe.m`, `probes/dev_panel.m`, `probes/lr_probe.m` (run_mini, run_step_fast, run_light);
- `model/pf_exhibit_setup.m`, which builds every MCE/HY baseline from `auspac_baseline(2T)`, so (B) changes the forward baselines too;
- `probes/unconditional_close.m`;
- `probes/run_baseline_paths_dump.m` (the paper's baseline figure);
- `probes/run_contrib_dump.m` (reads `init`, the history, only [inferred unaffected]);
- the scenario tools `scenario/scenario_run.m`, `scenario_run_fwd.m`, `fwd_setup.m`, `condition_path.m`, `optcontrol_run.m`,
  `scenario_bands.m`;
- `probes/forecast_mode_smoke.m`, `probes/vintage_smoke.m`;
- the parity reports `parity/monetary_irf.m`, `govt_shock.m`, `hyb_monetary_irf.m`, `pf_monetary_irf.m`, `cutover_package.m`,
  `shock_battery.m`, `phase_attribution.m`;
- the out-of-sample chains `research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/tools/oos_chain.sh` and `oos_t1_chain.sh` (AUSPAC_LAUNCH);
- guards: `aux/battery_key.py` hashes auspac_baseline.m, so (B) changes the battery key; `aux/check_rebase_calibration.py`;
  `aux/check_auspac_irf.py` (convention pinning).

**The branch trap** (memory: a new branch can un-exogenise an equation in tools that zero the old one) [stated: grep].
- Outside supply.m, build_dbase.m and pilot_gate.m (which deletes it for its own history inversion), no live tool zeroes or replaces
  `res_AU_U_GAP`. Three historical probes mention it (`p38_auspac_ugap_probe.m`, `perm_closure_probe.m`, `n22j_supply_split.m`).
- (B) uses an existing exogenous column that every tool copies from innov0.
- (A) adds no branch.

**To regenerate after either landing.**
- The class table (`auspac/probes/class_table_report.txt`, `class_table_paths.csv`, all three regimes) and the paper's IRF figures
  (Check DD-IRF).
- `auspac/probes/baseline_paths.csv` and the paper's baseline figure. ⚠ `documentation/rdp/tools/make_baseline_figure.py:41` keys
  staleness on the JOINT hash only, so after (B), which leaves the joint unchanged, it would NOT flag a stale baseline CSV: re-run it by
  hand or extend the guard to auspac_baseline.m.
- The scenario EXAMPLE set (and the PHASE_* specs at the phase close). They publish deviations from their own no-shock path, so they
  should move only at second order, but the MCE/HY baselines change.
- The out-of-sample evaluation (Appendix G); the unemployment errors at h1-h4 will change.
- `auspac/FORECASTING_MODE.md`, the R308 disclosure, the register entry, the glance page (make_model_glance.py).
- The paper's Run A paragraph on the 4.4475 -> 4.0645 fall (the paper agent's).

**Battery.** Both: the light battery (R418: converges in R0/MCE/HY with its walls). (A) is a model change: pilot, rebase recalibration
(Check RC), then the light battery. (B) has no pilot, but battery_key.py changes, and the forward baselines change, so the PF walls must
re-pass.

**Rulings to ask for, with their tests.**
- (A) touches the ported calibration of `au_phi_lfp` and `au_alpha_lfp_u`. Test: the R0 class panel is unchanged to 2.2e-3, the history
  residual s.d. is 0.012, and the alpha estimates are in `p2_lfp_law_ols.txt`.
- (B) touches R308 ("zero in simulation"). Test: the 8-launch table, the T = 800 pass and the panel.

## NOT established

- **MCE and HY for (B)**, and HY for (A). The forward baselines change under (B) through pf_exhibit_setup's call; deviations in MCE/HY
  were not measured. No PF walls (W1-W3e, LEG C), no light battery, no 2T horizon check.
- **unconditional_close.m was not re-run.** YUP/NADD unchanged is an inference from the unchanged T = 800 terminal state.
- **The out-of-sample evaluation** (Appendix G) was not re-run under either candidate.
- **The eight launches use the 2026Q2 calibration scalars** (as Run A) and the full-history trend drifts (AUSPAC_LAUNCH's convention).
  (B)'s rho is real time; the A/B launch values were not recalibrated.
- **Scenario examples** were not run.
- **Part 1(a) defines "switched off" as freezing the effective rates** (au_hh_kl / au_hh_kd = 0). Zeroing the stock weights au_hh_dl /
  au_hh_dd would also remove the level of interest flows from net lending and move the baseline; it was not run. HY was not run. The
  mining part's reason (A$ cash flow via the exchange rate) is [inferred], not decomposed.
- **Whether FR-BDF and ECB-BASE write the unemployment rate as the exact 1 - N/LF identity** (which (A) would match) was [assumed-absent]:
  not checked against their documentation here.
- **Part 2's data check is on the database the baseline inverts** (dbase_updated.mat, 2026Q2 vintage) and the 6202 workbook on disk. The
  employment-source term E depends on the manual panel's splice and will differ by vintage.

## Housekeeping

- **Nothing under `auspac/`, `data/`, `archive/` or `documentation/` was edited by this work.** The live joint still hashes to f6c35d675e6f.
  `git status` shows `auspac/aux/run_guard_sweep.sh` modified at 14:21: another agent added a `check_regime_rw` guard line. It is not
  from this work, and so are the `documentation/` changes. Nothing was committed, staged, branched or stashed.
- MATLAB ran only in the Tier D workspace `~/AUSPAC_devws`. That workspace now holds the last Tier D variant (the joint with
  au_phi_lfp 1, au_alpha_lfp_u -0.075); the next `run_dev.sh` re-syncs it.
- Candidate (B) was applied only to the workspace's copy of `auspac_baseline.m` (`logs/fu_p3_ws_baseline.diff` shows the workspace
  against the live file) and to `patch/auspac_baseline_candB.m`. Candidate (A) exists only as `patch/supply_candA.m`,
  `patch/build_dbase_candA.m` and the diff.
- **Deviations, stated.**
  - The first `fu_p1_probe` run aborted in its MCE section: the PF dseries carries the endogenous only, so AU_IB_AG was missing. It was
    fixed and re-run; its R0 section was identical, and the aborted copy was deleted.
  - One `checkcode` call (`-batch`) was started while the aborted run's MATLAB may still have been tearing down, after its ABORTED token was
    written.
  - The first `fu_run_p3.sh` call stopped at its own guard (the workspace joint was still the last a_mce variant). The live joint was
    copied back into the workspace and it was re-run.
  - `fu_p3_probe` §2 ranked level differences with 100*log on percent-class levels (e.g. AU_P_STAR_L); `fu_p3b_probe` replaces that read.
    Its table in the report is superseded by `fu_p3b_report.txt`.
- **Power.** The machine was on battery throughout: 50 % at the start, 30 % at the end.

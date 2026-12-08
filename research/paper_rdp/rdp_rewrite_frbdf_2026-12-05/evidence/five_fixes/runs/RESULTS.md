# Five fixes, runs A and B (programme RW, 2026-12-08)

Model of record: `auspac/model/consumption_joint.mod`, git hash-object **f6c35d675e6f** (HEAD d60f53a56). No file under `auspac/`
was edited (`git status --short auspac/` empty before and after). Every MATLAB run was one process at a time under `caffeinate -ims`,
in the Tier D workspace `~/AUSPAC_devws` (outside the repo), never in the live `auspac/`. Each run is judged by the token it prints.
The machine ran on battery (86 % at the start, `pmset -g batt`).

## RUN A (paper item 4): the first-quarter fall in unemployment. DONE

**Question.** In the R0 no-shock baseline (`auspac_baseline` + `auspac_simul_bw`, the paper's Figure `fig:rw_baseline`, launch
2026Q2) the unemployment rate falls from 4.4475 per cent in 2026Q2 (the last data quarter) to 4.0645 in 2026Q3 (the first projection
quarter), -0.3830 pp. Why?

**Method.** `ffa_u_launch_probe.m` (run by `ffa_run.sh`) rebuilds the baseline exactly as `auspac/probes/run_baseline_paths_dump.m`
does, in the Tier D workspace after the null control, with the workspace joint asserted byte-identical to the live record. It
evaluates every term of the market-hours equation (consumption_joint.mod:2924) at the launch quarter and at Q1, follows the
identities from hours to employment to the unemployment rate (:3830 market employment, :3845 total employment, :3575 employment gap,
:3476 trend employment, :3578 participation gap, :3581 hours-per-worker gap, :3491 u-gap, :3494 unemployment rate), decomposes the Q1
change exactly, and re-simulates with each launch-quarter residual held on the projection. The default path reproduces the paper's
numbers (4.4475 -> 4.0645, the figure's `baseline_paths.csv`). The Q1 residual of the hours equation computes to -8.4e-12 (the
formula is the model's). Report `ffa_u_launch_report.txt`, paths `ffa_u_launch_paths.csv`, log `logs/ffa_u_launch.log`.

**Answer: it is a launch artefact, not behaviour of the hours equation.** On history, three labour-market relations carry
residuals that reconcile the model's identities with the data. The baseline sets every residual of the cyclical equations to zero from
the first projection quarter (`auspac_baseline.m:157`; the 'rebase' convention carries add-factors only on the demand targets, some
price laws, the exchange rate and the employment target, `:352-558`). At the 2026Q2 launch those three residuals are:

| relation | launch residual | effect on U at Q1 when it drops to zero |
|---|---|---|
| unemployment-gap identity (:3491): the published rate less the rate implied by the model's employment, trend employment and participation measures | +0.2297 pp | **-0.2297 pp** |
| hours-per-worker gap law (:3581) | +0.00333 (hours per worker 0.33 % above what the law explains) | **-0.2066 pp** (the gap falls, so the same hours need more workers) |
| participation gap law (:3578) | +0.00090 | **-0.0433 pp** |
| **sum of the three** | | **-0.4795 pp** |

The equations' own dynamics move the rate the other way, by **+0.0965 pp**: -0.4795 + 0.0965 = -0.3830.

**The exact decomposition** (section 3 of the report; it sums to the simulated change with zero error):

| part | pp of unemployment |
|---|---|
| u-gap identity residual dropped | -0.2297 |
| hours-per-worker gap: its launch residual dropped | -0.2066 |
| hours-per-worker gap: its own law (persistence 0.82, output gap, error correction) | +0.0672 |
| participation gap: its launch residual dropped | -0.0433 |
| participation gap: its own law | -0.0051 |
| employment growth against trend labour-force growth (below) | +0.0345 |
| NAIRU (unchanged, 4.1863) and the other identity residuals | 0.0000 |
| **total** | **-0.3830** |

The employment line: total employment grows 0.489 % at Q1 and trend heads 0.379 %. Market hours grow 0.287 % (below trend), which adds
+0.057 pp; non-market, mining and farm employment grow faster than trend, -0.023 pp. Net +0.035 pp.

**The market-hours equation term by term** (dlog AU_L_MKT, per cent a quarter; launch evaluated on the history without the R184 shift):

| term | launch 2026Q2 | Q1 2026Q3 |
|---|---|---|
| error correction | -0.2686 | 0.0000 |
| momentum (0.40 x last quarter's growth) | +0.3309 | +0.1668 |
| lags 2 and 3 | +0.0109 | -0.0005 |
| expectation of trend-hours growth (pe_l_o) | +0.2140 | +0.2099 |
| growth-neutrality term | -0.0012 | -0.0022 |
| belief expectation of the cyclical target (pe_l_hat) | -0.0241 | -0.1210 |
| demand gap | +0.0305 | +0.0298 |
| change in the demand gap | -0.0376 | +0.0037 |
| residual | +0.1622 | 0 |
| **hours growth** | **+0.4170** | **+0.2866** |

- The error-correction term is zero at Q1 by construction: the R184 employment-target add-factor (+0.007119, decaying at 0.9) puts the
  target at the launch level of hours. With that add-factor switched off the term is -0.21 pp of hours growth and the rate at Q1 is
  4.1968 instead of 4.0645. The R184 convention therefore removes a +0.13 pp rise; it does not cause the fall.
- The momentum term carries 0.40 of the launch quarter's growth (0.417 %, of which 0.162 was the residual).
- Market hours growth contributes -0.178 pp to the Q1 change in levels: momentum -0.103, trend-hours expectation -0.130, belief
  expectation +0.075, demand gap and its change -0.021, lags 2-3 and growth neutrality +0.002. Against trend labour-force growth
  (+0.363 pp) this is the +0.057 above.

**Counterfactuals** (section 4; each holds one launch residual on the projection, so Q1 is the only quarter they read cleanly):

| variant | U 2026Q3 | 2026Q4 | 2027Q2 | 2028Q2 |
|---|---|---|---|---|
| default (the paper's baseline) | 4.0645 | 3.9028 | 3.8484 | 4.3316 |
| u-gap identity residual held | 4.2942 | 4.1423 | 4.1143 | 4.5818 |
| hours-host residual held (+0.162 pp/q) | 3.9638 | 3.6856 | 3.4698 | 3.9246 |
| hours-per-worker gap residual held | 4.2710 | 4.2693 | 4.4527 | 5.1164 |
| participation gap residual held | 4.1078 | 3.9849 | 3.9989 | 4.5658 |
| R184 employment-target add-factor off | 4.1968 | 4.1751 | 4.2674 | 4.6290 |
| all four launch residuals held | **4.4436** | 4.3748 | 4.4940 | 5.1993 |

With all four held, the rate at Q1 is 4.4436, 0.004 pp below the launch. The four Q1 effects add to +0.3788 against +0.3791 jointly.
The hours-host residual is the fourth: holding it would lower the rate a further 0.10 pp.

**The u-gap residual is a standing wedge, not one quarter's noise.** Its history is +0.50 (2024Q3), +0.48, +0.40, +0.40, +0.33, +0.23,
+0.21 and +0.23 (2026Q2) pp. The published unemployment rate has sat 0.2 to 0.5 pp above the rate the model's identity gives for two
years. Dropping it is a level mismatch between the last data quarter and the first simulated quarter.

**Every launch shows it** (`ffa_u_launch_multi.m` / `ffa_run_multi.sh`, report `ffa_u_launch_multi_report.txt`; the forecast-evaluation
launch route `AUSPAC_LAUNCH`, with the 2026Q2 calibration scalars):

| launch | U launch | dU at Q1 | u-gap residual | dU at Q1, four residuals held |
|---|---|---|---|---|
| 2023Q2 | 3.6140 | -0.7066 | +0.3047 | -0.8286 |
| 2024Q2 | 4.0521 | -0.1800 | +0.2944 | +0.2132 |
| 2024Q4 | 4.0064 | -0.6012 | +0.4790 | -0.0674 |
| 2025Q2 | 4.1713 | -0.3816 | +0.3967 | -0.1659 |
| 2025Q3 | 4.3006 | -0.4318 | +0.3257 | -0.3845 |
| 2025Q4 | 4.2520 | -0.2314 | +0.2323 | -0.0158 |
| 2026Q1 | 4.2271 | -0.4742 | +0.2146 | -0.4882 |
| 2026Q2 | 4.4475 | -0.3830 | +0.2297 | -0.0039 (= the main probe) |

- The rate falls at Q1 at all eight launches, by 0.42 pp on average.
- The u-gap residual is positive at all eight (mean +0.31). It alone takes U down by exactly that amount at Q1, about three-quarters
  of the average fall.
- The rest varies by launch. Where the launch quarter's hours residual is large (2023Q2 +1.1 pp/q, 2026Q1 +0.70), holding it adds
  hours growth and the 'four held' column falls further. That column is a Q1 reading for those launches, not a clean counterfactual.

**NOT established.**
- Why the published unemployment rate exceeds the model's identity by 0.2 to 0.5 pp. The wedge's source in the data construction
  (trend heads `AU_NSUP_L`, the NAIRU path, the participation gap, the employment aggregates) was not traced.
- No fix was tried. Carrying the u-gap wedge, for example decaying like the exchange-rate hold, would be a change to
  `auspac/parity/auspac_baseline.m`, which is out of scope. Its effect on the forecast errors of Appendix G was not measured, and the
  out-of-sample evaluation was not re-run.
- The other launches use the 2026Q2 rebase scalars and were not recalibrated. Their residual effects other than the u-gap wedge were
  not decomposed term by term.
- Holding a growth-equation residual (the hours host) is a Q1 reading only. Beyond Q1 it is a permanent growth shift, not a level hold.
- R0 only. The model-consistent and hybrid baselines were not examined.

## RUN B (paper item 5): the joint "Australian estimates" sensitivity. DONE (Tier D; not scoreable)

**Method.** Tier D (`auspac/run_dev.sh`) in the workspace `~/AUSPAC_devws`. Runner `b_run.sh`; chains `b_chain.sh`, `b_after2.sh`,
`b_after3.sh` and `b_clone_chain.sh`; tables `B_tables.md`, generated by `b_tabulate.py`; logs in `logs/`.
- The R0 class table runs at T = 200 against the published class table (`auspac/probes/class_table_report.txt`): sign, band and
  >10 % moves over 208 cells, plus the R0 long-run mini (4 arms).
- `DEV_MCE=1` runs `dev_panel`: every class shock in R0 (T = 200) and MCE (T = 100, no 2T ramp) against the record's own dev panel
  at the same settings (`logs/record_f6c35d675e6f_R200_M100_R0MCE_all.csv`), 403 cells, with paths on a quarter grid.
- Peaks below are the largest absolute value in the window, with its quarter (dev_panel's quarter count; the class table's can
  differ by one).

**Null controls (run first).**
- R0 (`FFB_NULL`): 0 sign, 0 band, 0 move over 208 cells. Long-run mini: 89 PASS, 3 FAIL, the record's own three (AU_KB_NM under
  eps_eff_bar and eps_pop_bar_B; AU_NFA_GDP under eps_s).
- MCE (`FFB_MCE_NULL`, au_s_rho = 0.775, its own value): 0 sign, 0 move, 0 peak-quarter over 403 cells.

**The coefficients moved together.**

| coefficient (name) | record | Australian estimate used | source | how it was set |
|---|---|---|---|---|
| price speed `au_ecm_pac_pq` | 0.05 | 0.024 | native 0.0237855, s.e. 0.0087 (prices_block_report.txt) | re-minted: price expectation weights, momentum 0.5808, inflation-anchor coefficient 0.3308, `au_pq_rer`, growth-neutrality term 0.0890 (open item R1(a) clone pilot) |
| hours speed `au_ecm_pac_l` | 0.30 | 0.162838 | native 0.1628, s.e. 0.1033, t 1.58 (employment_block_report.txt:24,48) | J4: re-minted by the block's own hook `AUSPAC_LK` (weights, growth-neutrality term -0.00345 -> +0.01609). J1/J2: weights held at their 0.30 values |
| consumption speed `au_ecm_pac_consumption` | 0.12 | **0.07** | the PAC-consistent likelihood-profile optimum with 2020-21 dummies, 95 % set 0.05-0.10 (`research/model_build/programmes/simulation_properties_2026-10-13/evidence/sp_d/sp_d_detrm.txt:13-14`, measured on the 2026-10-14 record and not re-estimated); the ends of the paper's range 0.04 and 0.14 also run | J4: re-minted (weights, growth-neutrality term 0.1251 -> 0.2058, the income-expectation coefficients `au_cyx_*` re-derived by build_joint). J1/J2: held |
| RER-gap persistence `au_s_rho` | 0.775 | 0.87 | native 0.866258 (financial_block_report.txt:62) | parameter only, as R1(b) |
| user-cost persistence `au_rkb_ar_L1` | 0.8907 | 0.929 | OLS 0.9293, s.e. 0.0289 (financial_block_report.txt:265) | parameter, with the five loadings scaled by 0.6498 so the long-run effects stay one (`au_rkb_i10y` = `au_rkb_fisher` = 0.071, `au_rkb_rpk` 0.17565, `au_rkb_cgk` 0.07005, `au_rkb_cit` 0.25092), as R1(c2) |
| extension J3 only: policy smoothing `au_taylor_rho` | 0.92 | 0.96 | full-sample least squares (W06b_other.tex:69) | `au_taylor_pi_r` 0.0815 -> 0.04077 so the long-run inflation response stays 1.019; `au_taylor_u_r` unchanged (rw_todo_probe (G)'s "as estimated" row) |

**Excluded, and why.**
- Mining-investment speed: the native estimate is 1e-10 (mining_block_report.txt:26), effectively zero.
- The price equation's demand term: the estimate is wrong-signed (native -0.021).
- The funding-rate coefficient of the user cost: -0.0236, s.e. 0.0203, t -1.16, wrong-signed (financial_block_report.txt:264).
- Government-consumption speed: -0.001, s.e. 0.014, zero.
- Not run, although they have Australian estimates:
  - the consumption output-gap coefficient (0.18; the paper calls it biased upward by simultaneity);
  - the labour-income coefficient (0.10 against 0.18);
  - the hours momentum lag (0.40 calibrated, estimates 0.27-0.33);
  - the dwelling accelerator (its estimate is dominated by the mechanical link to GDP);
  - the wage equation's real-wage level term (excluded by the imposed form).

**Variants.**
- **J4**: all five, with the price, consumption and hours weights re-minted by the pipeline in a scratch clone (PILOT GATE: ALL PASS,
  joint 895e925f18d7, `joint_ff_j4.mod`, `J4_joint_diff.txt`; 85 assignments changed: 72 expectation weights and 13 others), plus
  the RER and user-cost estimates on top.
  **This is the most faithful joint run.**
- **J2**: the same five, but only the price block re-minted; the hours and consumption weights are held at their record values.
- **J1**: J2 with the price weights held as well. J1 and J2 differ by 2 % or less in every headline cell.
- **J5**: J2 without the hours speed.
- **J3**: J2 plus the estimated policy rule.
- Single runs: the hours speed alone and the consumption speed alone (fixed weights).
- J2 with the consumption speed at 0.04 and at 0.14.

**Joint result (J4) against the record** (R0 T = 200 / MCE T = 100):

| shock / leg | record R0 | J4 R0 | record MCE | J4 MCE |
|---|---|---|---|---|
| monetary: GDP trough % | -0.3400 @Q9 | **-0.2785 @Q11 (-18 %)** | -0.3533 @Q8 | **-0.2843 @Q10 (-20 %)** |
| monetary: unemployment peak pp | +0.1300 @Q9 | **+0.0596 @Q10 (-54 %; leaves the class band)** | +0.2261 @Q5 | **+0.1338 @Q6 (-41 %)** |
| monetary: CPI y/y trough pp | -0.1331 @Q10 | **-0.1172 @Q12 (-12 %)** | -0.2049 @Q9 | **-0.1448 @Q10 (-29 %)** |
| monetary: real exchange rate % | -0.8552 @Q5 | -0.6591 @Q7 (-23 %) | -0.8678 @Q5 | -0.7225 @Q8 (-17 %) |
| monetary: business investment % | -1.3806 @Q14 | -1.1892 @Q16 (-14 %) | -1.2427 @Q12 | -1.1595 @Q14 (-7 %) |
| monetary: consumption % | -0.2985 @Q13 | -0.2647 @Q19 (-11 %) | -0.3226 @Q10 | -0.2386 @Q14 (-26 %) |
| 10 % appreciation: GDP % | -1.5528 @Q5 | -1.8688 @Q5 (+20 %) | -1.5776 @Q5 | -1.8934 @Q5 (+20 %) |
| appreciation: unemployment pp | +0.6709 @Q7 | +0.3664 @Q7 (-45 %) | +1.0763 @Q4 | +0.8273 @Q4 (-23 %) |
| appreciation: CPI y/y pp | -0.7866 @Q4 | -0.9038 @Q4 (+15 %; leaves the class band) | -0.9197 @Q4 | -0.9810 @Q4 (+7 %) |
| commodity +10 % permanent: GDP % | +0.4785 @Q96 | +0.5059 @Q97 (+6 %) | +0.4940 @Q76 | +0.5061 @Q77 (+2 %) |
| commodity: real exchange rate % | -3.9759 | -4.0007 | -4.0150 | -4.0137 |
| commodity: CPI y/y pp | -0.1663 @Q10 | -0.1832 @Q11 | -0.1628 @Q8 | -0.1778 @Q9 |
| commodity: unemployment pp | +0.1266 @Q9 | +0.0503 @Q9 | +0.1240 @Q5 | +0.1080 @Q5 |
| government spending: GDP % | +1.2414 @Q2 | +1.2423 @Q2 | +1.1843 @Q2 | +1.2057 @Q2 |
| government spending: unemployment pp | -0.4354 @Q4 | -0.3159 @Q3 | -0.4673 @Q2 | -0.3418 @Q2 |

**Which headline conclusions survive (J4).**
- **Monetary transmission: the sign and timing survive; the size is about a fifth smaller.** GDP falls 0.28 per cent at its trough in
  both regimes, after 10-11 quarters, against 0.34-0.35 after 8-9. The year-ended CPI trough is 0.12-0.14 pp against 0.13-0.20.
  In R0, GDP is -0.278 at Q12 and -0.105 at Q40.
- **The regime comparison survives.** The three-regime claim was tested in two regimes only; HY was not run. R0 and MCE GDP troughs
  are 2 % apart (-0.279 and -0.284; the record's are 4 % apart). In MCE unemployment still rises sooner and further (+0.134 at Q6
  against +0.060 at Q10), and inflation falls further (-0.145 against -0.117).
- **The unemployment peak is the result that moves most.** It is about half the record's in R0 and 40 % smaller in MCE, and in R0 it
  leaves the class band. Its sign survives only with re-minted hours weights:
  - with the hours weights held at their 0.30 values (J1, J2, J3, and the hours speed alone), R0 unemployment rises to +0.016 at Q6
    and then falls to -0.034 at Q20 after a tightening;
  - it also changes sign after the appreciation (+0.146 at Q4, then -0.208 at Q12) and after the commodity shock;
  - re-minting the weights (J4) removes every one of those R0 sign changes.
- **The commodity three-phase response survives in both regimes:**
  - the real exchange rate appreciates 2.25 % on impact and 4.0 % in the long run;
  - GDP dips to -0.280 % at Q8 in R0 (record -0.283 at Q6) and -0.172 % at Q6 in MCE (record -0.124);
  - GDP is positive from the Q32 grid point in R0 (record Q32) and Q16 in MCE (record Q12);
  - GDP reaches +0.49 / +0.51 % at Q80 (record +0.47 / +0.49);
  - inflation falls (-0.18 pp) and the policy rate eases (R0 trough -0.143 pp at Q21, record -0.160 at Q17).
- **The appreciation's GDP trough is about 20 % deeper** in both regimes, and its year-ended CPI fall leaves the class band in R0. This
  is R1(b)'s RER-persistence effect.
- **The fiscal multiplier is unchanged** (GDP +1.24 R0, +1.21 MCE).
- **Exports to the exchange rate:** -0.96 -> -1.26 % (R0) and -0.94 -> -1.25 % (MCE). They respond about 30 % more, which weakens the
  "exports respond less" comparison of the conclusion. That comparison was not re-run against the comparator models.
- **Sign changes.** 20 of 403 cells change sign in J4, 5 in R0 and 15 in MCE.
  - The R0 five are all small cells (|peak| < 0.1): public consumption and investment after a cost-push shock, public consumption after
    the appreciation, the real exchange rate after a term-premium shock, and dwellings after a world-demand shock.
  - MCE, among the 15: business investment after a government-spending rise (-0.79 % at Q20 -> +0.75 % at Q3, the same flip R1(c1)
    found); year-ended CPI after the permanent efficiency and population shocks (+0.094 -> -0.087 and -0.137, the R1(a) re-mint flip);
    and the term-premium shock's CPI, policy rate and real exchange rate (cells of 0.05-0.11).

**Long-run tests.** The J4 R0 mini (4 arms) has 15 FAIL against the record's 3. The new failures:
- eps_eff_bar and eps_pop_bar_B: business investment settles at 1.055 and 1.052 of the proportional amount (tolerance 0.05);
- eps_s, against a tolerance of 0.01: consumption -0.046, business investment +0.014, imports -0.037, real wage level +0.047, wage
  growth gap -0.058 (tolerance 0.05), demand gap -0.013, output gap -0.016, RER +0.013 (tolerance 0.012), real wage +0.053;
- NFA/GDP after eps_s -6.59 against -2.04 (already failing on the record).
Most of the eps_s rows are R1(b)'s RER-persistence failures. The 18-arm read is under "18-arm long-run reads" below.

**Attribution** (single runs, GDP / unemployment / CPI trough change in R0 and MCE after the monetary shock):

| alone | GDP R0 / MCE | U R0 / MCE | CPI R0 / MCE |
|---|---|---|---|
| RER persistence 0.87 (R1(b)) | -6 % / -9 % | -11 % / -13 % | -6 % / -8 % |
| consumption speed 0.07 | -8 % / -7 % | -8 % / -8 % | -8 % / -5 % |
| user-cost persistence 0.929 (R1(c2)) | -6 % / -3 % | -4 % / -3 % | -4 % / -1 % |
| hours speed 0.163, fixed weights | -3 % / +0 % | **sign** / -28 % | -7 % / -10 % |
| price speed 0.024, re-minted (R1(a)) | 0 % / -0 % | 0 % / -1 % | +10 % / -12 % |

The single effects on the GDP trough add to about -22 % (R0) and -19 % (MCE). The joint J4 gives -18 % and -20 %.

**Other variants.**
- **J5** (J2 without the hours speed):
  - R0 screen: 1 sign change (dwellings after world demand, 0.013) and 2 band exits (monetary unemployment +0.0997; appreciation CPI
    -0.906);
  - monetary GDP -0.273 / -0.285, unemployment +0.100 / +0.175, CPI -0.119 / -0.156 (R0 / MCE);
  - 15 long-run FAIL on the mini.
- **J2** (hours and consumption weights held): 54 sign changes, 40 of them in the R0 screen. R0 unemployment changes sign under the
  monetary, appreciation, commodity, cost-push and term-premium shocks. 25 long-run FAIL on the mini.
- **J3** (J2 + the estimated policy rule):
  - the monetary GDP trough deepens to -0.371 @Q22 (R0, +9 % against the record) and -0.434 @Q12 (MCE, +23 %);
  - CPI -0.133 / -0.231;
  - the policy rate is still +0.42 pp at Q20 (R0);
  - R0 unemployment keeps J2's sign change (fixed hours weights);
  - 26 long-run FAIL on the mini.
- **Consumption speed at the range ends** (on J2):
  - at 0.04: monetary GDP -0.245 / -0.269, the R0 commodity dip lasts to about Q60 (GDP -0.090 at Q40), 39 long-run FAIL;
  - at 0.14: monetary GDP -0.296 / -0.308, 19 long-run FAIL.

**18-arm long-run reads** (R0, T = 200; `lr18_compare.py` against the record's own `auspac/probes/lr_neutrality_report.txt`, whose R0
rows the Tier D null mini reproduces digit for digit on its four arms). The record fails 11 R0 rows: capital under the permanent
supply shocks, and NFA/GDP after six temporary shocks.
- **J4: 47 R0 FAIL rows; 37 are new and 1 heals** (NFA/GDP after the cost-push shock). `logs/FFB_J4_LR18_compare.txt`. The new rows:
  - business investment settles at 1.052-1.055 of the proportional amount after the four permanent supply shocks (efficiency, hours,
    participation, population; tolerance 0.05);
  - after the temporary shocks (consumption demand, government spending, monetary, cost-push, trend inflation, appreciation) consumption
    is still 0.013-0.056 off and imports, the real wage, business investment and the output gap 0.010-0.06 off at T = 200
    (tolerance 0.01);
  - NFA/GDP after the consumption-demand shock (-0.89) and the second foreign-demand arm (-0.19).
  These are slower returns: most rows are marked MOVING, and the slower consumption speed and the more persistent exchange-rate gap
  are the obvious candidates. **Attribution row by row was not run.**
- **J5 (no hours speed): 56 R0 FAIL rows, 45 new, none healed.** `logs/FFB_J5_LR18_compare.txt`.

**Mechanism of the R0 unemployment sign change** (diagnostic `FFB_H_YG0`, not an Australian-estimates variant). The hours speed at
0.163, with the weights held at 0.30 and the carried-over demand-gap level leg `au_l_ygap_sr` (-0.0396) set to zero, restores every R0
unemployment sign: monetary +0.050, appreciation +0.259, commodity +0.032. This is the slow-EC integration of a level leg (register
§1.-1075, R378). Re-minting the hours weights and growth-neutrality term (J4) also restores the signs, with the leg kept. The R0
unemployment response at the Australian hours speed therefore depends on the hours expectation being re-derived at that speed.

**What the joint run shows, in one paragraph.** Moving the five calibrated coefficients to their Australian estimates together keeps
the sign and timing of every headline response, and the commodity three-phase shape. It makes the monetary GDP trough about a fifth
smaller (0.28 against 0.34-0.35 per cent), the inflation trough 12-29 % smaller, the unemployment peak 40-55 % smaller, and the
exchange-rate shock's GDP trough about a fifth deeper. It leaves the fiscal multiplier unchanged. It breaks many long-run tests at
T = 200, through slower returns rather than new levels, except business investment under the permanent supply shocks. Adding the
estimated policy-rule smoothing (J3) more than offsets the smaller monetary response (-0.37 / -0.43). This is a Tier D answer.

**NOT established.**
- Tier D is NOT SCOREABLE:
  - no recalibration of the baseline (the J4 pilot's launch levels are not re-closed; differenced IRFs do not depend on them);
  - no perfect-foresight wall set (W1-W3e, LEG C), no hybrid regime, no 2T horizon check;
  - MCE at T = 100.
  Whether J4 would pass the landing battery's walls is unknown.
- The estimates are each block's own, conditional on the other calibrations; they are not a joint re-estimation:
  - the hours speed 0.163 comes from a fit where the momentum lag was 0.31, but the lag stays at 0.40 here, and the speed is not
    significant (t 1.58);
  - the consumption speed 0.07 is the 2026-10-14 record's profile optimum, not re-estimated on the current model;
  - the RER and user-cost persistences were set as parameters, with nothing downstream re-derived.
- The price speed's re-mint re-estimated the price block conditional on the record's other coefficients, not on the joint set.
- J3 (policy rule) and the consumption-range runs used the fixed hours weights, so their R0 unemployment cells carry J2's sign change.
- No attribution of the 37 new long-run failures, row by row.
- No comparator-band or peer-model re-read beyond the R0 class-band flags. The "exports respond less than in comparable models"
  claim was not re-tested.
- The class-band status in MCE was not computed (dev_panel has no bands).

## Housekeeping

- MATLAB never ran in the live `auspac/`. `git status --short auspac/` is empty and the live joint still hashes to f6c35d675e6f.
- The scratch clone used for J4 (`runs/clone`, a 2.5 GB nested git repository) was **deleted** after its outputs were saved, so that
  `git add` cannot pick up an embedded repository. Saved from it:
  - `clone_outputs/` (pilot gate report, the employment, consumption and prices block reports, the git diff stat, the block-report
    diff);
  - `joint_ff_j4.mod` and `J4_joint_diff.txt`;
  - `clone_code_patches.diff` (the clone's three edited block lines) and `clone_inputs_sha1.txt` (the 63 copied inputs, identical to
    open item R2's).
  To rebuild: `git clone` the repo to `runs/clone`, copy `open_items/runs/r2_copied_inputs.txt`'s files, run
  `open_items/runs/patch_pq_speed_clone.py <clone> 0.024` and `patch_ff_clone.py <clone> 0.07`, then `zsh b_clone_chain.sh`.
- The Tier D workspace `~/AUSPAC_devws` holds the last variant joint (J4 + FF_SET), as after any Tier D run. The next `run_dev.sh`
  re-syncs it.
- Deviations from the task's rules, stated:
  - `checkcode` ran as a foreground command through `"$AUSPAC_MATLAB"`. The literal path never appeared in a command.
  - The clone pilot used the pipeline's own `run('auspac/run_pilot.m')` form from the clone root, as open item R2 did.
- Nothing was committed or staged.

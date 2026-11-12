<!-- model-sha1: 6dc64b33ee9778ef64a3b6f322e8477be6908103 | repo-head: f4561ee | flags:  | written: 2026-11-10 -->
# AUSPAC dynamics review and fix plan (2026-11-10)

Scope: the dd-form model in `auspac/`, its dynamics only. Forecast evaluation and optimal control are out of scope. Nothing in the
repository was changed and no MATLAB or Dynare run was made for this review: every number below is read from a file on disk, and
every proposed fix is a prediction until it is tested.

## 1. Verdict

The model is a coherent member of the FR-BDF / ECB-MC family and its long-run real and nominal homogeneity holds: the population,
participation, hours, NAIRU, efficiency and permanent inflation-target arms take volumes, the real wage and unemployment where they
should go. The volume side of the Australian design goal is delivered: resource exports are set by mining capacity with a one-to-four
year time to build and no short-run price or exchange-rate response, farm output is exogenous supply and farm exports follow it.

Five things stand between this and a model whose dynamics can be trusted for the Australian questions it was built for:

1. **The model on disk has no measured dynamics, and the test that should say so cannot fail.** The compiled model is programme XD
   (joint `6dc64b33ee97`); its battery was stopped before any IRF was produced, so every IRF report on disk belongs to the previous
   build. The forward-regime walls have not been run since ISDL1, ten structural landings ago. The light battery's completion test
   matches a string that is also the report's first line.
2. **Commodity prices are not coherent on the nominal side.** The mining value-added deflator and the oil and fuel prices accumulate
   commodity-price innovations and never follow the price back down. A +10 % commodity price held for eight quarters leaves nominal
   GDP +2.8 % ten years later with real GDP +0.14 %. Programme XD makes the seam wider, because the new export deflators do follow
   the price level.
3. **A commodity boom is contractionary and does not reach households in R0.** GDP falls for the first year, unemployment rises, and
   consumption rises 0.075 % on a permanent +10 % (it was +0.49 % on 2 November). This is the central Australian shock.
4. **R0 and the forward regimes disagree in sign, not just size, on non-monetary shocks.** R0's long rate and exchange rate cannot
   see the policy rule's own response, R0's business-investment response to the policy rate is mostly a belief effect that the live
   model does not deliver, and long-run consumption differs by regime on permanent shocks.
5. **The labour block gives the wrong sign on price shocks and is too fast.** A cost-push shock lowers unemployment while GDP falls;
   MCE unemployment moves 0.35–0.61 pp in the first quarter of a demand shock; 35 % of employment jumps with labour supply in the
   same quarter.

Most of items 3–5 are already disclosed in `auspac/KNOWN_LIMITATIONS.md`. What this review adds is the mechanism in several cases,
the items marked NEW below, and an order of work.

## 2. What was read, and what the evidence can and cannot say

- **Model state:** `auspac/model/consumption_joint.mod` (436 equations) and `consumption_joint_mce.mod`, with values from
  `auspac/aux/model_facts.py` (FRESH at `6dc64b33ee97`).
- **Estimation evidence:** the twelve `auspac/blocks/*_block_report.txt` and their estimators.
- **IRFs:** `auspac/probes/class_table_report.txt` (15 arms, three regimes) and `auspac/probes/lr_neutrality_report.txt`
  (18 arms). Both are stamped `752ad7b0a138` (record REL1), **one build behind the compiled model.** The difference is programme XD,
  which changed the export deflators only.
- **Scenario output:** `auspac/scenario/out/EXAMPLE_commodity_price/` (also REL1).
- **The record:** the register, `RULINGS_INDEX.tsv`, the 65 standing disclosures, the recent programme folders, the paper.

Six area reviews were run in parallel (demand hosts; supply, labour and wage–price; resource, farm, trade and FX; monetary, fiscal,
financial and beliefs; solvers and harness; the paper trail). In the tables below the **Checked** column says how far each finding
was confirmed: **V** means I re-read the cited equation, report line or output myself; **A** means it rests on the area review's
read alone. Evidence tags follow the project convention: `[stated]`, `[inferred]`, `[assumed-absent]`. **NEW** means no disclosure
or register entry was found by keyword search; **KNOWN** means it is disclosed or ruled and unresolved (the pointer is given).

## 3. Findings

### 3.1 Whether the published dynamics can be trusted (harness and numerics)

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| H1 | Critical | KNOWN (commit message) | The compiled model has no IRFs, no long-run probe and no forward-convergence result. XDL1 and XDL2 aborted in the pilot; XDL3 passed the pilot and the recalibration and stopped mid-HY at 16:19 with no report and no `.done`. HEAD mixes three vintages: the model at XD, the class table at REL1, the paper scoreboard at ISDL1. No register entry or disclosure covers XD. | `auspac/ledger/XDL1.done`, `XDL2.done`; `auspac/ledger/logs/XDL3.light.txt`; commit 85525568f | V |
| H2 | Major | NEW | The light battery's one wall can pass on a class table that did not finish. The scoreboard tests for the string `CLASS TABLE PROBE`, which the probe writes as the report's first line; the real completion token is the last line. Three of D1's four legs read reports the light battery never regenerates. | `auspac/aux/check_three_regime.py:460`; `auspac/probes/class_table_probe.m:97` `[stated]` | V |
| H3 | Critical | KNOWN (R418); size NEW | The forward-regime walls were last run at ISDL1 (7 November): the phase-0 and phase-2 probes (T against 2T), the MCE and HY monetary exhibits, the PF gates (W1–W3, W3E-R), BGP coherence and the calibrated-leg sensitivity. Since then the price law, every deflator, the export closure, the NFA, the mining slot and the RER leg have changed. | report mtimes under `auspac/probes/`, `auspac/parity/`, `auspac/gates/` `[stated]` | A |
| H4 | Major | NEW | The MCE no-shock path is bending at the horizon on which MCE long-run rows are scored: unemployment gap −0.110 pp at Q100 and −1.028 pp at Q200, real exchange-rate gap +0.18 % and −0.91 %. R0 and HY settle. The long-run probe derives its terminal condition at T = 200 and scores at Q200; the class table derives at 400 and quotes Q1–160. No wall reads a forward no-shock terminal gap. | `lr_neutrality_report.txt:2322,2325` (V); `auspac/probes/lr_probe.m:246,411` (A) | V / A |
| H5 | Major | partly KNOWN (R430) | Row RE landed with `D3: FAIL (KILL) -- 1 NEWLY LOST sign(s)` printed, because the light battery reads IRFs without walling them. The long-run probe shows 22 failing rows against a pin file that still records none. Seven of them are R0/HY business investment *overshooting* its scale (1.05–1.09), which is not the shortfall R430 accepted `[inferred: an unfinished transition at Q200, not composition]`. | `auspac/ledger/REL1.done` (V); `lr_neutrality_report.txt` FAIL rows (V); `auspac/aux/lr_pin.txt` (A) | V / A |
| H6 | Minor | NEW | Every pilot log prints `PARITY 2 (permanent ToT parking): WALL FAILURE` and nothing reads it. Mining investment has not parked at Q217, and its long-run elasticity to the commodity price is 0.78 against the imposed 0.995. | `auspac/ledger/logs/XDL3_pilot.log:20569`; `auspac/parity/tot_parking_report.txt:35-36` | V |
| H7 | Major | KNOWN for W3e (R404, R407) | There is no system-level stability check. Check ROOTS is per host in partial equilibrium (wages 1.000, government 0.950, dwellings 0.936). W3e's slowest consumption mode was 0.9973 at ISDL1, a 256-quarter half-life against a 200-quarter horizon, and has not been measured since. | `auspac/aux/host_roots_pin.txt` (V); W3E-R reading (A) | V / A |
| H8 | Minor | NEW | The terminal fixed-point loop in `pf_solve_auspac.m` can exhaust its passes and still be accepted, because no caller reads the flag it sets. | `auspac/model/pf_solve_auspac.m` `[stated code, inferred effect]` | A |
| H9 | Major | NEW | The battery cannot see the shocks that matter most for the Australian design. No class or long-run arm shocks the observed commodity price (`res_AU_PCOM`), farm supply, mining supply, or XD's two new world prices; no arm changes a trend growth rate; the class table has no nominal GDP, GDP deflator, real wage or labour share leg (the GDP-deflator leg prints `NULL LEG` although `AU_PGDP` now exists). Finding A1 below went unseen for this reason. | `class_table_report.txt` arm and leg list | V |
| H10 | Minor | KNOWN (§1.-768); staleness NEW | The measured sizes of the m=1 MCE wedge are for a model a month old (consumption speed 0.20 then, 0.12 now; the price host since re-specified). | `auspac/probes/mce_wedge_report.txt` | A |
| H11 | Minor | NEW | Hygiene that hides real failures: `consumption_joint_pf.mod` is tracked and stale; a passing battery log carries about 1,150 "Failed to solve perfect foresight model" lines; the PF setup cache key omits solver code; the two-pass shock normalisation does not assert on a miss, and no ±shock or 2× shock linearity test exists. | area review | A |

Found sound here: the `apply_*.m` and `build_joint_mce.m` patches assert their anchors exactly once and cannot double-apply; every
PF and HY fallback is accepted only on a relative residual below 1e-10; `auspac_simul_bw.m` throws on a non-finite value. (A)

### 3.2 The Australian structure: commodities, mining, farm, trade

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| A1 | Critical | NEW | **Commodity price levels are inconsistent across the nominal layer.** The observed price `AU_PCOM_L` reverts to its trend at 0.1 a quarter. The mining VA deflator, the oil price and the fuel price instead accumulate `100*AU_DPCOM + 100*ΔAU_PCOM_BAR` with no level anchor, so a transitory shock leaves them permanently higher, and by more than the price ever rose. On +10 % held eight quarters (R0), nominal GDP is +2.41 % at Q10 and +2.83 % at Q40 and still rising; real GDP is +0.14 % and the commodity price is back. XD widens it: the three typed export deflators read the level and do revert, so mining nominal VA stays up with no matching export receipts, and the difference lands in residual market VA, then market GOS, then household property income and the consumption target `[inferred; XD is unmeasured]`. | `consumption_joint.mod:2381` against `:2819`, `:2447`, `:2450`, `:2726-2729`; `auspac/scenario/out/EXAMPLE_commodity_price/deviations.csv` | V |
| A2 | Major | KNOWN (disclosures 4, 49, 65) | **A commodity boom is contractionary and consumption-neutral in R0.** Permanent +10 %: GDP −0.15 % at Q3, unemployment +0.055 pp, consumption peak +0.075 % in R0 and HY against +0.31 % in MCE; at Q200 +0.01 % against +0.20 %. The R0 consumption cell was +0.49 % (inside the band) on 2 November, +0.14 % after row CT on 3 November, +0.17 % until row RE halved it. On the eight-quarter boom consumption stays within ±0.02 % for the whole boom and GDP is −0.10 % at Q10. Cause `[inferred]`: the equilibrium rate appreciates on the news while cash flows follow the observed price slowly; the trading-gain term is off (`au_c_tg` is 0 since row CT) and the measured-income object passes little through (A6); the R0 income expectation gives a permanent income change weight 0.57 (E3). | `class_table_report.txt` eps_tot_perm block; git history of that file; scenario output | V |
| A3 | Major | symptom KNOWN (DB4.3); cause NEW | **Mining investment is a flow target, not a stock adjustment.** The target is a constant plus 0.995 × the A$ price plus effective labour; capital follows passively. A permanent price rise gives a permanently higher investment level and no boom and bust. Every coefficient is ported: the native speed is 0.0035 against the carried 0.1269 (t against the anchor −71.6). There is no user-cost term. The record already notes that the 2003–13 surge is under-predicted by 62 %. | `consumption_joint.mod:2366-2372`; `auspac/blocks/mining_block_report.txt:20-25` | V |
| A4 | Major | partly NEW | **Non-resource exports have no Australian estimate and count the exchange rate twice.** The growth equation carries the *level* of the exchange-rate gap as well as the target's 0.81 on the real rate, so the effective elasticity is about 1.36 on the gap and 0.81 on the equilibrium rate. The speed 0.3749 is ported (the last native fit was 0.0476), the target does not cointegrate, and the divisor uses a resource share of 0.516 where the launch non-resource share implies about 0.59. This is why a 10 % appreciation takes total exports down 3.2 % in four quarters. | `consumption_joint.mod:2876,2879`; `auspac/blocks/exports_block_report.txt:11` | V (equations) / A (shares, ADF) |
| A5 | Major | KNOWN (disclosure 52, §1.-1150); XD angle NEW | **The farm account is not closed.** Farm VA is priced at the market VA price times a held wedge, while XD now prices farm exports off world farm prices, so farm price income lands in market GOS. Farm investment is exogenous, farm capital feeds only the aggregate, and farm trend output follows economy-wide effective labour. DF's reason for not building a farm deflator ("no rural price") no longer holds. | `consumption_joint.mod:3371,3398` | V (equations) |
| A6 | Major | KNOWN (disclosures 13, 63) | **The external accounts are gap objects detached from the nominal layer.** The trade-balance gap uses fixed weights; the foreign income outflow is a fixed 0.7 × 0.118 share with a unit price elasticity, while the sector layer has mining VA at about 9 % of GDP with a price elasticity of 1.38. The government's take (company tax 0.121 plus royalty 0.099 of the gain) is not netted before the foreign share, so the shares of a mining profit gain sum to about foreigners 0.66–0.70, government 0.22, households 0.125. `AU_TBN_GDP`, `AU_GNI_GAP`, `AU_CA_GAP` and `AU_P_X_L` are read by nothing. | `consumption_joint.mod:2549,2552,2561,3038` | V (equations) / A (shares) |
| A7 | Minor for dynamics, Major for levels | NEW | **Launch-value holds freeze outliers**, the defect class XD0 removed for one series: the resource export ratio `AU_XR_M` is held at its twelve-quarter minimum, the world farm price after a 15.7 % three-quarter rise, the bulk wedge after a 26-point fall. | `auspac/data/dbase_updated.mat` | A |
| A8 | Minor | NEW `[inferred]` | **XD converts world prices with the CPI, the exchange-rate law with the market VA price.** `AU_P_BULK_XD_L` adds `100*log(AU_PQ)` (the CPI level) to the real rate, while `AU_E_L` defines the nominal rate from the same real rate and `AU_PQ_NM_CYC`. On history the choice is exact (the RBA real index is CPI-deflated); in simulation the two differ by the CPI-to-VA-price deviation, roughly a tenth of the move on an exchange-rate shock. | `consumption_joint.mod:2726,2792`; `research/blocks/trade_fx/export_deflators_2026-11-10/DESIGN.md:53-59` | V |
| A9 | Minor | KNOWN (disclosure 61) | Non-energy import prices: the estimated impact 0.647 exceeds the ported long-run pass-through 0.56 and the correction speed is 0.018, so the response overshoots and then takes about 38 quarters to halve. | `auspac/blocks/prices_block_report.txt` | A |
| A10 | Note | KNOWN (disclosure 12, R429 provisional) | World demand +1 % ends with R0 GDP −0.036 % and business investment −0.10 %, because the FEER appreciates the equilibrium rate 0.59 %. The FEER loading is unidentified (its driver is zero on history) and R429 has not been confirmed. A long-run GDP effect near zero is defensible for a supply-determined economy; the size of the appreciation is the open part. | `class_table_report.txt:301` | V |

Found sound here (A): typed nominal exports add up exactly at launch and reproduce the aggregate deflator; the A$ conversions carry
the right sign and unit bridges; the typed laws are homogeneous and none has a slow or unstable root (the non-resource law's weak
speed, t 1.65, gives roots 0.915 and 0.07); the typed laws are present in the MCE and HY files.

### 3.3 Consistency between the expectation regimes

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| E1 | Major | KNOWN (disclosures 8, 20); quantification NEW | **In R0 the long rate and the exchange rate cannot see the rule's own response.** The two financial present values read the insulated belief states, which move only when a rate or exchange-rate *shock* is partnered. On a government-spending shock the policy rate rises 0.33 pp and the R0 10-year yield moves 0.001 pp; the real exchange rate depreciates 0.06 % in R0 and appreciates 0.48 % in MCE and 0.37 % in HY; exports fall 0.05 % against 0.26 % and 0.20 %. The exchange rate changes sign between R0 and the forward regimes on the consumption, government and cost-push arms. | `consumption_joint.mod:2330,2579,2582`; `class_table_report.txt` eps_g, eps_c, eps_pQ_nm | V |
| E2 | Major | symptom KNOWN (disclosure 34); mechanism NEW | **R0 and HY business investment respond to the policy rate through a belief law the live model does not have.** The belief user-cost law loads the cash rate directly at 0.60; the live user cost reads only the 10-year yield at a calibrated 0.068 (OLS −0.024, t −1.16). Per +100 bp: −0.83 % in R0 and HY, −0.29 % in MCE (outside the band). On a term-premium shock the order reverses: −0.19 % against −0.54 %. | `auspac/blocks/business_inv.mod:248`; `consumption_joint.mod:2501`; `auspac/blocks/financial_block_report.txt:256-263` | V |
| E3 | Major | KNOWN (disclosures 4, 49; R321, R404) | **Long-run consumption depends on the regime.** R0 and HY project income with a fixed weight 0.5696 on the current income ratio; MCE's forward recursion gives a permanent change weight 1. Supply arms end at 0.93–0.94 in R0 against 0.88–0.89 in MCE; the commodity arm at +0.01 against +0.20. W3e stays open on this target. | `consumption_joint.mod:2306`; `consumption_joint_mce.mod:2301` | V |
| E4 | Major (size unmeasured) | NEW | **The dwelling host still has the PAC double count that row DB1.4 removed elsewhere.** Its cyclical target component is `kind ll`, and since row SP.L2 the error correction also closes on that component, so expectation and error correction pull with the same sign. | `auspac/blocks/dwelling.mod:312` | V |
| E5 | Major for growth scenarios | R0 half NEW; MCE half KNOWN (§1.-768); remedy parked (MC5) | **R0 growth neutrality holds only at each host's own sample drift** (consumption 0.681, dwellings 0.738, business investment 0.771 %/q against a model rate of 0.5537), and business investment's second lag sits outside the PAC polynomial, so its steady-growth coefficients sum to 1.11. No arm shifts a growth rate, so this is untested. | area review of the minted constants | A |
| E6 | Minor | not found among the disclosures | The employment expectation forecasts the companion's target law while the error correction closes on the patched live target. Business investment was fixed for this; employment was not. | `auspac/simulation/estimation/employment/model.inc:26`; `consumption_joint.mod:2648` | A |
| E7 | Minor | NEW (inherited) | The consumption expectation weights the income ratio at 1 and the live target at 0.57, so the income expectation offsets 38 % of the error-correction pull where about 22 % would be consistent. | `auspac/blocks/consumption.mod:595,669` | A |
| E8 | Note | KNOWN | HY carries two expected rate paths: markets price the live rule, the hosts' expectation vectors embed the belief rule. Coherent enough, and disclosed. | area review | A |

### 3.4 Labour, wages and prices

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| L1 | Major | KNOWN (disclosures 15, 16, 45, 60) | **The hiring target reads a markup move as a real-wage move.** Since row WP3, `AU_RW_L` is the price target minus the price, which is minus the markup gap, and the hours target loads it at −0.138 a quarter (about −0.54 in the long run). A 1 pp cost push lowers GDP 0.13 % (R0) and lowers unemployment 0.26 pp. This is also the source of the second lobe in unemployment paths. | `consumption_joint.mod:2648,2867`; `class_table_report.txt` eps_pQ_nm | V |
| L2 | Major | KNOWN (disclosure 46, "not yet tested") | **Market hours read the aggregate output gap**, which includes non-market, mining and farm output whose 35 % of heads are set separately, so public hiring is counted twice. Government spending: unemployment −0.48 pp (R0) and −0.73 pp (MCE) against a band of −0.44..−0.19. Disclosure 1 still says "inside". | `consumption_joint.mod:2648,3485-3491` | V |
| L3 | Major | NEW (disclosure 15 covers the fiscal side only) | **35 % of employment jumps with labour supply in the same quarter.** Non-market, mining and farm heads are a share of trend heads times a small output term. Population +1 %: the unemployment gap is +0.73 pp at Q1, not about +0.96. NAIRU −1 pp: actual unemployment falls 0.23 pp at once with no demand change. | `consumption_joint.mod:3320,3485-3491`; `class_table_report.txt:209,284` | V |
| L4 | Major | KNOWN (disclosures 30, 35; R201, R214) | **The hours host's speed 0.5034 is carried against a significant estimate** (native 0.167, t against the anchor −3.00). With the lag 0.40 the host has complex roots of modulus 0.64 and period about 8 quarters. In MCE the forward term makes labour jump: on a consumption shock unemployment is −0.35 pp at Q1 against −0.09 in R0; on government spending −0.61 against −0.32. | `auspac/blocks/employment_block_report.txt:46-53`; `auspac/aux/host_roots_pin.txt`; class table LEAD rows | V |
| L5 | Major | KNOWN (R367 item S4) | **The wage Phillips slope is not estimated in the form the model simulates.** The joint model's slack term is `0.02 × AU_U_GAP(-1)/100`, written by `apply_wage_slack.m`, giving about 0.058 %/q per pp; the block estimated its coefficient on a 13-term belief literal that implies about 0.18. The lag and indexation coefficients are calibrated. The wage equation has no error correction on the real wage (imposed by R423 against an estimate of 0.125, t −3.4), so its own root is 1.000. | `consumption_joint.mod:2864,2873`; `auspac/model/apply_wage_slack.m:29` | V (equations) / A (block side) |
| L6 | Major (consequence of rulings R398, R401) | `[inferred]` | **The nominal anchor is hard-wired and the trend-inflation belief is nearly inert.** Wages put 0.72 on the target constant and the demand deflators 0.26–0.81; `AU_PIBAR` is read by rent, food, energy and the expectation vectors only. A +1 pp belief shock raises year-ended CPI by 0.09 pp. If inflation returns to target with the rule's inflation response switched off, the sacrifice ratio is not policy-determined and de-anchoring scenarios are muted. Untested. | `consumption_joint.mod:2864`; `class_table_report.txt:176` | V (equation, IRF) |
| L7 | Minor | NEW | The real-wage target uses efficiency plus trend hours and excludes capital deepening, so on the commodity arm capital rises 0.91 % and potential 0.32 % while the target real wage does not move and the labour share falls. | `consumption_joint.mod:3158,3161`; `lr_neutrality_report.txt:2173-2197` | A |
| L8 | Minor | NEW | The wage bill is the wage times heads; hours per worker move with the gap at no pay. | `consumption_joint.mod:3350,3248` | V |
| L9 | Minor | partly KNOWN (disclosure 61) | The DF deflator laws: the anchor regressor is a constant over the sample, so homogeneity is untestable and significant constants move to residuals; the sample has no 2020–21 dummies while the host lags exclude those quarters. | `auspac/blocks/prices.m:2341,2347` | A |

Found sound here: wage nominal weights sum to one; the permanent inflation-target arm passes in all regimes; no live unit seam was
found; R0 Okun ratios are 0.28–0.39, which matches the Australian slope the record measured (§1.-1112).

### 3.5 Household and investment demand

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| D1 | Minor–Major | NEW | The consumption target's real rate is deflated by same-quarter headline CPI, so a fuel spike *raises* the target. Row DW1 cured this for dwellings only. | `consumption_joint.mod:2294` | V |
| D2 | Minor | calibration KNOWN (R380); consequence NEW | Consumption carries the *level* of the output gap (0.08) in a growth equation, the class the business-investment block retired. With the permanent gap traces of disclosure 7, consumption sits off its target indefinitely. | `consumption_joint.mod:2282` | V |
| D3 | Minor | NEW | The house-price block is entirely ported (persistence 0.51, real-rate loading −0.83, correction 0.18, and the dwelling host's momentum leg 0.55, which carries most of the dwelling response to the rate). Its complex roots (modulus 0.72, period 16 quarters) are not in the roots pin. | `auspac/blocks/dwelling_block_report.txt` | A |
| D4 | Minor | KNOWN (§1.-1118) | On history the income ratio the consumption target reads is a proxy with a standard deviation of 0.47 % against actual income's 6.9 %; an exogenous reference absorbs the difference. In tension with ruling R272 (history is actual data). | `auspac/model/apply_income_ratio_gap.m` | A |
| D5 | Note | KNOWN (disclosure 23) | Government spending crowds consumption in (+0.35 % against a band of −0.75..−0.24). No regime is Ricardian. | `class_table_report.txt` eps_g | V |

### 3.6 Monetary policy, fiscal policy and closure

| id | sev | status | finding | evidence | Checked |
|---|---|---|---|---|---|
| P1 | Major | KNOWN (disclosure 33, R384) | No shipped rule coefficient is an Australian estimate. Smoothing is calibrated at 0.92 against an estimate of 0.960 (standard error 0.0176, so 2.3 standard errors away); the long-run inflation response is 1.019 (standard error 0.51), so the Taylor principle holds by a margin the data cannot distinguish from failure. The symptom the override treats, a decade-long consumption trough, arises in the consumption target. | `auspac/blocks/policy_block_report.txt:40-56` | V |
| P2 | Major | KNOWN (disclosure 7; R321 closed) | Nothing closes a permanent demand shock: the rule is proportional, the unemployment gap reports about a third of a sustained output gap, and sustained government spending leaves +0.78 pp of output gap at Q99. | disclosure 7 | A |
| P3 | Major | NEW (register leaves it unverified) `[inferred]` | Automatic stabilisers are stacked (budget semi-elasticity about 0.6 on impact, 1.3 sustained) and only 0.4 of the fiscal instrument reaches household income; the rest is booked to no sector. Debt stabilises partly for free. | `consumption_joint.mod:3002,3032` | A |
| P4 | Major | KNOWN (R326, R367); consequence NEW | Credit and fiscal-risk plumbing is built and disconnected: the leverage and spread gaps have no reader, and the business user cost reads only the 10-year yield. With E1, systematic policy cannot reach the business user cost in R0. | `consumption_joint.mod:2501,2567` | V (2501) / A |
| P5 | Minor | NEW | Government consumption's speed 0.05 is a port against the data (native −0.0013, t against the anchor −3.81) and sits under "estimated" in the block report. It sets the half-life of the government shock and so the multiplier profile. | `auspac/blocks/fiscal_block_report.txt:13-15` | V |

### 3.7 Estimation discipline

The project's rule is "never impose a stylised fact against a significant estimate". By the record's own words thirteen live
values are imposed or carried against one: the VA price as a markup over trend unit labour cost and its speed (R423, R425), the
price demand leg and RER leg, the rule's smoothing (R384), the dwelling-price wage loading (R420), the consumption real-rate anchor
(R155), the hours lag and speed (R379, R201), the exchange rate's persistence and inflation leg (R273), wealth as a level term
(R233), the rent loading (R392), the farm export elasticity (R414) and the capital-gap pull. To these this review adds the mining
investment speed (A3), the business-investment lag (native −0.18, t against the anchor −5.98, kept by R240) and the government
speed (P5). Each is a ruling and none is reopened here; the plan asks only that the ones whose *structure* changes below be
re-estimated in the new form before the old value is carried across.

### 3.8 Documentation and staleness

| id | finding | Checked |
|---|---|---|
| K1 | CLAUDE.md says the paper's §4–§10 still describe the archived reference. They were re-targeted to the dd model on 9 October (row DB6.2, §1.-777). The real gap is one month of landed rows: the paper has the price speed at 0.2577 (compiled 0.05), wage corrections of 0.03 and 0.055 (both 0), a PPP correction that no longer exists, two-way exports (now three typed), and the monetary GDP response in five different vintages. | A |
| K2 | Disclosures that contradict the model or each other: 17 (price-level targeting; "the ULC-markup alternative fails") beside 60; 4 (income counts the trading gain) beside 49; 1 (hours lag 0.80; fiscal unemployment "inside") beside 35 and the class table; 38 (wealth loading 0.1193, compiled 0.1). `KNOWN_LIMITATIONS.md` is stamped with the XD model but its numbers are REL1's. | V (17, 4, 1) / A |
| K3 | Block reports print calibrated values under "estimated" headings (financial user cost, policy "what SHIPS", government speed), and `wages_block_report.txt` still describes the pre-WP3 anchor. | A |
| K4 | Zero-multiplied terms left in the equations: twelve belief legs in `AU_PV_YH` at exactly 0.000, the two trading-gain terms (`au_c_tg` 0), `au_ecm_pac_w`, `au_w_rw_gap`, `au_pq_ulc_sr`, `au_beta1_tp`, `au_binv_kacc`, `au_kappa_ihq` and others. `[assumed-absent]` no zero-loaded ratchet (the archived model's Check J) was found for the dd model. | V (PV_YH, c_tg, ecm_pac_w) / A |
| K5 | CLAUDE.md lists `lambda_rw_lvl=0.055` as a closed item; its dd equivalent is 0 since row WP3. | A |

## 4. The plan

Order of work: first make the model measurable (phase 0), then the commodity and resource block the model exists for (phase 1), then
the regime inconsistencies that confound every other reading (phase 2), then labour (phase 3), which is cheap and independent and
can run alongside phase 2, then demand, policy and documentation.

Every row follows the standing protocol: Tier D first (`DEV_SET` or `DEV_PATCH` with `zsh auspac/run_dev.sh <label>`, adding
`DEV_MCE=1` wherever the row touches an expectation), then the screen for batches of two or three rows, then one battery per batch,
then the Tier D null control. A row that needs a coefficient re-estimated goes through the block and the pilot, not through an edit
of the generated joint model.

### Phase 0 — make the model measurable (no change to model equations)

| row | what | pass criterion |
|---|---|---|
| 0.1 | Fix the scoreboard's completion test to match the class table's last-line token and count arms solved per regime; make the light battery's D1 print its three unregenerated legs as NOT RUN (H2). | Fed a class table truncated after the HY no-shock line, the scoreboard reports NOT MEASURED. |
| 0.2 | Decide XD: either finish a light battery on HEAD or revert the generated artefacts to REL1. Recommended: finish it, after row 0.1, and write the register entry and disclosure. Read the result with A1 in mind: XD is expected to show a nominal mismatch on commodity arms that is A1's, not XD's own. | A `.done` with CONVERGES in three regimes and a class table stamped `6dc64b33ee97`. |
| 0.3 | Add the missing instruments (H9). Arms: transitory commodity price (`res_AU_PCOM`), farm supply, mining supply, `AU_PBULK_W`, `AU_P_FARM_USD_L`, and a trend-growth ramp. Legs: nominal GDP, GDP deflator (`AU_PGDP`), real product wage, labour share, mining investment, household real income. Add them to the Tier D panel too. | The transitory commodity arm reproduces the scenario's nominal GDP path (+2.4 % at Q10). |
| 0.4 | Long-run probe: derive the terminal condition at 2T as the class table does; add a wall on the MCE and HY no-shock terminal unemployment and exchange-rate gaps; return and wall the terminal fixed-point flag (H4, H8). | MCE no-shock unemployment gap at Q200 inside the wall, or the drift is shown to survive at 2T and becomes row 2.7's diagnosis. |
| 0.5 | Adjudicate the unread `PARITY 2` wall failure: pin it, fix it with row 1.5, or retire it (H6). Refresh `lr_pin.txt` so the 22 rows are either pinned open under a ruling or failing; separate the seven investment-overshoot rows from R430's class and re-run those arms at T = 300 (H5). | No wall prints a failure that nothing reads. |
| 0.6 | One full landing battery (`zsh auspac/run_step_fast.sh <TAG>`) on the result: the PF gates, T against 2T on one permanent arm as well as the monetary one, W3e, the MCE and HY exhibits, and a re-run of the m=1 wedge report and the calibrated-leg sensitivity (H3, H10). | The scoreboard, with every forward wall measured on the current equations. This is the baseline every later phase is compared with. |
| 0.7 | Print the eigenvalues of the R0 one-step Jacobian at the terminal baseline as a table with each landing (H7). | A table; any modulus above 0.995 is named and owned. |

Ruling needed: whether a D3 sign kill under the light battery stops a landing (H5). Recommended: yes for a newly lost sign, as the
landing battery does; the light tier stays light in what it runs, not in what it ignores.

### Phase 1 — commodity and resource coherence

| row | what | test and pass criterion |
|---|---|---|
| 1.1 | **Commodity price levels (A1).** Make the mining VA deflator, the oil price and the fuel price follow the observed price level: either read `100*diff(AU_PCOM_L)` in place of the innovation plus trend change, or add an error correction of `AU_P_QM_L` on its multiple of the A$ price level. The second keeps the estimated short-run slope. Also carry the missing lagged trend term in the deflator's second leg. | Tier D, transitory commodity arm: `AU_P_QM_L`, the oil price and nominal GDP return to zero by Q40. Permanent arm: mining nominal VA and resource export receipts rise by the same A$ amount within 5 %. History replication unchanged (pilot WALL 1). |
| 1.2 | **One home price for A$ conversions (A8).** Decide whether the real rate is CPI-based or VA-price-based in simulation and use the same index in `AU_E_L` and the XD conversions. | Tier D, exchange-rate arm: the nominal A$ bulk price equals the US$ price times the nominal rate to 1e-9. |
| 1.3 | **External accounts from the nominal layer (A6).** Trade balance from `AU_EN_X − AU_EN_M`; foreign income outflow as the foreign share of mining GOS net of company tax and royalties. Keep NF's property that a permanent A$ commodity move leaves NFA stationary. | Sector probe identities (Check IOA, SEC) pass; on the permanent commodity arm the shares of the mining profit gain to foreigners, government and residents sum to one; NFA long-run row unchanged from NFL1 within tolerance. |
| 1.4 | **The household income channel (A2).** Re-read the commodity arms after 1.1 and 1.3, then decompose R0 consumption by income source (wages, transfers, property income, the appreciation's import-price gain). If the response is still below the band floor, route the resident trading gain through `AU_YH_DIS_REP` explicitly. Coordinate with row 2.3. | Permanent +10 %: R0 consumption above the band floor 0.24 % and below the plausibility ceiling 0.72 %; GDP not negative beyond Q2; unemployment not rising. If these are not met, the reason is decomposed and disclosed, not tuned. |
| 1.5 | **Mining investment as a stock adjustment (A3).** Target the mining capital stock (from the A$ price and a user cost), so investment overshoots while capital is built and falls back, estimated on Australian data; or, as a smaller step, an accelerator on the change in the present target. This is a block-level build through the pilot. | The 2003–13 replication of DB4.3 improves on the 62 % under-prediction; a permanent price rise gives a hump in investment and a permanent rise in capital; `PARITY 2` T2 and T3 pass or are restated. |
| 1.6 | **Close the farm account (A5).** Price farm VA off the farm export deflator and the domestic price in sourced shares, so farm price income stays in farm GOS; give farm trend output its own trend. | Farm supply arm: residual market output no longer absorbs an unshipped harvest; a world farm-price shock moves farm GOS, not market GOS. |
| 1.7 | **Non-resource exports (A4).** Re-estimate on the seasonally clean XD0 history with competitiveness as the typed export price against the competitor price; drop or difference the level exchange-rate term; use the launch share in the divisor. | Tier D, 10 % appreciation: one exchange-rate elasticity, the same on the gap and on the equilibrium rate; the target cointegrates or the failure is disclosed. |
| 1.8 | **Launch holds (A7).** Hold four-to-eight-quarter means, or decay to them, for `AU_XR_M`, the world farm price, the bulk wedge and the farm and mining adjustment terms. | No-shock path: resource exports no longer sit 3–4 % above their recent ratio. |

Rulings needed: confirm or revise R429 (the FEER loading, A10) once 1.1–1.4 are in, since the commodity and world-demand long-run
responses both rest on it; the design choice in 1.5 (stock target or accelerator).

### Phase 2 — one set of dynamics across the three regimes

| row | what | test and pass criterion | touches a closed item? |
|---|---|---|---|
| 2.1 | **Let R0's financial present values see the live policy rate (E1).** Read live `AU_I_GAP(-1)` in `AU_PV_I` and `AU_PV_I_UIP`, as the PAC hosts' expectation terms already do. | Tier D: the 10-year response to a rate shock at Q2 stays within ±0.02 of 0.206; the real exchange rate appreciates on the government, consumption and cost-push arms. | Yes: the insulated belief VAR. Needs a ruling. The change is to which state two present values read, not to the VAR's laws. |
| 2.2 | **Make the belief user-cost law the reduced form of the live law (E2)** and re-mint, so R0's investment response to the rate is what the live user cost delivers. Decide the live law first (row 4.4). | R0 and MCE business investment per +100 bp within a factor of 1.5 of each other, and the same ordering on the rate and term-premium arms. | No (inside the insulated design). |
| 2.3 | **Income expectation with a permanent and a transitory part (E3)**: weight 1 on a slow-moving permanent component, 0.57 on the rest. | R0 long-run consumption on the commodity and supply arms within 0.05 of MCE's; W3e reading re-taken. | No. |
| 2.4 | **Dwelling double count (E4).** Compute row DB1.1's statistic for the dwelling host; if positive, switch the component to `dl`, re-mint, and re-estimate speed and lag in the new form. | The statistic's sign; then the monetary dwelling response in R0 against MCE. | No (extends R195). |
| 2.5 | **Employment expectation on the live target (E6); consumption income weight (E7).** | Tier D with `DEV_MCE=1`: R0 moves toward MCE on the demand arms. | No. |
| 2.6 | **Growth neutrality at the model's growth rate (E5).** Run the trend-growth arm of row 0.3 first; if the pass-through is as far from one as computed (0.14, 0.38, 0.53 in R0), take up the parked MC5 scope. | Pass-through of a trend-growth change into each host's steady growth within 0.1 of one. | Parked item MC5. |
| 2.7 | **The MCE no-shock drift (H4)**, if it survives row 0.4: decompose which host's terminal condition carries it. | A named cause. | No. |

### Phase 3 — labour, wages and prices (independent of phase 2; rows 3.1–3.3 first)

| row | what | test and pass criterion |
|---|---|---|
| 3.1 | **Hours target on the market-sector gap (L2)**, the object `apply_live_n_target.m` already names. | Tier D with `DEV_MCE=1`, government arm: unemployment inside −0.44..−0.19 or the remaining excess is public hiring alone. |
| 3.2 | **The real-wage leg reads wage-side deviations only (L1)**: the wage over trend productivity against the price firms set, not the realised markup gap. | Cost-push arm: unemployment rises when GDP falls. Exchange-rate arm: the second lobe's ratio to the first falls from about 0.65. |
| 3.3 | **Sector heads adjust gradually to labour supply (L3)**: non-market, mining and farm heads on a smoothed trend-heads term, or on own output. | Population arm: unemployment gap near +0.96 pp at Q1. NAIRU arm: no first-quarter fall in actual unemployment. Long-run rows unchanged. |
| 3.4 | **Hours speeds, re-tested after 3.1–3.3 (L4).** R378's finding that a slow speed integrates the level legs was made with those legs in; with them corrected, test an intermediate set near the native estimate with `DEV_MCE=1`. | MCE first-quarter Okun ratio on a demand shock below 0.25; no wall failure; the monetary unemployment peak in or nearer the class band. |
| 3.5 | **Estimate the wage Phillips slope in the simulated form (L5)**: OLS on `AU_U_GAP(-1)/100` jointly with the lag and indexation under homogeneity, excluding 2020–21. Adopt under the existing set rule. | A t-statistic in the form that ships; then Tier D on the government and monetary arms. |
| 3.6 | **Test what anchors inflation (L6)**: Tier D with the rule's inflation response set to zero on a consumption shock. | If CPI still returns to target, either disclose "anchored by construction" or move part of the 0.72 anchor weight onto `AU_PIBAR`. |
| 3.7 | **Real-wage target on trend productivity including capital deepening (L7); wage bill and unit labour cost per hour (L8).** | Long-run productivity arms unchanged; labour share on the commodity arm does not fall. |

Rulings needed: 3.2 changes ruling N1.14b's leg; 3.4 touches R201 and R377/R378; 3.6 touches R398 and R401. Each should go to the
principal with its Tier D result attached, per the standing rule that a question touching a closed ruling carries its test.

### Phase 4 — demand hosts and the cost of capital

| row | what | test |
|---|---|---|
| 4.1 | Consumption's real rate on expected inflation in gap form, as DW1 did for dwellings (D1). | Fuel and cost-push arms: the target no longer rises on a price spike. |
| 4.2 | The output-gap term in consumption as a change, or moved into the target (D2). | Sustained-government arm: consumption returns to its target. |
| 4.3 | Estimate the house-price block on Australian data; add its roots to Check ROOTS (D3). | A block report with native estimates and anchor tests. |
| 4.4 | Build the business cost of capital from the cash rate, the 10-year yield and the spreads already in the model (P4), then do row 2.2. | Rate and term-premium arms: business investment responds to both, in R0 and MCE alike. |

### Phase 5 — policy rule and fiscal closure

| row | what | test | touches a closed item? |
|---|---|---|---|
| 5.1 | Re-estimate the rule without the 2020Q2–2022Q1 floor quarters, with a second lag or AR(1) errors (P1). Ship the estimate if its interval contains 0.92; otherwise restore the estimate and treat the consumption trough at its source (rows 2.3, 4.1, 4.2). | Offline OLS in `policy.m`'s frame, then `DEV_SET`. | R384. |
| 5.2 | Close permanent demand shocks (P2). Candidate that fits the class: a small loading of the neutral-rate state `AU_IBAR` on the lagged output gap (integral control). Alternatives: an output-gap leg in the rule, or a fiscal rule on the spending share. | Tier D, sustained-government arm: output gap at Q99 below 0.2 pp. | Yes: R321. Needs a ruling. |
| 5.3 | Source the automatic stabilisers to a total and book the 60 % of the fiscal instrument that reaches no sector (P3). | Sustained-government arm: the change in government net worth equals cumulated flows by sector. | Touches the "windfalls not recycled" ruling. |
| 5.4 | Retag the government speed as calibrated and disclose it (P5). | Text only. | No. |

### Phase 6 — documentation and hygiene (after each phase's battery, not at the end)

- Correct CLAUDE.md on the paper's state and the closed-items list (K1, K5).
- Annotate or retire disclosures 17, 4, 1 and 38 (K2); regenerate `KNOWN_LIMITATIONS.md` only from a measured record.
- Regenerate block-report text from live values so nothing calibrated prints under "estimated" (K3).
- Build a zero-loaded ratchet for the dd model, then remove the terms it lists (K4).
- Bring the paper's §5, §7, §8 and §9 up to the landed model once phases 1–3 settle, in one pass.
- Untrack or regenerate `consumption_joint_pf.mod`; make "Failed to solve" lines in a passing log distinguishable from real failures (H11).

## 5. Decisions this plan needs from the principal

1. XD: finish the battery on HEAD or revert (row 0.2).
2. Whether a newly lost sign stops a light-battery landing (phase 0).
3. Row 2.1: let two R0 present values read the live policy rate, which touches the insulated belief VAR.
4. Row 5.2: integral closure of permanent demand shocks, which touches R321.
5. R429: confirm or revise the FEER loading after phase 1.
6. Rows 3.2, 3.4, 3.6 and 5.1 each revisit a ruling (N1.14b; R201 and R377/R378; R398 and R401; R384). Each comes with a Tier D result.
7. Row 1.5: mining investment as a capital-stock target or as an accelerator.

## 6. What this plan does not reopen

The insulated belief VAR's own laws and the hand-rolled m=1 MCE recursion; `theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`,
`beta_s_tot`, `b_fill_n=0`, `a_to_stamp`, the imposed +1 PV restriction, `alpha_c_r=0`; ported speeds as class values where the
structure is unchanged (R201); no rule-of-thumb consumers (R236); the term-premium exchange-rate leg (R363); the house-price
rent/user-cost anchor (R396); the import elasticity at one; the ECB-MC investment and export forms that failed their bars
(programme MC). Comparator bands are used here as warnings: no row above is justified by a band alone.

## 7. Not verified

- No simulation was run. Every "test and pass criterion" above is a prediction.
- Nothing is known about the XD model's dynamics; A1's XD consequence and A8 are arithmetic from the equations.
- Findings marked A rest on one reviewer's read of the cited lines.
- Peer magnitudes (RBA pass-through, OECD budget semi-elasticity, FR-BDF and ECB-BASE responses) are recalled or taken from the
  record's comparator files, not re-derived.
- Why the MCE no-shock path drifts (H4) and why R0 consumption on the commodity arm is near zero (A2) are not decomposed.
- The register was read for §1.-1100 onward and by keyword before that; an older ruling on a NEW item may exist.

## 8. Progress log

**2026-11-10 evening (ruling R434: "finish the battery, then start working on your plan, if needed reopen old rulings"; register §1.-1166, §1.-1167).**

- **Row 0.1 done.** The scoreboard's completion token is matched at a line start; self-test 27 of 27.
- **Row 0.2 done.** XD measured on the light record XDL4 (joint `6dc64b33ee97`): converges in R0, MCE and HY. As predicted under A1, XD
  turned R0 and HY consumption on the commodity-trend arm negative (+0.075 to −0.13 %).
- **Row 1.1 landed** on the light record A1L2 (joint `e70efa204f86`), `tools/apply_row_1_1.py`. A one-quarter +10 % commodity impulse
  now returns (nominal mining VA at Q200 −0.1 % against +21 %; consumption 0.00 against −0.41 %). Examples and sector probe pass.
  Read, not walled: the commodity-TREND arm's CPI cell lost the class sign (−0.07 pp); a realised permanent rise gives +0.56 pp
  annualised at Q1. Redefining the class arm as a realised rise needs the history convention settled first (on history the trend
  equals the level *and* the innovation equals the level's change), which is a row of its own and is added to phase 1 as row 1.0.
- **Tier 0, realised permanent +10 % (R0, after row 1.1):** GDP −0.28 % at Q8, exports −0.93 %, unemployment +0.11 pp, consumption
  −0.07 %, business investment +1.5 %, `AU_RW_L` +0.38 %. The boom is still contractionary; L1 and A4 are the visible causes.
- **Tier D, row 2.1** (`tools/patch_row_2_1.py`; R0 + MCE, no long-run arms): 9 sign / 20 move of 403 cells. The R0 real exchange
  rate now appreciates on the consumption, government and cost-push arms (+0.06 to −0.22, +0.06 to −0.28, +0.17 to −0.29) and R0
  cost-push GDP moves to MCE's (−0.14 to −0.20). Not landed: on the appreciation arm R0 business investment's scored peak flips from
  −1.04 % at Q3 to +1.05 % at Q16, which needs its path read before this goes further.
- **Tier D, real-wage leg off** (`au_n_rw` set to 0; a sizing run, not a design): 17 sign / 87 move. The cost-push unemployment sign
  is restored in both regimes (R0 −0.26 to +0.03 pp, MCE −0.30 to +0.06 pp). Long-run arms not run. Confirms L1's mechanism; the
  design (a relative-factor-price leg) is still to do.
- **Tier D, row 3.1** (`tools/patch_row_3_1.py`): did not run. `build_joint_mce.m:395` asserts the hours-target text it rewrites,
  so this row has to be made in `apply_live_n_target.m` and the MCE builder together, not as a patch of the generated joint.
- **Owed:** the full landing battery (row 0.6: forward walls, full long-run probe), then the frozen parity re-freeze (Check W); the
  ten phase-close scenario specs; rows 0.3–0.5, 0.7. Guard sweep 41 of 44 (W, SCN phase specs, MF S5 prose).

**2026-11-11 (the principal's delegation of 2026-11-10 night: push through the plan without stopping, then review again; register §1.-1168).**

- **Review batch landed on the full landing battery B2L1** (joint blob `dc34e9415228`; scoreboard `NO KILL`, D0 open with every
  failing long-run row pinned and owned). Rows in the batch: 1.0 (the commodity class arm is a realised permanent rise), 2.1 (R0's
  two financial present values read the live policy-rate gap), 1.4 (the public share of the trading gain reaches households), 1.7a
  (the non-resource export host's short-run exchange-rate term off), 3.2a (the hiring target's real-wage leg off), 4.4 (the business
  user cost reads a quarter of the cash rate), 0.4 (the long-run probe derives the MCE terminal at 2T). Row 0.6 (the full battery)
  is this record.
- **Rejected at Tier D, not landed:** row 3.1 (market gap in the hours target) and the native hours speed (L4).
- **Hand acts taken:** stale prose in `pf_termpe.m` corrected (it voided the HY exhibit through Check MF); long-run pin re-taken
  with owners (40 open of 1,119); recalibration (`run_unconditional.sh 200`), sector probe and the eight example scenarios re-run,
  all pass; the frozen parity record re-frozen under §1.-1168 after its drift was read
  (`evidence/check_W_drift_before_refreeze.txt`); generated documents and pins refreshed. Guard sweep 43 of 44; the one non-pass is
  the ten phase-close scenario specs (Check SCN S8), owed at the next phase close.
- **Not done:** rows 0.3, 0.5, 0.7, 1.3, 1.5, 1.6, 1.8, 2.2–2.6, 3.3, 3.5, 3.6, 4.1, 4.2, 5.1–5.3 and phase 6. The second review
  (`SECOND_REVIEW_2026-11-11.md`, this folder) scores each first-review finding against B2L1 and re-orders what remains.

### 2026-11-11 evening (register §1.-1169)

- **Landed on the full battery C1F1 (joint c205e51295eb), scoreboard NO KILL after three hand acts:** row XP (N1's fix), rows 3.1, 3.4 (hours speed 0.30, calibrated; reopens R201 / R377 / R378), 3.3, 1.5 (mining stock adjustment, flow speed held at 0.03) and 1.6 (farm VA price).
- **Rejected at Tier D:** the relative factor-price leg in the hours target; the mining host at its native speed (long-run rows still moving at Q200).
- **Not done:** row 1.7b; rows 5.1-5.3 (the principal's).

### 2026-11-12 (register §1.-1170 to §1.-1172)

- **Landed:** rows 1.7b, GM, GN (light record D1L1); row GA, the equilibrium real rate reads public absorption (full battery GA1F1); rows 2.2, 2.3, 2.5, regime consistency (light record RCL2).

### 2026-11-12 night to 2026-11-13 (register §1.-1173)

- **Landed on the light record NTL2:** row 4.3 (house-price law speeds estimated), row 4.1 (consumption's real rate on expected inflation), row BW (the bulk wedge in the mining VA price and the owners' income; found by row 0.3), row TB (net foreign assets accumulate the nominal trade balance; the part of row 1.3 that moves dynamics), row 3.7 (capital deepening in the price target, row KD). Probes: rows 0.3 (seven further shock arms) and 0.7 (system eigenvalue table).
- **Closed by measurement, no change:** rows 2.4, 2.6, 3.5 (estimate not adopted, t 1.956), 3.6, 4.2, 5.1 (0.92 kept after the ex-floor estimate and a built test), 5.3 (stacking measured, no published response moves), 1.6, the commodity sign, the monetary unemployment response.
- **Not done:** row 1.3 proper (the external accounts on the nominal layer), row 1.8 (launch holds), farm stocks (a harvest lowers market output in its quarter), E7. Owed: one full battery (forward walls, W3e, the full long-run probe; two appreciation-arm rows were still moving in a Tier D read).

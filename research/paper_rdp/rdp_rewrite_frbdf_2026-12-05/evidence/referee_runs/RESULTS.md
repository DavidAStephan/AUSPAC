# Referee runs M1-M4 (programme RW, 2026-12-07/08)

Model: the dd-form joint `auspac/model/consumption_joint.mod`, git hash f6c35d675e6f (`git hash-object`; the class table
`auspac/probes/class_table_paths.csv` carries the same hash). No model file, block, parameter or tracked report under `auspac/` was
changed. Every MATLAB run ran on a scratch copy of the tree,
`/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/6dbfea0c-982e-4158-bed0-6b56dea61167/scratchpad/ws` (its
`consumption_joint.mod`, `pf_exhibit_setup.m`, `pf_solve_auspac.m` and `auspac_baseline.m` are byte-identical to the live tree's,
checked with `shasum` on 2026-12-08). It ran one MATLAB process at a time through `run_ws.sh` in this folder (source `auspac_env.sh`, then
`caffeinate -ims "$AUSPAC_MATLAB" -batch`, with CWD = `<clone>/auspac/model` and the script called by name). Each run is judged by the
`REF Mx:` token its script prints. MATLAB segfaulted at teardown after some successful runs; the token comes before the crash text.

Command form: `REF_WS=<clone> [REF_* env] zsh run_ws.sh <script> [log]`.

---

## M1. Public hiring in the fiscal unemployment response (R0, eps_g): DONE

Script `ref_m1_fiscal_u.m`, log `ref_m1_fiscal_u.log`, output `M1_fiscal_u.txt` and `M1_fiscal_u_paths.csv`. Command:
`REF_WS=<clone> zsh run_ws.sh ref_m1_fiscal_u`.

Method: the class table's eps_g arm (impulse 0.04373009 on `res_AU_G`, Q1) is simulated in R0 for T = 200. The script uses the model's
employment identity `AU_N = AU_N_MKT + AU_N_M + AU_N_NMK + AU_N_AG` (consumption_joint.mod:3845) and its unemployment definition
(`AU_U = AU_UBAR_EFF + AU_U_GAP`, :3494, with `AU_U_GAP` built on `AU_N_LEVEL`), which is algebraically
`AU_U = 100*(1 - AU_N/LF)` with `LF = exp(AU_NSUP_L + au_phi_lfp*AU_LFP_GAP)`. From that it builds the exact decomposition
`dU = sum_j[-100*dN_j/LF0] + [-100*N1*(1/LF1 - 1/LF0)]`.

Controls:
- GDP response against `class_table_paths.csv` (eps_g, gdp_pct, R0), Q1-80: max deviation 4.6e-06, which passes the 1e-3 test. The
  unemployment response deviates by at most 4.3e-07.
- The employment identity residual is 2.3e-16 (as a share of AU_N). The `AU_U = 100*(1-N/LF)` residual is 5.5e-14 pp. The decomposition
  residual is 7.8e-14 pp.

Result (contributions to the change in the unemployment rate, pp):

| | dU | N_MKT | N_M | N_NMK (public) | N_AG | labour force | NMK share |
|---|---|---|---|---|---|---|---|
| impact Q1 | -0.2416 | +0.0044 | -0.0000 | **-0.2461** | -0.0000 | -0.0000 | 1.02 |
| peak Q4 | -0.4354 | -0.1836 | +0.0001 | **-0.3167** | -0.0000 | +0.0648 | 0.73 |

- At impact the whole fall in unemployment comes from non-market (public) employment: N_NMK rises 0.82 per cent while market employment
  is slightly down (-0.007 per cent).
- At the peak (Q4), public employment accounts for 73 per cent of the fall (-0.317 of -0.435 pp) and market employment for 42 per cent
  (-0.184 pp). The labour-force response offsets 15 per cent (+0.065 pp).
- After Q8 market employment falls below baseline (crowding out, -0.60 per cent at Q16). The public-employment contribution persists
  (-0.39 pp at Q12-16) while G decays, which leaves dU close to zero from Q12 on.
- Baseline employment shares at Q1: market 0.6465, mining 0.0154, non-market 0.3097, agriculture 0.0284.

## M4. Net foreign assets on the baseline (no MATLAB): DONE

Script `m4_nfa_baseline.py` (`python3 m4_nfa_baseline.py`), output `M4_nfa_baseline.txt`. Input: `auspac/probes/baseline_paths.csv`, the R0
no-shock baseline at mod_sha1 f6c35d67, launched 2026Q2, 200 projection quarters.

Law (consumption_joint.mod:2846):
`AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1) + AU_TB_EFF - AU_INC_OUT_GAP + au_nfa_reval*d(AU_S_BAR+AU_S_GAP) + res`,
where `au_theta_nfa` = 0.0118 (model_facts). The baseline file carries AU_NFA_GDP but **not the flow terms**. So the split computed here is
dilution = -theta*NFA(-1), and flows = dNFA - dilution, which lumps together the trade balance, net income, revaluation and residual. It is
an accounting identity, not a separate measurement of each flow.

- NFA/GDP: launch +101.85 (per cent of GDP, the variable's unit); Q20 +88.91; Q40 +79.48; Q80 +65.46; Q200 +36.90.
- Realised average quarterly rate of change of the stock (geometric) is -1.124 per cent over Q0-4, -0.677 over Q0-20, -0.618 over Q0-40, and
  -0.484 / -0.474 / -0.478 / -0.478 over the windows Q40-80, Q80-120, Q120-160 and Q160-200. Over Q0-200 it is -0.506. Dilution alone
  would give -1.180.
- Split, cumulative over Q1-200: dNFA -64.96 = dilution -147.11 + flows +82.15, so the flows offset 56 per cent of the dilution.
  - Q1-4: flows offset 4 per cent (Q1 flows are -0.73, after which they turn positive).
  - Q1-20: 42 per cent.
  - From Q41 on: a stable 59-60 per cent (flows about +0.5 pp of GDP a quarter early on, falling to +0.26 by Q200 in proportion with
    the stock).
- So the stock does not decay at the 1.18 per cent dilution rate. It decays at about 0.48 per cent a quarter, because the trade and
  income flows return about 0.6 of the dilution each quarter. The decay is still monotone toward zero.

---
## M2. Why unemployment rises faster and further under MCE (eps_i, eps_s): DONE (counterfactual solves, plus an accounting read of the hours equation)

Scripts: `patch_builder_clone.py` and `ref_m2_switch.m`. Logs: `ref_m2_first.log` and `ref_m2_second.log`. Output: `M2_switch.txt`, plus the
paths in `mat/M2_<variant>_<shock>_T100.mat`.

Commands:
`python3 patch_builder_clone.py <clone>/auspac/model/build_joint_mce.m`, then
`REF_WS=<clone> REF_MT=100 REF_VARIANTS='NONE;AU_L_MKT' zsh run_ws.sh ref_m2_switch ref_m2_first` and
`REF_WS=<clone> REF_MT=100 REF_VARIANTS='AU_HH_COR;AU_IB_NM;AU_IH;AU_IB_M;AU_PQ_NM;PVU;PIE;PVYH;AU_HH_COR,AU_IB_M,AU_IB_NM,AU_IH,AU_PQ_NM,PVYH,PIE,PVU' zsh run_ws.sh ref_m2_switch ref_m2_second`.

**What kind of experiment this is.** The live builder `build_joint_mce.m` has no per-equation switch. Its only coarse switch is the
`hybrid` mode, which skips all six PAC rewrites at once.

The *clone's copy* of the builder was therefore given one diagnostic verb, `AUSPAC_REF_BACKWARD` (`patch_builder_clone.py` refuses to run
on any path inside the live repository). The verb leaves the named items in their backward (R0/HY belief-VAR) form and builds everything
else exactly as in the model of record. With the verb unset, the build is the model of record: the NONE row reproduces the class table's
MCE peaks, +0.2261 @Q5 and +1.0763 @Q4.

Each row below is a **counterfactual perfect-foresight solve**. For each variant, `pf_exhibit_setup(100)` sets the variant's own terminal
condition, the no-shock and shocked paths are solved (relres at most 3e-14 everywhere), and the result is reported as a deviation from
that variant's own no-shock path. The horizon is MT = 100 (the class table's is 200; the NONE row matches its peaks).

| MCE build, item left backward | eps_i u peak pp @Q | eps_i GDP trough % | eps_s u peak pp @Q | eps_s GDP trough % |
|---|---|---|---|---|
| none (model of record) | **+0.2261 @Q5** | -0.353 @Q8 | **+1.0763 @Q4** | -1.578 @Q5 |
| **hours host AU_L_MKT** | **+0.1424 @Q9** | -0.363 @Q8 | **+0.6770 @Q7** | -1.531 @Q5 |
| consumption AU_HH_COR | +0.2181 @Q5 | -0.339 @Q8 | +1.0659 @Q4 | -1.570 @Q4 |
| business investment AU_IB_NM | +0.2244 @Q6 | -0.354 @Q8 | +1.0697 @Q4 | -1.581 @Q5 |
| dwellings AU_IH | +0.2282 @Q5 | -0.357 @Q8 | +1.0769 @Q4 | -1.577 @Q5 |
| mining investment AU_IB_M | +0.2255 @Q5 | -0.353 @Q8 | +1.0774 @Q4 | -1.579 @Q5 |
| prices AU_PQ_NM | +0.2319 @Q5 | -0.366 @Q8 | +1.0878 @Q4 | -1.594 @Q5 |
| wage-slack PV AU_PV_U | +0.2262 @Q5 | -0.353 @Q8 | +1.0767 @Q4 | -1.578 @Q5 |
| expected-inflation deflators | +0.2179 @Q5 | -0.339 @Q8 | +1.0551 @Q4 | -1.539 @Q5 |
| household-income PV AU_PV_YH | +0.2301 @Q5 | -0.362 @Q8 | +1.0927 @Q4 | -1.607 @Q5 |
| everything EXCEPT the hours host | +0.2202 @Q6 | -0.343 @Q9 | +1.0673 @Q4 | -1.573 @Q5 |
| R0 (class table, for reference) | +0.1300 @Q9 | | +0.6709 @Q7 | |

The unemployment path for eps_i is, at Q1/Q2/Q4/Q8:
- model of record: +0.047 / +0.110 / +0.208 / +0.171;
- hours host backward: +0.003 / +0.013 / +0.056 / +0.141.

For eps_s the same quarters give +0.276 / +0.655 / +1.076 / +0.024 against +0.024 / +0.093 / +0.411 / +0.591.

**Finding.** The forward-looking expectation term of the **market-hours PAC equation** (`AU_L_MKT`, consumption_joint_mce.mod:2799,
`PE_MCE_AU_L_MKT` at :3471) accounts for essentially the whole difference.
- Leaving that one equation backward takes the MCE unemployment peaks to +0.142 (eps_i) and +0.677 (eps_s), against R0's +0.130 and +0.671.
  That removes 87 per cent of the eps_i gap (0.084 of 0.096 pp) and 99 per cent of the eps_s gap (0.399 of 0.405 pp). It also moves the
  peaks to Q9 and Q7, exactly R0's peak quarters (R0 +0.1300 @Q9 and +0.6709 @Q7; HY +0.1376 @Q9 and +0.6560 @Q6, class_table_paths.csv).
- The converse is the same: with every other forward element switched back and only the hours equation left forward, the peaks are +0.220
  (Q6) and +1.067 (Q4), within 0.006 and 0.009 pp of the full MCE.
- No other single element moves either peak by more than 0.008 pp (eps_i) or 0.021 pp (eps_s). The largest are the expected-inflation
  deflators (-0.008 / -0.021 pp) and consumption (-0.008 / -0.010). The price host and the household-income PV move the peaks the
  other way (+0.004 to +0.016 pp).
- GDP barely changes across the variants (eps_i trough -0.339 to -0.366). So the faster, larger unemployment rise is a labour-demand
  timing effect, not a larger output fall.

**Accounting read of the hours equation** (from the saved paths; this is an attribution, not a counterfactual):
- Under eps_i in the full MCE, the expectation term's response `PE_MCE_AU_L_MKT` is -0.070, -0.077, -0.069 and -0.049 pp of quarterly
  hours growth at Q1-Q4. That is 92 per cent of the -0.076 per cent hours fall at Q1. Its cumulated sum is -0.265 of the -0.394 per cent
  fall by Q4; the rest is the equation's own lag and output-gap terms acting on it.
- For eps_s the term is -0.406 / -0.454 / -0.271 at Q1-Q3 (cumulated -1.088 of -2.145 by Q4).
- The hours *target* `AU_L_TARGET` follows almost the same path whether the host is forward or backward: eps_i -0.38 / -0.50 per cent at
  Q4 / Q8 in both; eps_s -2.76 against -2.69 at Q4.
- So the mechanism is anticipation, not a bigger target move. Under MCE firms see the target's fall (at its trough at Q4-Q8) at Q1 and
  start cutting hours at once. In R0 and HY the belief VAR projects that fall only as it shows up in the data.
- The R0 and HY hours equation carries a belief-VAR expectation. With ec = 0.30 and three lags, the m=1 forward recursion
  `PE = (1-ec)*0.98*PE(+1) + ec*d(target)` weights the target changes of the next few quarters heavily.

## M3. Effect of the one-lead approximation on the responses (eps_i, MCE): PARTIAL (no order-m solve is possible; a fixed-point residual experiment instead)

**Can the order-m form be solved in the forward regime as the tools stand? No.**
- `auspac/model/build_joint_mce.m` has no option for it. It parses each PAC host out of the compiled R0 joint, deletes every `pe_*`
  expectation term and writes the single m=1 recursion `PE_MCE_<host> = (1-ec)*0.98*PE_MCE_<host>(+1) + ec*(TARGET - TARGET(-1))`
  (consumption_joint_mce.mod:3459-3471). Its switches (`fin`, `anchor`, `hybrid`, `AUSPAC_MC7_ONLY`, `AUSPAC_WAGE_SLACK`) touch
  nothing about the order of the recursion.
- The joint `consumption_joint.mod` carries no `pac_model`/`pac_expectation` statements: they are expanded into h-vector terms. The
  native declarations live only in the block files (for example `auspac/blocks/employment.mod:187`,
  `pac_model(auxiliary_model_name = esat_l, ...)`).
- `mce_wedge_probe.m` does not solve an order-m model either. It evaluates Dynare's native order-m expectation
  (write_pac_mce_expectations.m's form) by backward substitution on paths solved with the m=1 recursion.
- What a true solve would need: a builder branch that writes each host's native order-m forward expectation (m = lags+1 leads on each
  component of the mint's composite target, plus the growth-neutrality term) as model equations in a generated MCE joint, then a
  perfect-foresight solve of that file through `pf_exhibit_setup`. That is new generator code, not an option.
- Note also that "the hand-rolled m=1 MCE recursion" is on CLAUDE.md's closed list. This run measures it and re-opens nothing.

**Best available measurement: a fixed-point residual experiment inside the MCE solve.** Script `ref_m3_native.m`, log
`ref_m3_native.log`, output `M3_native_response.txt` and `mat/M3_native.mat`. Command:
`REF_WS=<clone> REF_MT=100 REF_ITER=6 zsh run_ws.sh ref_m3_native`.

Method:
- Solve the MCE model of record (MT = 100) for no-shock (Y0) and eps_i (Y1).
- On each of the six PAC hosts' additive residual `res_AU_<host>` (coefficient 1, the same place `PE_MCE_<host>` enters; asserted on
  each host line), feed the anticipated path
  `r = [native(Y1) - native(Y0)] - [hand(Y1) - hand(Y0)]`.
  - native() is mce_wedge_probe's order-m backward substitution, its functions copied verbatim, with host table, lags, alpha = a2alpha,
    beta 0.98 and the R0 GN coefficient.
  - hand() is the solved `PE_MCE_` path plus the MCE build's own GN term.
- Re-solve, recompute r on the new shocked path, and iterate to a fixed point. It converged: the change in the fed residual fell
  4.7e-4, 3.6e-5, 1.4e-5, 2.0e-6, 2.9e-7, 6.0e-8 over 6 iterations. All solves have relres at most 1.3e-14.
- At the fixed point, the shocked path's host equations carry the **response** of the native order-m expectation in place of the m=1
  response. The no-shock path is the model of record's: the level wedge on the baseline is a baseline object and is deliberately not fed.

Controls:
- (1) GDP response vs `class_table_paths.csv` (eps_i, gdp_pct, MCE), Q1-80: 2.2e-04, which passes 1e-3. The A column's peaks equal the
  class table's MCE peaks exactly (GDP -0.3533 @Q8, U +0.2261 @Q5, CPI y/y -0.2049 @Q9).
- (2) Index control: the probe's m=1 recursion, rerun on the solved target, reproduces the solved `PE_MCE_` *response* to within 1.3e-6
  over Q1-80 for every host. Its largest level miss on the no-shock path, 5.1e-4 for business investment, sits at Q100, the terminal
  extrapolation.

IRF wedge at iteration 1 (native minus hand response of the expectation term, fraction per quarter; max over Q1-100, with the max of the
hand response beside it):

| host | max wedge | max hand response |
|---|---|---|
| consumption | 1.7e-4 | 4.3e-4 |
| mining | 1.0e-5 | 1.7e-4 |
| business investment | 4.7e-4 | 1.1e-3 |
| dwellings | 1.9e-4 | 1.0e-3 |
| market hours | 1.6e-4 | 7.7e-4 |
| prices | 1.7e-4 | 1.4e-4 |

For prices the wedge is larger than the hand response itself.

Responses to the 100 bp shock (MCE), as deviations from the no-shock path:

| leg | A: model of record (m=1) | B: native order-m response fed | B - A at A's peak quarter | max abs(B-A), Q1-80 |
|---|---|---|---|---|
| GDP % | -0.3533 @Q8 | -0.3624 @Q8 | -0.0090 | 0.0244 |
| unemployment rate pp | +0.2261 @Q5 | +0.2502 @Q6 | +0.0150 (at Q5); peak-to-peak +0.0241 | 0.0396 |
| CPI year-ended pp | -0.2049 @Q9 | -0.2955 @Q8 | -0.0831 (at Q9); peak-to-peak -0.0906 | 0.0935 |

- Under the native order-m expectation, GDP falls 2.6 per cent more at the trough, the unemployment peak is 11 per cent higher and a
  quarter later, and **the year-ended CPI trough is 44 per cent deeper** (-0.296 against -0.205 pp).
- The early quarters go the other way for activity: U is +0.034 against +0.047 at Q1, and GDP is -0.032 against -0.038.
- The CPI difference is the largest in relative terms. That fits the prices host being the one where the native expectation's response
  is larger than the m=1 response. This run did **not** attribute the difference host by host. A per-host fixed point (feeding one host's
  wedge at a time) would do that in about 4 minutes per host.

Limits, stated plainly:
- This is not a solve of an order-m model. The native term is evaluated on the solved path with mce_wedge_probe's terminal extrapolation
  (mean growth of the last 20 quarters, 200 pad quarters), and its dependence on the path enters only through the fixed-point iteration.
  That is equivalent at the converged fixed point, as long as the native form's own solution is unique.
- The "native" object is the form Dynare would write for the **mint's composite target components**. The m=1 recursion in the model
  forecasts the live target. The difference measured here therefore includes mce_wedge_probe's source S3 (live target minus the mint
  composite) as well as the order of the recursion. The two are not separated here.
- The tracked `auspac/probes/mce_wedge_report.txt` is a vintage behind (model 9bb1eb6492e2, 2026-11-15), and its IRF-wedge rows do not
  apply to the current joint. This run recomputes the wedge on f6c35d675e6f: the iteration-1 table above.


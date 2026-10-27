<!-- model-sha1: 1f2de835049319e683d21eade28b7355e56961e7 | repo-head: 43ad259 | flags:  | written: 2026-10-27 -->
# Deep review 2026-10-27: codebase defects and the impulse responses against the ECB / FR-BDF class

Read-only review of the model of record (joint blob 1f2de835, record SPNKL1, launch 2026Q2). Nothing was edited, no battery was run,
nothing is committed. Every finding below cites `file:line`; tags follow CLAUDE.md (`[stated]` verified in code or by `model_facts.py`,
`[inferred]` a reading). Numbers quoted from the IRF table are pointers to `auspac/probes/class_table_report.txt` (run stamp 2026-10-27
16:29) and to today's sentinel comparator arms `research/comparators/comparator_overlays_2026-09-29/auspac_ddform_sent_SPNKL1_{r0,mce,hy}.csv`
(17:50–18:13, model 1f2de835); re-derive before quoting.

## 0. What was done

- Mechanical guards on the live tree: `model_facts.py --check` FRESH; Check I 28/28; Check P 27 claims PASS (3 registry entries with no
  claim, `eq:monetary_headline` yhat_au / ln_Q / s_gap); Check F PASS; `run_guard_sweep.sh` **39/39 PASS** (18:31); `check_prose_staleness.py`
  on every live operator document (CLAUDE.md, auspac/*.md, scenario README and DISCLOSURES) **agrees with the live model**; the advisory
  `--all` sweep reports 1616 stale parameter claims, 172 against the dd model, all in research records (history).
- Seven read-only reviews, each over a disjoint file set, each re-verified at the cited lines before it was kept: the generated joint
  model by area (household/demand; supply/firms; open economy, financial, policy and beliefs, plus the MCE/HY variants), the
  builders/solvers/baseline/probes, the block-estimation layer (all 13 blocks, 345 cherrypicked equations compared with the joint),
  the scenario/optimal-control tooling and the 39 Python guards, the operator documents and the paper build, and a spelling sweep
  (1,805 files; 0 misspellings, 0 doubled words, 0 broken LaTeX refs or cites).
- The impulse responses: the standing 12-shock class table (three regimes, class bands) read in full; today's 8 sentinel comparator
  arms compared, variable by variable, with the digitised paper lines in `research/comparators/comparator_irfs_2026-09-26/all_models.csv`;
  the 231-cell overlay summary of the 2026-10-26 phase-close run (`SUMMARY_peaks.md`, one landing behind the live model) screened
  for sign and magnitude disagreements (script: scratchpad `parse_peaks.py`).

## 1. Codebase: errors (would change a result, or a wrong equation / control)

| # | where | what | tag |
|---|---|---|---|
| E1 | `auspac/model/consumption_joint.mod:3235` vs `:3241`, `:2695` | **The A$ commodity price level converts at the cyclical exchange-rate gap only.** `AU_PCOM_AUD_L = AU_PCOM_L + AU_S_GAP/100 + AU_XUSD_W` while `AU_PCOM_AUD_EQ = AU_PCOM_L + AU_S_BAR/100 + AU_XUSD_W` and the nominal rate `AU_E_L` moves with both `ΔAU_S_GAP` and `ΔAU_S_BAR`. On history `AU_XUSD_W` is built as the residual of exactly this identity (`auspac/data/build_dbase.m:1611`), so the data cannot show it; in simulation a permanent terms-of-trade rise lowers `AU_S_BAR` (equilibrium appreciation), which reaches the nominal rate, every A$ import and fuel price and `AU_PCOM_AUD_EQ`, but not the mining cash-flow target `AU_CF_IBM_GAP = AU_PCOM_AUD_L*(1-au_s_rent_m)` (`:2296`), the mining host's short-run leg `au_ib_m_pcom_sr*diff(AU_PCOM_AUD_L)` (`:2290`) or the NFA revaluation leg (`:2479`). Mining receipts therefore ignore the equilibrium appreciation their own shock causes. `apply_SP_H5.py:4` calls the term "the real exchange-rate GAP", so the asymmetry may be intended, but it is reconciled nowhere with `AU_E_L`. | asymmetry `[stated]`, consequence `[inferred]` |
| E2 | `consumption_joint.mod:2377` | **Foreign import-price level: the US trend-inflation leg is divided by 100 although both sides are percent.** `AU_PCM_F_L = AU_PCM_F_L(-1) + au_beta_pcmf_us*(AU_PIBAR_US(-1)-au_piss_us)/100 + AU_DPCOM(-1)*100*au_beta_pcmf_com + …`. `AU_PCM_F_L` is percent-class (it adds to `AU_E_L`, whose increments are percent; the commodity leg bridges `100*DPCOM`), and `AU_PIBAR_US − au_piss_us` is already %/q, so US trend-inflation pass-through is 100× too small. Inert in the IRF battery (only `res_AU_PIBAR_US` moves it); live in any scenario that moves US trend inflation. Inherited from the frozen reference and disclosed as such at `auspac/blocks/mining.mod:462-472`. | `[stated]` |
| E3 | `consumption_joint.mod:2446`, `:2440` | **US rule and US Phillips curve divide the US output gap by 100 beside percent-class coefficients.** `AU_I_US = AU_IBAR_US + AU_PI_US_GAP(-1)*au_alpha_i_us + AU_YHAT_US(-1)/100*au_beta_i_us + …` with the Taylor pair both 0.5 (`model_facts`), so 1 pp of US inflation moves the US rate 0.5 pp but 1 % of US gap moves it 0.005 pp; the Phillips slope is 0.0131/100 per 1 % gap. Reaches `AU_S_GAP` through the UIP present value in all three regimes. The `/100` is the documented bridge (`financial.mod:741-755`); whether the reference meant a fraction gap is the open question. | `[stated]`, intent `[inferred]` |
| E4 | `auspac/blocks/financial.m:1232-1243` | **The user-cost OLS fixed-point assert is vacuous.** Inside `for r24b_k = 1:50` the loop sets `r24b_ar = pval('au_rkb_ar_L1')` on every non-converged pass, so after exhaustion `assert(abs(pval('au_rkb_ar_L1') - r24b_ar) < 1e-12, '…did not converge in 50 passes')` compares a value with itself. `financial_block_report.txt` prints `50 pass(es)` (the cap). The live `au_rkb_i10y`/`au_rkb_ar_L1` are the SP.H2aR4 calibration (`financial.m:1273`), so the model is unaffected; the disclosed OLS estimate and its t-statistics are unverified, and `:1528` prints "converged ar" from the calibrated value, not the loop's last value (+0.9283 in the same report). | `[stated]` |
| E5 | `auspac/run_step_fast.sh:24,47` (and `run_step.sh:14`) | **No tag guard on the battery token.** `S=$1` with no emptiness check; `rm -f auspac/ledger/$S.done` deletes a tracked token silently if the tag is reused, and an empty `$1` writes `auspac/ledger/.done`. This is the SPDL1 tag-reuse incident (Check PP) waiting to recur. | `[stated]` |
| E6 | `auspac/model/pf_solve_auspac.m:216` vs `build_joint_mce.m:265-271` | **Forward UIP present value still pinned to 0 at T+1 after RI.B removed its anchor.** Every `AU_PV_*` with a lead except `AU_PV_U` gets `endo_simul(:,end)=0` under the ROW 10.0 rationale "anchored PVs keep the 0 pin"; RI.B now writes `AU_PV_I_UIP = (1-b)*(AU_I_GAP-(AU_I_US-AU_IBAR_US)) + b*AU_PV_I_UIP(+1)` with no anchor, whose fixed point is the terminal differential, not 0. Only `AU_PV_YH` and `AU_PV_U` get a fixed-point terminal (`:310-318`). A terminal wedge in every MCE/HY solve whenever the differential is not back at zero by T (RI.B's own comment bounds it at ≤0.003 pp on the walled permanent arms; unmeasured on transitory arms). | `[inferred]` |

## 2. Codebase: inconsistencies (code vs comment, block vs joint, doc vs doc)

**Model and builders**
- I1 `auspac/README.md:61` and CLAUDE.md "Conventions": the unit-class table puts `AU_U_GAP` and `AU_S_GAP` in the FRACTION class; in the dd model both are PERCENT (`consumption_joint.mod:3055` `AU_U_GAP = 100*(…)`; `:2419` the FX law bridges `au_s_nfa*100*AU_NFA_GDP`; `build_dbase.m:592,:180`; `belief_core_decl.inc:29/33`). Only `AU_Y_GAP` is a fraction. CLAUDE.md's `u_gap`/`s_gap` are the archived reference's names. This sentence is where a coder looks to place a `/100`; following it inserts the project's named 100× seam. `[stated]`
- I2 `consumption_joint.mod:2416/:2506` vs `consumption_joint_mce.mod:2347`: the R0 10-year gap carries a neutral-rate leg (`AU_PV_I` includes `1.0*(AU_IBAR(-1)-au_iss_dom)`); the MCE/HY form `(1/40)*Σ AU_I_GAP(+k) + AU_TP_GAP` has none. A `res_AU_IBAR` shock or a launch `AU_IBAR ≠ au_iss_dom` moves the 10-year in R0 only; R312's history is measured net of `(AU_IBAR + tp_ss)`, matching the forward form. (The +1 PV restriction itself is closed; the regime asymmetry is the finding.) `[stated]`
- I3 `consumption_joint_mce.mod:2425` (`AU_UC_TREND`, also `AU_DLN_PH`, `AU_UC_H_GAP`): "full" MCE still runs the dwelling real rates on the belief VAR's `AU_BS_PI_GAP` (DW1's expected inflation); `build_joint_mce.m` substitutes the six hosts, `PV_YH`, `PV_I_UIP` and `I10Y` but not this leg. No DW1 ruling on MCE handling found. `[stated]`
- I4 `consumption_joint.mod:2287` vs `:2293/:2296`: the mining h-vector's own-target slot prices the US$ index `AU_PCOM_L(-1)` while the target it predicts has been A$ (`AU_PCOM_AUD_L`) since SP.H5; the slot also omits `au_ibm_leff*AU_ELS_L`. An exchange-rate move changes the target but not its expected path. `[stated]`
- I5 `auspac/blocks/wages.m:524-525` + `auspac/simulation/estimation/wages/model.inc:8,11` vs `consumption_joint.mod:2770`: the cherrypick emits TWO laws for `AU_W_O` (the level identity tagged `AU_WAGE_TARGET` and `diff(AU_W_O) = au_w_o_drift + au_w_o_ar_L1*diff(AU_W_O(-1)) + res_AU_W_O`); the joint keeps the level only. `au_w_o_drift` and `au_w_o_ar_L1` are declared and valued (`:870-871`, `:1729-1730`) and read by no equation (`model_facts`: 1 further line each = the declaration). No guard sees a non-zero unread dd parameter. `[stated]`
- I6 Dead-end states and claims about them: `AU_UC_H_GAP` (`:2545`) and `AU_DLN_IH_L1` (`:2548`) are computed and read by nothing (the live dwelling target `:2521` is `AU_IH_O + AU_IH_HAT*au_ih_hat_w`), so the SP.M2 land-tax history (`dwelling.m:189-204`) drives a dead channel; `dwelling.mod:94-96` still says "uc_h_gap is a LIVE channel" and declares `au_ih_uc`, `au_ih_ph`, `au_ih_pnew`, `a_ih_hd_w`, none compiled; `dwelling_block_report.txt:239-240` "nothing reads the dwelling deflator" is false (joint `:2758`, `:3283`). `AU_PI_AU_NONTRAD` (`:2665`), `AU_ABS` (`:3229`, which also omits `AU_C_RDEV` that `AU_YER` carries), and the sector net-lending/wealth satellites `AU_B_H` (`:2896`, a level gap minus a growth deviation), `AU_W_H_GAP`, `AU_W_F_GAP`, `AU_W_N_GAP`, `AU_YF_*`, `AU_B_ROW`, `AU_CP_GAP`, `AU_GOV_DEBT_RES`, `AU_MAPI_HAT`, `AU_MAPU_HAT`, `AU_BLR_HAT`, `AU_DY_BAR_GAP`, `AU_YH_DIS_REP` have no reader. Reporting-only, inherited; CLAUDE.md's "built, then unread" class. `[stated]`
- I7 `consumption_joint.mod:2221` the live consumption target mixes contemporaneous (`AU_I_GAP`, `AU_PI_GAP`) and lagged (`AU_TAU_PAYG_GAP(-1)`, `AU_WEALTH_GAP(-1)`) regressors; the belief target in `consumption.mod` reads PAYG at t, so the h-vector forecast and the error-correction pull sit on different timings of the same state (recorded as the open G23 seam in `consumption.mod`). `[stated]`
- I8 `consumption_joint.mod:2662` tradables inflation adds a LEVEL (`AU_S_GAP*au_delta_trad_s`, 0.1 pp/q per 1 % sustained gap, indefinitely) to a quarterly rate; inherited, read only by `AU_PI_AU_NONTRAD`, which nothing reads. `:2722` the mining deflator's lagged bracket omits `ΔAU_PCOM_BAR(-1)` that the contemporaneous one carries (coefficient −0.02, small). `:2929` resource revenue: CIT leg contemporaneous, royalty leg lagged, unexplained. `[stated]`
- I9 `auspac/model/pf_uref_auspac.m:19,31`: the reference path zeroes `au_pvu_live`, which under the default `ecbmc` wage-slack form (`build_joint_mce.m:331` `AU_PV_U = (1-beta_w)*au_pvu_live*AU_U_GAP(-1)/100`) is the Phillips-curve slack itself, not the retired PV drive the switch was for. The reference the MCE employment target reads (`X_AU_YGAPREF/X_AU_RWREF`) is solved with no wage response to unemployment. Small by the N4.3 comment; unmeasured since `ecbmc` became the default. `[stated]`
- I10 `auspac/probes/class_table_probe.m:260` vs `:43-46, :746-749`: R0 legs without a CSV column (`eps_pQ_nm`, `eps_tp`, `eps_eff_bar`, `i10y_ann_pp`) take their peak over `x(1:W)` (W = 160) while CSV legs use T = 200; P3 prints "R0 is UNTRUNCATED". `[stated]`
- I11 `auspac/parity/equivalence_battery.m:62` baseline via `simul_backward_model`, shocked arms via `auspac_simul_bw` (`shock_run_arm.m:20`): two solver-fallback chains on the two sides of each difference (retired battery; still runnable). `pf_exhibit_setup.m:148-159` cache key omits `a.auxIdx/auxVal`, `AUSPAC_UREF_MULT`, `PF_SEED_ACCEPT_RELRES`, `PF_R1_LAST` (mitigated by the per-battery `rm -rf`). `[inferred]`
- I12 Stale builder/baseline comments: `build_joint_mce.m:24` "Ten PAC hosts" (six); `:233-239` "MCE file of record is built FIN-OFF" while `:62` sets `FIN_DEFAULT = true`; `auspac_baseline.m:292-293` "UNSET => 'hosts'" while `:280` sets `'rebase'`; `:302-306` assert messages omit `'rebase'`; `:468` "(0 unless AUSPAC_REBASE_YGAP=1)" while `:376` makes removal ON unless `=0`; decay exponent `af*decay.^(1:T)` at `:469/:557` vs `0.92.^((1:T)-1)` at `:536` so the launch-state shift and the Q1 add-factor disagree by `(1-rho)*D`. `[stated]`
- I13 Block provenance text: `exports.m:169,176-180`, `imports.m:253`, `fiscal.m:1237-1241,1319,1424-1425` print `au_g_x/au_g_m/au_g_c/…` as "PORTED <- production g_*" / "equal production's to 1e-12" while they are set from `auspac_bgp_rate()` (production's `g_* = 0.75`, `model_facts --prod`); `exports.mod:24` header "g_x 0.75 -> au_g_x". `business_inv.m:253-259` `au_rkb_ar_L1` is not in the SUR list, so "was ESTIMATED +0.9000" is the .mod literal. `dwelling.m:431-433` typed literals (`au_ecm_pac_ih = 0.05`, `au_ih_pac_L1 = 0.20`) overwrite the in-block NLS under an "=== estimated (ROW SP.L1) ===" header. `fiscal.m:749` centres the deposit-rate overlay on `i_ss` while `fiscal.mod [H1]` zeroes it at `i_ss − 0.06`; `fiscal.m:1090-1097` the native comparator fit uses `gG = 0.75/100` while the ported law uses 0.5537. `consumption_design2.m:165-176` reads the pac-expectations `.inc` before `pac.print` writes it, so every `*_design2_mint.txt` "unrolled PAC expectation" section is empty under a header claiming content. `[stated]`
- I14 Generated includes stale against their generator: `belief_core_{decl,eqns,vals}.inc`, `belief_state_{decl,eqns}.inc` headers cite `dynare/aux/model_object.json` and `aux_consumption.mod`; `make_belief_core.py:170-173/242/254` now emit the `auspac/ported/` and `archive/` paths; a sandbox regeneration differs only in those comment lines and the stamp (every var/parameter/equation line byte-identical). `belief_core_decl.inc:35` labels `AU_DPCOM` percent; every reader bridges it as a fraction (`belief_core_eqns.inc:80,95`; `belief_state_eqns.inc:36`). `[stated]`
- I15 `auspac/blocks/fiscal.mod:150+:180` (`AU_IH` varexo declared twice) and `:241+:254` (`au_g_ih` declared twice): the preprocessor's "3 warning(s)" in `fiscal.log`. `prices.mod [G5]` vs `wages.mod:252`: the same mining production bracket is de-drifted in wages and not in prices (+`au_g_km/100` offset, ~7e-4 %/q, inert today). `[stated]`

**Documents and tooling**
- D1 **Register header stale.** `research/open project issues.md:381` "CURRENT STATE (2026-10-12, §1.-801) … record joint blob 8c272d6b012a (RIJL1)" while the live record is 1f2de835 (SPNKL1, §1.-1048) after the whole SP programme (207 commits since 2026-10-08). `[stated]`
- D2 **Standing disclosure numbers behind the live table** (`auspac/scenario/DISCLOSURES.txt`, copied into `KNOWN_LIMITATIONS.md` §1): line 3 says the monetary CPI y/y trough is −0.12 pp in R0 "inside the RBA band"; the live class table reads **−0.0914 @Q7 in R0**, outside the RBA comparator band −0.10..−0.25 (inside the class band −0.157..−0.054); PF −0.1277, HY −0.1255. Line 11 (consumption per +100 bp R0 −0.27 / MCE −0.37 / HY −0.28) reads −0.2955 / −0.4046 / −0.2981 today. Line 12 (world demand "+0.09 % at Q5 in MCE and HY") reads +0.078 / +0.077, and says nothing about R0, whose lead is +0.033 @Q2 and whose Q200 level is +0.009. Line 29 (788 parameters, 17/291/100/9/40/26/45) vs Check PV-TAB (782: 25/283/87/16/41/260/24/46). `[stated]`
- D3 **Overlay README narrative stale on the term premium.** `research/comparators/comparator_overlays_2026-09-29/README.md` "Results" says the twin is "3–10 times the paper on GDP" for the term premium; since DB1.4/SP.DY2 the live transmission is a tenth of the class (§3.1 below) and the paper's S11 already says "well below the class". The README's superseding sections do not cover it. `[stated]`
- D4 `comparator_arms_probe.m:474` writes "the auspac's own rule (rho 0.953)" into every sentinel CSV's `shock_definition`; the live `au_taylor_rho` is 0.9615 (SP.M9, `model_facts`). `[stated]`
- D5 Landing-example count disagrees everywhere: the tree has 8 `EXAMPLE_*.json` (Check SCN prints 8); CLAUDE.md:38 "six", `scenario/README.md:58` "six: three R0, two MCE, one HY", `QUARTERLY_UPDATE_PROCEDURE.md:17` "six", `OPERATOR_GUIDE.md` §3 "seven" / §7 and §10 "six", `BATTERY_TIERS.md` §4 "seven", `KNOWN_LIMITATIONS.md` §0 "six", `check_scenario_tool.py:16` "six". `[stated]`
- D6 Commands that do not run as written: bare `matlab` in CLAUDE.md:97,375-376, `FORECASTING_MODE.md:47`, QUARTERLY steps 2 and 5, `data/FORECASTING_DATA_UPDATE_GUIDE.md` (MATLAB is not on PATH; runners use `$AUSPAC_MATLAB`); `BOOTSTRAP.md:11,19-21` "judge by `auspac/CLEAN1.done`" (tokens live in `auspac/ledger/`) and "edit the paths in the runners" (forbidden by Check PATHS-LIVE); `data/FORECASTING_DATA_UPDATE_GUIDE.md` is the archived model's workflow with no banner and quotes `archive/forecast/forecast_currentvintage.txt`, which does not exist (the top-level docs are outside Check PATHS' file set). `[stated]`
- D7 Smaller doc/doc disagreements: launch file 4 (`QUARTERLY:9` names `abs_5206_vol.csv`, `OPERATOR_GUIDE` §3 "the exchange-rate file"); projection-only update time (QUARTERLY "7 minutes" vs OPERATOR "half an hour"); landing-battery time (CLAUDE.md "about an hour", QUARTERLY "~60 min", OPERATOR "45 min", BATTERY_TIERS "≈53"); battery key file count (OPERATOR "192", BATTERY_TIERS "191", `battery_key.py --count` 264); guard count (BATTERY_TIERS "26", sweep runs 39); `OPERATOR_GUIDE.md:244` "step 5c" (QUARTERLY's numbering); `run_vintage_smoke.sh:4` "step 6b" (is 5c); `FORECASTING_MODE.md:110` "no optimal-control mode is provided" (ported 2026-09-30); `README.md:11` and `README_BUILD_HISTORY.md:6` "it began as a "AUSPAC" of an earlier model" (the twin→auspac rename mangled "twin"); `auspac/README.md` §1 table header "from the repository root" over a row run from `auspac/`; `scenario/README.md` spec table omits the optional `credibility`, `tool` and `description` keys the parser reads or ignores. `[stated]`
- D8 Guard-side text: `check_paper_irf.py:27` "Run: python3 archive/aux/…" (lives in auspac/aux); `run_guard_sweep.sh:97` "CHECK FZ lives in archive/aux" (runs `auspac/aux/`); `:44-50` check_unit_bridges comment says it "FAILS BY DESIGN on T1" (it passes) and carries a fragment belonging to check_workflow_status; `run_step.sh:5-6`/`run_step_fast.sh` header "logs in `auspac/<Pnn>_*.log`" (now `auspac/ledger/`); `check_readme_names.py:33` dead code. Two guards (Check RC, Check SEC) print the model as an MD5 (`a8e666a8f4b3`) while every other artefact prints the mod SHA-1 (`1f2de835`), so a reader cannot match them. `[stated]`
- D9 Spelling: clean. Two American spellings in otherwise British LaTeX prose (`B03_consumption_and_income.tex:289` "Normalized", `R11_properties.tex:472` "normalization"); `Fig.~` vs `Figure~` in `R11_properties.tex:335,670`; `supply.m:445` prints a literal `%%/q`; label/regressor mismatches in block prose (`imports.m:331` names `AU_Y_GAP(-1)` for `AU_YHAT_NM_DEM(-1)`; `exports.m:3,170`; `mining.m:455,502` "diff(AU_PCOM_L)" for `diff(AU_PCOM_AUD_L)`; `dwelling.mod:28` "real cash-rate gap" for the nominal `AU_I_GAP`; `supply.m:2,299` "Okun", retired). `[stated]`

## 3. The impulse responses against ECB-BASE, ECB-(RE)BASE, ECB-MC and FR-BDF

Sources: the live class table (12 shocks × 3 regimes, bands from `auspac/parity/class_bands.txt`), today's eight sentinel arms against the
digitised paper lines, and the 2026-10-26 overlay summary (record 0b94a2132b13, one landing behind). Regime mapping as the overlay README:
R0 ↔ FR-BDF VAR/E-SAT, ECB-BASE, ECB-(RE)BASE Backward; HY ↔ FR-BDF Hybrid, ECB-(RE)BASE Hybrid MCE; MCE ↔ Full MCE. Bands are warnings
(CLAUDE.md 2026-08-18); nothing here is a wall.

### 3.1 Where the model is out of sync with the class (ranked)

1. **Term-premium transmission is now a tenth of the class in every regime.** ECB-BASE Fig D.7 (+100 bp, ρ 0.6): paper GDP −0.27, consumption
   −0.09, employment −0.09, exchange rate +4 %; AUSPAC today **R0 0.00 (−0.01 @13) / HY 0.00 / MCE −0.02**, consumption 0.00, exchange rate
   0.00. FR-BDF 2026 Fig 4.2.1 (ρ 0.91): −0.19 vs −0.03 / −0.03 / −0.10; ECB-MC Fig 10 (16 q): −0.39..−0.54 vs −0.05 / −0.05 / −0.17. The
   class table's `eps_tp` GDP leg reads −0.024 / −0.071 / −0.023. Disclosed (lines 24 and 43: one channel, the user cost; no FX leg; no
   household channel because AU housing rates load the cash rate), and the paper's §11 says "well below the class". Two things are not
   right about it: (a) the comparator README still says the opposite (D3), and (b) the ECB-BASE comparator holds the term premium's
   exchange-rate jump (+4 %) that AUSPAC's FX law cannot produce at all (the `alpha_s_rlong` port was reverted, §1.-417) — for an
   economy whose long rates co-move with US yields, a zero FX response to a term-premium shock is the single largest structural gap
   in the set. Before SP.DY2 the twin was 3–10× the class on this shock; the correction overshot from one side of the fan to the other.
2. **Oil / imported-energy shock: no real effect.** FR-BDF 2019 5.2.5 / 2026 4.7.1 / E.6 (Brent +10 %, 8 q): GDP −0.18..−0.23, consumption
   −0.20..−0.26, unemployment +0.08..+0.10; AUSPAC **+0.01 / −0.02..−0.03 / +0.01** in all regimes, CPI +0.30 vs +0.20..+0.25 (the only
   leg that matches). ECB-(RE)BASE Fig 10 (sustained): GDP −0.14 vs R0 −0.19 / HY −0.18 / **MCE −0.01**. Disclosed as "a different object
   for an energy exporter" (DB5.3 added the import-price real-income channel in gap form; the fuel-specific channel is parked, §4 4.12).
   The disclosure explains why GDP need not fall; it does not explain a consumption response one-tenth of the class when the CPI
   response matches, nor why MCE loses the ECB-(RE)BASE-sized backward response entirely.
3. **World demand: half the class on GDP, a third on trade volumes, and the wrong sign on inflation.** ECB-BASE Fig D.8 (+1 %
   permanent): GDP +0.18 vs **+0.08** (all regimes); exports +0.95 vs +0.32; imports +0.56 vs +0.23; employment +0.08 vs +0.03; CPI
   (annualised) **+0.03 vs −0.04** (sign); the real exchange rate appreciates +0.66 % by Q40 and is still rising where the paper holds
   it flat. Class table: GDP +0.0088 @Q200 in R0 against the band 0.105..0.21, consumption −0.023 at Q200 in R0 and −0.024 in HY (a
   permanent foreign-demand rise leaving consumption below baseline; ECB-MC Fig 12 has consumption +0.07..+0.13), business investment
   −0.06 in MCE against 0.165..0.55 (the one sign disagreement with the class in the table, PF column). The capacity-exports reason
   (disclosure 12) covers the exports and GDP magnitudes; the negative long-run consumption, the negative inflation and the permanent
   appreciation are not disclosed and come from the same N4.1 "permanent demand-composition shocks leave permanent gaps" class.
4. **Monetary policy: the real side is at the weak end of the fan and the long rate at the strong end.**
   - GDP per +100 bp: R0 **−0.28**, HY −0.35, MCE −0.33 against ECB-(RE)BASE −0.68 / −0.59 / −0.37, ECB-BASE −0.53, FR-BDF 2019 −0.15,
     and the Australian peers in the band file (MARTIN −0.45, DINGO −0.40/−0.50, RSH −0.60). Inside the class band only because FR-BDF's
     monetary-union response sets its edge; against the AU peers the model is 50–70 % of the published transmission.
   - Business investment −1.07 / −1.23 / **−0.65** vs ECB-(RE)BASE −3.6 / −3.2 / −2.6 and FR-BDF −0.67..−0.73: MCE is outside the class
     band on the low side.
   - Employment −0.10 @Q11 vs −0.17 @Q5 (ECB-(RE)BASE backward): smaller and twice as slow. Unemployment +0.078 / +0.100 / +0.098 pp
     against 0.11..0.22 (disclosed; hours carry the adjustment, RI.D).
   - Consumption troughs at **Q31 (R0) / Q29 (HY) / Q17 (MCE)** against Q4–Q6 in ECB-(RE)BASE and Q13–14 in FR-BDF. The magnitude
     (−0.30 / −0.30 / −0.40) is inside or just past the band, but the timing is a different object: the calibrated EC speed 0.12 (SP.D4)
     plus the persistent rate path gives a consumption response that is still deepening when the class's has turned.
   - 10-year yield on impact **+0.47 (HY) / +0.44 (MCE)** against ECB +0.22..+0.28 and FR-BDF +0.11..+0.25, outside both the class band
     (0.108..0.275) and the AU event-study band (0.20..0.40); R0 +0.21 is inside both. Not in the 45 standing disclosures.
   - CPI y/y R0 −0.09 @Q7 is now outside the RBA comparator band (−0.10..−0.25) (D2); MCE/HY −0.13 inside.
   - Exchange rate +0.40 (R0) / +0.70 (HY) / +0.67 (MCE) at Q4 against ECB-(RE)BASE +0.81 @Q2 (backward) and +2.45..+2.84 on impact
     (forward): a third of the class in the forward regimes (disclosed, line 18: UIP loading 0.0185).
5. **Exchange-rate pass-through to CPI is twice the class per unit of appreciation.** FR-BDF 2026 Fig 4.3.1 (10 % euro, NEER +5.7 %):
   CPI y/y −0.39 vs AUSPAC −1.36 (10 % TWI), i.e. 0.14 vs 0.07 pp per 1 %; the class table's `eps_s` CPI −0.89 @Q3/4 is outside the
   band −0.8..−0.386 in all regimes (inherited; parked §4 4.8 "CPI impact-ERPT front-loading"). GDP (−1.66 vs −0.98; 0.17 per 1 % in
   both) and exports (−4.1 vs −3.1) are in line per unit. Unemployment +0.55 vs +0.35.
6. **Government spending.** Sustained G +1 % of GDP with FX fixed (ECB-(RE)BASE Fig 12): GDP +1.23 / +1.23 / +1.27 vs +1.22 / +1.25 /
   +1.19 — on top. But consumption in **MCE +0.57 @18** vs +0.10..+0.14 (5×, still rising), business investment at Q40 **−0.80 (HY) /
   −1.71 (MCE)** against the class's late lobe −0.53..−0.78, the policy rate +0.30 (R0/HY) and +0.48 (MCE) still rising at Q40 where the
   class peaks at +0.23..+0.29 around Q10, and the 10-year **0.00 in R0** (belief VAR; disclosure 20) vs +0.18. The transitory FR-BDF
   shock: consumption **+0.11 / +0.11 / +0.16 @Q1–2** against FR-BDF 2026 **−0.08** (sign; FR-BDF 2019 +0.34 then −0.75) — disclosed
   (line 23, no G-netting); exports −0.10 against the band −0.83..−0.28 in all regimes (inherited, not in the disclosure list);
   unemployment −0.36 inside; the ECB-MC four-year elasticity's consumption +0.9..+1.6 vs +0.13 (overlay).
7. **Cost-push (+1 % VA price, rates and NEER held).** FR-BDF 2019 Fig 5.2.6: CPI y/y +1.26 vs **+0.57** (half the pass-through of a VA
   price to the CPI; disclosure 45), GDP −0.47 vs −0.16, exports −0.92 vs −0.23, and **unemployment falls −0.20 (R0/HY) / −0.16 (MCE)
   against +0.18** (sign; the CES real-wage hiring leg, disclosures 15–16). The real exchange rate appreciates −0.28 % under a held
   nominal rate, as it should.
8. **Productivity (+1 % sustained, FX fixed).** ECB-(RE)BASE Fig 8: GDP +1.27 @40 (potential +1.15 @20, capital in potential) vs
   +0.91..+1.07; employment −0.30 @8 vs −0.17..−0.21; CPI −0.12 vs −0.19..−0.22; policy rate −0.11 vs −0.25..−0.29; 10-year 0.00 (R0)
   vs −0.13. Broadly in sync; the rate response is weak because the Phillips slope is.
9. **Terms of trade (+10 % permanent).** GDP +0.71 / +0.64 / +0.66 against a weak temporary-shock band 0.33..0.35 (disclosed, RI.E); real
   exchange rate −2.14..−2.43 % against RSH −1.0..−1.5 (more appreciation; the commodity→AUD IMPACT undershoots the data while the
   long run overshoots the peer band — the two statements in `KNOWN_LIMITATIONS.md` §3 and the table do not contradict, but no
   disclosure states both); CPI y/y +0.10 at Q2 just past 0.01..0.1 (inherited).

### 3.2 Cells that read as a disagreement but are the instrument

- The table's "peak" column flips sign between regimes on two-lobed paths: `eps_ustarB` CPI y/y **+0.1399 @Q9 (HY)** beside −0.143 (R0)
  and −0.115 (PF); `eps_pop_barB` CPI y/y +0.135 @Q7 (R0) beside −0.090 (PF); `eps_tot_perm` unemployment +0.038 (HY) beside −0.041
  (R0). The LEAD rows agree in sign in every case; the argmax of |.| picked the other lobe. A reader of the peak column alone sees a
  regime sign disagreement that does not exist (same class as the `clause3_scan.py` lobe incident recorded in `class_bands.txt`).
- `eps_pop_barA` (population alone) is a structural zero in all regimes (normalisation base 0.0e+00): arm B is primary, as labelled.
- `eps_wdr` R0 GDP "+0.0088 @Q200" is the horizon-end value, not the response (lead +0.033 @Q2, PF/HY +0.078 @Q5); `cert-q,horizon` says so,
  but the band verdict is scored on it.
- The P2 block of the class table ("39 mismatch(es)" vs the sealed L135A bands) is drift since 2026-09-20, as the probe says; it is not a
  failed control.

### 3.3 What is in sync

GDP on the fiscal shocks (sustained +1 % of GDP: +1.23 vs +1.22; transitory FR-BDF: +1.10 vs +0.85/+1.15); the regime ORDER on the
monetary shock (HY deepest, MCE shallowest, as ECB-(RE)BASE and FR-BDF); the exchange-rate shock's GDP and exports per unit; the
productivity shock in every regime; the oil shock's CPI leg; the inflation-target shock's qualitative shape (forward 10-year falls
−0.37..−0.42 on +1 pp, real rate falls, output rises); NAIRU and population shocks scaling the economy 1:1 at the horizon in all
regimes; the household-consumption residual (+1 % of GDP: GDP +0.89 vs +1.2 in ECB-(RE)BASE Fig 14).

## 4. What I would do next (no model change made here)

1. Reconcile E1 (A$ commodity price vs `AU_S_BAR`) with a ruling: either `AU_PCOM_AUD_L` carries `(AU_S_GAP+AU_S_BAR)/100` with
   `AU_XUSD_W` rebuilt net of `AU_S_BAR`, or the register states why mining receipts ignore the equilibrium rate. A Tier 0 on
   `eps_tot_perm` shows the size.
2. Fix E4 (vacuous assert) and E5 (tag guard): two-line changes, no battery owed (R97).
3. Refresh the standing disclosures from the live table (D2) and the register's CURRENT STATE header (D1); add the forward 10-year
   impact (+0.44..+0.47 per 100 bp, outside both bands), the world-demand inflation sign and permanent appreciation, and the oil
   consumption gap to `DISCLOSURES.txt`; correct the comparator README (D3) and the `rho 0.953` string (D4).
4. Fix the unit-class sentence in `auspac/README.md:61` and CLAUDE.md "Conventions" for the dd names (I1) before anyone adds a u-gap or
   FX term.
5. Decide I2/I3 (R0-only neutral-rate leg in the 10-year; dwelling real rates on belief inflation inside full MCE) by ruling; both
   are regime asymmetries that the three-regime doctrine does not state.
6. On the IRFs, the two programme-sized items are the term premium's exchange-rate leg (3.1 #1) and the monetary real-side weakness
   against the AU peers (3.1 #4); the rest are disclosed departures whose numbers need refreshing.

## 5. Supply / firm side (reviewed last; two further error-class items, numbered on from §1)

| # | where | what | tag |
|---|---|---|---|
| E7 | `consumption_joint.mod:3130` | **The non-mining demand accumulator subtracts RAW mining-investment growth, not its deviation from trend.** `AU_YHAT_NM = au_rho_ynm*AU_YHAT_NM(-1) + AU_EPS_Q + AU_YHAT_DOM - diff(log(AU_IB_M))*au_ldsh_ibm`, while every term of `AU_YHAT_DOM` (`:3127`) is `(diff(log(z)) - AU_G_QNM/100)` and the model's own mining convention elsewhere is `diff(log(AU_IB_M)) - au_g_km/100` (`:2764`). The reference's `dln_ib_m` was steady-state zero, so the port needed the trend term. A constant bias in the belief-seam gap of about −0.0282×0.0055/(1−ρ) ≈ −2e-4 (first slot of every PAC h-vector and of `AU_PV_I`, `AU_PV_I_UIP`, `AU_PV_YH`); cancels in deviation IRFs, not in R0 levels. | equation `[stated]`, size `[inferred]` |
| E8 | `consumption_joint.mod:3031` | **The business capital stock depreciates mining investment at the non-mining rate**: `AU_KB = (1-au_delta_k)*AU_KB(-1) + AU_IB_M + AU_IB_NM`, `au_delta_k` 0.0134 while the mining PIM uses `au_delta_k_m` 0.0154 (`model_facts`). `AU_K = AU_KB + AU_KH` feeds potential (`:3046`) and the output gap. Small, permanent. | `[stated]` |

Inconsistencies (supply side):
- S1 `:2680` vs `:2764`: the mining wage-spillover bracket is de-drifted in the wage Phillips curve (`− au_g_km/100 − AU_DLN_KM`) and not in `AU_PI_W_M` (`− AU_DLN_KM` only): a permanent +0.0007 pp/q drift in reported mining wage inflation (unread elsewhere). Same bracket, two forms, as the block files already disagree (`prices.mod [G5]` vs `wages.mod:252`; `wages.mod:44` header says `au_g_y`). `[stated]`
- S2 `:3160` `AU_NAIRU_REP = AU_USTAR_GAP + au_u_star_ss` (4.5) vs the live `:3157` `AU_UBAR_EFF = AU_USTAR_GAP + AU_UBAR` (a 40-quarter trailing mean, `supply.m:315`): the reported NAIRU differs from the one the model runs on by `AU_UBAR − 4.5`. Reporting-only. `[stated]`
- S3 `:2614` `AU_PI_IB`: `au_alpha_pib` sits in the `AU_PIBAR` weight `(1−ρ−α−β)` with no matching `100*diff(log(AU_PQ_NM))*au_alpha_pib` leg (cf. `AU_PI_IH :2620`, `AU_PI_X :2632`); harmless at the compiled 0 and documented (`prices.mod:1205-1213`), but any non-zero value silently breaks nominal homogeneity. `[stated]`
- S4 `auspac/blocks/wages.mod:227-241` vs `:2773`: the block's `AU_PV_U` is a 14-term belief h-vector; the joint's is the ruled `(1−0.98)*AU_U_GAP(-1)/100`. Nothing in the block or `build_joint.m` says the block form is retired; `wages.m:12` still calls the h-vector live. `[stated]`
- S5 `auspac/blocks/prices.mod:598` placeholder `au_pq_hat_u = −0.00021` vs the compiled −0.021 (`:1660`; `prices.m:129` overwrites from the reference): the placeholder is 100× too small and reads like the classic seam. `[stated]`
- S6 Naming: `:2368` `AU_QNM_CYC` is the MINING output cycle (read by `AU_Q_M :3245`) while `AU_QN_NM_L`, `AU_PQ_NM_CYC`, `AU_YHAT_NM` are non-mining; `:2296` `AU_CF_IBM_GAP` is a level, not a gap. `:3187-3205` `AU_TILT_*` reuse `au_o_*_ib` for IH and IG while `AU_Q_NM_DEM_L` (`:3109`) uses `au_m_ih`/`au_m_gi`, so `AU_YHAT_SAT_SUM_REP` is not identically zero after a dwelling or public-investment shock (reporting; documented `supply.mod:961-963`). `[stated]`

Checked clean on the supply side: wage Phillips-curve nominal homogeneity (`au_w_pac_L1 + au_w_anchor + au_w_index = 1`, `au_w_prod_sr = 1 − au_w_pac_L1`) and ECM sign; every price-family weight set sums to one and every price ECM compares nominal levels consistently; belief composites and sector weights sum to one; the CES potential-output function is homogeneous of degree one in (ELS, K) and the labour identities (U_GAP, LFP, ELS/NSTAR/PROD_LAB/HRS, L_MKT lags) are mutually consistent; `AU_DLN_KM`, `AU_K_G_G`, `AU_K_DW_G` linearised PIM algebra; `sigma_nm_w = −au_ces_sigma/au_uc_k_ss` exactly; `AU_Q_WEDGE = TLS + SD` and `AU_GDPI_N = GVAN + TLS_N` by construction; the sector gaps aggregate to the economy-wide gap (Check SEC adding-up 4e-13).

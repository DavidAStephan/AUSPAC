<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 -->
# OE2 STAGE SPEC: trade elasticities and the FEER coefficient (programme OB, row OE2)

Record: joint b7e77fdc54fb (light RDRL1). `J` = `auspac/model/consumption_joint.mod`. Values are from `model_facts.py` on 2026-12-03 (FRESH).
Marks: [stated] = read in code or an artefact at the cited place; [inferred] = my arithmetic or reasoning; [scout] = my read-only Python
read of `auspac/data/dbase_updated.mat` (the reader of `tools/oe1_scout.py`), to be reproduced by the probe. Forecast skill is not a criterion.
REVISED 2026-12-03 after the verifier's STOP (six findings, every piece of evidence re-read at its cited place and reproduced). All six
are accepted in substance and applied; four carry a sub-point not accepted as worded (findings 1 to 4, section 11). Re-checked the same
day on resume: the theta arithmetic, the RVT0 / RVT4 / RDRL1 long-run rows, the class cells and the run instruments all reproduce.
`RDR` = `research/model_build/programmes/rdp_review_rows_2026-12-02`.

**Headline of the design read (before any run).**
1. The export shortfall on the appreciation arm is mostly composition and shock design, not the elasticity [inferred]. Resource exports
   (0.516 of exports) carry no price term; the non-resource share is 0.4437, so the class cell -0.967 % puts non-resource exports near
   -2.2 %, the shallow edge of the range. The comparators also hold the appreciation for 2 to 4 years; AUSPAC's decays at 0.775 a quarter.
2. The export price elasticity (0.5357, t 5.82) is already an estimate. The import price elasticities and the import pass-through weight
   are PORTED from the frozen reference and have never been estimated in the dd frame. They are the open coefficients.
3. `au_theta_feer` falls when the import pass-through or the export elasticity rises, and rises when the import elasticity shrinks
   (section 3). On the live inputs it is 0.6720 (0.6748 by the 12-02 formula, which used an energy pass-through no live equation
   reads). Its standard error from the export elasticity alone is 0.042: 1.98 s.e. from 0.5895, on the 1.96 line [inferred].
4. The 12-02 kill of the live theta was measured on the PREVIOUS record (547db798bba7). On RDRL1 the real-wage rows start 0.02 closer
   to zero; carried over, the same change leaves them at -0.046 to -0.048 against the 0.05 tolerance. Too close to call; it is re-run.
5. A levels estimate of the import pass-through weight will most likely yield NO candidate: the register records that this regression
   does not cointegrate (1.-1158), and the shipped speed exists only with row PMT's two trends [stated, section 8].

## 1 Object (leg by leg)
**1a Non-resource export host** `J:3173` [stated]:
`diff(log(AU_X_NR)) = au_g_x/100 + au_ecm_pac_x*AU_X_NR_GAP(-1) + au_x_pac_L1*(diff(log(AU_X_NR(-1))) - au_g_x/100)
 + au_x_do*(diff(AU_X_NR_O) - au_g_x/100) + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100)/(1 - au_w_x_res) + res_AU_X_NR`.
Gap `J:3179`: `AU_X_NR_GAP = AU_X_NR_O - log(AU_X_NR)`. Not a PAC host (`auspac/blocks/exports_block_report.txt:5-7`).

**1b Non-resource target** `J:3176` [stated]:
`AU_X_NR_O = res + au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + au_xnr_tau*AU_XNR_TR`, with
`AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100` (`J:3155`) and `AU_PCM_AUD_L = AU_E_L + AU_PCM_F_L` (`J:3089`).

| parameter | compiled | class | source [stated] |
|---|---|---|---|
| `au_xnr_gamma` | 0.5357392081 | ESTIMATED, row XT: levels OLS, dummies 2020Q1 to 2021Q4, NW(8) t 5.82, 126 obs | `exports.m:96-112`; report line "ROW XT" |
| `au_xnr_tau` | -0.4413075435 | ESTIMATED, same regression, NW t -6.80 (per 100 quarters) | same |
| `au_exp_tar_const` | 3.2253671931 | ESTIMATED, same regression's constant | same |
| `au_xnr_wdr` | 1 | DERIVED: `au_x_wdr_eff/(1 - au_w_x_res)`; `exports.m` asserts the reference's `beta_x == 1` | `exports.m:36`, `:95` |
| `au_ecm_pac_x` | 0.1853035248 | ESTIMATED ex 2020Q1 to 2021Q4, 117 obs, s.e. 0.0347, t 5.33; t against the ported 0.3749: -5.46 | report lines 10-16 |
| `au_x_pac_L1` | -0.2213160293 | ESTIMATED, t -2.74 | same |
| `au_x_do` | 0.3007012749 | ESTIMATED, t 2.91 | same |
| `au_x_us` | 0 | IMPOSED 0 (estimate +0.1449, t 1.86, the under-2 rule of row 1.7b) | report line 17 |
| `au_x_fx` | 0 | IMPOSED 0 (review row 1.7a, register 1.-1168) | `exports.m:48` |
| `au_g_x` | 0.5536810776 | the balanced-growth rate, `auspac_bgp_rate()` | `exports.m:49` |
| `au_w_x_res` | 0.515788 | PORTED | `exports.m:50` |

**1c Resource and farm exports** [stated]. `J:3191` host on `AU_X_RES_O`; `J:3197`
`AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c))`: mining output less domestic use, no price term. `au_xres_a`
0.8822 (t 16.57) and `au_ecm_xres` 0.7222 (t 7.76) ESTIMATED. `au_b_xres` = 0 on `AU_S_GAP/100` in `AU_X_RES_USE` (`J:3518`).
Total `AU_X = AU_X_AG + AU_X_NR + AU_X_RES` (`J:3203`). Farm share `au_w_x_ag_val` 0.040509.

**1d Imports** [stated]. Host `J:3224`: `au_ecm_pac_m` 0.1515060431 (ESTIMATED, t 3.59, T 124; t against the ported 0.048: +2.45),
`au_m_pac_L1` 0.1454836544 (t 2.21). Target `J:3227`:
`AU_M_O = res + au_imp_tar_const + au_m_abs*AU_IAD_L + au_gamma_m_ne_w*AU_RPM_NE_GAP + au_gamma_m_e_w*AU_RPM_E_GAP + chi_m_cyc_w*AU_YHAT_NM_DEM(-1)`,
`AU_RPM_NE_GAP = (AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L)/100` (`J:3236`), `AU_RPM_E_GAP` likewise (`J:3239`).

| parameter | compiled | class | source [stated] |
|---|---|---|---|
| `au_gamma_m_ne_w` | -0.7935240865 | DERIVED from PORTED values: `w_m_ne*gamma_m_pne` (reference -0.8615) | `imports.m:117` |
| `au_gamma_m_e_w` | -0.0149917859 | DERIVED from PORTED values: `w_m_e*gamma_m_pe` (reference -0.19) | `imports.m:118` |
| `au_m_abs` | 1 | IMPOSED (free 1.0975; row OE1's object, not this row's) | imports report "FREE ESTIMATE" |
| `chi_m_cyc_w` | 0.857633 | IMPOSED from the reference (row OE1's object) | `imports.m:15` |
| `au_imp_tar_const` | -0.5089133768 | ESTIMATED (constant at imposed slopes) | `imports.m:196-198` |

**1e Trade-price pass-through** [stated].
- Non-energy import deflator `J:3098`, target `J:3095`: `AU_P_M_NE_STAR_L = AU_P_QNM_L + (AU_PCM_AUD_L - AU_PQ_NM_CYC)*(1 - au_pmne_w)`.
  `au_pmne_w` 0.44 is PORTED (`prices.m:624`, the reference's `beta0_pm`): long-run pass-through 0.56. The dynamics are ESTIMATED on
  that ported target (`prices_block_report.txt:4-7`): `au_pmne_sr` 0.6379 (NW t 17.50), `au_pmne_ecm` 0.1567 (t 3.66), `au_pmne_rho`
  0.1380 (t 2.78), `au_pmne_alpha` 0.2062 (t 0.79), n 130; the fit carries a linear and a kinked target trend (row PMT, R466).
- Energy import deflator `J:3107`: `AU_PI_M_E = AU_PITAR_DEV + au_piss_au + AU_P_FUEL_AUD_L - AU_P_FUEL_AUD_L(-1) + res_AU_PI_M_E`,
  an IDENTITY on the A$ fuel price: its pass-through is 1 (`prices_block_report.txt:8`: slope on history 1.0140, t 177.3).
  `AU_P_M_E_STAR_L` (`J:3104`, with `au_pme_w` 0.8, PORTED) is NOT its target: the variable appears only in its own definition and
  nothing reads it. So no live equation reads `au_pme_w`. [corrected: the first draft called `J:3104` the target of `J:3107`]
- Readers of the non-energy target, in order [stated]: `AU_P_M_NE_STAR_L` (`J:3095`) -> `AU_PI_M_NE` (`J:3098`) -> `AU_PI_M`
  (`J:3242`, weight `au_wm_ne` 0.9211) -> `AU_PI_C` (`J:3143`, `au_pc_sm` 0.0208, and the level leg `au_pc_wl` 0.2291 on
  `AU_P_M_L`), `AU_PI_AU_TRAD` (`J:3053`, `au_delta_trad_pm` 0.85), `AU_PI_IB` (`J:2975`, `au_beta_pib_m` 0.1503), `AU_PI_IH`
  (`J:2981`, `au_beta_pih_m` 0), `AU_P_M_L` (`J:3032`); and `AU_PI_M` is a state of the minted expectation terms (17 lines of `J`
  read `AU_PI_M(-1)` or `AU_PI_M - au_pi_ss`, e.g. `J:2741`). Only `prices.m` / `prices.mod` read `au_pmne_w` (grep of `auspac/`).
- Export deflators: `J:3017` weights `au_pxn_wc` 0.2803 (t 7.10), `au_pxn_wm` 0.1026 (t 4.27), `au_pxn_wf` 0.1348 (t 5.03); `J:2999`
  `au_pxr_wb` 0.9021 (t 18.58): all ESTIMATED by DOLS (programme XD). `au_pxn_ecm` 0.0748 (t 1.46, disclosed as weakly identified).
  No candidate here: these are estimates already.

**1f The FEER coefficient** [stated]. `J:2774`: `AU_S_BAR = ... - 100*au_theta_feer*AU_FEER_L ...`; `J:2855`:
`AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1) + (1 - au_rho_wdrcap)*(AU_WDR_DD - AU_WDR_DD_BAR - (AU_ELS_L - AU_QM_TREND - AU_ELSQ_BAR)
 - au_feer_qm_on*(1 - au_feer_qm)*(AU_QM_TREND - X_AU_QMREF))`. It is also read in the mining expectation (`J:2603`).
`au_theta_feer` 0.5894640047, CALIBRATED (`J:1612`; `auspac/blocks/feer_theta.m:14-18` on the reference's values; set at
`financial.m:752-753`; asserted at `apply_review_rows.m:1068`). `au_feer_qm` 0.186, `au_rho_wdrcap` 0.9, `au_w_x` 0.25, `au_w_m` 0.23.
The farm export target has no world-demand leg (`J:3188`: `AU_X_AG_O = log(AU_Q_AG) + au_xag_const + res`), so the live numerator
is the non-resource share only. Pilot order: financial at step 7c-ii, the trade blocks at 7f (`run_pilot.m:176`, `:188`), so `financial.m` cannot read this pilot's
trade estimates (section 10 handles this).

**1g Class evidence** (`auspac/probes/class_table_report.txt`, R0 / MCE / HY) [stated].
- Appreciation 10 %: exports -0.967 / -0.943 / -0.958 (range -3.55 to -2.25); imports +2.101 / +1.984 / +2.102 (range -2.05 to +1.2).
- World demand +1 %: exports +0.276 / +0.269 / +0.274 (0.34 to 0.95); imports +0.285 / +0.324 / +0.299 (0.43 to 0.565); GDP +0.040 / +0.045 / +0.039 (0.105 to 0.21).
- +100 bp: exports -0.096 / -0.096 / -0.109 (-0.95 to -0.16). Government spending: exports -0.087 (-0.83 to -0.28).
- Where the ranges come from (`auspac/parity/class_bands.txt:101-102`, `:112-114`): exports on the appreciation are ECB-MC, FR-BDF and
  RSH; imports are SPLIT on sign (RSH +1.2, the only Australian source; FR-BDF and ECB-MC negative). The world-demand ranges are
  ECB-BASE and ECB-MC only. The shock designs differ (`D_cross_model_irf_comparison.md:65`, under
  `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/`): FR-BDF holds 10 % for 8 quarters then decays at 0.9; ECB-MC holds
  it for 4 years with policy frozen; AUSPAC applies 10 % at Q1 decaying at `au_fr_rho` 0.775.
- Not like for like for Australia on three counts [inferred]: shock persistence; the resource share (no volume price response, priced
  in US dollars); and the FEER, which appreciates the equilibrium rate by theta per 1 % of world demand, where the ECB sources hold
  the exchange rate exogenous. The all-export under-response on every arm is consistent with composition.

## 2 Candidates
| id | change | status of the value it replaces |
|---|---|---|
| OE2.0 | null | — |
| OE2.R | READS only, no model change: (i) the export response split into non-resource, resource and farm; (ii) the import target split into its price, absorption and cycle legs; (iii) the appreciation arm re-run with FR-BDF's shock shape | — |
| OE2.X | `au_xnr_gamma` (with `au_xnr_tau`, `au_exp_tar_const`) from a dynamic-OLS fit, only if it differs from 0.5357 at 1.96 | an estimate (t 5.82) |
| OE2.M | `au_gamma_m_ne_w`, `au_gamma_m_e_w` ESTIMATED in the imports block's frame (with `au_imp_tar_const`; speeds re-fit in the pilot); admitted by rule M (section 4) | derived from ported |
| OE2.P | `au_pmne_w` ESTIMATED: long-run pass-through of the A$ foreign price into the non-energy import deflator. Expected outcome by the record: NO candidate (T4, K3) | ported 0.44 |
| OE2.T | `au_theta_feer` computed from the LIVE values of everything in its formula (all inputs, energy pass-through 1), `au_feer_qm` by row FQ's rule at that theta ON RDRL1. Read unconditionally (run D3) | calibrated 0.5895 |

Not candidates, and why [stated unless marked]:
- `au_xnr_wdr` = 1: a growth-neutrality restriction (section 3). Probe E2 reports its t against 1 as a read. A rejection goes to the principal.
- `au_x_fx`: off by review row 1.7a (double count of the target's competitiveness leg). `au_x_us`: t 1.86 under row 1.7b's rule. Reported only.
- A price term in resource exports: the supply-set closure is the principal's ruling in 1.-544. Not reopened.
- `au_m_abs`, `chi_m_cyc_w`, the import sample and intercept: row OE1.
- The 2019Q4 import sample as the sample of record: it "conflicts with R272" (register 1.-1236, D11). It is a robustness read here.
- [deleted: "OE2.T on the export elasticity alone ... is not re-run". RVT4 ran on joint 547db798bba7, not on RDRL1 (`RDR/evidence/
  RVT4_lr_report.txt:2` stamps the edited joint 76f2b43b4696; its null `RVT0_lr_report.txt:2` stamps 547db798bba7). Section 5.]

## 3 Algebra
**Units.** `AU_PCM_AUD_L`, `AU_PQ_NM_CYC`, `AU_P_*_L`, `AU_S_BAR`, `AU_S_GAP` are PERCENT class; `AU_X_NR_O`, `AU_M_O`, `AU_WDR_L`,
`AU_FEER_L`, `AU_IAD_L` are FRACTION (logs). Bridges, all visible: `/100` in `AU_RER_PQ_GAP` (`J:3155`), in `AU_RPM_NE_GAP` and
`AU_RPM_E_GAP` (`J:3236`, `:3239`), on `AU_S_GAP` and `AU_YHAT_US` in the host (`J:3173`); `*100` on `au_theta_feer*AU_FEER_L` in
`AU_S_BAR` (`J:2774`). The elasticities are fraction on fraction; `au_pmne_w` is percent on percent. No candidate adds a bridge.

**Growth neutrality** [inferred from the equations]. On the projection `AU_XNR_TR` is frozen and the relative-price gaps are stationary,
so the export target grows at `au_xnr_wdr` times world-demand growth and the host is neutral only if that equals `au_g_x/100`. A
free world-demand elasticity other than 1 breaks it; that is why E2 is a read. Changing a loading on a stationary gap (OE2.X, OE2.M,
OE2.P) leaves growth neutrality untouched.

**Level normalisation.** Each elasticity multiplies a gap that is not zero at launch, so the constant must move with it (the
target-constant trap). Launch values [scout, last history quarter; the probe prints them and the 12-quarter window means]:
`AU_RER_PQ_GAP` -0.239 (sample mean -0.051); `AU_RPM_NE_GAP` -0.593 (mean -0.379); `AU_RPM_E_GAP` +0.947 (mean +0.366);
`AU_PCM_AUD_L - AU_PQ_NM_CYC` -23.9 % (range -35.3 to +27.2).
- OE2.X and OE2.M, in the pilot: the constant comes from the SAME regression as the slope, and the baseline re-bases each trade target
  at its launch-window distance (`auspac_baseline.m:352-363`, mode 'T', 12 quarters), so the launch level is held.
- OE2.X and OE2.M, in Tier D: nothing re-bases (the add-factor on `res_AU_M_O` / `res_AU_X_NR_O` is the record's). A regression
  constant would leave the target shifted at launch by about (slope change) x (launch gap - sample mean gap): -0.21 per unit of the
  non-energy import slope, -0.19 per unit of the export slope [inferred], i.e. several per cent of imports for a slope change of
  0.3 (the "10 % jump" trap of OE1_SPEC section 3). So Tier D uses the LAUNCH-NEUTRAL constant, not the regression's:
  `c_dev = c_record + sum over the changed slopes of (slope_record - slope_new) x (12-quarter launch-window mean of that regressor)`.
  With it the projection target equals the pilot's re-based target exactly [inferred from the re-base rule; W1 is the read of record].
  `oe2_devset.py` computes it from the window means the probe prints, and prints the regression constant beside it.
- OE2.P: the target has no constant, and the baseline's add-factor on `res_AU_PI_M_NE` is computed from the dbase star, written by
  `prices.m` at the OLD weight (`auspac_baseline.m:485-490`). A Tier D edit of `au_pmne_w` by d therefore opens a launch gap of
  -d x (-23.9) % in the error correction (`prices.m:689-695`: a constant in this term was "battery PHB1's abort verbatim"): for
  d = -0.10 (pass-through 0.66) the gap is -2.4 %, import-price inflation -0.37 %/q at launch [inferred, ecm 0.157]. Rule: where
  abs(d x launch value) is 0.5 % or more (any abs(d) >= 0.021 at this launch) OE2.P is NOT read at Tier D; it is read only in the
  workspace pilot, where `prices.m` rewrites the star and the baseline re-bases, with T3's re-fitted speeds.

**The FEER coefficient** (`feer_theta.m:8-9`), with q the real depreciation that holds net exports at internal balance:
`theta = w_x*s_nr*b_wdr / (w_x*s_nr*gamma_xnr - w_m*(g_ne*pt_ne + g_e*pt_e))`, where `s_nr = 1 - au_w_x_res - au_w_x_ag_val` = 0.4437,
`b_wdr = au_xnr_wdr`, `pt_ne = 1 - au_pmne_w`, `g_ne`, `g_e` the two import elasticities (negative), and **`pt_e = 1`**: the live
energy import deflator is an identity on the A$ fuel price (section 1e). Three numbers, each labelled [inferred, my arithmetic on
`auspac_model_object.json`]:
- LIVE theta (`pt_e` = 1): denominator 0.16508, theta **0.67195**. This is OE2.T's value if no elasticity moves.
- RVT4's formula (`pt_e = au_pme_w` = 0.8, a parameter no live equation reads): denominator 0.16439, theta 0.67477 (reproduces
  `apply_review_rows.m:1059` and `RDR/tools/rv_queue1.sh:24`). A control on the arithmetic only, labelled as such; the difference
  of -0.0028 is disclosed.
- Reference inputs in `feer_theta.m`'s own formula (unchanged; it stays the source of the calibrated value): 0.5894640047.

| one input moved, the rest live (`pt_e` = 1) | derivative at the live point |
|---|---|
| d theta / d `gamma_xnr` | -0.452 |
| d theta / d `pt_ne` | -0.743 |
| d theta / d `g_ne` | +0.524 |

Delta-method s.e. of theta = sqrt of the sum of (derivative x s.e.)^2 over the estimated inputs, the three regressions treated as
independent (an assumption, disclosed). From `gamma_xnr` alone (s.e. 0.5357/5.82 = 0.092): 0.0416, so t against 0.5895 is
(0.67195 - 0.58946)/0.0416 = **1.98** (2.04 on RVT4's formula) [inferred]. K7 is decided by the probe's number, not this one.

**Composition.** Total export response = 0.4437 x non-resource + 0.516 x resource + 0.041 x farm (launch shares read by OE2.R). With
resource and farm at zero, -2.25 % on AUSPAC's own shock needs a non-resource response 2.3 times larger: arithmetic, not a target.

## 4 Estimation probes (one script, `probes/oe2_trade_probe.m`; CWD = the WORKSPACE's `auspac/blocks/`; reads only, saves no dbase)
Frame: each part rebuilds its block's frame with the block's own lines and STOPS unless the self-check reproduces the shipped numbers
(coefficients to 1e-8, t to 0.01). If a self-check fails because a later block changed `dbase_updated`, the part is void and is
re-run from a hook at the end of the workspace copy of the block. Newey-West lag 8 with the block's Bartlett weights (`exports.m:107`).

**Exports** (frame `exports.m:13-23`: `AU_XNR_TR` from 1995Q1, range from 1995Q1; `y = log(AU_X_NR) - au_xnr_wdr*AU_WDR_L`).
- E1 self-check: c +3.2253671931, gamma +0.5357392081 (NW t 5.82), tau -0.4413075435 (NW t -6.80), 126 obs.
- E2 read: `log(AU_X_NR)` on constant, `AU_WDR_L`, `AU_RER_PQ_GAP`, `AU_XNR_TR`, the eight dummies. Statistic: (b_wdr - 1)/NW s.e.
  Print the correlation of `AU_WDR_L` with `AU_XNR_TR` beside it.
- E3 stability: E1 on 1995Q1 to 2019Q4 (no dummies). Statistics: gamma, its NW t against 0, against 0.5357392081 and against 0.8112
  (the re-expressed reference value row XT replaced).
- E4 dynamic OLS: E1 plus the first difference of `AU_RER_PQ_GAP` at leads and lags -2 to +2. Statistic for OE2.X:
  (gamma_DOLS - 0.5357392081)/NW s.e.
- E5 residual stationarity: ADF (lags by BIC up to 4) on E1's and E3's residuals against the MacKinnon value for that regression's
  number of stochastic regressors and deterministic terms. The probe computes the critical value; none is typed here.

**Imports** (frame `imports.m:21-31` for the two relative-price histories and the range; target composition `J:3227`).
- I1 self-check: `au_imp_tar_const` -0.5089133768 at the imposed slopes; row E1-m's speeds 0.151506 (t 3.59) and 0.145484 (t 2.21), T 124.
- I2 for OE2.M: `log(AU_M) - 1*AU_IAD_L - chi_m_cyc_w*AU_YHAT_NM_DEM(-1)` on constant, `AU_RPM_NE_GAP`, `AU_RPM_E_GAP`.
  **Sample, fixed here:** PRIMARY = the block range with the eight dummies 2020Q1 to 2021Q4 (row XT's precedent, `exports.m:96-112`;
  the dummy is R272's own remedy). ROBUSTNESS = to 2019Q4, no dummies: reported, never the sample of record (1.-1236 D11).
  **Two target forms, both on the primary sample:** (s) the shipped form; (c) OE1's candidate form, (s) plus a 0/1 step
  (`AU_M_SHIFT`, OE1_SPEC section 2 (c)) at OE1-P1's searched break date, read from `evidence/OE1_probe.txt`: a
  `break_date = YYYYQn` line if OE1 prints one, else the `dateA=` token of OE1's last line (`OE1 PROBE: DONE form=... verdict=...
  dateA=<q> pairA=... k10=...`, OE1_SPEC section 10; rule A's date, the one `apply_OE1c.py --date` applies). [corrected 2026-12-03,
  section 11: this line said OE1's last line carries no date.] (c)'s slopes move with the date (OE1_SPEC headline 4: speed 0.33 to
  0.24 within +-2 quarters), so there is NO default: if neither is present the probe prints `SELFCHECK OE1_date: FAIL` and form (c)
  is void (then rule M3 can only take (s)). `au_m_abs` stays 1 in
  both (register 1.-78, not reopened; section 11). Statistics per form: each slope, its NW t against 0 and against
  -0.7935240865 / -0.0149917859; the step coefficient in (c).
- I3: I2 with one composite gap, `w*RPM_NE + (1-w)*RPM_E` at `au_wm_ne` 0.9211, both forms; print the correlation of the two gaps.
  If the energy slope has |t| under 1.96 or a positive sign, the composite form is the candidate and the energy weight stays derived.
- I4: ADF on I2's residuals, as E5: both forms on the primary sample (dummy quarters kept in the residual series), and form (s) to
  2019Q4. DESIGN.md records the shipped gap, at the imposed slopes, as non-stationary on the full sample (-2.52 against -2.86).
- I5: re-fit row E1-m's two speeds on the gap implied by I2's slopes, each form (reported; the pilot is the estimate of record).
- **Rule M (mechanical, applied by `oe2_devset.py`; no reference to OE1's WF-2 verdict).**
  - M1. The non-energy slope is negative with |NW t| at least 1.96 in BOTH forms on the primary sample (the energy slope, or the
    composite by I3, likewise). If sign or significance differs between the forms, the price slope is absorbing the import-share
    shift that OE1 treats: no OE2.M candidate.
  - M2. I4 rejects a unit root on the primary sample in the form whose slopes are taken (K3).
  - M3. Which form's slopes: (s) if I4 rejects in (s); then OE2.M is INDEPENDENT of OE1. Otherwise (c) if I4 rejects in (c); then
    OE2.M is CONDITIONAL on OE1: it is run jointly with OE1's (c) pair, and falls if OE1's (c) form is not adopted. Neither: no
    candidate. The 2019Q4 read changes nothing mechanically; a sign change there is disclosed.

**Pass-through** (frame: `prices.m` row DF / row PMT, `:2377-2401`).
- T1 self-check: `au_pmne_rho` 0.1380038250, `au_pmne_alpha` 0.2062416673, `au_pmne_sr` 0.6379251761, `au_pmne_ecm` 0.1567377033
  (NW t 2.78 / 0.79 / 17.50 / 3.66), n 130.
- T2 for OE2.P: dynamic OLS of `AU_P_M_NE_L + AU_P_STAR_L - AU_P_QNM_L` on `AU_PCM_AUD_L - AU_PQ_NM_CYC`, constant, row PMT's
  linear trend and trend to 2011Q3, leads and lags -2 to +2 of the regressor's difference. Statistic: (b - 0.56)/NW s.e., b =
  `1 - au_pmne_w`; b's NW t against 0. Also b without the two trends (a read: the trends and the level loading compete).
- T3: re-fit T1's four coefficients on the target at T2's b (reported; `au_pmne_ecm` must stay positive with |t| at least 1.96).
- T4 cointegration guard for T2 (Engle-Granger): ADF (lags by BIC up to 4) on the residual of the STATIC levels regression behind
  T2, in two forms: (n) constant only; (p) constant plus row PMT's two trends. Critical values: (n) MacKinnon, two variables,
  constant; (p) simulated by the probe as run (independent random-walk regressor, the same deterministic terms with the kink fixed at
  2011Q3, the same sample length and lag rule, 5,000 draws, 5 %), because MacKinnon tabulates no kinked trend. Controls: form (n)
  with homogeneity imposed at the ported weight should sit near the register's "EG ADF -2.4" (1.-1158, `df_tier0.py`, 1994Q1 to
  2026Q1); and the block's no-trend EC (+0.0182, t 2.33, `prices_block_report.txt:7`) is printed beside the with-trend 0.1567.
  **Expected outcome [inferred from the record]: (n) does not reject; (p) is unknown; OE2.P most likely yields no candidate.**
  The form that decides is (p), the form the block fits (R466). Also printed: the launch value and 12-quarter mean of
  `AU_PCM_AUD_L - AU_PQ_NM_CYC` and the implied Tier D launch gap at T2's b (section 3).

**Theta** (`tools/oe2_theta.py`, arithmetic on the probe's output and `auspac/aux/auspac_model_object.json`): theta (`pt_e` = 1)
and its delta-method s.e. for each candidate set, INCLUDING the set in which no elasticity moves; t against 0.5894640047; the
Marshall-Lerner denominator. If T4 gives no OE2.P candidate, `pt_ne` stays 0.56 in every set.

## 5 Predictions
Scale factors known only after the probe: `k_x = gamma_new/0.5357`; `k_m = (g_ne_new*pt_ne_new)/(-0.7935*0.56)`;
`d = theta_new - 0.5895`; `k_p = pt_ne_new/0.56`. Bands are for R0, and for MCE at the MCE record value where two numbers are given.
HY is not read before the landing battery. All are [inferred]; no band is a target.

| shock | reached? | prediction (record R0 / MCE in brackets) |
|---|---|---|
| eps_s | yes, directly | exports (-0.967 / -0.943): record x `k_x`, within 15 %. Imports (+2.101 / +1.984): move with `k_m`; change between 0.6 and 1.6 times 2.10 x (`k_m` - 1). GDP (-1.166 / -1.194): change = 0.25 x export change - 0.23 x import change, within 50 % |
| eps_wdr | yes (target, FEER) | exports (+0.276 / +0.269): change -0.44 x gamma x d, under 0.03 for abs(d) < 0.1. RER (-0.573): record x theta_new/0.5895, within 10 %. GDP (+0.040 / +0.045): for d <= 0 the early gain stays the largest move, +0.035 to +0.055; for d > 0.04 the late negative lobe can become the largest (RVT4: -0.046 at Q86 at d = +0.085) |
| eps_eff_bar | yes (FEER reads relative supply) | RER (+0.587): record x theta_new/0.5895. Long run: `AU_RW_L` (-0.0152) changes by -0.37 x d, within 30 %; `real_wage` (+0.9936) by -0.39 x d |
| eps_pop_barB, eps_pop_barA, eps_ustarA, eps_ustarB | yes (FEER) | as eps_eff_bar, scaled by each arm's FEER move; long-run `AU_RW_L` on eps_pop_bar_B (-0.0154), eps_part_bar (-0.0163), eps_hours_bar (-0.0162) each change by -0.37 x d, eps_ustar_A (-0.0067) by -0.39 x d, within 30 % |
| eps_tot_perm | yes (RER, import prices) | exports (+1.115): the non-resource part falls further with `k_x` > 1; change under 0.15. Imports (+2.506 / +2.580): move with `k_m`, change under 2.5 x abs(`k_m` - 1) |
| eps_i | yes (RER) | exports (-0.096 / -0.096): record x `k_x`, within 25 %. Imports (-0.398 / -0.311): between -0.25 and -0.65. RER appreciates in both regimes |
| eps_g, eps_c | yes (absorption, RER) | imports on eps_g (+1.012 / +0.745): within 20 % of record; exports (-0.087): record x `k_x`, within 30 % |
| eps_tp, eps_pQ_nm, eps_pibar_au | yes, second order (RER) | no cell changes sign; trade cells move under 25 % of the record cell. A sign flip is re-read on its path before it is scored |

**The price channel (OE2.P only; read in the workspace pilot, section 3).** Record cells (`class_table_report.txt`, R0 / MCE / HY):
eps_s CPI quarterly -0.321 / -0.337 / -0.319 at Q1, y/y -0.713 / -0.844 / -0.707 (range -0.8 to -0.386; MCE is already outside);
eps_i CPI y/y -0.128 / -0.193 / -0.135 (range -0.22 to -0.054), quarterly -0.033 / -0.049 / -0.034.

| shock | cell | prediction for `k_p` != 1 |
|---|---|---|
| eps_s | CPI quarterly at Q1 | set by the short-run coefficient (0.638, re-fit in T3), not by the level weight: within 10 % of the record unless T3 moves `au_pmne_sr` by more than 10 % |
| eps_s | CPI y/y (Q3 to Q4) | same sign as the record; change = between 0.2 and 1.0 times record x (`k_p` - 1). Less than proportional because the short-run coefficient already exceeds 0.56 and the shock decays at 0.775. A higher pass-through takes MCE further outside its range: disclosed |
| eps_s | import deflator level (`AU_P_M_L`), consumption and business-investment deflator levels, at Q4 and Q8 | each more negative for `k_p` > 1; change in the import deflator between 0.2 and 1.0 times its record value x (`k_p` - 1) (the record paths are printed by P2); consumption about 0.25 and business investment about 0.3 times the import-deflator change by Q8 |
| eps_i | CPI y/y and quarterly; the same three deflators | CPI FALLS in R0 and MCE (clause 5's leg), y/y within 0.02 pp of the record for abs(`k_p` - 1) up to 0.5; the import deflator falls (the RER appreciates -0.87 %) |
| eps_wdr, eps_tot_perm, supply arms | CPI y/y | no sign change; move under 0.02 pp |

A CPI cell with the wrong sign on +100 bp in any regime read is a kill (clause 5), not a disclosure.

No class shock is "not reached": every one moves the real exchange rate or absorption. Planted control (section 6): eps_s exports
-1.6 to -2.2 in R0. The long-run rows come from the 18-arm R0 read.

**The real-wage rows at the live theta: too close to call.** The derivative is read on ONE record, the pair RVT0 (null) and RVT4
(d = +0.08531), both on 547db798bba7 [stated, `RDR/evidence/RVT0_lr_report.txt`, `RVT4_lr_report.txt`, R0, Q200]: `AU_RW_L` on
eps_eff_bar -0.036061 -> -0.067920, eps_pop_bar_B -0.038543 -> -0.070399, eps_part_bar -0.039016 -> -0.070873, eps_hours_bar
-0.038943 -> -0.070800, eps_ustar_A -0.022531 -> -0.055555: a change of -0.0319 (-0.0330 on eps_ustar_A), slope **-0.37** (-0.39).
Carried to RDRL1 (`RDRL1_lr_R0_report.txt`: -0.015172, -0.015358, -0.016293, -0.016247, -0.006707) [inferred]:

| theta | d | eps_eff_bar | eps_pop_bar_B | eps_part_bar | eps_hours_bar | eps_ustar_A | smallest margin to 0.05 |
|---|---|---|---|---|---|---|---|
| 0.67195 (live) | +0.0825 | -0.0460 | -0.0462 | -0.0471 | -0.0470 | -0.0386 | 0.003 |
| 0.67477 (RVT4's formula) | +0.0853 | -0.0470 | -0.0472 | -0.0481 | -0.0481 | -0.0397 | 0.002 |

`real_wage` on the same arms (record deviations -0.0064, -0.0063, -0.0075, -0.0014) lands near -0.039 to -0.040. So the nine rows
that failed on the old record are predicted to PASS on RDRL1 by 0.002 to 0.004, which is inside the error of carrying a slope
across records (rows RV2 and RV3 changed the supply arms' real-wage level between the two). A 7 % steeper slope fails them. The
outcome is not predicted; run D3 decides, and "already measured" does not apply. Unemployment gaps: slope -0.043 pp per unit of
theta (RVT0 -0.004552 -> RVT4 -0.008209 on eps_eff_bar), so about -0.0077 on RDRL1's -0.0041: inside the 0.05 tolerance by a wide
margin. A LOWER theta has the opposite cost: the external-balance residual on the world-demand and efficiency arms grows
(net foreign assets at Q200 went from +1.44 to +0.46 and from -1.72 to -0.75 when theta rose; `apply_review_rows.m:1061`).

## 6 Controls
- **Null (OE2-D0):** Tier D with `DEV_MCE=1`, no edit, the 18 arms. Every candidate is compared with THIS run, not with the record
  (a null is not exact against the record: up to 0.005). The log must print "edited joint ... (0 line(s) changed)".
- **Planted control (OE2-D1):** `au_xnr_gamma` doubled to 1.0714784163, nothing else. It proves the panel sees the export
  elasticity. It runs AFTER D0, through the SAME instrument (`DEV_MCE=1 DEV_REGIMES=R0 DEV_SKIP_LR=1`: `dev_panel` against the
  cached record panel; the default route without `DEV_MCE` is a different instrument, `class_table_diff.py` on the live report).
  Pass: eps_s exports between -1.6 and -2.2 in R0 on that panel, with the null's cell within 0.005 of the record's. The imports
  cell is reported, not judged: exports feed GDP and absorption, so it is expected to move by -0.1 to -0.4 [inferred]. Fail =
  instrument void. The launch-neutral constant (section 3) is used here too.
- **Probe self-checks** E1, I1, T1 (section 4). A probe part without its self-check line is not a measurement.
- **Arithmetic:** `oe2_theta.py` prints three lines: 0.5894640047 (reference inputs, `feer_theta.m`'s formula), 0.67477 (RVT4's
  formula, `pt_e` 0.8, labelled "control, not the live theta") and 0.67195 (live, `pt_e` 1). **Spelling:** every run's
  log prints one `DEV_SET name: old -> new` line per parameter set.

## 7 Kill clauses
DESIGN.md's adoption rule, clauses 1 to 6, binds every candidate. This row's own:
- K1. A probe part whose self-check fails yields no candidate.
- K2. Clause 1 here means: |NW t| at least 1.96 against zero AND the theory sign (gamma > 0; import elasticities < 0; pass-through in
  (0, 1]). The t against the carried value is reported. Where it is under 1.96 the carried value is "not rejected"; the estimate
  may still replace it as a change of provenance, but only if every other clause passes.
- K3. Spurious-regression guard, on every levels regression that feeds a candidate: E5 (OE2.X), I4 (OE2.M, by rule M), T4 form (p)
  (OE2.P). Where the test does not reject a unit root in the residual on the primary sample, that regression's slopes are not
  adopted. For T2 this means: no rejection, no OE2.P candidate, and theta keeps `pt_ne` = 0.56.
- K4 (D4's closing test). At Q200 in R0, no row among `real_wage` and `AU_RW_L` on eps_eff_bar, eps_pop_bar_B, eps_part_bar,
  eps_hours_bar and eps_ustar_A newly FAILS (tolerance 0.05, the report's own verdict, MOVING included); the R0 FAIL count on the
  report's SUMMARY line does not rise above the D0 null's (RDRL1: 12 at `RDRL1_lr_R0_report.txt:881`, which is the 11 rows marked FAIL
  plus eps_g `AU_KB_NM` MOVING; the counter counts MOVING, so the same counter is read on both runs). Unemployment-gap rows on the supply and world-demand arms: no scored row leaves the report's
  0.05 pp tolerance; a move of more than 0.01 pp against the null is disclosed and is not a kill. [replaced: a 1.5x ratio, which on
  a null near 0.004 pp killed on a move of 0.002 pp; RVT4's rows went 1.8x and all PASS.]
- K4b (clause 4's second half). In the R0 Q400 reads (run OE2-Q4), no row that is PASS in the null's Q400 report is FAIL or MOVING
  in the candidate's.
- K5. The `AU_KB_NM` rows (already FAIL, pinned open) are reported; a move of more than 0.01 further from 1 is disclosed.
  K8. `feer_theta`'s own asserts hold: denominator > 0, theta in (0.1, 3).
- K6. OE2.T is all-or-nothing: theta is computed from every live input, with the energy pass-through at 1 (the live identity),
  never at `au_pme_w`. No subset of inputs is chosen to pass K4. If the joint theta fails, the elasticities may still land with
  theta kept at 0.5895 as a calibration, if run OE2-D2 passed with theta there.
- K7. OE2.T also needs |t against 0.5895| at least 1.96 on the delta-method s.e.; otherwise 0.5895 stays, recorded as "not rejected
  by the live elasticities" with the t. D3 is run and reported either way: K7 gates adoption, not the read.
- K9. Sign legs: exports fall on the appreciation and rise on world demand in every regime read. The appreciation's import sign
  is SPLIT in the class and carries no kill.
- K10. No value is chosen for its effect on a class cell. Values come only from the probe statistics named in section 4, on
  samples fixed here (primary: the block range with the 2020Q1 to 2021Q4 dummies; nothing waits on a WF-2 verdict). A cell that
  moves outside its range is re-verified and disclosed.
  K11. OE2.R changes nothing in the model: its output is a disclosure text.

## 8 Rulings touched (each read in its register entry)
- **1.-544** (the principal, 2026-09-23): "THE PRINCIPAL RULED 'EXPORTS ABSORB CAPACITY' (PEER-A's closure) FOR IG3". It makes resource
  exports supply-set. Test it carries: the temporary arms bounded, the no-shock path reproduced. Not reopened. Note: the entry does
  not say that world demand delivers half the class's GDP effect; that property comes from the next two entries.
- **1.-518** (row N4.2, R80): the FEER "with a coefficient derived from the twin's own trade elasticities"; "a permanent +1 % of
  world demand now leaves an output gap of +0.012 %". Test: the world-demand arm's long-run gaps, and D2'. OE2.T is this ruling's
  own instruction carried out on live values.
- **1.-1161** (R428 the principal, R429 provisional): "the FEER reads world demand RELATIVE TO domestic effective labour". Test:
  the supply arms' long run and the global twins. Kept; K4 is its test.
- **1.-1236, row RV4 / decision D4**: "0.5895 kept and recorded as a CALIBRATION"; "nine rows newly FAIL (real wage and AU_RW_L on
  every supply arm, 0.01-0.02 past 0.05; R0 15 -> 24)". Reopened by OE2.T under the soft-barrier rule (R435); its test is K4.
- **1.-1216, R491**: closures "are judged on the well-posed permanent shocks (commodity price, world demand, efficiency and the other
  supply arms) and on the walls". Test: those arms' long-run rows. Applied in K4 and in the lower-theta read.
- **1.-1185, row XT (R450)**: the non-resource target "ESTIMATED with a free competitiveness elasticity and a share trend". Its block
  rule: gamma > 0 and both |t| at least 1.96 or the block stops (`exports.m:111`). OE2.X must keep that assert.
- **1.-1168, review row 1.7a (R434)**: `au_x_fx = 0`, the short-run term "double-counted the target's competitiveness leg". Not reopened.
- **1.-1170, row 1.7b**: "A leg with |t| < 2 would be imposed 0". Applied to `au_x_us`; reported, not reopened.
- **R466 (1.-1202, row PMT)**: the non-energy import price fit carries two target trends. OE2.P keeps them; T2 reports b without them.
- **R427 (1.-1158, programme DF, Tier 0)**: "(1a) non-energy imports: no cointegration under any weight (EG ADF −2.4)"; the short run
  was then estimated "on the ported target" (`prices.m:2374`). A MEASUREMENT that OE2.P reopens (soft-barrier rule). Test it
  carries: Engle-Granger on the levels residual. That is T4 and K3. The Tier 0 read predates row PMT's trends, so form (p) is new.
- **1.-78 (2026-08-20)**: "THE IMPORT ELASTICITY IMPOSED AT 1 ON PRODUCTION'S OWN I-O INDEX". `au_m_abs` = 1 is kept in I2; not reopened.
- **1.-1236, D11**: the import ECM at its pre-2020 fit was "Kept at (a): the sample cut conflicts with R272". Applied: 2019Q4 is a
  robustness read only.
- **R89**: speeds re-estimated block by block. The export and import speeds are re-fit by the pilot on any new target.
- **R272** (history is actual data): probes read the dbase histories only. **Disclosures 12 and 25** (`auspac/scenario/DISCLOSURES.txt:15`,
  `:28`): numbers to restate if a candidate lands. CLAUDE.md: bands are warnings; no stylised fact against a significant estimate.

## 9 Run list (the main session runs these, in this order)
| id | kind | min | what it settles |
|---|---|---|---|
| OE2-P1 | PROBE | 6 | E1 to E5, I1 to I5 (two forms), T1 to T4 and the theta table: which candidates exist (K1 to K3, rule M, K7). Runs AFTER OE1-P1 (it reads OE1's form, verdict, k10 and speed pair from that probe's last line and the step date from a `break_date` line or that line's `dateA=` token; no date, no form (c)) |
| OE2-P2 | PROBE | 3 | OE2.R on the record: the export split, the import-target split, FR-BDF's shock shape, and the record's price paths (section 5) |
| OE2-D0 | TIER_D_MCE | 8 | the null, R0 + MCE, 18 long-run arms, paths |
| OE2-D1 | TIER_D | 3 | the planted control, after D0, same panel instrument, R0 only, no long run |
| OE2-D2 | TIER_D_MCE | 8 to 14 | ONLY if P1 leaves OE2.X or OE2.M: the surviving elasticities with launch-neutral constants, theta at 0.5895. If OE2.M is conditional on OE1 (rule M3) it is a two-variant sweep (OE1's (c) pair alone; the pair plus the OE2 set) and runs after OE1-T1. Clauses 4, 5, K4, K9 |
| OE2-FQ | PROBE | 5 | UNCONDITIONAL: row FQ's rule on RDRL1 at the live theta (0.67195 if no elasticity moves; D2's set included if there is one): `au_feer_qm` |
| OE2-D3 | TIER_D_MCE | 8 | UNCONDITIONAL: the live theta and its `au_feer_qm`, on top of D2's set if there is one, against D0: K4, K6. Run and reported even if K7 fails |
| OE2-Q4 | TIER_D | 12 | clause 4's Q400 read, R0 only (`MINI_T=400`, the 18 arms, `DEV_REGIMES=R0 DEV_CERTS=eps_s`): the null, D3, and D2 if it ran (4 min each; 8 without D2). K4b |
| OE2-W1 | WORKSPACE_PILOT | 25 | ONLY for a set that passed its Tier D runs, or that contains OE2.P (which has no Tier D read): the set applied to the workspace blocks; pilot gate, re-fitted constants and speeds, re-mint, R0 + MCE panel against the cached record, the price paths, the forward walls (clauses 2, 3, 5). After OE1-W1 if conditional on OE1; if the set holds OE2.P with other candidates and a clause fails, one repeat without OE2.P (25 min) attributes it |

Unconditional: 45 minutes (P1, P2, D0, D1, FQ, D3, Q4 with two reads). With D2: up to 63. With W1: up to 88 (113 with the repeat).
The Q400 null can be shared with OE1's if the queue runs both on the same record with the same arms.

## 10 Files the coder must produce (all under this programme folder)
- `probes/oe2_trade_probe.m`: section 4. Writes `evidence/OE2_P1_estimates.txt` (one `key = value` line per statistic, every
  self-check as `SELFCHECK <name>: PASS|FAIL`) and ends with `OE2 PROBE: DONE`. Must pass `checkcode`. Reads only. It also prints
  the launch value and 12-quarter launch-window mean of every regressor whose slope is a candidate, and T4's simulated critical value.
- `probes/oe2_comp_read.m`: OE2.R, CWD `auspac/model/`, built on `auspac/probes/extra_arms_probe.m`'s pattern (same baseline and
  solver calls, same tolerances). Prints, for eps_s, eps_wdr and eps_i, shocked minus no-shock at Q1, 4, 8, 20, 40 for `AU_X`,
  `AU_X_NR`, `AU_X_RES`, `AU_X_AG`, `AU_M`, the four legs of `AU_M_O`, and the launch volume shares; for eps_s and eps_i also
  `AU_PI_M_NE`, `AU_PI_M`, `AU_P_M_L`, `AU_PI_C`, `AU_P_C_L`, `AU_PI_IB`, `AU_P_IB_L` (section 5's price rows; run again on the W1
  workspace when the set holds OE2.P); then eps_s held for 8 quarters and decayed at 0.9. Token `OE2 COMP: DONE`.
- `tools/oe2_theta.py`: the formula of section 3 with `pt_e` = 1, the three labelled lines of section 6, the delta-method s.e.,
  and the no-elasticity-moves set. Reads only.
- `tools/oe2_devset.py`: turns the estimates file into the `DEV_SET` strings for D1, D2, D3, applying K2, K3, rule M and K7
  mechanically and printing each decision with its statistic. It computes the launch-neutral constants (section 3) from the window
  means in the estimates file; it never emits `au_pmne_w` for a Tier D run when the launch-gap rule excludes it; it reads OE1's form
  and pair from `evidence/OE1_probe.txt`'s last line and the date from a `break_date` line or that line's `dateA=` token, and STOPS
  if the file, the last line or a date is absent. It refuses a candidate whose self-check line
  is not PASS. D3's string is always emitted (theta and the FQ weight), with K7's t printed beside it.
- `tools/oe2_queue.sh`: the runs in the order of section 9, each `caffeinate -ims`, `pmset -g batt` checked, evidence to
  `evidence/OE2_*`; the Tier D calls copy `dev()` and `$ARMS` from `RDR/tools/rv_queue1.sh:16-18` (that `dev()` always sets
  `DEV_MCE=1`; D1 and Q4 add `DEV_REGIMES=R0`, D1 adds `DEV_SKIP_LR=1`, Q4 adds `MINI_T=400 DEV_CERTS=eps_s`, which `run_dev.sh`
  passes through to `run_mini.sh:54`), the FQ block from `:23-42` with `TH` read from `oe2_theta.py` (never typed) and both
  weights re-run on RDRL1, the pilot read from `rv_post.sh` part P2. It stops on the first missing token.
- `tools/apply_OE2.py <root>`: for OE2-W1 and the landing. The root is a required argument; with no argument it exits. Each anchor
  asserted exactly once, with a sentinel so a second run stops:
  - `auspac/blocks/imports.m`: `'au_gamma_m_ne_w', pprod('w_m_ne')*pprod('gamma_m_pne'), ...` and
    `'au_gamma_m_e_w',  pprod('w_m_e')*pprod('gamma_m_pe'));` (the I2 regression goes in the block, with a STOP assert on sign and t);
  - `auspac/blocks/prices.m`: `'au_pmne_w',     pprod('beta0_pm'), ...`;
  - `auspac/blocks/exports.m` (OE2.X only): `xt_X = [ones(numel(xt_r), 1), xt_rer(xt_r), xt_tr(xt_r), xt_D];`;
  - `auspac/blocks/feer_theta.m`: NOT edited. Its reference formula stays the source of the calibrated 0.5895 (finding 5's fix);
  - `auspac/model/apply_review_rows.m`: `assert(abs(rv4_p('au_theta_feer') - 0.5894640047284505) < 1e-9` (theta is recomputed here
    from the joint's own values with the energy pass-through at 1, because `financial.m` runs before the trade blocks; the comment
    discloses the -0.0028 against RVT4's formula), and the literal `au_feer_qm = 0.186;` in row FQ.
- Do not run `make_provenance_table.py` in any form; do not touch `archive/` or `auspac/ported/`.

## What I could not determine
- The launch values of `AU_RER_PQ_GAP` and the two import-price gaps, and the launch volume shares of the three export components
  (0.516 and 0.041 are parameters, not launch shares). The probes print them.
- Whether `dbase_updated.mat` after a full pilot equals what `exports.m`, `imports.m` and `prices.m` saw mid-pilot. The self-checks decide.
- Whether the real-wage slope in theta (-0.37, one pair on the previous record) holds on RDRL1: D3 measures it.
- Whether T4 form (p) rejects; the Tier 0 read had no trends. Whether I4 rejects in either form at free slopes.
- Whether the launch-neutral constant reproduces the pilot's re-based launch exactly (the first projection quarter reads the dbase
  target as its lag): W1 is the read of record.
- How RSH's -2.5 % export response splits between resource and other exports; whether `shock_defs.m:40`'s eps_s can be reused unchanged for the held shock; HY for any candidate.
- [resolved 2026-12-03, section 11] Whether OE1's probe prints its searched break date. It does: OE1_SPEC section 10's last line
  carries `dateA=<q>` (`build/OE1/oe1_probe.m:246`), which OE2 reads when no `break_date` line exists.
- The task brief cites 1.-544 for "world demand delivers about half the class's GDP effect"; the entry does not say that (section 8).

## 11 Verifier findings not accepted (in part); everything else in the six findings was right and is applied above
- Finding 3, "au_m_abs = 1 where the block's free estimate rejects 1". The estimate (1.097535, s.e. 0.013039) is right, but the
  block's own report says of it "THE STANDARD ERROR IS NOT A TEST (levels regression of one log I(1) series on another; printed as a
  scale, not as evidence)" (`imports_block_report.txt:34-35`), and the unit elasticity is register 1.-78's imposition. So I2 does
  not free it. The concern behind the sentence is accepted and met another way: I2 runs in OE1's step form as well, and rule M1
  drops OE2.M if the two forms disagree.
- Finding 3, "OE1's candidate form (the growth-neutral share term)". OE1_SPEC section 2 (c) is a 0/1 level step from 2022Q1, not
  a share term (its section 3 shows a share or trend term does not remove the intercept and is not growth neutral). Form (c) here is
  that step.
- Finding 4, "bands scaled by pt_ne_new/0.56". Not proportional: the first quarters are set by the short-run coefficient 0.638
  (`J:3098`), which already exceeds 0.56, and the shock decays at 0.775 against an error-correction speed of 0.157. The section 5
  bands are 0.2 to 1.0 times the proportional change. The rows, the regimes and the sign prediction are as the finding asks.
- Finding 2, "D3 is theta 0.67477". By finding 5 the live theta is 0.67195; D3 runs there and 0.67477 is a labelled control.
- Finding 1, "against the MacKinnon value for that deterministic set". MacKinnon tabulates no kinked trend; form (p)'s value is
  simulated by the probe as run. Form (n) uses MacKinnon.

### 11.1 Fix round of the build (2026-12-03, build verdict STOP; the spec edits only)
- **Section 4 I2, section 9 (OE2-P1), section 10 (`oe2_devset.py`), "What I could not determine": the break date.** These said OE1's
  last line carries no date and that only a `break_date` line could give one. That was wrong: OE1_SPEC section 10 defines
  `OE1 PROBE: DONE form=... verdict=... dateA=<q> pairA=... k10=...` and `build/OE1/oe1_probe.m:246` prints it. The build already read
  `dateA=` as the fallback (`oe2_trade_probe.m` `oe1_date`, `oe2_devset.py` `oe1_read`); the text now says so. The build finding's
  remark that "OE1's probe must print `break_date = YYYYQn`" is therefore not needed for OE2: `dateA` is the date `apply_OE1c.py --date`
  applies, so the probe, the devset and the W1 apply all use the same date.
- Nothing else in the spec changed. The other build findings (W1's form (c) branch, a void self-check stopping the queue, stale
  artefacts on a re-run, the report provenance lines) were build defects, fixed in `build/OE2/` (RUNLIST "Fix round 2026-12-03").
- Built in from the main session's PROVISIONAL DECISION on OE1 S2d (not a spec change; rule M stays mechanical): when OE1's token says
  verdict other than CANDIDATE or `k10=FIRES`, or OE1 printed `IDENTITY: STEP INSIDE THE WINDOW` (OE1_WINDOW=report), OE1's form (c) is
  for the principal, so a CONDITIONAL_OE1 OE2.M (M3: "falls if OE1's (c) form is not adopted") is FOR THE PRINCIPAL too. D2A and D2B still
  run as reads; D3, its FQ weight and the provisional W1 set leave OE2.M and OE1's pair out (D3 then sits on the rest of D2's set at that
  set's theta); the W1 command with OE2.M is printed for the principal.

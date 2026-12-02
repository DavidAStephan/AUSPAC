<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->
# Calibration sensitivity on the current build (the reviewer's request): Tier D, R0

Compiled joint **547db798bba7** (`auspac/model/consumption_joint.mod`). Every number below is a **Tier D read**: R0 only, T = 200,
no pilot, no recalibration, no re-estimation, **no re-mint** of any PAC expectation, no HY, no PF walls, no LR arms (DEV_SKIP_LR=1).
Every run printed "NOT SCOREABLE", and none of them is a landing. The class bands are **comparators, not walls** (CLAUDE.md, ruling 2026-08-18): "in/OUT" only
says where a cell sits.

## How it was run

- Command form (CWD repo root, one MATLAB at a time, in the foreground, wrapped in `caffeinate -ims`):
  `DEV_MCE=1 DEV_REGIMES=R0 DEV_SKIP_LR=1 DEV_PATHS=<sens>/RFSn_paths.txt [DEV_PATCH=<patch>] DEV_SET=... | DEV_SWEEP="set1;set2;..." zsh auspac/run_dev.sh RFSn`.
  The `DEV_MCE=1` route is the dev_panel route (`run_dev.sh` phase 2), which is needed for a sweep and a path dump. `DEV_REGIMES=R0` keeps it to R0, so **no MCE cell was run**,
  because the brief stated MCE for none of the items. The record panel (`record_547db798bba7_R200_M100_R0_all.csv`) was computed once in RFS1 with
  "edited joint 547db798bba7 (0 line(s) changed)" and cached for every later run [stated, RFS1.out]. Because of that, no patch can have entered the record panel.
- **Null control.** RFS1 variant 1 (`au_binv_k=0.750`, the live value) gave `DEV PANEL DIFF: 0 sign, 0 move, 0 peak-quarter | 195 cells (R0)` [stated].
  Its path dump matches the record to within 1e-4 [stated, RFS1_paths.txt, first two blocks]. The phase-1 null on this record,
  `research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/NULL_dev_IHEL1.out`, is also 0 of 208 cells [stated]. Every variant below
  is compared with this record's own cached panel, never with an older record.
- A cell value is the leg's **largest-absolute deviation over T = 200** and the quarter at which it occurs. On the permanent commodity arm the extremum is often a
  late level (for example Q90 for GDP), so items 7 and 8 also give the **paths at fixed quarters**, read from the DEV_PATHS dumps.
- "SIGN" flags in the run logs are mostly **extremum switches between two lobes of one path** (for example eps_g business investment, +0.84 @Q3 against
  -0.88 @Q23 in the record). Read the path before calling one of them a reversal.
- Tables: `tools/sens_table.py` (reads only), full output `evidence/sens/sens_tables_generated.md`.

| run | variants (DEV_SET / patch) | token | log (copied into evidence/sens/) |
|---|---|---|---|
| RFS1 | N `au_binv_k=0.750` (null); 1a `au_pq_ygap_sr=0.0771869639794168`; 1b `au_pq_ygap_sr=0.3087478559176672`; 1c `au_pq_ygap_sr=0.09` | DEV RFS1: DONE (454s) | DEV_RFS1_20261202_141132.log, RFS1.out, RFS1_paths.txt (record block first) |
| RFS2 | 2a `au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826,au_taylor_u_r=-0.01928458`; 2b `au_taylor_rho=0.9615,au_taylor_pi_r=0.039241704823892866,au_taylor_u_r=-0.01314082`; 3 `au_ecm_pac_pq=0.025`; 5 `au_hh_gn=0.019,au_hh_gi=0.019,au_hh_gh=0.019`; 6 `au_binv_df=0.3881` | DEV RFS2: DONE (444s) | DEV_RFS2_20261202_142013.log, RFS2.out, RFS2_paths.txt | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| RFS3 | 4a `au_binv_k=0.36`; 4b `au_binv_k=0.71`; 4c `au_binv_k=0.83`; 7a `au_pcib_theta=0` | DEV RFS3: DONE (336s) | DEV_RFS3_20261202_163104.log, RFS3.out, RFS3_paths.txt |
| RFS4 | 7b `DEV_PATCH=patches/sens_7b_mining_strip.py` (4 anchors) | DEV RFS4: DONE (84s) | DEV_RFS4_20261202_163705.log, RFS4.out, RFS4_paths.txt |
| RFS5 | 8a `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py` (2 anchors; DEV_SET `au_binv_k=0.75` is a no-op that the sweep needs); 8b the same patch + `au_beta_pcmf_com=0` | DEV RFS5: DONE (178s) | DEV_RFS5_20261202_163829.log, RFS5.out, RFS5_paths.txt |
| RFS6 | 7c `DEV_PATCH=patches/sens_7a_sbar_immediate.py` (1 anchor; DEV_SET `au_binv_k=0.75` a no-op). Its variant 2 (the patch + `au_pcib_theta=0`) was **cut off when the earlier session ended** (a partial v2 CSV, no DIFF line). It is not used and was re-run as RFS7 | variant 1 DIFF printed; no DONE | DEV_RFS6_20261202_164127.log, RFS6.out, RFS6_paths.txt (block 1 only) |
| RFS7 | 7d `DEV_PATCH=patches/sens_7a_sbar_immediate.py` + `au_pcib_theta=0` | DEV RFS7: DONE (91s) | DEV_RFS7_20261202_164539.log, RFS7.out, RFS7_paths.txt |
| RFS8 | 2c `au_taylor_rho=0.96,au_taylor_pi_r=0.04077060241443415,au_taylor_u_r=-0.0136528`; 2d `au_taylor_rho=0.96,au_taylor_pi_r=0.040731,au_taylor_u_r=-0.0273056` | DEV RFS8: DONE (174s) | DEV_RFS8_20261202_164850.log, RFS8.out, RFS8_paths.txt |

Eight Tier D runs in all, within the cap of twelve. The originals are in `~/AUSPAC_devws/auspac/ledger/logs/`. The panel-wide count per variant (all 13 R0 arms, 195 cells, ">10 %" move)
is in each run's `DEV PANEL DIFF:` line, and the tables below show the eps_i cells the brief asked for.

---

## 1. Price-demand slope `au_pq_ygap_sr` (the market VA price host)

`au_pq_ygap_sr` = 0.1543739 (`consumption_joint.mod:1799`). It multiplies AU_YHAT_NM_DEM in the market VA price host (`:2951`), and its provenance is
"0.09/w_qn_nm (ROW DH4.3: FR-BDF beta2, CALIBRATED)" (`auspac/blocks/prices_block_report.txt:89`) [stated]. It is a short-run term of the host, so
no minted loading depends on it [stated: it is not in the target or the expectation].

#### item 1: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| N null control (in-run) | `au_binv_k=0.750` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 1a au_pq_ygap_sr x0.5 | `au_pq_ygap_sr=0.0771869639794168` | -0.336 @Q11 (-4%) (in) | -0.304 @Q14 (-14%) (OUT) | -1.383 @Q15 (-3%) (in) | -0.111 @Q11 (+43%) (in) | +0.118 @Q10 (+2%) (in) | -0.871 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 1b au_pq_ygap_sr x2 | `au_pq_ygap_sr=0.3087478559176672` | -0.302 @Q9 (+7%) (in) | -0.215 @Q11 (+20%) (in) | -1.277 @Q14 (+5%) (in) | -0.351 @Q10 (-79%) (OUT) | +0.110 @Q10 (-5%) (in) | -0.862 @Q5 (+1%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 1c au_pq_ygap_sr 0.09 undivided | `au_pq_ygap_sr=0.09` | -0.333 @Q10 (-3%) (in) | -0.298 @Q14 (-11%) (in) | -1.376 @Q15 (-2%) (in) | -0.126 @Q11 (+36%) (in) | +0.118 @Q10 (+2%) (in) | -0.870 @Q6 (-0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated, numbers above]. The slope mainly moves **CPI**. The year-ended CPI trough scales with it: -0.111 at half the slope, -0.126 at the undivided 0.09,
-0.351 at double. The output and unemployment troughs move by at most 7 %. Consumption moves -14 % / +20 %, which is consistent with a real-income channel through prices [inferred].
On the class R0 CPI band [-0.15, -0.054], the record sits OUT (-0.196). Half the slope and 0.09 bring it IN. Double the slope takes it further OUT and also outside the RBA comparator
[-0.25, -0.10]. At half the slope consumption sits just outside its band (-0.304 against -0.30). Panel-wide: 63 / 71 / 55 cells move by more than 10 % [stated, RFS1.out]. The flagged
sign changes are lobe switches: eps_g business investment; eps_tot_perm year-ended CPI, where the +0.15 @Q2 impact lobe becomes the extremum at the lower slopes;
and a ±0.014 eps_wdr policy-rate cell.

## 2. Policy-rate smoothing (the rule `AU_I_GAP`, `consumption_joint.mod:2585`; `AU_I_SYS` `:2786` carries the same three parameters)

Live: `au_taylor_rho` 0.92, `au_taylor_pi_r` 0.0815412, `au_taylor_u_r` -0.0273056 (`:1467-1469`). The long-run gains are pi_r/(1-rho) = 1.0193 and
u_r/(1-rho) = -0.3413 [stated, `auspac/blocks/policy_block_report.txt:40-46`]. The block report gives the estimate without the floor quarters as **0.9435**
(s.e. 0.0200) and the full-sample estimate as **0.9600** (conditional OLS rho 0.960038, pi_r 0.040731, u-weight held at -0.027306, T 126;
`policy_block_report.txt:40,52`) [stated]. The brief's "0.9615" is **not** the block's number: 2b runs it as asked, and 2c runs the report's 0.9600.
In 2a–2c, pi_r and u_r are rescaled by (1-rho)/(1-0.92) so the live long-run gains are kept. 2d is the full-sample rule **as estimated**: the same long-run
inflation gain 1.018, and u_r held at -0.0273, which doubles the long-run unemployment gain to -0.683.

#### item 2: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 2a rho 0.9435, LR gains kept | `au_taylor_rho=0.9435,au_taylor_pi_r=0.05758847591038826,au_taylor_u_r=-0.01928458` | -0.367 @Q12 (-14%) (in) | -0.317 @Q15 (-18%) (OUT) | -1.627 @Q17 (-21%) (in) | -0.220 @Q11 (-12%) (OUT) | +0.127 @Q10 (+10%) (in) | -0.948 @Q6 (-9%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2b rho 0.9615, LR gains kept | `au_taylor_rho=0.9615,au_taylor_pi_r=0.039241704823892866,au_taylor_u_r=-0.01314082` | -0.419 @Q14 (-30%) (in) | -0.377 @Q19 (-41%) (OUT) | -1.959 @Q20 (-46%) (in) | -0.245 @Q12 (-25%) (OUT) | +0.138 @Q11 (+19%) (OUT) | -1.029 @Q7 (-19%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2c rho 0.9600 (block report), LR gains kept | `au_taylor_rho=0.96,au_taylor_pi_r=0.04077060241443415,au_taylor_u_r=-0.0136528` | -0.414 @Q14 (-28%) (in) | -0.371 @Q18 (-38%) (OUT) | -1.925 @Q19 (-43%) (in) | -0.243 @Q12 (-24%) (OUT) | +0.137 @Q11 (+18%) (OUT) | -1.021 @Q7 (-18%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 2d rho 0.9600 as estimated (pi_r 0.040731, u_r held) | `au_taylor_rho=0.96,au_taylor_pi_r=0.040731,au_taylor_u_r=-0.0273056` | -0.405 @Q13 (-25%) (in) | -0.357 @Q17 (-33%) (OUT) | -1.847 @Q18 (-37%) (in) | -0.240 @Q12 (-22%) (OUT) | +0.136 @Q11 (+17%) (OUT) | -1.015 @Q7 (-17%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated]. eps_i is a one-quarter innovation to the rule, and the panel holds the record's impulse (the policy rate is +1.000 at Q1 in every variant).
Higher smoothing therefore makes the **rate path itself more persistent**. The annual policy rate is 0.48 at Q8 and 0.10 at Q16 in the record, 0.61 / 0.25 at 0.9435, 0.71 / 0.40 at 0.9600,
and 0.72 / 0.41 at 0.9615 [stated, RFS2_paths.txt, RFS8_paths.txt]. The responses scale with that path: the GDP trough runs -0.324 → -0.367 → -0.414 / -0.419, and
the year-ended CPI trough -0.196 → -0.220 → -0.243 / -0.245, inside the RBA comparator and outside the class R0 band throughout. Unemployment goes above the R0 band top
(0.129) at 0.96. 2d is a little milder than 2c, because the stronger unemployment response leans against the slack. 2c and 2b differ by at most 2 %, so the 0.9600/0.9615
difference does not matter. Caveat [inferred]: R0's PAC expectations are minted from the belief companion. Tier D does not re-mint, so any part of those loadings that
embeds the policy rule keeps the 0.92 rule.

## 3. Market VA price host error-correction speed `au_ecm_pac_pq` at the native 0.025

Live 0.05 (`:1754`), imposed at FR-BDF's beta0 (R425). The native NLS estimate is 0.025096 (s.e. 0.010129, t against the anchor -2.46, T 121;
`prices_block_report.txt:85,250,254`) [stated]. Host `:2951`.

#### item 3: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 3 au_ecm_pac_pq 0.025 (native) | `au_ecm_pac_pq=0.025` | -0.322 @Q10 (+0%) (in) | -0.262 @Q12 (+2%) (in) | -1.337 @Q15 (+1%) (in) | -0.219 @Q12 (-12%) (OUT) | +0.115 @Q10 (-0%) (in) | -0.866 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated]. On eps_i only the **CPI trough moves** (-0.196 → -0.219, -12 %), while GDP, consumption, investment, unemployment and the RER move by at most 2 %. Panel-wide 33 cells move by more than 10 %.
There are 3 sign flags: an eps_s consumption lobe switch, an eps_s government-consumption cell (±0.02), and the eps_wdr CPI (±0.016) [stated, RFS2.out].
**No-re-mint caveat [stated/inferred]:** Tier D changes only the host's own coefficient. The minted expectation terms (`pe_pq_o`, `pe_pq_hat`) and the host's
growth-neutrality correction keep the values minted at speed 0.05 [inferred: Tier D never re-mints]. Also, `au_pq_rer` is a fixed number, 0.0012999612 (`:1796`), built as
theta_rer × 0.05 / b0_pQ (`prices_block_report.txt:760`). At 0.025 the long-run loading of the target on the exchange rate, au_pq_rer/au_ecm_pac_pq, therefore **doubles from
0.026 to 0.052** [stated arithmetic]. A clean read of the native speed needs a re-mint and a re-derived au_pq_rer, which is a screen or pilot job, not Tier D.

## 4. Business-investment stock-gap loading `au_binv_k` at 0.36, 0.71, 0.83 (a read, not a re-decision; ruled 0.75, R499)

Live 0.75 (`:2441`; its comment reads: "the data's point 0.36, s.e. 0.46: not identified; forward walls W2 and W3e fail at that point") [stated].

#### item 4: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 4a au_binv_k 0.36 | `au_binv_k=0.36` | -0.301 @Q10 (+7%) (in) | -0.260 @Q13 (+3%) (in) | -1.039 @Q14 (+23%) (in) | -0.187 @Q11 (+5%) (OUT) | +0.110 @Q10 (-5%) (OUT) | -0.867 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 4b au_binv_k 0.71 | `au_binv_k=0.71` | -0.321 @Q10 (+1%) (in) | -0.267 @Q13 (+0%) (in) | -1.313 @Q15 (+2%) (in) | -0.195 @Q11 (+0%) (OUT) | +0.115 @Q10 (-0%) (in) | -0.866 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)
| 4c au_binv_k 0.83 | `au_binv_k=0.83` | -0.328 @Q10 (-1%) (in) | -0.270 @Q13 (-1%) (in) | -1.407 @Q15 (-5%) (in) | -0.198 @Q11 (-1%) (OUT) | +0.117 @Q10 (+1%) (in) | -0.866 @Q6 (+0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated]. Across the walls' window (0.71 to 0.83) the eps_i cells move by at most 5 %, and panel-wide 0 cells move by more than 10 % (2 and 1 peak-quarter shifts).
At the data's point 0.36 the business-investment trough is 23 % shallower (-1.039), GDP 7 % (-0.301), and unemployment 0.10999, just below the R0 band floor 0.110.
Panel-wide 41 cells move, and there are 3 sign flags (lobe switches and cells of 0.02 or less). Caveats: Tier D cannot see the forward walls (W2, W3e) that rule
0.36 out. Any loading of the business-investment expectation on the q gap keeps its minted value [inferred: no re-mint].

## 5. The three household stock propensities doubled together

`au_hh_gn`, `au_hh_gi`, `au_hh_gh` = 0.0095 each (`:2448-2450`: liquid net, illiquid financial and housing; all calibrated, and the RBA state-panel 0.035 / 0.024
"fails wall W3e") [stated] → 0.019 each.

#### item 5: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 5 hh stock propensities x2 | `au_hh_gn=0.019,au_hh_gi=0.019,au_hh_gh=0.019` | -0.357 @Q10 (-11%) (in) | -0.357 @Q13 (-33%) (OUT) | -1.358 @Q15 (-1%) (in) | -0.214 @Q11 (-9%) (OUT) | +0.127 @Q10 (+10%) (in) | -0.866 @Q6 (+0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated]. Consumption is the leg that moves: the trough runs -0.268 → -0.357 (-33 %), outside the R0 band [-0.30, -0.152]. GDP moves -11 %, CPI -9 % and
unemployment +10 %. Investment and the RER do not move. Panel-wide 16 cells move, with 0 sign flags. Caveats: the consumption expectation keeps its minted loadings
[inferred]. The LR arms were not run (DEV_SKIP_LR=1). A household-stock change owes the full 18-arm R0 LR read and the forward W3e wall before anything else is said about it.

## 6. Contemporaneous demand accelerator in business investment halved

`au_binv_df` 0.7762 → 0.3881 (`:1512`). It multiplies AU_DF_G (`:2705`), the current-quarter growth of private and public final demand plus exports, net of
trend (`:2732`). The native estimate is 0.789, s.e. 0.238, not distinguishable from 0.7762 (`business_inv_block_report.txt:21,34,37`) [stated]. It is a short-run term, so there is no mint
issue.

#### item 6: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 6 au_binv_df halved | `au_binv_df=0.3881` | -0.319 @Q10 (+1%) (in) | -0.266 @Q13 (+1%) (in) | -1.323 @Q15 (+2%) (in) | -0.194 @Q11 (+1%) (OUT) | +0.114 @Q10 (-1%) (in) | -0.867 @Q6 (-0%) (in) | [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].


Reading [stated]. The monetary arm is insensitive: every eps_i cell moves by at most 2 %. Panel-wide 4 cells move by more than 10 %, with 1 sign flag. On eps_c, business investment's
+0.70 @Q3 accelerator lobe halves, so the later -0.40 @Q19 lobe becomes the extremum. The accelerator matters for demand shocks, not for the policy shock.

## 7. Permanent commodity arm (eps_tot_perm): the exchange-rate leg and the mining split

The equilibrium real exchange rate `AU_S_BAR` (`:2774`) has two commodity parts. The **immediate** part is -100·au_theta_rer_com·(AU_PCOM_BAR-au_pcom_norm), and the
**slow** part is -100·au_pcib_theta·AU_PCIB_L, where AU_PCIB_L (`:2801`) is the slow filter of AU_PCDV_L (`:2804`), the cumulated change of AU_PCOM_BAR [stated].
- 7a: the **slow part off** (`au_pcib_theta=0`, live 0.185552 `:2416`, calibrated on R0's internal balance, R479) [stated]. This is the brief's item (a).
- 7b: **mining investment's response to the commodity price off** (patch `sens_7b_mining_strip.py`). The mining target's cash flow (`:2612`), the host's short-run
  term (`:2606`) and the expectation (`:2603`) read the AUD commodity price net of the permanent step and of its S_BAR offset. The induced moves of the
  exchange-rate gap and the trade terms still reach it. This is the brief's item (b).
- 7c (an extra, to complete the exchange-rate leg): the **immediate part off**. The patch subtracts AU_PCDV_L inside that term only, so the no-shock path is unchanged.
- 7d: **both parts off** (7c + 7a) = the whole commodity leg of the equilibrium exchange rate.
Each patch subtracts AU_PCDV_L or AU_PCIB_L, which are identically zero unless AU_PCOM_BAR moves [stated: `:2801`, `:2804`, and their residual is the only other driver].
The eps_i cells are therefore unchanged in every item-7 variant [stated, tables below].

#### item 7: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 7a S_BAR slow commodity part off | `au_pcib_theta=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7b mining inv. direct commodity response off | `DEV_PATCH=patches/sens_7b_mining_strip.py` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7c S_BAR immediate commodity part off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py (DEV_SET au_binv_k=0.75, a no-op)` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 7d S_BAR both commodity parts off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py + au_pcib_theta=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 7: eps_tot_perm (+10 % permanent commodity price), R0 extrema over T=200

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | policy_rate_ann_pp | exports_pct | imports_pct | unemployment_rate_pp | real_exchange_rate_pct | dwelling_investment_pct |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | +0.514 @Q90 (OUT) | +1.015 @Q117 (in) | +2.419 @Q36 (in) | -0.208 @Q11 (OUT) | -0.169 @Q18 (OUT) | +1.092 @Q80  | +2.559 @Q117  | +0.097 @Q10  | -4.011 @Q126 (OUT) | +0.221 @Q21  |
| 7a S_BAR slow commodity part off | `au_pcib_theta=0` | +0.802 @Q90 (+56%) (OUT) | +1.013 @Q118 (-0%) (in) | +2.649 @Q35 (+10%) (in) | +0.163 @Q2 (+178%) (OUT) | +0.199 @Q122 (+218%) (in) | +1.917 @Q87 (+76%)  | +2.171 @Q116 (-15%)  | -0.083 @Q141 (-185%)  | -2.450 @Q126 (+39%) (OUT) | -0.157 @Q65 (-171%)  |
| 7b mining inv. direct commodity response off | `DEV_PATCH=patches/sens_7b_mining_strip.py` | -0.359 @Q10 (-170%) (OUT) | +0.656 @Q124 (-35%) (in) | +0.631 @Q48 (-74%) (in) | -0.290 @Q11 (-39%) (OUT) | -0.279 @Q20 (-65%) (OUT) | -0.805 @Q160 (-174%)  | +1.647 @Q125 (-36%)  | +0.148 @Q10 (+52%)  | -3.709 @Q128 (+8%) (OUT) | +0.350 @Q22 (+58%)  |
| 7c S_BAR immediate commodity part off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py (DEV_SET au_binv_k=0.75, a no-op)` | +0.766 @Q87 (+49%) (OUT) | +0.965 @Q119 (-5%) (in) | +2.376 @Q34 (-2%) (in) | +0.292 @Q4 (+240%) (OUT) | +0.203 @Q125 (+220%) (in) | +1.889 @Q80 (+73%)  | +1.991 @Q124 (-22%)  | -0.085 @Q139 (-187%)  | -2.171 @Q132 (+46%) (OUT) | -0.143 @Q12 (-165%)  |
| 7d S_BAR both commodity parts off | `DEV_PATCH=patches/sens_7a_sbar_immediate.py + au_pcib_theta=0` | +1.059 @Q87 (+106%) (OUT) | +0.975 @Q121 (-4%) (in) | +2.616 @Q34 (+8%) (in) | +0.314 @Q4 (+251%) (OUT) | +0.395 @Q132 (+334%) (in) | +2.713 @Q87 (+148%)  | +1.613 @Q127 (-37%)  | -0.167 @Q160 (-272%)  | -0.616 @Q135 (+85%) (OUT) | -0.282 @Q48 (-227%)  |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [0.33, 0.35]; consumption_pct [0.24, NA]; business_investment_pct [0.37, 3.0]; cpi_inflation_yy_pp [0.01, 0.1]; policy_rate_ann_pp [0.12, NA]; exports_pct none; imports_pct none; unemployment_rate_pp none; real_exchange_rate_pct [-1.5, -1.0]; dwelling_investment_pct none


**GDP contributions on eps_tot_perm (one-at-a-time: record minus variant), from the paths** [stated arithmetic on RFS1/3/4/6/7_paths.txt]:

| GDP % | Q8 | Q20 | Q40 | Q80 |
|---|---|---|---|---|
| record | -0.230 | -0.043 | +0.257 | +0.508 |
| mining-investment response (record − 7b) | +0.117 | +0.243 | +0.470 | +0.624 |
| exchange-rate leg, slow part (record − 7a) | -0.073 | -0.161 | -0.234 | -0.287 |
| exchange-rate leg, immediate part (record − 7c) | -0.311 | -0.250 | -0.268 | -0.255 |
| exchange-rate leg, both (record − 7d) | -0.384 | -0.411 | -0.504 | -0.547 |
| remainder (record − mining − both legs) | +0.037 | +0.125 | +0.291 | +0.431 |

The two exchange-rate parts add up: 7a + 7c = -0.384 / -0.411 / -0.502 / -0.542 against 7d's -0.384 / -0.411 / -0.504 / -0.547. The mining and
exchange-rate contributions are measured **one at a time**, so their interaction is not measured. The remainder is not a channel: it is what is left
(the income and consumption effects of the terms-of-trade gain, government spending, and so on) [inferred].

Reading. The industry split, through mining investment, is what makes the commodity gain **expansionary**. Without it GDP is **negative throughout**:
-0.359 at the Q10 trough and still -0.116 at Q80, exports -0.79 at Q80, and business investment +0.63 at the extremum instead of +2.42 [stated].
The exchange-rate leg costs about 0.4 to 0.55 pp of GDP at every horizon. The **immediate part sets the impact appreciation**: the real exchange rate is -2.25 % at Q1 in the record
and -0.10 % with that part off. The **slow part sets the later drift**: with both off the RER reaches only -0.58 % by Q80, against -3.97 % in the record [stated]. Without the leg, R0
does **not** return to internal balance on this arm. In 7d unemployment is -0.157 pp at Q80 and still falling, year-ended CPI is +0.169 pp at Q80, and the policy rate is +0.38 pp and rising [stated, path tables].
So the leg is part of how the arm closes (consistent with au_pcib_theta being calibrated on R0's internal balance, R479), not an optional amplifier. 7a, 7c and 7d are therefore
contribution reads, **not alternative equilibria** [inferred].
Bands (comparators): the record's RER extremum -4.01 sits OUT of [-1.5, -1.0] on the large side. 7d (-0.62) sits OUT on the small side, and 7a and 7c (-2.45, -2.17) stay OUT on the large side.
GDP's [0.33, 0.35] row is a **temporary**-shock comparator against AUSPAC's permanent arm (the band file says so), so no variant's late extremum is comparable to it.

## 8. Oil and fuel decoupled from the bulk commodity index on the commodity arm

`AU_P_OIL_USD_L` (`:2690`) moves one for one with ΔAU_PCOM_L (a hard-coded 100·, no parameter), and `AU_P_FUEL_USD_L` (`:2693`) moves with au_beta_fp of it [stated].
Patch `sens_8_oil_fuel_decouple.py` subtracts ΔAU_PCDV_L in both, so the permanent step no longer reaches oil or fuel (8a). 8b also switches off the third commodity
link into import prices: the foreign manufactures price, `au_beta_pcmf_com` on the lagged ΔAU_PCOM_L in `AU_PCM_F_L` (`:2696`).

#### item 8: eps_i (+100 bp, one quarter), R0 extrema over T=200 (value @quarter; change vs record; class band in/OUT)

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | unemployment_rate_pp | real_exchange_rate_pct |
|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | -0.324 @Q10 (in) | -0.268 @Q13 (in) | -1.345 @Q15 (in) | -0.196 @Q11 (OUT) | +0.116 @Q10 (in) | -0.866 @Q6 (in) |
| 8a oil + fuel decoupled from PCOM step | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py (DEV_SET au_binv_k=0.75, a no-op)` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |
| 8b 8a + foreign manuf. price link off | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py + au_beta_pcmf_com=0` | -0.324 @Q10 (+0%) (in) | -0.268 @Q13 (+0%) (in) | -1.345 @Q15 (-0%) (in) | -0.196 @Q11 (+0%) (OUT) | +0.116 @Q10 (+0%) (in) | -0.866 @Q6 (+0%) (in) |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [-0.68, -0.147]; consumption_pct [-0.30, -0.152]; business_investment_pct [-3.3, -0.667]; cpi_inflation_yy_pp [-0.15, -0.054]; unemployment_rate_pp [0.110, 0.129]; real_exchange_rate_pct [-1.73, -0.399]
; RBA year-ended CPI comparator per +100 bp [-0.25, -0.10].

#### item 8: eps_tot_perm (+10 % permanent commodity price), R0 extrema over T=200

| variant | DEV_SET / patch | gdp_pct | consumption_pct | business_investment_pct | cpi_inflation_yy_pp | policy_rate_ann_pp | exports_pct | imports_pct | unemployment_rate_pp | real_exchange_rate_pct | dwelling_investment_pct |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **record 547db798bba7** | -- | +0.514 @Q90 (OUT) | +1.015 @Q117 (in) | +2.419 @Q36 (in) | -0.208 @Q11 (OUT) | -0.169 @Q18 (OUT) | +1.092 @Q80  | +2.559 @Q117  | +0.097 @Q10  | -4.011 @Q126 (OUT) | +0.221 @Q21  |
| 8a oil + fuel decoupled from PCOM step | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py (DEV_SET au_binv_k=0.75, a no-op)` | +0.568 @Q92 (+11%) (OUT) | +1.224 @Q119 (+21%) (in) | +2.504 @Q35 (+4%) (in) | -0.212 @Q11 (-2%) (OUT) | -0.193 @Q17 (-14%) (OUT) | +1.082 @Q79 (-1%)  | +2.855 @Q122 (+12%)  | +0.097 @Q10 (-0%)  | -4.030 @Q125 (-0%) (OUT) | +0.245 @Q20 (+11%)  |
| 8b 8a + foreign manuf. price link off | `DEV_PATCH=patches/sens_8_oil_fuel_decouple.py + au_beta_pcmf_com=0` | +0.568 @Q92 (+11%) (OUT) | +1.224 @Q119 (+21%) (in) | +2.504 @Q35 (+4%) (in) | -0.212 @Q11 (-2%) (OUT) | -0.193 @Q17 (-14%) (OUT) | +1.082 @Q79 (-1%)  | +2.855 @Q122 (+12%)  | +0.097 @Q10 (-0%)  | -4.030 @Q125 (-0%) (OUT) | +0.245 @Q20 (+11%)  |

Class bands used (R0 #REGIME row where one exists, else the generic row): gdp_pct [0.33, 0.35]; consumption_pct [0.24, NA]; business_investment_pct [0.37, 3.0]; cpi_inflation_yy_pp [0.01, 0.1]; policy_rate_ann_pp [0.12, NA]; exports_pct none; imports_pct none; unemployment_rate_pp none; real_exchange_rate_pct [-1.5, -1.0]; dwelling_investment_pct none


**CPI on eps_tot_perm, with and without the oil and fuel import-price channel** [stated, RFS1/RFS5 paths]:

| pp | Q1 qtr | Q1 y/y | Q4 y/y | Q8 y/y | Q12 y/y | Q20 y/y | Q80 y/y |
|---|---|---|---|---|---|---|---|
| record (with) | +0.142 | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 | +0.005 |
| 8a (without oil and fuel) | -0.070 | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 | +0.010 |
| oil and fuel contribution | +0.212 | +0.212 | +0.260 | +0.005 | +0.004 | -0.001 | -0.005 |

Reading [stated]. The oil and fuel pass-through is the **whole positive CPI impact** of the commodity arm: +0.21 pp q/q at Q1 and +0.26 pp year-ended at Q4. Without it, CPI
falls from Q1 on the appreciation. After the first year the two paths coincide within 0.005 pp, and the trough (-0.21 @Q11) is the same. Decoupling raises GDP by
about 11 % and consumption by about 21 % at their late extrema; the lower fuel prices act as a real-income gain [inferred]. On the comparator band [0.01, 0.1] (AGREE+),
the record's extremum is the trough, so it sits OUT, and its Q1 impact (+0.142) sits above the band top. Without the channel the impact is negative.

**8b is byte-identical to 8a** (`cmp` of the two variant CSVs) [stated]. `au_beta_pcmf_com` reaches no panel cell, because `AU_PCM_F_L` cancels out of the AUD import price.
`AU_E_L` subtracts ΔAU_PCM_F_L (`:3086`), and `AU_PCM_AUD_L = AU_E_L + AU_PCM_F_L` (`:3089`). The only other reader of `AU_E_L` is `AU_PI_AU_TRAD` (`:3053`), which feeds only
the split `AU_PI_AU_NONTRAD` (`:3056`) [stated by grep; that no panel leg reads them is shown by the identical cells]. **A pointer for the triage:** if the paper describes a
foreign-manufactures-price channel from commodity prices into import prices, the model does not carry it to any published leg. On this build the commodity arm's
import-price channel is oil and fuel only.

---

## Things to carry to the triage

1. The **price-demand slope is the one calibration that moves the headline monetary CPI cell a great deal**: the R0 year-ended trough runs from -0.111 to -0.351 against the record's -0.196. FR-BDF's undivided 0.09 puts the R0 CPI trough inside the class
   band. The other items move eps_i CPI by at most 25 %.
2. **Policy smoothing**: at the block's own estimates (0.9435, 0.96) the monetary responses deepen by 14 % to 30 %, because the rate path is more persistent. The brief's 0.9615 does not
   appear in the block report, which gives 0.9600.
3. **Native price EC speed**: the read changes eps_i CPI by -12 %. It is not clean, because au_pq_rer is a fixed number, so the long-run RER loading doubles, and because the minted terms keep speed 0.05.
4. **au_binv_k**: insensitive across 0.71 to 0.83. At 0.36, business investment is 23 % shallower.
5. **Household propensities x2**: consumption -33 %, outside the R0 band. LR and W3e not read.
6. **The demand accelerator** does not matter for eps_i.
7. **Commodity arm**: mining investment is what turns the arm expansionary (+0.62 pp of GDP at Q80). The equilibrium-exchange-rate leg takes back about 0.4 to 0.55 pp. Its immediate part
   sets the impact appreciation and its slow part the later drift, and without it R0 does not return to internal balance.
8. **Import prices**: oil and fuel carry the whole positive CPI impact. The foreign-manufactures commodity link `au_beta_pcmf_com` is **inert** by construction (`:3086`, `:3089`).

---

## Appendix: eps_tot_perm paths at fixed quarters (R0), from the DEV_PATHS dumps


**eps_tot_perm gdp_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.017 | -0.125 | -0.230 | -0.203 | -0.043 | +0.257 | +0.508 |
| null N | +0.017 | -0.125 | -0.230 | -0.203 | -0.043 | +0.257 | +0.508 |
| 7a slow off | +0.019 | -0.101 | -0.157 | -0.090 | +0.118 | +0.491 | +0.795 |
| 7b mining off | -0.030 | -0.222 | -0.347 | -0.353 | -0.286 | -0.213 | -0.116 |
| 7c immediate off | +0.060 | +0.098 | +0.081 | +0.092 | +0.207 | +0.525 | +0.763 |
| 7d both off | +0.062 | +0.122 | +0.154 | +0.205 | +0.368 | +0.761 | +1.055 |
| 8a oil+fuel | +0.017 | -0.123 | -0.224 | -0.190 | -0.021 | +0.294 | +0.560 |
| 8b 8a+manuf | +0.017 | -0.123 | -0.224 | -0.190 | -0.021 | +0.294 | +0.560 |

**eps_tot_perm business_investment_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.445 | +0.814 | +1.111 | +1.400 | +1.971 | +2.399 | +1.627 |
| null N | +0.445 | +0.814 | +1.111 | +1.400 | +1.971 | +2.399 | +1.627 |
| 7a slow off | +0.452 | +0.856 | +1.214 | +1.564 | +2.201 | +2.623 | +1.696 |
| 7b mining off | -0.020 | -0.078 | -0.130 | -0.087 | +0.217 | +0.620 | +0.565 |
| 7c immediate off | +0.594 | +1.080 | +1.457 | +1.734 | +2.118 | +2.338 | +1.461 |
| 7d both off | +0.601 | +1.122 | +1.561 | +1.899 | +2.353 | +2.571 | +1.534 |
| 8a oil+fuel | +0.445 | +0.839 | +1.165 | +1.477 | +2.066 | +2.481 | +1.713 |
| 8b 8a+manuf | +0.445 | +0.839 | +1.165 | +1.477 | +2.066 | +2.481 | +1.713 |

**eps_tot_perm consumption_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.001 | -0.017 | -0.050 | -0.042 | +0.086 | +0.401 | +0.901 |
| null N | +0.001 | -0.017 | -0.050 | -0.042 | +0.086 | +0.401 | +0.901 |
| 7a slow off | +0.001 | -0.016 | -0.038 | -0.018 | +0.122 | +0.439 | +0.905 |
| 7b mining off | -0.002 | -0.046 | -0.097 | -0.098 | +0.015 | +0.273 | +0.591 |
| 7c immediate off | +0.004 | +0.006 | +0.022 | +0.036 | +0.131 | +0.420 | +0.848 |
| 7d both off | +0.005 | +0.008 | +0.034 | +0.061 | +0.167 | +0.461 | +0.861 |
| 8a oil+fuel | +0.001 | +0.013 | -0.012 | +0.011 | +0.171 | +0.546 | +1.096 |
| 8b 8a+manuf | +0.001 | +0.013 | -0.012 | +0.011 | +0.171 | +0.546 | +1.096 |

**eps_tot_perm exports_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -0.145 | -0.284 | -0.394 | -0.399 | -0.213 | +0.501 | +1.092 |
| null N | -0.145 | -0.284 | -0.394 | -0.399 | -0.213 | +0.501 | +1.092 |
| 7a slow off | -0.139 | -0.253 | -0.318 | -0.275 | +0.010 | +0.974 | +1.903 |
| 7b mining off | -0.137 | -0.265 | -0.397 | -0.485 | -0.596 | -0.740 | -0.786 |
| 7c immediate off | -0.017 | -0.059 | -0.081 | -0.027 | +0.249 | +1.158 | +1.889 |
| 7d both off | -0.011 | -0.028 | -0.005 | +0.097 | +0.473 | +1.631 | +2.698 |
| 8a oil+fuel | -0.146 | -0.281 | -0.386 | -0.389 | -0.204 | +0.504 | +1.082 |
| 8b 8a+manuf | -0.146 | -0.281 | -0.386 | -0.389 | -0.204 | +0.504 | +1.082 |

**eps_tot_perm real_exchange_rate_pct, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -2.248 | -2.561 | -2.830 | -2.971 | -3.175 | -3.690 | -3.969 |
| null N | -2.248 | -2.561 | -2.830 | -2.971 | -3.175 | -3.690 | -3.969 |
| 7a slow off | -2.144 | -2.181 | -2.160 | -2.092 | -2.042 | -2.272 | -2.423 |
| 7b mining off | -2.248 | -2.554 | -2.788 | -2.884 | -3.020 | -3.448 | -3.676 |
| 7c immediate off | -0.100 | -0.449 | -0.805 | -1.066 | -1.396 | -1.862 | -2.125 |
| 7d both off | +0.004 | -0.069 | -0.136 | -0.187 | -0.263 | -0.446 | -0.583 |
| 8a oil+fuel | -2.252 | -2.501 | -2.749 | -2.898 | -3.134 | -3.689 | -3.986 |
| 8b 8a+manuf | -2.252 | -2.501 | -2.749 | -2.898 | -3.134 | -3.689 | -3.986 |

**eps_tot_perm cpi_inflation_yy_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 | -0.023 | +0.005 |
| null N | +0.142 | +0.110 | -0.177 | -0.206 | -0.101 | -0.023 | +0.005 |
| 7a slow off | +0.145 | +0.133 | -0.123 | -0.120 | +0.008 | +0.072 | +0.087 |
| 7b mining off | +0.139 | +0.069 | -0.257 | -0.287 | -0.176 | -0.103 | -0.077 |
| 7c immediate off | +0.212 | +0.292 | +0.055 | +0.029 | +0.020 | +0.068 | +0.085 |
| 7d both off | +0.216 | +0.314 | +0.109 | +0.116 | +0.129 | +0.164 | +0.169 |
| 8a oil+fuel | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 | -0.020 | +0.010 |
| 8b 8a+manuf | -0.070 | -0.150 | -0.182 | -0.210 | -0.100 | -0.020 | +0.010 |

**eps_tot_perm cpi_inflation_qtr_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.142 | -0.028 | -0.051 | -0.049 | -0.020 | -0.006 | +0.001 |
| null N | +0.142 | -0.028 | -0.051 | -0.049 | -0.020 | -0.006 | +0.001 |
| 7a slow off | +0.145 | -0.020 | -0.034 | -0.025 | +0.007 | +0.018 | +0.022 |
| 7b mining off | +0.139 | -0.044 | -0.072 | -0.069 | -0.039 | -0.026 | -0.019 |
| 7c immediate off | +0.212 | +0.015 | +0.012 | +0.005 | +0.006 | +0.017 | +0.021 |
| 7d both off | +0.216 | +0.023 | +0.029 | +0.029 | +0.034 | +0.041 | +0.042 |
| 8a oil+fuel | -0.070 | -0.029 | -0.052 | -0.050 | -0.020 | -0.005 | +0.003 |
| 8b 8a+manuf | -0.070 | -0.029 | -0.052 | -0.050 | -0.020 | -0.005 | +0.003 |

**eps_tot_perm unemployment_rate_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | -0.007 | +0.011 | +0.088 | +0.087 | +0.019 | +0.009 | -0.002 |
| null N | -0.007 | +0.011 | +0.088 | +0.087 | +0.019 | +0.009 | -0.002 |
| 7a slow off | -0.007 | +0.006 | +0.063 | +0.044 | -0.033 | -0.056 | -0.077 |
| 7b mining off | +0.003 | +0.053 | +0.140 | +0.136 | +0.078 | +0.081 | +0.078 |
| 7c immediate off | -0.012 | -0.047 | -0.044 | -0.027 | -0.043 | -0.068 | -0.080 |
| 7d both off | -0.012 | -0.053 | -0.069 | -0.069 | -0.095 | -0.133 | -0.157 |
| 8a oil+fuel | -0.007 | +0.011 | +0.089 | +0.086 | +0.017 | +0.005 | -0.006 |
| 8b 8a+manuf | -0.007 | +0.011 | +0.089 | +0.086 | +0.017 | +0.005 | -0.006 |

**eps_tot_perm policy_rate_ann_pp, path** (R0)

| variant | Q1 | Q4 | Q8 | Q12 | Q20 | Q40 | Q80 |
|---|---|---|---|---|---|---|---|
| record | +0.000 | +0.040 | -0.034 | -0.121 | -0.165 | -0.066 | -0.002 |
| null N | +0.000 | +0.040 | -0.034 | -0.121 | -0.165 | -0.066 | -0.002 |
| 7a slow off | +0.000 | +0.044 | -0.013 | -0.070 | -0.053 | +0.102 | +0.185 |
| 7b mining off | +0.000 | +0.025 | -0.085 | -0.201 | -0.279 | -0.228 | -0.191 |
| 7c immediate off | +0.000 | +0.086 | +0.098 | +0.094 | +0.077 | +0.133 | +0.188 |
| 7d both off | +0.000 | +0.091 | +0.120 | +0.146 | +0.189 | +0.302 | +0.377 |
| 8a oil+fuel | +0.000 | -0.033 | -0.088 | -0.161 | -0.183 | -0.064 | +0.009 |
| 8b 8a+manuf | +0.000 | -0.033 | -0.088 | -0.161 | -0.183 | -0.064 | +0.009 |

<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: bf1ff92 | flags:  | written: 2026-12-03 -->
# BV3 STAGE SPEC: native adjustment speeds, host by host (programme OB, register §1.-1238)

Base: the record b7e77fdc54fb (light RDRL1), or the same record with row BV2's re-mint applied in the workspace (section 5.5). Every value below is from `python3 auspac/aux/model_facts.py <name>` (FRESH on 2026-12-03) or from the artefact cited beside it. Marks: [stated] = read in code or an artefact, file:line given; [inferred] = my reasoning.

**Headline for the reader who stops here.** By the adoption rule's clause 1 (an estimate in the block's frame, significant against zero), the evidence on disk leaves ONE host with a significant native speed that differs from the carried value: the value-added price (0.0238, t 2.72; t against the carried 0.05 is -3.00). It has already failed W3e at 0.0251 (D12). Business investment's 0.052 has t 1.92 against zero and was read only JOINTLY with the price speed, with its lag held (a mixture of fits). The hours sets fail the set rule on both samples. Consumption has no estimator in its block. Mining and public consumption are degenerate. Exports and imports already ship their own estimates. So this row is mostly a probe (two cheap runs) that decides mechanically which workspace-pilot reads are owed; I expect one to three reads, and I expect few or no adoptions. [inferred]

## 1 Object

Nine equations carry an error-correction speed. All hosts are in log (FRACTION) units; a speed is a pure number per quarter.

| # | host | equation (`auspac/model/consumption_joint.mod`) | speed, compiled | lag(s), compiled | set in |
|---|---|---|---|---|---|
| 1 | consumption `AU_HH_COR` | :2510 | `au_ecm_pac_consumption` 0.12 (:1376) | `au_hh_cor_pac_L1` 0.01 | `auspac/blocks/consumption.m:94`, `:1087` |
| 2 | business investment `AU_IB_NM` | :2705 | `au_ecm_pac_binv` 0.07 (:1517) | `au_ib_nm_pac_L1` 0.33, `au_ib_nm_pac_L2` 0.11; `au_binv_df` 0.7762 | `business_inv.m:303-305`, `port_ok` `:317` |
| 3 | dwellings `AU_IH` | :2882 | `au_ecm_pac_ih` 0.15 (:1624) | `au_ih_pac_L1` 0.20; `au_ih_dy` 0 | `dwelling.m:472-476` |
| 4 | mining investment `AU_IB_M` | :2606 | `au_ecm_pac_mining` 0.03 (:1476) | `au_ib_m_pac_L1` 0.1969; `au_ib_m_pcom_sr` 0.3153; `au_ib_m_kgap` 0.0550 | `mining.m:476-490` (`AUSPAC_MK`) |
| 5 | market hours `AU_L_MKT` | :2921 | `au_ecm_pac_l` 0.30 (:1687) | `au_l_pac_L1` 0.40, `L2` -0.0048, `L3` 0.0201; `au_l_dy` 0.2314; `au_l_ygap_sr` -0.0396 | `employment.m:219-257` (`AUSPAC_LK`) |
| 6 | value-added price `AU_PQ_NM` | :2951 | `au_ecm_pac_pq` 0.05 (:1754) | `au_pq_pac_L1` 0.5943; `au_pq_ulc_sr` 0; `au_pq_ygap_sr` 0.09 | `prices.m:57`, `:2292` |
| 7 | non-resource exports `AU_X_NR` | :3173 | `au_ecm_pac_x` 0.1853 (:1886) | `au_x_pac_L1` -0.2213; `au_x_do` 0.3007 | `exports.m:218-229` (`AUSPAC_XK`) |
| 8 | imports `AU_M` | :3224 | `au_ecm_pac_m` 0.1515 (:1917) | `au_m_pac_L1` 0.1455 | `imports.m:110`, `:215-223` |
| 9 | public consumption `AU_G` | :3245 | `au_ecm_pac_g` 0.05 (:1966) | `au_g_pac_L1` 0 | `fiscal.m:1170` |

Hosts 1 to 6 are PAC hosts with a minted expectation. Each speed feeds, leg by leg:
- **The h vector** (`h_pac_consumption_*` 76 parameters, `h_pac_binv_*` 38, `h_pac_ih_*` 38, `h_pac_l_*` 38, `h_pac_pq_*` 40, mining `h_pac_*` 6) and **the growth-neutrality correction** (`pac_consumption_component1_pac_growth_neutrality_correction` 0.1251, `pac_binv_…` 0.0878, `pac_ih_…` 0.0569, `pac_l_…` -0.0034, `pac_pq_…` 0.0315, `pac_mining_…` 0.2689). Both are re-derived by `pac.update.expectation` after the block sets the speed (`business_inv.m:316`, `dwelling.m:481`, `employment.m:286`, `consumption.m:1093`). [stated]
- **Price host only, three derived parameters:**
  - `au_pq_rer` = `theta_rer` x `au_ecm_pac_pq` / `b0_pQ` = 0.0067 x 0.05 / 0.2577 = 0.0013 (`prices.m:64`; a control asserts both the formula and the literal 0.0013, `prices.m:587`; `prices.mod` carries the placeholder `au_pq_rer = 0.0013;`);
  - `au_pq_pitar` = 1 - L1 - GN - h(growth) - 100·h(PIBAR) = 0.3752, derived after the mint (`prices.m:2330-2332`);
  - `au_pq_pitar_mce` = 1 - `au_pq_pac_L1` - `au_ecm_pac_pq`/(1 - beta(1 - `au_ecm_pac_pq`)), an expression in the MCE file (`auspac/model/build_joint_mce.m:584`), so it follows the speed with no edit. [stated]
- **The real-wage root.** `au_ecm_pac_w` = 0 (:1875; IMPOSED, `wages.m:138`), so the real-wage gap's root is 1 - (0 + `au_ecm_pac_pq`) = 0.95 (`wages.m:365-370`, which reads the price speed out of `prices_block_report.txt`). The price speed is the model's only real-wage reversion. At 0.0238 the root is 0.976. [stated formula; the second number inferred]
- Hosts 7 to 9 are growth-form ECMs with no minted expectation: their growth constants (`au_g_x/100`, `au_g_m/100`, `au_g_g/100`) sit visibly in the equation, so a speed change needs no re-mint. [stated, the three equations above]

**Out of scope:** the wage equation's level term `au_ecm_pac_w` = 0. It is closed (R423; the principal on 2026-11-30, "one Phillips curve, the other a markup", do not re-ask) and is not a native-speed question.

**Native evidence on the record** (block reports stamped 2026-12-02 20:29; t against zero is my division native / s.e. where the report prints only the s.e.):

| host | block NLS native (s.e.; t vs 0) | t vs carried | joint-fit companions | source |
|---|---|---|---|---|
| consumption | none: "NOT ESTIMABLE HERE" | — | — | `consumption_block_report.txt:22` |
| business investment | 0.05197 (0.02709; 1.92) | -0.67 | L1 -0.177 (t vs 0.33: -5.93); df 0.789 | `business_inv_block_report.txt:32-37` |
| dwellings | 0.0649 (0.0409; 1.59), no trend in the fit | -2.08 | L1 0.221; dy 0.438 | `dwelling_block_report.txt:41-47` |
| mining | 1e-10 (0.0017; 0.0) | -17.27 | L1 0.071; commodity 0.260 | `mining_block_report.txt:26-31` |
| hours, full sample | 0.1567 (0.1022; 1.53) | -3.39 vs the ported 0.5034 [superseded]; -1.40 vs 0.30 [inferred] | L1 0.308 (t 2.46); dy 1.827 (t 3.04) | `employment_block_report.txt:24-53` |
| hours, ex 2020-21 | 0.0394 (t 1.91) | — | L1 0.2675 (t 2.48); dy 0.4959 (t 2.93) | `rdp_review_rows_2026-12-02/evidence/D12_ws_pilot.log:3650` |
| price | 0.02378 (0.00874; 2.72) | -3.00 | L1 0.624; ULC 0.013 | `prices_block_report.txt:250-256` |
| exports | 0.1853 (0.0347; 5.33) SHIPPED, ex 2020-21 | — | L1 -0.221; do 0.301; full range 0.109, to 2019Q4 0.2025 | `exports_block_report.txt:10-16` |
| imports | 0.1515 (0.0422; 3.59) SHIPPED, full sample | +2.45 vs the ported 0.048 [superseded] | L1 0.1455 | `imports_block_report.txt:15-16` |
| public consumption | -0.0013 (0.0135; -0.10) | -3.81 | L1 -0.126 | `fiscal_block_report.txt:27-30` |

Three corrections to the scouting table in DESIGN.md, all [stated] from the artefacts above:
1. The hours native "0.047 (t 2.0)" is the HEADS host of the October record (`evidence/db2/anchor_tests.md`, model 8234b53d3a93). The market-hours host's native is 0.1567 (t 1.53) on the full sample and 0.0394 (t 1.91) without 2020-21. Neither reaches 1.96.
2. The price native is 0.0238 on the record; D12 read 0.0251, the value before RDRL1.
3. D12 was ONE workspace with BOTH natives (`tools/rv_d12.sh:20-28`). "Business investment passes" means the investment host did not fail W3e in that joint read (`D12_pf_gates.txt:181`). Business investment has never been read alone, and its speed moved without its jointly fitted lag.

## 2 Candidates

**What may move alone, and what must move as a set (R378's lesson, R214/R215's rule).** A speed taken from a JOINT native fit is coherent only with the lag and growth legs fitted beside it: mixing a native speed with a held lag oscillated on the hours host (`employment.m:219-222`) and halved the consumption expectation cushion against unchanged short-run legs (§1.-819). So two forms:
- **Form S (the set):** the block's joint native fit of (speed, own lag, growth leg). It moves only as a set, and only if every member has |t| >= 1.96 and the speed is positive (the SP.C1 v2 rule, `employment.m:228`).
- **Form K (the conditional speed):** the PAC-consistent concentrated profile of the speed with the own lag and the short-run legs HELD at their shipped values and the h vector re-minted at each grid point (the method of `close_out_2026-11-13/tools/a3/tr_pac_t0.m`, "EC at the record own lag"). This is the speed's own estimate GIVEN the shipped lags, so it may move alone.

| host | form S | form K | defensible estimate today | read owed? |
|---|---|---|---|---|
| consumption | none (no joint fit; lag and short-run legs not identified, §1.-818) | to be profiled; October evidence 0.07 (set 0.05-0.10) with pandemic dummies, 0.04-0.14 across specs (§1.-818, §1.-822), on an older record | only form K | if P2 rejects 0.12 |
| business investment | fails: speed t 1.92; lag -0.177 against 0.33 | to be profiled; October evidence optimum 0.04, set 0.002-0.070 with L1 0.33 (§1.-863): the set touches the grid floor | form K, if its set clears the floor | if P2 finds it significant |
| dwellings | fails: t 1.59 (no-trend fit) | the shipped 0.15 IS the form K optimum with a linear target trend in the fit (`dwelling.m:463-474`, set 0.09-0.22; R466). The no-trend profile (optimum 0.07, set 0.03-0.11) is the specification R466 rejected and is NOT this row's statistic | none new | only if the WITH-TREND profile rejects 0.15 (W6; not expected) |
| mining | degenerate (1e-10) | TR2 profile: optimum 0.02, set 0.002-0.050 at the grid edge; the carried 0.03 has LR 2.13 (`evidence/a3/tr2/tr_pac_t0_mining.txt:11`) | none: not significant, carried not rejected | no (control only) |
| hours | fails on both samples (t 1.53; t 1.91) | not profiled since review row 3.4; 0.30 is inside the native 95 % interval (upper end 0.387, §1.-1169) | none unless P2 changes the t | form S: only if a set passes in P2 (W4). Form K with the lag held at 0.40: only if significant AND 0.30 is rejected (W4K; not expected) |
| price | joint fit: speed 0.0238 (t 2.72), lag 0.624 (t vs shipped +0.53), ULC 0.013 (t 0.66, shipped 0) | to be profiled | 0.0238 with the shipped lag and ULC 0 (the two companions are not distinguishable from shipped) | yes on a re-minted base; on the record base D12 stands unless the cap allows |
| exports | shipped | — | already the estimate | no |
| imports | shipped (full sample) | — | belongs to row OE1 (the sample) | no (OE1) |
| public consumption | wrong-signed zero | none (no minted expectation) | none: the target is a policy rule, the data cannot see a speed | no |

**The candidate rule (mechanical, run by P1 and P2; no judgement after the numbers are seen), written per host.** "Significant" = LR(0.002) > 3.84 on the with-dummies form K profile (section 4). A host with no row below, or whose condition is false, gets no read.

| host | form K fit | a read is owed iff | run | reopened ruling's test on the read |
|---|---|---|---|---|
| consumption | dummies only | significant AND LR(0.12) > 3.84 | W3 | R219 (K5), K6's consumption leg |
| business investment | dummies only | significant AND the optimum differs from 0.07 by at least one grid step (0.01). R250 put 0.07 at the top of its own interval, so 0.07 need not be rejected; LR(0.07) is reported | W1 | R250's interval, re-derived by P2 |
| price | dummies only; `au_pq_rer` and `au_pq_pitar` re-derived at every grid point (section 4) | significant AND the optimum differs from 0.05 by at least one grid step | W2 | K4 (W3e), clause 4's real-wage rows |
| dwellings | dummies + a constant and a LINEAR TREND in the target gap (R466's specification; `tr_pac_t0.m`'s "constant + linear trend" row) | significant AND LR(0.15) > 3.84 | W6 | R466's: the trend's |t| >= 1.96 in the fit that gives the new optimum, and the no-trend optimum is never read |
| hours, form K | dummies only; lags 0.40, -0.0048, 0.0201, `au_l_dy` and `au_l_ygap_sr` held | significant AND LR(0.30) > 3.84 (0.30 is review row 3.4's calibration inside the native interval, §1.-1169; a value inside the 95 % set does not reopen it) | W4K, through `bv3_edit_hours_k.py` (the `AUSPAC_LK` default edited in the workspace) | R378's (K1) and R379's (K3) |
| hours, form S | the block's joint NLS, both samples | every |t| >= 1.96 and the speed > 0 on the adoption sample | W4 | R378's (K1), R379's (K3) |
| mining | as TR2 | never from this row: the profile is run as control C-D only. If it is significant AND LR(0.03) > 3.84, the host is FOR THE PRINCIPAL (§1.-1169 row 1.5's test is not carried here) | — | — |

The value read is the form K optimum, or the whole form S set. The price host's block native 0.0238 stands in for form K only if P2's optimum is within one grid step (0.01) of it, and the read is then labelled form K; otherwise P2's optimum is read and the difference is reported.

## 3 Algebra

- **Host form** (hosts 1 to 6): Δy = ec·(T(-1) - y(-1)) + L1·Δy(-1) + PE(h) + gn·Δref(-1) + short-run legs + residual, all in log fraction. PE is linear in h, and h = h(ec, L1, beta, the companion's laws); gn = gn(ec, L1, h). A parameter-only change of ec leaves h and gn at the old speed, so the equation is no longer growth neutral and its expectation belongs to another speed. §1.-1169 measured the consequence: a parameter-only read turned R0 unemployment's sign at 0.167 and was ruled void; the re-minted read at 0.20 did not. **So no Tier D read of a PAC speed is evidence here.** [stated]
- **Growth neutrality** is restored by the mint, not by me: on a balanced path with target growth g the host needs (1 - L1 - gn - Σh_growth)·g = 0. The read checks it instead of assuming it: the R0 no-shock path's unemployment, output and market-demand gaps at Q200 (kill K7).
- **Unit bridges.** No new cross-class term is added. The price host's existing bridges stay visible and untouched: `AU_PIW_GAP*au_pq_ulc_sr/100`, `AU_PITAR_DEV*au_pq_pitar/100` (percent a quarter to fraction, :2951), and the `/100` inside the fold `AU_RER_PQ_GAP`. `au_pq_rer` at speed s is 0.0067·s/0.2577 (fraction per fraction): 0.000618 at 0.0238. The coder computes it from the formula, never types it.
- **Base conventions.** No target constant is switched, no level term is added, no branch is added to any equation: only speed (and, for a set, lag and growth-leg) VALUES change, then the pilot re-mints, re-aggregates and re-bases at the launch as it does on the record. The traps "parameter-only switch of a target constant on a re-based host", "new branch un-exogenises" and "normalise new level terms" are therefore not reached. The trap that IS reached is R378's: a slow speed in a growth host integrates its level legs. Hosts with a LEVEL-gap short-run leg: consumption (`+b3_c*AU_Y_GAP`, `b3_c` 0.08, joint :2510), hours (`au_l_ygap_sr*AU_YHAT_NM_DEM`), price (`au_pq_ygap_sr*AU_YHAT_NM_DEM`, `au_pq_rer*AU_RER_PQ_EQ(-1)`), mining (`au_ib_m_kgap*AU_KM_TGAP(-1)`). Business investment's `AU_Q_GAP(-1)` leg is inert (`au_binv_kacc` = 0). So the consumption read W3 carries R378's integration risk as well and K6 reads it. At speed s a constant level leg x cumulates to x/s in the host's level: halving the price speed doubles the long-run price effect of a standing demand gap (0.09/0.05 = 1.8 against 0.09/0.0238 = 3.8 per unit of gap) unless the gap closes. `au_pq_rer` is scaled with the speed so ITS long-run effect is unchanged (`prices.m:3341`); `au_pq_ygap_sr` is not. [inferred; kill K6 reads it]

## 4 Estimation probes

**P1, `bv3_natives.py` (no MATLAB).** Parses the nine block reports of the base tree (the live tree, or the BV2 workspace) and prints section 1's evidence table with t against zero and t against the compiled value, taken from `model_facts.py`. The shipped value is read from the report's `<name> = <value>` line or from `model_facts.py`, NEVER from an `ANCHOR TEST` line: an anchor is the ported value the estimate was once tested against, not the compiled one (hours prints anchors 0.5034 and 0.797963 against a compiled 0.30 and 0.40, `employment_block_report.txt:51-52`; imports 0.048 and 0.0804 against 0.1515 and 0.1455, `imports_block_report.txt:15-16`). From the `ANCHOR TEST` line P1 takes only the native and its s.e., and recomputes t = (native - compiled)/s.e. Self-check: every `=` value line parsed equals the `model_facts.py` value to 1e-9, or STOP.

**P2, `bv3_pac_profile.m` (MATLAB, the block's frame).** `tr_pac_t0.m` generalised from two hosts to six.
- **Frame:** the Tier D workspace `~/AUSPAC_devws` (the TR2 pattern, `tr2_t0.sh`; amended in the build-fix round, section 11): re-synced from the live tree before every host on the record base, and run in place, after BV's pilot, on the BV base; the block driver runs first, so the sample is the block's own `rangePAC` (1996Q2..2026Q2, T 121 on the record) on the block's rebuilt data, and `dbase_updated.mat` is backed up and restored (`tr_pac_t0.m:19-20`, `:31`). Never `dbase_updated` read cold.
- **Hosts and expectation terms** (from the joint's equations): consumption `pe_ocor + au_c_tw_i*pe_i_gap + au_c_tw_pi*pe_pi_gap + au_c_tw_yh*pe_yh`; business investment `pe_ibnm_o + au_binv_hat_w*pe_ibhat`; hours `pe_l_o + au_l_hat_w*pe_l_hat`; price `pe_pq_o + au_pq_hat_tw*pe_pq_hat`; dwellings and mining as in the tool (the two self-check hosts).
- **Self-checks, each a STOP:**
  - C-H: the block's h at the record point equals the joint's (max |diff| < 1e-9);
  - C-R: the hand-built residual at the record point equals the baseline's inverted `res_AU_*` (< 1e-8);
  - C-V: h moves with the speed (max |h - h_record| > 1e-3 at the grid ends; §1.-818's snapshot defect);
  - C-N: the block's own native line is reproduced (speed, lag and t to four decimals, against the block report);
  - C-P (price only): at the record point the re-derived `au_pq_rer` and `au_pq_pitar` equal the compiled 0.001299961195 and 0.375238221908 to 1e-9, and max |`AU_PITAR_DEV`| on the sample is printed (expected zero, `prices.m:2324`).
- **Printed comparison, NOT a stop (C-D):** the tool on the two hosts TR2 published. Those outputs are from 2026-11-22 on a record whose dwelling speed was still 0.05 (`tr_pac_t0_dwelling.txt:1-3`), before rows IHT, IHE and MC15 and before RDRL1, and their sets differ by sample (0.090..0.220 full sample, 0.080..0.220 with dummies, lines 17 and 43), so equality is not owed. Expected, with a WARNING if not met: dwellings, with-trend optimum within one grid step of 0.15 and 0.15 inside the 95 % set; mining, the carried 0.03 inside the 95 % set. A miss on dwellings is a result (it is the W6 condition), not a tool failure; C-H, C-R, C-V, C-N and C-P are the record-exact stops.
- **Samples:** the full sample, and with one dummy on each quarter 2020Q1-2021Q4 (rows LB1 and RI.G's device). The adoption statistic is the WITH-DUMMIES fit; the full-sample fit is printed beside it. If the two 95 % sets do not overlap the host is FOR THE PRINCIPAL, not a candidate.
- **Statistics, named exactly:**
  - form K: LR(s) = T·log(SSR(s)/SSR_min) over the speed grid {0.002, 0.005, 0.01:0.01:0.30, 0.35:0.05:0.60}, the own lag and short-run legs held at shipped, regressors = the pandemic dummies only, with two host exceptions:
    - **dwellings:** the regressors also carry a constant and a linear trend (R466's specification), and the trend's t is printed; the no-trend profile is printed beside it as a comparison only;
    - **price:** two "short-run legs" are functions of the speed in the model and are RE-DERIVED at every grid point exactly as the block does, not held: `au_pq_rer`(s) = `theta_rer`·s/`b0_pQ` from the ported object (`prices.m:64`), and `au_pq_pitar`(s) = 1 - L1 - GN(s) - h_growth(s) - 100·h_PIBAR(s) from the h and growth-neutrality correction minted at s (`prices.m:2325-2332`). Holding them at 0.0013 and 0.3752 would profile a model the pilot never builds. [inferred: the second moves no estimate, because `AU_PITAR_DEV` is identically zero on history by the block's own comment at `prices.m:2324`; it is re-derived anyway and C-P prints the series' maximum.]
    - **consumption, business investment, dwellings and mining (amended in the build-fix round, section 11):** the joint does not carry the minted expectation constant. After the mint, `build_joint.m:38` calls `apply_review_rows.m`, whose rows MC14 (`:987-996`) and MC15 (`:1004-1008`) replace `h_pac_<host>_component1_constant` (mining `h_pac_mining_constant`) by a value DERIVED from that point's own minted own-growth loading and growth-neutrality correction, the held own lag(s) and `au_g_y`: MC14 (1 - own lags - `h_<host>_component1_var_AUX_DIFF_10_lag_1` - GN)·`au_g_y`/100, with business investment counting `au_ib_nm_pac_L1` + `au_ib_nm_pac_L2`; MC15 the minted constant plus (1 - `au_ib_m_pac_L1` - GN)·`au_g_y`/100. The pilot ships the derived constant at every speed, so P2 RE-DERIVES it at every grid point (otherwise C-H and C-R fail by about 1e-3 at the record point, and the no-constant specs profile a constant the pilot never ships). The formula reproduces the joint's four constants from its own literals to 1e-17 (`consumption_joint.mod:1384, :1505, :1526, :1648`) [stated, my python check]. P2 prints, per grid point, the minted and derived values and `apply_review_rows`'s own assert (MC14 `:993`, 0.4·c0 < c1 < c0; MC15 `:1005`, the share in (0.001, 0.005)); a candidate whose speed fails it is FOR THE PRINCIPAL, not a read, because its pilot would abort inside `build_joint` (record ratios 0.81, 0.60, 0.75 for consumption, business investment and dwellings). An extra stop C-MC asserts that the own lag the derivation reads is the block's held lag.

    Optimum = argmin; 95 % set = {s : LR <= 3.84}. **Significant against zero** iff LR(0.002) > 3.84. **Against the value it replaces:** LR(carried), reported with its sign as sign(optimum - carried)·sqrt(LR) (a t-equivalent), and the block NLS "t vs anchor" printed beside it.
  - form S: the block's joint NLS t for each member, on both samples (the ex-2020-21 fit by the `employment_xcovid_nls.m` and `prices_xcovid_nls.m` device). The set passes iff every |t| >= 1.96 and the speed > 0.
- **Consumption only:** there is no NLS call to reproduce, so C-N is replaced by C-R and C-H, and the profile is printed for the specs of §1.-820 (dummies only; dummies + a 2008Q4 target step) because the October optimum moved from 0.07 to 0.14 between them. The adoption statistic is the dummies-only spec; the step spec is a disclosed sensitivity.

## 5 Predictions

All bands are on the dev panel (peak value, R0 T 200, MCE T 100) against the base's own panel. They are [inferred]: read off D12's joint variant (`D12_panel_diff.txt`, `D12_panel.csv`), which moved 85 of 403 cells, 8 with a sign change. Record values are D12's "record" column. Reachable shocks = the thirteen class arms: eps_c, eps_eff_bar, eps_g, eps_i, eps_pQ_nm, eps_pibar_au, eps_pop_bar/B, eps_s, eps_tot_perm, eps_tp, eps_ustar/A, eps_ustar/B, eps_wdr.

### 5.1 Business investment at its form K value (about 0.04 to 0.05), alone

| shock | leg | record R0 / MCE | band R0 | band MCE |
|---|---|---|---|---|
| eps_i | business investment | -1.377 / -1.162 | -1.30..-1.05 | -1.10..-0.88 |
| eps_i | GDP; unemployment | -0.337, +0.119 (R0) | -0.34..-0.29; +0.100..+0.125 | within 15 % of record, same sign |
| eps_tp | business investment | -1.678 / -1.443 | -1.60..-1.30 | -1.35..-1.05 |
| eps_g | business investment | +0.836 @Q3 / -0.771 @Q20 | two lobes near +0.8 and -0.85: the larger may swap | the same, swapped |
| eps_pibar_au | business investment | MCE +2.80 @Q16 | smaller, later | +2.2..+2.7 |
| eps_c, eps_s, eps_pQ_nm, eps_tot_perm, eps_wdr | business investment | — | peak 0.75x to 1.05x of record, peak 0 to 4 quarters later, sign kept | the same |
| eps_eff_bar, eps_pop_bar/B, eps_ustar/A, eps_ustar/B | business investment | — | long-run value unchanged (the target is not touched); the path is slower | the same |

W3e: `AU_IB_NM` stays PASS (D12: rho 0.951 / 0.991, E(L2) 2.0e-6 against the floor 9.53e-6). Not reached: nothing; every shock moves investment's target.

### 5.2 Price at 0.0238, alone

| shock | leg | record R0 / MCE | band R0 | band MCE |
|---|---|---|---|---|
| eps_pQ_nm | consumption | -0.274 / -0.340 | -0.50..-0.40 | -0.56..-0.45 |
| eps_pQ_nm | GDP; imports | -0.158; -0.225 (R0) | -0.21..-0.18; -0.40..-0.32 | GDP -0.27..-0.23 |
| eps_i | CPI y/y | -0.128 (class table) / -0.193 | -0.14..-0.11 | -0.18..-0.15 |
| eps_s | CPI y/y | MCE -0.844 | within 10 % | -0.80..-0.72 |
| eps_tot_perm | CPI y/y | R0 +0.155 @Q2 | two lobes: may read -0.17 @Q13 | — |
| eps_eff_bar | CPI | MCE +0.092 y/y @Q13 | — | may read -0.08 @Q5 (lobe swap) |
| eps_pibar_au | real wage, long run | — | the R0 eighteen-arm rows on eps_pibar_perm are the risk (§1.-1155: +0.22 % real wage at speed 0.05 before the timing fix) | — |
| eps_g, eps_c, eps_tp, eps_wdr | CPI y/y | — | peak 0.8x to 1.0x of record, later | the same |
| eps_pop_bar/B, eps_ustar/A, eps_ustar/B | 10-year rate | MCE -0.015, -0.019 | — | small two-signed cells may swap sign (|value| < 0.03) |

**W3e: FAIL predicted on the record base.** `AU_PQ_NM` already sits at rho 1.00000 with E(L2) 8.21e-6, 14 % under the floor 9.53e-6 (`auspac/gates/pf_gates_auspac_report.txt:187`); at 0.0251 it was 1.30e-5 (`D12_pf_gates.txt:187`). At 0.0238: band 1.25e-5..1.50e-5, FAIL. Not reached: none.

### 5.3 Consumption at its form K value (if P2 gives 0.05 to 0.10)
- eps_i consumption R0 -0.303 → band -0.29..-0.22 (the October knock-out at 0.07 moved it 12 % toward zero, §1.-818).
- eps_s consumption: a lobe swap is expected (R219, §1.-819: "a lobe swap, not a reversal"); it is a WARNING, not a kill.
- eps_g consumption: the early positive lobe may become the peak. eps_tot_perm consumption: same peak within 5 %, 10 to 25 quarters later.
- W3e `AU_HH_COR`: now SMALL (rho 1.00000, E(L2) 1.32e-6). Band 1.3e-6..6e-6, still under the floor.
- Every shock is reached: every class arm moves household income or the real rate.

### 5.4 Hours (only if a set passes in P2)
Prediction from R378: a set with a speed near 0.04 to 0.05 makes R0 unemployment FALL after +100 bp around Q15 (-0.035 pp measured). I predict the kill fires again. A speed of 0.16 to 0.20 with the shipped lag did not turn the sign (§1.-1169: +0.048 R0, +0.128 MCE at 0.20).

### 5.5 If row BV2 has re-minted the belief core
- Every number in sections 1, 2 and 5 is void as a prediction: the h vectors, the regressors `pe_*` of every native fit, and so the natives themselves, change. P1 and P2 are re-run on the BV2 workspace and the candidate rule is re-applied mechanically.
- D12 is no longer evidence for either host. Price and business investment are both read, each alone.
- Only the DIRECTIONS above carry over: slower investment speed = smaller, later investment responses; slower price speed = larger W3e E(L2) on `AU_PQ_NM` and a larger cost-push consumption trough.
- The comparison panel is BV2's own workspace panel, not the record cache (section 9).

## 6 Controls

- **Null (N1), every read:** before any edit the workspace is synced from the base and the comparison panel is the base's own dev panel at the same settings (the record cache keyed by the joint's hash, or BV2's panel). After the pilot, the workspace joint is diffed against the base joint: only the target host's speed (and set members), its `h_pac_<host>_*` (the MC14 derived constant included), its growth-neutrality parameter, for price `au_pq_rer` and `au_pq_pitar`, and for consumption ROW CO2's `au_cyx_y1`, `au_cyx_y2`, `au_cyx_p1` and `au_cyx_p2`, which `apply_review_rows.m:577-594` computes from the consumption speed (d0 = `au_ecm_pac_consumption`; `consumption_joint.mod:2470-2473`; amended in the build-fix round, section 11) may differ. Any other changed line is a STOP. This is the null for every other host in the same run.
- **Null pilot (N2), once, inside the first read:** the pilot on the unedited workspace must return the base joint byte for byte (`git hash-object`). It proves the workspace pilot reproduces the base before any difference is attributed to a speed.
- **Reach control (C-V), every read:** the target host's h vector must differ from the base (max |diff| > 1e-6). A read whose h did not move is the parameter-only read §1.-1169 voided.
- **Planted control for the unemployment-sign reader (PL1, Tier D, no pilot):** `DEV_SET="au_ecm_pac_l=0.05"`, parameter only. It is void as economics and is used only as a plant: §1.-1169 records that a parameter-only slow hours speed turns R0 unemployment's sign. It is run in ONE `DEV_SWEEP` with a null variant (`au_ecm_pac_l=0.30`, the compiled value) and `DEV_PATHS`, so the paths file holds two blocks, null then plant (`run_dev.sh:87` runs the variants in turn; `dev_panel.m:88-89` appends). Pass condition: under K1's rule, with the NULL block as the base, `bv3_usign.py` FIRES on the plant and DOES NOT FIRE on the null against itself. The null block, not the record, is the base, because a Tier D null is not exact against the record. The base's own late undershoot (about -0.010 pp from Q24, section 7 K1) is why the reader is relative. **PL1b (no MATLAB), run always:** the null path with R378's measured fall planted on it (-0.035 pp added at Q12, Q16 and Q20) must FIRE. If PL1 does not fire but PL1b does, the reader has power and the Tier D plant was too weak; that is reported, not a stop. If PL1b does not fire, STOP.
- **Planted control for W3e:** already inside the gate (WITNESS-NEG, NC4, NC-R all FIRE on the record, `pf_gates_auspac_report.txt:191-197`); each read's gate report must show them firing. On the record base, read W2 (price) is itself a positive control: it must reproduce D12's FAIL.

## 7 Kill clauses

DESIGN.md's adoption rule, clause by clause, as read at this stage:
1. The estimate exists in the block's frame and is significant against zero (section 4's statistic); t against the carried value reported. **Fails → no read, NOT ADOPTED.**
2. Pilot gate ALL PASS, read from the log (`PILOT: ABORTED` absent) and the workspace gate report. Check RC is a LANDING test (it follows `run_unconditional.sh`) and is not read here.
3. Convergence in R0 and MCE (dev panel `DEV PANEL: DONE`, every cell `ok`) and W1, W2, W3e TRUE with the R492 floor, read line by line. HY is read at the landing's light battery; a failure there reverts the row.
4. No R0 long-run row among the eighteen arms newly FAILS at Q200 against THE BASE'S OWN report, and the Q400 report shows no row newly MOVING against the base's own Q400 report. The base's files: on the record base `rdp_review_rows_2026-12-02/evidence/RDRL1_lr_R0_report.txt` and `RDRL1_q400_R0_report.txt` (the record's own light battery); on the BV2 base `evidence/BV3_base_lr_R0_report.txt` and `BV3_base_q400_R0_report.txt`, produced by the base step B0 (section 9). A BV3 read on the BV2 base is never compared with an RDRL1 file: every long-run change BV2 makes would be scored as BV3's.
5. Sign legs on +100 bp in R0 and MCE: real exchange rate < 0, unemployment > 0, GDP, consumption and CPI y/y < 0 (HY at the landing).
6. The tests of the reopened rulings (section 8).

This row's own:
- **K1 (R378's test), relative to the base.** On the eps_i `unemployment_rate_pp` row of the dev panel's PATHS file, in R0 and in MCE, with the base's path printed beside the read's:
  - (a) the wall's own statistic: the value of largest absolute size over the path is positive (wall P17, `auspac/parity/monetary_irf.m:585-593`, which R378 failed). P17 itself reads `AU_U_GAP` over the exhibit's range; here the same statistic is applied to the panel's `unemployment_rate_pp` leg over the grid, and P17 proper is read at the landing [inferred: the two agree in sign on eps_i unless the shock moves the NAIRU];
  - (b) at every grid quarter Q1, 2, 3, 4, 6, 8, 12, 16, 20: read >= base - 0.010 pp;
  - (c) min over the grid Q1..Q40 of the read >= min over the grid Q1..Q40 of the base - 0.010 pp.

  The kill fires if (a), (b) or (c) is false in either regime. Calibration on the control: the base itself undershoots late and a floor in absolute terms would kill every read. [stated] `rdp_review_rows_2026-12-02/evidence/RVT0_paths.txt:114` (R0, record 547db798bba7): Q24 -0.0073, Q32 -0.0101, Q40 -0.0087; `:316` (MCE): Q20 -0.0082, Q24 -0.0093, Q40 -0.0104. D12's variant (two speeds moved, `D12_paths.txt:114`, `:316`) reads R0 min -0.0096 and MCE min -0.0141: it passes (c) against that base (-0.0141 >= -0.0204), as it should. R378's fall (-0.035 pp at Q15 where the base is about +0.05, §1.-1075) fails (b) by 0.07. The margin 0.010 pp is twice the largest difference recorded between a Tier D null and the record (0.005). [inferred] the record b7e77fdc54fb has the same late undershoot; no paths file exists for it until D0 writes one. The base's paths file: D0's null block (record base) or `evidence/BV3_base_paths.txt` (BV2 base). Applies to EVERY read, not only hours.
- **K2 (set coherence).** A joint-fit speed is never read with a held lag. A form S read carries the whole set or is not run. The one allowed stand-in is the price host's block native 0.0238 read with the shipped lag: allowed only because P2's form K optimum (lag held) is within one grid step of it, and the read is labelled form K, not form S. If the form K optimum is further away, 0.0238 is not read.
- **K3 (host roots).** The host's own characteristic roots at the candidate (speed, lags) are real or, if complex, of modulus <= 0.70. The record's hours pair is 0.660: the roots of z^4 - (1 - ec + L1)z^3 - (L2 - L1)z^2 - (L3 - L2)z + L3 at 0.30, 0.40, -0.0048, 0.0201, my computation, and disclosure 31's current statement ("modulus 0.66 and a period of 12.9 quarters since review row 3.4", `auspac/scenario/DISCLOSURES.txt:34`; the 0.64 earlier in the same line is marked superseded there). With L2 and L3 dropped the pair is sqrt(0.40) = 0.632, so P1 must carry all three lags. The 0.660253 is also the pinned value (`auspac/aux/host_roots_pin.txt`, row `employment`, four roots 0.660253 c x2, 0.214728 c x2; pinned on model 3610c4fbeebf, and the four values it reads are unchanged on the record [stated, model_facts]). Computed by P1 from the equation's lag polynomial; no MATLAB; self-check: P1 reproduces 0.660 on the record.
- **K4 (W3e margin, price and consumption).** `AU_PQ_NM` and `AU_HH_COR` E(L2) under 9.531e-6 a quarter. SMALL is a pass.
- **K5 (no new sign cell without a named lobe).** A SIGN cell in the panel diff is accepted only if the paths file shows two lobes whose sizes are within 30 % of each other in the base (a swap). Otherwise the candidate is FOR THE PRINCIPAL.
- **K6 (level legs), in the report's own units, calibrated on the base.** From the R0 eighteen-arm report at Q200 (rows `LRROW | LR3 | <arm> | R0 | <object>`), on the demand arms eps_g and eps_c, base value printed beside each:
  - `AU_PQ_NM` (a REPORT row, no verdict): same sign as the base and |read| <= 2.0 x |base|. Record base: +0.485869 (eps_g) and +0.242972 (eps_c), `RDRL1_lr_R0_report.txt:476`, `:386`. These are far above the report's tolerance, so a multiple is meaningful here. Applies to the price read W2 and to any joint read.
  - `AU_N` (heads; the report has NO hours row, `AU_L_MKT` appears 0 times) and `AU_HH_COR`: verdict PASS (with or without HDEP) and |Q200 deviation| <= 0.010 %, the report's own tolerance. Record base: `AU_N` -0.000245 and -0.000733, `AU_HH_COR` +0.002078 and -0.006237 (`:453`, `:363`, `:456`, `:366`). A multiple of the base is NOT used for these: twice -0.0007 % is inside the tolerance and would kill on noise. The `AU_N` leg applies to the hours reads W4 and W4K, the `AU_HH_COR` leg to the consumption read W3, both to a joint read.
- **K7 (balanced path).** From the same report's `LRBASE | R0` block (the no-shock path's own gaps at T = 200): |`AU_U_GAP`|, |`AU_Y_GAP`| and |`AU_YHAT_NM_DEM`| each < 0.010 pp, the base's values printed beside (record base: +0.000090, +0.000061, +0.000018, `RDRL1_lr_R0_report.txt:851-853`). No inflation leg: the block prints no inflation row and the dev panel prints deviations, so a VA-inflation read would need an unlisted MATLAB run. [inferred] a growth-neutrality break in the price host would show in these gaps through the policy rule, and in clause 4's real-wage rows; what K7 cannot see is a break that leaves the three gaps closed.
- **K8 (joint).** Survivors are landed only if the JOINT read passes every clause above. A host that passes alone and fails jointly is dropped in the order of least significance (smallest LR against zero first), and the joint is re-read once.

A comparison range a cell leaves is re-verified and disclosed, not a kill.

## 8 Rulings touched

- **R89 (§1.-579):** "Speeds, lags and belief companions are re-estimated block by block on the twin's own composite targets (`pac.estimate.nls`), one block per row, mini per row, full battery at the phase exit; theory targets stay IMPOSED with their source; an insignificant estimate keeps the imposed family value (IG7e's rule, disclosed); a significant estimate is never overridden." **Test:** significance against zero, |t| >= 1.96. Carried as clause 1. Note the last phrase cuts the other way for price: 0.0238 is significant and IS overridden by R425.
- **R201 (§1.-772):** "KEEP-AND-DISCLOSE every ported EC speed the AU data reject, employment's 0.503 and dwellings' 0.540 included (the class speed is a feature choice; dwellings' native speed is not significant against zero, so R89 would keep the imposed value anyway; employment's native 0.047, t 2.0, is recorded as the one candidate for a future R89 re-estimation row, NOT opened)." **Test:** none of its own; it defers to R89's. Both quoted speeds are [superseded] (now 0.30 and 0.15), and the 0.047 is the heads host's. Reopened by this row's mandate; disclosure 30 and KNOWN_LIMITATIONS "The behavioural speeds are the class's" are rewritten at the landing if anything is adopted.
- **R378 (§1.-1075):** "the hours host takes its own native joint NLS as a SET — TESTED, KILLED, NOT LANDED … D5 KILL — the R0 monetary exhibit fails TIER 1: R0 unemployment FALLS after +100 bp (−0.035 pp at Q15; walls P12/P17) … at EC 0.05 the growth equation integrates its level terms". **Test:** unemployment must rise after a tightening. Carried as K1 in R0 and MCE at the read, and in all three regimes at the landing (`parity/monetary_irf.m:593`, `:603`, walls P17 and P12).
- **R379 (§1.-1076):** "the market-hours host's momentum lag au_l_pac_L1 is CALIBRATED at 0.40; the EC speed and the growth leg stay the set the SP.C1 v2 rule carries". The lag cured "a complex root pair of modulus 0.889 and period 8.4 q". **Test:** the host's root pair. Carried as K3. A form S hours read replaces 0.40 and so reopens R379; a form K read does not.
- **R425 (§1.-1155):** "the price EC speed CALIBRATED at FR-BDF's 2026 update, AGAINST the native 0.0216, t 2.2, DISCLOSED". The entry's evidence: single-equation speeds with a trend, a level break, GST, COVID or a 2000 start "are all ≈ 0 (|t| < 1); the block's NLS 0.0216 (t 2.2) is the most favourable reading". **Test:** none written as a kill; the test that has since held it is W3e (D12). Carried as K4, with the real-wage long-run rows of clause 4 (the entry's LR4 failures were on the real wage).
- **R499 (register line 682):** "`au_binv_k` STAYS at its ruled value (R448, R452 to R454); the data's point has a standard error larger than itself, and the excess over FR-BDF on a term-premium shock is disclosed, not tuned." **Test:** none; a warning. A slower investment speed shrinks the term-premium response (5.1). It may not be adopted FOR that reason: the adoption rests on clause 1, and the smaller excess is reported as a consequence.
- **R223 (§1.-823), if consumption is read:** "the consumption host's EC speed is CALIBRATED at 0.12 … the lag and short-run legs ported: an R214 EXCEPTION". **Test:** R219's (§1.-819): the exchange-rate consumption response must be a lobe swap, not a reversal. Carried as K5.
- **R250 (§1.-864), if business investment is read:** "on the landed specification the EC interval is 0.002..0.070 … so EC is CALIBRATED at its top, 0.07". **Test:** the interval itself; P2 re-derives it on the current specification.
- **Disclosure 30** (`auspac/scenario/DISCLOSURES.txt:33`): "No error-correction speed is identified on Australian data in this form". P1's table is its refresh, whatever is adopted.
- Not touched: R423 (wage level term), R466 (dwelling speed; null), §1.-1169 row 1.5 (mining; null), §1.-1170 (exports; null). R214/R215 (the set rule) I read only through `employment.m:219-222`, not in the register: [stated in code, entry not read].

## 9 Run list (cheapest first)

Times: a workspace read measured on D12 was pilot 10 min, panel 8 min, forward walls 23 min (file times of `D12_ws_pilot.log`, `D12_panel.log`, `D12_pfg.log`); the eighteen arms at Q200 and Q400 add about 4 [inferred]. A Tier D variant panel (R0 + MCE) against a CACHED record panel is about 5 min: `NULLM_RDRL1.out:3` prints the record panel at 347 s and `:9` prints 630 s, a cumulative lap, so the variant took about 283 s [stated, the arithmetic mine].

**The base files every clause reads** (one set per base, made once):
- **Record base.** Long run: `rdp_review_rows_2026-12-02/evidence/RDRL1_lr_R0_report.txt` and `RDRL1_q400_R0_report.txt` (the record's own light battery). Walls: `auspac/gates/pf_gates_auspac_report.txt` (record). Panel: the record cache `~/AUSPAC_devws/devcache/record_b7e77fdc54fb_R200_M100_R0MCE_all.csv` (peaks only). Paths: D0's null block (the cache exists, so `run_dev.sh:79-86` does not re-run the record and writes no record paths).
- **BV2 base.** All of the above made by B0 on the BV2 workspace, saved as `evidence/BV3_base_{panel.csv,paths.txt,pf_gates.txt,lr_R0_report.txt,q400_R0_report.txt}`. A BV2 read that already left every one of these files on disk, on the same BV2 joint hash, replaces B0; otherwise B0 runs.

| id | kind | min | what it settles |
|---|---|---|---|
| BV3-P1 | PROBE | 1 | the natives table on the base (no MATLAB); clause 1 for the block-NLS statistics; K3 roots (self-check 0.660 on the record); disclosure 30's refresh |
| BV3-D0 | TIER_D_MCE | 12 | ONE `DEV_SWEEP="au_ecm_pac_l=0.30;au_ecm_pac_l=0.05"` with `DEV_MCE=1` and `DEV_PATHS=evidence/BV3_D0_paths.txt`: two variant panels against the cached record. Block 1 (the null) is the record base's paths file for K1; block 2 is the plant PL1. Then `bv3_usign.py` runs PL1 and PL1b (section 6). Record base only (on the BV2 base, B0 writes the base paths) |
| BV3-B0 | WORKSPACE_PILOT | 50 | BV2 base only: sync, apply BV2, pilot (this pilot is BV3's null pilot N2 for that base: a second pilot of the unedited BV2 workspace must return the same joint hash, or the first read's N2 is run inside it), dev panel R0 + MCE with `DEV_PATHS`, `run_pf_gates_only`, the eighteen R0 arms at Q200 and at `MINI_T=400`; writes the base files above. Not run on the record base |
| BV3-P2 | PROBE | 15 | the form K profiles and form S sets for six hosts in the block frame; fixes the candidate set and values mechanically (section 2's rule table) |
| BV3-W1 | WORKSPACE_PILOT | 55 | business investment alone (includes the null pilot N2 on the record base); only if section 2's business-investment condition holds |
| BV3-W2 | WORKSPACE_PILOT | 45 | price alone at its form K value. OWED on a re-minted base if the price condition holds. On the record base it is the positive control for W3e and is run only if the six-read cap has room; otherwise D12 stands, with its two caveats (0.0251, joint) |
| BV3-W3 | WORKSPACE_PILOT | 45 | consumption alone at its form K optimum; only if the consumption condition holds (significant AND LR(0.12) > 3.84); K6's `AU_HH_COR` leg applies |
| BV3-W4 | WORKSPACE_PILOT | 45 | the hours set (form S); only if a set passes the set rule in P2 (not expected); K1, K3, K6's `AU_N` leg |
| BV3-W4K | WORKSPACE_PILOT | 45 | hours form K: the speed alone, lags 0.40, -0.0048, 0.0201 held; only if significant AND LR(0.30) > 3.84 (not expected); K1 (R378's test), K3 (R379's), K6's `AU_N` leg |
| BV3-W6 | WORKSPACE_PILOT | 45 | dwellings at the WITH-TREND form K optimum; only if significant AND LR(0.15) > 3.84 AND the trend's |t| >= 1.96 in that fit (R466's test; not expected) |
| BV3-W5 | WORKSPACE_PILOT | 45 | the survivors jointly (K8); only if two or more hosts survive alone |

Under the programme's cap of six workspace reads (B0 counts as one) I expect BV3 to use one to three. Priority if the cap binds: B0 (when the base is BV2's), W1, W2 (re-minted base only), W5, W3, W6, W4K, W4. If only one host survives, its solo read is the joint read and W5 is not run. Either base: every script takes `BV3_BASE=record` (sync from the live tree; compare with the record base files) or `BV3_BASE=<apply script(s) of BV2>` (sync, apply BV2, then read the BV2 base files made by B0, then apply BV3's edit on top). Every read compares with its own base's files only, never with the other base's.

## 10 Files the coder must produce (all under this programme's folder)

| file | purpose | anchors asserted (each exactly once) |
|---|---|---|
| `tools/bv3_natives.py` | P1: parse block reports, t vs 0 and vs compiled, roots (K3, from all of the host's lags; self-check 0.660253 against `auspac/aux/host_roots_pin.txt` `employment` row), candidate verdict per host | each report's `ANCHOR TEST <param>` line for the native and s.e. ONLY; the shipped value from the report's `<param> = <value>` line, checked against `model_facts.py` to 1e-9 |
| `tools/bv3_pac_profile.m` | P2: `tr_pac_t0.m` extended to consumption, business investment, hours, price; stops C-H, C-R, C-V, C-N, C-P; printed comparison C-D (not a stop); per-host regressors as section 4 (dwellings with constant + trend; price with `au_pq_rer`(s), `au_pq_pitar`(s) re-derived); token `BV3 PROFILE (<host>): DONE` | none edited; asserts every h parameter of the block is in the joint. `checkcode` before the run |
| `tools/bv3_usign.py` | reads a dev panel PATHS file (`dev_panel.m:91-92` appends rows with no variant header, so the file is split into blocks by the first row key recurring; the reader asserts the expected block count, 2 for D0); for eps_i `unemployment_rate_pp` per regime prints the base and the read side by side on the grid and K1's (a), (b), (c) verdicts; also the five sign legs (clause 5); mode `--plant` adds R378's fall to the null block (PL1b) | the PATHS row format; the leg name `unemployment_rate_pp`; the block count |
| `tools/bv3_edit_ih.py <ws> <value>` | workspace edit for W6 | `dwelling.m`: `iht_ec = 0.15; iht_how = ` (the `port_ok` line reads `iht_ec`, so it follows) |
| `tools/bv3_edit_hours_k.py <ws> <value>` | workspace edit for W4K; a source edit, not an environment variable, so a lost variable cannot make the read vacuous (C-V would catch it too) | `employment.m`: `if isempty(lk_env), lk_env = '0.30'; end` |
| `tools/bv3_edit_binv.py <ws> <value>` | workspace edit | `business_inv.m`: `set_param_value('au_ecm_pac_binv', 0.07);` and `port_ok = abs(pval('au_ecm_pac_binv') - 0.07) < 1e-12` |
| `tools/bv3_edit_pq.py <ws> <value>` | workspace edit; computes `au_pq_rer` = 0.0067·value/0.2577 from the ported object, never typed | `prices.m`: `'au_ecm_pac_pq', 0.05, ...`; `&& abs(port_new.au_pq_rer - 0.0013) < 1e-6` (removed; the formula half of the assert stays); `prices.mod`: regex `(?m)^au_pq_rer\s*=\s*0\.0013;` |
| `tools/bv3_edit_cons.py <ws> <value>` | workspace edit | `consumption.m`: `calib_ec_consumption = 0.12;` |
| `tools/bv3_edit_hours_set.py <ws> <ec> <L1> <dy>` | workspace edit for a form S set; the speed goes through `AUSPAC_LK=<ec>` (no source edit) | `employment.m`: `L1_carried = L1_live; L1_live = 0.40;`; the `HOLD_DY = 0.2313605526606332` literal |
| `tools/bv3_ws_read.sh <label> <edit…>` | one workspace read, the D12 pattern (`rdp_review_rows_2026-12-02/tools/rv_d12.sh`): stop if a MATLAB runs (`pgrep -f 'MATLAB_R2026[a]'`); sync; base step per `BV3_BASE`; edits; pilot; N1 joint diff and C-V; dev panel R0,MCE with `DEV_PATHS`; `dev_panel_diff.py`; `run_pf_gates_only`; R0 mini on the eighteen arms at Q200 and `MINI_T=400` (arm list `rv_chain.sh:51`, the two runs `:53` and `:55`); the base step B0 when `BV3_BASE` is BV2's; evidence to `evidence/BV3_<label>_*`; tokens, never exit codes; `caffeinate -ims` | the stamp of the gate report is newer than the run's start (a stale report must not read as a pass) |
| `tools/bv3_digest.py` | numbers only: each kill clause's inputs per read, for the adjudication | — |

Each edit script takes the workspace root as an argument, refuses a path inside the repository, and reads the candidate value from P2's output file, not from this spec.

## What I could not determine

- The form K profile of consumption, business investment, hours and price on the CURRENT record. The numbers quoted are from October records (§1.-818 to -823, §1.-863) with different targets. P2 settles it.
- Whether business investment alone passes the walls: D12 never read it alone.
- Whether BV2 will have been applied when RUN-1 reaches this row, and what its re-mint does to any native. Section 5.5 is the design for that case; no number in this spec survives it.
- The cost of an HY read in the workspace: `dev_panel.m` runs R0 and MCE only (`dev_panel.m:6`). HY sign legs are left to the landing's light battery.
- P2's run time (15 min is a guess from TR2's two-host runs) and whether `equation.evaluate` builds consumption's four expectation terms one h parameter at a time as it does for dwellings; `simulation_properties_2026-10-13/tools/sp_d_pacnls.m` is the working precedent for that host.
- The record's own pilot log: I found the ex-2020-21 hours set only in D12's workspace pilot log. Its lag (0.2675, t 2.48) matches the record's block report, so I take the speed (0.0394, t 1.91) as the record's too. [inferred]
- The register entries of R214/R215, R466 and R492/R493 were not opened; they are cited from code comments and the gate report.

## 11 Verifier findings not accepted (STOP of 2026-12-03; every other finding is taken into sections 2, 4, 6, 7, 9 and 10)

- **Finding 8(4), second half: "disclosure 31 gives the hours pair's modulus as 0.64, not 0.66 (computed 0.632 at 0.30/0.40)".** Not accepted. `auspac/scenario/DISCLOSURES.txt:34` gives 0.64 in its opening sentence and then, in the bracket, "[superseded 2026-11-11 for the employment host ...: the employment pair has modulus 0.66 and a period of 12.9 quarters since review row 3.4 ...]": the current statement is 0.66. The 0.632 is sqrt(L1) = sqrt(0.40), the pair with `au_l_pac_L2` and `au_l_pac_L3` dropped; the equation carries both (`consumption_joint.mod:2921`, `AU_DLN_L2*au_l_pac_L2+AU_DLN_L2(-1)*au_l_pac_L3`), and the quartic at (0.30, 0.40, -0.0048, 0.0201) has roots of modulus 0.660253 (x2) and 0.214728 (x2), my numpy computation, equal to `auspac/aux/host_roots_pin.txt` row `employment`. K3 keeps 0.660 and its self-check. [stated]
- **Finding 8(1), the time: "a null R0+MCE panel took 630 s".** Accepted that D0 must be a null variant plus the plant in one `DEV_SWEEP` with `DEV_PATHS` (section 9), not the cost. The 630 s in `NULLM_RDRL1.out:9` is a cumulative lap that includes computing and caching the record panel (347 s, `:3`); the variant alone took about 283 s. With the record cached, two variants are about 10 to 12 min, listed as 12, not 20. [stated, the arithmetic mine]
- **Finding 1, the citation of the R0 base path as `RVT0_paths.txt:517`.** No change needed: the file holds the same panel twice (806 lines), and the eps_i `unemployment_rate_pp` R0 row is identical at `:114` and `:517` (MCE at `:316` and `:719`). The spec cites the first copy. [stated]

### 11.1 Build-fix round (2026-12-03, the build verifier's STOP on row BV3): amendments to this spec

- **Section 4, P2's frame and the expectation constant (build findings BV3.1, BV3.3, BV3.5).** The spec named only price for re-derivation. Rows MC14 and MC15 (`apply_review_rows.m:982-1008`) derive the expectation constant of consumption, business investment, dwellings and mining after the mint, so P2 re-derives it at every grid point and prints the MC14/MC15 assert per point; a candidate that fails the assert goes to the principal. The frame is `~/AUSPAC_devws` (re-synced per host on the record base, in place with a start-state manifest on the BV base), not a second scratch tree. [stated: the formula reproduces the four joint constants from the joint's own literals]
- **Section 6, N1 (build finding BV3.2).** The consumption allow-list names ROW CO2's four coefficients, which move with the consumption speed.
- **Section 9, the BV base (provisional decision of the main session, 2026-12-03: "the speed reads run on the BV-re-minted base if BV is adopted, else on the record; build both paths").** `BV3_BASE=bv2` (this build's older name for row BV) applies BV's set through `tools/bv3_bv_base.sh` by default, repairs a print-form RV104 abort once with BV's `bv_pin_recut.py`, and B0's pilot must return BV's R7/R8 joint byte for byte (N2 against R7). B0's kept base joint and every start stamp live under `build/BV3/tmp/`.
- **Not changed (build finding BV3.7).** (a) The block drivers seed `rng(20260820, 'twister')` at their tops (`employment.m:5`, `prices.m:31`, `business_inv.m:6`, `dwelling.m:6`, `mining.m:6`), so C-N does not depend on what ran before the driver in the pilot session; a C-N STOP is still read against the pilot log before the tool is called broken, because the driver's inputs (`dbase_updated.mat` as the whole pilot left it) can differ. (b) The workspace reads do not recalibrate; the digest prints, per leg, whether `auspac_baseline` reported its rebase calibration MATCHES or STALE, for the read and for its base, beside K7.


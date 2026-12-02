<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: bf1ff92 | flags:  | written: 2026-12-02 -->

# Verification of the external review against the model: exports, imports, the exchange rate and its equilibrium, net foreign assets

Read-only. No MATLAB was run. Model of record: `auspac/model/consumption_joint.mod`, joint 547db798bba7 (`model_facts.py --check`: FRESH).
Line numbers `:NNNN` are lines of that file unless another file is named. `[stated]` = read in code, a block report or a run log;
`[inferred]` = my arithmetic or reasoning from stated numbers. "My read" = Python on `auspac/data/dbase_updated.mat`
(`tools/trade_fx_reads.py` in this folder; it reproduces the block's own numbers exactly where a block number exists: `au_sp_rho` 0.4598 se 0.0778,
imports EC 0.1515 t 3.59 / lag 0.1455 t 2.21, `au_xnr_gamma` 0.5357 NW t 5.82). My reads are not AUSPAC artefacts: repeat in the block's frame before quoting.

Comments covered: 15, 61, 77, 84, 85, 111, 143, 145, 180, 205, 214, 224, 258, 279, 37, 46, 83, 175, 206, 254, 253, 301, 348, 95, 48, 72, 189.

## Summary

| n | title | verdict | importance for the model |
|---|---|---|---|
| 15 | Commodity receipts and NFA accumulation | TEST-NEEDED (a read; the accounting is PAPER-ONLY) | medium |
| 61 | FEER weights the mining-output trend | PAPER-ONLY | low |
| 77 | Investment income on the external stock | PAPER-ONLY | low |
| 84 | Sign of the exchange-rate adjustment | PAPER-ONLY | low |
| 85 | Equilibrium rate: 0.214 on history, 0.40 on projection | MODEL-DEFECT (an inconsistency, a stated limit of R470) | high |
| 111 | Gap law has no empirical content on history | EMPIRICAL-CHECK-NEEDED (ruled design, R477-R483) | medium |
| 143 | Provenance of the persistence 0.775 | DESIGN-CHOICE-RULED (R273, R409) | medium |
| 145 | Derivation of `au_theta_feer` | MODEL-DEFECT (derived from superseded elasticities) | medium |
| 180 | Commodity trend equals price on history | EMPIRICAL-CHECK-NEEDED | low |
| 205 | Cost of omitting the external closure | PAPER-ONLY | low |
| 214 | NFA linearised around the sample mean | DESIGN-CHOICE-RULED (R110/R111) for dilution; the return leg is a TEST | low |
| 224 | Belief partner does not follow the live AR(2) | DESIGN-CHOICE-RULED (insulated belief VAR), measured immaterial | low |
| 258 | Why the appreciation deepens | PAPER-ONLY | low |
| 279 | Defence of the 4 per cent appreciation | PAPER-ONLY (the evidence exists, XE1, and is weaker than the sentence) | low |
| 37 | Two NFA figures at Q200 | PAPER-ONLY (two builds) | low |
| 46 | NFA "inside tolerance by Q400" | PAPER-ONLY, the sentence is false of the record | medium |
| 83 | "Still moving at 250 years" | PAPER-ONLY, a mislabelled horizon (also in disclosure 98 and the register) | medium |
| 175 | Cointegration of the non-resource export target | EMPIRICAL-CHECK-NEEDED | medium |
| 206 | Import speed adopted on a t-test against zero | EMPIRICAL-CHECK-NEEDED | medium |
| 254 | Import ECM keeps the pandemic quarters | EMPIRICAL-CHECK-NEEDED | medium |
| 253 | Zeroed export short-run legs | DESIGN-CHOICE-RULED (row XT's rule; R434) | low |
| 301 | Export responses below the class band | PAPER-ONLY (a property of estimates) | low |
| 348 | Export weights and per-dollar import content | PAPER-ONLY | low |
| 95 | Import growth benchmarks | PAPER-ONLY (units right; one estimation point joins 254) | low |
| 48 | World-demand growth on the projection | PAPER-ONLY | low |
| 72 | Exchange-rate attributions | TEST-NEEDED (a read in MCE) | low |
| 189 | Evidence for the proposed closure | PAPER-ONLY | low |

Two defects (85, 145), neither a sign or unit error. One records error found on the way (83: disclosure 98(g) and register §1.-1221 label Q200 values
"250 years"). Four empirical reads were made and are below (85/111/143 on the exchange-rate gap; 175 exports; 206/254/95 imports).

---

## 15. Commodity receipts and NFA accumulation — TEST-NEEDED (medium)

**What the model does** [stated].
`AU_TB_EFF = AU_TB_GAP+au_tbn_on*(AU_TBN_GDP-AU_TB_GAP-X_AU_TBNREF)` (`:2849`), `au_tbn_on = 1`, so `AU_TB_EFF = AU_TBN_GDP - X_AU_TBNREF` and
`AU_TB_GAP` cancels. `AU_TBN_GDP = 100*(AU_SHE_X - AU_SHE_M)` (`:3848`), the nominal expenditure shares.
`AU_INC_OUT_GAP = AU_OWN_GAP+au_own_on*(AU_OWN_N-AU_OWN_GAP-X_AU_OWNREF)-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100+res` (`:2834`),
`au_own_on = 1`, so `AU_OWN_GAP` cancels too. `AU_OWN_N` (`:2840`) is 70 % (`au_phi_fo`) of mining GOS net of company tax, depreciation and royalties, over nominal GDP.
`AU_NFA_GDP = AU_TB_EFF + (1-au_theta_nfa)*AU_NFA_GDP(-1) - AU_INC_OUT_GAP + au_nfa_reval*(...)` (`:2843`).
The reviewer's algebra is exact: the commodity terms of `AU_TB_GAP` (`:2831`) and `AU_OWN_GAP` (`:2837`) are reporting proxies and reach nothing
(`AU_TB_GAP` is read only at `:2849`). The accounting itself is sound: nominal trade balance less the owners' net income.

**What the reviewer could not see** [stated, `research/model_build/programmes/ecbmc_review_fixes_2026-11-29/evidence/IHEL1_lr_R0_report.txt`, `IHEL1_q400_R0_report.txt`, this joint].
After the permanent +10 % commodity rise, R0: `AU_NFA_GDP` -9.0 / -16.3 / -20.1 % of quarterly GDP at Q100 / Q160 / Q200 and -28.5 / -29.7 at Q360 / Q400, still moving.
The reported `AU_TB_GAP` reads +0.47 and `AU_INC_OUT_GAP` +0.68 at Q400. So "does not run down the external position" (paper line 311) is false of the
record: about -7.4 % of annual GDP at 100 years. Disclosure 63's "-0.04" is the NFL1 build; ABL1 had -12.2 settled (§1.-1205, a ruling on it is listed as owed).
[inferred] The standing flow is about -0.15 % of quarterly GDP (the stock times the effective root 1-0.0118+0.00675); ABL1's flow was larger (-0.22) and its stock smaller only because
`au_theta_nfa` was 0.025 then (row EM made it 0.0118).

**Action.** Paper: replace the `tb_t` explanation by the `AU_TB_EFF`/`AU_OWN_N` account and give the size. Model: one R0 read of the arm dumping `AU_TB_EFF`, `AU_OWN_N`,
`AU_INC_OUT_GAP`, `AU_TBN_GDP` (no edit), so the -30 is split into volumes, the appreciation's valuation and the owners' income; then the owed ruling.
The LR report prints `AU_TB_GAP`, the proxy, not the flow that accumulates: add `AU_TB_EFF` to the probe's rows.

## 61. FEER weights the mining-output trend — PAPER-ONLY (low)

[stated] `AU_FEER_L = au_rho_wdrcap*AU_FEER_L(-1)+(1-au_rho_wdrcap)*(AU_WDR_DD-AU_WDR_DD_BAR-(AU_ELS_L-AU_QM_TREND-AU_ELSQ_BAR)-au_feer_qm_on*(1-au_feer_qm)*(AU_QM_TREND-X_AU_QMREF))` (`:2855`);
`AU_S_BAR = ... -100*au_theta_feer*AU_FEER_L ...` (`:2774`). The net coefficient on `AU_QM_TREND` is +0.186 inside the bracket, so a higher exogenous mining trend appreciates
(0.186 x 0.589 = 0.11 % per 1 %; disclosure 85's 0.55 % per 5 %). `AU_QNM_CYC`, the capacity built by mining investment, is not in `AU_S_BAR` at all.
After the +10 % commodity rise the long-run appreciation is 3.80 % (LR report, RER at Q400) = (0.214+0.185552) x 9.53 = 3.81: the two commodity terms alone, as the reviewer says.
`au_wd_on = 0`, so B452 (`AU_FEERW_L`) is built and unread.
**Action.** Paper wording. [inferred, not a finding] the calibration rule behind 0.186 (NFA unmoved after a capacity step) was applied to the exogenous trend only; whether investment-built
capacity should be read the same way is a design question nobody has posed. Not tested here: it needs a reference-path variable for `AU_QNM_CYC`, not a parameter switch.

## 77. Investment income on the external stock — PAPER-ONLY (low)

[stated] `:2834`: `-AU_NFA_GDP(-1)*au_chi_nfa_i*(au_i_ss+au_tp_ss)/100` with `au_chi_nfa_i = 0.5`, `au_i_ss = 1.0491`, `au_tp_ss = 0.3`: income on the stock's
DEVIATION at a fixed 0.675 % a quarter. So income does change as the stock changes; the return does not respond to any shock, and nothing is earned or paid on the inherited
position when rates move. Effective root of the stock 1-0.0118+0.00675 = 0.99495, a half-life of 137 quarters [inferred]. See 214 for the size of what is left out.

## 84. Sign of the exchange-rate adjustment — PAPER-ONLY (low)

[stated] `:2738`, live branch (`au_frb_on = 1`): `au_fr_rho*AU_S_GAP(-1)-(1-au_fr_rho)*au_frs_on*(AU_PV_FRB-X_AU_FRBREF)-au_stc_on*au_s_tot*(AU_PCOM_L-AU_PCOM_BAR)+AU_S_PREM`.
A higher expected real spread lowers the gap = appreciation. The model's sign is right (the monetary FX sign is walled); the sentence should say "toward minus the sum".

## 85. Equilibrium rate: 0.214 on history, 0.40 on the projection — MODEL-DEFECT (high)

**What the model does** [stated]. `AU_S_BAR = 100*(-au_theta_rer_com)*(AU_PCOM_BAR-au_pcom_norm) ... -100*au_pcib_theta*AU_PCIB_L` (`:2774`), `au_theta_rer_com = 0.214`,
`au_pcib_theta = 0.185552`. `AU_PCIB_L` smooths `AU_PCDV_L`, the trend's change SINCE THE LAUNCH (`:2801`, `:2804`), zero on history. History: `auspac/blocks/financial_anchors.m:28-31`
builds `AU_S_BAR = -0.214*100*(AU_PCOM_BAR - mean)` and `AU_S_GAP` is the real TWI less it (control RX-C1, `:41-43`); `AU_PCOM_BAR = AU_PCOM_L` on history (my read: max difference 0.0).
So every commodity move before the launch is priced at 0.214 for ever and every move after it at 0.40.
The register states it as a limit, not a decision: §1.-1205, "History keeps the ported 0.214 alone" (R470).

**The reviewer's test, run** (my read, 1993Q1-2026Q2; `tools/trade_fx_reads.py`):

| history gap built with a commodity loading of | sd | AR(1) | ADF(1) t | gap at launch | premium AR(1) (`au_sp_rho`'s rule) |
|---|---|---|---|---|---|
| 0.214 (the model) | 10.75 | 0.947 | **-2.35** | -18.6 % | 0.460 (se 0.078) |
| 0.30 | 9.17 | 0.922 | -2.93 | -17.1 % | 0.406 |
| 0.3996 (the projection's long run) | 8.40 | 0.897 | -3.56 | -15.3 % | 0.389 (se 0.081) |

5 % Dickey-Fuller value with a constant: -2.88. The model's history gap does not reject a unit root; it still loads on the commodity level at -18.97 % per unit log
(OLS se 2.07), i.e. the missing 0.19, which is XE1's own result seen from the other side (`research/model_build/programmes/export_level_nfa_2026-11-27/evidence/XE1.txt`:
levels loading 0.404, t against 0.214 +4.87).

**Why it matters for the model** [inferred]. (i) The launch: the gap the projection unwinds at 0.775 is -18.6 % against -15.3 % on a consistent history, 3.3 points of projected
depreciation that are an artefact of the split (the same class as §1.-1030's launch gap). (ii) `au_sp_rho` is estimated on that gap: 0.460 against 0.389. (iii) the native
persistence quoted against the ruled 0.775 (0.939-0.947) is inflated by the retained commodity component (0.897 on the consistent gap). IRFs are deviations, so only (ii) reaches them.
Not offsetting: nothing else re-bases the history gap (`AU_S_PREM`'s history is the gap's quasi-difference, `auspac/model/apply_review_rows.m:1211`).
The split itself (0.214 at once, the rest over three years) is ruled and tested (R470; SDL1's immediate 0.40 was a D3 kill) and is not what is wrong; a history built with the SAME
two-part filter would be consistent with it.

**Action.** A ruling question: build the history equilibrium with the model's own two-part law (0.214 on the level plus 0.1856 on a 0.944 smooth of it), re-estimate the premium,
one pilot and a light battery. Tier D proxy for the IRF part only: `DEV_SET="au_sp_rho=0.389"`. [superseded] (trial settings, or the record before this review, joint 547db798bba7)

## 111. Gap law has no empirical content on history — EMPIRICAL-CHECK-NEEDED (medium)

[stated] The reviewer is right on every fact. `X_AU_FRBREF` is the sum's realised value on history, so the bracket is zero there (`apply_review_rows.m:1200-1204`);
the commodity gap is identically zero on history (IHEL1 pilot log: "the commodity gap on history: sd 0.0000"); the premium's history is
`AU_S_GAP - 0.775*AU_S_GAP(-1)` (`:1211`) and `au_sp_rho` is its AR(1) through the origin. Both loadings are imposed: (1-0.775) on the sum is FR-BDF's form (R478),
`au_s_tot = 3` is the reference's ported value (row ST, disclosure 104). The gap form was chosen because the level form left a premium with sd 13 ending at -19.9 (`:1200` comment).

**A test the rulings did not have** (my read, the law in LEVEL form on history, the belief sum `AU_PV_FRB` demeaned, Newey-West 8):
`S - 0.775*S(-1)` on `-(0.225)*(PV - mean)`: loading **-0.32** (se 0.63; the law imposes +1: t against 1 = -2.08, against 0 = -0.50); with the lagged dependent variable -0.15 (se 0.44, t against 1 = -2.65).
Free: `S` on `S(-1)` and `-(PV-mean)`: rho 0.947 (se 0.032), loading 0.000 (se 0.124) against the law's 0.225 (t -1.8).
Earlier reads agree: SP.P6 found the UIP leg wrong-signed on the real TWI (§1.-901), XE1's real short-rate differential is +0.31 (se 0.59).
So the interest leg has no support on history and its imposed size is at the edge of rejection. It is the leg that carries the monetary transmission to the exchange rate
(-0.85 % per 100 bp), and it is FR-BDF's theory target, which the coefficient policy allows; the disclosure owed is that the data do not support it.
The commodity-cycle leg cannot be tested without a trend that differs from the price (180).

**Action.** Repeat the level-form read in the block's frame and disclose it beside `au_sp_rho`. Sensitivity at Tier D if wanted: `DEV_SET="au_frs_on=0"` (the interest leg off) to show how [superseded] (trial settings, or the record before this review, joint 547db798bba7)
much of each arm's exchange-rate response it carries.

## 143. Provenance of 0.775 — DESIGN-CHOICE-RULED (medium)

[stated] `au_fr_rho = au_s_rho = 0.775` (`:2486`, `:1608`) is the reference's `rho_s`, PORTED (`auspac/blocks/financial_block_report.txt:38`), kept by R273
(§1.-902: "au_s_rho 0.775 kept (calibrated against F15's 0.98)") and carried into the RBA-type form at "the ruled 0.775" (R409, §1.-1131) and into row UF (R478).
The free estimates are on record: 0.98 on the real TWI, t against 0.775 +10.7 (§1.-901); block report "native +0.938876". The knock-out that motivated keeping it: at 0.98 the
exchange-rate shock is -7.4 % at Q12 and the monetary response doubles (§1.-901). So it is not "matched to the Reserve Bank's estimated speed" by any artefact I found; it is a ported
calibration held against a significantly slower native estimate, and the provenance appendix's PORTED-BY-VALUE is the accurate label.
**What the reviewer's question adds** (my read). Since row UF the live law is the product of 0.775 and the premium's 0.46: an AR(2) with coefficients 1.235 and -0.356 (sum 0.878).
The free AR(2) on the gap is 1.147 (se 0.086) and -0.215 (se 0.086), sum 0.931, roots 0.91 and 0.24. The premium absorbs part of the gap between 0.775 and the data, not all:
the dominant root is 0.775 in the model and 0.91 in the data (0.86-0.90 on a history consistent with 85).
**Action.** Paper: say ported and held by ruling, give the free estimate and the test. Optional Tier D: `DEV_SET="au_fr_rho=0.911,au_sp_rho=0.236"` (⚠ `au_fr_rho` also scales the interest leg, 0.225 to 0.089). [superseded] (trial settings, or the record before this review, joint 547db798bba7)

## 145. Derivation of `au_theta_feer` — MODEL-DEFECT (medium)

[stated] `auspac/blocks/feer_theta.m`: `theta = w_x*x_wdr_eff/den`, `den = w_x*gamma_x - w_m*(w_m_ne*gamma_m_pne*(1-beta0_pm) + w_m_e*gamma_m_pe*beta0_pm_e)`,
`x_wdr_eff = (1-w_x_res-w_x_ag)*beta_x + w_x_ag`: net exports unchanged after +1 % of world demand, absorption fixed. `financial.m:752` calls it on `pprod`, the FROZEN REFERENCE's object.
With the reference's values (w_x 0.25, w_m 0.23, w_x_res 0.515788, w_x_ag 0.10, beta_x 1, gamma_x 0.3928, gamma_m_pne -0.8615, gamma_m_pe -0.19, w_m_ne 0.95, w_m_e 0.05,
beta0_pm 0.44, beta0_pm_e 0.8) I reproduce 0.5894640047 exactly. That answers the reviewer's request for the formula.

**The defect.** The register introduced the coefficient as "derived from the twin's own trade elasticities" (§1.-518). The model no longer carries three of those inputs:
the export price elasticity is `au_xnr_gamma = 0.5357` on non-resource non-farm exports since row XT (aggregate 0.2377 with the live farm share 0.0405, against the formula's 0.3928);
the farm share is 0.0405, not 0.10, and farm exports follow farm output, not world demand (`:3188`); the import gammas are -0.7935 and -0.0150 on the ABS fuel weights (`imports_block_report.txt`).
The same formula on the live values gives **0.675** (0.736 if farm exports are still credited with a unit world-demand elasticity) [inferred, my arithmetic]. No entry after row XT mentions it.

**Before calling it a defect I looked for the offset.** There is none: `au_theta_feer` is set once, by this call. But the direction of the fix is not a clean improvement on the record
(IHEL1 Q400, R0): after world demand +1 % the appreciation is 0.572 %, NFA stands at +1.29 % of quarterly GDP (a larger theta would shrink it) and the unemployment gap at +0.0048 pp
(a larger theta would widen it); after efficiency +1 % the mirror image (-1.29, -0.0049). External and internal balance pull the coefficient opposite ways; both residuals are small.
**Action.** Tier D: `DEV_SET="au_theta_feer=0.6748"`, read `eps_wdr`, `eps_eff_bar`, `eps_pop_bar_B` and the four LR arms. Then either re-point `feer_theta` at the live elasticities or [superseded] (trial settings, or the record before this review, joint 547db798bba7)
record 0.589 as a calibration (and drop "derived" from the paper). `au_feer_qm = 0.186` was calibrated at theta 0.589 and moves with it (disclosure 85 says so).

## 180. Commodity trend equals price on history — EMPIRICAL-CHECK-NEEDED (low)

[stated] `AU_PCOM_BAR = AU_PCOM_L` on history (`auspac/data/build_dbase.m`, "sets it = AU_PCOM_L"; my read: identical). So on history every commodity move is a trend move.
The loadings were not fitted on it: 0.214 is ported, 0.1856 calibrated on internal balance (R479). The reviewer's concern applies to the levels regression used as support (279):
XE1's error-correction form gives a long-run 0.355 (se 0.136) and a short-run 0.162 (t 3.1), so some of 0.40 may be cyclical co-movement; the direction is not established.
The cycle leg (`au_s_tot = 3`, i.e. 0.03 on impact and 0.13 in the long run of the gap law [inferred]) has never met data.
**Action.** If a history trend is ever built (a one-sided filter), 85's rebuild and this are the same job; until then disclose that the trend-cycle split exists only in simulation.

## 205. Cost of omitting the external closure — PAPER-ONLY (low)

[stated, this joint, R0] NFA outside 0.05 at Q200 after six temporary shocks: policy rate +0.10, government +0.86, exchange rate -3.81, inflation belief -2.21, term premium +0.74,
cost push +1.24; and still outside at Q400 after six (46). The reviewer's description is accurate and understates it. Paper wording.

## 214. NFA linearised around the sample mean — DESIGN-CHOICE-RULED for dilution; the return leg untested (low)

[stated] `au_theta_nfa = 0.0118` fixed (`:2843`); interest at a fixed rate on the deviation (77). Dilution at ACTUAL nominal GDP growth was built (row NL6-C1c, R111), passed its
controls and was reverted on a D3 kill; with it the no-shock NFA ratio drifted without bound (§1.-647). So the first omission is ruled with a test.
The second, returns on the inherited position, has not been tested. Size [inferred]: NFA is -96 % of quarterly GDP at 2026Q1 and -198 % on the sample mean (`data/bop_nfa_q.csv`, `nfa_pct`);
per +100 bp (0.25 a quarter) at `au_chi_nfa_i` 0.5 the extra income debit is 0.12 % of quarterly GDP a quarter at the launch stock, about -1.5 % of quarterly GDP cumulated over the
rule's path, the same order as the model's whole NFA response to that shock and of the opposite sign. NFA feeds only consumption's net-worth term (`au_c_nfa 0.0197`, `/400`, `:2525`), so
real variables would barely move.
**Action.** Disclose. Tier D if the NFA rows after rate shocks are to be quoted: one edit in `AU_INC_OUT_GAP` (`:2834`), `...*(au_i_ss+au_tp_ss)/100+res_AU_INC_OUT_GAP` ->
`...*(au_i_ss+au_tp_ss)/100+0.96*au_chi_nfa_i*AU_I_GAP+res_AU_INC_OUT_GAP`; read `eps_i` NFA (predicted to turn negative, about -1 at Q40) and consumption (predicted within 0.01 %).

## 224. Belief partner does not follow the live AR(2) — DESIGN-CHOICE-RULED, immaterial (low)

[stated] `AU_BS_S_GAP = 0.775*AU_BS_S_GAP(-1)+res_bs_s_gap` (`:2555`; the same line in the MCE and HY files), fired with `res_AU_S_GAP` (`auspac/parity/shock_defs.m:41`). The live gap is
0.775 on itself plus a 0.46 premium. So after a 10 % shock the partner reads 10, 7.75, 6.0 and the live rate 10, 12.3, 11.5 (record R0 path). The belief VAR's laws are the reference's and
are a closed item (the insulated belief VAR; disclosure 8).
Size [inferred from the loadings]: `AU_BS_S_GAP` is read only by `AU_PV_FRB` (-0.338 and +1.212 on the lag, `/100`, `:2741`), `AU_PV_I` (+0.0030, -0.0246, `/100`, `:2873`), `AU_PV_PID` and
`AU_PV_I_UIP` (both inside the switched-off branch) and `AU_PV_YH` at zero. On the 10 % shock that is about 0.02 % of the real exchange rate and 0.002 pp of the ten-year yield.
The reviewer's point is true and does not matter for any published number. **Action.** Paper: one clause. No test needed.

## 258. Why the appreciation deepens — PAPER-ONLY (low)

[stated] `AU_S_PREM = au_frb_on*au_sp_rho*AU_S_PREM(-1)+res_AU_S_GAP` (`:2744`): Q2 = 0.775 x 10 + 0.46 x 10 = 12.35 before feedback; the record path reads -12.28 (R0).
The premium deepens it, as disclosure 95 already says; the paper's "the gap law's persistence" is the wrong half.

## 279. Defence of the 4 per cent appreciation — PAPER-ONLY (low)

[stated, XE1] Levels OLS 0.404 (NW se 0.039), residual AR(1) 0.896, ADF(1) t -3.60 (Engle-Granger 5 % about -3.4, 1 % about -3.9 [inferred]); dynamic OLS 0.424;
the error-correction form 0.355 (se 0.136) with a correction speed of -0.067 (t -1.70), not significant; subsamples 0.35 to 0.44. The regressor is the real US$ commodity price,
not the terms of trade the Reserve Bank's equations use ("the panel has no terms-of-trade series"). 0.1856 is calibrated on internal balance; that the sum is 0.40 is agreement, not estimation.
So: cointegration at 5 % on the residual test, not on the error-correction test, and the RBA benchmarks are on a different regressor. Paper should say that. No model action beyond 85.

## 37. Two NFA figures at Q200 — PAPER-ONLY (low)

[stated] -1.9 (MCE -1.0, HY -1.7) is the full battery UFF1, joint 662c5b76bc38 (`auspac/probes/lr_neutrality_report.txt`, stamp 2026-11-27: -1.853 / -0.997 / -1.666), a model that still
had the leaky spread integral and the world-demand leg. -3.8 is the record, joint 547db798bba7, R0 only (IHEL1: -3.814). Same shock, same unit (% of quarterly GDP), two models:
row SD removed the integral in between. Forward-regime Q200 rows do not exist on the record. This is TRIAGE item A.

## 46. "Inside tolerance by Q400" — PAPER-ONLY, the sentence is false of the record (medium)

[stated, `IHEL1_q400_R0_report.txt`] At Q400 six NFA rows are OUTSIDE the 0.05 tolerance: consumption shock -0.21, government +0.25, exchange rate **-1.19**, inflation belief -0.73,
term premium +0.25, cost push +0.38. The probe labels them CONVERGING (R75, `auspac/probes/lr_probe.m:415-420`: monotone and at least halving is "accepted, disclosed -- not a FAIL"), so the count of
FAIL rows is five, and the paper turned "not FAIL" into "inside tolerance". The reviewer's arithmetic is right: -3.81 at Q200 to -1.19 at Q400 is a half-life of 119 quarters, against 137 from
the law's root (77). Disclosure 13's "about 30 quarters" predates row EM's `au_theta_nfa` and is stale for NFA.
**Action.** Paper: state the Q400 values and the label. Records: disclosure 13.

## 83. "Still moving at 250 years" — PAPER-ONLY, a mislabelled horizon (medium)

[stated] +0.95, -2.39, +0.78 are the SDL2 report's values at **Q200**: `research/model_build/programmes/export_level_nfa_2026-11-27/evidence/SDL2_lr_R0_report.txt` is stamped `T=200` and
reads eps_g +0.950612, eps_pibar_au -2.386298, eps_tp +0.778312. Register §1.-1221 ("56 -> 40 at Q1000") and disclosure 98(g) ("at 250 years") call that horizon 250 years; LGL1's report is
T=200 as well. The paper copied the label. On the record the same rows are +0.86 / -2.21 / +0.74 at Q200 and +0.25 / -0.73 / +0.25 at Q400. Nothing leaves tolerance and comes back:
there is no Q1000 read of these rows on this build.
**Action.** Correct the paper, disclosure 98(e) and (g) and the register line (the register and DISCLOSURES are outside this task's write scope).

## 175. Cointegration of the non-resource export target — EMPIRICAL-CHECK-NEEDED (medium)

[stated] `AU_X_NR_O = ... au_xnr_wdr*AU_WDR_L+au_xnr_gamma*AU_RER_PQ_GAP+au_xnr_tau*AU_XNR_TR` (`:3176`); estimation `auspac/blocks/exports.m:102-108`, no stationarity test in the block.
My read (1995Q1-2026Q2):

| | gamma | residual AR(1) | ADF(1) t |
|---|---|---|---|
| as the block (eight dummies) | 0.536 (NW t 5.82) | 0.725 | -4.05 (undummied quarters) |
| no dummies | 0.458 (NW t 4.01) | 0.879 | -3.05 (ADF(4) -3.68) |
| to 2019Q4 | 0.618 (NW t 11.4) | 0.745 | -3.89 |

The share `log X_NR - WDR` (ADF with trend -2.63) and the competitiveness gap (-1.92) both look integrated, so the Newey-West t is not the test. With one estimated slope and a trend the
Engle-Granger 5 % value is about -3.8 [inferred]: the residual is at the border with the dummies and short of it without. The gap in the dbase (`AU_X_NR_GAP`): ADF -2.91.
The elasticity moves 0.46 to 0.62 across the three fits; the pandemic dummies matter to it.
**Action.** Run the test in the block's frame and print it in the block report. Tier D sensitivity: `DEV_SET="au_xnr_gamma=0.458"` and `"au_xnr_gamma=0.618"` against the null
(⚠ a slope on a level term with the constant unmoved shifts the launch gap: read deviations only).

## 206. Import speed adopted on a t-test against zero — EMPIRICAL-CHECK-NEEDED (medium)

[stated] `AU_M_O` (`:3227`) has every slope imposed or derived and one estimated constant, so the Dickey-Fuller value with a constant applies to the gap. My read: the gap
`AU_M_O - log(AU_M)` has sd 0.052, AR(1) 0.912, **ADF(1) t -2.52** (ADF(4) -2.27) on 1995Q1-2026Q2: a unit root is not rejected. To 2019Q4 it is -3.34: stationary.
The gap ends at -0.118 (imports 12 % above target at the launch, the "load-bearing imports launch gap" of R127). So the reviewer's concern holds on the full sample and comes from 2020-26.

## 254. Import ECM keeps the pandemic quarters — EMPIRICAL-CHECK-NEEDED (medium)

[stated] `auspac/blocks/imports.m:209-213`: OLS on 1995Q1-2026Q2, no dummies, no intercept (the export host excludes 2020Q1-2021Q4, `exports.m:204`). My read, the block's regression and variants:

| sample / form | speed | lag |
|---|---|---|
| the block | 0.1515 (t 3.59) | 0.1455 (t 2.21) |
| excluding 2020Q1-2021Q4 | 0.1464 (t 3.40) | 0.1992 (t 2.62) |
| one dummy per quarter 2020-21 | 0.1464 (t 3.40) | 0.1992 (t 2.62) |
| with an intercept | 0.1515 (t 3.70) | 0.0981 (t 1.49), intercept 0.0063 (t 2.94) |
| to 2019Q4 | **0.3278 (t 6.08)** | 0.0971 (t 1.25) |

The eight pandemic quarters are not what decides either adoption. Two other things are. (i) The speed halves when 2022-26 is added: before 2020 it is 0.33. (ii) The lag fails 1.96
once an intercept is allowed, and the intercept is significant: the equation subtracts `au_g_m/100 = 0.005537` from import growth whose history mean is 0.0136, and `AU_G_IAD = 0.0075`
from index growth whose mean is 0.0084 (95), with no constant to absorb the difference.
**Action.** A ruling question for the imports block: sample and intercept. Tier D (imports are not a PAC host, nothing is minted): `DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"`. [superseded] (trial settings, or the record before this review, joint 547db798bba7)

## 253. Zeroed export short-run legs — DESIGN-CHOICE-RULED (low)

[stated] `au_x_us`: `exports.m:201-208`, row XT's own rule, "|t| >= 2 ships the estimate; else IMPOSED 0"; estimate +0.1449, t 1.86, ex 2020Q1-2021Q4; the reference's `b2_x` is 0.0220
(`exports_block_report.txt:17`). So it IS an exception to the general fallback (keep the ported value), made by the row. `au_x_fx = 0`: R434, §1.-1168 (`exports.m:48`): the level term and the
target's elasticity together gave 1.36 on the gap; the reference's `b3_x` was 0.10. The reviewer's last sentence is right: the target's change still passes at `au_x_do = 0.30` in the same quarter.
The reviewer adds no test. Paper: give 0.022 and 0.10 and say the rule.

## 301. Export responses below the class band — PAPER-ONLY (low)

[stated] Resource exports are 0.516 of exports (`au_w_x_res`) and follow mining output (`:3197`), with `au_b_xres = 0`: no price response. Non-resource exports read competitiveness at
0.536 in the target (estimated) and close 0.185 of the gap a quarter. [inferred] The aggregate long-run price elasticity is about 0.24, reached slowly: 12 % of appreciation gives -1.12 % at Q5
(record), 0.85 % gives -0.09 %. That is the common mechanism the reviewer guesses. Bands are comparators (ruled 2026-08-18): disclose, do not tune. Optional read: `DEV_SET="au_xnr_gamma=0.8112"` [superseded] (trial settings, or the record before this review, joint 547db798bba7)
(the reference's re-expressed value) shows the band is not reached that way either [inferred: about -0.13 % per 100 bp].

## 348. Export weights and per-dollar import content — PAPER-ONLY (low)

[stated, disclosure 54] Per dollar, against the blended export content: resource 0.63, farm 1.17, non-resource non-farm 1.41. The weights 0.0429 / 0.0825 / 0.0062 are share times content;
0.0429/0.1316 = 0.326 against a value share of 0.516 gives 0.63 [inferred, agrees]. The paper's ranking is right and should print the intensities.

## 95. Import growth benchmarks — PAPER-ONLY (low)

[stated] `AU_G_IAD` is FRACTION a quarter: `auspac/data/build_dbase.m:1282` (`g_iad_s = m5.g_y/100`, a constant 0.0075 on history), `auspac/parity/auspac_baseline.m:964-975`
("set to g_y* directly, NO x100"). `diff(AU_IAD_L)-AU_G_IAD` at `:3224` therefore needs no bridge: no unit error. `au_g_m = 0.5537` is %/q with a visible `/100`.
On history `AU_G_IAD` is a constant, not realised growth, so the unit-coefficient term IS in the fit (moved to the left, `imports.m:210`). On the projection `AU_G_IAD = g_EFF + g_LSUP = au_g_m/100`,
so the reviewer's zero-gap condition holds exactly on the balanced path. On history the two benchmarks differ (0.0075 against 0.005537) in an equation with no intercept: see 254.

## 48. World-demand growth on the projection — PAPER-ONLY (low)

[stated] `auspac_baseline.m:720` (`wdrwin = 'bgp'`), `:890-906`, `:955-962`: on the projection `AU_WDR_L` grows at `g_EFF + g_LSUP` (0.5537 % a quarter), not at its measured history drift
(1.27-1.30), and `AU_G_WORLD` is set to the same rate (asserted equal). History keeps the sample mean (`build_dbase.m:780-788`). The share trend `AU_XNR_TR` is frozen on the projection
(`exports_block_report.txt`). So the non-resource target grows at the common rate by construction, and the forecast and the balanced-growth probe use the same `auspac_baseline` defaults.
The paper's "extrapolated at their own measured drift" is wrong for world demand: its growth steps down at the launch. Worth a disclosure line as a forecast property.

## 72. Exchange-rate attributions — TEST-NEEDED, a read (low)

[stated] R0: `AU_PV_FRB` (`:2741`) is a literal on belief states plus four live terms: `AU_I_GAP` (6.24), `AU_PI_US_GAP`, `AU_PI_M - au_pi_ss` (-0.024), `AU_DPCOM`, and the US rate.
A cost-push or term-premium shock has no belief partner (disclosure 8), so in R0 the sum moves through the policy-rate gap and, marginally, import-price inflation. Domestic expected inflation is not
in it. The paper's attribution is right for R0 and by construction, not as a result.
MCE and HY: `AU_PV_FRB = ((AU_I_GAP-(AU_I_US-AU_IBAR_US))-(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))-X_AU_FRBREF)+0.92*AU_PV_FRB(+1)` (`consumption_joint_mce.mod:2677`, `_hyb.mod:2652`).
After a cost push inflation is above target for about a year and then below it while the price level returns to its path (disclosure 17), so from the second year the expected real spread is
positive whatever the policy rate does. The reviewer is right that the extrema cannot apportion it; I expect the disinflation leg to be a large part of the forward regimes' appreciation [inferred, not run].
**Action.** One MCE run of `eps_pQ_nm` and `eps_tp` dumping `AU_I_GAP`, `AU_PI_GAP_TAR` and `AU_PV_FRB`, and the two discounted sums. No edit.

## 189. Evidence for the proposed closure — PAPER-ONLY (low)

[stated, §1.-1217] The trial closure IMPOSES internal balance: one step of the equilibrium at Q1, found by a secant until the unemployment gap over the last 40 quarters of a 320-quarter solve
is zero, then checked at Q380. "Well-posed" (R491) = commodity +10 %, world demand +1 %, efficiency +1 %. Public spending +1 % of GDP was run and reported (-0.0039 pp, not zero); the permanent
private-demand shift was not run. NFA does not settle under it (-33.6 % of quarterly GDP at Q320); W3e fails on two hosts; MCE only. The paper's sentence should carry those four facts.

---

## Tier D runs proposed (in order of value)

1. `DEV_SET="au_theta_feer=0.6748"` (145): world demand and the supply arms; LR arms for NFA and the unemployment gap. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
2. `DEV_SET="au_ecm_pac_m=0.3278,au_m_pac_L1=0.0971"` (206/254): every demand arm's imports and GDP. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
3. `DEV_SET="au_sp_rho=0.389"` (85, the IRF part): `eps_s` only. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
4. `DEV_SET="au_xnr_gamma=0.458"`, then `0.618` (175): exports on `eps_s`, `eps_i`. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
5. Optional: `DEV_SET="au_fr_rho=0.911,au_sp_rho=0.236"` (143); the `AU_INC_OUT_GAP` edit (214); `DEV_SET="au_frs_on=0"` (111). [superseded] (trial settings, or the record before this review, joint 547db798bba7)

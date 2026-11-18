# Programme A3, group TR: exports' price and share terms, the US gap in exports, and R0's UIP present value

<!-- model-sha1: 124cabfbb2df2dee114436db1dadc4d7e4f70f5f | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

Design spec. No MATLAB was run. Findings: audit 3 item 4 (C T1, T2, T3), item 11 (C X1) and the trade part of item 12 (C T4); ruling R448 (§1.-1184):
test and fix all. Joint `auspac/model/consumption_joint.mod`, hash `124cabfbb2df` [stated: `git hash-object`]; values from `model_facts.py` (FRESH)
[stated]. References: the page-tagged extractions of `references/wp736.pdf`, `FR-BDF-update.pdf`, `ecb-base.pdf`, `ecb-mc.pdf` (page = PDF page).
**Numbers marked PREVIEW** come from a Python mirror of the data test that I ran read-only on `auspac/data/dbase_updated.mat` (scratch
`.../scratchpad/a3_TR/preview.py`, `preview2.py`). They are a measurement, not the MATLAB draft's output, and the main session should quote
the MATLAB report. The preview reproduces both of the block's own controls (row 1.7b's speed 0.0499, t 2.64; the resource host's 0.8822 and 0.7222).
`$T` = `research/model_build/programmes/close_out_2026-11-13/tools/a3`; `$WS` = `~/AUSPAC_devws`.

Deliverables: `$T/tr_exports_t0.m` (data test, DRAFT, not run); `$T/dev_patch_tr_xres.py`, `$T/dev_patch_tr_uip.py` (validated on copies, §7);
`$T/tr_arm_paths.m` + `$T/tr_ws_run.sh` (a probe that reads arms on paths, DRAFT, not run: it is `cl_arm_paths.m` with a size and kind per
exogenous, a `decay` kind and optional names).

---------------------------------------------------------------------------------------------------------------------------------------------------
## T1. Only non-resource exports read a price (finding 4)

**T1.1 Finding.** Joint `:2976-2980` [stated]:
`[name='AU_X_NR'] diff(log(AU_X_NR)) = au_g_x/100 + au_ecm_pac_x*AU_X_NR_GAP(-1) + au_x_pac_L1*(diff(log(AU_X_NR(-1))) - au_g_x/100) + au_x_do*(diff(AU_X_NR_O) - au_g_x/100) + (au_x_us*AU_YHAT_US/100 + au_x_fx*AU_S_GAP/100)/(1 - au_w_x_res) + res`
`[name='AU_X_NR_O'] AU_X_NR_O = au_exp_tar_const + au_xnr_wdr*AU_WDR_L + au_xnr_gamma*AU_RER_PQ_GAP + res_AU_X_NR_O`
`:2995` `diff(log(AU_X_RES)) = diff(AU_X_RES_O(-1)) + au_xres_a*(diff(AU_X_RES_O) - diff(AU_X_RES_O(-1))) + au_ecm_xres*AU_X_RES_GAP(-1) + res`;
`:3001` `AU_X_RES_O = log((AU_Q_M - AU_XR_M*AU_MN_DOM)/(AU_XR_M*au_mn_xres_c))` (mining output not used at home); `:2992` `AU_X_AG_O = log(AU_Q_AG) + const`.
Sources `auspac/blocks/exports.mod:239-268`, `exports.m:92-93` (derived loadings), `:127-163` (resource and farm hosts), `:164-195` (row 1.7b).
Live values [stated, model_facts]: `au_xnr_gamma` 0.8112 DERIVED = `au_gamma_x` 0.3928 (PORTED, `gamma_x`, `archive/au_pac.mod:1375`) / (1 - `au_w_x_res`
0.515788, PORTED); `au_xnr_wdr` 1 (imposed by construction); `au_ecm_pac_x` 0.0499, `au_x_pac_L1` -0.2158, `au_x_do` 0.2616 ESTIMATED (row 1.7b);
`au_x_fx` 0 (row 1.7a, R434); `au_x_us` 0.022 PORTED (`b2_x`, "insig", `au_pac.mod:1319`); `au_g_x` 0.5537 %/q; `au_xres_a` 0.8822,
`au_ecm_xres` 0.7222, `au_xag_a` 0.3751, `au_ecm_xag` 0.1018 ESTIMATED. Units: `AU_RER_PQ_GAP = (AU_PCM_AUD_L - AU_PQ_NM_CYC)/100` (`:2959`) is
FRACTION, + = foreign price in A$ up = real depreciation; `AU_E_L` (`:2890`) moves one for one with `AU_S_GAP + AU_S_BAR`, so `AU_RER_PQ_GAP`
moves as `(AU_S_GAP + AU_S_BAR)/100` up to `res_AU_E_L` [stated: the two equations]. Launch volume shares 0.411 / 0.542 / 0.047 [stated:
dbase at 2026Q2]. So the total-export price elasticity is 0.411 x 0.811 = 0.333 in the long run; the resource and farm hosts have none.
Arithmetic, the non-resource law alone, a permanent 1 % real appreciation, total exports [inferred; it reproduces the audit's -0.087/-0.139]:
Q1 -0.087, Q4 -0.104, Q8 -0.139, Q20 -0.215, Q40 -0.282, long run -0.333.
A resource-export wedge goes to inventories: `AU_BUF_M = AU_Q_M - AU_XR_M*(AU_MN_DOM + AU_X_RES*au_mn_xres_c)` (`:3016`) enters `AU_IV_L` one for one
(`:3334`) [stated]. A permanent price term in the resource TARGET would therefore be a permanent inventory FLOW, which is not admissible; only a
short-run term, or a price term in mining OUTPUT, is coherent [inferred].

**T1.2 History.** Reference: `b_xres = 0.0` "RER (s_gap) elasticity of resource exports (calibrated 0; insig)" (`archive/au_pac.mod:1576`), still
asserted 0 by `auspac/blocks/supply.m:162` [stated]; the rationale's "maintained doctrine that resource volumes are RER-inelastic (price-taker capacity
exports)" (`research/AU_PAC_MODEL_RATIONALE.md:2540-2543`) [stated]. XM-T3 (§1.-32, 2026-08-10/11; `data/pac_blocks/results_trade_relprice_xm.txt`
Q3) [stated]: on TOTAL exports competitiveness 0.3928 (HAC t 13.5, EG ADF -3.14; pre-COVID 0.3833, ADF -2.15), adopted as `gamma_x`; on NON-RESOURCE
exports (ll series, farm included) 0.6566 (t 13.4, ADF -3.25) full, 0.5999 (t 14.0, ADF -2.66) pre-COVID; none cointegrates at 5 %. Rows 1.7a (R434,
§1.-1168: the growth law's own FX level term off), 1.7b (§1.-1170, R435; disclosure item 69): the speed estimated, 0.0499 (t 2.64) ex 2020-21, 0.016
(t 0.8) full, 0.014 (t 0.5) to 2019Q4. Disclosures [stated, `auspac/scenario/DISCLOSURES.txt` items 12, 62, 69 = file lines 15, 68, 75]: item 69
carries the speeds and "total exports -0.80 %" on the 10 % appreciation (comparator -3.55..-2.25); item 12 world demand. The decomposition by export
type is not disclosed anywhere [stated: grep of `w_x_res`, `resource exports` in DISCLOSURES and the register].

**T1.3 Reference forms** [stated, read in the extractions]. FR-BDF 2019 eq. 70 (p. 74): `x* = b0 + d_W + b1(pX - pCX) + b2*omega`, Table 4.6.20
(p. 74): b1 -1.27 (s.e. 0.41), b2 -0.63 (emerging-country weight); eq. 71: `dx = b0*d dW(-1) + (1-b0)*dq_bar + b1(x - x*)(-1)`, b0 0.83, speed -0.15
(0.06). FR-BDF 2026 eq. 104 (p. 83), Table 3.8.2 (p. 84): -1.097 (0.37), omega -0.63; eq. 105 (p. 84), Table 3.8.3: world demand 0.97, speed -0.14
(0.05), COVID dummies. ECB-BASE eq. 28-29 (pp. 26-27), Table D.7 (p. 99): relative price -0.5445 (0.118), **time trend -0.0021 (0.0003)**, speed
-0.072 (0.068), world demand 0.89, the change of the effective rate 0.197 (0.416). ECB-MC eq. 19-20 (pp. 40-41), Table 5 (p. 63): -1.03..-1.16,
**export trend** -0.006..+0.001, speed -0.098..-0.104 (s.e. ~0.09-0.10), the change of the relative export price -0.16 (0.19). All are on TOTAL
(or extra-area) exports of economies without a resource sector. Their price is the export deflator over competitors' prices, AUSPAC's is the
competitor price over the VA price (C's report converts 0.81 to ~1.7 on the reference measure [inferred there; not re-derived here]).

**T1.4 Options for the resource and farm hosts (finding 4 (ii)).** (a) PREFERRED: accept as design and DISCLOSE with the decomposition
(shares 0.411/0.542/0.047, long-run total 0.333 = 0.411 x 0.811, the Q8 path above, and that the reference families have no resource sector);
resource volumes are capacity-driven, and the price reaches them through mining investment (the A$ commodity price in the mining PAC) and so through
capacity. (b) A SHORT-RUN price term in the resource law (`dev_patch_tr_xres.py`): it fades within about two quarters (`au_ecm_xres` 0.72,
`au_xres_a` 0.88) and shows up in inventories rather than in GDP, so it cannot raise the Q8 elasticity [inferred]. Recommend (a) unless the
data test (PART D, rule R-XRES below) licenses (b). PREVIEW, Part D: every candidate (the change of `AU_RER_PQ_GAP`, of the real exchange rate, of the A$
commodity price, same quarter and one lag) is WRONG-SIGNED or insignificant in all three samples, e.g. primary dRER -0.044 (t -0.80 / NW -0.66)
on the host's range, -0.072 (t -1.29) ex 2020-21 [stated: preview]. That agrees with the reference's "insig".
**Decision rule R-XRES (in `tr_exports_t0.m`'s header, written before the MATLAB run):** build (b) iff the primary candidate (the same-quarter
change of `AU_RER_PQ_GAP`, the host's regression and range) is > 0 with |t| >= 1.96 under OLS AND Newey-West(4) and keeps its sign in the other
two samples; the secondary candidates cannot license a build alone. Otherwise (a).
Farm: the same argument; farm exports follow farm VA at theta = 1 (R414). Not tested separately [assumed-absent need: 4.7 % of volume].

---------------------------------------------------------------------------------------------------------------------------------------------------
## T2. The non-resource target: ported elasticity, no share trend, unstable speed (finding 4)

**T2.1 Finding.** `exports.m:93` sets `au_xnr_gamma = au_gamma_x/(1 - au_w_x_res)` = 0.3928/0.4842 = 0.811: the reference's TOTAL-export elasticity
re-expressed on non-resource + farm. Since row FS3 split farm off, the host is 0.411 of volume, so it delivers 0.333 on the total, not 0.393 [stated
arithmetic]. The only estimated object in the target is the constant (`exports.m:99-103`, dyn_ols with every slope imposed) [stated]. The target has
no market-share term. Row XC's Tier 0 (§1.-1161) found that neither form cointegrates and that "both gaps drift -1.3...-1.5 %/yr" [stated]: that is a
share trend, and a missing trend in a levels relation biases the error-correction speed toward zero [inferred].

**T2.2 Data test (`$T/tr_exports_t0.m`; DRAFT).** CWD `auspac/blocks`; it reads a temp copy of `../data/dbase_updated.mat`, the block's range rule
(`exports.m:16-20`, 1995Q1 on) and the joint's live parameters; it ASSERTS two controls (row 1.7b's ec equals the live `au_ecm_pac_x` to 1e-6; the
resource host reproduces `au_xres_a`, `au_ecm_xres` to 1e-6), so a stale dbase stops it. PART A: `log X_NR - AU_WDR_L` (unit world demand, as every
reference) on A0 (live, gamma imposed), A1 (gamma free), **A2 (gamma free + linear trend, GOVERNING: ECB-BASE/ECB-MC's form)**, A3 (gamma imposed +
trend), A4 (gamma free + broken trend, a DIAGNOSTIC: no reference uses a break; FR-BDF's share term is the emerging-country weight, not a break),
A5 (total exports, for comparison); static OLS and DOLS(2,2), Newey-West(8); the residual's ADF(4) against approximate 5 % values -3.34 / -3.78
(trend) / -4.99 (Gregory-Hansen). Samples: the block's (COVID quarters dummied in levels, dropped from the ECM), full, to 2019Q4. PART B: the speed
re-estimated on each fitted target in row 1.7b's exact frame (no constant, `au_g_x` imposed, `au_x_us` on the left), plus a with-constant line. PART C
= T4. PART D = T1. PART E: the shares and the long-run total elasticity.
**Decision rule R-T12 (header of the script, before the run):** ADOPT A2 iff (a) gamma > 0, |t| >= 1.96 (NW(8)) in OLS and DOLS; (b) trend |t| >= 1.96;
(c) residual ADF <= -3.78 OR the Part B ECM t >= 3.69 (Banerjee-Dolado-Mestre, approximate); (d) Part B speed > 0, |t| >= 1.96. Then ship gamma, the
trend and the constant at their estimates, and the speed, own lag and target-change term from Part B (a leg with |t| < 2 imposed 0, row 1.7b's
rule). Without (c): ADOPT-WITH-DISCLOSURE (the principal confirms). (b) fails: the same tests on A1. Neither: KEEP and DISCLOSE (the 0.411
re-expression then goes to the principal as T2's separate question).
**PREVIEW** [stated: preview, not the MATLAB run]: A0 ADF -1.69 (block) / -1.42 / -0.82. A1: gamma 1.17 (NW t 8.0), ADF -2.13. **A2: gamma 0.536
(NW t 5.8; DOLS 0.566, t 5.6), trend -0.441 per 100 q = -1.77 % a year (t -6.8), ADF -3.85** on the block sample (full -3.69, to 2019Q4 -3.16).
A3: trend -1.43 % a year, ADF -3.62. A4: break 1999Q3, ADF -3.76 (no break by GH). A5 total: gamma 0.77 (no trend), 0.56 with a trend
(-0.59 %/yr, t -3.7). **Part B on A2's target: ec 0.183 (t 5.38) ex 2020-21, 0.106 (t 2.93) full, 0.196 (t 3.99) to 2019Q4; L1 -0.227, do 0.294**
(with a constant: 0.179 / 0.106 / 0.200). On A1: 0.071 (t 3.55) / 0.022 / 0.045. On the live target: 0.0499 / 0.016 / 0.014 (= row 1.7b).
Read: the trend makes the target cointegrate at the margin on the block sample (not on the other two), and the speed becomes significant
and STABLE across the three samples, close to FR-BDF's 0.14-0.15 and ECB-MC's 0.10. Under R-T12 the preview would ADOPT A2. ⚠ gamma FALLS (0.811 to
0.536), so the long-run total elasticity falls (0.333 to 0.220) while Q8 rises (-0.139 to -0.165) [inferred: the non-resource law alone,
`au_xnr_gamma` 0.5357, ec 0.1825, L1 -0.227, do 0.294: Q1 -0.065, Q4 -0.118, Q8 -0.165, Q20 -0.212, long run -0.220]. That is further from
FR-BDF's long run, but it is an estimate, and the rule "never impose a stylised fact against a significant estimate" applies; disclose it against
the references.

**T2.3 Carrying the trend on the projection.** The model has no deterministic trend in simulation except through reference exogenous. Landing
form: a new exogenous `AU_XNR_TR` (history = the quarter index / 100, built where `exports.m` builds the target), read as
`+ au_xnr_tau*AU_XNR_TR` in the target (`exports.mod:253`, a new parameter ESTIMATED). On the projection `auspac_baseline` holds every exogenous
level at its terminal value unless it is in `TRENDS` (`auspac_baseline.m:14, :823`) [stated], so the trend is FROZEN: a level constant, zero in
every deviation, and non-resource exports grow with world demand on the projection (the BGP and `au_g_x` are unchanged). It matters for the
ESTIMATES of gamma and of the speed, which is the point. Alternative (not recommended): extend the share loss on the projection (a `TRENDS`
entry): a BGP change, with every long-run export row moving.
Landing = a RE-ESTIMATION (pilot), not gap form: `exports.m` fits gamma, tau and the constant by explicit OLS with COVID dummies (dyn_ols cannot
take the dummies), `:93` stops deriving `au_xnr_gamma`, and row 1.7b's block (`:164-195`) then re-estimates the speed on the new `AU_X_NR_O`
unchanged. The history of `AU_X_NR_O`, `AU_X_NR_GAP`, `AU_X_O` and the no-shock path move. Tags: `au_xnr_gamma`, `au_xnr_tau` ESTIMATED (Check V);
Check ROOTS re-pin (the export root 0.96 falls toward ~0.8 [inferred]); Check I (+1 shock, +1 parameter).

**T2.4 Tier D (after the data test; the values below are the PREVIEW's, replace them with the MATLAB report's).** A parameter-only switch:
the frozen trend is a constant, so Tier D cannot see it except through the estimates it changes. The no-shock path moves (gamma times the
launch `AU_RER_PQ_GAP`, -0.277 [stated: dbase 2026Q2]), so read deviations; the constant is not set (the pilot re-fits it).
`env DEV_MCE=1 DEV_SET="au_xnr_gamma=0.5357,au_ecm_pac_x=0.1825,au_x_pac_L1=-0.227,au_x_do=0.294" DEV_CERTS=eps_s,eps_wdr,eps_i,eps_tot_perm,eps_g,eps_eff_bar zsh auspac/run_dev.sh TRG1` [superseded] (a design-time test setting, not the model's value)
Sensitivity, T2's re-expression alone (the reference's total basis on the 0.411 share, 0.3928/0.411): `DEV_SET="au_xnr_gamma=0.9557"` label TRG0. [superseded] (a design-time test setting, not the model's value)
**Read:** eps_s exports (record R0 -0.80 / MCE -0.79 %): the peak comes earlier and its size changes by roughly -30 to +30 % [inferred: faster
speed, lower gamma, on a decaying appreciation]; eps_wdr exports (record +0.149 @Q14 R0; band 0.34..0.95): the faster speed raises the early
response, and the FEER's offset falls with gamma (0.536 x 0.59 against 0.811 x 0.59) [inferred]; the R0 LR mini, home-only supply arms: exports
LR +0.78 -> about +0.71 (REPORT rows, R429c), NFA rows (item 63: -0.01..-0.06 % GDP) may move. **Reject** if any class exports cell changes sign,
or an NFA LR row on a walled arm fails.

---------------------------------------------------------------------------------------------------------------------------------------------------
## T3. World demand reaches non-resource exports only; the US gap is not linked (finding 4 (iii))

**T3.1 Finding.** `AU_WDR_L` (exogenous, a log level, in auspac_baseline's `TRENDS`) is read by `AU_X_NR_O` (x1) and by `AU_WDR_DD = AU_WDR_DD(-1) +
diff(AU_WDR_L) - AU_G_WORLD/100` (`:3283`). `AU_WDR_DD` feeds only `AU_FEER_L = 0.9*AU_FEER_L(-1) + 0.1*(AU_WDR_DD - AU_WDR_DD_BAR - (AU_ELS_L -
AU_QM_TREND - AU_ELSQ_BAR))` (`:2659`), and that feeds `AU_S_BAR = ... - 100*au_theta_feer*AU_FEER_L` (0.589, `:2608`), so +1 % world demand
appreciates the equilibrium rate 0.59 % [stated]. `AU_WDR_CAP` (`:3286`) smooths the EXOGENOUS `AU_WDR_DD_BAR` and is what market potential reads
(`au_kappa_xq` 0.24 x (`au_chi_wdrcap` 1) x `AU_WDR_CAP`, `:3289`), so no world-demand SHOCK reaches potential (R429b) [stated]. Net long run on total
exports about 0.411 x (1 - 0.811 x 0.59) = 0.21 [inferred]. `AU_YHAT_US` (`:2461`, AR 0.8057 on its own residual) separately drives commodity
prices (`AU_DPCOM`, `:2470`, /100), the mining gap (`:3022`), non-market output (`:3319`), the US rule and Phillips curve (`:2599`, `:2605`), and
non-resource exports (T4). The class arm `eps_wdr` (`auspac/parity/shock_defs.m:58`) moves `AU_WDR_L` alone. Record R0: exports +0.149 % @Q14, LEAD
+0.096 @Q1; GDP -0.038 at the horizon (band 0.105..0.21) [stated: class_table_report.txt :284-320].
**T3.2 History.** R428/R429 (§1.-1161), disclosure items 12 and 62; R358 (§1.-1050: world demand's long run is the N4.1 permanent-gap class, R108).
**T3.3 Reference.** Unit long-run elasticity everywhere (T1.3); FR-BDF 2026's foreign-demand shock is a 1 % rise in external demand alone, exports
+0.97 % on impact (p. 104) [stated]. No reference links a world-demand shock to a foreign activity gap in its standard arm.
**T3.4 The read (no change to the record's arm set).** `tr_arm_paths.m` reads arms on paths in the dev workspace. Arms are defined in
`auspac/parity/shock_defs.m` (the class set) and read by `auspac/probes/class_table_probe.m` and `dev_panel.m`; none is touched.
`env TR_NOVARIANT=1 TRA_REGIMES=R0,MCE TRA_ARMS='wdr:AU_WDR_L=0.01/level;yus_pair:res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;yus_live:res_AU_YHAT_US=1/res;wdr_temp:AU_WDR_L=0.01/decay/0.8057;link_perm:AU_WDR_L=0.01/level+res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;link_temp:AU_WDR_L=0.01/decay/0.8057+res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res' TRA_VARS='log:AU_X,log:AU_X_NR,log:AU_X_RES,log:AU_YER,log:AU_HH_COR,AU_S_GAP,AU_S_BAR,x100:AU_PCOM_L,AU_I_US,AU_I_GAP,AU_PV_I_UIP,x100:AU_QM_GAP' zsh $T/tr_ws_run.sh TRT3`
The US-gap arm fires the live and the belief residual by the same amount: the reference's eps_q_us enters both laws (`au_pac.mod:2109, :2323`),
the `belief_partner.m` rule (that table has no US row because no arm shocks the US gap) [stated]. In MCE the two `link_*` arms print MIXED
(`pf_solve_auspac` applies one scalar shock and one shape per arm, `:165-175`): read MCE as `wdr` + `yus_live` and `wdr_temp` + `yus_live`, and check
that superposition holds in R0 (`link_perm` against `wdr` + `yus_pair`). **Control:** `wdr` R0 exports must equal the class table's eps_wdr
(+0.149 @Q14, LEAD +0.096 @Q1) to the third decimal. **Read, not walled:** total exports against the band 0.34..0.95 on `link_perm` and `link_temp`;
which channel carries the difference (commodity price, the A$ through the UIP leg (X1, so read it again with `TR_PATCH=$T/dev_patch_tr_uip.py`),
non-resource exports through `au_x_us` (T4)). What would change the design: if the linked arm lands inside the band and the pure arm does not,
the comparator is a linked shock and disclosure item 12 should say so; nothing here proposes a new class arm.

---------------------------------------------------------------------------------------------------------------------------------------------------
## T4. The US gap in non-resource exports: a ported impact value beside a re-estimated speed (finding 12, trade part)

**T4.1 Finding.** `au_x_us` 0.022 PORTED (`b2_x`, "yhat_us contemp (insig)", `au_pac.mod:1319`), read on `AU_YHAT_US/100/(1 - au_w_x_res)`, so 0.0454
%/q per 1 % gap. Row 1.7b moved it to the left-hand side and re-estimated the speed 0.3749 -> 0.0499 (`exports.m:173`) [stated]. Under a sustained 1 %
gap the host settles 0.0454/0.0499 = 0.91 % above its target (was 0.0454/0.3749 = 0.12 %) [inferred]. No reference has an activity-gap level in
export growth (T1.3) [stated]. **Data test, PART C** (`tr_exports_t0.m`): the Part B regression with `AU_YHAT_US/100/(1 - au_w_x_res)` free, on every
target and sample. **Rule R-T4 (CL's wording, specs/a3/CL.md F12):** on the ADOPTED target (the live one if KEEP), block sample, keep `au_x_us` at its
estimate iff > 0 with |t| >= 1.96 under BOTH OLS and NW(4); otherwise 0, disclosed with all three samples. ⚠ I saw the preview before writing this
rule; it copies the sibling group's rule so as not to be tuned to it. **PREVIEW:** on A2's target 0.146 (t 1.88 / NW 2.29) ex 2020-21, 0.267
(t 2.96 / NW 2.22) full, 0.124 (t 1.49 / NW 1.90) to 2019Q4; on the live target 0.155 (t 1.83 / NW 2.51), 0.300 (t 3.23), 0.161 (t 1.82). The
governing cell fails the OLS leg, so the rule gives **0**. It is a boundary case: the point estimate is about 7 times the ported value, the
ported 0.022 is not rejected either (t about 1.6) [inferred from the preview's s.e.], and the full sample (with COVID) is significant. Disclose all
three and let the principal see it.
**Tier D at zero:** `env DEV_MCE=1 DEV_SET="au_x_us=0" zsh auspac/run_dev.sh TRT4`. No class arm moves `AU_YHAT_US`, so every class cell should be
unchanged except through the no-shock path (the US gap launches at +0.82 % [stated: dbase 2026Q2] and decays): expected |diff| <= 1e-3; larger
means a channel I have not traced. The read is on the US-gap arm:
`env TR_SET="au_x_us=0" TRA_REGIMES=R0,MCE TRA_ARMS='yus_pair:res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;yus_live:res_AU_YHAT_US=1/res' TRA_VARS='log:AU_X_NR,log:AU_X,log:AU_YER,AU_S_GAP' zsh $T/tr_ws_run.sh TRT4P`
Record: non-resource exports peak at roughly +0.2 % (0.0454 %/q x sum of 0.8057^j, less the speed's pull) [inferred]; at zero, only the
commodity-price, mining and non-market channels remain.

---------------------------------------------------------------------------------------------------------------------------------------------------
## X1. R0's UIP present value: the US-gap leg is on the reference's fraction rule (finding 11)

**X1.1 Finding.** Joint `:2673-2674` `[name='AU_PV_I_UIP'] AU_PV_I_UIP = (-0.08)*(AU_I_US - AU_IBAR_US) + ... - AU_BS_YHAT_US(-1)/100*0.042706705601
- 0.060167279357*AU_PI_US_GAP(-1) + ...`, read by `AU_S_GAP` as `- au_s_uip*100*AU_PV_I_UIP` (0.0185 x 100 = 1.85) [stated]. **Unit classes**
[stated]: `AU_YHAT_US` is PERCENT: every reader but the RV2.2 pair divides it by 100 (`:2470, :2977, :3022, :3229, :3319, :3442`), and
`financial.m:293-305` asserts the series is percent-scaled; `AU_BS_YHAT_US = 0.8954*AU_BS_YHAT_US(-1) + res_bs_yhat_us` (`:2422`) is PERCENT (all its
readers divide by 100, `:2380, :2389, :2401, :2404, :2674`), and its history is the US-gap data (SP.N2; dbase: identical mean and sd to
`AU_YHAT_US`). In the reference `yhat_us` is a FRACTION (`dln_pcom` reads `100*yhat_us`, `au_pac.mod:3085`) and `i_us = ibar_us + 0.5*pi_us_gap(-1) +
0.5*yhat_us(-1)` (`:3339`). **The mint** [stated]: the literal is the reference's `pv_i_uip` (`au_pac.mod:2864`), typed into
`auspac/blocks/financial.mod:556-571` and into `financial.m:565-571`'s `r32_coef` table (which builds its history). It is a FROZEN PORT, not
re-minted by the pilot (the pilot mints only the `h_pac_*` vectors). Its generator is `archive/aux/build_pv_var.m:62-82`: `h = wt*e_i'(I-bPhi)^-1 Phi -
wt*e_us'((I-bPhi)^-1 - I)`, b = 0.92, wt = 0.08, `e_us` = 0.5 on `pi_us_gap` and 0.5 on `yhat_us` ("hardcoded ... keep in sync by hand", `:70-73`),
on the companion `archive/aux/aux_consumption.mod` (`yhat_us` AR 0.8954; `pi_us_gap = 0.6529*pi_us_gap(-1) + 0.0131*yhat_us(-1)`, `:54, :198-201`).
**RV2.2** (R354, §1.-1050; landed §1.-1054, Amendment 49) made the live rule and Phillips curve read the percent gap with no bridge (`:2599, :2605`;
`financial.m:526, :543`), 100 times the reference's US response. This literal still prices the reference's rule.
**The split, exact** [stated: arithmetic in `dev_patch_tr_uip.py`, asserted]. The US block is triangular and exogenous to the domestic states.
So the `pi_us_gap` loading is the US leg alone, `-wt*0.5*(b*0.6529/(1 - b*0.6529))` = -0.060167279357, which reproduces the literal to 1e-12. The
`yhat_us` loading splits into the US leg `L_us = -wt*[0.5*M12 + 0.5*(M22 - 1)]` = **-0.193823687246** (M22 = 1/(1 - b*0.8954), M12 = b*0.0131/((1 -
b*0.6529)(1 - b*0.8954))) and the domestic leg (the belief rows' response, untouched by RV2.2) `L_dom` = -0.042706705601 - L_us = **+0.151116981645**,
both per unit of the FRACTION gap. Re-minted on the live rule, the loading on `AU_BS_YHAT_US(-1)` is `L_dom/100 + L_us` = **-0.192313** per 1 %
(record -0.000427, about 450 times). **Dropping the /100 is NOT the fix**: it gives -0.0427, which scales the domestic leg by 100 as well.
`AU_PV_I` (the 10-year PV, `:2677`) loads `AU_BS_YHAT_US/100` at +0.1259: a domestic leg only, unaffected [inferred].
Arithmetic per 1 % US gap, US leg only, the AU rate's own reply left out [inferred]: R0 record PV Q2 -0.040, so the A$ impulse is
1.85 x 0.040 = +0.075 % (depreciation; s < 0 = appreciation). Re-minted: -0.232, so +0.43 %. MCE forward PV -0.147 at Q1 and -0.159 at Q2, so
about +0.29 %. The re-minted R0 then OVER-reacts by about 1.46 times at the peak, because its belief AR is 0.8954 against the structural 0.8057.
With the US leg minted at 0.8057 (`TR_UIP_MODE=struct`) R0's Q2 is -0.158, MCE's size, but that loading multiplies a state that decays at 0.8954,
so it is not a consistent mint. The forward regimes replace the equation (`build_joint_mce.m:265-278`), so MCE and HY are untouched.
⚠ **Related, not this finding**: `AU_I_US` is %/q (fed funds / 4, `financial.m:535`), so `au_beta_i_us` 0.5 per 1 % gap is 2 pp a year, 4 times Taylor's
0.5 [inferred]. The X1 fix scales linearly in it. It belongs to R354's owner, and the principal should see it before X1 lands.

**X1.2 Guards** [stated]: editing the literal in `financial.mod` trips `financial.m` C7 (`:656-669`, visible bridges asserted: the split form keeps
`(AU_BS_YHAT_US(-1)/100)`) and C2/C6 (`:621-650`, the history law against the `r32_coef` table: the table must gain the new term). Check FZ does not
fire (`archive/` is untouched); Check MJ (`check_minted_loadings.py`) covers the `h_pac_*` vectors, not this literal. Nothing compares this literal
with the live rule. That is how RV2.2 passed it.

**X1.3 Fix.** PREFERRED landing (gap form, path-neutral; the CT/A1/TR idiom in `apply_review_rows.m`):
`+ au_uipus_on*au_uip_us_x*(AU_BS_YHAT_US(-1) - X_AU_BSYUSREF(-1))`, `au_uip_us_x = L_us*(1 - 1/100)` = -0.191885450374 (the US leg on the live rule
less the leg the literal already carries), `X_AU_BSYUSREF` = the belief history on history and the no-shock path's `AU_BS_YHAT_US` on the projection
(`auspac_baseline.m`'s all-gates-off reference pass). History, the inverted residuals, the S_GAP estimates and the no-shock path stay identical;
only a US-gap shock sees it. ALTERNATIVE (more correct on history, not path-neutral): re-mint in `financial.mod` and in the `r32_coef` table
(`financial.m:565-571`, a term `AU_BS_YHAT_US` with bridge `none`). The added history term has sd about 0.19 x 1.82 = 0.35 against sd(PV) 0.21
[inferred], so the FX law's residual history and its estimated momentum (`financial.m:1203`) move: a re-estimation, the principal's call.
**Tier D** (`$T/dev_patch_tr_uip.py`, env `TR_UIP_MODE` remint|null|drop100|struct, `TR_UIP_SCALE`): R0 only. The no-shock R0 path MOVES in
remint mode (the belief state launches at +0.82 % and decays), so class cells may move by the nonlinearity. No class arm shocks the US gap.
`env DEV_MCE=1 DEV_PATCH=$T/dev_patch_tr_uip.py zsh auspac/run_dev.sh TRX1` (expect R0 |diff| <= 1e-3, MCE exactly 0) and the control
`env DEV_MCE=1 TR_UIP_MODE=null DEV_PATCH=$T/dev_patch_tr_uip.py DEV_SKIP_LR=1 zsh auspac/run_dev.sh TRX1N` (must be 0 to solver tolerance). THE READ:
`env TRA_REGIMES=R0,MCE TRA_ARMS='yus_pair:res_AU_YHAT_US=1/res+res_bs_yhat_us=1/res;yus_live:res_AU_YHAT_US=1/res' TRA_VARS='AU_PV_I_UIP,AU_S_GAP,AU_S_BAR,AU_I_US,AU_I_GAP,AU_YHAT_US,AU_BS_YHAT_US,log:AU_X,log:AU_YER,AU_PI_GAP' TR_PATCH=$T/dev_patch_tr_uip.py zsh $T/tr_ws_run.sh TRX1P`
(repeat with `TR_UIP_MODE=struct`, label TRX1S). Read R0 `yus_pair` (record, variant) against MCE `yus_live` (unchanged): `AU_PV_I_UIP` Q2 about -0.04 ->
-0.23 against MCE -0.15..-0.16, `AU_S_GAP` Q2 about +0.075 -> +0.43 against MCE about +0.29 (sign + = depreciation in all three) [inferred].
**Reject** the re-mint if R0's FX sign differs from MCE's, or if the null control is not exact. If R0 over-reacts beyond about 1.5 times MCE,
disclose the belief-AR cause (or take `struct` as a ruling) rather than tune.

---------------------------------------------------------------------------------------------------------------------------------------------------
## 6. All commands, in order (one MATLAB at a time; ~4-5 min each with DEV_MCE=1; the probes ~5-10 min with MCE)
1. `cd auspac/blocks && $AUSPAC_MATLAB -batch "addpath('<abs repo>/$T'); tr_exports_t0"`: report `evidence/a3/tr_exports_t0.txt`; it stops on a
   failed control. Apply R-T12, R-T4 and R-XRES as written.
2. X1: TRX1N (null), TRX1, then TRX1P and TRX1S (§X1.3).
3. T4: TRT4, TRT4P (§T4). T3: TRT3, then TRT3 again with `TR_PATCH=$T/dev_patch_tr_uip.py` and without `TR_NOVARIANT`, label TRT3X.
4. T2: TRG1 with the MATLAB report's values (and TRG0); if R-T4 sets zero, add `au_x_us=0` to TRG1's DEV_SET.
5. T1(b), only if R-XRES licenses it: `env DEV_MCE=1 DEV_PATCH=$T/dev_patch_tr_xres.py TR_XRES_FX=<estimate> DEV_CERTS=eps_s,eps_tot_perm,eps_i,eps_wdr zsh auspac/run_dev.sh TRXR`
   plus the null `TR_XRES_FX=0` (TRXR0, must be exactly 0). Expected at the default 0.16 [inferred]: eps_s resource exports about -1.6 % at Q1
   (0.16 x 9.93 %), total exports about -0.86 pp more at Q1, mostly gone by Q3; GDP nearly unchanged (inventories).

## 7. Validation of the patches (on copies of the live joint; scratch `.../scratchpad/a3_TR/`; every run exit 0) [stated]
`dev_patch_tr_uip.py`, all four modes; each prints the control `pi_us_gap loading -0.060167279357 = literal`. remint: loading x450.3; null: x1.0;
drop100: x100.0; struct: x275.7. Diff (remint):
```
> 	au_tr_uip_dom
> 	au_tr_uip_us                                    (after `parameters`)
> au_tr_uip_dom = 0.151116981645;   // ... domestic leg ... per unit FRACTION gap (the /100 stays)
> au_tr_uip_us = -0.193823687246;   // ... the US-rule leg, per unit PERCENT gap (RV2.2 rule, no bridge)        (before `model;`)
< ...-AU_BS_U_GAP(-1)/100*7.892865301408-AU_BS_YHAT_US(-1)/100*0.042706705601-0.060167279357*AU_PI_US_GAP(-1)...
> ...-AU_BS_U_GAP(-1)/100*7.892865301408+AU_BS_YHAT_US(-1)/100*au_tr_uip_dom+au_tr_uip_us*AU_BS_YHAT_US(-1)-0.060167279357*AU_PI_US_GAP(-1)...
```
`dev_patch_tr_xres.py`, `TR_XRES_VAR` rer / rtwi / pcomaud and the null (`TR_XRES_FX=0 TR_XRES_LAG=1`). Diff (rer):
```
> 	au_tr_xres_fx
> au_tr_xres_fx = 0.16;   // A3 TR T1(b) (Tier D): short-run price term in resource exports, on the change of AU_RER_PQ_GAP
< 	diff(log(AU_X_RES)) =  diff(AU_X_RES_O(-1))+au_xres_a*(diff(AU_X_RES_O)-diff(AU_X_RES_O(-1)))+au_ecm_xres*AU_X_RES_GAP(-1)+res_AU_X_RES;
> 	diff(log(AU_X_RES)) =  ...+au_ecm_xres*AU_X_RES_GAP(-1)+au_tr_xres_fx*(AU_RER_PQ_GAP-AU_RER_PQ_GAP(-1))+res_AU_X_RES;
```
(rtwi: `+au_tr_xres_fx*((AU_S_GAP+AU_S_BAR)/100-(AU_S_GAP(-1)+AU_S_BAR(-1))/100)`, the visible /100.) Each patch asserts its anchors once plus its
sign and unit premises from the equations' text. `tr_exports_t0.m`, `tr_arm_paths.m` and `tr_ws_run.sh` were NOT run (no MATLAB). The data test's
Parts A-D were mirrored in Python (the PREVIEW), and that mirror reproduced both controls.

## 8. Risks
T2 (re-estimation): Check ROOTS (export root), the R0 LR rows on home-only supply arms (exports REPORT; NFA), the eps_s/eps_wdr comparators, the
forecast's export path (a new launch target). Exports is not a PAC host: no W3e. W2 only through demand. SEC S3: the global arm leaves the real
exchange rate unchanged, so gamma does not enter [inferred]. X1: R0 only, no class cell, no LR row (the US gap is stationary); the remint mode's no-shock
FX path moves in Tier D. The landing gap form removes that. T4: no class cell. T1(b): eps_s exports and inventories, D-rows on the exchange-rate arm.
None of these can fire FZ.

## 9. Summary (15 lines)
1. T2 fix: the non-resource target in ECB-BASE/MC form, free gamma + a linear share trend frozen on the projection (`AU_XNR_TR` held at terminal), speeds re-estimated on it (pilot).
2. T2 test: `tr_exports_t0.m` (CWD auspac/blocks); R-T12: gamma, trend significant, ADF <= -3.78 or ECM t >= 3.69, speed significant -> ADOPT; else disclose.
3. T2 PREVIEW: gamma 0.536 (t 5.8), trend -1.77 %/yr (t -6.8), ADF -3.85; speed 0.183/0.106/0.196 (t 5.4/2.9/4.0), stable, against 0.050/0.016/0.014 now.
4. T2 consequence: long-run total elasticity 0.333 -> 0.22, Q8 -0.139 -> -0.165 [inferred]; an estimate, disclosed against FR-BDF's ~-0.8.
5. T2 Tier D: `env DEV_MCE=1 DEV_SET="au_xnr_gamma=..,au_ecm_pac_x=..,au_x_pac_L1=..,au_x_do=.." DEV_CERTS=eps_s,eps_wdr,eps_i,eps_tot_perm,eps_g,eps_eff_bar zsh auspac/run_dev.sh TRG1`.
6. T1 (resource, farm): recommend ACCEPT AS DESIGN and disclose the decomposition (0.411/0.542/0.047; total = 0.411 x gamma).
7. T1 test R-XRES (Part D): build a short-run term only if dRER > 0, |t| >= 1.96 OLS and NW, same sign in all samples; PREVIEW: all wrong-signed, |t| <= 1.4.
8. T1(b) patch: `dev_patch_tr_xres.py` (TR_XRES_FX, TR_XRES_VAR, TR_XRES_LAG); a level term is inadmissible (an inventory flow through AU_BUF_M).
9. T3: a read, not a class arm: `TR_NOVARIANT=1 ... tr_ws_run.sh TRT3`, arms wdr / yus / link_perm / link_temp; MCE by superposition; control = eps_wdr's +0.149 @Q14.
10. T4 rule: keep au_x_us iff > 0, |t| >= 1.96 under OLS and NW(4) on the adopted target; else 0. PREVIEW 0.146 (t 1.88 / NW 2.29) -> 0, a boundary case.
11. T4 commands: `DEV_SET="au_x_us=0" run_dev.sh TRT4` (expected null on class arms) + `TR_SET="au_x_us=0" tr_ws_run.sh TRT4P` on the US-gap arm.
12. X1 cause: the literal (`financial.mod:556`, frozen port of `au_pac.mod:2864`) prices the reference's FRACTION US rule; RV2.2 changed the rule only.
13. X1 fix: loading on AU_BS_YHAT_US(-1) = L_dom/100 + L_us = 0.151117/100 - 0.193824 = -0.1923 (exact split, control reproduces -0.060167279357); NOT "drop the /100" (-0.0427).
14. X1 commands: `DEV_PATCH=dev_patch_tr_uip.py run_dev.sh TRX1` (+ null TRX1N exact 0) + `tr_ws_run.sh TRX1P` (R0 yus_pair vs MCE yus_live); landing in gap form via `X_AU_BSYUSREF`.
15. X1 read/rule: R0 A$ at Q2 +0.075 -> about +0.43 % vs MCE about +0.29 % [inferred]; reject on a sign split or an inexact null. US rule's 0.5 per %/q (2 pp a year) flagged for R354's owner.

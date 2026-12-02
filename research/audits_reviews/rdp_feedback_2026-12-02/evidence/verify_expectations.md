<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verify: expectations (belief layer, PAC mint, growth neutrality, MCE recursion, terminal conditions, forward solve)

Model of record: `auspac/model/consumption_joint.mod` (R0), `consumption_joint_hyb.mod` (HY), `consumption_joint_mce.mod` (MCE),
joint 547db798bba7; `model_facts.py --check` FRESH. Read-only: no MATLAB run, no file outside this folder written.
Line numbers below are of the generated `.mod` files as they stand today.

## Structural facts used throughout (all [stated], from a parse of the three `.mod` files)

- **HY = R0 plus five forward financial equations.** Of 380 R0 equations, HY changes exactly `AU_I10Y_GAP`, `AU_S_GAP`, `AU_PV_FRB`,
  `AU_PV_PID`, `AU_PV_I_UIP` and adds `AU_PV_ANCHOR_UIP`. All six PAC hosts, every `pe_*` term and every belief state are byte-identical
  to R0 (host lines: R0 `consumption_joint.mod:2510/2606/2705/2882/2921/2951`, HY `consumption_joint_hyb.mod:2498/2562/2628/2746/2772/2792`).
- **MCE** replaces each host's `pe_*` sum with `PE_MCE_<host>` (`consumption_joint_mce.mod:3457-3472`):
  `PE = (1-b0)*0.98*PE(+1) + b0*(TARGET - TARGET(-1))`, on the **full live target** (`AU_HH_TARGET`, `AU_IB_M_O`, `AU_IB_NM_TARGET`,
  `AU_IH_TARGET`, `AU_L_TARGET`, `AU_PQ_TARGET`); the root does not depend on the host's momentum lags. MCE also changes
  `AU_HH_TARGET` (`:2533`, `AU_PI_GAP(+1)`), `AU_PV_YH` (`:2543`, forward 0.95), the dwelling deflator (`AU_PIE_DW = AU_PI_GAP(+1)`, `:3475`,
  read lagged in `AU_IH_HAT`, `pe_ih_hat`, `AU_UC_TREND`, `AU_DLN_PH`), `AU_L_HAT` (referenced to the no-shock path), `AU_PV_U` and the
  five financial equations. In MCE the only live equation that still reads an `AU_BS_*` state is `AU_PV_I`, which nothing reads; the
  `pe_*` equations survive but no host reads them.
- **The adaptive anchor `AU_PIBAR` is the same backward law in all three regimes** (`consumption_joint.mod:2591`,
  `consumption_joint_mce.mod:2577`) and MCE's business user cost `AU_RKB_GAP` (`consumption_joint_mce.mod:2683`) still carries
  `-au_rkb_fisher*(AU_PIBAR-au_pi_ss-AU_PITAR_EFF)`.
- **R0 loadings are minted by Dynare's native PAC code** (`pac.initialize` / `pac.update.expectation`, `auspac/blocks/design2_mint.m:60-61`,
  `auspac/blocks/business_inv.m:296-298`) on each block's `pac_model`/`pac_target_info` with per-component kinds (`business_inv.mod:202-223`).
- **R0 growth neutrality**: one minted parameter per host on the lagged growth of its trend component (`consumption_joint.mod:1460, 1511,
  1564, 1686, 1738, 1874`: consumption 0.1251, mining 0.2688, business investment 0.0878, dwellings 0.0569, hours -0.0034, prices 0.0343).
  **MCE growth neutrality** (row MC7, `consumption_joint_mce.mod:2509-2512`): `1 - lags - b0/(1-0.98*(1-b0))` (consumption also
  `- alpha_c_wb`), on four hosts; hours and prices carry none.

---

## 3. Regime comparisons do not isolate expectation formation — PAPER-ONLY (importance medium)

**Code.** What differs between the MCE and HY baselines is identifiable and small: `pf_exhibit_setup.m:84` sets
`AUSPAC_REBASE_SET=ref` around the MCE baseline call, which makes `auspac_baseline.m:414-419` read the `_REF` scalars of
`auspac/parity/rebase_calibration.txt` instead of the default ones; HY and R0 read the default pair (`pf_exhibit_setup.m:81-83`).
The pairs today: YUP_REF -0.0272967 vs YUP -0.0271097 (1.9e-4 log points on every real demand target); NADD_REF -4.749e-4 vs
-4.681e-4; MUP_REF 3.422e-3 vs 3.387e-3 [stated]. The reason is that the MCE employment companion is referenced to the no-shock path
(`AU_L_HAT` reads `...-X_AU_YGAPREF`, `-X_AU_RWREF`, `consumption_joint_mce.mod`), so its no-shock path is the legs-off model (row N1.6h).
**R0 vs HY:** same `auspac_baseline` default pair, same launch, same calibrations; the equation sets differ only in the five financial
equations listed above [stated]. What else differs is the solution method (perfect foresight to 2T with terminal conditions against
`simul_backward_model`) [stated]. **MCE scope:** the reviewer is right that MCE keeps the adaptive `AU_PIBAR` in the user cost (and in
all price laws) [stated], and that its recursion forecasts the live target, which the R0 composite does not (see 6), so MCE changes
what is forecast as well as how.
**Evidence on the nonlinearity point.** Not measured: no run compares an MCE shock response on the `ref` and default pairs [inferred
from the code paths; no report found]. Given a 1.9e-4 level difference, the effect on responses is expected to be second order [inferred].
**Action.** Paper: name the pair difference (YUP/NADD/MUP, legs-off employment reference), state that R0 and HY share launch and
calibration, list what MCE retains (`AU_PIBAR`, the anchor in prices and user cost), and describe the spread as sensitivity across the
implemented regimes. Optional check: one MCE eps_i arm with `AUSPAC_REBASE_SET` unset vs `ref` (forward solve, not Tier D).

## 6. PAC forecasts and live targets are not the same — DESIGN-CHOICE-RULED (importance medium)

**Code.** R0/HY targets carry legs the R0 forecast composite does not forecast [stated]:
- `AU_IB_NM_TARGET = AU_IB_NM_O + AU_IB_NM_HAT*au_binv_hat_w + au_inv_k_on*au_binv_k*(AU_Q_GAP(-1)-X_AU_QREF)` (`consumption_joint.mod:2711`,
  `au_binv_k` 0.75, `au_inv_k_on` 1); the host's expectation is `pe_ibnm_o + au_binv_hat_w*pe_ibhat` (`:2705`), i.e. trend + hat only.
- `AU_IH_TARGET = AU_IH_O + AU_IH_HAT*au_ih_hat_w - au_ihk_on*au_ih_k*(log(AU_KH(-1))-AU_ELS_L(-1)-X_AU_KHREF)` (`:2888`, `au_ih_k` 1.5);
  expectation `pe_ih_o + au_ih_hat_w*pe_ih_hat` (`:2882`).
- `AU_HH_TARGET` (`:2525`) carries `au_c_w*AU_WEALTH_GAP(-1)` (0.1), `au_c_nfa*AU_NFD_L/400` (0.0197), the three balance-sheet legs
  (`au_hh_gn/gi/gh` 0.0095 each) and the relative-price leg; the expectation is `pe_ocor + pe_i_gap + pe_pi_gap + pe_yh` (`:2510`)
  (the tax component was retired at row TX1 with `au_c_pvtax` = 0, `auspac/blocks/consumption.mod:431`).
- MCE's `PE_MCE_*` differences the whole live target, stock legs included (`consumption_joint_mce.mod:3457-3466`).
**Ruling.** Deliberate and disclosed: CLAUDE.md's closed list ("the hand-rolled m=1 MCE recursion"); DISCLOSURES line 9 ("on each
host's LIVE target"); the wedge probe measures exactly this piece as source S3, "the LIVE target minus the mint's composite (the hand
form forecasts the live target, the native form only the components)" (`auspac/probes/mce_wedge_report.txt`), with S3 shares of the
no-shock wedge 0.16 consumption, 0.36 business investment, 0.27 dwellings, 0 elsewhere (model 9bb1eb6492e2, stale, see 11).
`consumption.mod:425-429` records that the live target keeps legs the mint does not decompose, as the reference did.
**What the reviewer adds.** The argument that the paper's "differ by how expectations are formed rather than by specification" is false
for the PAC hosts, and that the unit coefficient holds on the composite, not on the EC target. Both are true of the model [stated].
**Action.** Paper: for each host, list the EC target legs and the forecast components by regime (table above). No model change.

## 9. Terminal sensitivity of forward permanent-shock responses — TEST-NEEDED (importance high)

**Code.** What is fixed at the boundary: `termPE` (the six `PE_MCE` terminals, `ec*g/(1-(1-ec)*0.98)` with g measured from each host's
no-shock target drift, `pf_termpe`) is derived once on the no-shock path at 2T = 400 (`pf_exhibit_setup.m:206-213`) and passed to every
solve (`S.fullb.termPE`, `pf_solve_auspac.m:221-222`). Every other forward terminal is recomputed inside each solve from that solve's own
path: the forward PVs' own fixed points (`AU_PV_YH`, `AU_PV_U`, `AU_PV_I_UIP`, `AU_PV_FRB` closed form), the 40-quarter yield's lead
auxiliaries (`y_root(T+1+h) = y_root(T)`), and a flat `y(T+1) = y(T)` for every other lead (`pf_solve_auspac.m:386-417`) [stated].
So the yield's post-horizon inputs are the solved quarter-T rate held flat, on the shocked path too [stated].
**Evidence.** The test the reviewer asks for exists: `auspac/probes/pf_terminal_window_probe.m` (row 5.6d) solves each permanent arm at
T = 200 and 2T = 400 with one PESTAR and compares the same calendar window. Its only report is of 2026-09-07 on an old model
(res_carry 'hosts'): on the u-star arm the worst difference is at Q200 itself, `ln_IB` 1.9e-3 over Q1-200 against 1.3e-5 over Q1-160,
with a fitted backward half-life of 5.6 quarters (`pf_terminal_window_report.txt`) [stated]. The current gates report (run 2026-12-01,
whose W3e figures match IHEL1's) carries "HORIZON DISCLOSURE (§1.-85): forward numbers carry ~1.2e-04 relative" (an old figure) and
W3 at T = 200 only [stated]. The long-run probe scores forward rows at quarter T (paper §solution), i.e. inside the window where the old
probe found the terminal effect largest, and that effect (1.9e-3 log) exceeded the 0.05 pp row tolerance there [inferred: different model].
**Action.** Re-run `pf_terminal_window_probe.m` on 547db798bba7, adding the permanent commodity-trend arm (`res_AU_PCOM_BAR`, GDP and
mining investment) and the population/efficiency arms, in MCE and HY (the HY path needs the ramp). Report max|diff| over Q1-160 and at
Q200 per regime. Not a Tier D job (Tier D's MCE leg runs T = 100 without the 2T ramp). Prediction: inner-window differences small;
Q181-200 differences of order 1e-3 on investment and capital in the slow arms, enough to move some long-run rows scored at T.
Memory: forward T = 400 runs cost hours; run T = 200 against 2T = 400 for two arms per regime only.

## 11. The PAC diagnostic does not bound impulse-response differences — TEST-NEEDED (importance medium)

**Code.** `PE_MCE_*` root `(1-b0)*0.98` ignores the momentum lags (`consumption_joint_mce.mod:3457-3472`) [stated]; the hosts carry 1-3
lags (`au_l_pac_L1..L3`, `au_ib_nm_pac_L1/L2`). The forward GN terms (row MC7, disclosure 100) are in four MCE hosts today
(`consumption_joint_mce.mod:2509-2512`).
**Evidence.** `auspac/probes/mce_wedge_report.txt` is of model 9bb1eb6492e2 (2026-11-15, the AUL1 record), BEFORE row MC7 and the later
rows; it is a substitution of both forms along the solved MCE paths, not a re-solve [stated: its header and method lines]. Its IRF
wedge (shock minus no-shock) is the full difference of the two expectation terms, sources S1 (growth neutrality) to S4 included; it
does not isolate them for the IRF, only for the levels [stated]. DISCLOSURES line 9 still says "the hand form also omits the
growth-neutrality correction the R0 hosts carry", which line 100 (row MC7) contradicts for four hosts: a stale disclosure sentence
[stated]. A bound on re-solved responses would need the native order-m MCE solve, which is the closed item.
**Action.** Re-run `auspac/probes/mce_wedge_probe.m` on 547db798bba7 and restate disclosure 9 (build, terms included, MC7). Paper:
present the numbers as on-path diagnostics, not bounds; say the permanent supply and commodity arms are not measured. A re-solve under
the native form stays outside scope unless the closed item is reopened.

## 16. Perceived laws and actual PAC inputs — DESIGN-CHOICE-RULED (importance medium)

**Code.** Every R0/HY `pe_*` term reads the LIVE `AU_YHAT_NMK_GAP(-1)` (readers: all 15 `pe_*` plus `AU_IH_HAT`, `AU_NMKS`) [stated].
Its live law is `AU_YHAT_NMK_GAP = au_beta_nmk_c*AU_YHAT_NM_DEM(-1) + au_rho_nmk*AU_YHAT_NMK_GAP(-1) + au_beta_nmk_xed*AU_YHAT_US/100 + res`
(`consumption_joint.mod:3539`; 0.1364, -0.2555, 0.08; `supply_block_report.txt:6-7`, the market coefficient t -1.97 vs 0 and -2.89 vs the
ported value). The mint's companion carries the ported row `bc_rho_nmk*NMK(-1) + bc_beta_nmk_xed*US(-1)/100 + bc_beta_nmk_c*AU_YHAT_NM(-1)`
(0.2134, 0.08, +0.12; `belief_core_eqns.inc:99-101`, `belief_core_vals.inc:52-55`): different persistence, opposite-signed market
driver, a different market gap and different US-gap timing [stated]. The shadow `AU_BS_YHAT_NMK_GAP` (`:2564`, the ported law) is read
only by `AU_BS_PI_GAP`, `AU_BS_U_GAP` and the financial PVs [stated]. `AU_EPS_NMK` (B257, `:3449`) has no reader: a diagnostic [stated].
The loadings on the slot are small: largest 0.0252 (consumption pi-gap component), 0.0090, 0.0056 (dwelling hat), 0.0022 (prices),
3e-4, -9e-5 (`model_facts.py --like _var_AU_YHAT_NMK_GAP_lag_1`) [stated].
**Ruling.** The insulated belief VAR is on the closed list; disclosure 71 states that companions differ from live laws by design.
**What the reviewer adds.** The specific opposite-sign pair and the question of which state the hosts read; the answer (all six hosts
read the live estimated gap) is not in the paper.
**Action.** Paper: a slot table (companion law used to mint / actual lagged input) and B257 marked diagnostic. Optional size test below.
**Tier D (bound on the slot):** `DEV_SET="h_pac_consumption_component2_var_AU_YHAT_NMK_GAP_lag_1=0,h_pac_consumption_component3_var_AU_YHAT_NMK_GAP_lag_1=0,h_pac_ih_component2_var_AU_YHAT_NMK_GAP_lag_1=0,h_pac_pq_component2_var_AU_YHAT_NMK_GAP_lag_1=0,h_pac_l_component2_var_AU_YHAT_NMK_GAP_lag_1=0,h_pac_binv_component2_var_AU_YHAT_NMK_GAP_lag_1=0" zsh auspac/run_dev.sh NMK0`
(compare with its null patch). Prediction: R0 consumption and dwelling responses move by under 0.01 pp except after government spending
(where the live gap moves against the market gap); constants are left, so read deviations only.

## 25. The VAR resolvent does not match the defined PAC present value — PAPER-ONLY (importance low)

**Code.** The model of record does not use the displayed operator: its loadings come from Dynare's `pac.update.expectation` with
per-component kinds dd/dl (see the structural facts). The displayed `(I-chi*Phi)^{-1}chi*Phi` is the archived reference's formula, and the
paper's verifications (truncated sum, mint reproduction on the reference's companions) are port checks, as the reviewer says [stated].
**Action.** Paper: write the forecast dates and the cost-share factor, or cite Dynare's PAC formula for the dd/dl kinds; separate the
port check from a derivation check. No model action.

## 36. PAC depth, roots and horizon weights — PAPER-ONLY (importance low)

**Code.** The model of record's R0 roots are Dynare's (from the host's own AR polynomial and discount 0.98); its MCE recursion uses
`(1-b0)*0.98` regardless of lags (`consumption_joint_mce.mod:3457-3472`) [stated]. The archived table's chi values (0.1736, 0.0100 clamp)
belong to the reference's own polynomial and are not used by the model [stated: no chi parameter in the dd model].
**Action.** Paper: state the conventions; label the archived table as archival; say the MCE recursion is the no-lag form applied to hosts
with lags (a shortcut, disclosure 9), not the archived calculation.

## 73. Forward growth neutrality: which target is differenced? — PAPER-ONLY (importance low)

**Code.** `PE_MCE_* ... + b0*(AU_X_TARGET - AU_X_TARGET(-1))` differences the full live target, trend included
(`consumption_joint_mce.mod:3457-3472`) [stated]; the appendix's `Delta hat y*` (main_slim.md:9591) is the archived notation.
**Action.** Paper: write `Delta y*_t` (the full target) in eq:pac_mce_rec.

## 75. Inherited belief laws are not validated on current inputs — EMPIRICAL-CHECK-NEEDED (importance medium)

**Code.** The shadow core (`consumption_joint.mod:2549-2582`) and the mint companions (`belief_core_eqns.inc`) carry the reference's
coefficients. The belief Phillips row drops the reference's `alpha_pc_belief*(piQ(-1)-pibar_au(-1))` (`archive/au_pac.mod:2103`), whose
value is -0.0002 (`model_facts.py --prod alpha_pc_belief`), so the drop is immaterial [stated]. One inherited law is already rejected on
current data: the non-market gap's market coefficient, estimated -0.256 against the carried +0.12 (t -2.89 vs the ported value,
`supply_block_report.txt:7`) [stated]. Disclosure 103(a) records that the business-investment and hours loadings minted on the
filtered gap `AU_YHAT_NM` are applied to the scaled market demand gap (`pe_ibhat`, `pe_l_hat`, `consumption_joint.mod:2702, 2918`) [stated].
**Ruling.** The insulated belief VAR is closed; the reviewer adds a test it did not have: fit of the inherited laws on today's inputs.
**Action.** Empirical read, no model change: for each of the 12 `AU_BS_*` laws, one-step forecast RMSE and coefficient-equality test
against the history of the live series it stands for (dbase, 1993Q2-2026Q1), flagging any coefficient rejected at 5 %. Sensitivity of
R0 responses to one rejected row: the Tier D in 16.

## 115. Generated-regressor uncertainty — EMPIRICAL-CHECK-NEEDED (importance low)

**Code.** `pac.estimate.nls` (e.g. `business_inv.m:296-298`) re-mints the loadings at each candidate of the host's own parameters with the
companion held fixed; the belief core is ported, so no belief-law covariance exists in the model to propagate [stated for the call;
the fixed companion is Dynare's design, inferred]. Most host speeds are calibrated, not adopted on a t-test (consumption, mining, business
investment, hours, prices EC: block reports) [stated].
**Action.** Paper: state that the reported t-statistics condition on the companion. If wanted, a bootstrap over the companion
coefficients for the estimated lag terms near the threshold (e.g. `au_l_pac_L1` native t 2.46). Low priority.

## 116. R0 'expected inflation' is a nowcast, not the MCE object — MODEL-DEFECT (minor; importance medium)

**Code.** R0/HY consumption target: `(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+...)*au_c_tw_pi_live` (`consumption_joint.mod:2525`), where
`X_AU_PIWEDGE(t) = AU_PI_GAP(t) - AU_BS_PI_GAP(t)` of the same quarter (`auspac_baseline.m:1098`), so on history and the no-shock path
it equals realised current-quarter inflation; `AU_BS_PI_GAP(t)` is built from t-1 states (`:2576`). MCE: `AU_PI_GAP(+1)`
(`consumption_joint_mce.mod:2533`, `build_joint_mce.m:359-366`). Dwelling: R0 reads `AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L` (quarter t-1's
inflation) for the lagged real rate; MCE reads `AU_PIE_DW(-1) = AU_PI_GAP(t)` (`build_joint_mce.m:343-355`) [stated].
So in both blocks MCE deflates by inflation one quarter later than R0/HY does [stated]. The forms were chosen in row 4.1 (§1.-1173),
R370 and row DW2 (§1.-1190); the 1.-1173 entry and the `build_joint_mce.m` comments do not reconcile the dates [stated for those two].
The ex-ante real rate is i_t - E_t pi_{t+1}; the R0 form is E_{t-1}-dated pi_t.
**Size.** The consumption leg's weight is `au_c_tw_pi_live` 0.0115 per pp/q [stated]; the dwelling real rates carry more weight
(row IHE, which changed only the dwelling deflator's object, moved the R0 dwelling response to the markup shock at Q4 from +0.24 % to -0.07 %, disclosure 107(a)). Not measured for the dating alone.
**Tier D (R0 only; MCE's builder asserts the old string, so no DEV_MCE):** DEV_PATCH that replaces, in the `AU_HH_TARGET` line only,
`(au_cei_on*(AU_BS_PI_GAP+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)` by the belief law's one-step projection
`(au_cei_on*(0.2578*AU_BS_PI_GAP+5.1182*(0.118*AU_BS_QM_GAP+0.6043*AU_BS_YHAT_NM+0.1849*AU_BS_YHAT_NMK_GAP+0.0928*AU_BS_YHAT_DW_GAP)+0.0193*(AU_PI_M-AU_PIBAR)+0.0048*100*AU_DPCOM+X_AU_PIWEDGE)+(1-au_cei_on)*AU_PI_GAP)`
(the wedge left as is: it is exogenous and cancels in deviations; levels shift). Prediction: R0 consumption after the cost-push,
exchange-rate and inflation-target shocks moves by a few hundredths of a per cent; the +100 bp trough by less. The mirror test (MCE at
date t) needs `build_joint_mce.m:366` 'AU_PI_GAP(+1)' -> 'AU_PI_GAP' in a clone, DEV_MCE=1.
**Action.** Ruling question for the principal: align the dating (R0 one-step belief forecast, or MCE contemporaneous), after the Tier D.

## 144. Growth-neutrality corrections can affect adjustment — PAPER-ONLY (importance low)

**Code.** The R0 GN terms multiply lagged growth of endogenous trend components [stated]: `AU_IB_NM_O` reads the CES capital term in
`log(AU_KB_NM(-1))` (`consumption_joint.mod:2708`); `AU_HH_OCOR_L` reads `log(AU_HH_YPOT(-1))` and the terms-of-trade gain (`:2513`);
`AU_L_O` reads `AU_LSTAR_MKT_L(-1)` (`:2924`), whose `AU_HMKT_REL_L` / `AU_NSTAR_MKT_L` net non-market employment (`:3833`); `AU_PQ_O`
reads `log(AU_W)` (`:2954`). Disclosure 100(b) measured the hours case in MCE (-0.45 to -0.54 pp at Q3 on government spending) [stated].
**Action.** Paper: the correction restores the BGP identity; where the trend component responds to shocks it also feeds adjustment.
Optional size read: `DEV_PATCH` replacing `pac_binv_component1_pac_growth_neutrality_correction*diff(AU_IB_NM_O(-1))` in the AU_IB_NM
host by `pac_binv_component1_pac_growth_neutrality_correction*au_binv_scale*diff(AU_ELS_L(-2))` (the exogenous trend only); prediction:
business-investment responses move by under 0.01 % (loading 0.088 on a slow capital term).

## 157. The BGP condition counts the EC speed separately — PAPER-ONLY (importance low)

**Code.** The model never counts b0 separately. MCE: `au_gn_mce_X = 1 - lags - b0/(1-0.98*(1-b0))` (`consumption_joint_mce.mod:2509-2512`).
R0: since row MC14 the expectation constants are `(1 - own lags - own-growth loading - GN loading) x model growth` (disclosure 103(b)),
so lags + PV growth weight + GN + constant/g = 1 with no b0 term [stated]. The appendix's eq:pac_gn `b0 + sum a_k + omega = 1`
(main_slim.md:9409) and eq:pac_gn_term are wrong for the model; with the timing `y*_{t-1}-y_{t-1}` the gap is zero on an on-target BGP.
**Action.** Paper: GN = 1 - sum a_k - omega (R0) and the MCE form; drop b0.

## 177. The one-lead PAC recursion is MCE-only — PAPER-ONLY (importance low)

**Code.** HY changes only the five financial equations; all six hosts keep the belief `pe_*` sums (structural facts) [stated];
`build_joint_mce.m` comments: "HY keeps the belief form". The appendix (main_slim.md:9640) already says so; the household limitations
and conclusion passages say "forward regimes".
**Action.** Paper: "MCE" in both passages. The band sentence in the conclusion is outside this area.

## 289. Kind dl: the sign check is specific to the companion — PAPER-ONLY (importance low)

**Code.** The own-loadings are all negative today: business investment -0.0565, dwellings -0.1044, hours -0.1340, prices -0.0483,
consumption -0.0495 / -0.1139 / -0.0257, mining -0.03 [stated, model_facts]. For a dl component in a multivariate companion the own
loading is e'(Phi - I)(...)e-type and its sign depends on the cross-dynamics, so "as the kind requires" is too strong [inferred].
**Action.** Paper: "negative for these companions", not "required by the kind".

## 332. Euler equation vs decision rule — PAPER-ONLY (importance low)

Eq:pac_foc is the solved decision rule (the stable-root solution of the Euler equation), as the reviewer says; the model uses Dynare's
solved form. **Action.** Paper: "solving the Euler equation for its stable root yields".

## 62. Belief-state inputs and partnered monetary shocks — TEST-NEEDED (importance medium)

**Code.** The R0, MCE and HY monetary arms fire `res_AU_I_GAP` and its partner `res_bs_i_gap` by the same amount (`belief_partner.m`,
`shock_defs.m:65`, `pf_exhibit_setup.m` S.ibs) [stated]. In R0/HY `AU_BS_I_GAP` reaches `AU_BS_YHAT_NM` (-0.0042, `:2549`) and from there
`AU_BS_PI_GAP`, `AU_BS_U_GAP`, the financial PVs (`AU_PV_I` 1.31 on `AU_BS_YHAT_NM`, `AU_PV_I_UIP` 2.05), the consumption target's and the
dwelling block's expected inflation; its direct loading in `AU_PV_YH` is 0 [stated]. The B1b probe's control F2 (`b1b_partner_probe.m`)
was written to show the partner changes nothing read ("B1b is a null"); that was true when no live equation read the belief states and
is no longer true [stated for the readers; no current report of the probe exists].
**Action.** Re-run `auspac/probes/run_b1b_partner_probe.m` (R0, scale 1e-3, CWD auspac/model): its F2 leg now measures the partner's
contribution to every live variable, which is the decomposition asked for. Prediction: F2 fails (nonzero), with the partner a small
share of the GDP and CPI responses (under a tenth) [inferred from the -0.0042 entry coefficient]. Paper: report the split, and do not cite
the history wedge as validation of the expectations revision.

## 170. The scope of belief-layer insulation — PAPER-ONLY (importance low)

**Code.** `AU_BS_PI_GAP` reads live `AU_PI_M(-1)-AU_PIBAR(-1)` (0.0193) and `100*AU_DPCOM(-1)` (0.0048) (`consumption_joint.mod:2576`);
`AU_PIBAR` reads realised `diff(log(AU_PQ(-1)))` (`:2591`) [stated]. So live shocks reach the belief states without a belief innovation,
through import inflation, the anchor and commodity prices; the domestic rate, activity and unemployment gaps do not enter directly.
**Action.** Paper: define insulated as "no live domestic gap enters the shadow laws"; name the three live inputs.

## 250. Standing baseline gaps do enter deviation responses — PAPER-ONLY (importance low)

**Code.** `AU_IB = AU_IB_M + AU_IB_NM` (a level identity), so the percent deviation of total investment weights each part by its
no-shock share; disclosure 105(c) records that `au_km_tgap_c` on the capital law's own ratio changed five class signs [stated].
**Action.** Paper: deviations remove levels, not the dependence of responses on the baseline composition. No model action.

## 44. Frozen and live coefficients in the archived h-vector table — PAPER-ONLY (importance low)

**Code.** `archive/au_pac.mod:988` sets `h_pac_c_var_c_hat_lag_1 = 0`, so the table's 0.0465 (main_slim.md:9783) is not the coefficient
that ran; the reference's live R0 dwelling and business-investment expectations were the kappa forms (`archive/au_pac.mod:2181, 2226`),
not the tabulated vectors [stated]. **Action.** Paper: label each column's vintage and live status, or drop the archived table.

## 326. Archived PAC gain and stock convergence — PAPER-ONLY (importance low)

Archived kappa form only (the model of record has none, main_slim.md:9462). The reviewer is right that the term vanishing does not imply
stock convergence. **Action.** Paper: "the term vanishes when the auxiliary gap closes".

## 79. Option-1 PAC restrictions and rate transmission — PAPER-ONLY (importance low)

Archived reference only. The causal sentence (muted transmission "a direct consequence of the rejection") is not supported by any run
cited [stated: the pin file gives an aggregate trough only]. **Action.** Paper: drop the causal claim or name the counterfactual.

## 43. Forward regimes without determinacy evidence — DESIGN-CHOICE-RULED (importance medium)

**Code.** The forward gates state "PF certifies EXISTENCE only; machinery gates, never conformance evidence" (R6, `auspac/gates/pf_gates_auspac_report.txt:5`,
register §1.-86); W1 tests guess independence of the no-shock path only (6.5e-13) [stated]. The dd model has no steady state, so a BK
count needs a linearisation along a path (TRIAGE, "not taken up").
**What the reviewer adds.** The policy uses (forward guidance, optimal control in MCE/HY) rest on the returned path.
**Action.** Keep the paper's disclaimer; cheap extension if wanted: W1's two-guess test on a shocked and an optimal-control path, and
the condition number of the stacked Jacobian at the solution (local isolation of the finite-horizon path given its terminal conditions).

## 65. Which residuals carry forward — PAPER-ONLY (importance low)

**Code.** The default `res_carry = 'rebase'` (`auspac_baseline.m:281`) carries add-factors only on nine real-demand targets (the launch
distance, `auspac_baseline.m:352-366`), a decaying employment-target add-factor (rho 0.9), the launch re-basing of some price laws, and the
scalars YUP/NADD/MUP; it carries nothing on the cyclical and nominal hosts ("the PURE model", `:345-347`) [stated].
**Action.** Paper: replace "the residuals are carried forward" by that list (`auspac/FORECASTING_MODE.md` has it).

## 248. Feature-reference summary overstates what the belief layer keeps — PAPER-ONLY (importance low)

**Code.** Changes against the reference [stated]: the belief Phillips row drops `alpha_pc_belief` (-0.0002, immaterial); `AU_PV_I`
reads the realised `AU_I_GAP` (0.03 contemporaneous plus 0.97*0.206) where the reference read `b_i_gap(-1)`, and its belief states are
contemporaneous (`consumption_joint.mod:2873` vs `archive/au_pac.mod:2825`); `AU_PV_I_UIP` reads `AU_I_GAP(-1)` and loads `AU_PI_US_GAP(-1)`
at -0.1805 against the reference's -0.0602 (`consumption_joint.mod:2870` vs `archive/au_pac.mod:2864`); the exchange-rate sum is the new real-differential `AU_PV_FRB` (row UF).
**Action.** Paper: "keeps the belief architecture", with these differences listed.

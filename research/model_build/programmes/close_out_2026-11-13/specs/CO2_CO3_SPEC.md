# CO2 and CO3: specification (analyst, Tier 0; nothing run, nothing edited)

<!-- model-sha1: a10fb0a316cfc105667be443bd15b695ed10731d | repo-head: 8552556 | flags:  | written: 2026-11-13 -->

Programme CO, rows CO2 (finding E7) and CO3 (the regime gaps RCL2 left open), on the record joint `a10fb0a316cf` (light record NTL2,
register §1.-1173). Written while a battery was running: no MATLAB, no Dynare, no `run_*.sh`. Every value below is read from the compiled
model (`auspac/aux/model_facts.py`, FRESH at a10fb0a316cf), the generated `.mod` files, the block files, or computed offline in Python.
Evidence tags: **[stated]** = read in code or computed exactly; **[inferred]** = derived, partial equilibrium (PE) or by analogy;
**[assumed-absent]** = looked for, not found.

**The PAC formula used throughout.** Dynare's `pac-tools/hVectors.m`, case `'dl'` (Brayton, Davis and Tulip A.74), ported to Python
(scratch, not in the repo). The port reproduces five shipped h literals exactly, which is what licenses using it:

| shipped literal (consumption_joint.mod) | value | port, with |
|---|---|---|
| `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1` (:1375) | -0.02568818709 | -0.02568819; PAC [0.12, 0.01], β 0.98, AR 0.9636 |
| `h_pac_consumption_component5_var_AU_TAU_PAYG_GAP_lag_1` (:1388) | -0.08108103526 | -0.08108104; same PAC, AR 0.77615 |
| `h_pac_l_component2_var_AU_L_HAT_lag_1` (:1661) | -0.13400740871 | -0.13400741; PAC [0.3, 0.4], β 0.98, AR 0.743 |
| `h_pac_binv_component2_var_AU_IB_NM_HAT_lag_1` (:1484) | -0.05650644367 | -0.05650644; PAC [0.07, 0.33], β 0.98, AR 0.694 |
| `h_pac_binv_component2_var_AU_RKB_GAP_lag_1` (:1491) | -0.00153970128 | -0.0015397; same, with the companion user-cost AR solved = **0.162000** |

β = `au_beta_discount_consumption` 0.98 (`auspac/blocks/consumption_block_report.txt:87`); `au_beta_discount_l` 0.98
(`employment_block_report.txt:113`). [stated]

---

## Row CO2: the consumption income expectation (finding E7)

### CO2.1 The object as it ships, leg by leg

**R0 (and HY: `consumption_joint_hyb.mod:2326, 2342` are the same text)**, `auspac/model/consumption_joint.mod`:

| leg | where | text | unit class |
|---|---|---|---|
| host | :2338 | `diff(log(AU_HH_COR)) = au_ecm_pac_consumption*(AU_HH_TARGET(-1)-log(AU_HH_COR(-1))) + au_hh_cor_pac_L1*diff(log(AU_HH_COR(-1))) + ... + au_c_tw_yh*pe_yh + ...` | log level (fraction) |
| target | :2350 | `AU_HH_TARGET = AU_PV_YH + AU_HH_OCOR_L + ...` (income leg at weight 1) | fraction |
| income PV | :2362 | `AU_PV_YH = 0.569638212343*AU_YH_RATIO(-1) + 0*(belief legs) + au_yp_on*(1-0.569638212343)*AU_YHP(-1)` | fraction |
| permanent part (row 2.3) | :2365 | `AU_YHP = au_yp_rho*AU_YHP(-1) + (1-au_yp_rho)*(AU_YH_RATIO - X_AU_YHPREF)` | fraction |
| income ratio | :2353 | `AU_YH_RATIO = (1-au_cty_on)*(AR law) + au_cty_on*(AU_YH_DIS_REP - X_AU_YHREF)`; `au_cty_on` = 1 | fraction (gap; 0 on the no-shock path) |
| expectation | :2332 | `pe_yh = h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1)` (every other component-4 literal is 0, :1356-1394) | fraction per quarter |

Values [stated, `model_facts.py`]: `au_ecm_pac_consumption` 0.12 (a0), `au_hh_cor_pac_L1` 0.01 (a1), `au_c_tw_yh` 1, `rho_yh_aux` 0.9636
(the companion's belief AR for the ratio), `au_yp_rho` 0.95, `au_yp_on` 1, `a_yh_u` = `a_yh_y` = 0, h_y = -0.0256882. Write
w = 0.569638212343 = (1-β_c)ρ/(1-β_cρ) with β_c 0.95, ρ 0.9636 (`auspac/blocks/consumption.mod:607-621`, exact by hand).

**The mint** (`auspac/blocks/consumption.mod:389-412, 595`): the companion target carries `au_c_tw_yh*AU_YH_RATIO` (contemporaneous,
weight 1, asserted `consumption.m:689`), component `AU_YH_RATIO` is `kind dl` with the companion law AR(0.9636). So pe_yh is
Σ d_i E_{t-1}Δy_{t+i} for **y_t, the companion's object**, not for the live target leg AU_PV_YH_t.

**MCE**, `consumption_joint_mce.mod`: host :2342 has no `pe_*` term (the builder drops every `+`-term containing `pe_`,
`build_joint_mce.m:143,190-193`) and reads `PE_MCE_AU_HH_COR` (:3218):
`PE_t = (1-a0)·0.98·PE_{t+1} + a0·(AU_HH_TARGET_t - AU_HH_TARGET_{t-1})`; `AU_PV_YH = (1-0.95)*AU_YH_RATIO + 0.95*AU_PV_YH(+1)` (:2358,
written by `build_joint_mce.m:290-292`). `AU_YHP` survives in MCE (:2360) with no reader. So MCE forecasts **the live target** by
construction. [stated]

### CO2.2 The algebra

Notation: y_t = AU_YH_RATIO (fraction), P_t = AU_YHP (fraction), b = `au_yp_rho`, T_t = AU_PV_YH_t = w·y_{t-1} + (1-w)·P_{t-1}.
Host, income part only: Δc_t = a0(T_{t-1} - c_{t-1}) + a1Δc_{t-1} + pe_t. No unit bridge anywhere in this chain: y, P, T, c are all
fraction class [stated: no `/100` or `*100` on any of these terms].

**(a) E7's premise is gone.** E7 compared the expectation's weight on y (1) with the target's (0.57). Since row 2.3 the target's
long-run loading on a sustained y∞ is w + (1-w) = **1** (P∞ = y∞), equal to `au_c_tw_yh`. The ratio E7 quoted reproduces
(|h_y|/(a0·w) = 0.376; h_y/a0 = 0.214) but it no longer measures a weight mismatch. [stated]

**(b) What remains: the expectation forecasts the wrong object, and that leaves a permanent level offset.** In a steady state with y
held at y∞ the host gives 0 = a0(T∞ - c∞) + pe∞, so

  c∞ = T∞ + pe∞/a0, with pe∞ = (Σ of the h loadings)·y∞.

Shipped: c∞/T∞ = 1 + h_y/a0 = 1 - 0.2141 = **0.786**. MCE: PE∞ = 0, so c∞/T∞ = **1**. Row 2.3 made the target count a sustained
change in full; the expectation still forecasts its reversal under AR(0.9636) and subtracts 21 % of it for ever. This is part of
finding E3's residue, not only E7's. [stated algebra; checked on a scalar toy of the host: shipped 0.786 at Q200]

**(c) The consistent expectation.** PAC weights from the shipped PAC parameters: d0 = **0.12000000** (= a0, exactly),
d1 = **0.10351152**, D(1) = Σd_i = 0.86495 [stated: `hVectors` on a white-noise state and its lag, H = [[0,0],[1,0]], gives h =
(d0-d1, -d0)]. Because T_t is a function of (t-1) states, E_{t-1}ΔT_t = ΔT_t is known, and the consistent term is

  pe*_t = d0·(T_t - T_{t-1}) + Σ_{i≥1} d_i·E_{t-1}ΔT_{t+i}.

Two belief systems give two answers:

- **(ii) the companion's own VAR** (y AR 0.9636; P its filter). Computed with `hVectors` on the states [y, P, y(-1), P(-1)]:
  h = **+0.06537529·y(-1) - 0.06835659·y(-2) + 0.03940530·P(-1) - 0.05164341·P(-2)**. Sum -0.015219, so c∞/T∞ = **0.873**.
  This is still not MCE's 1, because the companion says the permanent part also reverts.
- **(iii) row 2.3's own decomposition** (P is the household's estimate of permanent income, so under the belief that defines it
  E_{t-1}ΔP_{t+j} = 0; the transitory part y - P is expected to be gone by t): E_{t-1}ΔT_{t+1} = w(P_{t-1} - y_{t-1}), and later
  terms are 0. Hence
  pe*(iii) = d0·[w(y_{t-1}-y_{t-2}) + (1-w)(P_{t-1}-P_{t-2})] + d1·w·(P_{t-1} - y_{t-1})
  = **+0.00939247·y(-1) - 0.06835659·y(-2) + 0.11060753·P(-1) - 0.05164341·P(-2)**. Sum **0** (exact: d0w - d1w - d0w + d0(1-w) +
  d1w - d0(1-w) = 0), so c∞/T∞ = **1**, as MCE. [stated algebra]

**The consistent weight is therefore not a scalar.** No value of `au_c_tw_yh` reproduces either form: a scalar c gives
c∞/T∞ = 1 - 0.214c, and its first-quarter sign stays wrong (shipped Δc at Q2 after a rise in y is -0.026 per unit; (ii) +0.067;
(iii) +0.015; MCE +0.47). E7's scalar 0.5696 matches (ii)'s long run (0.592 would) but not its timing. [stated, toy]

**Toy of the host alone** (per unit of y; scratch `co2_toy.py`, partial equilibrium):

| path | shipped | (ii) | (iii) | MCE |
|---|---|---|---|---|
| transitory AR 0.9636: peak | +0.356 @Q23 | +0.429 @Q19 | +0.410 @Q31 | +0.341 @Q10 |
| permanent step: Q20 / Q200 | +0.498 / 0.786 | +0.644 / 0.873 | +0.480 / **1.000** | +0.954 / 1.000 |

**Size on the record's own paths** (the correction pushed through the host on the dumped R0 income-ratio paths,
`research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/r0_dump_RCL2_eps_i_s_g_c.txt`; RCL2 record, PE, no
feedback) [inferred]:

| arm | max abs(y) | (ii) Δ consumption, % | (iii) Δ consumption, % |
|---|---|---|---|
| eps_i | 0.0005 | ≤ +0.007 (Q16-20) | ≤ 0.004 |
| eps_c | 0.0029 | +0.027 Q2, -0.010 Q12 | +0.012 Q2, -0.012 Q8 |
| eps_s | 0.0048 | +0.04..+0.06 Q2-Q16 (R0 early fall -0.11 shrinks: away from MCE -0.15) | -0.01..-0.02 Q4-Q16 (toward MCE), +0.04 Q40 |
| eps_g | 0.0046 | +0.04 Q2-4 (away from MCE), -0.05 Q12-20 | -0.01..-0.02 Q4-8 (toward MCE), +0.03 Q16-20 |

On eps_i the income ratio hardly moves, so **no form of CO2 can touch the monetary consumption cell**. [inferred]

### CO2.3 Verdict: CHANGE PROPOSED, variant (iii), to Tier D with (ii) and a null as controls

An inconsistency remains, though it is not the one E7 named: the expectation forecasts the companion's y_t while the target is the
lagged, smoothed AU_PV_YH, and it leaves R0's long-run consumption at 0.786 of a sustained income change where MCE gives 1. Form (iii)
is the expectation consistent with the target row 2.3 built; (ii) is consistent with the companion VAR that row 2.3 departed from.
Expected effect: small in the short run (≤ 0.02 pp on the class cells), visible only where y moves permanently. If Tier D shows the
demand-arm cells moving away from MCE, or no measurable move, the row closes by measurement with this algebra recorded (DESIGN.md
row CO2, "otherwise").

### CO2.4 The edit

Not parameter-only (four new coefficients on two states; a scalar cannot express it). An anchor edit in
`auspac/model/apply_review_rows.m`, a new block after ROW 2.3 (it needs `AU_YHP`).

The correction is placed **inside pe_yh's own equation**. That keeps it out of MCE automatically: the MCE builder drops
`au_c_tw_yh*pe_yh` from the host, and pe_yh's equation stays as reporting-only (`build_joint_mce.m:41`). HY keeps the host term, so
HY gets the change, as it should (HY keeps the belief expectations).

The **gap form** needs a deviation state. `AU_YHP(-3)` cannot be used: lags deeper than two quarters go NaN in the inversion window (the
P60 trap, `auspac/blocks/employment.mod`, the AU_DLN_L2 note). So a new state `AU_YHD`, the BW pattern (`AU_PBW_DEV`), is zero on
history (X_AU_YHPREF is the realised ratio) and zero on the no-shock projection (X_AU_YHPREF = 0, y = 0).

```matlab
% ---- ROW CO2 (finding E7, Programme CO): the income expectation forecasts the LIVE income leg AU_PV_YH, not the companion's y_t.
% (iii): pe* = d0*(dPV) + d1*w*(P(-1)-y(-1)), d0/d1 the PAC weights of the shipped host; correction = pe* - h_y*y(-1), in deviations.
a_co2a = 'h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1);';
assert(numel(strfind(txt, a_co2a)) == 1, 'apply_review_rows ROW CO2: the pe_yh equation end');
txt = strrep(txt, a_co2a, ['h_pac_consumption_component4_var_AU_PI_M_lag_1*AU_PI_M(-1)' ...
    '+au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2));']);
a_co2b = 'AU_YHP =  au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF);';
assert(numel(strfind(txt, a_co2b)) == 1, 'apply_review_rows ROW CO2: the AU_YHP equation');
txt = strrep(txt, a_co2b, [a_co2b newline newline sprintf('\t[blockname='''',name=''AU_YHD'']') newline ...
    sprintf('\tAU_YHD =  AU_YH_RATIO-X_AU_YHPREF;')]);
% declarations (var AU_YHD; parameters au_cyx_on au_cyx_y1 au_cyx_y2 au_cyx_p1 au_cyx_p2), the regexprep idiom of the rows above.
% values: COMPUTED here, never typed -- see "coefficients" below; au_cyx_on = 1.
% history (root branch): db.AU_YHD = zeros (AU_YH_RATIO - X_AU_YHPREF is 0 on history by construction), next to db.AU_YHP.
```

Both anchors occur exactly once in `consumption_joint.mod` (and once in the hyb and mce files); `au_c_tw_yh*pe_yh` occurs once in R0
and HY and **0 times in MCE**. [stated, `grep -cF`]

**Coefficients, computed in the apply step, with the shipped literal as the self-check.** Read from the joint text: `rho_yh_aux`,
`au_yp_rho`, w (row 2.3's `wyh` token), `au_ecm_pac_consumption`, `au_hh_cor_pac_L1`, `h_pac_consumption_component4_var_AU_YH_RATIO_lag_1`;
β 0.98 from `consumption_block_report.txt` (`au_beta_discount_consumption`). Then:
- d0, d1 from `hVectors([a0; a1; β], [0 0; 1 0], 'var', 'dl', 2)` (h = [d0-d1, -d0]). Use a local copy of the formula if `pac-tools`
  is not on the path at build time [assumed-absent: I did not check the build path].
- **Assert** `hVectors([a0; a1; β], rho_yh_aux, 'var', 'dl', 1)` equals the shipped literal to 1e-10. This proves the weights are the
  ones that minted the host.
- (iii): `au_cyx_y1 = w*(d0-d1) - h_y`, `au_cyx_y2 = -d0*w`, `au_cyx_p1 = d0*(1-w) + d1*w`, `au_cyx_p2 = -d0*(1-w)`; assert their
  sum + h_y is 0 to 1e-12 (the long-run property).
- Values at the record: **y1 +0.03508066, y2 -0.06835659, p1 +0.11060753, p2 -0.05164341** ((ii) for the Tier D control:
  y1 +0.09106348, p1 +0.03940530, same y2 and p2).
- Assert `au_yp_on == 1` in the joint: the coefficients assume the P term is live.

**Other generators:**
- `build_joint_mce.m` (MCE and HY): **no line**. MCE drops the host term, so the correction is reporting-only there; HY inherits it
  from the R0 text. `AU_YHD` exists in both as an ordinary equation. [stated for the host-term drop; inferred for the rest]
- `pf_x_drop.m`: **no line**. No new varexo (X_AU_YHPREF is still read in MCE by AU_YHP and AU_YHD). [stated]
- `auspac/parity/auspac_baseline.m`: **one line**, next to :1123:
  `if any(strcmp(M_.param_names, 'au_cyx_on')), gnm{end+1} = 'au_cyx_on'; end`. On the all-off reference pass `au_cty_on` = 0, so
  AU_YH_RATIO follows its AR law from the launch value and AU_YHD, AU_YHP are non-zero there; without the gate the reference path
  carries the correction and C-Q1 drifts. This is row 2.3's own precedent. [inferred]
- `pe_eval_names.m`: no change expected. pe_yh is already evaluated on history; its new terms read AU_YHD and AU_YHP, both zero on
  the dbase. The apply step must write AU_YHD before `pilot_gate` evaluates. [inferred]

**Tier D runs.** DEV_SET is applied **before** DEV_PATCH (`run_dev.sh:36-48`), so DEV_SET cannot reach parameters the patch creates.
The patch should read its variant from the environment and be run three times (the record panel is cached after the first):
```
AUSPAC_SCRATCH_ZERO_FILL=1 CO2_VAR=iii DEV_MCE=1 DEV_PATCH=<scratch>/patch_co2.py zsh auspac/run_dev.sh CO2iii
AUSPAC_SCRATCH_ZERO_FILL=1 CO2_VAR=ii  DEV_MCE=1 DEV_PATCH=<scratch>/patch_co2.py zsh auspac/run_dev.sh CO2ii
AUSPAC_SCRATCH_ZERO_FILL=1 CO2_VAR=off DEV_MCE=1 DEV_PATCH=<scratch>/patch_co2.py zsh auspac/run_dev.sh CO2off
```
`AUSPAC_SCRATCH_ZERO_FILL=1` gives AU_YHD a zero history in the workspace (`auspac_baseline.m:126-131`). Tier D cannot add the
baseline gate line, because the workspace is re-synced from the live tree each run. The reference pass therefore carries the term in
Tier D: this moves levels, not differenced cells (`off` is the check).

### CO2.5 Pre-registered predictions (Tier D, R0 + MCE panel; variant (iii))

| cell | prediction |
|---|---|
| **every MCE cell** | **unchanged** (abs diff < 1e-6): the term cannot reach MCE |
| `off` variant, every cell | unchanged against the record (abs diff < 1e-6) |
| R0 eps_i: consumption, GDP, unemployment | abs move < 0.01 pp (y moves ≤ 0.0005) |
| R0 eps_c / eps_g / eps_s consumption, Q1-Q8 | moves ≤ 0.03 pp; eps_s and eps_g early cells toward MCE (more negative / less positive) |
| R0 eps_s consumption, the later rise (+0.14 @Q32) | +0.02..+0.05 (larger) |
| R0 long-run consumption on permanent arms (eps_tot_perm, eps_pop_barB, eps_eff_bar, eps_ustarA, LR mini) | shifts by +0.214·y∞ (% of level per unit of the ratio's permanent move), toward the MCE value; abs move < 0.1 pp where abs(y∞) < 0.005 |
| R0 extra arms (not in Tier D; read at landing): eps_qm_trend consumption at Q200 | +0.08 % (y∞ +0.0039); eps_gtrend consumption at Q200 lower by about 0.3 % (y∞ -0.0147) |
| signs | 0 sign flips |
| (ii) control | larger short-run moves than (iii): eps_s / eps_g Q2-Q8 +0.04 (away from MCE); long run +0.127·y∞ |

### CO2.6 Kill clauses

- K1: any MCE cell moves by more than 1e-6. The patch leaked into the forward model.
- K2: `off` differs from the record. The patch is not inert when gated off.
- K3: R0 eps_i consumption moves by more than 0.02 pp. That contradicts the algebra (y barely moves there), so the implementation
  is wrong.
- K4: a long-run consumption row that passes on NTL2 fails in the Tier D LR mini, or the pilot's history replication (WALL 1, 1e-6)
  fails at landing (gap form broken; RCL1's lesson).
- K5: any D3-type sign flip on R0 or HY consumption or GDP.
- Adopt bar (DESIGN.md): if the eps_c / eps_g / eps_s consumption cells move away from MCE more than toward, close by measurement and
  keep the shipped term.

### CO2.7 What this reading cannot see

- GE feedback. The table above is the host alone on RCL2 paths. Income, GDP and the rule respond to the consumption change; the
  general-equilibrium size can be up to about 1.5x the PE size, and sign changes in the tail are possible.
- y∞ on the class arms. No report carries AU_YH_RATIO for the class arms except the four in the RCL2 dump and the seven extra arms.
- Whether R0 long-run consumption is already above MCE on an arm (population: +0.945 / +0.914 at RCL2). If y∞ > 0 there, (iii) pushes
  R0 further from MCE even though the algebra is right; the residue would then be elsewhere.
- Whether `hVectors` is on the MATLAB path inside `build_joint`, and whether any guard parses the `pe_yh` line (I found none:
  `grep pe_yh` hits only generated drivers, `pe_eval_names.m` and `probes/phase_probe.m`). [assumed-absent]

---

## Row CO3: the regime gaps in unemployment and on the term-premium arm

### CO3.1 Which equations differ between the regimes (exhaustive)

Equations were parsed by `[name=...]` tag from the three generated files and compared text for text (scratch `eqdiff.py`). [stated]

- **HY vs R0: two equations only.** `AU_I10Y_GAP` (R0 :2554 `AU_PV_I+AU_TP_GAP+res`; HY :2470 the 40-quarter forward average plus TP)
  and `AU_PV_I_UIP`; plus the new `AU_PV_ANCHOR_UIP`.
- **MCE vs R0: fourteen equations.** The six PAC hosts (`AU_HH_COR`, `AU_IB_M`, `AU_IB_NM`, `AU_IH`, `AU_L_MKT`, `AU_PQ_NM`, each
  belief `pe_*` replaced by `PE_MCE_*`, :3218-3233); `AU_HH_TARGET` (`AU_PI_GAP(+1)`); `AU_PV_YH` (forward); `AU_I10Y_GAP`,
  `AU_PV_I_UIP` (as HY); `AU_UC_TREND`, `AU_DLN_PH` (dwelling real rates on `AU_PI_GAP`, not belief plus wedge); `AU_L_HAT` (gap-form
  references `X_AU_YGAPREF`, `X_AU_RWREF`); `AU_PV_U` (×`au_pvu_live` = 1); plus `AU_PV_ANCHOR_U` (no reader in MCE: only its
  declaration and its own equation, `grep`).

**The key fact.** HY matches R0 on every real cell that matters here (per +100 bp unemployment 0.084 against 0.080, GDP -0.253 against
-0.246; term premium: business investment -0.252 against -0.256, unemployment 0.023 against 0.024; `class_table_report.txt:400-611`).
HY differs from R0 only in the financial forward equations, so **the forward long rate and UIP do not carry either gap**. The gaps sit
in the MCE-only rows, and among those in the PAC hosts' expectations. [stated cells; inferred conclusion]

Neither the term-premium equation itself nor the long rate is the carrier. `AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1) + au_beta1_tp*AU_Y_GAP(-1)
+ AU_USTP_GAP*au_beta2_tp + res_AU_TP` (:2602; ρ 0.8807, β1 0, β2 0.3) is identical in all three files. The 10-year yield on the TP
arm is +1.000 / +0.977 / +0.991 at Q1. [stated]

Not carriers (identical equations; the IRF gap only passes through them): `AU_U_GAP` (:3238, identity on heads and participation),
`AU_LFP_GAP` (:3319), `AU_H_GAP` (:3322), the sector heads `AU_N_M/NMK/AG` (:3562-3568), `AU_N_MKT` (:3571), `AU_PV_U` (identical
at `au_pvu_live` = 1), and `AU_L_HAT`'s MCE references (exogenous, so they cancel in shocked-minus-no-shock; `au_n_rw` = 0). [stated
equations; inferred cancellation]

### CO3.2 The unemployment gap (per +100 bp: R0 +0.080 @Q10, MCE +0.169 @Q6, HY +0.084)

**The hours host, leg by leg** (`consumption_joint.mod`):

| leg | where | text / value | class |
|---|---|---|---|
| host R0/HY | :2698 | `diff(log(AU_L_MKT)) = 0.3*(AU_L_TARGET(-1)-log(AU_L_MKT(-1))) + 0.4*Δl(-1) - 0.0048*AU_DLN_L2 + 0.0201*AU_DLN_L2(-1) + pe_l_o + gn·ΔAU_L_O(-1) + 1*pe_l_hat - 0.0396*AU_YHAT_NM_DEM + 0.2314*diff(AU_Y_GAP)` | log hours |
| host MCE | mce :2582 | same, with `pe_l_o + gn + pe_l_hat` replaced by `PE_MCE_AU_L_MKT` (:3230): `PE_t = 0.7·0.98·PE_{t+1} + 0.3·ΔAU_L_TARGET_t` | log hours |
| target | :2704 | `AU_L_TARGET = AU_L_O + AU_L_HAT*au_l_hat_w` (w = 1) | fraction |
| hat target, live | :2716 | `AU_L_HAT = 0.743*AU_L_HAT(-1) + ((AU_YHAT_NM_DEM - 0.743*AU_YHAT_NM_DEM(-1))/0.583) + AU_DPOP_BAR(-1) + res` → in differences, **AU_L_HAT ≡ AU_YHAT_NM_DEM/0.583** (the AR cancels: dump eps_i Q8 -0.0031249 against -0.0018218/0.583 = -0.0031249) | fraction |
| belief | :2694 | `pe_l_hat`: L_HAT(-1) **-0.13401**, YHAT_NM(-1) +0.00973, U_GAP(-1) -0.00170 (U in pp, the literal absorbs the /100), DPOP_BAR +0.3625, the rest < 5e-4 | fraction/q |
| companion law | `auspac/blocks/employment.mod:265` | `AU_L_HAT = 0.743*AU_L_HAT(-1) + 0.257*au_l_hat_okun*(AU_U_GAP(-1)/100) + ...`, `au_l_hat_okun` = 1.7153 × (-1.4411) (row 2.5, `employment.m:90-92`); visible pp-to-fraction bridge /100 | fraction |

**Decomposition on the record's own R0 paths** (the host rebuilt from the RCL2 dump; it reproduces the dumped hours: eps_i trough
-0.00180 @Q10 against the dumped -0.00176 @Q12) [inferred, PE, holding the target path]:

| arm | R0 rebuilt | belief pe_l_hat off | forward PE (MCE recursion) on the same target | observed MCE/R0 unemployment |
|---|---|---|---|---|
| eps_i | -0.00180 @Q10 | -0.00275 @Q10 (×1.53) | -0.00272 @Q7 (×1.51) | 2.10 (Q6 vs Q10) |
| eps_s | -0.00854 @Q7 | ×1.60 | -0.01263 @Q4 (×1.48) | 1.71 |
| eps_c | +0.00609 @Q4 | ×1.62 | +0.00815 @Q3 (×1.34) | 1.47 |

**Ranked candidates for the unemployment gap:**

1. **The hours host's expectation (`pe_l_hat` belief vs `PE_MCE_AU_L_MKT`).** The companion believes the hat target reverts at 0.743,
   so in a downswing its expectation pushes hours *up* (+0.00028/q at Q8 on eps_i), while the forward term pushes them down early. On the
   R0 target path it accounts for a factor of about 1.5 of the 2.1, and all of the timing (Q10 → Q7; MCE peaks at Q6). On eps_s and
   eps_c it accounts for most of the gap. **Rank 1, most of the gap.** [inferred]
2. **A larger, earlier market-demand path in MCE.** The demand hosts and the price host are forward in MCE: GDP -0.282 against -0.246,
   leading at Q2 against Q3. That feeds the same hat target (÷0.583) and the contemporaneous legs (`au_l_ygap_sr`, `au_l_dy`, `AU_H_GAP`).
   Within it, business investment (-0.57 against -0.39) is the largest regime gap, and it is the term-premium carrier below. **Rank 2,
   the remainder.** [inferred]
3. The dwelling real rates and the consumption target's expected inflation (MCE-only reads). Dwellings are within 3 % across regimes
   (-1.47 / -1.43). **Negligible.** [stated cells]

**Is there a model-consistent R0 counterpart for candidate 1? Not one with a Tier 0 basis.** The live hat target is the market-demand
gap over 0.583. Its own persistence on history (dbase_updated, 1995Q1 on, excluding 2020-21, N 118):
- AR(1) **0.827 (s.e. 0.052)**, t against the companion's 0.743 = **+1.62**. Under R89 the anchor is not rejected, so the companion
  persistence stays. Shipping 0.827 would move h to -0.095 and the PE hours response by about ×1.25.
- AR(2): φ1 1.054 (0.080), φ2 **-0.276 (0.077)**. The momentum is significant, but the AR(2) companion's h (-0.0602·hat(-1),
  -0.0781·hat(-2)) moves the R0 hours response by only ×1.01 (eps_i), ×1.03 (eps_s), ×1.10 (eps_c). Its loadings sum to -0.138, the
  same reversion pull.
- A companion with no partial adjustment was tested at row 2.5 and flips R0 unemployment's sign (§1.-1172).

The difference is the forward term itself: anticipating a hump that the backward belief cannot see. That is the R0/MCE difference by
design. [stated estimates; inferred conclusion]

### CO3.3 The term-premium gap (business investment per 100 bp TP: R0 -0.256 @Q16, MCE -0.682 @Q15, HY -0.252)

**The business-investment host and its belief, leg by leg** (`consumption_joint.mod`):

| leg | where | text / value | class |
|---|---|---|---|
| host R0/HY | :2524 | `... + pe_ibnm_o + gn + au_binv_hat_w*pe_ibhat + ...`, a0 0.07, L1 0.33, L2 0.11, `au_binv_hat_w` 1 | log |
| host MCE | mce :2466 | `PE_MCE_AU_IB_NM` in place of the `pe_*` terms | log |
| hat target, live = companion law | :2539; `business_inv.mod:265` | `AU_IB_NM_HAT = 0.694*AU_IB_NM_HAT(-1) + 0.306*(AU_YHAT_NM(-1) + sigma_nm_w*AU_RKB_GAP(-1))`, `sigma_nm_w` -0.2169 (the P67C bridge, `-sigma_nm/uc_k_ss`) | fraction |
| user cost, **live** | :2563 | `AU_RKB_GAP = (0.25*AU_I_GAP + 0.75*AU_I10Y_GAP)*0.10926 + 0.89074*AU_RKB_GAP(-1) + ...` (`au_rkb_ar_L1` estimated in `financial.m:1252`; `au_rkb_i10y` = 1 - AR, row 2.2) | rate class, no bridge from I_GAP / I10Y_GAP (%/q) |
| user cost, **companion** | `business_inv.mod:248`; `business_inv.m:49-60, 268` | `AU_RKB_GAP = au_rkb_ar_L1*AU_RKB_GAP(-1) + 0.0442*AU_I_GAP(-1)`, with **au_rkb_ar_L1 = rho_rKB_aux = 0.162** at mint time (`business_inv_block_report.txt:54-55`, "companion only") | same |
| belief | :1484-1498 | `pe_ibhat`: IB_NM_HAT(-1) -0.05651, RKB_GAP(-1) **-0.00154**, I_GAP(-1) -0.00068, YHAT_NM(-1) +0.01494; **no AU_TP_GAP state** (`business_inv.mod:200`, var_model members) | fraction/q |
| long rate | :2554 | `AU_I10Y_GAP = AU_PV_I + AU_TP_GAP + res` (TP one for one, no bridge) | %/q |

**Ranked carriers:**

1. **The companion's user-cost persistence, 0.162 against the live law's 0.8907.** The port solve reproduces the shipped RKB literal at
   AR 0.162000 exactly. The companion therefore expects any user-cost move to be gone within two quarters, while the live user cost
   (AR 0.89, plus a TP driver at 0.88) stays high for years. Row 2.2's own derivation, `(1 - 0.8907)*(0.25 + 0.75*0.2062) = 0.0442`
   (`business_inv.m:51-52`), is the reduced form of the live law **only if the companion's AR is 0.8907**. With 0.162 the belief's
   long-run cash-rate gain is 0.0442/0.838 = 0.053, against the live 0.405, which is 13 %. Tier 0 against the anchor it replaces: the
   live user cost's own AR(1) on history is **0.956 (s.e. 0.017)**, t against 0.162 = **+47**. **Rank 1.** [stated]
2. **No term-premium leg in the companion.** On the TP arm the cash rate barely moves (-0.03 pp), so `pe_ibhat` sees only the current
   RKB level, at the 0.162 persistence. MCE sees the live path (TP AR 0.88 compounding RKB AR 0.89, a hump). **Rank 2, the same equation.**
   [stated structure; inferred size]
3. The other MCE hosts (consumption, hours) carry the TP arm's unemployment (0.024 against 0.053) by the CO3.2 mechanism. Not a TP
   term. [inferred]

**The model-consistent R0 counterpart exists: make the companion's user-cost law the reduced form of the live one**, completing row 2.2:

  AU_RKB_GAP = 0.89074·AU_RKB_GAP(-1) + 0.0442·AU_I_GAP(-1) + 0.08194·AU_TP_GAP(-1),

where 0.08194 = `au_rkb_i10y*(1-au_rkb_wcash)` = 0.10926×0.75, TP enters the long rate one for one, and no bridge is needed
(TP, I10Y, I_GAP and RKB's inputs are all %/q, and the live law carries no /100). AU_TP_GAP joins the companion VAR with its own law
`AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1) + res` (ρ 0.8807; `au_beta1_tp` = 0; USTP is treated as noise). AU_TP_GAP is constant on history
(std 0 in dbase_updated), so this leg cannot move history or any estimate. [stated]

Minted h under this law (port, holding the companion's other laws) [stated for HAT, RKB, TP; inferred for I_GAP]:

| state | shipped | live persistence, no TP | live persistence + TP |
|---|---|---|---|
| IB_NM_HAT(-1) | -0.05651 | -0.05651 | -0.05651 |
| RKB_GAP(-1) | -0.00154 | **-0.00685** | -0.00685 |
| TP_GAP(-1) | (absent) | (absent) | **-0.00224** |
| I_GAP(-1) | -0.00068 | about -0.0014..-0.0017 (the part through RKB moves from -0.0003 to -0.0009..-0.0014, with a belief rate AR 0.80..0.92; the YHAT_NM route needs the belief core) | same |

### CO3.4 Verdicts

- **Unemployment gap: CLOSE BY MEASUREMENT and disclose the attribution** (DESIGN.md row CO3, "otherwise"). The main carrier is the
  hours host's forward term against a mean-reverting belief. Its only Tier 0 counterpart (persistence 0.827) fails R89 (t 1.62) and is
  worth about ×1.25; momentum is worth ×1.01-1.10. Confirm the share with the strips in CO3.7 before writing the disclosure.
- **Term-premium gap (and the business-investment part of the monetary gap): CHANGE PROPOSED.** The companion user cost takes the live
  persistence and the TP leg. This reopens Amendment A2's port of `rho_rKB_aux` (`business_inv.m:252-269`; a soft barrier under R435)
  and completes row 2.2.

### CO3.5 The edit (the TP row is a block change, not a joint anchor)

It changes a minted h-vector, so it must go through the block and the pilot (the screen), as row 2.2 did. In `auspac/blocks/`:

1. `business_inv.m:268`: `set_param_value('au_rkb_ar_L1', pprod('rho_rKB_aux'))` becomes the live AR, carried as a literal
   (`0.8907411805671234`) because this block runs before `financial.m`. Keep the escape hatch `AUSPAC_RKBAR=ported` → 0.162. Keep the
   `nat_rkb_ar` report line.
2. `business_inv.mod:248` gains `+ au_rkb_tp_belief*AU_TP_GAP(-1)`; new parameter `au_rkb_tp_belief` = `0.0819441`, also a literal,
   with `AUSPAC_RKBT=off` → 0.
3. `business_inv.mod:200`: `'AU_TP_GAP'` joins the var_model eqtags, with a companion equation `AU_TP_GAP = au_rho_tp*AU_TP_GAP(-1) +
   res_AU_TP;`. It must be written the way the block's other live-law members are (not cherrypicked into the joint; follow how the belief
   core's members are kept out, `business_inv.mod:250-253`). I did not verify how aggregation treats a new tagged member. [assumed-absent]
4. `apply_review_rows.m`, next to the ROW 2.2 check (:136-145): assert the joint's `au_rkb_ar_L1` is within 1e-6 of the literal, and
   `au_rkb_tp_belief` within 10 % of `au_rkb_i10y*(1-au_rkb_wcash)`. Gate this on the env overrides, as `AUSPAC_RKBB` is.

Generators: `build_joint_mce.m` **no line** (MCE drops `pe_ibhat`; HY keeps it, rightly); `pf_x_drop.m` **no line** (no varexo);
`auspac_baseline.m` **no line** (a belief re-mint; no gap-form reference term is added). Pins that re-mint invalidates, to re-take at
landing: Check B's business-investment row (re-pinned at §1.-1172), Check F / Tier-3 h-vector records for `h_pac_binv_*`, Check J's
zero-loaded ratchet. [inferred]

**Tier D, before the block change** (parameter-only for the persistence, a patch for the TP leg; R0 + MCE):
```
TPa: DEV_MCE=1 DEV_SET="h_pac_binv_component2_var_AU_RKB_GAP_lag_1=-0.00684595,h_pac_binv_component2_var_AU_I_GAP_lag_1=-0.00155" zsh auspac/run_dev.sh TPa   # [superseded] (a tested variant's value, not the model's)
TPb: the same DEV_SET plus DEV_PATCH: anchor 'h_pac_binv_component2_var_AU_PI_M_lag_1*AU_PI_M(-1);' (exactly once in the joint; once
     in hyb and mce) -> '...*AU_PI_M(-1)+(-0.00223889)*AU_TP_GAP(-1);'
```
The I_GAP value is an approximation (see the table above); the screen's re-mint gives the exact one.

### CO3.6 Pre-registered predictions and kill clauses (TP row)

| cell | TPa (persistence) | TPb (+ TP leg) |
|---|---|---|
| **every MCE cell** | **unchanged** (< 1e-6) | **unchanged** |
| R0 eps_tp business investment (-0.256) | -0.45..-0.75 | -0.55..-1.0 (MCE -0.682) |
| R0 eps_i business investment (-0.390) | -0.55..-0.80 (PE: -0.24 from the RKB literal, -0.36 with the I_GAP approximation) | same |
| R0 eps_i GDP (-0.246) / unemployment (+0.080) | -0.26..-0.29 / +0.085..+0.10 | same |
| R0 eps_g business investment (+0.72 @Q3, later fall) | later fall deeper by 0.05-0.15 | same |
| R0 eps_s business investment (-1.27 @RCL2) | the later positive lobe +0.1..+0.2 larger (the user cost falls) | same |
| R0 consumption, dwellings, CPI | abs move < 0.03 pp except through GDP | same |

Kill clauses:
- MCE moves (more than 1e-6).
- R0/MCE business-investment ratio on eps_i or eps_tp outside [0.67, 1.5] (row 2.2's own bar).
- Any D3 sign flip on R0 business investment or GDP.
- The R0 LR mini loses a passing row.
- At the screen: the re-minted `h_pac_binv_*_RKB_GAP` differs from -0.00685 by more than 5 % (the port and the mint then disagree on
  the law).
- If TPb overshoots (R0 business investment on the TP arm more than 1.5× MCE) while TPa sits inside the bar, ship TPa only, and record
  the TP leg as measured and not adopted.

### CO3.7 What this reading cannot see, and the strips that settle it

This reading cannot see: GE sizes (every number in CO3.2 and CO3.3 is PE on RCL2 paths, or a toy); the belief core's I_GAP law (so the
re-minted I_GAP literal); and whether the MCE solver tolerates a host left backward.

**Strip verb (scratch only).** `build_joint_mce.m` has no verb for leaving a host backward (its options are `fin`, `anchor`, `mode`;
:101-116). Add one to the **dev-workspace copy only**, after the rsync, as `mce_strip.sh` patches the joint
(`research/audits_reviews/dynamics_review_2026-11-10/evidence/mce_strip/mce_strip.sh`): in the loop at :187,
`keep = strsplit(getenv('AUSPAC_MCE_BACKWARD'), ','); if any(strcmp(h.name, keep)), continue; end`. A skipped host keeps its belief
`pe_*` terms in MCE. Check that `pf_exhibit_setup` and `pf_termpe` do not assert six `PE_MCE_*` (the class table prints "6 PAC hosts").
[assumed-absent]

Read each strip on eps_i, eps_tp, eps_s, eps_c (DEV_CERTS), MCE only, T 100:

| strip | MCE with | settles | expectation if this spec is right |
|---|---|---|---|
| S1 | `AU_L_MKT` backward | the hours-expectation share of the unemployment gap | MCE unemployment per +100 bp 0.169 → about 0.10-0.12, peak later (Q8-10); GDP within 0.01 |
| S2 | every host backward except `AU_L_MKT` (that is HY + forward hours) | forward hours alone in an R0 world | unemployment about 0.11-0.13; GDP ≈ HY -0.253 |
| S3 | `AU_IB_NM` backward | the investment share of the TP and monetary gaps | MCE eps_tp business investment -0.68 → about -0.25..-0.30; eps_i -0.57 → about -0.40 |
| S4 | `AU_HH_COR`, `AU_IH`, `AU_IB_M`, `AU_PQ_NM` backward, one at a time | the demand-path remainder (rank 2) | each moves MCE unemployment by ≤ 0.02 |
| S5 (R0, parameter-only) | `DEV_SET="h_pac_l_component2_var_AU_L_HAT_lag_1=0"` | the bound: belief reversion off | R0 eps_i unemployment +0.080 → about +0.12; earlier peak |
| S6 (R0) | `DEV_SET="h_pac_l_component2_var_AU_L_HAT_lag_1=-0.0953"` (the AR(1) 0.827 estimate) | the only Tier 0 counterpart | R0 unemployment +0.080 → about +0.09; not enough to change the verdict [superseded] (a tested variant's value, not the model's) |

If S1 closes less than half of the unemployment gap, rank 2 is larger than estimated, and the disclosure must name the demand hosts
from S4 rather than the hours expectation.

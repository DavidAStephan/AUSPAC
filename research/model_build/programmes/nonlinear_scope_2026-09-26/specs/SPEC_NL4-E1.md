<!-- model-sha1: 4a329d5e18f9 | written 2026-09-26 | ladder-analyst; saved verbatim. NOTE (orchestrator): §2 says the W3E-R probe report was incomplete -- it has since run: HH_COR rho1 0.99184 vs rho_bar 0.99288, margin +0.00104 (register 1.-642); the spec bound eps <= 2.5 % -> |d rho| <= 1e-3 sits AT that margin, so C-W3 is load-bearing. -->
# SPEC NL4-E1: the household income aggregate `AU_YH_INC_AGG` as the exact log of a levels sum

Record L155A (consumption_joint.mod blob 4a329d5e18f9). The R102 calibration hold is in force. The phase is NL4 and this is its first row.
Marks: [S] = read in code or data at the cited line; [I] = inferred; [A] = assumed absent, which the builder must verify.

## §0 The object

**Current form** [S]
- Block source: `dd_twin/blocks/fiscal.mod:863-866`:
  `AU_YH_INC_AGG = (au_w_sav_l*AU_WT_H_REAL_GAP + au_w_sav_t*(AU_TR_H_REAL_GAP - AU_TR_H_FISC) + au_w_sav_p*AU_PROP_H_REAL_GAP)/(Σw)`.
  This is an IDENTITY with no residual. The joint model carries it at `consumption_joint.mod:2921-2922`.
- Weights: w = 0.896 / 0.154 / 0.132 (joint :1851-1853), sum 1.182. Normalised shares σ_A = 0.758037 / 0.130288 / 0.111675.
- Where the weights come from: production's sample-mean shares of gross disposable income (GDI) (`data/pac_blocks/estimate_sfc_saving_lite.m:28-39`).
  - Labour = compensation of employees (COE) + gross mixed income (GMI).
  - Transfers = A2302924W, total secondary income receivable.
  - Property = A2302916W.
  - consumption.m:874 asserts 0.154 / 0.896 against production.

**Readers** [S]
- `AU_HH_TARGET` (joint :2163), four tilts each netted against `AU_YH_INC_AGG(-1)`. The aggregate loading is −(β_cl+β_ct+β_cp+au_c_w) = −(0.513484 + 0 + 0.093708 + 0.119332) = **−0.726524**.
  - β_ct = 0 is Check X S4 EXPECTED (twin_structure_pin:167). **Not re-opened; this row does not touch it.**
- `AU_YH_DIS_REP` (fiscal.mod:871-873, joint :2925), a reporting sink.
- Nothing else. The object is host-only (consumption.mod:733-737): no belief companion, h-vector, PV literal, `h_pac_*` slot or Tier-3-style obligation reads it. A grep of `dd_twin/**/*.inc` finds only `simulation/estimation/{fiscal,consumption}` [S].

**History** [S]
- Built in `fiscal.m:458` and `:492-493`, with `yhd` at `:499`. Window `q0 = f7t0−1 .. f7t1`: 0 at q0 (`:454-457`), NaN outside (`Z2`).
- Saved at `:510` and cherrypicked at `:1222`. `consumption.m:1224` (C2) asserts that it reaches consumption/model.inc.

**Units:** every term is FRACTION (log-deviation). No `/100` or `*100` bridge exists or is needed [S]; the u-gap `/100` sits upstream in `AU_TR_H_REAL_GAP` (fiscal.mod:821). The steady state is 0.

**Component base conventions** [S] (the twin has three):

| leg | definition | base | level object |
|---|---|---|---|
| labour `AU_WT_H_REAL_GAP` | `AU_WB_L + (−0.4)·TAU_PAYG(−1)` | launch-zero: `au_wb_l_launch` −3.098524 (consumption.m:218-221) | `AU_HH_DIR` = COE / consumption deflator ($bn, 2023-24 prices), joint :3171; history build_dbase.m:233. **EXISTS** |
| property `AU_PROP_H_REAL_GAP` | `log(AU_PROP_HR) − trend − au_prop_launch` | launch-zero: `au_prop_launch` −4.575146 (fiscal.m:463-466) | `AU_PROP_HR`, joint :3354; history build_dbase.m:1403-1406 (A2302916W via get_series). **EXISTS** |
| transfers `AU_TR_H_REAL_GAP − AU_TR_H_FISC` | a behavioural AR(0.5) law (fiscal.mod:820-825) less its fiscal-rule component (joint :2856) | a recursion from 0 at q0 (fiscal.m:483-485). **No data content** | **NONE** |
| taxes | PAYG only, as a rate gap `AU_TAU_PAYG_GAP` | — | **NONE** (the PAYG level is inventory #21, a separate LOW row) |

**Transfers data** [S]
- Both candidate series sit in `data/abs_rba/abs_5206_household_income.xlsx` and are get_series-readable (`data/model_data_manifest.csv:8-9`):
  - A2302919C, social assistance benefits, SA;
  - A2302924W, total secondary income receivable, SA.
- The standalone `abs_5206_social_assistance.xlsx` is **unconsumed** (DATA_DICTIONARY.md:78).

**Launch-quarter data, 2025Q4** [S, model_data_quarterly.csv:317; $m]
- COE 351,577; property 80,303; A2302919C 43,729; A2302924W 77,492; GMI 48,815.
- Check [I]: 80,303 / 351,577 = 0.22841 = exp(au_prop_launch − au_wb_l_launch). So both launch constants sit at 2025Q4.

**Algebra: this decides what the row needs** [I, from the stated forms]
- Every leg is a trend- and base-centred log gap x_i. The exact log of the levels sum, less trend and base, is therefore `J-form: log Σ σ_i e^{x_i}`, with σ_i the base-level shares.
- **It needs base SHARES, not a transfers history.** SCOPE's "needs a transfers level" holds only for option B (§5-D1), and there only as one launch-quarter number.
- Today's form is exactly its first-order expansion at σ_A.
- **Jensen:** exact − linear = J = ½·Var_σ(x) + O(x³) ≥ 0. So the target can only move by −0.726524·J ≤ 0 through this channel.
- **Homogeneity:** log Σ σ e^{x+c} = c + log Σ σ e^{x}. A common move passes 1:1 in both forms, so:
  - LR1/LR2 and the −0.2735 non-tilt loading are untouched;
  - with β_ct = 0 the target moves by −0.2735·x on a common move in both forms (§1.-253's algebra holds unchanged).
- **Known answer:** x = (0, 0, −0.65) (the property gap's history extreme, inventory #7) gives J = 0.0177359 [ERRATUM: first written 0.017723, J at the unrounded −0.6497414].

**Netting reading** [I]: production nets `tr_H_fisc` additively in the log gap. So `exp(TR − TR_FISC)` is the level of transfers net of the fiscal component. No other reading exists without a transfers level.

**Not changed:** `AU_S_H_GAP` (row E2), the four tilts and β_ct = 0, the w_sav values, the WT/TR/PROP/TR_FISC laws, the PAYG weight −0.4, the belief core, production `au_pac.mod`, YUP/NADD/MUP (R102). There is no OLS range (the object is an identity), so no regressor END date applies.

**R101(c):** nothing is estimated or minted on this object.
- consumption.m's only `dyn_ols` is `AU_HH_OCOR_TARGET` (:347).
- The host has no `pac.estimate.nls` (:35), and its speeds are ported.
- The tilts are `pprod` ports (:709-715).
- No estimator reads the object. C-PV (§3) proves this at build.

**Coverage (R105):** `yh_inc_agg` is PARTIAL "through tr_H_real_gap and tr_H_fisc" (coverage_map_pin.txt:453). The partiality is inherited from the inputs, so it stays **PARTIAL** under either option. No COVERAGE count moves and **no ratchet re-pin is owed**. The pin's prose gets an optional hand-act addendum.

## §1 The edit list (every anchor asserted to occur exactly once; option A shares; E2/E5 per §5-D2)

- **E0 (Tier 0, no model change)**: new `research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e1_t0.m` → `nl4_e1_t0.txt`. R0 on L155A, ex post.
  - Arms: no-shock (T = 200 and 400), the 15 LR arms, and `eps_tot_perm`.
  - Per path, compute x_i, `J_t = log(e^x·σ_A) − x·σ_A`, and `0.726524·J_t`. Print max|·|, the value at Q1 and at T, and its ratio to max|Δ AU_HH_TARGET|.
  - Option-B first-order shift `x·(σ_B − σ_A)` for both transfer series (information for §5-D1).
  - The indicative W3e share ε (§3 C-W3) on R0 eps_tot_perm.
  - Known answers:
    - K-J: J(0, 0, −0.65) = 0.0177359 ± 1e-6 [ERRATUM, orchestrator, before any run: the spec first read 0.017723, which is J at the unrounded extreme −0.6497414].
    - K-C: J(c, c, c) = 0 to 1e-15 for c = 0.1.
    - K-NEG: J on a dispersed vector must be > 0.
  - Rule (SCOPE §2.1, fixed now): **CLOSE-LOW (not converted)** iff no-shock max_t 0.726524·J_t < 1e-4 **and** on every arm max_t 0.726524·|ΔJ_t| < 0.01·max_t|Δ AU_HH_TARGET_t|. Otherwise build.
- **E1 `dd_twin/blocks/fiscal.mod`.** Anchor, three lines verbatim:
  `  AU_YH_INC_AGG = (au_w_sav_l*AU_WT_H_REAL_GAP` / `                 + au_w_sav_t*(AU_TR_H_REAL_GAP - AU_TR_H_FISC)` / `                 + au_w_sav_p*AU_PROP_H_REAL_GAP)/(au_w_sav_l + au_w_sav_t + au_w_sav_p);`
  becomes:
  ```
    AU_YH_INC_AGG = log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)
                       + au_w_sav_t*exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC)
                       + au_w_sav_p*exp(AU_PROP_H_REAL_GAP))/(au_w_sav_l + au_w_sav_t + au_w_sav_p));
  ```
  The LHS is bare, there are no new parameters (so no `dyn_ols` substring risk) and no lags (so no auxiliary variables). The argument is > 0 for all x.
- **E2 `fiscal.mod`** (the DIS_REP anchor, three lines verbatim, from `  AU_YH_DIS_REP = AU_YH_INC_AGG` through `                - AU_TAU_PAYG_GAP;`) becomes:
  ```
    AU_YH_DIS_REP = log(exp(AU_YH_INC_AGG) + au_w_sav_t*(exp(AU_TR_H_REAL_GAP) - exp(AU_TR_H_REAL_GAP - AU_TR_H_FISC))
                        /(au_w_sav_l + au_w_sav_t + au_w_sav_p))
                  - AU_TAU_PAYG_GAP;
  ```
  It is exactly log Σ σ e^{x_gross} − PAYG, keeps its readers YH_INC_AGG and TR_FISC, and adds TR.
- **E3 `fiscal.mod`.** The anchor `  // component (production's Ricardian netting). IDENTITY.` is followed by:
  `  // ROW NL4-E1: the EXACT log of the share-weighted levels sum; production's weighted average is its first-order form. A common move passes 1:1 in both.`
  It contains no Check T claim phrases.
- **E4 `dd_twin/blocks/fiscal.m`.** Anchor, two lines verbatim:
  `    yhi(t)  = (pval('au_w_sav_l')*wth(t) + pval('au_w_sav_t')*(trh(t) - trH(t)) ...` / `             + pval('au_w_sav_p')*prh(t))/wsum;`
  becomes:
  ```
      yhi(t)  = log((pval('au_w_sav_l')*exp(wth(t)) + pval('au_w_sav_t')*exp(trh(t) - trH(t)) ...
               + pval('au_w_sav_p')*exp(prh(t)))/wsum);   % ROW NL4-E1: law = history
  ```
- **E5 `fiscal.m`.** Anchor `    yhd(t)  = yhi(t) + pval('au_w_sav_t')*trH(t)/wsum - E2.AU_TAU_PAYG_GAP(t);` becomes
  `    yhd(t)  = log(exp(yhi(t)) + pval('au_w_sav_t')*(exp(trh(t)) - exp(trh(t) - trH(t)))/wsum) - E2.AU_TAU_PAYG_GAP(t);   % ROW NL4-E1`
- **E6 `fiscal.m`, control C-E1.** Insert before the anchor `f7_win = sprintf('%s..%s', char(dbase.dates(f7t0)), char(dbase.dates(f7t1)));`:
  ```
  % ROW NL4-E1 CONTROL C-E1 -- the exact aggregate against its retired first-order law, WHOLE series.
  e1w = [pval('au_w_sav_l') pval('au_w_sav_t') pval('au_w_sav_p')]/wsum;
  e1x = [wth, trh - trH, prh]; e1lin = e1x*e1w';          % retired linear law: controls only, never saved
  e1J = yhi - e1lin; e1r = (q0+1:f7t1)';
  assert(all(isnan(yhi([1:q0-1, f7t1+1:nT]))) && all(isfinite(yhi(q0:f7t1))), 'fiscal NL4-E1 C-E1: history not NaN outside its window / finite inside');
  assert(all(e1J(e1r) >= -1e-15), 'fiscal NL4-E1 C-E1: Jensen violated -- a share or sign is wrong');
  assert(max(e1J(e1r)) > 1e-3, 'fiscal NL4-E1 C-E1 arm L: the history equals the retired linear law -- the exact form did not land');
  assert(abs(log(exp([0.1 0.1 0.1])*e1w') - 0.1) < 1e-14, 'fiscal NL4-E1 C-E1: common move not 1:1');
  fprintf('fiscal NL4-E1 C-E1: exact-minus-linear on history max %.4e at %s, launch %.4e\n', max(e1J(e1r)), ...
      char(dbase.dates(q0 + find(e1J(e1r) == max(e1J(e1r)), 1))), e1J(f7t1));
  ```
  - The arm-L bar is calibrated on the known answer (history J ≥ 0.0177 if the property gap reaches −0.65 [S, inventory]). If the bar fails, the inventory's premise is wrong: STOP. Never lower the bar.
  - Also write the same line into fiscal_block_report.txt. It is not a parameter line, so Check V is unaffected.
- **Option B only (§5-D1):** a `get_series` read in `build_dbase.m` after `:1406`, the IG7c2 precedent, giving `AU_TRN`/`AU_TR_HR` as data, NaN where the ABS series is absent.
  - Three launch shares are set in fiscal.m, each asserted to be at the same quarter as `au_wb_l_launch`/`au_prop_launch`.
  - Names must be grepped both ways for substring collisions.
  - The parameter list goes in the same edit.
  - Not specified further until ruled.
- **Evidence:** before the pilot, snapshot every `simulation/estimation/*/parameter-values.inc` and the block reports into `evidence_E1/pre/`, and run `nl_baseline_snap` (the L155A no-shock path).
- **Checked unchanged** [S]:
  - `build_joint.m`, `build_joint_pf.m`, `build_joint_mce.m`: none anchors on the object (the mce `AU_PV_YH` rewrite at :272-280 is untouched).
  - consumption.mod/.m: the target text, C1a/C1b/C3 (the loading stays −0.726524) and the C2 wiring (:1224).
  - The cherrypick lists: no new name.
  - Checks B/F/J/MJ, frozen_states_pin, minted_loadings_pin and the unit_bridges_pin: they carry no w_sav/YH/TR entry.
  - `check_identity_histories.py`: FUNCS include log/exp (:65), and HEAD scoring uses the tail (:277-282).
  - `twin_claims_pin:237` (a fiscal.m WT line, not edited).
  - coverage_inventory: `yh_dis_rep`'s driver list gains `tr_H_real_gap` [A: regenerate `make_coverage_inventory.py` as a hand act; verify Check C does not ratchet driver sets].

## §2 Predictions (L155A → E1; mod_sha1 changes; every parameter-values.inc byte-identical)

| # | prediction | what else would produce it |
|---|---|---|
| P0 | T0: K-J, K-C, K-NEG pass. No-shock max 0.7265·J ≤ 2e-4 [I]; eps_tot_perm and eps_wdr_perm ratio ≥ 1 % ⇒ **BUILD** [I] | a CLOSE-LOW is equally possible. The T0 rule, not this guess, decides |
| P1 | Pilot ALL PASS by its log. C-E1 prints the history max ≈ 0.018–0.03 (early sample) and launch |J| ≤ 5e-4 [I] | a max ≈ 0 means the history stayed linear (arm L fires) |
| P2 | C-PV: every block's parameter-values.inc (h-vectors included) byte-identical | a hidden estimator reading the object. C-PV separates it; it is a STOP, not a disclosure |
| P3 | Check H rows owned: YH_INC_AGG and YH_DIS_REP HEAD, tail ≤ wall. The first-observation values change (informational). ZIMIC `AU_HH_TARGET` max moves by ≤ 0.02 and stays ≤ 2 × 1.054e-01 | a tail breach means law ≠ history (E1 vs E4 mismatch) |
| P4 | Mini (all 15 arms + eps_tot_perm): 0 new unpinned FAIL/MOVING. Walled rows' dev@T move < 1e-5 (terminal dispersion is second order). LR1/LR2 exact (homogeneity) | a byte-identical mini is also the failure mode "equation not compiled", separated by C-E1 arm L and the joint text grep (C-LIVE) |
| P5 | LR5 eps_tot_perm / eps_wdr_perm (REPORT): Δ AU_HH_COR@T ≤ 0 [I], |Δ| ≤ 0.05 % [I] | a positive Δ means a share or sign error, or GE dominance (report, no wall) |
| P6 | No-shock, calibration held (`nl_snap_E1_vs_L155A`): Δ HH_COR ≤ 0 [I]; |Δ HH_COR| ≤ 0.02 %; GDP ≤ 0.01 %; u-gap ≤ +0.005 pp; policy rate ≤ 1 bp; terminal |ΔY_GAP| ≤ 1e-4; Q1 |ΔHH_COR|, |ΔYER| ≤ 1e-3 % | a permanent no-shock property/labour dispersion (the unwinding commodity cycle) would give a permanent J, like D2v's −0.23 % from a 0.0012 drift. T0's J_T measures it first |
| P7 | A2's closure finding is unreachable: no sector's supply changes [I] | — |

- **D-lines at risk:**
  - **D0 slow-mode (R96/R99 family):** LR3 × {eps_pibar_au, eps_ustar_B, eps_i, eps_g} × {R0, MCE, HY} × AU_HH_COR, and through GE AU_YER, AU_K, AU_KB_NM, AU_NFA_GDP. Predicted |Δdev@T| ≤ 1e-5, so none new.
  - D3: no class sign lost.
  - D2′: nothing implausible.
  - LR1/LR2 stay EXACT.

**W3e under W3E-R (R109; G-B windows M Q96–105, L1 Q146–155, L2 Q196–205; T\* = 320, witness 380; ρ̄ from the probe's controls)**
- **Can E1 move a late δg root?** It cannot create one [I, algebra].
  - The target's extra term is −0.726524·J(x_t).
  - Late, x_t → c (the permanent-shock terminal gaps), and δJ_t = Σ_i (ω_i(c) − σ_i)·δx_i,t + O(|x−c|·|δx|), with ω_i(c) = σ_i e^{c_i}/Σσe^{c}.
  - Every root of δJ is therefore a root (ρ_i) or a product (ρ_iρ_j, faster) of the existing gap modes.
  - E1 only **re-weights** existing modes in **AU_HH_COR's** target, with weights ≈ σ_i(c_i − c̄), first order in the terminal dispersion. The other five hosts' targets do not read the object and move only through GE.
- **Bound** [I, triangle inequality on the envelopes]: let ε = max over W of max_{t∈[W_start, L2_end]} |δ(0.7265·J)_t| / E_TGT(W). Then ρ' ∈ ρ·[((1−ε)/(1+ε))^{1/50}, ((1+ε)/(1−ε))^{1/50}]. **ε ≤ 2.5 % gives |Δρ| ≤ 1e-3.**
  - Direct channel only: GE second rounds are not bounded.
  - I cannot bound ε from the code. The permanent pcom shock is exactly the one that makes property income disperse from labour.
  - So ε is a **measured control** (C-W3), not a prediction.

| host | pre-registered | basis |
|---|---|---|
| HH_COR | verdict = the record's; if C-W3 ε ≤ 2.5 %, |Δmax(ρ1,ρ2)| ≤ 1e-3, else no prediction (the gate decides) | direct channel |
| IB_NM, PQ_NM | |Δρ| ≤ 2e-4 [I], verdict unchanged | GE only |
| IH, N_MKT (controls) | |Δρ| ≤ 2e-4 [I]. ρ̄ is the probe's ruled value, not recomputed on this build [I reading of R109] | GE only |
| IB_M | DUST, unchanged | exact 0.9 root |

- The W3E-R probe report on disk is incomplete (K0 only, `w3e_redesign_probe_report.txt:3`). The record's ρ values are not yet measured. The bands are SPEC_W3E_R §2's (HH_COR 0.980–0.993).
- **P4b (fragile pairs):** `biphasic_legs.csv` belongs to the parity battery, retired at §1.-580 (D6). No T1 label is scored for this row, so no fragile pair is pre-registered.

## §3 Controls (each can be seen to fail)
1. **K-J / K-C / K-NEG** (T0): a wrong share vector fails K-J, and a missing normalisation fails K-C.
2. **C-E1** (fiscal.m, whole series): the NaN/finite mask, Jensen, arm L (> 1e-3) and the common move. Arm L fires on an unpatched E4; Jensen fires on a sign or share error.
3. **Check H PASS**, with `--negative` still firing, plus the owned rows per P3.
4. **C-PV:** a diff against `evidence_E1/pre` must be empty. Fed a perturbed file, it must report a difference.
5. **C-LIVE:** `consumption_joint.mod` carries `log((au_w_sav_l*exp(AU_WT_H_REAL_GAP)` exactly once, and `(AU_PROP_H_REAL_GAP*au_w_sav_p+` zero times. This separates "not compiled" from "no effect".
6. **C-Q1:** the no-shock Q1 bounds of P6.
7. **C-SIGN:** on the E1 build's R0 paths, YH_exact − YH_lin(same x) ≥ −1e-15 on every arm (algebraic; it fails only on an implementation error).
8. **C-COMMON:** eps_pop_bar_B R0 |J_T| ≤ 1e-6.
9. **C-W3:** ε per window on the E1 build's permanent-pcom PF paths (the gate's solves), with the implied Δρ bound printed beside the gate's ρ. It is disclosure; the gate's verdict is the wall.

## §4 Kill clauses
1. PILOT ABORTED (by the log), a PF own-rate REFUSAL on any host, or Check H FAIL on a row this stage owns → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING, or an arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated also falls here.
3. NL4 phase battery: a new D0 outside R96/R99, a lost D3 sign, any D5 wall (including W3E-R: any host FAIL under the ruled ρ̄, or VOID), a D2′ implausible cell, or LR1/LR2 not exact → REVERT.
   - The brief pastes no R8 sentence and no §1.-299 refinement, so none is quoted here. The orchestrator must paste them verbatim if clause 3 is to carry them.
   - The R8 block is **not emptied by any register entry I can cite**. Its instrument (the parity battery, D6) is retired at §1.-580, so it is **in force but inert** for this row (SPEC_LD1's reading).
4. Any §3 control fails → STOP.
5. Check H breaks an identity this row does not own → fix the construction, never the pin.
- **T0 CLOSE-LOW** is a protocol outcome (SCOPE §2.1). It is reported, not built, and is not a kill.
- Comparator bands are warnings.
- **Hand acts after the battery:** README §6.2/Check U, the TT table, the Check W re-freeze, SEC, the optional coverage prose, and `make_coverage_inventory.py` if E2 lands.

## §5 Decisions for the principal
- **D1: base shares.** This needs a ruling only if B is wanted.
  - **(A) production's normalised w_sav.** No new data. It replaces exactly one named first-order approximation. First-order dynamics are identical.
  - **(B) launch-quarter data levels.** Needs one transfers launch value: B-SA uses A2302919C, B-SI uses A2302924W, which is production's own w_sav_T series.
  - B changes the **first-order** net target loadings (β − 0.726524·σ):

    | | WT | TRnet | PROP |
    |---|---|---|---|
    | A | −0.0372 | −0.0947 | **+0.0126** |
    | B-SA | −0.0236 | −0.0668 | **−0.0290** |
    | B-SI | **+0.0120** | −0.1105 | **−0.0208** |

  - B-SA shares 0.739 / 0.092 / 0.169; B-SI shares 0.690 / 0.152 / 0.158. The arithmetic uses the 2025Q4 values in §0 [I].
  - B flips the property tilt's sign (and, under B-SI, labour's). That respecifies production's composition tilt (C3's economics), which is more than a de-linearisation.
  - **Recommend A.** File B as its own row with its own ruling. If B is ever taken, use B-SI, which matches production's w_sav_T definition. Disclosed and not in scope: the twin's labour leg is COE only while w_sav_L includes GMI (the IG7a departure).
- **D2: convert `AU_YH_DIS_REP` in the same row.** Recommend yes. Otherwise a reporting sink carries an exact base plus a linear add-back. Its cost is one added driver on a sink.
- **D3: sequencing.** Recommend that E1's phase battery runs only after W3E-R lands (probe VALID/PASS, then `apply_W3E_REDESIGN.py`, the principal's act).
  - Under the legacy wall (IB_NM 4.948e-2 against 5e-2), E1 reaches IB_NM only through GE and I cannot bound it. D1 and C1b tipped that wall by +0.6–0.8e-3.
- **D4: none needed if T0 says BUILD.** A CLOSE-LOW would mean the exact form is kept off the model; re-opening it for exactness alone would be the principal's call.


---

## Amendment 1 — verifier read (a) STOPPED on four lines (2026-09-27); all resolved here BEFORE any build

1. **§3 item 5, C-LIVE: order-independent.** Dynare re-serialises the joint text (`build_joint.m:23`) and reorders terms. On the `[name='AU_YH_INC_AGG']` equation line of consumption_joint.mod, each of these tokens must occur **exactly once**: `log(`, `exp(AU_WT_H_REAL_GAP)`, `exp(AU_TR_H_REAL_GAP-AU_TR_H_FISC)` and `exp(AU_PROP_H_REAL_GAP)`. The negative arm stays: `(AU_PROP_H_REAL_GAP*au_w_sav_p+` must occur 0 times; it is 1 today, so the arm can be seen to fail.
2. **§1 E6 and P1: the arm-L bar is now calibrated on a measurement, not on inventory prose.**
   - The verifier's measurement is on `dd_twin/data/dbase_updated.mat` (pilot 2026-09-27 06:23).
   - History PROP gap min is −0.6498. History **J max is 1.255e-2** at obs 36 (WT −0.2007 is co-negative, so dispersion is below the (0,0,−0.65) known answer). 56 of 122 observations exceed 1e-3, and J at launch is 5.8e-7.
   - C-E1 arm L (> 1e-3) holds with a 12.5× margin. **P1 is amended** to "C-E1 prints a history max ≈ 1.26e-2 (the measured value) and launch |J| ≤ 1e-6". The "0.018–0.03" is [superseded, Amendment 1].
3. **§2, the W3E-R base, and ε's definition.**
   - Δρ is read against the HH_COR max(ρ1,ρ2) of the battery that scores NL6-C1b, L159A. The fallback is L158A's 0.99182 (margin 0.00106).
   - ε is **growth over growth**: max over the forward envelopes [W_start, Q205] of |δ(0.7265·J)| / |δ(dTGT)|, with δ = the first difference of the deviation. This is what the corrected T0 script computes.
   - T0 (R0-indicative, on blob ebd983ad09be = L158A + NL6-C1b) reads ε 1.49 %, giving |Δρ| ≤ 5.9e-4.
4. **§4 clause 3 carries R8 and §1.-299 verbatim**, marked **in force but inert, instrument retired at §1.-580** (the D6 parity battery; SPEC_LD1:112's reading; no register entry empties the block).
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b), carried forward:** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."

**Disclosures carried into the adjudication (not stops):**
- **P5/P6's "Δ HH_COR ≤ 0" is DOWNGRADED** to a measured disclosure. It is a one-equation sign on a GE outcome (§1.-645 P8's lesson); the magnitude bounds stay.
- **P0's "no-shock max ≤ 2e-4" already MISSED:** T0 reads 3.745e-4. The pre-fixed rule's BUILD governs. T0 ran on ebd983ad09be, not L155A.
- **Check C S1 will FAIL after the build:** E2 adds `tr_H_real_gap` to `yh_dis_rep`'s drivers. The fix is `make_coverage_inventory.py` (regenerate), never a pin edit.
- The K-J erratum (0.0177359) and the T0 C-W3 fix are recorded in the T0 report and the register.

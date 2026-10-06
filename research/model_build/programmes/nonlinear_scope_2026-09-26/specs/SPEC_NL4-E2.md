<!-- model-sha1: ebd983ad09be (record L159A, commit 066a18c1) | written 2026-09-27 | ladder-analyst | read-only: no edit, no MATLAB -->
# SPEC NL4-E2: the household saving, wealth, transfer, income-base and rent-share linearisations, split into sub-rows

**Record:** L159A, `dd_twin/model/consumption_joint.mod` ebd983ad09be. The R102 calibration hold is in force.
**Binding rulings:** R101–R113, and R109 W3E-R with ρ̄ 0.99288. The record's HH_COR reading is 0.99198, a margin of 0.0009.
**Marks:** [S] = read at the cited line. [I] = inferred. [A] = assumed absent; the builder must verify it.

## Recommendation up front
- **Split E2 into five sub-rows**, one object each. §1.-648 shows that one object which breaks the HY no-shock solve sinks every arm.
- **Order:** E2a (transfers) → E2d (income-base mining slice) → E2b (saving) → E2e (rent share).
  - E2b waits for the E1 HY diagnosis, because its exact form adds exponentials of the same household variables as E1 plus the consumption variable itself.
  - E2e gets its own specification pass if its Tier 0 says BUILD.
- **E2c (financial wealth) is not built.** I find it is not a linearisation in production's normalisation. Re-scoping it needs a ruling (§5-D2).
- **One Tier 0 probe covers all five objects**, with no model change.
- **Every built sub-row runs the new pre-mini HY solvability control C-HY (§3)** before its mini.

## §0 The objects

**Unit class:** all five objects are FRACTION (log-deviation or ratio). No `/100` or `*100` bridge exists or is added. The one percent-class variable nearby, `AU_I_GAP/100` in FWSTOCK, is untouched [S].

**Coverage (R105):** no sub-row moves the COVERAGE count [S coverage_map_pin:64,90,299,437,450,452,455].
- tr_H_fisc, tr_H_real_gap, s_H_gap and fwstock_gap are PARTIAL and stay PARTIAL.
- HH_YPOT has no row of its own; it sits under c_hat (PARTIAL) and ln_QN_cyc (SUBST).
- dln_c is PORT. It becomes PORT-EXACT under E2e option A; that relabel is the principal's act.

| sub | object and current form | exact form, first-order identical at production's shares | base / SS | readers (joint) |
|---|---|---|---|---|
| E2a | `AU_TR_H_FISC` fiscal.mod:695-698 and the identical τ_G leg of `AU_TR_H_REAL_GAP` fiscal.mod:857-858: `(1-ρ_tr)·α·(TAU_G_GAP(-1)-TAU_G_RES(-1))/τ_ss` (α 0.4, ρ 0.5, τ_ss 0.065) [S joint:2864,2921] | the same leg with `log(1 + (TAU_G_GAP(-1)-TAU_G_RES(-1))/τ_ss)`, i.e. α·log(τ_G/τ_ss). The resource netting stays inside the log, so the closed non-recycling ruling is untouched. Both equations change together, otherwise `TR − TR_FISC` in YH_INC_AGG stops cancelling | rule states, SS 0; recursions from 0 (fiscal.m:369, :608) | TR_FISC: HH_TARGET at β_ct = 0, YH_INC_AGG (cancels), YH_DIS_REP (sink). TR_H_REAL_GAP: host `au_c_trwb` Δ-leg, S_H_GAP, YH_INC_AGG [S joint:2168,2930,2933] |
| E2b | `AU_S_H_GAP` fiscal.mod:889-893: `Σ w_i x_i − 0.826·(log C − OCOR_L)` (w .896/.154/.132) | `Σ w_i(e^{x_i}−1) − 0.826·(e^{log C − OCOR_L} − 1)`: production's "GSN = DIN − CON, deviation/share form" (au_pac.mod:3395-3399) in levels over trend income | x: WT and PROP launch-zero, TR a recursion; c is the ECM gap to the dyn_ols O-target | FWSTOCK (s_fw 0.0625) → WEALTH (κ_fw 0.5, 1−ρ 0.1) → HH_TARGET (au_c_w 0.1193) [S joint:2939,2942,2168] |
| E2c | `AU_FWSTOCK_GAP` fiscal.mod:920-925 | none: see below | carry 0.95 | WEALTH |
| E2d | `AU_HH_YPOT` consumption.mod:862: `e^{YSTAR}·(1 − φw·q) − w_nm_g·G`, φw = 0.0826, q = QNM_CYC − 0.51·(ELS − QMT − launch) | `e^{YSTAR}·(1 − φw·(e^q − 1)) − w_nm_g·G`. The base-share netting stays in the estimated intercept, as today | q: the ELS leg is launch-zero [S :861]; QNM_CYC at launch is [A], and T0 measures it | `AU_HH_OCOR_L = const + 1·log(HH_YPOT(-1))` at unit weight into HH_TARGET [S joint:2159,2168] |
| E2e | `AU_DLN_C` consumption.mod:849: `dlog C + χ·s_crent·ΔYDW` (s 0.217552, χ 1) | `dlog C + Δlog(1 + s_crent·(e^{χ·YDW} − 1))` | YDW SS 0 | six residual-free identities, among them XDD, B_H, YHAT_DOM → YHAT_NM (h-vector slot 1), Q_DIV_L [S joint:2756,2837,3068,3119] |

**Why each exact form is chosen [I, algebra]:**
- **E2b.** Production's form is exactly the first-order expansion of the levels difference. The inventory's `(YH−C)/YH` ratio is not: its first order scales the income legs by 0.826. It is therefore a respecification (§5-D1).
- **E2c.** The gap-form accumulation `P_t = (1−θ)P_{t−1} + s_fw·S + revaluation proxies` is already exact for the proportional stock gap P = W/W* − 1, with trend dilution folded into θ_fw, the stationarity device. The only remaining difference is log(1+P) against P. Its only reader is WEALTH_GAP, a composite index whose weights are not balance-sheet shares; SCOPE §1 already rules that index "not a linearisation".
  - The inventory's ratio-to-actual-income form, with actual dilution and ABS 5232 data, needs SS wealth and return objects the model does not have. That is C1c's class (C1c was killed at L160A) → a ruling (§5-D2). **E2c's spec stops here.**
- **E2d.** Option A expands around q = 0, production's expansion point.

**What the HY baseline sees (brief item a)** [S lr_probe.m:326-334; build_joint_mce.m:104-110]:
- The HY model is `consumption_joint_hyb`: backward PAC hosts, a forward financial block, one T = 200 Newton system via `pf_solve_ramp`.
- Every sub-row edits `consumption_joint.mod`, which the HY builder copies, so HY sees every new nonlinearity.

| sub | new nonlinearity | its arguments | household-side? | risk vs E1's failure [I] |
|---|---|---|---|---|
| E2a | `log(1+u)` | fiscal-rule states TAU_G_GAP, TAU_G_RES | reader yes (transfers); arguments fiscal | low–medium: singular at u = −1 (a tau gap of −0.065); sits in the 15.4× τ_ss amplifier loop [S twin_structure_pin:175] |
| E2b | four `exp` | WT, TR, PROP, and log C − OCOR_L (**the PAC host variable itself**) | yes, E1's exact class plus the host | **highest** |
| E2d | one `exp` | mining capacity, ELS, QM_TREND (supply) | reader yes (the consumption O-target at unit weight) | medium |
| E2e | `exp` and `log` | dwelling-supply gap | no (feeds the demand aggregates) | medium; broadest reach |

**Estimates (R101(c)).**
- E2a, E2b and E2e(A) touch nothing estimated: α, ρ, τ_ss, w_sav and c_share are ported [S fiscal.m:45,:479]. C-PV proves it.
- **E2d moves three estimates in the same row, by construction of the pilot:**
  - `au_consumption_tar_const` (dyn_ols, consumption.m:347, intercept-only, elasticity imposed at 1). Range 1995Q1..launch [S :300]; the regressor HH_YPOT(-1) must be finite through the launch quarter (C-D).
  - `au_hh_ocor_drift` and `au_hh_ocor_ar_L1` (sur, :352).
  - The consumption PAC h-vector, recomputed from the companion [I].

**Launch preservation (brief lesson 4):** every sub-row's launch effect reaches the consumption target.
- The `rebase` baseline holds HH_COR at its launch-window mean distance from AU_HH_TARGET through the add-factor on `res_AU_HH_OCOR` (mode 'T') [S twin_baseline.m:336-349]. That add-factor is recomputed each run and is not one of R102's held scalars [I reading of §1.-623].
- So a target level shift is re-inverted: the adjuster class, the NL1-A1 precedent.
- **No launch constant for E2a/E2b.** A constant in a flow that FW accumulates would move the terminal state.
- **None for E2d either.** A constant κ = e^{q_L}−1−q_L would leave a permanent offset φw·κ once q → 0 (§5-D3).

**Not changed:** YH_INC_AGG (E1 is reverted and stays linear); WEALTH_GAP; the four tilts and β_ct = 0; w_sav; c_share; θ_fw; s_fw; α_fw; the τ_G rule and the TAU_G_RES netting; the belief core; the PV literals; `au_pac.mod`; YUP/NADD/MUP (R102); every closed item.

**Brief lesson 3:** no sub-row changes a sector's supply, so A2's closure finding cannot be reached [I].

## §1 Edit list (every anchor matched as WHOLE LINES and asserted exactly once)
⚠ The τ_G leg text occurs twice in fiscal.mod, with 15/17 and 19/21 leading spaces. A substring match on the shorter one hits both, so the apply script must anchor on full lines, including the named preceding line.
⚠ fiscal.m already uses a struct called `E2`. Name new control variables with the prefixes `n42a_`, `n42b_` and `n42d_` so nothing shadows it.

- **E2-T0** (no model change): `research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e2_t0.m` → `.txt`, extending `nl4_e1_t0.m`'s harness on L159A.
  - Arms: R0 no-shock (T = 200 and 400), the 15 LR arms, and eps_tot_perm.
  - Plus the **HY no-shock path** on L159A, built as lr_probe.m:319-334 does.
  - **T0-ARG:** on the R0 and HY no-shock paths and every R0 arm, print
    - min(1+u) for E2a;
    - max|x_i| and the range of c for E2b;
    - q_L and max|q| for E2d;
    - max|χ·YDW| for E2e.
  - **Per object, the wedge exact − retired on history and on each path**, loaded onto its reader:
    - E2a: the wedge run through the ρ_tr recursion. Reader: AU_TR_H_REAL_GAP.
    - E2b: the wedge run through the exact linear FW → WEALTH recursions times au_c_w. Reader: AU_HH_TARGET.
    - E2d: δ = log HH_YPOT_lin − log HH_YPOT_ex, lagged. Reader: HH_TARGET. Also print Δconst = mean over rangeOLS of δ and the window-mean shift the rebase absorbs.
    - E2e: the Δ-wedge. Reader: AU_DLN_C.
  - **C-W3 ε for E2a, E2b and E2d**, growth over growth (SPEC_NL4-E1 Amendment 1 item 3).
  - **Known answers:**
    - K-A: f(±0.307692) = +0.268264 / −0.367725 ±1e-6.
    - K-B1: S_ex − S_lin at x = (0,0,−0.65), c = 0 is +0.0227100 ±1e-6.
    - K-B2: a common move of 0.1 gives 0.356·(e^0.1−1) = 0.0374408. (It is NOT homogeneous-zero: Σw − c_share = 0.356.)
    - K-B3: c = 0.1 alone gives −0.0042712.
    - K-D: at q = 0.42 the factor wedge is −0.0084221.
    - K-E: log(1+s(e^0.05−1)) − 0.05s = +2.148e-4.
  - **Rule per object, fixed now (SCOPE §2.1, E1's form):** CLOSE-LOW iff
    - the no-shock max|loaded wedge| < 1e-4 (E2e: < 1e-5 per quarter), **and**
    - on every arm, max|Δ loaded wedge| < 0.01 · max|Δ reader|.
    - Otherwise BUILD.
    - E2d's Δconst is printed and does not enter the rule: the rebase absorbs a level.
  - **Bars for arm L are set from T0's measured history maxima (half of each)** in an amendment before any build. Never lower one after a result.
- **E2a (4 anchors + 1 insert):**
  - **A1 fiscal.mod.** Anchor: `  AU_TR_H_FISC = au_rho_tr*AU_TR_H_FISC(-1)` / `               + (1 - au_rho_tr)*au_alpha_tr_tauG` / `                 *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss;`. Its third line becomes:
    `                 *log(1 + (AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss);   // ROW NL4-E2a: exact alpha*log(tau_G/tau_G_ss); netting inside the log`
  - **A2 fiscal.mod.** Anchor: `                   + au_alpha_tr_payg*AU_TAU_PAYG_GAP(-1)` / `                   + (1 - au_rho_tr)*au_alpha_tr_tauG` / `                     *(AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss`. Its third line becomes:
    `                     *log(1 + (AU_TAU_G_GAP(-1) - AU_TAU_G_RES(-1))/au_tau_G_ss)   // ROW NL4-E2a: the SAME leg as AU_TR_H_FISC`
  - **A3 fiscal.m:371.** `              *(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');` → `              *log(1 + (tG(t-1) - tGr(t-1))/pval('au_tau_G_ss'));   % ROW NL4-E2a: law = history`
  - **A4 fiscal.m:610.** `            + (1-pval('au_rho_tr'))*pval('au_alpha_tr_tauG')*(tG(t-1) - tGr(t-1))/pval('au_tau_G_ss');` → the same line with `*log(1 + (tG(t-1) - tGr(t-1))/pval('au_tau_G_ss'));   % ROW NL4-E2a`
  - **A5 fiscal.m, C-E2a.** Inserted on NEW lines before the anchor `% ⭐ CONTROLS C1/C2 — each must FAIL if the chain is inert (trap 21).`:
    - `n42a_u` = lagged (tG − tGr)/τ_ss over the whole series.
    - Assert 1+u > 0.5 wherever finite (distance from the singularity).
    - Assert the wedge (1−ρ)α(log(1+u) − u) ≤ 1e-15 everywhere (concavity).
    - Arm L: max|wedge| > the T0 bar.
    - **C-NET:** replay both retired linear recursions alongside the new ones (controls only, never saved) and assert |(trh−trH) − (trh_lin−trH_lin)| ≤ 1e-12 for t ≥ q0+60. The start remnant decays at 0.5^t, so a one-sided edit fires this at the size of the wedge.
    - Also print the line into fiscal_block_report.txt. It is not a parameter line, so Check V is unaffected.
- **E2b (2 anchors + 1 insert):**
  - **B1 fiscal.mod** (the 4 lines from `  AU_S_H_GAP = au_w_sav_l*AU_WT_H_REAL_GAP` through `             - au_c_share_sav*(log(AU_HH_COR) - AU_HH_OCOR_L);`) become:
    ```
      AU_S_H_GAP = au_w_sav_l*(exp(AU_WT_H_REAL_GAP) - 1)
                 + au_w_sav_t*(exp(AU_TR_H_REAL_GAP) - 1)
                 + au_w_sav_p*(exp(AU_PROP_H_REAL_GAP) - 1)
                 - au_c_share_sav*(exp(log(AU_HH_COR) - AU_HH_OCOR_L) - 1);   // ROW NL4-E2b: GSN = DIN - CON in levels over trend income
    ```
  - **B2 fiscal.m:615-616** (both lines) become:
    `    shg(t)  = pval('au_w_sav_l')*(exp(wth(t)) - 1) + pval('au_w_sav_t')*(exp(trh(t)) - 1) + pval('au_w_sav_p')*(exp(prh(t)) - 1) ...`
    `            - pval('au_c_share_sav')*(exp(log(E2.AU_HH_COR(t)) - E2.AU_HH_OCOR_L(t)) - 1);   % ROW NL4-E2b: law = history (STEP G3 note stands)`
  - **B3, C-E2b** (new lines, same insertion point as A5):
    - NaN outside [q0, f7t1] and finite inside.
    - Arm L: max|shg − shg_lin| over the window > the T0 bar. shg_lin is the retired law, recomputed here and never saved.
    - K-B2 on e^… at a = 0.1 to 1e-12.
    - FW and WEALTH histories follow automatically (fiscal.m:622, :626).
- **E2d (2 anchors + 1 insert):**
  - **D1 consumption.mod:862.** The whole line becomes:
    `  AU_HH_YPOT = exp(AU_YSTAR_L)*(1 - phi_fo_w_qn_m*(exp(AU_QNM_CYC - au_ypot_qk*(AU_ELS_L - AU_QM_TREND - au_elsqmt_launch)) - 1)) - w_nm_g*AU_G;   // ROW NL4-E2d`
    - It adds no parameter. `phi_fo_w_qn_m` is already one derived coefficient, so the dyn_ols no-product rule is met.
    - The P63 comment at :856-858 ("a factor (1 - phi_fo*w_qn_m*AU_QNM_CYC)") is reworded to the exact form. Run Check T after the edit.
  - **D2 consumption.m:144** (whole line) becomes:
    `dbase.AU_HH_YPOT = dseries(exp(dbase.AU_YSTAR_L.data).*(1 - port.phi_fo_w_qn_m*(exp(qrel) - 1)) - port.w_nm_g*dbase.AU_G.data, dbase.dates(1), 'AU_HH_YPOT');   % ROW NL4-E2d: law = history`
  - **D3, C-D** (new lines after :146):
    - HH_YPOT finite over rangeOLS.
    - Arm L: max over history of |HH_YPOT − HH_YPOT_lin|/HH_YPOT > the T0 bar.
    - Exact ≤ linear to 1e-12 everywhere (e^q−1 ≥ q).
    - After dyn_ols (:347), assert au_consumption_tar_const_new − _old equals the T0 Δconst to 1e-8. This proves the estimate re-ran on the exact history.
- **E2e: reader inventory only.** The anchors are fixed in its own spec pass if T0 says BUILD. Readers and re-derivers [S]:
  - consumption.mod:849 and consumption.m:168-170 (the l2_rent increment, NaN-guarded);
  - build_dbase.m:1099 (b_rent → AU_XDD :1100 and QDEM :1120) and :1171 (RENTV → YHAT_DOM);
  - supply.m:630 and :958 (read dbase.AU_DLN_C, unchanged);
  - check_identity_histories.py:228 (the negative control still perturbs validly);
  - pf_gates_twin.m:502;
  - consumption.m:184 C6 and :1154 B-C4 (the share asserts, unchanged).
  - YHAT_NM's history moves, so the belief-core dbase must be checked for R101(c) [A].
- **Checked unchanged** [S grep]:
  - build_joint.m, build_joint_pf.m, build_joint_mce.m: none of them anchors on these names (the mce `AU_PV_YH` rewrite :277 is untouched).
  - simulation/identities/model.inc: none.
  - The cherrypick lists (fiscal.m:1347/1353, consumption.m:1180): no new name.
  - twin_claims_pin:239 (the FWSTOCK comment): not edited.
  - frozen/minted/unit-bridge pins: no entry.
  - The stale `consumption_joint_t19*.mod` files and tot_parking.m (parity, D6 retired): disclosed, not edited.
- **Evidence:** before each pilot, snapshot every `simulation/estimation/*/parameter-values.inc` and block report into `evidence_E2x/pre/`, and run `nl_baseline_snap` on L159A.

## §2 Predictions (per sub-row; mod_sha1 changes each time)
| # | prediction | what else would produce it |
|---|---|---|
| P0 | T0: every known answer passes. Verdicts are not predicted: the rule decides. [I] guess: E2a BUILD at the 1 % ratio on eps_g/eps_s; E2e borderline | a wrong share or wrong sign fails K; T0-ARG showing min(1+u) < 0.5 on HY means STOP E2a before the build |
| P1 | Pilot ALL PASS by its log; the C-E2x arm-L lines print the T0 history maxima | an arm-L value ≈ 0 means the history stayed linear |
| P2 | C-PV. E2a/E2b: every parameter-values.inc byte-identical. E2d: only consumption's changes, and only au_consumption_tar_const (Δ = T0's Δconst ≥ 0, a fixed sign: an intercept-only OLS against a regressor that is ≤ the old one everywhere), au_hh_ocor_drift/ar_L1 and the h_pac consumption entries | a hidden estimator reading the object → STOP |
| P3 | Check H rows owned: E2a TR_H_FISC and YH_DIS_REP (law = history); E2b S_H_GAP (the HEAD first observation changes from pin 4.322e-02, informational; the tail must hold) and WEALTH_GAP; E2d HH_YPOT. Every other row PASS | a tail breach means the .mod and .m edits disagree |
| P4 | Mini (15 arms + eps_tot_perm): 0 new unpinned FAIL/MOVING; every arm solves; LR1/LR2 exact (u, x, c → 0 and q → 0 at terminal under the supply arms [S consumption.mod:859-861]) | a byte-identical mini is also "equation not compiled", separated by C-LIVE and arm L |
| P4a | Near-edge row LR2/eps_ustar_A/HY/AU_KB_NM: record +1.0810 against edge +1.0887 (margin 0.0077, §1.-649); |Δ| ≤ 2e-3 [I] | A2's kill class. A crossing is clause 2 |
| P5 | C-HY on the built model: `HY NO-SHOCK REFERENCE at T=200: ok 1 … : true` | E1's failure class; see §3 |
| P6 | No-shock against L159A, calibration held. E2a/E2b: |ΔHH_COR| ≤ 0.02 %, GDP ≤ 0.01 %, u-gap ≤ 0.005 pp, policy ≤ 1 bp, |ΔY_GAP(T)| ≤ 1e-4. E2d: the level is absorbed by the rebase (§0); dynamic part |ΔHH_COR| ≤ 0.05 % [I]. **Signs are disclosures, not predictions** (one-equation signs missed twice last session). Only E2a's leg-level wedge ≤ 0 is fixed by algebra | a permanent no-shock τ-gap or q offset gives a permanent wedge; T0's Q200/Q400 values measure it first |
| P7 | C-Q1: Q1 |ΔHH_COR|, |ΔYER| ≤ 1e-3 %. E2d: ≤ 5e-3 %, because the rebase holds a 12-quarter window mean, not the launch quarter [I] | a non-flat window shift |

**W3E-R pre-registration (bar ρ̄ 0.99288; G-B windows; ε is growth over growth):**
- **Bound [I, E1 algebra]:** |Δρ| ≤ ρ·(((1+ε)/(1−ε))^{1/50} − 1) ≈ 0.0397ε. **ε ≤ 2.2 % keeps HH_COR inside its 0.0009 margin on the direct channel.** Second-round GE effects are not bounded by this.

| host (L159A) | E2a | E2b | E2d | E2e |
|---|---|---|---|---|
| HH_COR 0.99198 | direct via S→FW→WEALTH (loading ≤ 0.154 · 1.25 · 0.5 · 0.1193); verdict held iff C-W3 ε ≤ 2.2 %, else the gate decides | the same chain | direct, unit weight via OCOR_L (the intercept is a level and cancels in δ); ε measured | GE only (HH_TARGET does not read DLN_C [S joint:2168]) |
| IB_NM 0.98201 · IH 0.98598 · N_MKT 0.98389 · PQ_NM 0.98622 | GE only; |Δρ| ≤ 5e-4 [I] | same | same | **direct wherever a target reads YHAT_NM [A]**; no prediction |
| IB_M | DUST, unchanged (its target reads only PCOM_L and ELS_L [S §1.-649]) | same | same | same |

- None of E2a, E2b or E2d can create a new late root [I, E1 §2 argument]. Each only re-weights existing modes (0.5, 0.95, 0.9, and the supply modes of q).
- **D-lines at risk:**
  - D0: the R96/R99 LR3 family on HH_COR/YER/KB_NM/NFA.
  - D3: the known equal-lobe cells (HY eps_s/dwelling +1.3841@Q9 vs −1.3840@Q4; R0 eps_g/dwelling +0.3015 vs −0.3014; MCE eps_c/business investment). **An argmax swap on a class-signed D3 cell is a loss of sign (the C1c precedent); no lobe grace exists.**
  - D2 warnings (not clauses): HY eps_s/consumption +0.3103 and R0 +0.3181 against the 0.3 edge.
- **P4b, the fragile pairs.** `dd_twin/parity/biphasic_legs.csv` belongs to the parity battery, retired at §1.-580 (D6). No T1 label is scored, so no pair is pre-registered. Under the refined 3(b), an `INVERTED` label kills only if `t1b_sign_ok` changes 1 → 0.

## §3 Controls (each can be seen to fail)
1. **K-A, K-B1..3, K-D, K-E (T0).** A wrong share or sign fails them.
2. **C-E2a / C-E2b / C-D inside the pilot** (whole series: NaN mask, sign, arm L, and C-NET for E2a). Arm L fires on an unpatched .m edit.
3. **C-HY, the pre-mini HY solvability control.**
   - Command: `LR_REGIMES=MCE,HY LR_ARMS=eps_c` + lr_probe [S lr_probe.m:119,123; token downgraded, never scored; run under caffeinate].
   - Pass: the line `HY NO-SHOCK REFERENCE at T=200: ok 1 relres <1e-10 : true` (lr_probe.m:334), and the MCE reference solves.
   - **Positive control:** the same command on L159A before the apply must print true. If it does not, the instrument is broken: STOP.
   - **Negative control:** E1's built model (`evidence_E1_reverted/nl4_e1.patch` in a scratch clone, or the parallel diagnosis's fixture) must print false.
   - C-HY runs after the pilot and before the mini.
4. **Check H PASS**, with `--negative` still firing.
5. **C-PV:** diff against `evidence_E2x/pre`, with the allowed set as in P2. A perturbed file must be reported.
6. **C-LIVE (order-independent, on the named equation line of consumption_joint.mod):**
   - E2a: `log(` once on both the TR_H_FISC and TR_H_REAL_GAP lines, and `au_alpha_tr_tauG*(AU_TAU_G_GAP(-1)-AU_TAU_G_RES(-1))/au_tau_G_ss` 0 times. It is 1 on each line today.
   - E2b: `exp(AU_WT_H_REAL_GAP)`, `exp(AU_TR_H_REAL_GAP)`, `exp(AU_PROP_H_REAL_GAP)` and `exp(log(AU_HH_COR)-AU_HH_OCOR_L)` once each; `AU_WT_H_REAL_GAP*au_w_sav_l+` 0 times (1 today).
   - E2d: `exp(` twice and `(1-phi_fo_w_qn_m*(AU_QNM_CYC-` 0 times (1 today).
7. **C-Q1** per P7.
8. **C-W3:** ε per window on the built model's PF permanent-pcom paths, printed beside the gate's ρ. Disclosure only: the gate is the wall.
9. **Gates-only W3E-R per sub-row** before the next sub-row stacks on it (the A2/C1c precedent). A crashed report is not a measurement: re-run it.

## §4 Kill clauses (per sub-row)
1. PILOT ABORTED (by its log), a PF own-rate REFUSAL on any host, or Check H FAIL on a row this sub-row owns → STOP (fix the construction).
2. Mini: a new unpinned LR FAIL/MOVING (P4a included), or any arm NOT SOLVED/ABSENT → REVERT. Check Z growing unadjudicated also falls here.
3. NL4 phase battery: a new D0 outside R96/R99; a lost D3 sign; any D5 wall (including W3E-R: any host FAIL under ρ̄ 0.99288, or VOID); a D2′ implausible cell; or LR1/LR2 not exact → REVERT.
   - **R8 (§1.-288):** "a sign flip on a leg listed in the **R8 block** of `dd_twin/aux/equivalence_pin.txt` — a leg whose certified channel the twin does not carry, with "SIGN NOT LICENSED" in its own note and a twin response under 5 % of certified in every state measured — is scored **SIGN-NOT-LICENSED** and is **NOT a clause-3 kill** until the block that carries the channel lands; the leg stays an **OPEN DEFECT in Check Z** with a true note carrying the flip's numbers (the exemption is from clause 3 of a prereg, not from the ratchet), and adding a leg to that block takes a **register entry**, never a pin edit."
   - **§1.-299 clause 3(b):** "from the next prereg, clause 3(b) reads `T1:INVERTED` as a kill only when `t1b_sign_ok` CHANGES 1 → 0 on the stage (a NEW inversion); an `INVERTED` label whose `t1b_sign_ok` was already 0 before the stage, on a FRAGILE path (lobe ratio ≥ 0.95), is the row 0.7 knife-edge class, pinned OPEN with both lobes' numbers."
   - **The R8 block is IN FORCE BUT INERT for this stage.** It does not empty: no register entry empties it. Its instrument (the D6 parity battery) was retired at §1.-580, per SPEC_LD1:112 and SPEC_NL4-E1 Amendment 1 item 4.
4. Any §3 control fails → STOP. **This includes C-HY false**: the sub-row is reverted without a mini, and the HY arms are recorded ABSENT with no measurement.
5. Check H breaks an identity this sub-row does not own → fix the construction, never the pin.

**Not clauses:**
- A T0 CLOSE-LOW is a protocol outcome.
- Comparator bands are warnings.

**Hand acts after the battery:** Checks U, W, TT and SEC; the E2e relabel if that sub-row lands.

## §5 Decisions for the principal (each with a recommendation)
- **D1, the E2b exact object.** (A) levels over trend income, which matches production to first order (PORT-EXACT class). (B) the saving ratio to actual income, which scales the income legs by 0.826 and is a respecification. **Recommend A; B needs its own ruling.**
- **D2, E2c: re-scope FWSTOCK as not a linearisation** (the WEALTH_GAP precedent in SCOPE §1). Its only exactness content is its input S, which is E2b. **This needs a ruling.** Until then E2c is not built. Recommend re-scoping.
- **D3, E2d.** (A) the cyclical factor, first-order identical, with no launch constant; the launch is held by the rebase add-factor, my [I] reading of R101(e) via the NL1-A1 re-inversion precedent. (B) full netting of the base foreign share, which changes the first-order loadings and is a respecification. **Recommend A.**
  - If the principal reads R101(e) as requiring a launch constant, κ = e^{q_L}−1−q_L. It leaves a permanent φw·κ offset once q → 0, so it needs a ruling.
- **D4, E2e.** (A) production's s_crent. (B) A3's `AU_C_RENT_K` level, a time-varying share, PARTIAL, which moves COVERAGE down by 1. **Recommend A if T0 says BUILD, through its own spec pass** (six lockstep readers, and YHAT_NM's h-vector slot).
- **D5, sequencing.** E2a → E2d → E2b (after the E1 HY diagnosis reports) → E2e. One mini per sub-row, one NL4 battery for the landed set (R97; attribution by bisection), gates-only W3E-R per sub-row.
  - If the E1 diagnosis finds a generic mechanism (any exp/log on a variable AU_HH_TARGET reads), every sub-row waits on its fix. Otherwise C-HY separates them, at about 5 minutes per sub-row.

**Files cited:**
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/fiscal.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/fiscal.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/consumption.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/consumption.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/data/build_dbase.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_probe.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/parity/twin_baseline.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/identity_history_pin.txt
- /Users/davidstephan/Documents/AUSPAC/dd_twin/aux/coverage_map_pin.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e1_t0.m

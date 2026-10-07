<!-- model-sha1: 748c3d2e2144d5878706cc67ae6617079fa1b14d | repo-head: e715a1c | flags:  | written: 2026-09-28 -->
<!-- record: L164A (NO KILL), model 748c3d2e2144 | rulings R138–R142 (the principal, 2026-09-28) | STANDING_CLAUSES @ e06c8ded3527 -->
# WORKFLOW: the five deployment decisions (phases DP0–DP7)

**What this is.** The implementable workflow for the five items the deployment-hardening programme routed to the principal
(register §1.-678, Amendment 2 of `research/model_build/programmes/dd_form_production_workflow_2026-09-25/PRODUCTION_READY_DECLARATION_v3.md`). The principal
ruled on 2026-09-28: *"1) yes, 2) yes, 3) yes, 4) implement your recommendation, 5) implement your recommendation."* Those are rulings
**R138–R142** (register §1.-679). A new session executes this file in order; the conventions are those of
`research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/WORKFLOW_DEPLOYMENT_HARDENING.md` §0 (a prereg per row, an apply script with anchors
asserted once, the DH row chain per row, landing PROVISIONAL, ONE fast battery at the end, the human commits — or the agent under the
2026-09-27/28 instruction, disclosed per commit).

**Invocation for the new session:** *"read and implement research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/WORKFLOW_DEPLOYMENT_DECISIONS.md,
starting at the first ledger row not LANDED/RULED."*

| ruling | item | phase | kind | model change | C-PV allowance (the .inc lines that MAY move; anything else STOPS) |
|---|---|---|---|---|---|
| **R138** | θ_h's deciding specification is S3 (ex-2020/21): θ_h = 0.323 | **DP1** | one literal | yes | none (θ_h is assigned at the joint level) |
| **R139** | re-weight the foreign-owned mining deduction in household income | **DP2** | calibration on a measured elasticity | yes | `phi_fo_w_qn_m`, `au_consumption_tar_const` (dyn_ols free) |
| **R140** | remove the oil-into-food CPI leg (`au_food_omega` = 0) | **DP3** | calibration to the data | yes | `au_food_omega`, plus any constant the price block re-fits (named by the inventory) |
| **R142** | the market employment host's short-run leg reads MARKET GVA growth, re-estimated (R89) | **DP5** | structural + estimation | yes | `au_n_dy`, `au_n_pac_L1` (the L1 recipe); nothing else |
| **R141** | the employment target carries its launch distance with a measured decay (amends R74 for employment only) | **DP4** | baseline convention (no equation) | no | none (twin_baseline.m only) |
| — | the scoring battery, hand acts, Amendment 3 | **DP7** | — | — | — |

**Order and why:** DP1 → DP2 → DP3 → DP5 → DP4 → DP7. DP1 first because DP5's Tier 0 must run on the final labour target. DP2 and
DP3 are independent blocks (consumption, prices). DP5 is the riskiest row and runs after the cheap ones so a revert costs nothing
landed. DP4 is a baseline-instrument change and reads the FINAL model's launch distance, so it is last before the battery.

---

## §0 Ground rules carried (cite, never re-argue)
- R97: per row — Tier 0 (R0, 22 s) → prereg → apply → `zsh research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/tools/dh_row_chain.sh <TAG>
  "<apply command>"` (pilot P1, Check H/T P2, C-PV P3, C-Q1 P5, recalibration + Check RC P4, mini P6, pf_phase2 + gates-only P7, C-PV on
  every joint) with `CPV_ALLOW="--allow <names>"` exactly as the table above; landing PROVISIONAL; ONE `run_step_fast.sh L165A` at DP7.
- Lessons paid in the previous programme (memory `project-deployment-hardening-2026-09-28`): (i) a `.mod` placeholder must match the
  value the `.m` derives to 1e-3 or the pilot aborts (`prices.m:1997`, and the consumption analogue) — every apply script edits BOTH;
  (ii) after ANY pilot abort re-run the pilot before the next snapshot (a half-built dbase breaks `twin_baseline`); (iii)
  `git checkout -- dd_twin` wipes uncommitted side work — commit before reverting; (iv) the rule's CODE must be the committed TEXT;
  (v) a deciding specification must be named in a committed file BEFORE the estimate exists.
- Every prediction is written from a Tier-0 override on the full R0 model, never from one equation. Predictions are not STOPs (R129).
- Comparator bands are warnings; the kill clauses are D0–D5 (`auspac/aux/STANDING_CLAUSES.md`), C-PV, C-Q1, W3E-R, the mini.
- Pre-register every arm: each of these rows reaches all 16 LR arms and all 10 class-table arms.

---

## DP0 — setup (no MATLAB)
1. Ledger block "Phase DP" (WORKFLOW_STATUS.md) is appended by this file's author; SYNTHESIS addendum A50 lists the ids. Register §1.-679
   records R138–R142. Verify `python3 auspac/aux/check_workflow_status.py` reads PASS and the sweep 26/26 before the first row.
2. Confirm the record: `git hash-object auspac/model/consumption_joint.mod` = 748c3d2e2144; `auspac/L164A.done` present;
   `python3 dynare/aux/model_facts.py --check` FRESH.
3. Copy the two helper tools the rows reuse from the previous programme's `tools/`: `dh_row_chain.sh`, `dh_cpv.py` (call them in place;
   do not fork them). `mini_score.py` lives in `research/model_build/programmes/nonlinear_scope_2026-09-26/`.

---

## DP1 — R138: θ_h = 0.323 (S3 decides)
**Object.** `auspac/model/apply_live_n_target.m` assigns `au_theta_h = 1 - 0.30/(1 - 0.67);` (0.0909, calibrated) into the joint [superseded]
`.mod`. R138 makes the ex-2020/21 estimate decisive: `research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/evidence/dh3/theta_h_fit.txt`
S3 = 0.3230 (s.e. 0.1578, t 2.05). **Value: 0.3230**, tagged ESTIMATED (ROW DP1, R138: S3 ex-2020/21, t 2.05).
1. **Tier 0** (`tools/dp1_tier0.m`: the `dh3_tier0.m` pattern, overriding `au_theta_h` directly at {0.0909, 0.323}): eps_i and eps_g GDP,
   u, N_MKT, rate, CPI y/y peaks; the u-gap decomposition. Write the predictions from it. Expected from the DH3 Tier 0 at 0.30 (on the
   pre-DH4/DH5 tree, so re-measure): eps_i u +0.19, eps_g rate +0.26, both inside their bands.
2. **PREREG_DP1.md**: object; the value and its provenance line; STOPs P1–P7; predictions; hours-gap disclosure (AU_H_GAP is read by
   nothing, so the intensive margin is not carried as labour input — unchanged from DH3 §0 (ii)); HH_COR ρ1 ±4e-4 of 0.98592.
3. **apply_DP1.py**: one anchor in `apply_live_n_target.m` (the `au_theta_h = 1 - 0.30/(1 - 0.67);` line → `au_theta_h = 0.3230;` with
   the comment rewritten: ESTIMATED S3, R138, register §1.-680); sentinel `ROW DP1`. Nothing in `build_joint_mce.m` changes (it reads the
   name). Check: `grep -c "au_theta_h = 0.3230" auspac/model/consumption_joint*.mod` = 1 per joint after the pilot.
4. Row chain with no allowance. Land provisional; register §1.-680; ledger DP1 IN-PROGRESS (landed provisional).

## DP2 — R139: the foreign-owned mining deduction re-weighted to potential's own mining elasticity
**Object.** `AU_HH_YPOT = exp(AU_YSTAR_L)·(1 − phi_fo_w_qn_m·(e^q − 1)) − w_nm_g·AU_G`, `phi_fo_w_qn_m = phi_fo·w_qn_m = 0.7·0.118 =
0.0826` (P63, READ from production). Potential (`consumption_joint.mod:3011`) is a CES of AU_K and effective labour: mining enters only
through aggregate capital, so the deduction's weight must be the ELASTICITY OF POTENTIAL TO THE MINING-CAPACITY GAP q, times the foreign
share. Measured on L164A (`evidence/dh5/ypot_decomp.txt`, eps_tot_perm): q +4.957 → potential +0.434 (ε = 0.0875), slice −0.596.
1. **Tier 0** (`tools/dp2_tier0.m`): (a) ε on the eps_tot_perm arm AND on a pure mining-capacity arm (`res_AU_QM_GAP` or the mining
   investment residual — the inventory names the exogenous that moves AU_QNM_CYC alone), at Q20/Q100/Q200; (b) the factor's BASELINE
   drift (no-shock q at Q1/Q40/Q200) — the nonlinear form amplifies when baseline q ≠ 0; (c) the record's consumption and YPOT paths on
   eps_tot_perm at `phi_fo_w_qn_m` ∈ {0.0826, 0.7·ε}. **Rule (fixed here):** the build value is `phi_fo_w_qn_m := au_phi_fo · ε_mining`,
   ε_mining the mining-capacity arm's Δlog Y*/Δq at Q100, printed to 4 dp and substituted as a literal (READ, never typed).
2. **PREREG_DP2.md**: the rule above; predictions: eps_tot_perm consumption Q200 rises from +0.19 toward the anchor arithmetic
   (+0.19 + (0.596 − 0.7·0.434)·… — write it from Tier 0 (c)); GDP Q200 unchanged ± 0.05; LR1/LR2/LR4 unaffected (the factor is 1 on
   those arms: assert in the mini); HH_COR ρ1 ±4e-4; the recalibration YUP move printed (§1.-622 protocol).
3. **apply_DP2.py**: `blocks/consumption.m:95` (`port.phi_fo_w_qn_m = pprod('phi_fo') * pprod('w_qn_m')` → `pprod('phi_fo') * <ε literal>`
   with the ROW DP2 comment) and `blocks/consumption.mod:334` (the placeholder 0.0826 → the new value, 1e-3 rule). E0: both anchors once;
   the literal equals Tier 0's printed ε to 1e-6.
4. Row chain with `CPV_ALLOW="--allow phi_fo_w_qn_m au_consumption_tar_const"` (the target constant is dyn_ols-free and re-fits on the
   new YPOT history; disclose its move). Register §1.-681.

## DP3 — R140: `au_food_omega` = 0 (the oil-into-food CPI leg removed)
**Object.** `AU_P_FOOD_STAR_L = AU_P_QNM_L + au_food_omega·(AU_P_OIL_AUD_L − AU_PQ_NM_CYC)` (`prices.mod:1639`), `au_food_omega =
pprod('omega_food')` (`prices.m:1052`), the food history built from it (`prices.m:1105, :1155`). ABS: CPI food y/y on AUD fuel import prices
+0.0065, t 0.93 (`dd5/passthrough.txt`) — not identified; R140 sets it to 0. With ω = 0 the food target is the non-mining VA price and the
food ECM (`au_food_ecm`) pulls food prices to it.
1. **Inventory (MATLAB-free):** every reader of AU_P_FOOD_STAR_L / AU_P_FOOD_L / AU_PI_AU_FOOD in the joint and in `build_dbase.m`;
   Check H's owned rows for the food series (the history is rebuilt by `prices.m` with the new ω, so law = history must hold to 1e-12);
   any price-block constant that dyn_ols re-fits when the food star history changes (name it in the allowance or STOP).
2. **Tier 0** (`tools/dp3_tier0.m`, override `au_food_omega` = 0 on R0): eps_tot_perm CPI y/y (record +0.275; the DH5.1 switch gave
   +0.107 on the DH3+DH4 tree), eps_s CPI y/y (record −0.938 against −0.8..−0.386 — an appreciation lowers AUD oil, so this should
   SHRINK toward the band), eps_i CPI, eps_g CPI, eps_pQ_nm; eps_tot_perm consumption (real wages rise with lower CPI) and the policy rate.
3. **PREREG_DP3.md**: predictions from Tier 0; STOPs P1–P7; the D3 rows on CPI must not lose a class sign (eps_i −, eps_s −, eps_g +,
   eps_tot_perm +); PQ_NM ρ1 within ±2e-3 of 0.98802 (the price host is the thin one after DH4: 0.98802 against the 0.99288 wall).
4. **apply_DP3.py**: `prices.m:1052` (`pprod('omega_food')` → `0` with the ROW DP3 comment) and the `prices.mod` placeholder for
   `au_food_omega` (find it: `grep -n "au_food_omega *=" auspac/blocks/prices.mod`; it must read 0 to satisfy the 1e-3 rule — if the
   assert is RELATIVE and the derived value is 0, adapt the assert to an absolute 1e-6 for a zero target and disclose the instrument edit).
5. Row chain with `CPV_ALLOW="--allow au_food_omega <constants from the inventory>"`. Register §1.-682.

## DP5 — R142: the market employment host's short-run leg on MARKET GVA growth
**Object.** `diff(log(AU_N_MKT)) = … + au_n_dy·diff(log(AU_YER)) + …` (`consumption_joint.mod:2523`; `au_n_dy` 0.599, t 3.75, R89 —
ESTIMATED on market employment against TOTAL GDP growth). A government-consumption shock raises total GDP one-for-one while its
own-production share (`w_nm_g` = 0.577) is NON-MARKET output that employs AU_N_NMK, not AU_N_MKT. The consistent regressor is the market
sector's own output, `AU_Q_NM = AU_YER − AU_TLS − AU_SD − AU_Q_M − AU_Q_NMK − AU_Q_DW − AU_Q_AG` (`:3209`), exactly AU_N_MKT's coverage.
**Design:** replace `diff(log(AU_YER))` by `diff(log(AU_Q_NM))` in the host (block `employment.mod`, the `au_n_dy` leg) and RE-ESTIMATE
`au_n_dy` and `au_n_pac_L1` conditional on the fixed EC speed (the L1 recipe in `employment.m`, NLS), R89: adopt iff |t| ≥ 1.96, else the
row REVERTS (an unidentified leg on a new regressor is not a landing). Non-market employment's own response (through `AU_NLEAF_NMK`) is
untouched — it is the real part of a fiscal employment response.
1. **Inventory:** where `AU_Q_NM`'s history is built (the sector layer, `build_sector_layer.m`, runs AFTER the employment block in
   `run_pilot.m` step 6y/6z) — the estimator needs the series at step 7b. **Blocker to resolve first:** either (a) build a pre-block
   `AU_Q_NM` history in `build_dbase.m` from the same five sector series the layer uses (the E4c precedent: an identity's history
   reconstructed once, asserted equal to the layer's later series to 1e-10 by a control), or (b) move the employment block after the
   pre-fiscal layer pass. (a) is the lower-risk path; the control is the STOP.
2. **Tier 0** (`tools/dp5_tier0.m`, R0, no build): the host's growth leg re-pointed by a temporary joint edit on a scratch copy (or the
   equivalent override: scale `au_n_dy` by the measured ratio Δlog Q_NM/Δlog YER on eps_g at Q2 — a first-order stand-in, disclosed):
   eps_g u impact, employment split (market/non-market), eps_i u, eps_c, eps_s, eps_tot_perm, eps_wdr u peaks. **Calibrate the bars on the
   control:** the record's eps_g u impact is −0.635; the prediction is written as the Tier-0 number ± 0.05.
3. **DP5.2 estimate** on the twin's history (before the build; committed before the result with the specification named): `au_n_dy` on
   Δlog AU_Q_NM, NLS conditional on `au_ecm_pac_n` = 0.5034, the SAME sample and code path as L1 (`employment.m`), reported with t.
   The deciding specification is THIS one; no alternative is tried after the result.
4. **PREREG_DP5.md**: the design; the R89 decision line; predictions (eps_g u impact toward −0.44..−0.19; eps_g rate toward the band;
   eps_i u ± 0.03 of the DP1 value; eps_g CPI early lobe unchanged in sign); STOPs P1–P7; Check B re-base ground for `n_nm` if the mint
   moves (it should NOT: the belief companion reads the target, not the host's growth leg — assert `h_pac_n_*` byte-identical, C-PV
   strict except `au_n_dy`, `au_n_pac_L1`); Check X S4 adjudication for the re-estimated speeds ("ESTIMATED, ROW DP5, R142").
5. **apply_DP5.py**: `blocks/employment.mod` (the host leg; the `au_n_dy` comment), `blocks/employment.m` (the regressor series +
   control C-DP5: the pre-block AU_Q_NM history equals the layer's to 1e-10, and the NLS report line), `data/build_dbase.m` (the history),
   and the `.mod` placeholder for `au_n_dy` if one exists (1e-3 rule). E0: anchors once; the history control passes on the pre tree.
6. Row chain with `CPV_ALLOW="--allow au_n_dy au_n_pac_L1"`. Register §1.-683. **If the estimate is not significant → REVERT and file**:
   the fiscal Okun impact then stays an upper-bound disclosure with the correction factor k_okun = (−0.315)/(impact) printed by DH6.

## DP4 — R141: the employment target carries its launch distance with a measured decay
**Object.** On the record the market employment host starts 1.15 log points above its target and closes it in ~6 q, the +0.66 pp
u-gap hump (§1.-670). The rebase carries nothing on the cyclical hosts (R74); R141 amends that for employment only. **A constant
add-factor is a NO-OP** (NADD already sits on `res_AU_N_O` and the recalibration would absorb a constant), and a launch-STATE shift is a
no-op too (`AU_N_O` has no own lag): the carry must DECAY. **Design:** in `twin_baseline.m`'s rebase block add a row of a new mode 'D'
for `{res_AU_N_O, AU_N_MKT, AU_N_O}`: `X0(:, jr) += D · ρ_N^(1:T)` with D the launch-window distance (as mode 'T' computes it) and ρ_N the
AR(1) persistence of the distance `AU_N_TARGET − log AU_N_MKT` on the twin's own history (estimated in the tool, printed, READ into the
rebase from `parity/rebase_calibration.txt` as `RHO_N` — the calibration file is the one place a baseline scalar lives; Check RC gains
an S6 line for it). No model equation changes.
1. **Measure ρ_N** (`tools/dp4_rho_n.py`, MATLAB-free on `auspac/data/dbase_updated.mat`): AR(1) of the distance, full sample and ex-2020/21;
   the pre-set specification is the FULL sample (named here, before the estimate). Also print the distance at launch.
2. **PREREG_DP4.md**: the mode 'D' design; predictions: no-shock u-gap peak below +0.30 pp (from +0.66) and Y-gap within ±0.3 % at every
   quarter; terminal gaps unchanged (the carry decays to 0, so YUP/NADD/MUP move < 0.001); Check RC PASS; the IRF arms (differenced) move
   < 0.01 on every class-table cell EXCEPT through the baseline's nonlinearity (disclosed); STOPs: Check RC, C-Q1 on the NO-SHOCK path
   (here the object IS the no-shock path: Q1 |ΔYER| ≤ 0.05 % since the carry starts at D·ρ_N in Q1), the mini (LR rows may move as at DH1).
3. **apply_DP4.py**: `parity/twin_baseline.m` (the RB table row + the 'D' branch beside 'T'/'H', the fprintf line), `probes/unconditional_close.m`
   (writes `RHO_N=` into the calibration file from the tool's evidence, READ), `aux/check_rebase_calibration.py` (S6: RHO_N present, in
   (0, 1)), `FORECASTING_MODE.md` (the DH1b "Known baseline property" paragraph is [superseded] and the new convention stated; Check U's
   candidate sweep reads "default" claims — word it as a convention, not a default), the DH6 `DISCLOSURES.txt` line 6 (removed only at the
   landing commit, with the measured new peak).
4. Gates: `zsh auspac/run_unconditional.sh 200` + Check RC; the fc1 instrument and `tools/dh1_levels.m` before/after; mini; pf_phase2 +
   gates-only (the PF baseline reads the same rebase). Register §1.-684.

## DP7 — the scoring battery and close-out
1. **PREREG_DP7.md** = the class-table pre-run on the final tree (`matlab -batch "run('auspac/probes/run_class_table_probe.m')"`) scored by
   `check_three_regime.py` against the L164A pins; every D2/D3 change adjudicated in writing BEFORE the battery. Commit it.
2. `zsh auspac/run_step_fast.sh L165A` (~60 min); read every D-row; a kill is bisected DP4 → DP5 → DP3 → DP2 → DP1 with a mini per step.
3. **Hand acts** (the §1.-677 recipe): `check_three_regime.py --repin`, `check_lr_neutrality.py --repin`; README §6.2 and parity-1 (Check U);
   RDP dimensions if a parameter count changed (S02, main.tex, H_record; Checks U/I); `freeze_parity_record.py --refreeze --register=…`
   (W); `make_twin_regime_table.py` (TT); `make_rdp_estimates_table.py` (RDP-H: DP1's θ_h and DP5's `au_n_dy` become ESTIMATED rows);
   `run_sector_probe.sh` (SEC); `export_twin_model_object` (model_facts); the three DH6 example scenarios re-run (SCN); the sweep 26/26.
4. **`auspac/scenario/DISCLOSURES.txt`** rewritten from the record: lines 1 (Okun: the new impact and peak, or the correction factor),
   2 (θ_h now ESTIMATED), 3 (unchanged), 4 (F-DH5a and F-DH5b closed; the remaining ToT caveats), 6 (removed or restated). Each line cites
   its register entry (Check SCN S2).
5. **Amendment 3** to `PRODUCTION_READY_DECLARATION_v3.md`: the five rulings, what landed, the measured exits (E4 in particular), the
   remaining disclosures; register §1.-685; ledger DP7 rows; memory note.

---

## Predictions to hold the whole programme to (written before any row; each is a disclosure, not a STOP)
| object | L164A record | expected after DP1–DP5 |
|---|---|---|
| eps_i unemployment peak (R0) | +0.332 | inside +0.11..+0.22 (DP1) |
| eps_g unemployment impact (R0) | −0.635 | −0.30..−0.45 (DP5), if `au_n_dy` on market GVA is significant |
| eps_g policy-rate peak (R0) | +0.377 | toward +0.22..+0.28 (DP1 + DP5) |
| eps_tot_perm CPI y/y peak (R0) | +0.275 | about +0.11 (DP3) |
| eps_s CPI y/y trough (R0) | −0.938 | shrinks toward −0.8 (DP3) |
| eps_tot_perm consumption Q200 (R0) | +0.193 | higher (DP2), sign unchanged |
| no-shock u-gap peak | +0.66 pp @Q6 | < +0.30 pp (DP4) |
| D3 standing / regained vs L164A | 13 / 11 | no NEW loss; eps_s/unemployment late lobe (R59) re-adjudicated |

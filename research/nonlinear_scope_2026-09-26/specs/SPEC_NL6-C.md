# SPEC NL6 external cluster: C1a outflow · C1b trade balance · C1c NFA accumulation · C2 reconciliation (ladder-analyst, 2026-09-26)

Record: NL1-A1 (620a886c6708). Nothing was edited or run. Magnitudes marked [PE] are partial-equilibrium algebra. They are used only to
choose what Tier 0 measures and where the STOP lines sit; they are not outcome predictions.

**Headline:**
- **C1b and C1c are buildable, in that order.**
- **C1a waits on R103**, a ruling on the FEER anchor's dividend convention. The recommendation (C) is taken below: C1a is not built.
- **C2 is an instrument**, with no model change.
- This cluster goes last in the programme.

## §0 The object
- **`AU_TB_GAP`** (fin.mod:871 → joint:2409)
  - Form: `100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O-log(AU_M))) + au_w_x_res*au_w_x*100*(AU_PCOM_L-AU_PCOM_BAR) + res`.
  - PERCENT of quarterly GDP, target-relative, SS 0. History 0 by R36.
- **`AU_INC_OUT_GAP`** (:876 → :2412)
  - Form: `au_phi_fo*au_wqn_m*(100*(AU_PCOM_L-au_pcom_norm)+100*AU_QM_GAP) - au_chi_nfa_i*((au_i_ss+au_tp_ss)/100)*AU_NFA_GDP(-1) + res`.
  - PERCENT. History 0 by R36.
- **`AU_NFA_GDP`** (:881 → :2415)
  - Form: `NFA(-1) - au_theta_nfa*NFA(-1) + TB - INC_OUT + au_nfa_reval*ΔAU_S_GAP + res`.
  - PERCENT, SS 0. History `:= AU_NFA_BAR`, a recursion (launch −110.685).
- **`AU_NFA_BAR`** (:856): `(1-θ+χ(i_ss+tp_ss)/100)*NFA_BAR(-1) - φ·w·100*(AU_PCOM_BAR-au_pcom_norm)`; no residual.
- **`AU_CA_GAP` and `AU_GNI_GAP`:** residual-free sinks.
- **`AU_B_ROW`:** FRACTION, fiscal.mod:659.

**Numbers:**
- χr = 0.0067455. ρ0 = 0.9817455 (half-life 37.62 q).
- n = g_y + π_ss = 1.1776175 %/q, so e^(−n/100) = 0.9882929.
- Exact dilution with no closure gives a root of 0.9949594 (half-life 137 q). **θ′_ss = 0.0132139.**

**Readers:**
- `AU_S_GAP` reads `-au_s_nfa*100*(NFA(-1) - NFA_BAR(-1))`, about −0.0844 % of FX per pp of NFA gap in the steady state.
- The CA/GNI sinks.
- Nothing in these equations is estimated, so R101(c) has nothing to re-estimate.

**Not changed:**
- kappa_nfa = 0 (closed);
- the value of `au_theta_nfa`, au_s_nfa, the R36 histories and the NFA_BAR law;
- the revaluation coefficient (a gross FX position is not wired; disclosed);
- a constant NIIP yield (a time-varying one is a new monetary channel that breaks LR4 at χ = 0.5; disclosed).

**Live-graph change [I]:** C1b and C1c make AU_YEN, AU_SHE_X and AU_SHE_M, and through them the EN_*/P_*_L nominal layer, feed back
through NFA → S_GAP for the first time.

## §1 The change (build order C1b → C1c → C2)
### C1b: the exact target-relative trade balance (financial.mod)
- **The equation.** Replace the anchor pair:
  - `  AU_TB_GAP = 100*(-au_w_x*AU_X_GAP + au_w_m*(AU_M_O - log(AU_M)))`
  - `            + au_w_x_res*au_w_x*100*(AU_PCOM_L - AU_PCOM_BAR)`

  with:
  - `  AU_TB_GAP = 100*(AU_SHE_X*(1 - exp(AU_X_GAP)) - AU_SHE_M*(1 - exp(AU_M_O - log(AU_M))))`
  - `            + 100*au_w_x_res*AU_SHE_X*exp(AU_X_GAP)*(1 - exp(AU_PCOM_BAR - AU_PCOM_L))`

  It linearises to today's form at zero gaps with SHE_X = w_x. It stays target-relative, so NFA stays bounded. Disclosed: au_w_x_res (a
  volume share, 0.516) against the deflator's 0.68 commodity weight.
- **Declarations:** varexo `AU_SHE_X AU_SHE_M` (foreign reads from the identities), inserted between the `AU_QM_GAP` and `res_AU_TB_GAP`
  lines.
- **Prose:** [H5] (fin.mod:860-870) "Same form and weights" is marked `[superseded, ROW NL6-C1b]`. New comments must avoid Check T's claim
  phrases.
- **No parameter change.** au_w_x (read by GNI) and au_w_m (read by supply `AU_Q_DIV_L`) stay; C-37a stays valid.
- **coverage_map_pin:788:** keep PORT and add an NL6 note (the NL1-A1 precedent).

### C1c: exact nominal-GDP dilution, θ′ derived (R101(b))
- **The NFA equation.** The anchor `  AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)` becomes:
  - `  AU_NFA_GDP = AU_NFA_GDP(-1)*AU_YEN(-1)/AU_YEN`
  - `             - AU_NFA_GDP(-1)*(au_nfa_carry*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) - au_nfa_rho0)`

  The bracket is θ′_t: derived, 0.0132139 at PITAR_DEV = 0. The root is ρ0 exactly on the trend at any trend inflation.
- **The INC_OUT interest leg:** the anchor `                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)` gains
  `*AU_YEN(-1)/AU_YEN`.
- **Declarations:**
  - varexo `AU_YEN AU_PITAR_DEV`;
  - parameters `au_g_y au_nfa_rho0 au_nfa_carry`, placed after `au_s_nfa au_nfa_reval au_w_x au_w_m au_w_x_res`;
  - placeholders after the `au_s_nfa = 0.0001899; au_nfa_reval = 0.45; ...` line.
  - Check every new name as a substring against every name in `twin_model_object.json`, in both directions.
- **financial.m,** after `h7_win = sprintf(...)`:
  - `set_param_value('au_pi_ss', pprod('pi_ss_au'))`. It must run before its first read (fiscal.m:139-144's defect class).
  - `au_g_y = twin_bgp_rate()`.
  - `au_nfa_rho0 = h7_ero`.
  - `au_nfa_carry = 1 + χ(i_ss+tp_ss)/100`.
  - C-NL6-1/2, and print θ′_ss and the half-life.
  - Add a `derived` report section for Check V.
- **The NFA_BAR law is not edited.** On the trend it is already in the new convention, so its history, C-37c and the FX dyn_ols are unchanged.
  Add one line to [H4].
- **Why θ′ is indexed to the perceived target:** a constant θ′ lowers the root under a +1 pp target and moves the FX gap by about −1.1 %
  [PE], against LR4 RER ±0.05. The indexed form uses the same expression as `AU_W_G_GAP`.
- **coverage_map_pin:789-790:** keep PORT and add a note.

### C2: reconciliation, as an instrument (no model change)
- `nl_baseline_snap.m` V gains AU_B_ROW, AU_CA_GAP, AU_NFA_GDP, AU_NFA_BAR, AU_S_GAP, AU_TB_GAP, AU_INC_OUT_GAP, AU_YEN, AU_GOS_M, AU_X and
  AU_M.
- It also gains the derived row `SFC_DISC = 100*AU_B_ROW + AU_CA_GAP` (visible ×100).
- Save a fresh reference `NL6ref` on the pre-row model first.
- **Why not a model variable:** it would falsify twin_claims_pin:481 ("AU_B_ROW read by nothing"). Forcing B_ROW would break the sector sum,
  and making the household balance the residual is a respecification.

### C1a: the exact dividend outflow (NOT BUILT; R103 (C) taken)
- The exact leg would be `100*au_phi_fo*AU_GOS_M/AU_YEN - c_launch`. But NFA_BAR's dividend is linear in pcom_bar and no equilibrium
  mining-GOS object exists.
- So every structural or FX change in the mining profit share becomes a slow FEER gap:
  - [PE] +1 % efficiency gives a permanent FX gap of about −0.17 %, which puts LR1/LR2's exactness at risk.
  - [PE] A 10 % appreciation gives about −0.8 pp/q of dividends at impact.

## §2 Predictions
**Mini arms:**
- C1b: the default four plus eps_tp and eps_c.
- C1c: the default four plus eps_c, eps_i, eps_g, eps_pibar_au, eps_ustar, eps_tp and eps_pQ_nm (use caffeinate).
- mod_sha1 changes for C1b and C1c, not for C2.

**Tier 0 (`nl6_t0.m`, R0, no model change):**
1. ε = mean over Q161-200 of 100·Δlog YEN − (g_y+π_ss+PITAR_DEV) on the no-shock path.
2. The launch step D_1 − D̄_1.
3. The PE increments of C1b, C1c and C1a.
4. On six arms, the paths of Δlog YEN and 100φ·GOS_M/YEN.
5. NFA_BAR against ABS 5302 NIIP/GDP (a comparator).

**C1b:**
- LR rows |Δ| ≤ 0.002 (second order).
- No-shock: |ΔYER| < 0.005 %, |ΔU_GAP| < 0.002 pp, |ΔNFA| < 0.1 pp.
- An unapplied edit would give the same "nothing moved", so C-NL6-4 and the mod_sha1 change separate the two.

**C1c, LR at T=200:**
- eps_s: HY [−0.035, −0.015]; MCE and R0 ±0.01.
- **eps_tp HY [−0.046, −0.035]** (record −0.0404; the tightest non-family NFA wall, margin 0.0096). MCE and R0 ±0.005.
- eps_c ±0.005.
- eps_i: HY/MCE +0.000..+0.010 (OPEN-known); R0 [−0.005, +0.008].
- eps_g ±0.01.
- eps_pibar_au (R96 family) +0.005..+0.012 each, with the halving preserved.
- eps_ustar_B ±0.005.
- **AU_NFA_BAR exactly 0 on every arm** (a control).
- LR1/LR2 NFA REPORT rows go to about +0.01..+0.03, with the exact walls |Δ| < 0.002. The LR4 NFA report goes about −0.03..−0.04 more negative;
  RER +0.000..+0.006.

**C1c no-shock (calibration HELD):**
- |ΔNFA| ≤ 1.5 pp at its peak (Q8-Q20), with Q200 < 0.1 pp.
- |ΔS_GAP| ≤ 0.15 %, |ΔYER| ≤ 0.02 %, |ΔU_GAP| ≤ 0.01 pp.
- The terminal gaps stay closed if ε = 0. Each 0.01 %/q of ε gives about +0.6 pp of permanent NFA gap.
- **STOP if |100·log(YEN_1/YEN_0) − n| > 0.5 %/q** (a jump, not dynamics).
- A2's closure finding cannot be triggered: there is no sectoral supply change [I].

**D-lines at risk:**
- D0 via eps_tp HY and eps_s HY.
- The nominal layer becoming live is a new PF solve risk.
- D3 fx_ok is predicted preserved.

## §3 Controls
- **C-NL6-1:**
  - au_nfa_rho0 == h7_ero (1e-15);
  - 0 < θ′_ss < au_theta_nfa;
  - au_g_y == twin_bgp_rate() (1e-15);
  - au_pi_ss == pprod('pi_ss_au') before any use (1e-12).
- **C-NL6-2** (joint): au_pi_ss == au_piss_au.
- **C-NL6-3:** std over history of `YEN(-1)/YEN − exp(-(g_y+π_ss+PITAR_DEV)/100)` > 1e-4 (the term is alive).
- **C-NL6-4** (each joint .mod):
  - `AU_YEN(-1)/AU_YEN` occurs 2×;
  - `AU_SHE_X*(1 - exp(AU_X_GAP))` occurs 1×;
  - `AU_NFA_GDP(-1)*au_theta_nfa` occurs 0×.
- **C-NL6-5:** the compiled SS root equals 1−θ+χr to 1e-12.
- **C-NL6-6:** the three residuals are ≡ 0 over the forward projection, all regimes.
- **C-NL6-7:** the NFA_BAR LR rows are +0.000000, and C-37c holds.
- **C-NL6-8:** a COLD-dbase pilot. AU_YEN, AU_SHE_* and AU_GOS_M are built by build_sector_layer after the blocks, so the block must never
  read their histories.
- **Lockstep (none changes form; all still test the object):**
  - fin.m h7map :777-787, NFA_BAR :812-819, :847;
  - C-37a/b/c/d; the R36 histories; CA/GNI by own law; the cherrypick :1591-1593;
  - report prose :1250-1252; check_lr_neutrality R96_OBJS; the lr_pin NFA rows;
  - coverage_map :788-790 and coverage_inventory.csv :222-224;
  - twin_claims :487 and :510; spiral_state_pin :26-27; STANDING_CLAUSES :439; twin_model_object.json.
- **Pre-existing, route to NL7/F2:** twin_claims_pin:483 pins TRUE "AU_NFA_BAR is READ BY NOTHING", false since row 3.7 (fin.mod:574).
  :462-465 still say AU_NFA_GDP "was never landed".

## §4 Kill clauses
1. PILOT ABORTED or Check H FAIL → revert.
2. Mini: a new unpinned LR FAIL/MOVING, outside the R75 CONVERGING rows and the R96/R99 family, reverts. eps_s, eps_tp and eps_c are outside
   the family. An arm-regime that stops solving kills.
3. Phase battery: a new D0 outside R96/R99, a lost D3 sign, a D5 wall, a D2′ implausible cell, or LR1/LR2 not exact → revert. The R8 block is
   not in force.
4. A §3 control or a Tier 0 STOP line fails → STOP (never loosen).
5. A coefficient left un-redone on a changed object, a Q1 jump beyond the Tier 0 line, or C1a built without R103 → blocks.

## §5 Decisions
- **D1, R103:** the FEER anchor's dividend convention. Options:
  - (A) an equilibrium mining-profit object;
  - (B) exact levels with a linear gap;
  - (C) keep the linear dividend leg and disclose the SFC inconsistency with `AU_GOS_DIST`.

  Recommend (C) now and (A) as a separately scoped row. **Taken as (C), provisional (the user's 2026-09-26 delegation, "implement as you
  recommend"). Keeping the status quo re-judges no result; register entry at C1b's landing.**
- **D2:** R101(b) is implemented with θ′ indexed to the perceived target. Confirmation only.
- **D3:** keep the R36 NFA history. If Tier 0's ABS 5302 comparison differs by more than 2×, raise a data row.
- **D4:** keep the coverage relation PORT with an NL6 note (programme question for NL7).
- **D5:** C2 is an instrument only; a model-level SFC closure is a respecification.

## §6 Verifier read (a): STOP on one control, amended here BEFORE any build
1. **C-NL6-4 restated.** The joint .mods are Dynare re-serialised: financial.mod:871-872 appears at joint:2409 as
   `100*((-au_w_x)*AU_X_GAP+au_w_m*(AU_M_O-log(AU_M)))+(AU_PCOM_L-AU_PCOM_BAR)*100*au_w_x*au_w_x_res`, with no spaces and factors reordered.
   Spaced block strings would read 0× on a CORRECT build.
   - **New C-NL6-4:** the two positive counts are asserted on **`blocks/financial.mod`** (block text, code lines only):
     - `AU_SHE_X*(1 - exp(AU_X_GAP))` occurs 1×;
     - `AU_YEN(-1)/AU_YEN` occurs 2×.
   - The joint-side check is **calibrated on today's build first**: `AU_NFA_GDP(-1)*au_theta_nfa`, whitespace-stripped, occurs 1× today in each
     of consumption_joint{,_pf,_mce}.mod and must be 0× after.
   - Any further joint-side count is taken whitespace-stripped, and its pre-build value is printed before the build.
2. **Wording (spec §1 C1c, §5-D2):** "indexed to the perceived target" becomes "**indexed to the inflation target's deviation `AU_PITAR_DEV`**"
   (fiscal.mod:123; the same variable the price-level trends and AU_W_G_GAP use). It is NOT the perceived `AU_PITAR_EFF`, which must not be
   substituted.
3. **Lockstep misses:**
   - (i) `probes/w37_nfa_probe.m:22-78` re-derives the TB/INC_OUT/NFA laws to 1e-10 and is in no runner. The apply script marks it
     `[superseded, ROW NL6-C1b/C1c]` in its header.
   - (ii) `simulation/estimation/financial/{model,exogenous,parameters,parameter-values}.inc` are cherrypick outputs: listed as regenerated
     by the pilot, and diffed.
   - (iii) the new `set_param_value('au_pi_ss', ...)` after h7_win is an **intentional earlier duplicate** of financial.m:1038 (the same
     value; the first reader must not see a placeholder). financial.m:1038 is kept.
4. **Disclosures added:**
   - C1b's first-order slope is SHE_X/SHE_M at launch, 0.248496/0.228673 against au_w_x/au_w_m 0.25/0.23: a −0.6 % share rescale, not an
     exact linearisation.
   - AU_X_GAP at launch = 0.01816 (history is not gap-zero; R36 zeroes TB_GAP by fiat), so the second-order launch difference is ≈ 0.004 pp.
   - C1b/C1c are the first block .mods to read identity-layer variables. The mechanism is the same (aggregate.m:248-251 drops an exo that is
     endogenous elsewhere), but there is no precedent: C-NL6-8's cold-dbase pilot is the test.
   - "AU_NFA_BAR exactly 0" is an invariance check only.
   - C-NL6-5 is measured on the compiled model: the NFA equation's Jacobian entry w.r.t. NFA(-1) from `M_.lead_lag_incidence` and a
     numerical derivative of the static residual at the SS with YEN(-1)/YEN = e^{-n/100}. It is not the arithmetic of C-NL6-1.
5. **Verified PASS:** the anchors (6/6 once); the varexo precedent; au_g_y across blocks (aggregate.m:207-208 errors beyond 1e-10, and the spec
   sets it by the same twin_bgp_rate()); no param-shadowing; θ′ arithmetic reproduced; the root = ρ0 for any PITAR_DEV; eps_pibar_perm is
   in the default mini; the histories are finite from 1993Q2.

   **Status: buildable (last in the programme), with the amended control.**

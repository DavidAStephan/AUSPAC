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


---

## Amendment 2: row NL6-C1c on L158A + C1b (written 2026-09-27, before any C1c build; nothing edited, nothing run)

Record: L158A (mod_sha1 76a0d45c6116) with C1b in the tree. C1b's edits are present in `dd_twin/blocks/financial.mod`, for example :232-238 and :303-305 [S]. Binding rulings: R109, R110 and R111 (register §1.-641). Marks used below: [S] read in code or an artefact · [I] inferred · [PE] partial-equilibrium algebra · [A] assumed-absent. §1's C1c equations are unchanged. This amendment replaces §2 lines 135-139, §4 clauses 4-5 as they concern the Tier 0 line, and the anchors in §1 C1c.

### A2.1 The Tier 0 STOP line, restated (R111)
**Statistic.** On the R0 no-shock path (`twin_baseline(200)`, `simul_backward_model`):
- d_t = 100·log(YEN_t/YEN_{t−1}) − (g_y + π_ss + PITAR_DEV_t), with t = 0 the launch quarter. E(t) = Σ_{s=1..t} d_s.
- Fit P(t) = a + b·t + c·t² by OLS on t = 2..8. The momentum path is M(t) = Σ_{s=1..t} P(s).
- **Ŝ = E(8) − M(8).** Because OLS with an intercept leaves residuals that sum to zero over 2..8, Ŝ ≡ d_1 − P(1) exactly. The code prints both and asserts they agree to 1e-12, an arithmetic self-check.
- **STOP iff |Ŝ| > b, with b = 0.5 %/q.**

This is the cumulative excess to Q8 measured against the trend-adjusted momentum the projection carries out of the launch. A seam δ is a Q1 level step in YEN; it enters d_1 once and so moves Ŝ by exactly δ.

**Why this form (none of these reasons depends on what any tree reads):**
1. **Forward side only.**
   - The projection is deterministic.
   - The history side is data. On t = −8..0, d has an SD of 1.17 pp/q (my arithmetic on P-Y1's printed history rows) [I]. A reference anchored on d_0 or a history mean can only see seams of about 1 pp or more. History momentum (d_0, the mean and SD over −8..0) is therefore REPORTED only.
2. **Q1 excluded from its own reference.** t = 2 is the first quarter whose growth lies wholly inside the projection. t = 8 is the Q1–Q8 span that SPEC_W3E_DIAG.md:169 pre-registered for the momentum reading (Y-c) [S].
3. **Degree 2.** It is the lowest degree that represents a decelerating decay; a linear reference reads curvature as a seam. A cubic raises the extrapolation leverage at t = 1 from 2.43 to 8.43 [PE arithmetic].
4. **Bar b = 0.5 is the spec's own pre-committed jump size** (SPEC_NL6-C.md:139, written at NL1-A1 before nl6_t0 ran). R111 restates the reference (momentum instead of n), not the tolerance.
   - A priori, a tighter bar cannot work. A smooth single-mode momentum A·λ^(t−1) has a quadratic back-extrapolation floor of 0.31·A at λ = 0.5 and 0.19·A at λ = 0.6 (synthetic arithmetic) [PE]. For launch amplitudes around 1 pp/q, the floor reaches ≈ 0.3, so P-Y1's 0.1 pp leg threshold would sit below it.
   - Materiality: a 0.5 %/q seam shifts the NFA gap by ≈ 0.55 pp [PE], a quarter of the momentum's own dilution (A2.2).

**Validity control FC (walled; failure means INVALID, which is a STOP to the principal and not a pass).**
- Compute Ŝ(t0) at seam-free anchors t0 = 2 and 3: fit on t0+1..t0+7, extrapolate to t0.
- VALID iff max|Ŝ(t0)| ≤ b/2.
- Disclosed limit: the line certifies the absence of any seam larger than b + |floor|, which is ≤ 0.75 %/q when FC passes.

**Controls (each can be seen to fail):**
- **PC-A, synthetic step.** Set YEN_t ← YEN_t·exp(δ/100) for t ≥ 1, with δ = ±2b.
  - Must hold: |ΔŜ − δ| < 1e-10, and both signs fire.
  - If PC-A fails, the code path is broken.
- **PC-M, model-propagated seam.** Run the `TWIN_RES_CARRY=none` arm (idiom at yen_seam_probe.m:71-91, 260-262; this is the Y-d class, launch residuals zeroed at Q1).
  - Must read not-PASS (fires or INVALID).
  - Predicted from P-Y1's printed E(t): Ŝ ≈ −1.03, Ŝ(2) ≈ −0.47, so both flags trip [I, my arithmetic].
  - What else would give this: a momentum misfit (this arm has a hump) rather than a seam. PC-M shows the line is not blind to Y-d; it does not show that it isolates Y-d.
- **NC-P, negative control, MATLAB-free.** Compute Ŝ and FC from the default arm's printed E(1..10) in `yen_seam_probe_report.txt`.
  - Predicted: Ŝ = +0.012 ± 0.002, FC Ŝ(2) = +0.064 and Ŝ(3) = +0.029, so PASS/VALID.
  - Order: the bar was fixed above first; this is the prediction that follows from it.
  - What else would give PASS: a real seam of about −0.05 cancelled by a floor of the opposite sign. P-Y1's Y-d drill-down separates the two cases (PADJ is 0 forward; every launch residual is 0 except res_AU_PI_C at −0.005) [S].
  - Reported alongside: the WINDOW=1, TGTSHIFT=0 and YGAP=0 arms. By hand, TGTSHIFT=0 gives Ŝ ≈ +0.16 [I].

**Predictions.**
- Tier 0 on L158A + C1b: Ŝ ∈ [−0.05, +0.08] and FC max ≤ 0.12, so PASS [I]. Basis: D1+D3 moved no-shock GDP by ≤ 0.022 % and C1b by ≤ 0.005 % (§1.-645; PREREG_NL6C1b P3).
- The legacy quantity |d_1| (≈ 0.96) is printed as REPORTED and is no longer a STOP.
- Post-build (C1c tree): |Ŝ_post − Ŝ_T0| ≤ 0.02 [I]. A reading of exactly 0 is also what an unapplied edit would give; C-NL6-4's block count and the mod_sha1 change separate the two.

**Clause text changes.**
- §4.4: "a Tier 0 STOP line fails" now means |Ŝ| > b OR FC INVALID OR a PC/NC control misbehaves.
- §4.5: "a Q1 jump beyond the Tier 0 line" now means |Ŝ_post| > b, measured by `nl6_c1c_controls.m`.

### A2.2 No-shock NFA under the permanent Baumol ε (R110)
**Algebra [S, §1 C1c].**
- The coefficient on NFA(−1) becomes ρ0 + carry·(D_t − ē_t), where D_t = YEN_{t−1}/YEN_t and ē_t = e^{−(g_y+π_ss+PITAR_DEV)/100}. The INC_OUT interest leg is diluted too, so it sits inside `carry`.
- The direct term, measured exactly on the built path: G_t = ρ0·G_{t−1} + carry·(D_t − ē_t)·NFA_{t−1}, with G_0 = 0.
- First order: +κ·d_t with κ = carry·ē·|NFA|/100 = 1.1013 pp per (%/q·quarter) at |NFA| = 110.685. The quasi-steady gap is 60.3·ε pp [PE].

**ε does not decay** (yen_tail_probe_report.txt): 0.0129 (Q41-80), 0.0223 (Q101-140), 0.0261 (Q161-200), 0.0290 (Q241-280), 0.0318 (Q361-400) [S].
- PE path for G, using the launch momentum's E(t) and then ε: Q8 +2.1 · peak +2.35 near Q25-Q30 · Q100 +1.35 · Q200 +1.45 · Q400 +1.85 pp.
- The spec's own pricing (0.6 pp per 0.01 of ε, so 1.57 at 0.026) is right for the tail but omitted the launch momentum. That momentum now carries the peak [PE].
- NFA's forward level (the NFA_BAR drift) is [A]; G scales with |NFA_{t−1}|/110.685.

**Predictions: disclosures, none a kill** (§4's five clauses name no no-shock NFA bound, SPEC_NL6-C.md:173-180 [S]). Compared against a new snapshot `NL6C1cpre` taken on the C1b tree, calibration held.
- **G (accounting):** Q8 ∈ [1.6, 2.6]; peak ∈ [1.8, 3.0] within Q12-Q40; Q200 ∈ [1.0, 2.0] [I].
- **ΔNFA (general equilibrium):** positive at Q20 and at Q200, and ≤ G + 0.1 [I]. Basis: the NFA → S_GAP (appreciation) → TB loop is negative feedback, so it should attenuate G, not flip it.
  - Magnitude and the ratio ΔNFA/G are MEASURED, not predicted. This is §1.-645 P8's lesson: the debt sign was missed because the interest leg and the rule dominated.
  - What else would give ΔNFA > G: an amplifying loop (S_GAP → nominal YEN → further dilution). That is disclosed, not a kill.
- **ΔS_GAP:** negative at Q20 and at Q200, |ΔS_GAP| ≤ 0.0844·max|ΔNFA| + 10 %, which is ≈ 0.20 % at the peak [PE]. This replaces the spec's 0.15.
- **ΔYER ≤ 0.02 % and ΔU_GAP ≤ 0.01 pp** [I, spec's bounds kept].
- **ΔNFA_BAR ≡ 0 exactly** (control; its law and its input PCOM_BAR are untouched).
- **The Q200 gap is NOT closed.** The spec's "|ΔNFA| ≤ 1.5 pp peak; Q200 < 0.1 pp; terminal gaps closed" (SPEC_NL6-C.md:136-138) is [superseded, Amendment 2]. A T = 400 no-shock arm in the controls script REPORTS Q400.
- **LR rows:** the baseline ε cancels to first order in shock-minus-baseline. Its cross-term changes a shock's NFA decay by ≈ 2.6e-4/q, i.e. ≤ ~5 % relative on the NFA LR rows by T = 200 [PE]. The eps_tp HY band stays as written.

### A2.3 W3E-R pre-registration (R109; ρ̄ 0.99288)
**Can C1c move a late δg root? Not at linear order** [I].
- On the trend the NFA root stays exactly ρ0 = 0.9817455 (C-NL6-5).
- ε cancels between the permanent and control solves.
- C1c does rescale the ρ0-mode amplitude in the δg of every host reached by NFA → S_GAP. The new YEN → NFA loop may also perturb that root; I cannot bound this [A].
- Envelope mixing can push a host's max(ρ1, ρ2) either way.

**Arithmetic tolerance** [PE from gate report :174-179, current tree]. A component decaying at ρ0 enters with the adverse sign; the table gives the largest amplitude at Q96, as a share of the host's E(M), that stays within ρ̄:

| host | ρ1 / ρ2 | E(M) | max adverse share |
|---|---|---|---|
| HH_COR | 0.99182 / 0.98498 | 1.90e-5 | **3.3 %** |
| IH | 0.98581 | — | 19 % |
| PQ_NM | 0.98623 | — | 18 % |
| N_MKT | 0.98390 | — | 23 % |
| IB_NM | 0.98198 (≈ ρ0 already) | — | 27 % |

A back-of-envelope estimate (≈ +2 pp of extra NFA under the +10 % pcom trend, giving ΔS −0.05 % at Q96) puts HH_COR's added share near 10 % [PE, elasticities A]. **So HH_COR's PASS is not predicted.**

**Bands** (reference: `probes/run_pf_gates_only.m` on the C1b-only tree; fallback L158A):
- HH_COR ρ1 ∈ [0.9890, 0.9950]. This straddles the bar and is disclosed as such.
- IH, N_MKT and PQ_NM within ±2e-3, PASS.
- IB_NM within [0.9815, 0.9840], PASS.
- IB_M DUST. Witness INVARIANT. K5 PASS; NC-R and NC4 FIRE.

**C-W3c (measured control, before the phase battery).** Run gates-only on the C1b tree, then on the C1c tree, and print per host Δρ1, Δρ2, ΔE(M), ΔE(L1).
- Signature pre-registered now: adverse mixing = E(M) down with E(L1) up; same-sign mixing = both up with ρ down.
- C-W3c attributes only. **D5 FAIL or VOID is clause 3 and means REVERT** (spec §4.3; PREREG_NL6C1b's kill list).
- The mini's eps_tot_perm arm (W3e's own shock, REPORT) previews ΔNFA and ΔS_GAP in all three regimes.

### A2.4 Edit list re-checked against the current tree
| item | spec anchor | now [S] | action |
|---|---|---|---|
| NFA law | `  AU_NFA_GDP = AU_NFA_GDP(-1) - au_theta_nfa*AU_NFA_GDP(-1)` | financial.mod:918, unchanged | as spec |
| INC_OUT leg | `                 - au_chi_nfa_i*((au_i_ss + au_tp_ss)/100)*AU_NFA_GDP(-1)` | :914, unchanged | as spec (+`*AU_YEN(-1)/AU_YEN`) |
| varexo | spec gave no anchor; `AU_QM_GAP\nres_AU_TB_GAP\n` is GONE (C1b) | :238-239 `                       // AU_SHE_M=AU_EN_M/AU_YEN)\nres_AU_TB_GAP\n` | insert `AU_YEN` and `AU_PITAR_DEV` between them (neither is declared in financial.mod now) |
| params | `au_s_nfa au_nfa_reval au_w_x au_w_m au_w_x_res` is GONE | :303-305, three lines beginning `au_s_nfa au_nfa_reval au_w_x au_w_x_res   // ROW NL6-C1b: au_w_m REMOVED here -- no equation in this file` | append `au_g_y au_nfa_rho0 au_nfa_carry`; do NOT redeclare `au_pi_ss` (already at :251) |
| placeholders | old line is GONE | :321-322 `au_s_nfa = 0.0001899; au_nfa_reval = 0.45; au_w_x = 0.25; au_w_x_res = 0.515788;   // ROW NL6-C1b: au_w_m` + `  // placeholder REMOVED here (declaration removed above)` | append `au_g_y = 0.75; au_nfa_rho0 = 0.98; au_nfa_carry = 1.0;` (the fiscal.mod:281 precedent for 0.75) |
| [H5] prose | — | :873-874 C1b's "…AU_INC_OUT_GAP and AU_NFA_GDP two equations down / are UNCHANGED by this row…"; :882 "…is -au_theta_nfa*AU_NFA_GDP(-1)." | mark `[superseded, ROW NL6-C1c]` |
| [H4] +1 line | — | :865 `  // ⭑ The (i_ss + tp_ss)/100 factor is PRODUCTION'S OWN visible bridge, ported unchanged.` | insert after it |
| financial.m | after `h7_win = sprintf(...)` | :896, once; `h7_ero` at :812 precedes it | as spec. "`:1038`" is now **:1041** (C1b shifted it +3); keep it |
| C-NL6-1 "before any use" | — | :444 is a text-match list, not a read; the .mod's OLS regressor `(AU_PI_M(-1) - au_pi_ss)` (:449, :562) may run earlier [A]; placeholder 0.625 = pprod 0.625 [S nl6_t0.txt:4] | assert at the h7_win site; word it that way |
| C-NL6-3 | — | would read AU_YEN history, which C-NL6-8 forbids inside financial.m | compute it in `nl6_c1c_controls.m` |
| C-NL6-4 joint | — | `AU_YEN(-1)/AU_YEN` is already **2×** in consumption_joint.mod (:2834, :2846, NL5-D1); `AU_NFA_GDP(-1)*au_theta_nfa` is 1× (:2423) | the discriminating count is block-side (0 → 2); joint counts are printed pre/post and never asserted absolute |
| names | — | au_g_y is live (fiscal.mod:224, mining.mod:123); au_nfa_rho0/au_nfa_carry collide with nothing in twin_model_object.json in either direction | re-check at apply time; the .m sets au_g_y = `twin_bgp_rate()`, the fiscal.m:33/293 source |
| AU_PITAR_DEV | — | fiscal.mod:124, %/q, zero on history (fiscal.m:299-303 asserts it) | the /100 is visible in the law |
| nl6_t0.m | item 2 (:77-93); header :17-19; item 3 C1c (:104-111) | — | replace with A2.1 (T0 needs d_1..d_10 and the 8-quarter history); restate item 3 with the rising ε |
| mini arms | "eps_ustar" | the id is `eps_ustar_B` (lr_probe.m:103,113); LR5 `eps_wdr_perm` (:135) and `eps_tot_perm` (:140) postdate the spec | run every arm (the §1.-645 precedent) |
| coverage_map_pin | :789-790 PORT | text unchanged | add NL6-C1c notes; keep PORT |
| w37_nfa_probe.m | — | C1b's header already names C1c [S apply_NL6C1b.py:235] | no edit |

### A2.5 `apply_NL6C1c.py` does not exist [S] (nor do `nl6_c1c_controls.m` or a seam function)
The script must:
- Copy apply_NL6C1b.py's `edit()` pattern: every anchor asserts count == 1; support `--root`; `SENT = 'ROW NL6-C1c'`.
- Refuse unless `ROW NL6-C1b` is present in financial.mod, and refuse on a second run.
- Apply A2.4's financial.mod and financial.m edits and the coverage notes.
- Re-check the three names as substrings against `twin_model_object.json` in both directions.
- Scan new text for Check T's claim phrases.
- Print the pre-build joint counts.

Also required:
- `nl6_seam_stat.m`: a single-source function for Ŝ, FC and M(t), called by both `nl6_t0.m` and `nl6_c1c_controls.m`.
- `nl6_c1c_controls.m`: C-NL6-1..8, Ŝ_post, G_t, and the T = 400 arm.

**Chain:** NL_SNAP NL6C1cpre → Tier 0 (A2.1; STOP rules) → apply → pilot (judged by its log) → controls → mini (every arm) → C-W3c → phase battery. mod_sha1 changes.

### A2.6 Clauses
- Clauses 1, 2 and 3 are unchanged. Clause 3 still reads "The R8 block is not in force" (SPEC_NL6-C.md:177-178), and no entry in §1.-635..-645 changes it. The R8 and §1.-299 sentences were not pasted in this brief, so they are not reproduced here.
- Clauses 4 and 5 are restated as in A2.1.
- R110's ε and R109's comparator-free bands are DISCLOSURES; only D5 walls.
- P4b (biphasic pairs) is not restated here; the adjudicator reads `biphasic_legs.csv` at the battery.

Files:
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/specs/SPEC_NL6-C.md
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/nl6_t0.m
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/yen_seam_probe_report.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/yen_tail_probe_report.txt
- /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/nonlinear_scope_2026-09-26/apply_NL6C1b.py
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/financial.mod
- /Users/davidstephan/Documents/AUSPAC/dd_twin/blocks/financial.m
- /Users/davidstephan/Documents/AUSPAC/dd_twin/gates/pf_gates_twin_report.txt
- /Users/davidstephan/Documents/AUSPAC/dd_twin/probes/lr_probe.m

---

## Amendment 3 — verifier read (a) of Amendment 2 STOPPED on two lines (2026-09-27); resolved here BEFORE any C1c build
1. **A2.4 params/placeholders: "append" is replaced by "insert a NEW line".** Both anchors end in a `//` comment: financial.mod:303-305 (declaration) and :321-322 (placeholders). Appending at end-of-line would put the new text INSIDE the comment. At :303 that fails loud (an undeclared parameter); at :321 it fails **silent**, because financial.m's set_param_value masks it in the pilot. `apply_NL6C1c.py` therefore:
   - inserts `au_g_y au_nfa_rho0 au_nfa_carry` as a new line after the :305 continuation;
   - inserts `au_g_y = 0.75; au_nfa_rho0 = 0.98; au_nfa_carry = 1.0;` as a new line after :322;
   - **asserts that none of the inserted text lands on a line containing `//` before it**.
2. **A2.3's "max adverse share" column is STRUCK (not reproducible).** The verifier's own construction (an opposite-signed ρ0 = 0.9817455 component entering at Q96 as share s of E(M), read on the 50-q M→L1 window) reaches ρ̄ 0.99288 at s = 12.0 % for HH_COR (per-quarter form 9.5 %), IH 70 %, PQ_NM 66 %, N_MKT 85 % and IB_NM 98 %. The printed 3.3/19/18/23/27 % are not reproduced.
   - The statement "HH_COR's PASS is not predicted" stands on A2.3's own [A] ("I cannot bound this"), not on the table.
   - HH_COR's band [0.9890, 0.9950] stays as a disclosure. **D5 decides; a FAIL is REVERT.**
3. **(minor) A2.2's ΔNFA sign is REPORTED, not predicted.** ΔNFA/G and the sign at Q20/Q200 are measured disclosures; any miss (above G or negative) is disclosed and attributed to a named channel, never a kill. This is §1.-645 P8's lesson.
4. **(minor) P4b is pasted.** Today's `dd_twin/parity/biphasic_legs.csv` has exactly one pair with lobe ratio ≥ 0.95: `eps_ustar/cpi_inflation_qtr_pp`, ratio 0.9994, t1b_sign_ok 0, T1b-NEGL (CERT-NEGLIGIBLE). It is in the FRAGILE class, and the file itself belongs to the parity battery retired at §1.-580.
5. **(note) R8:** clause 3's status "not in force" for this battery is consistent with the register (R44 retired the R8 block with clause 3 for this battery).

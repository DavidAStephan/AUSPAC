<!-- model-sha1: 8c272d6b012ac495c2ea22320988279c78708cde | repo-head: 4117f0cb | flags:  | written: 2026-10-13, BEFORE any SP.C1 build ran on any tree -->
# PREREG SP.C1 — firms choose total hours; hours per worker cyclical; heads the residual (R212), the R0 stage

## §0 What is measured already
- **AU data** (`evidence/sp_c/sp_c0_hours_data.txt`, HP cycles, ex-2020/21):
  - hours per worker +0.33 on impact, peak correlation 1 quarter after output;
  - heads +0.24 on impact, peak 3 quarters after output;
  - GDP per hour +0.43 on impact (procyclical), −0.13 summed over 0..4.
- **Model history** (`evidence/sp_c/sp_c0_estimates.txt`, OLS, indicative):
  - total market hours error-correct at 0.123 (t 3.36), against heads at 0.064 (t 2.35), ex-2020/21;
  - the hours-per-worker equation `H = ρH(−1) + a·Y_GAP` (`evidence/sp_a/sp_a_hours_law.txt` spec 2) has a = 0.0900 (t 1.98), with the H(−1) coefficient 0.7215, ex-2020/21.
- **The record's hours equation** (0.70/0.50/0.10, hand-calibrated) is read by no equation (§1.-803).

## §1 The build (R0 stage; the forward regimes are C2, the battery C3)
1. **Market total hours become the PAC host.** `AU_L_MKT` (market heads × hours per worker, aggregate hours per worker applied to the market sector, disclosed):
   `diff(log(AU_L_MKT)) = au_ecm_pac_l·(AU_L_TARGET(−1) − log AU_L_MKT(−1)) + au_l_pac_L1·diff(log AU_L_MKT(−1)) + au_l_pac_L2·AU_DLN_L2 + au_l_pac_L3·AU_DLN_L2(−1) + pac_expectation(pac_l) + au_l_ygap_sr·AU_YHAT_NM_DEM + au_l_dy·diff(log AU_Q_NM) + res_AU_L_MKT`.
   - Target `AU_L_TARGET = AU_L_O + au_l_hat_w·AU_L_HAT`.
   - `AU_L_O = au_hrs_tar_const + au_hrs_scale·AU_LSTAR_MKT_L(−1) + res_AU_L_O`, with `AU_LSTAR_MKT_L = AU_NSTAR_MKT_L + AU_HRS_TR_L` and `AU_HRS_TR_L = AU_LSUP_L − AU_NSUP_L` (trend log hours per worker).
   - `AU_L_HAT` is the heads hat's law with the FULL cyclical requirement: the live leg is `AU_Y_GAP(−1)·au_l_hat_y + au_l_rw·AU_RW_L(−1)`, so θ_h leaves the target.
   - The whole family is renamed N→L: `pac_n`→`pac_l`, `pe_n_o`/`pe_n_hat`→`pe_l_o`/`pe_l_hat`, `h_pac_n_*`→`h_pac_l_*`, `au_ecm_pac_n`→`au_ecm_pac_l`, and so on.
2. **Hours per worker** (`supply.mod`): `AU_H_GAP = au_rho_h·H(−1) + au_alpha_h_y·AU_Y_GAP − au_lambda_h·(H(−1) − H_STAR(−1)) + res`, estimated in `supply.m` by OLS on the dd history ex-2020Q1–2021Q4 (one dummy per quarter, row LB1's device).
   - Adoption rule (R89): adopt a iff |t| ≥ 1.96; ρ is the H(−1) coefficient plus λ (λ stays 0.10, unidentified because H_STAR is zero on history, disclosed).
   - If a fails R89, the equation keeps a = 0 and the build STOPS for the principal, because 0.50 is rejected at t −8.8 and must not return.
3. **Heads become the residual** (`simulation/identities`): `AU_N_MKT = AU_L_MKT / exp(AU_HRS_TR_L + AU_H_GAP)`. AU_N, unemployment, compensation and GOS keep reading heads.
4. **New model objects:**
   - `AU_L_TOT = AU_N·exp(AU_HRS_TR_L + AU_H_GAP)` (total hours, all sectors);
   - `AU_YPH_L = log AU_YER − log AU_L_TOT` (GDP per hour);
   - scenario outputs `total_hours_pct` and `gdp_per_hour_pct`, with `hours_per_worker_gap_pct` now live.
5. **The hours host's speeds** come from the block's own PAC NLS on market hours.
   - Native EC speed adopted iff |t| ≥ 1.96 AND tested against the carried anchor (the heads host's 0.5034), with the t against that anchor reported.
   - Otherwise the heads host's values are carried over (EC 0.5034, L1 0.7980, dy 0.2314), disclosed.
   - L1 and dy: conditional NLS ex-2020/21 under R89.
   - L2, L3, ygap_sr and the hat's belief law: the heads host's ports, carried over and disclosed.
6. **No hours→income feedback** (wages stay per head; a separate decision).

## §2 The statistics (R0; the class arms eps_i and eps_g, impulses and belief partners from the record's class table)
- **C1 construction (STOP):**
  - pilot ALL PASS;
  - on history, max |log AU_L_MKT − log AU_N_MKT − AU_HRS_TR_L − AU_H_GAP| ≤ 1e-12;
  - in simulation (no-shock and both arms), the heads identity holds to 1e-10;
  - the hours host's estimates and the hours equation's estimates printed with t (vs 0 and vs the anchor).
- **P1 (purpose: the AU timing pattern), each a STOP if failed:**
  - (a) under eps_g and eps_i, the hours-per-worker response at Q1 has the sign of the output response at Q1;
  - (b) the market-heads response peaks LATER than the hours-per-worker response (peak quarter of |dN_MKT| > peak quarter of |dH| over Q1..Q20);
  - (c) GDP per hour is procyclical on impact: sign dYPH(Q1) = sign dYER(Q1).
  - **Control:** the record, with total hours computed from its reported (dead) hours equation; each statement is measured on the control and printed.
- **S1 (REPORTED, not predicted):**
  - C-Q1 (the no-shock path moves: GDP, heads, u, total hours, GDP per hour);
  - the R0 class cells for eps_i, eps_g, eps_s and eps_c (GDP, u, CPI);
  - the monetary u peak against SP.A's record (+0.0683);
  - recalibration and Check RC PASS.
- **Not in this stage:** the forward regimes (C2: PE_MCE_AU_L_MKT, the AU_L_HAT rewrite, W3d5/W3d6, the wedge probe) and the landing battery (C3). A C1 clone that passes is not landed.
- **Not predicted:** any magnitude, including whether the monetary u response rises or falls.

## §5 AMENDMENT v2 (2026-10-13, written after v1's T0 and BEFORE the v2 build ran; rulings R214 and R215, register §1.-806)

**v1 result** (`evidence/sp_c/sp_c1_t0_dev1.txt`, clone blob 99a366c5e533):
- C1 PASS: the heads identity holds to 8.9e-16.
- P1 FAILED: eps_i heads peak Q7 before hours Q9.
- The heads response oscillated: eps_g u −0.30 → +0.34 at Q10.
- C-Q1 no-shock u-gap −2.2 pp at Q8.
- Cause (`sp_c1_speeds_knob.txt`): R89 applied per coefficient mixed the hours fit's native EC (0.066) with the heads host's held lag (0.798), a pairing no fit produced.

**R214 (the principal, after a correction):** a speed SET comes from ONE fit. The native joint NLS on market total hours (EC 0.0661 t 2.09, L1 0.0750 t 2.11, dy 0.6730 t 3.75) is adopted as a set when every member passes R89; otherwise the heads host's whole set is carried.

**R215 (the principal), after the hours-per-worker re-specification Tier 0** (`sp_c1_hpw_specs.txt`):
- Ex-2020/21, no impact or dynamics term is identified (t 0.5–1.1); only the output-gap level is (0.09–0.12, t ≈ 2). The full-sample impact of 0.30 is a pandemic artefact.
- Keep the level hours equation (a 0.090, t 1.98).
- Adopt set C.
- **Drop P1(b)**, disclosed: in the model heads lead hours per worker, because the model's gap data do not identify the HP-data timing.

**v2 statistics** (everything else as §2):
- C1 as before.
- P1 = (a) and (c) under eps_g and eps_i.
- S1 REPORTED, with the R0 knob's set-C values as the Tier 0 reference: monetary u +0.165 @Q6, eps_g u −0.55, no-shock u −1.21 at Q8 before recalibration. These are not bars.
- Then recalibration with Check RC, and the no-shock and class cells re-read after recalibration.

## §6 STAGE C2 + the clone landing battery SPCC1 (2026-10-13, written BEFORE apply_SP_C2.py ran anywhere; R216 recorded in §1.-809)

**R216 (the principal):** v2's demand-shock overshoot (§1.-808) is ACCEPTED AND DISCLOSED.

**The C2 build (`apply_SP_C2.py`):**
- the forward live-target rewrite reads AU_L_HAT with the full requirement;
- W3d5/W3d6 (reported legs) and the wedge probe read the hours host;
- the forward scenario outputs gain total hours and GDP per hour, and the drawn residual is res_AU_L_MKT;
- the host's forward state PE_MCE_AU_L_MKT is generated by the generic parser.

**The battery** (`run_step_fast.sh SPCC1` in the clone, after one commit). Its KILL rules are the scoreboard's own:
- D0: no new failure (family rows under R96/R99);
- D1: every regime solves;
- D3: no new class-sign loss;
- D5: every PF wall (W2 on every PE state, including PE_MCE_AU_L_MKT; W3e with its controls).

**REPORTED, not walls:**
- D2 and D2′, and every unemployment cell;
- P1(a)(c) re-read in MCE and HY from the class table;
- the overshoot in each regime;
- the launch transient.

**Expected, and not a kill:** guards keyed on the old names (host roots, belief fidelity, coverage, claims, kappa comparator) fail in the guard sweep. Those are stage C3, with the paper.

**Not predicted:** any forward-regime magnitude or sign.

## §7 AMENDMENT v3 (2026-10-14, written after the v3 Tier 0 and BEFORE the v3 battery; register §1.-811)

**The build.**
- `apply_SP_C1v3.py`, on top of C1 v2 + C2: the hours host's growth leg reads diff(AU_Y_GAP) (supply-neutral), not diff(log(AU_Q_NM)).
- The set rule (R214) decides the speeds. The native joint fit with the new leg is EC 0.0910 (t 1.26), L1 0.2415 (t 2.01), dy 1.2525 (t 2.90). The set fails, so the heads host's set is carried: EC 0.5034, L1 0.7980, dy 0.2314, now on diff(AU_Y_GAP).

**Tier 0** (`evidence/sp_c/v3/`, clone, all three regimes in the class table, scored against the record's pins):
- eps_eff_bar policy rate / 10-year / RER and eps_pQ_nm dwellings: signs RESTORED.
- D3: 9 standing. The record's 7, plus eps_s unemployment in R0 and HY (−0.146 @Q16), ruled R59-immaterial by the scoreboard.
- D2: 23/24/20 (+0).
- The mini: the record's 13 standing rows only (the AU_M rows healed).
- P1 (a)(c) TRUE, and (b) TRUE in every arm.
- After recalibration: C-Q1 u at most −0.24 pp @Q4, ≈0 from Q8; Check RC PASS.
- Monetary u: R0 +0.065, MCE +0.134, HY +0.095.

**The battery** (`run_step_fast.sh SPCC2` in the clone) uses the §6 kill rules unchanged:
- D0 no new failure;
- D1;
- D3 no new loss (R59-immaterial rows are the scoreboard's own rule);
- D5 every PF wall, including the HY monetary exhibit that killed SPCC1.

REPORTED: D2/D2′, the unemployment cells, the overshoot, P1. **Not predicted:** the HY exhibit's verdict.

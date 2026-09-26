# SPEC NL5 fiscal cluster: rows NL5-D2 → NL5-D1 → NL5-D3 (ladder-analyst, 2026-09-26)

Record: NL1-A1 (620a886c6708). [S] = read in code or a report; [I] = inferred. Line numbers are the working tree's.
**Ruling numbering:** the analyst called its conditional ruling "R103". The external spec's dividend ruling took R103, so this one is
**R104**.

## Summary
1. **D2 is a specification fix, not only a precision fix.** A spending hump currently costs the government nothing cumulatively: on eps_g the
   record's cumulative balance ends in SURPLUS, `cum_B_G` +0.634 %GDPq at Q200 in R0 [S lr_neutrality_report.txt:896].
2. **The windfall netting stays exact under D1 and D3.** The resource twin runs the same linear time-varying system (the same dilution
   `AU_YEN(-1)/AU_YEN`, the same rate, interest on the resource stock). Households read `TAU_G_GAP − TAU_G_RES`, which is exactly the
   rule's output with zero resource revenue (proof §0.4; control C5).
3. **Pilot order is the structural obstacle.** AU_YEN, AU_SHE_G/IG, AU_GOS_M and AU_VN_M exist only after `build_sector_layer`
   (run_pilot.m:197), and consumption.m resets `dbase_updated` from the cold dbase.mat (consumption.m:45, :1263).
   - Fix: a **pre-fiscal layer pass**, running build_sector_layer twice with a lockstep assert (C3) that both passes are identical.
4. **Tier 0 is a hard gate.** A proportional debt rule has no integral action: a permanent nominal-share shift X parks the debt ratio at
   W* = X/0.2601 ≈ 3.85·X.
   - So a permanent relative-price drift on a temporary (LR3) arm can breach the `AU_W_G_GAP` LR3 wall, which N2.3 (§1.-475) ruled must not
     be widened.
   - eps_pibar_au already parks the CPI level at +0.165 % while the VA deflator returns (report :1122-1123).
   - If T0 predicts a breach → STOP → R104.

## §0 The object
**Units:**
- FRACTION of quarterly GDP: AU_B_G, AU_W_G_GAP, AU_W_G_RES, AU_TAU_G_GAP, AU_TAU_G_RES, and the new AU_B_G_RES.
- lr_probe prints 100·W as %GDP.
- AU_REV_RES_GAP is PERCENT and enters with a visible /100.
- Shares are FRACTION; rates are %/q with a visible /100.

**Live values:** g_y 0.55262, π_ss 0.625, i_ss 1.0491, tp_ss 0.3, w_G_ss −0.9, ρ1 0.1, ρ2 0.1, κ 0.25, a_y 0.05, α_bG_y 0.3, w_gc 0.20,
w_gi 0.04, χ_cit 0.011, χ_roy 0.009, au_pcom_norm 3.98497.

### 0.1 D2: the spending legs
- **Current** (fiscal.mod:561-562): `-w_gc*(diff(log(AU_G))-AU_G_QNM/100) - w_gi*(diff(log(AU_IG))-AU_G_QNM/100)`.
- **Why it is wrong:** a permanent level step x hits B_G for ONE quarter; a hump sums to −w_gc(log G_T − log G_0 − gT) → 0.
- **Exact:** `-(AU_SHE_G + AU_SHE_IG - au_she_gx0)`, using the exact nominal shares already in the model (joint:3263-3267). The base is
  launch-zero.
- The impact coefficient becomes SHE_G ≈ 0.23 instead of 0.20. It also removes B_G's read of the varexo AU_G_QNM (which jumps 0.75 → 0.553
  at launch).

### 0.2 D1: the debt accumulation
- **Current** (fiscal.mod:603): `W = exp(-(g_y+π_ss+PITAR_DEV)/100)*W(-1) + B_G`, with the interest leg `AU_I_G_GAP/100*(w_G_ss+W(-1))`.
- **Exact:** `w_t = w_{t-1}·D_t·(1+J_t/100) + pb_t`, with `D_t = YEN_{t-1}/YEN_t` and `J_t = i_ss+tp_ss+PITAR_DEV+I_G_GAP_t`. With the SS
  path subtracted (W = w − w_ss):
  - `W_t = (w_ss+W_{t-1})·D_t − w_ss·D_ss + B_G_t`
  - interest leg `(J_t/100)(w_ss+W_{t-1})D_t − (J_ss/100)·w_ss·D_ss`
- **No SS primary-balance parameter is needed.** A_ss = D_ss(1+J_ss/100) = 1.001626 (r−g ≈ +0.163 %/q).

### 0.3 The rule's roots
- `AU_TAU_G_GAP` is unchanged. Its reduced form is TAU = a·TAU(−1) + c·W(−1) + (ρ2/(1+ρ2))X, with a = 0.8182 and c 0.0227 (today) →
  0.0239 (exact).
- Today: A 0.988293, roots 0.892 ± 0.115i (modulus 0.8992, half-life 6.5 q, period 49 q).
- Exact: A 1.001626, modulus **0.9053** (half-life 7.0 q).
- Stable iff c > (1−a)(A−1), a margin of about 80×.
- **With κ = 0 the root is A = 1.0016, which is explosive.** κ now carries the stabilisation.
- W* = X/0.2601 (today X/0.2734). The block is regime-invariant.

### 0.4 D3: resource revenue and the exact netting
- **Current** (fiscal.mod:621-622): `100χ_cit(PCOM_L−norm) + 100χ_roy(PCOM_L(−1)−norm)`.
- **Exact:** `100·χ'_cit(GOS_M/YEN − s_g0) + 100·χ'_roy(VN_M(−1)/YEN(−1) − s_v0)`. CIT is on profits; royalties are ad valorem on value.
- **Coefficients:** χ' = χ/s_vn0 with s_vn0 = VN_M(T)/YEN(T). This assumes unit price pass-through, disclosed.
- **Launch constants:**
  - `s_g0 = GOS_M(T)/YEN(T) − s_vn0(PCOM_L(T)−norm)`
  - `s_v0 = VN_M(T−1)/YEN(T−1) − s_vn0(PCOM_L(T−1)−norm)`
  - so that REV_new(T) = REV_old(T).
- **Netting proof:**
  - The resource twin is B_R = REV/100 − TAU_R + (J/100)D·W_R(−1), W_R = D·W_R(−1) + B_R, TAU_R = (1−ρ1)TAU_R(−1) + ρ2 B_R + ρ1κW_R(−1).
  - N = T − R obeys the total system with REV ≡ 0, because the block is linear in (B, W, TAU) given the paths.
  - Transfers read TAU_G − TAU_G_RES, YH_INC_AGG cancels it, and β_ct = 0.
  - Today's leak (I_G_GAP·W_R(−1) in B_G but not in B_R) is closed.
- **New channel:** AU_P_QM_L carries the AUD, so eps_s now moves resource revenue.

### 0.5 Unchanged
- The rule coefficients (N2.3), w_G_ss, AU_TR_H_* and AU_TR_H_FISC.
- The sinks: B_F/B_H/B_N/W_F/W_H, YF_* (YF_G stays `I_G_GAP·w_G_ss`, now inconsistent with exact interest), CP_GAP, B_ROW (mixes exact
  B_G with growth-form B_H/B_F; C2/F1 scope), GOV_DEBT_RES.
- β_ct = 0. The calibration is held (R102). Production au_pac.mod is untouched.
- **No estimate reads these objects:** fiscal's dyn_ols fits only AU_FISC_TARGET and AU_G_O; consumption estimates on the cold dbase; no
  h-vector or PV literal carries a fiscal state. So R101(c) is met by deriving χ'.
- The sector panel ends 2026Q1 = e7t1 (C2 asserts it).

## §1 The change (D2 → mini; D1 → mini; D3 → mini; every anchor is a whole line, asserted once)
### Tier 0, before D2 (no model change): `nl5_t0.m`, R0
- **(a) History replay** of the SCC loop (fiscal.m:164-220) on the record's dbase_updated, under the old law, D2, D2+D1 and D2+D1+D3.
  Print the launch W, TAU, TAU_R, W_R and TR_H, and the max |Δ| over the window.
- **(b) Path replay.** On the record's R0 no-shock path, each LR3 arm, eps_g, eps_tot_perm and eps_wdr_perm: dump YEN, SHE_G, SHE_IG, GOS_M,
  VN_M, Y_GAP, I_G_GAP, the tax gaps and PCOM_L. Replay the fiscal SCC under old and new laws with the macro path held. Apply lr_probe's LR3
  verdict to W_G_GAP: tol = max(1e-3·peak, 0.05 %GDP), plus the settle test over the last 40 q.
- **STOP rule (registered now):** any LR3 W_G_GAP row predicted FAIL/MOVING, or |ΔSHE_GX(Q200)| on the baseline > 0.02 → STOP before
  building (R104).

### Pilot: the pre-fiscal layer pass (lands with D2)
- **`run_pilot.m`:**
  - Before `    fprintf('=== PILOT step 7g: fiscal block (§1.-75, the last §4 block) ===\n');` insert `setenv('DD_TWIN_LAYER_PASS','pre');` and
    `run_isolated(fullfile(root,'data','build_sector_layer.m'));`. `run_isolated` is a new 3-line function, `data/run_isolated.m`.
  - Before `run(fullfile(root, 'data', 'build_sector_layer.m'));` add `setenv('DD_TWIN_LAYER_PASS','final');`.
- **`build_sector_layer.m:26`:** `lawNMK = g('AU_Q_NMK_L');` becomes
  `if any(strcmp(dbase.name,'AU_Q_NMK_L')), lawNMK = g('AU_Q_NMK_L'); else, lawNMK = log(QNMK); fprintf('build_sector_layer: PRE-FISCAL PASS (NL5) -- AU_QADJ_NMK placeholder, the final pass overwrites\n'); end`.
  AU_Q_NMK_L is the only fiscal-written series it reads [I].
- **C3,** before `dbase.save`:
  - pass 'pre' saves AU_YEN, AU_SHE_G, AU_SHE_IG, AU_GOS_M and AU_VN_M to `data/nl5_prepass_layer.mat`;
  - pass 'final' asserts the same NaN pattern and max diff ≤ 1e-12·scale over the whole series, then deletes the file;
  - an empty pass prints "C3 skipped (standalone)".
- **Interaction with NL2-A3:** A3 makes `AU_Q_NMK_L` depend on the new exact levels sum, but build_sector_layer reads it only for the QADJ
  inversion; C3 still covers YEN/SHE/GOS/VN.

### D2
- **fiscal.mod:**
  - After `AU_PROP_HR   // ROW IG7c2 (register 1.-575): household property income at consumption prices (identities), and its trend -- foreign reads`
    add `AU_SHE_G AU_SHE_IG   // ROW NL5-D2: exact nominal spending shares (identities), foreign reads`.
  - Declare the parameter `au_she_gx0` after `au_prop_launch`. After `au_pcom_norm = 0.0;   // DECLARED NORMALISATION, set by fiscal.m from the data. See [S16].`
    add `au_she_gx0 = 0.0;   // DECLARED NORMALISATION (launch share), set by fiscal.m`.
  - :561-562 `  AU_B_G = - au_w_gc*(diff(log(AU_G)) - AU_G_QNM/100)` / `           - au_w_gi*(diff(log(AU_IG)) - AU_G_QNM/100)` become
    `  AU_B_G = - (AU_SHE_G + AU_SHE_IG - au_she_gx0)   // ROW NL5-D2: exact nominal spending share, launch-zero (FRACTION)`.
- **fiscal.m:**
  - After `E.AU_DLN_C = dbase.AU_DLN_C.data;`, load E.AU_SHE_G and E.AU_SHE_IG **after e7ok, never in e7in** (the :99-108 window-shift trap).
  - After :111, assert both are finite on [e7t0, e7t1], set `au_she_gx0 = SHE_G(e7t1)+SHE_IG(e7t1)`, and assert it landed.
  - :188-189 `    X = - pval('au_w_gc')*(dlnG  - gg) ...   % STEP G4: x100 removed, see fiscal.mod [S7]` / `        - pval('au_w_gi')*(dlnIG - gg) ...`
    become `    X = - (E.AU_SHE_G(t) + E.AU_SHE_IG(t) - pval('au_she_gx0')) ...   % ROW NL5-D2`.
  - Print au_she_gx0 in the report beside au_prop_launch (:882), for Check V.

### D1
- **fiscal.mod declarations:**
  - Var `AU_B_G_RES` after `AU_W_G_RES` (:86).
  - Foreign read `AU_YEN`.
  - Parameter `au_tp_ss` (placeholder 0.3; a cross-block duplicate at an equal value has au_i_ss as precedent).
- **fiscal.mod laws:**
  - :565 `           + AU_I_G_GAP/100*(au_w_G_ss + AU_W_G_GAP(-1))` becomes
    - `           + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*(au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN`
    - `           - (au_i_ss + au_tp_ss + AU_PITAR_DEV)/100*au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)`

    Mark comment :540-543 "exact in BOTH" `[superseded NL5-D1]`.
  - :603 `  AU_W_G_GAP = exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100)*AU_W_G_GAP(-1) + AU_B_G;   // ROW N3.1: nominal growth at the TARGET` becomes
    `  AU_W_G_GAP = (au_w_G_ss + AU_W_G_GAP(-1))*AU_YEN(-1)/AU_YEN - au_w_G_ss*exp(-(au_g_y + au_pi_ss + AU_PITAR_DEV)/100) + AU_B_G;   // ROW NL5-D1: exact ratio, ACTUAL nominal-GDP dilution, SS path subtracted`.
  - :634-637 (`  [name='AU_W_G_RES']` and its law) become:
    - `  [name='AU_B_G_RES']`
    - `  AU_B_G_RES = AU_REV_RES_GAP/100 - AU_TAU_G_RES + (au_i_ss + au_tp_ss + AU_PITAR_DEV + AU_I_G_GAP)/100*AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN;`
    - `  [name='AU_W_G_RES']`
    - `  AU_W_G_RES = AU_W_G_RES(-1)*AU_YEN(-1)/AU_YEN + AU_B_G_RES;   // ROW NL5-D1, R101(a)`
  - :641 `               + au_rho_stab_2*(-AU_TAU_G_RES + AU_REV_RES_GAP/100)` becomes `               + au_rho_stab_2*AU_B_G_RES`.
- **fiscal.m:**
  - e7map :48 `    'rho_cp','au_rho_cp'; 'phi_db','au_phi_db'; 'phi_df','au_phi_df' };` gains
    `; 'i_ss','au_i_ss'; 'tp_ss','au_tp_ss'` (ported at their FIRST reader, the ero trap).
  - Loop:
    - Load E.AU_YEN after e7ok and assert it is finite on [e7t0−1, e7t1].
    - `dil = E.AU_YEN(t-1)/E.AU_YEN(t); Jt = i_ss+tp_ss+iG(t); Jss = i_ss+tp_ss`.
    - :191 `        + iG(t)/100*(wGss + wG(t-1)) ...` becomes `        + Jt/100*(wGss + wG(t-1))*dil - Jss/100*wGss*ero ...`.
    - :198 `    wG(t) = ero*wG(t-1) + bG(t);` becomes `    wG(t) = (wGss + wG(t-1))*dil - wGss*ero + bG(t);   % NL5-D1`.
    - :201-202 (the tGr and wGr lines) become `Xr = rev(t)/100 + Jt/100*wGr(t-1)*dil; tGr(t) = ((1-r1)*tGr(t-1) + r2*Xr + r1*kap*wGr(t-1))/(1+r2); bGr(t) = Xr - tGr(t); wGr(t) = wGr(t-1)*dil + bGr(t);`.
    - Add bGr to Z() (:116), the p0 seeds (:159-160) and e7names (:237).
  - AU_PITAR_DEV ≡ 0 on history: assert it.
  - Cherrypick :1134 gains 'AU_B_G_RES' (RULE 15).
  - Add C8, and print au_tp_ss in STEP E PORTED.

### D3
- **fiscal.mod:**
  - Foreign reads `AU_GOS_M AU_VN_M`.
  - Parameters `au_chi_cit_gos au_chi_roy_vn au_gosm_y0 au_vnm_y0`, each with a placeholder.
  - :621-622 become `  AU_REV_RES_GAP = au_chi_cit_gos*100*(AU_GOS_M/AU_YEN - au_gosm_y0)` /
    `                 + au_chi_roy_vn*100*(AU_VN_M(-1)/AU_YEN(-1) - au_vnm_y0);   // ROW NL5-D3: x100 FRACTION->PERCENT, visible`.
- **fiscal.m:**
  - Load GOS_M and VN_M, derive s_vn0, χ', s_g0 and s_v0, then set and assert each.
  - :172-173: the rev(t) lines take the same form.
  - au_pcom_norm stays set (the launch constants read it). Update the prose at :881.
- **Probe switch `NL5_RES_OFF=1`:** zeroes χ' (on the D1 row, χ_cit_gdp and χ_roy_gdp instead), for C5.
- **Names:** checked against the live list in both directions, no collision. Run check_param_shadowing.py anyway.

### Lockstep list [S grep, json excluded]
| File | Action |
|---|---|
| fiscal.m :139-154 | `ero` comment: now D_ss only; amend the text |
| fiscal.m :245-263 | keep; the C1 message is hash-pinned at twin_claims_pin:228, so do not edit it |
| fiscal.m :222-232 and :397-433 | unaffected |
| supply.mod:197-200 | amend the comment: W now reads the continuous AU_YEN |
| lr_probe.m:555, :634-637 | amend the comments only; do not touch the hash-pinned line (twin_claims_pin:466) |
| coverage_map_pin :420, :429-431 | text becomes PARTIAL, "twin exact, production first-order" (a hand act, adjudicated) |
| coverage_inventory.csv, twin_model_object.json | regenerate |
| Check H | the backstop; no pin row added |
| unconditional_close.m:44 | held by R102; Check RC must report HELD |
| builders, build_dbase, parity | no fiscal name, no edit |
| mining.m:320, financial.m:645, prices.mod:1403, consumption.m:631-634, STANDING_CLAUSES:436 | prose, still true |

## §2 Predictions
- **P0 (T0):** the old-law replay reproduces the dbase fiscal history to ≤ 1e-10, the R0 paths to ≤ 1e-8, and the record's 24/24 LR3
  W_G_GAP PASS.
- **P1 (D2, eps_g R0):**
  - W_G_GAP turns NEGATIVE, trough −2.0 to −5.0 %GDP at Q6-Q15 (hand iteration ≈ −3.9 at Q9).
  - TAU_G trough −0.004 to −0.009 at Q8-14; TR_H_REAL_GAP trough −2.5 to −5.5 %.
  - cum_B_G(Q200) goes from +0.634 to negative.
  - HH_COR is 0.03-0.2 % below the record at Q10-30; the GDP Q1 peak moves < 0.02 pp.
  - Alternatives: an inert leg reproduces the record; a sign error gives a positive trough; a ×100 slip gives a solve failure. Control C6.
- **P2 (D2):** eps_g LR3 W_G_GAP PASS in all three regimes (≈ 0.005 %GDP). The AU_G/YER/HH_COR LR3 rows move < 0.003 %.
- **P3 (D1):**
  - The modulus goes 0.899 → 0.905 (C8), and the LR3 W_G_GAP rows scale by ≈ ×1.05 plus transients.
  - Tightest row: eps_pibar_au MCE settle 0.0385 → ≈ 0.040 of 0.05. LR4 W_G_GAP (REPORT) moves toward 0.
- **P4 (D3):** every non-fiscal path is identical to the D1 build to ≤ 1e-9 on every arm and the no-shock path. Only REV_RES, B_G, W_G_GAP,
  TAU_G, B_G_RES, W_G_RES, TAU_G_RES, GOV_DEBT_RES, CP_GAP, B_ROW and YF_H move. eps_s REV_RES becomes non-zero (C12).
- **P5:** the LR1/LR2 real walls stay EXACT. A relative-price shift reaches consumption only via TR (≤ 0.01 % on eps_eff_bar).
- **P6 (no-shock, held calibration):**
  - Launch W and TAU change through the history rebuild (T0(a) prints them).
  - Headline GDP |Δ| ≤ 0.1 %, u-gap ≤ 0.05 pp, terminal real gaps ≤ 0.01.
  - A2's closure finding is unreachable (no sector's supply changes).
- **P7:** pilot ALL PASS by the log; Check H PASS; mod_sha1 changes on every row.
- **D-lines at risk:**
  - D0 via the 24 W_G_GAP LR3 walls (eps_pibar_au named).
  - D3 eps_g: signs predicted unchanged.
  - The consumption SPLIT band is a warning.
  - D2′: check whether any cell carries a fiscal object.

## §3 Controls
- **C1:** the T0 old-law replay reproduces the record.
- **C2:** the fiscal window equals the record's, and e7t1 is the last finite AU_YER quarter.
- **C3:** the layer lockstep.
- **C4:** launch constants (D2: SHE_GX(T) = 0; D3: REV_new(T) = REV_old(T) to 1e-12, s_vn0 ∈ (0.02, 0.40)).
- **C5 (exact netting, D1/D3):** R0 on eps_tot_perm, eps_s and eps_wdr_perm with NL5_RES_OFF 0 vs 1. Non-fiscal paths and TAU_G_GAP−TAU_G_RES
  agree to ≤ 1e-9.
  - Negative control: a resource twin with constant ero and no interest must differ by > 1e-7.
- **C6 (D2 liveness):** eps_g R0 W_G_GAP min over Q1-20 ≤ −1.0 %GDP, and cum_B_G(Q200) < 0. The record fails this.
- **C7 (D1 liveness):** the new W history differs from the old-law replay by > 1e-6.
- **C8:** the rule's max|eig| < 1 from the compiled values; negative control κ = 0 gives > 1.
- **C11:** fiscal's estimated coefficients are byte-identical in parameter-values.inc.
- **C12 (D3 liveness):** eps_s peak |REV_RES| > 1e-4 pp under D3, and = 0 under D1.
- Check H `--negative` still fires.

## §4 Kill clauses
- **T0 STOP** → R104 before building.
- **1.** PILOT ABORTED or Check H FAIL → STOP.
- **2.** Mini: a new unpinned LR FAIL/MOVING, or any arm NOT SOLVED/ABSENT → REVERT.
  - Mini arms: all 15 (eps_c, eps_eff_bar, eps_g, eps_hours_bar, eps_i, eps_pQ_nm, eps_part_bar, eps_pibar_au, eps_pibar_perm, eps_pop_bar_B,
    eps_s, eps_tp, eps_ustar, eps_ustar_A, eps_wdr_perm).
- **3.** Phase battery (after D3): a new D0 outside R96/R99, a lost D3 sign, any D5 wall, a D2′ implausible cell, or LR1/LR2 not exact →
  REVERT the phase. Bands are warnings. The R8 block is not in force (BRIEF_COMMON; the retired parity battery).
- **4.** Any §3 control fails → STOP.
- **5.** Check H breaks an identity this row does not own → fix the construction, never the pin.

## §5 Decisions
- **None is needed to build if T0 passes.**
  - R101(a) covers the netting; interest on the resource stock is excluded from transfers because the exactness proof requires it.
  - R101(e) covers D3's launch constants.
  - D2's launch-zero share base is the only non-drifting base.
- **R104 (conditional on the T0 STOP):**
  - (a) D2 in volumes at launch relative prices, `-she_gx0·(real share/real share(T) − 1)`;
  - (b) keep nominal and rule on the wall's reading (a bar change that §1.-475 forbids);
  - (c) defer D3 while keeping D2 and D1.

  **Recommend (a) for D2 and (c) for D3 if D3 alone breaches.**
- **Disclosed:** the fiscal pseudo-history is a recursion from a 1993 zero, so its launch states change. D3 adds an FX channel to resource
  revenue.

# SPEC NL2-A3: the non-market output accumulator becomes an exact level (ladder-analyst, 2026-09-26)

Record: NL1-A1, 620a886c6708. Tags: [S] read in code, [I] inferred, [A] assumed and not found.

**What this spec is.**
- A single identity is replaced by an exact levels form. One new named level is added (`AU_C_RENT_K`); no new estimated parameter (the
  new `au_od_rent` is data-set).
- The farm-export leg is the only approximation left: 0.0037 on log Q_NMK per unit of farm-export log change, disclosed.
- No ruling is needed to build; §5 has three choices, each with a recommendation.
- After this row the linear dwelling-capital and resource-export proxy chain (`AU_K_DW_G`, `AU_K_DW_USE`, `AU_X_RES_USE`, `AU_XDD`)
  becomes reporting-only: its last live reader was this equation.

## §0 The object
**Today** [S] (`supply.mod:902-914`, joint `consumption_joint.mod:3111`):
- `AU_Q_NMK_DEM_L = AU_Q_NMK_DEM_L(-1) + Σ w_j n_j (dlog X_j − g_j/100)` plus three growth-proxy legs plus `w·g_y/100`.
- FRACTION; a de-drifted cumulant with no intrinsic base. History `supply.m:723-737`, cumsum with NaN set to 0.
- The three proxy legs are rent (`w_c·s_crent·(n_crent−n_cnr)·AU_K_DW_USE`), resource exports
  (`w_x·w_x_res·(n_xres−n_xoth)·AU_X_RES_USE`) and farm exports (`w_x·w_x_ag_val·(n_xag−n_xoth)·AU_X_AG_USE`).

**Only reader** [S]: `AU_YHAT_NMK_DEM = const + AU_Q_NMK_DEM_L − AU_QN_NMK_L·w` (joint:2952).
- Hence `AU_Q_NMK_L = (const + AU_Q_NMK_DEM_L)/w` (:2955).
- `AU_Q_NMK = exp(AU_Q_NMK_L + AU_QADJ_NMK)` (:3177) feeds `AU_Q_NM` (the residual), `AU_NLEAF_NMK`, `AU_Q_WEDGE` and `AU_VN_NMK`.

**Exact form.** S, the non-market IO-content sum in $bn:
- `S = n_cnr·(HH_COR − C_RK) + n_crent·C_RK·e^{χ·YDW} + n_ib·IB_NM + φ·IB_M + n_ih·IH + w_nm_g·G + n_gi·IG + n_xoth·X_NR + n_xres·X_RES`
- `AU_Q_NMK_DEM_L = w·log S`, so `Q_NMK = S·exp(const/w + QADJ_NMK)`.

**Rent level.** `C_RK = AU_C_RENT_K = AU_Q_DW·exp(−AU_YHAT_DW_GAP)/au_od_rent` is rent consumption at a zero dwelling gap:
ownership-of-dwellings output at the capital stock, converted to rent by `au_od_rent` = dw_c/s_crent_val = 0.8115
(`build_sector_layer.m:139-142`). With κ_qh = 1 this is `KH(−1)·e^{QADJ_DW}/od_rent`.

**Proof that the growth matches today's legs at production's shares.**
- Consumption: with `AU_DLN_C = dlog HH + χ·s·ΔYDW` (consumption.mod:849), the level form maps exactly onto today's leg with
  `AU_K_DW_USE ↔ (dlog C_RK − g) + χΔYDW`. The capital-growth gap becomes exact; timing is KH(−1), Q_DW's own law, a disclosed one-quarter
  shift.
- Exports: X = X_NR + X_RES (joint:2730), so `AU_X_RES_USE ↔ dlog X_RES − g`, the actual series.
- Investment: `n_ib·IB_NM + φ·IB_M` reproduces both mining-capex legs (n_ib = φ, so IB content is uniform).
- IH, G and IG match directly. Every g_j = g_y, so no de-drift is needed.
- Scale: S/Y at production's shares = 0.185583; plus the farm correction (−0.000683) it equals au_w_qn_nmk. So w·dlog S =
  0.99632 × today's increment (farm excluded).

**Farm exports**, the residual approximation: no farm-export level exists (`build_dbase.m:1209-1211`). Folded into X_NR at n_xoth; the
error is 0.0037 on log Q_NMK per unit of farm-export log change (a 10 % shock gives ~0.037 % of Q_NMK, ~0.007 % of GDP reallocated).

**Weights at launch** [I]: S/Y ≈ 0.1988. G 0.622 → 0.665 (×1.07); non-rent C 0.299 → 0.260 (×0.87); X_NR 0.049 → 0.046; X_RES
0.0047 → 0.0042; rent 0.00125 → 0.0011; IB, IH and IG roughly unchanged.

**Units and base.**
- All levels $bn; content coefficients dimensionless; YDW FRACTION; no percent bridge.
- `au_yhat_nmkdem_const` stays zero-mean on history (fiscal.m:632); its value changes but it is not pinned. It is the only coefficient
  minted on the object, and fiscal [D2] re-derives it (R101(c) met).

**Data.** `AU_X_RES` (BOP CVM, build_dbase:1212; its first quarter is checked by C-A3-4); `AU_Q_DW` (`data/sector_va_panel.csv`
q_dwellings); `au_od_rent` (`data/io_bridge_coefficients.csv`).

**Not changed:** `AU_DLN_C`, `AU_K_DW_USE`, `AU_X_RES_USE`, `AU_X_AG_USE` (still live in X_NR's law), `AU_C_RDEV`, `AU_DWS`, the forms of
`AU_YHAT_NMK_DEM` and `AU_Q_NMK_L`, the NMKS shock, the employment leaf, `AU_Q_NM_DEM_L` (and pf_gates W3d8). No ECM added; no h-vector
changed.

## §1 Edit list (every anchor verbatim; each occurs once)
**E1 `dd_twin/blocks/supply.mod`**
- (a) After the var-list line `AU_Q_NMK_DEM_L` (:126) insert `AU_C_RENT_K   // ROW NL2-A3: rent consumption at a zero dwelling gap, $bn (OD output at the capital stock / au_od_rent)`.
- (b) Anchor `AU_Q_M AU_Q_NMK AU_Q_AG AU_KM_L   // STAGE M3: sector output levels (identities) and mining capital (mining block), foreign reads` → `AU_Q_M AU_Q_NMK AU_Q_AG AU_Q_DW AU_KM_L   // STAGE M3: sector output levels (identities) and mining capital (mining block), foreign reads; ROW NL2-A3: AU_Q_DW, the rent base`.
- (c) After `AU_DLN_C   // M6 STAGE 7 STEP L2: production's dln_c, defined in consumption.mod` insert
  `AU_HH_COR   // ROW NL2-A3: RE-DECLARED -- the non-market content sum reads the consumption LEVEL (the STEP L2 removal above is superseded)`
  and `AU_X_NR AU_X_RES   // ROW NL2-A3: the export split (exports.mod), foreign reads`. Tag the comment at :215 `[superseded 2026-09-26, ROW NL2-A3]`.
- (d) Anchor `au_n_xoth au_n_xres au_n_xag au_w_qn_nmk au_n_gi` → `au_n_xoth au_n_xres au_n_xag au_w_qn_nmk au_n_gi au_od_rent`.
- (e) After `au_w_qn_nmk = 0.1849; au_n_gi = 0.019174845957;   // fiscal.mod:211's value; supply.m re-asserts it` insert `au_od_rent = 0.81;   // ROW NL2-A3 placeholder; supply.m SETS dw_c/s_crent_val from the IO bridge; build_sector_layer asserts it equals the identities value`.
- (f) Replace from `  [name='AU_Q_NMK_DEM_L']` through `    + au_w_qn_nmk*au_g_y/100;` (13 lines) with:
```
  [name='AU_C_RENT_K']
  AU_C_RENT_K = AU_Q_DW*exp(-AU_YHAT_DW_GAP)/au_od_rent;
  [name='AU_Q_NMK_DEM_L']
  AU_Q_NMK_DEM_L = au_w_qn_nmk*log( au_n_cnr*(AU_HH_COR - AU_C_RENT_K)
      + au_n_crent*AU_C_RENT_K*exp(au_chi_csup*AU_YHAT_DW_GAP)
      + au_n_ib*AU_IB_NM + au_phi_mcapex_nmk*AU_IB_M + au_n_ih*AU_IH
      + au_w_nm_g*AU_G + au_n_gi*AU_IG
      + au_n_xoth*AU_X_NR + au_n_xres*AU_X_RES );
```
  Rewrite the comment block at :853-901 (the §0 proof, the farm disclosure, and the dropped θ_dem_nmk leg: a level carries no increment
  for an error-correction term). Mark the fused-accumulator and capex text `[superseded]`.

**E2 `dd_twin/blocks/supply.m`**
- (a) Replace from `b82g = @(x) [NaN; diff(log(x))];` through the C5 assert (:723-743):
  - `au_od_rent` read from `../../data/io_bridge_coefficients.csv` (the build_sector_layer:140-142 regex, with the `dw_cnr == 0` assert).
  - `QDW` = panel q_dwellings/1000, aligned as build_sector_layer:16-21.
  - `C_RK = QDW.*exp(-YDW)/od_rent`, NaN outside the finite mask, written to `dbase.AU_C_RENT_K`.
  - `S` by the E1(f) formula; `dbase.AU_Q_NMK_DEM_L = w*log(S)`. **No NaN→0, no fill.**
  - Controls C-A3-1 and C-A3-2.
- (b) C4's message: IB content is uniform, `n_ib*IB_NM + φ*IB_M = n_ib*AU_IB`.
- (c) C2 and C3 code unchanged (they still pass). Their messages drop "ported UNWIRED"; C3 says a restore needs a partial-adjustment
  respecification.
- (d) Anchor `     'AU_Q_NMK_DEM_L', ...   % M6 STAGE 8b TRANCHE 2` → `     'AU_Q_NMK_DEM_L', 'AU_C_RENT_K', ...   % M6 STAGE 8b TRANCHE 2; ROW NL2-A3: RULE 15, the name in the list in the same edit`.
- (e) Report prose at :1007-1008, :1104, :1124-1138 and :1169 restated.

**E3 `dd_twin/blocks/fiscal.m`**: no numeric edit. The comment at :628-631 becomes "both are RAW log levels (×w); the constant carries
log(Q_NMK/S)". C-D4's message anchor `'The build-order deferral that keeps AU_Q_NMK_DEM_L PARTIAL is over: restore ' ...` (+2 lines) →
"a non-zero theta_dem_nmk needs a partial-adjustment respecification of AU_Q_NMK_L".

**E4 `fiscal.mod`**: prose comments at :200, :959-977 and :1024-1025.

**E5 `dd_twin/data/build_sector_layer.m`**: after `TP = [TP; {'au_od_rent', bw('dw_c')/bw('s_crent_val')}];` add C-A3-3a (supply's value
equals the identities value, relative < 1e-12). After the sector loop (:42) add C-A3-3b.

**E6 `dd_twin/aux/check_zero_lock.py`**: anchor `'AU_Q_NMK_DEM_L and disclosed at supply.mod:734-735 / fiscal.m:623-644. Guarded on '` →
`'AU_Q_NMK_DEM_L, now the exact LEVEL of the IO-content sum (ROW NL2-A3), which has no increment to carry it; see fiscal.m C-D4. Guarded on '`. The lock itself is unchanged.

**E7 Pins (hand acts after the pilot, never before the result):**
- `twin_claims_pin.txt:262,264,265,266`: re-adjudicate. 264 gets the new driver set; 265 retires.
- `coverage_map_pin.txt:282-283`: DDFORM (confirm the class exists); regenerate `coverage_inventory.csv`.
- +1 endo (structure and RDP counts). Run `check_unit_bridges.py` and `check_param_shadowing.py`.

**E8 Builders**: no source edit; re-run all three; C-A3-6.

**E9 Research tools before the build**: `nl_baseline_snap.m` V gains `AU_Q_NMK, AU_N_NMK, AU_YHAT_NM_DEM, AU_G, AU_KH, AU_X_RES`; re-save
the reference as `A1x`. Add a Tier 0 script `nl2_a3_t0.m` (the exact vs recorded log Q_NMK on the no-shock inputs, by leg).

## §2 Predictions
- **P1** Pilot ALL PASS; Check H with two new rows at machine zero.
- **P2** Launch: Q_NMK at launch = data; Q1 |Δlog Q_NMK| < 0.02 % and |ΔYER| < 0.005 %.
- **P3** Tier 0 no-shock: Q_NMK ~0.2 % LOWER at Q100-Q200 (range −0.8 … +0.1 %). The carrier is the rent-base leg (the record's linear
  K_DW_G gap cumulated at 1/(δ_h+g) ≈ 79). Other legs ≤ 0.1 %.
- **P4** No-shock model run, calibration held, R0 vs A1x:
  - Q_NMK moves by T0 × 0.5–1.5; AU_Q_NM moves the opposite way by (0.178/0.540) × that.
  - AU_YHAT_NM_DEM ≈ −0.19 × Δlog Q_NMK.
  - AU_N ≈ 0.0775 × Δlog Q_NMK, so the u-gap rises ≈ +0.015 pp and persists (A2's closure finding in miniature).
  - |ΔGDP| < 0.05 %. The terminal gaps probably open beyond 0.005.
  - Recalibrated (disclosure only): MUP ≈ +0.001, YUP < 0.001.
- **P5** Mini on eps_pop_bar_B, eps_eff_bar, eps_s, eps_pibar_perm, eps_g, eps_c, eps_i, eps_wdr_perm, eps_tp: 0 new unpinned failures.
  LR1/LR2 on AU_Q_NMK_L exact (within 1e-4 of the record); R96/R99 family rows no worse.
- **P6** Impact responses, R0: eps_g Q_NMK ×1.07 (±0.03), market GVA's impact falling by the same dollars; eps_c C leg ×0.87.
- **P7** Dwelling-supply arm: `AU_DLN_C`, `AU_HH_COR` and `AU_C_RDEV` paths equal the record's to 1e-10; at Q1
  Δ[C_RK(e^{χYDW}−1)] = ΔC_RDEV to 1e-10.
- **D-lines at risk:** D3 eps_g market-output sign (flips only if the impact G multiplier is below ≈ 0.52); D2′ monetary unemployment
  (small).

## §3 Controls
- **C-A3-1** `AU_Q_NMK_DEM_L == w*log(S)` to 1e-12; NaN pattern = the union of inputs; ≥ 100 finite quarters; finite at the last quarter.
  Power arms: n_crent := n_cnr must differ by > 1e-6; X_NR↔X_RES swapped must differ by > 1e-6.
- **C-A3-2** synthetic levels at production's shares: w·Δlog S = 0.99632 × today's increment (farm excluded) to 1e-9 relative;
  |S_p − 0.000683 − au_w_qn_nmk| < 1e-6.
- **C-A3-3** (a) supply's `au_od_rent` = the identities value; (b) `AU_C_RENT_K` identity over all quarters (1e-12), with the exp(+YDW)
  power arm required to exceed 1e-6.
- **C-A3-4** fiscal [D2] window ≥ 100 quarters.
- **C-A3-5** existing controls retained with unchanged verdicts.
- **C-A3-6** post-build grep of each generated joint .mod.
- **C-A3-7** Check H.

## §4 Kill clauses
1. PILOT ABORTED or Check H FAIL → STOP (fix the construction, never the pin).
2. A new unpinned LR FAIL/MOVING, or LR1/LR2 not exact → REVERT.
3. Phase battery: a new D0 failure outside R96/R99, a lost D3 sign (eps_g market sign named), a D5 wall, a D2′ implausible cell → REVERT.
   The retired R8 block is not in force.
4. Any §3 control fails, or a power arm passes → STOP.
5. Q1 |Δlog Q_NMK| > 0.05 % or |ΔYER(Q1)| > 0.01 % → STOP. A recalibration move beyond |ΔYUP| 0.001, |ΔMUP| 0.001 or NADD 10 % → FLAG
   to the principal before landing.

## §5 Choices (none blocks the build)
1. **Farm exports:** keep them inside X_NR and disclose 0.0037 (recommended), rather than a level θ·Q_AG imposing a production IO ratio.
2. **Demand-driven rent:** keep the sum booking rent on the full YDW (today's form); the difference against GDP(E)'s shock-only
   `AU_C_RDEV` is 0.0013 per unit of gap.
3. **The now reporting-only linear chain:** keep it and disclose; retiring it is a separate row.

## §6 Verifier read (a): STOP on two lines, amended here BEFORE any build (no result exists yet)
1. **C-A3-2 restated.** The finite-difference form could not reach 1e-9: log Σ s_j e^{γ_j} − Σ s_j γ_j ≈ ½Var_s(γ), so the error is O(γ), and
   a common γ tests no weight.
   - **New C-A3-2 (exact, analytic):** at production's shares, for each leg j, the per-leg derivative `w·a_j·X_j/S` must equal
     `0.99632·w_j·n_j` to 1e-12 relative, where a_j is the leg's content coefficient in S.
   - The scale half is unchanged: |S_p − 0.000683 − au_w_qn_nmk| < 1e-6. The verifier recomputed −6.0e-14.
   - **Power arm:** swap two legs' coefficients; the check must fail by > 1e-6.
2. **P7 restricted.** Only Q1 is exact: Δ[C_RK(e^{χYDW}−1)] = ΔC_RDEV at Q1 to 1e-10 (the verifier derived it with χ_csup = 1 and
   AU_DWS(1) = e). From Q2 on, Q_NMK feeds back through the AU_Q_NM residual → AU_YHAT_NM_DEM → AU_YHAT_DW_GAP (supply.mod:1269) →
   AU_DLN_C, and through employment and income → AU_HH_COR.
   - For Q2+ the AU_DLN_C, AU_HH_COR and AU_C_RDEV paths are a DISCLOSURE (max |Δ| printed), not a bar. The general-equilibrium size is
     governed by P4.
3. **Non-blocking notes.**
   - "Its last live reader" is reworded transitively. AU_K_DW_USE and AU_X_RES_USE are still read by AU_Q_NM_DEM_L → the three tilts →
     *_REP (read by nothing); Check T tests any comment saying so.
   - Stale prose to update in the same edit: supply.m:715-722, the fiscal.m:1110 report line, coverage_map_pin.txt:578, and
     param_shadow_pin.txt:59 (line references; re-adjudicated as a hand act).
4. **Verified PASS:**
   - all 11 anchors occur exactly once;
   - the §0 proof (every g_j = 0.75 compiled; n_ib = φ_mcapex_nmk);
   - C_RK matches the AU_Q_DW and AU_C_RDEV laws;
   - the only reader is fiscal.mod:1030;
   - Check H auto-discovers the new rows;
   - the cross-block var/varexo declarations have precedent (aggregate.m:236-251 dedups; au_od_rent is tolerated at ≤ 1e-10 by
     aggregate.m:208);
   - the history inputs exist at step 4c.

   **Status: buildable after NL3-B1**, with the amended controls.

# SPEC_NL3-B1: the exact unemployment gap (ladder-analyst, 2026-09-26)

Record: NL1-A1, build 620a886c6708. The R102 calibration hold is in force. The phase is NL3, which has one row, so this row's battery is
the NL3 battery.
Marks: [S] = read in code at the cited file:line; [I] = inferred; [A] = assumed absent, and the builder must verify.

## §0 The object
**Current form** [S]:
- `dd_twin/blocks/supply.mod:707`: `AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;`
- The generated counterpart is `consumption_joint.mod:2985`. The builders carry no text anchored on this line.
- The history is built at `dd_twin/data/build_dbase.m:561` with the same linear form.

**Exact form.** The trend side is already exact: `AU_NSTAR_L = AU_NSUP_L + log(1 - AU_UBAR_EFF/100)` (supply.mod:521) [S]. Keeping
production's behavioural φ_lfp = 0.5 (asserted, supply.m:233):
`AU_U_GAP = 100*(1 - AU_UBAR_EFF/100)*(1 - exp(AU_N_LEVEL - au_phi_lfp*AU_LFP_GAP)) + res_AU_U_GAP`

**Units and properties:**
- PERCENT for the gap and u*, FRACTION for N_LEVEL and LFP_GAP. Two visible bridges: `AU_UBAR_EFF/100` and the outer `100*`.
- The steady state is 0 in both forms, and the sign is identical.
- To first order the exact form equals (1−u*/100)·linear: a 4–9 % slope correction, not curvature.

**History:** `AU_UBAR_EFF == AU_UBAR` on history, to 1e-12 (supply.m U2, :1052) [S]. `res_AU_U_GAP` stays and must invert to about 0 on
history.

**What reads `AU_U_GAP`** (joint model) [S]:
- the Taylor rule :2211;
- `AU_PV_U` :2706, `AU_YH_RATIO` :2163, `AU_TR_H_REAL_GAP` :2910, `AU_PQ_HAT` :2541, `AU_LFP_GAP` :3069, `AU_U` :2988;
- 14 h-slots `h_pac_*_var_AU_U_GAP_lag_1`;
- the belief-core perceived law (`belief_core_eqns.inc:84`), a different equation that is not touched.
The employment target `AU_N_HAT` does not read the u-gap (it reads `AU_Y_GAP` and `AU_RW_L`); the u-gap reaches it only through NADD,
which is held by R102.

**Where each u-gap coefficient comes from.** Production `au_pac.mod` is unchanged and keeps its linear u_gap as the feature reference.
- `au_taylor_u_r`: PORTED, unidentified (native t ≈ −1.0); R98(f). The native OLS is a comparator; it re-runs, and R89 adopts it only if
  |t| ≥ 1.96.
- `au_taylor_rho` and `au_taylor_pi_r`: R89 conditional OLS on `i_gap − u_fix·u_gap(−1)`. Re-estimated by the chain.
- `AU_PV_U` joint form `(1−β_w)·U(−1)/100`: β_w ported; the history is regenerated from `dbase.AU_U_GAP` (wages.m:505-510).
- wages.mod's 14 `pv_u_gap` literals: production-minted, block-only; C5b compares them to production.
- `au_w_pac_L1`: R89 OLS (E1-w); it reads the literal-form `AU_PV_U` (wages.m:182). Re-estimated.
- `au_n_pac_L1`, `au_n_dy`, `au_ih_pac_L1`: R89 NLS; they carry tiny u-gap h-loadings. Re-estimated.
- `au_pq_hat_u`, `a_yh_u`, `au_alpha_tr_u`, `au_alpha_lfp_u`, `au_rho_lfp`: PORTED. Their histories are iterated from `dbase.AU_U_GAP`
  and follow automatically.
- The belief core: generated from production's compiled parameters; unchanged.
- The h-vectors: minted from companion coefficients and host speeds (data-free given the speeds; `check_belief_fidelity.py:199-202`).
  They move only through the R89 host speeds.
- The O-target constants refit automatically. YUP/NADD/MUP are HELD (R102).

**Treatment:**
- Ported coefficients port at face value: production defines them per pp of unemployment gap, so nothing is rescaled by 1/(1−u*).
- R101(c)'s obligation is met by re-running the chain on the rebuilt history.
- **Check B does not break.** The LIVE blocks (c, pQ_nm, ib_m) have ported speeds and targets that do not read the u-gap, so their h
  should come back byte-identical. Only the DORMANT blocks (n_nm, ih) can move, and Check B does not ratchet those.
- Not changed: production, φ_lfp, the perceived laws (incl. `AU_BS_U_GAP`), `UGAPl` (the observed-data gap in `detrend_cyc`).
- **No launch constant:** a gap has no level normalisation. At Q1 the u-gap is re-measured (NL0: −0.3198 becomes −0.3067); this is a change
  of definition, not a jump in any level.

## §1 Edit list (each anchor must occur exactly once)
- **E1 `dd_twin/blocks/supply.mod`**
  - Anchor `  AU_U_GAP = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP ) + res_AU_U_GAP;` becomes the exact form, with a comment line.
  - Prose :659 `  // ⛔ UNITS — ONE VISIBLE 100x, AND IT IS THE ONLY BRIDGE IN THIS EQUATION.` → "TWO VISIBLE BRIDGES SINCE ROW NL3-B1…".
  - Prose :509 `  // ⭑ ONE PLACE FOR THE CONCEPT. The NAIRU is read in THREE equations below; three separate` → "…FOUR equations below (ROW NL3-B1:
    AU_U_GAP); separate".
  - No claim phrases ("feeds nothing", "reads only"), so Check TT stays clean.
- **E2 `dd_twin/data/build_dbase.m:561`**
  - Anchor `AU_U_GAP     = 100*( -AU_N_LEVEL + au_phi_lfp*AU_LFP_GAP );    % au_pac.mod:2684; PERCENT` becomes:
    - a local `ugap_lin_ctl` (the linear form, controls only, never saved);
    - the exact `AU_U_GAP` using `AU_UBAR`;
    - the C-NaN assert (finite range unchanged);
    - a print of max|d| and the sd ratio.
  - Confirm `ugap_lin_ctl` is not in the save lists.
- **E3 `build_dbase.m:709` (control C-IB).** After the anchor `[~, ibase] = min(abs(AU_U_GAP(cand)));  ibase = cand(ibase);`, add the
  linear-form base quarter and assert it equals the exact one (a moved CES base quarter STOPS the row).
- **E4 `supply.m:252` (C1 arm A).**
  - Anchor `idty  = 100*( -dbase.AU_N_LEVEL.data(c1ok) + pval('au_phi_lfp')*dbase.AU_LFP_GAP.data(c1ok) );` → the exact identity (using
    `AU_UBAR`), plus `idlin`, the retired linear identity.
  - Before `assert(std(c1_B) > 100*std(c1_A) && std(c1_B) > 0.05, ...` insert arm L: the history against the RETIRED linear law must FAIL
    by more than 0.1 pp.
- **E5 `supply.m:1078` (U4).** Anchor
  `assert(count(sk_code, 'log(1 - AU_UBAR/100)') == 0 && count(sk_code, 'AU_U = AU_UBAR + AU_U_GAP') == 0, ...` → also no bare
  `(1 - AU_UBAR/100)`, and the exact u-gap line appears exactly once; the message lines are updated (four consumers).
- **E6 `supply.m:325`.** A report line after the anchor.
- **E7 `dd_twin/parity/phase_attribution.m:499-502`** (retired from the battery, runnable by hand): an exact two-run split (secant slope)
  replaces the linear a/b/c split, with a new NAIRU-scale leg c.
- **Checked unchanged** [S]: `policy.m`; `wages.m` C1–C6, C5b, C-EQ; `fiscal.m:398/411`; `consumption.m:277`; `prices.m:218`;
  `pilot_gate.m` WALL 1; `check_identity_histories.py`; `pf_uref_twin.m`; `build_joint_mce.m:325-341`; `pf_solve_twin.m:304-308`;
  `lr_probe.m`; `check_unit_bridges.py`; `check_twin_structure.py`; `check_minted_loadings.py`; `nc_m3c_control.py`; the cherrypick
  lists. No new parameter.
- **Evidence:** before the pilot, snapshot `simulation/estimation/*/parameter-values.inc` and the six `*_block_report.txt` files into
  `evidence_B1/pre/`.

## §2 Predictions
- **Pilot:**
  - ALL PASS: C1-A < 1e-10; arm L ≈ 0.285 pp; C-IB equal; U4 passes; Check H PASS.
  - Policy native u_r t within −1.0 ± 0.15, so **no R89 adoption**; ρ and π move by less than 2e-3 and stay ESTIMATED.
  - No R89 flips (at risk: au_n_dy t 3.77, π t 2.64). A flip is disclosed, not a kill.
  - h: c, pQ_nm, ib_m and bi byte-identical; n and ih within 1e-3 relative. mod_sha1 changes.
- **Mini:** `MINI_ARMS=eps_pop_bar_B,eps_eff_bar,eps_s,eps_pibar_perm,eps_ustar_A,eps_ustar,eps_part_bar,eps_g,eps_i`. Prediction: 0 new
  unpinned FAIL/MOVING. The u-gap terminal deviations shrink by ~0.96; LR1/LR2 rows change by less than 1e-3. A2's slow mode is not
  triggered.
- **Class-table u-gap legs (~4 % smaller)**, R0 / MCE / HY:
  - eps_g −0.635/−0.594/−0.630 → −0.612/−0.571/−0.607 (±0.008);
  - eps_i +0.308/+0.154/+0.360 → +0.293/+0.147/+0.344;
  - eps_s +0.491 → ~+0.471.
  - No band-status or D2 change. GDP peaks move by less than 0.5 % relative. The Okun ratio falls 4.0–4.8 % in every arm and regime.
- **No-shock forecast (calibration held; `nl_baseline_snap` B1 vs A1):**
  - U_GAP Q1 +0.0131 ± 0.003 pp; max|Δ| ≤ 0.04 pp; Q200 |Δ| ≤ 0.005.
  - YER and N |Δ| ≤ 0.02 % (≤ 1e-3 % at Q1); Y_GAP |Δ| ≤ 0.002; the policy rate ≤ ~3 bp lower.
  - A dry recalibration should move YUP/NADD/MUP each by at most 5e-4; a move above 1e-3 is flagged before landing.
- **D-lines at risk:**
  - D3 only at near-zero cancellation cells: eps_tot_perm MCE u-gap −0.062 @Q160 BOUNDARY; eps_wdr u-gap −0.035..−0.043; eps_eff_bar MCE
    +0.058.
  - D0: none new. D1/D2′/D5: no new risk.

## §3 Controls
1. C1-A (exact law < 1e-10).
2. C1-L (the history violates the linear law by more than 0.1 pp).
3. C1-B.
4. C-NaN.
5. C-IB.
6. U4/U2.
7. Check H.
8. pilot_gate WALL 1.
9. **C-H:** a diff of h-lines against `evidence_B1/pre` (LIVE blocks byte-identical; n and ih within 1e-3 relative).
10. **C-LIVE:** eps_g R0 u-gap Q1 −0.549 ± 0.005.
11. **C-TAYLOR:** the eps_g R0 policy-rate leg moves by the u_r·Δu sign.
12. **C-Q1:** N and YER at Q1 within 1e-3 % in the snapshot.

## §4 Kill clauses
- **K1** PILOT ABORTED, or C1-A/L/B, C-NaN, C-IB or U4 fails → REVERT or STOP (C-IB → §5(a)).
- **K2** Check H fails → fix the construction, never the pin.
- **K3** a new unpinned LR FAIL/MOVING in the mini → REVERT.
- **K4** the NL3 battery: a new D0 failure outside R96/R99, a lost D3 sign, any D5 wall, a D2′ implausible cell, or LR1/LR2 not exact →
  REVERT.
- **K5** C-H fails on a LIVE block, or C-LIVE or C-TAYLOR fails → STOP. R89 flips are disclosed, not killed. Bands are warnings.
- The retired parity clause 3 (R8) is not in force.
- **Hand acts after the battery:** re-pins, twin IRF pins (U/TT), parity re-freeze, the RDP-H table.

## §5 Decisions
- **(a)** Only if C-IB fires: should the CES base quarter follow the exact gap? Recommend yes, as its own row; this row stops.
- **(b)** An interpretation, not a ruling: ported u-gap coefficients stay per pp on the exact gap, so every slack channel is ~4 % weaker per
  unit of employment gap than in production. This is disclosed; it is not tuning. A 1/(1−u*) rescale would need a new ruling.
- **(c)** Pre-existing, out of scope: the E1-w OLS estimates the wage lag on the belief-literal `AU_PV_U` while the joint model runs the
  ECB-MC form; the estimation and the live law read different slack objects.

## §6 Verifier read (a): PASS with six amendments, folded into `apply_NL3B1.py`
1. **Hand-run probes that will FAIL once this lands** (outside the pilot and battery; disclosed, not edited): `probes/p38_twin_ugap_probe.m:399-405`
   (the T-L1 linear flag) and `probes/n22j_supply_split.m:24` (IDENT-U). `pf_gates_twin.m:299` quotes the linear form in a comment
   (W3d5 is reported, not walled); it is prose only and left.
2. `build_dbase.m:550` "THE 100x IS HERE ... THE ONLY ONE" is marked `[superseded]` by the apply script.
3. `coverage_map_pin.txt:324` (u_gap PORT, "term for term ... one visible 100x") **stays PORT**: the concept is still production's
   accounting identity, now evaluated exactly. Demoting it would fail Check Coverage S3's PORT ratchet for a change that ports *more* of
   production's definition. Its prose will be re-adjudicated with the other pins as a hand act.
4. E6 and E7 now carry verbatim anchors (E6: the `ln_n_level = ln_N - ln_N_star` report line; E7: the a/c/b block, the second `eqtxt` and
   `tab`). Each was counted once.
5. §0 correction: the joint model has **13** unique `h_pac_*_var_AU_U_GAP_lag_1` slots, not 14.
6. §0 correction: `au_pq_pac_L1` (prices.m:2028-2031, ROW E1-pq) re-runs a conditional NLS that reaches AU_U_GAP; today it is NOT adopted
   (t 0.81). **Governing clause if it crosses 1.96: K5 (STOP)**. A LIVE-block h move is outside this row's predicted envelope, so it is
   diagnosed before landing. "R89 flips are disclosed" applies to DORMANT blocks only.

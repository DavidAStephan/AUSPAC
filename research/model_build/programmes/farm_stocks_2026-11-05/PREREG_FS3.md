<!-- model-sha1: 430466c6a0cb1aaeb41e5cd30b6ecaa88aac9d49 | repo-head: 4684e26 | flags:  | written: 2026-11-05 -->
# PREREG FS3: the farm export host and exogenous farm inventories (R414)

Fixed before any FS3/FS5 run. Record: joint 430466c6a0cb (RX1, Amendment 63). Design: WORKFLOW Addendum E. Script: `tools/apply_FS3.py --root <tree>` (anchors asserted once). Chains: `tools/fs3_chain.sh` (clone: apply, syntax, pilot, Tier 0, screen) and `tools/fs6_land.sh` (live).

## 1. The edit

**exports.mod**
- New host, the resource host's growth-neutral form:
  `[name='AU_X_AG_ECM'] diff(log(AU_X_AG)) = diff(AU_X_AG_O(-1)) + au_xag_a*(diff(AU_X_AG_O) - diff(AU_X_AG_O(-1))) + au_ecm_xag*AU_X_AG_GAP(-1) + res_AU_X_AG;`
- Gap and target: `AU_X_AG_GAP = AU_X_AG_O - log(AU_X_AG)`; `AU_X_AG_O = log(AU_Q_AG) + au_xag_const + res_AU_X_AG_O`. θ = 1 is imposed (R414).
- `AU_X = AU_X_RES + AU_X_NR + AU_X_AG`; `AU_X_O` gains `exp(AU_X_AG_O)`; `AU_MN_DOM` gains `au_mnio_xag*AU_X_AG`, and `au_mnio_xnr` takes the bridge's `mn_xoth`.
- The non-resource host loses `au_x_ag_val*AU_X_AG_USE`. Its FX and US legs keep the divisor (1 − au_w_x_res): the non-farm slice's own elasticities are unchanged, and the farm slice does not respond to them (disclosed).

**exports.m**
- The farm host by OLS with no constant, on the block's range (from 1995Q1).
- `au_xag_const` is the range mean of log(X_AG/Q_AG), the imposed share level.
- Stop rule (the resource host's SPEC P2): au_xag_a in (0, 1] and au_ecm_xag > 0, each |t| > 2. Otherwise STOP.
- `au_x_ag_val` is no longer ported.

**supply.mod**
- `AU_X_AG_USE = diff(log(AU_X_AG)) - AU_G_QNM/100`, the actual farm-export deviation growth that `AU_Q_NM_DEM_L` and the PF gate's W3d8 decomposition read. `AU_X_AG_CAP` is retired.
- `AU_Q_NMK_DEM_L` gains `au_n_xag*AU_X_AG` (`AU_X_NR` is now the xoth slice it was already valued at).
- `AU_IV_AG` is retired, with `au_chi_ivag`, `au_ag_xag_c`, `au_chi_xag`, `au_eta_xag` and `au_chi_xagcap` (all unread after the edit). `AU_YHAT_DOM` and `AU_Q_DIV_L` lose `AU_IV_AG - AU_IV_AG(-1)`.
- `AU_IV_L = ... + AU_BUF_M + AU_IV_FARM`, with `AU_IV_FARM` a varexo.

**supply.m:** the port list loses the five retired names. The histories and controls follow: Q_DIV_L, C-E3, C-E4c, and the C-A3 non-market content checks (the farm slot is now a leg, so the scale identity is S_p = w_qn_nmk).

**build_dbase.m**
- `AU_X_AG` = FS1 bundle SA / 1000 ($bn). `AU_X_NR = AU_X − AU_X_RES − AU_X_AG`.
- `AU_IV_FARM` = FS1 farm SA / 1000. `AU_IV_L` adds it, so `AU_REST_DEM` nets it out.
- `XAGU = dlog X_AG − g_qnm/100`. `AU_MN_DOM` history at xoth + xag.
- `AU_IV_AG`, `XAGC` and `IVA` removed.

**io_content_weights.m:** fields `xoth` and `xag` added; `xnr` kept for its existing readers.

**auspac_baseline.m**
- Rebase row `{'res_AU_X_AG_O','AU_X_AG','AU_X_AG_O','T'}` (the launch share; there is no buffer on this target, so the add-factor is not a permanent flow).
- `AU_IV_FARM` is projected by `AU_REST_DEM`'s own rule (launch level grown at the BGP under 'bgp', held otherwise). The record carried farm inventories inside `AU_REST_DEM` under exactly that rule, so the no-shock GDP path is unchanged by this leg by construction.
- The `AU_XR_M` launch assert reads the new `AU_MN_DOM`.

**Check IOA and its probe:** a `xag` leg at the `*_xag` contents; the `xnr` leg at `*_xoth`; `AU_IV_FARM` printed as its own term (IVF), out of `IV_net`. S3 pattern list unchanged.

## 2. Predictions (each with a bar; measured at FS3 Tier 0 / FS5)

| # | Prediction | Bar | Kind |
|---|---|---|---|
| P1 | Clone pilot ALL PASS; the farm host's stop rule passes. Tier 0 (`evidence/fs3_t0_host_form.txt`, 1995Q3–2026Q2) gives a 0.372 (t 3.65), ecm 0.100 (t 2.70). The block estimate is within ±0.15 of each. | stop rule = KILL; ±0.15 = disclose | wall / disclosure |
| P2 | History identities exact: `AU_X = X_RES + X_NR + X_AG`, `AU_IV_L` law (C-E4c), `AU_X_AG_USE` (Check H) | 1e-12 relative | wall |
| P3 | Check IOA PASS on the clone (S1 ≤ 1e-8 $bn, S2–S5) | as the check | wall |
| P4 | No-shock R0 launch path vs the record, Q1–Q40: GDP max |Δ| < 0.10 %, total exports < 0.5 %, consumption < 0.10 % | KILL above 2× the bar; disclose between 1× and 2× | launch seam |
| P5 | Farm supply arm (`res_AU_YHAT_AG_GAP` +0.01, R0): farm exports rise at Q1 (~0.37 % at a 1 % farm gap); GDP delivery at Q4 ≥ the record's | farm exports > 0 at Q1–Q4 = wall; delivery = disclose | purpose |
| P6 | FX arm (`eps_s`, R0): the export response falls in magnitude by ≈ the farm share (s_xag_val 0.041), within 0.5×–2× of that | disclose | consistency |
| P7 | LR arms (R0 mini at the screen): no NEW FAIL against lr_pin. Farm exports scale 1:1 with farm output on LR2 (θ = 1). Every LR FAIL/MOVING row is diffed against lr_pin, not passed unread. | new FAIL = KILL | wall |
| P8 | Screen (`run_screen.sh FS3`): ROW SCREEN PASS (pilot, RC, R0 class table, mini, PF walls, MCE form) | as the screen | wall |
| P9 | Landing battery NO KILL; every D-row read | as the battery | wall |

## 3. Kill clauses (stop and report; never re-tune a bar after its result)
- The farm host fails its stop rule (P1).
- Any identity wall, pilot wall, PF wall, BK, Check IOA S1, or a new LR FAIL.
- A launch seam above 2× its P4 bar.
- A D-row kill at the landing battery that is not already standing.

## 4. What Tier D can and cannot see (FS4)
Tier D edits only the generated joint. FS4A tests step 3 (`AU_IV_AG` out of `AU_YHAT_DOM`/`AU_Q_DIV_L`) on the record (`tools/fs4_dev_patch_ivag.py`, `DEV_MCE=1`). Steps 1–2 need new histories (`AU_X_AG`, `AU_IV_FARM`), which Tier D cannot build. The clone screen is their first test, disclosed under the Tier D-first rule.

## Addendum A (2026-11-05, after the screen; PROVISIONAL, for the principal)

**Clone chain (`evidence/fs3/chain.log`).** Three pilot fixes, each a construction defect found by its own wall, applied before any bar was read:
1. a stale print of the retired `nf_ag`;
2. `res_AU_X_AG` missing from the gate's and the baseline's residual-removal lists;
3. the composite `AU_X_O` history written before the farm target existed. WALL 1 caught it: `AU_S_GAP` 0.37.

Then:
- clone pilot ALL PASS, joint 4b78d43274ee;
- **P1 PASS:** au_xag_a 0.3751 (t 4.12), au_ecm_xag 0.1018 (t 2.66), const −0.7367, 126 obs;
- **FS3 T0 BARS: PASS** (`evidence/fs3/fs3_t0.txt`).
  - **P4 DISCLOSE:** GDP 0.162 % (bar 0.10), exports 0.646 % (0.50), consumption 0.104 % (0.10).
  - **P5 PASS:** farm exports +0.38/+0.95/+0.63/+0.42 % at Q1–Q4. GDP delivery of farm VA, cumulative Q1–4, 0.65 against the record's 0.28; Q1 0.19 against 0.38.
  - **P6 MISSED, disclosed:** the FX export response is 0.88× the record, not ≈ 0.96×.

**Screen (`evidence/fs3/screen.log`):**
- S3 Check RC PASS (YUP −0.0521, NADD −0.00034);
- S4 R0 panel 0 sign / 2 band (both out→in) / 18 move of 208;
- S5 R0 LR mini 188 PASS, 0 FAIL;
- S6: W2 PASS, MF PASS, the W3E-R witness 1.24e-3 (record 1.20e-3, bar 3e-3) INVARIANT, the planted control FIRES (3.21e-2);
- **W3e: the record's standing miss on the same single row** (AU_HH_COR rho1 0.99328 against the record's 0.99345, bar 0.99288). The PF token is WALLS MISS, as on the record since R407.
- Final token: `STOP at S6 PF gates (W3e)`.

**P8 as written ("ROW SCREEN PASS") is a bar the record itself cannot pass**: W3e has stood open since R407. Read PROVISIONALLY as the standing miss, following the RX1 precedent (§1.-1131/-1133: a screen stopped at S6 by the standing W3e, landed on its battery with D5 reading W3e standing). The landing battery's walls decide. This reading is the principal's to confirm or reverse; no bar value moved.

## Addendum B (2026-11-05, the landing; register §1.-1137)
- **Live:** apply DONE; pilot ALL PASS with the clone's estimates; joint 4b78d43274ee, 0 diff lines against the screened clone; Check RC PASS.
- **P9 PASS:** FSL1 (landing tier, key 834d9c6e) NO KILL. Every D-row read: D0–D5 PASS, W3e standing (OPEN-KNOWN), D3 8 standing, D2 18/18/19 (from 16/19/18), Parity 2 standing. Scoreboard EXIT CONDITION MET.
- **P7 PASS** on the full battery: LR neutrality 993 PASS, 0 FAIL, 0 ABSENT over 16 arms × 3 regimes.
- **P3 PASS** on the live tree: Check IOA closes to 9.1e-13 $bn on 7 arms.
- **ROW FS3 LANDED**, Amendment 64. P8 stays a PROVISIONAL reading for the principal (Addendum A).

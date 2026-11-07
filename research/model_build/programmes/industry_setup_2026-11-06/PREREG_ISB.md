<!-- model-sha1: fb811527c9e70f86582608980ee3102ea26351b3 | repo-head: 5b593f1 | flags:  | written: 2026-11-06 -->
# PREREG ISB: programme IS batch B (the review's remaining findings)

**Scope.** R415 covered batch A (H1, H2, H3, M7, M1), which landed on ISL1 (§1.-1140). Batch B is my own commitment at R415: "the other concrete medium findings follow as a second batch". It is not a new ruling, and nothing in it re-opens a closed item.

The review's remaining findings sort three ways:
- **B1, built here:**
  - IS6, the AU_QN_G_L history (Check H OPEN, found at ISL1);
  - IS7, M4, consumption's product-tax content split at the rent line.
- **B2, built after B1 lands, with its own addendum:** IS8, M5, the import-demand index un-blended within the consumption and export legs. This is the measurement §1.-1101 (3) left owed.
- **Measured only:** M8 (a possible double count of mining stocks; `tools/m8_t0.m`).
- **Scoped for the principal, not built:** each needs a specification choice, not a defect fix.
  - M9: the mining VA price adds the nominal TWI to a real US$ price, so the fix re-derives the law's homogeneity term. This is the real-vs-nominal seam of CN1, in the R204–R206 / SP.H5 / R368 / RX1 chain.
  - M2: agriculture in market capital and in AU_IB_NM. Removing it re-specifies the investment host's capital target.
  - M3: a level anchor for the dwelling VA price.
  - M6: the deflators' quarterly interpolation.

The record is joint fb811527c9e7 (ISL1, Amendment 65).

## 1. B1 rows (`tools/apply_ISB1.py --root <tree>`; then `data/build_io_bridge.m` in the tree, then the pilot)
- **IS6.** `build_dbase.m` sets `f5.n_gi = nmk_io_contents().gi` after the reference's port loop.
- **IS7.** `data/build_io_bridge.m` adds `tlsp_cnr` and `tlsp_crent`:
  - direct taxes: Table 4's household column over the non-rent and dwelling products;
  - chain taxes: the chain of each slice, the same carve as `imp_cnr`/`n_cnr`;
  - asserted to rebuild `tlsp_c` spend-weighted, to 1e-9.

  The rest of the wiring:
  - `AU_TLS = AU_XR_TLS*(au_tlsp_cnr*(AU_HH_COR − AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K + …)`;
  - `AU_TLS_N` splits nominal consumption by the real rent share (AUSPAC has no nominal rent; disclosed);
  - `au_tlsp_c` is retired;
  - `tls_weights.m`, pilot_gate WALL 13 (eight contents), Check IOA (the rent line's own rate) and `nmk_io_contents.m` (each consumption leg's basis factor) follow.

## 2. B1 predictions and bars
| # | Prediction | Bar | Kind |
|---|---|---|---|
| P0 | The bridge CSV regenerates with exactly two added rows and every other row byte-identical. `tlsp_cnr` is 0.096 ± 0.004 and `tlsp_crent` 0.019 ± 0.004 (the review's Table 4 read). The pilot is ALL PASS and WALL 13 lists eight contents. | a changed existing row, or the pilot fails = KILL; values outside ± = disclose | wall |
| P1 | IS6: Check H's AU_QN_G_L row is clean (< 1e-12) and its OPEN pin row is removed. No history other than AU_QN_G_L, AU_XR_TLS, AU_TLS_N, AU_SD_N and AU_SDN_S moves. AU_TLS and AU_SD are data, unchanged to 1e-9. **Amended before any run:** IS7 also moves `nmk_io_contents`' basis factor for the two consumption legs (n_cnr × (1 − tlsp_cnr)/(1 − tlsp_c) ≈ 0.983, n_crent ≈ 1.067), so the non-market demand chain (names containing NMK: AU_Q_NMK_DEM_L and what is built from it) may move too; it is printed. | another history moving = KILL (bisect) | wall |
| P2 | IS7's purpose: on eps_c (a non-rent consumption shock; rent is stock-driven), the Q1 product-tax response per $ of consumption rises by tlsp_cnr/tlsp_c (≈ 1.19 ± 0.03, clone/record). The market VA response falls by the difference. | disclose | purpose |
| P3 | No-shock launch path, Q1–Q40, clone/record: GDP max \|Δ\| < 0.05 %, market VA < 0.25 %. | GDP: KILL above 0.10 % | launch seam |
| P4 | Check IOA closes (1e-8) on the split rates; Check SEC PASS (S6: the farm leak within its tolerance). | wall | wall |
| P5 | Tier D (the AU_TLS law patched into the record joint with the P0 values): 0 sign changes over the R0+MCE panel; R0 LR 96/0. | a sign change = re-read before the clone | dev |
| P6 | Screen: no new LR FAIL, no PF wall other than the standing W3e, Check RC PASS. | KILL | wall |
| P7 | Landing battery NO KILL, every D-row read. | as the battery | wall |

Kill clauses are as in PREREG_IS §3. A bar is never re-tuned after its result. On a kill, IS6 and IS7 are separated and re-screened.

## 3. M8, measured (`tools/m8_t0.m` on the record, R0)
A +1 % one-quarter mining gap. The arm re-runs with `au_psi_iv = 0` (the stock law blind to the gap), so the AU_IV_STOCK leg's part of the inventory response is measured against AU_BUF_M's.

**Bar (fixed here):** if the AU_IV_STOCK leg adds more than 25 % to the buffer's peak GDP effect over Q1–Q4, the double count is material. It is then filed for a design (the stock law reading the non-mining gap is the candidate) and disclosed. Otherwise it is disclosed as measured and closed.

## Addendum A (2026-11-06): M8 measured (`evidence/m8/m8_t0.csv`, R0 on the record fb811527c9e7; au_psi_iv 0.1978)
The arm was a +1 % one-quarter mining gap: AU_Q_M +0.746 $bn at Q1, +0.473 at Q2, +0.300 at Q3.

**What the inventories did:**
- **AU_BUF_M (unsold mining output) books almost nothing:** +0.009 $bn at Q1, −0.016 at Q2, then ≈ 0. The surge is used, mostly exported, so there is no buffer to double-count.
- **The AU_IV_STOCK leg** is the generic inventory accelerator on the higher output gap, the same response any demand shock gets: +0.223 $bn at Q2, +0.142 at Q3, then −0.056 / −0.062 at Q6 / Q8. With au_psi_iv = 0 it is zero, and the buffer's path is unchanged.

**GDP:**
- Peak over Q1–Q4: +0.1581 % live against +0.1576 % with au_psi_iv = 0. The stock leg adds **0.3 %** to the peak, against the bar of 25 %, so it is **NOT MATERIAL**.
- It does add +32 % at Q2 and +31 % at Q3 (0.140 against 0.106; 0.094 against 0.072) and reverses by Q6.

**Read.** The review's M8 was an inference ("possibly counted twice"). It is not borne out: the buffer is about 1 % of the surge at Q1, and the stock law responds to the output gap as a generic accelerator, not to the buffer. The disclosure is the Q2–Q3 accelerator on a mining surge. M8 is closed as measured; no row is built.

## Addendum B (2026-11-06): the B1 clone, Tier 0 (`evidence/isb1_clone/chain.log`, `isb1_t0.txt`). P1 KILL; the batch is bisected (§2)
Attempt 1 aborted in the clone pilot on my own construction error (an apply edit commented out `ok13 = true;` in pilot_gate WALL 13; `chain_attempt1.log`). It was fixed in the apply script and no bar had been read. Attempt 2:
- **P0 PASS:**
  - the bridge CSV gains exactly `tlsp_cnr` 0.096257 and `tlsp_crent` 0.019415, 0 existing rows changed (blend 0.080675; rent's purchasers' share 0.2028);
  - pilot ALL PASS; WALL 13 lists eight contents; clone joint 871363dadcff.
- **Check H on the clone:** AU_QN_G_L 2.2e-19 (IS6 works).
- **P2 PASS:** eps_c Q1 dTLS/dC 0.08792 → 0.10385, ratio 1.181 against the predicted 1.193 ± 0.03. dQ_NM/dC 0.634 → 0.620.
- **P3 PASS:** GDP 0.0046 %, market VA 0.032 %.
- **P1 KILL.** Two histories moved outside the allowed set:
  1. **AU_TLS lost 1993Q1**, its first quarter, because AU_C_RENT_K has no history there. Every other quarter is equal to 2.0e-16. This is a construction defect of IS7: the tax series must stay the data on its whole span.
  2. **AU_GDPI_N moved 5.4e-5 (rel).** Nominal GDP(I) = COE + GOS + AU_TLS_N, so it moves mechanically with AU_TLS_N, which IS in the allowed set. My P1 omitted it.

**What follows, by §2's kill clause (no bar moved):**
- IS6 and IS7 are separated. **IS6 alone** moves only AU_QN_G_L, a name the allowed set carries, so it goes on.
- **IS7 does not land until the principal rules** on P1's allowed set, because admitting AU_GDPI_N after the result is a bar change.
- The recommendation: admit AU_GDPI_N as the identity consequence of AU_TLS_N, and re-run IS7 with defect 1 fixed (the rent share's first finite value carried back one quarter, so AU_TLS keeps its 134 quarters).

## Addendum C (2026-11-06, fixed before any clone run of it): the landing batch IS6 + IS8 (`tools/apply_ISB2.py`, `tools/isb2_chain.sh`, `tools/isb2_read.py`)
**IS8 (review M5; the measurement §1.-1101 (3) left owed).** The import-demand index AU_IAD_L un-blends its export leg:
- `w_iad_xres*log(AU_X_RES) + w_iad_xnr*log(AU_X_NR) + w_iad_xag*log(AU_X_AG)` replaces `w_iad_x*log(AU_X)`;
- the weights are the leg total w_iad_x (0.1316489, kept) × each sub-leg's bridge value share × its import content / the blended content (0.0429252, 0.0062264, and the residual 0.0824974). Per $ against the blend: resource 0.63×, farm 1.17×, non-resource non-farm 1.41×.

Reconciliation with the review's figures: the review stated the blend's overstatement per leg (resource 1.52×, other 0.67×, farm 0.81×). Here the same ratios are stated as the un-blended content per $ against the blend, which is the inverse direction.

**Not in IS8 (disclosed):**
- the consumption leg's rent split: AU_C_RENT_K is built after the index (in supply.m) and has no 1993Q1;
- the leg shares, which stay the reference's typed w_*;
- the energy index: the bridge has no energy sub-split.

`build_dbase.m` moves the BOP export split above the index (it reads only the BOP file, AU_X and AU_X_AG). `iad_weights.m` reads the sub-shares and contents from the bridge CSV. `imports.mod` types the same four numbers. CHECK C asserts the three sub-weights to 1e-14 and their sum to w_iad_x; WALL 10 inverts res_AU_IAD_L to machine zero.

**Tier D first** (`evidence/dev_IS8.log`, the export leg patched with the values above, R0 + MCE): **0 sign, 0 move, 0 peak-quarter over 403 cells; R0 LR 96/0.**

**Bars:**
| # | Prediction | Bar | Kind |
|---|---|---|---|
| C0 | The clone pilot is ALL PASS (CHECK C and WALL 10 included). Check H: AU_QN_G_L clean (IS6). | pilot or Check H = KILL | wall |
| C1 | **THE DATA WALL** replaces B1's enumerated allowed set: no DATA series moves on history (AU_YER, consumption, exports and their three slices, imports, the investment and government legs, AU_TLS, AU_SD, AU_IV_L, AU_PQ, AU_N; span and values to 1e-9). Every derived history that moves is printed. | a data series moving = KILL | wall |
| C2 | Purpose: on eps_s (exports fall, mostly non-resource) the Q4 index response is larger in magnitude, clone vs record. Imports and the export slices are printed for eps_s, eps_i, eps_g. | disclose | purpose |
| C3 | The import host's re-estimated speeds are printed (pilot log). | disclose | — |
| C4 | No-shock launch path Q1–Q40: GDP < 0.05 % (KILL above 0.10 %); imports < 0.5 % (disclose). | KILL above 0.10 % | seam |
| C5 | The screen, then the landing battery: as P6/P7. | KILL | wall |

## Addendum D (2026-11-06): the IS6 + IS8 clone (`evidence/isb2_clone/chain.log`, `isb2_t0.txt`, `screen.log`)
**C0 PASS:** pilot ALL PASS (CHECK C including the three export sub-weights; WALL 10); Check H AU_QN_G_L 2.2e-19 (IS6). Clone joint d5a09b6f73c9.

**C1 DATA WALL PASS:** 17 data series unchanged to 1e-9. Moved and printed: AU_IAD_L 2.8e-2, AU_IAD, AU_M_O 3.8e-3, AU_QN_G_L, AU_Q_NM_DEM_L 1.1e-3, the import-tilt objects, and the market-demand chain fed by the index.

**C2 PASS:** on eps_s, the Q4 index response is −0.00967 against −0.00648 (×1.49). Imports +0.79 % against +1.18 % at Q4.

**C4:** GDP seam 0.080 % (between the bar 0.05 and the kill 0.10): **DISCLOSE**. Imports 0.33 % PASS.

**Screen:**
- Check RC PASS (YUP −0.0510).
- R0 panel: 0 sign, 2 band (both INTO the band: eps_s GDP −1.44 → −1.32, eps_s imports +1.33 → +1.06), 7 moves of 208.
- LR mini 188 PASS / 0 FAIL.
- S6: W2 and W3a–c PASS; MF PASS. W3e fails on the single standing row, **AU_HH_COR ρ1 0.99664** (ISL1 0.99433; bar 0.99288; 0.0023 further from it). Every other host passes. The W3E-R witness is 1.50e-3, INVARIANT; plant 2 FIRES (4.78e-2). Token `STOP at S6 PF gates (W3e)`.

**Read provisionally** as the standing miss (the RX1 / FS3 / IS-A precedent), for the principal to confirm or reverse. No bar moved. The landing battery's walls decide (C5). The W3e row has moved away from its bar on each of the last three landings (FSL1 0.99328 → ISL1 0.99433 → this 0.99664); that is disclosed as a trend.

## Addendum E (2026-11-06, after the landing battery; `evidence/isb_land/chain.log`, `auspac/ledger/ISBL1.done`; register §1.-1141)
**Live:** `apply_ISB2.py --root` the repo; pilot ALL PASS (CHECK C true); joint d5a09b6f73c9, **0 diff lines** against the screened clone; Check RC PASS (YUP −0.0510).

**C5, the landing battery ISBL1: NO KILL.**
- D0 PASS (993 rows, 0 failing). D1 PASS.
- D2 inside counts 18/19/19 → 20/20/20, every change into a band (eps_s GDP R0 and MCE, eps_s imports R0 and HY).
- **D2′ NOT MET** on one cell: MCE eps_tot_perm/consumption +0.7623 (ISL1 +0.6927), inside its one-sided band but 3.18× its only edge. Not a kill clause; disclosed (54).
- D3 PASS, 8 standing; ISL1's R50 cell regained.
- D4 anticipation PASS.
- D5 PASS; W3e OPEN-KNOWN at ρ1 0.99664, the same as the screen.

**C4's seam and every effect are disclosed in disclosure 54.** The commodity-consumption rise is not decomposed; "resource exports leak less" is an inference.

**Post-landing:** repins; Check H OPEN row removed; V, PV-TAB, U, DN, W, KL, DD-DESC, DD-APP, TT, S10T, RDP-H, DICT; SEC and IOA PASS; the eight landing examples (`evidence/isb_post/`).

## Addendum F (2026-11-06, ruling R416, register §1.-1142; fixed before the IS7 re-run): row IS7 re-run, batch C
**The principal's ruling** admits AU_GDPI_N to P1's allowed set. It is the identity consequence of AU_TLS_N (GDP(I) = COE + GOS + AU_TLS_N). No other bar of §2 moves.

**The fix of defect 1** (`tools/apply_IS7.py`, otherwise apply_ISB1.py's IS7 edits without IS6, which landed on ISBL1):
- `build_sector_layer.m` carries the first finite rent share `AU_C_RENT_K/AU_HH_COR` back to 1993Q1.
- So the tax split is defined on the whole span, and AU_TLS (data) keeps its quarters.

**Tier D** (`evidence/dev_IS7.log`, the joint patched with 0.096257 / 0.019415, R0 + MCE): **0 sign, 0 move, 0 peak-quarter over 403 cells; R0 LR 96/0.**

**Bars, as §2 with P1 amended:**
- P0: the bridge gains exactly the two rows.
- P1: the moved histories ⊆ {AU_XR_TLS, AU_TLS_N, AU_SD_N, AU_SDN_S, AU_GDPI_N, *NMK*}. AU_QN_G_L is dropped from the set, because IS6 has landed and it must not move. **KILL.**
- P2: eps_c Q1 dTLS/dC ratio 1.193 ± 0.03. Disclose.
- P3: no-shock GDP < 0.05 %; KILL above 0.10 %.
- Then the screen, tag IS7C1.

Chain: `tools/is7_chain.sh`, clone `scratchpad/is7`, evidence `evidence/is7_clone/`.

## Addendum G (2026-11-06, ruling R416, register §1.-1142; fixed before the M6 clone run): row M6, batch C
**The edit** (`tools/apply_M6.py`, one file, `data/build_industry_deflators_q.py`):
- The market group's quarterly nominal GVA is Denton-interpolated on its own indicator: market chain volume × the ABS 5206 **domestic final demand IPD**.
- It is benchmarked to its own FY totals: 5204 all industries less the four groups.
- The total becomes the sum of the five groups, so its FY sums are unchanged.
- New control C6 prints each group's commodity correlation.

**Departure from the design, disclosed:** the design's first choice, the CPI excluding volatile items, is not in the repo's ABS CPI dataflow (`data/build_cpi_rents_q.py:5`: codes 999902/999903 are absent from the quarterly flow). The DFD IPD is the other domestic indicator of option (a), and it is ABS.

**The statistic, fixed before any number was read:** the q/q log-change correlation of the market deflator with the RBA I02 A$ all-commodities index (GRCPAIAD), over non-extrapolated quarters, against the FY-average log-change correlation. The review's −0.20 / +0.02 records no method.

**Tier 0** (Python, scratch copy of the builder; MATLAB-free):
- C1/C2 PASS, with FY errors of 2e-16.
- Market q/q correlation −0.220 → **+0.162** (FY +0.202); the q/q standard deviation 0.87 → 0.54 %.
- The market deflator moves by at most 1.34 %, the total by 0.81 %, mining by 0.
- **Found, not in scope:** non-market (q/q +0.426 against FY +0.089) and dwellings (+0.192 against −0.212) are still interpolated on the GDP IPD and carry the same indicator loading. Disclosed and owed.

**Bars:**

| # | Prediction | Bar | Kind |
|---|---|---|---|
| G0 | THE DATA WALL: the 17 data series of Addendum C (AU_PQ, the CPI, among them) are unchanged on history; every moved history is printed (AU_PQ_NM and its derived objects expected). | data series moves = KILL | wall |
| G1 | The clone's market correlation is nearer the FY value than the record's. | KILL | purpose |
| G2 | CPI, market price and GDP on eps_s / eps_i / eps_g at Q4 / Q8 are printed, along with every parameter line the pilot changes (`param_diff.txt`). | disclose | — |
| G3 | No-shock GDP Q1–Q40 < 0.05 % (KILL above 0.10 %); CPI and the market price printed. | KILL above 0.10 % | seam |
| G4 | The screen (tag M6C1), then the batch C landing battery. | KILL | wall |

Chain: `tools/m6_chain.sh` (clone `scratchpad/m6`, evidence `evidence/m6_clone/`). It runs after the IS7 chain (one MATLAB at a time).

## Addendum H (2026-11-06, ruling R416, register §1.-1142): M2 option (c) and M3 option (b), batch C
**M2(c).**
- `build_dbase.m` (comment only): the false "production's own `nm` partition" comment over `AU_KB_NM` is corrected. The stock and AU_IB_NM include agriculture (5.0 % of the 2025 stock, 9.7 % in 1993; about 4.2 % of the flow); market VA and hours exclude farm.
- No history or equation changes. Disclosed at the batch C landing.
- Option (a), the row that removes agriculture from both the stock and the flow, is batch D.

**M3(b)** (`tools/apply_M3b.py`, `auspac/aux/check_relative_prices.py`, Check RP).
- **What it adds:** `lr_probe.m` reports the dwellings, non-market and mining VA price levels relative to the market one, on every arm and regime: `relp_dw`, `relp_g`, `relp_m`. These are AU_P_QDW_LEVEL / AU_P_QG_L / AU_P_QM_L − AU_P_QNM_L, PERCENT class on both sides, so no bridge.
- **It is a disclosure ratchet, not a wall on the economics:**
  - each |dev@T| is pinned (`auspac/aux/relprice_pin.txt`, MEASURED, written by `--repin` after the landing battery);
  - Check RP fails on growth past the pin by more than max(0.05 pp, 10 %), on a missing row, or on an unpinned row.
- **Controls, synthetic report:** the parser and repin work, and the negative control (a row grown 20 %) FAILS.
- **Predictions, before any run:**
  - The design's own claim (M3) is that a permanent price-level shock leaves dwellings' relative price permanently LOWER. So on LR4 (eps_pibar_perm) relp_dw is expected to drift, not settle: dev@T and dev@T-40 differ, and both are negative.
  - The non-market price's long-run pass-through of 0.54 falls under R110 (Baumol, closed) and is reported, not chased.
  - Whatever the rows show is the evidence for M3(a), batch D. **No bar of any wall changes.**

**Addendum F result (`evidence/is7_clone/chain.log`, `is7_t0.txt`, `screen.log`).**
- **Tier 0 PASS.** Clone joint 731dce52158c; pilot ALL PASS (WALL 13 lists eight contents); Check H PASS.
  - P0: exactly tlsp_cnr 0.096257 / tlsp_crent 0.019415 added.
  - P1: the moved set is {AU_XR_TLS, AU_TLS_N, AU_SD_N, AU_SDN_S, AU_GDPI_N 5.4e-5, *NMK*}; AU_TLS keeps 1993Q1.
  - P2: ratio 1.181 (predicted 1.193).
  - P3: GDP 0.004 %.
- **Screen IS7C1:**
  - RC PASS (YUP −0.0510).
  - R0 panel 0 sign / 0 band / 0 move of 208 cells.
  - LR 188/0.
  - S6: W2 and W3a–c PASS. W3e fails on the single standing row AU_HH_COR, ρ1 0.99658 (record 0.99664; bar 0.99288). The witness is 1.46e-3, INVARIANT; plant 2 FIRES.
- **Read provisionally as the standing miss** (the precedent; the principal's confirmation is owed). IS7 goes to the batch C landing.

**Addendum G result: M6 KILLED at G3 (`evidence/m6_clone/chain.log`, `m6_t0.txt`, `param_diff.txt`).**
- **What passed:** G0 THE DATA WALL (17 data series unchanged); G1 (market q/q correlation −0.220 → +0.162); pilot ALL PASS; Check H PASS. Clone joint c3cd1da5ff21.
- **G2 (IRFs):** move by at most 0.012 (eps_s GDP Q4 −1.309 → −1.321).
- **G3 KILL: the no-shock GDP path moves 0.1765 % over Q1–Q40** (bar 0.05, kill 0.10); CPI 0.13 %, market price 0.97 %, consumption 0.12 %.
- **Where it comes from** (the deflator CSV and the parameter diff, stated):
  - the four extrapolated quarters 2025Q3–2026Q2, where the indicator alone carries the market deflator (2026Q2 +0.78 % against the record);
  - the financial launch constant `au_rpk_launch`, −0.431 → −0.061, which reads the launch price level;
  - the smaller changes: au_pc_lvl0 −11.03 → −10.90; au_pqm_alpha0 0.9333 → 0.9346; the import host's speeds 0.1468 → 0.1516 and 0.1455 → 0.1491.
- **That GDP moves through business investment is an inference, not decomposed.**
- **By the kill clause no bar moves: M6 is bisected out of batch C**, which lands IS7 + M2(c) + M3(b).
- **For the principal:** a redesign. Either the extrapolated quarters hold the record's within-year ratio (only the published FYs re-interpolated), or the seam bar is read after the recalibration the screen runs. Both are bar or design changes after a result.

**Addendum H correction (2026-11-06, before the batch C battery started; `evidence/dev_M3B_null.log`).**
- The first M3(b) version compared the sector levels AU_P_QDW_LEVEL / AU_P_QM_L / AU_P_QG_L with the full market level AU_P_QNM_L. The sector levels are DETRENDED: the nominal accounts add AU_PTREND_L (mining, dwellings) or AU_P_STAR_L (non-market).
- So on LR4 its Tier D null printed relp_dw −49.5 % and relp_m −50.0 % at T=200. That was the trend term itself, not a model property.
- **I first read it as a homogeneity defect. That reading was wrong and is withdrawn.**
- `lr_probe.m` now compares the full prices (level + trend). The rows on the other arms printed by that null (relp_g +0.54 % on eps_eff_bar, the R110 Baumol pass-through) are unaffected in kind. The battery's rows are the first measurement of the corrected objects.

## Addendum I (2026-11-06): the batch C landing ISCL1 (IS7 + M2c + M3b; register §1.-1143)
- **Live.** `apply_IS7.py --root` the repo. The joint 731dce52158c has 0 diff lines against the IS7 clone; pilot ALL PASS; RC PASS.
- **ISCL1 (landing tier, key befb730a): NO KILL.**
  - D0, D1, D3 (8 standing), D4 anticipation and D5 PASS.
  - D2 20/20/20.
  - D2′ NOT MET, the standing MCE eps_tot_perm consumption cell, +0.7602.
  - W3e ρ1 0.99658.
- **Every bar of Addendum F held at the landing.** The class-table cells move ≤ 0.002 against ISBL1, as the clone's P3 implied.
- **M3b's first measurement (the corrected objects).** 144 rows; Check RP re-pinned from this battery. LR4 relp_dw +0.46 % (R0, HY) / −0.17 % (MCE); relp_g +0.27 / −0.14; LR2 relp_g +0.54 % (R110); LR5 relp_m about +9 %. These rows inform M3a's design (batch D).

## Addendum J (2026-11-06, ruling R416 item (2), register §1.-1142; fixed before the run): row M9(a) Tier D, batch D
**The edit** (`tools/m9_dev_patch.py`, on the generated joint only; record coefficients, no re-estimation at Tier D). The mining VA price's driver `100ΔDPCOM + 100ΔPCOM_BAR + ΔAU_E_L` becomes the real A$ commodity price plus domestic cyclical inflation, `100ΔDPCOM + 100ΔPCOM_BAR + Δ(S_GAP+S_BAR) + 100ΔXUSD_W + ΔPQ_NM_CYC`. The lag term is the same, without ΔBAR. Since ΔAU_E_L = Δ(S_GAP+S_BAR) + ΔPQ_NM_CYC − ΔPCM_F_L + res (joint :2704), the edit adds +ΔPCM_F_L + 100ΔXUSD_W to the driver. The homogeneity term is unchanged.
**The run:** `DEV_MCE=1 DEV_PATCH=tools/m9_dev_patch.py DEV_LR_ARMS=<all 16> zsh auspac/run_dev.sh M9A` against the ISCL1 record 731dce52158c.
**Bars:**
- **J1 (wall).** Every one of the 16 R0 LR arms passes its D0 walls. **STOP (no build) otherwise.**
- **J2 (purpose, prediction).** R0 eps_tot_perm relp_m moves from +9.05 % to about +10.2 % (+0.5..+1.5 pp). The mechanism: au_beta_pcmf_com 0.1 lifts AU_PCM_F_L about 1 % on a +10 % commodity level, times (α0+α1)/(1−ρ) ≈ 1.17. A miss is disclosed and explained before any build; it does not stop.
- **J3 (homogeneity).** LR4 eps_pibar_perm relp_m stays below 0.05 % in R0 (record −0.0019). **STOP if it grows past.**
- **J4 (panel, disclose).** R0 + MCE, 403 cells, printed. The cells expected to move are eps_tot_perm and eps_s (the mining price and the income they feed). **STOP to examine** on a sign flip of any cell, before a build.
- **Next if J1/J3 hold:** prices.m's history regressor `eL(t)-eL(t-1)` becomes `Δ(S_GAP+S_BAR) + 100ΔXUSD_W + ΔPQ_NM_CYC` (the same object). α0/α1 are re-scaled on it by `h2b2_mining_scale` (R292's rule, unchanged). Then a clone, the pilot, Tier 0 and the screen.
- **Build note (found before the run).** The pilot runs prices.m (step 7c) before financial.m (7c-ii), and AU_XUSD_W is built in financial.m (R368). The block build must therefore hoist the wedge to `financial_anchors.m`, as row 2.4b hoisted AU_S_BAR (same formula; financial.m asserts its own copy identical, the C2a/C2b idiom). It must also declare AU_XUSD_W (and AU_S_GAP + AU_S_BAR as read) in `blocks/prices.mod`'s law. On history the new regressor is exactly `100·ΔAU_PCOM_AUD_L + ΔPQ_NM_CYC`, by financial.m's identity. ⚠ The history AU_PCOM_AUD_L is deflated by the CPI and the model's S by the market price; the wedge absorbs the difference on history, and it is disclosed. The prices.mod comment "(a0 + a1)/(1 - rho) = 1.53" is stale (live 0.913 / 0.777 = 1.17) and is corrected in the same edit.
**Addendum J result (2026-11-07; `evidence/dev_M9A.log`, `evidence/m9_t0/`, `tools/m9_t0.m`).**
- **J1 PASS.** R0 LR 331 rows PASS, 0 FAIL over the 16 arms; the 32 ABSENT are the MCE/HY columns, which the R0 mini does not run.
- **J3 PASS.** LR4 relp_m −0.0019 % (record −0.0019).
- **J4 PASS.** 0 sign / 0 move / 0 peak / 0 one-sided over 403 R0 + MCE cells.
- **J2 MISSED.** R0 eps_tot_perm relp_m +9.048745 % against the record's +9.048754. The mechanism I pre-registered is wrong, and the R0 Tier 0 measured why: on eps_tot_perm AU_PCM_F_L does not move (0.0000 at Q4 / Q20 / Q200). The permanent shift is carried by AU_PCOM_BAR, which AU_PCM_F_L does not read; the AU_DPCOM it reads has a zero deviation on this arm. So the old law had no foreign-price error to remove here. Disclosed; it does not stop.
- **Where M9(a) matters (a measurement outside the bars).** A one-quarter +0.25 %/q US inflation impulse (`res_AU_PIBAR_US`) raises AU_PCM_F_L permanently by 3.57 %. Q200:
  - record: mining nominal VA −4.12 %, GDP −0.020 %, consumption −0.047 %. This is the real-vs-nominal seam: the nominal TWI appreciates with the foreign price level, and the law reads it as an A$ commodity price fall.
  - M9(a): mining −0.02 %; GDP −0.041 %, consumption −0.113 %.
  - So M9(a) removes its own law's error and roughly doubles the small remaining real effect.
- **The remaining effect has two more instances of the same seam.** `AU_P_OIL_AUD_L = AU_E_L + AU_P_OIL_USD_L` (feeds the export price target and AU_PI_X) and `AU_P_FUEL_AUD_L = AU_E_L + AU_P_FUEL_USD_L` (feeds the energy import price target and AU_PI_M_E) convert REAL US$ prices (SP.H5F-a: `oil_usd_real`, `fuel_usd_real`) at the nominal rate. AU_PI_AU_TRAD's commodity leg does too; it is reporting-only (register line 880).
  - **Measured fix (`tools/m9_all2_dev_patch.py`, launch-preserving `AU_E_L + (AU_PCM_F_L − pcmf₀) + 100(AU_XUSD_W − xusd₀)`, MEASUREMENT ONLY):** the US-inflation arm becomes exactly neutral (0.0000 % in GDP, consumption, mining VA and inflation at every horizon). eps_tot_perm and eps_s reproduce M9(a) to within 0.01 (the control). R0 LR 331/0 (the M9ALL run).
  - A first form without the launch constants (`tools/m9_all_dev_patch.py`) shifted the oil/fuel level base, so its ECM targets jumped. That moved eps_tot_perm consumption 1.55 → 5.54 $bn at Q200: an artefact, not a measurement.
- ⚠ **Unit note.** The dump's AU_YER / AU_HH_COR are $bn levels. The percentages above are relative to the no-shock path.
- **Decision.** By this addendum's bars M9(a) proceeds to the block build, as R416 rules it (the mining law only). The oil and fuel conversions (call them M9b) are the same seam but no ruling covers them. They go to the principal as a design with this measurement, not into the build.

## Addendum K (2026-11-07, ruling R416 item (2); fixed before the M9(a) clone run): row M9(a) block build, batch D
**The edit:** `tools/apply_M9a.py`, 9 anchors.
- **prices.mod:** the law's driver as the Tier D patch, with AU_XUSD_W declared a foreign read, and the stale 1.53 comment corrected.
- **prices.m:** the history regressor, the evaluability mask, the history law, its overlay residual and MQ-C1 read `m9_ra = 100(AU_PCOM_AUD_L − AU_PCOM_L) + pqcyc`. This equals `S_GAP + S_BAR + 100·XUSD_W + PQ_NM_CYC` on history by financial.m's R368 identity.
- **Re-estimation:** α0/α1 are re-scaled by the unchanged `h2b2_mining_scale` rule on the new regressor (R292).

**Bars (record ISCL1 731dce52158c vs the clone; R0 dumps by `tools/m9_t0.m`, read by `tools/m9_read.py`):**
- **K0 (wall).** Pilot ALL PASS. Check H on the clone has no new or unpinned row, which is the history satisfying the joint law with AU_XUSD_W from financial.m. **KILL.**
- **K1 (THE DATA WALL).** Only `res_AU_PI_Q_M` may move among the dbase histories (rel > 1e-9). AU_PI_Q_M / AU_P_QM_L moving means the law's evaluable window changed, which is **KILL**. The pilot's `ROW M9a: ... evaluable from` line is printed.
- **K2 (purpose).** On the US-inflation arm (`res_AU_PIBAR_US` +0.25), mining nominal VA at Q200 stays within ±0.5 % (record −4.12 %). **KILL above ±1.0 %.**
- **K3 (seam).** No-shock GDP Q1–Q40 < 0.05 % (disclose 0.05–0.10, **KILL above 0.10 %**). Consumption and the mining price are printed.
- **K4 (disclose).** The re-estimated FY slope, its t against 0 and against the ported slope, and α0/α1. eps_tot_perm / eps_s GDP, consumption and mining VA at Q8 / Q40 / Q200, record vs clone. The US-inflation arm's GDP and consumption: expected to roughly double the record's −0.020 % / −0.047 % at Q200, as at Tier J. A larger move is disclosed.
- **K5.** The screen (tag M9C1), then batch D's landing battery.
- **K0 amended before the run.** Check H covers only residual-free identities, and AU_PI_Q_M carries a residual, so Check H cannot see the history regressor. K0 is therefore also a direct test in `m9_read.py`: the joint's new AU_PI_Q_M law, evaluated on the clone's dbase (AU_S_GAP + AU_S_BAR + 100·AU_XUSD_W + AU_PQ_NM_CYC, the clone's α0 / α1 / ρ), must reproduce `res_AU_PI_Q_M` to < 1e-8 over ≥ 100 quarters. **KILL.** Check H stays as "no new failure".
  - **Negative control:** the same test on the RECORD's history (residual built with the nominal TWI) misses by 8.47 %/q over 132 quarters, so the test can fail.
- **Attempt 1 (04:46) aborted in the clone pilot.** `prices.dynamic_set_auxiliary_series` needs AU_XUSD_W's history for the new `AU_XUSD_W(−2)` auxiliary, inside the price PAC NLS. Financial.m builds that history later in the pilot. **A construction fix, no bar moved:** `apply_M9a.py` now builds `dbase.AU_XUSD_W` in prices.m with financial.m's own R368 formula, which financial.m later assigns again identically. Before the abort the pilot printed: the law evaluable from 1993Q3 (window unchanged); FY slope 1.2454 (se 0.0505; t 24.7 against 0, −2.8 against the ported 1.385); scale 0.8986.

## Addendum L (2026-11-07, ruling R416 item (4b)): row M3(a) Tier 0 — the dwelling price EC is not identified; STOPPED before any build
**What R416 adopted.** An error correction on the dwelling value-added price toward a constant relative price (the unit long run imposed), with the speed estimated (the coefficient policy).
**The measurement** (MATLAB-free, on the ISCL1 dbase `auspac/data/dbase_updated.mat`, 1995–2026, n = 126, Newey–West(4); no bars were set, because this is the design's identification check before any build). Regress AU_PI_Q_DW on a constant, its lag, AU_PIW_GAP and the lagged relative level `rp = AU_P_QDW_LEVEL + AU_PTREND_L − AU_P_QNM_L` (full levels, as Check RP reads them):

| specification | γ (on rp(−1)) | other |
|---|---|---|
| no EC (the law's form) | — | ρ 0.346 (t 3.58), φ_w −0.006 (t −0.07) |
| EC to the market price, constant target | −0.0029 (t −0.54) | ρ 0.349, φ_w −0.004 |
| EC to the consumption deflator | −0.0016 (t −0.34) | |
| EC with a deterministic trend in rp | −0.0895 (t −4.21) | trend +0.0379/q (t 4.19) |

- **Reading.** The history shows no error correction toward a constant dwelling-to-market relative price. rp rises from about +20 (mean) to +45 (2026); the dwelling VA price has outrun the market price by roughly 1.7 % a year. A speed is significant only around a deterministic trend. Imposing that trend would put a permanent relative-price drift in the long run, against balanced growth.
- **The coefficient policy blocks the design as ruled.** The speed is unidentified against the theory target (|t| < 0.6). A calibrated speed, for example γ = −0.05, would sit about 8.7 se from the estimate: a stylised fact imposed against the data (CLAUDE.md hard rule). **M3(a) is not built.** Check RP (M3b) keeps ratcheting the property.
- **For the principal:**
  - (i) disclose and stop;
  - (ii) an EC toward a trend relative price, which needs a BGP decision: should dwellings' relative price trend in the model's long run?
  - (iii) an EC toward rents or house prices (a different anchor; the data needs a check).
  - Option (i) is recommended, with the M3b ratchet standing.
- **Side finding, not chased.** The law's coefficients ρ 0.6848 / φ 0.0967 are PORTED from the frozen reference (`dwelling.m:282`, `pprod('rho_pdw')`, `pprod('phi_w_pdw')`). An unrestricted OLS on the dd history gives ρ 0.35 and φ ≈ 0 (t −0.07). Re-estimating them is a separate row, owed to the principal.

## Addendum M (2026-11-07, ruling R416 item (3a)): row M2(a) scoping — the design, not built in batch D
**The data** (MATLAB-free, `data/abs_rba/abs_5204_gfcf_by_industry.xlsx`, ABS 5204 Table 64, column 6 "Agriculture, forestry and fishing; GFCF: chain volume measures"). Annual (FY) only, 1960–2025; there is no quarterly farm GFCF.

| FY | 1995 | 2000 | 2005 | 2010 | 2015 | 2020 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|---|---|---|---|
| farm GFCF / AU_IB_NM | 13.2 % | 12.6 % | 10.8 % | 7.8 % | 7.5 % | 5.9 % | 6.3 % | 5.5 % | 4.2 % |

- **Reading.** The farm slice of the non-mining business investment the host fits is not a constant: it falls by two thirds over the sample. So the host's history carries a trend that is not market-sector investment. (5.0 % of the 2025 capital stock and 9.7 % in 1993 were measured at M2c.) Units caveat: chain volumes are not additive, so a share is an approximation.
- **Touchpoints.**
  - Joint equations reading AU_IB_NM or AU_KB_NM: AU_ABS, AU_DLN_IB1, AU_IAD_E_L, AU_IAD_L, AU_IB, AU_KB, AU_KB_NM, AU_QN_NM_L, AU_Q_GAP, AU_Q_NMK_DEM_L, AU_YER.
  - Builders: `auspac/data/build_dbase.m`, `blocks/business_inv.m`, `imports.m`, `fiscal.m`, `supply.m`, plus `data/build_market_sector_capital.m` (capital, Table 63) and the IAD weights (farm investment's own import content: the IO bridge has none).
- **Design choices the build needs, each a specification decision:**
  - (1) the quarterly farm GFCF history: plain Denton on the FY totals (no quarterly indicator exists; disclosed), or Denton on AU_Q_AG;
  - (2) farm investment in projection: exogenous at its launch share of farm output (the FS3 farm-inventory precedent) or a farm accelerator;
  - (3) whether AU_IB keeps it (GDP and expenditure unchanged), with AU_IB_NM ex-farm re-estimated;
  - (4) its import content in the IAD index (none on the bridge: a typed value, or the non-mining content).
- **Decision.** M2(a) is a multi-object row with four specification choices. It is not built in batch D, which lands M9(a) alone (M3(a) stopped at Addendum L). Recommended: (1) Denton on AU_Q_AG, (2) exogenous at the launch share, (3) AU_IB keeps it, (4) the non-mining content. This goes to the principal as written, or is built as batch E on confirmation.
**Addendum K result (attempt 2, `evidence/m9_clone/`).** **Tier 0 PASS.**
- **K0:** the joint law reproduces the clone's history to 4.3e-14 over 132 quarters; Check H PASS. **K1:** only res_AU_PI_Q_M moved. **K2:** US-inflation arm mining VA Q200 −4.1186 → −0.0214 %. **K3:** no-shock GDP 0.0014 %.
- **K4 (disclosed).**
  - **Re-estimate:** FY slope 1.2454 on the real A$ regressor (record's nominal one about 1.06); α0 0.9333 → 1.0958, α1 −0.0203 → −0.0238. The long-run commodity multiplier (α0+α1)/(1−ρ) is 1.17 → 1.38.
  - **The history fit is worse:** res_AU_PI_Q_M sd 5.85 → 6.75 %/q. Quarterly, the mining deflator tracks the nominal TWI more closely than the real A$ price.
  - **The no-shock mining price level rises 4.76 pp by Q40** (nominal mining VA +4.9 %). It is the larger multiplier acting on the baseline's real-exchange-rate convergence (S_GAP + S_BAR −22.8 → −3.6 over Q1–Q40): about 0.21 × 19 pp plus lags. Real GDP moves 0.0014 %.
  - **eps_tot_perm:** mining VA +14.3 → +16.2 % at Q200; R0 consumption +0.143 → +0.104 % (the screen's one MOVE); GDP +0.509 → +0.499 %.
  - **US-inflation arm:** GDP −0.020 → −0.041 %, consumption −0.047 → −0.113 % at Q200, as Addendum J predicted (the oil and fuel instances remain).
- **Screen M9C1:** RC PASS. R0 panel: 0 sign, 0 band, 1 move. LR 188 PASS / 0 FAIL. S6 stops on the single standing W3e row: AU_HH_COR ρ1 0.99730 (record 0.99658; bar 0.99288); the witness 1.51e-3 is INVARIANT; plant 2 FIRES (4.73e-2). **Read provisionally as the standing miss (the RX1 / FS3 / IS-A / IS-B / IS7 precedent), for the principal to confirm or reverse; no bar moved.** Batch D lands M9(a) alone (tag ISDL1).

## Addendum N (2026-11-07): the batch D landing ISDL1 (M9(a); register §1.-1144)
- **Live.** `apply_M9a.py --root` the repo; the joint 55e9c89c230d has 0 diff lines against the M9(a) clone.
- **ISDL1: NO KILL; scoreboard EXIT CONDITION MET.**
  - D0, D1, D3, D4 anticipation and D5 PASS.
  - **D2′ PASS:** MCE eps_tot_perm consumption +0.7602 → +0.6228.
  - W3e ρ1 0.99730.
- **Every Addendum K bar held at the landing.** Check RP's LR5 relp_m rows grew ×1.174, the multiplier ratio; re-pinned. J2's +10.2 % prediction landed at +10.6 % in R0, but through the re-estimation, not the AU_PCM_F_L mechanism it named (that mechanism is inactive on eps_tot_perm). The prediction is recorded as MISSED in mechanism.

## Addendum O (2026-11-07, ruling R418, register §1.-1146; fixed before either light run is read): batches E1 (M6(a) + M9b) and E2 (M2(a)) under THE LIGHT BATTERY
**The test** (`auspac/run_light.sh`, R418): one wall — the model converges in R0, MCE and HY (the class table's PF and HY no-shock references converge; D1 every regime solves the standard shock set). The pilot gate, Check H and Check RC stay correctness walls. Everything else is a printed read; no per-row seam bar kills (Addendum G's G3 among them).

**E1** (`tools/apply_M6a.py`, `tools/apply_M9b.py`, `tools/ise1_light.sh`, tag ISEL1).
- M6(a): the market deflator's published FYs are interpolated on the domestic final demand IPD; the four extrapolated quarters (2025Q3–2026Q2) keep the record's values. Scratch build: C1/C2 PASS, market q/q commodity correlation −0.220 → +0.162 (FY +0.202), splice step +0.233 %, max deflator change 1.34 %; 2025Q3–2026Q2 identical to the record.
- M9b: AU_P_FUEL_AUD_L and AU_P_OIL_AUD_L = the US$ price + AU_S_GAP + AU_S_BAR + 100·AU_XUSD_W + AU_PQ_NM_CYC + au_m9b_lvl (launch level kept by the constant; histories by the same law).
- **Reads, predicted before the run:** E1 converges. The foreign price-level arm (`m9_t0.m`, one-quarter res_AU_PIBAR_US 0.25) leaves GDP and consumption at Q200 within ±0.005 % of zero (ISDL1: −0.041 / −0.113 %; Addendum J measured exactly 0 for all three conversions on the joint). The class table moves little: no sign change, every cell within 0.03 except possibly CPI and import-price legs on eps_s and eps_tot_perm (the pilot re-fits the export-price, energy-import and food laws on the new oil and fuel histories).

**E2** (`tools/apply_M2a.py`, `data/build_farm_gfcf_q.py`, tag ISEL2; after E1).
- The four choices of Addendum M as recommended; AU_KB_AG, a farm capital stock on ABS T63, keeps farm capital in AU_KB and AU_K (aggregate potential).
- **Reads, predicted:** E2 converges. The non-mining investment host re-estimates on a series whose farm slice fell from 13 % to 4 %, so its target constant and speeds move; the class table's business investment legs move by less than 10 % of their record values (farm is 4 % of the launch flow and does not respond: it is exogenous), and GDP legs within 0.02. The no-shock path: AU_KB_AG converges to its trend flow/stock ratio; disclosed, not walled.

**Addendum O, E1 result (`evidence/ise1_light/chain.log`, `auspac/ledger/ISEL1.done`, `BATTERY TIER light`).** **CONVERGES in R0, MCE and HY.**
- Pilot ALL PASS (5 min), joint f9720639e24a; Check RC PASS (YUP −0.0522, record −0.0511). PF and HY no-shock references converge (relres 2.1e-14 / 2.6e-14); D1 PASS. 48 min in all (the class table ran without the PF setup cache; `run_light.sh` now sets it, as the landing battery does).
- `prices ROW M9b: au_m9b_lvl = −101.05` (eL minus the real A$ rate at 2026Q2: the two levels sit on different bases, so the constant is large; the launch levels of the oil and fuel A$ prices are unchanged by construction).
- **M9b's purpose, measured:** the foreign price-level arm (`t0_e1.csv`): AU_PCM_F_L +3.571 at Q200, AU_E_L −3.571 (the control: the shock reached the price level), mining VA price 3e-10, GDP 1e-7 $bn: **GDP and consumption +0.0000 %** at Q200 and Q40 (ISCL1 record −0.020 / −0.047 %; ISDL1 −0.041 / −0.113 %). Prediction (±0.005 %) met.
- **IRF read:** D2 20/20/20 of 40 (unchanged); D2′ PASS; D3 PASS (8 standing, 0 regained); CLASS DIFF3 0 sign, 0 move (> max(0.01, 10 %)), 0 lost, of 624 cells. The largest changes: eps_s imports +0.035 in each regime (R0 1.066 → 1.101, about 3 %), eps_tot_perm MCE consumption +0.623 → +0.639, eps_s GDP −0.015. **My bound of 0.03 outside the price legs is exceeded once**, by the eps_s import-volume cell (0.035): recorded as a miss of the bound, not of the reading.

## Addendum P (2026-11-07, ruling R419, register §1.-1148; fixed before the light run): batch E3 — M6b + DW-E (`tools/apply_E3.py`, `tools/pdw_ols.m`, `tools/ise3_light.sh`, tag ISEL5)
- **M6b, scratch build:** C1 PASS; non-market q/q commodity correlation +0.426 → **+0.089** (FY +0.087), dwellings +0.192 → **−0.177** (FY −0.212); max deflator change 2.0 % / 2.4 %; the extrapolated quarters and the market series unchanged (max diff 0).
- **DW-E, the preview that changes the expectation:** an AR(1) with a constant on 100·dlog of the dwellings deflator is 0.343 on the record's history and **0.829 on the M6b history**. So Addendum L's 0.35 was mostly the GDP-IPD indicator's within-year noise, and the ported 0.6848 was not the outlier I took it for.
- **Predictions:** pdw_ols ρ in 0.70–0.90 (above the ported value); φ insignificant (|NW t| < 2); the model converges in R0, MCE and HY; no class cell moves beyond max(0.01, 10 %) (Tier D at ρ 0.35 moved none; the class table carries no dwelling-price leg).
- **Disclosed either way:** with no quarterly ABS dwelling VA price, its quarterly persistence partly reflects the interpolation indicator (now CPI rents, a smooth series); the estimate is the dd history's, not a structural fact.

**Addendum P result, ISEL5 (rho and phi both estimated; `evidence/ise3_light/chain.log`).** **CONVERGES in R0, MCE and HY** (PF / HY no-shock relres 2.6e-14 / 2.5e-14; D1 PASS); pilot ALL PASS, joint f94b3c811436; RC PASS.
- `dwelling_deflator ROW DW-E`: **rho 0.8364 (NW t 15.99)** — inside the predicted 0.70–0.90; **phi −0.0757 (NW t −2.01)** — the prediction (|t| < 2) MISSED by a hair, and the sign is wrong for a sector with almost no labour input. Constant +0.0509 %/q, n 132 (1993Q3..2026Q2), residual sd 0.412 %/q.
- IRF read: D2 21/20/20, D2′ PASS, D3 8 standing; CLASS DIFF3 0 move, **3 sign** — eps_eff_bar MCE quarterly CPI (−0.0285 @Q3 → +0.0285 @Q9; it flipped the other way at ISEL4), eps_pop_barB HY quarterly CPI (−0.0520 @Q3 → +0.0511 @Q8), eps_ustarA HY y/y CPI (−0.1791 @Q4 → +0.1770 @Q10). All three are PEAK-LOBE switches: each path has an early negative and a later positive lobe of nearly equal size, the higher persistence (CPI reads the dwelling price through its rent term) lifts the later lobe past the earlier, and the early values barely move (LEAD −0.0700 → −0.0695 @Q2 on the third). Not reversals.
- **The principal ruled R420 on this result** ("do the second (impose phi=0)"): phi IMPOSED 0, rho re-estimated with it fixed (`tools/apply_E3b.py`, `tools/ise3b_light.sh`, tag ISEL6).

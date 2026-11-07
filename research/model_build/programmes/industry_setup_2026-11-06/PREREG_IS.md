<!-- model-sha1: 4b78d43274ee1ec61f62aaf4ee51ba87f5b9cc5f | repo-head: 5b593f1 | flags:  | written: 2026-11-06 -->
# PREREG IS: the industry-setup review's fixes (programme IS)

**Instruction (the principal, 2026-11-06):** "do all of them, dont stop for review. push through to landing all of them". This refers to the recommendations of `research/audits_reviews/industry_setup_review_2026-11-06/REVIEW.md` (register §1.-1138): H1, H2, the FS3 consequence M1, and H3 with M7, which I had said needed the principal's ruling. The instruction is that ruling: H3 and M7 are built.

This prereg is fixed before any clone run. The record is joint 4b78d43274ee (FSL1, Amendment 64).

Tools:
- `tools/apply_IS.py --root <tree>` applies IS1–IS4 (34 edits; every anchor asserted once).
- `auspac/auspac_ref_year.m` and `auspac/nmk_io_contents.m` are the two shared helpers.
- `tools/is_chain.sh` (clone) and `tools/is_land.sh` (live).
- `tools/is_t0.m` and `tools/is_read.py` (Tier 0).
- IS5 needs no clone: `check_sector_layer.py` and the disclosure, done at landing.

## 1. The rows

### IS1 (H1): the ABS reference year, found from the IPDs
`build_sector_layer.m` and `fiscal.m` call `auspac_ref_year.m`. It returns the financial year in which the ABS HFCE IPD averages 100, cross-checked on `ipd_ib` and `ipd_m` (each within 0.25). The expected answer is 2023-24.

The A2 branch (the principal's ruling for truncated builds) is unchanged.

### IS2 (H2): the non-market contents
Each `au_n_*` (consumption non-rent and rent, business investment, mining capex, dwellings, government investment, three export legs) becomes:
- the IO bridge content × (1 − tlsp_k)/(1 − tax_k), the basis factor Check IOA applies;
- with no s_n.

Government consumption `au_w_nm_g` is unchanged: its factor is exactly 1, which is asserted.

Other changes:
- The SCALE half of supply.m's C-A3-2 is retired with s_n. The per-leg doubling checks stay.
- fiscal.m sets `au_n_gi` from the same function.
- The declared constant `au_yhat_nmkdem_const` is re-derived by fiscal.m (zero-mean on history, unchanged code).

### IS3 (H3): the market-gap state's expenditure measure
`AU_YHAT_DOM` reads `diff(log(AU_X_NR))`, the non-resource non-farm exports, with `au_ldsh_x` set to the launch X_NR/YER share (0.0989 against 0.2480). It loses `AU_IV_M − AU_IV_M(−1)`.

The history (build_dbase.m) and supply.m's C-E3 reconstruction follow. The resource-export block moves ahead of the YDOM loop, unchanged.

`AU_IV_M` stays, read only by the reporting `AU_Q_DIV_L`. The insulated belief VAR is not touched as a design: only the history of one of its states changes, as ROW FS3 already did.

### IS4 (M7): the non-market gap law
supply.m estimates `au_rho_nmk` and `au_beta_nmk_c` as follows:
- OLS of `AU_YHAT_NMK_GAP(t) − beta_nmk_xed·AU_YHAT_US(t)/100` on `AU_YHAT_NMK_GAP(t−1)` and `AU_YHAT_NM_DEM(t−1)`;
- no constant, 1995Q1 onward, Newey–West(4);
- `beta_nmk_xed` stays at production's 0.08 (its joint estimate has t 0.46).

**The adoption rule (fixed here):** adopt the estimates when production's +0.12 is rejected against the estimate at |t| > 2 and 0 ≤ ρ < 1. Otherwise keep production's values and disclose.

Tier 0 on the record's history (python, `dbase_updated.mat`): ρ 0.1361, beta_c −0.2571 (NW t −1.98 against 0, −2.9 against +0.12). So the rule adopts. fiscal.m reads both from supply's parameter file.

### IS5 (M1): the FS3 consequence
- Disclosure 52 gets the farm supply shock's offset in the other sectors at Q1.
- Check SEC gains a ratchet on that number, pinned after this batch lands (a MEASURED pin).

## 2. Predictions and bars (Tier 0: `is_read.py`, R0, record vs clone; the screen; the battery)

| # | Prediction | Bar | Kind |
|---|---|---|---|
| P0 | The clone pilot is ALL PASS. It prints `FOUND = 2023-24`. IS4 prints ADOPTED with ρ within ±0.05 of 0.136 and beta_c within ±0.05 of −0.257. The IS2 contents land to 1e-15. | pilot / FOUND ≠ 2023-24 = KILL; IS4 estimates outside ±0.05 = disclose | wall |
| P1 | IS1's purpose: each sector's nominal VA equals ABS current-price VA (`data/au_industry_deflators_q.csv` nom_k/1000) on history from 1995Q1. The record fails this at mining 1.12007, farm 0.79623, non-market 0.92074, dwellings 0.89128, market 0.94029 (measured). | max \|ratio − 1\| < 1e-3; KILL ≥ 1e-2 | wall |
| P2 | IS2 changes the non-market VA response (peak over Q1–12, clone/record). Government consumption: ratio 1.00–1.25. Consumption: ratio 0.75–1.00. | disclose | purpose |
| P3 | IS3: on eps_s, AU_YHAT_NM at Q8 is below the record's (the resource-export leg gone). The sign agreement of AU_YHAT_NM with AU_Y_GAP on eps_i at Q4/8/12 is printed. | disclose | purpose |
| P5 | The no-shock R0 path against the record, Q1–Q40: GDP max \|Δ\| < 0.10 %. Consumption, non-market VA, exports, the exchange-rate gap and the nominal shares are printed. | GDP: KILL above 0.20 %; the rest disclosed | launch seam |
| P6 | The screen (`run_screen.sh IS`): pilot, Check RC, R0 class table, LR mini with every FAIL/MOVING row diffed against lr_pin, PF walls, MCE form. W3e is the record's standing miss (R404/R407; the FS3 reading). | a new LR FAIL, a new PF wall, a Check RC fail = KILL | wall |
| P7 | The landing battery reads NO KILL, with every D-row read. | as the battery | wall |

## 3. Kill clauses (stop; never re-tune a bar after its result)
- The pilot aborts, or its gate fails. The reference year is not 2023-24.
- P1 ≥ 1e-2.
- The GDP launch seam is above 0.20 %.
- A new LR FAIL. A PF wall other than the standing W3e. Check RC fails.
- A D-row kill at the battery that is not standing.

On a kill, the batch is bisected. IS1 is a data fix with its own wall (P1); IS2+IS4 change parameters; IS3 changes an equation and a history. The rows are re-screened separately, and any row that survives lands on its own. No bar moves.

## 4. What Tier D can and cannot see
Tier D (`run_dev.sh IS_A`, `DEV_MCE=1`) ran IS2 (`DEV_SET` contents), IS3 (`tools/is_dev_patch_ynm.py` plus `au_ldsh_x`) and IS4 (`DEV_SET` ρ, beta_c) on the record joint. That covers the R0+MCE class panel and the R0 LR mini.

It cannot see:
- IS1 (data and launch constants);
- IS3's history and belief re-estimation;
- the re-derived constant.

The clone screen is their first test (the Tier D-first rule, disclosed).

## Addendum A (2026-11-06, after the clone chain; `evidence/is_clone/chain.log`)
**Tier D** (`evidence/dev_IS_A.log`): IS2+IS3+IS4 on the record joint gave 0 sign changes, 2 moves (dwelling investment on eps_s and eps_wdr) and 0 peak-quarter changes over 403 R0+MCE cells. The R0 LR mini was 96 PASS / 0 FAIL.

**Clone pilot ALL PASS** (joint fb811527c9e7, syntax 0 issues). **P0 PASS:**
- `reference year FOUND = 2023-24`, with the HFCE IPD 0.000 off 100;
- IS4 ADOPTED: ρ 0.1361 (NW se 0.128), beta_c −0.2571 (NW se 0.130; t −1.98 vs 0, −2.91 vs production's +0.12). Both are equal to the Tier 0 values;
- the IS2 contents landed; S_p at the typed weights is 0.1668, against w_qn_nmk 0.1849 (which the retired closure forced to 1).

**Tier 0** (`evidence/is_clone/is_t0.txt`): **IS T0 BARS PASS.**
- **P1 WALL PASS:** nominal VA / ABS nominal − 1 is at most 9.4e-4 (mining), 5.4e-4 (farm), 2.9e-4 (non-market), 6.0e-4 (dwellings) and 7.8e-5 (market), over 122 q. The record was at 1.120 / 0.796 / 0.921 / 0.891 / 0.940. The remaining constant offset is the quarterly IPD average against the annual base [inferred].
- **P2 PASS:**
  - non-market VA on eps_g is ×1.091;
  - on eps_c it is ×0.802.
- **P3 MISSED, disclosed:** on eps_s at Q8, AU_YHAT_NM is +0.00370 against the record's +0.00332, not lower. Resource exports barely respond to the exchange rate, so removing them changes little on this arm. The state's sign disagreement with AU_Y_GAP at Q8–Q12 (eps_s) and Q12 (eps_i) remains: it comes from the damped-growth-accumulator design (R355's filed re-specification), which IS3 does not change. IS3 removes the mining and farm content only.
- **P5:**
  - GDP launch seam 0.070 %: PASS;
  - consumption 0.127 %: DISCLOSE;
  - non-market VA 0.186 %: PASS;
  - exports 0.069 %: PASS;
  - AU_S_GAP 0.144 pp;
  - launch AU_SHE_X 0.2416 → 0.2344;
  - AU_YEN 736.8 → 748.9 $bn.

**Screen** (`evidence/is_clone/screen.log`):
- Check RC PASS (YUP −0.0526, NADD −0.00034);
- S4 R0 panel: 0 sign, 0 band, 4 moves of 208 cells (eps_wdr);
- S5 LR mini: 188 PASS, 0 FAIL;
- S6: W2 PASS, MF PASS; the W3E-R witness is 1.24e-3 (INVARIANT); both planted wedges FIRE (3.65e-2);
- **W3e: the record's single standing row, AU_HH_COR, ρ1 0.99433** (FSL1 0.99328, bar 0.99288; further from the bar by 0.00105, disclosed);
- token `STOP at S6 PF gates (W3e)`.

**P6 is read as on FS3** (PREREG_FS3 Addendum A, the RX1 precedent): no PF wall other than the standing W3e, so not a kill. The landing battery's walls decide. That reading is the principal's to confirm.

## Addendum B (2026-11-06, after the landing battery; `evidence/is_land/chain.log`, `auspac/ledger/ISL1.done`; register §1.-1140)
**Live:** `apply_IS.py --root` the repo; pilot ALL PASS (FOUND = 2023-24, IS4 ADOPTED at the clone's values); joint fb811527c9e7, **0 diff lines against the screened clone**; Check RC PASS.

**P7, the landing battery ISL1: NO KILL.** Every D-row read:
- D0 PASS (993 rows, 0 failing); D1 PASS; D2′ PASS;
- D2 18/18/19 → 18/19/19 (MCE eps_i imports into the band);
- D3 PASS, 9 standing: FSL1's 8 and one new R50 lobe crossing (MCE eps_eff_bar/CPI y/y, |−0.1062| against |+0.1064|), pinned OPEN by `--repin`, adjudication owed;
- D4 disclosed, anticipation PASS;
- D5 PASS with W3e the standing miss (as at the screen: ρ1 0.99433, witness INVARIANT, plant 2 FIRES).

Scoreboard EXIT CONDITION MET. No bar moved.

**Found at landing, not predicted:** Check H flagged AU_QN_G_L. `build_dbase.m` builds its history with the reference's `n_gi`, a seam `apply_IS.py` missed (IS2 set the parameter in supply.m and fiscal.m, not in the history builder). The state has no reader except its own law, so no other path moves. It is pinned OPEN; the fix rides batch B.

**IS5 done:**
- disclosure 52 extended (the farm leak, −0.8174 per $ at Q1, unchanged by IS1–IS4);
- Check SEC S6 with `auspac/aux/sector_leak_pin.txt` (MEASURED, tolerance 0.05); its negative control fires.

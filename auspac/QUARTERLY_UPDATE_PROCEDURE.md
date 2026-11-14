# Quarterly vintage update: the dd-form model's procedure (row FC2, register §1.-609)

This is what a forecaster does when a new quarter of data arrives. It was **rehearsed on 2026-09-25** by rolling the launch back one
quarter (2026Q1 → 2025Q4) in a separate git worktree. The four source files that reach 2026Q1 lost their last row, and everything
downstream was re-run. The timings, hand acts and changed quantities below were **measured in that rehearsal**, not estimated.
Evidence: `research/model_build/programmes/dd_form_production_workflow_2026-09-25/evidence/fc2_rehearsal/`.

## The steps

| # | step | command (repo root) | wall-clock (rehearsal) |
|---|---|---|---|
| 1 | Add the quarter to the raw sources. ABS for Australian series, FRED for foreign; builders read raw files. The four that set the launch are `data/manual_data_quarterly.csv`, `data/model_data_quarterly.csv`, `data/wdr_observable_q.csv` and `data/abs_rba/abs_5206_vol.csv`; the real exchange rate `data/abs_rba/rba_f15_real_exchange.csv` (row SP.P6) must reach it too. The others (deflators, mining and dwelling investment, labour) end a quarter earlier; that is the **source-file stagger**, and the pipeline tolerates it (see FC2a). | by hand / the data builders | — |
| 2 | Pilot: `build_dbase`, all blocks re-estimated, joint model built | `$AUSPAC_MATLAB -batch "run('auspac/run_pilot.m')"` | **101 s** |
| 3 | Judge the pilot **by its log**: `grep "PILOT: ABORTED" <log>` must be empty. ⚠ The tracked `gates/pilot_gate_report.txt` still reads ALL PASS after an aborted run, because the abort happens before it is rewritten. | — | — |
| 4 | Re-calibrate the rebased baseline's steady-state scalars (YUP, NADD, MUP) | `zsh auspac/run_unconditional.sh 200`, then `python3 auspac/aux/check_rebase_calibration.py` | **248 s** |
| 5 | Projection plus conditional paths (the FC1 instrument: baseline by carry, policy-rate / commodity / world-demand paths, walls S1–S4) | `$AUSPAC_MATLAB -batch "addpath('research/model_build/programmes/dd_form_production_workflow_2026-09-25/tools'); fc1_forecast_mode"` | **73 s** |
| 5b | Re-run the LANDING example scenarios (every `specs/EXAMPLE_*.json`) so Check SCN S3 reads fresh (row DH6, §1.-675; tiers DB0.5); a user's own scenarios run the same way. The `PHASE_*` set (band twins, optimal control) is owed at the phase close that seals the vintage's record battery (`BATTERY_TIER=close`), not here | `for s in auspac/scenario/specs/EXAMPLE_*.json; do zsh auspac/scenario/run_scenario.sh $s; done` | about 15 min in all (R0 22 s each, MCE/HY about 3 min each) |
| 5c | **The vintage smoke test (ROW DB7.3, register §1.-762), mandatory before any battery:** the no-shock R0 path to 160 quarters must be finite, every price level's growth inside 4 historical s.d., the u-gap inside 3 pp, and the +100 bp leg tied to the fired arm (C-EQ). On the 2026Q2 record it reads PASS (tightest: dwelling prices at 3.14 s.d.); a 2022Q2 re-fit does not even reach it (the pilot aborts). A FAIL or NO TOKEN stops the update here. | `zsh auspac/run_vintage_smoke.sh` | ~3 min |
| 6 | Read the R89 adoption decisions (step below). If any flipped, it is a model change and needs the full battery. | `grep -h "ESTIMATED (ROW\|ported (ROW" auspac/blocks/*_block_report.txt` | — |
| 7 | To make the new vintage the record: the full battery, then the landing hand acts (re-pins, parity re-freeze, the §11 table, README §6.2, sector probe) | `zsh auspac/run_step_fast.sh <TAG>` | ~45–55 min |

**Step 2 on a new vintage (programme CO, row CO3):** the business-investment belief companion mints its user-cost persistence from the live `au_rkb_ar_L1` as exported by the PREVIOUS pilot (`aux/auspac_model_object.json`), while `financial.m` re-estimates that parameter later in the same pilot. On a new data vintage the first pilot therefore stops at the `apply_review_rows.m` ROW CO3 build assert; run the model-object export (`export_auspac_model_object`) and then a second full pilot (not `PILOT_REUSE`).

**A projection-only update (steps 1–6) takes about half an hour of machine time**, most of it the landing examples of step 5b (the pilot, recalibration and projection alone are about 7 minutes). Making the new vintage the record adds the battery.

## What moves when a quarter is added, measured

- **Parameters:** 63 of 754 compiled values moved. The largest relative moves are tiny PAC-expectation weights (e.g.
  `h_pac_n_component2_var_AU_G_GAP_lag_1` −5.6e-5 → −8.1e-5). The estimated speeds moved under 2 % (au_n_dy +1.5 %, au_n_pac_L1 +0.5 %),
  and the target constants about 1 %.
- **Calibration scalars:** YUP −0.007275 → −0.007539, NADD −0.007679 → −0.007768, MUP 0.013959 → 0.013066.
- **The R89 adoption decisions did not flip.** Each row kept its verdict and its t moved by at most 0.13. ⚠ **Watch the import EC
  speed (t 1.88 against 1.96).** It is the one estimate close enough to the threshold that a vintage could switch it from production's
  0.048 to AUSPAC's own fit. That would be a discrete model change, and step 7 would then be mandatory.
- **The projection's walls held.** FC1 reported ALL WALLS PASS on the rolled-back vintage.

## Hand acts the rehearsal found (and what was done about them)

1. **Hard-coded vintage dates.** `consumption.m` typed its estimation range as ending 2026Q1, and `financial.m` asserted 2026Q1 and
   2025Q4 as literals. The rehearsal pilot aborted on both. **Fixed by row FC2a**: the end is now the panel's launch, derived as the last
   observed AU_YER, and the asserts are vintage-relative. The user-cost range may end at the launch or one quarter before it (the
   source-file stagger). At the 2026Q1 vintage the compiled model is byte-identical (16dac6acf252).
2. **The stale gate report** (step 3). This is a procedure rule, not a code change.
3. Nothing else needed a hand edit. No path, date or constant outside the two blocks above is tied to the vintage.
   Checked with `grep -rn "2026Q1\|2025Q4" auspac/blocks/*.m auspac/data/*.m auspac/parity/auspac_baseline.m`; the remaining hits are report prose.

## The first real vintage update: the June quarter 2026 (2026-09-29, register §1.-700, battery L167A)

The rehearsal only removed a quarter. Adding one found more than the four launch files above. What a real update needs:

1. **Seven inputs, not four, must reach the new quarter or the one before it.** Besides the four launch files,
   `data/mining_investment_quarterly_cvm.csv`, `data/dwelling_data_quarterly.csv` and `data/labour_macro_series.csv` feed the user-cost
   window (`financial.m`), which may end at most one quarter before the launch; at a new quarter they must advance.
2. **The raw ABS/RBA tables and where they come from** (all reachable by script; the table numbers are the release's own):
   | repo file (`data/abs_rba/`) | release table |
   |---|---|
   | `abs_5206_vol.xlsx`, `_ipd`, `_household_income`, `_industry_gva`, `_hfce`, `_taxes`, `_social_assistance` | 5206 Tables 2, 5, 20, 6, 8, 22, 23 |
   | `abs_5625_07_…capex.xlsx`, `abs_5625_04_…capex.xlsx` | 5625 Tables 7 and 4 |
   | `abs_6202_labour_force.xlsx`, `abs_6202_hours.xlsx` | 6202 Table 1 and **Table 17** (the hours table was renumbered: it carries `A84426277X`) |
   | `abs_6432_643201.xlsx`, `abs_6432_643202_transfers.xlsx` | 6432 Tables 1 and 2 |
   | `rba_i02_commodity.xlsx`, `rba_f11_exchange.xls` | RBA `tables/xls/i02hist.xlsx`, `tables/xls-hist/f11hist.xls` |
   Compare each new file with the old before swapping (same series IDs, last date, revision size); the 2026Q2 swap had no lost IDs.
3. **Builders, in order:** `data/abs_rba/regen_vol_csv.m`, `data/build_model_data.m`, then `build_sector_va_panel`, `build_domestic_deflators`,
   `build_dwelling_data`, `build_mining_investment_quarterly`, `build_nonmining_investment_quarterly`, `build_house_price_spliced`,
   `build_house_price_extended`. ⚠ `build_model_data.m` and `build_dwelling_data.m` are scripts that `clear` the workspace: run each in
   its own MATLAB call, not in a loop.
4. **`data/manual_data_quarterly.csv`** (hand file; never regenerate it with `make_manual_data.m`, which drops the hand rows):
   - `au_gdp_cvm`, `au_consumption_cvm`, `au_coe` equal ABS series (`abs_5206_124`, `abs_5206_87`, `A2302915V` in model_data) EXACTLY,
     so the whole column takes the new vintage;
   - `au_cash_rate`, `au_10y`: mean of the quarter's three monthly values of RBA F1.1 `FIRMMCRT` and F2.1 `FCMYGBAG10` (reproduces the
     stored cells exactly);
   - `au_cpi`: RBA G1 `GCPIAG` (new base) × 143.6/99.73 onto the old base, rounded to two decimals;
   - `au_employment`, `au_nm_investment_cvm`: growth-spliced onto the stored previous quarter (their history is not one source vintage);
   - `us_pi`: 100·Δlog of the quarterly mean of BLS `CUSR0000SA0` (= FRED CPIAUCSL; reproduces the stored cells);
   - `us_ygap`: FRED and CBO are unreachable from this machine, so it is carried forward with BEA real GDP growth (`A191RX`,
     `NipaDataQ.txt`) and potential extrapolated at the mean of its last four implied quarterly growth rates. **Disclosed construction** —
     now CODE: `python3 data/build_us_ygap.py --fetch` prints the rebuilt carried quarters against the stored ones and `--write` carries the
     column forward (row DB7.5, §1.-769; BEA revisions move earlier carried cells, so the builder refuses to overwrite them without `--force`).
     ⚖ **R317 (§1.-971): at every vintage TRY CBO first** — fetch FRED `GDPC1`/`GDPPOT` (or CBO's potential-GDP data file) into
     `data/abs_rba/fred_gdpc1.csv` / `fred_gdppot.csv` and run `--route fred`, which replaces the carried quarters with CBO's potential;
     carry forward only when that route is unreachable, and say so in the vintage's register entry.
5. **`data/labour_macro_series.csv`** is built by `python3 data/build_labour_macro_series.py` (row DB7.5, §1.-769; `--write` after the
   6202 and 5204 workbooks are refreshed; the check run must print REPRODUCES on the committed cells first). Its construction, which the
   builder reproduces cell by cell: unemployment, participation and labour force are quarterly means of `A84423050A`, `A84423051C`,
   `A84423047L` (complete quarters; the row date is the quarter's first month); hours per worker is the mean of `A84426277X` divided by the
   mean of `A84423043C`; capital is 5204's ALL INDUSTRIES net capital stock (`A2422574C`) minus Agriculture (`A3347245A`), the June value on
   the Q2 row, linearly interpolated and continued at the last annual step past the last June observation; the cash rate is the manual
   file's F1.1 quarterly mean; non-farm value added (not read by the model) is carried from the committed file.
6. **World demand** (`data/wdr_observable_q.csv`): FRED is unreachable, so `python3 data/refresh_wdr_raw.py <old_cache> data/wdr_raw`
   rebuilds the legs from the OECD (QNA, IMTS) and BEA with overlap checks, then
   `WDR_RAW=data/wdr_raw python3 data/build_wdr_observable.py --write-observable`. The builder's end quarter is now derived from the data.
7. **Order after the data:** pilot (judge by the log) → recalibration (`run_unconditional.sh 200`, Check RC) → FC1 → the fast battery →
   the landing hand acts (the two re-pins, README §6.2, parity re-freeze with `--refreeze --register=`, the two paper tables, the sector
   probe) → the example scenarios (their C-STAMP needs the battery's class table) → the disclosure lines quoting record numbers → the
   guard sweep.

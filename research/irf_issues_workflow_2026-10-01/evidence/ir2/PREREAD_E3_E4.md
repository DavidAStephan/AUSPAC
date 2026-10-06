<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-05, MATLAB-free pre-reads during IR1's runs (not a row closure) -->
# IR2.E3 / IR2.E4 pre-reads (code only; the rows' measurements are still owed)

## E3 — F4, AU_IG one quarter late `[stated]`
- `dd_twin/data/build_dbase.m:145` builds the grid key 0-BASED: `qkey = @(d) year(d)*4 + floor((month(d)-1)/3)`, `mk = qkey(T.date)`.
- `data/pac_blocks/matlab_io/load_abs_csv_col.m` returns a 1-BASED key `yq = year*4 + quarter` (also on its `get_series` redirect).
- `build_dbase.m:404-408` reads AU_IG with `load_abs_csv_col(..., 115)` and aligns `align_on(igk, igv, mk)` — an EXACT key match
  (`build_dbase.m:1653`), so ABS quarter q lands on grid quarter q+1. Line 407 (E1, §1.-715) already subtracts 1 for the cut-off test
  only, not for the alignment.
- It is the ONLY `load_abs_csv_col` caller in `dd_twin/`. The other `build_dbase.m` keys are 0-based and correct: `dkey` (:182,
  `year*4 + quarter - 1`), `wkey` (:365, `... - 1`), and every `qkey(date)` read.
- `data/` callers: **all 22 other callers join the 1-based key only with 1-based keys** (or are row-aligned with a joint mask), so
  AU_IG in `build_dbase.m:404` is the ONLY mixed-convention join in the repo outside `archive/` `[stated, code read 2026-10-05 by a
  read-only Explore subagent; per-caller verdicts: make_manual_data, make_rdp_decompositions, build_model_data, build_dataset, the
  estimate_* blocks (via align_quarters / get_series_yq / load_macro_csv / L2.dates keys), build_block_var, nls/prep_data — all
  SAME-CONVENTION; estimate_inventories_ecm / _stock_ec ROW-ALIGNED]`. The IR4.1 fix is therefore local to `build_dbase.m`
  (convert `igk − 1` before `align_on`), and no `data/` builder needs to change.
- Side note (not a convention defect): `abs_5206_vol.csv` col 106 (A2304095K, business investment) is not in `model_data_manifest.csv`,
  so `make_rdp_decompositions.m:211`, `estimate_pac_business_inv.m:64`, `estimate_bi_simplified_shrinkage.m:147` take the raw parse
  and bypass `get_series`'s `TWIN_DATA_END` cut-off; nothing in `dd_twin/` calls them today.
- **Dependency found:** `AU_REST_DEM` is the GDP-identity remainder (`build_dbase.m:18-21`, ladder row 1.2a nets `AU_IG`), so the
  one-quarter AU_IG shift also sits inside `AU_REST_DEM`'s history. IR4.1 (the F4 fix) therefore changes AU_REST_DEM too.

## E4 — F3, AU_REST_DEM ≤ 0 makes twin_baseline unlaunchable `[stated]`
- `AU_REST_DEM` = AU_YER − (C + IB_M + IB_NM + IH + G + IG + X − M): inventories, the statistical discrepancy and anything the modelled
  components miss (+4.25 % of GDP at 2025Q4, `build_dbase.m:804`).
- `dd_twin/parity/twin_baseline.m:931-936` (`restg = 'bgp'`, the default): `lvl = Xterm(last).data(j); assert(lvl > 0)`, then
  `lvl*exp(g*(1:T))` — geometric growth of a level, impossible from a non-positive launch value.
- ⚠ Because of the E3 dependency, F3's list of failing launch quarters (2019Q2–2020Q2) must be RE-MEASURED after IR4.1, before any
  E4 design is chosen.

## F2 — F5, the R0 conditioning loop's level step `[stated]` (pre-read; the design and its controls are IR2.F2's)
- `dd_twin/scenario/condition_path.m:44-52`: per quarter q, Gauss-Seidel over the legs, `e = tgt(q) − s.(var)(q)` then
  `X(q, instr) += e` (and the belief partner `+= e`). Exact only where ∂var/∂res = 1 (an additive residual in the variable's own units).
- For `AU_G` / `AU_IG` the residual enters `diff(log(.))` (`consumption_joint.mod` :2804, :2813), so ∂var/∂res ≈ the LEVEL ($bn, ~100):
  the step is that many times too large — the forecast evaluation's ~90× overshoot and Newton failure.
- `condition_path_fwd.m:55-63` already builds a measured Jacobian `J` and steps `r += J \ err`: the forward loop is not affected.
- Candidate (a) of the workflow fits the existing loop: measure d = ∂var/∂res per (leg, quarter) by one perturbed simulation on the first
  iteration and step `e/d` (a secant); for additive legs d = 1 to rounding, so the six DH6 examples should reproduce to tolerance —
  that, Check SCN S1/S5 (one loop per regime class), and the forecast evaluation's 2010Q1 conditional run without `log_legs` are the
  controls IR2.F2 owes.

<!-- model-sha1: 8234b53d3a9392df8ef3697b71ffbb3510f90bbf | repo-head: 22f3d012 | written 2026-10-09 02:20, nothing built -->
# SCOPE: DB7.5 — scripted data builders for the two hand-maintained inputs, and the data dictionary for the dd model

**The gap (workflow §9 DB7.5; QUARTERLY_UPDATE_PROCEDURE steps 4–5).** Two inputs the vintage update advances by hand have no committed
builder: `data/labour_macro_series.csv` (269 rows, 1959Q3–2026Q2; read by the user-cost / hours work) and the `us_ygap` column of
`data/manual_data_quarterly.csv` (the US output gap, CBO potential vs real GDP while FRED was reachable; carried forward since §1.-700 with
BEA real GDP growth and a potential extrapolated at the mean of its last four implied growth rates — a disclosed construction).
`data/DATA_DICTIONARY.md` (118 series, 175 table lines) is the 2026-06-22 audit snapshot of the OLD pipeline's inputs; the dd blocks read
through `get_series` and the manifest, and nothing lists which of the 118 they still use.

**What exists to build on (read 2026-10-09 02:15).**
- The four 6202 series the labour file is built from are already quarterly columns of `data/model_data_quarterly.csv` (`A84423043C`
  employed, `A84423050A` unemployment rate, `A84423047L` labour force, `A84426277X` hours; participation `A84423051C` is not — it must
  come from `data/abs_6202_labour_force*.xlsx`); the cash rate is `manual_data_quarterly.au_cash_rate` (the F1.1 quarterly mean, already
  reproduced); capital is annual `data/abs_rba/abs_5204_net_capital_stock.xlsx` continued linearly (the procedure's rule).
- `us_ygap`: no FRED/CBO cache exists in the tree (the `fred_*.csv` under `data/wdr_raw/` are the world-demand legs); BEA's
  `NipaDataQ.txt` is fetched by `data/refresh_wdr_raw.py` (series `A021RX`), so `A191RX` comes by the same call.
- `data/model_data_manifest.csv` names every column of the consolidated files with its source; the dd blocks' `get_series('<id>')` calls
  are grep-able, so the dictionary can be GENERATED: every id a dd block or builder reads, its manifest source, type and last date.

**The build (one session, MATLAB-light).**
1. `data/build_labour_macro_series.m`: reads the five labour columns (four via `get_series`, participation from the 6202 workbook), the
   manual cash rate and the 5204 capital workbook; writes the CSV; on first run prints the cell-by-cell diff against the committed file
   (wall: ≤ rounding, 1e-6 relative, on every stored non-NaN cell; `nonfarm_gva_cvm_sa` left blank for new quarters as today).
2. `data/build_us_ygap.m` + `data/fetch_bea_a191rx.py`: the DOCUMENTED construction (BEA growth, potential at the mean of the last four
   implied growth rates) as code, with the FRED/CBO route (`GDPC1`/`GDPPOT`) behind `--route fred` for a machine that can reach them;
   first-run diff against `manual_data_quarterly.us_ygap` on the carried quarters (wall: equality to the stored precision).
3. `data/make_data_dictionary.py` → `data/DATA_DICTIONARY.md` regenerated for the dd model: the ids read by `auspac/blocks/*.m`, the
   `data/build_*.m` the blocks depend on and `auspac/parity/auspac_baseline.m`; one row per id (source, type, first/last date, readers);
   the old audit snapshot moves to `research/audits_reviews/DATA_DICTIONARY_2026-06-22_snapshot.md`; a Check DICT in the sweep
   regenerates it byte-identically (the Check KL pattern).
4. QUARTERLY_UPDATE_PROCEDURE steps 4–5 and OPERATOR_GUIDE §3 point at the builders; register entry; ledger DB7.5 RULED (instrument).

**Risks.** BEA reachability (curl worked at §1.-700); the participation series' SA variant in the workbook; the capital rule's exact
anchor (the procedure says "continues its linear rule past the last June observation" — the builder must reproduce the stored 2026Q1/Q2
values 8837320 / 8881230 exactly, which pins the rule). No model change, no battery.

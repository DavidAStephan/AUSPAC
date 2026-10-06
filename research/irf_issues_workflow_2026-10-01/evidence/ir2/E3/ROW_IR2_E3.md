<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.E3: F4; Tier 0; nothing built) -->
# ROW IR2.E3 (F4) — AU_IG one quarter late in the record database

Evidence: `../PREREAD_E3_E4.md` (code), `../PREREAD_E3_data_check.txt` (data).
- Code `[stated]`: `build_dbase.m:145` keys the grid 0-based (`year*4 + floor((month−1)/3)`); `load_abs_csv_col` returns 1-based keys
  (`year*4 + quarter`); `build_dbase.m:404-408` aligns them by exact match, so ABS quarter q lands on grid quarter q+1. It is the ONLY
  mixed-key join outside `archive/` (an audit of all 22 other callers; `dkey`/`wkey` in build_dbase are 0-based and correct).
- Data `[stated]`: record dbase 2026Q2 `AU_IG` = 27.892 = ABS March 2026 (A2304108K, col 115); 2026Q1 = 27.386 = ABS December 2025; the ABS
  June 2026 value (27,376) never enters.
- Fix design (for IR4.1): convert the key before `align_on` (`igk − 1`), local to `build_dbase.m`; no `data/` builder changes. LIVE: the
  history moves one quarter, so every estimate reading `AU_IG` and the GDP-identity remainder `AU_REST_DEM` moves (IR2.E4).

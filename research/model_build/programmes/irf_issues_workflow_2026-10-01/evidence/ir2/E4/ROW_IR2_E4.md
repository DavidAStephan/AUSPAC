<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | written: 2026-10-06 (IR2.E4: F3; Tier 0; nothing built) -->
# ROW IR2.E4 (F3) — AU_REST_DEM ≤ 0 makes twin_baseline unlaunchable

Evidence: `../PREREAD_E3_E4.md`.
- `[stated]` `AU_REST_DEM` is the GDP-identity remainder (`build_dbase.m:18-21`: inventories, the statistical discrepancy and whatever the
  modelled components miss; +4.25 % of GDP at 2025Q4). `twin_baseline.m:931-936` (`restg = 'bgp'`, default) grows its terminal level
  geometrically and asserts it is positive, so a launch at a non-positive value fails in every tier (2019Q2–2020Q2 on the record data).
- Because it is a remainder, F4's one-quarter `AU_IG` shift sits inside its history: IR4.1 changes it, so the failing launch quarters must
  be RE-MEASURED after IR4.1 before a design is chosen.
- Design options (to be chosen after IR4.1's re-measure; each must leave the 2026Q2 record launch bit-identical, a C1-style control,
  since the record's launch value is positive): (a) additive growth (level + trend × GDP); (b) grow its SHARE of GDP; (c) hold a window
  mean when the launch value ≤ 0. Also check the class-table and scenario tools for the same assert. Tool row IR4.4.

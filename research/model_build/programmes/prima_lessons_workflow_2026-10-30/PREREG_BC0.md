<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# PREREG BC0 — Prima's exhibits as a comparator family (no model change)

**What runs.** `comparator_arms_probe.m` on the record 0b951ee2b478, arms `mon_100bp` (the class eps_i arm) and the six `prima_*` arms
(BC0.2's table; definitions in the probe, lines `prima_*`), in R0, MCE and HY. `COMPARM_OUTDIR`/`COMPARM_SUFFIX` write into this
folder's `evidence/bc0/`, so the record's CSV and pins are never touched. `COMPARM_DUMP` writes levels for the scorecard.
Paper lines: `research/comparators/comparator_irfs_2026-09-26/boc_prima.csv` (270 rows, eye-read; `boc_prima_NOTES.md`).

**Controls (fixed before the run):**
- **C0:** `mon_100bp`'s R0 and MCE consumption and CPI y/y troughs reproduce the class table's eps_i cells (RVXL3) to 2e-3.
- **C1:** every `gdp_q1` arm has R0 GDP at Q1 = +1.000 % ± 0.005 (the probe's two-pass tolerance). MCE/HY carry R0's scale, so
  their realised Q1 GDP is reported. The scorecard compares their CPI per 1 % of realised Q1 GDP, a linear rescale that is stated.
- **C2:** in `prima_pop_1pct`, `AU_POP_L` is +1.000 % ± 1e-3 at every quarter.
- **C3:** an arm × regime without its row in the report is ABSENT, not a measurement.

**Measured, not predicted** (memory: predict nothing from one equation). Per exhibit × regime: sign, peak and peak quarter, zero
crossing, and AUSPAC ÷ Prima at Prima's peak quarter. Two named outputs:
- (i) the population arm's rent response (`AU_PI_AU_RENT` y/y), the CONTROL for BC2;
- (ii) the monetary arm's CPI and consumption, the "before" for BC1.2/BC2.

A cell beyond ×2 of Prima in either direction is a WARNING (R391: no band), with its mechanism named from AUSPAC's own equations
where the dump allows.

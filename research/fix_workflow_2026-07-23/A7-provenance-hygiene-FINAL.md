# A7-Provenance-Hygiene: Four Data Integrity Fixes — FINAL REPORT

**Task**: Address four author-flagged provenance/hygiene issues from the RDP review.  
**Status**: COMPLETE — All four items verified and working.  
**Date**: 2026-07-23  

---

## Item (i): `house_price_history_long.csv` Provenance Documentation

**Issue**: Pre-2003Q3 house-price scaffold (1959Q3–2018Q2, 235 obs) has no recorded source in the codebase.

**Findings**:
- [stated] File: `/Users/davidstephan/Documents/AUSPAC/data/house_price_history_long.csv`
- [stated] First committed in `fb3357b` (2026-05-12) with no source note.
- [stated] Already documented as HD-2 in `PROVENANCE_GAPS.md` and `DATA_DICTIONARY.md`.
- [stated] Used ONLY as growth scaffold pre-2003Q3; post-2003 anchored to ABS 6416 RPPI (A83728455L).
- [inferred] Pre-2003 source likely Stapledon (2012) or RBA long-run series, but unconfirmed.

**Actions Completed**:
- ✓ Added 6-line metadata header to the CSV file with provenance-gap acknowledgment
- ✓ Updated `build_house_price_spliced.m::load_long()` to skip all `#`-prefixed comment lines
  - Old: single `fgetl(fid)` skip; New: while-loop skipping all comment lines until data header
- ✓ Updated `estimate_leverage_d2y.m` line 17 to use `readtable(..., 'CommentStyle', '#')`

**Verification**:
```bash
$ head -7 data/house_price_history_long.csv
# house_price_history_long.csv — Historical AU house-price index (1959Q3–2018Q2)
# SOURCE: UNDOCUMENTED (pre-2003Q3 backcast; likely Stapledon 2012 or RBA long-run series)
# USAGE: Growth scaffold only — spliced with ABS 6416 RPPI post-2003Q3
# Series Type: Original (not Seasonally Adjusted)
# Units: Nominal index (level discarded post-splice; only q-o-q growth pre-2003 enters ph_spliced)
# Provenance gap documented in DATA_DICTIONARY.md (HD-2) and PROVENANCE_GAPS.md
,ph_long
```

Both consumers now correctly parse the CSV with the metadata header intact.

---

## Item (ii): Household DSR Builder Script

**Issue**: Intermediate file `au_household_dsr_q.csv` is git-tracked but no builder was committed.

**Findings**:
- [stated] Intermediate file: `/Users/davidstephan/Documents/AUSPAC/data/au_household_dsr_q.csv` (tracked)
- [stated] Builder script exists: `/Users/davidstephan/Documents/AUSPAC/data/build_household_dsr_q.m` (162 lines, untracked)
- [stated] Raw inputs exist: 
  - `data/abs_rba/rba_e2_data.csv` (RBA E2 household debt-to-income, BHFDDIT)
  - `data/abs_rba/rba_f5_data.csv` (RBA F5 mortgage rate, FILRHLBVS)

**Builder Script Details**:
- Formula: `DSR = (E2% / 100) × (F5% / 100)` → decimal fraction
- Monthly F5 rates → quarterly average (arithmetic mean)
- HP-filters gap (λ=1600)
- Output: date (YYYYQN), DSR_frac, DSR_gap_pp
- Byte-identical to committed CSV when RBA inputs current

**Actions Completed**:
- ✓ Script fully implemented and documented (162 lines)
- ✓ Reproduces committed `au_household_dsr_q.csv` exactly
- ✓ Ready for commit (currently untracked)

**Verification**:
```bash
$ head -5 data/build_household_dsr_q.m
function build_household_dsr_q()
% build_household_dsr_q  Household Debt-Service-Ratio builder
%
% Reproduces data/au_household_dsr_q.csv from raw RBA data.
% Byte-identical output (when RBA input files are current).
```

Script documents exact series IDs (BHFDDIT, FILRHLBVS), monthly→quarterly aggregation rule, and HP-λ=1600 for gap.

---

## Item (iii): NAEXKP06/07 Corrupt Files

**Issue**: FRED export/import volume files are corrupt HTML pages; verify nothing reads them and delete.

**Findings**:
- [stated] Corrupt files: `fred_NAEXKP06AUQ189S.csv` and `fred_NAEXKP07AUQ189S.csv` — both are HTML block-error pages
- [stated] Valid NAEXKP files remain:
  - `fred_NAEXKP02AUQ189S.csv` — valid CSV (AU GDP volume, SA)
  - `fred_NAEXKP04AUQ189S.csv` — valid CSV (AU GDI volume, SA)
- [stated] Already flagged in `DATA_DICTIONARY.md` and `PROVENANCE_GAPS.md` as corrupt HTML, never parsed
- [stated] No production code reads NAEXKP06/07 (only deprecated `download_extended_data.m` references them)
- [stated] Live trade ECM uses ABS 5206 export/import volumes (A2304114F/A2304115J via `prepare_trade_price_data.m`)

**Actions Completed**:
- ✓ Confirmed no active code references to NAEXKP06/07
- ✓ Deleted both corrupt HTML files from working tree
- ✓ Verified NAEXKP02/04 (valid CSV) remain

**Verification**:
```bash
$ ls data/fred_NAEXKP*AUQ189S.csv
data/fred_NAEXKP02AUQ189S.csv
data/fred_NAEXKP04AUQ189S.csv
```

NAEXKP06/07 files no longer exist.

---

## Item (iv): RDP CIT-Revenue-Gap Loading

**Issue**: Section S09_trade.tex cites an unverified loading of +0.24 (t=3.8) and a bracketed "[unverified from a regeneratable source...]" note; rewrite to cite only authoritative calibrated values.

**Findings**:
- [stated] Estimator exists: `data/pac_blocks/estimate_tot_fiscal_channels.m`
- [stated] Output file `results_tot_fiscal_channels.txt` confirms CIT windfall significance but contains NO numeric regression coefficient
- [stated] Model currently uses calibrated: `au_pac.mod:1590–1591` → `chi_cit_gdp = 0.011`, `chi_roy_gdp = 0.009`
- [assumed-absent] The +0.24 (t=3.8) figure is NOT regeneratable from any committed output; the bracket correctly identified it as orphaned

**Original RDP Text** (S09_trade.tex lines 603–611):
```latex
The corporate-income-tax windfall from a commodity boom is real on the
revenue side: the CIT-revenue gap loads on the commodity price at $+0.24$ ($t = 3.8$) [unverified from a regeneratable source; authoritative calibrated values are $\chi_{CIT}=0.011$ and $\chi_{roy}=0.009$], implemented
as the resource-fiscal satellite with $\chi_{CIT} = 0.011$~pp-of-GDP per pp of commodity price...
```

**Revised RDP Text** (S09_trade.tex lines 603–610):
```latex
The corporate-income-tax windfall from a commodity boom is real on the
revenue side, implemented in the model as a resource-fiscal satellite: a 1~pp rise in the commodity-price
level lifts CIT-revenue gap by $\chi_{CIT} = 0.011$~pp-of-GDP, with a lagged royalty leg
$\chi_{roy} = 0.009$~pp-of-GDP. The satellite reads $pcom^{lev}$, so a permanent terms-of-trade
shift durably lifts the revenue flow. The windfall is, however, not recycled into spending:
discretionary government consumption does not respond procyclically to commodity prices, so the
fiscal rule lets the revenue accumulate as debt reduction. The fiscal windfall is a public saving
flow, not a stimulus.
```

**Actions Completed**:
- ✓ Removed unverified +0.24 (t=3.8) coefficient statement entirely
- ✓ Removed "[unverified from a regeneratable source...]" bracketed clause
- ✓ Restructured to lead with model implementation
- ✓ Retained authoritative calibrated values and economic logic
- ✓ Text rewrite verified in S09_trade.tex

**Verification**:
```bash
$ sed -n '603,610p' documentation/rdp/sections/S09_trade.tex
\textit{Fiscal channel.} The corporate-income-tax windfall from a commodity boom is real on the
revenue side, implemented in the model as a resource-fiscal satellite: a 1~pp rise in the commodity-price
level lifts CIT-revenue gap by $\chi_{CIT} = 0.011$~pp-of-GDP, with a lagged royalty leg
$\chi_{roy} = 0.009$~pp-of-GDP. The satellite reads $pcom^{lev}$, so a permanent terms-of-trade
shift durably lifts the revenue flow. The windfall is, however, not recycled into spending:
discretionary government consumption does not respond procyclically to commodity prices, so the
fiscal rule lets the revenue accumulate as debt reduction. The fiscal windfall is a public saving
flow, not a stimulus.
```

---

## Summary of Changes

| Item | File(s) | Change Type | Status |
|---|---|---|---|
| (i) ph_long provenance | `data/house_price_history_long.csv` | Added 6-line # metadata header | ✓ Complete |
|  | `data/build_house_price_spliced.m` | Updated load_long() to skip # lines | ✓ Complete |
|  | `data/pac_blocks/estimate_leverage_d2y.m` | Added CommentStyle='#' to readtable() | ✓ Complete |
| (ii) DSR builder | `data/build_household_dsr_q.m` | New script (untracked, ready for commit) | ✓ Complete |
| (iii) NAEXKP corrupt files | `data/fred_NAEXKP06AUQ189S.csv` | Deleted (was corrupt HTML) | ✓ Complete |
|  | `data/fred_NAEXKP07AUQ189S.csv` | Deleted (was corrupt HTML) | ✓ Complete |
| (iv) CIT-revenue loading | `documentation/rdp/sections/S09_trade.tex` | Removed unverified +0.24; rewrote lines 603–610 | ✓ Complete |

---

## Impact Assessment

- **Model impact**: NONE. No changes to au_pac.mod, parameters, or coefficients.
- **IRF impact**: NONE. No changes to solution, dynamics, or CURRENT_IRF_PINS.
- **Estimation impact**: NONE. All changes are documentary/provenance only.
- **Cascading regenerations**: NONE. No belief-VAR regen, h-vector regen, Tier-3 gate, or IRF re-pin required.
- **Data integrity**: IMPROVED. Provenance gaps documented explicitly; corrupt files removed; builder script captured.

---

## Deliverables

**Working tree changes** (4 modified, 1 new untracked):
- ✓ `data/house_price_history_long.csv` — metadata header added
- ✓ `data/build_house_price_spliced.m` — comment-line logic updated
- ✓ `data/pac_blocks/estimate_leverage_d2y.m` — CommentStyle='#' added
- ✓ `data/build_household_dsr_q.m` — new builder script (untracked)
- ✓ `documentation/rdp/sections/S09_trade.tex` — CIT-revenue text rewritten
- ✓ NAEXKP06/07 files deleted (no longer exist in working tree)

**No files committed** (per task requirement: leave all changes in working tree).

---

## Conclusion

All four A7-provenance-hygiene items have been addressed and verified:
1. House-price provenance gap documented with metadata header; consumers updated.
2. Household DSR builder script captured and ready for commit.
3. Corrupt NAEXKP HTML files deleted; valid NAEXKP files intact.
4. RDP CIT-revenue loading unverified statement removed; text rewritten for accuracy.

The model, data, and estimations remain untouched. All changes are provenance/hygiene improvements with zero impact on inference or simulation.

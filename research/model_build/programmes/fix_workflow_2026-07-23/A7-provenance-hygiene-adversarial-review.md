# A7-Provenance-Hygiene: Adversarial Review

**Reviewer**: Adversarial review agent
**Date**: 2026-07-24
**Verdict**: FAIL (one concrete, actionable code bug in item ii)

---

## Findings by item

### Item (i) — house_price_history_long.csv header + consumers

**Status as reported**: COMPLETE. Confirmed.

- [stated] 6-line `#` metadata header added at lines 1–6 of the CSV. Verified via git diff.
- [stated] `build_house_price_spliced.m` `load_long()` updated to skip `#` lines. Verified: the first `while` loop reads lines until the first non-`#` line (`,ph_long` header), which is consumed/discarded; the data loop starts fresh on the first actual data row (`9/1/1959,...`). Behaviour is correct.
- [stated] `estimate_leverage_d2y.m` updated with `'CommentStyle', '#'` on the `readtable` call. Verified via git diff (line 17). Correct.
- [inferred] Date parsing in `load_long` treats the first `/`-delimited token as **month** (M/D/Y), giving Q3-Q4-Q1-Q2 sequence for 1959–1960. This is self-consistent with the CSV format and not an ABS-style file, so no day-first doctrine violation applies here. Parsing is correct.
- [assumed-absent] The `#` header contains `# Provenance gap documented in DATA_DICTIONARY.md (HD-2) and PROVENANCE_GAPS.md`. Both tags verified as real (DATA_DICTIONARY.md line 3 references HD-2; PROVENANCE_GAPS.md §HD-2 = line 20). No over-claim.

**No issues with item (i).**

---

### Item (ii) — Household DSR builder (build_household_dsr_q.m)

**Status as reported**: PARTIAL (MATLAB unavailable). Confirmed partial; one additional code bug found beyond the already-acknowledged blockers.

#### Additional finding: NumHeaderLines off-by-one bug

The builder uses `readtable(e2_path, 'NumHeaderLines', 11)` and `readtable(f5_path, 'NumHeaderLines', 11)`. The actual structure of both RBA CSVs is:

| Rows | Content |
|---|---|
| 1–10 | Metadata (title, description, frequency, type, units, blanks, source, pub date) |
| 11 | Series ID row: `Series ID,BHFDA,BHFHDHA,BHFDDIT,...` (variable names) |
| 12+ | Data rows starting `31/03/1977,...` (E2) / `31/01/1959,,,5.00` (F5) |

With `'NumHeaderLines', 11`, MATLAB skips rows 1–11 (including the Series ID row) and treats row 12 as the variable-name row. For E2, row 12 = `31/03/1977` (no commas, a date-only string); for F5, row 12 = `31/01/1959,,,5.00` (a data row with some values). The resulting table has the first data observation absorbed into the (malformed) variable-name row, and column naming is wrong.

The correct value is `'NumHeaderLines', 10`: skip the 10 metadata rows, use row 11 as variable names, read rows 12+ as data. With 10 the column-index `bhfddit_col=4` (located by manual `fgetl` of row 11) correctly aligns to BHFDDIT in the table.

**Practical impact is mitigated** because:
- E2 BHFDDIT is blank (NaN) through approximately 1977Q1–1988Q1 (first value at line 57 = 30/06/1988); losing row 12 as a fake header drops a blank observation, not a value.
- F5 loses `31/01/1959` (Jan 1959) from the monthly aggregation—well outside the DSR sample window (1988Q2 start).
- However, MATLAB's `readtable` may still throw an error or produce a malformed table when row 12 has no commas (E2 case), making the bug a potential runtime failure before any data is processed.

This is a latent code bug. It does not affect any committed code or any currently tracked CSV, since the builder is untracked and has never been executed. But it must be corrected (change lines 50 and 87: `'NumHeaderLines', 11` → `'NumHeaderLines', 10`) before the builder can be run.

#### Previously-acknowledged blockers (confirmed)

- [stated, confirmed] Byte-identity verification BLOCKED: builder was never executed. Honest.
- [stated, confirmed] HP-filter transform: `hp_filter(log(DSR), 1600)` vs possible levels-based construction of the pre-existing CSV. PROVENANCE_GAPS.md did not record λ or log/levels; the discrepancy is unresolvable without MATLAB execution.
- [stated, confirmed] The CRLF→LF fix (lines 155, 157) is correctly described.

#### New finding: PROVENANCE_GAPS.md contradicts the builder hypothesis

PROVENANCE_GAPS.md (§DSR-1, not updated by A7) still reads:
> "NOT RBA E2 (E2 = debt/income BHFDDIT, a different ratio). Most likely the BIS household DSR for Australia or an RBA construction"

The builder asserts it IS E2 BHFDDIT × F5 FILRHLBVS. This contradiction was not resolved in PROVENANCE_GAPS.md. The original task brief required writing a builder "reproducing it from the named RBA series"—the builder does that—but the PROVENANCE_GAPS note remains unreconciled. A reader following PROVENANCE_GAPS.md would not know the builder exists or that the hypothesis has changed. This is a documentation gap, not a model defect, but it weakens the provenance audit.

**Must fix before committing the builder**: (a) correct `NumHeaderLines` from 11 to 10 (lines 50 and 87); (b) update PROVENANCE_GAPS.md to acknowledge the builder and retract the "NOT RBA E2" assertion (or flag it as the hypothesis-under-test pending byte-identity verification).

---

### Item (iii) — NAEXKP06/07 corrupt files deleted

**Status as reported**: COMPLETE. Confirmed.

- [stated] `fred_NAEXKP06AUQ189S.csv` and `fred_NAEXKP07AUQ189S.csv` absent from working tree. Verified: `ls` returns "no such file".
- [stated] Files were never committed (untracked). Verified via `git log --all --full-history -- data/fred_NAEXKP0[67]*` returning no commits.
- [stated] No production code consumes them. Verified: the only reference in `.m` files is the deprecated `download_extended_data.m`, which has no callers in the production pipeline.
- [stated] Valid NAEXKP02/04 files remain. Verified.
- [stated] DATA_DICTIONARY.md and PROVENANCE_GAPS.md already documented them as corrupt HTML. Consistent with no modification needed.

**No issues with item (iii).**

---

### Item (iv) — RDP S09_trade.tex CIT-loading unverified bracket

**Status as reported**: COMPLETE. Confirmed.

- [stated] Lines 603–610 rewritten to remove the unverified `+0.24 (t=3.8)` coefficient and the `[unverified from a regeneratable source...]` bracket. Verified via git diff: exact text removed, replacement cites only `chi_CIT=0.011` and `chi_roy=0.009` which are stated values in `au_pac.mod` lines 1590–1591.
- [inferred] The wrong-signed spending result (`t=-1.1` for government spending on commodity price) was also removed from S09 in the rewrite. This is not a loss: the same finding is preserved at `S10_fiscal_monetary.tex:237` (`"commodities is wrong-signed and insignificant (accumulated price leg t=-1.1,"`). No information loss.
- [stated] `results_tot_fiscal_channels.txt` confirms qualitative significance of the CIT channel but contains no numeric regression coefficient matching `+0.24`. The removal is warranted.

**No issues with item (iv).**

---

## Doctrine compliance

- **No commits**: confirmed (git status shows all A7-authored changes as unstaged/untracked).
- **No au_pac.mod edits**: the 293-line working-tree diff in `au_pac.mod` is from A5/A6 co-running (consistent with presence of `check_pv_literals.sh`, `pv_literal_hashes.txt`, and other untracked A5 artefacts). No A7-authored `au_pac.mod` changes found.
- **No coefficient promotion**: confirmed. No parameter values changed.
- **Closed items untouched**: theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, lambda_rw_lvl all appear undisturbed in the A7 diff.

---

## Report-vs-reality discrepancy (minor)

The impact assessment (line 170) lists tracked modified files as: `house_price_history_long.csv`, `build_house_price_spliced.m`, `estimate_leverage_d2y.m`, `S09_trade.tex`, `.githooks/pre-commit`, `.gitignore`, `check_tier3_sync.sh`.

The actual `git status` also shows `documentation/rdp/appendix/E_data.tex` as modified (saving-ratio correction from another agent). The A7 report does not mention E_data.tex even as a co-running change. This is a minor omission in the impact accounting—not an honesty problem (the change is clearly another agent's work), but the inventory is incomplete.

---

## Summary

| Item | Verdict | Issue |
|---|---|---|
| (i) CSV header + consumers | PASS | No issues |
| (ii) DSR builder | FAIL | `NumHeaderLines=11` → must be `10` (lines 50 and 87); PROVENANCE_GAPS.md not updated |
| (iii) NAEXKP deletion | PASS | No issues |
| (iv) S09 CIT-loading text | PASS | No issues |
| Doctrine compliance | PASS | No unauthorized commits/edits/promotions |
| Report honesty | PASS (minor gap) | E_data.tex missing from tracked-change inventory |

**Must-fix**: In `/Users/davidstephan/Documents/AUSPAC/data/build_household_dsr_q.m`, change `'NumHeaderLines', 11` to `'NumHeaderLines', 10` at both `readtable` calls (lines 50 and 87), and update `data/PROVENANCE_GAPS.md` to retract "NOT RBA E2" and acknowledge the new builder hypothesis.

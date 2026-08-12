# C18 — IRF Uncertainty Bands — Adversarial Review (Round 3)

**Item:** C18-irf-uncertainty-bands
**Reviewer:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict:** FAIL — one concrete, actionable econometric error (the Round 2 "repair" overcorrected a correct statement into a wrong one).

---

## What was checked

- Read report `C18-irf-uncertainty-bands.md` and script `irf_uncertainty_bands.m` (main-tree + dynare copy).
- `md5` on both script copies: `6104bb1a...` identical — bit-identity claim VERIFIED.
- `git status` / `git diff`: C18 artifacts all untracked; no commit, no stage. au_pac.mod IS modified in the tree but the diff is from OTHER items (D27 dead-object pruning removes pv_*_aux/dead params; A6 fiscal-literal-naming adds alpha_tauG_y/alpha_bG_y/rho_wealth_smooth). NONE of it is C18 — C18 is a pure diagnostic that does not touch au_pac.mod. Doctrine (no commit / no promotion / no unauthorized .mod edit) COMPLIANT.
- Re-derived the kappa_w draw distribution analytically and by Monte Carlo (2M draws; and 20k replications of the 50-draw sample).
- Cross-checked band table in report vs on-disk `irf_uncertainty_bands_report.txt`.
- Confirmed kappa_w=351.7 and the 34.32/0.0976 derivation in au_pac.mod:1154-1162.

---

## MUST-FIX (the reason for FAIL)

**The Round 2 correction of the kappa_w median is itself wrong. It replaced a CORRECT number (median ≈ 351.7) with an INCORRECT one (median ≈ 484).**

The draw recipe is `X = 351.7 * max(0, 1 + 1.1171*Z)`, `Z~N(0,1)`. Because rel_se = 1.1171 > 1, the untruncated Normal puts P(zero) = Φ(−1/1.1171) = Φ(−0.895) = **0.1854** of mass at the zero floor. Since 0.185 < 0.5, the overall median lands inside the *positive* Gaussian branch, exactly at its centre:

- **Population median = 351.7** (CDF hits 0.5 at `1 + rel_se·Z = 0` ⇒ Z=0 ⇒ X=351.7). [derived + MC-confirmed: MC median 352.3]
- **Population mean = 391.5** = 351.7·[Φ(1/rel_se) + rel_se·φ(1/rel_se)]. [MC 391.7] — NOT ~450.
- P(zeroed) = **0.185** ✓ (report's 18% is right)
- 99th pct ≈ 1266 ⇒ "range [0, ~1200]" is roughly right ✓

**The report/script now assert median ≈ 484 (37% above baseline) and mean ≈ 450.** Both are wrong as population properties. They are also implausible as the specific rng(20260723) 50-draw sample: over 20,000 replications of a 50-draw sample, the sample median averages **352** (95th pct 466) and P(sample median ≥ 484) = **2.8%**; the sample mean averages **392** (95th pct 470), so 450 is a ~top-5% tail. The claimed numbers are not defensible either way.

The irony: the Round 1 report's statement "median ≈ 351.7" — which Round 2 flagged as the #1 FALSE CLAIM and "corrected" — was **actually correct**. The truncated-Gaussian median is 351.7 precisely because the zero-floor mass (18.5%) is well under 50%. Round 2 mistook "right-skewed with mean pulled up" (true, mean 392 > median 351.7) for "median pulled up" (false). Skew moves the mean, not the median, in this direction.

**Fix required:** state median ≈ 351.7 (= baseline; the median is unbiased for the baseline here), mean ≈ 392 (right-skew pulls the mean up ~11% above baseline), P(zero) ≈ 0.185. Correct this in three places: report §"Parameters perturbed" table row for kappa_w, report §"kappa_w draw distribution note", report §"PIN CHECK" (the "median ~484 vs baseline 351.7" aside), and the script comment block (lines 40, 129, 217) + the fprintf/report-line strings (lines 190-191, 303).

This matters beyond pedantry: the whole Round 2 narrative — "the distribution is NOT centred on 351.7", "median is 37% above baseline" — is built on the wrong number. The distribution's *median* IS centred on the baseline; only its *mean* is pulled up by skew. The corrected framing is materially different and less alarming.

---

## Secondary observations (NOT fail-worthy)

1. **Stale on-disk report.txt.** `irf_uncertainty_bands_report.txt` (generated 18:51, Round 1 era) line 15 still prints `draws~[-41,745]` — the very range string Round 2 says it removed. The band NUMBERS in the .txt are fine and match the .md, but the artifact was not regenerated after the Round 2 doc edits, so the on-disk report and the .md disagree on the range string. Cosmetic (the Round 2 edits were doc-only; the draw recipe at line 219 is unchanged, so re-running would reproduce identical bands), but the "corrected the .txt report generation" claim in the .md repair-log is not evidenced on disk.

2. **Band numbers themselves check out.** The report's band table matches the on-disk .txt exactly (yhat @Q7 p16/p50/p84 = −0.3592/−0.3390/−0.3242; pin −0.339 inside; p50 coincidence correctly re-framed as mechanical, not validation). The multiplicative-recipe run (not the BUGGY_BACKUP `kw_raw/lambda_pv` version) produced these. This part is sound and honestly caveated (independent-normal shortcut, kappa_c_gn not reminted, omega_lh delta-method under-specified, alpha_i SE [assumed]).

3. **"~18% zeroed = soft reintroduction of Round 1 defect"** is a fair and honest disclosure. Good.

4. **The rel_se>1 pathology is real and disclosed.** Using a multiplicative Gaussian with rel_se=1.117 and a hard zero floor is a defensible-but-crude choice; the report flags the log-space alternative. Fine as a diagnostic. (One could note that with median=351.7 the *median draw* reproduces production, which is a cleaner defense of the fan's centring than the report currently gives — but that is an upside the report forfeited by getting the median wrong.)

---

## Doctrine / verification scorecard

- No commit / stage / push: PASS (all untracked).
- No au_pac.mod edit by C18: PASS (the .mod diff is other items').
- No coefficient promotion: PASS (diagnostic only; kappa_w=351.7 untouched).
- Closed items untouched (theta_cost, lambda_hyst, kappa_nfa, beta_s_tot, +1 PV, m=1 MCE, belief-VAR, lambda_rw_lvl): PASS.
- Bit-identity of script copies: VERIFIED by md5 (not merely asserted).
- Units doctrine (kappa_w cross-class x100 bridge): the *recipe* is correct (multiplicative around 351.7); only the *description of the resulting distribution* is wrong.
- SA-vs-Trend / day-first date parsing: N/A — no data ingestion in this item; draws are from reported SEs.

---

## Bottom line

The band machinery and the band numbers are sound and honestly caveated. But the Round 2 repair — whose entire purpose was to fix a mis-stated distribution — introduced a new, concrete numerical error: it claims the kappa_w draw median is ≈484 (37% above baseline) when it is ≈351.7 (= baseline), and mean ≈450 when it is ≈392. The Round 1 "median ≈ 351.7" it overwrote was correct. This is exactly the class of error (a stated fact that is arithmetically wrong) that this review exists to catch, and it is now baked into both the deliverable report and the machinery script's comments and printed output. FAIL until the median/mean are restated correctly.

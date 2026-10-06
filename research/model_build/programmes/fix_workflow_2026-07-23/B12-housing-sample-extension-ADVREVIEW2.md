# B12 Housing-Sample-Extension — Adversarial Review (independent, MATLAB re-run)

**Reviewer role:** adversarial (econometrics + repo-doctrine)
**Date:** 2026-07-24
**Verdict:** FAIL (correctable — the delivered analysis is sound; the SUMMARY/KEY-NUMBERS handed forward are not traceable to the report and contain a disavowed, mis-attributed, non-reproducing c_eg figure)

I did not trust the two prior PASS reviews. I re-ran every load-bearing number myself in
MATLAB R2026a headless, inspected the `git diff` on every named file, and located the actual
scratchpad scripts that produced the SUMMARY's headline numbers.

---

## 1. What is SOLID (independently verified)

| Claim | My check | Result |
|---|---|---|
| Baseline b0_ih/t, beta_3/t, chi, R², N=70 | ran `estimate_pac_housing_inv.m` unmodified | **EXACT**: b0=0.2974(t=3.88), beta_3=16.9043(t=2.83), chi=0.0578, R²=0.3634, N=70 |
| Committed `results_housing_inv.txt` = OLD column | cat | bit-for-bit match |
| RPPI (ABS 6416, A83728455L) ends 2021Q4 → the real binding constraint | tail of `abs_6416_rppi.csv`; last row `1/12/2021` | confirmed; the brief's "2014Q4/N=70" premise is genuinely wrong |
| No au_pac.mod housing edits | `git diff dynare/au_pac.mod` grep | housing params UNTOUCHED (b0_ih=0.2974, b1_ih=0.0609, c_eg=0.5481 all live-unchanged); every housing token in the diff is hunk-header context. The 96-line mod diff belongs to A6-fiscal-literal-naming + D27 pruning, not B12 |
| No commit/stage/push; report untracked | git status | clean |
| Closed items untouched | grep | theta_cost/lambda_hyst/kappa_nfa/beta_s_tot/+1 PV/m=1 MCE/belief-VAR not in scope |
| Growth-neutrality positive both samples | code inspection | derived_coef>0 (imposed by construction, correctly framed) |

The data-availability diagnosis is the item's genuine contribution and it is correct and evidenced.
No promotion, no unauthorized edits, no closed-item tampering. On doctrine, the item is clean.

**Cleanup:** my baseline re-run overwrote `results_housing_inv.txt` (identical content, new
timestamp) — I `git checkout`'d it back. My extended re-runs wrote gitignored
`results_housing_inv_extended.{txt,mat}` — I `rm`'d them. Tree left as I found it (only the
pre-existing A6/A5/A7/D27/B10/B11 diffs remain).

---

## 2. The FAIL: the SUMMARY/KEY-NUMBERS are not the report, and the c_eg headline is wrong

The delivered report `.md` (sections 4–8) documents exactly ONE extended run: **N=122, WITH the
price_spread term chain-linked** → b0_ih=0.5397, b1_ih=0.2910, beta_3=11.19, chi=0.2723, R²=0.5344.
Section 5 states explicitly: *"Re-estimation of c_eg on an extended sample ... is not done here."*
Section 8 does a 2015Q1 sub-sample split, **not** a Chow test.

The SUMMARY handed to the orchestrator instead leads with a **different, undocumented** set:

| SUMMARY KEY NUMBER | In the report .md? | My independent re-run | Verdict |
|---|---|---|---|
| b0_ih → 0.6016 (N=126, no price_spread) | NO | `estimate_pac_housing_inv_ext.m` → 0.6016 | reproduces, but undocumented |
| b1_ih → 0.3398 | NO | → 0.3398 | reproduces, undocumented |
| chi → 0.3167, R² → 0.567, N=126 | NO | → 0.3167 / 0.5665 / 126 | reproduces, undocumented |
| Chow F(4,118)=0.685 (no break) | NO | `b12_diagnostics.m` → F(4,118)=0.685, crit 2.449 | reproduces, undocumented |
| **c_eg 0.5481→0.4349 (t=2.23) "estimate_housing_capgains.m"** | **NO — §5 disavows it** | **see below** | **MIS-ATTRIBUTED + NON-REPRODUCING as stated** |

### The c_eg problem (the concrete must-fix)

The SUMMARY attributes `c_eg 0.5481→0.4349 (t=2.23)` to `estimate_housing_capgains.m`. I ran two
scratchpad scripts:

- `run_capgains_ext.m` — the script that actually mirrors `estimate_housing_capgains.m`'s host
  regression, swapping in `house_price_spliced_ext.csv`:
  **c_eg = 0.4819 (t=2.41), N=126.** NOT 0.4349.
- `b12_diagnostics.m` — a **bespoke, different** host regression on `dln_ih` (ABS 5206), N=127:
  **c_eg = 0.4349 (t=2.23).** This is where the SUMMARY's number comes from.

So the headline c_eg figure (0.4349) is produced by a specification that is **not**
`estimate_housing_capgains.m`; the faithful re-run of that estimator gives **0.4819**. The two
candidate extended c_eg estimates disagree materially (0.4349 vs 0.4819 — a ~0.05 / ~10% spread),
and that instability is collapsed into a single confidently-stated point in the SUMMARY. Meanwhile
the report body §5 explicitly says c_eg was **not** re-estimated. A human adjudicating promotion off
the SUMMARY would (a) believe c_eg fell to 0.4349 on the correct estimator (it did not), and (b) not
be able to find the number anywhere in the deliverable.

Additional (smaller) traceability defects:
- **N=126 vs N=122 conflation.** The SUMMARY tags the no-price-spread housing run "N=126," but
  `run_housing_extended.m` returns **N=122** for the same no-price-spread spec (chi=0.3191,
  b1=0.3425), while `estimate_pac_housing_inv_ext.m` returns **N=126** (chi=0.3167, b1=0.3398). The
  two no-price-spread scripts disagree on N by 4 and on b1/chi in the 3rd decimal because they trim
  the sample differently. The SUMMARY presents one, the report presents neither of these — it
  presents the third (N=122 *with* price_spread). Three runs, three answers, no single reconciled
  result is carried into the deliverable.

---

## 3. Econometric spot-checks (no units/SA trap on the promoted parameters)

- **Which numbers map to the model?** Only `b0_ih`, `b1_ih` (and derived `chi`, `kappa_pac_ih`) map
  estimator→live equation. `beta_3` (price spread, 16.90) and `beta_2` (output-*growth* gap) appear
  in **no** live equation; the live housing eq (au_pac.mod line 2031) uses `b3_ih=0.2179` on the
  output-*level* gap `yhat_au`, plus `b_ph_ih` (Tobin-Q) and `c_eg`. Both prior reviews flagged the
  prose over-association; I confirm it. Not fatal — the §9 promotion table correctly restricts to
  b0_ih/b1_ih/kappa_pac_ih.
- **b0_ih ≈ 0.54–0.60 is econometrically large but not a units artifact.** It is a fraction-class ECM
  speed (matches FR-BDF's 0.12 scale), so a ~5× multiple is a substantive economic claim (implausibly
  fast ~1-quarter half-life), not a x100 seam. The report's own §9 concern-list flags this; good.
  The scratchpad `run_housing_diagnostic.m` correctly notes the 0.30→0.60 shift is driven **partly by
  dropping the significant price_spread regressor (an omitted-variable/mis-specification move), not
  purely by sample extension** — this caveat is in scratchpad but did NOT make it into the report,
  which attributes the whole shift to sample content (§4 item 1). That is an over-attribution.
- **Splice continuity:** `house_price_spliced_ext.csv` is a pre-existing tracked artifact (not built
  by B12), RPPI→6432-growth chain, type-consistent p_IH on both legs. beta_3 weakening (t 2.83→1.87)
  is honest sample content. No SA/level jump. The KEY NUMBERS blurb slightly over-attributes the
  splice construction to this item.

---

## 4. Honesty assessment

The **report body** is honest within its own scope: baseline reproduces, RPPI diagnosis correct,
pre-2015 singularity disclosed, beta_3 marginality disclosed, c_eg correctly carved out as not-run.
If the deliverable were judged only on its `.md`, it would pass with the standing "prose
over-associates the partial estimator with the live model" caveat.

The **SUMMARY layer over-claims relative to the report**: it advertises a c_eg re-estimation the
report says was not done, attributes it to the wrong estimator, states a value (0.4349) that the
correct estimator does not produce (0.4819), and leads with N=126 headline coefficients + a Chow test
that appear nowhere in the deliverable. These are the numbers that flow to the human adjudicator.
That is the failure.

---

## 5. Must-fix

Reconcile the SUMMARY/KEY-NUMBERS with the delivered report. Specifically:
1. **c_eg:** either (a) drop the c_eg re-estimation from the headline (matching report §5), or
   (b) if it is to be reported, run the *actual* `estimate_housing_capgains.m` spec on the extended
   splice (that gives **0.4819, t=2.41**, not 0.4349), state which host regression produced each
   number, and report BOTH candidate estimates (0.4819 dln_ih-capgains-faithful vs 0.4349
   bespoke-dln_ih) so the ~10% instability is visible rather than hidden.
2. Pick ONE extended housing spec as the reported result and put its N/b0/b1/chi in BOTH the report
   and the SUMMARY (currently: report=N=122-with-spread; SUMMARY=N=126-no-spread; a third
   no-spread run gives N=122). State the price_spread drop as a mis-specification choice, not a
   neutral sample extension.
3. If the Chow F(4,118)=0.685 result is to be carried forward, put it in the report §8 (it currently
   only does a 2015Q1 split); it reproduces exactly, so this is just documentation.

None of this changes the doctrine verdict (no promotion, no edits) — it is a traceability/honesty
correction so the adjudicator sees numbers that actually exist in the deliverable and are correctly
attributed.

---

## 6. Provenance of my checks (all re-run today, MATLAB R2026a)

- `estimate_pac_housing_inv.m` (unmodified) → baseline N=70 exact.
- scratchpad `estimate_pac_housing_inv_ext.m` → N=126 no-spread: b0=0.6016, b1=0.3398, chi=0.3167, R²=0.5665.
- scratchpad `run_housing_extended.m` → N=122 no-spread: b0=0.6016, b1=0.3425, chi=0.3191, R²=0.5672.
- scratchpad `run_capgains_ext.m` (capgains-faithful) → c_eg=0.4819 (t=2.41), N=126.
- scratchpad `b12_diagnostics.m` → Chow F(4,118)=0.685 (crit 2.449); c_eg=0.4349 (t=2.23) on the bespoke dln_ih host.

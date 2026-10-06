# C16 — Adversarial Review 2 (of the corrected report)

**Reviewer pass:** 2026-07-24
**Item:** C16-commodity-currency-decomp (correction pass, wf_9bc5e37e-5f4-21)
**Verdict:** FAIL (one concrete, actionable compliance failure — the corrected deliverable never landed in the main tree; plus a residual labeling softness)

---

## What I verified (PASS)

1. **Doctrine — no au_pac.mod edit.** Main-tree `git diff dynare/au_pac.mod` touches only other items
   (A6 fiscal literals: `alpha_bG_y`, and the `beta_s_perm` RETIRED-comment deletion). The value lines
   `beta_s_tot = 0.0003;` (au_pac.mod:1298) and `theta_rer_com = 0.107;` (au_pac.mod:1305) are UNCHANGED —
   `git diff` shows no `^[-+]beta_s_tot` / `^[-+]theta_rer_com` hunks. **Compliant.**

2. **Closed item respected.** beta_s_tot=0.0003 untouched; report explicitly declines to promote. No
   commit/stage/stash of any C16 artifact. **Compliant.**

3. **Numbers reproduce (independent recompute).**
   - Q4: delta_bst = 1.7029 − 0.3675 = 1.3354 pp = 78.4% of BASE ✓; CF_B0 = 0.3675 = 21.6% ✓.
   - IRF pin: results file line 41 `s_gap (appreciation) @Q13 = +4.1460 pp`; CURRENT_IRF_PINS = −4.146%@Q13
     (opposite sign convention). **Exact, evidenced by output file.**
   - s_bar permanent path +107.0 = −(−0.107×10)×100 ✓.

4. **RF estimator correctly represented.** `estimate_rer_commodity.m` uses the US$/world commodity price
   (`GRCPAIUSD`, RBA i02 col4) explicitly to avoid the spurious-negative A$-index trap; TWI up=appreciation
   with the model sign-flip handled; AR(0.92) accumulator matches the model regressor object; contemporaneous
   spec, beta=+0.0624 (t=3.10), N=175. No SA/Trend or day-first trap on this path (reads via get_series, not
   a raw ABS SA-vs-Trend spreadsheet). The report's econometric characterization is accurate. **PASS.**

5. **De-double-counting structurally verified.** s_bar = −theta_rer_com·pcom_bar enters e_level and the
   I(1) export/import level targets ONLY (au_pac.mod:2273, 2593), NOT the s_gap equation (2892:
   `... − beta_s_tot * pcom_gap ...`). For a transitory eps_pcom, pcom_bar=0 ⇒ s_bar=0 ⇒ CF_D0 = BASE
   identically. The counterfactual confirms zero DD contamination of the transitory s_gap. **PASS.**

6. **The corrected report resolves the prior self-contradiction.** The prior version assigned 78% to
   "direct beta_s_tot" in the table and 78% to "endogenous" at line 117. The corrected report is now
   internally consistent: 78% = delta_bst (total marginal effect of beta_s_tot), 22% = CF_B0 (pure
   endogenous), with the Q13 inversion (79% endogenous / 21% beta_s_tot) stated. **PASS.**

7. **The corrected decomposition is MORE defensible than the prior review's own must-fix (I re-derived
   this).** The prior review (C16-...-REVIEW.md) instructed splitting a "mechanical direct leg
   = beta_s_tot·pcom_gap·100 ≈ 0.37pp ≈ 22%" from a "GE-amplified endogenous loop ≈ 1.33pp ≈ 78%." That
   framing is itself confused: the "mechanical 0.37pp" coincides with CF_B0 (0.368pp) **only at Q4, by
   numerical accident.** My check:
   - Q4: mechanical 0.369pp (21.7%) vs CF_B0 0.3675pp (21.6%) — coincide.
   - Q8: mechanical 0.250pp (7.2%) vs CF_B0 2.094pp (60.2%) — diverge hard.
   - Q13: mechanical 0.148pp (3.6%) vs CF_B0 3.259pp (78.6%) — diverge hard.
   So the prior review's "mechanical = pure endogenous = 22%" equivalence is false off Q4. The corrected
   report correctly abandoned that framing and used the clean counterfactual partition (CF_B0 = pure
   endogenous; delta_bst = total beta_s_tot effect incl. GE feedback). This is the right call.

---

## The failure (must-fix): the corrected deliverable never landed in the main tree

HARD RULE 5 requires the report at the ABSOLUTE main-tree path
`/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`,
and explicitly warns this matters "if you are working in a git worktree, so the report lands in the main tree."

- The corrected report exists ONLY at
  `.claude/worktrees/wf_9bc5e37e-5f4-21/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`
  (16,138 bytes, mtime 07:24).
- `ls /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`
  → **No such file.** The main tree holds only `C16-commodity-currency-decomp-REVIEW.md` (the prior
  review) and `c16_irf_results.txt` — NOT the corrected report.

The correction pass fixed the content but wrote it to the worktree path, so it is stranded and will be lost
when wf-21 is cleaned. The item's whole deliverable (the corrected de-double-counting write-up) is not in the
place the workflow reads from. This is concrete and actionable: copy the corrected report to the main-tree
absolute path.

---

## Secondary (fix alongside; not independently fail-worthy)

1. **Residual labeling softness — the summary still says "beta_s_tot contributes 78%" without the
   GE-amplified qualifier in the load-bearing cells.** §7 line 151 and §8 table row 174 read
   "Total effect of beta_s_tot=0.0003 share at Q4 = 78%". The body (§3 line 83, §5 line 124) correctly
   explains this 78% is ~1.04pp mechanical-AR-seed + ~0.29pp GE feedback and that the *mechanical seed
   at Q4 is small*. But the mechanical direct term at Q4 is only ~0.37pp (~22% of BASE) — the same order
   as CF_B0 — so a reader taking the summary cell at face value still over-reads how much the *direct*
   term does. The prior review's core complaint (a small seed being presented as a 78% "beta_s_tot"
   contribution) is softened but not fully retired in the summary table. Add "(mechanical seed ≈22%; the
   rest is GE amplification of that seed)" to the 78% cells so the summary matches the body.

2. **Q4 "122% overshoot" vs RF.** The report now correctly maps the RF contemporaneous spec to Q1
   (genuine 70% undershoot) and frames Q4+ overshoot as the slow endogenous build, and flags the two
   pcom_gap constructions differ in persistence. This is adequate. No further action.

---

## Must-fix

Copy the corrected report to the main-tree absolute path
`/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`
(it currently exists only inside worktree wf-21 and is absent from the main tree). While doing so, add the
"mechanical seed ≈22% / GE amplification ≈56pp of the 78%" qualifier to the two summary cells (§7 line 151,
§8 table row) so the summary is consistent with the (correct) body decomposition.

---

## Files reviewed
- Corrected report (worktree-only): `.claude/worktrees/wf_9bc5e37e-5f4-21/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`
- Prior review: `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp-REVIEW.md`
- Results: `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/c16_irf_results.txt`
- Script: `.claude/worktrees/wf_9bc5e37e-5f4-19/dynare/c16_commodity_currency_decomp.m`
- RF estimator/results: `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_rer_commodity.m` / `results_rer_commodity.txt`
- Model eqs: `dynare/au_pac.mod` :1298 (beta_s_tot), :1305 (theta_rer_com), :2273 (s_bar), :2593 (e_level), :2892 (s_gap direct term)

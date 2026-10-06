# C16 — Adversarial Review: Commodity-Currency De-Double-Counting

**Reviewer pass:** 2026-07-23
**Item:** C16-commodity-currency-decomp
**Verdict:** FAIL (fixable — a channel-labeling error that inverts the headline conclusion; the underlying numbers are sound)

---

## What I verified (all PASS)

1. **Doctrine — no au_pac.mod edit.** The main-tree `git diff dynare/au_pac.mod` is entirely from item A6 (fiscal literal naming: `alpha_tauG_y`, `alpha_bG_y`, `rho_wealth_smooth`). C16 touched **no** model file. The C16 script lives only in the worktree (`.claude/worktrees/wf_9bc5e37e-5f4-19/dynare/c16_commodity_currency_decomp.m`, untracked). No commit/stage/stash. **Compliant.**

2. **beta_s_tot untouched.** Still `0.0003` (au_pac.mod:1315). No promotion written. Report explicitly declines to promote. **Compliant with closed-item rule.**

3. **RF estimator spec.** `estimate_rer_commodity.m` regresses `s_gap_proxy (HP-gap log TWI, pp, up=appreciation) ~ pcom_gap` **contemporaneous**; `results_rer_commodity.txt` confirms `beta=+0.0624 (t=+3.10) R2=0.053 N=175`. The report correctly identifies this as the contemporaneous (impact) spec and correctly notes the lagged variant is +0.050 (t=2.45). The implementer did check the estimator for its spec as briefed. **PASS.**

4. **Data doctrine in the RF driver.** RF uses the US$/world commodity price (`GRCPAIUSD`, RBA i02 col4) — correctly avoiding the A$ index that embeds the exchange rate (spurious-negative trap). TWI is q-averaged from RBA F11. `pcom_gap` uses the same AR(0.92) accumulator object the model regressor mirrors. No SA/Trend or day-first trap present. **PASS.**

5. **Arithmetic spot-checks (all reproduce):**
   - Q1 elast 0.1884/10 = 0.0188 ✓; Q4 1.7029/12.2918 = 0.1385 ✓; Q8 0.4174 ✓; Q13 0.8418 ✓.
   - Channel shares at Q4: delta_bst = 1.7029−0.3675 = 1.3354 → 78.4% ✓; endog 21.6% ✓.
   - s_bar permanent path +107.0 = −(−0.107×10)×100 ✓ (10-unit permanent trend shock; mechanically correct, not comparable to the transitory 10% and the report does not conflate them).

6. **IRF pin.** Results file line 41: `s_gap (appreciation) @Q13 = +4.1460 pp`. CURRENT_IRF_PINS.txt:14 = `s_gap peak -4.146% @Q13` (opposite sign convention). **Exact match, evidenced by output file, not merely asserted.** The 4-dp pin match also self-validates the hand-rolled `T=-(J0\Jm1)`, `R=-(J0\Jexo)` state-space construction for REGIME=0 (a dropped lead block would have broken the pin).

---

## The failure: the "78% direct" headline inverts the economically meaningful split AND self-contradicts the report

The report's own numbers contain a **direct internal contradiction** and a **mislabeled decomposition** that together undermine the item's central deliverable (the de-double-counting defense).

### (a) Self-contradiction: the same 78% is assigned to opposite channels

- **Line 68 / Line 152 / SUMMARY point (4):** "Direct beta_s_tot=0.0003 leg = **78%**; Endogenous UIP/rate channel = **22%**."
- **Line 117:** "The dominant driver is the **endogenous UIP/rate channel (78% at Q4**, ~79% at Q13)."

These are mutually exclusive. Line 117 says endogenous is 78%; the tables and summary say endogenous is 22% and *direct* is 78%. A reader cannot tell which channel the report is claiming dominates — and this is precisely the claim the whole item exists to adjudicate.

### (b) The label "direct beta_s_tot leg" is economically wrong

`delta_bst = BASE − CF_B0` is **not** the direct commodity→FX term. It is the *total* marginal effect of switching `beta_s_tot` from 0 to 0.0003, including the general-equilibrium amplification of the seed appreciation looping back through inflation → Taylor rule → i_gap → belief b_i_gap → pv_i_uip → s_gap, plus the s_gap AR(1) (rho_s=0.775) accumulation.

The **mechanical** direct term is `beta_s_tot × pcom_gap × 100`:
- Q4: 0.0003 × 12.2918 × 100 = **0.37pp**, not 1.34pp.
- So of the 1.34pp attributed to "direct," ~**0.97pp (≈73% of it) is GE amplification** — i.e. it *is* the endogenous rate/UIP machinery, merely triggered by the direct seed. GE amplifies the mechanical leg **~3.6×** at Q4.

The report *does* footnote this once (line 73: "capturing all downstream GE effects… not just the instantaneous term"), but then the SUMMARY, the verdict prose (line 117 contradiction), and the summary table (line 152) all repeat "78% direct" without the qualifier. The honest, economically correct reading — which line 117 accidentally states — is that the **endogenous machinery carries ~78%** (mechanical direct ≈0.37pp / 1.70pp ≈ 22%) and the direct term is a small seed. That reading *supports* the de-double-counting defense ("the UIP/monetary channel carries the transitory appreciation"); the mislabeled table appears to *refute* it. The item's core conclusion therefore hinges on which of two contradictory sentences the reader believes.

This is not a units-doctrine artifact (all the x100 bridges are handled correctly) — it is a genuine attribution/labeling error in a first-order-important claim.

---

## Secondary points (not fail-worthy, but should be fixed alongside)

1. **Elasticity comparability caveat under-stated.** The model `pcom_gap` is a `lambda_pcom=0.10` EC on a `rho_pcom=0.3839` flow; the RF `pcom_gap` is a straight AR(0.92) accumulator. These build differently (model peaks ~13pp @Q3; the RF object is more persistent). Comparing `s_gap(h)/pcom_gap(h)` at a single horizon against a pooled contemporaneous OLS beta is only loosely valid. The report gestures at this (Section 4, "OLS-equivalent average horizon Q2–Q5") but does not flag that the two `pcom_gap` constructions differ in persistence, which is the sharper reason the single-horizon ratios and the pooled beta are not like-for-like. Worth one sentence.

2. **"Overshoot" framing is horizon-confounded.** Calling Q4=+0.14 a "122% overshoot vs RF +0.062" treats a cumulative IRF ratio as if it were the pooled contemporaneous elasticity. The RF impact spec (0.062) most naturally maps to Q1 (0.019, a genuine undershoot). The Q4+ "overshoot" is largely the model's slow endogenous build, not evidence the elasticity is mis-calibrated at the RF's horizon. The report should not present Q4/Q8 "overshoot" percentages with the same authority as the Q1 impact comparison.

3. **Calibration note (line 138) is fine to keep** — it correctly routes any beta_s_tot change to human adjudication and does not itself promote. No action.

---

## Must-fix

Resolve the 78% contradiction and relabel the decomposition: report the **mechanical** direct-leg contribution (`beta_s_tot × pcom_gap × 100` ≈ 0.37pp @Q4, ≈22% of total) separately from the **GE-amplified** endogenous rate/UIP loop (≈1.33pp, ≈78%), and make SUMMARY point (4), line 68, line 117, and line 152 all state the *same*, economically correct split. As written, the headline "78% direct beta_s_tot" both contradicts line 117 and inverts the de-double-counting conclusion the item was commissioned to establish.

---

## Files reviewed
- Report: `/Users/davidstephan/Documents/AUSPAC/.claude/worktrees/wf_9bc5e37e-5f4-19/research/model_build/programmes/fix_workflow_2026-07-23/C16-commodity-currency-decomp.md`
- Script: `/Users/davidstephan/Documents/AUSPAC/.claude/worktrees/wf_9bc5e37e-5f4-19/dynare/c16_commodity_currency_decomp.m`
- Results: `/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/fix_workflow_2026-07-23/c16_irf_results.txt`
- RF estimator + results: `/Users/davidstephan/Documents/AUSPAC/data/pac_blocks/estimate_rer_commodity.m` / `results_rer_commodity.txt`
- Model eqs: `dynare/au_pac.mod` lines 1315 (beta_s_tot), 2285–2296 (pcom_level/pcom_gap/s_bar), 2932 (s_gap), 3169 (dln_pcom); pin `dynare/CURRENT_IRF_PINS.txt:14`

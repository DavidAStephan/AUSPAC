# Next-session prompt — test the monetary consumption response (register §1.-49)

Copy-paste everything below the line into a fresh session.

---

Work register §1.-49: the monetary-shock consumption response is 4× MARTIN / 5× ECB-BASE and the
suspected mechanism is double-counting between the estimated direct rate leg and the model's
belief-expectation channel. Your job is to TEST that hypothesis empirically and bring the result
to an adjudication-ready state. Do not change `au_pac.mod` without a decisive result, and do not
commit — leave the tree dirty and report.

**Read first (in this order):**
1. `research/open project issues.md` §1.-49 (the finding and the three candidate remedies) and
   §1.-48 (context: the premium fix that preceded this).
2. `research/model_build/ll_production/shock_longrun_2026-08-14/FINDINGS_consumption_monetary.md` — the flow-exact
   decomposition. Key facts: the entire −1.47% @Q12 response is `b2_c = −0.71` (direct, estimated,
   HAC |t| 1.9–2.8) plus `pac_expectation_pac_c` (−0.66 by Q12); the DSR leg is −0.08 (tiny, and
   consistent with the RBA's small cash-flow channel); the target `c_hat` moves only −0.30.
3. `research/blocks/households/consumption_followup_2026-08-09/x1_consumption_sr.m` + its results file — the
   estimation framework you will extend. Panel: `f6_data.m`; note the COVID dummies.
4. RBA benchmark: `references/RBA_mon_transmission.pdf` (Graph 4: MARTIN consumption ≈ −0.3/−0.4%
   on the same 100bp-then-rule experiment; cash-flow channel small).

**The core test — follow-up (i), joint estimation:**
Construct the `pac_expectation_pac_c` regressor IN DATA SPACE and add it to the x1 regression, so
`b2_c` is re-estimated controlling for the expectation channel:
- The live expectation is the frozen h-vector at `au_pac.mod` (`pac_expectation_pac_c`, the
  `@#else` branch): a linear combination of ~24 lagged states with `h_pac_c_*` loadings. Most
  regressors (yhat_nm, i_gap, pi gaps, u_gap, s_gap, piQ, pi_m, dln_pcom, tau gaps, wt_H_real_gap,
  yh_ratio_hat, the netted c_hat term, g_dem_gap…) have data-space counterparts in the estimation
  panel / L2 layer; build the composite with the COMPILED loadings (read them via
  `python3 dynare/aux/model_facts.py --like h_pac_c` — never hardcode).
- States with no clean data counterpart: document the proxy or omission explicitly — a partial
  composite is fine if you say what is missing and sign the bias it induces.
- Specs to run: X1-style OLS + HAC on the full panel, with (a) the incumbent spec + the
  expectation regressor, (b) sub-samples split at 2008 and 2015 (variable-rate share and the
  inflation-targeting regime maturity), (c) the expectation regressor instrumented by its own
  lag if simultaneity with dln_c is a concern.
- **The decision object:** what happens to `b2_c` when the expectation composite is present? If it
  collapses toward the MARTIN-consistent range (|b2_c| ≲ 0.2–0.3) with the composite significant,
  the double-count is CONFIRMED and remedy (ii) (FR-BDF-style: rate only inside the expectation
  term) becomes the adjudication candidate. If `b2_c` survives ≈ −0.7 alongside the composite,
  the strong direct leg is a real AU feature — document and close §1.-49 as accept-and-document.

**System-level cross-checks (cheap, do after the regression):**
- 2022–24 tightening backtest: the cash rate rose ~425bp over ~18 months. The model's C
  semi-elasticity implies a per-capita consumption decline far larger than the observed ~2–3%;
  quantify properly with a conditional simulation (`forecast/` harness, cash-rate path imposed)
  rather than naive scaling, and compare to ABS per-capita consumption. This is the decisive
  out-of-sample fact if the regression is ambiguous.
- Check the D26 OOS harness consumption RMSE for the tightening window vs earlier windows.

**Constraints and hygiene:**
- Coefficient policy: never impose a stylised fact against a significant estimate — the test is
  JOINT estimation, not deletion of `b2_c`.
- Estimators read data through `get_series`; builders read raw (data sourcing policy).
- If anything touches `au_pac.mod`, the full §3 gate battery applies (including the pop_ok/tot_ok
  permanent-shock legs in `check_bk`) and the REGIME=1-last artifact hazard applies — recompile
  REGIME=0 before the appendix checks.
- Open your findings doc with a `model_facts.py --stamp` header; record the verdict in the
  register as a §1.-49 update (RESOLVED/accept-and-document/remedy-(ii)-proposed), and leave the
  adjudication to the principal if remedy (ii) is the outcome.

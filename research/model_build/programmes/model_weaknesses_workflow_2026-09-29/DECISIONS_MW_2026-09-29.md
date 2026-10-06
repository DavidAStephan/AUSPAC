<!-- model-sha1: a06d580c567d9ff00ea3f99cecd8254848ac59f2 | repo-head: d2ba623 | written: 2026-09-29, BEFORE any MW1/MW2 measurement -->
# Decisions R148–R151 (phase MW0.3), taken by the principal on 2026-09-29

The principal's words: *"i agree with your rulings, start this session please"*, answering the four recommendations of
`WORKFLOW_MODEL_WEAKNESSES.md` §2 MW0.3. Each ruling below is the recommended option, verbatim in substance. They were taken before any
MW1 or MW2 number existed. R151's decision rule is therefore fixed ahead of the measurement it governs (memory
`feedback_delegation_cannot_rejudge_results`).

**R148 (R-MW1, scope): outcome (a).** All phases MW0–MW7 run. MW5 (labour) and MW6 (consumption) may end as "disclose, nothing built",
and that ending is a ruled outcome, not a failure of the programme.

**R149 (R-MW2, exchange-rate conditioning in the comparator probe): outcome (a).** `comparator_arms_probe.m` gains nominal-rate-held
variants (`neerfix`, `rulefix_neerfix`): the `fxfix` overrides plus a `res_AU_S_GAP` path found by fixed-point iteration so that
`AU_E_L` equals its no-shock path. Each paper arm is drawn under the convention its paper states, recorded per arm with a page cite in
`twin_arm_map.csv` (`fx_held`). Where the paper's text does not say, the arm keeps the twin's real-held convention and is labelled
`not stated`. The real-held rows stay.

**R150 (R-MW3, disclosures): outcome (a).** DISCLOSURES.txt gains the five lines drafted in WORKFLOW §3 MW1.5: the investment swing on
price-level shocks; the consumption rate over-response; world demand at about half the class; the ~30 q real-side traces; and the
real-gap meaning of a scenario exchange-rate path. The last goes in only if `dd_twin/scenario/README.md` confirms that `AU_S_GAP` is the
conditioned object. Each line is owned by a register entry (Check SCN S2), and every number is re-derived at writing.

**R151 (R-MW4, the UC1 decision rule, applied at MW3.1 to MW2.1's numbers, and fixed here):**
1. **Statistic.** On `costpush_1pct` with the policy rule off and the NOMINAL exchange rate held (the MW1.2 `rulefix_neerfix`
   variant, arm normalised to +1 % on the non-mining VA price at Q1), in R0: the GDP **lobe ratio** = |largest positive deviation over
   Q1–Q40| / |largest negative deviation over Q1–Q40|, using 100·Δlog AU_YER against the same-variant no-shock path.
2. **Bar, computed from the control.** bar = 0.5 × the status quo's lobe ratio measured by the same tool in MW2.1. For reference only:
   `evidence/origin` case C gives 0.125/0.211 = 0.59, so the bar would be about 0.30. The bar is whatever MW2.1's control measures,
   by this formula.
3. **Side condition.** On `eps_i` (the class-table monetary arm, rule on, R0), the same lobe ratio (the same formula: a tightening's
   GDP lead lobe is also negative, so the ratio is overshoot over lead) must not rise by more than 0.05 against the status quo's.
4. **Eligibility.** A candidate is eligible only if every parameter it introduces or moves is estimated and significant on AU data, or
   imposed from theory with its source. A parameter whose only support is a comparator band makes the candidate ineligible. The long-run
   gain −(1 − δ_k) stays imposed in every candidate. Zeroing the capital-gains coefficient is a diagnostic bound, never a candidate.
5. **Choice.** Among eligible candidates that pass 2 and 3: the fewest D3 class signs NEWLY lost on the class table (R0/MCE/HY), then
   the fewest new D2 OUTSIDE cells, then the smaller lobe ratio. If none passes: outcome (a), keep and disclose (R150's investment-swing
   line stays), and candidate (d) (a belief-VAR state) goes to the feature ledger.
6. **Scope.** This rule chooses what enters the UC1 build (MW4). The build is still judged by its own prereg's STOPs and the standing
   kill clauses. Passing R151 licenses nothing beyond a build.

---

**R152 (2026-09-29, the principal, via `AskUserQuestion`; taken after the class literature check `evidence/mw2/user_cost_class_spec.md`
and BEFORE any MW2.1 measurement).**
- **(a) R151 point 4 amended.** A candidate's parameter is also eligible when it is a SPEED that the AU data do not identify and it takes
  a sourced class value, disclosed as calibrated (the coefficient policy's "calibrate only where unidentified"; precedent θ_h under R133).
  For candidate (b) this is ECB-MC's coded smoother 0.975 (WP3119 code appendix, `DE_HGPDR`, PDF p.70), used only if ρ_cg's AU
  estimate is not significant.
- **(b) The FR-BDF form stays excluded.** FR-BDF 2019/2026 carry no relative capital-gain term (expected gains = expected VA inflation,
  wp736 eq. 65, PDF p.65). In the twin that form is the capital-gains coefficient set to zero, whose result is already known (case F),
  so R151's exclusion stands. It is recorded as the class reference in the MW2.1 memo and in DISCLOSURES line 10's owner entry.

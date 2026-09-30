<!-- written 2026-09-30 BEFORE any MW3.2 Tier-0 estimate ran -->
# Decisions R153–R154 (phase MW3.2), taken by the principal on 2026-09-30 (AskUserQuestion, both as recommended)

**R153 (LB1, labour).**
- DISCLOSE now: half the fiscal u impact is public-sector hiring (non-market heads) that the class's G shocks do not carry, and the
  market part is inside the band. Also disclose that a cost-push real-wage cut hires market heads through the CES real-wage leg
  (N1.14b).
- Then Tier-0: re-estimate au_n_dy (with au_n_pac_L1, as employment.m does) in the block's OWN conditional NLS, on the ex-2020Q1–2021Q4
  sample (the R138 precedent for θ_h).
- **Rule, fixed before the estimate:** adopt by R89 / employment.m's rule (|t| ≥ 1.96 → the estimate; else au_n_dy = 0). BUILD (row
  LB1) only if the adopted value moves the R0 eps_g unemployment impact (class-table cell eps_g/unemployment_rate_pp, R0) by
  ≥ 0.05 pp in a Tier-0 R0 run; else LB1 closes as "disclose".

**R154 (CS1, consumption).**
- Tier-0: estimate the consumption target's real-rate semi-elasticity (the pair a_c_i = −a_c_pi, i.e. au_c_tw_i_live = −au_c_tw_pi_live
  and their belief twins together) on AU data in the consumption block, with the ported speeds held.
- **Rule, fixed before the estimate:** adopt iff |t| ≥ 1.96 AND the adopted value moves the R0 +100 bp consumption trough
  (eps_i/consumption_pct, R0) by ≥ 0.05 in a Tier-0 R0 run. Else keep FR-BDF's anchor (−0.29 % per 100 bp, LR) and disclose the rate-path
  share and the income-shares mechanism.
- The real disposable-income LEVEL channel goes to the feature ledger (not built in MW).

---

**R155 (2026-09-30, the principal, AskUserQuestion; after verifier read (a) of CS1 returned STOP and the missing test was put):**
CS1 keeps FR-BDF's anchor. This overrides R154's literal outcome (the rule as written, |t| vs 0 ≥ 1.96, would build at −0.0175) and is
recorded as the principal's own act.
- Grounds, as put to the principal: the full-sample estimate −0.017452 (t vs 0 −2.11) does NOT reject the anchor (t vs anchor −0.72).
- The ex-2020–21 estimate −0.023662 does (t vs anchor −3.38), but at a value that would take the +100 bp consumption trough near −1.0,
  past the D2′ plausibility wall (−0.90).
- Evidence: `evidence/mw3/cs1_exact_route.txt` (tools `mw3_save_model_residual.m` + `mw3_cs1_exact_route.py`, step 1 regenerates the
  residual exactly); `evidence/mw3/cs1_effect_exact.txt` (trough −0.811 at −0.017452, measured).
- CS1 closes as "disclose": DISCLOSURES line 11 carries both estimates and the rate-path share. `apply_CS1.py` and `PREREG_CS1.md` stay
  as evidence, NOT applied.

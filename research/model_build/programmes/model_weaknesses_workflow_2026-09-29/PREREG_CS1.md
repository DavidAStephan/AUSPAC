<!-- model-sha1: c3891d07eabd690d660edfac3b3af5c51859b924 (L168A) + LB1 applied first | written 2026-09-30 BEFORE apply_CS1.py ran on the tree | R154 | STANDING_CLAUSES @ 0955470c980d -->
# Pre-registration: CS1 (row MW6.1) — the consumption target's real-rate semi-elasticity at the AU estimate

## §0 The object
- The tied pair `au_c_tw_i = au_c_tw_i_live = θ`, `au_c_tw_pi = au_c_tw_pi_live = −θ` (target and its PAC expectation twin) is PORTED
  today at FR-BDF's anchor θ = −0.011456.
- R154 (register §1.-708, confirmed by the principal after the result) sets **θ = −0.017451569012**: the AU estimate, t −2.11, on the
  full sample, by the exact route on the model's own residual (`evidence/mw3/cs1_rate_estimate.txt`).
- A literal with provenance (the DP1/R138 precedent; the consumption block has no estimation stage). The block asserts the literal
  against the evidence file's `CS1_THETA_FULL` line.

## Build
`apply_CS1.py`: 2 anchors in `consumption.m`. Sentinel `ROW CS1`, E0, Check T scan. **Scratch test done** (`evidence/mw56_scratch/`): the
block completes ("PORTED + MINTED"), and the only changed `.inc` lines are the four rate parameters. No h literal moves (the weights
multiply the components outside h).

## Per-row gates (`dh_row_chain.sh CS1`, run AFTER LB1's chain passes)
- **P1** pilot; **P2** Check H.
- **P3 C-PV** with `CPV_ALLOW="--allow au_c_tw_i au_c_tw_i_live au_c_tw_pi au_c_tw_pi_live"`, every literal strict. Predicted: 0 moved.
- **P5** C-Q1; **P4** recalibration + Check RC; **P6** mini; **P7** pf_phase2 + gates-only.
- **STOP P-PUR (R154's condition 2 re-read on the BUILT row):** the R0 +100 bp consumption trough (the `tools/mw3_cs1_effect.m`
  statistic) must differ from the pre-CS1 tree's value by ≥ 0.05 in magnitude. The pre-CS1 value is read from the same tool, run
  after LB1 lands and before CS1 is applied.

## Predictions (not STOPs; Tier-0 `evidence/mw3/cs1_rate_estimate.txt`, on L168A without LB1)
- R0 +100 bp: consumption trough about −0.80 (interpolated between −0.637 at the anchor and −0.968 at −0.0228); GDP trough about −0.60;
  u peak about +0.27.
- The class band on consumption (−0.30..−0.12) moves FURTHER away: a warning, disclosed, not a bar.
- LR: the rate pair loads i_gap and pi_gap; LR4 (a permanent inflation-target shift) moves pi_gap and i_gap equally in the long run, so
  (i − π) and hence the target are LR-neutral by construction. Not otherwise predicted.

## Every reachable shock / kill clauses / hand acts / risks
- Every arm that moves the real rate: all of them through the rule.
- The combined battery with LB1; STANDING_CLAUSES D0–D5. **D3:** a class sign newly lost kills; the monetary consumption sign cannot
  flip (the loading only grows). D2′ (implausible, |x| > 3× the far band edge): the consumption trough about −0.8 against a far edge of
  −0.30 is 2.7×, close to 3×; a D2′ kill is possible and would revert the row. **Named in advance.**
- Hand acts: as UC1's. DISCLOSURES line 11 rewritten from the battery.

---
**NOT BUILT (2026-09-30).** Verifier read (a) returned STOP on four items, among them the undisclosed test against the anchor
(t −0.72). The principal then ruled R155: keep the anchor, disclose. This file and `apply_CS1.py` stay as the evidence of what would have
been built.

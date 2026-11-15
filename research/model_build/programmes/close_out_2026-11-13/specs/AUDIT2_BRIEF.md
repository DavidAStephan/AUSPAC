# Audit 2: counting and closure defects across the whole model (shared brief for the reviewers)

<!-- model-sha1: 634281e35e8f9ce02e967b8089f81861208a2891 | repo-head: 6a1e1c4 | flags:  | written: 2026-11-15 -->

Asked for by the principal on 2026-11-15: "continue investigating potential model issues that you have found, be thorough, we have
already had the issue of triple counting taxes, maybe there are other issues like that in the model".

You are one of several reviewers, each with one area of the model. You are READ-ONLY: no file edits or writes, no git operations,
no MATLAB, no Dynare, no `zsh auspac/run_*.sh` (one MATLAB at a time on this machine, and it is in use). You may run
`python3 auspac/aux/model_facts.py <name>` and grep. Your final message is your report; nothing else you write is kept.

## The model

AUSPAC is an Australian semi-structural polynomial-adjustment-cost model (FR-BDF / ECB-MC family), MATLAB + Dynare. One model:

- `auspac/model/consumption_joint.mod` (3,648 lines): the generated simulation model, the backward regime R0. THIS is the object
  to audit. Cite `auspac/model/consumption_joint.mod:<line>` for every equation you rely on.
- `python3 auspac/aux/model_facts.py <name>` gives a parameter's compiled value and where it is assigned;
  `python3 auspac/aux/model_facts.py --like <text>` searches names. Never take a value from prose or a comment.
- `documentation/AUSPAC_MODEL_DESCRIPTION.md` (generated): section 1 lists equations by block, section 2 is the variable glossary
  with each variable's unit class, section 3 the parameters with provenance. Use it as a map, not as evidence.
- Block sources: `auspac/blocks/<block>.mod` and `<block>.m` (estimation and derived constants); `auspac/model/build_joint.m` and
  `auspac/model/apply_review_rows.m` (edits applied to the joint); `auspac/parity/auspac_baseline.m` (history and launch).
- The forward regimes are generated from the joint: `auspac/model/consumption_joint_mce.mod` (MCE) and `consumption_joint_hyb.mod`
  (HY). In R0 and HY the PAC hosts read belief expectations (`pe_*` terms with minted loadings `h_pac_*`); in MCE they are replaced
  by a model-consistent recursion on the whole target.
- Two unit classes: PERCENT (`AU_U_GAP` pp, `AU_S_GAP` %, `AU_I_GAP` and `AU_PI_*` %/q, and some `_L` levels such as `AU_E_L`,
  `AU_PCM_F_L`, `AU_PCM_AUD_L`) and FRACTION (log deviation, 0.01 = 1 %: `AU_Y_GAP`, `AU_YHAT_*`, `AU_DPCOM`, most log levels).
  Any coupling across classes needs a visible `/100` or `*100`.
- Rulings live in the register `research/open project issues.md` (quote the path in the shell; it is very long: grep it, do not
  read it whole). Disclosed limits are in `auspac/scenario/DISCLOSURES.txt` (74 numbered lines, each very long: grep).

## What you are looking for

Defects of ACCOUNTING and COUNTING, not of taste. The classes already found in this model, with the case that taught each:

1. **One driver counted more than once in a target.** The household income-tax gap reached the consumption target through four
   channels (a payable leg, after-tax labour income, a transfer loading, a separate present-value term): long-run loading -1.44
   against about -0.70. Fixed 2026-11-14 (row TX1).
2. **A booked flow nobody pays or receives.** The budget's debt stabiliser reached household income at about half its budget
   value; GST and company-tax gaps rose with the output gap and no private account paid. Fixed 2026-11-15 (rows FC1, FC2).
   Still open and already known: government interest is paid to no private account; company tax does not lower household
   property income.
3. **A missing unit bridge.** The GST gap (a fraction) sat in the consumer-price law (per cent a quarter) without `*100`. Fixed
   (row FC3).
4. **A coefficient ported from a different equation or object.** GST and company-tax gaps carried the income-tax law's cyclical
   loading 0.05, never estimated for them.
5. **A belief expectation that duplicates or misses the target.** The rate-gap component's expectation forecast the gap's LEVELS
   and pulled with the same sign as the error correction on the full target (row DB1.4); the income expectation forecast a
   different income object from the one the target counts (row CO2); a belief component expected a term the target no longer
   had (`pe_c_tau`, row TX1).
6. **A calibration made conditional on a defect.** `au_ga_theta` 3.7 was calibrated while households paid half the stabiliser;
   re-calibrated to 1.2.
7. **A wrong sign, or a real quantity converted by a nominal rate (or the reverse).**
8. **A gate or switch parameter that silently zeroes a live channel**, or a term wired but multiplied by zero.

## Method (do this, in this order)

For every behavioural target, identity and stock-flow law in your area:

1. Write the equation chain from each driver to the target, expanding definitional variables until you reach a behavioural
   variable, a stock, or an exogenous. Count the channels.
2. Compute the total long-run loading of the driver on the target (sum over channels; a term `y = rho*y(-1) + b*x` counts
   `b/(1-rho)`; state units and bridges).
3. State what accounting or the stated design says the loading should be (a share, 1, 0, a sign), and compare.
4. For every flow: who pays, who receives, and is it booked on both sides at the same scale and timing?
5. Check each flagged item against the register and the disclosures (grep the parameter and variable names) and say whether it is
   already ruled, disclosed, or new.

Do not report: style, naming, things already listed above as fixed, comparator-band misses as such, or these closed rulings
(`theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003`, `lambda_rw_lvl=0.055`, `b_fill_n=0`, `a_to_stamp=1.50`, the
imposed +1 PV restriction, the insulated belief VAR, the hand-rolled m=1 MCE recursion, `alpha_c_r=0`). A ruling you believe is
wrong on the arithmetic may be reported with its arithmetic, clearly marked as reopening a ruling.

## Report format (your final message; at most about 1,500 words)

- **Findings, ranked by likely size of effect on the model's responses.** For each: a one-line title; the class (1 to 8 above, or
  "other"); the equations with `file:line`; the arithmetic in full (numbers from `model_facts.py`); an evidence tag `[stated]`
  (read directly in the code), `[inferred]` or `[assumed-absent]`; the response it should distort (which shock, which variable,
  which direction); the cheapest test (a parameter change `name=value` if one exists, otherwise the one-line equation change);
  whether the register or the disclosures already cover it.
- **Checked and clean:** the chains you traced that add up, one line each, so coverage is visible.
- **Not checked:** what in your area you did not reach.

Be exact about what you verified. A suspected defect you could not confirm from the equations is reported as suspected, with what
would confirm it. Do not pad: three verified findings are worth more than ten guesses.

<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# PREREG BC1 — the policy rule in Prima's form (BC1.1) and its inflation measure (BC1.2)

## BC1.1 (R386, R387) — a null row by construction

**Design (a deviation from the workflow text, under the standing delegation).** The workflow wrote the JOINT equation in (1−ρ)φ form.
On reading the code, that cannot stand:
- the block's native estimate is `dyn_ols` on `AU_I_GAP_RULE`, which needs a form linear in its parameters;
- nine scripts read `au_taylor_pi_r`/`au_taylor_u_r` by name (phase_attribution, the comparator's `rulefix` variants that zero all
  three, the scenario tools' forbid lists, diagnostics).

The (1−ρ) form therefore lives where every calibration of the rule is made: in `policy.m`'s parameterisation (`apply_BC11.py`).
- φπ = pi_r/(1−ρ) and φu = u_r/(1−ρ) are reported as THE rule's long-run responses.
- The estimate's φπ is tested against 1 by the delta method.
- **R387:** the pilot STOPS (error) if the live φπ ≤ 1.
- **R386:** φu reproduces the live −0.3413, so the values written are unchanged.

What this delivers: a future calibration of ρ in `policy.m` cannot drop the long-run response below 1 without stopping the pilot. What
it does not deliver: a run-time override of `au_taylor_rho` alone in `M_.params` (diagnostics) still changes the long-run response.
Stated.

**Proof:**
- **C0:** the clone pilot's joint `.mod` is byte-identical to the live one (blob 0b951ee2b478).
- **C1, the R387 control:** a clone pilot with R376's rule (ρ 0.85 alone; φπ 0.28) must ABORT on the R387 error. A wall that cannot
  fire measures nothing.
- Then the live apply and pilot, with the blob unchanged.
- No battery: an identical joint owes none (R97).

## BC1.2 (R388) — the inflation measure, decided by the Australian estimate

**Tier 0** (`tools/bc12_tier0.m`), in the block's frame: policy.m's dbase, range and the R89 conditional OLS (u-weight held at the live
−0.0273056). One sample for both specs (the first three quarters dropped).
- (a) the live term, the quarterly CPI gap(−1);
- (b) year-ended CPI gap(−1) in quarterly-rate units, (π(−1)+…+π(−4))/4.

**Control C0:** (a) on policy.m's own sample reproduces the block report's conditional (ρ, π) to 1e-6.

**Choice rule (R388, fixed now):**
- A spec is ELIGIBLE iff its inflation coefficient has t ≥ 1.96 on the full sample.
- Among eligible specs, the lower BIC wins. |ΔBIC| < 2 is a tie, and a tie goes to (b).
- If (a) wins, BC1.2 is NULL (no model change), recorded as such.
- If neither is eligible, the live (a) stays (no change; disclosed).
- (c), Prima's expected year-ended CPI 4 q ahead, is not built (R388) unless both fail.

**If (b) wins** (a model change):
- `policy.mod` gains `AU_PI_GAP_YY = (AU_PI_GAP + AU_PI_GAP(−1) + AU_PI_GAP(−2) + AU_PI_GAP(−3))/4` and the rule reads `AU_PI_GAP_YY(−1)`.
- ρ stays CALIBRATED 0.92 (R384), and π is re-derived from (b)'s estimated φπ.
- The row screen runs in a clone (full: the R0 panel, the LR mini, the PF gates incl. W3e), then the batch landing BC1L1.
- Every shock moves CPI, so every class-table arm can move. Pre-registered rows to read:
  - the eps_i CPI y/y and consumption cells;
  - the 10-year cells (ρ unchanged, so `financial.m`'s weights do not move);
  - W3e and BK determinacy in MCE/HY;
  - the LR rows of the eps_pibar arms.
- Kill clauses: the battery's own walls (D0–D5). Bands warn (R391 is for Prima, the class bands stay as they are).

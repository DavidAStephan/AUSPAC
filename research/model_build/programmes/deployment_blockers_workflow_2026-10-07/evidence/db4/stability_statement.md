<!-- written 2026-10-07, row DB4.8; pointers only, no new solver work -->
# DB4.8 — the stability statement (for the paper's solution appendix, DB6.2 F, in these words)

**R0 (backward).** The model is simulated by `simul_backward_model` from the data-launched baseline (`auspac/parity/auspac_baseline.m`); there
is no eigenvalue or Blanchard–Kahn test anywhere in AUSPAC (STANDING_CLAUSES clause 1: no `stoch_simul`, no `check;`), and the stability
statement for R0 is the measured REVERSION on every arm of the shock-scale ladder (`auspac/probes/scale_ladder_report.txt`, DB4.6: GDP at
T = 200 beside its peak for the policy rate ±50..±300 bp, commodity prices ±5..±40 %, world demand ±1..±4 %, government consumption 1..4 %
of GDP) and the LR probe's sixteen long-run arms (`auspac/probes/lr_neutrality_report.txt`: LR1/LR2/LR4 exact at T = 200, LR3 with 37
slow-mode rows disclosed under R100). Linearity is stated as the ladder's validity range (DISCLOSURES line 34), outside which a scenario
leg prints a warning.

**MCE and HY (perfect foresight).** Uniqueness is NOT tested: a perfect-foresight solve finds a path, not the set of paths. What IS
tested, on every battery: (i) the relative residual of the solved path on every equation, wall 1e-10 (`pf_phase2_probe` LEG B,
`pf_monetary_irf`, `hyb_monetary_irf` C-H6); (ii) the terminal condition derived ONCE at 2T = 400 as a fixed point of the model's own
drift (`pf_solve_fp`, the terminal-condition fixed-point line of `pf_phase2_report.txt`) and held fixed; (iii) horizon insensitivity,
LEG C (T = 200 against 2T = 400, wall 1e-3 on the reported window) and DB4.7's re-solve of the published forward examples at T = 300/400;
(iv) the cold negative controls (a guess-free solve must FAIL the wall, so the wall is seen to fail). The HY regime's horizon ladder
(runs B/C, T = 300/400) is a record-tier exhibit (DB0.6). The m = 1 MCE recursion is a closed item; its wedge against native Dynare
MCE is measured for dwellings (1.15e-2 on eps_i at the current lag, DB2.6) and disclosed, not scored.

**What the statement does not claim.** No determinacy, no saddle-path count, no stochastic simulation; the forward regimes publish
deviations from their own no-shock path only (R9-P) because the forward no-shock level is not a forecast.

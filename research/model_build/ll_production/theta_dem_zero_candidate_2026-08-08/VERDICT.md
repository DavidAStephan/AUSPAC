# CANDIDATE: theta_dem = theta_dem_nmk = 0 — VERDICT: REJECT (2026-08-08)

Principal-instructed candidate run ("adopt theta_dem = theta_dem_nmk = 0; run the full
candidate pipeline; bring back the verdict before anything is adopted permanently").
Candidate `.mod` sha1 = `bdc1adc1a0279285360efe0a564172ed206fe89a` (stamped in every
report in this folder). Baseline = HEAD `4bb788e4` (theta_dem = theta_dem_nmk = 0.05 [superseded]).
`candidate.patch` reproduces the candidate exactly (`git apply candidate.patch`).

**The tree was restored to HEAD after measurement — nothing is adopted.** Pins, the C18
fan, and the paper were deliberately NOT re-based (see "Pipeline steps not run" below).

## Verdict summary — 2 of 3 stability gates fail substantively

| step | result |
|---|---|
| check_bk_var (REGIME=0, production) | **FAIL** — non-monetary reversion: `eps_wdr → yhat_au` ends +0.028% (33% of peak, rev=0); `eps_tot_perm → yhat_au` ends +0.114% (34% of peak, rev=0). Permanent shocks leave a permanent output-gap displacement once the reconciliation drain is off. max|eig| = 1.000000 (no blow-up — this is a pure non-reversion failure). |
| check_bk (HYBRID, REGIME=2) | determinacy PASS (n_exp=3=nsfwrd), irf/nom/revert all pass; fails only the EIG_PIN drift tripwire (root 1.090356 → 1.092148604), which any parameter change trips and re-pinning would clear. |
| check_bk (full-MCE, REGIME=1) | **FAIL — substantive, the predicted risk**: NOMINAL block breached, `pi_au` peak −0.2005%/q vs the 0.15 bound (+34% over) and `pi_w` −0.5346 vs 0.50. Determinacy itself holds (n_exp=11=nsfwrd, max|eig| 2.216578 ≈ pin). Removing the drain deepens the MCE demand trough (yhat −0.5321%) and the price response overshoots the sanity bound. |
| C21 fragility register | Baseline passes its own gates, but monetary overshoot headroom halves: `max_pos_after20` +0.1305% vs ~0.108% pinned (52% of the 0.25% threshold consumed). `beta_cl=0.80` [superseded] (the C21 free-estimate probe value, not the live 0.0716) now FAILS the R0 reversion gate outright (0.1101 > 0.10; previously the documented borderline). `alpha_c_r` rows fail as always (documented fragile channels — unchanged in kind). |
| Determinacy boundary ray | No problem: HOLDS across the whole grid to λ=512, verified-determinate ≥ 1.241836; candidate root 1.092149 → 38.1% of margin consumed (vs 38–40% at recent committed vintages). |
| check_gn_residuals | PASS (1.11e-16) — parameter-free identity, as expected. |
| Wedge re-measure (wedge_residual_legs) | **The wedge program's scored metric collapses backward**: aggregate non-EC residual 0.0724 → 0.2601 pp (+259%; ray census x0.00 row, confirmed leg-by-leg this run). EC-DRAIN ≡ 0 by construction, so the entire demand≡VA wedge is permanently unreconciled. The shocks the endgame drove to near-zero return to the top of the list: eps_s 0.0251, eps_pcom 0.0242, eps_m_ne 0.0193. |

## Why this fails (mechanism)

`theta_dem`/`theta_dem_nmk` are the only error-correction of `yhat_nm_dem`/`yhat_nmk_dem`
to the supply norm (au_pac.mod:3096/:3129), and `cap_rec_E` (:3066) becomes an exact
unit-root accumulator at zero. The 2026-08-07 ray census (research/model_build/accounting_identities/wedge_endgame_2026-08-07/
CENSUS_THETA_DEM.txt, x0.00 row) already showed drift rising monotonically as the speeds
scale down; the full gate battery now shows where it breaks: permanent-shock reversion at
REGIME=0 and the nominal bound at full-MCE.

## Pipeline steps not run, and why

`repin_irf`/`derive_*_pins`, `irf_uncertainty_bands` (C18), and the RDP re-base were
skipped: they overwrite the AUTHORITATIVE records (`dynare/pins/CURRENT_IRF_PINS.txt`,
paper artifacts) and only make sense for a candidate that passes the gates. Re-basing them
on a gate-failing model would have manufactured exactly the stale-authoritative-artifact
hazard this repo's conventions exist to prevent. If the principal overrules the verdict,
apply `candidate.patch` and run those steps then (plus Tier-3 at commit).

## Housekeeping notes

- All theta0 gate/diagnostic reports are preserved in this folder (`*_theta0.txt`);
  the tracked copies under `dynare/` were restored to HEAD.
- `research/model_build/programmes/fix_workflow_2026-07-23/C21_fragility_register_results.txt` (untracked) was
  produced by this candidate run and has been MOVED here as
  `C21_fragility_register_results_theta0.txt`; a baseline C21 re-run is owed if that
  artifact is wanted fresh at HEAD.
- `dynare/au_pac/` build products are from the candidate's last compile (REGIME=2 boundary
  run); the next gate run recompiles from the restored `.mod`. `dynare/aux/model_object.json`
  was never re-exported and still matches HEAD (thetas 0.05) — `model_facts.py` is clean.
- Register: theta_dem remains settled at §1.-4 (0.05). This candidate was principal-
  instructed, measured, and REJECTED on the gates; if re-ruled, this folder is the evidence.

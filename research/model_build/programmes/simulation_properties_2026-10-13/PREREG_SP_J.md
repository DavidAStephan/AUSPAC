<!-- model-sha1: 88479fdc3db3e0a72fc9573d69543fcb6b8dcc37 | written: 2026-10-15 -->
# PREREG SP.J — the terms-of-trade gains in the consumption target's history (R238)

Written 2026-10-15 before any clone run. Record 88479fdc3db3 (SPGL1). The principal (R238): "Fix the history anyway", against the SP.J Tier 0
reading (§1.-848: the host fits 5 BIC worse with the gains in the history; disclosed).

**The change (`apply_SP_J.py`).** A new joint-level step `model/apply_tg_history.m`, called in build_joint after apply_import_income_gap, adds
the lagged gains term re-centred on its sample mean to AU_HH_OCOR_L's history in data/dbase_updated.mat (guarded against a second application).
The .mod is unchanged (the term was already in the joint equation); the target constant is unchanged (Check V: the block's estimate stands); the
history residual becomes a constant (−mean) instead of mirroring the gains; the term is zero at launch, so the launch level does not move.

**C1 expected:** the joint .mod byte-identical to the record (blob 88479fdc3db3). **P1 purpose:** the pilot log prints the apply_tg_history line
(the guard passed and the history was adjusted). **Bars (R0, control row on the clone):** eps_i consumption in [−0.35, −0.15], GDP in [−0.45,
−0.25]; eps_g GDP 1.15 ± 0.10; eps_s consumption in [−0.20, +0.25]; eps_tot_perm consumption ≥ +0.24; eps_tax ≤ 0; the no-shock path at Q8/Q40
within ±0.5 % of the record (a history change moves the baseline through the inversion, not the IRFs). **Battery:** the lean chain; a pilot that
fails, Check RC FAIL or a new mini LR failure ⇒ STOP; the landing battery's exit rows ⇒ REVERT.

## §2 — v2 (2026-10-15), after the v1 clone pilot FAILED WALL 1 (§1.-850)

v1 ran the step in build_joint, after fiscal.m had hand-built its saving/wealth identity histories from log C − AU_HH_OCOR_L; the pilot's
replication then failed (AU_IV_L 2.9e-4 vs 1e-6). v2 runs it in run_pilot.m BEFORE the fiscal block; build_joint is untouched. Everything else,
the bars and the kill clauses unchanged.

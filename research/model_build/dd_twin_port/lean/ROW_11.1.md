<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L84A | written: 2026-09-14 -->
# ROW 11.1 (RE-SCOPED BY MEASUREMENT) — the employment target's LIVE law. Tag `L85A`
Script `apply_11_1.py` (8 anchors). Snapshot `research/model_build/dd_twin_port/lean/snap_11.1/` (employment.mod/.m == HEAD). Base `L84A` (11.14, 10.0/10.1 landed).
⚖ **Re-scope (autonomous):** the driver named 3.8C (production's employment HOST basing). Measurement (`ROW_11_1/p111_ugap_report.txt`) puts the
`eps_g` labour miss in the TARGET, not the host: production `n_hat` +0.3455 @Q6 vs twin `AU_N_HAT` +0.0884 @Q4 (3.9×) on a similar demand gap
(+0.30 vs +0.24); the host follows (`n_level` 0.4565 vs 0.1409); participation is small in both. 3.8C stays filed (its eps_ustar/eps_pop_bar payload).

## Object
Production's LIVE `n_hat = rho_n_aux*n_hat(-1) + (yhat_nm_dem(-1)/w_qn_nm)*a_n_y + a_n_pop*dln_pop_bar(-1) + a_n_rw*(ln_rw_level(-1)/100)`
(`au_pac.mod:2199`) vs the satellite `var_n` (`a_n_y*yhat_nm(-1)`, which the mint correctly sees). The twin compiled the SATELLITE law live.
Port: `AU_N_HAT_LIVE` with the live law (a_n_rw NOT ported, disclosed) and `AU_N_TARGET_LIVE` → `AU_N_TARGET` by Zimic rename (dwelling precedent);
belief `AU_N_HAT`/`AU_N_TARGET` and the mint unchanged.

## Predictions
| # | prediction | a miss means |
|---|---|---|
| W1 | build + PILOT ALL PASS; minted `h_pac_n_*` unchanged (mint sees the belief form) | a leak into the mint |
| W2 | ⭐ R0 `eps_g/unemployment_gap_pp` −0.130 → **[−0.40, −0.20]** (production −0.385; 1/w_qn_nm = 1.715× on the forcing plus persistence) | unchanged ⇒ the target does not reach the host |
| W3 | R0 `eps_i` unemployment larger in magnitude (the same forcing channel); policy rate on `eps_g` rises more | — |
| W4 | Check H: a NEW ZIMIC wedge on `AU_N_TARGET` (history = belief law, joint = live) — owed a pin, like AU_IH_TARGET | a different identity failure is a defect |
| W5 | walls D1/D5 hold; clause 3′/6: no new lost class sign beyond R50/R54, no new beyond-2× cell | kill ⇒ REVERT |

## ⛔ `L85A` — REVERTED (register §1.-427). Evidence `ROW_11_1_L85A/`.
W1 build MET (PILOT ALL PASS; live-target history sd 5.71e-2 vs belief 5.35e-3, ×10.7). ⛔ **The R0 no-shock projection EXPLODES**: backward
Newton fails at simulation iteration 139 with `AU_YHAT_NM_DEM` 2.22, `AU_N_HAT_LIVE` 2.71, `AU_N_LEVEL` 2.59, `AU_U_GAP` −205 (PF, shock-battery,
phase-attribution and equivalence legs all abort; the visible error is Dynare 7.0's own catch block calling an undefined
`dynamic_backward_model_for_simulation` — a Dynare bug that MASKS the Newton failure, not the cause).
**Why:** production's LIVE law feeds the target from `yhat_nm_dem`, a DRIFTLESS ACCUMULATION (`theta_dem = 0`, ruled/locked). Around production's
own steady state it is stationary; in the twin's add-factored baseline the carried host residuals give it a drift, and ÷`w_qn_nm` × the
employment → income → demand loop turns that drift into an explosion. The belief form was bounded because `AU_YHAT_NM` (supply's structural gap)
is stationary.
⭐ **What the row proved and keeps:** the twin's live employment target reads the damped belief proxy `AU_YHAT_NM` where production's live target
reads `yhat_nm_dem/w_qn_nm` — the measured 3.9× gap. ⚠ [corrected] I first called this a supply-side under-response; production's `yhat_nm` is the
SAME proxy (`au_pac.mod:2278`). The faithful port fails on the twin BASELINE's drift of the driftless demand accumulation ⇒ ledger row **11.18**.
`theta_dem` is NOT reopened (locked ruling).

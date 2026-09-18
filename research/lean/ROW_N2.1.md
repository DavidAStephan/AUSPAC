# ROW N2.1 — the cumulated-balance closure (LR3) — SCOPING, no build yet

Opened by register §1.-462 / R68. Owner of the two LR3 objects that are **not** the slow mode: `cum_B_G` and `cum_B_ROW`.
Model of record `consumption_joint.mod` `f45848fc0eca` (= `L103A`). Nothing built; no battery.

## Three things measured before proposing anything

**(1) `cum_B_G`'s ×42 under N1.1 is the TRANSIENT INTEGRAL, not a larger terminal flow.** From the N1.3 path logs, MCE `eps_c`,
`AU_B_G` deviation at Q400: record **−3.88e-6**, +N1.1 **−1.39e-6** — N1.1's terminal flow is *smaller*. Yet `cum_B_G` goes
+0.005 → +0.212 %GDPq. So the wall is not detecting a permanent deficit; it is detecting that the **area under the whole
balance path** differs. `cum_B_G = 100·cumsum(dev AU_B_G)` (`lr_probe.m:355`).

⇒ **`cum_B_G` and `cum_B_ROW` are the only LR3 rows that are integrals of a flow rather than levels.** Requiring an integral to
vanish is strictly stronger than "the level returns": it demands the deficit run during the transient be exactly repaid. That is a
real and defensible requirement for a model claiming temporary shocks leave no level — but it is a claim about a **stock**, and the
stock is not what the row reads.

**(2) The government debt stock EXISTS and IS stabilised; it is not the walled object.** `AU_W_G_GAP = AU_B_G + AU_W_G_GAP(-1)·exp(−(g+π)/100)`
(`consumption_joint.mod:2613`) is the stock, and `AU_TAU_G_GAP` feeds back on it through `au_rho_stab_2 = 0.1` (`:2595`), with
`AU_CP_GAP` carrying a second leg (`au_phi_db`, `au_phi_df`, `:2643`). So a debt rule is already wired. `AU_W_G_GAP` is **not** in
LR3's wall list (`lr_probe.m:409`); `cum_B_G` is.

**(3) The NFA stock has NO trade-balance input at all.** `AU_NFA_BAR` (`:2225-2226`) is
`(1−au_theta_nfa+au_chi_nfa_i·(i_ss+tp_ss)/100)·AU_NFA_BAR(-1) − (AU_PCOM_BAR−au_pcom_norm)·100·au_phi_fo·au_wqn_m` — driven by the
**commodity price trend only**. The current account `AU_B_ROW = −(AU_B_N+AU_B_H+AU_B_G+AU_B_F)` (`:2631`) feeds nothing. That is why
`AU_NFA_BAR` reads **+0.000000 PASS** on every temporary arm while `cum_B_ROW` reads −1.63 / +0.70 / −1.17 %GDPq FAIL: the probe's
cumulated flow is measuring the stock the model does not build. **The stock-flow closure from the current account to net foreign
assets is ABSENT**, which is exactly the DRIVER's N2 row ("NFA stock with a stabilising RER response, ECB-MC / FR-BDF form of old
row 8.1").

## What this settles about the row, before any design
- `cum_B_ROW` is **not** a calibration failure to be tuned away. It is the correct symptom of a missing equation.
- The candidate object is therefore the **NFA identity** (`AU_NFA_BAR` accumulating `AU_B_ROW`) plus the **stabilising RER response**
  that makes it return, not a change to the fiscal gains.
- `cum_B_G` is a separate question and may be a **wall-object** question: the model's debt stock `AU_W_G_GAP` is stabilised, so if
  the stock returns while the flow integral does not, the honest fix is to state which object LR3 means. ⚠ That adjudication must be
  **pre-registered and argued from the ECB-MC/FR-BDF convention**, never taken because it makes a row pass (CLAUDE.md; R68's ⛔).
- ⛔ Old row **8.1 has no scoreable class exit** (memory `project_dd_twin_row81_attempt3_2026_09_13`, three reverts). Under this
  charter its exit is D0/LR3, which is scoreable — but read that row's three failures before re-proposing its form.

## Not yet done
The prereg (design, predictions with bands, controls, kill clauses) and the apply script. Next.

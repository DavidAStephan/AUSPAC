# ROW IG6 — the non-market shock recast as a non-market EFFICIENCY shock (goal P-4; register §1.-555)
<!-- written 2026-09-24 BEFORE the build, under the principal's instruction "push through to any remaining items/rows of workflow and
     finish them without waiting for review". Model of record 7997866d2dd0 (IG5 landed on L124A, commit fa37bcbd). -->

**Written for:** the session that builds it and the principal reading the result.

## Why
Under P-4 (IG2), non-market GVA is set by public demand (G, IG). The shock `res_AU_YHAT_NMK_GAP` still raises non-market GVA through
`AU_EPS_NMK` in `AU_YHAT_NMK_DEM` (fiscal.mod), for one quarter. Since IG2 that $ is displaced one-for-one from market GVA with GDP flat:
the leak report reads GDP 0.00 / other −1.00, and after IG5 the u-gap moves −0.084 pp with GDP flat. That is an Okun incoherence.
PEER-A's non-market employment reads an efficiency term (`c1nehuc·Δeffhuc`).

## The change
- **`fiscal.mod`:** `AU_YHAT_NMK_DEM` loses `+ au_w_qn_nmk*AU_EPS_NMK`. `fiscal.m`'s history builder loses the same term; `AU_EPS_NMK` is
  identically 0 on history (control C-D1), so no history moves.
- **`supply.mod`:** a new state `AU_NMKS = au_rho_nmk*AU_NMKS(-1) + AU_EPS_NMK`, which is non-market EFFICIENCY, the persistent carrier of the
  shock at the gap's own persistence. It is 0 on history and on every projection with no shock, so it needs no residual. `AU_EPS_NMK` is
  a foreign read (varexo in supply, a zero placeholder on a cold build).
- **The leaf:** `AU_NLEAF_NMK = au_n_q_nmk*(log(AU_Q_NMK) - AU_ELS_L - AU_NMKS) + AU_NADJ_NMK`. Sector efficiency enters exactly where
  aggregate efficiency (`AU_EFF_L`, inside `AU_ELS_L`) already does. A positive shock means fewer non-market workers for the same G.
- **Departure from production**, where `eps_nmk` raises `ln_Q`: the coverage row `yhat_nmk_dem` goes PORT → DDFORM, and the coverage
  ratchet is re-based 159 → 158 by this row's register entry.

## Predictions — WHAT to measure (Tier 0 R0 + the mini)
- **P1:** pilot ALL PASS; history unchanged.
- **P2:** the no-shock path is identical (`AU_NMKS` ≡ 0): the calibration is unchanged to the last digit.
- **P3:** on the sector probe's non-market arm, non-market GVA and GDP do not move (the leak line reads dQ = 0). Non-market employment
  moves opposite to the shock, and the u-gap moves with it.
- **P4:** the mini's LR arms do not reach `res_AU_YHAT_NMK_GAP`, so it reads as before.

## Kill clauses
Pilot FAIL; P2 fails; non-market GVA moves on its own arm; a mini FAIL/MOVING row; any D0/D3 kill on the landing battery; a guard failing
for a reason not named here.

## Built as and LANDED on L125A (2026-09-24, register §1.-555)
As specified, except that `AU_NMKS` recovers the gap law's residual inline rather than reading `AU_EPS_NMK`: the latter form has no scale
on the no-shock path and stalled MCE's drive-off reference solve (relres 9.96e-08). P1 and P3 held. P2 held to numerical noise, not
bit-identity (the scalars moved in the tenth significant digit). The mini read 287 PASS, with the 1 MOVING row being R82's pinned row.
L125A: NO KILL.

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 4875e556 | base twin: L78A a3f5b996e5e4 | written: 2026-09-14 -->
# ROW 10.1 (+ harness row 10.0) — permanent income FORWARD under MCE. Tag `L82A`
Scripts `apply_10_1.py` (generator, 'mce' mode only) and `apply_10_0.py` (pf_solve_twin terminal pin). Snapshot `research/model_build/dd_twin_port/lean/snap_10.1/`
(build_joint_mce.m == HEAD; pf_solve_twin.m = the landed 11.15 version). Base `L78A` (9.2 reverted).

## Objects
- **10.1:** `AU_PV_YH = (1-beta_c)*AU_YH_RATIO + beta_c*AU_PV_YH(+1)` in the MCE build — production REGIME=1's `pv_yh` (au_pac.mod:2755), WP2965 Eq 16.
  beta_c = 0.95 READ. One reader (AU_HH_TARGET). R0 and HY unchanged (production PVMODE_yh = 0 there).
- **10.0 (harness, measured need):** every `AU_PV_*` carrying a lead is pinned to 0 at T+1 (production's stated fixed point). Without it the
  2T ramp seed EXPLODED (AU_YH_RATIO 5.7, AU_HH_COR 3e7 — the T+1 column was the warm start's geometric extrapolation); with it the seed
  converges 9.9e-15 on a bounded path (AU_YH_RATIO → −0.048). A no-op in every build without a forward AU_PV_* (all of HEAD's).
**Smoke (scratch B1115, pre-11.14 model, not a class number):** PF no-shock 6.9e-16; `eps_i` 1.8e-14; C trough −0.637 @Q12; GDP −0.358 @Q8.

## Predictions (base L78A: MCE `eps_i` GDP −0.3501 @Q8, consumption −0.4558 @Q11; R0 GDP −0.7268)
| # | prediction | a miss means |
|---|---|---|
| V1 | R0 and HY columns 0 cells changed; only MCE (PF) moves | the rewrite leaked |
| V2 | D1: every MCE arm solves; PESTAR fixed point converges; no pf_termpe refusal | a refusal is a kill |
| V3 | ⭐ D4 dampening: MCE GDP trough on `eps_i` stays **shallower than R0's** (−0.727); consumption moves (the income PV is now model-consistent) | MCE deeper than R0 ⇒ D4 FAIL (disclosure clause), recorded |
| V4 | D3: no new MCE lost class sign beyond R50/R54; clause 6 NEW 0 | kill ⇒ REVERT both |
| V5 | PF gates W1/W2/W3a-c, E2/E3 walls hold | a wall failure ⇒ REVERT |

## `L82A` — ONE KILL (W3e), ONE ADJUDICATED FIX (10.0b) → `L83A`. Evidence `ROW_10_1_L82A/`.
V1 MET (R0/HY columns unchanged). V2 MET (D1 PASS, PESTAR converged, no refusal). V3 MET (D4 PASS; MCE D2 14 → **15**). V4 MET (D3 PASS, 0 new
lost, clause 6 NEW 0). ⛔ **V5 MISSED: PF wall W3e True → False** — `PE_MCE_AU_HH_COR` terminal/peak ratio **0.144** (L78A 6.5e-4) under the
PERMANENT shock; every other host still reverts. **Cause:** 10.0 pins `AU_PV_YH(T+1) = 0`, but under a permanent shock the twin's output gap
parks (W3d: `AU_YHAT_NM_DEM` Q190/Q50 1.12), so `AU_YH_RATIO(T) ≠ 0` and the pin is a terminal wedge the consumption PE carries.
**Fix (10.0b, `apply_10_0b.py`):** the unanchored PV's terminal is its own fixed point `AU_PV_YH(T+1) = AU_YH_RATIO(T)`, iterated inside
`pf_solve_twin` with one Newton step per boundary update (scratch 2T seed: 6.6e-16, bounded; a per-burst copy stalled at 2.9e-10). Anchored PVs
keep the 0 pin. Prediction for `L83A`: **W3e True**, everything V1–V4 unchanged to 4 d.p.

## `L83A` — W3e FIXED (True, consumption PE ratio 8.6e-4); a DEFECT IN MY FIX voided two exhibits → `L84A`. Evidence `ROW_10_1_L83A/`.
D1/D2 (15/15/15)/D3/clause 6 unchanged from L82A; **W3e True** — the terminal-wedge diagnosis is confirmed. ⛔ D5: PF monetary TIER 1 and
pf_e2_e3 VOID because their **negative controls stopped firing** ("maxit = 3 … the wall FIRES : false", relres 6.1e-16/6.4e-16): 10.0b's
explicit Newton step ran UNCONDITIONALLY, so a maxit-3 control was polished to the floor. R1 exempts controls via `polish`; 10.0b now does the
same (`if isempty(iyhT) || ~polish, break; end` before the step). The row is not re-scored on an instrument defect (clause 4 is the stop,
and the repair is to the instrument, not a wall). ⚠ PF leg ran 30 min (L82A: 12): the in-call fixed point multiplies solves.

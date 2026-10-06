# ROW N1.2b — the drive-OFF wage-slack reference ramp judges rungs on the correctness wall — PRE-REGISTRATION

Harness row, no model change. Opened by N1.2's L100A revert (§1.-456). Snapshot `research/model_build/dd_twin_port/lean/snap_N1.2b/`. Battery `L101A` (fast, FB.1).

## Measured cause (scratch clone3, N1.2 applied, `repro_uref2.m`, reproduced in 36 s; the battery-conditions repro in ~16 min)
`pf_uref_twin`'s ramp on the trend-OFF historical map: rungs `NON-CONVERGED->SPLIT STALLED NON-CONVERGED->SPLIT NON-CONVERGED` at
**relres 1.44e-14** — correct residuals labelled non-converged by `pf_solve_pereq`'s stall rule (row 10.2m-b saw the same at 1.23e-14).
The ramp truncates at rung 37 and the straight-to-N finish DIVERGES (V0). A 10-quarter step-wise continuation also stops at 47 on the same
label (V1). Accepting a rung whose relres < 1e-10 (V2) reaches N = 400 at relres 1.37e-14, no truncation.
⚠ First isolated repro was INVALID: it compiled a stale `consumption_joint_mce.mod` (the pilot does not rebuild the MCE variant;
`pf_phase2_probe.m:94` does). Recorded, not used.

## Change
`pf_solve_ramp.m`: opt-in `opt.accept_relres` — a rung whose pereq label is not CONVERGED/STALLED but whose relres < accept_relres is
accepted and labelled `->ACCEPT-RELRES`. Absent => byte-identical. `pf_uref_twin.m`: its ramp passes `accept_relres = 1e-10`, the same wall its
own assert applies to the finished path.

## Reach and predictions (L101A, fast battery, model == L100R)
Only the reference paths `X_AU_UREF`/`X_AU_DEMREF`/`X_AU_RWREF` in builds that carry them (MCE), and only where a rung was mislabelled.
- P1 NO KILL; D0 OPEN 370, no new failure; D1–D5 PASS.
- P2 every report identical to FB1E except where a reference path's route changed: those may differ at the solver floor
  (|Δ| ≲ 1e-8 on IRF cells) — disclosed cell by cell by `compare_reports.py` against FB1E.
- P3 `pf_phase2_report.txt` R51 STATE/host unchanged (`ABSENT`, `AU_IB_NM`).
KILL: any D-line kill; any report difference above the solver floor that is not a reference-path route change.

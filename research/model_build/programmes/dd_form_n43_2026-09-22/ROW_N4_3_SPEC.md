# ROW N4.3 — MCE's employment target reads a DIFFERENT OBJECT from R0/HY/PF (register §1.-519)

## What N4.3 was filed as, and what it actually is
Filed (§1.-518) as "the MCE labour block does not follow output on a permanent demand shock". MEASURED, from L114A's own long-run report,
no new run needed: **MCE's employment target reads the demand accumulator where every other regime reads the output gap, and on this arm the
two have OPPOSITE SIGNS.**

| arm `eps_wdr_perm`, Q200 | `AU_Y_GAP` | `AU_YHAT_NM_DEM` | employment `AU_N` | `AU_U_GAP` |
|---|---|---|---|---|
| R0  | **+0.012** | −0.144 | +0.019 | −0.009 |
| HY  | **+0.011** | −0.138 | +0.018 | −0.008 |
| MCE | **+0.069** | **−0.130** | **−0.117** | **+0.041** |

The compiled equations (`AU_N_HAT`, one line each):
- base / `_pf` / `_hyb`: `... + au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y + au_n_rw*AU_RW_L(-1)) + ...`
- `_mce`: `... + au_nlive*au_n_mkt_w*((AU_YHAT_NM_DEM(-1)-X_AU_DEMREF)/au_w_qn_nm*au_n_hat_y + au_n_rw*(AU_RW_L(-1)-X_AU_RWREF)) + ...`

## The cause, in one line
`build_joint_mce.m`'s `mceform` string was written for ROW N1.12 (the demand leg) and was never updated when **N1.13** moved the base to the
output gap: the builder learned to RECOGNISE the new base anchors (`ancY`, `ancYR`) and still substituted the OLD object. So MCE has carried
N1.12's employment target since 2026-09-21, and §1.-493's "both goals hold in all three regimes" was true of the goals while the MCE column
was never running the leg the entry describes. ⚠ This also explains §1.-516's unexplained fourth fact (MCE closed its u-gap with its output
gap at +0.15) and §1.-518's lost class sign: one defect, three symptoms.

## The change
`mceform` becomes `au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y + au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))`.
The referencing machinery (ROW 10.2r) is KEPT and only its object changes: `pf_uref_twin`'s column 2 dumps `AU_Y_GAP` instead of
`AU_YHAT_NM_DEM` on the drive-off path, and the exogenous is renamed `X_AU_DEMREF` -> `X_AU_YGAPREF`. Referencing is kept, not dropped, because
in a forward solve it makes the leg exactly zero at the terminal by construction; the reference is now ~0 (the rebased no-shock output gap), so
it is nearly a numerical no-op — which is itself the disclosure: the object, not the referencing, was the defect.
⚠ `/au_w_qn_nm` goes with the old object (N1.12 folded the market-share divisor into the accumulator; the output gap needs none), exactly as in
the base form.

## Predictions, written before the build
- P1 R0, HY and PF are BYTE-IDENTICAL: only `build_joint_mce`'s MCE branch changes. (The `_hyb` build calls the same function — assert its
  `AU_N_HAT` line is unchanged.)
- P2 MCE `eps_wdr_perm` at Q200: employment −0.117 -> POSITIVE, u-gap +0.041 -> NEGATIVE, and the class sign `MCE eps_wdr/unemployment_rate_pp`
  is REGAINED. MCE's output gap +0.069 moves TOWARD R0's +0.012.
- P3 This is NOT a no-op for any MCE arm: every arm on which the two objects differ moves. The MCE column of the class table and MCE's D0 rows
  must be re-read, not assumed.
- P4 The MCE no-shock path changes (the leg's level changes), so the two-pair calibration (N1.6h) is re-stamped; the no-shock u-gap must not
  worsen materially against the N2.2g terminal artefact already disclosed (−0.20 pp at Q200, +0.0015 at Q100).
- P5 The two goals still hold in MCE (productivity +1 % scales; the unconditional solve closes).

## Kill clauses
Pilot gate FAIL; P1 broken; the sign not regained; any NEW D0 failure in MCE; the MCE no-shock u-gap materially worse than the disclosed artefact.

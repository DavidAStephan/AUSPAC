<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-23 -->
# MI7 — the GDP aggregation direction: SCOPE, not a build (register §1.-524)
<!-- ⚠ the stamp above is PRODUCTION's. The twin read here is consumption_joint.mod md5 1b33f84ecf77 (the L116B model). -->

## 1. The structural fact, stated exactly `[stated]`
**Production** defines GDP bottom-up: `ln_Q = Σ_i w_qn_i·ln_Q_i + yhat_nm_dem + iv_gap` (au_pac.mod:2552). Expenditure GDP exists only as a
DIAGNOSTIC accumulator, `ln_Q_E` (:3126), which **error-corrects to ln_Q at `theta_E = 0.1`** and carries a supply-reconciliation term
`sup_rec_E = phi_sup_rec·(w_qn_nm·eps_q + w_qn_nmk·eps_nmk)` (:3124) so that supply residuals reach the expenditure side. So a farm, dwelling or
non-market supply gap raises production's GDP by its VA weight *immediately, by definition*, and expenditure follows over ~7 quarters.

**The twin** defines GDP as the exact expenditure identity `AU_YER = C + IB_M + IB_NM + IH + X − M + G + IG + IV + AU_REST_DEM` (:3085), where
`AU_REST_DEM` is an EXOGENOUS remainder held on the projection. Sector VA is derived (M1) and `AU_Q_WEDGE = AU_YER − ΣAU_Q_i` (:3115) closes the
sum exactly. A sector supply gap therefore reaches GDP only through whatever behavioural expenditure legs happen to read it.

## 2. Measured: how much of each sector gap reaches GDP today (R0, +1 % temporary gap, `evidence/r0_supply_diag_mi7_*`)

| sector gap +1 % | production's GDP effect at Q1 (by construction) | twin's GDP effect | delivered | where the rest goes |
|---|---|---|---|---|
| farm (`res_AU_YHAT_AG_GAP`, AR 0.68) | +0.0213 % | **+0.0084 % at Q1** (exports +0.037 %, inventories) | **39 %** | wedge −0.11 $bn |
| dwellings (`res_AU_YHAT_DW_GAP`, AR 0.945) | +0.0928 % | **−0.0017 % at Q1, +0.0156 % peak at Q4** (dwelling services in consumption) | **17 % at peak, wrong sign on impact** | wedge −0.73 $bn |
| non-market (`res_AU_YHAT_NMK_GAP`, AR 0.21) | +0.1849 % | **0.0000 % at Q1**, +0.0031 % at Q4 | **≈ 0 %** | wedge −1.25 $bn |

⚠ **The non-market row exposes an incoherence M4 created:** the employment leaves read sector OUTPUT (`AU_NLEAF_NMK` reads `AU_Q_NMK`), so the
u-gap falls **−0.079 pp at Q1 with GDP flat** — the labour market sees a boom that output does not. Before M4 the severed edge cost only
"GDP does not move"; since M4 it costs an Okun relation that points the wrong way on non-market shocks. This is the strongest reason not to
leave MI7 as pure disclosure.

## 3. Options, and the observation that unifies them
Write the expenditure remainder as `AU_REST_DEM = R̄ − θ·(AU_Q_WEDGE(−1)/AU_YER(−1) − w̄)·AU_YER(−1)`, i.e. the remainder error-corrects the
WEDGE SHARE toward a reference `w̄`. Then:
- **θ = 0** is today's twin: expenditure-determined at every horizon (Option A, accept and disclose).
- **θ = production's `theta_E` = 0.1** is production's own device transplanted: expenditure-determined in the short run, supply-determined in
  the long run, with the same half-life (~7 q) production's `ln_Q_E` has (Option B, the recommendation).
- **θ → ∞ (or the contemporaneous form)** is the aggregation FLIP: GDP = ΣVA + wedge trend, expenditure residual (Option C).
One parameter, READ from production, spans the whole design space; Option B is not a compromise between A and C, it is what production does.
What Option B keeps: `AU_YER` stays an exact identity; the wedge stays exactly `AU_YER − ΣVA`; adding-up to 1e-13 is untouched. What it
changes: `AU_REST_DEM` becomes ENDOGENOUS with a residual (zero on the projection, absorbing history), and GDP acquires a slow pull toward
the sector sum.

## 4. ⛔ THE PRECONDITION, measured: the wedge share DRIFTS on the no-shock path
`sector_layer_report.txt`: the wedge share of GDP is 6.68 % at Q1 and 7.28 % at Q200 — **+0.59 pp of GDP over the projection** (the mirror of
the dwellings-share slide disclosed at M2). That means the five sector capacities-plus-gaps do NOT add up to expenditure GDP on the projection:
they grow slightly slower. Switch on θ against the LAUNCH share and the remainder will pull GDP down by up to ~0.6 % over 200 quarters on the
no-shock path — **goal 1 (the unconditional solve closes gaps) breaks by construction.** So MI7 is two stages, and the first is not optional:
- **MI7a — make the sector layer's projection add up.** Either (i) find why the sector trends under-run expenditure GDP (candidates, in order:
  the dwellings capacity leg `au_kappa_qh·AU_KDW_L(−1) + (1−au_kappa_qh)·AU_ELS_L` growing slower than `AU_YSTAR_L`; the wedge's own trend
  share being genuinely non-constant in the data) and fix the trend; or (ii) reference `w̄` to the wedge share's OWN no-shock path (the X_*REF
  device of ROW 10.2r, which the MCE build already uses) so the error-correction sees only shock-induced deviations. (i) is the honest fix;
  (ii) is the fallback and must be disclosed as one.
- **MI7b — the θ device**, only after MI7a, with θ = `theta_E` READ.

## 5. Predictions for MI7b, written now so the build cannot move them
- P1 No-shock path unchanged to solver precision (this is MI7a's exit test, restated).
- P2 Farm gap +1 %: GDP at Q4 rises to within 25 % of production's 0.0213·(gap path) cumulated at θ = 0.1; the wedge deviation halves in ~7 q.
- P3 Non-market gap +1 %: GDP positive by Q2 and the Q1 u-gap fall (−0.079) is followed by a GDP rise of the same sign — the Okun incoherence
  closes in direction, not yet in size (production's is contemporaneous; θ = 0.1 is not).
- P4 Every LR1/LR2 supply arm unchanged (a permanent productivity shock scales ΣVA and GDP together; the wedge share is scale-invariant).
- P5 LR3 temporary arms: no new failure — the wedge deviation is AR and returns; `AU_REST_DEM`'s residual is zero on every projection.
- P6 Monetary and fiscal class cells: unchanged to within D2's band rounding (the gaps these shocks move are demand gaps, already delivered).

## 6. Kill clauses
P1 broken; any new D0 failure; any lost class sign; the MCE forward solve refusing the endogenous remainder (a terminal-condition issue — the
remainder must be added to `pf_solve_twin`'s terminal set if it is).

## 7. What the build touches (for the estimate: about a day, one battery per stage)
`simulation/identities/model.inc` or `supply.mod` (the remainder's law + a wedge-share reference); `data/build_dbase.m` (`res_AU_REST_DEM`
history); `parity/twin_baseline.m` (stop projecting `AU_REST_DEM`; assert it is endogenous — the MI6 pattern); `gates/pilot_gate.m` (WALL 5's
"declares 1 exogenous (AU_REST_DEM)" self-check becomes 0); `check_twin_claims` pins for the many comments that say the remainder is exogenous;
coverage rows `ln_Q_E` (SUBST → PARTIAL: the θ device is now carried) and `sup_rec_E` (its DESIGN ground is WEAKENED by this scope — production's
term exists precisely to deliver supply residuals to expenditure, which is what MI7 is about; re-adjudicate at the build).

## 8. Recommendation
Build MI7a first as its own row — it is a finding in its own right (the sector layer's projection does not add up to GDP) and it is what
makes the dwellings-share slide disclosed at M2 a defect rather than a curiosity. Then MI7b with production's `theta_E`. Do NOT build Option C:
it discards the exact expenditure identity the charter asked for, and production itself does not do it — production is bottom-up in
*definition* but expenditure-determined in the *short run* through the same θ.

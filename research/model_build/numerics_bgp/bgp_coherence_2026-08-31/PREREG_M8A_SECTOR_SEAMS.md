# PREREG M8A — THE SECTOR-VA WEDGE AT ITS SOURCE (the principal's ruling on §1.-226's menu: "implement your recommendation (remember our objectives)")

<!-- repo-head: 19a136a6 + the §1.-226 session (uncommitted) | twin: endo 317 | param 685 | mod_sha1 15cf71c83371 | written: 2026-08-31, BEFORE the probe and BEFORE any edit -->

## THE RULING BEING EXECUTED
§1.-226 returned Ruling 2 with options (b)/(c)/(d); the recommendation was **(d): the
sector-VA wedge is not a demand-gap phenomenon — fix it at its source, the M8/BGP3
aggregation and trend seams**. The principal ruled: *"implement your recommendation
(remember our objectives) then design the next stage workflow."* Objective 3 is the
yardstick: g(potential) = g(VA) = g(expenditure) at the assumed pop+prody rates, to small
precision. The economy pair already passes (0.0143 < 0.05); the sector legs (printed
0.2717 / 0.1032) are the object.

## WHAT DESK ARITHMETIC ALREADY SHOWS (all `[stated]` from the compiled joint + probe reports)
1. **The aggregation** (`consumption_joint.mod:2402`): each component enters as
   `w_j·m_j·(dln X_j − g_j/100)` and the level re-adds `w_qn_nm·g_qnm/100`. ALL g_j
   constants AND g_qnm are ONE rate, 0.75 — and production's are identical (`model_facts`:
   g_c..g_m, g_qnm all 0.750, `au_pac.mod:1195-1201,1610`). The twin is FAITHFUL here.
2. **Σ(w_j·m_j) = 0.4693 ≠ w_qn_nm = 0.583** (computed from the compiled params): the
   identity is not homogeneous of degree 1 in component growth. Production never sees this
   — its world has ONE growth rate (0.75) where the identity is coherent by construction.
   The twin's g_y* = 0.556 exposes it: at common growth g the implied VA growth is
   `[0.4693·(g−0.75) + 0.583·0.75]/0.583` = 0.805·g + 0.146 %/q → at g* = 0.556: **0.594**.
3. **`AU_Q_NM_DEM_L` is share-SCALED** (the gap subtracts `w_qn_nm·AU_QN_NM_L`), so the
   coherence probe's sector-VA row — raw drift 0.2899 against unscaled growth rates — is a
   UNIT-CLASS MISMATCH (CLAUDE.md's named seam, here 0.583×). Honest sector-VA growth =
   0.2899/0.583 = **0.4972 %/q**; honest wedge to g(POT) = 0.5617 is **−0.065**, not −0.272.
4. **The sector-potential wedge is the capital transition, arithmetically**: CES
   (α = 0.35) gives g(QN_NM_L) = 0.65·g(ELS) + 0.35·g(KB_NM); the measured −0.1628 wedge
   back-solves g(KB_NM) ≈ **0.091 %/q** — investment grows at 0.589 while the stock, launched
   far below its BGP ratio, compounds slowly. A launch-condition property (§1.-103's boom
   class), not a specification defect — IF g(KB_NM) is rising toward g* across windows.
5. **RULED OUT BY ARITHMETIC, recorded**: replacing the 0.75 constants with g_y* (the
   BGP2 one-rate pattern) makes the structural piece exact but REMOVES the +0.038 it
   currently contributes, moving honest VA growth 0.497 → 0.460 — WORSE — while breaking
   production fidelity for no economic gain. Not taken. The level-leg closure stays dead
   (§1.-226). `theta_dem` stays locked.

## THE PLAN (measurement → instrument repair → wall — no model-file edits)
1. **Probe** `dd_twin/probes/bgp_sector_seam_probe.m`: on the shipped baseline, decompose
   drift(AU_Q_NM_DEM_L) leg by leg (identity, no residual in :2402 — the sum must
   reproduce the drift to machine precision); print each component's projected growth vs
   the 0.75 constant; the dispersion total D; g(KB_NM) early/late and the CES arithmetic
   check; drift(AU_YHAT_NM_DEM) and AU_EPS_Q flatness; the honest unit-coherent triple.
2. **Repair `bgp_coherence_probe`'s sector rows** to one unit class (VA growth =
   drift/w_qn_nm), quoting the superseded 0.2717/0.1032 at the site.
3. **Arm the sector wall** on the honest |g(POT) − g(sector VA)| at measured×3
   (production's wall-setting doctrine; completes M3's "WALLS PASS on BOTH pairs"). The
   sector-POTENTIAL line stays REPORTED with its transition attribution — walling a
   launch transition would fail by construction until the transition completes (the T7
   class), which is a disclosure, not a wall.

## PREDICTIONS
- **PB-1 (identity):** the per-leg decomposition reproduces drift(AU_Q_NM_DEM_L) to
  < 1e-9 %/q. KILL: a residual means :2402 was mis-read — stop, no edits.
- **PB-2 (structure):** the common-g structural piece = 0.4693·(g*−0.75) + 0.583·0.75 =
  **+0.3462 %/q**; dispersion D = measured drift − 0.3462 ≈ **−0.056 ± 0.010 %/q** (scaled).
- **PB-3 (dispersion carriers):** the largest |D| legs are imports (g_M ≈ 0.609 entering
  negatively, ≈ −0.012) and business investment (g ≈ 0.589), plus the use-share legs
  (K_DW_USE / X_RES_USE) — their split is measured, not predicted.
- **PB-4 (CES):** 0.65·g(ELS) + 0.35·g(KB_NM) reproduces g(QN_NM_L) = 0.3932 within
  0.01 %/q, with g(KB_NM) = 0.091 ± 0.02. KILL: if the CES arithmetic does not close, the
  transition attribution is wrong — stop before arming anything.
- **PB-5 (transition direction):** g(KB_NM) RISES from the early window to the late one
  (converging toward its BGP). FALLING ⇒ not a transition ⇒ investigate before any edit.
- **PB-6 (honest triple):** VA growth 0.497 ± 0.005; |g(POT) − g(VA)| ≈ 0.065; the walled
  economy pair unchanged at 0.0143.
- **PB-7 (the gap's own drift):** drift(AU_YHAT_NM_DEM) ≈ 0.2899 − 0.583·0.3932 =
  **+0.061 %/q** (scaled) with AU_EPS_Q flat — the §1.-103 baseline-boom account seen from
  the sector side; consistency check, not a wall.
- **NC:** dropping the imports leg leaves a residual ≈ its own contribution and ≫ the
  identity error (the decomposition has power).

## STOPPING RULE
PB-1 and PB-4 are kills (no edits on a failed identity or CES check). PB-2/-6 within
bands ⇒ repair the probe units, arm the wall at honest-measured×3, re-run the coherence
probe, sweep. Anything outside bands: attribute first; one probe-fix retry per attributed
cause; no model files move in ANY branch of this prereg.

---

# RESULTS (2026-08-31; `bgp_sector_seam_probe_report.txt`, then the coherence probe re-armed)

- **PB-1 HELD**: identity 7.883e-11 < 1e-9 (whole path, per quarter); the NC (imports leg
  dropped) leaves 2.8e-03 ≫ that. The decomposition has power.
- **PB-2 HELD exactly**: structural piece +0.3462 (desk arithmetic reproduced to the digit);
  D = **−0.0563**, dead-center of the pre-registered band.
- **⚠ PB-3 PARTIAL MISS — the carriers are NOT the growth dispersion.** Component growths
  cluster tightly on g* (C 0.5617, IB 0.5785, X 0.5589, G/IG 0.5617; only M 0.6093 strays,
  and its growth part actually contributes POSITIVELY, +0.032, since g_M < 0.75). The real
  carriers are the LEVEL terms inside the legs — above all the **IAD import-adjustment
  levels** in the imports leg (measured leg −0.0181 against a +0.0324 growth part ⇒ the IAD
  levels carry ≈ −0.05) plus the use-share level terms. These are projection LEVEL constants
  that do not respect the BGP — trend seams, not demand behaviour.
- **PB-4 HELD PERFECTLY**: the exact-local-CES arithmetic closes to 0.0000 (< 0.01), with
  local π_K = **0.4670** (not the 0.35 α-approximation).
- **⛔ PB-5 MISSED — THE TRANSITION STORY IS REFUTED, and the miss is the finding.**
  g(KB_NM) = +0.584/+0.600/+0.591/+0.590 across windows — capital grows AT g* throughout,
  no slow transition. Labour+capital CES alone puts sector potential at **+0.5714 —
  essentially ON g_y*** (wedge +0.015). The −0.1628 sector-potential wedge is carried by
  the **κ_xq·WDR_CAP term: −0.178 %/q** (drift of the world-demand-ratio capacity blend
  ≈ −0.74 %/q at κ_xq = 0.24). The Cobb-Douglas back-out in the prereg (g_KB ≈ 0.091) was
  wrong because π_K is 0.467 and the WDR term exists — recorded, not edited.
- **PB-6 HELD**: honest VA growth 0.4973 (band 0.497 ± 0.005); |g(POT)−g(VA)| = **0.0644**;
  economy pair unchanged 0.0143.
- **PB-7 HELD**: gap drift +0.0607 %/q scaled, AU_EPS_Q exactly flat — the §1.-103 boom
  account confirmed from the sector side.

## EXECUTED DOWNSTREAM (the licensed set, nothing else)
Coherence probe units repaired (sector VA row = drift/w, the scaled row kept printed as
[superseded]); **the sector wall ARMED at 0.20 = 3.1× the honest 0.0644** on
|g(POT)−g(sector VA)| — the probe token is now **"WALLS PASS (economy 0.050, sector
0.200 %/q — BOTH pairs)"**, meeting M3's acceptance. The transition pair (0.1041) stays
REPORTED with its measured WDR attribution. **No model file moved.**

## THE SCOPED NEXT-STAGE OBJECTS (numbers attached, for the workflow)
1. **The WDR capacity seam** (−0.178 %/q of sector potential): `AU_WDR_CAP`'s projected
   drift ≈ −0.74 %/q inside `AU_QN_NM_L` via κ_xq = 0.24. The AU_QM_TREND precedent
   (qm_trend_mode='bgp', BGP2) is the candidate pattern; ⚠ the WDR trend is the recorded
   I(2)/trending series (the Phase-5 pause) — scope before touching.
2. **The IAD level seam** (≈ −0.05 %/q of scaled VA drift): the import-adjustment levels
   held non-zero on the projection inside the :2402 aggregation.
3. Together they account for the whole honest VA wedge (−0.059) and most of the sector-
   potential wedge (−0.163) — with both repaired, the entire triple would sit at the
   economy pair's precision (~0.01–0.02), i.e. objective 3 "to a very small degree of
   precision".

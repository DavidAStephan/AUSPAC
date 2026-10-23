<!-- model-sha1: 98161965063a4ef5451c9ec98aa4ad6a2fceed04 | repo-head: e6a8d807 | written: 2026-10-23 -->
# PREREG SP.SM1 — Tier 0: the slow modes behind the open LR rows (R96 family, owner Phase N2)

Written 2026-10-23 before any run. DIAGNOSTIC: no model change. `tools/sp_sm1_modes.m`.

## The object
27 LR rows are pinned OPEN (lr_pin.txt, record SPM8L1); 24 are LR3 `eps_pibar_au` (res_AU_PIBAR +0.25 at Q1, a TEMPORARY inflation-anchor shock) in
all three regimes — business capital, potential, investment, exports, the real exchange rate, net foreign assets, the government-wealth gap, dwellings.
§1.-590 (09-25) attributed the then-17 rows to the business capital stock's slow return feeding potential; SPM8L1 added the external rows (SP.M8's
slower imports, R315). The question now: do the rows decay at ONE slow root (and which block owns it), or at several; and does any REAL variable
load on a unit root (a permanent level effect from a temporary nominal shock = a non-neutrality, not a slow mode)?

## Method (R0 only — the fast regime; MCE/HY share the backward blocks)
1. Linearise the compiled backward model on its own no-shock path (auspac_baseline + auspac_simul_bw, T = 200) at Q200 (and Q100 as a check):
   g1 = consumption_joint.dynamic_g1([y(t−1); y(t); y(t+1)], x, params, …); J₋₁, J₀ (the lead block must be zero); A = −J₀⁻¹J₋₁; eig(A) = (λ, V).
2. The arm: d(t) = y₁(t) − y₀(t) for every endogenous variable (auxiliaries included). Project d(200) = V c; per mode the contribution c_i v_i on the
   open-row objects; rank modes by that contribution.
3. Report: the slow spectrum (|λ| ≥ 0.95: modulus, half-life, the 8 heaviest-loading variables per mode), the top modes carrying the open rows at Q200,
   and the unit-root (|λ − 1| < 1e-6) share of each open-row object's Q200 deviation.

## Bars (fixed now)
- **C0 (control):** the probe's R0 eps_pibar_au deviations at Q200 reproduce lr_neutrality_report.txt's R0 rows (AU_NFA_GDP +0.7455, RER −0.0396,
  AU_X −0.0195, AU_IB −0.0255) to 1e-3 (same arm, same baseline; units as the report: % or %GDP).
- **C1 (linearisation):** ‖Vc − d(200)‖/‖d(200)‖ < 1e-8 (the projection), and the linear propagation A⁴⁰d(160) reproduces d(200) on the open-row
  objects to within 10 % of each deviation (else the point linearisation is not the dynamics and the read-out is withheld).
- No outcome predicted. Read-out lines (set now): one root carrying ≥ 70 % of every open row ⇒ "one slow mode", named by its heaviest loadings;
  a unit root carrying ≥ 10 % of a REAL object's Q200 deviation ⇒ a non-neutrality, brought to the principal.

## Deviation, recorded before the second measurement (20:30)
Run 1 (`evidence/sp_sm1/sp_sm1_modes.txt`): **C0 PASS** (the four R0 rows reproduced exactly); **C1 FAILS** — the state block A(S,S) (275 states) is
DEFECTIVE (cond of its eigenvector matrix = Inf: integrated level chains and repeated identical AR roots form Jordan blocks), so no mode-by-mode
projection exists; the linear propagation A⁴⁰d(160) holds within 7 % for 14 of 15 objects and misses AU_W_G_GAP by 137 % (a time-varying
discount on the stock). By the bar the eigen read-out is WITHHELD. Spectrum @Q200: 29 roots at |λ| ≥ 1 − 1e-6, one at 1.00627 (AU_PQ's nominal
drift), 34 in 0.95..1. **Replacement measurement (`tools/sp_sm1_decay.m`), same questions:** the arm at T = 600 in R0; each open-row object at
Q100..Q600; its effective root between Q400 and Q600 ((v600/v400)^(1/200), half-life) — one shared root = one slow mode; and whether the object goes
to zero (|v600| < tol/10 = settled, no unit-root content) or levels off (a permanent effect: |v600/v400| > 0.9 ⇒ brought to the principal). Plus the
slow SIMPLE eigenvalues of A(S,S) (|λ| ≥ 0.97) each with its null-space vector's heaviest loadings (no inversion of the eigenbasis).

## Result (2026-10-23; register §1.-977) — evidence/sp_sm1/sp_sm1_decay.txt
C0 PASS again (AU_NFA_GDP +0.7455, RER −0.0396, AU_X −0.0195, AU_IB −0.0255 @Q200). **Every REAL open-row object settles by Q600** (|v600| < tol/10):
AU_NFA_GDP +0.746 / +0.137 / +0.017 / −0.003 at Q200/300/400/600; AU_KB_NM +0.030 / +0.001 / +0.0003 / +0.00001; RER −0.040 / −0.007 / −0.001 / +0.0002;
AU_YER, AU_K, AU_YSTAR_L, AU_HH_COR, AU_G, AU_IG, AU_X, AU_IB, AU_IH, AU_Q_NMK_L, K_over_YSTAR likewise — **no unit-root content in any of them**; at Q400
every R0 object is inside its LR3 tolerance. **The family is several slow roots, not one** (state block @Q200, simple eigenvalues with null-space
loadings): business capital ≈ 0.985 (hl ≈ 46 q: AU_KB_NM, AU_KB), dwelling capital 0.9926 (hl 93 q: AU_KH), the external block 0.970–0.987 (hl 23–55 q:
AU_NFA_GDP, AU_X_RES, AU_Q_M, AU_E_L), the ported AR(0.983)/(0.98) financial-wealth gaps, the debt-demand/growth chain; effective decay roots of the
objects Q400→Q600 0.986–0.993. **One level effect:** AU_W_G_GAP levels off at −0.040 % of GDP (inside its 0.05 tol; |v600/v400| 1.03) beside the price
level's permanent +0.163 % (the price-level-path design, R196): a temporary target shock leaves the price level higher and the government's real
position permanently lower (a unit root in the fiscal stock; the 25-fold unit-root block includes AU_GOV_DEBT_RES). **Reading by the lines set:** not
one slow mode; no real open row is a non-neutrality; LR3 at T = 200 / tol 0.01 measures SPEED on these rows (half-lives 45–93 q), not neutrality.

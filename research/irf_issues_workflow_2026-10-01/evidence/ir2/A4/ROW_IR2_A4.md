<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.A4, Tier 0; nothing built, no run needed) -->
# ROW IR2.A4 (M16) — the policy rule reacts a quarter late

## 1. The finding on the IR1 instrument `[stated]` (`evidence/ir1/rescore.md`)
Policy rate 0.000 at h = 0 on every demand arm in every regime; on `inv_1pctgdp_fxfix` it peaks at +0.33 @10 (R0/HY), +0.21 @5 (MCE),
against the papers' +0.15..+0.17 @2–3.

## 2. Equation `[stated]`
`AU_I_GAP = au_taylor_rho·AU_I_GAP(−1) + au_taylor_pi_r·AU_PI_GAP(−1) + au_taylor_u_r·AU_U_GAP(−1) + res_AU_I_GAP` (`.mod` :2243): BOTH
feedback terms are lagged one quarter, so the rule cannot respond in the impact quarter to any non-rate shock; with ρ = 0.952 the
response then builds slowly and peaks late. `au_taylor_pi_r` = 0.0380 is ESTIMATED (`dd_twin/blocks/policy.m:119`, row E1-pol under
R89: OLS conditional on the fixed u-weight, |t| ≥ 1.96) on the same lagged regressors; ρ and the u-weight are ported.

## 3. Reference convention `[stated from the PDFs]`
- ECB-BASE (WP2315 eq. 48): `i_t = Φ_i i_{t−1} + (1−Φ_i)(π̄+r̄) + (1−Φ_i)Φ_Π π̂_t + Φ_ΔΠ Δπ + Φ_y Δŷ_t + e_t` — CONTEMPORANEOUS.
- FR-BDF (wp736 §2, E-SAT): the inertial euro-area rule relates `i_t` to its lag, `π_ea,t` and `ŷ_ea,t` — CONTEMPORANEOUS.
- The frozen ll reference (`archive/au_pac.mod:2291`): `i_gap = λ_i·i_gap(−1) + (1−λ_i)(α·π_gap(−1) − β·100·u_gap(−1)) + ε_i`, "the
  unemployment gap (MARTIN)" — the SAME lagged timing. **INHERITED.** No register entry rules on the timing (searched).

## 4. Classification `[inferred]`
A design choice inherited from the reference's RBA-model (MARTIN) convention — information available with a quarter's lag — that
differs from the euro-area references. It is not a code defect. Changing it is an ESTIMATE question (class (iv)): the inflation weight
was estimated on lagged regressors, so a contemporaneous rule needs its own estimation (and its MCE/HY determinacy checked), not a
switch. The late, larger investment-shock peak is the lag plus ρ = 0.952 acting on an estimated weight; magnitudes against the papers'
band are warnings, not a target.

## 5. Candidate menu for IR3.A
| candidate | kind | touches | note |
|---|---|---|---|
| (a) disclose: "the rule reads last quarter's inflation and unemployment gaps (the RBA-model convention, inherited); it does not move in the quarter of a non-rate shock and peaks later than euro-area rules (+0.33 @10 on a 1 %-of-GDP investment shock)" | disclosure | none | |
| (b) estimate a contemporaneous-information rule (same OLS, t-dated regressors) and compare | estimate | R89 / row E1-pol's estimate | coefficient policy: estimate speeds/short-run dynamics; land only if the estimate is significant AND tested against the anchor it replaces (memory feedback_test_against_the_anchor) |

**Recommendation:** (a); (b) only if the principal wants the information-timing question estimated.

<!-- model-sha1: a1782a6603acd02ccb4e0b8633fc99b44fdb1e1d | repo-head: 08de1b88 (dirty) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-18 -->

# ECB/FR-BDF alignment implementation — the R0 term structure and the regime fan

**Mandate:** principal, 2026-08-18 — "start work on the issues you found; we need to get a model
that aligns with the two major models in this class: ECB-Base/REBASE and FR-BDF." Issues from
[../ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md](../ecb_shock_comparison_2026-08-18/ECB_SHOCK_COMPARISON_2026-08-18.md).

## 1. P1 diagnosis (the root of the tree)

[p1_longrate_decomp.m](p1_longrate_decomp.m) →
[p1_longrate_decomp_BASELINE_a1i085.txt](p1_longrate_decomp_BASELINE_a1i085.txt) (pre-change run).
Exact decomposition of the R0 `i_10y` under 100bp `eps_i` (identity residual 4e-18):

1. **`pv_i` priced the cash path at the belief's own half-life (4.3q), not the market's.** Its
   direct `b_i_gap` loading (+0.097) was below even the pure-AR console at ρ=0.85 (0.171); the
   belief easing-expectation drags (`b_u_gap` −5.11, `b_yhat_nm` +1.44 on a falling state) killed
   the rest. Peak contribution +0.097 ann @Q2, negative by Q12.
2. **The premium (`chi_i10y_pv = 1.00` [superseded] — now 0, see §2 — × 100·`pv_u_gap`) cancelled what was left** — Q4: +0.054 EH
   vs −0.059 premium ⇒ net −0.004. The Q4–Q8 10y response was *negative*.
3. **The published "+5.8bp peak @Q21" was `cp_gap`** — the sovereign fiscal premium (+0.067 @Q20),
   not rate expectations.
4. **The model-consistent EH console on the live rate path** (closed form,
   `(1−κ)e'(I−κT)⁻¹X`) gave **+0.30 ann impact, +0.24 @Q4, +0.18 @Q8** — inside the AU
   event band (+20..40bp) and on top of ECB-BASE's backward +0.245. The belief was the outlier.

The 2026-08-10 re-read had already recorded the mechanism ("the belief long rate under-reacts to
policy by construction… `a1_i = 0.85` imposed by the closed Fix-C ruling — noted, not reopened") [superseded]
— 0.85 being the pre-change value this pass moves to 0.93 —
without the quantitative anchor. P1 supplied the anchor; the principal's alignment mandate
authorised acting on it.

## 2. Changes adopted

All in one pass, mutually dependent, evidence in this folder:

| change | from → to | class |
|---|---|---|
| `a1_i` (belief rate persistence, host + 6 companions) | 0.85 → **0.93** | re-adjudication of the Fix-C compromise on new evidence |
| `alpha_i_belief` / aux `alpha_i` | 0.0441 → **0.0206** | LR-preserving rescale ×(1−0.93)/(1−0.85); belief-rule LR inflation leg stays 0.294 ≈ live 0.3001 |
| `beta_u_belief` (host / aux) | 0.099 / 9.90 → **0.0462 / 4.62** | same rescale; LR u-leg stays 0.66 ≈ live 0.644 |
| 5 `pv_*` literals + 80 `h_pac_*` params | regenerated (`regen_hpac`, `patch_hpac`, `build_pv_var`, `patch_pv`) | Tier-2 machinery |
| `kappa_w` | 417.2426 → **280.2334** | Leg-D derived literal re-pin: lambda_companion 0.08231571 → 0.12246936 (+48.9%); invariant `kappa_w·lambda = 34.32` held |
| `chi_i10y_pv` | 1.00 → **0** | unidentified (1.-21 instrument never built) + band-rejected at 1.00 + family-contradicted sign; ratcheted into `zero_loaded_pin.txt`; i_10y equation's WP2315 miscitation fixed |
| `EIG_PIN.R1` | 2.221480327 → **2.221546778** | adjudicated re-pin, +2.99e-05 rel, regen-precedent class (1.-49/1.-50/1.-51) |

Chosen value 0.93 triangulates: FR-BDF's E-SAT historical persistence (**verified in wp736 §3.1**:
"a 0.25pp interest rate hike… with a historical persistence of 0.93"), the band-implied market ρ
((1−κ₁₀)/(1−κ₁₀ρ)=0.30 ⇒ ρ≈0.93), and the untested middle of Fix-C's bracketing (0.85 kept /
0.96 blow-up). The ESAT-BVAR conditional re-fit of the rescaled rule legs at `a1_i = 0.93` is
**owed** (disclosed transcription until then).

**Considered and not adopted:** flipping the premium to ECB's countercyclical-positive sign
(no AU evidence either way; destabilising feedback; band already met at 0); raising `a1_i` to the
live 0.9576 (Fix-C's tested blow-up at 0.96; 0.93 is the family value); `kappa_w_mce` transport
(§4 below).

## 3. Measured results (second p1 run + gate reports)

**R0 10y per 100bp (annualised):** +0.21 @Q2, +0.17 @Q4, +0.12 @Q8, monotone decay — at the AU
event-band edge, ECB-BASE-backward-shaped (their +0.245 hump @Q4). Was +0.058 @Q21 with a
negative Q4–Q8. (Q1 is structurally 0 in R0 — the belief reads `(−1)` states; R2/R1 supply the
impact response: +0.26/+0.30.)

**The regime fan — the headline comparison finding, resolved:**

| yhat trough, 100bp | R0 VAR | R2 fin-MCE | R1 full MCE | fan |
|---|---|---|---|---|
| before | −0.336 | −0.342 (**+4% deeper**) | −0.325 | 4% |
| **after** | **−0.487** | **−0.379 (−22%)** | **−0.322 (−34%)** | **34%** |
| ECB-(RE)BASE | −0.66 | −0.50 (−24%) | −0.44 (−33%) | 33% |

Both divergences (sign-reversed VAR→HYBRID step; 8×-compressed fan) had the single root cause.
R0 GDP depth moved −0.336 → −0.487, closing most of the gap to ECB backward (−0.53/−0.66);
R0 FX appreciation −0.60 → −1.33 (between ECB's backward −0.85 and UIP-MCE −2.4).

**Nominal side (the second ordering flip in the comparison): resolved.** `pi_w` R1/R0 = 1.06×
(was 2.04×), R1 peak @Q4 vs R0 @Q5 — ECB-(RE)BASE's "somewhat front-loaded… does not come with
an amplification" verbatim. `pi_au` R1 −0.0505 %/q **below** R0 −0.0742 — the ECB/FRB-US "MCE
lowers the inflation response" family result, previously inverted (+68%).

**Gates:** `check_bk_var` PASS (all legs incl. both FX guards); `check_bk` R2 PASS; R1 PASS after
the adjudicated eig re-pin. No resonance at 0.93 — Fix-C's wall was at ~0.96 with the
weight-1.0 FX PV; the (1−β)-normalised weight (Fix-C itself) plus the 2026-08-10 belief-persistence
fixes moved it.

## 4. P3 — MCE wage transport: CLOSED, no change

[p3_wage_mce_scale.m](p3_wage_mce_scale.m) → [p3_wage_mce_scale.txt](p3_wage_mce_scale.txt).
The 2.04× MCE wage amplification in the comparison was a **vintage artefact of the old belief
scale**: the a1_i fix enlarged the belief `pv_u_gap` object (+49%) and the Leg-D re-pin cut
`kappa_w` (−33%), closing the belief-vs-MCE gap from both sides. At the current vintage the wage
response is regime-near-identical and MCE inflation is *below* backward — the family criterion
itself. A `PVMODE_ugap`-guarded `kappa_w_mce` transport was therefore **rejected** (it would
triple the R1 response and re-break the alignment). Caveat recorded: the probe's unconditional
slopes (lambda_mce 0.0304; in-R1 belief slope 0.0005) are **not** the calibration object — the
guarded invariant remains companion-space `kappa_w × lambda_companion = 34.32`; §1.-48's own
IRF-space criterion is what was re-measured and now passes.

## 5. Still open from the comparison's list

- **P5** FX two-phase reversal — re-measured from the new pins (see pin file / battery section).
- **P6** C/GDP and N/GDP ratios vs ECB — re-measure at this vintage; disclosure decision unchanged.
- **P7** world-demand gap absorption; **P8** cost-push signs — untouched this pass.
- **P9** pins housekeeping (levels + `eps_wdr` + per-regime conditionals in `repin_irf`) — owed.
- ESAT-BVAR conditional re-fit at `a1_i = 0.93` — owed (register).
- Tier-3 sync gate — requires a clean tree; **owed at commit**.

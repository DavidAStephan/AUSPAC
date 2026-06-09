# VAR-expectations fix — IMPLEMENTATION RESULTS (2026-06-08)

Implementing `VAR_EXPECTATIONS_FIX_PLAN_2026-06-08.md` on branch `var-exp-fix-impl`.
All numbers are Dynare 7.0 / MATLAB R2026a, REGIME=0, 1-std shocks, 200–400q.

## What shipped (committed, verified)
1. **`da4f692`** — the two planning deliverables (MCE investigation + the staged fix plan).
2. **`f6a0bef` — G1 gate extension** (`dynare/check_bk_var.m`). Feature-flagged `NONMON` (default 0).
   - `NONMON=0`: **bit-identical** monetary gate (yhat_au −1.4043%, PASS).
   - `NONMON=1`: positive-control **FAIL on main** — flags the non-monetary blow-up by MAGNITUDE.
   - **Plan correction:** the blow-up is a huge TRANSIENT that DOES revert (gaps stationary at
     max|eig(T)|=1.0), so magnitude — not reversion — is the binding signal.
3. **`68d3201` — `yhat_nm` gap-leak scaffold** (`lambda_qn`, `au_pac.mod:1846`). Default `lambda_qn=0`
   → **bit-identical legacy** (verified). `>0` damps the output gap toward mean-reversion (ECB-MC
   output-gap target=0).

## The decisive empirical finding (refines the plan)
The non-monetary blow-up has **TWO independent near-unit-root accumulators**, not one:

| Channel | Object | Drives | Lever | Status |
|---|---|---|---|---|
| 1. Output gap | `yhat_nm` free I(1) (`:1846`, coeff 1.0) | eps_g, eps_q | `lambda_qn` (new) | scaffold shipped (=0) |
| 2. Commodity/FX | `pcom_gap` AR(0.92) accumulator (`:1950`) → `s_gap` | eps_pcom, eps_q_us | `rho_pcomgap` (CALIBRATED, :1281) | identified, not changed |

The plan targeted only channel 1; channel 2 (`pcom_gap`) drives the **largest** blow-up (eps_pcom→s_gap
−85.7%) and is untouched by `lambda_qn`. `rho_pcomgap` is **calibrated** (not verbatim-OLS, contra the
plan's verifier) → policy-legal to retune.

## Why blunt calibration (Architecture A) does NOT work
| Config | monetary yhat_au | eps_g→yhat | eps_pcom→s_gap | eps_q_us→s_gap | eps_q→yhat | band? |
|---|---|---|---|---|---|---|
| **Production (λ_qn=0, ρ=0.92)** | **−1.40%** | +21.9% | −85.7% | −17.6% | +34.1% | — (baseline) |
| λ_qn=0.10 | −0.93% (−33%) | +12.6% | −85.7% | −17.6% | +30.4% | FAIL |
| λ_qn=0.08, ρ_pcom=0.70 | −0.99% (−29%) | +13.7% | −48.4% | −11.5% | +30.4% | FAIL |

Bands: yhat_au<6%, s_gap<10% (1-std, provisional). Findings:
- Damping `yhat_nm` **costs the monetary IRF** (same accumulator drives both) and only partly tames eps_g.
- **eps_q→yhat_au +30% is invariant to both levers** — it is the *impact* (Q1) response, dominated by
  `std(eps_q)`: a **shock-normalization artifact**, not amplification. (Confirms the plan's S2.0
  "pin the shock normalisation" point — the genuine dynamics blow-ups are the eps_g and commodity HUMPS.)
- Bringing the commodity −85% under 10% needs `rho_pcomgap`≈0.3 — which **guts the commodity transmission**
  (a feature you tuned in the industry-split work).

**Verdict:** Architecture A (calibration damping of the accumulators) is the plan's predicted modal outcome
("muted-not-cured") AND is incomplete + costly. It degrades two tuned production features (monetary IRF,
commodity IRF) and still fails the band. This is a genuine go/no-go decision point (plan S2.0 / §8).

## Recommended path (per the plan's fallback ladder)
- **NOT** ship a calibration that degrades production. Keep `lambda_qn=0` (done).
- The real cure is **Architecture B** (surgical: redefine `yhat_nm` as a cointegrating gap that
  error-corrects to the EXISTING `ln_QN_nm` potential `:2019-20`, targeting the gap's PERSISTENCE not
  the impact, so monetary transmission is preserved) — plus the analogous treatment of the `pcom_gap`/
  `s_gap` channel. This is the plan's Stage-2 primary (S2.1 pilot → S2.2 reconnection ladder → S2.3
  atomic swap), a multi-session effort with HIGH BK risk (the `:1846` mode-5/6 autopsy) — modal outcome
  still "muted-not-cured".
- Or **accept the documented limitation** (fallback 3): main stays the monetary-validated VAR-dl
  production model; the non-monetary blow-up is a disclosed limitation (paper §7.5); the G1 gate +
  `lambda_qn` scaffold are the de-risking groundwork. Shock-normalization (S2.0) would also right-size
  the eps_q "blow-up" honestly.

## Architecture B — IMPLEMENTED & PROVEN BK-FEASIBLE (user-chosen path)
Redefine `yhat_nm` as the cointegrating gap `ln_q_nm_real − ln_QN_nm`, where a NEW realized-level state
error-corrects to the EXISTING potential `ln_QN_nm` (:2020). The 4 edits (reproducible):
1. `var` block (:137): add `ln_q_nm_real`.
2. Replace the `yhat_nm` law (:1849) with:
   `ln_q_nm_real = ln_q_nm_real(-1) + yhat_dom - w_ib*w_ib_m*dln_ib_m + eps_q - lambda_qn*yhat_nm(-1);`
   `yhat_nm = ln_q_nm_real - ln_QN_nm;`
3. `steady_state_model` (:3039): add `ln_q_nm_real = 0;`.
4. `lambda_qn` = EC speed (>0).

**Result — the structural reform WORKS (BK-feasible; no mode 5/6):** `backward=1, max|eig(T)|=1.0` at every
λ tested. Trade-off frontier (NONMON=1; bands yhat<6%, s_gap<10%, 1-std):

| Config | monetary | eps_g→yhat | eps_pcom→s_gap | eps_q_us→s_gap | eps_q→yhat (Q1) |
|---|---|---|---|---|---|
| Legacy (free I(1)) | −1.40% | +21.9% | −85.7% | −17.6% | +34.1% |
| Arch B λ_qn=0.10 | −0.68% | +9.6% | −85.6% (ch.2 untouched) | −17.6% | +22.1% |
| Arch B λ_qn=0.15 + rho_pcomgap=0.55 | −0.62% | +8.4% | −37.8% | **−9.9% (in band)** | +22.1% |

**Three findings that pin the decision:**
1. **Arch B tames the output-gap channel better than Arch A** (eps_g 21.9→9.6 vs 12.6) AND is BK-feasible.
2. **The monetary multiplier SHRINKS as the gap is tamed** (−1.40→−0.62%). This is FUNDAMENTAL, not a bug:
   mean-reverting gaps inherently give smaller, more transient monetary output peaks (the −1.40% is partly
   an artifact of the over-amplifying free accumulator). Arch B does NOT preserve monetary better than A —
   it damps it slightly more (hysteresis closes the gap faster). The plan's "preserves monetary" claim is
   empirically refuted.
3. **eps_q→yhat +22% is a Q1 IMPACT artifact** (std(eps_q) is huge): invariant to λ_qn → it is a
   shock-NORMALIZATION issue (S2.0), NOT amplification. Do not chase it with λ_qn.
4. **Channel 2 (commodity) needs rho_pcomgap pushed hard** (0.92→~0.35 to get eps_pcom s_gap <10%), which
   substantially weakens the commodity/RER transmission you tuned in the industry-split work.

**So the fix is ACHIEVABLE but it RE-CALIBRATES the model's economic properties:** a smaller monetary
multiplier (~−0.6%) and weaker commodity transmission. That is a modelling/identification decision needing
EXTERNAL targets (RBA output-gap half-life for λ_qn; commodity pass-through estimates for rho_pcomgap) and
your ratification — plus the `h_pac` regen (the 5 PAC beliefs read yhat_nm(-1), now redefined) and the
`b_yhat_nm`/`eps_q` belief-block decision. These are the genuine multi-session Stage-2 tasks.

NOT committed to the branch (Arch B at any λ changes the gap definition → not bit-identical, un-ratified,
stale h_pac). The branch HEAD stays the bit-identical Arch-A scaffold (λ=0). Arch B is preserved as the
4-edit patch above + this frontier.

## S2.0 (economic shock-normalization) + h_pac regen — DONE (2026-06-08 cont.)
**S2.0 shipped** (`fbc414f`): the NONMON gate now scales shocks to policy-relevant sizes (impulse=R*target;
eps_g=1pp govt, eps_pcom=10% commodity, eps_q/eps_q_us/eps_wdr=1pp), bands yhat_au<2% / s_gap<6%. This
exposed the TRUE scale and produced three decisive findings:

| | 1pp govt → yhat_au | 10% commodity → s_gap | monetary yhat_au |
|---|---|---|---|
| Legacy | +72.9% | −285% | −1.40% |
| Arch B v1 (λ_qn=0.10, ρ_pcom=0.60) | **+31.9%** | **−137%** | −0.68% |
| Arch B λ_qn=0.30 | +20.6% | −137% | −0.48% |

1. **λ_qn is the WRONG lever for the govt blow-up.** 0.10→0.30 moved eps_g only +31.9→+20.6% while
   crushing monetary −0.68→−0.48%. The output-gap EC speed barely dents the feedback peak.
2. **The investment/housing accelerators b3_ib/b3_ih are INERT** (non-mining clones; don't feed the
   aggregate `dln_ib` in `yhat_dom`): zeroing both → byte-identical IRF. The govt blow-up is a
   **distributed feedback resonance at the unit-root edge** — the project's documented trending-`dl`
   resonance — not any single coefficient.
3. **h_pac regen = NO-OP.** The belief VAR already models `yhat_nm` as a stationary AR(λ_q=0.6959) gap
   (aux_consumption :121); regen from the unchanged belief companion reproduces the same vectors.
   Architecture B made the STRUCTURAL `yhat_nm` stationary too, **resolving the legacy free-I(1)-vs-
   stationary-belief mismatch** — the h_pac were always built for a stationary `yhat_nm`. (The plan's
   feared "ill-posed regen" doesn't bite: belief ≠ structural is the ECB-MC design; the belief is a
   separate, valid forecasting model.)

## Final verdict
The **2-lever (λ_qn, rho_pcomgap) calibration CANNOT make the non-monetary IRFs economically sane** — the
blow-up is the intrinsic trending-`dl` unit-root resonance, excited by demand/commodity shocks, which a
gap-EC speed + a commodity-persistence knob cannot tame without destroying the monetary multiplier. This
matches the project's standing conclusion (BELIEF_REGEN / dl-migration): a full cure needs a **path-B
re-architecture** (all-I(1) companion / restructured demand-accumulation), out of incremental scope.

**What Architecture B DID deliver (committed, `f5a2a68` + `fbc414f`, recommended grounded values
λ_qn=0.10 / rho_pcomgap=0.60):** a BK-safe, production-gate-PASS model where (a) the output gap MEAN-REVERTS
(ECB-MC output-gap target=0) instead of free-integrating; (b) the non-monetary blow-up is ~halved; (c) the
structural `yhat_nm` is now CONSISTENT with the belief VAR (h_pac valid, no regen needed); at the cost of
(d) a smaller monetary multiplier (−1.40→−0.68%, arguably more realistic — the −1.40% was partly
free-accumulator over-amplification). A genuine partial improvement + a faithfulness gain, not a full cure.

## State
Branch `var-exp-fix-impl` (7 commits), `main` untouched. Architecture B committed at λ_qn=0.10 /
rho_pcomgap=0.60; S2.0 economic gate shipped; h_pac confirmed valid (no regen needed). **The remaining gap
(full non-monetary sanity) requires the path-B re-architecture of the demand-accumulation resonance — a
separate research project, not a calibration.** Decision for the user: merge Architecture B to main as the
improved-but-partial production model, or keep it on-branch pending the path-B work.

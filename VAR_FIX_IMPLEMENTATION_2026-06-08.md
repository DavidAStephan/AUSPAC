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

## State
Branch `var-exp-fix-impl`, 3 commits, production preserved (lambda_qn=0, gate PASS bit-identical).
`main` untouched. Next decision is the user's: Architecture B (multi-session) vs accept-and-document.

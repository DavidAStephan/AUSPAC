# Scope — PAC for mining & non-market employment + investment

**Date:** 2026-06-25 · **File:** `dynare/au_pac.mod`
**Ask:** add PAC (polynomial-adjustment-cost) dynamics to the mining and non-market **employment** and
**investment** blocks, mirroring the non-mining-market PAC blocks (`pac_n_nm`, `pac_ib_nm`, `pac_pQ_nm`).

---

## 1. What's there now (all four are non-PAC)

| Block | Current spec | PAC? |
|---|---|---|
| **Mining employment** `ln_N_m` ([:2113](../dynare/au_pac.mod#L2113)) | output-elasticity leaf `n_q_m·(Δoutput − trend)` + capex accelerator `a3_nem·(Δib_m−Δk_m)` | no |
| **Mining investment** `ln_ib_m_level` ([:2023](../dynare/au_pac.mod#L2023)) | **ECM** `b0_ibm·(ib_m_hat(-1)−level(-1)) + b1_ibm·Δ(-1) + b3_ibm·Δpcom` to cash-flow target `ib_m_hat` | ECM, **no forward term** |
| **Non-market employment** `ln_N_nmk` ([:2189](../dynare/au_pac.mod#L2189)) | Leontief leaf `n_q_nmk·(Δoutput − trend) + (1−n_q_nmk)·nmk_trend` | no |
| **Non-market (public) investment** `ln_IG` ([:2769](../dynare/au_pac.mod#L2769)) | fiscal rule `dln_ig = g_g + ρ_ig·Δ(-1) + b_ig·(g_target − ln_IG)` (EC to potential) | no |

Note: "non-market investment" is **public/govt GFCF** (`ln_IG`→`ln_K_g`), a fiscal instrument — there is no
separate non-market *business* investment.

## 2. What a PAC block requires (the template)

The non-mining-market blocks ([:1858–1881](../dynare/au_pac.mod#L1858)) show the pattern. Each PAC block =
1. a **target** `X_hat` the level error-corrects to (mining inv already has `ib_m_hat`; the others need new targets);
2. an ECM host: `diff(level) = b0·(X_hat(-1) − level(-1)) + Σ b_k·diff(-k) + pac_expectation + …`;
3. a **PAC expectation term** with two branches:
   - **REGIME=1 (MCE):** forward `(1−b0)·β·pac_exp(+1) + b0·(X_hat − X_hat(-1))`;
   - **REGIME=0/2 (VAR/HYBRID):** either the **frozen belief-VAR h-vector literal**, or the **analytical
     growth-neutral form** `kappa_pac·(driver − X_hat)`.

This gives **two build routes**, and the choice per block is the whole cost story:

- **Route A — analytical growth-neutral PAC (lightweight, NO belief regen).** Works when the target
  error-corrects to a **persistent exogenous driver** (as `pac_ib_nm`/`pac_ih` do: `kappa_pac·(ln_Leff_cyc −
  σ·rKB − ib_hat)`, [:1867](../dynare/au_pac.mod#L1867)). Backward, REGIME-0/2 compatible, exact. Cost: ~1 param +
  one term + SS + gates.
- **Route B — frozen belief-VAR h-vector (heavyweight).** Needed when the **cyclical** forward expectation
  matters (forecasting a mean-reverting gap). Cost: a **new belief-VAR state** (the target's own `var_X`) added to
  a companion (`aux_*.mod`), then `dynare aux_X.mod` → `regen_hpac.m` → `patch_hpac.py` → `check_belief_sync`, plus
  the dual-branch host and 3-regime gates. ~1–2 days/block.

**Key enabler:** the belief-VAR companions (`esat_employment`, [aux_employment_nm.mod:103](../dynare/aux/aux_employment_nm.mod#L103))
**already carry `q_m_gap` and `yhat_nmk_gap`** (the mining and non-market output cycles). So a Route-B PAC can
forecast those drivers with **no new driver state** — the only new belief state per block is the target itself.

## 3. Per-block assessment

### (a) Mining investment — the one defensible candidate
- **Economics:** mining capex is lumpy and time-to-build (the `w_ttb15`/`w_ttb16` lags already in `dln_k_m`),
  so a *forward-looking* adjustment cost is genuinely appropriate — closest to the FR-BDF investment PAC.
- **Design:** target `ib_m_hat` is part-cyclical (commodity `cf_ibm_gap`∝`pcom_gap`) + part-persistent
  (`ln_Leff_cyc`). Best fit = **Route B** (h-vector forecasts `pcom_gap`/`q_m_gap`, both already in the companion)
  or a **hybrid** (analytical on the persistent leg + belief on the commodity leg). New belief state `var_ib_m`.
- **Cost:** moderate (one new aux companion/state + regen + gates). **Value:** moderate — but note the current
  ECM already has momentum (`b1_ibm`) + the commodity lead (`b3_ibm·Δpcom`), so the marginal gain is the *forward*
  expectation of the commodity cycle, not adjustment costs per se.

### (b) Non-market (public) investment — Route A only, low value
- `ln_IG` error-corrects to potential `ln_QN_g_target` (persistent) → **Route A** fits cheaply (no regen).
- **But:** public investment is a **fiscal instrument**; FR-BDF/ECB-BASE/peer AU models all treat it as a rule, not
  an optimizing-PAC behavioural equation. A PAC here adds form without economic content. **Not recommended.**

### (c) Mining employment — Route B, low value
- Thin output-derived leaf, small employment share, near-zero own IRF. A PAC would add labour-hoarding off the
  commodity cycle (`q_m_gap` in companion) → new target `n_m_hat` + belief state + regen.
- **Cost > payoff.** Mining labour is conventionally derived/utilisation-driven, not optimizing labour demand.

### (d) Non-market employment — Route B, low–moderate value
- Public employment *is* sticky (labour hoarding is real for govt), so a PAC is economically plausible. Forecasts
  the demand cycle `yhat_nmk_gap` (already in companion) → new target `n_nmk_hat` + belief state + regen.
- **But:** peer AU models model non-market as **demand-determined / cost-plus**, *not* PAC-optimizing — exactly
  AUSPAC's current treatment (the 2026-06-24 demand-determined rebuild). Adding PAC here **exceeds the references**.

## 4. Reference-model context (important)

FR-BDF PACs the **market branches**; it has no mining sector (France) and treats non-market separately. peer AU models treat **non-market as a single demand-determined HUC** (cost-plus, no PAC) and **mining as a thin supply
block**. So AUSPAC's current design — full PAC on the market sector, thin/derived mining, demand-determined
non-market — is **already the reference-consistent choice**. Putting PAC on mining/non-market employment and on
public investment would make AUSPAC *more* structured than any peer, with little behavioural payoff.

## 5. Recommendation

| Block | Route | Verdict |
|---|---|---|
| **Mining investment** | B (or hybrid) | **The only one worth doing** — lumpy/time-to-build capex; forward commodity expectation is the real gain. Moderate cost. |
| Non-market employment | B | Optional; plausible (govt labour hoarding) but **exceeds the references**; do only for symmetry. |
| Mining employment | B | **Skip** — thin/near-zero-IRF, cost > payoff. |
| Public investment | A | **Skip** — it's a fiscal rule, not behavioural. |

**If symmetry/completeness is the goal regardless of the references**, the cheap path is **Route A on the two
investment blocks** (mining + public): both targets error-correct to persistent drivers, so the analytical
growth-neutral PAC needs **no belief regen** — you get the PAC *form* (forward-discounted target growth) at ~½-day
cost each and bit-identical SS. The employment PACs unavoidably need Route B (cyclical targets → belief h-vectors →
regen + `check_belief_sync` + 3-regime gates), ~1–2 days each.

**Suggested first step:** mining investment via Route B — it's the single change with a genuine economic rationale
(time-to-build) and a reference analogue (FR-BDF investment PAC), and it reuses the existing `q_m_gap`/`pcom_gap`
companion states.

*Scope only — not implemented.*

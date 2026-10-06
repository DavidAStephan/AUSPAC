# AUSPAC vs ECB-MC: Levels-Model vs Gaps-Model Audit

**Date:** 2026-06-15 | **Model:** `dynare/au_pac.mod` (~271 endogenous vars, ~306 eqs after aux) | **Branch:** `feat-agriculture-sector` | **Synthesis of 10 domain-block agents + code/doc verification**

---

## 1. Headline Verdict

**AUSPAC is now ~62% a LEVELS model and ~38% a GAPS model for the purpose of matching ECB-MC (wp3119).**

The crucial nuance: **AUSPAC has adopted the ECB-MC levels/cointegration *skeleton* almost wholesale, while keeping every variable *de-drifted* (SS=0).** It is economically a trending-levels PAC model wearing gap-model clothing.

- It HAS: I(1) cointegrating levels; level-error-correction PACs to potential-linked targets; a bottom-up GDP *primitive* (`ln_Q = Σ sector VA`) with the gap as an **accounting identity** (`yhat_au = ln_Q - ln_QN`, line 2200); backward-VAR expectations (REGIME=0, the ECB-MC Appendix E canonical stance); exogenous potential with no hysteresis (PATH-B, `lambda_hyst=0`).
- It LACKS: the **deterministic trend in steady state**. `kind='dl'` but the model subtracts the BGP drift everywhere, so all SS=0 (the code itself calls it a "PURE-GAP model, all SS=0"). ECB-MC carries the trend (log-levels SS≠0, growth SS=g_y).

So along the axis that actually answers the question — **structure + gap-derivation causality** — AUSPAC is ~65-70% aligned. Along **pure variable representation** (does the trend live in the SS?) it is ~30% and still notionally a deviation/gaps model. The dynamics are bit-identical to a trending-levels form; the divergence is mostly notational, plus three genuine structural holes.

---

## 2. Reconciling "levels vs gaps" along the RIGHT axes

The naive variable-name count is misleading. The question must be split into three independent dimensions:

| Axis | What it asks | AUSPAC status | Alignment |
|---|---|---|---|
| **Gap-derivation (D1)** | Is GDP the primitive and the gap a residual? | YES — F2-flip made `ln_Q` bottom-up and `yhat_au` an identity | **~70%** |
| **PAC error-correction (D4)** | Do components EC in *levels* to potential-linked targets? | YES for C/IB/IH/N/M; government missing | **~80%** |
| **Expectations (D5)** | Backward-VAR (App E) vs forward MCE? | REGIME=0 backward-VAR = canonical | **~100%** |
| **Trend / hysteresis (D3)** | Exogenous potential, no gap→trend feedback? | YES (PATH-B, lambda_hyst=0) | **~95%** |
| **Representation (D2)** | Does the trend live in the SS (levels) or is it de-drifted (gaps)? | DE-DRIFTED, all SS=0 | **~30%** |

The model scores high on every structural axis (D1/D3/D4/D5 average ~86%) and low on the one *representation* axis (D2 ~30%). That asymmetry is the entire story.

---

## 3. Quantitative breakdown (two reconciled counts)

**Variable-count (SHARED ground-truth taxonomy):**
- ~89 level + trend objects (42 bare `ln_*` I(1) + 32 `*_level` de-drifted + 15 `*_star`/`dln_*_bar` trend accumulators)
- ~52 gap + belief objects (41 `*_gap` + 11 `*_hat`)
- ~77 flows (51 `dln_*` + 26 `pi_*`) — architecture-neutral, common to both
- ~53 rates/ratios — architecture-neutral

Restricting to the defining axis (level/trend skeleton vs explicit stationary gaps; flows and rates are neutral): **89 / (89 + 52) = 63% level/trend, 37% gap.**

**Economic-block scores (10 domain agents):** [68, 72, 48, 62, 35, 42, 35, 68, 70, 62], unweighted mean **56.2** — but these scores deliberately dock ~30pp each for de-drifting. The embedded sub-dimension verdicts (D1 ~70, D3 ~95, D4 ~80, D5 ~100, D2 ~30) average to **~67%** on the structural axes.

**Reconciliation → `pct_levels = 62`** (conservative: does not fully credit the still-de-drifted representation). The 38% gaps residual decomposes as: **~20pp** pure de-drifting (notational), **~10pp** genuinely-stationary targets + belief blindness (audit M8), **~8pp** structural holes (government level-EC, rho_ynm/sd_gap, NFA closure).

---

## 4. Per-Block Scorecard

| Block | Score | Representation | Trend |
|---|---:|---|---|
| Business + Housing Investment + Capital | 72 | hybrid (level-EC to CES user-cost) | de-drifted-ll |
| GDP Aggregation & Gap Identities | 70 | hybrid (bottom-up levels primitive) | de-drifted-ll |
| Supply / Production / Potential | 68 | levels skeleton (I(1) potentials) | de-drifted-ll |
| Consumption PAC | 68 | hybrid (level-EC to permanent income) | de-drifted-ll |
| Expectations / PAC / Beliefs | 62 | hybrid (level-EC, stationary targets) | de-drifted-ll |
| Labour & Wages | 62 | hybrid (employment level-EC) | de-drifted-ll |
| Trade & External Sector | 48 | hybrid (gap-based tb_gap/NFA) | de-drifted-ll |
| Monetary & Financial | 42 | gaps (difference-driven deflators) | de-drifted-ll |
| Prices, Deflators & CPI | 35 | gaps (pure-gap, stationary flows) | stationary-only |
| Fiscal & Government | 35 | gaps (AR + weak ratio-EC, no debt rule) | de-drifted-ll |
| **Mean** | **56.2** | | |

**Outlier reading:** the blocks that carry the cointegration skeleton (Investment 72, GDP 70, Supply 68, Consumption 68) cluster high; the **two genuine laggards are Prices (35) and Fiscal (35)** — Prices because deflators are difference-driven stationary flows (no trending nominal levels), Fiscal because government has no behavioural level-EC or debt rule (finding #C). Trade (48) and Monetary (42) are mid: correct skeleton, but gap-based NFA and difference-driven deflators respectively. Weighting by structural load lifts the headline to ~62-65%.

---

## 5. What is ECB-MC-aligned (concrete)

1. **Gap-derivation causality (D1):** GDP is the bottom-up primitive `ln_Q = w_qn_m·ln_Q_m + w_qn_nm·ln_QN_nm + yhat_nm_resid + w_qn_nmk·ln_Q_nmk + w_qn_dw·ln_Q_dw + iv_gap + w_qn_ag·ln_Q_ag` (line 2666); the gap `yhat_au = ln_Q − ln_QN` (line 2200) is an **identity**, not a damped AR. Matches ECB-MC direction exactly.
2. **Level-EC PAC skeleton (D4):** C, IB (CES user-cost FOC `yhat_nm − σ_nm·rKB_hat`), IH (unit-elastic on `ln_QN`), N (`ln_QN_nm`), M all error-correct **in levels** to potential-linked targets. Deflators carry two-step price ECMs.
3. **~89 cointegrating I(1) level/trend objects** — a genuine levels skeleton, not a flat gap collection.
4. **Backward-VAR expectations (D5):** REGIME=0 frozen `h_pac_*` on lagged states — the ECB-MC App E canonical PAC. Forward MCE (REGIME=1/2) is diagnostic only.
5. **Exogenous potential, no hysteresis (D3):** PATH-B (`lambda_hyst=0`); gap is a fixed-attractor residual; monetary long-run neutrality preserved.
6. **Unit long-run elasticities imposed** where ECB-MC imposes them (consumption-to-potential =1, trade `beta_x=beta_m=1`, housing/employment unit loadings) — theory imposed, speeds estimated.

---

## 6. What is still a GAPS model (concrete)

1. **De-drifted representation (D2, ~20pp, the biggest miss):** every variable subtracts its BGP drift → SS=0 (`kind='dl'`, "PURE-GAP model, all SS=0"). ECB-MC carries the trend in SS. Notational — dynamics bit-identical — but means AUSPAC is not *literally* a levels model.
2. **Stationary (not trending) targets + belief blindness (audit M8):** `c_hat`/`ib_hat`/`ih_hat` revert to 0 because `ln_QN` is de-drifted; the belief VAR companions zero the potential loading to stay stationary, so frozen `h_pac` projections are **blind to the permanent-income channel** the live equations load. Full level-belief regen is Blanchard-Kahn-infeasible under REGIME=0.
3. **Government missing a level-EC target (finding #C):** `dln_g` is AR + weak unestimated ratio-EC (`b0_g=0.05`) + gap feedback, with no `g_hat`, no debt rule, no financing/SFC closure. The one demand component that does NOT error-correct in levels. (Fiscal block scores 35.)
4. **yhat_nm damping wedge / sd_gap:** market-sector belief `yhat_nm` still carries `rho_ynm=0.30` damping (line 2246), so expenditure-side `yhat_E` differs from production `yhat_au` by a non-zero stationary statistical discrepancy `sd_gap`. Removing it is gated (monetary IRF moves from −0.34% toward −1.4%).
5. **Prices & Monetary remain difference-driven (35, 42):** 18 deflator levels accumulate as differences around `pibar_au`; inflation flows stationary around the anchor; Taylor rule in gaps (`alpha_i=0.30<1`, anchored by exogenous `pibar_au`). No trending nominal-GDP deflator identity.
6. **Severed external/NFA closure (`kappa_nfa=0`):** the NFA→property-income→consumption SFC loop is report-only (bounded-I(1) `nfa_gdp` would break gap-reversion). Housing-wealth leg is live (`alpha_c_w=0.03`); the full external closure is data-gated and OFF. `tb_gap` is BK-safe but has permanent-shock artifacts, so NFA paths aren't current-account-interpretable.

---

## 7. Path to a more LEVELS model (feasibility-aware)

**Feasibility header (verified against the levels-conversion history):** Phases 0-3 are DONE as **bit-identical de-drift infrastructure** (g_* drift params, per-component de-drift hooks, `report_levels.m`); the model is bit-identical throughout (`yhat_au −0.0370%@Q13`). **Phase 4 (deflators) is the first IRF-moving phase and is user-gated.** A genuine trending-dl conversion has **repeatedly broken Blanchard-Kahn** (trade `nfa_gdp` → I(2), `n_exp` 5→6; consumption `edim` 5→7; VA-price `pcm_aud` cointegration → `n_exp=6`; housing wrong-signed growth-neutrality; business-inv PAC rejected). **hybrid-ll is the documented terminal state** under the current architecture; full ECB-MC trending levels needs a model **re-architecture**. So the cheap wins are STRUCTURAL holes, not the notational flip.

1. **Step 1 — Government level-EC (finding #C), highest value/effort, BK-safe.** Add `g_hat = rho_g_aux·g_hat(−1) + (ln_QN − ln_QN_g − ln_G)` with an estimated EC speed `b_g` (~0.08-0.15) and a debt response. Pre-req: GOVT_NONMARKET Fix-A (re-derive `w_nm_g` 0.58→0.49 so `sd_gap→0`). Adds a stationary EC, not a trending accumulator → safe.
2. **Step 2 — Retire `rho_ynm=0.30` (closes sd_gap), gated on Step 1.** Unifies `yhat_au` with `yhat_E`. MUST pair with an `h_pac` regen on `yhat_nm_resid` and a decision on the monetary-amplitude consequence (IRF → ~−1.4% under belief-self-consistency). Medium risk, user-call.
3. **Step 3 — Notational SS=0→SS=g_y flip for the already-proven-safe blocks** (consumption, investment, labour, deflators), un-subtracting the per-component `g_*` already scaffolded in Phases 0-3. The ~20pp representation win, no dynamics change, block-by-block behind `check_bk.m`.
4. **Step 4 — Trade + NFA refactor (HIGH-RISK long pole, do LAST and ATOMICALLY).** Genuine trending `ln_wdr`/trade levels send `nfa_gdp`/`tb_gap` to I(2) (`n_exp` 5→6) — the repeatedly-proven showstopper. Exports + imports + NFA must move together; only worth it if `kappa_nfa>0` SFC closure is wanted, else keep the BK-safe stationary-residual `tb_gap`. Multi-session, ≥ the industry-split.
5. **Step 5 — The honest ceiling.** A full ECB-MC trending-dl with rich stationary beliefs needs an all-I(1) companion for Dynare's `trend_component_model` so beliefs can be dl — documented as **not achievable under the current architecture** without a re-architecture (path B). Realistic target: hybrid-ll at **~80-85%** after Steps 1-3, Step 4 optional, Step 5 a separate research project. Promise economic equivalence with a candid representation seam — not literal ECB-MC equivalence.

---

## 8. Bottom line

AUSPAC has done the hard structural work: it is causally and mechanically an ECB-MC-style levels-cointegration PAC model (bottom-up GDP → residual gap, level-EC to potential, backward-VAR beliefs, exogenous potential). What remains is (a) a **notational de-drifting** that hides the trend in the SS (the bulk of the gap, cheap but BK-fragile to flip live), and (b) three **genuine structural holes** — government level-EC, the `rho_ynm`/`sd_gap` wedge, and external/NFA closure — that are the real, feasibility-bounded path to a higher score. **62% levels / 38% gaps, with the levels share being almost entirely *skeleton* and the gaps share being almost entirely *representation + three named holes*.**
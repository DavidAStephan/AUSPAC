# F2 (ECB-MC residual-gap re-architecture) — FORWARD WORK PLAN

**Status:** PAUSED 2026-06-13 · branch `ecbmc-rearch` · **`au_pac.mod` UNTOUCHED** (no model edit made — every
result this session is from analysis + param-override re-solves). This is the single document to resume from.
**Companions:** [ECBMC_REARCH_SKETCH.md](ECBMC_REARCH_SKETCH.md) (the design + §0a obstruction),
[ECBMC_vs_AUSPAC_gap_architecture.md](ECBMC_vs_AUSPAC_gap_architecture.md) (why the gap is built backwards),
[MONETARY_MUTING_AUDIT.md](MONETARY_MUTING_AUDIT.md) (the muting audit). Scripts:
`dynare/{f2_phase0_workflow,rearch_sketch_workflow,audit_workflow}.js`, `dynare/{test_yhat_E,rho_ynm_experiment,decompose_gap_vs_gdp,audit_monetary}.m`.

---

## 0. READ FIRST — the premise correction that changes how F2 must be executed

The original strategy ("de-risk F2 with bit-identical reporting scaffolds first, flip last") **does not work for
F2**, established by the adversarial review of the Phase-0 design (`f2_phase0_workflow` verify pass). Three
reasons, all load-bearing:

1. **A passive reporting residual is blind to the resonance.** The explosive root (`rho_ynm=1.0 → max|eig|=1.0146`)
   is a **feedback** property: it exists only once the residual gap *replaces* `yhat_au` as the **live** state and
   feeds back through `b3_c`, `b3_ib≈0.69`, `beta_i`, the `h_pac_*_var_yhat_nm` belief loadings, etc. In reporting
   mode the gap's feedback gain is 0, so stationarity of a reporting var says **nothing** about the fed-back
   spectral radius. Passive stationarity is **necessary but nowhere near sufficient**.
2. **The de-drifted statistic gives a FALSE PASS.** `yhat_E`-style de-drifted residuals are mechanically
   "stationary-looking" for *transitory* shocks regardless of whether the levels cointegrate — the de-drift masks
   the I(1) drift wedge. The genuine cointegration failure appears under **persistent** shocks: `yhat_E` already
   **drifts** under `eps_g` (+0.14%) and `eps_wdr` (+0.085%) (`test_yhat_E_report.txt`).
3. **The feasibility question is only answerable at the flip**, under `check_bk_var` (NONMON=1) with the
   IRF-magnitude+reversion guard — because `max|eig|≤1` alone passes the broken −95% VAR; the reversion guard is
   what catches a relocated `|eig|=1` non-reverting mode.

**Consequence:** F2 is a genuine *"make the IRF-moving changes, then test BK at the flip"* project with
**irreducible break-risk**. There is no safe scaffold that proves it will work in advance. Plan accordingly.

---

## 1. The obstruction F2 must dissolve (verified, with numbers)

The clean single-aggregate ECB-MC residual `gap = demand-GDP − potential` is obstructed because **demand-GDP
does not reconstruct potential**:

- The market demand aggregate `yhat_dom` (`:2988`) carries **contribution** weights summing to **0.7873**
  (govt enters at the market share `(1−w_nm_g)·w_g = 0.0273`; 88.6% of govt routed to the non-market sector),
  so it drifts at `0.787·g_y`, not `g_y`.
- That 0.7873 is the market sector's **contribution-to-full-GDP** weight; the market **value-added** share is
  `w_qn_nm = 0.6043`. They differ (ratio 1.303) — the gap is intermediate inputs + import content + govt routing.
- **Three of the four GDP sectors are SUPPLY-driven with no demand equation:** non-market
  `yhat_nmk_gap = rho_nmk·(-1)` (`:2021`, *"NO G argument BY DESIGN"*), mining `q_m_gap` (`:2019`, `psi_qm=0`),
  dwellings `yhat_dw_gap` (`:2023`, `psi_dw=0`). They **cannot** be reconstructed bottom-up from expenditure.
- The two scalar fixes both fail: renormalise (÷0.787) → the 6th-root feedback blow-up that breaks BK
  (`project_additive_vs_renorm_narrowing`, the same resonance as `rho_ynm=1.0`); add supply from demand →
  impossible by design.

**So F2 is the *hybrid*:** market sector gets a demand-residual gap (in VALUE-ADDED units, via the I-O bridge),
the three supply sectors keep their gaps and are added back as LEVELS. The hard part is the I-O VA conversion +
giving the persistent-drift legs (govt, exports) a level attractor.

---

## 2. Assets established this session (use these; don't re-derive)

### 2.1 The market-VA-content coefficients `m_i` (I-O bridge) — UNVERIFIED, verify before use
From the grounding agent's re-run of `B = V̂(I−A)⁻¹` with the non-market codes carved out of non-mining:
```
m_c  = 0.5584   // market VA per $ of C
m_ib = 0.6797   // market VA per $ of business GFCF
m_ih = 0.6797   // market VA per $ of housing GFCF
m_g  = 0.3039   // market VA per $ of G (≠ the ad-hoc (1−w_nm_g)=0.1139; use m_g)
m_x  = 0.3800   // market VA per $ of TOTAL exports (resource carve already inside; do NOT also ×(1−w_x_res))
```
**Closure (the whole point):** `Σ mᵢ·wᵢ = 0.5584·0.55 + 0.6797·0.13 + 0.6797·0.06 + 0.3039·0.24 + 0.3800·0.25
= 0.6042 ≈ w_qn_nm = 0.6043` ✅ — so the VA-weighted demand drifts at `w_qn_nm·g_y` and can cointegrate with
the market potential **contribution** `w_qn_nm·ln_QN_nm`. ⚠ **These `m_i` are hard-coded, NOT emitted to
`io_bridge_coefficients.csv`.** Phase 1 prerequisite: add the ~10-line non-market carve-out to
`data/build_io_bridge.py`, regenerate `m_i` from the actual I-O tables, version-control them, and re-confirm the
closure. Do not flip on unverified `m_i`.

### 2.2 The corrected market-demand VA growth (NO import leg, NO inventories, govt at m_g)
```
dln_Q_nm_dem = w_c·m_c·(dln_c−g_c) + w_ib·m_ib·(dln_ib−g_ib) + w_ih·m_ih·(dln_ih−g_ih)
             + w_g·m_g·(dln_g−g_g) + w_x·m_x·(dln_x−g_x);     // de-drifted ⇒ SS=0
```
**Critical differences from `yhat_dom`:** (i) **no `−w_m` import leg** — import leakage is already netted inside
each `mᵢ<1`; an explicit `−w_m` double-subtracts. (ii) **no `iv_gap` term** — stockbuilding is full-GDP, not
market VA. (iii) govt at `m_g`, not `(1−w_nm_g)`.

### 2.3 The residual gap — de-drift BOTH sides (the SS=0 fix from the adversarial pass)
```
ln_Q_nm_dem   = ln_Q_nm_dem(-1) + dln_Q_nm_dem;          // de-drifted, SS=0 (NO +w_qn_nm·g_y — that breaks SS=0)
yhat_nm_resid = ln_Q_nm_dem − w_qn_nm·ln_QN_nm;          // compare against the VA-share potential CONTRIBUTION
```
Both sides de-drifted (SS=0); the residual is stationary **iff the cyclical demand cointegrates with potential**
— which is the open empirical question, NOT guaranteed by the drift match.

### 2.4 The reconstruction check (and what it does/doesn't prove)
```
ln_Q_recon = ln_QN + w_qn_nm·yhat_nm + w_qn_m·q_m_gap + w_qn_nmk·yhat_nmk_gap + w_qn_dw·yhat_dw_gap;
sd_recon   = ln_Q_recon − ln_Q;     // MUST be 0 to machine precision (it's the live :1969 identity restated)
```
⚠ **Mining ×100 trap:** use the **fraction** `q_m_gap`, NEVER the published `ln_Q_m = ln_QN_m + 100·q_m_gap`
(`:2257`, percent, coupling-rescale). The other three sectors are fraction-gap class — do NOT ÷100 them.
**`sd_recon ≡ 0` proves only the aggregation algebra is faithful — it is NOT a feasibility test.** The
feasibility-relevant wedge is the production-vs-expenditure `sd_gap = yhat_au − yhat_E` (`:3012`), which is
nonzero (−0.20 monetary / −0.62 AU-demand / +2.16 commodity) for two code-confirmed reasons: production weights
`w_qn_*` ≠ expenditure weights `wᵢ`, and **`eps_q` enters `yhat_nm` (`:2007`) but bypasses `yhat_dom`/`yhat_E`**.

---

## 3. The corrected phased execution plan

Each phase: gate-tested via `/Applications/MATLAB_R2026a.app/bin/matlab -sd dynare -batch "check_bk_var"`
(set `NONMON=1` for non-monetary coverage); commit on PASS, **revert on BK break**. Belief-VAR regen
(re-run `aux/*.mod` generators + `build_pv_var.m`, re-freeze `h_pac_*`) is needed at every phase that changes a
state the companion reads (Phases 1–2 and the flip).

### Phase 1 — Government level-EC closure (IRF-moving; the genuine first step)
**Why:** govt is the dominant cointegration failure — `dln_g` (`:2966`) is a free deviation-AR with NO level
attractor, so `eps_g` leaves a permanent demand offset (+0.14%). Fix it before anything downstream.
**Change:** promote `ln_G` to live and add a level error-correction to a potential-share target:
`g_hat = θ_g·(potential level)`; `dln_g = g_y + rho_g·(dln_g(-1)−g_y) + b0_g·(g_hat(-1) − ln_G(-1)) + φ_g·yhat_au + eps_g`.
**This RE-SPECIFIES fiscal policy** (b0_g = the debt-stabilising / fiscal-reaction speed; crowds C out on
impact — FR-BDF wp1044 transfer-rule precedent). Also resolves the `c_hat` netting hack (`:1798`).
**Open decision:** `b0_g` — too low → still drifts; too high → multiplier collapses (the pre-H2 output-inert G).
Pick from data or calibrate from wp1044; sweep.
**Test:** `eps_g` `yhat_E`/`yhat_nm_resid` must now REVERT (no permanent drift); `check_bk_var` NONMON=1 PASS;
monetary IRF still in band. **Risk:** the comment at `:2448-2454` shows putting the `g_y` drift into the level
breaks BK via 4 paths — the closure must be the *gap*-stabilising form, not a naive level drift.

### Phase 2 — Export / foreign-trend reconciliation (IRF-moving)
**Why:** `ln_x_eq` chases I(1) `ln_wdr` (`β_x=1`), so `eps_wdr` leaves a permanent export-vs-domestic-potential
offset (+0.085%). **Open modelling judgement (not a bug):** does a permanent world-demand rise raise *sustainable
AU output*? **Recommended (open-economy route):** add a tradables-capacity trend leg to `ln_QN` tied to
`ln_wdr`/`ln_QN_m` so the export rise is matched in potential and nets out of the gap. Alternative (NFA route):
force `nfa_gdp`→wealth→absorption to crowd it — but `nfa_gdp` (`:2754`) is reporting-only and the wealth
satellite feeds nothing live, so this is the larger change. **Test:** `eps_wdr` residual reverts; gate PASS.

### Phase 3 — Verify `m_i` + strengthen the policy rule + bound the relocation edges
- **Verify `m_i`** from `build_io_bridge.py` (§2.1) — version-control them.
- **Strengthen the Taylor rule:** `alpha_i` (`i_gap`, `:2035`) **0.30 → ~1.04** — the sub-Taylor rule is a
  stability prerequisite once the gap is un-damped; `rho_ynm` currently substitutes for missing
  level-cointegration AND a too-weak rule.
- **Bound the relocation-edge loadings** (the §4 R1 spectral-radius edges): `b3_c` (`:1780`), `b3_ih` (`:1861`),
  `b3_ib` via `dln_ib_star_bar`, `b2_pQ` (Phillips), `b5_n` (employment), `phi_g`, `psi_iv`, and the
  `h_pac_*_var_yhat_nm` belief loadings — re-estimate/bound so the closed component-EC loop has **spectral radius
  < 1**. **This is the first point the fed-back resonance is testable** (offline, via `diag_eig_mode.m` on the
  candidate flipped Jacobian). If SR ≥ 1 here, the flip will break BK — fix before Phase 5.

### Phase 4 — Trade + NFA atomic refactor (HIGH-RISK LONG POLE / known showstopper)
The trade/NFA block must be refactored **atomically** to avoid `nfa_gdp` going I(2)
(`project_levels_phase5_trade`: trending `ln_wdr` → `n_exp=6`; exports+imports+NFA must move together). This is
the most likely place F2 **stalls**. **Fallback if it stalls:** keep trade as a stationary-residual contribution
to the gap (do not promote the trade levels), accepting a small reporting wedge there — F2 can still ship for
the domestic block.

### Phase 5 — The flip (the only true feasibility test)
- Re-point the live gap: `yhat_au = w_qn_nm·yhat_nm_resid + w_qn_m·q_m_gap + w_qn_nmk·yhat_nmk_gap + w_qn_dw·yhat_dw_gap`
  (replace `yhat_nm` with `yhat_nm_resid` in `:1969`); `ln_Q = ln_QN + yhat_au` unchanged.
- **Delete** the damped accumulator (`:2007`), `yhat_E` (`:3010`), `sd_gap` (`:3012`), the `rho_ynm` param,
  and the `eps_q→yhat_nm` routing (re-home `eps_q` as a small exogenous wedge on `dln_Q_nm_dem` if a pure
  AU-demand shock is still wanted — this also closes part of the `sd_gap` wedge).
- **Regenerate the belief VAR / `h_pac`** (the regressor moves from `yhat_nm(-1)` to the residual `yhat_au(-1)`;
  they coincide once damping is off — ordinary frozen-h refresh, NOT the infeasible trending-target regen).
- **Test (the real gate):** `check_bk_var` NONMON=1 — backward, `max|eig(T)|≤1`, monetary `|yhat|<2%`/`|s_gap|<5%`
  + reversion, AND all 5 non-monetary shocks in band + reverting. **This is the only test that confirms the
  fed-back resonance is bounded.** Expected payoff if it passes: a suite-consistent (the un-damped object is
  already −0.628%), stationary, `sd_gap`-free, ECB-faithful gap.

---

## 4. Risk assessment & the honest verdict

- **Irreducible break-risk at the flip.** The §0a obstruction (contribution-units ≠ VA-units; renormalisation
  amplifies the feedback) suggests the resonance may be **intrinsic** to the gap-as-accumulator-with-feedback +
  the additive-narrowing sector structure. Phase 3's spectral-radius check is the early warning; the Phase-5 gate
  is the verdict. There is a real chance F2 cannot be made BK-stable at a suite-consistent magnitude — that is a
  legitimate outcome to discover, not a failure of execution.
- **Effort:** a structural project ≥ the industry-split, multi-session. Phase 4 (trade/NFA) is the long pole.
- **Belief regen** at Phases 1, 2, 5.

### The fallback — F1 (known to work, if F2 stalls or is abandoned)
The audit's feasible levers, on the CURRENT architecture, gate-verified this session:
1. Restore `rho_ynm` 0.30 → **0.6959** (= belief `lambda_q`; passes the full gate incl. NONMON; monetary gap
   −0.081 → −0.137) — fix the false `:944` comment ("realized==belief") regardless.
2. Strengthen the Taylor rule `alpha_i` 0.30 → ~1.04.
3. Add the Phase-1 govt closure alone (fixes the `eps_g` drift) without the full residual flip.
This moves the gap *toward* the suite and makes it more demand-faithful **without** the obstructed rebuild.
**Must-do independent of F1/F2:** re-pin the paper §7 IRFs to the live model (−0.081% gap / −0.379% GDP) — they
are on the superseded −0.36% vintage (see `MONETARY_MUTING_AUDIT.md`).

---

## 5. Resume checklist
1. `git checkout ecbmc-rearch` (off `main`; `au_pac.mod` == `8cdcd8e`, untouched).
2. Re-run the baseline gate to confirm green: `matlab -sd dynare -batch "check_bk_var"` (expect PASS,
   yhat_au −0.081%).
3. Verify `m_i` (§2.1) via `build_io_bridge.py` BEFORE any flip.
4. Execute Phase 1 (govt closure) → gate → commit/revert. Then Phases 2→3→4→5, each gated.
5. If Phase 3's `diag_eig_mode` spectral radius ≥ 1 or Phase 4 stalls → fall back to F1 (§4) and re-pin the paper.

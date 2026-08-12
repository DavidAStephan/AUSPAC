# ECB-MC residual-gap re-architecture — a phased design sketch

**Author of record:** the model author (David, RBA). **Status:** design sketch, not an implementation.
**Goal:** move AU-PAC's output gap from a *behavioural damped accumulator* to the *ECB-MC residual identity*
`gap = 100·(ln_Q − ln_QN)`, with GDP built bottom-up from demand components that error-correct **in levels**
to potential-linked targets, no `rho_ynm` damping and no `sd_gap` wedge — so the monetary gap is simultaneously
(i) suite-consistent (≈ −0.3 to −0.6%), (ii) stationary, and (iii) stable (max|eig(T)| ≤ 1), with the
non-monetary shocks still in band. This is the project's stated ultimate goal: a model the ECB-BASE authors
would recognise.

This sketch is grounded in the live `au_pac.mod` (line refs are the current file), the ECB-MC Dynare extract
(`.scratch_refs/ecb_mc_equations.txt`), the `yhat_E` test results, and the per-component cointegration audit.
It is deliberately **honest about difficulty**: the design is structurally sound but it *relocates* the
resonance from a single explosive accumulator root into a spectral-radius condition on the component-EC loop,
and the trade/NFA block is a known Blanchard-Kahn showstopper. Both are addressed explicitly below.

---

## ⚠ 0a. FOUNDATIONAL OBSTRUCTION — found at implementation Phase 0 (2026-06-13)

**Starting the implementation immediately hit a foundational obstruction that changes the project's scope, and
must be resolved before any of the phases below.** The very first prerequisite — does the bottom-up demand GDP
reconstruct potential's drift? — fails:

- The Divisia demand aggregate `yhat_dom` (`:2988`) reconstructs only **0.787·g_y**, not `g_y`. Verified:
  `w_c+w_ib+w_ih+w_g+w_x−w_m = 1.0000` with the FULL govt weight, but `yhat_dom` enters govt at the *market*
  share `(1−w_nm_g)·w_g = 0.0273` (88.6% of govt is routed to the non-market sector), so the sum is **0.7873**.
  The **missing 0.213·g_y is the 88.6% of govt that lives in a SUPPLY-driven sector.**
- **Three of AU-PAC's four GDP sectors are SUPPLY-driven, with NO demand equation:** non-market
  `yhat_nmk_gap = rho_nmk·yhat_nmk_gap(-1)` (`:2021`, the comment: *"NO G argument BY DESIGN: own-production G
  moves non-market POTENTIAL, not the gap"*); mining `q_m_gap` (`:2019`, commodity/capacity, `psi_qm=0`);
  dwellings `yhat_dw_gap` (`:2023`, `psi_dw=0`, near-pure AR). Only the market sector (`yhat_nm`) is
  demand-driven. So they **cannot be reconstructed bottom-up from expenditure** — unlike ECB-MC, where *every*
  component is demand-determined.

**Why this obstructs the clean ECB-MC residual.** For `gap = demand-GDP − potential` to be I(0), demand GDP must
cointegrate with potential. The two routes to close the 0.213 gap both fail:
1. **Renormalise the market weights to sum to 1.0 (÷0.787).** AU-PAC's own prior finding
   (`project_additive_vs_renorm_narrowing`) shows ÷share *amplifies* the gap→demand feedback (a 6th-root
   blow-up) and **breaks BK** — it re-introduces exactly the resonance the `rho_ynm` damping suppresses. This is
   the same resonance behind the `rho_ynm=1.0 → max|eig|=1.0146` explosive root.
2. **Reconstruct the supply sectors from the demand side.** Impossible by design — they have no demand equation
   (govt own-production, mining capacity, dwelling capacity drive *potential*, not a gap).

**Consequence — the damped accumulator is not merely an over-correction; it is AU-PAC's structural answer to a
shape ECB-MC does not have** (a multi-sector, partly-supply-driven, *additively-narrowed* output gap). The clean
single-aggregate residual design of §1–§5 below is therefore **NOT cleanly implementable** as written without
either re-introducing the resonance (renormalisation) or converting the three supply sectors to demand form (a
far larger rebuild than scoped). This is another concrete instance of the project's standing verdict that the
genuine ECB-MC architecture is *not achievable under the current sector architecture* (`project_belief_regen_ecbmc_dl`).

**Feasible variants (for the author to choose):**
- **(F1) Pragmatic, no rebuild (RECOMMENDED first):** take the audit's feasible levers — restore `rho_ynm`
  toward the belief `0.6959` (gate-verified pass; gap −0.081→−0.137), strengthen the sub-Taylor rule
  (`alpha_i` 0.30→1.04), and add the §3.3 govt level-EC closure to fix the `eps_g` drift. This moves the gap
  *toward* the suite and makes the production gap more demand-faithful, without the obstructed full rebuild.
- **(F2) Hybrid residual (the real project):** GDP = market-demand Divisia (the ECB-MC residual, for the
  *market* sector only) **+ the three supply-sector LEVELS added back** (`ln_Q_nmk`, `ln_Q_m`, `ln_Q_dw`
  already exist). Gap = market-demand-gap + the (stationary) supply-sector gaps. This avoids renormalisation
  and reconstructs full GDP — but is a careful sector-share-accounting rebuild (the §1–§5 phases, re-scoped to
  the market sector), still gated by the trade/NFA showstopper.
- **(F3) Accept the current design** as the documented pragmatic answer and stop.

The §1–§5 phased plan below remains valid **as the F2 market-sector-scoped design**; read it with this §0a
correction in front of it.

---

## 0. Why this is not a parameter change (the binding facts)

Three results from `dynare/test_yhat_E.m` (→ `test_yhat_E_report.txt`) fix the design space:

- **(A) The damping discards ~88% of the demand signal.** 100bp monetary gives the un-damped cumulative-demand
  gap `yhat_E` = **−0.628%** (squarely in the RBA −0.30/−0.75 band) but the live damped `yhat_au` only
  **−0.081%**. The wedge `sd_gap = yhat_E − yhat_au` ≈ −0.55% is dumped into the statistical discrepancy.
- **(B) The un-damped accumulator is non-stationary for persistent demand shocks.** `yhat_E` reverts for
  transitory shocks but **drifts permanently** for govt (`eps_g` → +0.14%) and world-demand (`eps_wdr` → +0.085%).
- **(C) The pure-accumulator ECB-MC design (`rho_ynm=1.0`) is explosive.** max|eig(T)| = **1.0146** (> 1),
  monetary drifts to −275%. There is a stability ceiling: `rho_ynm=0.6959` passes the gate, `0.95` busts the
  commodity band, `1.0` explodes. **A suite-consistent stationary gap is NOT reachable by tuning `rho_ynm`.**

So the cure is not "raise `rho_ynm`". It is to make `GDP` *cointegrate with* `potential` so the residual gap is
stationary **by construction**, which is exactly how ECB-MC gets it for free. The audit shows AU-PAC is already
**4/7 of the way there** — the work is concentrated, not wholesale.

---

## 1. Target end-state — the equations AU-PAC would have

### 1.1 GDP: bottom-up Divisia growth of component LEVELS (primitive)

ECB-MC `CLOSURE` (`ecb_mc_equations.txt:84–95`): `diff(log(DE_YER)) = Σ de_yer_de_*·log(componentᵢ/componentᵢ(-1)) + res_DE_YER`,
with `de_yer_*` the nominal-share chain weights (imports negative). The gap is then the pure identity
`DE_G_YER = 100·(log DE_YER − log DE_T_YER) + res` (`:103`). No behavioural gap equation anywhere.

AU-PAC already computes exactly this Divisia sum — it is `yhat_dom` (`:2988`) plus the inventory contribution —
but routes it through the damped accumulator instead of letting it *be* GDP growth. The end-state promotes it:

```
// TARGET — GDP is PRIMITIVE (a bottom-up I(1) level), the gap is the residual.
// Component LEVELS already exist: ln_C (:2377), ln_IB (:2383), ln_IH, ln_G (need: a live ln_G),
// ln_x_level (:2718), ln_m_level, plus the inventory contribution.
dln_Q = w_c*(dln_c) + w_ib*(dln_ib) + w_ih*(dln_ih)
      + (1 - w_nm_g)*w_g*(dln_g) + w_g_own*(dln_g_own)        // see §3.3 govt split
      + w_x*(dln_x) - w_m*(dln_m)
      + (iv_gap - iv_gap(-1));                                 // inventory contribution (level pp)
ln_Q  = ln_Q(-1) + dln_Q;                                      // free I(1) GDP LEVEL
```

Note this is the **drift-carrying** form (not the de-drifted `dln_* − g_*` of today's `yhat_dom`). The de-drift
moves to the *gap*, see §1.3.

### 1.2 Potential: UNCHANGED (Cobb-Douglas production fn, exogenous-trend)

`dln_y_star_nm` (`:2228`) and the four-sector `ln_QN_recon` (`:2368`) stay exactly as they are. **The one
mandatory edit** is to keep potential exogenous-trend: the hysteresis term `−(yhat_au − yhat_au(-1))` already
removed from `dln_y_star_nm` by PATH-B must NOT be reintroduced anywhere on the potential side (the comment at
`:2228` explicitly credits its removal with "kills the yhat_au→potential→target→demand slow resonance"). This is
relocation-risk R2 (§4.3) — potential must remain a *fixed* attractor the gap reverts to, ECB-MC style
(`DE_T_YER` is driven by exogenous TFP + accumulated investment only).

### 1.3 Output gap: the IDENTITY (a residual), NO `rho_ynm`, NO `sd_gap`

| | **Before (live)** | **After (target)** |
|---|---|---|
| GDP | `ln_Q = ln_QN + yhat_au` (`:2371`, GDP derived) | `ln_Q = ln_Q(-1) + dln_Q` (free I(1), §1.1) |
| Gap | `yhat_nm = rho_ynm*yhat_nm(-1) + (yhat_dom − …)` (`:2007`) | `yhat_au = 100*(ln_Q − ln_QN)` (identity) |
| Wedge | `yhat_E` (`:3010`) + `sd_gap = yhat_E − yhat_au` (`:3011`) | **deleted** — `yhat_E` *becomes* the gap |
| Persistence | `rho_ynm = 0.30` (load-bearing patch) | **deleted** — stationarity is structural |

The four-way sector identity `yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + …` (`:1969`) is **retired** as the
*definition* of `yhat_au`; it survives only as a reporting decomposition if wanted. `yhat_nm`, `yhat_nmk_gap`,
`yhat_dw_gap`, `q_m_gap` stay as sectoral *reporting* gaps (and the mining `q_m_gap` still feeds `ln_Q_m`,
`tb_gap`), but they no longer aggregate into `yhat_au`.

> ⚠ **Bookkeeping — corrected after adversarial review (the wedge is real and structural).** Today
> `yhat_dom = Σ wᵢ·(dln_i − g_i)` and `yhat_E = Σ yhat_dom`, so `yhat_E` equals `100·(ln_Q_E − ln_QN)` for the
> **new expenditure-side GDP `ln_Q_E`** (the drift-carrying Divisia sum, with the `g_i = g_y` de-drift exactly
> netting potential's drift). **But `yhat_E` is NOT `100·(live ln_Q − ln_QN)`.** The live `ln_Q = ln_QN + yhat_au`
> (`:2371`), so `100·(live ln_Q − ln_QN) = 100·yhat_au` — the *production* gap — and `yhat_au − yhat_E = sd_gap`,
> which is large and nonzero (`test_yhat_E_report.txt`: sd_gap@peak ≈ −0.20 monetary, −0.62 AU-demand, +2.16
> commodity). **Two code-confirmed sources of the wedge the re-arch must close, not just the persistent-drift leak:**
> (i) `yhat_au` aggregates *production-side* sector gaps with weights `w_qn_*` (`:1969`), where the
> mining / dwellings / non-market gaps are **supply/trend-driven, not the demand flow** — a different decomposition
> from the expenditure weights `wᵢ` feeding `yhat_E`; (ii) `eps_q` enters `yhat_nm` (`:2007`) but **bypasses
> `yhat_dom`** (`:2988`), so an AU-demand shock alone opens a −0.62% wedge. **Therefore add a task** (Phase 0/§3.4):
> reconcile the production weights `w_qn_*` with the expenditure weights `wᵢ`, and re-home `eps_q` into `yhat_dom`,
> so that the expenditure GDP and the production gap coincide. Phase 0 (§5) verifies the identity
> `yhat_au_resid == yhat_E` (**both expenditure-side**) — NOT `== 100·(live ln_Q − ln_QN)`, which the model will
> fail by exactly `sd_gap` until the two weight bases are reconciled.

### 1.4 Components: error-correct in LEVELS to potential-linked targets (mostly already true)

ECB-MC consumption (`:232/237`): `diff(log(DE_HH_COR)) = de_gamma_cons*(de_ecm_pac_cons*(log(DE_HH_OCOR(-1)) −
log(DE_HH_COR(-1))) + … PV … + growth_neutrality*…)`, target `log(DE_HH_OCOR)` built on permanent income on
`log(DE_T_YER)` = potential. AU-PAC **consumption already has this exact form**:

```
diff(ln_c_level) = b0_c*(c_hat(-1) − ln_c_level(-1)) + …                              (:1780)
c_hat            = rho_c_aux*c_hat(-1) + (ln_QN(-1) − ln_QN_g(-1))*a_c_y + …          (:1798)
                   // a_c_y = 0.419 = 1 − rho_c_aux  ⇒  UNIT LR elasticity to NET potential
```

C, IH, IB(_nm), M are all already level-EC to unit-elasticity potential-linked targets and de-drift at `g_y`
(audit §components-EC items 1–4). **These are NOT the blow-up source and need no structural change.** The work
is concentrated in **government** (no level attractor at all) and the **export/foreign-demand trend**.

---

## 2. Concrete change list for `au_pac.mod`

### (a) REMOVE
- `:2007` `yhat_nm = rho_ynm*yhat_nm(-1) + …` — the damped accumulator. (Keep a `yhat_nm` *reporting* identity
  `= 100*(ln_q_nm_real − ln_QN_nm)` if the sectoral decomposition is wanted.)
- `:3010` `yhat_E = yhat_E(-1) + yhat_dom` — becomes the gap.
- `:3011` `sd_gap = yhat_E − yhat_au` — wedge vanishes (ECB-MC's only residual is `res_DE_YER`, a tiny chain term).
- The `rho_ynm` parameter and its declaration; `eps_q` routing into `yhat_nm` (re-home `eps_q` as a small
  exogenous wedge on `dln_Q` if a pure AU-demand shock is still wanted).

### (b) ADD
- `dln_Q` Divisia identity and `ln_Q = ln_Q(-1) + dln_Q` (§1.1) — GDP as a free I(1) level.
- `yhat_au = 100*(ln_Q − ln_QN)` (§1.3) — the residual-identity gap (replaces `:1969` and `:2371`).
- A **live government level** `ln_G` error-correcting to a potential-share target (§3.3) — this is the load-bearing
  new structure.

### (c) MODIFY — re-point everything that reads the gap
Every live consumer of `yhat_au` / `yhat_nm` must read the **new residual** `yhat_au`. Because the identity keeps
the *name* `yhat_au`, most consumers are mechanically unchanged in source but now see the un-damped gap:
- **Taylor rule** `i_gap` (`:2035`, `beta_i*yhat_au(-1)`) — now sees the larger gap; see §3.4 (the rule must be
  strengthened so the residual gap is self-anchoring).
- **Phillips/VA-price** `pac_pQ_nm` SR term `b2_pQ*yhat_nm`, **employment** `b5_n`, **consumption** `b3_c*yhat_au`
  (`:1780`), **housing** `b3_ih*yhat_au` (`:1861`), **business inv** `b3_ib` via `dln_ib_star_bar`, **govt**
  `phi_g*yhat_au` (`:2966`), **inventories** `psi_iv*yhat_au(-1)` (`:3006`). These SR loadings are the
  **relocation edges** (R1, §4.3): they re-inject the gap into component growth. They must be re-pointed to the
  residual gap and then **bounded/re-estimated** so the closed component-EC loop has spectral radius < 1.
- The four-way sector identity readers (`ln_Q_m`, `ln_Q_dw`, reporting) keep their sectoral gaps.

### (d) Belief-VAR / `h_pac` regen consequences (NON-trivial)
The PAC belief blocks read `…_var_yhat_nm_lag_1*yhat_nm(-1)` (e.g. `pac_expectation_pac_ih` `:1840`,
`pac_pQ_nm` `:1898`, and the c/ib/n analogues). If `yhat_nm` is redefined or retired, **every `h_pac_*` vector
that loads `yhat_nm(-1)` must be regenerated** so the backward beliefs stay self-consistent with the new state.
This is the same regen that BELIEF_REGEN_FINDINGS_2026-06-07 found BK-infeasible for *trending* targets — but
here the targets stay stationary gaps (the residual `yhat_au` is stationary by construction), so the regen is the
**ordinary** frozen-h refresh (re-run the `aux/` generators against the new companion), not the infeasible
trending-target one. Practically: re-point the belief regressor from `yhat_nm(-1)` to the residual `yhat_au(-1)`
(they coincide once damping is off), re-run `build_pv_var.m`/the `aux_*.mod` generators, re-freeze. **Budget one
full regen cycle per phase that touches a state the companion reads** (Phases 2 and 3).

---

## 3. The hard part — making GDP cointegrate with potential

For the residual gap `100·(ln_Q − ln_QN)` to be I(0), GDP must cointegrate with potential, i.e. every demand
component must error-correct in levels to a target that grows with potential (or be a stationary contribution).
The audit's per-component verdict:

### 3.1 ALREADY ECB-MC-ready (low effort — verify, don't rebuild)
| Component | Host (level-EC) | Target (potential-linked) | Status |
|---|---|---|---|
| Consumption | `diff(ln_c_level)=b0_c*(c_hat(-1)−ln_c_level(-1))` `:1780` | `c_hat` → `(ln_QN−ln_QN_g)`, unit elasticity `a_c_y=0.419` `:1798` | ✅ cointegrates w/ net potential |
| Housing inv | `diff(ln_ih_level)=b0_ih*(ih_hat(-1)−…)` `:1861` | `ih_hat` → `ln_QN`, unit `a_ih_y=0.301` `:1870` | ✅ |
| Business inv (nm) | `diff(ln_ib_level_nm)=b0_ib*(ib_hat(-1)−…)` `:1924` | `ib_hat` → `ln_QN_nm − σ_nm·rKB_hat` `:1821` | ✅ (user-cost term stationary) |
| Imports | `dln_m_ne=b0_m_ne*m_ne_gap(-1)` `:2857` | `ln_m_ne_eq=β·ln_d_iad_ne+γ·s_gap`, `β=1` `:2849` | ✅ via absorption → potential |
| Inventories | `iv_gap` AR(1) `:3006` | mean-reverts to 0, `rho_iv=0.3278` | ✅ stationary, harmless |

Mining inv `ln_ib_m_level` (small slice `w_ib_m=0.21` into `ln_ib_level` `:1803`) is commodity/supply-driven, not
domestic-potential-linked — acceptable as a fraction-internal supply leg.

### 3.2 PARTIALLY ready — exports (the foreign-trend leak)
Exports already level-EC (`:2801` `dln_x = g_x + b0_x*x_gap(-1) + …`, `x_gap = ln_x_eq − ln_x_level` `:2788`),
but the target is **foreign**: `ln_x_eq = (1−w_x_res)*β_x*ln_wdr + w_x_res*(ln_QN_m/100) + γ_x*s_gap` (`:2785`),
with `ln_wdr` a pure I(1) random walk (`:2771`) and `β_x=1` (unit-elastic to world demand). On a persistent
`eps_wdr`, exports (hence GDP) settle permanently higher relative to **domestic** potential → finding (B)'s
+0.085% drift.

**Decision required (it is a modelling judgement, not a bug):** is a permanent world-demand rise a permanent
rise in *sustainable AU output*? If **yes** (the open-economy view — higher external demand genuinely lifts
tradables capacity), then **potential must absorb it**: add an external/terms-of-trade trend leg to `ln_QN` (e.g.
a tradables-capacity term tied to `ln_wdr`/`ln_QN_m`) so the export rise is matched in potential and nets out of
the gap. If **no** (it's a level shift the domestic gap should ignore), then the **NFA/absorption channel must
close the loop**: a permanent terms-of-trade/world-demand gain must crowd domestic absorption (via `nfa_gdp` →
wealth → consumption, or via the real exchange rate `s_gap` → imports) hard enough to net it. AU-PAC currently
does **neither** with enough force (`nfa_gdp` `:2754` is reporting-only; the wealth satellite feeds nothing live).
**Recommended:** the open-economy route — tie a tradables slice of potential to `ln_QN_m`/world demand — because
it is the smaller, better-identified change and keeps the gap interpretation clean.

### 3.3 NOT ready — GOVERNMENT (the primary re-arch task)
`dln_g = g_y + rho_g*(dln_g(-1) − g_y) + phi_g*yhat_au + eps_g` (`:2966`, `rho_g=0.85`, `phi_g=−0.1`). This is a
**free deviation-AR around the drift** with no level error-correction. A persistent `eps_g` permanently raises
the *level* of G with nothing pulling it back: the only level object `ln_G = ln_G(-1)+(dln_g−g_g)` (`:2462`) is
reporting-only, and `phi_g` feeds back only the *gap* (≈0 at the new SS), not the level. The fiscal block "has no
financing side" (`:2761`). This is finding (B)'s dominant govt +0.14% drift and exactly the leak that makes the
pure accumulator non-stationary.

**The govt closure (ECB-MC style, mandatory).** ECB-MC's `DE_GO_COR`/`DE_GO_ITR` are **exogenous paths** entering
GDP only via Divisia weights — they cannot resonate. Two routes for AU-PAC, in increasing fidelity:

- **Route i (minimum viable — a level-EC fiscal rule).** Give G a log-level target that is a constant share of
  potential, and error-correct to it:
  ```
  g_hat = ln_QN(-1) + ln_g_share_ss;                    // target govt level = θ_g · potential (log: +const)
  dln_g = g_y + rho_g*(dln_g(-1) − g_y)
        + b0_g*(g_hat(-1) − ln_G(-1))                   // NEW: level error-correction to share-of-potential
        + phi_g*yhat_au + eps_g;                         // keep the automatic-stabiliser feedback
  ln_G  = ln_G(-1) + (dln_g − g_g);                      // PROMOTE ln_G to live (was reporting :2462)
  ```
  A persistent `eps_g` now raises G but `b0_g` pulls it back to its potential-linked path, so G cointegrates with
  potential and the residual gap reverts. `b0_g` is the debt-stabilising/fiscal-reaction speed; pick it from the
  data or calibrate from FR-BDF wp1044's debt-stabilising transfer rule (p.74/p.98 — their rule crowds C out on
  impact). This **also resolves the `c_hat` netting hack** (`ln_QN_g` subtraction at `:1798`): with a genuine
  financing side, the balanced-budget stand-in can be revisited.

- **Route ii (higher fidelity — exogenous-path G, ECB-faithful).** Make G an exogenous real path entering GDP
  directly via its share weight (like `DE_GO_COR`), not a behavioural drifter feeding a gap accumulator. A
  permanent G expansion then raises the GDP *level* but the gap reverts once private components and potential
  adjust — and it cannot resonate because there is no feedback edge. This is the cleanest ECB-MC match but
  requires deciding whether AU-PAC wants an endogenous fiscal reaction at all (the RBA suite usually does).

**Recommended:** Route i — it keeps the automatic-stabiliser behaviour the suite expects while installing the
missing level anchor. Test against the `eps_g` band first (it is the one shock that currently busts +4.85% absent
the `c_hat` netting; the netting at `:1798` is the existing half-measure this replaces).

### 3.4 Great-ratios / crowding-out (the general stationarity condition)
The residual gap only stays stationary if components share a resource/budget constraint so demand shocks
*reallocate* rather than *add*. AU-PAC components are largely independent flows: consumption's gap feedback
`b3_c=0.0265` is tiny, `alpha_c_r=0` (real-rate Euler demoted, `:1017`), investment tracks potential/user-cost
not a budget. So a permanent G or X rise is **not** offset by falling C/I — which is *why* the pure accumulator
explodes (no crowd-out + weak policy ⇒ unit-root demand the system can't stabilise). The `rho_ynm=0.30` damping
is **substituting** for the missing crowd-out. Two crowd-out channels must carry the load once damping is removed:

- **Policy rule (real anchor).** `alpha_i=0.3001 < 1` violates the Taylor principle (AUDIT M5, `:2026`) and the
  effective `beta_i` is ~nil (the `yhat_au` working scale is ~100× smaller than `pi_au_gap`, `:2032`). Restore a
  Taylor-principle rule — candidate `alpha_i=1.04` (FR-BDF wp1044 Table 3.2.1, noted `:2031`) and a rescaled
  `beta_i` — so policy crowds out a permanent demand rise. **This is a prerequisite for stability** once the
  `rho_ynm` crutch is gone.
- **Fiscal financing / wealth.** The govt closure (§3.3) is itself a crowd-out (financed G is not free private
  income); optionally re-activate the wealth/NFA channel (`nfa_gdp` `:2754`) into consumption so external windfalls
  crowd absorption (§3.2).

**Great-ratios to impose:** the component targets must sum (in shares) to potential. With C/IH/IB/M already
unit-elastic to `ln_QN(_nm)` and de-drifting at `g_y`, and G newly pinned to `θ_g·ln_QN`, the share weights
`w_c + w_ib + w_ih + w_g + (w_x − w_m)` and the inventory contribution must reconcile to the GDP-P weights
`w_qn_*` so `Σ shares·potential = potential`. Today's expenditure weights already had to be repaired once (they
summed to 0.787 before the H2 own-production fix, `:2984`); the re-arch must re-verify the closed sum = 1 with the
new live `ln_G` in (a `check_moments`/`ln_QN_recon ≡ ln_Q at SS` assertion).

---

## 4. Stability plan

### 4.1 Why levels-EC avoids the `rho_ynm=1.0` explosive root
The 1.0146 root is **located precisely**: `yhat_nm = rho_ynm·yhat_nm(-1) + flow(yhat_au(-1))` (`:2007`) stacked
with `yhat_au = … + w_qn_nm·yhat_nm` (`:1969`) is a `gap(t) ≈ rho_ynm·gap(t-1) + (net positive flow-gain)·gap(t-1)`
recursion; at `rho_ynm=1` the homogeneous root is `1 + (positive flow-gain) > 1`. The live feedback edges are
`b3_c=0.0265`, `b3_ih=−0.0723`, `b3_ib≈0.69` (via `dln_ib_star_bar`, currently `lambda_hyst=0`), `phi_g=−0.1`,
`psi_iv=0.0228`, `b2_pQ=−0.076`, `b5_n=−0.0231`, the belief `h_pac_*_var_yhat_nm_lag_1`, and `beta_i=0.0837`.

In the ECB-MC residual design **there is no `gap(t)=gap(t-1)+g·gap(t-1)` recursion**: the gap is a contemporaneous
*identity* `100·(ln_Q − ln_QN)`, GDP is a Divisia sum of component growths, and the components error-correct to
**fixed exogenous targets that do NOT contain the gap**. The feedback gain from the gap back to demand is then
bounded by each component's EC speed `b0_i ∈ (0,1)` — multiplied by `< 1`, not by `1`. The eigenvalues of the
backward transition are set by (i) the component EC speeds (all `< 1`) and (ii) the genuine I(1) trends
(potential, the de-drift accumulators, `nfa_gdp`, price levels — `|eig|=1` by design). The catastrophic
`+gain·accumulator` mode does not exist in that algebra.

### 4.2 But it RELOCATES, it does not vanish (the spectral-radius condition)
Switching to the residual identity converts one explosive root into a **spectral-radius condition on the closed
component-EC loop**, which must be *checked*, not assumed. The loop can reappear via three channels:
- **R1 — SR/belief gap-loadings.** If the components keep loading the gap (`b3_c`, `b3_ih`, `b3_ib`,
  `h_pac_*_var_yhat_nm_lag_1`, `beta_i`) AND the gap is the GDP-minus-potential residual those same components
  build, you re-create `gap → component growth → GDP level → gap`. The difference from today: the gain is now
  `× b0_i (<1)` not `×1`, so it is bounded **iff** `spectral_radius(closed component-EC loop) < 1`. **Must be
  re-verified.** Mitigation: demote/bound these loadings (re-estimate under the new gap; several are already tiny).
- **R2 — potential/hysteresis loop.** If potential moves *with* the gap (the old `−(yhat_au − yhat_au(-1))` in
  `dln_y_star_nm` `:2228`, or `dln_n_star_bar` `:2555`), the gap chases a moving target and may not revert.
  **PATH-B already removed this from output potential**; the re-arch must keep potential exogenous-trend
  (`lambda_hyst=0`, no `yhat_au` on the potential side).
- **R3 — I(2) trade/NFA accumulator.** If GDP is built from trending trade *levels*, `nfa_gdp`/`tb_gap` go I(2)
  and the residual gap inherits a non-reverting mode (a `|eig|=1` mode, not `eig>1` — caught by the
  IRF-magnitude + reversion guard, not by `max|eig|≤1` alone). This is the known showstopper; see §5 Phase 4.

### 4.3 Cointegration relations that must hold
`ln_Q − ln_QN ~ I(0)` requires each component to cointegrate with its share of potential:
`ln_C ~ permanent-income(ln_QN)`, `ln_IB,ln_IH ~ CES capital target(ln_QN)`, `ln_G ~ θ_g·ln_QN`,
`ln_x_level ~ ln_wdr×RER` (+ the §3.2 potential reconciliation), `ln_m_level ~ absorption(→ln_QN)`. The known
blockers from prior block-by-block attempts (BELIEF_REGEN_FINDINGS, project_levels_phase5_trade): trade
`nfa_gdp` goes **I(2)** (n_exp 5→6) under trending `ln_wdr`; VA-price `pcm_aud` cointegration pushes n_exp=6 at
`theta_rer=0.30`; consumption edim went 5→7 under genuine trending targets; business-inv PAC rejects on AU data.
**The cointegration ECB-MC gets for free is exactly what AUSPAC has repeatedly failed to establish — this is the
real risk, not the algebra.**

### 4.4 How to verify
- **Gate:** `dynare/check_bk_var.m` REGIME=0 with **NONMON=1** (`/Applications/MATLAB_R2026a.app/bin/matlab -sd
  dynare -batch "check_bk_var"`, set `NONMON=1`). It already encodes: backward (`max|Jp1|<1e-10`),
  `max|eig(T)|≤1`, monetary IRF sane (`|yhat_au|<2%`, `|s_gap|<5%`), early-window reversion, **and** the five
  non-monetary bands (`eps_g`, `eps_pcom`, `eps_q`, `eps_q_us`, `eps_wdr`; `yhat<2%`, `s_gap<6%`, reversion to
  <10%·peak by Q400). The gate author's comment warns `max|eig|≤1` **alone** passes the broken −95% pure-VAR —
  the IRF-magnitude + reversion guard is what catches a *relocated* `|eig|=1` non-reverting mode. Use it.
- **Identity check (Phase 0):** assert `yhat_au_resid ≡ yhat_E` (both expenditure-side, where
  `yhat_au_resid = 100*(ln_Q_E − ln_QN)`) to machine precision — confirms the bottom-up expenditure GDP
  reconstruction is internally consistent. Note this is **NOT** `100*(live ln_Q − ln_QN) = 100*yhat_au`: the
  live production gap differs from the expenditure gap by `sd_gap` (large) until the production weights `w_qn_*`
  and the expenditure weights are reconciled and `eps_q` is re-homed (see §1.3, §3.4).
- **Cointegration / BK check:** confirm the *only* unit roots in `T` are the genuine I(1) trends (potential,
  de-drift accumulators, `nfa_gdp`, price levels) and every behavioural mode is strictly `< 1` (the gap mode must
  become a *fast EC mode*, not a unit root). A `diag_eig_mode.m`-style eigen-decomposition by state confirms it.

---

## 5. Phased, de-risked rollout

Each phase is independently testable against `check_bk_var` (NONMON=1) and the data. Ordered lowest-risk first,
mirroring the prior Phase 0–3 de-drift scaffolds (bit-identical infrastructure first, IRF-moving flips last).

**Phase 0 — Promote `yhat_E` to a reported residual identity (bit-identical, zero risk).**
Add `ln_Q_E = ln_Q_E(-1) + dln_Q` (the drift-carrying Divisia sum, §1.1) and a reporting
`yhat_au_resid = 100*(ln_Q_E − ln_QN)`. Assert it equals the existing `yhat_E` to machine precision. *No live
equation changes.* **Test:** gate bit-identical; `yhat_au_resid == yhat_E` holds < 1e-10 (both expenditure-side).
**Also measure** `sd_gap = yhat_au − yhat_E` per shock (it is large — −0.20/−0.62/+2.16) and **add the explicit
reconciliation sub-task**: align the production weights `w_qn_*` (`:1969`) with the expenditure weights and
re-home `eps_q` into `yhat_dom`, so the expenditure GDP and the production gap converge. **Monetary gap:**
unchanged (−0.081% live). *This de-risks the project by separating the two problems — the expenditure
reconstruction (provable now) from the production-vs-expenditure reconciliation (the real Phase-0 work).*

**Phase 1 — Install the government level-EC closure (§3.3 Route i).**
Promote `ln_G` to live; add `g_hat = ln_QN(-1)+const` and the `b0_g*(g_hat(-1)−ln_G(-1))` term to `dln_g`. G now
cointegrates with potential. *Gap still defined the old way* (`rho_ynm` still live) — this phase only fixes the
drifter. **Test:** NONMON=1 `eps_g` band — the un-damped `yhat_E`/`yhat_au_resid` should now *revert* under
`eps_g` (was +0.14% permanent → ~0). Re-confirm the `c_hat` netting (`:1798`) is no longer double-counting.
**Monetary gap:** unchanged. **Risk:** low — adds a stabilising EC term; the only tuning is `b0_g` (start from
wp1044, verify the eps_g band).

**Phase 2 — Reconcile the export/foreign-demand trend (§3.2).**
Add the tradables-capacity leg to potential (recommended) OR strengthen the NFA→absorption channel. **Test:**
NONMON=1 `eps_wdr` band — `yhat_E`/`yhat_au_resid` should revert (was +0.085% permanent). **Belief regen:** if
the potential leg changes a companion state, regen `h_pac_*`. **Monetary gap:** ~unchanged (foreign trend, not a
monetary channel). **Risk:** medium — touches potential; must keep R2 (no gap→potential feedback).

**Phase 3 — Strengthen the policy rule + bound the SR gap-loadings (§3.4), behind a flag.**
Restore `alpha_i≈1.04` and a rescaled `beta_i`; re-estimate/bound `b3_c`, `b3_ih`, `b3_ib`, `psi_iv`, `b2_pQ`,
`b5_n` and the `h_pac_*_var_yhat_nm_lag_1` loadings so the closed component-EC loop has spectral radius < 1.
Gate the new rule behind `@#if` so it can be A/B'd. **Test:** `diag_eig_mode` confirms all behavioural modes < 1
with the loadings on; NONMON=1 still passes. **Monetary gap (with damping still on):** larger (the rule now
bites). **Risk:** medium — this is where R1 is mitigated; do it *before* removing the damping.

**Phase 4 — The trade+NFA atomic refactor (the showstopper).**
Refactor exports + imports + `nfa_gdp` **together** so GDP cointegrates with potential without `tb_gap` going
I(2). Today `tb_gap` (`:2744`) is deliberately built from **stationary** cointegrating residuals (`x_gap`,
`m_*_gap`, `pcom_gap`) precisely to keep `nfa_gdp` (`:2754`) a clean I(1) — the re-arch must preserve that while
making the *level* contributions to `ln_Q` consistent. This is the block prior work proved BK-infeasible
standalone (exports genuine-dd → `n_exp` 5→6 via `nfa_gdp`/`tb_gap` I(2)). **Do it last and atomically.**
**Test:** `check_nonfa` stays 5; NONMON=1 `eps_wdr`/`eps_pcom` bands hold; `nfa_gdp` reverts for temporary shocks.
**Risk:** HIGH — this is the known showstopper; budget the most time here.

**Phase 5 — Flip the gap to the residual identity; remove `rho_ynm`/`sd_gap`.**
Replace `:1969`/`:2371` with `ln_Q = ln_Q(-1)+dln_Q` and `yhat_au = 100*(ln_Q − ln_QN)`; delete `:2007`,
`:3010`, `:3011`, the `rho_ynm` param, and re-home `eps_q`. Re-point all live `yhat_au`/`yhat_nm` readers and
regen `h_pac_*`. **Test:** full gate NONMON=1; `max|eig(T)|≤1` with no behavioural mode at 1; monetary gap should
recover to **≈ −0.3 to −0.6%** (the un-damped `yhat_E` already gives −0.628%) AND be stationary AND all
non-monetary shocks in band. **Monetary gap:** the payoff — suite-consistent. **Risk:** this is the
moment-of-truth integration; only safe because Phases 1–4 installed every prerequisite.

---

## 6. Payoff and risks

### Success looks like
- **Suite-consistent monetary gap:** 100bp → `yhat_au` ≈ −0.3 to −0.6% (the un-damped object is already −0.628%,
  in the RBA −0.30/−0.75 band), **stationary**, **stable** (`max|eig(T)| ≤ 1`, no behavioural mode at 1).
- **No `sd_gap` wedge:** the only residual is a tiny chain term (ECB-MC's `res_DE_YER`).
- **ECB-faithful architecture:** GDP is the bottom-up Divisia aggregate, the gap is the `100·(GDP − potential)`
  identity, components error-correct in levels to potential-linked targets, govt has a fiscal-financing closure —
  a model the ECB-BASE authors would recognise. Compatible with AU-PAC's existing VAR-prod / backward stance
  (ECB-MC App E runs 0 forward leads, so this needs no MCE jumpers).

### Honest risks
1. **The resonance may relocate, not vanish (R1).** The biggest technical risk: the gap can reappear through the
   SR/belief loadings if the closed component-EC loop's spectral radius ≥ 1. Phase 3 mitigates this *before* the
   flip; the gate's IRF-magnitude + reversion guard catches it if it slips through. Probability of needing
   iteration here: high.
2. **The govt closure may over- or under-crowd.** `b0_g` too low ⇒ G still drifts (gap non-stationary); too high
   ⇒ G over-stabilises and the multiplier collapses (the pre-H2 "output-inert G", +0.03% for +6.7% G). This is a
   genuine calibration/identification problem, not a switch.
3. **Data identification of the new level-ECs.** The export/potential tradables leg (§3.2) and `b0_g` are weakly
   identified on AU data; the business-inv PAC already *rejects* estimation. Some legs will need calibration from
   FR-BDF/ECB-MC priors (consistent with the retired "nothing calibrated" rule).
4. **The trade+NFA showstopper (Phase 4) may still break BK.** Prior block-by-block conversion broke BK precisely
   here (`nfa_gdp` I(2), `n_exp` 5→6). The atomic refactor is the mitigation, but this is where the project is
   most likely to stall — and if it does, the fallback is to keep trade as a stationary-residual contribution
   (today's design) and accept a small residual leak rather than a full level reconstruction.
5. **Belief regen cost.** Phases 2/3/5 each need an `h_pac_*` regen cycle; the *trending-target* regen is known
   BK-infeasible, but this design keeps targets as stationary gaps so the *ordinary* frozen-h refresh suffices.
   Still, budget a regen + re-freeze per state-touching phase.

### Effort estimate (candid)
This is a **structural project**, not a parameter change — comparable to the original industry-split or the
levels-conversion Phases 0–3, and larger because Phase 4 is a known showstopper.
- Phases 0–1 (identity scaffold + govt closure): **~1–2 focused sessions** each, low risk, independently shippable.
- Phases 2–3 (export/potential reconcile + policy/loading bounding + regens): **~2–3 sessions**, medium risk.
- Phase 4 (trade+NFA atomic refactor): **the long pole — multiple sessions**, high risk, may need a fallback.
- Phase 5 (the flip): **~1–2 sessions** once 1–4 hold, but it is the integration moment-of-truth.

**Net:** the design is sound and AU-PAC is already 4/7 of the way there (C/IH/IB/M cointegrate today). The two
mandatory new structures are the **government level-EC closure** and the **export/potential reconciliation**; the
two stability prerequisites are the **strengthened policy rule** and **bounded SR gap-loadings**; the one
genuine showstopper is the **trade+NFA atomic refactor**. Sequenced as above, each phase is gate-testable and the
risky flip (Phase 5) only happens after every prerequisite is in. It is worth doing — it is the project's stated
ultimate goal and it simultaneously cures the monetary muting *and* eliminates the `sd_gap` wedge with one
architectural change — but it should be scoped and resourced as the structural project it is.
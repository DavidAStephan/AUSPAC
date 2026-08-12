# GDP, potential, and the output gap: ECB-MC vs AU-PAC

**Question:** shouldn't the output gap just be `GDP / potential` — an accounting identity? Why does AU-PAC's
gap have a behavioural equation in its own lag?

**Short answer:** ECB-MC (ECB WP 3119) computes the gap exactly that way — as the identity `100·(log GDP −
log potential)`. AU-PAC **inverts the causality**: it models the gap behaviourally and *derives* GDP. That
single architectural choice is the root of both the muted monetary transmission and the `sd_gap` statistical
discrepancy. Source: ecb-mc.pdf Appendix E (German block, pp. 68–77), cross-checked against
`.scratch_refs/ecb_mc_equations.txt`.

---

## 1. Potential output — the SAME in both (Cobb-Douglas production function)

**ECB-MC** (`PRODUCTION` block, p.76):
```
log(DE_T_YER) = de_alpha·log(DE_SKFR)              ← capital (share α), SKFR = perpetual-inventory stock
              + (1−de_alpha)·log(DE_T_PRO)          ← trend TFP
              + (1−de_alpha)·log(DE_T_R_LFP)/100    ← trend participation
              + log(DE_WAP)                         ← working-age population
              + log(1−DE_T_R_LUN/100)               ← trend (1 − NAIRU)
              + DE_EPS_L_DE_T_YER                    ← persistent residual (AR 0.9782)
```
**AU-PAC** (`au_pac.mod:2228`, growth form):
```
dln_y_star_nm = g_y + alpha_nm·dln_k_nm + (1−alpha_nm)·dln_n_star_bar + dln_tfp     (alpha_nm = 0.35)
```
Both are a Cobb-Douglas supply trend (capital share α, labour/TFP the rest). No material difference.

---

## 2. GDP and the output gap — the causal direction is INVERTED

| | **ECB-MC** | **AU-PAC** |
|---|---|---|
| **GDP** | **PRIMITIVE** — the expenditure aggregate (Divisia/chain sum of demand-component growth): `Δlog(DE_YER) = Σ wᵢ·Δlog(componentᵢ)` (p.69) | **DERIVED** — `ln_Q = ln_QN + yhat_au` (potential + gap), `au_pac.mod:2371` |
| **Output gap** | **DERIVED (the accounting identity):** `DE_G_YER = 100·(log DE_YER − log DE_T_YER)` (p.70) | **PRIMITIVE (behavioural):** `yhat_nm = rho_ynm·yhat_nm(-1) + yhat_dom`, `au_pac.mod:2007` |

**ECB-MC** (`CLOSURE`, p.69) — GDP is built bottom-up from the components:
```
Δlog(DE_YER) = de_yer_de_hh_cor·Δlog(HH_COR)   ← household consumption
             + de_yer_de_go_cor·Δlog(GO_COR)   ← govt consumption
             + de_yer_de_bu_itr·Δlog(BU_ITR)   ← business investment
             + de_yer_de_hh_ihr·Δlog(HH_IHR)   ← housing investment
             + de_yer_de_go_itr·Δlog(GO_ITR)   ← govt investment
             + de_yer_de_xtr·Δlog(XTR) − de_yer_de_mtr·Δlog(MTR)   ← exports / imports
             + de_yer_de_sivr_l{1,2}·Δlog(SIVR)                    ← stockbuilding
             + res_DE_YER                                          ← small chain residual
DE_G_YER = 100·(log(DE_YER) − log(DE_T_YER)) + res_DE_G_YER        ← gap = GDP − potential (IDENTITY)
```
So: **components → GDP (aggregate) → gap (= GDP − potential, a residual).** The gap is, literally,
`100·(log GDP − log potential)`. Exactly the intuition.

**AU-PAC** — the gap is the behavioural object and GDP is the leftover:
```
yhat_dom = w_c·(dln_c−g_c) + w_ib·(dln_ib−g_ib) + … − w_m·(dln_m−g_m) + Δiv_gap    (:2988, the expenditure flow)
yhat_nm  = rho_ynm·yhat_nm(-1) + (yhat_dom − w_ib·w_ib_m·dln_ib_m + eps_q)          (:2007, rho_ynm = 0.30)
ln_Q     = ln_QN + yhat_au                                                          (:2371, GDP derived)
```
So: **components → yhat_dom → gap (behavioural AR) → GDP (= potential + gap, a residual).**

---

## 3. Three consequences of the inversion

1. **ECB-MC has no free "gap-persistence" parameter; AU-PAC does.** Because ECB-MC's gap *is* GDP−potential,
   its dynamics are inherited entirely from the components' own PAC/error-correction behaviour and from
   potential — nothing to mis-set. AU-PAC inserts an extra behavioural layer (`rho_ynm`) between the demand
   flow and GDP, and 0.30 is the value that mutes the monetary response (see `MONETARY_MUTING_AUDIT.md`).

2. **ECB-MC has no statistical-discrepancy wedge; AU-PAC needs one.** AU-PAC actually *computes* the
   ECB-MC-style object — `yhat_E = yhat_E(-1) + yhat_dom` (`:3010`), a PURE accumulator of demand = the
   expenditure-side gap — but does NOT use it for GDP. It uses the *damped* `yhat_au`, and the difference
   `yhat_E − yhat_au` is `sd_gap` (the "statistical-discrepancy gap"). ECB-MC's `res_DE_YER` is a tiny
   chain-aggregation residual; AU-PAC's `sd_gap` is a *structural* wedge created by the damping.

3. **The muting and the wedge are the same single choice.** AU-PAC's gap *used* to be a pure accumulator
   (`yhat_au = yhat_au(-1) + yhat_dom`, coefficient 1.0; comment at `:2992`). **At `rho_ynm = 1.0`, AU-PAC's
   `yhat_au` ≈ `yhat_E`, and AU-PAC ≈ ECB-MC** (gap = cumulative-demand − potential, no wedge). The path-B
   cure damped it to 0.30, which simultaneously mutes the monetary gap *and* opens the `sd_gap` wedge.

---

## 4. Why AU-PAC departed from the ECB-MC design

The two models enforce gap-*stationarity* differently:
- **ECB-MC** gets it for free: GDP is the component aggregate, the components error-correct to targets, so
  `GDP − potential` cointegrates and reverts. Stationarity is **inherited from the mean-reverting components**.
- **AU-PAC** builds the gap as `cumsum(yhat_dom)`, which is stationary only if the de-drifted component
  growth sums to zero in the long run. It didn't — some shocks drove a persistent `yhat_dom`, so the pure
  accumulator drifted/resonated (the non-monetary blow-up). `rho_ynm < 1` is a **patch** to force
  mean-reversion that ECB-MC doesn't need — and `0.30` over-corrects.

**Implication:** the ECB-faithful fix is not merely "raise `rho_ynm`." It is to recognise that ECB-MC (and
the FR-BDF family AU-PAC descends from) get the gap as `GDP − potential` with GDP built bottom-up from
components, and to close gap-stationarity through *better-behaved components* so the accumulator needs no
heavy damping. Whether that is feasible now is the `yhat_E` test below.

---

## 5. Empirical test of `yhat_E` (the un-damped ECB-MC-style gap) — RESULTS

Run: `dynare/test_yhat_E.m` (→ `test_yhat_E_report.txt`). REGIME=0, T/R propagation.

### (A) The wedge — how much demand the `rho_ynm=0.30` damping discards (100bp monetary)
| object | value | meaning |
|---|---|---|
| `yhat_au` (live, damped gap) | **−0.081%** | what GDP "sees" |
| `yhat_E` (pure cumulative-demand accumulator = ECB-MC-style gap) | **−0.628%** | what the expenditure side implies |
| `sd_gap` (the wedge) | ~−0.55% | dumped into the statistical discrepancy |

The damping discards **~88% of the demand-driven gap** into `sd_gap`. The production gap registers only ~13%
of the cumulative-demand response — and note `−0.628%` is itself squarely in the RBA suite (−0.30 to −0.75).

### (B) Is the un-damped accumulator stationary? NO for persistent demand shocks
`yhat_E` reverts for *transitory* shocks (monetary → −0.01% @Q400, commodity → +0.01%, foreign → −0.00%) but
**drifts to a permanent offset** for the *persistent* demand shocks: govt **+0.14% (permanent)**, world-demand
**+0.085% (permanent)**. The components do not fully offset, so the ECB-MC-style un-damped gap would be
**non-stationary** for those shocks. *(Caveat: `eps_q` AU-demand enters `yhat_nm` directly, bypassing
`yhat_dom`, so `yhat_E` understates it — not a clean comparison for that one shock.)*

### (C) Could AU-PAC run the ECB-MC design (`rho_ynm=1.0`, pure accumulator)? NO — it is explosive
| `rho_ynm` | max\|eig(T)\| | monetary `yhat_au` | full gate |
|---|---|---|---|
| 0.30 (live) | 1.000 | −0.081% | PASS |
| 0.6959 (belief, the audit's pick) | 1.000 | −0.137% | PASS |
| 0.95 | 1.000 | −0.333% (suite-consistent) | **FAIL** — commodity `yhat_au` +2.44% out of band |
| **1.00 (the ECB-MC pure accumulator)** | **1.0146 (EXPLOSIVE)** | −275% (drifts) | **FAIL** — catastrophic |

At `rho_ynm=1.0` the demand→gap feedback loop has an **explosive root (1.0146)** — the original blow-up
returns even post-cure. There is a **stability ceiling** between 0.6959 (passes) and 0.95 (commodity breaks);
a suite-consistent monetary magnitude (≈−0.30+) needs `rho_ynm ≈ 0.85–0.95`, which re-breaks the commodity shock.

## 6. Verdict

1. **The `rho_ynm` damping is LOAD-BEARING, not merely an over-correction.** AU-PAC's gap-as-growth-accumulator-
   with-feedback genuinely goes unstable without it (`rho_ynm=1.0` → max|eig| 1.0146; `yhat_E` drifts for
   persistent shocks) — unlike ECB-MC's gap-as-levels-residual, which inherits stationarity from error-correcting
   components. So the earlier audit framing ("restore to the belief 0.6959 — nearly free") is *directionally*
   right (0.6959 passes and roughly doubles the gap) but the cleaner ECB-MC design is genuinely not available
   as a drop-in.
2. **But 0.30 sits far below the stability ceiling**, discarding ~88% of the demand signal into `sd_gap`. Raising
   `rho_ynm` toward the ceiling (0.6959 → 0.85) recovers much of the muting at the cost of the commodity-shock
   band — a genuine tradeoff to be made consciously, not a free lunch.
3. **A suite-consistent, stationary monetary gap is NOT reachable by tuning `rho_ynm`** (the ceiling blocks it).
   It requires re-architecting the gap toward the ECB-MC design — components error-correcting **in levels**, gap =
   `GDP − potential` as a residual — so stationarity is *structural* and there is no resonant feedback loop to
   damp. That is the ECB-faithful direction, and it is a structural project, not a parameter change.

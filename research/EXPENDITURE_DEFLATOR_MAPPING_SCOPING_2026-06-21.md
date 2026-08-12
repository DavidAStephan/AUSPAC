# Should the other expenditure deflators get the mechanical I-O treatment? — scoping

**Question.** Having rebuilt the consumption deflator `pi_c` into a mechanical I-O-grounded identity, should the
other expenditure deflators (business investment `pi_ib`, housing investment `pi_ih`, exports `pi_x`) get the
same treatment?

**Verdict: NO — do not mechanize them.** The CPI mechanization was a *special case* justified by factors that
don't apply to the investment/export deflators, and the volatility cost would be worse. There is one selective,
low-risk *grounding* opportunity (re-ground `omega_pib` with I-O), but it keeps the slow ECM.

---

## 1. The deflators and their current structure

All the demand-side deflators already share the FR-BDF Eq 79/80 form: a slow ECM toward a domestic-VA + import
composite target. (This is what the old `pi_c` was before mechanization.)

| deflator | structure | ECM target | import weight | source |
|---|---|---|---|---|
| `pi_c` (consumption) | **NOW MECHANICAL** (2026-06-21) | composite identity | `omega_pc=0.216` | ABS I-O |
| `pi_ib` (business inv.) | slow ECM | `p_IB_star = omega_pib·pQ_nm + (1−omega_pib)·p_M` | 1−0.72 = **0.28** | wp1044 borrow |
| `pi_ih` (housing inv.) | slow ECM | `p_IH_star = omega_pih·pQ_nm + (1−omega_pih)·p_M` | 1−0.9626 = **0.04** | AU est. (t=107) |
| `pi_x` (exports) | slow ECM | `p_X_star = w_px_va·pQ_nm + (1−w_px_va)·oil_AUD` | commodity, not import | — |
| `pi_m_ne/pi_m_e` | slow ECM | world-price + FX | — | source price, not a target |
| `pi_g` (govt/public) | cost-plus on public wages | — | — | source VA price |

So the ECM *targets* are already the right composite form; the only open questions are the *weights* and
whether to switch to *full pass-through* (mechanize).

## 2. ABS 5209 I-O import content + domestic-VA composition (per final-demand category)

(`data/decompose_finaldemand_domestic.py`)

| category | import content | %non-mining-market | %non-market-public | %mining |
|---|---|---|---|---|
| **Business investment** | **0.322** | 93.5 | 2.0 | 2.9 |
| **Housing investment** | 0.180 | 94.7 | 1.8 | 2.5 |
| Consumption (HFCE) | 0.216 | 84.8 | 15.2 | — |
| Exports | 0.103 | 41.4 | 3.6 | **49.6** |
| Govt consumption | 0.091 | 33.6 | **65.2** | 0.7 |

Two facts that drive the recommendation:
- **Business investment is the most import-intensive category (0.322)** — a mechanical full-pass-through `pi_ib`
  would be the *most FX-volatile deflator by far* (worse than the CPI's already-elevated 1.35× volatility).
- **Investment is ~94% non-mining-market** on the domestic side (machinery, construction) — so unlike
  consumption (15% non-market-public), it needs no level-2 sector split; the domestic leg is just `pQ_level_nm`,
  which the ECM targets already use. The level-2 refinement was consumption-specific.

## 3. Why CPI was special — and the others aren't

| factor | CPI `pi_c` | `pi_ib` / `pi_ih` / `pi_x` |
|---|---|---|
| Feeds the **monetary policy rule**? | YES (Taylor rule targets `pi_au_gap`) | No |
| Headline cross-model comparison issue? | YES (flattest CPI of all peers) | No measured peer gap |
| ECB-construction precedent for mechanizing? | YES (HICP = mechanical (1−ω)·py+ω·pm) | No — family uses slow ECM for *all* expenditure deflators |
| Volatility cost of mechanizing | elevated (1.35×, import 0.216) | **worse** (`pi_ib` import 0.322) |
| Feedback channel | high-frequency, policy-critical | low-frequency relative-price / user-cost |

The investment deflators *do* feed back — `pi_ib` enters the user cost of capital (`uc_k = … − (pi_ib − piQ_dom)`,
au_pac.mod:2492) and `pi_ih` enters housing-investment demand (relative price `p_IH − p_C`, :1857) — but via
*relative prices at lower frequency*, where slow (sticky) adjustment is realistic, and where the user cost's
*rate* component (`wacc`) carries the responsive part regardless. Mechanizing would inject FX/import volatility
into the capital user cost — undesirable.

Crucially, mechanizing `pi_c` was already a *departure* from the FR-BDF/ECB family (which models every
expenditure deflator as a slow PAC-EC). Rolling it out to investment/exports would compound that departure for
blocks that lack CPI's justification.

## 4. The one selective opportunity — ground `omega_pib` (keep the ECM)

The ECM *targets* can be re-grounded with I-O import content **without** mechanizing — same grounding benefit, no
volatility cost:
- **`omega_pib`**: currently 0.72 VA / **0.28 import** (a *wp1044 borrow*). ABS I-O says **0.322 import**. Re-ground
  to ≈ 0.68 VA / 0.32 import — modest, defensible, replaces a borrow with AU data, keeps the slow ECM. ✅ worth doing.
- **`omega_pih`**: currently **0.04 import**, but **AU-estimated at t=107**. I-O says 0.18 *cost* content. The gap is
  the classic incomplete pass-through (imported materials are absorbed; housing-inv *prices* co-move ~96% with
  domestic VA). Do **not** override a significant estimate with the cost share. ❌ leave as-is.
- **`w_px_va`** (exports): commodity-special (50% mining domestic VA + world-price), not an import-content question.
  Leave as-is. ❌

## 5. Recommendation

1. **Do not mechanize `pi_ib`, `pi_ih`, `pi_x`** — keep the estimated/calibrated slow ECMs (FR-BDF-faithful, avoids
   the worse volatility, no policy motivation). The CPI mechanization stands as a deliberate special case.
2. **Optionally re-ground `omega_pib`** 0.28 → 0.322 import (ABS I-O), keeping the ECM. Low-risk grounding win.
3. **No level-2 sector split for investment** — it is ~94% non-mining-market; the domestic leg `pQ_level_nm` is
   already correct (the level-2 market/public split was a consumption-specific feature).
4. Keep the I-O scripts (`decompose_hfce_domestic.py`, `decompose_finaldemand_domestic.py`) as the grounding
   reference for any future deflator-weight revisions.

### Sources
- AUSPAC: `dynare/au_pac.mod` (pi_ib :2762, pi_ih :2766, pi_x :2777, p_IB_star :1974, p_IH_star :1981, uc_k :2492,
  omega_pib :1234, omega_pih :1241).
- I-O: `data/decompose_finaldemand_domestic.py` (ABS 5209 final-demand import content + sector composition).

# "Total productivity +1% → GDP +1%" — the cross-sector overshoot, scoped

*2026-06-23. Requirement: a uniform 1% productivity increase across the economy must raise real GDP by exactly 1% in the long run. After the market-sector fixes (`ln_QN_nm` now +1.00) and the new non-market TFP + global shock, a `eps_gprod` global +1% gives **GDP +1.19** — an overshoot. This scopes WHY, sector by sector, with a deep dive on non-market. The overshoot is the SAME supply/demand-conflation bug class already fixed in the market sector, now spread across mining, non-market, dwellings (plus mining attenuation and a missing ag term). On branch `feat-tfp-potential-fix` (uncommitted). Lines = `dynare/au_pac.mod` on that branch.*

---

## 0. TL;DR

- A global +1% productivity shock should give **GDP +1.00**; it gives **+1.19**.
- **It is not one bug — it is five sector-specific deviations from +1**, which currently net to +0.19 (two undershoots partly offset three overshoots):

| sector | weight | response | target | deviation | cause |
|---|---|---|---|---|---|
| non-mining-market | 0.604 | +1.11 | +1.00 | **+0.11** | export-capacity (foreign-demand leg of the global shock) |
| mining | 0.118 | +0.51 | +1.00 | **−0.49** | TFP attenuated by `kappa_qk_m` (decreasing-returns coeff wrongly applied to TFP) |
| **non-market** | 0.185 | **+1.86** | +1.00 | **+0.86** | **govt-cost-scaling DOUBLE-COUNT** (own productivity + govt spending scaling with the bigger economy) |
| dwellings | 0.093 | +1.43 | +1.00 | **+0.43** | potential rides ACTUAL housing investment (demand), not a trend stock |
| agriculture | 0.041 | ~0 | +1.00 | **−1.00** | no productivity term at all |

- **Unifying root cause:** sector potentials mix SUPPLY (productivity, trend inputs) with DEMAND (govt spending, housing/mining investment) — the exact contamination class fixed in the market sector (cyclical capital + output-inverted labour). A clean potential must respond +1 to its own productivity and be insulated from demand feedbacks; then GDP = Σ wᵢ·1 = 1.00.
- The biggest single piece is **non-market (+0.86 weighted ≈ the whole overshoot)** — and it overlaps a *previously-flagged* known issue ("govt→nmk `w_nm_g=0.886` over-attribution", MEMORY).

---

## 1. The requirement, precisely

GDP = Σ wᵢ·ln_QN_i (VA-weighted sum of sector potentials; the gap closes in the LR so actual tracks potential). A **uniform** productivity shock raises *every producing sector's* TFP by 1%. With each sector's potential responding +1 to its own productivity and **nothing else moving** (trend inputs fixed, no demand feedback), each ln_QN_i → +1, so GDP = Σ wᵢ·1 = **1.00**. Every deviation below is a sector whose potential responds to something OTHER than its own productivity.

---

## 2. Deep dive — NON-MARKET (+1.86, the dominant overshoot)

**The two equations** ([:2010] growth, [:2081] level):
```
dln_y_star_nmk = g_y + theta_g_nmk·(dln_g − g_g) + kappa_qk_g·dln_k_g(-1) + nmk_trend + eps_y_nmk + dln_tfp_nmk
ln_QN_nmk      = theta_g_nmk·ln_G + kappa_qk_g·ln_K_g(-1) + ln_nmk_resid + (1−θ−κ)·ln_pot_trend + κ·g_y + ln_tfp_nmk
```
with `theta_g_nmk = w_nm_g·w_gc / w_qn_nmk ≈ 0.886·0.20/0.1849 ≈ 0.96`.

**The govt-scaling loop.** `ln_G` (real govt consumption) error-corrects to `ln_QN_g_target`, which tracks aggregate potential ([:2675-2677], `g_hat = ln_QN`). So a rise in aggregate potential `A` lifts govt spending ~`A`, and non-market VA loads it at `theta_g_nmk ≈ 0.96·A`. That is a *fixed point*: non-market is in `A`, and `A` feeds back into non-market through govt. Solving the LR system (weights + `theta_g_nmk`):
```
nmk = 1 (own productivity) + theta_g_nmk·A
A   = 0.604·1.11 + 0.118·0.51 + 0.185·nmk + 0.093·1.43 + 0.041·0
⇒ A ≈ 1.2,  nmk ≈ 1 + 0.96·0.9 ≈ 1.86   ✓ (matches the IRF)
```

**Why this is a DOUBLE-COUNT.** Non-market VA now rises from *two* channels that are different measurement conventions of the same thing:
- **Measured-at-cost** (`theta_g_nmk·ln_G`): non-market output = real govt inputs; when GDP is 1% higher, govt buys ~1% more inputs, so non-market output rises ~`theta_g_nmk`·(GDP gain). This is the *original* (Baumol) treatment — productivity does NOT show up, only input volume.
- **Measured-at-output** (`ln_tfp_nmk`, just added): non-market output = productivity·inputs; a 1% productivity gain raises output 1%.
Having BOTH means a uniform productivity gain raises non-market output by `1 + theta_g_nmk·A ≈ 1.86`: once because its workers are more productive, and again because the richer economy funds more govt inputs. The `theta_g_nmk·dln_g` leg is demand (govt *budget*) leaking into a supply object.

**This overlaps a known defect.** The govt→non-market loading `w_nm_g=0.886` is already flagged in MEMORY as an "over-attribution bug (not fixed)" — the non-market VA over-attributes to the govt own-production slice. The productivity overshoot makes that latent over-attribution bite.

**Fix options (non-market):**
- **(N1) Make non-market output-based, and demote the cost-scaling to *input volume net of productivity*.** Non-market VA = productivity·(input volume). For a *productivity* shock, output rises +1 (not +1.86) because inputs (govt real spending per unit output) need not rise. Concretely: the `theta_g_nmk·dln_g` leg should respond to the *demand/volume* component of govt spending, not to the productivity-driven part of potential — e.g. load it on `(dln_g − dln_tfp_nmk)` or on a govt *real-services* measure that already nets productivity. Then a uniform productivity shock → non-market +1.
- **(N2) Drop the govt-cost-scaling from POTENTIAL entirely** (keep it for actual/reporting), making non-market potential = trend inputs + `ln_tfp_nmk` (pure supply). Cleanest "supply potential", but changes how govt-spending shocks move non-market potential (IRF-moving for fiscal).
- **(N3) Accept +1.86** as "govt genuinely scales with a richer economy" — but this is the double-count, and it breaks 1:1, so **not recommended**.

Recommended: **N1** (output-based with productivity-netted cost-scaling) — it fixes both the overshoot and the long-standing `w_nm_g` over-attribution.

---

## 3. The other four sectors

**Mining (+0.51, UNDERSHOOT)** — [:1980]:
```
dln_y_star_m = g_qm + kappa_qk_m·( Σ w_ttbⱼ·dln_k_m(-j)  +  dln_tfp ) − dep_m
```
`dln_tfp` sits *inside* the `kappa_qk_m=0.51` bracket — the **decreasing-returns-to-mining-capital** coefficient is wrongly applied to **TFP** too. A productivity gain should raise mining VA 1:1 (Hicks), not 0.51. **Fix (M1):** move TFP out of the `kappa_qk_m` bracket — `... + kappa_qk_m·(Σ TTB capital) + dln_tfp_m − dep_m`, with `dln_tfp_m` the mining productivity loaded at +1. (And give mining its own productivity object rather than sharing the market `dln_tfp`, so a mining-specific shock is possible.)

**Dwellings (+1.43, OVERSHOOT)** — [:2028/2114/2128]:
```
ln_QN_dw = kappa_qh·ln_K_dw(-1) + (1−kappa_qh)·ln_pot_trend + kappa_qh·g_y      (kappa_qh=0.95)
dln_k_dw  = PIM off  dln_ih  (ACTUAL housing investment)
```
Dwellings potential rides the **actual housing-capital stock**, which is driven by **actual (cyclical/demand) housing investment** — identical to the market-sector capital contamination just fixed. A richer economy → housing-investment boom → dwelling capital → dwellings "potential" +1.43. **Fix (D1):** feed dwellings potential a *trend* dwelling stock (decouple from cyclical `dln_ih`), as done for the market CES (`ln_pot_trend`). Dwellings has no own TFP (housing services ∝ stock), so post-fix it would rise only via the trend stock's slow scaling with the economy (~+1 in the very long run, not +1.43). **Decision:** does "total productivity" include dwellings? Housing services productivity is non-standard; the defensible target is dwellings → +1 *slowly* via the stock, or treat dwellings as productivity-neutral (then GDP target excludes its 9.3%).

**Agriculture (~0, UNDERSHOOT)** — [:2100]: `dln_y_star_ag = g_y + eps_y_ag`. Only a weather shock; **no productivity term**. **Fix (A1):** add an ag productivity object (mirror `ln_tfp`) at +1, so farming productivity participates in a total-productivity shock.

**Non-mining-market (+1.11)** — already +1.00 for a *domestic* productivity shock; the +0.11 is the **export-capacity leg** (`kappa_xq·(dln_wdr−g_world)`) responding to the global shock's foreign-demand component. This is arguably legitimate (foreign being more productive raises demand for our exports), i.e. a real terms-of-trade/volume gain on top of domestic productivity — **not a bug**, but it means the *global* shock's domestic-output elasticity exceeds the *domestic-only* one. For a pure "domestic total productivity" test, drop the foreign leg and nm = +1.

---

## 4. The unifying root cause + fix architecture

**Root cause (one sentence):** every sector's potential is contaminated by a DEMAND object — non-market by govt *spending*, dwellings by housing *investment*, market by cyclical *capital* (fixed) — and two sectors (mining attenuation, ag missing) don't pass their own productivity through at +1. Potential is a SUPPLY aggregate; it must depend only on productivity + trend inputs.

**Target architecture** — each sector potential:
```
ln_QN_i = (trend capital_i)·α_i + (trend labour_i)·(1−α_i) + ln_tfp_i          (+1 to its own productivity)
```
with trend inputs insulated from cyclical/demand investment & spending. Then a uniform `eps_gprod` raising every `ln_tfp_i` by 1% gives each ln_QN_i → +1, and **GDP = Σ wᵢ = 1.00 exactly**. Two clean ways to deliver it:

- **Approach A — per-sector surgical** (faithful, ~5 edits): N1 (non-market output-based, productivity-netted cost-scaling) + M1 (mining TFP at +1, own object) + D1 (dwellings trend stock) + A1 (ag productivity) + keep nm. Each sector then responds +1; `eps_gprod` drives all `ln_tfp_i`. Most structural; each edit is IRF-moving for that sector's demand shocks and needs the 3-regime gate + the `ln_QN_recon == ln_QN` identity re-checked.
- **Approach B — aggregate productivity object** (simpler, cruder): a single `ln_tfp_agg` entering each sector potential additively at +1 (bypassing the contaminated sector channels for the productivity response only). Guarantees GDP +1.00 by construction, but is less faithful to the sector decomposition and leaves the per-sector contaminations (govt-scaling, housing-investment) in place for *other* shocks.

**Recommendation:** Approach A — it removes the contaminations (which also distort non-productivity IRFs), fixes the known `w_nm_g` over-attribution, and makes the sector decomposition coherent. It is bigger than the market-sector fix (touches mining, non-market, dwellings, ag) and should be its own branch with full re-validation.

---

## 5. Decision points for the user

1. **Dwellings & ag — do they carry productivity?** For GDP to hit exactly 1:1, all 100% of VA must respond +1. Ag: yes, add a TFP term (farming productivity is real). Dwellings (9.3%, housing services ∝ stock): productivity is non-standard — either (i) let it rise +1 slowly via the trend stock, or (ii) treat it as productivity-neutral and accept the "total productivity" target = 90.7% of GDP (GDP +0.91 for a 1% shock excluding housing). **This is the main judgment call.**
2. **Mining un-attenuation** — confirm TFP should pass at +1 (separating it from the `kappa_qk_m` capital decreasing-returns). Yes, economically (Hicks TFP is 1:1).
3. **Global vs domestic test** — keep the foreign-demand leg in `eps_gprod` (global, nm +1.11) or define a domestic-only total-productivity shock (nm +1.00)? Both are useful; the *domestic* one is the clean "1% productivity → 1% GDP" test, the *global* one adds the terms-of-trade export gain.
4. **Scope now or later** — Approach A is a supply-side rework (~5 sector edits + re-gate + moment checks). It re-unblocks a clean global-productivity scenario and completes the coherence programme, but it is not a one-liner.

---

## 6. Bottom line

The +1.19 overshoot is **five sector deviations**, dominated by the **non-market govt-cost-scaling double-count (+0.86)** — non-market VA rises both from its new output-based productivity and from govt spending scaling with the richer economy (the same demand-into-potential leak fixed in the market sector, and the known `w_nm_g` over-attribution). Mining *under*-shoots (TFP wrongly attenuated by the capital decreasing-returns coefficient) and ag contributes nothing (no TFP term), partly masking the overshoot. The clean fix is to make every sector's potential a pure supply object that passes its own productivity through at +1 and is insulated from demand — then `Σ wᵢ·1 = 1.00` by construction. Recommended: per-sector Approach A, on its own branch, after the user settles the dwellings/ag productivity question (§5.1).

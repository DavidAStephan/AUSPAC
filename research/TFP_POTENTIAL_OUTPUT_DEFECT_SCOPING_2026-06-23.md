# TFP → potential output is WRONG-SIGNED — defect scoping

*2026-06-23. A permanent labour-augmenting TFP **level** increase must, in any coherent macro model, raise the level of potential output (and, in the long run, actual GDP) — for the non-mining-market sector, ~1:1. AUSPAC does the opposite: a permanent +1 TFP rise **lowers** GDP by ≈0.13 in the long run. This scopes the defect: what's broken, the exact mechanism, why, and the fix options. Verified against `dynare/au_pac.mod` HEAD `b540ca3`.*

---

## 0. TL;DR

- **The defect:** non-mining-market potential output `ln_QN_nm` responds **−0.27** to a permanent unit increase in its own TFP (`ln_tfp`); it should respond **+1**. The aggregate potential `ln_QN` responds **−0.13** (should be ≈ +0.60 = the non-mining-market weight); actual GDP `ln_Q` tracks it to **−0.13** in the long run. *Wrong sign, wrong magnitude.*
- **The cause:** the potential-output CES is fed a labour input (`ln_N_eff`) that is built by **inverting the production function from actual output** — so when TFP rises, the construction "infers fewer workers are needed," shrinking the labour input and cancelling (then reversing) TFP's direct effect on potential. The object doing this (`dln_n_star_bar`) is the *correct* trend-EMPLOYMENT formula, but it is wrongly reused as the *potential-output* labour input. A disclosed parameter inconsistency (`alpha_k=0.45 ≠ alpha_nm=0.35`) turns the would-be-zero cancellation into a −0.18 negative.
- **Materiality:** **latent, not active.** The `eps_tfp_LR` shock is tiny (stderr 0.001) and the production IRFs (monetary/fiscal/commodity) never fire it, so the headline results are unaffected. But it makes `eps_tfp_LR` a wrong-signed supply shock (corrupting any shock-decomposition / estimation / supply scenario that uses it) and **blocks any productivity-trend or supply-slowdown analysis** (this is exactly why C1's stochastic-TFP-drift was reverted — it would have inherited this broken channel).
- **The fix is IRF-moving** (it changes the output gap), so it cannot be bit-identical; it needs the full 3-regime re-gate + moment checks. Recommended direction in §6.

---

## 1. The coherence requirement vs what AUSPAC does

**Requirement.** For a CRS production function `Y = K^α (A·N)^{1−α}` (labour-augmenting `A`), a permanent rise in `A` (log `Δa`) raises potential output by `(1−α)·Δa` on impact (K fixed) and, once capital accumulates back to a constant K/Y, by the **full `Δa` (1:1)** in the long run. The non-mining-market TFP object `ln_tfp` is precisely this sector's productivity, so `ln_QN_nm` should rise ~1:1 with `ln_tfp`.

**What AUSPAC does** (`au_pac.mod`):
```
ln_QN_nm = ln_N_eff + CES_intensive(ln_K_nm − ln_N_eff) + ln_tfp + kappa_xq·ln_wdr_dd − kappa_unm·u_star_gap/100   [:2056]
ln_N_eff = ln_N_eff(-1) + (dln_n_star_bar − Δyhat_nonfarm) + g_y                                                    [:2045]
dln_n_star_bar = Δyhat_nonfarm − dln_tfp/(1−alpha_k) − lambda_hyst·sigma_ces·rw_gap + dln_pop_bar                   [:2289]
```
To first order (CES normalized at `k*=1`, the model's own order-1 reading, [:2040]): `ln_QN_nm ≈ alpha_nm·ln_K_nm + (1−alpha_nm)·ln_N_eff + ln_tfp`.

---

## 2. The defect, quantified

`diag` of a permanent `eps_tfp_LR` (RW innovation; `ln_tfp → 0.001` in LR), elasticities = IRF(Q200)/0.001, REGIME=0:

| object | weight | **LR elasticity** | should be |
|---|---|---|---|
| `ln_QN_nm` (non-mining-market) | 0.604 | **−0.27** | **+1** |
| `ln_QN_m` (mining) | 0.118 | +0.51 | + (attenuated) |
| `ln_QN_nmk` (non-market) | 0.185 | −0.09 | ~0 |
| `ln_QN_dw` (dwellings) | 0.093 | −0.14 | ~0 |
| `ln_QN_ag` (agriculture) | 0.041 | ~0 | ~0 |
| **`ln_QN` (aggregate potential)** | | **−0.13** | **≈ +0.60** |
| **`ln_Q` (actual GDP, LR)** | | **−0.13** | tracks potential |

The components reconcile to the aggregate: `0.118·(+0.51) + 0.604·(−0.27) + 0.185·(−0.09) + 0.093·(−0.14) ≈ −0.13` ✓. The non-mining-market −0.27 dominates.

---

## 3. Mechanism — the exact algebra

Three compounding causes; the first is the real defect.

### 3a. The labour-inversion sign error (the core defect)

`dln_n_star_bar` ([:2289], with `lambda_hyst=0`) is the **inverted production function for trend EMPLOYMENT**:
> trend employment growth = (output growth) − (labour-productivity growth) + (population growth),
> i.e. `dln_n_star_bar = Δyhat_nonfarm − dln_tfp/(1−alpha_k) + dln_pop_bar`, where `dln_prod = dln_tfp/(1−alpha_k)`.

This is **correct for trend employment** (it feeds `ln_N_star`, [:2181], the labour block — given output, higher productivity means fewer bodies needed). The bug is that the **same object is reused as the potential-output CES labour input**:
```
ln_N_eff increment = (dln_n_star_bar − Δyhat_nonfarm) = −dln_tfp/(1−alpha_k) + dln_pop_bar
```
The `Δyhat_nonfarm` cancels, leaving `ln_N_eff` to **fall by `ln_tfp/(1−alpha_k)`** when TFP rises. So the CES "effective labour" input moves the *wrong way*: a productivity increase *reduces* the labour input fed to the production function, which produces *less* potential output — directly opposing the `+ln_tfp` Hicks term tacked on at [:2056].

Net first-order TFP coefficient on `dln_y_star_nm` ([:1989], substituting `dln_n_star_bar`):
```
∂(dln_y_star_nm)/∂(dln_tfp) = 1 − (1−alpha_nm)/(1−alpha_k)
```
With consistent shares (`alpha_k=alpha_nm`) this is **exactly 0** — i.e. even "fixed," the construction makes TFP **inert** for potential, because the labour-input shrinkage exactly offsets the direct TFP gain. That is the conceptual heart: **`ln_N_eff` is labelled "effective labour" but is constructed as output-inverted bodies, which embeds −productivity; adding `+ln_tfp` on top cannot recover more than zero.**

### 3b. The `alpha_k ≠ alpha_nm` inconsistency (turns 0 into −0.18)

`alpha_k=0.45` (the gross BGP capital-share used in `dln_prod = dln_tfp/(1−alpha_k)`) is **disclosed-inconsistent** with the CES capital share `alpha_nm=0.35` ([:1074] "inconsistent with CES alpha_nm=0.35; disclosed, not unified"). Plugging in:
```
1 − (1−0.35)/(1−0.45) = 1 − 0.65/0.55 = 1 − 1.182 = −0.18.
```
So the inconsistency converts the "inert (0)" cancellation into an active **−0.18 wrong-signed** response. (GE + CES curvature + a small negative capital response push the observed LR to −0.27.)

### 3c. No capital accumulation (blocks the 1:1 long-run)

Even with the sign fixed, reaching the **1:1** long run requires capital to accumulate (restoring K/Y). But non-mining capital is `dln_k_nm = (dln_k − w_ib_m·dln_k_m)/(1−w_ib_m)` ([:1987]) with `dln_k` a PIM off investment growth `dln_ib` ([:1936]) — **investment does not respond to the TFP shock** (the cyclical investment block keys off output/user-cost, which a supply shock barely moves; `ln_K_nm` is ~flat to `eps_tfp_LR`). So the model has **no mechanism to raise the capital stock when TFP rises**, capping any correct response at the impact `(1−alpha)` level rather than the full 1:1.

### 3d. Minor-sector leakage + mining's accidental right sign

- **Non-market (−0.09) and dwellings (−0.14)** carry a slight wrong-signed response although their potential laws ([:1993], dwellings) contain **no TFP term** — small GE leakage through shared trend/de-drift accounting; second-order vs the nm defect but worth eliminating.
- **Mining (+0.51)** is right-signed: `dln_y_star_m = g_qm + kappa_qk_m·(TTB-capital + dln_tfp) − dep_m` ([:1980]) loads `dln_tfp` with `+kappa_qk_m=0.51` (capital-augmenting, decreasing-returns-attenuated). So mining is correct-signed but attenuated — and is in fact the **only** sector where TFP raises potential. (Conceptually it is the non-mining-market TFP object leaking into mining; a clean rebuild would give mining its own productivity term.)

---

## 4. Root cause in one sentence

**`dln_n_star_bar` serves two incompatible roles:** it is the right formula for trend *employment* (output-inverted bodies) but the wrong input for potential *output* (which needs an exogenous trend-labour input that does **not** shrink with productivity). Feeding the output-inversion into the potential CES makes potential output partly a function of actual output and makes TFP cancel itself.

---

## 5. What "correct" looks like

A coherent potential block builds potential **forward** from exogenous trend inputs, not by inverting actual output:
```
ln_N_trend  = exogenous trend labour  = pop (dln_pop_bar) × participation (lfp trend) × hours (h trend) × (1 − NAIRU)
ln_QN_nm    = alpha_nm·ln_K_trend + (1−alpha_nm)·ln_N_trend + ln_tfp            (Hicks form; +1 TFP impact, K fixed)
ln_K_trend  : accumulates toward the desired capital stost K* = f(MPK, TFP)      (gives the 1:1 long run)
yhat_au     = ln_Q − ln_QN                                                       (gap = actual − potential, unchanged)
```
The output-inversion (`dln_n_star_bar`) stays **only** in the employment block (`ln_N_star`), where it belongs.

---

## 6. Fix options

| # | Option | What | TFP→potential | Cost / risk |
|---|---|---|---|---|
| **A** | **Decouple the potential CES labour input** | Feed `ln_QN_nm` a genuinely exogenous trend-labour level (built from `dln_pop_bar` + the existing `lfp_gap`/`h_star`/`u_star` trend objects), **not** the output-inverted `ln_N_eff`. Keep `dln_n_star_bar` for the employment block only. | → **+1** (impact `(1−α)`, more with A-C capital) | **IRF-moving** (changes the output gap); full 3-regime re-gate + moments; must preserve g_y BGP + SS=0 gaps. The *right* fix. |
| **B** | **Unify `alpha_k = alpha_nm`** | Set `alpha_k=0.35`. | → **0** (inert) | Cheap, removes the wrong *sign* but leaves TFP inert — **not a real fix** alone; only meaningful bundled with A. |
| **C** | **Surgical net-coefficient correction** | Add `+chi·dln_tfp` to `dln_y_star_nm` (and the `ln_QN_nm` level) so the net coefficient is `+1` instead of `−0.18`, leaving the rest of the block untouched. | → **+1** (impact) | Smallest diff; still IRF-moving; **ad hoc** (papers over the conflation rather than fixing it) and doesn't address 3c/3d. A pragmatic interim. |
| **D** | **Rebuild the potential block** (the §5 forward construction, incl. capital accumulation toward K\*) | Full coherent supply side. | → **+1** LR, with proper K dynamics | Largest; touches the CES, capital, employment trend, de-drift; effectively a supply-side re-architecture. Most faithful, biggest validation surface. |

**Architecture constraints (all options):**
- **Gap model / BK.** Potential is I(1); any change must keep the de-drift machinery (`ln_QN = ln_QN(-1)+dln_y_star`, SS=g_y) and SS=0 gaps intact, and re-clear `gate_all_regimes.sh` (3 regimes) — the fix is *not* bit-identical by construction (it moves the output gap).
- **BGP preservation.** The deterministic `g_y` anchor and `g_qnm` offset ([:1339], which pins aggregate `dln_y_star` to `g_y`) must be preserved so the trend growth is unchanged; only the *response to TFP deviations* changes.
- **The order-1 bit-identity claim** ([:2040]) and the `k*=1` CES normalization need re-deriving under the new labour input.
- **Employment block untouched.** `dln_n_star_bar → ln_N_star` must keep working (it is correct there); only its use *inside the potential block* changes.

---

## 7. Materiality — latent, not active

**Why it does not corrupt the current production results:** the production IRFs (monetary, fiscal, commodity, foreign) never fire `eps_tfp_LR`; potential output in those simulations is dominated by the **deterministic** `g_y` trend, and `g_y` is unchanged by this defect. So the headline numbers — and the just-shipped B1 result — are unaffected.

**Why it nevertheless matters:**
1. **`eps_tfp_LR` is a wrong-signed supply shock.** Any shock-decomposition, historical decomposition, or estimation that activates it attributes a productivity *gain* to an output *loss* — silently corrupting supply-side narratives.
2. **It blocks productivity-trend / supply-slowdown analysis.** This is precisely why C1 (stochastic TFP drift) was built and reverted: the drift faithfully inherited this broken channel, so a "slowdown" scenario moved trend employment, not potential GDP. C1 cannot be revived until this is fixed.
3. **Coherence/credibility.** A reviewer's first supply-side sanity check ("does a TFP rise raise output?") fails. The disclosed `alpha_k≠alpha_nm` note documents *a* symptom but not the deeper conflation.
4. **It interacts with the trend-NAIRU and participation work (W3/W4).** Those add genuine exogenous labour-supply trends — the natural inputs for the §5/Option-A rebuild — so the plumbing for a clean fix partly exists.

---

## 8. Recommendation

- **Option A** (decouple the potential-output labour input from the output-inversion) is the correct, faithful fix and reuses the existing exogenous labour-supply trends (`dln_pop_bar`, `lfp_gap`, `h_star_gap`, `u_star_gap`). Pair it with **B** (`alpha_k=alpha_nm`) so the share is consistent, and address **3c** (let trend capital accumulate toward a TFP-dependent K\*) to reach the true 1:1 long run.
- **Option C** is the cheap interim if a quick coherent sign is wanted before a full rebuild — but it is cosmetic and leaves 3c/3d.
- **Sequencing:** this is a prerequisite for **reviving C1** (the stochastic TFP/productivity-trend), and a natural companion to the W3/W4 labour-supply trends. It is **IRF-moving and user-gated** — it changes the output gap's response to supply shocks (though not the deterministic trend), so it needs the full 3-regime re-gate + `check_moments` and should be scoped as its own branch, not bundled with an unrelated change.
- **Do nothing** is defensible *only* as long as `eps_tfp_LR` stays unused in production and no supply-slowdown / productivity scenario is required — i.e. it can be parked as a documented latent defect, but it should not be called "exogenous potential by design": a wrong-signed TFP response is a bug, not a modelling choice.

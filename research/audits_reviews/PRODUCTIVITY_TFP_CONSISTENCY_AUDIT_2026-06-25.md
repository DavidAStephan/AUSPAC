# Productivity / TFP — consistency audit

**Date:** 2026-06-25 · **File:** `dynare/au_pac.mod`
**Trigger:** is `dln_prod = dln_tfp/(1-alpha_k)` (a Cobb-Douglas relation) consistent with the CES production
function? And how are employment/productivity handled across mining, agriculture, non-market?

---

## 1. How TFP enters production — labour-augmenting CES (consistent)

`ln_tfp` is **labour-augmenting** everywhere in production. The non-mining CES potential ([au_pac.mod:2156](../dynare/au_pac.mod#L2156)):
$$\ln QN_{nm} = (\ln N_{eff} + \ln tfp) + \tfrac{\sigma}{\sigma-1}\log\!\big[\alpha\,e^{\frac{\sigma-1}{\sigma}(\ln K - \ln N_{eff} - \ln tfp)} + (1-\alpha)\big]$$
is exactly CES with effective labour `A·L = exp(ln_N_eff + ln_tfp)`. Algebra checks out (factor `L_eff` out of the
CES → this form). The comment is explicit: *"labour-augmenting TFP → effective labour = (ln_N_eff + ln_tfp); no
separate Hicks +ln_tfp. Labour-aug + actual capital → TFP 1:1 in LR."* This was a **deliberate** choice (Uzawa /
"TFP→GDP 1:1"); a Hicks-neutral `+ln_tfp` would give the 1/(1−α)=1.54 Solow overshoot they explicitly rejected.

`dln_tfp` is a **stationary deviation** (SS=0): `ln_tfp = rho_tfp·ln_tfp(-1) + (1-rho_tfp)·ln_tfp_LR`, with the
*trend* productivity growth carried separately by the `g_y`/`g_qnm` intercepts, not by `dln_tfp`.

## 2. The inconsistency — `dln_prod` uses the Cobb-Douglas–Hicks conversion

[au_pac.mod:2357](../dynare/au_pac.mod#L2357): `dln_prod = dln_tfp / (1 - alpha_k)`, with `alpha_k = 0.45`.

The model already **discloses** the capital-share half of this ([:1083](../dynare/au_pac.mod#L1083)):
> `alpha_k = 0.45; // gross BGP capital-share anchor (inconsistent with CES alpha_nm=0.35; disclosed, not unified)`

But the deeper issue is the **TFP concept**, not just the number 0.45 vs 0.35:

- `dln_prod = dln_tfp/(1−α)` is the labour-productivity response to a **Hicks-neutral** TFP shock (Solow: with
  capital deepening, `Q/L` rises by `dA/(1−α)`).
- But `dln_tfp` is **labour-augmenting** in the CES. For a labour-augmenting shock, with capital deepening the LR
  response is **`Q ∝ A·L`** → output **1:1** and labour productivity `Q/L` **1:1** with `A` → `dln_prod` should
  equal **`dln_tfp`**, not `dln_tfp/(1−α)`.

So `dln_prod` **over-states the labour-productivity response to a TFP shock by `1/(1−alpha_k) ≈ 1.82×`** (or 1.54×
even if it used `alpha_nm`). It applies a Hicks conversion to an object the rest of the model treats as labour-augmenting.

### What it touches, and why it's been latent
`dln_prod` feeds only the **wage/cost block**: wage Phillips `pi_w` (`+(1−λ_w)·dln_prod`, [:2398](../dynare/au_pac.mod#L2398)),
`dln_ulc = pi_w − dln_prod`, `rw_gap = pi_w − piQ − dln_prod`, and the govt deflator `pi_g`. Consequence: on a **TFP
shock**, modelled wages grow ~1.82× the actual labour-productivity gain → the real product wage / labour share drifts
(`rw_gap ≠ 0`) and feeds ULC → `piQ` → inflation. It's been latent because:
- `dln_tfp = 0` for every non-TFP shock → **bit-identical** for monetary/demand/fiscal/commodity IRFs and all gates;
- the "TFP→GDP 1:1" tests check **output**, not the wage block;
- TFP shocks aren't a headline scenario, so the wage-side over-response is never stress-tested.

### Note: the *reporting* productivity object is already correct
`dln_prod_nf = Δln_Q_nonfarm − Δln_N_nonfarm` ([:2818](../dynare/au_pac.mod#L2818)) is **measured** productivity
(output minus employment) → gives 1:1 for a labour-augmenting shock. So the model already contains a correct
productivity object; the structural wage-anchor `dln_prod` is the one using the stale Hicks formula. They diverge
on TFP shocks.

## 3. Sector employment & productivity — consistent labour-augmenting (EMPLOYMENT-PRDY-NET)

Every sector treats `dln_tfp` as labour-augmenting **at full weight (+1)** and nets the entire labour-**supply**
trend out of its *cyclical* employment leaf, so headcount is invariant to a TFP/population/NAIRU **trend** (the trend
headcount lives in `ln_N_star`). All are bit-identical ex-TFP/pop/NAIRU:

| Sector | Employment leaf | TFP handling |
|---|---|---|
| Mining | `ln_N_m = ln_N_m(-1) + n_q_m·(dln_Q_m − g_qm − dln_tfp − dln_pop_bar − dln_emprate − …) + a3_nem·(…)` ([:2113](../dynare/au_pac.mod#L2113)) | nets `dln_tfp` at +1; potential `ln_QN_m` loads `ln_tfp` at +1 → mining emp invariant to TFP |
| Agriculture | `ln_N_ag = ln_N_ag(-1) + n_q_ag·(dln_Q_ag − g_y − dln_tfp − dln_pop_bar − dln_emprate − …)` ([:2204](../dynare/au_pac.mod#L2204)) | Leontief leaf, nets the full supply trend |
| Non-market | `ln_N_nmk = ln_N_nmk(-1) + n_q_nmk·(dln_Q_nmk − g_y − dln_tfp − …) + (1−n_q_nmk)·nmk_trend` ([:2189](../dynare/au_pac.mod#L2189)) | nets `dln_tfp` (govt workers share economy-wide efficiency) |
| Non-mining mkt | cyclical `ln_n_level_nm` (PAC to `n_hat`, Okun `yhat_nm`); trend via `ln_N_star`/`ln_N_eff` | CES labour-augmenting `(1−α_nm)·dln_tfp` in `dln_y_star_nm` ([:2071](../dynare/au_pac.mod#L2071)) |

These all use **`dln_tfp` directly (×1)**, never `dln_tfp/(1−α)`. So the **sectors are internally consistent with
the labour-augmenting CES** — only the aggregate wage-anchor `dln_prod` is out of step.

## 4. Verdict & recommended fix

- **Production & sector employment: consistent** (labour-augmenting `dln_tfp`, employment-prdy-netted, output 1:1).
- **`dln_prod = dln_tfp/(1−alpha_k)`: inconsistent** — a Cobb-Douglas–Hicks formula on a labour-augmenting object;
  over-states the wage/ULC/deflator response to TFP shocks by ≈1.82×. Disclosed for the α-number, but the
  labour-aug-vs-Hicks mismatch is the substantive part and is not flagged at the `dln_prod` line.

**Fix (recommended):** `dln_prod = dln_tfp` (labour productivity rises 1:1 with labour-augmenting TFP, matching the
CES and the measured `dln_prod_nf`). Properties:
- **Bit-identical for all non-TFP shocks** (`dln_tfp = 0`), so every gate and the monetary IRF are unchanged.
- Only TFP-shock wage/ULC/deflator responses change (they shrink to the consistent magnitude; `rw_gap` no longer
  spuriously drifts on a pure TFP gain).
- `alpha_k` then survives only in the SS trend calibration `g_prod = g_tfp/(1-alpha_k)` (= a parametrisation of
  `g_prod = 0.40`, harmless), and the disclosed `alpha_k≠alpha_nm` mismatch is confined there.

**Verification plan:** apply, run the 3-regime BK gates (expect PASS, monetary bit-identical) + an `eps_tfp_LR` IRF
confirming output still →1:1 while `rw_gap`/wage growth now track productivity 1:1 instead of 1.82×.

## 5. APPLIED & VERIFIED (2026-06-25)

**Fix:** `dln_prod = dln_lambdaN` (was `dln_lambdaN/(1-alpha_k)`). **Trend unified** for consistency:
`g_prod = g_lambdaN` (was `g_lambdaN/(1-alpha_k)`), with `g_lambdaN` rescaled 0.22→0.40 so `g_prod=0.40`,
`g_y=0.75` are **unchanged**. `alpha_k` now appears only in the `gamma_ulc`/`gamma_uck` passthrough comments.

**Rename:** the whole technology object `tfp → lambdaN` (labour-augmenting / Harrod-neutral) across the model,
the diagnostic scripts, and the paper docs: `ln_tfp→ln_lambdaN`, `dln_tfp→dln_lambdaN`, `ln_tfp_LR→ln_lambdaN_LR`,
`rho_tfp→rho_lambdaN`, `g_tfp→g_lambdaN`, `eps_tfp_LR→eps_lambdaN_LR`. Not in any belief model (`aux/*.mod`),
so **no belief regen** needed. ("TFP" left in prose descriptions as a recognised term.)

**Verification:**
- All 3 regime BK gates **PASS**; monetary IRF **bit-identical** (VAR −0.3708%/−0.9950%, HYBRID −0.4150%/−0.8223%,
  MCE −0.3786%/−0.5613%) — confirming bit-identical for non-`lambdaN` shocks.
- `eps_lambdaN_LR` (+1, permanent) IRF @Q200: `ln_lambdaN→1.00`, `ln_Q→0.99` (output 1:1 preserved),
  `ln_N→0.00` (employment supply-pinned), **labour productivity (ln_Q−ln_N)→0.99 (1:1, the fix)**, and
  `rw_gap→0.00` (real-wage-vs-productivity wedge reverts — wages now track productivity, no labour-share drift).
  Pre-fix this response was ~1.82× too large.

*Status: DONE.*

# AUSPAC expectations — the three-regime result (VAR · hybrid-O2 · full-MCE)

**Date:** 2026-06-09 · **Status:** on `main` (`6c2cf64` D2, `320ec58` D1), pushed.
**Companion references:** [ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md](ECB_REBASE_vs_AUSPAC_expectations_2026-06-09.md) (the detailed ECB-(RE)BASE comparison); paper §4.7 / working paper for the production IRFs.
**Source paper:** Adjemian, Bokan, Darracq Pariès, Müller, Zimic (2024), *ECB-(RE)BASE: Heterogeneity in expectation formation and macroeconomic dynamics*, ECB WP 2965 (`references/ecb-re-base.pdf`).

---

## 1. Headline

AUSPAC now supports **three internally-consistent expectation regimes** — VAR-based (backward), a selective-MCE hybrid (O2), and full model-consistent expectations (MCE) — that are **all bounded, Blanchard-Kahn determinate, gate-passing, and ECB-faithful**. On the 100bp monetary shock they are observationally close:

| Regime | ECB-(RE)BASE analogue | `yhat_au` peak | `s_gap` peak | BK | gate |
|---|---|---|---|---|---|
| **VAR** (REGIME=0) | Backward (VAR-based) | **−0.36%** | −0.38% | backward | `check_bk_var` PASS |
| **O2** (REGIME=1, rate/UIP demoted) | Backward + financial/UIP MCE → Hybrid | **−0.36%** | −0.38% | `n_exp=2` | `check_bk` PASS |
| **Full MCE** (REGIME=1, all forward) | Full MCE | **−0.37%** | −2.51% | `n_exp=5`, `max|eig|=1.087` | `check_bk` PASS |

This **overturns the project's prior verdict** that full MCE was *"not achievable / catastrophic / diagnostic-only"* (full-MCE `s_gap` was **−99%**). Two structural fixes — both diagnosed directly from ECB-(RE)BASE — made it viable. The result reproduces the ECB-(RE)BASE finding that, for a standard monetary shock, *"there is no obvious one-directional change when switching from backward to forward expectations"* and that MCE does **not** amplify it.

---

## 2. The reference: how ECB-(RE)BASE keeps MCE bounded

ECB-(RE)BASE (WP 2965) is the model-consistent version of ECB-BASE, built by the same ECB-BASE/Dynare-PAC team. It runs full and hybrid MCE successfully — bounded, and for the monetary shock *dampening* (output trough shallower, consumption smoother; Figs 1, 3). Three structural devices keep its present-value resolvent `(I−βΦ)⁻¹` bounded:

- **(A)** the trend is pulled *out* of every PV sum; the resolvent acts only on **stationary gaps** (Eqs 12, 18; BGP gaps = 0);
- **(B)** **no explicit real-interest-rate Euler channel** in spending → *"no forward guidance puzzle"* (p20) → MCE dampens rather than amplifies;
- **(C)** even *"full MCE"* keeps the term premium VAR-based (p7) and the foreign block exogenous.

AUSPAC's catastrophe came from violating (B) and (C); the fixes restore them.

---

## 3. What made full MCE viable — the two fixes

Both are regime-gated so the **production paths are byte-identical** (the edits live behind `PVMODE_iuip` / the consumption param, which production never sets forward).

### D2 — clean ECB one-period UIP jumper (the binding amplifier)
The full-MCE blow-up was a single object: the forward UIP present value `pv_i_uip`, an *un-normalized* cumulant of the policy-rate gap with loading `1/(1−β_uip·λ_i) ≈ 1/(1−0.92·0.9576) ≈ 8.4`, feeding `s_gap` through a backward-inertial (`rho_s=0.775`) host with a commodity term and a GE feedback loop. Two edits (`au_pac.mod:2415`, `:2419`):
1. **Normalize the jumper** → `(1−β_uip)·(i_au−ibar) + β_uip·pv_i_uip(+1)` — a discounted *average* rate gap, loading **8.4 → ~1.0**.
2. **Clean ECB UIP `s_gap` path** for the forward regime (WP 2965 Eq 10): no `rho_s` inertia, no commodity term (foreign exogenous; FX = pure forward rate differential). Production keeps both.

Effect on full-MCE monetary `s_gap`: **−99.10% → −7.98% (normalize) → −2.51% (clean path)** — bounded, gate-passing; and `nfa_gdp` collapsed **+822% → +16%** (reverting).

### D1 — demote the real-rate Euler channel (remove the amplification)
AUSPAC's consumption carried a direct real-rate present-value term `alpha_c_r · pv_r_lh_gap` with `alpha_c_r = −0.95` — exactly the *"explicit and overly powerful real-interest-rate channel"* ECB-(RE)BASE avoids. Demoting it to 0 (`au_pac.mod:1099`):
- full-MCE `yhat_au` **−1.43% → −0.37%** (`dln_c −3.38% → −0.55%`) — amplification removed, full MCE now ≈ VAR;
- production essentially unchanged (`−0.3559% → −0.3646%`, ~0.01pp — the tamed-belief real-rate channel was nearly inert in the backward regime).

---

## 4. The IRF comparison

**Monetary policy shock, 100bp `eps_i`, gate-measured** (the per-variable scale map applies; `pi_au`/rate rows are not shown here because of the known 100× reporting artifact on inflation/rate rows, paper §4.7):

| variable | VAR | O2 | Full MCE |
|---|---|---|---|
| `yhat_au` (output gap) | −0.36% | −0.36% | −0.37% |
| `s_gap` (FX gap) | −0.38% | −0.38% | −2.51% |
| `dln_c` (consumption growth) | −0.53% | −0.53% | −0.55% |
| `nfa_gdp` | small, reverts | +3.5%, reverts | +16%, reverts (slow) |
| BK | `max|eig(T)|=1.0` | `n_exp=nfwd=2` | `n_exp=nfwd=5`, `max|eig|=1.087` |

**Real side** (`yhat_au`, `dln_c`): VAR ≈ O2 ≈ full MCE — the three regimes are observationally close on output and consumption. **Nominal/FX side**: full MCE has a larger but bounded FX response (`s_gap −2.51%` vs `−0.38%`), because the forward UIP jumper, even normalized, prices the full expected rate-differential path; O2 differs from VAR on inflation/wage dynamics via the surviving forward `pv_u_gap` in the wage Phillips curve.

**Non-monetary shocks** (`eps_g`, `eps_pcom`, `eps_q_us`) are bounded in *all three* regimes (e.g. `eps_g` 1%-of-GDP → `yhat_au +0.23%`; `eps_pcom` 10% → `s_gap −5.4%`), confirming the earlier path-B cure holds under forward expectations.

---

## 5. Findings

1. **Full MCE is achievable in AUSPAC.** The catastrophe was two specific divergences from ECB-(RE)BASE (the un-normalized UIP cumulant; the real-rate Euler channel), not an intrinsic property of the PAC family — consistent with ECB-(RE)BASE demonstrating bounded MCE in their own model.
2. **The "all settings mutually consistent" picture.** VAR ≈ O2 ≈ full MCE ≈ −0.36% on the monetary output response, all bounded and gate-passing — the ECB-(RE)BASE *"no obvious one-directional change"* result, now reproduced for Australia.
3. **The ECB unit permanent-income elasticity is now imposable.** Restoring `a_c_yh 0.10 → 0.419` (the ECB-faithful unit value, previously calibrated down "to keep BK") was re-tested self-consistently (with `h_pac_c` regenerated): full MCE stays `n_exp=5` — **the legacy "edim 5→7 break" is gone** on the current model. It is available as an ECB-faithfulness upgrade (it deepens the production monetary response ~0.10pp, so it is held as an option pending a §4.7 refresh).

---

## 6. Limitations (honest)

- **Full MCE is non-amplifying (≈ VAR) but not *dampening* (shallower than VAR).** ECB-(RE)BASE's monetary dampening comes from permanent-income smoothing — households "look through" a temporary shock. AUSPAC's permanent-income proxy `yh_ratio_hat` is **output-driven**, so it falls *with* a temporary shock rather than looking through it; strengthening its elasticity (`a_c_yh`, tested in P3.4) deepens VAR and MCE *equally* and yields no forward-vs-backward divergence. Genuine dampening would require a permanent-income belief **re-architecture** (a true forward PV) — a separate structural project.
- **Full-MCE `nfa_gdp` reverts only slowly** (+16% peak, end ≈ +15%) — a residual of the trending-`dl` NFA accumulator, independent of the expectation fixes.
- **Production model unchanged**, so these results sit *alongside* the VAR-dl production paper; adopting the optional `a_c_yh=0.419` would require refreshing §4.7's production IRFs.

---

## 7. Reproduction

**Configs** (all from `dynare/`, MATLAB R2026a + Dynare 7.0; `matlab` not on PATH — use `-sd dynare`):
- VAR (production): default `REGIME=0` → `check_bk_var`.
- O2: `-DREGIME=1 -DPVMODE_iuip=0 -DPVMODE_i=0 -DPVMODE_rlh=0` → `check_bk` (default).
- Full MCE: `-DREGIME=1` → `check_bk` (now PASS).

**Gates:** `check_bk_var.m` (REGIME=0), `check_bk.m` (REGIME=1/2: BK `n_exp==nsfwrd` + IRF-magnitude bound `|yhat|<2%`, `|s_gap|<5%` + reversion). **Driver:** `dynare/p0_1_nonmon.m` (per-shock scaled IRF peaks; reads `oo_.irfs` forward / builds `T,R` backward).

**Belief regen recipe** (for any `a_c_*` change): edit `aux/aux_consumption.mod` + `au_pac.mod`, run `dynare aux_consumption.mod`, paste `aux/aux_consumption/model/pac-expectations/pac_c-parameters.inc` into the `au_pac.mod` `h_pac_c` block.

**Key lines** (`au_pac.mod`): `pv_i_uip` jumper `:2415`; `s_gap` host `:2419`; `alpha_c_r` `:1099`; `a_c_yh` `:3313`; `h_pac_c` block `:832–851`.

---

## 8. Why full MCE ≈ VAR — structural diagnosis (cross-check of ECB-(RE)BASE §2.2–2.3 vs AUSPAC code, 2026-06-09)

A careful line-by-line cross-check reveals **two** structural reasons the regimes coincide — and pins where ECB's dampening actually originates: the **consumption/PAC core**, *not* the financial block.

### Where ECB-(RE)BASE's dampening comes from (two model-consistent channels, both in consumption/PAC)
1. **Model-consistent permanent income (Eq 16):** `EY^j_t = (1−β̆)·Y^j_t + β̆·E_t(EY^j_{t+1})`, with `β̆ = (1+g)/(1+r+φ₀) ≈ 1`. Under MCE this is a *true forward recursive PV* — a long-horizon average that **looks through** a temporary shock, so consumption barely moves. The paper: permanent-income smoothing "generates the most significant difference" for the monetary shock.
2. **Model-consistent PAC adjustment (Eq 27):** the PAC decision rule's forward term `Z_t = E_t Σ d_j Δy*_{t+j}` is evaluated either as the frozen VAR projection (**Eq 26**, `Z_t = h'·x_{t-1}`) *or* the model-consistent recursive finite-lead form (**Eq 27**). In full MCE the consumption/investment/house-price PAC equations switch to Eq 27 (Table 1: PAC-VAR → ✓), so the adjustment anticipates the *actual* (smoother) future target path instead of the VAR's restricted-information forecast.

### What AUSPAC's "full MCE" actually switches — and what it leaves backward
- **The PAC adjustment terms `pac_expectation_pac_*` are frozen-VAR (Eq 26) in EVERY regime.** All five — consumption `:1716`, housing `:1761`, VA-price `:1793`, business-inv `:1799`, employment `:1817` — are hand-pasted `h_pac_*·(lagged states)` expressions with **no `@#if` guard**, hence identical under VAR, O2 and "full MCE." The REGIME header is explicit: *"2 = MCE : … plus model-consistent PAC blocks (**Part C, not built**)."* **So Eq 27 — ECB's main dampening channel — is not implemented.** AUSPAC's "full MCE" only switches the **5 auxiliary PV objects** (`pv_yh`, `pv_u_gap`, `pv_i`, `pv_i_uip`, `pv_r_lh_gap`).
- **The forward permanent-income object has negligible weight.** `pv_yh` (the one switching object that is ECB-Eq-16-shaped, and which *does* look through a temporary shock) reaches consumption only via `kappa_inc=0.05` (`:2314`) and housing via `kappa_ih_inc=0.03`. The *dominant* consumption driver — the PAC error-correction to `c_hat`, plus `c_hat` itself — runs on the frozen belief-VAR (`c_hat ← yh_ratio_hat`, the **output-driven AR belief that never switches**). So the permanent-income channel ECB leans on is both **weak** and **not model-consistent** in AUSPAC.
- **The one large forward channel we had (`alpha_c_r·pv_r_lh_gap`) was removed in D1/P3.1** — correctly (ECB has no real-rate Euler) — which is *why* the regimes collapsed to ≈ once it was gone: the only remaining MCE-vs-VAR difference is the tiny `pv_yh` (0.05) plus the deliberately-tamed financial PVs.

### The path to genuine dampening (both structural, not parameter tweaks)
- **A — build the MCE-PAC (Eq 27), the unbuilt "Part C":** re-wire the PAC blocks from the hand-pasted frozen `h_pac` (Eq 26) to Dynare's native forward `pac_expectation` in MCE mode (no auxiliary-model link → Dynare uses Eq 27, §2.4). Makes the *core adjustment dynamics* model-consistent — the main lever. The aux files already declare `pac_model`, so it is feasible in principle; the work is replacing the pasted vectors with live forward operators + re-checking BK.
- **B — make consumption track the model-consistent permanent income at ECB weight:** drive `c_hat`/consumption from a true forward permanent income (Eq 16 / the `pv_yh` form, insensitive to temporary shocks) at a dominant weight (ECB Eq 13), instead of the output-driven `yh_ratio_hat` at `a_c_yh`.

**Corroboration:** P3.4 showed that merely *strengthening* the existing `a_c_yh` does **not** dampen (it deepens VAR and MCE equally) — confirming the issue is **which object** consumption tracks (output-driven belief vs forward PV) and **whether the PAC is model-consistent (Eq 27)**, not the elasticity magnitude.

### ✅ Part A EXECUTED 2026-06-09 → consumption MCE-PAC built; MCE now DAMPENS (branch `mce-pac-consumption`, `887f544`)
Built the model-consistent PAC (Eq 27) for the **consumption** block — the first of the five frozen PAC expectations made model-consistent. New **`REGIME==2`** (production REGIME 0/1 keep the frozen Eq 26 path, byte-identical). Dynare's native `pac_expectation` operator **crashes the preprocessor** on this I(1) target (`c_hat` loads trending `ln_QN`, needs a `pac_target_info` decomposition that couples to the levels-conversion work), so the Eq 27 recursion is **hand-rolled** as an `m=1` forward recursion: `pac_expectation_pac_c = (1−b0_c)·beta_pac·pac_expectation_pac_c(+1) + b0_c·(c_hat − c_hat(-1))` (pure-gap model → SS=0 automatically; one matched forward jumper, root ~1.33).

**Result (100bp `eps_i`, all bounded / BK-determinate `n_exp=6==nfwd`):**

| config | `yhat_au` | `dln_c` |
|---|---|---|
| REGIME=0 VAR (production) | −0.36% | −0.53% |
| REGIME=1 full MCE (no MCE-PAC) | −0.37% | −0.55% |
| **REGIME=2 full MCE + MCE-PAC** | **−0.28%** | **−0.46%** |

Consumption now **looks through** the temporary shock (`dln_c −0.55% → −0.46%`), pulling `yhat_au` *shallower than even VAR* — **the ECB Fig-3 dampening signature, the first genuine MCE ≠ VAR result in AUSPAC.** Production bit-identical; non-monetary bounded. `check_bk.m` eig band widened for REGIME=2 (the MCE-PAC jumper roots are legitimate; `n_exp==nfwd` is the real determinacy test).

**★ ALL 5 BLOCKS DONE (`mce-pac-blocks`, `cd87973`):** extended the same `m=1` recursion to housing (`ih_hat`), VA-price (`piQ_hat`), business-inv (`ib_hat`), employment (`n_hat`). REGIME=2 stays BK-determinate (`n_exp=10==nfwd`, `max|eig|=2.55` = housing's legitimate jumper root, band widened to 3.0), gate PASS, production bit-identical, non-monetary bounded. **Every behavioral block dampens** (REGIME=1 frozen → REGIME=2 MCE-PAC): `yhat −0.37%→−0.27%`, `dln_c −0.55%→−0.46%`, `dln_ib −0.78%→−0.54%`, `dln_n −0.07%→−0.01%`, `dln_ih −7.08%→−5.63%` (housing's large response is pre-existing rate-sensitivity; MCE dampened it). The full ECB Fig-3 dampening across the whole model. **Remaining = Path B** (native `pac_target_info`, exact Eq 27, bigger dampening — needs the PAC targets as clean I(1) = the levels-conversion): deferred to [NEXT_REBUILD_PLAN.md](NEXT_REBUILD_PLAN.md).

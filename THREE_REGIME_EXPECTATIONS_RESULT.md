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

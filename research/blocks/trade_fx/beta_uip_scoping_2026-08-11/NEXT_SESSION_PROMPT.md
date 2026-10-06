<!-- model-sha1: regenerate with `python3 dynare/aux/model_facts.py --stamp` before use | repo-head: bfe40eaf | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-11 -->

# SCOPING — `beta_uip`: how forward-looking should AUSPAC's exchange rate be?

> ## ✅ EXECUTED 2026-08-11 — see **`FINDINGS.md`** and register **§1.-38**. Ruling: **C4**,
> `beta_uip` = 0.92 unchanged. **This document is retained as the scoping record; four of its
> claims did not survive execution and are listed here so it is not read forward as current.**
>
> 1. **§1's premise is an OBJECT MISMATCH.** `alpha_s` is in ECB-BASE's *backward* Wapro
>    satellite. The *forward*-regime comparator — the analogue of REGIME 1/2 — is ECB-(RE)BASE
>    WP2965 eq (10), **pure undamped UIP**. The "largest remaining structural divergence" framing
>    compares AUSPAC's forward regime against the family's backward device.
> 2. **`alpha_s = 0.0912` is ECB's PRIOR, not an estimate** (posterior s.d. 0.0584 > prior s.d.
>    0.050; mode moved 0.18 prior s.d.). Also the citation is wrong: **Table D.16 "Wapro
>    Parameters"**, not Table B.4.
> 3. **The §1 TRAP note is half wrong.** The mapping is *not* ill-defined — solving B.60 forward
>    gives `ŝ = −Σ α_s^j E d`, the same object class as `beta_uip`. The real difference is *scale*,
>    so the honest analogue is the **pair** (`beta_uip`, `alpha_s_uip`), never `beta_uip` alone.
> 4. **§3's expected first binder is REFUTED.** The MCE nominal wall does not bind: `pi_au`
>    −0.1186 → −0.1239 vs the 0.15 bound at the *extreme* of the grid. **No constraint binds
>    anywhere.** §3's quoted −0.1258 / "≈16% headroom" was already stale (live: −0.1186 / 20.9%).
>
> Plus one thing this document could not have known: **`beta_uip` is duplicated in
> `dynare/aux/build_pv_var.m:28` and so reaches REGIME=0 production**, contradicting the
> forward-regime-only assumption throughout. It was unguarded; closed by **Check K**.

**Status: SCOPED, NOT STARTED. Model unchanged by this document.**
Prior work: register §1.-37 + its two addenda; commits `a34f4c2b` `2d8c947c` `7c0e54c7` `823fa3e9`
`bfe40eaf`. This is the last open item from the FX-block programme and the only one deliberately
deferred at each stage.

---

## 1. The question

AUSPAC's forward branches (`PVMODE_iuip == 1`, i.e. REGIME 1 and 2) price UIP as a discounted PV of
the policy-rate differential:

```
pv_i_uip = (1 - beta_uip) * ((i_au - ibar) - (i_us - ibar_us)) + beta_uip * pv_i_uip(+1)
```

with **`beta_uip` = 0.92** — near-fully forward. ECB-BASE's structural two-country block damps its
exchange-rate expectation heavily (WP2315 eq. B.60):

```
Ê s(+1) = alpha_s * E s(+1) + (1 - alpha_s) * s_bar ,   alpha_s = 0.0912  (Table B.4; prior beta 0.10/0.05)
```

i.e. **~9% weight on the rational expectation, 91% on trend**. That is the largest remaining
structural divergence between AUSPAC's FX block and the family.

### ⚠⚠ THE TRAP — READ BEFORE TOUCHING ANYTHING

**`beta_uip` and `alpha_s` ARE NOT THE SAME OBJECT.** `beta_uip` is a *discount factor in a PV
recursion of the interest differential*. `alpha_s` is a *weight on the RE forecast of the exchange
rate against its trend*. Setting `beta_uip = 0.0912` is a category error, not an implementation of
ECB-BASE. Any candidate must first state the **mapping** it is using and defend it. This document
does not assume one.

Note also that ECB-BASE's **core** FX equation (eq. 38, the one actually used in the main model) has
**no lead of `s` at all** — expectations enter only through ex-ante real rates. eq. B.60 lives in the
separate wage-price-output-gap two-country block. So "what ECB-BASE does" has two answers and the
scoping must pick deliberately.

---

## 2. What is ALREADY MEASURED — do not re-derive

### 2.1 `beta_uip` owns the HYBRID jumper root, and the root IS `1/beta_uip`

`dynare/diagnostics/fx_root_probe.m` (eigenvector of the R2 root) and
`dynare/diagnostics/beta_uip_sweep.m` (the constraint curve). Both tracked, both re-runnable.

| `beta_uip` | max\|eig\| | `1/beta_uip` | n_exp | BK holds? |
|---|---|---|---|---|
| 0.0912 | 10.966333 | 10.964912 | 3 | **true** |
| 0.20 | 5.001368 | 5.000000 | 3 | **true** |
| 0.50 | 2.001398 | 2.000000 | 3 | **true** |
| 0.75 | 1.335470 | 1.333333 | 3 | **true** |
| **0.92 (live)** | **1.089419** | 1.086957 | 3 | **true** |
| 0.97 | 1.052632 | 1.030928 | 3 | true |

`max|eig|` tracks `1/beta_uip` to ~3 decimals until 0.97, where another root overtakes it.
Sensitivity confirms the same thing locally: `d|root|` for +1% is **−1.07e-02** for `beta_uip`
against +3.5e-05 (`alpha_s_uip`), −1.5e-06 (`lambda_ppp`), +3.4e-10 (`kappa_w`), +1.1e-15 (`rho_s`).

### 2.2 ★★ DETERMINACY IS NOT THE CONSTRAINT — and this reverses the stated reason for deferring

**BK holds (`n_exp == nsfwrd = 3`) at EVERY point in the sweep, down to `beta_uip = 0.0912` where
`max|eig| = 10.97`.** A jumper root is *supposed* to be explosive; damping the forward term raises
`1/beta_uip` **mechanically**, and that is not evidence of approaching indeterminacy.

⚠ **The "39.2% of the determinacy margin consumed, 14.05% of level left" line in `check_bk` is a RED
HERRING for this parameter.** It compares `max|eig|` against a **one-ray** verified-determinate point
(1.2311, `gates/determinacy_boundary_report.txt`) that has nothing to do with the UIP root. I used
that line to defer this item three times. **That reasoning was wrong and is retracted here.**

### 2.3 The R2 root's composition

Eigenvector loadings: `p_Qm_level` 1.000, `pv_i_uip` 0.729, `e_level` / `pcm_aud_level` /
`p_oil_aud_level` / `p_fuel_aud_level` 0.666, import/export deflator chain 0.38–0.56, `nfa_gdp` 0.32.
**`s_gap` ranks 71st (0.013)** — it is the FX-LEVEL/traded-price root, not the `s_gap` root.

### 2.4 Adjacent facts established this programme (cite, don't re-measure)

- The **interest-leg split is unidentifiable** on AU data: `alpha_s_uip` and `alpha_s_rlong` correlate
  +0.904 in differences, and whichever is entered second flips sign. Relevant because a `beta_uip`
  re-spec changes what `pv_i_uip` *means*, and the split cannot be used to adjudicate it.
- Combined, the two legs give ≈4.3% per 100bp against ECB-BASE's 4.2% — **the total is right**.
- `lambda_ppp` = 0.0937, `theta_rer_com` = 0.214 (corroborated), `rho_s` = 0.775 (data wants MORE,
  refuted downward) — all settled, all out of scope here.

---

## 3. What the constraints actually are (hypotheses to test, not findings)

Since determinacy is not binding, the real limits are economic. Expected binding order:

1. **The MCE nominal wall.** At the current model, full-MCE `pi_au` peak is **−0.1258 %/q against a
   0.15 bound (≈16% headroom)** and `pi_w` −0.3994 against 0.50. Damping `beta_uip` changes the
   forward FX channel, which is the dominant AU inflation channel — this is the most likely first
   failure. Register history: the MCE nominal wall has been reopened before.
2. **`irf_ok` magnitude bounds** (|yhat|<2%, |s_gap|<5%). A less-forward FX block may make the
   exchange rate respond *more* on impact, not less.
3. **`fx_phase_ok`** — the two-phase ratio pins (VAR 0.8672 / HYBRID 0.7790 / MCE 0.2047 at last
   measurement) with a one-sided +0.02 tolerance toward the 1.0 flip.
4. **§11.1 MCE-shallowest ordering** — a ruled property; a large `beta_uip` change could reorder the
   regimes.
5. **`EIG_PIN` will move enormously and MUST be re-pinned deliberately** (it is `1/beta_uip`, so a
   move to 0.75 puts R2 at ~1.335). Never widen `EIG_DRIFT_TOL`. This will be the **sixth**
   consecutive FX-caused re-pin; that is now expected and explained, not alarming.

---

## 4. Candidate specifications to evaluate

**C1 — Damped forward UIP (the ECB-BASE B.60 analogue).** Replace the pure lead with a weighted
average of the model-consistent lead and an anchor:
`pv_i_uip = (1-beta_uip)*diff + beta_uip*[ w*pv_i_uip(+1) + (1-w)*anchor ]`, anchor = trend/steady
differential. Requires choosing the anchor; `w` is then the honest `alpha_s` analogue.

**C2 — Lower `beta_uip` directly.** Cheapest. But `beta_uip` is a *discount factor*, so lowering it
shortens the effective horizon of the rate differential rather than damping the expectation — a
different economic statement from C1. Must be argued, not defaulted to.

**C3 — Adopt ECB-BASE's CORE form (eq. 38): no lead at all**, FX driven by the ex-ante real
differential in levels. AUSPAC already has the real-long leg (`alpha_s_rlong`) and now has the level
anchor (`lambda_ppp`), so this is closer than it looks. ⚠ But it would make the forward regimes'
FX block backward-looking, which collides with the *purpose* of REGIME 1/2.

**C4 — Do nothing, and re-document.** A legitimate outcome: record `beta_uip` = 0.92 as
calibrated-disclosed with the family divergence stated, rather than changing it on no AU evidence.

---

## 5. Evidence plan

- **AU-side identification is the hard part.** UIP is famously rejected on AU data; a direct
  estimate of `beta_uip` is unlikely. Expect to IMPOSE and disclose, per the coefficient policy.
- The BIS panel built this programme (`research/blocks/trade_fx/rer_anchor_2026-08-11/R2_rer_bis.py`, T=250, correct
  trade weights) is available and is the right dataset for any FX-forward-lookingness test.
- Family comparators to read properly rather than cite second-hand: ECB-BASE WP2315 §3.1 eq.34–38
  **and** Appendix B.4 eq. B.60 + Table B.4; ECB-RE-BASE WP2965 §2.1 (it explicitly RETAINS
  VAR-expectation-priced counter-cyclical factors when moving to forward pricing — direct precedent);
  FR-BDF wp736; PEER-B (its FX runs off the 1-year spread); PEER-A (UIP on `rigl` with a *constant*
  risk premium).
- **Success criterion should be internal consistency, not moment fit** — the 2026-08-07 ruling
  retired std/variance yardsticks.

---

## 6. Do NOT re-chase

`theta_cost=0`, `lambda_hyst=0`, `kappa_nfa=0`, `beta_s_tot=0.0003` (M6), `lambda_rw_lvl`,
`b_fill_n=0`, `a_to_stamp`, the imposed +1 PV restriction, the insulated belief VAR, the hand-rolled
m=1 MCE recursion, `alpha_c_r=0` (load-bearing). Plus, from this programme: the **interest-leg
split** (unidentifiable), **`rho_s` downward** (refuted), **`theta_rer_com`** (corroborated), and
**`chi_xcomp`** (damaged the `eps_tot_perm` ratchet).

## 7. Battery reminder

Register §3: three stability gates; `check_tier3_sync.sh` (**needs a clean tree — run it after
committing**); C21; `check_gn_residuals`; `repin_irf` + `derive_nominal_pins` / `derive_supply_pins`;
`irf_uncertainty_bands`; then `check_appendix_tables.py`, `check_appendix_b.py`, `check_paper_dims.py`,
`check_zero_loaded.py`. ⚠ Run `export_model_object` **only from a REGIME=0 build** — it asserts, and
it caught a stale MCE build this programme. ⚠ Check F may need **prose** rewrites, not just numbers,
if IRFs move materially: XM-T2/T3 falsified three narrative claims, not merely their values.

# Retiring the λ=0.1 detuning — the real defect is a BROKEN TERM STRUCTURE, and the fix is a REVERSING rate path (HYBRID), 2026-06-23

**Trigger (user):** the `lambda_i_belief=0.1` detuning gives a short-lived interest-rate response far from peers (MARTIN 0.7, FR-BDF 0.93–0.975); "completely out of line with Australian models / empirical results." Read FR-BDF + ECB-BASE + ECB-MC App E; rewrite the VAR / rewire equations / add levers; test many versions.

**Status:** investigation COMPLETE + conclusive. Diagnosis proven (theory + 5 references + empirical). The fix (forward-financial **HYBRID**, REGIME=2) is **already in the codebase, BK-stable, robust, peer-grounded**. No production change shipped yet — the promotion is a deliberate architectural + paper + forecasting-layer decision left to the user. This doc **supersedes §10 of EXPECTATIONS_MCE_INVESTIGATION** ("λ=0.1 is structurally forced, keep it"): the detuning is forced *only* inside the pure-backward belief, and the references do NOT live there.

---

## 1. The concrete credibility defect — quantified (not just "λ far from peers")

`diag_termstruct.m`, 100bp eps_i, production params. Rates are quarterly (0.25/q = 100bp annualised):

| regime | i_au impact | **i_10y impact** | i_10y/i_au | s_gap peak | CPI p.a. | wage p.a. | output |
|---|---|---|---|---|---|---|---|
| **VAR (production)** | 0.25 (persistent) | **0.000** (peak −0.02) | **0.00** | −1.36 | −0.30 | −0.99 | −0.38 |
| **HYBRID (R2)** | 0.25 | **0.105** (≈42bp) | **0.42** | −1.86 | −0.31 | −1.01 | −0.46 |
| **MCE (R1)** | 0.25 | 0.104 | 0.41 | −1.85 | −0.28 | −0.85 | −0.43 |

★ **The production VAR's 10-year yield does NOT respond to a monetary shock (i_10y impact ≈ 0).** The short rate is persistent (live λ=0.9576), but the *expectations* that price the long rate, the FX, and forward-looking demand are formed by the belief companion detuned to λ=0.1 → agents believe the rate reverts in ~0.3q (half-life), so the term structure is dead. This is the user's complaint, made concrete: it is not an aesthetic "λ is far from peers," it is **a broken term structure that would be indefensible in any published IRF.** HYBRID repairs it (i_10y 42bp, the EH average of a persistent path).

---

## 2. Root cause — a MONOTONE belief rate path (proven, theory + empirics)

The belief rate law (`au_pac.mod:1785`) is essentially a pure smoothed AR(1): `b_i_gap = λ·b_i_gap(-1) + (1-λ)(α·b_pi + β·b_y)`, with IS elasticity `sigma_q=0.0648` and Taylor feedback `(1-λ)α ≈ 0.013` — far too weak to bend the path. So a monetary shock gives a **monotone near-unit-root decay**, never a reversal.

`diag_belief_irf` (direct companion Φ, `python`): the belief `b_i_gap` IRF is **monotone** at λ=0.7 and 0.96 (stays +0.20 at Q30); the non-discounted UIP-PV loading scales **0.10 → 1.95 → 8.20** as λ goes 0.1 → 0.7 → 0.96. The THEORY agent's PV algebra reproduces AUSPAC's documented ~10× blow-up exactly: the un-prefactored AR(1) sum `1/(1-βρ)` ratio `S(0.96)/S(0.1)` = **7.8×** (β_uip=0.92) to **10.3×** (β=0.95); a *reversing* (hump-then-negative) path with the same impact has a PV **2×–9× smaller AND ρ-insensitive** (the negative lobe cancels the positive lobe).

So the λ=0.1 detune and the high-λ blow-up are **the same artifact**: a monotone AR(1) belief whose PV is either too small (broken term structure) or too big (FX/wage over-amplification). There is no λ that is both realistic and bounded — *for a monotone path*.

**Fix B is DEAD (tested).** Re-tuning the existing belief companion to make the rate reverse does NOT work: at λ=0.96, even with strong IS (`sigma_q`=0.5–1.0), a Taylor-principle α (1.5–2.0) and a steep Phillips (κ=−0.6), the path stays **monotone** and the FX PV stays ~8–12 (and goes unstable). The `(1-λ)` smoothing gate at λ=0.96 structurally prevents reversal within the relevant horizon. Strengthening the *existing* partial-adjustment belief cannot bound the PV.

---

## 3. What the reference models actually do (workflow `wf_34c4b3b7`, 5 agents, quoted)

Every reference avoids both pathologies by having a **reversing** rate path — achieved two ways:

| model | operational expectations | term structure / FX | how the rate path reverses |
|---|---|---|---|
| **FR-BDF** (wp736) | **pure backward (E-SAT VAR)**, both blocks; forecasts with VAR exp. (fn 84) | EH form, but PV content = E-SAT projection; policy fn (Tab 4.8.3) loads **0.16 on lagged rate, 0.51 on anchor** | E-SAT embeds an **endogenous Taylor rule** → easing causes a medium-run boom → endogenous tightening (Fig 3.1.2 hump). λ_i=0.93. |
| **ECB-BASE** (wp2315) | backward **EC-VAR** in financial+real; forward MCE only in WAPRO (wage/price) | EH on the EC-VAR forecast; FX an empirical level relation | **error-correction VAR with random-walk attractors** + rate LEVEL as a core state → hump-shaped, mean-reverting IRF |
| **ECB-(RE)BASE** (wp2965) | adds forward-financial as a SELECTABLE regime | "Backward + financial & UIP MCE" is the authors' **reference benchmark** (cites Bernanke 2019: financial-forward-only is "realistic") | forward solve → abrupt repricing that unwinds (vs the VAR's hump) |
| **ECB-MC** (wp3119) | pure backward, **FX EXOGENOUS**, 0 leads | long rate = backward var_expectation × fixed discount + AR premia | n/a — bounded by discount factor + AR + **exogenous FX** (a device AUSPAC lacks) |
| **RBA / peer AU models** (AU SOE peers) | **HYBRID-by-block: forward financial + backward/adaptive households** — the documented AU norm | PEER-B: forward UIP FX (eq 18) + forward EH bond (eq 19); PEER-A: forward FX `retwix(+40)`; MARTIN λ≈0.7 | **forward solve**; RBA transmission Graph 3: cash rate **overshoots BELOW baseline** then returns |

**Two peer-grounded ways to get a reversing path:** (A) solve the financial block **forward** (RBA/peer AU models — the AU SOE norm; ECB-(RE)BASE benchmark); (B) make the **backward belief GE-consistent** (FR-BDF E-SAT / ECB-BASE EC-VAR with attractors). A **pure-backward monotone-AR(1) belief detuned to λ=0.1 matches NO reference.**

---

## 4. The fix: forward-financial HYBRID (REGIME=2) — already built, verified

HYBRID makes the term structure (`pv_i`), FX (`pv_i_uip`) and real-lending-rate (`pv_r_lh_gap`) **forward jumpers summing the LIVE persistent rate (λ=0.9576)**; the real/nominal side (consumption/investment/employment/pricing PAC + wage `pv_u_gap` + perm-income `pv_yh`) stays backward at λ=0.1. The forward solve produces the reversal the backward belief cannot, so the financial PVs are **bounded at the realistic persistence**.

Verified this session:
- **Term structure repaired:** i_10y 0.00 → 0.42× the policy rate (§1).
- **Bounded + peer-consistent:** FX −1.86, CPI −0.31, wage −1.01, output −0.46 — all in band.
- **BK-stable:** `gate_all_regimes.sh` PASS (n_exp=3, nom_ok=1).
- **Robust to non-monetary shocks** (`diag_nonmon_regime.m`): commodity/demand/fiscal/foreign all bounded (peak |yhat|≤0.56, |s_gap|≤0.86) — no blow-up. *(Note: commodity→AUD sign differs VAR vs HYBRID — both bounded; flag for a later look.)*
- **The λ=0.1 detune stops being load-bearing for transmission:** in HYBRID the term structure & FX use the live rate (forward); λ=0.1 only sets the *backward real/nominal-ECM persistence* — i.e. exactly the "VAR-expectations real side" FR-BDF/ECB-BASE themselves run. The dual-λ disclosure shrinks from "the rate dies in 0.3q" to "the slow real-side belief is detuned," a far more defensible (and reference-matched) statement.

**Tested and rejected:** HYBRID+ (forward wage `pv_u_gap`, REGIME=3) **over-shoots** the nominal block (CPI −0.52, wage −1.76) — a forward wage expectation summing a *backward-generated* (overly persistent) unemployment path is internally inconsistent. Plain HYBRID (backward wage at λ=0.1) is the sweet spot.

---

## 5. The one remaining gap, and the options

The operational **forecasting layer is REGIME=0-only** (`au_pac.mod:3980`, OPS==1 Kalman inversion F1 + shock-decomposition F2) — the real reason production has been pure-VAR. To make HYBRID the operational default, the forecasting layer must handle the 3 forward financial jumpers. Two routes, both peer-sanctioned:
1. **Extend the Kalman smoother/inversion to REGIME=2** — Dynare runs the filter/smoother on BK-solved forward models routinely; likely a modest change.
2. **Condition the financial block on market data** for forecasts (FR-BDF's actual BMPE practice: "expected term structure and UIP equations no longer determine the long rate / FX" — they take exogenous market assumptions). Standard forecasting practice; sidesteps the belief entirely.

**Decision for the user (architectural + paper):**
- **(Recommended) Promote HYBRID** to the headline/reported regime (IRFs, policy analysis, paper §7) — matches the AU SOE norm; resolves the credibility defect. Extend OPS to R2 or condition financials for forecasting.
- **Keep VAR production, report HYBRID prominently** — minimal disruption; paper leads with the forward-financial IRFs (as FR-BDF reports its hybrid/MCE alongside the VAR baseline).
- **Prototype the EC-VAR belief (Fix C)** — re-architect the backward belief as an error-correction VAR with attractors + rate-level state (FR-BDF/ECB-BASE mechanism). This would fix the *pure-backward forecasting regime itself*. Bigger, uncertain (the smoothing-gate result suggests partial-adjustment can't reverse; an EC structure might). The peer-faithful "plan B."

---

## 5b. Fix C feasibility (user chose this path) — PROVEN, with a material data caveat

**Goal:** make the *backward* belief rate reverse (hump → below baseline) so the pure-VAR forecasting regime gets a realistic-but-bounded term structure, retiring λ=0.1.

**Feasibility PROVEN (Python sandbox on the real belief companion):**
- An **AR(2) damped-oscillation belief rate** (a1≈1.4, a2≈−0.6 on the rate's own lags → complex roots, modulus ~0.77, MARTIN-like) **reverses** (i_gap < 0 by Q8) and lands **pv_i ≈ 0.10** (the MCE target that repairs the term structure: 0.003→0.10), with the wage PV bounded (pv_u ≈ 0.02). Stable (companion max|eig| 0.946). ✓
- A **GE-consistent spec** (λ=0.8 + strong belief IS σ_q≈0.3–0.5 + Taylor-principle α≈0.8–1.6 + strong output response) also reverses via the genuine boom→tightening mechanism (pv_i ≈ 0.06–0.07, stable) — the FR-BDF/ECB-BASE route. ✓

**★ CRITICAL DATA CAVEAT (the new finding):** the **univariate AU cash rate does NOT reverse.** AR(1) ρ=0.976; AR(2) = (1.57, −0.61) → **real roots** (modulus 0.875, monotone); even AR(4) stays positive (`diag_cashrate_ar.m`). The reversal that bounds the PV is **not a property of the AU cash rate** — it is a GE/policy property (the rate falls because the economy weakens), which the references get from (a) a forward solve or (b) **belief coupling far stronger than AU's estimates** (the GE spec needs IS σ_q and Taylor β ~5–12× the AU OLS values) or a **rate cyclicality the univariate data reject** (the AR(2)-momentum spec imposes complex roots where the data sit on the real-root boundary).

**So Fix C is feasible but it REPLACES one imposition (λ=0.1) with another (a reversing/strongly-coupled belief the AU data don't support).** The trade is favourable — Fix C's imposition yields a *working* term structure where λ=0.1's yields a *broken* one, and the reversing-belief structure is reference-grounded (MARTIN policy cycle / FR-BDF E-SAT GE response) — but it is honestly a modeling choice, not a data-driven one. This is *why* AUSPAC ended up at λ=0.1: AU's genuinely weak/indirect monetary transmission (it works through the FX, not a strong domestic IS) + a persistent cash rate make the faithfully-estimated belief monotone, so its PV is unavoidably either tame (broken TS) or explosive — unless the reversal is imposed (Fix C) or solved forward (Fix A).

**Build plan (AR(2)-momentum variant — most surgical, term-structure-targeted):**
1. Add `b_i_gap2` (=`b_i_gap(-1)`) state to the belief companion (`aux/aux_consumption.mod` + the `b_*` shadow in `au_pac.mod`), rewrite the rate law as `b_i_gap = a1·b_i_gap(-1) + a2·b_i_gap2(-1) + small Taylor`, a1≈1.4 a2≈−0.6 (cyclical, peer persistence, no λ=0.1).
2. Regen the 5 `pv_*` literals (`build_pv_var.m` → `patch_pv.py`) + 5 PAC h-vectors (`regen_hpac.m` → `patch_hpac.py`) from the augmented companion; `check_belief_sync`.
3. Recalibrate `alpha_s_uip` to the new (larger, realistic) `pv_i_uip`; consider normalizing the FX weight to (1−β_uip).
4. Gate all 3 regimes (esp. **VAR**: term structure i_10y should now respond; nom_ok must hold) + `check_moments` (i_10y std → realistic) + non-monetary robustness.

## 5c. Fix C BUILT (branch feat-ecvar-belief-reversal) — monotone ρ=0.85 belief; detune RETIRED, term structure PARTIALLY repaired

User chose Fix C; built end-to-end. **Two key empirical findings from the build, then a working result:**

**(i) The AR(2) reversal was the WRONG lever — it KILLS the long rate.** Built first as an AR(2) damped-oscillation belief (a1=1.4, a2=−0.6, reverses by Q8). Result: the reversal bounds the short-horizon FX PV but **the long rate `pv_i` (33q horizon, κ10=0.97) averages over the full cycle → the negative lobe cancels the positive → i_10y stayed ~0 (peak −0.04)**. Plus the AR(2)'s `b_i_gap_lag` term cancels the `b_i_gap` term for smooth paths, muting the impulse response. So the reversal that helps the FX hurts the long rate. **Rejected.**

**(ii) The right lever = MONOTONE persistence + the (1−β) NORMALIZED FX weight.** A monotone AR(1) belief at peer persistence (ρ=0.85) gives a *positive, persistent* long rate (`pv_i` 0.003→**0.136**), and the FX is bounded NOT by reversal but by normalizing the `pv_i_uip` weight 1.0→(1−β_uip) in `build_pv_var.m` (loading 5.07→0.35). No reversal needed — the same mechanism HYBRID uses.

**SHIPPED config (branch):** belief rate = monotone AR(1) `b_i_gap = 0.85·b_i_gap(-1) + 0.30·b_pi(-1) + 0.10·b_ygap(-1)` (the `b_i_gap_lag` AR(2) state is retained but INERT, a2=0); `pv_i_uip` weight normalized; recalibrated `kappa_w` 125→24.5 (belief pv_u_gap 5.1× larger) and `alpha_s_uip` 0.075→0.0185 (normalized FX 2.9× larger). Full regen (5 pv literals + 98 h_pac params + 5 new `i_gap_lag` h_pac params wired to live `i_gap(-2)`).

**Result — all 3 regimes PASS (nom_ok=1):**
| metric | OLD prod (λ=0.1) | **Fix-C VAR (ρ=0.85)** | HYBRID (Fix A) |
|---|---|---|---|
| belief persistence | 0.1 (embarrassing) | **0.85 (peer-consistent)** | n/a (uses live 0.9576) |
| i_10y monetary peak | ~0.00 (broken) | **+0.034 (responds, ~14bp)** | +0.105 (~42bp) |
| i_10y uncond. std ratio | ~0.26 (tame) | **0.65 (realistic)** | — |
| FX / CPI / wage / output | −1.36 / −0.30 / −0.99 / −0.38 | **−1.83 / −0.31 / −1.03 / −0.53** | −1.86 / −0.31 / −1.01 / −0.46 |

**Verdict: Fix C WORKS as a PARTIAL repair and RETIRES the detune.** The belief is now ρ=0.85 (MARTIN/FR-BDF range, no longer the embarrassing 0.1), the term structure responds (i_10y +14bp vs ~0; uncond. std 0.26→0.65), production IRFs are peer-consistent, all gates pass.

**Honest costs (disclosed):**
1. **PARTIAL repair:** i_10y +14bp vs HYBRID's +42bp / data ~30-40bp — because belief ρ=0.85 < live 0.9576. Pushing ρ higher re-ignites the FX/wage resonance (§10) and worsens cost #2.
2. **Shared-coefficient regression:** `kappa_w`/`alpha_s_uip` recalibrated for the *backward* belief make the *forward* HYBRID/MCE FX shallower (−1.04/−0.66 vs −1.86/−1.85). Acceptable only if the Fix-C VAR is production and HYBRID/MCE are gated robustness.
3. **Residual dual-λ** (belief 0.85 vs live 0.9576) — far less extreme than 0.1-vs-0.9576, but not eliminated (eliminating it = ρ=0.9576 = blow-up).
4. **Inert AR(2) infrastructure** (`b_i_gap_lag` across 6 files + 5 h_pac params) retained for optional future use; could be removed in cleanup.

**Net:** Fix C is a real, defensible improvement over λ=0.1 (peer-consistent belief + a responsive term structure, pure-backward-forecasting-compatible) — but HYBRID still gives the *fuller* term-structure repair (it uses the live rate, so no dual-λ and no shared-coeff regression). The choice is: Fix-C VAR (pure backward, partial repair, retired detune) vs HYBRID (forward financial, full repair, needs the forecasting-layer wiring). Not yet merged — user decision.

## 6. Files / repro
- `dynare/diag_termstruct.m` — per-regime rate/term-structure/FX/nominal IRF paths (§1).
- `dynare/diag_nonmon_regime.m` — non-monetary robustness (§4).
- `dynare/diag_moments_regime.m` — regime-agnostic moments (dynare_resolve).
- belief-IRF Φ test + Fix-B sweep — inline `python3` (§2), reproducible from the belief params (`aux/aux_consumption.mod`).
- Reference workflow: run `wf_34c4b3b7-b07` (FR-BDF/ECB-BASE/ECB-MC/RBA/THEORY, quoted in §3).

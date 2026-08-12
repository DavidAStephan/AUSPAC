<!-- Generated 2026-06-15 by a 19-agent orchestrated workflow: 9 parallel per-item designs (grounded in au_pac.mod lines + data/pac_blocks/estimate_*.m + reference equations) -> adversarial BK/regen/data/rejection-conflict review of each -> sequenced synthesis. Feasibility: W6 GREEN; W1-W5,W7-W9 YELLOW (ship with folded corrections); 0 RED. Source audit: REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md -->

# AUSPAC Reference-Model Gap Audit — MASTER WORKPLAN (W1–W9)

Source: `REFERENCE_MODELS_GAP_AUDIT_2026-06-15.md` + the per-item build-ready designs and their adversarial reviews. Every review correction below is **folded into** the item, not appended. Verdicts: W6 is **GREEN** (ship); W1–W5, W7–W9 are **YELLOW** (ship with corrections); none are RED-blocked. The recurring discipline is the project's standard: stationary gaps only (no live I(1)), verify bit-identical first, calibrate-don't-impose when AU data rejects, regen-then-gate across all 3 expectation regimes.

---

## 1. Overview & sequencing logic

### The dependency graph

```
                       ┌──────────────────────────────────────────────┐
 FINANCING / LONG-RATE │  W1 wacc→investment  ─┬─►  W2 corp short-rate  │
 PLUMBING (bundle)     │  (HIGH, IRF-moving)   │    (MED, S)            │
                       │                       └─►  W6 term premium     │
                       │                            (MED, GREEN)        │
                       └──────────────────────────────────────────────┘
                                   │ (W6 also feeds W5/W9 via pv_r_lh_gap, s_gap)
                                   ▼
 LABOUR BLOCK          W3 trend-NAIRU  ──────►  W4 participation + hours
                       (HIGH)                   (MED, hard dep on W3)

 ANCHOR / TERM STRUCT  W5 endogenous inflation anchor  (HIGH; shares build_pv_var with W6)

 OPERATIONAL           W7 ops layer: F1 inversion → F2 decomposition  (MED, independent)

 GATED / LAST          W9 bounded current account  (LOW; user-ratify; after W6)

 REDUCED-FORM BUNDLE   W8 (a–f): depends on W1/W3/W5/W6 for its sub-legs (MED-LOW)
```

### Critical path & natural bundles

- **Financing/long-rate plumbing is one organism.** W1 (re-point the live business-investment user cost `rKB_hat` from cash-rate-only to the real WACC gap), W2 (give corporate rates `i_COE/i_LB_firms/i_BBB` a short-rate weight), and W6 (cyclical + US-spillover term premium) all touch the `i_10y = pv_i + tp → wacc → uc_k → rKB_hat → ib_hat` chain. **Land W1 first** (establishes the wacc→investment wire and owns the single `h_pac_ib_nm` regen), then W2 (re-balances the maturity mix feeding wacc), then W6 (enriches the term-premium leg now that it transmits to investment). **Re-run the same 3-regime gate after each** — W2 changes the wacc composition feeding `rKB_hat`, so the W1 IRF is not stable to W2; W6 changes what `i_10y` *is*. W6 alone is regen-free and GREEN, so it can also be done standalone first as a clean win if W1 slips.
- **W3 strictly before W4.** The proper unemployment-rate gap (`u_actual − u_star`) that W4's participation leg must wire into does not exist until W3 builds `u_star`. There is currently **no `nairu`/`u_star` object** (review-confirmed). Either sequence W4 after W3, or land W4's B2 leg only in the pre-W3 fallback (load against legacy `−ln_n_level`), explicitly report-only.
- **W5 shares a regen pass with W6.** Both touch `pv_r_lh_gap` (W5 because the anchor enters `pi_au_gap = pi_au − pibar_au`; W6 because it is a `pv_*` object). **Do a single `build_pv_var.m` pass** after both edits land, or W5 first then W6 re-runs `build_pv_var` — never two competing splices.
- **W7: F1 before F2.** F2 (shock/historical decomposition) "comes for free" once the F1 varobs/`calib_smoother` inversion layer exists. W7 is otherwise independent of W1–W6 (adds zero states/equations).
- **W8 is a dependent tail.** Its six sub-legs each lean on a prior item: (a) MPC split + (e) tax cyclicality touch the consumption/companion machinery; (b) wage-level EC touches `pi_w`; (c) food sub-index + (d) govt deflator touch headline CPI (coordinate with W5); (f) real long-rate UIP touches `s_gap` (coordinate with W6). Ship its cheap no-regen subset first.
- **W9 last and user-gated.** Independent of W1–W8 but sequence **after W6** (it reads `s_gap−s_gap(-1)` in `nfa_reval` and the `ca_gap` FX legs). Ratify the IRF-moving stationary-CA spec before building. Explicitly stops short of the AU-rejected NFA→consumption closure (`kappa_nfa=0` stays).

### Phases & recommended order

| Phase | Theme | Items (in order) |
|---|---|---|
| **Phase 1** | Long-rate / financing plumbing (highest-value bundle) | **W6** (GREEN, regen-free) → **W1** (HIGH, owns the `h_pac_ib_nm` regen) → **W2** |
| **Phase 2** | Labour block | **W3** (HIGH) → **W4** (after W3) |
| **Phase 3** | Anchor + term structure | **W5** (HIGH; coordinate `build_pv_var` pass with W6) |
| **Phase 4** | Operational layer | **W7** (F1 → F2) |
| **Phase 5** | Reduced-form polish + gated CA | **W8** (b-flow, c, f, d; then a, e) → **W9** (gated, last) |

Phases 1–4 are partly parallelizable (labour block W3/W4 and the ops layer W7 are independent of the financing bundle), but each item's commit must clear its own 3-regime gate before the next lands on top.

---

## 2. Phase / dependency table

| Item | Phase | Depends on | Effort | IRF-moving? | Feasibility |
|---|---|---|---|---|---|
| **W6** term premium (D1 cyclical + D2 US spillover) | 1 | — (pairs with W1) | M | **Yes** (D2 first, D1 gated on sign-check) | **GREEN** |
| **W1** wacc → investment user cost | 1 | — (pairs W2/W6) | M | **Yes** (deeper `dln_ib`/`yhat_au` trough) | YELLOW |
| **W2** corp rates short-rate weight | 1 | W1 | S | **Yes** (small, via `gamma_uck_nm`) | YELLOW |
| **W3** trend-NAIRU / NAWRU | 2 | — | M | **Cyclical leg bit-identical**; new `eps_ustar` IRF | YELLOW |
| **W4** participation + hours | 2 | **W3** (hard) | L | Report-only stages bit-identical; wired stage IRF-moving | YELLOW |
| **W5** endogenous inflation anchor | 3 | — (share `build_pv_var` w/ W6) | M | **Yes** (modestly deeper/longer disinflation) | YELLOW |
| **W7** ops layer (F1 inversion → F2 decomp) | 4 | — | M | **No** (production bit-identical; new outputs) | YELLOW |
| **W8** reduced-form bundle (a–f) | 5 | W1, W3, W5, W6 | L | (d) IRF-moving; (a,b,c,e,f) IRF-moving small | YELLOW |
| **W9** bounded current account | 5 | — (after W6) | L | Stage A bit-identical; Stage B moves `nfa_gdp` only | YELLOW |

---

## 3. Per-item sections (execution order)

---

### W6 — Term-premium upgrades: cyclical loading (D1) + US/foreign spillover (D2)  · Phase 1 · GREEN

**Objective.** The term premium `tp` (`au_pac.mod:2107`) is a pure univariate AR(1). Because `i_10y = pv_i + tp + eps_10y` (`:2118`), a shock moves the long rate only through the expectations-hypothesis PV; `tp` never reacts to the domestic cycle or to global rate conditions. D1 makes `tp` counter-cyclical on the **lagged** output gap; D2 adds a US term-premium spillover. ECB-MC `U2_TP_10Y` (`ecb_mc_equations.txt:329-334`) is the verbatim template, and crucially ECB keeps `tp` a **backward VAR object** (`U2_G_YER_E10Y` is a var_expectation_model of lagged states, *not* a forward jumper) precisely because a forward-gap term premium is resonant (`DEEP_AUDIT_2026-06-10:105`).

**Exact model changes.**
- `:2107` — `tp = rho_tp*tp(-1) + (1-rho_tp)*tp_ss + beta1_tp*yhat_au(-1) + beta2_tp*ustp_gap + eps_tp;` Both new terms are zero at SS so `tp_ss` is preserved — no `steady_state_model` edit, and the ~12 `tp_ss`-referencing SS equations (`:2660-2722`) are untouched (review-verified).
- Insert after `i_us` at `:2544` (next to `ibar_us`/`i_us`): `ustp_gap = rho_ustp*ustp_gap(-1) + eps_ustp;` — exogenous, stationary (`rho_ustp<1`), de-meaned gap (SS=0), structurally identical to `yhat_us`/`ibar_us`/`pi_us_gap`.
- Params `:730`/`:1018`: `beta1_tp`, `beta2_tp`, `rho_ustp`. **Correction (review):** re-derive `beta1_tp` in `yhat_au` **native fraction units** — the spec's `0.020` implies `0.020*0.01 = 0.02 bp/q` per 1% gap, essentially a silent no-op. For a "few bp" TP move per 1% gap, `beta1_tp` must be O(1–5) native, scaled against the ECB `u2_tp_10y_u2_g_yer_e10y` loading; if the honest value risks the loop, halve then zero. `beta2_tp ≈ 0.30`, `rho_ustp ≈ 0.90`.
- Shock `:1426`/`:3166`: `varexo eps_ustp; ... var eps_ustp; stderr 0.06;` — **percent-class (×1, not /100)**, alongside `eps_tp 0.05` / `eps_10y 0.0656`.
- `:3227` — append `ustp_gap` to the `stoch_simul` varlist (report-only).
- **Correction (review):** the live `rho_tp = 0.8807` (AU OLS, t=22), **not** ~0.98 — fix any stale prose; model_changes correctly leave it untouched.

**New objects.** vars: `ustp_gap`. params: `beta1_tp, beta2_tp, rho_ustp`. shocks: `eps_ustp`.

**Data + estimation.** New `data/pac_blocks/estimate_term_premium.m`, cloned from `estimate_financial_persistence.m`. **Downloads not yet in repo (confirm before any edit):** FRED `ACMTP10` (NY Fed ACM 10Y term premium, monthly) and `DGS10` (daily cross-check). `au_i10` (annual %, `extended_dataset.csv`) and `au_irate` (quarterly %, `dataset.csv`) already plumbed. **ESTIMATE** `rho_ustp` + `eps_ustp` std (clean AR(1) on `ACMTP10/4` demeaned; expect 0.85–0.95). **ADOPT** `beta2_tp` (AU 10Y tracks UST; positive, significant — the better-identified leg). **CALIBRATE** `beta1_tp` to the ECB prior (sign +) — AU term-spread is dominated by the US/global factor + EH component, so the domestic gap loading likely comes out insignificant/wrong-signed; do not impose a bad estimate.

**Regen + BK.** **NO h_pac regen, NO belief-VAR/pv_* regen** — review-verified: `tp` is a plain AR(1) law (not a PAC block), `build_pv_var.m:51` holds "Spread/term-premium fixed", `tp`/`i_10y`/`ustp_gap` are in no `b_*` companion. D1 loads the **live** `yhat_au(-1)` (lagged/predetermined — the load-bearing timing, since `yhat_au` itself is a contemporaneous identity at `:1644`). The pasted `pv_*` literals stay byte-identical. Run all 3 regimes anyway (`tp` feeds `i_10y`, which MCE `pv_i` references via `i_au` coupling).

**Expectation.** IRF-moving. `+eps_ustp` raises `i_10y` → mildly contracts `yhat_au`; `+100bp eps_tp` long-rate response no smaller than baseline. The dominant `eps_i` headline moves only marginally (`tp` enters demand via the 0.12-weight `i_10y` leg of `i_lh`, plus the pre-W1 weak wacc leg).

**Risks + mitigations.**
- *Forward-gap TP (HIGH — the documented ECB anti-pattern):* never add a forward jumper / new `pv_*` for TP. Use `yhat_au(-1)` backward only. Non-negotiable.
- *Endogenous resonance loop (MED):* `yhat_au(-1)→tp→i_10y→{i_lh→c, wacc→uc_k}→yhat_au` is negative-feedback (stabilising) and heavily muted; keep `beta1_tp` small (mirror live `lev_nfc_gap`/`alpha_lev_y=0.4971` which loads `yhat_au(-1)` and passes all 3 gates). If turning points appear, halve then zero `beta1_tp`.
- *New I(1) (LOW):* `ustp_gap` is a stationary exogenous AR(1); cannot pick up a unit root.

**Verification gates.** `estimate_term_premium.m` writes `results_term_premium.txt` (`rho_ustp<1`, `beta2_tp` sign +, `beta1_tp` estimated-or-calibrated flag, `rho_tp/tp_ss` confirmed unchanged at 0.8807). 3-regime BK (`n_exp==nfwd`, max|eig| in band, eps_i reverts). SS residual ~1e-13, `i_10y SS == i_ss+tp_ss`. **`+eps_ustp` and `tp` revert to SS** under every shock incl. `eps_ustp`. No-regen integrity: pasted `pv_*` literals byte-unchanged.

**Effort: M** (two FRED downloads + one estimator + new exogenous state + 3-regime gate). **Ship D2 first (clean win); gate D1 on the sign-check.**

---

### W1 — Wire the real WACC into the live business-investment user cost `rKB_hat`  · Phase 1 · YELLOW

**Objective.** Re-point `rKB_hat` (`:1569`) from cash-rate-only forcing (`i_gap*a_rKB_i + tau_CIT_gap*a_rKB_CIT`) to the **real WACC gap**. The WACC machinery exists (`wacc :2143 = w_COE*i_COE + w_LB_firms*i_LB_firms + w_BBB*i_BBB`, spreads carry the live NFC accelerator `lev_nfc_gap`, t~3) but feeds only the VA-price via `uc_k :2077`. So investment (`rKB_hat → ib_hat :1565 → ln_ib_level_nm`) responds only to the cash rate, not the long rate, spreads, or expected investment-price inflation. ECB-BASE eq(10) defines the user cost on a composite of the real NFC lending rate, corporate bond yield, and cost of equity — exactly the AUSPAC `wacc`. This restores the FR-BDF/ECB-MC financing-cost transmission channel.

**Exact model changes.**
- After `uc_k` (`:2076-2077`) add a **stationary real-WACC user-cost gap:** `uc_k_gap = uc_k - uc_k_ss;` where `uc_k_ss` is a **new param assigned by the same expression** as `:2642` (`w_COE*(i_ss+tp_ss+s_COE_ss)+... +100*delta_k - pi_ss_au`), **not a hard-coded literal** (review correction — so it can't desync if `i_ss/tp_ss/spreads/delta_k/pi_ss_au` are re-anchored). Add `uc_k_gap = 0` to `steady_state_model`; verify `ss_resid < 1e-9`.
- `:1569` — `rKB_hat = rho_rKB_aux*rKB_hat(-1) + a_rKB_uc*(uc_k_gap(-1)/100) + eps_var_rKB;` The `/100` converts percent-class `uc_k_gap` to fraction-class `rKB_hat`. **DROP** the separate `a_rKB_CIT*tau_CIT_gap` term — CIT now flows only through `uc_k_gap` (`uc_k` already carries `alpha_CIT*tau_CIT_gap`); keeping both double-counts CIT. The policy-rate effect now enters **through** `wacc` (`i_10y = pv_i + tp`).
- Params `:349`/`:853`,`:3044`: declare/assign `a_rKB_uc` and `uc_k_ss`.
- `aux/aux_business_inv_nm.mod:177` — **leave the belief `var_rKB` law policy-rate-only (M8 path)** and document the seam (the `tp`/spreads/`pv_i` drivers are not among the 8 belief-VAR states; making the belief WACC-faithful needs a BK-infeasible companion extension). The realized `rho_rKB_aux` must equal the belief `rho_rKB_aux` (both 0.162) — preserved.
- **Correction (review):** update report-only `pv_rKB_aux` (`:2005`) cosmetically — it hard-codes `a_rKB_i`; `a_rKB_i` stays LIVE in the belief `var_rKB`, do **not** delete it.

**New objects.** vars: `uc_k_gap`. params: `a_rKB_uc`, `uc_k_ss`. shocks: none.

**Data + estimation.** No new estimation strictly required — this re-wires already-estimated objects (NFC accelerator `kappa_lev_LB=0.0115` t=3.2, `kappa_lev_BBB=0.0191` t=3.0, `rho_lev=0.934`; `sigma_nm=0.545` t=12.9). `a_rKB_uc` is **CALIBRATED**. **Correction (review) — the `~24.2` anchor is regime-dependent and wrong:** in REGIME=0 (VAR) `pv_i`'s gap part loads ~0.003 (`b_i_gap=0.00305`), so `a_rKB_uc=24.2` gives a near-zero cash-rate response; in REGIME=1/2 `pv_i` is a forward discounted sum, so a transitory `i_gap` passes through at <1. **Numerically calibrate `a_rKB_uc` by matching impact `d(rKB_hat)/d(eps_i)` at t=1 to the baseline `a_rKB_i=0.242` impulse IN EACH REGIME**, or accept and explicitly state the regime-dependent first-round response. A direct estimate would come out wrong-signed/insignificant (PAC rejected R²=0.185; AU spreads are global) → calibrate, don't impose.

**Regen + BK.** On the recommended M8 path the belief companion is untouched → **`h_pac_ib_nm` is bit-identical** → no regen strictly needed; still run `regen_hpac.m` + `patch_hpac.py` as a **dry-run confirmation** (assert zero change to `h_pac_ib_nm_*`). No `pv_*` regen. 3-regime gate.

**Expectation.** IRF-moving: monetary tightening → wacc up → `uc_k_gap>0` → `rKB_hat` up → `ib_hat` down → **deeper/more-persistent `dln_ib` trough and modestly deeper `yhat_au` trough** vs the current ~−0.32 to −0.35% baseline.

**Risks + mitigations (review-sharpened).**
- *New non-stationary state (HIGH):* `uc_k_gap = uc_k − uc_k_ss` is **provably stationary** — review traced every component: `tp→tp_ss` (rho_tp=0.88), spreads→ss via `lev_nfc_gap`, and critically `pv_i`'s `ibar(-1)` is **not** a true unit root (`lambda_ibar=0.985<1`). Not a `kappa_nfa`/hysteresis repeat. Verify via 200q simulation of `eps_i/eps_tp/eps_pcom/eps_q_us` — `rKB_hat`, `ib_gap`, `yhat_au` all revert.
- *Resonance / forward-summed-pv_i amplifier (MED → ESCALATED by review):* in REGIME=1/2 `wacc` carries the **forward-summed `pv_i` jumper** — the same `MODEL_HISTORY:185` amplifier that forced `alpha_c_r` to be demoted to 0 on consumption. **Run full-MCE (REGIME=1) FIRST** and check `yhat_au` trough stays in the suite/peer AU models band. **Treat the `rho_wacc` smoother as baseline, not contingency** — repurpose the dead `rho_wacc=0.9` (`:731`/`:1019`) to feed a smoothed `uc_k_gap` into `rKB_hat`, or trim `a_rKB_uc`.
- *CIT double-count (MED):* dropped `a_rKB_CIT` term; confirm `eps_tau_CIT` investment response correct sign, not ~2×.
- *Belief/realized seam (LOW → MED by review):* the realized forcing carries `ibar` at `lambda_ibar=0.985` plus accelerator-spread content the policy-rate-only belief never sees — quantify (compare realized vs belief `rKB_hat` impulse persistence) and disclose; still BK-safe.
- *Units (MED):* apply `/100` explicitly; cross-check `dln_ib`/`ib_gap`/`rKB_hat` moments O(1) via `check_moments.m`.

**Verification gates.** `ss_resid<1e-9`; 3-regime BK; 200q gap-reversion (`eps_i/eps_tp/eps_pcom/eps_q_us`); `h_pac_ib_nm` bit-identical dry-run; IRF deeper/more-persistent trough reported; no CIT double-count; moments O(1); `ln_QN_recon==ln_QN` unchanged.

**Effort: M** (small edit, but IRF-moving + careful SS/CIT/units/seam work + full gate). Escalates to L only if the WACC-faithful-belief path is pursued (out of scope).

---

### W2 — Give corporate financing rates a short-rate weight  · Phase 1 · YELLOW

**Objective.** Every WACC leg is a pure long-rate object: `i_COE/i_LB_firms/i_BBB` (`:2134/2137/2140`) `= i_10y + spread`. A cash-rate move reaches corporate financing cost only through the slow EH PV. Real AU corporate financing is partly floating/short-anchored (variable bank business loans reprice off the cash rate). The mortgage rate `i_lh` (`:2428`) already blends `omega_lh=0.88` cash + `(1−omega_lh)` long. Give the three corporate anchors an analogous `omega_corp` so cash-rate moves transmit faster to `wacc` — the cheap companion to W1.

**Exact model changes (the contemporaneous-identity form — correction).** `i_COE/i_LB_firms/i_BBB` are **contemporaneous identities with no own `rho`-smoothing and no own `eps`** — unlike `i_lh` which carries `rho_lh*i_lh(-1)+eps_lh`. Keep the contemporaneous form; do **not** import `i_lh`'s AR/shock:
- `:2134` `i_COE = omega_coe*i_au + (1-omega_coe)*i_10y + s_COE;` (`omega_coe ≈ 0.10–0.20`, equity is duration-long)
- `:2137` `i_LB_firms = omega_lb*i_au + (1-omega_lb)*i_10y + s_LB_firms;` (`omega_lb` largest, ~0.6–0.8, variable bank loans)
- `:2140` `i_BBB = omega_bbb*i_au + (1-omega_bbb)*i_10y + s_BBB;` (`omega_bbb ≈ 0.05–0.15`, long-duration bonds)
- **Six SS touch-points** must all carry `(1-omega_*)*tp_ss`: `:2666/2667/2668` (corporate SS), `:2669` (wacc SS), `:2642` (uc_k SS). SS algebra is exact: `omega*i_ss+(1-omega)*(i_ss+tp_ss)=i_ss+(1-omega)*tp_ss` (mirrors `i_lh` SS at `:2710`). Missing any one fails the SS gate.
- Params `:1023`: `omega_coe, omega_lb, omega_bbb` (dimensionless [0,1], no units issue).

**New objects.** params: `omega_coe, omega_lb, omega_bbb`. No vars, no shocks.

**Data + estimation.** New `estimate_corp_rate_anchor.m`. **Correction (review) — NOT a near-verbatim clone:** `data/abs_rba/rba_f5_data.csv` is a raw RBA **multi-header monthly** file (Title/Description/Frequency/Type/Units/Series-ID rows), not a clean two-column macro CSV. Real work: (a) parse F5 (skip header rows, pick "Large business; Variable; Weighted-average rate on credit outstanding" + "Bills"), (b) monthly→quarterly mean, (c) write `data/au_business_lending_rate_q.csv`, then (d) the OLS clone. **ESTIMATE `omega_lb`** = `a_cash/(a_cash+a_10y)` from `i_LB = a0+a1*i_LB(-1)+a2*cash+a3*i10` (expect 0.6–0.8, well-signed). **CALIBRATE** `omega_coe`, `omega_bbb` (no clean AU cost-of-equity/BBB-rate level series). Fallback: if `a1+a2+a3` strays from 1, impose `omega_lb` at the RBA-published variable-business-loan pass-through (~70–90%/yr).

**Regen + BK.** **No h_pac regen, no belief-VAR/pv_* regen** (review-verified: `i_COE/i_LB_firms/i_BBB/wacc` appear only in their own identities + SS; not in any `pv_*`/`b_*`/`h_pac_*`). When bundled with W1, exactly **one** `h_pac_ib_nm` regen, owned by W1, which absorbs the W2-reweighted wacc.

**Expectation. Correction — NOT bit-identical standalone.** `gamma_uck_nm=0.1908` is non-zero, so adding cash-rate content to the corporate anchors moves `dln_uc_k` under a monetary shock → shifts the `piQ_nm` VA-price PAC. **Label standalone as IRF-moving (marginal, tightening→`uc_k` up→mild VA-price effect); report the `yhat_au` sign.** Cleanest path: land W2 in the **same commit as W1** so the combined IRF is the disclosed W1 result.

**Risks + mitigations.**
- *SS-gate fail (MED):* edit all six SS touch-points.
- *`omega_lb` >1 / ECM sum off (LOW):* `omega=a2/(a2+a3)` bounded [0,1] by construction; fall back to RBA pass-through.
- *No new state (LOW):* verified — only three dimensionless params, reweighting existing stationary `i_au`/`i_10y`.
- *Bundled-W1 resonance (MED):* **correction** — the corporate legs have **no own `rho`-smoothing**; damping comes from spread persistence (`rho_COE/rho_LB_firms/rho_BBB` act on `s_*`) + W1's slow ECM/h_pac loading only. Restate the resonance argument accordingly; if the bundle fails determinacy, reduce `omega_lb` toward its calibrated floor.

**Verification gates.** SS residual ~0 after all six touch-points; 3-regime BK; standalone IRF disclosed (do not assert bit-identical without checking `dln_uc_k`); `omega_lb` realism gate; WACC transmission sanity (100bp cash shock → faster `wacc` move on impact); bundled-W1 single `h_pac_ib_nm` regen; no-new-state/no-orphan grep.

**Effort: S** (six line-anchored edits + 3 params; the not-XS part is the RBA F5 multi-header parse, the six SS touch-points, and coordinating with W1's regen).

---

### W3 — Build a trend-NAIRU / NAWRU state (B1)  · Phase 2 · YELLOW

**Objective.** Replace the conceptually-wrong `u_gap = -ln_n_level` (`:2015`) with a genuine unemployment-rate gap built on (a) an **exogenous, stationary** trend-NAIRU `u_star_gap` (RBA NAIRU ~4.5%, kept out of the live gap block via `rho_ustar<1`), and (b) an Okun mapping that converts the cyclical employment gap into a pp-class u-rate gap. Lets potential carry a trend-NAIRU term mirroring ECB-MC's `+(1-alpha)*log(1-DE_T_R_LUN/100)`. **Correction (review) — re-frame the headline:** this is **NOT** "removing a `kappa_w ×100 fudge." Per `MODEL_HISTORY:1339` (ratified 2026-06-14 audit) the `kappa_w=34.32` ×100 is the **correct data-driven un-muting** of a significant slope (u_hat coef −0.3387, t=−2.96); muting it would impose flatness against data and must not be done. State plainly: **the cyclical wage-slack channel is algebraically unchanged** (`kappa_w_new*okun_emp*100*[fraction] == 34.32*[fraction]`); the only genuinely new content is (i) the report-only NAIRU level and (ii) the new `eps_ustar` potential/wage channel.

**Exact model changes.**
- `:2010-2015` — `u_gap = okun_emp*(-100*ln_n_level) - u_star_gap;` (pp-class now). Pick `okun_emp` so `okun_emp*100*kappa_w == 34.32` (`okun_emp ≈ 1.013`) for an exact bit-identical cyclical leg.
- `:990` — set `kappa_w = 0.3387` (genuine per-pp estimate); the ×100 is now carried by `okun_emp*100` in the redefined `u_gap`. (Re-parameterization, not a bug-fix.)
- New exogenous block after `dln_n_star_bar` (`~:2033`): `u_star_gap = rho_ustar*u_star_gap(-1) + eps_ustar;` — **stationary `rho_ustar<1` (0.95–0.99, never 1.0)**, exogenous, SS=0. Declare `u_star_ss` (RBA NAIRU ~4.5pp, reporting).
- `:1792` (`dln_y_star_nm`) — add `... + kappa_unm*(-(u_star_gap - u_star_gap(-1))/100);` (`kappa_unm ≈ 1-alpha_nm ≈ 0.7`; SS=0 since `Δu_star_gap=0`).
- **Correction (review) — rescale `okun_coeff` in BOTH `au_pac.mod:1524` AND `aux_consumption.mod:149`** (the companion SOURCE, `u_gap = rho_u_gap*u_gap(-1)+okun_coeff*composite+eps_u_gap`). If `u_gap` goes pp but `okun_coeff` stays fraction in the companion, `pv_u_gap` stays fraction while live `u_gap` goes pp → the high-severity double-count. Rescale by `okun_emp*100` in both.

**New objects.** vars: `u_star_gap`. params: `okun_emp, rho_ustar, u_star_ss, kappa_unm`. shocks: `eps_ustar` (pp-class, NOT /100).

**Data + estimation.** New `estimate_okun_nairu.m`. **ESTIMATE `okun_emp`** (OLS of `u_hat` on the cyclical employment gap; Okun's law robust in AU — expect 0.4–0.5). **CALIBRATE `rho_ustar`** (near-I(1) on ~120 obs; HP-trend(urate) fallback if the RBA Cusbert RDP 2017-08 series is hard to digitise). `kappa_w` stays at the ratified 0.3387; `kappa_unm` imposed = `1-alpha_nm`. Mis-calibrated NAIRU affects only the new `eps_ustar` IRF + report-only level — it cannot corrupt existing transmission.

**Regen + BK. Correction — fix the tooling:** `pv_u_gap` is regenerated by `dynare/aux/build_pv_var.m` (**not** `regen_all_artifacts.m`, which only saves IRFs/charts); `h_pac_*` come from the aux `*.mod` block files. **Downgrade the h_pac-regen risk:** the live `a_*_u` feeding h_pac are NOT the `build_block_var` pp OLS — `a_n_u=a_c_u=a_ih_u=0` (zeroed in the dl migration), survivors (`a_pQ_u=-0.021/a_yh_u=-0.07/a_ib_u=0.004`) are calibrated smoothers. Verify (don't assume) but expect **no `a_*_u` change and no h_pac regen**; the only live coupling is via the `b_u_gap`/`okun_coeff` path into `pv_u_gap`. Diff all 5 `pv_*` literals <1e-6 (only `pv_u_gap` should re-scale).

**Expectation.** Cyclical leg **engineered bit-identical** (verify `yhat_au` monetary IRF unchanged via `compare_irf.m`); exactly **one new IRF** (`eps_ustar`) appears.

**Risks + mitigations.**
- *New I(1) (HIGH):* keep `rho_ustar<1`; verify `eps_ustar` reverts.
- *Units double-count (HIGH):* the `okun_coeff` rescale in both files (above) is the fix; comment-trap the pp class.
- **Correction — DROP or hard-gate the "true-Okun ~0.45" second step:** it would **halve** the wage-slack response and re-impose the flatness the 2026-06-14 audit forbade. If kept, label explicitly as a regression away from the ratified estimate, user-gated, with the moment/variance-decomp cost quantified.
- *Conflict with retired Okun-shortcut (LOW):* the −2.4 LR-multiplier rejection was about `u_gap` as a live driver of potential — this design keeps cyclical `u_gap` a derived object of the same employment gap with no new LR output multiplier (defense holds).

**Verification gates.** 3-regime BK; bit-identical cyclical leg; `u_star_gap` reverts under `eps_ustar`; `eps_ustar` sign (NAIRU up → `u_gap` up → `pi_w` down via `−kappa_w`; potential down via `−kappa_unm*Δu_star_gap`; both revert); units audit; `pv_*` literal diff <1e-6; `estimate_okun_nairu.m` writes `results_okun_nairu.txt`.

**Effort: M** (bit-identical re-parameterization first commit + genuinely-new `eps_ustar` channel; the M core is the `okun_coeff`/`pv_u_gap` units reconciliation).

---

### W4 — Add participation (B2) and hours-per-worker (B3) margins  · Phase 2 · YELLOW · hard dep on W3

**Objective.** AUSPAC's labour input is heads-only. B2 adds a stationary participation-rate gap `lfp_gap` (ECB-BASE `DE_R_LFP` analogue, discouraged-worker feedback); B3 adds a stationary hours-per-worker gap `h_gap` (ECB `DE_C_LNH`, JobKeeper episode). Both are NEW stationary gap states (SS=0); the win is identity completeness + a small economically-correct widening of the slack channel.

**Exact model changes.**
- Var block `~:135`: `lfp_gap`, `h_gap` (FRACTION class, SS=0); reporting aliases `ln_LF_gap`, `n_hours_gap`.
- Gap-laws `~:1663-1665`: `lfp_gap = rho_lfp*lfp_gap(-1) + alpha_lfp_u*u_gap(-1) + eps_lfp;` (`alpha_lfp_u<0` discouraged-worker; optional `+alpha_lfp_y*yhat_au(-1)`). `h_gap = rho_h*h_gap(-1) + alpha_h_y*yhat_au(-1) + eps_h;` (`alpha_h_y>0`). **Lagged forcing only** (no within-period loop).
- `u_gap` identity `:2015`: after W3, `u_gap = -(ln_n_level - lfp_gap_in_LF_units)` — participation falls (discouraged) mechanically reduces measured unemployment. **Co-design the exact form with W3** (W3 owns `u_star`; W4 owns the LF/participation leg) to avoid double-counting.
- B3 leak guard (`:2033` `dln_n_star_bar`, `:1792` `dln_y_star_nm`): keep `h_gap` purely cyclical — read heads-trend only (mirror the AG-carve `yhat_nonfarm` discipline). **BLOCKING gate:** potential reverts under `eps_h`.
- Shock stds `:3200`: `eps_lfp ≈ 0.0005–0.001`, `eps_h` larger (FRACTION class).

**New objects.** vars: `lfp_gap, h_gap, ln_LF_gap, n_hours_gap`. params: `rho_lfp, alpha_lfp_u, alpha_lfp_y(opt), rho_h, alpha_h_y`. shocks: `eps_lfp, eps_h`.

**Data + estimation.** Series in-repo: `data/abs_rba/abs_6202_labour_force.xlsx` (765KB), `abs_6202_hours.xlsx` (276KB). New `estimate_lfp_gap.m` / `estimate_hours_gap.m` on the `estimate_nmk_gap.m` template (HP(1600) gap, AR(1)+lagged-forcing OLS, `load_abs_series` **header-text matcher**, dates day-first). **Correction (review) — verify the exact 6202 sheet/series label strings BEFORE writing the scripts** (the in-repo template reads 5206; the 6202 labels are unverified). **B2:** AU participation is trend-dominated → `alpha_lfp_u` likely small/insignificant/wrong-signed outside COVID → CALIBRATE to RBA/Treasury discouraged-worker anchor (~−0.1 to −0.2). **B3:** JobKeeper 2020Q2–2021Q1 dominates → `alpha_h_y` likely strong but unstable → robustness samples / COVID dummy (mirror `estimate_exports_samples.m`); calibrate to a labour-hoarding anchor (hours 2–3× more cyclical than heads) if unstable.

**Regen + BK.** **NO h_pac regen** (no PAC target reads the new gaps — they reach PAC forecasts only via the existing `u_gap`/`b_u_gap`; the h_pac block is u_gap-keyed). **NO `b_*`/`pv_*` regen from the gap states** (keep `lfp_gap`/`h_gap` OUT of the 8-state belief VAR). **Correction (review) — affirm, don't hedge, the no-pv-regen reasoning:** `pv_u_gap` (`:2019`) reads the belief companion `b_u_gap` (`:1524`, an Okun map of output-gap beliefs) — **untouched by W4**; the participation leg enters realized `u_gap` only, so `pv_u_gap` stays bit-identical and `build_pv_var.m` is NOT triggered. The realized-vs-belief seam (the belief VAR has no participation term) is the same tolerated seam the project already carries. Remove the misleading implication that `regen_all_artifacts.m` refreshes pv literals.

**Expectation.** Report-only stages (declared+estimated, NOT wired) bit-identical (diff<1e-12); wired stage IRF-moving. **Correction — honesty on headline:** with `kappa_w=34.32` the widened slack channel could move CPI/`yhat` **more than "modest"** — report the actual wired-stage `yhat_au`/`pi_au` moves; do not pre-commit to "modest."

**Risks + mitigations.**
- *New I(1) (HIGH):* both stationary AR(1)+lagged-forcing; never the `ln_LF_gap=ln_LF_gap(-1)+...` level form. Run the 69-shock revert check.
- **Correction — add an explicit 2×2 stability check** for the `u_gap↔lfp_gap` subsystem (eig of the lagged companion `[[rho_emp-ish, +1],[alpha_lfp_u, rho_lfp]]`): with discouraged-worker `alpha_lfp_u<0` it is stabilising, but **assert, don't assume**.
- **Correction — pin the two-class units of `alpha_lfp_u`/`alpha_h_y`** (the `kappa_w`/`okun_coeff` 100× trap): `lfp_gap`/`h_gap`/`u_gap`/`yhat_au` are all FRACTION-class so fraction-on-fraction needs no rescale — but the OLS works in percent, so confirm both sides share a class before write-back.
- *Wrong-signed participation / COVID outlier (MED):* calibrate, don't impose.

**Verification gates.** 3-regime BK; 69-shock revert (esp. `eps_lfp`/`eps_h`); report-only bit-identical; wired-stage sign + actual CPI/`yhat` move reported; estimation realism (`rho` in (0,1), signs or documented calibration); h_pac frozen (diff); B3 hours-into-potential leak guard (`eps_h` → potential reverts); identity intact.

**Effort: L** (driven by the hard W3 dependency, the joint `u_gap` redesign, and the 3-regime gate with 2 new states). **Stage strictly:** B2 report-only → B2 wired → B3 report-only → B3 wired, each its own commit, bit-identical-verified at each report-only step.

---

### W5 — Endogenous inflation-expectation anchor (ECB-BASE eq 71)  · Phase 3 · YELLOW · share `build_pv_var` with W6

**Objective.** `pibar_au` (`:1711`) is a pure AR(1) to the fixed constant `pi_ss_au=0.625` (`omega=0`). It never partially chases realized inflation, so the model can't generate de-anchoring/re-anchoring, and with the sub-Taylor rule (`alpha_i=0.3001<1`) the anchor can't become endogenous via policy either. Add the ECB-BASE partial-adjustment rule `pi^e_t = (1-rho)*pi^e_{t-1} + rho*[(1-omega)*pi*_{t-1} + omega*pi_{t-1}] + eps` (benchmark `rho=0.25, omega=0.4`). SS is bit-identical; IRF-moving (modestly deeper/longer disinflation).

**Exact model changes.**
- `:1711` — `pibar_au = (1-rho_pibar)*pibar_au(-1) + rho_pibar*((1-omega_pibar)*pi_ss_au + omega_pibar*pi_au(-1)) + eps_pibar_au;` Uses **lagged** `pi_au(-1)` (predetermined) → no new contemporaneous Jacobian entry → `pibar_au` stays a backward state, `nfwd` unchanged. SS-exact (at SS `pi_au(-1)=pi_ss_au`).
- Params `:676`/`:957`: `rho_pibar`, `omega_pibar`. **Correction — start `omega_pibar=0.2`, not 0.4**, with fallback ladder `0.2→0.1→0.05` keyed to `diag_phase3_spectral.m`. Keep `lambda_pibar` re-pointed as `lambda_pibar = 1-rho_pibar` (used only at `:1711` and the aux laws).
- **Correction — mirror the law in the 5 REGENERATED aux mods only** (`aux_consumption`, `aux_housing_inv`, `aux_employment_nm`, `aux_business_inv_nm`, `aux_pQ_nm` — matching the 5 live `h_pac_*_var_pibar_au_lag_1` at `:840/865/888/906/926`); the 3 non-`_nm` files are orphaned pre-split blocks not consumed by `regen_hpac.m` (cosmetic only).
- **Correction — the companion has NO `pi_au` state** (grep-confirmed). Write the companion `pibar_au` law as `... + omega_pibar*(pibar_au(-1) + pi_au_gap(-1))` since `pi_au ≈ pibar_au + pi_au_gap`. Using `piQ(-1)` instead would make belief ≠ realized. **This is the single most load-bearing fix** — it's what makes the h_pac/pv literals actually move.

**New objects.** params: `rho_pibar, omega_pibar`. No vars, no shocks.

**Data + estimation.** New `estimate_inflation_anchor.m` (clone `estimate_mortgage_anchor.m`), reusing `pi_au_full` + `pi_au_trend = hp_trend(pi_au_full,1600)` (`prepare_l2_data.m:238,246`) — no new download. **Correction — demote the OLS to a sanity check:** regressing an HP-trend on its own lag is partly mechanical and does NOT cleanly identify eq(71). **IMPOSE** the structural form + SS-exactness; **CALIBRATE** `omega_pibar`/`rho_pibar` to ECB-BASE (AU expectations well-anchored → realized loading likely small/insignificant). Note RBA G3 survey / 10y breakeven as the proper-observable follow-up.

**Regen + BK.** `pibar_au` is a regressor (not a PAC target) → transition/coefficient refresh, not a structural PAC re-spec. **REQUIRED:** `regen_hpac.m` + `build_pv_var.m` + `patch_hpac.py`. `pibar_au` is one of the 3 anchors passed 1:1 through the PV, so `pv_*` literals shift — `pv_r_lh_gap` (reads `pi_au_gap`) is most exposed. **Sequence with W6: single `build_pv_var.m` pass after both edits.**

**Expectation.** IRF-moving: tightening → realized `pi_au` down → `pibar_au` down (de-anchoring) → slower inflation reversion → deeper/longer disinflation, small (realized weight ~`rho*omega`).

**Risks + mitigations (review-corrected).**
- *Eig-band breach (the real risk, MED):* baseline HYBRID **max|eig|=1.086956 vs band 1.088167 — only ~0.0012 headroom**. **Correction — the design's loop-gain ~0.023 is ~7× understated:** actual `d(pi_au)/d(pibar_au) ≈ 0.065(rent leg, w_cpi_rent) + 0.695*0.3336(core via pi_c) + food/energy pibar shares ≈ 0.35–0.5`, so feedback gain `≈ rho*omega*0.4 ≈ 0.16` at the ECB benchmark. **Treat an eig breach as a live possibility:** gate hard on the band; shrink `omega_pibar` per the ladder.
- *Nominal indeterminacy (MED — defused):* stationary-gap system has no nominal level to indeterminate; `STRONG_TAYLOR` rejection (`history:35`) proves spectral radius already <1 with `alpha_i=0.30`; do NOT raise `alpha_i`. Keep `rho*(1-omega)>0` (never `omega→1`).
- *Belief/realized inconsistency (HIGH):* mandatory mirror + regen; **verify the 5 spliced `h_pac_*_var_pibar_au_lag_1` CHANGED** from the current frozen values (6.19e-6, −8.11e-6, 1.033e-4, 1.39e-5, −8.16e-8) and `pv_r_lh_gap`/`pv_yh` moved. If bit-identical, the companion coupling (the `pi_au_gap` proxy) did not take → STOP and debug (the audit-H1 failure mode).
- *Contemporaneous feed (LOW):* use `pi_au(-1)` per eq(71).

**Verification gates.** SS bit-identical (`pibar_au SS == 0.625`); 3-regime BK (`n_exp==nfwd` unchanged); max|eig| in band via `diag_phase3_spectral.m` (no new mode ≥1); regen took effect (literals moved); belief==realized across the 5 companions; IRF-moving small (flag if monetary moves more than a few bp); `results_inflation_anchor.txt` documents IMPOSE/ESTIMATE/CALIBRATE.

**Effort: M** (one-line law + 2 params, but mandatory belief-VAR self-consistency + regen + determinacy verification on a thin eig margin).

---

### W7 — Operational layer: F1 inversion → F2 decomposition  · Phase 4 · YELLOW

**Objective.** Re-add a non-production observable/data layer so AUSPAC can (F1) back out smoothed structural shocks via `calib_smoother` and produce conditional/BMPE-style forecasts, and (F2) emit `shock_decomposition`/`historical_decomposition`. **Tooling, not economics** — zero new equations/states/PAC changes; production `stoch_simul` path must be **bit-identical**. Preprocessor-gated separate driver (mirroring `STRONG_TAYLOR`/`REGIME` `@#define` switches); no MCMC (that pipeline was retired in `7995ce7`); inversion is the Kalman `calib_smoother` on the calibrated decision rule.

**Exact model changes.**
- `:1453-1457` — remove the dead `@#ifdef InvertModel / @#include "model-inversion-setup.inc"` stub (the `.inc` never existed in git history); replace with a comment pointing at the ops driver.
- `:16` area — `@#ifndef OPS \n @#define OPS = 0 \n @#endif` (default 0 → production bit-identical; identical idiom to `STRONG_TAYLOR=0`).
- `:3217-3227` — wrap the terminal driver: `@#if OPS == 0` → existing unconditional `stoch_simul`; `@#else` → `varobs yhat_au pi_au i_au yhat_us pi_us pi_w dln_c dln_ib i_10y dy_bar_gap;` + `stoch_simul(order=1, irf=0, ..., periods=0);` + `calib_smoother(datafile='estimation_data.mat', first_obs=1, presample=4, diffuse_filter);` + `shock_decomposition(nograph) yhat_au pi_au i_au ln_Q s_gap pi_w;`
- New `dynare/run_ops_layer.m` (pattern of `check_bk.m`): set `-DOPS=1 -DREGIME=0`, read `oo_.SmoothedShocks`/`SmoothedVariables`/`shock_decomposition`, drive a `conditional_forecast_paths` block + `conditional_forecast(controlled_varexo=(eps_i), ...)`, write `results_ops_layer.txt` + decomposition CSV.

**New objects.** None (vars/params/shocks all zero).

**Data + estimation.** No new `estimate_*.m`, no MCMC. `estimation_data.mat` (122 obs, 1993Q1–2024Q4) already in repo with exactly the 10 observable fields. **Correction (BLOCKING units fix — the load-bearing error):** the design's claim "no rescale needed; the smoother inherits the two-class units automatically" is **FALSE**. Proof (review): `check_moments.m:31` labels `estimation_data.mat` "PERCENT units" and rescales SIMULATED fraction-class model vars ×100; the production fraction-class shock stds are ~1/100 of the bayesian-mod values (`eps_q 0.005356 vs 0.5264`, etc.). The bayesian mod tolerated 1:1 varobs only because MCMC re-floated all stds to percent scale. So:
- **Divide the 5 fraction-class observables (`yhat_au, yhat_us, dln_c, dln_ib, dy_bar_gap`) by 100** before the smoother (or add an explicit Dynare measurement-equation `obs = 100*model_var` for those 5), and leave the 5 percent-class observables (`pi_au, pi_us, pi_w, i_au, i_10y`) 1:1. Mirror `check_moments.m`'s scale map as the single source of truth.
- Add `measurement_error` for the two filtered/synthetic observables the design flags (`yhat_au` HP-gap vs structural `ln_Q−ln_QN`; `pi_w` synthetic `dlog(ULC)`) — in the base spec, not contingent.
- Pin the ops layer to **REGIME=0** (the backward VAR designed to be inverted; the forward-jumper HYBRID/MCE conditioning is fragile).

**Regen + BK.** **NO h_pac, NO belief-VAR/pv_* regen** (zero states/equations added). **Correction (interpretation):** under REGIME=0 the insulated belief-VAR states (`b_yhat_nm, b_q_m_gap, b_yhat_dw_gap, b_i_gap, b_pi_au_gap, b_yhat_us`) are driven by the same shocks as their live counterparts — benign perfectly-correlated duplicates for the smoother (no singularity), but **exclude them from the F2 shock-decomposition output list** (they would double-count / mislead the commodity-vs-domestic-vs-policy narrative).

**Expectation.** Production (OPS=0) **bit-identical** (byte-diff the generated `+au_pac/` static & dynamic `.m` vs main); OPS=1 produces finite smoothed shocks/decomposition.

**Risks + mitigations.**
- *Stochastic singularity (MED):* use the historically-validated 10-observable set; keep `diffuse_filter` for the I(1) report-only levels (`nfa_gdp`, `e_level`, etc.); if singular, drop `dy_bar_gap` (most degenerate RW) first, then `i_10y`; add `measurement_error` on noisy observables.
- *OPS guard perturbs preprocess (MED):* OPS defaults 0; byte-diff generated files.
- *New live I(1) (LOW):* not a risk — observe/smooth only, no new states.
- *Units (the real one):* see BLOCKING fix above. **Make verification gate "doctrine sanity" BLOCKING** — the smoothed `eps_i` (percent-class, O(0.11)) and `eps_q`/`eps_c` (fraction-class, O(0.005–0.018)) are the canary that catches the units mismatch; state explicit pass bands from the `:3151-3165` stderr declarations.

**Verification gates.** Bit-identical production (byte-diff generated files + 3-regime gate on OPS=0); OPS=1 `calib_smoother` completes, `SmoothedShocks` finite over 122 obs; F2 reconstruction identity (contributions sum to smoothed obs <1e-6); F1 conditional-forecast smoke (hold `i_au` flat 4q via `controlled_varexo=(eps_i)`, finite paths, correct direction); dead-hook removed (grep); **doctrine/units sanity BLOCKING** (smoothed stds O(declared), two classes correct).

**Effort: M** (tiny model-body change + existing data, but `run_ops_layer.m` + reachability validation + first-pass singularity/diffuse-filter debugging + strict bit-identical verification + the units fix).

---

### W8 — Reduced-form strengthening bundle (a–f)  · Phase 5 · YELLOW

**Objective.** Six small, mostly-independent strengthenings from audit §3. Ship the cheap no-regen subset **(b-flow, c, f, d)** first, then **(a, e)** host-only second batch. Per-item below.

**(a) Income-source MPC split.** Add `tr_H_real_gap = rho_tr*tr_H_real_gap(-1) + alpha_tr_y*yhat_au(-1) + alpha_tr_u*u_gap(-1) + alpha_tr_tau*tau_PAYG_gap(-1) + eps_tr;`; in `ln_c_level` (`:1550`) replace `b_HtM*(wt_H_real_gap-yhat_au)` with `b_HtM_lab*(...) + b_HtM_tr*(tr_H_real_gap-yhat_au)`, weighted aggregate pinned to the current 0.32. **Host-only path (the b_HtM precedent `:844/:609`) — `c_hat` unchanged, `tr_H_real_gap` NOT in the companion → regen-free.** Skip the AU-rejected property/fin-wealth income leg. Data: ABS 5206 T20 (COE vs social-assistance benefits, real). Likely weak quarterly identification → CALIBRATE `b_HtM_tr~0.45 > b_HtM_lab~0.25` (HILDA/RBA liquidity-constraint), weighted sum = 0.32.

**(b) Wage-level EC.** **Correction (HIGH BK risk) — make the FLOW path PRIMARY, not fallback.** Load the existing FLOW `rw_gap` (`:2421`, =0 at SS, proven bounded) into `pi_w` (`:2026`) with a small negative coefficient — no new state. The cumulated `rw_lev_gap` is a candidate near-I(1) (the `lambda_toti=0` accumulator-drift failure mode at `MODEL_HISTORY:382`: `pi_w`/`piQ`/`dln_prod` do not co-move 1:1 off-SS) — build it **only with its own error-correction term** and only after a full multi-shock Q200 reversion check; keep `lambda_rw≤0.05`. IMPOSE the dis-inflationary sign (real wage above productivity dampens `pi_w`). Data: existing `rw_gap` from WPI/AENA + GDP-per-hour. ESTIMATE `lambda_rw` (~−0.02 to −0.05) or calibrate 0.03 (FR-BDF wage-norm).

**(c) Food sub-index dynamics.** `pi_au_food = rho_food*pi_au_food(-1) + (1-rho_food)*[delta_food_piQ*piQ_dom + (1-delta_food_piQ)*pibar_au + delta_food_pcom*(...)] + delta_food_w*(pi_w-pibar_au)` (`:2514`). IRF-moving small (food=17% CPI → `pi_au` → Taylor). SS-invariant. **Correction — the food estimator (`estimate_cpi_components.m`) currently loads no wage series:** add the WPI(6345)/AENA(5206) join for `delta_food_w` (likely small/zero — food prices are world-commodity + retail-margin driven). ESTIMATE `rho_food` (~0.3–0.5).

**(d) Govt-consumption deflator re-point.** `pi_g = rho_pg*pi_g(-1) + alpha_pg*(pi_w_nmk - prod_pub) + (1-rho_pg-alpha_pg)*pibar_au + eps_pg` (`:2346`), `prod_pub≈0` (Baumol); fix the stale `rho_pg=0` FR-BDF Eq92 comment. **Correction (review) — NOT bit-identical:** verified live chain `pi_g → p_Qg_level (:1534) → pQ_level (:1532, w_pq_nmk=0.1849) → piQ/piQ_dom → pi_c (:2297)/pi_w (:2026) → pi_au → Taylor`. **Reclassify (d) as IRF-MOVING** (small, ~0.18 VA-share weighted); delete the bit-identical claim; report the small expected sign (`pi_w_nmk` is a smoothed follower → `pi_g` slightly more inertial). **(c)+(d) couple** (`pi_au_food` reads `piQ_dom`) — ship in the same batch or sequence + re-baseline; coordinate with W5.

**(e) Revenue-side fiscal stabiliser.** `tau_X_gap = rho_tau_X*tau_X_gap(-1) + alpha_tau_X*yhat_au(-1) + eps_tau_X` (X ∈ {GST,PAYG,CIT}, `:2547-2558`), lagged `yhat`. **Document the seam:** live law gets the `yhat` loading, belief stays AR(1) (STRONG_TAYLOR precedent, no regen). This is a RATE channel via consumption (`a_c_PAYG`) + user-cost (`a_rKB_CIT`) only — **NOT a budget stabiliser** until the report-only financing block (Stage 3.3) is live. **Correction — `alpha_tau_CIT*yhat` is a SECOND CIT-cyclicality channel** distinct from the existing commodity-windfall `chi_cit_gdp=0.011`; keep them distinct to avoid double-counting. Likely insignificant quarterly → CALIBRATE `alpha_tau~0.05–0.10` (OECD/ECB automatic-stabiliser elasticity).

**(f) Real long-rate UIP leg.** Add to `s_gap` (`:2154`): `- alpha_s_rlong*((i_10y-pi_c) - (i_us_long-pi_us))`, requiring a new exogenous `i_us_long` (`ibar_us` + fixed US term premium). **Correction (HIGH resonance risk) — use the LAGGED differential** `(i_10y(-1)-pi_c(-1)) - (i_us_long(-1)-pi_us(-1))` to keep it predetermined and avoid the within-period `s_gap↔i_10y↔pi_c` simultaneity. `i_10y` is endogenous → this adds an arc to the documented `i_gap→pv→s_gap→trade→yhat→Taylor` resonance loop (`MODEL_HISTORY:534`, REGIME=1/2-exposed via the live `pv` jumpers). Keep `i_us_long` EXOGENOUS, `alpha_s_rlong` SMALL, add the term to the s_gap **host** (NOT the `pv_i_uip` jumper literal at `:2147`). Sweep (`sweep_sgap.m`), confirm max|eig| + `s_gap` reversion in ALL 3 regimes; demote to a report-only diagnostic if resonance appears. Per s_gap history (AU FX is commodity/short-rate dominated), the loading is likely small/rejected — acceptable.

**New objects.** vars: `tr_H_real_gap`, `rw_lev_gap` (only if built, must verify stationary), `i_us_long`. params per sub-item (see designs). shocks: `eps_tr`, `eps_us_long` (only if `i_us_long` is live).

**Regen + BK.** (b)(c)(d)(f) — **no h_pac/belief-VAR regen** (host-only terms in non-PAC/report-only hosts; (f) backward host term, not the jumper literal). (a) host-only path → regen-free; (e) live-vs-belief seam → no regen. Only the optional companion paths for (a)/(e) trigger the full `regen_hpac.m`+`build_pv_var.m`+`patch_hpac.py` chain. **New-state reversion gate** for `tr_H_real_gap`/`rw_lev_gap`/`i_us_long` (Q200, all shocks). 3-regime BK after each sub-item.

**Expectation.** (d) **IRF-moving** (corrected). (a,b,c,e,f) IRF-moving small; expected signs: (a) transfer shock moves `dln_c` > equal wage shock; (b) real wage above productivity dampens `pi_w`; (c) headline `pi_au` slightly more persistent; (e) procyclical tax rate (via consumption/user-cost only); (f) real-long widening → AUD appreciation.

**Verification gates.** 3-regime BK each sub-item; new-state Q200 reversion (kappa_nfa/hysteresis gate); IRF-moving signs reported; monetary `yhat_au` 100bp trough stays ~−0.32 to −0.35% (attribute any larger move); regen correctness only if companion path taken; identity/SS clean; `check_moments.m` ratios O(1) for `dln_c, pi_w, pi_au, s_gap`.

**Effort: L** (bundle; (b-flow)(c)(d)(f) cheap/no-regen first, then (a)(e) host-only).

---

### W9 — Bounded live current account / trade balance (C1/C2)  · Phase 5 · YELLOW · gated, last, after W6

**Objective.** Promote the report-only external block (`tb_gap/nfa_gdp/inc_out_gap/gni_gap`, `:2169-2179`, `kappa_nfa=0`) into a **bounded, stationary, BK-safe** CA/trade-balance representation that feeds **reporting and a GNI/GDI gap leg only — NOTHING live** (explicitly NOT consumption; C3 NFA→C is AU-rejected). Add (a) a stationary CA/GDP gap `ca_gap` built from the existing stationary trade gaps + ToT + primary-income leg, and (b) a SMALL stock-EC on the NIIP accumulator `-theta_nfa*(nfa_gdp(-1)-nfa_gdp_ss)` so NIIP/GDP mean-reverts (turning `nfa_gdp` from bounded-but-shifting I(1) into a genuinely stationary gap). **Correction (review) — re-label C1/C2/C3** to avoid collision with the audit headline C1 (inflation-anchoring rule); cite audit `:154-156,202`.

**New objects.** vars: `ca_gap` (stationary, SS=0); MODIFY `nfa_gdp` (add the stock-EC term); OPTIONAL `nfa_price_reval` (report-only). params: `theta_nfa` (~0.01–0.03/q, the load-bearing param), `nfa_gdp_ss` (=0 in gap form), `w_ca_inc`, optional `nfa_price_reval_load`. shocks: none.

**Data + estimation.** All in-repo: `abs_5302_iip_niip.xlsx`, `abs_5302_bop_summary.xlsx`. New `estimate_external_nfa.m` (clone `estimate_sovereign_premium.m` plumbing; nominal GDP = `abs_5206_vol.csv` col124 × `abs_5206_ipd.xlsx`). **IMPOSE** `ca_gap` as an accounting identity built from existing stationary trade gaps (stationary by construction). **CALIBRATE** `theta_nfa` from the ABS-5302 NIIP/GDP half-life (AU NIIP/GDP highly persistent → slow positive). **ESTIMATE** `nfa_reval` from the clean FX-revaluation identity (regress ABS-5302 `A3484238T` on d(AUD/TWI)), replacing the 0.45 calibration. **Correction — confirm the exact series IDs** (`A3484235K/236L/237R/238T`, `A3533808F/A3533958L`) against the `.xlsx` Data1 sheets (`readcell` month-first; `load_abs_csv_col` day-first).

**Regen + BK.** **NO h_pac, NO belief-VAR/pv_* regen** (review-verified: none of the external vars in the 8-var belief-VAR, any PAC RHS, or any `pv_*`). `ca_gap` is a static stationary identity (zero new eigenvalue). `theta_nfa>0` moves the `nfa_gdp` root from 1.0 to `1-theta_nfa<1` — strictly BK-improving, not a new I(1). `alpha_i<1` nominal determinacy untouched.

**Expectation.** Stage A (add `ca_gap` report-only, `theta_nfa=0`) **bit-identical**. Stage B (`theta_nfa>0`) IRF-moving for `nfa_gdp` ONLY (now reverts); `yhat_au/pi_au/s_gap` bit-identical (still feeds nothing live).

**Risks + mitigations.**
- *Scope creep into C3 (HIGH):* keep `kappa_nfa=0`; `ca_gap`/`nfa_gdp` feed only reporting + GNI/GDI display. State prominently as the user-gating reason.
- **Correction (units trap, load-bearing) — `ca_gap` mixes classes:** `inc_out_gap` is PERCENT-of-GDP (`pcom_gap` percent + `100*q_m_gap`), while `x_gap`/`m_*_gap` are FRACTION (×100). The existing `tb_gap` (`:2170`) already carries this latent inconsistency. **Pick ONE class (pp-of-GDP), convert every leg explicitly, validate vs ABS-5302 CA/GDP magnitudes** — this is the `kappa_mqc`/`kappa_w`/`dln_ph` bug-class.
- *Mis-calibrated `theta_nfa` (MED):* calibrate from the empirical half-life; sweep `probe_nfa_dd.m` (H=600); bound by the `check_bk.m` nfa-tail-drift test.
- *I(2)-boundary trade refactor (MED):* keep `ca_gap` built ONLY from stationary gaps + ToT, NOT nominal value levels (the atomic value-level refactor is deferred).
- *`nfa_gdp_ss≠0` (LOW):* keep =0 in gap form; a non-zero anchor needs the SS-block line near `:2831` + re-verify `ss_ok`.
- *M7 sign convention (LOW):* re-derive `ca_gap` so depreciation → improving CA; validate vs ABS-5302 `A3533808F`.

**Verification gates.** Stage A bit-identical (`yhat_au` eps_i peak == −0.29% hybrid / −0.3492% VAR); Stage B 3-regime BK (incl. nfa-tail-drift <0.05); stationarity win (`probe_nfa_dd.m` H=600 — `nfa_gdp` reverts toward `nfa_gdp_ss`, monetary level +0.51%→~0); LR money-neutrality preserved (`yhat_au/pi_au/s_gap` bit-identical theta_nfa=0 vs >0); `kappa_nfa` REMAINS 0 (asserted in `results_external_nfa.txt`); sign-convention check.

**Effort: L** (machinery + ABS-5302 data + BK-safety gate already exist; this is promotion + stock-EC + one estimator. Stage A is S, Stage B is M; the value-level refactor + live SFC feedback are deferred). **User-gated: ratify the IRF-moving stationary-CA spec before building.**

---

## 4. Cross-cutting risks & guardrails

These recur across nearly every item; bake them into each commit's checklist.

1. **No new live I(1) / non-mean-reverting state — the cardinal BK rule.** Every new state must be a stationary AR(1)/gap with `|rho|<1`, SS=0, and lagged forcing (the `q_m_gap`/`yhat_nmk_gap`/`lev_nfc_gap` family). The repeated failure mode is the `kappa_nfa`/hysteresis/sovereign-premium wall (a permanent level shift breaks gap-reversion). **Specific live hazards flagged by review:** W1 `uc_k_gap` (provably stationary because `lambda_ibar=0.985<1`); W3 `u_star_gap` (`rho_ustar<1`, never 1.0); W8(b) cumulated `rw_lev_gap` (the `lambda_toti=0` accumulator-drift mode — use the FLOW `rw_gap` as primary); W9 `theta_nfa>0` (strictly BK-improving). Verify with a 200q/600q multi-shock reversion check (`probe_nfa_dd.m`, `diag_eig_mode.m`), not assertion.

2. **The forward-summed-`pv_i` amplifier / s_gap-resonance family.** Wiring `wacc` (which in REGIME 1/2 carries the forward-summed `pv_i` jumper) or `i_10y` into demand re-introduces the amplifier that forced `alpha_c_r→0` (`MODEL_HISTORY:185`) and the un-insulated pure-VAR blow-up (`:534`). **W1 must run full-MCE FIRST** and treat the `rho_wacc` smoother as baseline. **W6/W8(f) must stay backward** (load `yhat_au(-1)`/lagged differentials, never a new forward jumper or `pv_*` for the term premium / UIP leg). Run all 3 regimes even when no PV is touched.

3. **The two-class units doctrine (the ×100 trap).** Percent-class (`pi_*`, `i_*`, rates) vs fraction-class (gaps, `dln_*`) must never be mixed without an explicit `/100` or `×100`. This is the single most recurrent bug (`kappa_w`, `okun_coeff`, `dln_ph`, `kappa_mqc`, `b_us_pcom`). **Flagged in W1** (`uc_k_gap/100`), **W3** (`okun_coeff` rescale in both `au_pac.mod` and `aux_consumption.mod`), **W4** (`alpha_lfp_u`/`alpha_h_y` class), **W6** (`beta1_tp` native fraction units — else silent no-op), **W7** (the BLOCKING data-mapping fix: divide 5 fraction-class observables by 100; make the doctrine-sanity gate blocking), **W9** (`ca_gap` percent/fraction leg mismatch). Cross-check with `classify_scale.m`/`check_moments.m` (ratios O(1)).

4. **Belief-VAR self-consistency vs regen scope.** Decide explicitly, per item, whether a change touches a PAC **target** (→ `regen_hpac.m`+`patch_hpac.py`), a belief-VAR **state law** (→ `build_pv_var.m`), or only a **host** equation (→ no regen). **`regen_all_artifacts.m` only saves IRFs/charts — it does NOT regenerate pv/h_pac literals** (corrected in W3/W4). When the realized law diverges from the belief law (W1 M8 seam, W5 companion `pi_au_gap` proxy, W4 participation leg, W8(e) tax seam), document the seam (the precedent template). **W5's `pi_au_gap(-1)` companion proxy is the load-bearing fix** — verify the spliced literals actually CHANGED post-regen, else the coupling didn't take (the audit-H1 failure mode).

5. **Calibrate-don't-impose when AU data rejects.** The retired "nothing calibrated" rule: IMPOSE the theory target/sign, ESTIMATE the speed, CALIBRATE to an RBA/ECB/OECD/HILDA anchor where AU quarterly data is unidentified or wrong-signed. **Never impose a wrong-signed estimate (the `kappa_w` lesson).** Anticipated calibrations: W1 `a_rKB_uc`, W3 `rho_ustar`, W4 `alpha_lfp_u`, W5 `omega_pibar`, W6 `beta1_tp`, W8 (a/e/f), W9 `theta_nfa`. Conversely, **do not re-mute a ratified estimate** — W3 must not take the "true-Okun ~0.45" step (it re-imposes the flatness the 2026-06-14 audit forbade).

6. **Pilot small → verify bit-identical → flip the IRF-moving step → regen → gate.** Stage every IRF-moving change behind a report-only/bit-identical first commit where feasible (W4 report-only stages, W9 Stage A, W7 OPS=0, the wealth-channel B0 / Phase-3 levels-infra precedent). Diff generated files / `compare_irf.m` to prove bit-identicality. **Re-run the full 3-regime gate (`check_bk` REGIME=2, `-DREGIME=1`, `check_bk_var` REGIME=0) after every commit** — `n_exp==nfwd`, max|eig| in band (HYBRID ≤1.088 with the thin ~0.0012 headroom, MCE ≤3.0), monetary `eps_i` IRF reverts.

---

## 5. Recommended first move

**Start with W6 (term premium), shipping D2 first.**

Why it is the single best opening move:
- **It is the only GREEN item** — the adversarial review found no corrections that block it (only FRED downloads and the `beta1_tp` native-units re-derivation). Everything else is YELLOW.
- **It is regen-free** — verified: no h_pac regen, no belief-VAR/pv_* regen (`build_pv_var.m:51` already fixes the term premium). This removes the most expensive and error-prone step in the entire programme, so it is the lowest-risk way to exercise the full edit→3-regime-gate→IRF-disclosure loop once before tackling the regen-heavy items.
- **It is the natural anchor of the Phase 1 financing bundle.** W6 makes `i_10y = pv_i + tp` cyclical and globally-linked; W1 then wires that long rate into investment, and W2 re-balances the maturity mix. Doing W6 first means the term-premium channel is already built and gated when W1 turns it on — and if W1 slips, W6 still stands alone as a clean, defensible win.
- **D2 (the US-spillover leg) is the cleanest possible start within W6**: `ustp_gap` is a textbook stationary exogenous AR(1) (the `yhat_us`/`ibar_us` family), `beta2_tp` is the better-identified leg (AU 10Y tracks UST), and it carries no resonance risk. D1 (the domestic cyclical leg) is then gated behind a sign-check and a re-derivation of `beta1_tp` in native fraction units, with the halve-then-zero ladder ready.

Concretely: download FRED `ACMTP10` + `DGS10` into `data/`, write `estimate_term_premium.m` (clone `estimate_financial_persistence.m`), estimate `rho_ustp`/`eps_ustp` std + `beta2_tp`, add the `ustp_gap` state + `eps_ustp` shock with `beta1_tp=0`, run the 3-regime gate, confirm `+eps_ustp` raises `i_10y` and mildly contracts `yhat_au` and that all `pv_*` literals are byte-unchanged. Then turn on D1 as a second commit.

# LAYER C & D SCOPING — Wealth-Anchored Consumption Target + SFC Household Loop
**WEALTH_INCOME_CONSUMPTION_LAYERS_CD_SCOPING_2026-06-19.md**
Status: SCOPING (deliverable). Supersedes the Layer-C/D stubs in `WEALTH_INCOME_CONSUMPTION_PLAN_2026-06-18.md` §§3–4,6.
Inputs: 6 structured investigations + 10 adversarial verdicts (VC1×2, VC2×2, VC3×2, VC4×2, VC5×2). Baseline gate captured live this session: REGIME=0 PASS, max|eig(T)|=1.0, monetary trough −0.2625%@Q8, end −0.0096% (|end|/early-peak=0.037).

---

## 0. BOTTOM LINE

Layers A/B/housing put **three reverting income gaps** (`wt_H_real_gap`, `tr_H_real_gap`, `prop_H_real_gap`) and a **reverting financial-wealth gap** (`fw_gap`) into consumption via the SHORT-RUN equation (`:1709`), where they have **no long-run effect** because they revert. Layer C moves wealth from that SR term into the I(1) **cointegrating LR target `c_hat` (`:1716`)**, giving wealth a genuine long-run MPC for the first time — the actual ECB-MC OCOR structural change. Layer D builds the **stock-flow-consistent accumulation loop** (income → savings → wealth stock → revaluation) that feeds C the stock. The adversarial work **refutes two of the five crux claims as worded and qualifies a third**, sharpening rather than blocking the plan: the safe Layer C is **wealth-anchor + SMALL income legs**, not the full ECB labour-dominant weighting; the SFC loop is **buildable in gap space today** and is NOT hard-blocked on the nominal-P·Q go-live; and `theta_nfa` alone does NOT make the external leg robust.

### Verdict per layer

| Layer | Risk | Effort | RECOMMENDATION |
|---|---|---|---|
| **C** (wealth-anchored OCOR target) | **med** (governed by loading magnitude, not form) | **M–L** (C0–C2 single-session each; C3 multi-session if regen) | **DO — reduced/bounded variant.** Ship the wealth anchor + a SMALL labour-income leg via the documented-seam (no-regen) route. This is the highest-value, lowest-risk faithfulness win available. **Do NOT** impose ECB TWR=1 or ECB labour-dominant betas — both refuted (BK-infeasible AND 3–25× over the AU data). |
| **D** (full SFC household loop) | **highest** for the full/external form; **low** for D-lite | **XL** full; **M** for D-lite | **DEFER the full external/NFA form; DO "Layer D-lite" standalone.** Activate the existing report-only `b_H`/`w_H`/`yf_H` scaffold + a bounded share-of-GDP saving identity + a flow-accumulated *domestic* wealth stock. The full accounting-grade nominal-levels DIN reconstruction + the `kappa_nfa>0` external leg **fold into the nominal-P·Q migration** (need the FX competitiveness stabiliser that lives there), NOT because the nominal primitive is required for the loop (it is not) but because the external **stabiliser** is. |

**The single sequencing call:** Layer C (bounded variant) is **higher-value and lower-risk than full Layer D** and should go first. D-lite is a parallel, regen-free, reversion-safe track. The OCOR-with-forward-PVs (C3) and the NFA-closed SFC (D-full) share one belief-VAR regen and one external-stabiliser dependency — bundle them, gate them, and do them last (or never, if D-lite proves the terminal deliverable, which the data weakness suggests).

---

## 1. LAYER C — WEALTH-ANCHORED OCOR CONSUMPTION TARGET

### 1.1 What is actually changing (the substantive content)

`c_hat` (`:1716`) is the **I(1) near-cointegrating consumption LEVEL target** — the direct ECB OCOR analogue. It loads the cumulated I(1) potential-output base `(ln_QN_cyc−ln_QN_g)*a_c_y`, `a_c_y=0.419 ≈ 1−rho_c_aux`, i.e. near-unit long-run elasticity to permanent income; `ln_c_level` is the stationary (SS=0) gap that error-corrects to it via `b0_c*(c_hat(-1)−ln_c_level(-1))`, `b0_c=0.2307`. Wealth **currently enters ONLY the SR equation** (`alpha_c_w*wealth_gap`, `=0.03`, `:1709`) and therefore has **zero LR MPC in the cointegrating sense** — `wealth_gap` reverts (`rho_w=0.90`, `kappa_nfa=0`), so the consumption-level bump fully unwinds. **Layer C = move the wealth loading into `c_hat`.** That is the whole substantive change; the algebra is trivial, the constraints are not.

### 1.2 The proposed `c_hat` reformulation (AUSPAC deviation form)

```
c_hat = rho_c_aux*c_hat(-1)
      + (ln_QN_cyc(-1)-ln_QN_g(-1))*a_c_y          // EXISTING I(1) permanent-income base (the OCOR log(TWR)+trend anchor)
      + (i_gap(-1)/100)*a_c_i + (pi_au_gap(-1)/100)*a_c_pi
      + u_gap(-1)*a_c_u + yh_ratio_hat(-1)*a_c_yh + tau_PAYG_gap(-1)*a_c_PAYG
      + a_c_w * wealth_gap(-1)                       // NEW: wealth anchor (bounded reverting composite)
      + beta_cl * (wt_H_real_gap(-1) - wealth_gap(-1))   // NEW: labour permanent-income DEVIATION leg
      + beta_ct * (tr_H_real_gap(-1) - wealth_gap(-1))   // NEW: transfer leg
      + beta_cp * (prop_H_real_gap(-1) - wealth_gap(-1)) // NEW: property leg (likely DROPPED — wrong-signed on AU)
      + eps_var_c;
```

This maps the ECB OCOR line 92 [`log(OCOR)=log(TWR)+c+Σ de_beta_cons_i*(log income_i − log TWR)+trend`] term-for-term: the EXISTING `(ln_QN_cyc−ln_QN_g)` base is the `log(TWR)+trend` anchor, `a_c_w*wealth_gap` adds the cyclical wealth tilt, and the `(income_gap_i − wealth_gap)` legs are the ECB deviations-from-wealth (the homogeneity normalisation). All new regressors are **mean-zero/reverting**, so `c_hat`'s I(1) trend stays set by `ln_QN_cyc`; the new legs only tilt the cyclical target.

### 1.3 Reversion-safety verdict — **GO, but ONLY in the small-calibrated, wealth-dominant variant** (cite VC1)

VC1 is verdict **MIXED**, and the refutation matters:

- **The reversion ARCHITECTURE is verified and correct.** `wealth_gap` injects **no new unit root**: `ph_gap` reverts at effective root `1−lambda_ph=0.81` (the `−lambda_ph*ph_gap(-1)` EC term lives inside the `dln_ph` law at `:2785`, `lambda_ph=0.1840` t=−4.29 — *not* a damping term on the `ph_gap=ph_gap(-1)+dln_ph` RW line, a misread the adversary flagged); `fw_gap` reverts (`rho_fw=0.802`); `kappa_nfa=0`. So loading these on the I(1) `c_hat` LEVEL injects a **persistent-but-stationary forcing**, not a unit root → `max|eig(T)|=1.0` preserved structurally; `yhat_au` reverts because each leg → 0 when shocks die.

- **REFUTED sub-claim #1 — "near-unit cointegrating loading."** The dossier's own strongest evidence (`aux_consumption.mod:75–79`, verified) is that a near-unit loading on the analogous persistent term `yh_ratio_hat` **breaks Blanchard-Kahn** (edim 5→7, explosive ~1.7 consumption-output multiplier) — exactly why `a_c_yh` was calibrated DOWN to 0.10 (`:3447`). **BUT** one adversary empirically swept the loadings and found the BK caveat is **specific to `yh_ratio_hat`** (an amplifying object, output gain ~1.71) and does **NOT transfer to `wealth_gap`** (a bounded non-amplifying forcing): `a_c_w` held BK and reversion across `0..0.419` in REGIME=0 and up to **1.5** in REGIME=2 HYBRID (peak only deepened −0.2625%→−0.3375%). So for the WEALTH leg, even a near-unit loading is mechanically feasible. The binding constraint on `a_c_w` is therefore **not** BK — it is the **DATA** (§1.5: AU free wealth elasticity ~0.12–0.20, MPC ~0.6c, so ECB TWR=1 overstates ~3–5×).

- **REFUTED sub-claim #2 — the 3-way income split is reversion-safe at ECB weights.** The second adversary's sweep is decisive: routing the **labour** leg `beta_cl*(wt_H_real_gap(-1)−wealth_gap(-1))` into the LR target **degrades `yhat_au` reversion at any non-trivial loading** — `beta_cl=0.10` fails the reversion bar (|end|/peak=0.124>0.10), and `beta_cl=0.80` (the ECB/estimated labour-dominant weight) produces a **pathological sign-flipped oscillatory hump (+0.59%@Q31 — tightening *expands* output after ~3yr) that never settles**. Root cause: `wt_H_real_gap` loads on `yhat_au` (`alpha_wtH_y=0.50`), reconstructing the exact consumption→output→income amplifying loop that forced `a_c_yh` down to 0.10. **BK (n_exp==nfwd, eig band) stays satisfied throughout** — so the "max|eig=1.0 preserved" clause is true — but the **reversion clause is false** once the income split is loaded at ECB-faithful strength.

**NET VERDICT:** GO with `a_c_w` calibrated small (start 0.02–0.08, ratchet under the gate against the |yhat_au(Q200)|<~0.026% reversion ceiling) **and** the income legs **capped at ~0.10** (mirror `a_c_yh`), labour leg especially. The safe Layer C is **wealth-anchor + small income legs, NOT the full ECB labour-dominant OCOR weighting.** This survives the investigations' GO-with-small recommendation; it refutes VC1's literal "3-way income split is reversion-safe."

### 1.4 Belief-VAR-regen decision — **SHIP AS A SEAM, no regen required for C0–C2** (cite VC2)

VC2 is verdict **SUPPORTED** (both adversaries). The frozen `h_pac_c_var_*` literals (`au_pac.mod:899–918`) are produced by `build_pv_var.m` (lines 11,54) purely from the **companion Φ of the belief law `var_c`** (`aux_consumption.mod:185`), **NOT** from the realized `c_hat` law (`:1716`). Adding `wealth_gap`/income-gap regressors to the realized `:1716` leaves Φ and the h-vector **byte-unchanged**, provided the new objects are **not promoted to belief states** (i.e. `aux_consumption.mod`'s `var_model` block is untouched). Two decisive precedents:
- **Realized-vs-belief divergence ALREADY ships for `c_hat` itself**: realized `c_hat` loads the I(1) `ln_QN_cyc`; belief `var_c` loads the stationary aggregate gap — explicit `:1721` disclosure.
- **The exact seam invoked**: `tau_PAYG_gap` realized law (`:2901`) carries an `alpha_tau*yhat_au(-1)` auto-stabiliser its belief law (aux:176) omits — "documented seam, no regen." `tr_H_real_gap`/`prop_H_real_gap`/`fw_gap` are all explicitly "Not in the belief VAR, no regen." Grep confirms `wealth_gap`/`fw_gap`/`nfa_gdp` have **0** belief h-literals.

**A regen is forced ONLY by the path C does NOT take** — promoting `wealth_gap` (or `ph_gap`/`fw_gap`) into `var_c` (enlarging Φ, re-deriving all ~24 `h_pac_c` literals **AND all 5 shared PV companions** `pv_yh`/`pv_r_lh_gap`/`pv_i`/`pv_i_uip`/`pv_u_gap`, since `build_pv_var.m:38–44` shows they share one Φ). That is C3 only.

**The honest cost (qualifier, not refutation):** the seam route makes agents' `pac_expectation_pac_c` forecast of `c_hat` **blind to the wealth channel**. The realized LR relation becomes OCOR-aligned; the *expectation* of it is not. ECB's OCOR is a forward PAC target (EDIRL/EDIRP are discounted-expectation objects), so this is a genuine semi-structural departure — disclose it, consistent with the existing `:1721` and zero-`wt_H`-literal asymmetries. Full forward-OCOR fidelity is the (deferred, gated) C3 regen.

### 1.5 Data / estimation approach + identifiability fallback (cite VC3)

VC3 is verdict **MIXED** (both adversaries) — the operative recommendation survives, the strong-form identifiability claim is refuted.

**Estimator:** write `data/pac_blocks/estimate_ocor_consumption.m`, copying `estimate_fin_wealth_layerB.m`'s `xs()`/loader scaffold. Regress on **log-LEVELS** (the level-vs-difference lesson: this is a stock/level cointegration; a first-difference spec rejects, as the prior housing-wealth FD rejection showed). All series verified present, DAY-first dates via `load_abs_csv_col`:

| Object | ABS series | File |
|---|---|---|
| Real labour income | A2302915V comp + A2302914T mixed income / p_C | abs_5206_household_income.xlsx (n=266) |
| Real transfer income | A2302924W total secondary receivable / p_C | " |
| Real property income | A2302916W total property receivable / p_C | " |
| Consumption deflator p_C | A2303940R | abs_5206_ipd.xlsx |
| Real consumption vol | col 87 | abs_5206_vol.csv |
| Housing wealth (HWN) | A83728305F residential land+dwellings | abs_5232_household_balance_sheet.xlsx (n=150, BINDING) |
| Financial wealth (FWN) | A83722657A | " (Layer B series) |

**What the data show (reproduced exactly by both adversaries):** EG-t=−4.77 (3-income), `beta_l=+0.82` (t=12.2, robust positive), `beta_t=+0.11` (t=3.5, robust positive), property **wrong-signed/insignificant** (net −0.044 t=−2.8; gross −0.008 t=−0.4 — same Layer-A interest-cycle failure), **free wealth loading only 0.12–0.20** (MPC ~0.6c), `R²=0.989`, `cond=5070`, `corr(lab-twr,trn-twr)=0.94`, subsample `beta_l` swing 0.65→1.27.

**REFUTED — "cointegration robustly identified past the −4.3 critical":** the EG residual test is a **bare Dickey-Fuller** (no augmentation) on a residual with **DW=0.52** (severe serial correlation); the in-script critical comment (~−3.4) used the WRONG no-regressor DF value. Against correct MacKinnon EG criticals (with-trend, k=3: 1%≈−4.75, 5%≈−4.20), −4.77 only **barely** clears 1%, and **under mandatory augmentation it FAILS to reject no-cointegration** (with-trend EG-t falls to −3.60 at p=4; labour+transfer-only −3.43). The cointegration is **borderline and lag-fragile**, not the clean result the headline projected.

**SUPPORTED — the operative half:** all 5 series confirmed I(1); the labour leg is strongly signed/significant across every spec; the property leg is weak (consistent with Layer A); the free wealth loading is small. So you **can pin sign + order-of-magnitude; you cannot pin the vector.**

**IDENTIFIABILITY FALLBACK (the recommendation):** per the project IMPOSE-theory-target / calibrate-where-unidentified policy — **estimate FORM/SIGN, CALIBRATE MAGNITUDE.** Impose `beta_l≈0.8` and `beta_t≈0.12` (robust on the level-OLS) **but cap the loadings at ~0.10 for reversion** (§1.3); **DROP property** (or impose ECB `beta_p>0` and disclose the AU-sign contradiction); **calibrate `a_c_w` small** (0.02–0.08, bridging the AU free estimate ~0.6c and the RBA ~3c housing / ~6–9c financial anchors). **REFUTED — "imposing ECB betas as an acceptable fallback":** imposing ECB TWR=1 / labour-dominant magnitudes is both **quantitatively wrong (3–25× the AU data)** AND, per §1.3, **reversion-infeasible** for the income legs. Do NOT impose ECB magnitudes; impose ECB STRUCTURE.

### 1.6 Layer C sub-phasing (mirrors the A/B INERT→calibrate→verify template)

| Sub | What | Tag | Gate |
|---|---|---|---|
| **C0** | Add the 4 OCOR legs to `c_hat` (`:1716`) with `a_c_w=beta_cl=beta_ct=beta_cp=0`. Declare/init 4 params. Add the `:1721`-style disclosure comment that the new regressors are NOT `c_hat` belief states (`:1704` literal unchanged). | **BIT-IDENTICAL** | check_bk_var REGIME=0 byte-identical (trough −0.2625%@Q8 reverts, max\|eig\|=1.0); check_bk REGIME=2 n_exp==nfwd. |
| **C1** | Turn on the WEALTH leg: ramp `a_c_w` 0→[0.02,0.08] in 2–3 steps to the RBA housing-MPC anchor. **Decision point:** retire SR `alpha_c_w` (pure LR target, cleanest OCOR) vs keep it as a fast-adjustment overlay (recommend RETIRE — ECB puts wealth in the target only; keeping both double-counts). | **IRF-moving** | Both gates; \|yhat_au(Q200)\|<~0.026%; house/fin-wealth boom → consumption + and reverts; check_moments dln_c sane. |
| **C2** | Turn on the income DEVIATION legs `beta_cl/ct/cp` as `(income_gap_i − wealth_gap)`, **capped at ~0.10** (NOT ECB ~0.8 — refuted §1.3). Impose `beta_l≈0.8`-shaped *relative* weighting but scale the absolute loading small. **Decision:** keep SR HtM terms (liquidity-constrained share, `b_HtM=0.32`) AND add small LR legs (permanent-income share) — the two-agent/TANK reading — OR substitute. Recommend KEEP HtM + add small LR (no double-count if the LR legs stay small). DROP property leg. | **IRF-moving** | Both gates; ALL 69 shocks revert (the labour-leg oscillation test — if any non-trivial labour weight flips the IRF sign, back off); closure wedge immaterial. |
| **C3** | OPTIONAL/GATED — true per-source forward PVs (EDIRL/EDIRP): 3 `pv_wt/pv_tr/pv_prop` blocks mirroring `pv_yh`, swap the AR(1) gaps for discounted-PV companions. **Promoting them to belief states forces the multi-session `build_pv_var` regen** (~24 `h_pac_c` literals + all 5 PV companions). | INERT-able (PVs unused) → **structural** at swap; **regen if belief-promoted** | Stage-1: regen-with-zero reproduces old literals to 1e-12 (bit-identical proof). Stage-2: both gates + full 3-regime re-pin. |
| **C4** | Docs: flip crosscheck §4 #7 "reduced-form vs OCOR" → "OCOR-aligned (bounded-wealth variant)"; note residual divergence (bounded reverting `wealth_gap` vs ECB I(1) TWR; NFA gated; beliefs wealth-blind). Update MEMORY. | **doc-only** | none |

---

## 2. LAYER D — SFC HOUSEHOLD ACCUMULATION LOOP

### 2.1 The SFC loop mapped to existing AUSPAC objects

AUSPAC **already ships the ECB SFC accumulation loop in deviation form**, report-only, in the 4-sector financing block — the household leg is `b_H`/`w_H`/`yf_H` (verified this session, `au_pac.mod:2836–2849`):

| ECB-MC | AUSPAC object | Line | Notes |
|---|---|---|---|
| DE_HH_DIN (disposable income) | `yf_H` (interest+transfer income analogue) | :2812 | + the 3 income gaps `wt_H/tr_H/prop_H` (DINL/DINT/DINP) |
| DE_HH_B9N (net lending / GSN−inv) | `b_H = w_c*(yhat_au−(dln_c−g_c)) − w_ih*(dln_ih−g_ih) + rate-gap term` | :2837 | built ENTIRELY from stationary deviation flows |
| DE_HH_TWN (net-worth stock) | `w_H = 0.98*w_H(-1)+0.02*ss+b_H` | :2849 | **root 0.98 — BOUNDED/REVERTING accumulator** |
| TWR=(FWN+HWN)/COD | `wealth_gap` (bounded composite) | :2938 | smoothed price/cyclical gap, NOT yet a flow-accumulated stock |
| FWN revaluation | `fw_gap` rate/equity loadings (`alpha_fw_i=−0.675`) | :2936 | reverting, Layer B |
| HWN PIM revaluation | `ph_gap` + residential-inv | :2790 | reverting |
| 4-sector closure | `b_ROW = −(b_F+b_G+b_H+b_N)` | :2855 | the ONLY live consumer of the block |

The block **feeds nothing live** (only `b_ROW` closure) and is documented BIT-IDENTICAL/report-only. So Layer D is primarily an **INERT→live flip of an existing scaffold + build out the income-source flows**, NOT a from-scratch nominal rebuild. What is MISSING vs ECB: the **accounting tie** (income-gaps sum → savings flow → wealth-stock increment) and the **flow-accumulated stock** (replacing the smoothed-price `wealth_gap` inputs with a `w_H`-style accumulator).

### 2.2 Nominal-P·Q-primitive prerequisite — **NOT hard-blocked** (cite VC4)

VC4 is verdict **MIXED** (both adversaries) — its **central assertion is REFUTED**, only the narrow external/accounting-grade sub-leg supports "hard-blocked."

- **REFUTED — "a faithful SFC household loop cannot be built in bounded gap space and must wait for P2/P3."** Direct code refutation: the `b_H`/`w_H`/`yf_H` deviation-form SFC loop **already ships and the production gate passes with it live** — and it has **ZERO nominal-level infrastructure** (grep for any "comp/head × employees" wage-bill returns nothing; the whole household machinery is gap-form). The migration's own core finding (`NEXT_PROJECT_nominal_PQ_migration:159–164`) is that endogenous nominal shares are **intrinsically 2nd-order** (product of two SS-zero deviations, first derivative identically 0 at order=1); the SFC loop lives in **first-order gap dynamics** and provably cannot depend on the order≥2 live-share primitive. One adversary empirically extracted the report-only SFC IRFs to a 100bp `eps_i`: the income/saving flows and bounded gaps revert cleanly (`b_H` |Q200|/peak=0.05, `yf_H` 0.046); the root-0.98 `w_H` stock is slow but **provably stationary** (Q200=+0.186 → Q500=−0.0096 → Q2000=0, projects onto NO unit root). **The nominal aggregates are ALSO already native/first-class** (commit 8dc5c46: `ln_YEN/CN/IBN/...`); migration gap #1 is closed and stale.

- **SUPPORTED kernel (why MIXED):** the genuinely-nominal-LEVEL variant ECB-MC uses — accounting-grade DIN reconstruction (DE_WAN wage bill = comp/head × employees, full DE_HH_DIN/DINL/DINT/DINP nominal flow identities, crosscheck #10) — has no AUSPAC counterpart and **would** need nominal levels the order-1 deviation form lacks. **AND** the `kappa_nfa>0` external leg needs the FX machinery the migration carries. So for the **maximal/accounting-grade + external variant**, the nominal primitive (and more importantly the stabiliser) IS a prerequisite; for the **achievable domestic D-lite**, it is not.

**VERDICT:** the binding constraint is **mis-attributed**. It is NOT the nominal-P·Q migration (largely orthogonal); it is (a) the **gap-reversion wall on the NFA/external leg** specifically, (b) the **missing FX competitiveness stabiliser**, and (c) **data-gating**. D-lite proceeds standalone today.

### 2.3 Minimal-stabiliser verdict — `theta_nfa` is NOT sufficient; close the competitiveness loop (cite VC5)

VC5 is verdict **MIXED** (both adversaries), **severity-if-wrong HIGH** — the unqualified "WITHOUT a trade-competitiveness stabiliser" is the **refuted overreach**.

- **SUPPORTED half:** for the DOMESTIC subset (housing+financial) and for a `kappa_nfa` kept *small* (≤~0.3–0.5), both gates pass with `theta_nfa=0.05` and the bounded share form, **no stabiliser needed**. One adversary swept `kappa_nfa` live: REGIME=0 reversion ratio 0.038 at `kappa_nfa=0.30` (≈baseline), REGIME=2 degrades monotonically 0.083→0.105 as `kappa_nfa`→1.0. The wall only bites at `kappa_nfa~1.0`. The "+5.14%@100bp" figure is **pre-W9**; post-`theta_nfa`, `nfa_gdp` reverts for `eps_i` in both regimes.

- **REFUTED half (the part that makes D "full SFC"):** `theta_nfa` is a **reduced-form mechanical stock-EC, not an economic stabiliser.** Smoking-gun git timeline: W9/`theta_nfa` (9f1353f) was added **BEFORE** the HYBRID forward-jumper blow-up was measured (`+1136%` nominal / `+499%` real-share, documented at `:2497–2503`, commit 0c18ec3) — i.e. the blow-up was observed **WITH `theta_nfa=0.05` already active.** Bounding/share-normalising fixes the I(2) deterministic-trend wall but NOT the forward-jumper permanent FX/price-level drift. The bounded `tb_gap` (`:2505`) survives only because it is **decoupled from the actual CA**; full SFC closure (household net lending reconciled with the real foreign sector; B_IRN loading the NFA share; `kappa_nfa>0` into consumption) **re-attaches the actual external position and re-opens the blow-up.** **Reference-fidelity refutation:** ECB's DE_NFAN is a *pure unit-root accumulator with NO mechanical EC* — its boundedness comes ENTIRELY from the competitiveness loop (trade responds to CXEDEX/EENX). AUSPAC has the **export half** (`gamma_x`/`b3_x` on `s_gap`, `:2534/:2542`) but **NO `nfa_gdp→s_gap` feedback** (verified this session: `s_gap` at `:2459–2463` is driven only by UIP/PPP/ToT/real-long-rate; `nfa_gdp` appears on a live RHS only in `wealth_gap`, never `s_gap`). The worse-NFA→weaker-AUD→stronger-exports→NFA-recovers loop is **OPEN.**

**VERDICT:** the minimal *robust* stabiliser for a live external SFC leg is to **add `−alpha_s_nfa*nfa_gdp(-1)` to `s_gap`** — the ECB stabiliser AUSPAC's report-only external block lacks. `theta_nfa` stays as a backstop. **Identifiability caveat:** the NFA→consumption MPC is **data-rejected** (`alpha_c_fw` t=−0.2; SFC_DATA notes AU channels beyond housing are weak), so the only `kappa_nfa` the data support is ~0 — at which point VC5 is true but **vacuous** (a near-zero NFA leg is reversion-safe by being inert, not by `theta_nfa` solving the wall).

### 2.4 Full Layer-D data table

All PRIMARY series **already downloaded** (the data is not the blocker):

| ECB block | Series (status) | File |
|---|---|---|
| **DIN build-up** (DINL/DINT/DINP) | A2302888X comp, A2302887W GMI, A2303570T GOS dwellings (imputed rent), A2302889A property recv + 5-way split A85125533J/534K/535L/536R/537T, A2302891L/892R social benefits, A2302904L income tax, A2302905R contributions, A2302899F/900C/901F interest payable (B_IRN liability), A2302898C total — **DOWNLOADED** | abs_5206_household_income.xlsx |
| **WEALTH stocks + revaluation** | A83722685K total assets, A83722686L dwellings + A83722664X land (HWN), A83722657A financial (FWN), A83722684J disposable income, A83728306J/307K/A83722660R real holding gains (DE_HWN/FWN reval), A83722692J net capital transfers (B_KTN), saving — **DOWNLOADED** | abs_5232_household_balance_sheet.xlsx + _analytical.xlsx |
| **NFA + revaluation split** | A3484240C NIIP end (DE_NFAN), A3484236L transactions / A3484237R price / A3484238T FX (DE_NFANRV_S) — **DOWNLOADED** | abs_5302_iip_niip.xlsx (+ bop_summary, foreign_debt_levels) |
| **B_IRN rates** | F5/F6 mortgage+lending (rba_f05/f16_lending, f6_data.csv), F2 bond yields (capital_market_yields) — **DOWNLOADED**; **RBA F4 deposit rates MISSING** (proxy: F5/F6 mortgage − F2 short yield) | data/abs_rba/ |
| Cross-check only | RBA E2 ratios (DOWNLOADED, substitutes B20); **RBA B20 MISSING** (cross-check); **ABS 6432 MISSING** (irregular survey, cross-check) | — |

**Estimators to copy:** `estimate_fin_wealth_layerB.m` (bounded-gap + joint-MPC), `estimate_property_consumption.m` (5206 income gap), `estimate_wealth_consumption_level.m` (level-OLS MPC). New: `estimate_sfc_saving_lite.m`. **Identifiability:** income/wealth/NFA LEVELS are well-observed; the **consumption LOADINGS are the weak link** (fin-wealth MPC `−0.017` t=−0.2 REJECTED; property `−0.004` t=−0.26; housing borderline `+0.047` t=0.69) → calibrate-small-and-disclose → **the empirical payoff of full Layer D is low.**

### 2.5 Layer D-lite (the minimal-useful subset — recommended terminal deliverable)

Activate the existing scaffold + a bounded saving identity, all regen-free and reversion-safe:

| Sub | What | Tag | Gate |
|---|---|---|---|
| **D-lite-0** | Add `s_H_gap = w_L*wt_H_real_gap + w_T*tr_H_real_gap + w_P*prop_H_real_gap − c_share*(dln_c−g_c)` as a report-only share-of-GDP saving leaf (the income→savings accounting tie the model lacks). Loads nothing live. | **BIT-IDENTICAL** | both gates byte-identical; `s_H_gap` SS=0; `b_ROW` closure holds. |
| **D-lite-1** | Pin `s_H_gap` to ABS 5206/5232 saving-ratio data (`estimate_sfc_saving_lite.m`). Anchor `yf_H` interest leg to RBA F5/F6 mortgage − F2 yield spread. Calibrate small + disclose if insignificant (the established AU pattern). | INERT→ON | both gates; `s_H_gap` must REVERT (bounded share, like `fw_gap`); IRF sign sane. |
| **D-lite-2** | Bounded financial-wealth STOCK accumulator `fwstock_gap = fwstock_gap(-1) − theta_fw*(fwstock_gap(-1)−ss) + s_H_gap(-1) + reval_gap`, mirroring `w_H`'s reverting form; `reval_gap` reuses `fw_gap`'s `alpha_fw_i`. Feed only the EXISTING reverting `wealth_gap` composite (REPLACE `fw_gap`, don't add — double-count risk on `alpha_fw_i`), never a raw level. | IRF-moving | REGIME=0 reversion preserved (kappa_nfa-wall test: no permanent consumption shift); both gates; `fwstock_gap` root<1. |

D-lite captures most of the SFC faithfulness (the accounting tie + a genuine flow-accumulated *domestic* stock) at low risk, bit-identical first. **It is reversion-safe by construction** because the saving flow is a sum of reverting gaps and the stock copies the proven `w_H` root-0.98 pattern.

### 2.6 Full Layer D sub-phasing (gated; folds into nominal-P·Q + the regen)

| Sub | What | Tag | Gate | Standalone vs folded |
|---|---|---|---|---|
| **D2** | Close the competitiveness stabiliser: add `−alpha_s_nfa*nfa_gdp(-1)` to `s_gap` (`:2461–2463`), INERT first (bit-identical), then calibrate to an RBA FEER/external-sustainability anchor. **Prerequisite for any `kappa_nfa>0`.** | IRF-moving | BOTH regimes: `nfa_gdp` reverts under HYBRID jumpers (the `:2500` +1136%/+499% blow-up must be cured); monetary trough reverts. | **FOLD into nominal-P·Q** (it is the migration's external/FX substance) |
| **D3** | Live `kappa_nfa>0` NFA→consumption leg — only AFTER D2 demonstrably holds. The piece that genuinely needs the external machinery. | structural | both gates + LR money-neutrality; `nfa_gdp` permanent shift no longer breaks consumption reversion. **Data supports only `kappa_nfa≈0` — likely DEFER indefinitely.** | **FOLD into nominal-P·Q** |
| **D4 / C-handoff** | Move wealth from SR (`alpha_c_w`) into the LR OCOR target `c_hat` using `fwstock_gap+hwn_stock` — **this IS Layer C** (do via C1/C2, not here). If done with forward-PV per-source legs → the belief regen. | structural + **REGEN** | post-regen both gates; n_exp==nfwd; full 3-regime; all 69 shocks revert. | bundle the regen with **C3** (one regen serves both) |
| **D5** | Full external SFC closure (reconcile `b_H` with `b_ROW`, accounting-grade nominal DIN = comp/head×employees). | structural | needs nominal-levels primitive + external stabiliser. | **FOLD into nominal-P·Q P2/P3; likely DEFER** |

---

## 3. CONSOLIDATED RISK / EFFORT / GATE TABLE

| Phase | Tag | Risk | Effort | Reversion-safe? | Regen? | Gate |
|---|---|---|---|---|---|---|
| **C0** | bit-identical | low | S | yes | no | byte-identical both gates |
| **C1** | IRF-moving | med | M | yes (bounded `wealth_gap`, small `a_c_w`) | no (seam) | reversion + wealth-boom sign |
| **C2** | IRF-moving | med | M–L | yes ONLY if income legs ≤~0.10 (labour leg refuted at 0.8) | no (seam) | all 69 revert; no labour-leg IRF sign-flip |
| **C3** | structural | med-high | L (multi-session) | yes | **YES if PVs→belief states** | 1e-12 regen-with-zero proof, then 3-regime |
| **C4** | doc | low | S | n/a | no | none |
| **D-lite-0** | bit-identical | low | S | yes | no | byte-identical; closure holds |
| **D-lite-1** | IRF-moving | low-med | M | yes (bounded share) | no | reversion + sane sign |
| **D-lite-2** | IRF-moving | med | M | yes (`w_H` pattern, root<1) | no | no permanent shift; root<1 |
| **D2** | IRF-moving | med-high | L | **only this CURES HYBRID `nfa_gdp` blow-up** | no | HYBRID `nfa_gdp` reverts |
| **D3** | structural | **highest** | XL | only if D2 holds AND `kappa_nfa` small | no (unless NFA→PAC target) | LR money-neutral; data says ≈0 |
| **D4** | = C1/C2; if forward-PV → C3 regen | high | XL | yes (bounded `wealth_gap`) | **YES (with C3)** | post-regen 3-regime |
| **D5** | structural | highest | XL | needs stabiliser + nominal primitive | yes | DEFER |

Run headless: `/Applications/MATLAB_R2026a.app/bin/matlab -batch "cd dynare; run('check_bk.m')"` (REGIME=2) and the REGIME=0 `check_bk_var` path.

---

## 4. LOAD-BEARING CONSTRAINTS — WHAT NOT TO DO (C/D-specific)

1. **Do NOT impose ECB TWR=1 / ECB labour-dominant betas** on the LR target. Refuted twice: 3–25× over the AU free estimate (~0.6c MPC) AND BK-infeasible. Impose ECB STRUCTURE, calibrate AU MAGNITUDE small.
2. **Do NOT load the labour income leg `beta_cl` at ECB strength (~0.8).** Empirically produces a sign-flipped oscillatory IRF that never settles (tightening expands output @Q31) — because `wt_H_real_gap` loads `yhat_au` (`alpha_wtH_y=0.50`), re-creating the amplifying loop that forced `a_c_yh=0.10`. Cap all income legs at ~0.10; the labour leg especially.
3. **Do NOT promote `wealth_gap`/`fw_gap`/`ph_gap`/`nfa_gdp` into `var_c`** (`aux_consumption.mod`) for C0–C2/D-lite. That is the ONLY thing forcing the multi-session `build_pv_var` regen (blast radius: ~24 `h_pac_c` literals + all 5 shared PV companions). Keep them realized-only documented seams.
4. **Do NOT turn on `kappa_nfa>0` without D2's `alpha_s_nfa` stabiliser.** `theta_nfa=0.05` was active when the `+1136%/+499%` HYBRID blow-up was measured — it is a mechanical backstop, not an economic stabiliser. Mechanical-EC alone is reference-infaithful (ECB's DE_NFAN bounds via the competitiveness loop, not an EC).
5. **Do NOT load a raw I(1) stock (NFA, equity-dominated FWN level) on a consumption LEVEL.** The recurring wall: permanent shift → breaks `yhat_au` reversion + LR money-neutrality. Route ALL wealth through bounded reverting gaps / share-of-GDP accumulators.
6. **Do NOT add `fwstock_gap` ALONGSIDE `fw_gap`** in the composite — REPLACE it. `alpha_fw_i` revaluation is already in `fw_gap`; double-counting otherwise.
7. **Do NOT keep BOTH the SR `alpha_c_w` and the LR `a_c_w`** once C1 ships. ECB puts wealth in the target only; keeping both double-counts the wealth→consumption pass-through. Retire `alpha_c_w` at C1.
8. **HAZARD — `kappa_ph` naming collision** (confirmed this session): `au_pac.mod:1444 kappa_ph=0.03` then `:3534 kappa_ph=1.00`, **last-assignment-wins → BOTH `wealth_gap` (:2938) AND the `lambda_hyst`-gated `dln_ih_star_bar` (:2405) use 1.00.** Not load-bearing today (`lambda_hyst=0`), but anyone editing the wealth block must rename one or risk silently re-coupling housing-investment hysteresis to the wealth composite.
9. **Keep all new external/wealth terms LAGGED** (the `:240` policy-timing constraint), as `wt_H/tr_H/prop_H/fw_gap` already are — no within-quarter Taylor/Phillips feedback.

---

## 5. SEQUENCING RECOMMENDATION

```
NOW  ──►  C0 (bit-identical wiring) ──►  C1 (wealth anchor, small a_c_w, retire alpha_c_w) ──►  C2 (small income legs, drop property)  ──►  C4 (docs)
            │                                                                                          │
            └── PARALLEL, regen-free, standalone ──►  D-lite-0 ──►  D-lite-1 ──►  D-lite-2 ────────────┘
                                                                                                       │
                                                                                  ════ GATED / DEFERRED ════
                                                                                  D2 (alpha_s_nfa stabiliser)  ──┐
                                                                                  C3 (forward-PV OCOR) ──── one ─┤── single belief-VAR regen +
                                                                                  D3 (kappa_nfa>0)  ──── regen ──┘   nominal-P·Q fold (likely DEFER:
                                                                                  D5 (nominal DIN)                   AU data rejects kappa_nfa>0)
```

1. **Layer C bounded variant FIRST** (C0→C1→C2→C4). Highest-value, lowest-risk, regen-free. Gives wealth a genuine LR MPC — the real ECB-MC structural win — without touching beliefs or the external block.
2. **Layer D-lite in parallel** (D-lite-0→1→2). Regen-free, reversion-safe, standalone. Activates the dormant SFC scaffold + a genuine domestic wealth-stock accumulator. **This is plausibly the terminal Layer-D deliverable** — the AU data reject the incremental channels, so full D's marginal faithfulness gain is near-zero.
3. **DEFER and BUNDLE** C3 (forward-PV OCOR) + D2 (`alpha_s_nfa`) + D3 (`kappa_nfa>0`) + D5 (nominal DIN). One belief-VAR regen serves C3/D4; D2/D3/D5 fold into the nominal-P·Q migration (for the external stabiliser, NOT the nominal primitive — that mis-attribution is refuted §2.2). Given the data weakness, **honest end-state may be "defer the full external/forward form indefinitely; D-lite + Layer-C-bounded is the faithful, reversion-safe terminus."**

---

## 6. FAITHFULNESS LADDER UPDATE

```
A  ── property-income gap (prop_H_real_gap) into consumption SR ......................... SHIPPED  (reverting, regen-free)
B  ── financial-wealth gap (fw_gap) into consumption SR ................................. SHIPPED  (reverting, regen-free)
     [housing ph_gap + wealth_gap composite, SR alpha_c_w=0.03] ......................... SHIPPED
─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
C  ── wealth-anchored OCOR LR TARGET (a_c_w + small income legs in c_hat) ............... DO NOW   (bounded variant; seam, no regen)
        └ gives wealth a genuine LR MPC for the first time; ECB OCOR STRUCTURE, AU magnitude
        └ REDUCED vs ECB: small income legs (NOT labour-dominant — refuted), property dropped, beliefs wealth-blind
D-lite ─ activate b_H/w_H/yf_H scaffold + bounded saving identity + domestic wealth-stock . DO NOW   (parallel, regen-free, reversion-safe)
        └ closes the income→savings→stock accounting tie in gap space; likely the TERMINAL D
─────────────────────────────────────────────────────────────────────────────────────────────────────────────────
C3 ── true per-source forward PVs (EDIRL/EDIRP) ........................................ GATED    (belief-VAR regen)
D2 ── nfa_gdp→s_gap competitiveness stabiliser (alpha_s_nfa) ........................... GATED    (fold into nominal-P·Q)
D3 ── live external NFA→consumption leg (kappa_nfa>0) .................................. DEFER    (AU data reject; needs D2 first)
D5 ── accounting-grade nominal DIN (comp/head×employees) ............................... DEFER    (fold into nominal-P·Q P2/P3)
```

**Ceiling honesty:** Layer C-bounded + D-lite take AUSPAC from "wealth has no LR effect + SFC loop dormant" to "wealth has a genuine (small, AU-calibrated) cointegrating MPC + a live domestic SFC accumulation loop with the accounting tie closed." The residual gap to full ECB-MC fidelity — forward per-source permanent-income PVs, the I(1) TWR stock, the externally-closed NFA leg — is **data-rejected on AU and/or gated behind one belief regen + the nominal-P·Q external stabiliser.** That residual is a documented, defensible semi-structural seam, not an omission: the AU evidence (fin-wealth MPC t=−0.2, AAA sovereign, super-dominated illiquid wealth) independently says the incremental channels are weak, so the bounded variant is **empirically justified, not merely a compromise.**

# Executable Scoping — Deferred Wealth/Income→Consumption Items C3 / D2 / D3 / D5
*AUSPAC · 2026-06-19 · post Layer C-bounded + Layer D-lite (merged to main)*
*Inputs: 6 structured investigations + 10 adversarial verdicts (VC1×2, VC2×2, VC3×2, VC4×2, VC5×2). Adversarial pass REFUTED the headline framing of 3 of 5 crux claims.*

## Bottom line

The cheap wins are already the faithful terminus. With A / B / housing / Layer-C-bounded / Layer-D-lite banked, AUSPAC sits at a defensible **~85% of ECB-MC consumption-side fidelity**, and the four deferred items split cleanly: exactly **one** (C3) has a genuine, machinery-independent faithfulness payoff, and even that is *expectation-form polish, not new transmission*; the other three are heavy external/nominal machinery whose only live channel is **AU-data-rejected** (D3, `alpha_c_fw` t=−0.2, wrong sign), serves a rejected consumer (D2), or adds zero behavioural content over what already ships (D5). The adversarial pass **refuted the headline framing of three of the five crux claims**: C3 is bit-identical-provable only for the *lite* variant, not the full ECB-faithful one (VC1 mixed; VC2 refuted — the belief seam C3 lifts carries a literal of *exactly 0.0*); D2 does **not** "cure" the +1136%/+499% blow-up because that blow-up belongs to an *unbuilt* construction the s_gap term never touches (VC3 refuted); and D5 does **not** require the nominal-P·Q live primitive (VC5 mixed — the stated dependency is a mis-attribution). The honest end-state: **do C3-LITE if and only if there is appetite for one more faithfulness increment; DEFER everything else, and RETIRE D3 from the active backlog.**

| Item | Verdict | One-line rationale (grounded in the adversarial pass) |
|---|---|---|
| **C3** forward-PV OCOR | **DO the LITE variant; DEFER C3-FULL** | C3-LITE is tractable, stageable, bit-identical-provable, regen-contained (VC1). But the *material-fidelity* claim is **refuted** (VC2): the belief literal it activates is `=0.0` today, the PV-vs-AR(1) wedge is numerically negligible (rho≈0.5), and ECB's consumption belief is *backward* anyway. Gain = expectation-form cosmetics; do it only as last-priority polish. |
| **D2** nfa_gdp→s_gap FX stabiliser | **DO D2a/D2b (small, faithful leg); DEFER the "blow-up cure" framing** | INERT wire + small calibrated stabiliser is regen-free, sign-correct, reference-faithful on the *already-converging* block. But the claim that it **cures** the +1136%/+499% HYBRID blow-up is **refuted** (VC3): that number belongs to an unbuilt actual-CA construction with a price-level-non-neutrality half no FX feedback can reach. Ship it small; do not oversell. |
| **D3** live kappa_nfa>0 | **DEFER-INDEFINITELY → RETIRE** | The direct leg is AU-data-rejected and reversion-unsafe (VC4 supported). The faithful ECB channel is *indirect* (B_IRN→DINP, exogenous NFA share, 0.01 scaling) and AUSPAC already carries its active half via `alpha_prop_i`. Worst cost/faithfulness of the four. |
| **D5** accounting-grade nominal DIN | **DO a thin report-only deviation overlay (D5a); DEFER the level reconstruction** | The DIN−CON saving tie already ships live as `s_H_gap`. A deviation-form DINL/DINT/DINP overlay is bit-identical and regen-free. The nominal-P·Q dependency is a **mis-attribution** (VC5 mixed); D5c defers on *low value + the D2 external dependency*, not on a hard nominal block. |

---

## C3 — Per-source forward permanent-income PVs in the OCOR target

### What it is
Replace the contemporaneous AR(1) income gaps in the realized cointegrating target `c_hat` (au_pac.mod:1737, `beta_cl*wt_H_real_gap(-1)+beta_ct*tr_H_real_gap(-1)+beta_cp*prop_H_real_gap(-1)`) with forward discounted-expectation PV objects (the ECB EDIRL/EDIRP analogue), and — in the full variant — make the agent's *belief* of consumption income-aware by promoting those PVs to belief states in the `esat_consumption` companion.

### The decisive structural fact (empirically verified, VC1)
The 5 frozen `pv_*` literals are built from the **core** block of the `esat_consumption` companion. The income/wealth gaps `wt_H_real_gap / tr_H_real_gap / prop_H_real_gap / yh_ratio_hat / c_hat` are downstream **sinks**: the companion's Phi is block-lower-triangular (core → sinks, no feedback), so the `pv_*` h-vectors — `h = wt·e_flow'·(I−beta·Phi)⁻¹·Phi` (build_pv_var.m:53–54), with `e_flow` selecting **only core flows** (build_pv_var.m:38–44) — are *mathematically invariant* to adding more sinks below. The adversary mutated `aux/aux_consumption.mod` to add `tr/prop` as interleaved sink members (companion 19→21, a genuine reindex) and the 5 `pv_*` literals came back **byte-identical** (||h|| 0.1151/0.2814/1.0001/1.6408/0.0162 unchanged; full-file diff EXIT=0). This **refutes** the investigation's own "~1e-3 reindexing perturbation" caveat: `build_pv_var` indexes by name, so reordering is harmless. The sink property is numerically *exact*, not approximate.

This splits C3 into two genuinely different builds:
- **C3-LITE** — forward PVs of the *existing reduced-form gaps*; gaps stay sinks; the 5 `pv_*` literals stay byte-identical; the `h_pac_c` regen is **avoided entirely** by keeping the realized-vs-belief seam (`var_c` belief law unchanged, as Layer C already ships).
- **C3-FULL** — ECB-faithful self-referential permanent income: feed PV-income *back* into `var_c`'s belief law, moving the gaps into the recursive **core**, enlarging Phi → forces full regen of all 5 `pv_*` + ~24 `h_pac_c` literals, and collides with the unit-permanent-income-elasticity BK explosion (`edim` 5→7; `a_c_yh` capped at 0.10 for exactly this reason, aux_consumption.mod).

### Is it worth the regen? — honest verdict (VC2 = **refuted** for the full variant)
The "material ECB-MC fidelity improvement" claim is **refuted** on four verified counts:
1. **The seam C3 lifts is already near-empty.** `au_pac.mod:922 h_pac_c_var_wt_H_real_gap_lag_1 = 0.0000000000000000` (verified live), and the largest income-related belief literal is `yh_ratio_hat = 0.034`. These sit against the strong ECM `b0_c=0.2307` through which Layer C **already** routes wealth/income into the LR cointegration (`c_hat` loads `a_c_w*wealth_gap + beta_cl*wt_H + beta_ct*tr_H` — verified at :1737). C3 changes only how the agent *forecasts* `c_hat`, a tiny additive term.
2. **The PV-vs-AR(1) wedge is numerically negligible.** With `rho_wtH=rho_tr=0.50`, `beta_c=0.95`, the PV multiplier `(1−beta_c)/(1−beta_c·rho)=0.095` is a constant rescaling absorbable into a recalibrated `beta_cl`; the PV of a pure AR(1) sink is a linear recombination of the same 8 `b_*` shadow states the existing `pv_*` already span. C3-LITE *re-expresses*, it does not extend.
3. **ECB placement refutes the "make beliefs forward" framing.** ECB's consumption PAC *expectation* is **backward**; the forward EDIRL/EDIRP content lives in the **target** (`log(DE_HH_OCOR)`). AUSPAC's `c_hat` *is* the target — so the regen-free, target-side swap mirrors ECB, and the regen-*forcing* belief promotion goes **beyond** ECB, not toward it.
4. **AU data cap the loading C3 discounts at near-zero.** `beta_cl=0.03` (ECB ~0.8 is reversion-INfeasible — sign-flips the monetary IRF +0.59%@Q31 via the `alpha_wtH_y=0.50` amplifier); `beta_cp=0` (property wrong-signed); fin-wealth MPC t=−0.2. A forward PV of a coefficient pinned tiny is a tiny refinement of a tiny term.

Structurally, the HYBRID production regime runs the consumption belief on **VAR** (`PVMODE_yh=0`), so only the diagnostic full-MCE REGIME=1 would even *see* a C3-LITE difference. **The realized OCOR upgrade is already banked; C3 touches only the belief.**

### Phased breakdown

| Phase | What | Inert-first → bit-identical proof | Risk | Effort | Gate |
|---|---|---|---|---|---|
| **C3a** | Pipeline-fidelity proof (NO .mod edit). Re-run `aux/build_pv_var.m` + the `h_pac_c` regen against the current synced `aux/aux_consumption.mod`; diff regenerated vectors against frozen literals. | Pure regeneration of already-frozen vectors. **Already passes byte-identical today** (verified: `pv_var_hvectors.txt` reproduces au_pac.mod:2377 etc. exactly; the audit-H1 "aux drift" precondition is **CLEARED** — no drift). | low | 0.25 sess | `max\|diff\| < 1e-10` for all 5 `pv_*` and all 20 `h_pac_c`. If it ever fails, aux drifted from the frozen vintage and C3 is blocked until resynced. |
| **C3b** | Add forward PV objects INERT: `pv_wt`, `pv_tr` (opt. `pv_prop`), each `pv_X=(1−beta_c)*X_gap+beta_c*pv_X(+1)` mirroring `pv_yh` (au_pac.mod:2379). Behind a new `PVMODE_inc` macro defaulting to the backward branch under REGIME=0/2. Wire into c_hat with loading 0. | Bit-identical two ways: (i) REGIME=0/2 select the frozen-h backward branch; (ii) forward jumper ×0 loading. | low | 0.5 sess | check_bk_var REGIME=0 byte-identical (−0.2569%@Q8); check_bk REGIME=2 byte-identical (−0.3012%, n_exp==nfwd, nfa tail-drift 0.0007). New jumpers must not change n_exp at loading 0. |
| **C3c** | Emit the backward-VAR companion literals for the new PVs via `build_pv_var.m` `objs` (add `sel({'wt_H_real_gap',1})` etc.). Reuses the existing core Phi → the 5 original `pv_*` stay byte-identical; only the new `pv_inc` literals are emitted. | If `tr/prop` are promoted to `var_model` members, the `h_pac_c` block gains **exactly 2 zero terms** (`tr=0.0, prop=0.0`, mirroring `wt=0.0`) — behaviorally inert but the `.inc/.mod` text changes and must be re-pasted. | low | 0.5 sess | Re-run C3a: the 5 ORIGINAL `pv_*` literals still <1e-10 after the membership change (the sink-invariance proof in code); new `pv_inc` literals SS-exact (gaps→0). |
| **C3d** | **GO-LIVE C3-LITE:** swap the AR(1) income-gap terms in `c_hat` (:1737) for the PV objects, keeping the ADDITIVE form and the small calibrated loadings (`beta_cl=0.03, beta_ct=0.02, beta_cp=0`). | First IRF-moving step (by design). `var_c` belief still does NOT load the PVs → `h_pac_c` UNCHANGED → **no regen** (documented realized-vs-belief seam, au_pac.mod:1742). | med | 0.5 sess | Both regimes pass; REGIME=2 reversion `\|end\|<0.10×peak` (forward PVs of reverting gaps revert → reversion-safe by construction); consumption IRF signature economically correct. |
| **C3e** | **(DEFER — the genuine multi-session item)** C3-FULL: feed income PVs into `var_c`'s belief law; full Phi + `h_pac_c` + 5 `pv_*` regen; 3-regime re-pin; the `edim` 5→7 BK fight at unit elasticity. | Cannot be wired inert meaningfully — the point IS to enlarge core Phi. Only inert step = regen-with-zero on the enlarged companion as the fidelity proof, then ramp. | high | 2–3 sess | Full C3a on the enlarged companion; REGIME=2 eig band 1.0882 must hold as the income→c→income loop closes (where the ECB unit elasticity breaks BK → likely requires the calibrated-magnitude compromise). |

### Data / estimation
**No new data download for C3-LITE.** The PV objects re-use existing income-gap laws (`rho_wtH=0.50`, `rho_tr=0.50`, `rho_prop=0.644`, ABS 5206 A2302916W) and the existing `beta_c=0.95` discount; the small additive loadings are **calibrated** (and already adversarially validated as reversion-feasible — the ECB labour-dominant ~0.8 betas were REFUTED as reversion-infeasible). No estimation step. C3-FULL would need a permanent-income elasticity AU data identify only weakly, so even it stays in the calibrate-where-unidentified regime.

### Open questions (carry into C3d)
- EDIRL/EDIRP **split** (separate labour vs property PVs) vs a single combined `pv_yinc` — the combined object halves the new-literal count and the jumper budget; given the AU-calibrated tiny loadings, combined is likely sufficient.
- Standalone-AR(1) PV (cleaner, but belief ≠ realized gap law) vs promote-to-member (free for `wt`; re-emits 2 zero `h_pac_c` terms for `tr/prop`).
- Keep the SR hand-to-mouth leg `b_HtM*(wt_H_real_gap−yhat_au)` **contemporaneous** by definition; only the I(1) permanent-income OCOR leg becomes forward.

---

## D2 — FX competitiveness stabiliser `−alpha_s_nfa*nfa_gdp(-1)` on s_gap

### What it is
Add `−alpha_s_nfa*nfa_gdp(-1)` to both `s_gap` branches (au_pac.mod:2482 REGIME=0 / :2484 REGIME=2): worse NFA → weaker AUD → stronger exports → trade balance → NFA recovers — the `nfa_gdp→s_gap` feedback the report-only external block lacks, and the ECB DE_NFAN competitiveness loop AUSPAC currently substitutes with a mechanical EC.

### Does it cure the HYBRID blow-up? — **NO** (VC3 = **refuted**)
The headline "D2 cures the +1136%/+499% blow-up" is **refuted** on three verified counts:
1. **Wrong target — the blow-up D2 modifies does not exist on the block D2 touches.** The committed HYBRID snapshot (check_bk_report.txt:7) shows the **current** `nfa_gdp` block already **converges**: peak +6.5774%, end −0.0651%, **8q tail-drift 0.0007** vs the 0.05 gate. The live `tb_gap` (au_pac.mod:2526) is built from stationary cointegrating EC residuals (`x_gap, m_ne_gap, m_e_gap, pcom_gap`, all SS=0), so the deterministic increment is 0 and `theta_nfa=0.05` mean-reverts the level. The +1136% nominal / +499% real-share number (au_pac.mod:2519–2524) belongs to a **DIFFERENT, UNBUILT** construction — the fully-actual nominal current account from raw nominal price levels — gated behind the nominal-P·Q go-live + a path-B I(2)-wall rework.
2. **Half the blow-up is structurally unreachable by any s_gap feedback.** It decomposes into (a) **nominal price-level non-neutrality** (flows through `ln_x_level/p_X_level/ln_YEN`, **never** through `s_gap`) and (b) real-share FX/export-capacity drift. No `alpha_s_nfa` term can touch (a).
3. **s_gap is itself a drift carrier.** Under HYBRID, `s_gap` is a pure forward jumper (:2484, no `rho_s` lag) and the export real share loads `gamma_x*s_gap` (:2555); feeding `nfa_gdp(-1)` into it makes the stabiliser channel partly self-referential (`nfa_reval=0.45` already creates a two-way `s_gap↔nfa_gdp` coupling at :2532). A single EC damps a *symptom* of the half it reaches; it cannot *cure* a two-component drift.

### What survives — a small, faithful, regen-free leg
The **sign is correct** (verified: `s_gap` UP = AUD depreciation; `nfa_gdp<0` → `−alpha_s_nfa·(neg)=+` → `s_gap` up → exports up via `gamma_x=0.4>0`). The INERT wire (`alpha_s_nfa=0`) is genuinely bit-identical (`nfa_gdp(-1)` is on a live RHS only in `nfa_gdp` itself at :2532 and in `wealth_gap` with `kappa_nfa=0` at :2968) and **regen-free** (`nfa_gdp` is not a belief state — no `h_pac_c`/`pv_*` literal). So D2 is a genuine reference-fidelity gain on an *already-converging* block — just not a blow-up cure and not a new live channel.

### The b3_x dependency
The SR export leg `b3_x=−0.361` (au_pac.mod:1166) is **wrong-signed** (wp1044 says +0.10) and insignificant, so the *transient* loop is incoherent without it. Bundle the `b3_x→+0.10` fix (D2c) if loop coherence matters; it is a coherence/sign fix, not a magnitude play (`b3_x` is insig, so the IRF move is within noise). The **LR** error-correction that rebuilds the export level runs through `gamma_x` in `ln_x_eq` (right sign), so D2 closes the loop without the `b3_x` fix being strictly required.

### Phased breakdown

| Phase | What | Inert-first | Risk | Effort | Gate |
|---|---|---|---|---|---|
| **D2a** | INERT wire: declare `alpha_s_nfa=0`, add `−alpha_s_nfa*nfa_gdp(-1)` to both s_gap branches (:2482/:2484) + sign-convention comment. Predetermined (lagged) → no Taylor simultaneity. | `alpha_s_nfa=0` → term identically 0 → matrices unchanged → bit-identical to both snapshots. No belief-VAR regen. | low | S | **Both gates BIT-IDENTICAL** to committed snapshots (run SEQUENTIALLY — never two dynare builds racing). Assert `nfa_gdp` tail-drift unchanged at 0.0007. |
| **D2b** | Calibrate `alpha_s_nfa` small from an external-sustainability/FEER anchor. Units bridge `nfa_gdp` (pp-of-GDP) → `s_gap` (fraction): `alpha_s_nfa ~ 0.001–0.003` (cf. `beta_s_tot=0.0003`, same class; smaller than the dominant `alpha_s_uip=0.15`). Start LOW (~0.001), sweep up. | First IRF-moving step. Perturbation second-order-small (tiny coeff × already-reverting `nfa_gdp(-1)`). | low-med | M | **Both gates PASS.** Load-bearing test: HYBRID `nfa_gdp` 8q tail-drift **no worse than the 0.0007 baseline** (NOT against +1136%/+499%). Loop damps not amplifies (negative-NFA shock → s_gap up → tb improves → NFA recovers). LR money-neutrality preserved. |
| **D2c** *(optional, independent)* | Fix `b3_x=−0.361 → +0.10` (wp1044) for SR loop coherence. | Not bit-identical, but `b3_x` insig → IRF move within noise. Test INERT-to-live (set to current → snapshot → flip). | low | S | Both gates pass; export IRF to `eps_s` correct sign at all horizons. |
| **D2-DEFER** | The originally-framed "cure the actual-CA +1136%/+499% blow-up": rebuild `tb_gap` from raw nominal price levels and bound via `alpha_s_nfa`. | Cannot be wired inert standalone — needs the live nominal-GDP denominator + path-B I(2)-wall rework; and `alpha_s_nfa` *still* cannot remove the price-level-non-neutrality half. | highest | XL | Only inside nominal-P·Q P2/P3. Realistically DEFER-INDEFINITELY (its sole consumer D3 is data-rejected). |

### Data / estimation
`alpha_s_nfa` is **unidentified** on AU data (same failure as `gamma_x=0.4`, calibrated). **Calibrate, do not estimate.** Anchor: RBA FEER / external-sustainability elasticity ~0.1–0.3% real depreciation per pp-of-GDP NFA deviation; bounded above by `beta_s_tot=0.0003`, below `alpha_s_uip=0.15`. Do NOT estimate a consumption link (the consumer, `kappa_nfa`, is data-rejected). Regen-free.

### Open questions
- Re-run the actual-CA variant to confirm whether `nfa_reval=0.45` interacts with `alpha_s_nfa` as a within-block two-way coupling — verify the combined loop is a contraction.
- Calibrate `alpha_s_nfa` to a target NFA half-life vs a static elasticity.
- Can `alpha_s_nfa` alone (with `theta_nfa=0`) keep `nfa_gdp` reverting — i.e. replace the mechanical EC with the economic loop (the reference-faithful end-state ECB DE_NFAN has no mechanical EC)? Or keep `theta_nfa` as a backstop?
- **Build-now vs build-when-consumed:** since D3 is data-rejected, is D2 worth doing now, or should it ship inside a future external-block re-architecture that genuinely needs it?

---

## D3 — Live `kappa_nfa>0` (NFA→consumption)

### Verdict: **DEFER-INDEFINITELY → RETIRE from the active backlog** (VC4 = supported, with one refinement)

### Why
- **Reversion-unsafe.** `nfa_gdp` is live on a RHS only in `wealth_gap` (au_pac.mod:2968), gated by `kappa_nfa=0` (:872/value 0.00). Turning it on loads the live accumulating `nfa_gdp` onto a consumption LEVEL, re-attaching the HYBRID forward-jumper permanent component. `theta_nfa=0.05` was already active when the blow-up was measured → mechanical EC, **not** an economic stabiliser. So D3-FULL **hard-requires D2 first** — and D2 may not even bound it (price-level half untouched). The live sweep degrades HYBRID reversion monotonically (0.083→0.105 as `kappa_nfa`→1.0).
- **Data-rejected.** Financial-wealth MPC `alpha_c_fw=−0.017/−0.011`, t=−0.2, wrong sign; property MPC `b_HtM_pr=−0.004`, t=−0.26. The only `kappa_nfa` the data support is **~0** (at which point the channel is reversion-safe only by being inert).
- **Double-count risk.** `inc_out_gap` (:2530, `phi_fo=0.70`) already captures the dominant AU external-income leak (mining-dividend repatriation, ~70% foreign-owned). A direct `kappa_nfa` risks re-leaking it.

### The refinement the adversary surfaced (VC4)
The "AU data reject the channel" leg is slightly **imprecise**: the cited t=−0.2 is the *financial-wealth* MPC (ABS 5232), which the estimator explicitly flags as "NOT the NFA leg"; the ABS 5302 IIP/NIIP files are downloaded but no estimator runs a direct NFA→consumption regression — the rejection is inferred by analogy. And "no defensible non-zero value exists" is **false in the strict sense**: the genuinely ECB-faithful channel is *not* direct NFA→consumption at all. In ECB-MC the NFA share `DE_S_RW_NFAN` is **exogenous** ("exo") and enters consumption only *indirectly and weakly* via net interest income `B_IRN` (0.01 scaling) → property income `DINP` → OCOR. **AUSPAC already carries the economically-active half** of that path: `prop_H_real_gap` (:2946) loads `alpha_prop_i*(i_gap/100)`. So the residual NFA channel on top of what exists is near-empty.

### Phased options

| Phase | What | Risk | Effort | Gate / call |
|---|---|---|---|---|
| **D3-NULL** *(recommended)* | Do NOT implement. Keep `kappa_nfa=0` permanently. Replace the "hook retained" comments (au_pac.mod:2950–2951) with the explicit DEFER verdict + re-open trigger + a one-line note that the faithful path is the indirect B_IRN→DINP route (already partly present via `alpha_prop_i`). Doc-only, bit-identical. | low | XS | None needed (comment-only); optionally re-run both gates to confirm bit-identical. |
| **D3-TOKEN** *(only if completeness is explicitly demanded — NOT recommended)* | Add the ECB-faithful *indirect* form, NOT `kappa_nfa`: a tiny `alpha_prop_nfa*nfa_gdp_exo(-1)` inside `prop_H_real_gap`, where `nfa_gdp_exo` is a **separate exogenous AR(1)** NFA-share proxy (never the live accumulator), calibrated to ECB's 0.01-order. Routes a token effect through the existing reverting property-income gap; never touches the unbounded accumulator. | low-med | S-M | Both gates; `prop_H_real_gap` reversion unchanged. Reference-faithful but below the data-resolution floor — recommend AGAINST. |
| **D3-FULL** *(as-scoped)* | Live `kappa_nfa>0` in `wealth_gap`, requiring D2 first. | highest | XL | **DO NOT BUILD.** Even if it passed BK, the loaded MPC is data-rejected. |

### Data
Already sufficient to **adjudicate** (ABS 5302 IIP/NIIP, 5206 income incl. interest payable A2302899F/900C/901F, 5232 balance sheet). No new estimation can rescue it; the AU sample contains no positive significant NFA→household-consumption MPC. Structural reinforcement: AAA sovereign (no debt-risk wealth channel), AUD-denominated bank liabilities (interest accrues to the financial sector), super-dominated illiquid wealth (low MPC).

### Re-open trigger (explicit)
A re-estimated household-consumption MPC on net foreign assets — or specifically on net foreign **interest** income (the B_IRN flow) — that returns **positive and significant** on AU data (|t|>2, right sign), controlling for housing and financial wealth. Secondary: a structural shift away from AUD-denominated external liabilities toward FX-denominated household-relevant claims. Until then, `kappa_nfa=0`. **Recommendation: move D3 from DEFER to RETIRED in memory, preserving only the re-open trigger.**

---

## D5 — Accounting-grade nominal disposable income (DINL/DINT/DINP)

### Verdict: **DO a thin report-only deviation overlay (D5a); DEFER the level reconstruction (D5c)**

### The dependency claim is a mis-attribution (VC5 = mixed)
The headline — "D5 requires the nominal-P·Q live primitive and cannot be done as a bounded-deviation reconstruction" — is **refuted on both counts**:
1. **Not the live primitive.** The migration's live primitive is the endogenous Divisia **share** reweighting (a product of two SS-zero deviations → derivative identically 0 at order 1; needs a nonlinear solver). A nominal DIN level is **log-additive, first-order** — the same construction as the already-shipped report-only `ln_YEN/CN/IBN` aggregates (au_pac.mod, commit 8dc5c46). And the ECB consumption system **deflates** DIN→real before use; the OCOR target loads *real* EDIRL/DIRT/EDIRP — it never routes through endogenous nominal shares.
2. **The behavioural substance already ships live.** `s_H_gap` (au_pac.mod:2975) **is** the ECB GSN=DIN−CON saving tie in deviation/share form: `w_sav_L*wt_H_real_gap + w_sav_T*tr_H_real_gap + w_sav_P*prop_H_real_gap − c_share_sav*ln_c_level` (0.71/0.12/0.10/0.88), the three income gaps standing in for DINL/DINT/DINP, feeding the SFC stock `fwstock_gap` via `omega_sav` (:2964). An accounting-grade DIN adds **no new behavioural channel** into consumption — `ln_c_level` (:1721) and `c_hat` (:1737) already read all three income gaps.

### The surviving kernel
The genuinely *nominal-LEVEL* variant — `DE_WAN = comp/head × employees`, full nominal DIN level identities, `B_IRN` net interest, external `b_H↔b_ROW` reconciliation — has **no AUSPAC counterpart** (grep for `comp/head`, `ln_WAN`, `W0_CEN` returns nothing; only `pi_w`, `dln_ulc`, the `ln_n_level` deviation exist). Building it needs nominal employment + comp/head **LEVELS** the order-1 gap form lacks — but these are *first-order RW level carriers* (the migration's price-level-infra phase P1), NOT the 2nd-order share primitive. So even the kernel justifies "needs nominal level carriers," not "needs the live P·Q primitive," and does **not** block the cheap deviation overlay. The real reasons to defer D5c: (a) **near-zero faithfulness gain** (no new consumption channel), and (b) its one genuine new channel `B_IRN→DINP` needs the **D2 external stabiliser** and is **AU-data-rejected** (`alpha_c_fw` t=−0.2).

### Phased breakdown

| Phase | What | Inert-first | Risk | Effort | Gate |
|---|---|---|---|---|---|
| **D5a** *(DO)* | Report-only DEVIATION-form DINL/DINT/DINP overlay: decompose each existing income gap into named nominal-flow components (DINL = comp + GMI − contributions − labour-tax, etc.), share-of-GDP deviation form, each a leaf defined to **sum identically** to the live gap. | Bit-identical by construction — same pattern as the shipped `b_H/w_H/yf_H` SFC block; nothing live reads the decomposition. Regen-free (outside the `esat_consumption` companion → `h_pac_c`/`pv_*` untouched). | low | M | Both gates bit-identical to current; new vars report-only leaves SS=0; closure-wedge unchanged. |
| **D5b** *(optional)* | Pin within-source share dynamics to ABS 5206 ratios. Still report-only. | Changing a leaf's AR coefficients touches no live equation. | low | M | Both gates bit-identical; component shares reproduce ABS 5206 sample means (sanity, not a model gate). |
| **D5c** *(DEFER)* | Accounting-grade nominal LEVEL reconstruction: `DE_WAN=comp/head×employees`, full nominal DIN level identities, `B_IRN`, external SFC closure. Requires D2's `alpha_s_nfa` + folds into nominal-P·Q P1/P2. | Cannot stay bit-identical if wired live — `B_IRN→DINP→consumption` + `b_H/b_ROW` reconciliation re-attach the actual NFA position, re-opening the HYBRID forward-jumper drift `theta_nfa` does not cure. | highest | XL | Inside nominal-P·Q only: D2 prerequisite (`nfa_gdp` tail-drift<0.05 under HYBRID); LR money-neutrality; AU must support `kappa_nfa>0` (currently rejects → likely never gated). |

### Data
**Not the binding constraint — fully downloaded.** ABS 5206 (`abs_5206_household_income.xlsx` + `prepare_household_income.m`; comp A2302888X, GMI A2302887W, imputed-rent A2303570T, property receivable A2302889A, benefits A2302891L/892R, income tax A2302904L, contributions A2302905R, B_IRN interest A2302899F/900C/901F); ABS 5232 wealth stock. The income-source shares the overlay needs are already calibrated to these. What is NOT identified: the live external/B_IRN channel — reinforcing DEFER for D5c.

### Open question (decides whether even D5a is worth M-effort)
If no downstream paper/report actually consumes a nominal DIN level, D5a collapses to a **comment-trap at :2975** documenting that `s_H_gap` already IS the ECB DIN−CON tie (zero-effort) — a cheaper, equally honest terminus. Confirm a concrete consumer before committing the M-effort overlay.

---

## Consolidated risk / effort / gate table

| Sub-phase | Verdict | Regen | Bit-identical inert? | Risk | Effort | Binding gate |
|---|---|---|---|---|---|---|
| C3a (fidelity proof) | DO (precondition) | none | yes (pure regen) | low | 0.25 | <1e-10 vs frozen — **already passes** |
| C3b (PV objects INERT) | DO | none | yes | low | 0.5 | both gates byte-identical |
| C3c (emit pv_inc literals) | DO | contained (2 zero h_pac_c terms) | yes (behaviorally) | low | 0.5 | 5 orig pv_* <1e-10 |
| C3d (GO-LIVE LITE) | DO (last-priority polish) | none (seam kept) | no (1st IRF mover) | med | 0.5 | both regimes; REGIME=2 reverts |
| C3e (FULL self-referential) | **DEFER** | full Phi + 5 pv_* + ~24 h_pac_c | no | high | 2–3 | regen-with-zero; eig band 1.0882 at unit elasticity |
| D2a (INERT wire) | DO | none | yes | low | S | both gates bit-identical |
| D2b (calibrate stabiliser) | DO | none | no | low-med | M | HYBRID tail-drift ≤0.0007 baseline |
| D2c (b3_x sign fix) | optional | none | no (insig→noise) | low | S | export IRF sign-correct |
| D2-DEFER (actual-CA cure) | **DEFER-INDEF** | — | no | highest | XL | inside nominal-P·Q only |
| D3-NULL (doc-only) | DO | none | yes | low | XS | comment-only |
| D3-TOKEN (indirect prop leg) | not recommended | none | yes (start 0) | low-med | S-M | prop_H reversion unchanged |
| D3-FULL (direct kappa_nfa) | **DO NOT BUILD** | none | yes (start 0) | highest | XL | data-rejected + D2 prereq |
| D5a (deviation overlay) | DO | none | yes | low | M | both gates bit-identical |
| D5b (share dynamics) | optional | none | yes | low | M | reproduce ABS 5206 means |
| D5c (nominal LEVEL) | **DEFER** | none (report-only) / C3-class if live | report-only only | highest | XL | inside nominal-P·Q + D2 |

---

## Load-bearing constraints / what NOT to do

1. **Do NOT promote income PVs into `var_c`'s belief law (C3-FULL) for a faithfulness gain.** The belief literal it activates is `=0.0` today; the gain is second-order; it forces the project's most expensive change class (full Phi + 5 `pv_*` + ~24 `h_pac_c` regen) and collides with the unit-elasticity BK explosion. The ECB consumption belief is *backward* — promoting it goes beyond ECB, not toward it.
2. **Do NOT gate D2b against the +1136%/+499% number.** That blow-up belongs to an unbuilt actual-CA construction; the live block already converges (tail-drift 0.0007). Gate D2 against "no worse than the 0.0007 baseline." Claiming D2 cures it is the trap.
3. **Do NOT turn on `kappa_nfa>0` in `wealth_gap` (D3-FULL).** It loads the live accumulator onto a consumption level, re-attaching a permanent component `theta_nfa` (a mechanical EC) does not cure, and the MPC is data-rejected and risks double-counting `inc_out_gap`.
4. **Do NOT claim the nominal-P·Q migration as a hard blocker for D5.** Nominal DIN is log-additive first-order; the consumption system runs on *real* deflated income; the report-only aggregates already ship. Defer D5c on **low value + the D2 external dependency**, stated honestly.
5. **Rename hazard before touching the wealth composite:** the `kappa_ph` collision was already fixed (renamed `kappa_ph_hyst`) this session — but verify before any further wealth-block edit.
6. **Run both gates SEQUENTIALLY** — two dynare builds in `dynare/` race and corrupt each other's codegen. REGIME=0: `check_bk_var` (max|eig|=1.0, monetary reverts). REGIME=2: `check_bk` (n_exp==nfwd, eig band 1.0882, reverts, nfa tail-drift<0.05).

---

## Recommended sequence

**Default: defer all but a conditional C3-LITE.** If there is no appetite for one more increment, the current state (C-bounded + D-lite) is a defensible, reversion-safe, empirically-justified terminus — ship nothing.

If there *is* appetite, in priority order:
1. **D3-NULL** (XS, doc-only) — record the DEFER verdict + re-open trigger + the indirect-B_IRN re-framing in the model comments; retire D3 from the backlog. *Clears the cheapest item permanently.*
2. **D2a + D2b** (S+M) — the small, faithful, regen-free competitiveness leg on the already-converging block. Optionally bundle **D2c** (b3_x sign fix). *Buys reference fidelity, not a new channel; do not oversell.*
3. **D5a** (M) — the report-only deviation DINL/DINT/DINP overlay, **only if** a downstream consumer exists; otherwise collapse to a comment-trap at :2975 (zero effort).
4. **C3-LITE** (C3a→C3d, ~1.5 sess) — **last priority.** The one genuine faithfulness win (per-source forward PVs in the OCOR target, the ECB EDIRL/EDIRP *placement*), at one contained literal regen and the existing realized-vs-belief seam. Gate G1: C3a must hit <1e-10 (it does today) or STOP. Gate G2: pass 3-regime + all-69-revert or revert to the seam (a defensible documented terminus).

**Never** build: C3-FULL (C3e), D2-DEFER (actual-CA), D3-TOKEN/FULL, D5c — absent a specific external-block re-architecture (D2-DEFER/D5c) or new AU data overturning the rejections (D3).

---

## Where the ECB-MC fidelity ceiling sits once A-D-lite are banked

**~85% of ECB-MC consumption-side fidelity**, and that is a *defensible terminus, not an omission to apologise for.* The substantive OCOR upgrade — wealth and per-source income gaining a genuine LR cointegrating MPC in the realized target, plus the income→saving→stock SFC tie (`s_H_gap`→`fwstock_gap`) closed in gap space — is already live and reversion-safe. The residual ~15% decomposes as:
- **Forward-PV expectation form (C3)** — the only recoverable slice, and only *expectation-form* fidelity (the realized LR target is already OCOR-aligned). C3-LITE recovers the ECB *placement* at contained cost; C3-FULL's marginal gain over LITE is second-order and BK-hostile.
- **External NFA→consumption (D2/D3)** — AU-data-rejected at every wealth source (`alpha_c_fw` t=−0.2, wrong sign). The genuinely faithful ECB form is *indirect* (exogenous NFA share, 0.01 scaling, B_IRN→DINP) and already partly present via `alpha_prop_i`. A documented, data-justified semi-structural seam.
- **Accounting-grade nominal DIN (D5)** — report-only cosmetics; the behavioural DIN−CON tie already ships as `s_H_gap`. No consumption channel to recover.

The honest end-state: **C-bounded + D-lite IS the faithful terminus; C3-LITE is the single optional polish; the external/nominal items are a documented seam the AU data independently say is weak.** Pushing past ~85% on the consumption side requires *re-estimation that overturns the AU rejections*, not more model machinery.

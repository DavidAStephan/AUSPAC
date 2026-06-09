# AUSPAC industry-split audit & remediation plan

**Date:** 2026-06-02
**Branch:** `industry-split-audit-fixes`
**Scope:** Audit of how the single-sector FR-BDF (wp736 / FR-BDF-update) production function was
disaggregated into mining (commodities) and non-mining (non-commodities) industries in
`dynare/au_pac.mod`, the supporting data construction in `data/`, and a comparison against the two
closest Australian models, PEER-B (Murphy/Treasury) and PEER-A (Treasury/Outlook Economics).

**Method:** 14-dimension multi-agent audit. Every material finding was independently re-checked by
two adversarial verifiers (an algebra/accounting skeptic and an economic-intent/FR-BDF-fidelity
skeptic). Findings both verifiers refuted were dropped to "non-bugs / open questions". Headline
mechanical claims (#1, #2, #4, the orphaned bridge, P3.5/P3.6 commit ordering) were additionally
re-verified by hand.

---

## Bottom line

The **accounting skeleton** of the four-way split is sound: the GVA potential weights sum to 1.0,
the export residual and the investment/employment composites close, `ln_QN_recon == ln_QN` holds by
construction, and the `lambda_hyst = 0` long-run-neutrality switch is wired consistently across its
three gated channels. The **flagship 100bp monetary IRF (−0.112% ln_Q @Q11) is essentially intact**,
because mining was deliberately built near-rate-insensitive.

But the disaggregation has a cluster of genuine defects **concentrated in exactly the mining/commodity
channel the split exists to create**, and they share one root cause: **P3.6 turned aggregate
investment into a mining-bearing composite (`au_pac.mod:1257`) but several downstream equations and
comments were never reconciled to that change.** These bite commodity / terms-of-trade scenarios, not
the monetary headline — so they stayed hidden.

### IRF evidence (`dynare/paper_irf_peaks.txt`, hand-verified)

| Shock | ln_Q | yhat_au | pi_au | dln_c | dln_ib | dln_n | piQ |
|---|---|---|---|---|---|---|---|
| 100bp monetary | −0.112% @Q11 | −0.076% | −0.003% | −0.036% | −0.051% | −0.009% | +0.012% |
| 1pp foreign demand | +0.130% @Q4 | +0.093% | +0.009% | +0.015% | +0.093% | +0.008% | +0.013% |
| **+10% commodity** | **−0.441% @Q13** | **−0.389%** | **+0.808%** | **+0.101%** | **+0.567%** | **+0.029%** | **+1.294%** |
| 1pp govt | +1.212% @Q11 | +0.813% | −0.001% | −0.056% | +0.510% | +0.050% | −0.007% |

The commodity row is the smoking gun: **GDP falls while consumption, investment, employment and
inflation all rise** — internally incoherent and the wrong sign for a commodity exporter.

---

## How the split was built (architecture recap)

Four-way GVA potential-output partition (FY2022-23 chain-volume shares, `au_pac.mod:1020-1025`):

```
w_qn_m   = 0.1180   mining            -> thin SUPPLY block (no PAC, no FOC, no hysteresis)
w_qn_nm  = 0.6043   non-mining market -> CES + factor FOC + the PAC core
w_qn_nmk = 0.1849   non-market public -> exogenous statistical trend (placeholder gap = yhat_nm)
w_qn_dw  = 0.0928   dwellings         -> exogenous statistical trend (placeholder gap = yhat_nm)
```

Aggregate gap identity (`:1342`): `yhat_au = w_qn_m*q_m_gap + w_qn_nm*yhat_nm + w_qn_nmk*yhat_nmk_gap
+ w_qn_dw*yhat_dw_gap`, with the nmk/dw gaps set equal to `yhat_nm` ⇒ effectively
`yhat_au = 0.118*q_m_gap + 0.882*yhat_nm`.

Non-mining gap law ("additive narrowing", `:1358`): `yhat_nm = yhat_nm(-1) + yhat_dom -
w_x*w_x_res*dln_x_res - w_ib*w_ib_m*dln_ib_m + eps_q`. This replaced an earlier *renormalised* design
(`÷ w_qn_nm`) that broke Blanchard-Kahn.

Mining supply block (`:1456-1517`): commodity/ToT gap → lumpy mining investment ECM → mining capital
(PIM) → capacity ratchet `dln_y_star_m = dln_k_m(-4)` → mining potential; plus a supply-driven
utilisation gap `q_m_gap`, thin output-derived employment, and a world-price-taker deflator
`pi_Q_m = dln_pcom`.

Post-P3.6 the three aggregate factor-demand PAC blocks were retired into composites of a non-mining
clone + the mining leg: `ln_ib_level = w_ib_nm*ln_ib_level_nm + w_ib_m*ln_ib_m_level` (`:1257`),
`ln_n_level = share_n_nm*ln_n_level_nm + share_n_m*ln_N_m` (`:1278`), and `pQ_level =
w_pq_nm*pQ_level_nm + w_pq_m*p_Qm_level` (`:1224`).

---

## Confirmed issues (ranked)

### Core problem cluster — mining → GDP transmission

#### #1 [HIGH] A terms-of-trade boom contracts GDP (wrong sign)
**Where:** `au_pac.mod:1358` (yhat_nm), `:1342` (yhat_au), `:1364` (q_m_gap), `:1762`/`:1765` (dln_x vs
dln_x_res); `dynare/paper_irf_peaks.txt`.
**What:** `yhat_nm` is a random-walk accumulator that permanently subtracts mining-specific demand. The
mining-CAPEX subtraction `-w_ib*w_ib_m*dln_ib_m` correctly cancels (it is already in `yhat_dom` via the
post-P3.6 composite `dln_ib`). But the RESOURCE-EXPORT subtraction `-w_x*w_x_res*dln_x_res` is
**one-sided**: `dln_x_res` (`:1765`, `eta_xm*dln_Q_m`) appears on a RHS *only* at `:1358`. It does NOT
enter `dln_x` (`:1762`, foreign-demand/RER only — the commodity term `b4_x` was retired) and does NOT
enter `yhat_dom`. So a commodity boom raises `dln_x_res`, which accumulates as a permanent drag on the
0.882-weighted non-mining gap, while the only positive commodity→GDP channel, `w_qn_m*q_m_gap`, is
negligible (`psi_qm = 0.0199`, t=0.94, insignificant). Issue #4 makes `ln_QN` itself fall too, so
`ln_Q` (−0.44%) is more negative than `yhat_au` (−0.39%).
**Why it matters:** AUSPAC exists to run commodity-vs-monetary scenarios for a commodity exporter. A
contractionary ToT boom is a first-order, sign-level defect in the headline use case and contradicts
peer AU models and RBA priors. Invisible under the 100bp MP shock (`dln_pcom ≈ 0`).
**Fix (chosen):** remove the one-sided phantom drag — let mining VA reach GDP through the supply side
(`ln_QN_m` potential + `q_m_gap` utilisation, weighted `w_qn_m`). Keep the mining-capex subtraction.
*Note on no-calibration discipline:* the two channels that would make the boom **strongly** expansionary
— the ToT income effect `lambda_toti = 0.00957` (t=1.23) and the commodity→utilisation `psi_qm = 0.0199`
(t=0.94) — are already the verbatim AU OLS estimates and are genuinely weak in AU data. They must not be
calibrated up. Making the boom *robustly* expansionary therefore depends on **re-estimation on a proper
ex-mining basis** (see decision Q2 / issue #3), not on hand-tuning. The structural fix removes the bug;
the magnitude of the expansion is then whatever the honestly-estimated channels deliver.

#### #2 [HIGH] Mining-capex IMPORT double-count (~2.59×)
**Where:** `au_pac.mod:1789` (iad), `:1257`/`:1432` (composite dln_ib), `:1467` (ln_ib_m_level),
`:1782-1787` (now-false comment); `:1793` (iad_e, minor).
**What:** Post-P3.6 `dln_ib = w_ib_nm*Δln_ib_level_nm + w_ib_m*dln_ib_m`, so the generic term
`w_iad_ne_ib*dln_ib` already absorbs `0.276*0.169 = 0.0466` of `dln_ib_m`, and the explicit add-on
`omega_m_imp*w_ib_m*dln_ib_m` adds another `0.174*0.169 = 0.0294`. Effective mining-capex import content
= `0.276 + 0.174 = 0.450` vs the intended I-O content ~0.174 — a **2.59× overstatement**. The defending
comment asserts `dln_ib` is mining-free and that the fix "becomes valid once P3.6 makes aggregate dln_ib
a composite" — git confirms P3.5 (`949ffb9`) preceded P3.6 (`eabb965`), the precondition was met, but the
fix was never applied. Propagates into both the SR import flow (`dln_m_ne`, `:1813`) and the LR import
target (`ln_d_iad_ne` → `ln_m_ne_eq`, `:1801`/`:1805`).
**Why it matters:** over-leaks ~2.6× too much of a mining-investment boom into imports, biasing the
net-export / GDP response to commodity & mining-capex shocks downward — the exact channel P3.5 was built
to capture. Negligible under the 100bp MP shock.
**Fix (chosen):** apply the deferred de-double-count — replace `w_iad_ne_ib*dln_ib` with the non-mining
flow `w_iad_ne_ib*(dln_ib - w_ib_m*dln_ib_m)` and keep `omega_m_imp*w_ib_m*dln_ib_m` as the sole
mining-capex import channel ⇒ mining gets exactly 0.174. Apply the same strip to `iad_e` (`:1793`,
negligible). Rewrite the false comment.

#### #3 [HIGH] The "non-mining" investment leg is estimated on TOTAL business investment
**Where:** `au_pac.mod:1257`/`:1300-1301`; `data/pac_blocks/estimate_pac_business_inv.m:56`;
`dynare/aux/aux_business_inv_nm.mod`.
**What:** the composite adds a mining leg on top of `ln_ib_level_nm` treated as non-mining, but
`ln_ib_level_nm` is estimated on `ext.au_gfcf_nondwelling` = TOTAL non-dwelling business GFCF (mining
included), and no non-mining-only series exists in `data/`. Verifiers downgraded the original
"critical / 1.83× double-count" to provenance/fidelity (the production block responds via the
non-mining gap `yhat_nm*b3_ib`, so it does not mechanically replay total investment). It remains a leg
labelled `_nm` with total-GFCF adjustment dynamics and no non-mining series behind it.
**Fix:** build a genuine ex-mining series and re-estimate `ln_ib_level_nm`; OR keep it as the TOTAL PAC
and drop the `+w_ib_m*ln_ib_m_level` composite term — not both. **Enabled by decision Q2 (build the series).**

**RESOLVED 2026-06-02 (provenance).** Built a genuine ex-mining series:
`data/build_nonmining_investment_quarterly.py` → `data/nonmining_investment_quarterly_cvm.csv` — non-mining-MARKET
non-dwelling business GFCF (chain volume, 1987Q3–2025Q4, 154q). Annual benchmark = ABS 5204 T64 industry GFCF (sum of
the 15 market industries, excl mining / public-services / dwellings); disaggregated by Denton-PFD with the ABS 5625
"Non-Mining" capex indicator (annual constraint exact to 2e-16; indicator corr 0.955). Re-estimated the PAC on it
(`data/pac_blocks/estimate_pac_business_inv_nm.m` → `results_business_inv_nm.txt`): **non-mining REJECTS the PAC
restriction too** (R²=0.185, `beta_3` t=−0.57 insig, no valid χ root, b0/b1/b2 driven to explosive bounds). So the
wp1044 Option-1 calibration is the correct fallback for the `_nm` clone — now validated on the RIGHT (ex-mining)
series, not total GFCF. **`.mod` coefficients UNCHANGED** (comment-only update at the `ln_ib_level_nm` block; no Dynare
re-run needed). Two findings spun off: (a) the ECM target `ib_hat` still loads on `yhat_au` not `yhat_nm` (audit #5);
(b) the data mining flow-share of business GFCF is **~0.20** (FY19–23, from T64) vs the model's `w_ib_m=0.169`
(open-Q #6) — `w_ib_m` looks ~low; changing it ripples through the composite, narrowing, import-nexus and the #4
capital strip, so it needs its own re-verification before any change.

#### #4 [HIGH] Stock-vs-flow share mismatch makes potential output fall in a mining boom
**Where:** `au_pac.mod:1488` (dln_k_nm), `:1441` (dln_k from composite dln_ib), `:1490`/`:1559`;
`w_k_m = 0.247` (`:1039`), `w_ib_m = 0.169` (`:1046`).
**What:** `dln_k` (`:1441`) is a single PIM filter of the composite `dln_ib`, so mining enters at the
FLOW share `w_ib_m = 0.169`. The residual `dln_k_nm = (dln_k - w_k_m*dln_k_m)/(1-w_k_m)` strips mining
at the STOCK share `w_k_m = 0.247`. The net steady-state coefficient on mining-investment growth in
`dln_k_nm` is `(0.169-0.247)/0.753 = -0.1036` (should be 0) and on non-mining `1.1036` (should be 1).
This leaks `-0.1036*alpha_nm*w_qn_nm = -0.0219` into aggregate potential per unit mining-capital growth,
so measured non-mining potential FALLS during a mining boom (backwards), and mining's net potential
contribution is understated ~18.6%. `ln_QN_recon == ln_QN` does NOT catch this — it holds by
identical-weight construction regardless of the (wrong) contents of `dln_y_star_nm`, so `ln_QN` itself
is biased. Contributes to #1 (makes `ln_Q` more negative than `yhat_au`).
**Fix (chosen):** strip mining using the FLOW weight it actually entered with:
`dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1-w_ib_m)`. (Cleaner long-run alternative: build `dln_k_nm` from
its own non-mining PIM — deferred, it adds a state.) A small transition-only residual from
`delta_k = 0.0134` vs `delta_k_m = 0.0154` integrates to ~0.

### Secondary internal-consistency issues

#### #5 [MEDIUM] Clone ECM targets keyed to the wrong gap
`piQ_hat`/`ib_hat`/`n_hat` load on `yhat_au` (`:1227`/`:1260`/`:1281`) while the belief VARs that
generated the frozen clone h-vectors load them on `yhat_nm` (`aux_pQ_nm.mod:187`,
`aux_business_inv_nm.mod:151`, `aux_employment_nm.mod:151`). Since the aggregate hosts were retired,
these targets now anchor only the non-mining clones, contaminating the realised target by
`0.118*q_m_gap`. The belief was re-pointed at P3.6; the production target laws were missed.
**Fix:** change the three target laws to `yhat_nm(-1)`; leave `c_hat`/`ih_hat` on `yhat_au`.

**RESOLVED 2026-06-02** (branch `audit-fix-5-7-wiring`). Re-pointed `piQ_hat` (au_pac.mod:1240), `ib_hat`
(:1273), `n_hat` (:1294) from `yhat_au(-1)` to `yhat_nm(-1)` — now consistent with the belief VARs that
generated the frozen clone h-vectors (so **no `h_pac` regen** needed; it removes the `0.118*q_m_gap` mining
contamination the belief excluded). `c_hat`/`ih_hat`/`yh_ratio_hat` left on `yhat_au`. SS-invariant.
Dynare-verified: BK n_exp=5 / max|eig|=1.08707; monetary ln_Q −0.1110% @Q11 (was −0.1114%), commodity
+0.1855% @Q13 — headline preserved, commodity still expansionary.

#### #6 [MEDIUM] Mining-investment ECM is mostly calibrated under an "estimated" label
`au_pac.mod:1463-1465`. The AU OLS is a pure growth regression with ONE significant forcing coefficient
(`comgap`=+0.1873, t=2.29), no level/EC term and no rate term. The model factors it into
`b0_ibm=0.10 × theta_ibm=1.873` (both calibrated) and bolts on a level mean-reversion and a rate channel
`sigma_ibm=0.05` — neither estimated. **Fix:** re-estimate in the actual ECM form (include
`ln_ib_m_level(-1)` and an `i_gap` regressor) so the three loadings are jointly identified, or collapse
to the estimated growth form `b0_ibm*comgap(-1)` with `b0_ibm=0.1873`.

**RESOLVED 2026-06-02 (batch 2, branch `audit-fix-6-mining-ecm`).** Re-estimated jointly in the model's ECM
form (`data/pac_blocks/estimate_mining_investment_ecm.py` → `results_mining_investment_ecm.txt`), in pp,
with the model's own `pcom_gap = AR(0.92)` accumulator as the commodity regressor (this also discharges
#8's deferred construction caveat). **The level-EC term is significant & right-signed** (`a3=−0.141`,
t=−2.9) — so error-correction IS supported (not a pure growth process). **The rate term is insignificant
and wrong-signed** (t=0.92) — mining capex confirmed rate-insensitive. Restricted ECM (rate dropped),
N=151: **`b0_ibm=0.141`** (was 0.10), **`theta_ibm=0.944`** (was 1.873), **`sigma_ibm=0`** (was 0.05;
the implied −27.8 is absurd/destabilising → the "verbatim unless Dynare fails" exception), **`b1_ibm=0.029`**
(was 0.1321), **`b3_ibm=0.121`** (was 0.3561). Commodity loading `b0·theta=0.133` is ~29% below the old
0.187 → **AU mining investment is genuinely less commodity-sensitive than the calibration assumed.**
Dynare-verified: BK n_exp=5; monetary −0.1102% @Q11 (unchanged); **commodity ln_Q peak +0.19%** (down from
+0.51%, and now peaking early @Q6 as the weaker capacity ratchet recedes) — still expansionary throughout;
recon 2.72e-13. So #8's only live concern (eps_q_m placeholder std) is the lone remaining mining-block item.

#### #7 [MEDIUM] No GDP-E = GDP-P closure / missing double-count guard
`au_pac.mod:1342`/`:1358`/`:1364`; `next_session.md:52-53`. `yhat_au` is now a hybrid supply/demand gap;
the dropped mining demand `Σ(M)` is re-expressed only via supply-driven `q_m_gap`, and nothing enforces
that they match. The intended `sd_gap` reconciliation diagnostic (GATE-2 guard) is unimplemented (no
`sd_gap`/`yhat_E` anywhere). This is precisely the guard that would have caught #1.
**Fix:** add a no-feedback accumulator `yhat_E = yhat_E(-1) + yhat_dom; sd_gap = yhat_E - yhat_au` and
bound its variance against the ABS GDP-P/GDP-E discrepancy. Document that `yhat_au` no longer equals
accumulated `yhat_dom`.

**RESOLVED 2026-06-02** (branch `audit-fix-5-7-wiring`). Added `yhat_E` (pure expenditure-gap accumulator =
the old single-sector `yhat_au`) and `sd_gap = yhat_E − yhat_au`, both REPORTING-ONLY (feed nothing). The
`yhat_E` unit root did NOT break BK (n_exp=5, max|eig|=1.08707 unchanged — it joins the existing I(1)
reporting accumulators). The guard is now live: **monetary `max|sd_gap|=0.0103%`** (≈0 — mining inert, so
GDP-E≈GDP-P as it should be) and **commodity `sd_gap @Q40=+0.069%`** (a small, bounded expenditure-vs-
production wedge from the supply-side routing of mining VA — the large drift this guard is meant to catch is
absent now that #1 is fixed). Declared at au_pac.mod, SS=0; reported in `stoch_simul`.

#### #8 [MEDIUM] `pcom_gap` units/construction mismatch (~100× on the q_m_gap forcing)
`au_pac.mod:1457`/`:1364`/`:1463`; `data/pac_blocks/estimate_mining_supply.py`;
`results_coupling1_toti.txt`. The model's `pcom_gap` is a pp-scaled AR(0.92) accumulator of `dln_pcom`,
but `psi_qm`/`theta_ibm` were estimated against a decimal-log HP-gap. Dormant under MP (insignificant
worst channel) but corrupts commodity scenarios; a ~100×-amplified `theta_ibm` into mining investment is
consistent with the oversized `dln_ib +0.57%` in the backwards commodity IRF. **Fix:** pin the
pp-vs-decimal convention and rebuild `pcom_gap` to match the OLS basis (rescale `psi_qm`/`theta_ibm` by
100, or rebuild `pcom_gap` as the HP-gap of the pp-scaled log level); re-check `eps_q_m=0.03` scaling.

### Provenance & documentation (relevant to the "nothing calibrated" principle)

#### #9 [LOW] `eta_xm` is a nominal level ratio used as a real-volume growth elasticity
`au_pac.mod:1041`/`:1765`; `build_io_bridge.py:242`. `eta_xm=1.1294 = 330588/292712` is a ratio of two
nominal gross-value levels used as the elasticity of resource-export VOLUME growth to mining-VA VOLUME
growth. Natural volume value ~1.0; the ~13% overstatement over-subtracts resource exports (compounds
#1). **Fix:** justify ~1.0 under near-full export of mining output, or estimate `d ln(resource export
vol)/d ln(mining VA vol)` on ABS chain-volume; document the 1.13 as a base-year level ratio.

#### #10 [LOW] Provenance mislabels in the CES/employment split
`au_pac.mod:1055`/`:867-868`/`:1038`; `data/estimate_ces_2026_sector.m`. (1) `n_q_m=0.2241` is tagged
"AU OLS t=1.70" but no script estimates it. (2) `sigma_nm` was estimated at ~0.12–0.29, FAILED its
GATE-1a [0.4,0.6] band (DW=0.32, no cointegration) and fell back to the aggregate `sigma_ces=0.5366`,
so `gamma_ulc_nm=0.3488=(1-0.35)*0.5366` and `gamma_uck_nm=0.1878=0.35*0.5366` differ from the aggregate
ONLY through the calibrated `alpha_nm=0.35` gap — the price-side sector split adds no
substitution-elasticity information. (3) `alpha_nm=0.35` is a hardcoded prior. The low `sigma_nm` may be
an artifact of using the aggregate GDP IPD (not a sector VA deflator) as the slope-identifying regressor.
**Fix:** relabel to actual provenance; optionally compute `alpha_nm` from non-mining GOS/VA and re-run
the CES with an ex-mining VA deflator before trusting the `sigma_nm` rejection.

**RESOLVED 2026-06-02 (the `sigma_nm` re-test — the substantive part).** ABS publishes quarterly industry
GVA only in chain volume (no quarterly current-price industry GVA → no clean quarterly VA deflator), but
the contamination the audit suspected is the mining/commodity EXPORT-price swing in the production-side GDP
IPD. The expenditure-side **domestic** deflators (Domestic Final Demand / GNE) exclude exactly that export
channel. Re-ran the labour-FOC `sigma` (`data/estimate_ces_nm_deflator_retest.m` →
`results_ces_nm_deflator_retest.txt`) swapping only `log_PQ`:

| `log_PQ` | σ(level) | t | DW | R² | σ(FD) |
|---|---|---|---|---|---|
| GDP IPD (baseline, contaminated) | 0.118 | 4.5 | 0.32 | 0.16 | 0.29 |
| Domestic Final Demand | **0.545** | 12.9 | 0.39 | 0.61 | 0.77 |
| Gross National Expenditure | **0.558** | 12.9 | 0.40 | 0.62 | 0.71 |

**Verdict: the low `sigma_nm` was a DEFLATOR ARTIFACT.** With a domestic (export-free) deflator σ_nm jumps
0.12→**~0.55** (R² 0.16→0.61, t=12.9), passing the GATE-1a σ-band — and ~0.545 ≈ the fallback 0.5366, so
the fallback *value* was right; only its provenance was wrong. **Written back:** `sigma_nm=0.545` →
`gamma_ulc_nm` 0.3488→**0.3543**, `gamma_uck_nm` 0.1878→**0.1908** (au_pac.mod:867-868). These are
contemporaneous cost-push terms in `pQ_level_nm`, NOT in the belief VAR → **no `h_pac_pQ_nm` regen** needed;
SS-invariant. Re-verified in Dynare 7.0: BK n_exp=5, max|eig|=1.08707, commodity +0.18%@Q13, monetary
−0.1114%@Q11, recon 2.66e-14 — all unchanged (the <2% change is innocuous). `n_q_m` provenance corrected
in-code (calibrated, not "AU OLS"; reporting-only). `alpha_nm=0.35` remains a calibrated prior (its comment
already says so); computing it from non-mining GOS/VA is a minor optional follow-up.

#### #11 [LOW] Orphaned I-O VA-content bridge weights
`data/build_io_bridge.py:520-604`, `io_bridge_coefficients.csv:2-7`. Six VA-content routing weights
(`w_nm_c=0.8168`, `w_nm_ib=0.6929`, `w_nm_ih`, `w_nm_g=0.886`, `w_nm_xnr=0.680`, `w_nm_m`) labelled
"single source of truth" are NEVER read by `au_pac.mod` (grep returns zero matches) — the additive
narrowing abandoned VA-content routing and uses raw expenditure weights. Benign now, but a maintainer
re-wiring them into `yhat_dom` would silently re-break BK (the renormalised design's known failure mode).
**Fix:** add a header note to `build_io_bridge.py` / `io_bridge_coefficients.csv` stating `w_nm_*` are
NOT consumed by the current additive-narrowing model (only `w_x_res`/`eta_xm`/`w_qn_*`/`w_pq_*` are live).

#### #12 [LOW] Small SS residuals + stale comments
`au_pac.mod:703`/`767`/`817`/`834`/`851` (h_pac constants). The active PAC expectation equations
evaluate at the declared SS to their non-zero constants (up to `-3.265e-5`), leaving SS residuals above
Dynare's 1e-6 default tolerance (the model still BK-solves and is Q200-neutral). Several clone/regen
comments are stale, and the `project_additive_vs_renorm_narrowing` memory conflates the additive step
(no regen) with the belief rewrite (which DID need a regen). **Fix:** confirm via `resid;` /
`model_diagnostics` in Dynare 7.0; if non-trivial, zero the PAC expectation constants or assign them in
`steady_state_model`. Refresh the stale headers and correct the memory note.

---

## Batch-1 resolutions (low-hanging items, 2026-06-02, branch `audit-fix-batch1`)

- **#8 (`pcom_gap` scale) — DOCUMENTED, no value change.** Investigation showed there is **no 100× bug**: `psi_qm`/`theta_ibm`/`b3_ibm` are log-on-log slopes → **scale-invariant**, so the decimal-HP-gap fit applies unchanged to the model's pp-scaled `pcom_gap`, and the `q_m_gap` equation is dimensionally pp-consistent (the stricter audit verifier was wrong on the 100×). The genuine residuals — `eps_q_m=0.03` is a placeholder std, and the model's `pcom_gap` is an **AR(0.92) accumulator** vs the OLS **HP-gap** (a *construction* mismatch) — are documented at au_pac.mod and **deferred to #6** (the mining-block re-estimation, where the model's own `pcom_gap` basis will be used).
- **#9 (`eta_xm`) — FIXED.** `1.1294` (a nominal gross-value level ratio misused as a volume-growth elasticity) → **`1.0`** (volume elasticity under near-full export of mining output). REPORTING-ONLY since the #1 fix removed `dln_x_res` from `yhat_nm` (it now feeds only the `dln_x_nonres` decomposition) — no real-economy/IRF impact; Dynare-confirmed.
- **#6-openQ (`w_ib_m`) — FIXED with data provenance.** `0.169` (unsourced) → **`0.21`** = mining/(mining+non-mining-market) GFCF flow from ABS 5204 T64 (FY2019–23 = 0.198/0.214/0.214/0.218/0.204; FY2022–23 avg 0.211), `w_ib_nm`→0.79. Flows through the composite, narrowing, import-nexus and the #4 capital strip via the shared param. Dynare-verified: BK n_exp=5, monetary −0.1101% @Q11, commodity still expansionary (+0.14% @Q13; slightly trimmed as more mining capex is netted/imported), `sd_gap` 0.090%.
- **#11 (orphaned I-O bridge) — DOCUMENTED.** Prominent header note added to `build_io_bridge.py`: the per-component VA-content weights `w_nm_*` are NOT consumed by the additive-narrowing model (only `w_x_res`/`eta_xm`/`w_qn_*`/`w_pq_*` are live); do not re-wire them (the renormalised design they belong to broke BK).
- **#12 (SS residuals + stale comments) — DOCUMENTED.** The ~3.3e-5 SS residuals from non-zero PAC expectation constants are immaterial (model BK-solves, Q200-neutral) — the PAC constants were **not** touched (they are part of the frozen h-vectors). Refreshed the stale P3.4 clone-block comment (it described the clones as "inert scaffolding for P3.6"; they are now live), annotated the self-consistency caveat for the #5/#10 partial closure, and corrected the `additive-vs-renorm-narrowing` memory (distinguishing the belief-rewrite+regen step from the additive-narrowing step).

---

## Batch-3: structural commodity-magnitude levers — TESTED against AU data (2026-06-02, branch `audit-fix-batch3-structural-tests`)

The peer AU models reference comparison suggested three structural levers that could strengthen the (now modest,
+0.19% post-#6) commodity IRF. Per the estimation-over-calibration rule these were treated as **hypotheses to
test, not values to impose** (`data/pac_blocks/estimate_mining_structural_tests.py` →
`results_mining_structural_tests.txt`). **Verdict: largely NOT supported on AU data → no model changes.**

- **L1 — rate-sensitive mining investment (PEER-B Tobin's-q on the real long rate).** REJECTED. #6 already
  found mining capex insensitive to the policy rate; re-tested against the **real 10y long rate** (the
  cost-of-capital PEER-B uses): `real_i10_gap` coefficient **t=−0.76, insignificant**. AU mining capex is
  commodity/global-driven, not domestic-rate-driven. `sigma_ibm=0` stands; **no change.**
- **L2 — resource-export RER elasticity (`b_xres`).** Not warranted. After audit #1, `dln_x_res` is
  reporting-only (it feeds the `dln_x_nonres` decomposition, not GDP), and AU resource-export *volumes* are
  price-taker / capacity-bound (RER-insensitive short-run; the ToT effect is a *price/revenue* channel,
  already in `lambda_toti`). Making `b_xres` bite would need a CET redesign of mining output. `b_xres=0`
  retained. (A full volume-vs-TWI test needs the pre-2009 TWI splice — low value given the reporting-only status.)
- **L3 — decreasing returns to mining capital — RESOLVED 2026-06-02 (the PEER-A, NOT PEER-B, route).** The first
  pass mis-estimated this (a labour-less levels regression gave a spurious ~0.10–0.16) and the lever was wrongly
  framed as needing a multi-session PEER-B *fixed-factor* redesign. **Correction (user):** PEER-A has **no fixed
  factor** — each industry is a CRS-CES with capital share `ck`, labour share `cl`, substitution `cs`, and a
  **capital-augmenting efficiency `eff<ind>c`** (mining: `effminc`); the capacity elasticity w.r.t. capital is
  just the capital share, and a fixed factor is one (PEER-B) micro-foundation but unnecessary. Re-estimated
  *with labour* (`data/pac_blocks/estimate_mining_capital_elasticity.py`): levels production-fn capital
  elasticity **`kK=0.514`** (cointegrating, labour + commodity-cycle controls), growth-form 0.33. Income-share
  cross-check: PEER-A lumps resource rent into `ck` (~0.84), but the elasticity of the *reproducible* capital
  `dln_k_m` actually measures, net of rent, is ~0.42–0.59 — and **0.51 sits right there.** **Written back:**
  `kappa_qk_m` 1.0 → **0.51**, and the ratchet is now `dln_y_star_m = kappa_qk_m·(dln_k_m(-4) + dln_tfp)` — the
  `+dln_tfp` is the PEER-A `effminc` capital-augmenting productivity term (the user's K-augmenting-productivity
  route to the fixed-factor effect, no fixed-factor state). Dynare-verified: BK n_exp=5; monetary −0.1102% @Q11
  (unchanged); commodity ln_Q peak +0.18% @Q6, +0.10% @Q13, fading to ~0 (tiny −0.015% dip @Q26) — still
  net-expansionary, now with a realistic ~0.5 capacity elasticity; recon 7.95e-14.

**Bottom line:** AU's resource sector really is commodity/supply-driven, rate/RER-insensitive (L1/L2), and only
~0.5-elastic to capital (L3). So a 10% commodity boom is **modestly, mostly-transitorily expansionary (~+0.18%
peak)** — the honest data-grounded magnitude after replacing the optimistic calibrations (constant returns,
high commodity sensitivity) with AU estimates. NOT an artifact to be inflated by importing PEER-B structure the
data rejects.

---

## Two findings the verifiers REFUTED (do NOT chase)

- **Deflator composite `pQ_level` summing to 0.7188 is NOT a 28% under-statement bug** (`:1224`). The
  three nominal VA shares (0.602/0.117/0.281) sum to exactly 1.0; dropping the zero-deviation non-market
  term is the algebraically correct production-weighted deflator under the documented assumption. A
  `÷0.7188` renormalisation would INJECT error. Residual (documentation only): whether public/dwelling
  VA deflators should carry mild procyclicality rather than exactly zero.
- **Non-energy IAD weights summing to 1.073 is NOT a 7.3% over-response bug.** These are FR-BDF import-
  CONTENT shares (FR-BDF's own non-energy IAD sums to 1.192 because exports re-export ~33% imported
  content). AU's 1.073 is more conservative than source. Residual: a one-line comment clarifying they are
  import-content (not expenditure) shares.

---

## Terms-of-trade income channel — investigated & re-specified (2026-06-02, branch `audit-tot-income-channel`)

Sought a stronger/more-persistent commodity response via the ToT-income channel (the remaining demand-side lever).
A 4-strand investigation (existing estimation, the PEER-A docx, the RBA transmission PDF, data inventory) +
`data/pac_blocks/estimate_tot_fiscal_channels.py` found **no clean expansionary demand-side channel exists in AU
data** — and exposed that the prior "expansionary" commodity IRF was partly a mis-specification artifact:

- **Household ToT→consumption channel is statistically ZERO and was mis-specified.** The old `lambda_toti=0.00957`
  was a consumption-GAP-on-HP-gap coefficient applied to a consumption-GROWTH equation, conditioned on the endogenous
  `ygap`. Re-estimated **matched** (`100*dln(au_consumption)` on the AR(0.92) commodity accumulator the model feeds,
  no `ygap`): **−0.0047, t=−0.50** (zero). Worse, the spec is structurally unsound — a *persistent* gap (`pcom_gap`
  accumulator) in a *growth* equation drifts the consumption level without bound, so any noisy ~0 coefficient amplifies
  into a spurious IRF (the +0.00957 silently **inflated** the commodity IRF with a phantom +push; the matched −0.0047
  flipped it contractionary). **Set `lambda_toti = 0`** (channel absent — the honest, no-phantom value). PEER-A agrees:
  household income `ynz` = labour + benefits, ToT excluded. (AU mining is ~foreign-owned + import-heavy, so the ToT
  windfall leaks abroad rather than to household income.)
- **Fiscal windfall is real but not recycled.** CIT-revenue gap on the commodity gap = **+0.24 (t=3.8)** — the windfall
  genuinely accrues to the fiscal sector (PEER-A routes it to company tax on mining GOS). BUT AU **government spending
  does not rise procyclically** with commodities (`dln_g`~commodity t=−1.1, **wrong-signed**) — the windfall is
  saved/used for surpluses & tax-cuts, not procyclical spending. So there is **no estimable expansionary fiscal
  recycling leg**; wiring one would be calibration, not estimation.
- **Mining-profit→investment: already in the model** (full commodity pass-through `pi_Q_m` + the estimated mining-inv
  ECM); adding more would double-count.

**Honest commodity-IRF, phantom removed (`lambda_toti=0`, Dynare-verified):** BK n_exp=5; monetary −0.1102% @Q11
(unchanged); recon 9.8e-14; commodity ln_Q **mixed/muted** — a small early dip (−0.067% @Q9, the policy/RER offset to
commodity-driven inflation) then mildly positive via the slow mining-capacity build (+0.137% @Q36, +0.014% @Q200).
**This supersedes the earlier "+0.18% expansionary" reading, which was partly the `lambda_toti` phantom.** The truthful
result: a 10% commodity-price boom is roughly neutral-to-mildly-positive for AU GDP — domestic commodity transmission
is genuinely weak/slow (foreign-owned & import-heavy mining, dead household income channel, fiscal saving) and the
boom's CPI spike triggers a policy/exchange-rate offset.

**Open question this raised (not the ToT-income channel — a separate lever):** the small early *contraction* is the
Taylor rule tightening on commodity-driven (terms-of-trade/supply-side) headline inflation. If the policy rule should
"look through" ToT inflation (respond to underlying, not headline), the early dip would shrink and the boom would read
cleaner-expansionary — a legitimate **policy-reaction-function** refinement, distinct from (and not resolved by) the
income channel.

---

## Reference comparison

**PEER-B** (Murphy et al., Treasury) — closest published AU multi-sector benchmark. Disaggregates
non-commodities / mining / agriculture + a housing quasi-industry, each with a unified CES/CET
production-and-trade technology and an industry-specific FIXED FACTOR (mineral resources for mining,
land for agriculture/dwellings). Mining is flexible-price/supply-determined but still RATE-SENSITIVE: a
full Tobin's-q investment equation whose cost of capital uses the real 10-year bond rate; output pinned
to capital + the fixed factor; terms-of-trade (P^X/P^M) is the long-run driver of relative output
prices. Commodity export VOLUMES are NOT exogenous — the fixed factor + a CET give an upward-sloping
export supply curve, so volumes respond to relative prices/RER. Housing is a rent-clearing quasi-industry
with a mortgage-rate investment channel.

**PEER-A** (TRYM lineage, ECM) — ~8 supply industries via an inverted I-O table (`[I-A]^-1 D`) through an
Almost-Ideal-Demand-System. Each industry's production function is a **CRS-CES — NO fixed factor** (verified
from the Outlook Economics *Equation Listing*, mining block A2: substitution `csmin`, capital/labour shares
`ckmin`/`clmin`, a labour-augmenting efficiency `effmin` and a **capital-augmenting efficiency `effminc`**) —
jointly estimated across employment + investment (`IMIN`) + output-price equations via the shared
marginal-product parameters. The capacity elasticity w.r.t. capital is the CES capital share `ckmin` (which
lumps the resource rent into capital, vs PEER-B's separate fixed factor); a `qres` resource-equity term and the
required return `rrminta` (off the bond rate) drive investment. So **the PEER-A-equivalent of PEER-B's fixed
factor is the CES capital share < 1 plus the capital-augmenting efficiency trend** — exactly the route taken
for audit L3 (`kappa_qk_m=0.51` + `dln_tfp`). A ToT improvement is expansionary via household real income,
mining profits/investment and government revenue. A single cost-minimising import propensity per industry
makes a mining-capex import double-count structurally impossible (cf. #2).

**Lessons for AUSPAC (all implementable within PAC):**
1. Make commodity booms expansionary (fix #1; the weak `lambda_toti`/`psi_qm` are honest AU estimates, so
   robustness needs re-estimation, not calibration).
2. Make mining investment rate-sensitive via a real long-rate/WACC Tobin's-q (PEER-B Eq 3c), not the
   throttled `sigma_ibm` on the short-rate gap. → **TESTED (batch 3, L1): REJECTED on AU data** — mining capex
   is insensitive to both the policy rate (#6) and the real long rate (t=−0.76). `sigma_ibm=0`.
3. Give resource exports a genuine relative-price/RER elasticity (PEER-B's CET) instead of `b_xres=0`. →
   **TESTED (batch 3, L2): not warranted** — `dln_x_res` is reporting-only post-#1 and AU resource *volumes*
   are price-taker/capacity-bound. `b_xres=0` retained.
4. Make mining capacity have decreasing returns to capital. PEER-B does this with a mineral-resource **fixed
   factor**; **PEER-A (no fixed factor) does it with a CES capital share < 1 + capital-augmenting efficiency**.
   → **DONE (batch 3, L3, the PEER-A route):** `kappa_qk_m` 1.0 → 0.51 (estimated) + `dln_tfp` augmenting term.
5. Give dwellings (and ideally non-market) real structural blocks — the "four-sector" framing is
   effectively two-sector for gap dynamics (`yhat_dw_gap = yhat_nmk_gap = yhat_nm`, zero non-market price
   deviation). A minimal rent/mortgage dwelling block (PEER-B Eq 4) would restore a housing monetary channel.
6. Adopt PEER-A's joint-estimation discipline for the mining block (employment + investment + output-price);
   real LNG/iron-ore build lags are far longer and lumpier than 4 quarters.

AUSPAC's PAC + forward-looking-expectations core is genuinely SUPERIOR to PEER-A's backward ECMs for an
identified monetary-transmission tool — keep it.

---

## Decisions (from the user, 2026-06-02)

- **Q1 — Should a commodity boom be expansionary?** YES. Drives the #1 fix toward removing the phantom
  drag (and, where the magnitude proves too weak, re-estimating the genuine channels rather than
  calibrating them up).
- **Q2 — Can we build an ex-mining business-investment series and a sector VA deflator from ABS?** YES.
  Enables the #3 re-estimation of `ln_ib_level_nm` and the #10 re-test of the gate-failed `sigma_nm`
  (`au_gfcf_nondwelling − mining_investment_quarterly_cvm`; ABS 5204/5206 industry deflators).

---

## Implementation plan

**This commit batch (#1, #2, #4 — pure structural/accounting fixes, no calibration changes):**

1. **#1** — `au_pac.mod:1358`: drop the one-sided `- w_x*w_x_res*dln_x_res` phantom drag from `yhat_nm`.
   Mining VA reaches GDP via the supply side (`ln_QN_m` + `q_m_gap`). The resource-export decomposition
   (`dln_x_res`/`dln_x_nonres`) remains as reporting.
2. **#2** — `au_pac.mod:1789`/`:1793`: replace `w_iad_ne_ib*dln_ib` → `w_iad_ne_ib*(dln_ib -
   w_ib_m*dln_ib_m)` and `w_iad_e_ib*dln_ib` → `w_iad_e_ib*(dln_ib - w_ib_m*dln_ib_m)`; keep the explicit
   `omega_m_imp*w_ib_m*dln_ib_m`. Rewrite the false comment at `:1782-1787`.
3. **#4** — `au_pac.mod:1488`: `dln_k_nm = (dln_k - w_ib_m*dln_k_m)/(1 - w_ib_m)`.

**VERIFICATION — DONE & PASSED (2026-06-02, MATLAB R2026a + Dynare 7.0, `dynare/verify_p37.m`):**

| Check | Pre-fix | Post-fix | Verdict |
|---|---|---|---|
| Blanchard-Kahn | n_exp=5, max\|eig\|=1.08707 | n_exp=5, max\|eig\|=1.08707 | ✅ unbroken (identical) |
| #1 commodity ln_Q @Q13 | −0.4407% | **+0.1789%** | ✅ sign flipped → expansionary |
| #1 commodity ln_Q peak | (trough −0.44%) | **+0.5052% @Q40** | ✅ positive throughout |
| #1 commodity yhat_au @Q16 | −0.3889% | −0.0370% | ✅ no longer a deep drag |
| 100bp monetary ln_Q trough | −0.1117% @Q11 | **−0.1114% @Q11** | ✅ headline preserved |
| #4 recon `max\|ln_QN_recon−ln_QN\|` | — | **1.05e-13** over commodity IRF | ✅ identity holds |

The +10% commodity IRF is now fully coherent: ln_Q, dln_c (+0.079%), dln_ib (+0.601%), dln_n (+0.033%)
and pi_au (+0.809%) all rise together. Real GDP is driven up mainly via the mining **capacity** channel
(ln_Q builds to +0.51% @Q40 as the 4q-lagged mining capital ratchets potential, then reverts to +0.059%
@Q200), with a small transient demand gap (yhat_au +0.093% @Q5). This is the intended supply-side routing
of mining VA. The expansion is modest — consistent with the honest, genuinely-weak AU ToT income /
utilisation channels (not calibrated up); a larger response would require the #3 re-estimation, not tuning.

Diagnostic driver: `dynare/verify_p37.m` (one-compile: BK tally + peaks + charts + verdict). Artifacts
regenerated: `paper_irf_peaks.txt`, `paper_artifacts/irf_*_v3.png`, `saved_irfs_hybrid_writeback.mat`
(`.mat`/report `.txt` are gitignored build artifacts; the verdict is captured here and in
`verify_p37_report.txt`).

**Follow-on (next batch, gated on Q2 data build — NOT in this commit):**
- #3: build the ex-mining investment series and re-estimate `ln_ib_level_nm`.
- #5: re-point clone ECM targets (`piQ_hat`/`ib_hat`/`n_hat`) to `yhat_nm`.
- #7: add the `sd_gap` GDP-E=GDP-P diagnostic guard.
- #6/#8: re-estimate the mining-investment ECM in its actual form; fix the `pcom_gap` scale.
- If after #1 the commodity boom is positive-but-weak: re-estimate `lambda_toti` / `psi_qm` on a proper
  basis (do NOT calibrate). #9/#10/#11/#12: relabel provenance, annotate the orphaned bridge, refresh
  stale comments, resolve SS residuals.

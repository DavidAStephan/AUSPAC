<!-- model-sha1: b8f663f49e587784cb1437908c1b0886ff87f819 | repo-head: 48f26ef (HEAD 3cedd3dd) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-10 -->
<!-- XM-T: imports & exports cross-model pass (ECB-MC / FR-BDF / peer AU models), following the
     consumption (2026-08-09) and dwelling-investment (2026-08-09) passes. -->

# XM-T — imports and exports, read against the family

**Model state as delivered: UNCHANGED except for one comment block.** The headline candidate was
built, measured, and **withdrawn on a gate failure**; the exact patch is preserved at
`XM_T2_T3_T4_candidate.patch` in this directory. All four stability gates PASS and the gate
reports are byte-identical to the committed baseline.

---

## 1. What the family does that AUSPAC does not

Read: ECB-MC wp3119 §A.1 eqs. (16)–(30) + Appendix C Tables 4–5; FR-BDF wp736 §4.6.4 eqs.
(70)–(77) + Tables 4.6.20–4.6.22; PEER-B `references/peerb/10.tradeblock.prg`; PEER-A Equation
Listing D1/D2/A2h.

| | AUSPAC | ECB-MC | FR-BDF | PEER-B | PEER-A |
|---|---|---|---|---|---|
| import LR demand elasticity | 1 imposed (`beta_m_ne`, N_iad pin) | 1 imposed on `wer` | 1 imposed on `d_MO` | 1 imposed on `y_nc` | — |
| **import LR price argument** | **RER gap + deflator EC residual** | `(meed − yed)`, −0.30 (se .024) | `(pX − pMO)`, +1.11 (se .19) | `(pmgs_nc − py_nc)`, free | relative prices |
| import SR demand coeff. | **1.0 imposed** | 1.496 (se .205) | 1.91 (se .13) | 1.5 imposed | — |
| export LR demand elasticity | 1 imposed on the 38.4% non-resource share | 1 imposed on `wdr` | 1 imposed on `dW` | 1 imposed on `gmtp` | — |
| **export LR price argument** | **RER gap** | `(xtd − cxd)`, −1.03…−1.16 | `(pX − pCX)`, −1.27 (se .41) | 2.0 imposed | `c4xman` |
| export SR world-demand growth | **absent** | 0.909 (se .436) | 0.83 (se .05) | `cxgs_nc(6)` | `a2xman` |

Three genuine differences. Two are already-ruled or turn out to be Australian, one is real.

**Confirmed *not* gaps** (deliberate, defensible AU divergences): the composite export target
mixing world demand with mining and farm *capacity*; commodity exports as an PEER-B-style residual
(`chi_xdd`, adopted §1.-19); the FR-BDF eq.72/73 IAD device done at AU I-O import content
(Package A); energy imports, which are already family-exact (`b0_m_e`=0.11 ≈ FR-BDF −0.12,
`b1_m_e`=−0.38 ≈ FR-BDF −0.36). The export short-run world-demand leg is absent in AUSPAC but was
already tested and rejected on AU data (register, P5: t_NW +1.50) — evidence over convention.

---

## 2. XM-T1 — the family's short-run import overshoot: **TESTED NEGATIVE**

*Landed as a comment at `au_pac.mod` `dln_m_ne`. Do not re-chase.*

All three comparators put a supra-unitary coefficient on the **change** in import-adjusted demand
while holding the long run at 1 — ECB-MC 1.496, PEER-B 1.5, FR-BDF 1.91. AUSPAC imposes exactly
1.0 and puts its stand-in (`chi_m_cyc`=0.50) in the **level target** instead, citing "PEER-B
tradeblock:217" — a citation that names the wrong equation position, since tradeblock:217 *is*
this short-run coefficient.

Freed on AU data: **φ̂ = 1.3694** (HAC se 0.1228), which rejects 1.0 at t = +3.01 and does not
reject 1.5. **But it is a COVID artefact and nothing else**: pre-COVID (≤2019Q4) **φ̂ = 0.8360**
(HAC se 0.1658) — 1.0 not rejected (t = −0.99), **1.5 rejected at t = −4.01**. Robust to dropping
the EC gap (1.3466) and to the gap definition (1.2816). Same COVID-fragility pattern as the
policy-rule speed limit (register, monetary F4).

Also measured in the same run: `chi_m_cyc`'s level object tests **insignificant** (+0.0913,
t = +0.43) and does not displace `iad`, so §1.-21's ruling that it is an unoverridden calibration
stands on a second, independent test.

Artefact: `data/pac_blocks/results_trade_relprice_xm.txt` §Q2 (S1–S5).

---

## 3. XM-T2/T3 — the real finding: **the trade targets read an object that is dead under exactly the shock they exist to transmit**

### 3.1 The defect (measured, not asserted)

`ln_x_eq` (`:3206`) reads `gamma_x*(s_bar/100 + s_gap)`; `ln_m_ne_eq` (`:3253`) reads
`gamma_m_ne*(s_bar/100 + s_gap)` plus `gamma_m_pne*(p_M_ne − p_M_ne_star)`. Now:

- `s_bar = −theta_rer_com*pcom_bar` (`:2597`) — moves **only** with the permanent commodity trend;
- `s_gap` is stationary by construction;
- `(p_M_ne − p_M_ne_star)` is the deflator's **own EC residual**, mean-zero by construction.

So none of the three survives a permanent nominal FX shock. Measured
(`xmT_fxswitch_probe.txt`, `eps_e_perm`×10 = permanent 10% depreciation, REGIME=0):

| | Q4 | Q20 | Q200 | Q2000 |
|---|---|---|---|---|
| `s_bar` (pp) | 0.000 | 0.000 | 0.000 | 0.000 |
| `s_gap` (pp) | 3.09 | −0.32 | −0.00 | **0.003** |
| EC residual `p_M_ne − p_M_ne_star` (pp) | 1.77 | 0.69 | 0.003 | 0.000 — **half-life 12 q** |
| relative import price `p_M_ne − pQ_nm` (pp) | 8.98 | 6.00 | 5.46 | **5.46 — half-life not reached by Q2000** |
| relative export price `p_X − p_oil_aud` (pp) | −4.05 | −3.18 | −3.12 | **−3.12** |
| **`ln_x_level`** (%) | 1.12 | −0.04 | −0.00 | **+0.002** |
| **`ln_m_level`** (%) | 0.29 | −0.36 | −0.52 | **−0.54** |

**A permanent 10% depreciation moves Australian export volumes by 0.002%**, against a permanent
3.12pp gain in the relative export price. Expenditure switching lasts about three years — the
half-life of the EC residual — where every comparator switches for as long as the relative price
stays moved.

### 3.2 The AU evidence says the family is right *and* that the incumbent magnitudes were right

Estimated with the unit demand elasticity imposed, exactly as in every comparator
(`results_trade_relprice_xm.txt`):

**Exports** (total, `ln_x − ln_wdr`, measured world demand):

| argument | coeff | HAC t | EG-ADF | resid AR(1) |
|---|---|---|---|---|
| `s_gap` — the incumbent's object | +0.584 | **+1.31** | −1.50 | 0.976 |
| `s_gap`, pre-COVID | +0.562 | **+1.28** | −1.40 | 0.973 |
| competitiveness | **+0.3928** | **+13.5** | −3.14 | 0.872 |
| competitiveness, pre-COVID | **+0.3833** | **+11.2** | −2.15 | 0.880 |

Conditional on competitiveness the RER leg is −0.167 (t = −0.73) and adds nothing. Note
**+0.3928 against the incumbent `gamma_x` = 0.40**: the *magnitude* was right all along; the
*argument* was not.

**Imports** (`ln_m − ln_d_iad`, ECB-MC eq.16 as specified, i.e. with the α₂ᵐᵗʳ trend in the
cointegrating vector — without it the coefficient is a trend-on-trend artefact of the 1990–2020
fall in AU import prices):

| argument | coeff | HAC t | EG-ADF | resid AR(1) |
|---|---|---|---|---|
| `s_gap` — the incumbent's object | −0.572 | −1.83 | **−1.23** | 0.964 |
| `s_gap`, pre-COVID | −0.563 | −2.60 | **−0.47** | 0.933 |
| relative import price | **−0.8615** | **−14.9** | −3.57 | 0.856 |
| relative import price, pre-COVID | **−0.7937** | **−10.7** | −3.19 | 0.802 |

The RER form's residual is a near-unit root in both samples, so its t-statistics are
spurious-regression t-statistics. AU's −0.79/−0.86 sits inside the family range [−0.30 ECB-MC,
−1.11 FR-BDF]. Conditional on the relative price the RER leg is **wrong-signed** (+0.201),
independently corroborating the note already at
`data/pac_blocks/report_precovid_robustness.m:79`.

The cyclical response would have been near-preserved: LR FX pass-through into `p_M_ne` is
(1−`beta0_pm`) = 0.56, so −0.8615 × 0.56 = **−0.48** of import volume per pp of RER against the
retired leg's −0.40.

---

## 4. Why it did not land — and what the failure actually diagnoses

Built (patch preserved): one price term per target, on the relative trade price; `gamma_x`
0.40 → 0.3928; `gamma_m_pne` −0.40 → −0.8615 re-argued; `gamma_m_ne`/`gamma_m_e` deleted (not
zeroed — a live channel multiplied by zero is invisible to every guard here, the `uc_h_gap`
lesson); energy twin re-argued at its unchanged −0.19 (= FR-BDF eq.76's −0.16).

Result: **`check_bk_var` FAILS its non-monetary reversion leg.** Before, every non-monetary gap
target reverted (`eps_pcom`: `yhat_au` peak −0.500% @Q15, **end +0.007%**). After: peak +0.378%
@Q44, **end +0.156%** — a **permanent output gap where there was none**, and the Dutch-disease
sign flipped. HYBRID trips its eigenvalue drift tripwire (determinacy holds); full-MCE passes.

Attribution (`xmT_permgap_attrib.txt`) — the two legs contribute roughly equally and additively,
so no narrower version escapes:

| `eps_pcom` | `yhat_au` end | end/peak |
|---|---|---|
| both legs live | +0.1559 | 0.41 |
| export leg only | +0.0794 | 0.25 |
| import leg only | +0.0943 | 0.32 |
| neither | +0.0188 | 0.07 ✓ |

I then routed the competitiveness gain into the **existing** `kappa_xq` export-capacity state —
the device built in §1.-21 for exactly this purpose, in world-demand-equivalent units so it adds
**no free parameter** (`chi_xcomp`, in the patch). It removed ~40% of the permanence
(`eps_pcom` end +0.156 → +0.093) — still short of the 10% bar — and **damaged the pinned
`eps_tot_perm` ratchet** (|end|/|peak| 0.19 → 0.60 against a 0.010 tolerance). Withdrawn.

### The diagnosis this failure hands over

The blocker is **not** in the trade block. It is that **AUSPAC's domestic price level does not
respond to a permanent FX or commodity price shock**: under `eps_e_perm`×10, `pcm_aud_level` ends
at +10.00pp and `pQ_level_nm` at **+0.21pp** — 2% pass-through, because `theta_rer` = 0.0067
(half-life ~103 q) is the only thing pulling the VA price toward the world price. The real
exchange rate therefore has a near-unit root, and the relative trade prices are permanently
moved. Every comparator's specification assumes those prices partially revert.

So the incumbent trade block's use of a stationary RER gap was — by design or by accident — **the
thing insulating the model from its own permanent real exchange rate.** Removing the insulation
is correct and cannot land until the price-level anchor is settled. That is a price-block ruling,
not a trade-block one.

---

## 5. Ranked recommendations for the principal

1. **⚠⚠ RULING OWED — the permanent real exchange rate.** Should a permanent *nominal* FX shock
   leave a permanent *real* depreciation? Today it does, and nothing reads it. Either raise the
   VA-price level anchor (`theta_rer`, or a stronger `pcm_aud` cointegration in the `pQ_level_nm`
   PAC target) so the relative price partially reverts, or rule that `eps_e_perm` is a permanent
   *real* shock and give the supply block an import-side capacity absorber to match `kappa_xq`.
   **XM-T2/T3 lands the day after either ruling** — the patch is ready and the AU coefficients
   are estimated.
2. **★★ XM-T2/T3 as specified** (`XM_T2_T3_T4_candidate.patch`), conditional on (1). The AU
   estimates are stable across COVID, the family range brackets them, and the cyclical
   magnitudes are near-preserved.
3. **★ XM-T1 closed negative** — landed as a comment. Also closes a second, independent test of
   `chi_m_cyc`.
4. **⚠ Two carried-forward register items, not chased here** (both P3/P5, both still open): the
   measured `wdr` series strictly dominates in the **export long run** (EG-ADF −2.39 vs −1.46;
   it removes a +0.53 %/q artificial capacity ramp), and Δln `wdr` is **significant in the import
   short run** (t_NW +2.44, ΔR² +0.138) without absorbing the cyclical-leakage term.
5. **⚠ Documentation hazard, not a defect.** `p_oil_usd_level` is not oil — it is the AU
   commodity price index (`:2876`, driven by `dln_pcom`), and the export deflator target and
   `b_sr_px` correctly read it as "competitors' export price in AUD" (`:1541-1544`). The name
   invites exactly the wrong conclusion; I nearly filed it as a mis-anchor. Worth renaming.

## 6. Artefacts

- `data/pac_blocks/estimate_trade_relprice_xm.m` → `results_trade_relprice_xm.txt` (Q1 imports LR,
  Q2 imports SR, Q3 exports LR; full-sample and pre-COVID)
- `dynare/diagnostics/xmT_fxswitch_probe.m` → `xmT_fxswitch_probe.txt` (5 shocks × 2000 q)
- `dynare/diagnostics/xmT_permgap_attrib.m` → `xmT_permgap_attrib.txt` (2×2 leg attribution)
- `XM_T2_T3_T4_candidate.patch` (this directory) — the withdrawn change, applies to `48f26ef`

**Caveats.** The `iad` index rebuilt for the estimator omits the intra-leg splits (`q_iad_cnr`
rental, the mining-capex slot, the two-basis x-leg), which redistribute *within* legs and are
scale-preserving under the N_iad pin; `dln_ig` is proxied by `dln_g` (weight 0.046). The
non-resource export split subtracts BoP chain volumes from the 5206 export index, which is not
exactly additive. None of these bears on the sign or the RER-vs-relative-price comparison, which
is what the memo turns on.

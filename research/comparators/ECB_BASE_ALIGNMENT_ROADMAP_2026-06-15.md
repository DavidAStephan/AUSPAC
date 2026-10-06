# ECB-BASE ALIGNMENT — ROADMAP TO CLOSE THE REMAINING GAP (post dd-gateway)

**2026-06-15, branch `feat-agriculture-sector` (HEAD `ac3c81d`).** Ultimate goal (memory `project_overview`):
align with **ECB-BASE** — `kind='dl'`, genuinely trending theory targets, such that the ECB-BASE authors would
recognise it as the same architecture.

> **This roadmap SUPERSEDES the pessimistic framing** in `AUDIT_LEVELS_VS_GAPS_2026-06-15.md` ("honest ceiling
> ~80-85%; full trending-dl needs a re-architecture"). The **dd-gateway result** (this session, commits `9496235`
> exports + `ac3c81d` rollout) proved that genuine non-uniform trending-target conversion is **BIT-IDENTICAL** (zero
> dynamic cost) under the production REGIME=0 *and* REGIME=2 — because the de-drift + stationary-residual `tb_gap`
> architecture makes the per-component drifts purely additive constants that never touch the transition matrix, and
> `nfa_gdp` carries exactly zero deterministic drift. So "per-component dd breaks BK" (GAP-1) is **refuted for the
> production regimes** — it was a *forward-regime saddle-point* result from making `nfa_gdp` genuinely I(2). The gap
> to ECB-BASE is therefore SMALLER and more reachable than the audit thought.

---

## 0. WHERE WE ARE (what's already ECB-BASE-aligned)

| Dimension | Status vs ECB-BASE |
|---|---|
| **Cointegration skeleton** (I(1) levels, level-EC PACs to potential-linked targets, gap = stationary residual) | ✅ adopted ~wholesale (audit: structure ~65-70% aligned) |
| **Bottom-up GDP** (ln_Q = Σ sector VA; gap = accounting residual) | ✅ aligned (F2 flip) |
| **Production expectations = backward VAR (REGIME=0)** | ✅ = ECB-MC App E canonical (0 leads); all this session's work passes under it |
| **Exogenous potential / no hysteresis** (λ_hyst=0) | ✅ aligned |
| **Per-component trending levels** (exports/imports/govt/inv/dwellings at data rates) | ✅ **done this session** (offline reconstruction; bit-identical) |
| **Representation: SS=0 (de-drifted) vs SS=trend** | ⚠️ AUSPAC carries the trend OFFLINE; ECB-BASE carries it in SS — *notational* (dd-gateway proved bit-identical), see Layer B |
| **Live SFC external/financial flows** (nfa, wealth←stocks) | ❌ report-only (κ_nfa=0) / housing-only — Layer C |
| **Forward-MCE carrying trends** (hybrid/full-MCE with trending targets) | ❌ breaks BK (n_exp saddle) — Layer D |

**Key reframe from the dd-gateway:** the de-drifted (SS=0) representation and the ECB-BASE trending-SS representation
are **the same model** for the dynamics — the trend is additive. So most of the apparent "gap" is *notational*. The
*genuine* remaining architecture gaps are only **(C) live SFC external** and **(D) forward-regime trending dd**.

---

## 1. THE RESOURCE SEAM (the exports −0.16 %/q residual) — diagnosis

The export target (au_pac.mod:3131) splits exports into a **non-resource leg (48.7%) tracking world demand `ln_wdr`**
and a **resource leg (51.3%) tracking mining capacity `ln_QN_m`**. The reconstructed export drift is the blend:

```
g_x = (1−w_x_res)·β_x·g_world + w_x_res·g_QNm  =  0.487·g_world + 0.513·g_QNm
```

We set `g_world=1.06` (non-resource leg AT the data rate) but `g_QNm=g_y=0.75` (resource leg pinned to mining
capacity), giving **g_x=0.901 vs the ABS data 1.061 → residual −0.160**. The entire residual is:

```
−0.160 = 0.513 × (g_QNm − g_x_data_res) = 0.513 × (0.75 − 1.06)
```

**It is NOT a "world demand ≠ AUS growth" mismatch** — the world-demand leg is already at the data rate and
contributes zero residual. It is a **sectoral non-balanced-growth fact**: Australian resource export *volumes* grew
~1.06 %/q (≈4.3 %/yr, the China-driven iron-ore/coal/LNG boom), i.e. mining capacity grew *faster than the
economy-wide BGP* g_y=0.75 (≈3 %/yr). The export share of GDP rose ~15%→24% over 1990-2025; at the aggregate that
IS external-demand-pulled, but the specific −0.16 is the resource leg held at g_y.

**Why it's pinned to g_y (and why closing it is a supply-side change, not an export tweak):** `ln_QN_m` is a
*potential-output* object — it feeds mining VA → GDP, mining employment, mining investment, mining capital. The
potential core assumes ONE Harrod-neutral g_y. Raising g_QNm > g_y is bit-identical dynamically (additive) but (a)
requires retrending the whole mining supply block in the reconstruction (ln_Q_m, ln_N_m, ln_ib_m_level, ln_K_m), and
(b) is the explicit theory statement *"Australian mining is off the economy-wide BGP"* — true for the 1990-2025 sample
(it happened), but it breaks the single-g_y Harrod-neutrality. **This is the same class as the documented
business-inv/dwellings PIM seam** (those investment levels trend at g_ib/g_ih while their capital stocks stay g_y → I/K
trends off-BGP). All three are honest *finite-sample off-BGP* reconstructions, NOT bugs.

**To close the resource seam (optional, Layer A):** set `g_QNm` to ~1.06 (e.g. add a `g_qm` mining-capacity trend
param, default g_y; flip the mining-capacity live drift intercept like the rollout did for the expenditure blocks),
retrend the mining-level DT entries, re-gate (will be bit-identical), and document mining as off-BGP. Effort ~½ day;
zero IRF/BK risk; the deliverable is exports reconstructing at the full 1.061.

---

## 2. THE REMAINING GAP, BY LAYER (ordered by value × feasibility)

### Layer A — Finish the levels representation (bit-identical, cheap, do-anytime)
Closes the last reporting gaps so AUSPAC *presents* as a complete trending-levels model.
- **A1. Resource seam — ✅ DONE (`b646ba2`).** The −0.16 residual was NOT a world-demand mismatch but the resource
  export leg (51.3%) pinned to mining capacity at g_y while AU resource volumes grew ~1.06 (China boom). Closing it
  required the honest **two-speed reallocation** (more than "retrend mining"): `g_qm=1.06` (mining potential up) +
  `g_qnm=0.687` (non-mining-mkt potential down, formula-based offset) so the VA-weighted aggregate `dln_y_star` stays
  EXACTLY g_y → GDP potential bit-identical, `ln_QN_recon==ln_QN` preserved 2.3e-12. g_x 0.901→1.06; exports
  reconstruct at 1.06 (=ABS 1.061). Bit-identical (REGIME=0/2, identities).
- **A2. Deflator trends — ✅ DONE (`b646ba2`), as a REPORTING OVERLAY.** Added a DEFLATOR FIT CHECK (ABS component IPDs
  vs the model's single anchor pibar_au=0.625) + overlaid the deflator DT to the IPD rates (bus-inv 0.183, imports
  0.234, dwellings 0.841, govt 0.707, cons 0.605, exports 0.612). ★ PRINCIPLED ASYMMETRY discovered: unlike quantities,
  this is overlay-only — a monetary model keeps ONE nominal anchor (relative prices are stationary-around-trend
  long-run; live permanent relative-price drift feeds real allocation = a price-block/Layer-C change, NOT bit-identical).
- **A3. Extend the fit-check** to the ~80 reconstructed levels (employment/capital/sectoral VA) to validate the full
  drift table against ABS, not just the 7 headline series. (still open)
- **A4. Reconcile `report_levels.m` (param-based) with `report_all_levels.m` (DT-based)** — the recon audit flagged
  they're decoupled; make the helper read the same drift table so the two reconstruction paths agree. (still open)
- **Risk: none** (all offline/additive). **BK: bit-identical.** A1+A2 done; A3/A4 remain (minor).

### Layer B — Declare the model in trending-SS form (the "authors recognise it" move)
The deepest *notational* gap: AUSPAC's `.mod` is de-drifted (every SS=0; trends restored offline). ECB-BASE carries
SS=trend in the model. The dd-gateway proved these are bit-identical, so this is a **mechanical re-declaration, not a
re-derivation**: re-base the level laws from Fix-C `ln_X = ln_X(-1) + (dln_X − g_X)` (SS=0) to a trending form
(SS=g_X), e.g. via Dynare's `trend_var`/`growth` annotation or an explicit deterministic trend, so the compiled model
*looks like* an ECB-BASE trending-levels model.
- **Value:** this is what makes "the ECB-BASE authors recognise it" literally true — the headline alignment criterion.
- **★ PILOT DONE (`aa66f06`, bit-identical):** `ln_m_level` (self-contained import level) converted to the trending
  form via Dynare `log_trend_var(log_growth_factor=g_m) LT_M; var(log_deflator=LT_M) ln_m_level; ln_m_level=...+dln_m`.
  Gates bit-identical (REGIME=0 −0.3492%@Q10). The mechanism + the ECB-MC side-by-side (`.scratch_refs/ecb_mc_equations.txt:810-833`,
  `DE_XTR`/`DE_OXTR` ↔ `ln_x_level`/`ln_x_eq`) confirm the structures are ~1:1.
- **★★★ CORE PASS DONE (`c8fb892`, BIT-IDENTICAL) — the whole live supply/VA/GDP/exports/govt core now reads as genuine
  ECB-BASE trending I(1) levels.** (First attempt reverted at wall #4; second attempt surmounted it — see below.) Gates:
  REGIME=0 −0.3492%@Q10/max|eig|=1.0/resid 2.2e-16, REGIME=2 −0.3032%, identities 5.8e-14, nfa bounded. The 4 obstacles:
  1. **GDP identities** (`ln_QN_recon`, `ln_Q`): balance FINE — the A1 offset makes `Σ wᵢ·gᵢ = g_y` exactly. ✓ solved.
  2. **Live EC-to-trending-target offsets — SOLVED but NOT free.** The de-drift was actively ZEROING every EC's SS gap.
     Trending a target makes the gap settle at `−drift/speed`. For the LIVE slow demand EC (`theta_dem=0.05`,
     `yhat_nm_resid→yhat_au`) that is **≈ −8%** — catastrophic. FIX (= the ECB-MC form): add the EXPLICIT intrinsic
     trend to each EC-driven deviation-accumulator's growth (`DE_H_Q_YER/100 + DE_TREND_AUX` pattern), so the level
     grows at trend intrinsically and the EC handles only cyclical → gap stays 0. Verified the fix balances; it's an
     additive constant (bit-identical dynamics). The lesson: **the de-drift does real economic work, not just relabeling.**
  3. **PAC belief targets** (`ib_hat`/`n_hat` read potentials → `h_pac`): worked around cleanly with a de-drifted
     CYCLICAL companion `ln_QN_nm_cyc` (beliefs project the GAP, not the trend) → no belief regen. ✓ contained.
  3b. **More belief targets** (`c_hat`/`ih_hat` read `ln_QN`; `qn_m_abs` reads `ln_QN_m`): same cyclical-companion fix
     (`ln_QN_cyc`/`ln_QN_m_cyc`). The govt EC rate-mismatch (`g_hat=ln_QN@g_y` vs `ln_G@g_g`) respec'd to a g_g-trending
     public potential `ln_QN_g_target`. ✓
  4. **THE F2 WALL — SURMOUNTED (not re-architected).** The F2-FULL contribution-scaled `yhat_nm_resid = ln_Q_nm_dem −
     w_qn_nm·ln_QN_nm` is *genuinely stationary*, but Dynare's `balanced_growth_test` can't verify it (`ln_Q_nm_dem` coeff
     1 vs `ln_QN_nm` coeff `w_qn_nm` ⇒ needs `LT_QNMc=w_qn_nm·LT_QNM`, impossible with independent trend-var symbols). It
     is a **symbolic false-positive**. FIX: `model(balanced_growth_test_tol=1e6)` skips the symbolic test, and **`ss_ok`
     is the real verification** — the static residual `2.2e-16` confirms genuine balance (a true trend imbalance ⇒ nonzero
     residual). No live-core re-architecture was needed after all.
- **Verdict (revised again):** the trending-SS form is achieved for the **whole live core, bit-identical** — the headline
  "authors recognise it" win. The first-attempt fear (a mandatory F2 re-architecture) was wrong: the explicit-trend EC
  fix + cyclical belief companions + the `balanced_growth_test_tol`/`ss_ok` route did it without touching the F2 scaling.
  **(a)-periphery finding:** the only *free self-contained* level is the pilot `ln_m_level` (free ⟺ constant-param de-drift
  + no live EC; the deflators de-drift by the **time-varying `pibar_au`**, so they're not deterministically deflatable ⇒
  not free; everything else is live-coupled). **Remaining (optional, not blocking):**
  - **F2 refactor / retire the override — NOT ACHIEVABLE (tested).** The override is INTRINSIC to the multi-sector
    trending model, not just F2: the VA-sum `ln_Q = Σ wᵢ·ln_QN_i` aggregates sectors at DIFFERENT trend rates
    (g_qm/g_qnm/g_y), and Dynare's `balanced_growth_test` checks each trend-var cross-partial INDIVIDUALLY — so it
    can't verify the cross-trend-var cancellation (the A1 offset). Removing the override flags `yhat_nm_resid`, then
    `ln_Q` (cross-partial 11.74), then `ln_QN_recon`… A `qn_nm_pot` single-trend-var refactor fixes `yhat_nm_resid`
    but NOT the VA-sums. The override + `ss_ok` (static resid 2.2e-16) is the correct, verified way to run a
    multi-sector trending model — it is not a hack.
  - **Deflator/FX block — a substantial delicate FOLLOW-UP (not a quick win).** The price levels de-drift by the
    TIME-VARYING `pibar_au` and are PERVASIVELY interconnected with DRIFTLESS commodity prices (`p_Qm_level`,
    `p_Qdw_level`, `p_oil_aud_level`, `pcm_aud_level` all RW) mixed into the composites (`pQ_level`, the foreign
    `p_*_star = blend(domestic, commodity)`). So most deflators would trend at BLEND rates < pi_ss_au and the price
    ECMs (`b_ECM·(p_star − p_level)`) mismatch throughout (foreign-commodity vs domestic). Convertible (per-deflator
    blend-rate deflators + the override + cyclical companions / respec for the commodity legs, gate-bit-identical under
    eps_i since commodity prices/pibar don't move), but it is a core-pass-class effort — a clean follow-up project.
    - **★ 2026-06-18 UPDATE (branch `ecbmc-levels-migration`, partial execution).** Attempted the deflator/FX conversion
      (plan: `LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md`). **DONE:** B1 — the 7 DRIFTLESS commodity/FX leaves
      (`pcm_f_level, e_level, pcm_aud_level, p_oil_usd_level, p_oil_aud_level, p_Qm_level, p_Qdw_level`) declared as
      zero-drift `LT_RW` trend-vars, **BIT-IDENTICAL both regimes** (commit `d24e618`). **WALL CONFIRMED:** the NOMINAL
      deflators are FULLY COUPLED and do NOT convert deflator-by-deflator. Two proven failures: (1) each EC
      `b_ECM·(p_star − p_level)` differences a pi_ss_au-trending level against a target trending slower (pQ_level_nm or a
      DRIFTLESS commodity leg) ⇒ static residual `b_ECM·pi_ss_au` (ss_ok fails; the plan's "override+ss_ok" does NOT cure
      it — ss_ok is what breaks); (2) even the standalone govt deflator `p_Qg_level` pushes max|eig| 1.000000→1.000016
      because it feeds the un-converted `pQ_level` GDP-deflator composite. ⇒ The conversion is ONE integrated change
      (keystone `pQ_level_nm` + de-drifted companion routing its EC/theta_rer/belief, 8 level offsets, 6 star-targets with
      the 3 commodity legs respec'd as real spreads, and `pQ_level` itself) that TOUCHES the deferred `h_pac` belief-regen
      prerequisite at `pQ_level_nm`. Full corrected recipe in the plan doc §5. It is REPRESENTATIONAL only (production
      dynamics already bit-identical); a dedicated focused session.
    - **★★ 2026-06-18 RESOLVED — deflator/FX block CONVERTED, BIT-IDENTICAL both regimes (commit `0109e8d`).** The
      integrated conversion landed: the whole nominal-deflator/FX block is now genuine ECB-BASE trending I(1) levels at the
      single `pi_ss_au` anchor (16 vars on LT_P; 8 level offsets; keystone `pQ_level_nm` as an explicit accumulator with a
      de-drifted companion `pQ_level_nm_cyc` carrying its EC/momentum/theta_rer; `pQ_level` composite + 3 commodity
      star-targets respec'd to lift driftless legs to `pi_ss_au`; `piQ`/`piQ_dom` de-trended diffs). **The feared `h_pac`
      belief-regen did NOT bind** — `pac_expectation_pac_pQ_nm` reads `piQ_hat`+gaps, never the keystone level, so HYBRID
      `n_exp=3==nfwd` held. Gates byte-identical: REGIME=0 −0.2617%@Q8/max|eig|=1.0/resid 2.22e-16; HYBRID −0.2987%/
      1.086957/resid 2.22e-16. ⇒ Layer B is now COMPLETE for the price block too. Only remaining gap-form tranche: the
      demand-side QUANTITY levels (`ln_C/IB/IH/N/K`), a clean lower-risk follow-on (no price-composite coupling).
    - **★★ 2026-06-18 §3a DONE — expenditure quantities + capital trending (bit-identical).** `ln_C` (LT_Y), `ln_IB`
      (LT_IB g_ib), `ln_IH` (LT_IH g_ih), `ln_K` (LT_Y g_y) converted via +g_X offsets on their `_star` accumulators;
      byte-identical both gates. `ln_N` (employment) left de-drifted — entangled with the ag/non-farm carve
      (`ln_N_nonfarm→yhat_nonfarm→live potential`). **⇒ LEVELS REPRESENTATION COMPLETE: the entire LIVE model now reads
      as trending I(1) levels** (supply/VA/GDP core + deflator/FX block + expenditure quantities), except the one
      entangled employment reconstruction. Remaining items are NON-levels structural-fidelity tranches, all gated:
      inventory STOCK (IRF-moving, needs the nominal-P·Q hub for closure), live CA/NFA C1/C2 (HARD I(2) wall: raw
      trending tb_gap increment `w_x·g_x − w_m·g_m ≈ −0.046` ⇒ nfa_gdp I(2); + C3 data-rejected), and the deliberate AU
      divergences (keep-and-document). Full ledger: `LEVELS_MIGRATION_EXECUTION_PLAN_2026-06-18.md` §7.

### Layer C — Live SFC external sector (path-B) — the genuine architectural gap
ECB-BASE has a live current account / NFA stock feeding wealth → consumption. AUSPAC's external block is **report-only
(κ_nfa=0)**, and the housing-wealth→consumption leg is the only live wealth channel. To go live:
- **C1. Flow-based `tb_gap`** — rebuild the trade balance from raw trending levels (`w_x·ln_x_level − w_m·ln_m_level`)
  so it captures the trending trade imbalance. **This is the I(2) boundary** the dd-gateway located precisely: the
  deterministic increment becomes `w_x·g_x − w_m·g_m ≠ 0`, so `nfa_gdp` acquires a linear (I(2)) trend.
- **C2. Rework `nfa_gdp`** so the external accumulator stays bounded under a trending trade balance (the path-B
  re-architecture: an I(1) stock-flow-consistent NFA that doesn't diverge).
- **C3. Wire κ_nfa > 0** (NFA → property income → wealth → consumption — the ECB-MC DE_S_RW_NFAN loop).
- **Risk: HIGH** (BK frontier — a drifting state loaded on the gap threatens yhat_au reversion / LR money neutrality).
  **IRF-moving — needs ratification.** ⚠️ **AU caveat:** the consumption-wealth half of this loop is *data-rejected*
  for AU (financial wealth is super-dominated, α_c_fw insig wrong-sign; see memory `project_levels_vs_gaps_audit` §
  channels A/D). So C3 is partly a *documented justified divergence*, not a gap to force. C1/C2 (a clean bounded live
  current account, even if it feeds nothing) are the defensible part.

### Layer D — Forward-regime trending dd (the trend_component_model re-architecture)
Only relevant if you want the **hybrid/full-MCE regimes (REGIME=1/2)** to carry *trending* targets. The prior
BK-infeasibility (memory `project_belief_regen_ecbmc_dl`: trade nfa_gdp I(2)→n_exp=6, VA-price n_exp=6, consumption
edim 5→7, housing wrong-signed GN) was established HERE — the forward saddle conditions. ECB-(RE)BASE (WP2965) *does*
run bounded MCE with trends, via the `trend_component_model` (all-I(1) companion). Replicating that is the genuine
re-architecture.
- **Note:** the *production* regime is backward-VAR (Layer 0, already aligned), so Layer D matters only for the
  forward-looking *diagnostic* regimes. Low priority unless MCE scenarios are wanted.
- **Risk: HIGH, large.** Defer until A/B are done and there's a concrete need for trending forward-MCE.

### Layer E — Document the justified AU divergences (NOT gaps to close)
The four fiscal/wealth/debt channels tested this session were all weak/rejected on AU data: govt level-EC (G/Y trends),
financing block (report-only), financial-wealth→C (super-dominated), sovereign premium (AAA, negligible). The
ECB-BASE-faithful move is to **document** AU's thinner fiscal/financial transmission (AAA / low-debt / compulsory-super
/ floating AUD), not impose euro-area structure the AU data reject. This is alignment-by-honest-divergence, and it's
~complete (Stage 2 consumption/investment split was the real structural win).

---

## 3. RECOMMENDED ORDER

1. **A1 (resource seam) + A2 (deflator trends)** — finish the quantity+price levels representation, bit-identical,
   ~1 day, closes the last fit-check gaps. *Highest value/effort.*
2. **B (trending-SS declaration)** — the headline "authors recognise it" win. Pilot exports, then sweep. Bit-identical,
   low-risk, mechanical. *This is the single biggest step toward literal ECB-BASE recognisability.*
3. **E (document AU divergences)** — cheap, completes the fiscal/financial story honestly.
4. **C1/C2 (bounded live current account)** — the genuine external-SFC architecture, IRF-moving, ratify first. Skip C3
   (consumption-wealth) as AU-data-rejected, or wire it explicitly disclosed.
5. **D (forward-regime trending dd)** — only if trending forward-MCE scenarios are needed; the real re-architecture, defer.

**What NOT to pursue:** forcing the AU-rejected fiscal/wealth/debt channels live (Layer E says document, don't impose);
chasing literal ECB-MC equation-by-equation equivalence where the AU data structurally differ.

**Bottom line:** after the dd-gateway, the path to ECB-BASE is mostly **A + B (bit-identical, low-risk levels
completion + trending-SS re-declaration)**, which delivers the "authors would recognise it" goal. Only **C and D** are
genuine BK-frontier architecture, and both are partly optional for AU (C3 data-rejected; D only for forward-MCE).
Related: `AUDIT_LEVELS_VS_GAPS_2026-06-15.md`, `NEXT_STEP_dd_gateway_2026-06-15.md`, memories
`project_levels_vs_gaps_audit`, `project_levels_conversion`, `project_belief_regen_ecbmc_dl`, `project_overview`.

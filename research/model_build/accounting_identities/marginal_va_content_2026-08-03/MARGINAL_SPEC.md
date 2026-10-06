<!-- model-sha1: 83f4a59f8ce966a61bf98355cb849151986c2eca | repo-head: 98e6558 | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-03 -->

# MARGINAL_SPEC — marginal-VA-content routing of the demand cycle

**Role:** designer output (no MATLAB run, no .mod edit, no commit — all .mod changes below are
MAIN-SESSION-ONLY blocks, verified exactly-once against the current file by python substring
count; counts reported per block).

**Verdict: ADOPT-WITH-CONDITIONS.** Marginal-content routing is sound *only* in the
cyclical-excess add-on form, *only* with an import-inclusive elastic denominator, and *only*
for consumption in v1. The blanket rescale (×1.3023) is rejected — it reopens the permanent
phantom wedge that commit 3c28165b closed. The export leg is excluded on economic grounds
(its unrouted content is price-rationed resource supply, where marginal domestic content is
*not* above average and the additive-vs-renorm hazard is maximal). Conditions of adoption are
the harness pass criteria in W3/W4; a failed condition triggers the rollback list in W4.5.

All parameter values below read from the compiled model via `model_facts.py` on the stamp
above [stated]. All baseline measurements are from the committed
`dynare/diagnostics/demand_va_adding_up_report.txt` /
`dynare/diagnostics/sd_gap_decomp_report.txt` (2026-08-03, dims 411/93/642) and
`dynare/gates/check_trend_consistency_report.txt` figures quoted in the tasking [stated].

---

## W1 — The decision, with the algebra

### 1.1 Setup and notation

Per $1 of final demand for component j, the I-O content partition is

    m_j (market VA) + n_j (non-market VA) + imp_j (imports) + s_j (supply-only VA: mining,
    dwellings, agriculture[, tax basis wedge]) = 1.

The live market accumulator (au_pac.mod:3522) routes `w_j*m_j*(dln_j - g_j)`; the non-market
mirror (:3579) routes `w_j*n_j*(...)`. Check H (a)/(b) pins the average closures
`Σ_j w_j m_j = w_qn_nm = 0.583` and `Σ_j w_j n_j = w_qn_nmk = 0.1849` exactly. The s_j slice
(23.21% GDP-weighted average) reaches no sector; measured, this leaks 36% of the eps_i
demand fall at Q8 (wedge −0.2303 of −0.6346) [stated, demand_va_adding_up_report].

### 1.2 Why the blanket rescale is wrong (do not propose)

Replacing m_j by m_j/0.7679 makes `Σ_j w_j m_j = w_qn_nm/0.7679 ≠ w_qn_nm`. Under a
permanent supply shock raising all demand components and market potential by δ, the
accumulator gains `δ·Σ w_j m_j = δ·w_qn_nm·1.3023` while the potential term gains
`δ·w_qn_nm` — a permanent wedge `+0.3023·w_qn_nm·δ` that only theta_dem drains, forever.
That is by inspection the phantom-wedge defect the 2026-08-02 closure rescale (3c28165b)
eliminated and `check_trend_consistency.m` exists to detect. REJECTED. [stated: algebra]

### 1.3 The cyclical-excess add-on form and its three cases

Adopted form (shown for the market equation; `pgd ≡ dln_y_star_nm − g_qnm`, the de-drifted
market-potential growth already used verbatim at :2700 to build `ln_QN_nm_cyc`):

    leg_j = w_j·m_j·(dln_j − g_j)  +  chi·w_j·(m_j_marg − m_j)·[ (dln_j − g_j) − pgd ]

i.e. the CURRENT leg untouched, plus an add-on that routes only the *excess of the
component's growth over potential growth* at the marginal-minus-average content. This is
algebraically identical to the tasking's candidate `m_j·pgd + m_j_marg·[(dln_j−g_j)−pgd]`
but is the better .mod form: `chi = 0` (or `m_j_marg = m_j`) reproduces the current
equation exactly, term by term.

**(a) BGP.** Both bracket factors are SS=0 de-drifted deviations (dln_j−g_j is the existing
leg object; pgd is the existing :2700 object). Add-on ≡ 0 on BGP; the steady_state_model
entry `dln_Q_nm_dem = w_qn_nm*g_qnm` (:4117) is unchanged — no SS re-derivation. Both
factors are fraction-class growth deviations; same-class product of a dimensionless
coefficient with a fraction-class term — **no /100 bridge needed** (rule: the g_* drift
constants cancel inside each bracket exactly as in the existing legs). [stated: algebra]

**(b) Permanent uniform shift (the 3c28165b-protected case).** Let a permanent shock settle
component j at de-drifted level δ_j and market potential at Δpot (= cumulated pgd). The
cumulated add-on is path-independent:

    Σ_t chi·w_j·(m_j_marg − m_j)·[(dln_j − g_j) − pgd] = chi·w_j·(m_j_marg − m_j)·(δ_j − Δpot).

For a uniform shift δ_j = Δpot this is **identically zero for ANY value of m_j_marg** — the
add-on is self-closing where the average legs needed the Check H (a)/(b) closure. The
average closure `Σ w_j m_j = w_qn_nm` continues to do that job and is untouched. So the
marginal contents inherit **no closure constraint from the permanent-uniform-shift test**;
their constraints come from absorption accounting (W2, K1–K4). [stated: algebra]

**(c) Pure demand cycle.** pgd = 0 ⇒ the bracket carries the whole impulse and the total
coefficient is `w_j·m_j_marg` — marginal content at the margin, as intended.

**(d) Mixed case.** The model is linear at order 1; any shock superposes (b) and (c). The
one genuine cost: a permanent **non-uniform** shock (δ_j ≠ Δpot) now settles a THETA0
wedge of `w_j·(m_j_marg−m_j)·(δ_j−Δpot)` *on top of* the current `Σ w_j m_j (δ_j−Δpot)`
figures. With the v1 scope (consumption only) the add-on coefficient is
`w_c·(m_c_marg−m_c) = 0.0529` (arithmetic below), so a +1% shock with |δ_c−Δpot| ≤ 1pp
moves a THETA0 settled wedge by ≤ 0.053% — same order as the existing figures (lambdaN
−0.096, gprod −0.109, pop −0.095, eps_wdr −0.0125). This is bounded a priori and is the
decisive harness measurement (W3.ii). Under production theta_dem = 0.05 all such wedges
drain; the THETA0 gate is the stress view. [stated: algebra; bound arithmetic in W2]

### 1.4 Confronting the additive-vs-renorm ruling head-on

The ruling (memory `project_additive_vs_renorm_narrowing`; register house lesson): when
narrowing an aggregate, SUBTRACT the excluded demand; do not renormalise by dividing the
series by a share — ÷share amplifies everything in the series, including what you did not
mean to amplify, and blows up as the share shrinks. The marginal factor here *is* a
renormalisation, so the distinction must be made explicitly:

1. **What is divided.** Here the division produces a *fixed derived parameter*
   (`m_c_marg = m_c/D_c`, D_c = 0.846) at parameter-assignment time from pinned I-O
   scalars — the same pattern as the accepted `phi_mcapex_dom = (1-omega_m_imp)*m_ib`
   (:1727) and `o_svc_* = m_* − …` residuals. No runtime series is divided.
2. **What is amplified.** Only the cyclical-excess bracket of one component, not an
   aggregate. The BGP/permanent-uniform part rides the untouched average leg (additive, per
   the ruling). Amplification factor 1.182 — bounded, disclosed, economically derived.
3. **Where the ruling would bite, we don't go.** Exports: elastic denominator ≈ 0.375+imp_x
   (smallest), amplification ≥ 1.6, and the economics is wrong (below). Exports are
   excluded *because of* this ruling. Government-cons and the two investment legs are
   excluded for measurement/availability reasons (W2.2), which further caps total loop-gain
   uplift at the single 1.182 consumption factor.

The ruling therefore stands, is cited, and shaped the scope; it does not prohibit a fixed,
bounded, single-component derived-parameter uplift applied to a de-drifted bracket.

### 1.5 Why exports are excluded on economics, not just prudence

`m_x = 0.3388` is content per $ of **total** exports (:1612), whose unrouted share 0.6245 is
dominated by resource/ag VA. Cyclical variation in world demand for resources is rationed by
**price** (ToT/pcom channel), not quantity — resource volumes are RER-inelastic by doctrine
(`b_xres = 0` compiled; capacity exports `w_x_res·ln_QN_m`, :3291). A marginal $1 of export
demand therefore does *not* concentrate in the elastic domestic remainder the way a marginal
$1 of consumption (which cannot cut rent) does; if anything the marginal domestic content of
total-export demand is *below* average when the impulse is resource-price-driven. Applying
the elastic-share renormalisation to exports would be exactly the category error the model
already refused at `dln_x_res`/`dln_x_nonres` (:3301-3305, decomposition-only). A future
non-resource-basis treatment could build on the reporting pin `m_xnr = 0.533312` (:1613, raw
basis, deliberately not closure-rescaled) but needs io_bridge work — parked as an open
question, not v1.

### 1.6 Loop gain and the rho_ynm wall

The uplift multiplies the consumption leg of `yhat_nm_dem`'s inflow by
m_c_marg/m_c = **1.182** (and the nmk mirror's by 1.182, same factor — K4). All behavioural
readers of the identity gaps (a_pQ_y, a_n_y, b2_pQ, b5_n, b3_ib) see at most a 1.18× larger
gap response to a consumption cycle. The 2026-08-02 loop-gain sweep put the pQ/n reader
cycle wall at ~8× joint [stated in tasking]; 1.18× on one inflow leg is an order of
magnitude inside it. The rho_ynm wall (0.95–1.0 explosive) concerns the belief-proxy AR
root, which this change does not touch. Stability is nonetheless re-verified mechanically:
three-regime BK battery + the harness eigen report (W3.v) are adoption conditions, not
formalities.

---

## W2 — Exact specification

### 2.1 Scope and derived values (arithmetic shown; inputs are compiled values)

Compiled inputs [stated, model_facts @ stamp]: `m_c = 0.527914392034` (:1608),
`n_c = 0.101881743820` (:1786), `omega_pc = 0.2162` (:1549, import content of HFCE,
direct+indirect, ABS 5209 I-O), `w_c = 0.55`, `w_qn_nm = 0.583`, `w_qn_nmk = 0.1849`,
`theta_dem = theta_dem_nmk = 0.05`, `theta_E = 0.10`.

Elastic denominator (consumption):

    D_c = m_c + n_c + omega_pc = 0.527914392034 + 0.101881743820 + 0.2162
        = 0.845996135854

    m_c_marg = m_c / D_c = 0.624015133947                 (uplift ×1.182038495945)
    n_c_marg = n_c / D_c = 0.120428143229                 (same factor — K4)

    w_c·(m_c_marg − m_c) = 0.052855408052
    w_c·(n_c_marg − n_c) = 0.010200519675

Marginal routed share of a consumption dollar: `(m_c+n_c)/D_c = 0.744443` vs average
`0.629796` ⇒ +0.114647 extra VA per marginal $ of C. Predicted eps_i Q8 wedge (Q8 C leg
−0.5688): −0.2303 → ≈ **−0.165** (−28%); below the blanket counterfactual's −0.108 because
the blanket illegitimately uplifts every component. [derived arithmetic; harness measures]

**Import-content source per component, and treatment:**

| j | m_j+n_j | imp_j source | s_j | v1 treatment |
|---|---|---|---|---|
| consumption | 0.629796 | `omega_pc = 0.2162` (:1549) — in-model | 0.1540 | **marginal add-on** |
| business inv | 0.677338 | `1 − omega_pib = 0.322` (:1559) — in-model | 0.00066 | none — *measured* marginal≈average (factor 1.00066); a treatment would be numerical noise |
| govt inv | 0.677338 | same (uses m_ib/n_ib) | 0.00066 | none — same measurement |
| housing inv | 0.677338 | **NOT available in-model** (omega_pib is business plant/equipment basis — do not reuse; GFCF not asset-split, same limitation as m_ih := m_ib :1610) | unknown | none — flagged; revisit only with an ABS 5209 asset-split pin |
| govt cons | 0.877167 | **NOT available in-model** | ≤0.123 incl. imports | none — flagged; ceiling uplift < 1.14 even at imp_g = 0, smallest possible gain |
| exports | 0.375518 | n/a | resource/ag-dominated | **excluded on economics** (§1.5) |

No import content is invented; the two unavailable components are left at average content
and recorded as open items. Consumption is 90% of the eps_i demand fall [stated], so v1
captures most of the addressable wedge.

### 2.2 The double-counting question, answered with algebra

Imports respond behaviourally (`iad` :3316 → `ln_m_ne_eq` with `beta_m_ne = 1`, EC speed
`b0_m_ne = 0.048`) AND appear in D_c. Absorption per marginal $1 of consumption:

    VA routing (this change):  (m_c + n_c)/D_c                    = 0.744443
    marginal import content:   omega_pc/D_c                        = 0.255558
    partition check:           sum                                 = 1.000000  (K3, exact)

The model's import equation is untouched; its realized response per $1 of the eps_i demand
fall is measured at 0.1420/0.6346 = 0.224 at Q8 [stated, adding-up report Part 2] — i.e. ≈
the average basket content, **below** the marginal content 0.2556. Total realized absorption
≈ 0.744 + 0.224 = 0.968 ≤ 1. Double-counting (absorption > 1) would require the import
response to exceed `omega_pc/D_c` per marginal consumption dollar, which identity K3 makes
the exact ceiling at which absorption = 1. By contrast the **imports-ignored denominator**
`m_c/(m_c+n_c)` (factor 1.588) yields absorption `1 + (import response) > 1` — that variant
absorbs the same demand twice and is REJECTED. The intermediate variant
`m_c(1−omega_pc)/(m_c+n_c)` (factor 1.244) assumes imports frozen at average content at the
margin; it exceeds 1 transiently whenever imports respond above average, so it is rejected
in favour of the strictly-safe D_c form. **Adopted: `m_c_marg = m_c/D_c` — conservative,
composition-consistent (pro-rata over the whole elastic basket including imports), and
never-double-counting at any horizon.** [stated: algebra + one measured input]

### 2.3 What the marginal contents must satisfy (the new identities), with proof

The old closures are untouched and still required: **(a)** `Σ_j w_j m_j = w_qn_nm`,
**(b)** `Σ_j w_j n_j = w_qn_nmk` — the add-on never enters them because it carries the
*difference* (m_c_marg − m_c) against a bracket that vanishes on any permanent uniform
shift (§1.3b). INSTEAD, the marginal contents must satisfy:

    K1:  m_c_marg · (m_c + n_c + omega_pc) = m_c          (defining arithmetic, exact)
    K2:  n_c_marg · (m_c + n_c + omega_pc) = n_c          (defining arithmetic, exact)
    K3:  m_c_marg + n_c_marg + omega_pc/(m_c+n_c+omega_pc) = 1
    K4:  m_c_marg · n_c = n_c_marg · m_c                  (single pro-rata uplift factor)

Proof of K3 given K1/K2: `m_c_marg + n_c_marg = (m_c+n_c)/D_c`; adding `omega_pc/D_c`
gives `D_c/D_c = 1`. ∎  K3 is the no-double-count certificate (§2.2); K4 is the
composition assumption made checkable. Guard rails: `m_c < m_c_marg < m_c/(m_c+n_c)`
(strictly between average and the imports-ignored ceiling) and `0 ≤ chi_dem_marg ≤ 1`.

### 2.4 MAIN-SESSION-ONLY .mod edit blocks

All old-text blocks verified to appear **exactly once** in the current
`dynare/au_pac.mod` by python exact-substring count (count = 1 for each of E1–E7 anchors;
measured this session). Copy VERBATIM. An agent never edits au_pac.mod (doctrine).

**E1 — declare `m_c_marg`** (parameters list, after `m_xnr`, ~:860)

OLD (count=1):
```
	m_x
	m_xnr
```
NEW:
```
	m_x
	m_xnr
	m_c_marg
```

**E2 — declare `n_c_marg`, `chi_dem_marg`** (parameters list, ~:523)

OLD (count=1):
```
	n_x
	theta_dem_nmk
```
NEW:
```
	n_x
	n_c_marg
	chi_dem_marg
	theta_dem_nmk
```

**E3 — assign the three parameters** (after the n_x assignment, :1796)

OLD (count=1):
```
n_x          = 0.036733110793;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029501 [superseded] x s_n
```
NEW:
```
n_x          = 0.036733110793;  // intl-education export VA content (total-X basis). DERIVED = raw 0.029501 [superseded] x s_n
// MARGINAL-CONTENT ROUTING (2026-08-03, research/model_build/accounting_identities/marginal_va_content_2026-08-03/MARGINAL_SPEC.md):
// consumption's cyclical excess over potential growth routes at MARGINAL content m_c/D_c, D_c = the
// elastic share m_c+n_c+omega_pc (supply-only content -- rent/ag/mining -- cannot expand at the margin).
// DERIVED, not free literals (Check H check (k): K1-K4). Average legs and Check H (a)/(b) closures UNTOUCHED;
// the add-on bracket vanishes on any permanent uniform shift, so no closure constraint transfers here.
// chi_dem_marg gates the channel: 0 = bit-identical pre-change model (staging + rollback switch).
m_c_marg      = m_c / (m_c + n_c + omega_pc);   // = 0.624015133947; marginal market VA content of consumption
n_c_marg      = n_c / (m_c + n_c + omega_pc);   // = 0.120428143229; marginal non-market VA content (same 1.1820x uplift, K4)
chi_dem_marg  = 0.0;                            // STAGE 1 = 0 (bit-identity gate); main session flips to 1.0 after irf_prepost PASS
```

**E4 — market accumulator add-on** (:3522)

OLD (count=1):
```
dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;
```
NEW:
```
dln_Q_nm_dem = w_c*m_c*(dln_c-g_c) + w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m + w_ih*m_ih*(dln_ih-g_ih) + w_gc*m_g*(dln_g-g_g) + w_gi*m_ib*(dln_ig-g_g) + w_x*m_x*(dln_x-g_x) + chi_dem_marg*w_c*(m_c_marg - m_c)*((dln_c - g_c) - (dln_y_star_nm - g_qnm)) - theta_dem*yhat_nm_dem(-1) + w_qn_nm*g_qnm;
```

**E5 — non-market mirror add-on** (:3579)

OLD (count=1):
```
dln_Q_nmk_dem = w_c*n_c*(dln_c-g_c) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g) + w_x*n_x*(dln_x-g_x) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;
```
NEW:
```
dln_Q_nmk_dem = w_c*n_c*(dln_c-g_c) + w_ib*n_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m) + w_ih*n_ih*(dln_ih-g_ih) + w_gc*w_nm_g*(dln_g-g_g) + w_gi*n_ib*(dln_ig-g_g) + w_x*n_x*(dln_x-g_x) + chi_dem_marg*w_c*(n_c_marg - n_c)*((dln_c - g_c) - (dln_y_star_nmk - g_y)) - theta_dem_nmk*yhat_nmk_dem(-1) + w_qn_nmk*g_y;
```

Both mirrors are treated (required: a marginal consumption dollar splits (1/D_c)-pro-rata
across market AND non-market; uplifting only one would break the K3 partition). Each
mirror's bracket references its OWN potential growth (`dln_y_star_nm − g_qnm` /
`dln_y_star_nmk − g_y`, both existing endos :2590/:2609, SS drifts g_qnm/g_y per their
equations) so each is protected against its own potential under permanent shifts.

**E6/E7/E8 — division-satellite ripple** (tilt legs; required, else the
`yhat_sat_sum_rep == 0` trap breaks — the recovered aggregate demand-leg sum
`dln_Q_nm_dem − w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1)` now contains the add-on, so the
restated legs must contain it too, allocated `o_d_c/m_c`-proportional, same convention as
the C4 spillover `o_d_ib/m_ib`). Sum over divisions of the new legs =
`w_c·(m_c_marg−m_c)·bracket` exactly (Σ_d o_d_c = m_c), so the telescoping
`Σ_d tilt_d = (1−theta_dem)·Σ_d tilt_d(−1)` is preserved to machine precision.

E6 OLD (count=1, tail of tilt_cst :3550):
```
w_x*o_cst_x*(dln_x-g_x) - s_div_cst*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```
E6 NEW:
```
w_x*o_cst_x*(dln_x-g_x) + chi_dem_marg*w_c*(o_cst_c/m_c)*(m_c_marg - m_c)*((dln_c - g_c) - (dln_y_star_nm - g_qnm)) - s_div_cst*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```
E7 OLD (count=1, tail of tilt_gds :3552):
```
w_x*o_gds_x*(dln_x-g_x) - s_div_gds*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```
E7 NEW:
```
w_x*o_gds_x*(dln_x-g_x) + chi_dem_marg*w_c*(o_gds_c/m_c)*(m_c_marg - m_c)*((dln_c - g_c) - (dln_y_star_nm - g_qnm)) - s_div_gds*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```
E8 OLD (count=1, tail of tilt_svc :3554):
```
w_x*o_svc_x*(dln_x-g_x) - s_div_svc*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```
E8 NEW:
```
w_x*o_svc_x*(dln_x-g_x) + chi_dem_marg*w_c*(o_svc_c/m_c)*(m_c_marg - m_c)*((dln_c - g_c) - (dln_y_star_nm - g_qnm)) - s_div_svc*(dln_Q_nm_dem - w_qn_nm*g_qnm + theta_dem*yhat_nm_dem(-1));
```

**E9 — stage-2 flip** (after irf_prepost PASS at chi=0):

OLD (count will be 1 after E3):
```
chi_dem_marg  = 0.0;                            // STAGE 1 = 0 (bit-identity gate); main session flips to 1.0 after irf_prepost PASS
```
NEW:
```
chi_dem_marg  = 1.0;                            // LIVE 2026-08-03 (staged: bit-identity verified at 0.0 first; see MARGINAL_SPEC.md W4)
```

### 2.5 Structural consequences

- **New parameters: 3** (`m_c_marg`, `n_c_marg` derived; `chi_dem_marg` dial). Dims
  642 → **645** params; endo/exo unchanged (411/93 per the 2026-08-03 diagnostic headers).
  `export_model_object` re-run required — **compile first** (the exporter stamps the
  CURRENT sha over LAST-compile values; known hazard).
- **No new predetermined state.** Every add-on term is current-dated (`dln_c`,
  `dln_y_star_nm`, `dln_y_star_nmk` all exist at t elsewhere); no new lag, no state-vector
  reordering ⇒ `irf_prepost` should hold at the strict bitwise tier at chi=0 (appended
  terms evaluate to exact +0.0). If not bitwise, the 1e-9 NOISE_TOL tier applies; anything
  above it at chi=0 is a rollback trigger.
- **steady_state_model:** untouched (:4117 add-on = 0 at SS, §1.3a).
- **Second-order caveat:** `yhat_nm_dem` subtracts the CES level `ln_QN_nm` while the
  add-on references the linear `dln_y_star_nm`; identical at order 1, a 2nd-order curvature
  wedge exists under `check_nl` (:2697-2698 comment) — same wedge class already accepted
  for `ln_QN_nm_cyc`; note-only.
- **Check H / `check_weight_closure.py` changes** (implementers; checker taught BEFORE the
  chi flip so the battery is green at every stage):
  1. (h) `EQ_HASHES`: re-pin `dln_Q_nm_dem`, `dln_Q_nmk_dem` via `--print-eq-hashes`
     after E4/E5; **add** `tilt_cst`, `tilt_gds`, `tilt_svc` (single-line equations,
     `eq_rhs_text()` valid) — the satellite adding-up now structurally depends on the
     add-on legs matching the live equation, so they graduate into the drift guard.
  2. **New check (k)** "marginal-content identities": K1–K4 at 1e-12 relative
     (pure arithmetic), plus rails `m_c < m_c_marg < m_c/(m_c+n_c)`,
     `0 ≤ chi_dem_marg ≤ 1`. Values from `model_object.json` only, per the file's doctrine.
  3. (a)/(b)/(c)/(d)/(e)/(f)/(g)/(i) semantics unchanged and must still PASS (the average
     legs and o_d_k rows are untouched). (j)'s 16 overlay equations are untouched — the
     tilt equations are NOT in the (j) list; they enter (h) instead per item 1.
- **Readers of `dln_Q_nm_dem`:** `ln_Q_nm_dem` (:3524) and the three tilts — all handled.
  No other live reader [stated: grep, 15 hits = declaration, comments, equation, SS block,
  3 tilts, ln_Q_nm_dem].
- **Pins:** WILL move at chi=1 (`yhat_au` appears 11 times in
  `dynare/pins/CURRENT_IRF_PINS.txt`, `grep -c` measured; `yhat_nm_dem`/`sd_gap` 0 times).
  Full `repin_irf` + `derive_nominal_pins`/`derive_supply_pins` mandatory; Check F will
  fire on the paper.

---

## W3 — Test harness: `dynare/diagnostics/marginal_content_test.m` (new)

Runs on BOTH trees: BASELINE mode on the pre-change tree (chi_dem_marg absent from
`M_.param_names` → mode auto-detected, all baselines saved to
`diagnostics/marginal_content_baseline.mat`), POST mode when the param exists (loads the
baseline .mat and prints side-by-side deltas). CWD=dynare/ (`matlab -sd dynare -batch
"marginal_content_test"`), report self-locates via
`fullfile(fileparts(mfilename('fullpath')),'marginal_content_test_report.txt')`, REGIME=0,
NEVER concurrent with other gates. Header stamps timestamp + dims + chi_dem_marg +
theta_dem values (report ≠ proof-of-run discipline).

| # | test | method | assert / report |
|---|---|---|---|
| i | BGP preservation | `assert_ss_resid` tol 1e-6; then propagate Y=0 for H=200 under T with no shocks — max abs deviation | **ASSERT** (≤1e-6 / ≤1e-10) — bound known a priori |
| ii | permanent-uniform wedge (decisive) | replicate check_trend_consistency: in-memory `theta_dem=theta_dem_nmk=0` override (restore-safe try/catch), re-solve, H=200 IRFs for the 6 permanent shocks at the gate's impulse sizes; report settled mean(Q180:200) + drift slope for yhat_nm_dem/yhat_nmk_dem/yhat_au/sd_gap | **REPORT** + adjudication flags: FAIL-flag if any row changes class SETTLED→DRIFTING, or if a settled wedge exceeds baseline (lambdaN −0.096, gprod −0.109, pop −0.095, eps_wdr −0.0125, tot_perm +0.37 drifting, e_perm ~0) by more than **0.15 per +1% shock** (= 3× the a-priori bound 0.053, §1.3d). Never hard-assert — magnitudes not boundable to machine tolerance |
| iii | sd_gap delivery | (a) std(sd_gap) via the sd_gap_decomp method (Lyapunov/long-K accumulation, K=4096 tail check); (b) 100bp eps_i IRF: rebuild Part-2 of demand_va_adding_up (demand-leg total vs VA-leg total, Q4/8/12/20/40) | **REPORT** vs baselines std=2.0692, Q8 wedge=−0.2303; adjudication: wedge magnitude at Q8 reduced to ≤ −0.19 predicted-direction (≥60% of the predicted 0.065 improvement) AND std strictly lower; if NOT delivered → rollback trigger |
| iv | adding-up decomposition | rebuild Part-1/Part-2 tables incl. marginal columns; in-MATLAB identity checks: demand legs vs ln_Q_div and VA legs vs ln_Q reconstructions; `yhat_sat_sum_rep` max abs over the eps_i IRF; K1–K4 arithmetic from M_.params | **ASSERT**: reconstructions ≤1e-9; `yhat_sat_sum_rep` ≤1e-9; K1–K4 ≤1e-12 rel (POST mode only) — all machine-precision identities |
| v | stability margin | eig(T): count of roots with abs(abs(λ)−1)<1e-6 (unit), max modulus overall, max modulus excluding unit roots, distance-to-1 of the latter; compare to BASELINE saved values | **ASSERT**: no root >1+1e-6 (explosive) and unit-root count == baseline count. **REPORT**: largest non-unit modulus and Δ vs baseline; FAIL-flag if it crosses 0.999 or rises by >0.02 — a margin call for the main session, not an auto-assert (its safe level cannot be bounded a priori) |
| vi | chi=0 equivalence (POST tree) | in-memory `chi_dem_marg:=0` override, rebuild T,R, compare bitwise to the BASELINE .mat's T,R (max abs elementwise) | **ASSERT** ≤1e-12 (expected exactly 0; the QZ-reordering exemption does not apply — no new state). The .mod-level check is irf_prepost (W4) |

Baseline .mat contents: T, R, endo/exo/param name lists, eigen summary, THETA0 wedge table,
std(sd_gap), eps_i leg tables, dims. POST mode refuses to run if the baseline .mat is
missing or its dims/lists don't match except for the 3 new params (staleness self-assertion
per CLAUDE.md doctrine).

---

## W4 — Verification protocol (main session, strictly serial)

Stage 0 — baseline capture (pre-change tree, clean):
1. `matlab -sd dynare -batch "marginal_content_test"` → BASELINE mode; artifacts:
   `diagnostics/marginal_content_baseline.mat` + `_report.txt`.
2. Confirm `diagnostics/irf_prepost_baseline.mat` is current vintage (re-capture if stale).

Stage 1 — inert landing (chi = 0):
3. Apply E1–E8. Compile: `matlab -sd dynare -batch "check_bk_var"` (doubles as REGIME=0
   compile+stability). Then `matlab -batch "addpath('dynare/paper'); export_model_object"`
   (repo root) and `python3 dynare/aux/model_facts.py --check` (expect FRESH, 645 params).
4. `matlab -sd dynare -batch "irf_prepost"` → expect IDENTICAL (bitwise); NOISE tier
   (≤1e-9) acceptable only with a written explanation; worse ⇒ rollback E1–E8.
5. Update `check_weight_closure.py` (re-pin (h) via `--print-eq-hashes`, add tilt hashes,
   add check (k)) → `python3 dynare/aux/check_weight_closure.py` PASS 11/11.
6. `matlab -sd dynare -batch "marginal_content_test"` → POST mode at chi=0: test (vi)
   asserts T,R bitwise-equal to baseline.

Stage 2 — live (chi = 1):
7. Apply E9. Recompile + re-export model object; `model_facts --check` FRESH.
8. `matlab -sd dynare -batch "marginal_content_test"` → adjudicate per W3 table. Any
   rollback trigger ⇒ revert E9 (one line) first, E1–E8 only if abandoning entirely.
9. Full register §3 battery, serial: `check_bk_var`; `check_bk` (HYBRID);
   `DYN_FLAGS="-DREGIME=1" matlab -sd dynare -batch "check_bk"` (run all three — the
   30-day-stale lesson); `check_gn_residuals` (repo root); C21 fragility register;
   `repin_irf` — **set the pin-vintage env var first** (repin_irf silently back-dates when
   unset — verify the variable name in `dynare/pins/repin_run.sh` before running) — then
   `derive_nominal_pins` / `derive_supply_pins` (error() on divergence); 
   `irf_uncertainty_bands` (C18). Tier-3 `bash dynare/aux/check_tier3_sync.sh` requires a
   clean tree ⇒ runs post-commit (human commits; note in handover).
10. Refresh committed evidence: `check_trend_consistency`, `check_identities`,
    `check_moments`, `sd_gap_decomp`, `sd_gap_horizon`, `demand_va_adding_up` (their
    committed reports are the citable record of the delivered reduction).
11. Cheap statics: `python3 dynare/aux/check_structural_claims.py`,
    `python3 dynare/aux/check_prose_staleness.py --all` (advisory),
    `python3 dynare/aux/find_dead_names.py` (expect no new survivors; chi_dem_marg &
    friends are referenced).

Expected artifacts: two marginal_content reports (+.mat), irf_prepost report (IDENTICAL at
chi=0), 3 BK reports, new CURRENT_IRF_PINS.txt (all real-side pins move; `yhat_au` eps_i
peak −0.377% will deepen — the demand cycle now routes more of C into VA), refreshed
diagnostics reports, Check H 11/11, updated model_object.json (645 params).

Adjudication: ADOPT-confirm requires ALL of — three-regime BK PASS; irf_prepost IDENTICAL
at chi=0; W3 (i)(iv)(v)(vi) asserts green; W3 (ii) no new drift + wedges within +0.15;
W3 (iii) both reductions delivered; Check H 11/11; pins repinned with derive_* agreeing.

### W4.5 ROLLBACK TRIGGERS (revert immediately, no re-litigation)

1. Any BK gate FAIL / new explosive root in ANY of the three regimes at chi=1.
2. Unit-root count change vs baseline in the BASE (theta_dem=0.05) configuration.
3. irf_prepost above the 1e-9 NOISE tier at chi=0 (structural landing is not inert).
4. W3(vi) T,R mismatch at chi=0.
5. Any THETA0 row flips SETTLED→DRIFTING, or a settled wedge grows by >0.15 per +1% shock.
6. `yhat_sat_sum_rep` departs 0 beyond 1e-9 (satellite adding-up broken).
7. Delivery failure: eps_i Q8 wedge NOT smaller in magnitude than 0.2303, or std(sd_gap)
   NOT below 2.0692 — an amplifier that doesn't fix the wedge is pure added risk.
8. Check H not restorable to full PASS.
9. STOP-and-adjudicate (not auto-revert): eps_i `yhat_au` peak moves outside −0.377% ±25%,
   or the largest non-unit eigenvalue modulus crosses 0.999 — transmission re-scaled;
   human decision before any adoption.

---

## W5 — Companion documents

- `MARGINAL_MEMO.md` (this folder) — results memo skeleton, every measured number a
  `{{TO-FILL}}`.
- `register_entry_draft.md` (this folder) — register §1 entry draft in house style.

## Open questions (genuinely open, ranked)

1. **imp_ih / imp_g unavailability** — housing-investment and govt-consumption import
  contents have no in-model parameter; v1 leaves both at average content. Unlock: ABS 5209
  asset-split / govt-column pins into `build_io_bridge` (calendar item, not blocking).
2. **Exports at the margin** — a non-resource-basis marginal treatment could use the
  `m_xnr = 0.533312` reporting pin, but needs an io_bridge non-resource import-content
  column and a decision on which basis `dln_x`'s cyclical variation lives on. Parked.
3. **chi_dem_marg as a continuous dial** — imposed at 1.0 (theory target, disclosed) per
  coefficient policy; whether the sd_gap data can identify an interior value (estimate the
  marginal/average mix) is untested. Do not estimate in v1.
4. **b2_pQ / b5_n re-estimation hygiene** (register §4.9) — the identity-gap path is
  rescaled ~1.18× on consumption cycles at chi=1; the parked re-estimation of the gap
  readers should run AFTER adoption settles, not alongside.
5. **omega_pc basis** — 0.2162 is ABS 5209 direct+indirect purchasers-price content; the
  m/n contents are closure-rescaled chain-volume-consistent. The residual basis wedge
  (incl. net taxes inside s_c) is absorbed conservatively (larger D_c ⇒ smaller uplift);
  a fully basis-matched imp_c would need an io_bridge column — refinement, not a defect.

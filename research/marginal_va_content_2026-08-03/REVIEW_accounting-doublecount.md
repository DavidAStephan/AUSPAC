<!-- adversarial review of MARGINAL_SPEC.md | lens: accounting-doublecount | written 2026-08-03 -->
<!-- all parameter values read from the compiled model via dynare/aux/model_facts.py (411 endo / 93 exo / 642 param, REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0). No MATLAB run. No .mod edit. -->

# REVIEW — marginal-VA-content routing, accounting / double-counting lens

**Verdict: REJECT AS SPECIFIED.**

The *form* of the fix survives (§8). The *number* does not. The uplift factor 1.182 is derived
from a denominator `D_c = m_c + n_c + omega_pc = 0.846` that is not a partition of anything in
the compiled model: it splices a **price-block** weight into a **quantity-block** partition,
and it classes as demand-inelastic a sector (dwellings, 40% of the unrouted VA slice) that the
`.mod` itself documents as demand-responsive at `beta_dw_c = 0.053`, `rho_dw = 0.945`
(long-run gain 0.964). Re-derived from the model's own compiled numbers, the justified uplift
for consumption is **≈1.00** under the spec's own renormalisation logic, or **1.377** under the
only other coherent construction — 1.182 is derivable from neither.

The one thing I set out to prove — that the design double-counts — **I could not prove**.
Absorption per marginal consumption dollar tops out at ≈0.877 (§4), safely under 1. But it is
safe by ~3.3× more margin than the spec believes, for reasons the spec has wrong; and the
"no-double-count certificate" (K3) certifies a partition the model does not implement.

I recommend the work be redirected: **~38% of the consumption wedge the design attributes to
average-vs-marginal content is a mis-specification in the import block** (`w_iad_*` are
import *contents* used where import *shares* belong), and the largest single contributor to
`sd_gap` is not the content leak at all (§6).

---

## 1. What I verified mechanically before attacking

| claim | result |
|---|---|
| E1–E8 OLD-text blocks appear exactly once in the current `dynare/au_pac.mod` | **8/8 count = 1** ✓ (python exact-substring count) |
| `Σ_j w_j m_j = w_qn_nm` | 0.583000001 ✓ (recomputed from compiled values incl. the C4 `phi_mcapex_dom` add-back) |
| `Σ_j w_j n_j = w_qn_nmk` | 0.184900001 ✓ |
| `Σ_d o_d_c = m_c` | 0.019269286217 + 0.066003340801 + 0.442641765016 = 0.527914392034 ✓ exact |
| add-on is SS = 0 | ✓ compiled `steady_state_model`: `dln_c = g_c`, `dln_y_star_nm = g_qnm`, `dln_y_star_nmk = g_y`. Both brackets are 0 at SS; the `:4117` SS entries need no change. |
| `psi_qm = 0`, `yhat_ag_gap` reads nothing | ✓ (`:2402`, `:2738`) |
| `beta_nmk_c` feeds only the belief proxy, not `ln_Q` | ✓ `:2720` `ln_Q_nmk = ln_QN_nmk + yhat_nmk_dem/w_qn_nmk`; `yhat_nmk_gap` (`:2405`) is belief-only. So it adds **no** VA absorption — a careless reviewer would double-count here. |

All [stated].

---

## 2. BLOCKING — `D_c` splices two mutually inconsistent accounting frames

`omega_pc = 0.2162` has exactly two live use sites in the compiled model, both in the **price**
block [stated, grep]:

```
:2427  p_C_star_level = (1 - omega_pc) * pQ_level_nm + omega_pc * p_M_ne_level;
:3404  pi_c = (1 - omega_pc)*(w_c_nm_core*(pQ_level_nm - pQ_level_nm(-1)) + w_c_nmk_core*pi_g)
              + omega_pc*pi_m_ne + b_ECM_pc*(...) + alpha_GST*tau_GST_gap + eps_pc;
```

In that frame the partition is **exhaustive and two-way**: the complement `1 - omega_pc =
0.7838` is allocated *entirely* to domestic market VA price (`w_c_nm_core = 0.8484`) and
non-market price (`w_c_nmk_core = 0.1516`). There is no dwellings leg, no mining leg, no ag leg
and no tax leg in `pi_c`. Read on its own terms, `omega_pc` therefore asserts

> the domestic **market + non-market** VA content of a consumption dollar is **0.7838**,
> and the inelastic residual is **zero**.

The VA-routing block asserts `m_c + n_c = 0.6298`. **Those are the same economic quantity and
they differ by 0.154.** The spec's `D_c` adds the price-frame numerator to the quantity-frame
numerator and calls the leftover "supply-only VA content". It is not: it is the disagreement
between the two frames.

Two independent proofs that the residual is not a supply-only slice:

**(a) It is too small to hold dwellings.** Ownership-of-dwellings GVA is `w_qn_dw = 0.0928` of
GDP and is essentially entirely an HFCE item (actual + imputed rent). Its content of a
consumption dollar is therefore `0.0928 / 0.55 = 0.16873`. The spec's residual is
`s_c = 1 − 0.527914 − 0.101882 − 0.2162 = 0.15400`. **0.16873 > 0.15400** — infeasible before a
single cent of agricultural or mining content of consumption (food, petrol, gas, electricity)
is counted. [stated: arithmetic on compiled values]

**(b) The three contents plus dwellings over-sum.** `m_c + n_c + dw_c + omega_pc = 0.527914 +
0.101882 + 0.168727 + 0.2162 = **1.0147**`. There is no room at all; the frames are ~1.5%
inconsistent and the *sign* of the leftover is negative.

**Consequence.** `D_c = 0.846` is not "conservative"; it is a mixed-frame number with no
accounting referent, and the spec's Open Question 5 ("absorbed conservatively — larger
denominator ⇒ smaller uplift") mis-states the direction of its own uncertainty. Under frame A
the elastic share is 1.000 and the uplift is 1.000. Under frame B the elastic share depends on
which sectors are actually elastic — which is §3.

---

## 3. BLOCKING — the inelasticity premise is false for the largest element of the residual

The spec's economic premise, quoted verbatim from §1.1/§2.1 and the tables:

> "the s_j slice … reaches no sector: mining reads foreign activity, agriculture is weather,
> **dwellings services ride a predetermined housing stock**".

The compiled model says otherwise, in three places the spec cites but did not read:

```
:1751  beta_dw_c = 0.0530;   // consumption->dwellings demand link (realized gap only ...)
:2407  // realized dwelling util gap; +beta_dw_c = consumption->dwellings demand link
:2408  yhat_dw_gap = rho_dw*yhat_dw_gap(-1) + psi_dw*ph_gap(-1) + beta_dw_c*yhat_nm_dem(-1) + eps_q_dw;
:3484  // ... dwellings DOES carry a lagged beta_dw_c demand feed, so "demand-blind" is true
       //     of mining and ag, not of dwellings
```

Compiled: `beta_dw_c = 0.053`, `rho_dw = 0.945`, `psi_dw = 0`. Long-run gain
`0.053/(1−0.945) = **0.9636** per unit of yhat_nm_dem`; into `ln_Q` at `w_qn_dw`, i.e.
**0.0894 of additional GDP per unit of market demand gap**, with a 12.3-quarter half-life.

The spec's own two cited artefacts report it:

- `demand_va_adding_up_report.txt` eps_i row `dwellings −0.0013 / −0.0092 / −0.0164 / −0.0216 /
  −0.0058` (Q4/8/12/20/40) — at Q20 dwellings is **8.9% of the entire VA fall** and 10.2% of
  the market VA fall.
- `sd_gap_decomp_report.txt` defines `G3b = V4` as **"dwellings VA, carries beta_dw_c demand
  feed"** and prints a purpose-built sub-split `V4_dem(dwD) beta = −0.0188`.

The word `beta_dw_c` does not appear in MARGINAL_SPEC.md. [stated: grep of the spec]

**Magnitude of the error.** Dwellings is `0.0928 / 0.2321 = 40.0%` of the unrouted VA slice
that the whole design exists to renormalise away. Removing it from the inelastic set —
which the compiled model requires — collapses the inelastic content of a consumption dollar to
the ag + mining slice, which by (2b) is **≤ 0** on the model's own numbers. **The renormalisation
logic, applied honestly, yields an uplift of 1.00 for consumption.**

Note this also destroys the spec's ordering argument in §2.2. The rejected "imports-ignored"
variant `m_c/(m_c+n_c)` was rejected for over-absorbing; but with dwellings correctly classed,
the *adopted* variant is the one that over-states the inelastic slice, in the opposite
direction from the one the spec worried about.

---

## 4. The double-count question, worked — the design does NOT double-count, but not for the stated reason

This is the lens's central question and I attacked it hardest. Answer below, then why the
spec's version of it is wrong.

### 4.1 What the model actually does with a unit cyclical fall in consumption

The import block is fully determined by compiled values (`:3316`, `:3342`, `:3350`, `:3309`).
With `beta_m_ne = 1` and the EC, the cumulative response of `ln_m_ne` to `dln_c` is exactly
`w_iad_ne_c`; the composite is

    ∂ln_m/∂ln_c = w_m_ne*w_iad_ne_c + w_m_e*w_iad_e_c = 0.95*0.193 + 0.05*0.027 = **0.18470**

**Independent confirmation against the committed IRF** [stated]: applying the same composite
weights to the Q8 demand legs of `demand_va_adding_up_report.txt` reproduces the `−M` leg to
1.2% — predicted `+0.14372`, reported `+0.1420`.

So per unit `Δln_c`, in GDP-weighted units:

| channel | current | post-change (chi=1, pure cycle) |
|---|---|---|
| GDP(E), consumption leg | +0.55 | +0.55 |
| GDP(E), induced import offset `−w_m·0.1847` | −0.042481 | −0.042481 |
| **GDP(E) net** | **0.507519** | **0.507519** |
| GVA, market + non-market routed | 0.346388 | 0.409444 |
| GVA, dwellings echo (sustained, `w_qn_dw·beta_dw_c/(1−rho_dw)·m_c_marg·w_c`) | ~0.0261 | ~0.0307 |
| GVA, mining + ag | 0 | 0 |

Per **consumption dollar** (divide by `w_c`):

    absorbed by VA        0.744443   (was 0.629796)
    absorbed by imports   0.077238   (unchanged - the import block is not touched)
    dwellings echo        0.055803   (unchanged coefficient, amplified 1.182x by the uplift)
    ------------------------------------------------------------------
    TOTAL absorption      0.877484   <  1.000000        => NO DOUBLE COUNT

At Q20, where the dwellings echo peaks in the committed IRF, the same ledger from the IRF
ratios gives ≈0.898. **I could not construct a horizon or a shock at which absorption exceeds
1.** The design's safety property holds. [stated: arithmetic on compiled values + committed IRF]

### 4.2 Why the spec's safety argument is nonetheless wrong

Spec §2.2 argues: "identity K3 makes the exact ceiling at which absorption = 1 … the model's
realized import response is measured at 0.1420/0.6346 = 0.224 at Q8, below the marginal content
0.2556." Three defects:

1. **Wrong denominator.** `0.1420` is the import *offset* and `0.6346` is the demand fall *net
   of that offset*. The content-comparable ratio is `0.1420/(0.6346+0.1420) = 0.1829`, not
   0.224. A content is a share of *gross* demand.
2. **Wrong object.** That ratio is imports induced by *all* components (C, I, G, X) over the
   *aggregate* demand fall. It is not the import content of consumption and cannot be compared
   to `omega_pc/D_c`. The comparable model object is `0.077238` (§4.1) — **3.3× smaller** than
   the 0.2556 the spec assigns.
3. **K3 is a three-term partition, but the design changes only two of the terms.**
   `K3: m_c_marg + n_c_marg + omega_pc/D_c = 1` is asserted as "the no-double-count
   certificate". The model implements the first two (0.744443) and leaves the third to the
   `iad` block, which delivers 0.077238, not 0.255557. **The partition the certificate
   certifies is not the partition the model implements**: `0.744443 + 0.077238 = 0.821681 ≠ 1`.
   For K3 to be the model's partition, the `iad` weights would also have to be put on marginal
   content — which is nowhere in the spec.

### 4.3 Proposed Check (k) is vacuous

`K1: m_c_marg·D_c = m_c` and `K2: n_c_marg·D_c = n_c` are the **definitions** of `m_c_marg`
and `n_c_marg` as written in E3. `K3` follows by adding them; `K4` follows by dividing them.
A test of a definition against itself has no failure mode short of someone replacing the E3
expressions with literals. That is a useful *drift* guard (and should be described as one), but
it is not, as the spec calls it, "the no-double-count certificate" — it cannot detect any of
§4.2.

---

## 5. BLOCKING — ~38% of the consumption wedge is an import-block mis-specification, not a content problem

`:1821` states the design intent explicitly:

```
// Non-energy import IAD weights (import-CONTENT coefficients, NOT shares — need not sum to 1).
w_iad_ne_c = 0.193;  w_iad_ne_ib = 0.276;  w_iad_ne_ih = 0.161;
w_iad_ne_g = 0.106;  w_iad_ne_x  = 0.337;
```

But `iad` is used as the *growth rate of imports* (`:3350` `dln_m_ne = ... + iad`; `:3342`
`ln_m_ne_eq = beta_m_ne*ln_d_iad_ne + ...` with `beta_m_ne = 1`). The elasticity of imports to
component *j* is `imp_j·w_j / w_m`, a **share**, not `imp_j`, a **content**. Using contents
where shares belong is a scale error of `w_j/w_m` per component:

| j | model coefficient on `dln_j` in `w_m·dln_m` | content-consistent coefficient `w_j·imp_j` | ratio |
|---|---|---|---|
| consumption | 0.23·0.18470 = **0.042481** | 0.55·0.2162 = **0.118910** | 0.36 |
| business inv | 0.23·0.26255 = 0.060387 | 0.13·0.283 = 0.036790 | 1.64 |
| exports | 0.23·0.32085 = 0.073796 | 0.25·0.351 = 0.087750 | 0.84 |

The *aggregate* is fine — for a uniform impulse the composite weights sum to ≈1.002, so total
imports are unit-elastic and `G1 + G2 = 0.2285 ≈ w_qn_m + w_qn_dw + w_qn_ag = 0.2321` as the
decomposition report prints. The **distribution across components is not**. (A further
symptom: `Σ_j w_j·imp_j` using the `iad` contents = 0.28286, against `w_m = 0.23`.)

Decomposing the consumption content leak `G1c = w_c(1 − m_c − n_c) = 0.203612`:

    genuine supply-only content leak  w_c·s_c              = 0.084702   (41.6%)
    import offset mis-attributed away from consumption     = 0.076429   (37.5%)
    (remainder is basis noise between the two frames of §2)

**So the defect the design is calibrated against is, to within a factor of two, a defect in a
different block.** Correcting `w_iad_*` to import shares would raise the consumption import
offset from 0.042 to 0.119 — and the marginal-content uplift, if adopted first, would then have
to be *unwound*, because the two fixes address overlapping wedge. This is the strongest
argument against adopting v1 now: **it hard-codes another block's error into the VA routing.**

---

## 6. BLOCKING — the fix targets ~7.7% of the symptom; the dominant drivers are untouched

From the committed `sd_gap_decomp_report.txt` (the spec's own citation):

**Per-shock variance shares of `sd_gap`:** `eps_pcom 23.5%`, **`eps_m_ne 16.9%`**, `eps_c 7.8%`,
`eps_cn 6.0%`, `eps_s 5.7%`, `eps_wtH 4.8%`, `eps_q 4.1%`, **`eps_i 3.6%`**, `eps_q_m 2.9%`.
The eps_i Q8 wedge that motivates the whole design — and that harness test (iii)(b) measures —
is **3.6%** of `sd_gap` variance. The second-largest driver is the *import* shock, which
marginal content on consumption cannot touch at all.

**Level-B shutoff column** (`std(sd_gap − F_G)`, baseline 2.0692):

| group | what it is | shutoff std | reduction if fully removed |
|---|---|---|---|
| **G4** | `theta_dem·yhat_nm_dem(-1) + theta_dem_nmk·yhat_nmk_dem(-1)` — the demand-to-potential ECs | 1.5752 | **−23.9%** |
| G1c | un-routed consumption content — **the design's target** | 1.7345 | −16.2% |
| G1 (all 6) | un-routed content, all components | 1.9223 | −7.1% |
| G2 | imports | 2.2750 | +9.9% |

The design does not remove `G1c`; it cuts its coefficient from `1 − m_c − n_c = 0.370204` to
`1 − m_c_marg − n_c_marg = 0.255557`, i.e. by **30.97%**. Linear extrapolation on the reported
moments (`Var(sd) = 4.2816`, `Var(G1c) = 1.1094`, `Var(sd − G1c) = 3.0085` ⇒
`Cov = 1.19125`):

    std(sd_gap) after = sqrt(4.2816 − 2(0.31)(1.19125) + 0.31²(1.1094)) = 1.9104
    reduction = **7.7%**

[inferred — partial-equilibrium; `yhat_nm_dem` is live so GE feedback through `a_pQ_y`, `a_n_y`,
`b2_pQ`, `b5_n`, `b3_ib` will move this in either direction.]

At the **corrected** uplift of §3 (≈1.00) the delivered reduction is ≈0%. At an uplift of 1.05
it is ≈2%. Against: 3 new parameters, 5 equation edits, a Check H sub-check, a mandatory full
`repin_irf` (all real-side pins move), Check F firing on the paper, and nine rollback triggers.
**The cost/benefit does not clear at any defensible calibration.**

---

## 7. Does it address the right defect? No — and no constant content vector can

The stated goal is that GDP(E) and GDP(P) must move identically because AUSPAC models no tax
wedge. Three structural terms defeat that, none of which is a content coefficient:

1. **`G4` — the reconciliation EC.** `dln_Q_nm_dem` carries `−theta_dem·yhat_nm_dem(-1)`;
   `ln_Q_div` carries no counterpart. The two aggregators therefore differ by
   `theta_dem·∫yhat_nm_dem` **for any content vector whatsoever**. Structurally: a permanent
   demand-composition shift raises `ln_Q_div` permanently while `yhat_nm_dem → 0` under
   `theta_dem`, so GDP(P) has *no* permanent response and GDP(E) does. This is the largest
   Level-B group (−23.9% shutoff) and is exactly why the `tot_perm` row of
   `check_trend_consistency` is *drifting at Q200*.
2. **`G3a` and `G5` — supply shocks with no expenditure counterpart.** `eps_q` (`sd_gap` peak
   −0.3305, the largest of any shock), `eps_q_m` (−0.2245) and `eps_ag` move `ln_Q` with no
   `ln_Q_div` movement at all. Content routing is orthogonal to them.
3. **Timing.** Even at a perfectly-chosen content, the demand side responds contemporaneously
   to `dln_c` while imports respond through an EC (`b0_m_ne = 0.048`) and dwellings through
   `rho_dw = 0.945`. A **constant** content coefficient can therefore satisfy the identity at
   exactly one horizon. Formally: the residual is
   `w_c[1 − m_marg − n_marg − ι(h) − δ(h)]·Δln_c` with `ι(h), δ(h)` the horizon-varying import
   and dwellings absorption paths; a scalar cannot zero a function of `h`.

So the honest description of the change is: *a partial, horizon-specific reduction of one
symptom*, not a fix to the E-vs-P identity. The spec never claims otherwise in so many words,
but its framing ("the wedge would fall from −0.2303 to −0.165") invites the reading that the
identity is being restored.

### 7.1 The only two coherent calibrations, and 1.182 is neither

- **(A) Renormalise over the genuinely inelastic slice** (the spec's stated logic). With
  dwellings correctly classed elastic (§3), the inelastic slice of a consumption dollar is
  `1 − 0.6298 − 0.1687 − 0.2162 = −0.0147 ≤ 0`. **Uplift = 1.00.**
- **(B) Content-as-residual** — set the VA routing to whatever makes the identity hold given
  the other blocks' *realized* responses:
  `m_marg + n_marg = 1 − 0.077238 (imports) − 0.055803 (dwellings) = 0.866959`, **uplift =
  1.377**. This closes the wedge exactly *at the sustained horizon* — but by construction it
  sits **on the absorption = 1.000 boundary**, so any lag mismatch tips it over 1 at some
  horizons: transient over-absorption, i.e. GDP(P) falling by more than GDP(E), i.e. a
  **sign flip in `sd_gap`**. (B) is therefore genuinely unsafe as a constant, and it also
  hard-codes the §5 import error.

The spec's 1.182 sits between two constructions and follows from neither. That is the finding
in one line.

---

## 8. WHAT SURVIVED THE ATTACK

Stated separately as required. These are load-bearing and should be preserved for any successor
design.

**S1 — The rejection of the blanket ×1.3023 is correct and correctly argued.** §1.2's algebra
is right: rescaling `m_j` breaks `Σ_j w_j m_j = w_qn_nm`, reopening a permanent
`0.3023·w_qn_nm·δ` wedge under a uniform shift. This is exactly the defect 3c28165b closed.

**S2 — The cyclical-excess add-on FORM is sound, and I could not break the closure.**
Verified against the compiled `steady_state_model`: `dln_c = g_c`, `dln_y_star_nm = g_qnm`,
`dln_y_star_nmk = g_y`, so both brackets are identically 0 at SS; BGP is preserved and the SS
block needs no re-derivation. Under a permanent uniform shift the cumulated add-on is
`chi·w_j·(m_marg − m_j)·(δ_j − Δpot) = 0` for **any** `m_marg`, so Check H (a)/(b) genuinely
transfer no constraint to the marginal contents. §1.3(a)/(b) are correct. Each mirror correctly
references its own potential (`dln_y_star_nm`/`g_qnm` vs `dln_y_star_nmk`/`g_y`).

**S3 — The export exclusion is right, and for the right reason.** I verified the mechanism the
spec asserts: `ln_x_eq` (`:3291`) contains `w_x_res·ln_QN_m`, so `x_gap` and hence `dln_x`
carry a resource-*capacity* component. Applying an elastic-share uplift to `dln_x` would route
capacity-driven export variation into market VA at ~1.6×. With `b_xres = 0` and
`w_x_res = 0.513` compiled, this is the largest additive-vs-renorm hazard in the component set
and the spec correctly refuses it. (Under `eps_i` specifically `ln_QN_m` is MP-exogenous so the
exclusion is conservative there — a defensible choice, not an error.)

**S4 — The division-satellite ripple E6–E8 is correct.** `Σ_d o_d_c = m_c` holds exactly
(verified to 1e-12) and `Σ_d s_div_d = 1`, so `Σ_d tilt_d = (1−theta_dem)·Σ_d tilt_d(−1)` and
`yhat_sat_sum_rep ≡ 0` survive. The `o_d_c/m_c` allocation convention matches the existing C4
`o_d_ib/m_ib` precedent. *(Caveat, non-blocking: allocating a marginal uplift pro-rata to
average division shares is internally inconsistent with the marginal premise — real-estate
services sit inside `svc` per `:1617` — but the satellite is report-only and adding-up is
preserved.)*

**S5 — Mechanical hygiene.** All eight OLD-text blocks verified count == 1 against the current
file. The reader inventory for `dln_Q_nm_dem` is complete (`ln_Q_nm_dem` + 3 tilts). The staged
`chi_dem_marg` rollback dial is good practice.

**S6 — No double count.** The lens's own question, answered against the design: absorption per
marginal consumption dollar reaches ≈0.877 and I found no horizon or shock at which it exceeds
1. The design under-absorbs; it does not absorb twice.

---

## 9. Secondary findings (non-blocking, but fix before any successor spec)

**N1 — `1 − omega_pib` is not an import content, so `s_ib ≈ 0.00066` is not a measurement.**
`:1559` calls `omega_pib = 0.678` the "domestic-VA weight in the business-inv ECM target".
`m_ib + n_ib = 0.677338`. These are two measurements of the *same* quantity (domestic VA share
of investment), agreeing to 0.0007. Subtracting them yields ≈0 *by construction*, not by
measurement. The spec's basis for excluding business and government investment ("measured
marginal ≈ average, factor 1.00066") therefore rests on nothing. The conclusion may still be
right — machinery and construction plausibly have little rent/farm/mining content — but it is
`[unverified]`, not `[stated]`, and the spec presents it as measured.

**N2 — `irf_prepost` bitwise expectation at chi=0 is optimistic, and rollback trigger 3 may fire
spuriously.** §2.5 argues "no new predetermined state ⇒ bitwise". True for the state vector,
but E4/E5 introduce `dln_y_star_nm` / `dln_y_star_nmk` into two equations that did not
reference them, changing the **Jacobian incidence pattern** and hence Dynare's block
decomposition and arithmetic order — even at `chi = 0`, where the values are exactly 0. Prefer
an `@#if` preprocessor gate for the true-inertness stage, or relax trigger 3 to the 1e-9 tier
by default.

**N3 — Loop-gain: the cited 8× wall does not cover the binding loop.** The spec invokes the
2026-08-02 pQ/n reader sweep. But the loop that has actually bitten this model is the `b3_ib`
multiplier-accelerator: `:1539-1544` records that `theta_dem` was raised to 0.15 for hours
precisely to damp it. The uplift raises the consumption **inflow** to `yhat_nm_dem` by 1.182
without touching `theta_dem`, so the accelerator loop gain rises by the same factor. This
should be swept explicitly, not covered by a wall measured on a different loop.

**N4 — `eps_nt` / `eps_y_nmk` gain a new THETA0 term.** The nmk add-on bracket
`(dln_c − g_c) − (dln_y_star_nmk − g_y)` fires on care-economy trend shocks, which move
`dln_y_star_nmk` with no consumption counterpart. The added settled wedge is
`w_c·(n_c_marg − n_c) = 0.0102` per unit — ~5.5% on top of the existing `w_qn_nmk = 0.1849`
wedge, so bounded; but it belongs in the gate-v2 `eps_y_nmk` row already owed.

**N5 — `s_c` and net taxes on products.** OQ5 says the tax wedge is "absorbed conservatively
inside `s_c`". Net taxes on products are the *one* component of a purchasers'-price consumption
dollar that is perfectly elastic at the margin (ad valorem GST/excise scale with volume).
Putting them in the inelastic residual is the wrong direction, and it is a second reason
(after §2) that the residual's sign and size are not interpretable.

---

## 10. Conditions under which I would review a successor favourably

Not a demand for more tests — a demand for a different calibration basis.

1. **Fix `w_iad_*` first** (contents → shares, `imp_j·w_j/w_m`), or prove the current form is
   intended. This alone removes ~38% of the consumption wedge and changes what any content
   uplift should be.
2. **Re-derive the elastic denominator from realized elasticities, not I-O contents**:
   `1 − ι − δ − α` where `ι` is the model's compiled import elasticity, `δ` the dwellings
   `beta_dw_c/(1−rho_dw)` response, `α` the ag/mining response (= 0, verified). State the
   horizon at which the identity is targeted, because a constant cannot hold at all of them
   (§7.3).
3. **Justify the uplift against the boundary.** Construction (B) sits exactly on
   absorption = 1; any successor must show its distance from that boundary at every horizon in
   the harness, not just at Q8. Add an explicit `absorption(h) ≤ 1` assert to
   `marginal_content_test`.
4. **Re-scope the delivery target.** Demonstrate the intervention beats G4 and the
   `eps_pcom`/`eps_m_ne` channels on `std(sd_gap)` per unit of adoption risk, or accept that it
   does not and park it.
5. **Re-label Check (k)** as a literal-drift guard, and add a real check: `m_c_marg + n_c_marg
   + (model import elasticity of C) + (model dwellings elasticity of C) ≤ 1`, computed from
   `model_object.json` — that one *can* fail, and is the certificate §4.2 wanted.

If (1)–(3) are done, the add-on **form** in E4/E5/E6–E8 is reusable as written (S2, S4); only
the E3 assignment changes.

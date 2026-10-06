<!-- model-sha1: 19426a288ab37db1ec578a10847059ba2b67a78d | repo-head: 522789a5 (re-stamped in the 2026-08-02 math review: the original stamp fd87bb6 is a pre-history-rewrite SHA that no longer resolves — `git cat-file -t fd87bb6` → fatal; model_facts --check still prints it as "head" from the stale exporter stamp. mod_sha1 is FRESH, so all VALUES herein are sound) | flags: REGIME=0 BEVERIDGE=2 COMFX=0 OPS=0 | written: 2026-08-02, revised same day per MATH REVIEW -->

# SPEC C — kappa_xq consistency memo + FEER sweep plan (weight-closure workstream, 2026-08-02)

**STATUS: SCOPING ONLY. No estimation is executed in this workflow. No edit in this document
is to be applied inside this workflow.** The prepared patch in §2 is an Edit-ready spec per
the workflow's hard rule (never edit `dynare/au_pac.mod` directly), gated on the conditions
listed there. All parameter values below were read live via
`python3 dynare/aux/model_facts.py <name>` against the FRESH compiled object
(`--check` → FRESH, mod_sha1 `19426a2…`, generated 2026-08-02T15:19:17, head fd87bb6 — that
head stamp is a dead pre-rewrite SHA, see the header note; the mod_sha1 freshness is what
authorises the values). All
equation text was re-read from `dynare/au_pac.mod` in this pass, not trusted from scouts.

---

## 1. KAPPA_XQ — first-round consistency condition and what it misses

### 1.1 Current state [stated, model_facts + au_pac.mod re-read]

| param | value | source |
|---|---|---|
| kappa_xq | 0.1125 | au_pac.mod:1532 |
| w_x | 0.25 | au_pac.mod:1597 |
| m_x | 0.343808 | au_pac.mod:1606 ("resource + ag exports excluded") |
| w_x_res | 0.513 | au_pac.mod:1699 |
| w_x_ag | 0.10 | au_pac.mod:1700 |
| beta_x | 1.0 | au_pac.mod:1529 |
| w_qn_nm | 0.583 | au_pac.mod:1650 |
| theta_dem | 0.05 | au_pac.mod:1545 |
| gamma_x | 0.4 | au_pac.mod:1548 |
| g_world | 0.75 (= g_y) | au_pac.mod:1191 |

Live readers of `kappa_xq` [stated, re-read this pass]:

- Growth form, au_pac.mod:2584:
  `dln_y_star_nm = g_qnm + alpha_nm*dln_k_nm + (1-alpha_nm)*(dln_pop_bar + dln_lambdaN + dln_emprate + dln_lfp_star + dln_h_star) + kappa_xq*(dln_wdr - g_world);`
- Level form, au_pac.mod:2672 (last term):
  `ln_QN_nm = (ln_N_eff + ln_lambdaN) + (sigma_nm/(sigma_nm-1))*log(...) + kappa_xq*ln_wdr_dd;`
  with `ln_wdr_dd = ln_wdr_dd(-1) + (dln_wdr - g_world)` (au_pac.mod:2662, de-drifted world demand, SS=0).

Export LR target, au_pac.mod:3265 [stated, re-read]:

```
ln_x_eq = (1 - w_x_res - w_x_ag) * beta_x * ln_wdr + w_x_res * ln_QN_m
        + w_x_ag * ln_Q_ag + gamma_x * (s_bar/100 + s_gap);
```

### 1.2 The first-round condition

Purpose of `kappa_xq` (disclosed at `research/MODEL_HISTORY_AND_FINDINGS.md:238`, re-read this
pass): a permanent world-demand level shift must raise market **potential** by exactly the
permanent export-demand leg, else a permanent `eps_wdr` shock leaves a permanent output gap.
A permanent +1 unit shift in `ln_wdr`:

- raises non-resource export demand by `(1 - w_x_res - w_x_ag)*beta_x` (au_pac.mod:3265);
- of which the market-VA demand content is `w_x * m_x_new * (1 - w_x_res - w_x_ag) * beta_x`
  (the `w_x*m_x*(dln_x-g_x)` leg of `dln_Q_nm_dem`, au_pac.mod:~3486);
- while potential VA rises by `w_qn_nm * kappa_xq` (the `kappa_xq*ln_wdr_dd` leg of
  `ln_QN_nm` at :2672, weighted `w_qn_nm` inside `yhat_nm_dem`).

Setting demand-content = potential-content gives the **first-round consistency condition**:

```
kappa_xq* = w_x * m_x_new * (1 - w_x_res - w_x_ag) * beta_x / w_qn_nm
```

### 1.3 The number, on POST-RESCALE m_x (coordinate with workstream A)

**[CORRECTED — MATH REVIEW REVISION B1 governs. The six-leg sum previously imported from
the workstream-A fact base (§8a) is the WRONG closure denominator.]**

Re-derived from the verbatim equation at au_pac.mod:3486: `dln_Q_nm_dem` has **eight** growth
legs, not six — the ib bucket splits into `w_ib*m_ib*((dln_ib-g_ib) - w_ib_m*dln_ib_m)` plus
the domestic-content add-back `w_ib*phi_mcapex_dom*w_ib_m*dln_ib_m`. Under a uniform +δ shift
of all growth deviations — which also moves `dln_ib_m`, itself de-drifted with SS=0
(au_pac.mod:2538) — the two mining-capex legs contribute
`w_ib*m_ib*(1-w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m`, NOT `w_ib*m_ib`. Net offset vs the
six-leg sum:

```
w_ib*w_ib_m*(phi_mcapex_dom − m_ib) = 0.13 × 0.21 × (0.553980028 − 0.670678)
                                    = −0.0031858546
```

(`phi_mcapex_dom` at :1721, `w_ib_m` at :1722, both model_facts-confirmed.) So the true
uniform-shift loading and closure factor are:

```
L         = 0.59483024 − 0.0031858546 = 0.5916443854
factor    = w_qn_nm/L = 0.583/0.5916443854 = 0.9853892210
m_x_new   = 0.343808 × 0.9853892210 = 0.3387846973
kappa_xq* = 0.25 × 0.3387846973 × (1 − 0.513 − 0.10) × 1.0 / 0.583
          = 0.25 × 0.3387846973 × 0.387 / 0.583
          = 0.0562220                                   [computed]
```

The six-leg factor 0.9801116 does NOT close the drift — applied to L it gives
L×0.9801116 = 0.5798775 against w_qn_nm = 0.583, i.e. it FLIPS the residual from +0.008644
to −0.003122. The corrected rescale is exact because it is homogeneous:
`phi_mcapex_dom = (1-omega_m_imp)*m_ib` is an *expression* (au_pac.mod:1721), so it scales
with `m_ib` and `w_qn_nm/L` is the exact fixed point of the closure.

⚠ **FLAG BACK TO WORKSTREAM A:** the six-leg sum S = 0.59483024 is the wrong closure target
for the .mod:1601 "Sum w_i*m_i ~= w_qn_nm" condition; the eight-leg uniform-shift loading
L = 0.5916443854 (mining-capex netting included) is the correct one, and the rescale factor
must be **0.9853892210**, not 0.9801116.

For reference, on the CURRENT (pre-rescale) m_x: `kappa_xq* = 0.0570556` [computed]. Either
way the first-round value sits at roughly **half** the committed 0.1125.

### 1.4 Why the committed 0.1125 differs — a vintage-drift finding, not (yet) a defect

The disclosed derivation (`research/MODEL_HISTORY_AND_FINDINGS.md:238`, re-read this pass)
was computed on a 2026-06 input vintage: `kappa_xq = w_x*m_x*(1-w_x_res)*beta_x/w_qn_nm =
0.25*0.379963*0.487*1.0/0.6043 = 0.076553`, then lifted to the **GE fixed point** 0.1125 by a
two-point solve on the end-of-horizon drift residual (kappa=0 → +0.0463; kappa=0.0766 →
+0.0148; gain −0.4115/unit). Three inputs have since drifted [stated, current values vs the
quoted derivation]:

1. `m_x` 0.379963 → 0.343808 (io_bridge re-pin);
2. `w_qn_nm` 0.6043 → 0.583;
3. the non-resource share 0.487 = (1−w_x_res) → 0.387 = (1−w_x_res−w_x_ag): the F8
   agriculture carve-out (`w_x_ag*ln_Q_ag`, 2026-07-04, au_pac.mod:3247-3252) removed the ag
   slice from the `ln_wdr` loading of `ln_x_eq`, and `kappa_xq` was never rebased for it.

Re-running the disclosed recipe on today's compiled inputs: first-round 0.0562220
(post-rescale, §1.3 corrected); scaled by the OLD GE multiplier (0.1125/0.076553 = 1.4696) →
**≈ 0.0826** [computed, MU-form]. The exact-fixed-point D-form (see §2 and MATH REVIEW
REVISION B3) on the stale 2026-06 D = 0.1928 gives ≈ 0.0840 — the two forms differ ~1.7%
precisely because the MU-form bakes the old `w_qn_nm` into the multiplier. Both are rough
expectations only — the GE gain is vintage-dependent (it runs through `ib_hat`'s anchor,
which moved to the capital-inclusive `ln_QN_nm_cyc` on 2026-08-01, through the 2026-08-02
gap-identity re-point, and through the capital-into-potential loop of §1.5 item 5) and must
be re-measured, not reused. **Do not treat 0.0826 or 0.0840 as a target.**

**A third candidate for the wedge, unexamined until the math review — marginal vs average VA
content.** The demand leg uses `m_x = 0.343808` (au_pac.mod:1606, "market VA content of TOTAL
exports, resource + ag EXCLUDED"), an **average** over the export bundle, while an `eps_wdr`
increment is purely non-resource/non-ag, whose content is `m_xnr = 0.533312` (au_pac.mod:1607
— declared and assigned but referenced by **no equation** in the .mod). On `m_xnr` the first
round would be 0.25 × 0.533312 × 0.387 / 0.583 = **0.08850** [computed], close to the
committed 0.1125 before any GE multiplier. This does not by itself justify 0.1125 (the demand
side of `dln_Q_nm_dem` really does load `m_x`, so internal consistency of the *model* is a
separate question from consistency with the *data-marginal*), but it must be adjudicated
before the wedge is attributed wholly to vintage drift + GE gain. Side-finding: `m_xnr` is a
live-but-unreferenced parameter — worth a `find_dead_names.py` check (hand-verify survivors,
per doctrine).

### 1.5 What the first-round algebra MISSES (why the stress gate, not algebra, is the arbiter)

The consistency condition in §1.2 is exogenous-export-demand accounting only. It omits, at
minimum:

1. **The `gamma_x*(s_bar/100 + s_gap)` leg of `ln_x_eq`** (au_pac.mod:3265). `eps_wdr` moves
   domestic activity → inflation → policy → `pv_i_uip` → `s_gap` (au_pac.mod:3150/3156), so
   realised export demand deviates from the pure `beta_x*ln_wdr` leg by an endogenous RER
   response the algebra cannot see.
2. **The resource leg `w_x_res*ln_QN_m`** (au_pac.mod:3265). First-round algebra assumes the
   resource slice of exports is invariant to world demand; `ln_QN_m` is endogenous mining
   capacity and can respond at long horizons, moving total export demand off the
   `(1-w_x_res-w_x_ag)` accounting.
3. **Income second-rounds through potential-anchored demand targets.** Raising `ln_QN_nm`
   raises the targets that read potential — `ib_hat` (anchored to the capital-inclusive
   `ln_QN_nm_cyc` since 2026-08-01), `c_hat` (permanent income), `g_hat` — inducing further
   demand that potential must in turn cover. This is exactly the mechanism the original
   derivation identified as the reason "the cointegrating value is HIGHER" than the accounting
   value (MODEL_HISTORY_AND_FINDINGS.md:238), and its gain (1.47× on the 2026-06 vintage) is
   a measured GE object, not closed-form.
4. **Import leakage and the `theta_dem` error-correction.** The `theta_dem*yhat_nm_dem(-1)`
   term (au_pac.mod:~3486; theta_dem=0.05 at :1545) bleeds any residual wedge out of the gap
   over time — so the *end-of-horizon level* of `yhat_nm_dem` is **uninformative** about
   `kappa_xq` (it is forced to zero for any value; see the revised arbiter below), and the
   mismatch shows up only in the transition path, i.e. the **cumulative** gap.
5. **The capital-into-potential loop (potential is itself endogenous to `kappa_xq`).**
   `dln_y_star_nm` reads ACTUAL capital `alpha_nm*dln_k_nm` (au_pac.mod:2584) and `ln_QN_nm`
   reads `ln_K_nm` (au_pac.mod:2672), while `ib_hat` is anchored on `ln_QN_nm_cyc`
   (au_pac.mod:2238) — so `kappa_xq` → potential → `ib_hat` → K → potential is a **second
   amplification loop**, distinct from the demand second-rounds of item 3. It is inside the
   measured GE gain `D`, but it means the whole 1.47× must NOT be narrated as demand-side
   alone, and it is the reason `D` must be re-measured whenever the ib anchor moves (as it
   did on 2026-08-01).

**Arbiter ruling for this workstream (REVISED — MATH REVIEW REVISION B2 governs; the
end-of-horizon-drift metric originally proposed here is DEGENERATE):** `eps_wdr` is iid into
`dln_wdr` (au_pac.mod:3235), so a one-off `eps_wdr` is a permanent `ln_wdr` LEVEL shift. At
the new steady state every growth-deviation leg of :3486 is zero and `dln_ib_m = 0` (:2538),
so `dln_Q_nm_dem = w_qn_nm*g_qnm − theta_dem*ȳ`; since `ln_Q_nm_dem` must grow at
`w_qn_nm*g_qnm` to keep pace with `w_qn_nm*ln_QN_nm` (:3498, kappa_mqc=0), the end-of-horizon
gap is `ȳ = 0` EXACTLY, **for ANY `kappa_xq`** — a two-point solve on that metric is
unidentified. (The 2026-06 solve is not reproducible because it PRE-DATES `theta_dem`:
MODEL_HISTORY_AND_FINDINGS.md's theta_dem entry records that `ln_Q_nm_dem` was then "a FREE
accumulator (no EC to potential)", and its kappa=0 residual +0.0463 reproduces exactly the
no-EC accounting content `w_x*m_x*(1−w_x_res)*beta_x = 0.25×0.379963×0.487 = 0.04626`.)

The correct, well-posed metric is the **CUMULATIVE gap**. Integrating :3486 over the path:
`theta_dem·Σ_t yhat_nm_dem(t) = Σ_t(demand legs) − w_qn_nm·Δ∞ ln_QN_nm`, so the operational
definition of a closing `kappa_xq` is

```
Σ_{t=0..H} yhat_nm_dem(t) = 0   under a permanent eps_wdr shock, H = 200
```

which is monotone-decreasing in `kappa_xq` — a well-posed two-point solve. **SPEC B must
state H (=200) and the shock size, and must define its `eps_wdr` row as this CUMULATIVE
statistic, not a level** (SPEC B does not yet exist in this folder; until its `eps_wdr` row
is pinned, §2 gate 2 is not executable). The workstream-B stress gate's `eps_wdr` row is
therefore the authority on whether any candidate value closes; the §1.3 algebra only locates
the neighbourhood and diagnoses the vintage drift. The gate must also **report an
`eps_gprod` row**: `dln_wdr = g_world + eps_wdr + eps_gprod` (au_pac.mod:3235), so
`kappa_xq` is live under `eps_gprod` too (which additionally hits `ln_lambdaN_LR` at :2879);
by linearity the `eps_wdr` calibration also closes the wdr component of `eps_gprod`, but the
row must be shown, not assumed. If workstream A's rescale lands, the stress gate must be
re-run regardless of whether `kappa_xq` is touched, because the demand-side leg `w_x*m_x`
moves while the potential-side leg `w_qn_nm*kappa_xq` does not.

### 1.6 Traps and identities VERIFIED SAFE under the m_i rescale (do not re-chase)

Verified this review so the next pass does not re-litigate the usual adding-up hazards:

- `o_svc_c/ib/g/x` are exact residual **expressions** of `m_c/m_ib/m_g/m_x`
  (au_pac.mod:1621-1624) and `s_div_svc = 1 − s_div_cst − s_div_gds` (:1618); the tilt C4 leg
  uses `(o_d_ib/m_ib)` whose sum over divisions is identically 1 (:3514/:3516/:3518). Hence
  `Σ_d o_d_k = m_k` and the `yhat_sat_sum_rep == 0` adding-up trap (:3526) survive **any
  uniform rescale of the m_i** by construction.
- `phi_mcapex_dom < m_ib` is preserved (it is the expression `(1-omega_m_imp)*m_ib`, :1721).
- `g_qnm` (:1751) resolves to `g_y` exactly because `w_qn_m+w_qn_nm+w_qn_nmk+w_qn_dw+w_qn_ag
  = 1.0000` exactly, and the m_i rescale does not touch the `w_qn_*`.
- **Caveat 1 (disclose in workstream A):** the rescale routes its ENTIRE effect into the svc
  division — the `o_svc_*` residuals absorb it while `o_cst_*`/`o_gds_*` stay fixed.
- **Caveat 2 (do NOT take):** the .mod:1601 comment's alternative remedy, "re-pin
  `w_qn_nm`", would break the `w_qn_*` sum-to-1 GVA partition and is ruled out.

---

## 2. DECISION TREE (keyed to the provenance scout verdict)

**Provenance verdict [stated, provenance scout, corroborated this pass]:** `kappa_xq = 0.1125`
is **CALIBRATED-DISCLOSED** — a GE fixed-point calibration documented at
`research/MODEL_HISTORY_AND_FINDINGS.md:237-239` (re-read this pass, §1.4 above). No
estimator script or statistical artefact produces it; no competing significant estimate of
`kappa_xq` exists anywhere in `research/`. **Register status: no ruling on `kappa_xq`
anywhere in `research/open project issues.md` [assumed-absent, per the register scout's
full-file sweep]** — it is on no closed/do-not-re-litigate list.

### Branch A — if kappa_xq had traced to a significant estimate → DO NOT impose

(Not the live branch; recorded because the tree requires it.) The never-impose rule
(CLAUDE.md, lesson 2026-06-14) would forbid overwriting it with the §1.3 algebra. Alternative
reconciliations of the §1 wedge in that world:

- **Adjust the demand side**: let workstream A's `m_x` rescale (and any future io_bridge
  re-pin) carry the closure, leaving the estimated `kappa_xq` untouched — the wedge is then a
  property of the demand weights, which ARE calibration objects.
- **Document the wedge as a disclosed theta_dem duty**: `theta_dem`'s own comment
  (au_pac.mod:1543-1544) already assigns it "long-run demand-to-potential and demand-to-VA
  reconciliation (sd_gap closes with no permanent leak)"; a bounded, disclosed drift residual
  absorbed by the EC term is an admissible documented state, provided the stress-gate row
  quantifies it.

### Branch B — CALIBRATED (the live branch) → prepared patch, heavily gated

The defensible move is to make `kappa_xq` **derived** from its own disclosed formula so it can
never again silently decouple from `m_x`/`w_qn_nm`/`w_x_res`/`w_x_ag` vintage changes, with
the GE correction carried as one visible, disclosed **induced-demand offset in the
denominator** (the exact fixed-point form — MATH REVIEW REVISION B3 rejects the earlier
multiplicative `<MU_GE_XQ>` form because MU = w_qn_nm/(w_qn_nm−D) is itself a function of
`w_qn_nm`, so a multiplicative constant would silently decouple from exactly the input the
patch claims to protect):

```
kappa_xq* = A / (w_qn_nm − D),   A = w_x*m_x*(1−w_x_res−w_x_ag)*beta_x,
                                 D = induced demand per unit of potential (measured)
```

Verified against the 2026-06 vintage: the disclosed two-point gain −0.4115 = −(w_qn_nm − D)
with w_qn_nm = 0.6043 ⇒ D = 0.1928; kappa* = 0.0462656/0.4115 = 0.11243 ≈ the committed
0.1125; and MU = 0.6043/0.4115 = 1.4685, reproducing the ≈1.4696 quoted in §1.4. On today's
inputs the two forms already differ ~1.7% (MU-form ≈0.0826 vs D-form ≈0.0840 at stale
D = 0.1928) — the D-form is the one that is exact under weight re-pins with D held fixed.

**Assignment-order constraint (load-bearing):** `kappa_xq` is currently assigned at
au_pac.mod:1532, BEFORE its formula inputs are assigned (`w_x`:1597, `m_x`:1606,
`w_qn_nm`:1650, `w_x_res`:1699, `w_x_ag`:1700). A derived expression at line 1532 would read
unset parameters. The assignment must move below :1700. Hence a two-edit patch.

**PREPARED PATCH (Edit-ready old/new pairs). DO NOT APPLY IN THIS WORKFLOW.**
`<D_GE_XQ>` is a placeholder that MUST be replaced by the freshly measured induced-demand
offset: `D = w_qn_nm − |two-point cumulative-gap gain|`, where the gain is the slope of
`Σ_{t=0..200} yhat_nm_dem(t)` with respect to `kappa_xq` under a permanent `eps_wdr` shock on
the workstream-B harness (the §1.5 REVISED cumulative-gap arbiter — NOT the degenerate
end-of-horizon level). The old-vintage D = 0.1928 (equivalently MU ≈ 1.4685-1.4696) is a
sanity band, not a value.

Edit 1 of 2 (au_pac.mod, removes the stale early assignment; exact current text re-read this
pass at :1530-1532):

```
old_string:
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
kappa_xq = 0.1125;

new_string:
// export-capacity channel into MARKET potential: a permanent world-demand shift (ln_wdr) raises market potential.
// ln_wdr is MP-exogenous => zero under eps_i => monetary bit-identical.
// kappa_xq assignment MOVED below w_x_ag (:1700 block): the derived form reads w_x, m_x, w_x_res, w_x_ag, w_qn_nm,
// all of which are assigned after this point (assignment order is load-bearing for parameter expressions).
```

Edit 2 of 2 (au_pac.mod, inserts the derived assignment after the w_x_ag line; exact current
text re-read this pass at :1699-1700):

```
old_string:
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)

new_string:
w_x_res     = 0.513;    // resource (mining) share of total exports by gross value
w_x_ag      = 0.10;     // F8 (2026-07-04 Stage 5): rural/agriculture share of total exports; ln_x_eq tracks ln_Q_ag at this weight (drought->exports)
// kappa_xq DERIVED (weight-closure 2026-08-02; moved from the trade-coefficient block above for assignment order):
// exact GE fixed point kappa_xq = A/(w_qn_nm - D): A = w_x*m_x*(1-w_x_res-w_x_ag)*beta_x is the permanent eps_wdr
// export-demand VA content (MODEL_HISTORY_AND_FINDINGS.md "Export-capacity into market potential"); D = <D_GE_XQ>
// is the MEASURED induced demand per unit of potential, D = w_qn_nm - |two-point gain| where the gain is the slope
// of the CUMULATIVE gap SUM_{t=0..200} yhat_nm_dem under permanent eps_wdr (the end-of-horizon level is forced to 0
// by theta_dem for ANY kappa_xq and identifies nothing). D is GE-measured: income second-rounds via the
// potential-anchored ib_hat/c_hat targets AND the capital-into-potential loop (ln_QN_nm -> ib_hat -> K -> ln_QN_nm);
// re-measure D whenever m_x/w_qn_nm/w_x_res/w_x_ag or the ib anchor changes. CALIBRATED-DISCLOSED, not an estimate.
kappa_xq = w_x * m_x * (1 - w_x_res - w_x_ag) * beta_x / (w_qn_nm - <D_GE_XQ>);
```

(Fallback variant, if parameter-expression assignment proves fragile under the preprocessor
or the exporter: keep a numeric literal at the SAME relocated position, set to the freshly
solved fixed point, with the identical formula comment plus the literal's input vintage — the
Check-G-visible disclosure is the non-negotiable part, the expression form is the preferred
part.)

**GATES — ALL of the following, in order, before this patch may be applied (in a future,
separately authorised pass; explicitly NOT inside this workflow):**

1. **Register consultation at execution time** — re-read `research/open project issues.md`
   for any new ruling touching `kappa_xq`, the gap identity (§1.-4), or workstream A's
   rescale; the register is authoritative for rulings.
2. **Stress-gate `eps_wdr` row measured BEFORE and AFTER** (workstream B harness), on the
   **CUMULATIVE-gap metric** (§1.5 REVISED arbiter): the before-run establishes the current
   `Σ_{t=0..200} yhat_nm_dem(t)` residual under a permanent `eps_wdr` shock and re-solves
   `<D_GE_XQ>` by the two-point method; the after-run must show that cumulative residual at
   ≈0 and no degradation in any other stress row, **including a reported `eps_gprod` row**
   (`dln_wdr` also carries `eps_gprod`, au_pac.mod:3235, which additionally hits
   `ln_lambdaN_LR` at :2879). Prerequisite: SPEC B exists and pins the `eps_wdr` row as the
   cumulative statistic with stated H (=200) and shock size — **as of this writing no
   workstream-B document exists in this folder, so this gate is not yet executable.**
3. **Full register-§3 gate battery**: all three BK gates (`check_bk_var`, `check_bk`,
   `DYN_FLAGS="-DREGIME=1" check_bk` — run all three, serialised), Tier-3
   `check_tier3_sync.sh` (clean tree), C21 fragility register, `check_gn_residuals`.
4. **Repin**: `repin_irf` (with `AUSPAC_PIN_VINTAGE` set — the vintage back-dating hazard) +
   `derive_nominal_pins`/`derive_supply_pins` + `irf_uncertainty_bands`. Note `kappa_xq` is
   MP-exogenous (zero under `eps_i`, au_pac.mod:1530-1531 comment) so the monetary pins
   should be bit-identical — treat any monetary pin movement as a red flag, not a repin.
5. **Tooling regeneration**: `dynare/aux/comment_inventory.json` pins the declaration text
   `kappa_xq = 0.1125;` at :11594-11599 and must be regenerated with the patch. Run the
   regen explicitly — the pre-commit hook (verified this pass: `core.hooksPath` →
   `.githooks/`, `.githooks/pre-commit` present and executable; checks A-G) has no check
   covering `comment_inventory.json`, so nothing will catch a stale inventory automatically.
   [The math review's claim that "no pre-commit hook is installed in this checkout" was
   re-verified and is WRONG — see MATH REVIEW REVISION H2.]

---

## 3. FEER SWEEP PLAN (design doc only — nothing here is executed or changed in this workflow)

### 3.1 Objective

Resolve, as ONE pre-registered joint decision, the two open defects of the s_gap FEER leg:

1. **The never-swept flag on `alpha_s_nfa = 0.002`** (au_pac.mod:1447, model_facts-confirmed).
   The .mod's own :3161 comment [stated, re-read this pass]: "Nobody selected 0.889; it is
   the quotient of two independently-calibrated numbers, and alpha_s_nfa=0.002 was never
   swept (research/sessions_archive/session_2026-07-27/B_m7_feer.md)." The originally cited provenance
   (`diag_sgap_loop.m`) is documented FALSE — that script sweeps only `alpha_s_pi × kappa_w`
   (B_m7_feer.md:47-52; register §5.21: "alpha_s_nfa = 0.002 has NO ratified provenance").
2. **The 0.889-vs-0.200 pp/pp branch asymmetry, an OPEN QUESTION per au_pac.mod:3161**
   [stated, re-read]: in the PVMODE_iuip==0 branch (REGIME=0) the near-I(1) NFA stock enters
   under `rho_s*s_gap(-1)` (rho_s=0.775, au_pac.mod:1371), giving a long-run level gain
   `alpha_s_nfa/(1-rho_s) = 0.002/0.225 = 0.889 pp of RER per pp of **QUARTERLY** GDP of
   NIIP` (≈ 3.56 pp/pp on an annual-GDP basis); in the PVMODE_iuip==1 branch (REGIME=1/2,
   au_pac.mod:3156) there is no rho_s term, so the gain is `alpha_s_nfa = 0.200 pp per pp of
   QUARTERLY GDP` (≈ 0.800 annual-basis). **Unit class is load-bearing here:** `nfa_gdp`
   accumulates quarterly-GDP-class flows with no `/4` bridge (tb_gap :3197, inc_out_gap
   :3203, accumulator :3205; register §5.39 states this explicitly), and register §5.36's B8
   finding is precisely a 4× quarterly-vs-annual mismatch in a comparator (it moved a t-stat
   from +3.90 to +16.7). Every "pp-of-GDP" in this plan means pp of QUARTERLY GDP unless
   annual is named. (`G_FEER` itself is class-clean — the quarterly/annual factor cancels
   between the flow legs and `1/theta_nfa` — so the 0.8116 below stands either way.) The
   :3161 comment rules the branch asymmetry "an OPEN QUESTION, not a design," and explicitly
   confines the earlier "by design" ratification to the beta_s_tot commodity leg only.

Stakes (M7 material, provenance scout + register §5.21/§4.3, corroborated by the live :3172
comment re-read this pass): the FEER leg delivers **63.31%** of the Q13 commodity-boom RER
appreciation in REGIME=0 and **78.09% / 84.25%** in HYBRID / full-MCE; the reduced-form gain
is `G_FEER = (w_x_res·w_x − φ_fo·w_qn_m)·(1/θ_nfa)·(α_s_nfa/(1−ρ_s))·100 ≈ 0.812 pp/pp`
(register :1534; reproduced here from live values: (0.513·0.25 − 0.7·0.118)·(1/0.05)·
(0.002/0.225)·100 = 0.8116 [computed]) — judged ~7.6× the estimated `theta_rer_com = 0.107`
cointegrating ToT-RER benchmark (B_m7_feer.md:262-263; theta_rer_com ESTIMATED,
`estimate_rer_commodity.m`, au_pac.mod:1408). **Caveat (object mismatch — MATH REVIEW
REVISION M5):** `theta_rer_com` governs the PERMANENT RER trend (`s_bar =
−theta_rer_com*pcom_bar`, au_pac.mod:2513, routed only into the I(1) level targets
`ln_x_eq`/`ln_m_*_eq`/`e_level` — never into `s_gap`), while `G_FEER` and the Q13 share are
a TRANSITORY commodity-gap response; and under a permanent ToT shift the `nfa_bar` re-plumb
(:3220) nets the FEER leg's permanent component to zero by construction. The dimensions are
compatible (both pp-RER per pp-pcom), so 7.6× is a legitimate **order-of-magnitude bound
only** — it cannot be read as "the model's ToT-RER elasticity is 7.6× the estimate." Before
adjudicating on it, name a matched benchmark: an estimated medium-horizon/transitory RER-ToT
response.

### 3.2 Binding register rulings this plan MUST honour (verbatim anchors)

- **§5.36 (CLOSED 2026-07-30, no parameter change):** locus settled as `alpha_s_nfa`, NOT
  `theta_nfa`; the only coherent candidate pair is `(theta_nfa=0.0130, alpha_s_nfa=0.000117)`
  and it is "a two-parameter structural decision, not a digit change"; interim posture is
  "(c) accept the leg as disclosed-and-unidentified, freeze it," with option "(a) re-open
  theta_nfa and alpha_s_nfa jointly as one pre-registered decision" recorded as premature at
  that date. **This plan IS the pre-registration instrument for option (a)** — but the
  register's stated precondition must be rendered exactly (the register is authoritative for
  rulings): §5.36 rules **"(a) is premature until B8's unit class is adjudicated by a
  tracked estimator (not a scratch comparator)."** Therefore **B8 unit-class adjudication by
  a tracked estimator is a BINDING, register-mandated gate on executing this sweep** — not
  merely a prerequisite of the `nfa_reval` ticket (§5.39) — in addition to the principal
  explicitly re-opening the joint decision. Until both, posture (c) stands and no value
  moves. [An earlier draft of this section attributed the tracked-estimator prerequisite
  only to `nfa_reval`; that was a mis-rendering of the ruling — MATH REVIEW REVISION B4.]
- **§5.39 (OPEN):** `nfa_reval = 0.45` (au_pac.mod:1418, "FLAGGED" unit-class question) is a
  THIRD object of the same joint decision; "Do not re-litigate: alpha_s_nfa and theta_nfa are
  not to be changed this pass or considered individually." A dedicated tracked estimator for
  the FX-revaluation channel is the stated prerequisite for adjudicating `nfa_reval`.
- **rho_s absence in the PVMODE_iuip==1 branch stands** (au_pac.mod:3160, RE-MEASURED
  2026-07-30): restoring `rho_s*s_gap(-1)` there fails the committed HYBRID eigenvalue band
  (jumper root 1.087599 → 1.089274 vs band 1.088043) and amplifies the monetary s_gap peak
  3.3-3.5×. **No sweep cell may add rho_s to that branch.**
- **Do-not-touch list:** `kappa_nfa = 0` (consumption/NIIP-wealth leg, CLOSED — CLAUDE.md +
  au_pac.mod:3199-3201); `beta_s_tot = 0.0003` (CLOSED; and per M6, sweeps of the commodity
  leg must sweep the TOTAL, never that leg alone — not this plan's target); the `nfa_bar`
  FEER re-plumb recursion (au_pac.mod:3220, ratified 2026-07-04) is not re-specified here.
- `theta_nfa=0.05` is "CLOSED-BY-OMISSION, not CLOSED-BY-DECISION... NOT on the
  do-not-re-litigate list" (§5.36) — it is legitimately inside the joint sweep.

### 3.3 Design questions the sweep must answer

Q1. Does any `(theta_nfa, alpha_s_nfa)` pair bring the medium-horizon commodity→RER response
into line with the ESTIMATED `theta_rer_com` benchmark while keeping `nfa_gdp` stationary on
an acceptable half-life and all gates green?
Q2. Branch parity: with rho_s off the table in the ==1 branch, the asymmetry has exactly
three admissible resolutions, to be adjudicated on the sweep evidence:
  (i) **accept and disclose** — document 0.889/0.200 as a measured branch property (upgrade
  the :3161 OPEN QUESTION to a ruled disclosure);
  (ii) **rebase for LR-gain parity** — load the ==0 branch with `alpha_s_nfa` and the ==1
  branch with `alpha_s_nfa/(1-rho_s)` (or equivalently define one `alpha_s_nfa_lr` and put
  `alpha_s_nfa_lr*(1-rho_s)` in the ==0 branch), a wiring change needing its own patch spec
  and full battery;
  (iii) **re-specify the channel** (§5.36 option (b)) — the underlying defect is a near-I(1)
  stock loading a stationary gap (the same family as the 2026-06-25 pcom_bar lesson quoted at
  au_pac.mod:3154); e.g. load the FEER term on `Δ(nfa_gdp - nfa_bar)` or on an EC-gap object.
  Out of scope to design here; the sweep only measures whether (i)/(ii) suffice.

### 3.4 Sweep grid and branches

Axes (values, current in **bold**):

- `alpha_s_nfa` ∈ {0, 0.000117, 0.00033, 0.0005, 0.001, **0.002**, 0.004}
  (0.000117 = the B_theta_nfa comparator point estimate ≈1.1e-4 rounded to the register's
  quoted candidate; 0.00033 = its 95% upper bound; 0.004 = one doubling above current for
  gradient sign; 0 = leg-off attribution anchor, matching the §5.21 counterfactual).
- `theta_nfa` ∈ {0.0130, 0.02, **0.05**}
  (0.0130 = data-preferred per §5.36; implied `nfa_gdp` EC half-lives: 53.0q / 34.3q / 13.5q
  [computed, ln0.5/ln(1−θ)] — but see the loop caveat below: these are PARTIAL roots).
- The **coherent pair (0.0130, 0.000117)** is the flagged candidate cell (§5.36); (0.05,
  0.002) is the control cell.

**The system root is set by the loop, not by `theta_nfa` alone (MATH REVIEW REVISION M4).**
`(1−theta_nfa)` is only the PARTIAL root of `nfa_gdp`: `s_gap` reads
`−alpha_s_nfa*(nfa_gdp(-1)−nfa_bar(-1))` (au_pac.mod:3150/:3156) and `nfa_gdp` reads back
`+nfa_reval*100*(s_gap−s_gap(-1))` (:3205) — a direct loop with gain
`−nfa_reval*100*alpha_s_nfa` on Δ`nfa_gdp`, = −0.09 at today's (0.45, 0.002) and doubling to
−0.18 at the grid's `alpha_s_nfa = 0.004`. The analytic half-lives above reproduce exactly
from ln0.5/ln(1−θ) but are partial-equilibrium. **Record a per-cell column: `reval loop gain
= nfa_reval*100*alpha_s_nfa`.** Consequence: `nfa_reval` is not merely an adjudication
object of §5.39 — it multiplies the swept gain, which is a further reason the decision is
three-object.

Branch/regime coverage: full 7×3 grid in REGIME=0 (PVMODE_iuip==0 branch, au_pac.mod:3150);
in REGIME=2 (HYBRID) and REGIME=1 (full-MCE) (==1 branch, au_pac.mod:3156) run the reduced
set {control, leg-off, coherent pair, 95%-UB pair, ±1 grid neighbours of any REGIME=0
winner}. If resolution (ii) is on the table after the first pass, re-run the reduced set with
the parity rebase so the ==1 branch is judged at matched LR gain. **Serialise all runs**
(shared `dynare/au_pac/` build dir — never concurrent).

### 3.5 What decides (moments and gates, per cell)

Recorded per cell:

1. **Analytic `G_FEER`** (register :1534 formula) — bookkeeping column, computed from the
   cell's parameters.
2. **Commodity-boom RER profile** (the M7 symptom): Q13 peak appreciation and the FEER-leg
   share (leg-off differencing, as §5.21 did: control moved −4.2112%@Q13 → −1.4883%@Q7 with
   the leg killed). Benchmark: implied medium-horizon gain vs the ESTIMATED
   `theta_rer_com = 0.107` cointegration (currently ~7.6× over).
3. **`s_gap` unconditional std** (check_moments) vs data — the leg must not de-volatilise or
   destabilise FX. (Caveat: check_moments' MODEL column is non-convergent for
   unit-root-loading series; use the simulated-path std, not the analytic column, for
   anything reading `nfa_gdp`.)
4. **`nfa_gdp` reversion half-life** — measured from the cell's IRF, cross-checked against
   the analytic 13.5q/34.3q/53.0q **with the caveat that these are PARTIAL roots** (§3.4
   loop note); reject cells where `nfa_gdp` is visually non-reverting inside H=200 (the
   BK-invisible-cycle lesson: check spectrum + H=200 component paths, not just eigenvalues).
   **The (theta_nfa=0.0130, alpha_s_nfa=0.004) corner is the designated BK-invisible-cycle
   RISK CELL** — slowest partial EC root (53.0q) combined with the maximum reval loop gain
   (−0.18): give that cell the full spectrum + component-path treatment even if its
   eigenvalues pass.
5. **All three BK gates** — hard reject on any fail; special watch on the HYBRID beta_uip
   jumper-root band given the register §1.-4 ROOT-DISPLACEMENT warning (two adjudicated
   displacements already; a third widening is embargoed pending the mechanism analysis).
6. **Monetary IRF invariance check** — the FEER leg should be near-inert under `eps_i`;
   material movement in the monetary pins flags a wiring error.
7. **C18 fan** (`irf_uncertainty_bands`) — on the adopted candidate only, not per cell.

Adoption additionally requires the full §3 register battery + repin, and lands only as the
joint three-object decision (with the `nfa_reval` adjudication of §5.39 either resolved or
explicitly carried).

### 3.6 Estimation option (preferred over pure sweeping, per coefficient policy)

A **tracked** cointegrating NIIP-RER estimator (upgrading the §5.39-criticised scratch
comparator to a first-class artefact, precedent `estimate_rer_commodity.m`):

- **Spec:** ln real TWI (level) ~ NIIP/GDP + ln_pcom control (the theta_rer_com leg, so the
  NIIP coefficient is not contaminated by the Dutch-disease cointegration) — Engle-Granger
  and DOLS variants; report the implied `alpha_s_nfa`-class loading and its CI, plus the EC
  speed as an independent read on `theta_nfa`.
- **Data (per data policy — ABS for all Australian series, FRED only foreign):** ABS 5302
  (International Investment Position, NIIP) and ABS 5206 (GDP) for `nfa_gdp` — **the
  denominator MUST be QUARTERLY GDP (ABS 5206 quarterly, NOT annualised, NOT 4q-rolling)**,
  matching the model's `nfa_gdp` unit class (quarterly-GDP-class flows with no `/4` bridge:
  au_pac.mod:3197/:3203/:3205; register §5.39). Report the annual-denominator variant as a
  robustness route only — the register already records the resulting `alpha_s_nfa`-class
  target as route-dependent, ~1.1e-4 (quarterly) to 3.8e-5 (annual), a 2.95× spread, so a
  silent denominator choice would predetermine the sweep's verdict. The TWI/RER series per
  the `estimate_rer_commodity.m` precedent; FRED foreign price legs only if the real-TWI
  construction needs them.
- **Companion (prerequisite for the `nfa_reval` third object, §5.39):** the dedicated
  FX-revaluation estimator the register recommends (the scratch side-check was t=+1.46,
  R²=0.044 — "explicitly inconclusive, not a null result").
- **Prior evidence the estimator must confront:** the existing comparator point estimate
  ≈1.1e-4 with 95% UB ≈3.3e-4, against which the committed 0.002 is 18×/6× over
  (B_theta_nfa_vs_alpha_s_nfa.md:21-24, 237-239, 290-291) — i.e. a significant estimate
  already exists and the never-impose rule is currently implicated (provenance scout
  verdict); §5.36's ruling that recalibration is unsafe while `theta_nfa` is mis-set is
  precisely why the decision is joint.

### 3.7 Explicit non-goals

- **Do not touch `kappa_nfa = 0`** (CLOSED consumption/wealth NIIP leg; CLAUDE.md
  do-not-re-litigate list; au_pac.mod:3199-3201 documents it as deliberately off).
- Do not sweep or re-open `beta_s_tot = 0.0003` (CLOSED), `rho_s = 0.775`'s presence/absence
  per branch (2026-07-30 re-measurement stands), `alpha_s_pi`, `alpha_s_uip`,
  `alpha_s_rlong`, or the `nfa_bar` recursion.
- No parameter value changes anywhere in THIS workflow; no single-parameter change EVER for
  `alpha_s_nfa`/`theta_nfa`/`nfa_reval` (§5.36/§5.39 joint-decision rulings).
- No RDP edits here (the owed RDP refresh is register §1.-4's, separately tracked).

### 3.8 Citation index

- `dynare/au_pac.mod:3150, 3156` (s_gap branches, re-read), `:3160-3161` (M6/rho_s
  re-measurement + the OPEN-QUESTION asymmetry ruling, re-read), `:3205` (nfa_gdp law),
  `:3220` (nfa_bar), `:1418/:1424/:1447/:1371` (nfa_reval/theta_nfa/alpha_s_nfa/rho_s
  assignments, model_facts).
- `research/sessions_archive/session_2026-07-27/B_m7_feer.md` — FEER shares 63.31/78.09/84.25%; false
  `diag_sgap_loop.m` provenance; never-swept finding; 7.6× vs theta_rer_com.
- `research/sessions_archive/session_2026-07-30/B_theta_nfa_vs_alpha_s_nfa.md` — comparator 1.1e-4 (UB
  3.3e-4); theta_nfa data-preferred 0.0130; unsafe-to-recalibrate-alone ruling.
- Register `research/open project issues.md` — §4.3/M7 (:1512-1600), §5.21 (:2730), §5.33
  (:3448, +9.2σ comparator WITHDRAWN, FIX-A did not land), §5.36 (:3691), §5.39 (:3957),
  do-not-re-litigate boundary (:4066).

---

## Evidence discipline

Values: all [stated] via model_facts against the FRESH object. Equations: [stated], re-read
from `dynare/au_pac.mod` this pass at the cited lines. §1.3/§1.4/§3.1/§3.5 arithmetic:
[computed] from those stated values. Register quotes: [stated] per the register scout's
line-cited extraction; `kappa_xq`'s absence from the register is [assumed-absent] on that
sweep. The `<D_GE_XQ>` induced-demand offset (formerly `<MU_GE_XQ>`; see MATH REVIEW
REVISION B3) is deliberately unmeasured here — measuring it requires MATLAB runs excluded
from this workflow.

---

## MATH REVIEW REVISION (governs over conflicting text above)

Math review, 2026-08-02, same day as first issue. Four blocking findings and seven minor
findings were adjudicated. The load-bearing corrections have been applied **in place** above
(marked with "MATH REVIEW REVISION" tags); this section is the authoritative record of what
changed and why, and **governs over any conflicting residual text**. Original (superseded)
values are recorded here rather than silently erased.

### B1 (blocking) — §1.3 closure denominator was wrong: six legs, not eight

- **Was:** S = 0.59483024 (six plain legs, imported from the workstream-A fact base §8a),
  factor 0.9801116, m_x_new 0.3369702, kappa_xq* 0.0559209.
- **Is:** the verbatim `dln_Q_nm_dem` (au_pac.mod:3486) has EIGHT growth legs; under a
  uniform shift (which also moves the de-drifted, SS=0 `dln_ib_m`, :2538) the mining-capex
  pair contributes `w_ib*m_ib*(1−w_ib_m) + w_ib*phi_mcapex_dom*w_ib_m`, a net offset of
  `w_ib*w_ib_m*(phi_mcapex_dom−m_ib) = −0.0031858546` (:1721, :1722). True loading
  **L = 0.5916443854**; factor **w_qn_nm/L = 0.9853892210**; **m_x_new = 0.3387846973**;
  **kappa_xq* = 0.0562220**. The old factor does not close — it flips the residual
  (+0.008644 → −0.003122). Exactness holds because `phi_mcapex_dom = (1−omega_m_imp)*m_ib`
  is an expression, so the rescale is homogeneous.
- **Cross-workstream action:** flagged to workstream A in §1.3 — the six-leg sum is the
  wrong closure target for the .mod:1601 "Sum w_i*m_i ~= w_qn_nm" condition; A's factor must
  be 0.9853892210.

### B2 (blocking) — the proposed arbiter was DEGENERATE; replaced by the cumulative gap

- **Was:** "zero end-of-horizon drift residual in `yhat_nm_dem` under a permanent `eps_wdr`
  shock" (§1.5 arbiter; restated as §2 gate 2).
- **Why degenerate:** `eps_wdr` is iid into `dln_wdr` (:3235) ⇒ permanent `ln_wdr` LEVEL
  shift; at the new SS every growth-deviation leg of :3486 is zero and `dln_ib_m = 0`
  (:2538), so with `theta_dem = 0.05` live (:1545/:3486) the end-of-horizon gap is 0 EXACTLY
  for ANY `kappa_xq` — the `<D>` two-point solve would be unidentified. The 2026-06 solve is
  not a counterexample: it PRE-DATES `theta_dem` (MODEL_HISTORY: "`ln_Q_nm_dem` was a FREE
  accumulator (no EC to potential)"), and its kappa=0 residual +0.0463 reproduces the no-EC
  accounting content 0.25×0.379963×0.487 = 0.04626 exactly.
- **Is:** integrating :3486 gives `theta_dem·Σ_t yhat_nm_dem(t) = Σ_t(demand legs) −
  w_qn_nm·Δ∞ ln_QN_nm`, so the arbiter is **`Σ_{t=0..H} yhat_nm_dem(t) = 0` at H = 200**,
  monotone-decreasing in `kappa_xq`, hence a well-posed two-point solve. H and the shock
  size must be pinned in SPEC B (which does not yet exist — see H4).

### B3 (blocking) — the multiplicative `<MU_GE_XQ>` patch form defeated its own purpose

- **Was:** Edit 2 assigned `kappa_xq = <MU_GE_XQ>*w_x*m_x*(1−w_x_res−w_x_ag)*beta_x/w_qn_nm`.
- **Why wrong:** the exact fixed point is `kappa* = A/(w_qn_nm − D)` with
  `A = w_x*m_x*(1−w_x_res−w_x_ag)*beta_x` and D = induced demand per unit of potential; so
  `MU = w_qn_nm/(w_qn_nm−D)` is itself a function of `w_qn_nm`, and a frozen MU silently
  decouples from exactly the input the patch claims to protect. Verified on the 2026-06
  vintage: disclosed gain −0.4115 = −(w_qn_nm−D) with w_qn_nm = 0.6043 ⇒ D = 0.1928;
  kappa* = 0.0462656/0.4115 = 0.11243 ≈ committed 0.1125; MU = 0.6043/0.4115 = 1.4685 ≈ the
  1.4696 ratio quoted in §1.4. On today's inputs the forms differ ~1.7% (MU-form ≈0.0826 vs
  D-form ≈0.0840, both at stale D).
- **Is:** Edit 2 now assigns `kappa_xq = w_x*m_x*(1 − w_x_res − w_x_ag)*beta_x /
  (w_qn_nm − <D_GE_XQ>);` with `D = w_qn_nm − |two-point cumulative-gap gain|` (the B2
  metric), and the comment carries the full measurement definition.

### B4 (blocking) — nfa_gdp unit class and the §5.36 ruling were mis-rendered

- §3.1's "pp-of-GDP" gains are per pp of **QUARTERLY** GDP (`nfa_gdp` accumulates
  quarterly-GDP-class flows with no `/4` bridge — :3197/:3203/:3205; register §5.39): 0.889
  quarterly ≈ 3.56 annual; 0.200 quarterly ≈ 0.800 annual. This is the exact defect class of
  register §5.36's B8 finding (a 4× mismatch that moved a t-stat +3.90 → +16.7). `G_FEER` is
  class-clean (the factor cancels between the flow legs and `1/theta_nfa`); 0.8116 stands.
- §3.6 now MANDATES the quarterly-GDP denominator (ABS 5206 quarterly, not annualised, not
  4q-rolling), with the annual route as robustness only (register-recorded route dependence:
  ~1.1e-4 quarterly vs 3.8e-5 annual, 2.95× spread).
- §3.2 originally rendered §5.36's option-(a) precondition as "requires the principal
  explicitly re-opening the joint decision" and attached the tracked-estimator prerequisite
  only to `nfa_reval`. The register (authoritative for rulings) says **"(a) is premature
  until B8's unit class is adjudicated by a tracked estimator (not a scratch comparator)"**
  — B8 adjudication is now stated in §3.2 as a binding, register-mandated gate on the sweep
  itself.

### M1-M7 (minor) — dispositions

- **M1 (capital loop):** §1.5 gained item 5 — `kappa_xq` → potential (:2584 reads
  `alpha_nm*dln_k_nm`; :2672 reads `ln_K_nm`) → `ib_hat` (anchored on `ln_QN_nm_cyc`, :2238)
  → K → potential is a second amplification loop, distinct from the demand second-rounds; it
  is inside measured D and is why D re-measurement is mandatory whenever the ib anchor moves
  (it did, 2026-08-01). The prior narrative attributing the whole 1.47× to demand is
  corrected.
- **M2 (marginal vs average VA content):** §1.4 gained a third wedge candidate — the demand
  leg loads the AVERAGE `m_x = 0.343808` (:1606) while an `eps_wdr` increment is purely
  non-resource/non-ag with content `m_xnr = 0.533312` (:1607, declared/assigned but
  referenced by NO equation); first round on `m_xnr` = 0.08850, close to the committed
  0.1125. `m_xnr` is live-but-unreferenced — dead-name check recommended.
- **M3 (adding-up traps verified safe):** recorded as new §1.6 — `Σ_d o_d_k = m_k` and the
  `yhat_sat_sum_rep == 0` trap survive any uniform m_i rescale by construction
  (:1618/:1621-1624/:3514/:3516/:3518/:3526); `phi_mcapex_dom < m_ib` preserved (:1721);
  `g_qnm` → `g_y` exact (:1751, w_qn_* sum to 1). Two caveats: the rescale lands entirely in
  the svc division (disclose), and the .mod:1601 "re-pin w_qn_nm" branch must NOT be taken
  (breaks the sum-to-1 partition).
- **M4 (reval loop):** §3.4 now states `(1−theta_nfa)` is only the PARTIAL root; the
  `s_gap`↔`nfa_gdp` loop (:3150/:3156 ↔ :3205) has gain `−nfa_reval*100*alpha_s_nfa` (−0.09
  today, −0.18 at grid max), a per-cell "reval loop gain" column is mandated, and §3.5 item
  4 designates (0.0130, 0.004) as the BK-invisible-cycle risk cell.
- **M5 (7.6× benchmark object mismatch):** §3.1 now carries the transitory-vs-permanent
  caveat — `theta_rer_com` prices the PERMANENT trend (s_bar, :2513, never into `s_gap`);
  the `nfa_bar` re-plumb (:3220) nets the FEER leg's permanent component to zero; 7.6× is an
  order-of-magnitude bound only, and a matched transitory benchmark must be named.
- **M6 = H-items below.**
- **M7 (verified-correct list):** promoted to the appendix below.

### H1-H4 (housekeeping)

- **H1 — header re-stamped:** the original `repo-head: fd87bb6` is a pre-history-rewrite SHA
  (`git cat-file -t fd87bb6` → fatal; it survives only inside `model_object.json`'s stale
  exporter stamp, which `model_facts --check` echoes). Live head at revision time:
  **522789a5**. `mod_sha1 19426a2…` is FRESH, so every VALUE in this spec remains sound.
- **H2 — comment_inventory:** `dynare/aux/comment_inventory.json:11594-11599` pins
  `decl_text 'kappa_xq = 0.1125;'` and must be regenerated with the patch — added as §2 gate
  5. NOTE: the review's claim that "no pre-commit hook is installed in this checkout" was
  re-verified during this revision and is **WRONG** — `core.hooksPath` →
  `/Users/davidstephan/Documents/AUSPAC/.githooks` and `.githooks/pre-commit` (checks A-G)
  is present and executable. The operative point stands for a different reason: no hook
  check covers `comment_inventory.json`, so the regen must be explicit.
- **H3 — eps_gprod coverage:** `kappa_xq` is zero under every shock EXCEPT `eps_wdr` AND
  `eps_gprod` (`dln_wdr = g_world + eps_wdr + eps_gprod`, :3235; `eps_gprod` also hits
  `ln_lambdaN_LR`, :2879). The spec previously never named `eps_gprod`; §2 gate 2 now
  requires its row reported (by linearity the `eps_wdr` calibration closes the wdr
  component, but the row must be shown).
- **H4 — SPEC B absent:** `research/model_build/accounting_identities/weight_closure_2026-08-02/` contains only this document;
  no workstream-B spec exists, yet §1.5 and §2 gate 2 depend on its `eps_wdr` row. Gate 2 is
  therefore NOT EXECUTABLE until SPEC B exists and pins that row as the CUMULATIVE metric
  (B2) with stated H and shock size.

### Appendix — independently re-verified in the math review (do not re-derive)

Recorded so the next reviewer does not repeat the derivations:

- §1.2's first-round condition `kappa_xq = w_x*m_x*(1−w_x_res−w_x_ag)*beta_x/w_qn_nm` is
  structurally right and class-invariant (both sides are loadings per unit of `ln_wdr`; the
  percent/fraction question cancels). `Δln_x = (1−w_x_res−w_x_ag)*beta_x = 0.387` follows
  from `ln_x_eq` (:3265) plus `dln_x`'s EC to it (:3271).
- All original spec arithmetic reproduces: 0.0559209 (on its own wrong denominator),
  0.0570556, 0.076553, 1.46957, 0.0821797, G_FEER 0.811556, half-lives 52.97/34.31/13.51q.
- `kappa_xq`'s only readers are :2584 and :2672 (declaration :621, assignment :1532);
  nothing between :1532 and :1700 reads it; no `@#if` gating in :1520-1710 — the
  assignment-order relocation (§2 Edit 1/Edit 2) is safe. Both patch old_strings match
  byte-exactly and uniquely (count 1 each, verified pre-revision; Edit 2's new_string
  changed in this revision, its old_string did not). Parameter EXPRESSIONS are established
  .mod precedent (:1618, :1621-1624, :1721, :1751).
- The register contains ZERO occurrences of `kappa_xq` — independently confirms §2's
  [assumed-absent] claim.
- §3.1's 0.889/0.200 pp/pp magnitudes are correct *given* the quarterly-GDP class (B4);
  `nfa_gdp` is pp-class and `s_gap` fraction-class per :3197/:3205/:2836.
- Never-impose rule: Branch B overwrites no estimate — `kappa_xq`'s formula inputs are all
  imposed/calibrated (`beta_x` imposed :1529; `w_x_res`/`w_x_ag` calibrated; `m_x` an I-O
  bridge coefficient whose re-derivation the .mod:1601 comment explicitly sanctions) — so §2
  is clean on that doctrine, and §3 correctly refuses to impose against the `alpha_s_nfa`
  comparator.

**Evidence discipline for this section:** B1/B3 arithmetic [computed] from model_facts
values; B2's degeneracy argument [stated] from the verbatim equations at
au_pac.mod:3235/:3486/:3498/:2538/:1545; B4/M4/M5 register quotes [stated] per the register
scout's line-cited extraction (§5.36 :3691, §5.39 :3957); H1/H2 verified live this revision
(`git rev-parse`, `git config --get core.hooksPath`, `ls .githooks/pre-commit`); M2's
`m_xnr`-unreferenced claim and H3's `eps_gprod` routing [stated] per the math review's .mod
re-read (not independently re-greped this revision beyond the cited lines).

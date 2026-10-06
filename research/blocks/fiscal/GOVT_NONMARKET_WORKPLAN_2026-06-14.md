# Government → Non-Market: Fix Workplan (next session)

**Two issues found in the 2026-06-14 nmk audit; this plan fixes them.** Self-contained: a fresh
session starting from this doc + the listed memories can execute it end to end.

- **Fix A (PRIORITY, concrete bug):** government CONSUMPTION (GFCE) over-attributes to non-market VA —
  `w_nm_g=0.886` is wrong (it makes a G dollar's market+non-market VA content exceed 1), so a 1% G rise
  over-drives non-market VA by ~1.15× (should be ~0.6×). Has a clean model-internal calibration anchor.
- **Fix B (scoping + design decision):** government INVESTMENT (public GFCF) is not modelled at all — no
  public capital stock, no public-investment → public-services-capacity channel.

Coefficient policy (memory `project_overview`): IMPOSE theory targets, ESTIMATE speeds, calibrate only
where unidentified, disclose any calibration. Gates: `check_bk_var.m` (REGIME=0) + `check_bk.m` (REGIME=2),
`check_identities.m` (VA identity + per-shock GDP-E), commit-on-PASS (branch off main; don't push).

---

## THE DIAGNOSIS (verified 2026-06-14)

### Fix A — the w_nm_g over-attribution (the smoking gun)

`data/io_bridge_coefficients.csv`:
```
m_g    = 0.303879   "market VA content per $ of government spend (I-O B-matrix)"
w_nm_g = 0.886118   "VA content per $ of government spend - ROUTE TO NON-MARKET branch"
```
**`m_g + w_nm_g = 1.19 > 1`** — impossible for VA contents (VA + import + tax content = 1 per $ of final
demand). So `w_nm_g=0.886` is NOT the non-market VA content; it is the own-production *expenditure* share of
GFCE (the share of GFCE that is government own-production rather than social-transfers-in-kind), which
includes intermediate inputs that are NOT non-market VA. Routing the full own-production expenditure to
non-market VA double-counts those inputs.

Downstream in `au_pac.mod`:
- `theta_g_nmk = w_nm_g * w_g / w_qn_nmk` (`:1528`) = `0.886*0.24/0.1849 = 1.150`.
- `dln_y_star_nmk = g_y + theta_g_nmk*(dln_g-g_g) + nmk_trend + eps_y_nmk` (`:~2384`) — G drives nmk POTENTIAL.
- `ln_QN_g = ln_QN_g(-1) + w_qn_nmk*theta_g_nmk*(dln_g-g_g)` (`:~2390`) — the own-production slice, netted out
  of `c_hat` (`:1912`, "ln_QN - ln_QN_g") so tax-funded provision isn't private income.

**Symptoms (verified):** a 1% G rise raises realised nmk output `ln_Q_nmk` by **1.15× at every horizon**; the
GDP-P contribution `w_nm_g*w_g = 0.2127` **exceeds the entire nmk weight `w_qn_nmk = 0.1849`** (own-production
can't exceed the whole O/P/Q industry, which also contains *private* health/education). And per-shock:
**`eps_g` GDP-P `+0.052` vs GDP-E `+0.033`** (sd_gap `-0.052`) — the production side OVER-counts G, exactly
the over-attribution signature (GDP-E counts G at its true contribution).

**Correct value:** the non-market VA content of G should satisfy `m_g + w_nm_g + import/tax content = 1`, i.e.
`w_nm_g ≈ 1 − 0.304 − (~0.17 import) − (~0.03 mining) ≈ 0.49`. Then `w_nm_g*w_g ≈ 0.117 ≤ w_qn_nmk` (the
public part of nmk VA — consistent), and `theta_g_nmk ≈ 0.63` (nmk grows ~0.63× G, not 1.15×).

### Fix B — public investment (GFCF) not modelled

`au_pac.mod` has NO public-capital state (verified: no `ln_K_g`/`ib_g`; the only investment is private
business `w_ib=0.13` + dwellings `w_ih=0.06`). The expenditure weights sum to exactly 1.0
(`C+Ib+Ih+G+X−M=1`) with no separate public-GFCF term, so public GFCF (~5–6% of GDP — schools, hospitals,
infrastructure) is implicitly lumped into `w_g`'s weight (dynamics following GFCE via `dln_g`) and/or into
private investment. There is **no public-investment → public-capital → public-services-capacity channel** —
the earlier roadmap's open item (`project_industry_blocks_roadmap`: "optional reporting-only public-capital
PIM accumulator off the public-investment slice of G").

---

## FIX A — re-derive w_nm_g (PRIORITY)

### A.0 — re-confirm the starting point
Run an `eps_g` IRF (REGIME=0): confirm `ln_Q_nmk ≈ 1.15·G_level` and `eps_g` GDP-P `+0.052` vs GDP-E `+0.033`
(use the `diag_g.m` pattern from this session, or `check_identities.m` per-shock). Record as the baseline.

### A.1 — re-derive the coefficient from the I-O (the substantive step)
Recompute the **non-market VALUE-ADDED content of government final demand** from the ABS Input-Output tables
(ABS 5209, the same source as `data/io_bridge_coefficients.csv`; find/rerun the build script that produced
that file — grep `io_bridge` / the B-matrix `B=V_hat(I-A)^-1` construction). The target object is the
NON-MARKET (O/P/Q public own-production) VA induced per $ of GFCE, NOT the own-production expenditure share.
**Hard constraint:** `m_g + w_nm_g_new + (import+tax+mining content) = 1` exactly; and `w_nm_g_new*w_g ≤`
the public share of `w_qn_nmk` (the government own-production VA cannot exceed the public part of the O/P/Q
industries — cross-check against ABS 5204/5206 general-government GVA ≈ 0.10–0.12 of GDP).
- If the I-O re-derivation is blocked (data/build), use the **model-internal calibration anchor**: set
  `w_nm_g` so that the `eps_g` GDP-P matches GDP-E (the sd_gap under `eps_g` → ~0). That directly removes the
  over-count and is a clean target. Disclose as calibrated-to-reconciliation.

### A.2 — wire it (small)
- Update `w_nm_g` (`au_pac.mod:1527`) AND `data/io_bridge_coefficients.csv` (keep them synced — there is a
  comment-trap at `:1295` about this for the m_i; add one for w_nm_g if missing).
- `theta_g_nmk` (`:1528`) auto-updates (it's `w_nm_g*w_g/w_qn_nmk`); `ln_QN_g` auto-updates (uses
  `theta_g_nmk`). So the netting stays consistent — NO extra edit.
- The 3-weight reconciliation (`:~3141-3143`): `(1-w_nm_g)*w_g` (the market-input slice in `yhat_dom`) rises
  as `w_nm_g` falls. NB `yhat_dom` is belief/report-only post-F2-flip; the LIVE market response to G uses
  `m_g*w_g` (UNCHANGED), so the live market-demand response to G is unaffected. Update the 3-weight comment.

### A.3 — verify (commit-on-PASS)
- `check_identities.m`: VA identity exact (1e-13); **`eps_g` sd_gap → ~0** (GDP-P now ≈ GDP-E — the headline
  win); per-shock table sane.
- `eps_g` IRF: `ln_Q_nmk ≈ 0.6·G_level` (not 1.15); fiscal `yhat_au` IRF sane.
- `check_bk_var` + `check_bk`: both PASS. NB the MONETARY IRF will shift SLIGHTLY (G is procyclical via
  `phi_g`, so nmk-via-G responds to MP; less `theta_g_nmk` → marginally shallower monetary IRF — current
  production trough −0.3447%@Q10, expect a few bp). Report the new monetary number; user-ratify the headline.
- `check_moments.m`: ratios O(1) (the nmk/aggregate moment should hold or improve).

---

## FIX B — public investment → non-market (scoping + design)

### B.0 — establish where public GFCF currently lives (data reconciliation, NO model change)
Reconcile the expenditure weights against ABS national-accounts shares: GFCE share, **public GFCF share**
(`data/abs_5204_gfcf_by_industry.xlsx` — already in repo; general-government / public-corporations GFCF),
private business-investment share, private dwellings share. Determine whether `w_g=0.24` is GFCE-only or
GFCE+GFCF, and whether public GFCF is double-counted/missing/in `w_ib`. Document the finding — it dictates B1.

### B.1 — design decision (USER-GATED)
Two options (pick per the B.0 finding + appetite):
- **(b-min) Reporting-only public-capital PIM.** Add `ln_K_g` = perpetual-inventory accumulator off the
  public-investment slice of G (or a new `eps_ig` public-investment shock), feeding NOTHING live — purely to
  make public capital deepening visible for scenarios. Bit-identical live IRFs. Low risk. Mirrors the
  dwellings `ln_K_dw` reporting leaf. NO FOC (output-at-cost forbids a user-cost optimisation — no AU/PEER-A
  reference carries a public user-cost FOC; `project_industry_identity_audit_2026_06_14` gap row [2]).
- **(b-full) Public-capital → nmk-potential channel.** Route public GFCF → `ln_K_g` → a public-capacity term
  in `dln_y_star_nmk` (mirrors mining capital → capacity `kappa_qk_m`, but at-cost: capacity ∝ public capital
  stock, no profit-max). Makes public infrastructure raise public-services potential over time. Changes the
  fiscal IRF's persistence; calibrate the public capital elasticity from ABS 5204 net-capital-stock + GVA.

### B.2 — implement + verify
Per the choice: new var(s) `ln_K_g`(/`dln_k_g`), SS=0, the PIM law (`delta_k_g` public depreciation), and
(b-full only) the `dln_y_star_nmk` capacity term + a calibrated elasticity. Add the public-GFCF series to the
data pipeline + an estimator under `data/pac_blocks/` (registered in `run_port_regression`). Gates: both BK
gates PASS; (b-min) bit-identical live; (b-full) fiscal IRF sane + `eps_g` reconciliation holds; identity exact.

---

## RISKS & NOTES
1. **Fix A changes the fiscal multiplier and (slightly) the monetary headline** — it removes a real
   over-count, so it's a correction, but it moves a validated number; user-ratify.
2. **`w_nm_g` / `io_bridge_coefficients.csv` must stay synced** with `au_pac.mod` (comment-trap).
3. **Fix B-full changes the fiscal IRF persistence** (public capital is slow); B-min is bit-identical.
4. **`eps_g` GDP-E/GDP-P reconciliation is the clean anchor for A** (target sd_gap→0); use it whether or not
   the I-O re-derivation is available.
5. Belief companion `b_yhat_nmk_gap` stays acyclical (no h_pac regen needed — b_HtM precedent).

## RESUME POINTER
- **This plan:** `GOVT_NONMARKET_WORKPLAN_2026-06-14.md`.
- **Code:** `au_pac.mod` — `w_nm_g` :1527, `theta_g_nmk` :1528, `dln_y_star_nmk` :~2384, `ln_QN_g` :~2390,
  `c_hat` netting :1912, `dln_g` :~3117, m_g :1312, w_g :1300, w_qn_nmk :1324, 3-weight comment :~3141-3143.
- **Data:** `data/io_bridge_coefficients.csv` (w_nm_g/m_g; re-derive), `data/abs_5204_gfcf_by_industry.xlsx`
  (public GFCF), ABS 5209 I-O (the B-matrix), ABS 5204/5206 general-government GVA.
- **Gates:** `dynare/check_bk_var.m`, `check_bk.m`, `check_identities.m`, `check_moments.m`; headless toolchain
  in memory `reference_bk_verify_toolchain`.
- **Memories:** `project_nmk_audit_intl_education` (the audit + the two nmk channels just added),
  `project_industry_identity_audit_2026_06_14` (the GDP-E reconciliation machinery; gap row [2] = public
  capital), `project_industry_blocks_roadmap` (the public-capital PIM item), `project_overview` (coefficient
  policy). **Recommended entry:** Fix A (concrete, high-value, clean anchor) → Fix B (scoping → user-gated design).

# AUSPAC Audit — Industry Splits + GDP Identities (2026-06-14)

Two-part full audit requested after the many recent changes (F2 flip, inventories re-add, wealth
channel, expectations refactor, coupling-rescale). **Part A:** how the industry splits (mining,
non-market, dwellings) are treated vs the non-mining-market (`nm`) reference, with an improvement
plan. **Part B:** verify GDP = sum of VAs = sum of expenditure.

Method: 20-agent workflow (parallel deep-map of 4 industry blocks + 2 identity threads → compare →
adversarial verify; 9 confirmed / 2 partial / 1 refuted) **plus** an inline numerical check
(`dynare/check_identities.m`, stochastic sim + per-shock IRFs on the production VAR). Every claim
below was checked against live `dynare/au_pac.mod`.

---

## HEADLINE VERDICTS

1. **Industry splits — the four-sector asymmetry is deliberate and defensible; do essentially nothing.**
   `nm` is the full-CES / user-cost-FOC reference; mining / non-market / dwellings are reduced-form
   *by design* where AU data and national accounting forbid the richer treatment. Almost every
   simplification is JUSTIFIED and was already validated vs peer AU models / DSGE-AUS, and most
   improvable items were closed across Tiers 0–2. **Only 3 genuinely open items remain, all narrow.**

2. **GDP = sum of VAs — holds EXACTLY** (machine precision, by construction). Untouched by every
   recent change.

3. **GDP-P = GDP-E (production vs expenditure) — restructured, NOT broken.** Post-F2-flip the live
   headline `yhat_au` is a production/demand HYBRID, not a literal C+I+G+X−M identity; the pure
   expenditure accumulator (`yhat_E`) was demoted to report-only and now diverges from `yhat_au`.
   This is **internally consistent and has zero live-model impact** (report-only, no feedback), but
   it is an **interpretive trap**: `sd_gap` is no longer a clean statistical discrepancy and
   `yhat_au` is no longer the expenditure identity. No correctness bug to fix — only seams to guard.

---

## PART A — INDUSTRY-SPLIT AUDIT

### A.1 Comparison vs the `nm` reference

| Sector | Production | Investment | Employment | Pricing | Est-vs-Calib |
|---|---|---|---|---|---|
| **nm** (ref, w=0.604) | Reduced-form CES growth-accounting accumulator (`dln_y_star_nm`, α_nm=0.35 calib) + F2 export-capacity κ_xq | **User-cost FOC PAC** (target `ib_hat = ln_QN_nm − σ_nm·rKB_hat`, inverted-MPK; rKB_hat carries i_gap+CIT). PAC restriction REJECTED on AU (R²=0.185) → SR speeds wp1044-MARTIN calibrated | **Forward PAC** to CES labour FOC `n_hat` (unit LR elasticity imposed); ECM speeds estimated (b0_n=0.48, t=12.8, R²=0.86) | **CES dual-cost ECM** (γ_ulc/γ_uck = CES MC weights, σ_nm=0.545; θ_rer EC) | MIXED — the full-FOC reference |
| **m** (w=0.118) | One-factor decreasing-returns capacity ratchet (κ_qk_m=0.51 on K time-to-build; labour output-derived) — MPL=w/p FOC tested & BLOCKED | Quasi-rent cash-flow ECM (target (1−s_rent_m)·pcom_gap; rate channel σ_ibm=0, t=0.92 wrong-signed). Level-EC significant (a3=−0.141, t=−2.9) | Output-derived + NEMIN accelerator (n_q_m=0.24, a3_nem=0.176 t=6.0) | World-price-taker pass-through (α_pQm=1.22 t=20.9; rho_pQm=0.22), est. R²=.82 | MIXED, mostly estimated |
| **nmk** (w=0.185) | Reduced-form trend accumulator (G own-production θ_g_nmk + NDIS AR) — output-at-cost | **ABSENT** — no ib_nmk/K_nmk/FOC; public GFCF folds into G via potential | PEER-A HUC Leontief (n_q_nmk=0.254 t=2.93 + trend top-up) | FR-BDF Eq92 cost-plus pi_g (wage-share 0.54, no capital leg); live in pQ_level | MIXED — behavioural est., price/identities imposed |
| **dw** (w=0.093) | Single-factor "Production-of-Rent" ratchet (κ_qh=0.95 t=6.7 on K_dw only) — VA ∝ dwelling stock | No own FOC; capital = calibrated PIM mapping of host `dln_ih` PAC (itself estimated: Tobin-Q, c_eg) | **NONE** (ownership-of-dwellings employs ~no one — structurally correct) | Rent deflator AR(1) + wage pass-through (est.); `hd_gap` demand term tested & REJECTED | MIXED — live legs estimated |

### A.2 Verdict: the asymmetry is justified

The reduced-form treatments are not laziness — they are forced by data identification and
national-accounting structure, and each was checked against peer AU models / DSGE-AUS:

- **Mining** is a capital-intensive, capacity-constrained classical sector. A full K–L CES is
  unidentified (MPL=w/p FOC wrong-signed on the single 2003-12 boom); κ_qk_m=0.51 sits between
  DSGE-AUS (0.3) and PEER-A. Rate-insensitive capex (σ_ibm=0) matches DSGE-AUS Φ_z=20.
- **Non-market** output is **measured at cost** in the national accounts — there is no market price
  or profit-max FOC to recover a production function. PEER-A itself uses HUC/Leontief. No reference
  model carries a public wage Phillips or a public user-cost FOC.
- **Dwellings** (ownership-of-dwellings) is a near-zero-labour capital-services sector; rent = yield
  on dwelling capital (PEER-A Production-of-Rent, κ_qh≈1 validates it). K–L CES is inapplicable.

### A.3 ⛔ Tested-and-rejected — do NOT re-propose

These plausible-sounding enrichments were already tried and rejected on AU data:
- User-cost **rate channel in mining capex** (L1; σ_ibm=0, t=0.92 wrong-signed; = DSGE-AUS Φ_z=20).
- **psi_qm>0** on commodity price (spurious +4% GDP).
- **MPL=w/p labour FOC** for mining / non-market (blocked on the single 2003 boom).
- Free-estimated **mining fixed factor** (L3).
- **lambda_toti** household ToT income channel; **fiscal recycling** into G.
- **psi_dw** house-price forcing of dwelling VA (Q200 non-reversion hazard); **phi_rd / psi_hd**
  dwelling demand-pressure legs (wrong-signed).
- **Full belief regen** (amplifies the monetary IRF to −1.405%).

### A.4 Improvement plan — 3 open items (all narrow)

| # | Item | Pri | What | Gating |
|---|---|---|---|---|
| **1** | **Estimate the commodity-income absorption** `kappa_mqc=5.5`, `rho_abs=0.90` | **MED** | These are GE-fixed-point/shape-**tuned**, and they sit directly on the **+0.72% commodity headline** — the one genuinely soft parameter carrying a headline number. Regress de-drifted market final-demand growth on smoothed mining-capacity/GOS (matched accumulator, fraction-class) to recover them. | ABS 5204 GOS pull; bundle any belief-touching part into a regen batch (Tier-2 discipline). **The binding model-quality item.** |
| **2** | **Estimate the mining rent share** `s_rent_m=0.50` | LOW | Currently calibrated from ABS 5204/PEER-B ranges with a standing in-code TODO (:1340). **IRF-invariant** (theta_ibm_cf is an exact reparameterization through it) — tightens the cash-flow-elasticity interpretation + rent-share scenario lever only. | ABS 5204 mining GOS decomposition download. |
| **3** | **Optional reporting-only public-capital PIM** for nmk | LOW | Public GFCF (infrastructure) is real, lumpy, has no sector stock — enters only as G. A reporting-only PIM accumulator off the public-investment slice of G would make public capital deepening visible for scenarios. **No FOC** (output-at-cost forbids it). | None (in-model). Bounded to a reporting accumulator. |

Two carried-over **`nm`-reference** seams (not sector-split issues), documented and deferred:
the `ib_hat` audit-#5 aggregate loading, and the `rKB_hat` ~25% user-cost-channel scale.

**Recommendation:** do nothing on the reduced-form sectors except items 1–2 when ABS 5204 GOS data
is pulled. The split is at the AU-identification frontier.

---

## PART B — GDP IDENTITY VERIFICATION

### B.1 Numerical results (`dynare/check_identities.m`, REGIME=0)

```
(4) VA weights w_qn = [0.1180 0.6043 0.1849 0.0928]  sum = 1.000000   ✓
    Expend C+Ib+Ih+G+X-M = 1.000000                                   ✓
    Market-VA closure sum(w_i*m_i) = 0.604184 vs w_qn_nm = 0.604300   (−0.000116, immaterial)
(1) max|ln_QN_recon - ln_QN|              = 4.6e-13   ✓  (GDP = sum of VAs, EXACT)
(2) max|ln_Q - (ln_QN + yhat_au)|         = 4.0e-15   ✓
(3) max|yhat_au - Σ(sector gaps + iv)|    = 2.2e-16   ✓
(5) std(yhat_au)=3.93  std(yhat_E)=40.57  corr(yhat_au,yhat_E)=0.34   ⚠ E and P diverge
```

Per-shock production (`yhat_au`) vs expenditure (`yhat_E`) peaks (×100 %, 1-std):

| shock | yhat_au (P) | yhat_E (E) | note |
|---|---|---|---|
| commodity `eps_pcom` | +0.47 | **+3.15** | E 6.6× P |
| foreign demand `eps_q_us` | +0.11 | +0.79 | E 7× P |
| monetary `eps_i` | −0.15 | −0.33 | E 2.2× P |
| domestic demand `eps_q` | +0.31 | +0.04 | P ≫ E |
| inventories `eps_iv` | +0.46 | +0.43 | ✓ aligned |

### B.2 GDP = sum of VAs — EXACT

`ln_QN_recon` (:2463 = Σ w_qn_i·ln_QN_i) **== `ln_QN`** (:2227) to machine precision, algebraically
and at runtime, because each sector accumulator integrates the same `dln_y_star_i` increments and the
VA weights sum to **exactly 1.0**. **Every recent change (F2 flip, iv re-add, expectations refactor,
coupling-rescale, wealth channel) acts only on the demand-side `yhat_au` gap and the belief VARs —
none writes any `ln_QN_*` potential — so this identity is untouched.**

⚠ Caveat (already in code, :2316-2317): `ln_QN_recon` is a **consistency** check (cancels by
identical weights regardless of `dln_y_star_i` contents), **NOT a validity** check — it cannot catch
a wrong-signed sector-potential edit (it was blind to the pre-FIX-#4 mining-capital sign bug).

### B.3 GDP-P = GDP-E — restructured by the F2 flip (interpretive, not a bug)

The live headline `yhat_au` (:2056) is **not** the expenditure sum; it is a hybrid:
```
yhat_au = w_qn_m·q_m_gap + yhat_nm_resid + w_qn_nmk·yhat_nmk_gap + w_qn_dw·yhat_dw_gap + iv_gap
```
— supply/utilisation gaps for mining/non-market/dwellings (w_qn-weighted, sum 1.0), the non-mining
market enters as `yhat_nm_resid` (a final-demand VA residual at I-O content weights m_i·w_i, **no
import leg**, imports netted inside m_i<1), plus an additive **inventories LEVEL**. The pure
expenditure identity `yhat_dom`/`yhat_E` (full C+I+G+X−M with the −w_m leg + telescoped stockbuilding)
was **demoted by the flip to belief/report-only**. So "did C+I+G+X−M survive as `yhat`?" → **only in
the demoted belief/report path, not the headline.**

This is internally consistent: all legs de-drift to SS=0, the closure Σ m_i·w_i=0.6042 ≈ w_qn_nm, the
govt 3-weight routing completes across gap+potential, inventories add without double-count (verified
`iv_gap` is in exactly two live equations; the live one reads the iv-free `yhat_nm_resid`).

### B.4 Wedges (all report-only / immaterial / documented)

| Wedge | Line | Status |
|---|---|---|
| `ln_QN_recon` vs `ln_QN` | :2463/:2227 | ~1e-13, EXACT by construction |
| Mining-capital double-count (FIX-#4) | :2321 | permanent leak = 0 (unit DC gain); tiny δ_k transient → 0 |
| Coupling /100 ×100 class-mixing | :2352/:2367 | contained in the parallel `ln_Q_m` reporting branch; never touches `ln_QN_recon` |
| **`sd_gap` = yhat_E − yhat_au** | :3131 | ⚠ NOT a clean statistical discrepancy — conflates weight-base, import netting, inventory netting, persistence, AND the true wedge. Report-only, no feedback. Code caveat at :3126-3130. |
| Inventories on a unit-weight base | :2056/:3120 | correct (GDP = final sales + stockbuilding); iv is a GDP-rate, implicit weight 1, no double-count |
| F2 closure Σ m_i·w_i vs w_qn_nm | :1295 | −0.000116, immaterial; **comment-trap added 2026-06-14** |
| Govt 3-weight routing (0.0273/0.0729/0.24) | :3094-3098 | reconciled across gap+potential; existing comment-trap (~2.67× apart) |

**`ln_Q` cross-class concern — REFUTED.** An agent claimed `ln_Q=ln_QN+yhat_au` mixes a
percent-class `ln_QN` (SS=0.75) with a fraction-class gap. The skeptic refuted it: `ln_QN` is
**de-drifted** (Fix-C, SS=0), and `ln_Q` is **report-only** (read by nothing live). The identity
holds definitionally; not an issue.

### B.5 Interpretive guards (the only B-side actions)

There is **no identity break to fix** — only seams to guard against future edits:
1. **`sd_gap`**: do NOT quote as "the statistical discrepancy" (code already says so, :3126-3130).
2. **`yhat_au`**: do NOT describe as C+I+G+X−M in the paper (it is the hybrid post-flip).
3. **F2 closure**: keep Σ m_i·w_i synced to w_qn_nm if io_bridge is re-estimated — **trap added**.
4. **Inventories**: if a future edit un-does the flip (routes headline back through `yhat_dom`),
   remove one `iv` form to avoid double-count (existing note :3116-3118).

---

## ACTIONS TAKEN (this audit)

- Added `dynare/check_identities.m` — a reusable numerical identity gate (definitional residuals +
  weight closures + per-shock E-vs-P wedge). All by-construction identities PASS (< 1e-8).
- Strengthened the F2 market-VA closure into an explicit **comment-trap** (`au_pac.mod:1295`).
- This report.

**Model code is otherwise UNCHANGED** (the comment-trap is bit-identical). No fix is required:
the production identity is exact and the expenditure restructuring is internally consistent and
report-only. The improvement plan (Part A.4 items 1–3) is **data-gated and user-decision**, not
done here.

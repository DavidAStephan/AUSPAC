# ROW IG0 — the discrepancy account, the wall-in-waiting and the leak report (register §1.-529). Instrument; no behaviour change.
<!-- written 2026-09-23 BEFORE the build; model of record consumption_joint.mod md5 1b33f84ecf77 (W1 touches no model file) -->

## ⛔ A finding that changes the numbers in P-7 (not its principle)
P-7 (§1.-527) states the invariant as `GDP(E) − ΣGVA − Σⱼ tax_j·D_j ≡ 0` and quotes `tax_c` 0.0136, `tax_x` 0.0104 …. **Those rows cannot satisfy
it.** MEASURED from `data/build_io_bridge.m` and ABS 5209 2021-22:
- every column of the bridge sums to one at BASIC prices: consumption's five VA contents 0.7709 + imports 0.2155 + `tax_c` 0.0136 = 1.0000.
  So `tax_j` is the net product tax paid on INTERMEDIATE inputs in the chain behind $1 of basic-price demand — Table 5's intermediate P3,
  34,128 AUD m. The builder's own row says so: "tax wedge … (basic-price basis) ~0.8 %, NOT 6.29 %".
- The national-accounts GDP(E) the twin carries is at PURCHASERS' prices, where GDP − GVA = ALL net product taxes: intermediate 34,128 +
  taxes on the final products themselves (GST on household consumption, excise, stamp duty on new dwellings) 134,545 = 168,673 = 6.29 % of
  GDP; GVA 2,511,352 + 168,673 = GDP 2,680,025 exactly (Table 5).
- ⇒ with `tax_*` the "discrepancy" would carry ~5.5 % of GDP of missing GST forever; the wall could never pass.

**What IG0 does instead (the principle unchanged: TLS IO-weighted on final demand, discrepancy ≡ 0):** `build_io_bridge.m` gains seven rows
`tlsp_{c,g,ibx,ih,gi,inv,x}` = (direct net taxes on the leg's final products, from Table 4's product × use net-tax columns + the chain taxes)
/ the leg's purchasers'-price spend, carved on the same axes as the existing `imp_`/`tax_` legs. Three falsifiers are asserted in the builder:
chain taxes add to Table 5's intermediate P3; direct taxes add to its final-use P3; basic-price GDP + direct taxes = Table 5's published GDP.
Hand estimate before the build (to be replaced by the builder's number): τ_c = (93,755 + 0.013582 × 1,284,660)/1,378,415 ≈ 0.081.
⚠ **For the principal:** this is a correction of the coefficient set, not of P-7; recorded in the register entry and flagged in the report.

## What is built (`apply_IG0.py`, anchors asserted once, refuses a re-run)
1. **Identities** (`simulation/identities/model.inc`, 14 residual-free equations, + `AU_XR_TLS` varexo):
   `AU_TLS = AU_XR_TLS·Σⱼ τⱼ·Dⱼ` over C, IB, IH, G, IG, X, IV (PEER-A's `gits = xrgits·egits`); `AU_SD = AU_Q_WEDGE − AU_TLS`;
   `AU_SD_GDP = 100·AU_SD/AU_YER`; nominal `AU_TLS_N`, `AU_SD_N = AU_YEN − AU_GVAN − AU_TLS_N`; `AU_COE_{M,NMK,AG,MKT} = AU_W·AU_N_i`;
   `AU_GOS_{M,NM,NMK,AG} = AU_VN_i − AU_COE_i`; `AU_GDPI_N = ΣCOE + ΣGOS + AU_VN_DW + AU_TLS_N`.
2. **Parameters** `au_tlsp_{c,ibx,ih,gc,gi,x,inv}` — generated into `simulation/identities/parameters.inc` / `parameter-values.inc` by
   `build_sector_layer.m` from `dd_twin/tls_weights.m` (the `iad_weights` pattern), and **pilot WALL 13** asserts the compiled values equal
   a fresh `tls_weights()`. (`gc`, not `g`: `au_tlsp_g` would be a substring of `au_tlsp_gi` — Check D's hazard.)
3. **History** (`build_sector_layer.m`): `AU_XR_TLS = q_tls/ΣτD` so `AU_TLS` reproduces ABS 5206 taxes less subsidies (chain volume)
   exactly; `AU_SD` is then the ABS discrepancy + chain non-additivity. Every other history by its own law. Pilot WALL 1 gains
   `AU_TLS`, `AU_SD`, `AU_GDPI_N`. The projection holds `AU_XR_TLS` at launch (the default for an exogenous; no baseline code).
4. **The wall-in-waiting and the leak report** (`sector_layer_probe.m` section (D), R0; Check SEC reads nothing new yet):
   no-shock TLS and SD shares, `max|AU_SD|/AU_YER` against 1e-12 printed PASS/FAIL **NOT YET ENFORCED** (IG2's exit), the SD drift, the
   income-account identity, and for three +1 % temporary sector gaps (farm, dwellings, non-market) the split of each $ of sector GVA into
   GDP / discrepancy / taxes / other sectors at Q1, Q4, Q20, plus the u-gap (IG5/IG6's Okun line).
5. **Three regimes:** `AU_SD_GDP` is a REPORT row on every `lr_probe` arm (REPORT rows are outside the ROWS ratchet).

## Disclosed departures and limits
- **Mining is not a leak-report arm:** `AU_QM_GAP` has no own residual (the workflow's `res_AU_QM_GAP` does not exist); IG3 builds it.
- `AU_REST_DEM` carries no tax content (it is not an I-O final-demand category).
- Sector COE at the AGGREGATE wage (no sector wage level exists); GOS includes mixed income and net other taxes on production.
- The NOMINAL discrepancy `AU_SD_N` is REPORT only: it closes only with IO-consistent VA and expenditure deflators (the price side, IG8).
  **The invariant IG2 will enforce is the REAL one, `AU_SD`.**
- The workflow's claim that `GDP(I) = GDP(E)` "is an identity by construction" is not right: `GDP(E) − GDP(I) = AU_SD_N` by construction.
  What is walled is that identity; the discrepancy itself is the object.
- The workflow's `pilot_gate` "WALL 5 declares 1 exogenous (AU_REST_DEM)" self-check (MI7_SCOPE §7) does not exist; nothing to update.
- W1 is NOT needed by IG0 after all: `AU_SD`'s equation contains `AU_Q_WEDGE` and `AU_TLS` (~45 $bn), so its scale is not near zero.

## Predictions (what to measure; written before the build)
- P1 `build_io_bridge.m`: every pre-existing row byte-identical; seven new `tlsp_*` rows; the three falsifiers pass.
- P2 Pilot gate ALL PASS, WALL 13 PASS, the three new WALL 1 rows at solver precision.
- P3 **No behavioural change:** the fourteen new variables are read only by each other, so every IRF, every D0–D5 verdict and every pinned
  number is identical to L117A; the only diffs are the counts line (endo +14, exo +1, param +7), new REPORT rows, and new report lines.
- P4 **The control:** the DISCREPANCY WALL prints FAIL on today's model (a bar the model already passes would measure nothing).
- P5 The leak report reproduces MI7's measured delivery on the same arms up to the TLS move (farm 39 %, dwellings wrong-signed on impact,
  non-market ≈ 0 %), and the discrepancy absorbs most of the remainder.

## Kill clauses
Any existing wall moves; any IRF or scoreboard number moves (P3); the pilot gate or WALL 13 fails; the DISCREPANCY WALL reads PASS today (the
instrument would be blind); a guard fails that passed on L117A.

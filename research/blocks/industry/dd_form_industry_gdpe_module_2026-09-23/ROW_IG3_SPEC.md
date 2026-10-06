# ROW IG3 — the resource / non-resource export split, and the supply buffers as inventory investment (register §1.-545; rulings §1.-543…-545)
<!-- written 2026-09-23 BEFORE the build; model of record consumption_joint.mod 19d25fa24e8e (L119B, commit 824a2605). Tier-0 evidence behind the
     design: IG3_T0_RESULT.md, evidence/ig3t0_{c,p,e,ref,x}.txt. The principal's rulings: E-ref (§1.-543), "exports absorb capacity" (§1.-544),
     "build the export split now" (§1.-545). -->

**Written for:** the session that builds IG3, and the principal reading why it is shaped this way.

## Why a split, measured
With ONE aggregate export host, every export move carries one IO content and one loading. Measured on scratch copies (§1.-544): any single
capacity loading λ either under-delivers mining on a permanent terms-of-trade rise (+0.05 % of GDP/q permanent inventory inflow) or over-scales
exports on a productivity shock (LR2 exports +1.0525 %, at the ±0.05 wall). Resource exports carry mining VA at `mn_xres` 0.735, non-resource
exports at `mn_xnr` 0.056. PEER-A has a separate mining-export equation (`xmin`, error-correcting to mining capacity); IG3 builds its equivalent.

## The design (exact by construction; each claim below is ALGEBRA, and the battery measures it)
1. **Data (a data row, ABS, raw file):** resource exports `AU_X_RES` = ABS BOP goods credits, chain volume, items 1400 (metal ores and
   minerals) + 1450 (coal, coke, briquettes) + 1500 (other mineral fuels), $m → $bn. This is the IO bridge's `xres` definition: mining
   products. Processed metals (1550) are manufacturing VA and are excluded. Fetched fresh from the ABS data API to
   `data/abs_bop_goods_exports_cvm_2026q2.csv`, because the committed file ends 2025Q4 and the ABS has revised it (2025Q4 ores 51,017 →
   51,405). `AU_X_NR = AU_X − AU_X_RES`, total exports of goods and services less resources.
2. **The resource host (plain ECM, not PAC, growth-neutral):**
   `Δlog X_RES = a·ΔO + (1 − a)·ΔO(−1) + ecm_r·(O(−1) − log X_RES(−1)) + res`. The target growth enters with weights summing to one, so the gap
   → 0 on ANY smooth target path. `a` and `ecm_r` are ESTIMATED (OLS, the coefficient policy's speeds).
3. **The resource target is the IO identity, not a loading:** `O = log((Q_M − XR_M·DOM_M) / (mn_xres·XR_M))`, where
   `DOM_M = mn_c·C + mn_ibx·IB + mn_ih·IH + mn_g·G + mn_gi·IG + mn_xnr·X_NR`. So resource exports take mining output net of its IO use at home
   and in non-resource exports.
   ⇒ (i) **homogeneity is exact**: every level scales together, so there is no λ and no LR2 over-scaling;
   (ii) a permanent capacity rise is delivered in full;
   (iii) domestic absorption of mining output crowds out resource exports one-for-one. That is production's `xdd_absm` mechanism made
   exact, so the `AU_XDD` crowd-out term leaves the export equation (superseded, disclosed).
   The target is ACTUAL mining output, so gap output is exported at the ECM's speed and inventories carry the lag.
4. **The non-resource host** is today's host re-expressed for `X_NR`. The ECM speed and the `L1` lag are production's, as today. The level
   and short-run legs that were aggregate-weighted (world demand, `x_nr_leff`, the RER leg, `x_us`, `x_fx`, the farm leg) are divided by
   (1 − w_x_res), because resource exports no longer respond to them directly. The mining-capacity leg and `x_qm_sr` move to the resource
   host's target. The target constant is OLS as today.
5. **Aggregation:** `AU_X = AU_X_RES + AU_X_NR`. The composite `AU_X_O = log(exp(O_res) + exp(O_nr))` and `AU_X_GAP = AU_X_O − log AU_X`
   keep their one reader (`AU_TB_GAP`).
6. **The buffers (P-7's last clause):** `AU_IV_L = AU_IV_GAP·exp(AU_YSTAR_L) + BUF_M + BUF_AG`, where
   `BUF_M = Q_M − XR_M·(DOM_M + mn_xres·X_RES)` and farm likewise on the `ag_*` rows. Long run: `X_RES → O`, so `BUF_M → 0` exactly, and the
   buffer is the ECM lag only, STATIONARY. Farm exports stay inside `X_NR` at the average content (`ag_xnr`), disclosed; farm has no
   permanent supply arm apart from effective labour, which is homogeneous.
7. **The ratio `XR_M` (and `XR_AG`)**, exogenous:
   - History: the exact ratio Q_M/(DOM_M + mn_xres·X_RES), smoothed by a centred 8-quarter mean, so the history gap is estimable (with the
     exact ratio the target would equal the data and the ECM could not be estimated).
   - Projection: the EXACT launch ratio, so the buffer is 0 at launch and the target equals resource exports at launch.
   - Law = history: the buffer histories come from their own law, and `AU_REST_DEM` is netted by them (WALL 2 stays exact).
   - ⛔ The resource target carries **no rebase add-factor**: a permanent add-factor would be a permanent buffer flow. Only `X_NR`'s target is
     in the rebase list.
8. **Retired or superseded:** the aggregate host's resource leg; `AU_XDD` in the export equation (the object stays for its reporting
   reader); the static netting in `AU_IV_M`/`AU_IV_AG` (reporting, unchanged). The scratch `res_AU_QM_GAP` is NOT built; mining's supply arm
   in the probe is the permanent commodity-price level, `eps_tot_perm`.

## Predictions — WHAT to measure
- **P1 History:** pilot ALL PASS; WALL 1 gains `AU_X_RES`, `AU_X_NR`, `AU_IV_L`; WALL 2 exact; Check H PASS.
- **P2 Estimation:** `a` in (0, 1] and `ecm_r` > 0, both significant. Report the t-stats. If either is not identified, STOP: calibrating it
  is a principal's call.
- **P3 No-shock:** the buffer is 0 at launch and stationary after; re-calibration converges on YUP, NADD and MUP; the discrepancy is still 0.
- **P4 Permanent commodity-price arm:** the inventory stock deviation is BOUNDED and returns toward 0 (the §1.-544 failure: +8.5 % of GDP
  and growing); resource exports carry the mining VA gain; the market GVA displacement is reported.
- **P5 LR2 (productivity +1 %):** exports, X_RES and X_NR each +1 % ± 0.05; the buffer stock bounded.
- **P6 IRFs move** on every shock that moves exports (FX, world demand, terms of trade, fiscal through `DOM_M`): class table adjudicated,
  D3 lost signs, D2′.

## Kill clauses
Pilot FAIL or a history change outside the named objects; an unbounded buffer on any LR arm; a NEW D0 failure (R72 re-pins excepted); a D3
lost sign not covered by R50/R54/R59/R77; a D2′ implausible cell; D1/D4/D5 fail; the discrepancy wall fails.

## Stated limits
Farm exports at the average non-resource content. Import content by export type is not split (imports still read aggregate exports).
`AU_X_RES_USE` and the accumulator stay reporting objects on the old aggregate logic.

## Built-as (recorded after the build, §1.-546)
- **History carries the EXACT IO ratio**, not the smoothed one the spec named (item 7). With the smoothed history ratio the Q1 error correction read a
  lagged gap of −0.046 and resource exports fell 2.4 % at launch — a seam. The smoothed target is kept only as the ESTIMATION series
  `AU_X_RES_O_EST`; the buffer is 0 on history by construction.
- **The FARM buffer is withdrawn** (item 6). Measured: a permanent farm inventory flow (+0.010 % of GDP/q) whenever non-resource exports moved, because
  farm exports sit inside `X_NR` at the average content. A farm export split needs a data row first (BOP rural goods ≠ IO `xag`).
- The non-resource target's loadings are DERIVED parameters (`au_xnr_wdr`, `au_xnr_leff`, `au_xnr_gamma`), because dyn_ols cannot parse a/(1 − b).
  `au_x_qm_leff` moved to the identities block.
- P2 met mechanically, but ⚠ `au_ecm_xres` = 1.176 > 1 (within-quarter overshoot, stable). Disclosed, not constrained.

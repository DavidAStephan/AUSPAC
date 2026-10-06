<!-- model-sha1: bd5a45a58922 (the record, battery L149A) | written: 2026-09-26 | register §1.-619 -->
# Scope: removing the remaining linearisations from the dd-form model

**Goal.** The dd-form model is solved nonlinearly in every regime, but some of its accounting objects are still the first-order
approximations production needed at `order=1`. This scope lists every one that remains, says which are worth replacing, and sets an
order that changes nothing that works until each change has proved itself.

**Evidence.** Three read-only inventories of `dd_twin/model/consumption_joint.mod` (model bd5a45a58922), one per block group, each
quoting file:line and marking what was read in code [S] versus inferred [I]:
- [households, finance, fiscal, policy](inventory_households_finance_fiscal.md)
- [supply, prices, labour, mining](inventory_supply_prices_labour_mining.md)
- [investment, trade, aggregates](inventory_investment_trade_aggregates.md)

**What counts.** An equation that approximates an exact accounting or definitional object linearly: a product around a steady state, a
ratio as share-weighted logs, a levels sum as fixed-weight logs, a stock accumulated in growth form with steady-state constants, a
steady-state constant standing in for a time-varying ratio. Behavioural equations specified and estimated in logs or gaps (PAC hosts, AR
laws, Taylor and Phillips curves), belief companions and PV sums are **not** in scope.

**Already exact:** GDP(E) and the market-GVA residual, nominal GDP and its deflator, non-mining business capital and dwelling capital
`AU_KH`, potential output and the sector CES levels (production's first-order CES growth problem is *absent* in the dd model), trend
labour and the NAIRU logs, and the wage and price level identities.

---

## 1. The inventory, consolidated (de-duplicated across the three files)

| # | Object (joint line) | What is linear | Exact form | Value | Risk |
|---|---|---|---|---|---|
| **A1** | Dwelling capital `AU_K_DW_G` → `AU_KDW_L` → `AU_Q_DW` (3006, 3099, 3180) | A log-linear capital chain drives dwelling VA (κ_qh = 1), while the exact `AU_KH` (2964) is also live: two disagreeing capital objects, 0.31 log pts apart over history | `AU_KDW_L = log(AU_KH)` + launch constant; no new variable | HIGH (structural) | Low: `AU_QADJ_DW` absorbs the level on history |
| **A2** | Mining capital `AU_DLN_KM` / `AU_KM_L` (2259, 2238) | Log-linear PIM at a fixed I/K 0.0209 (actual 0.013–0.066; 0.017 at launch) | New `AU_KM = (1−δ_m)AU_KM(−1) + AU_IB_M`. It reproduces ABS mining capital 1993–2025 [S] | HIGH | **Moves the no-shock baseline** (launch I/K 17 % below BGP): needs a launch treatment. `AU_KB` also carries mining capital at a different δ (0.0134 vs 0.0154) |
| **A3** | Non-market output `AU_Q_NMK_DEM_L` → `AU_Q_NMK` (supply.mod:899) | A fixed-weight log accumulator of demand components (G share 0.20 vs 0.230 at launch) | An IO levels sum Σ n_j·X_j (the `AU_MN_DOM` precedent) | HIGH | Medium: feeds the market-GVA residual and every reader of the market demand gap |
| **B1** | Unemployment gap `AU_U_GAP` (2985) | 100·(φ·lfp_gap − n_level), a linearised ratio (the trend side is already exact) | `100(1−u*/100)(1−exp(n_level − φ·lfp_gap))` | MED-HIGH (0.285 pp max on history; amplitude 6.5 % too large) | **High:** the Taylor u-weight, `AU_PV_U` literals and h-vectors were fitted or minted on the linear series; the history (`build_dbase.m:561`) must change with it |
| **C1** | External accounts: `AU_TB_GAP` (2409), `AU_INC_OUT_GAP` (2412), `AU_NFA_GDP` (2415), `AU_NFA_BAR` | Fixed trade shares (0.25/0.23 vs 0.06–0.29 on history); dividend outflow linear in the log commodity price (40 % understatement at the peak); NFA diluted by a closure constant θ = 0.025 (38 q half-life), not nominal growth; interest at the steady-state rate; revaluation with a fixed coefficient | Ratio form with exact dilution `AU_YEN(−1)/AU_YEN`, the exact nominal trade balance relative to its target volumes, outflow `(φ_fo·AU_GOS_M − r·NIIP)/AU_YEN`, and θ′ **derived** so the closure keeps its 38 q half-life | HIGH | **Highest:** the NFA rows are the slowest-converging long-run rows; E1-x died on an NFA wall. History is a model recursion, not ABS data |
| **C2** | Sector balances `AU_B_ROW` (2856) vs `AU_CA_GAP` | Never reconciled; fraction vs percent units; nothing reads either | Reconcile once C1 lands | LOW | Low |
| **D1** | Government debt `AU_W_G_GAP` (2838) / `AU_B_G` (2826) | Diluted at a fixed steady-state nominal growth rate, no interest on the debt deviation (≈ −1.18 %/q decay with no interest cost; exact ≈ +0.17 %/q) | Exact dilution + interest, as the NFA row | HIGH | **Needs a ruling:** the commodity-windfall netting (`AU_W_G_RES`/`AU_TAU_G_RES`, the closed "non-recycled" ruling) is exact only because the system is linear |
| **D2** | Government spending legs in `AU_B_G` | Growth-rate deviations: on the algebra, a permanent rise in G worsens the deficit for one quarter only [I] | Level shares `AU_SHE_G`, `AU_SHE_IG` (already in the model) | HIGH | Moves eps_g responses: a specification change as well as a precision one |
| **D3** | Resource revenue `AU_REV_RES_GAP` (2859) | Linear in the log commodity price | Tied to `AU_GOS_M` levels | MEDIUM | Netted out of households by design (with D1) |
| **E1** | Household income aggregate `AU_YH_INC_AGG` (2919) | Fixed-weight average of log income gaps for the log of a sum; feeds the consumption target | Log of the levels sum (needs a transfers level; the ABS 5206 raw file exists) | MED-HIGH | Medium: consumption target and belief companions |
| **E2** | Saving ratio `AU_S_H_GAP`, financial wealth `AU_FWSTOCK_GAP`, fiscal transfers term `AU_TR_H_FISC`, `AU_HH_YPOT` mining slice, the `AU_DLN_C` rent share | Log-linearised ratios, gap-form accumulation, fixed shares | Levels | MEDIUM–LOW | Low–medium; wealth effect was data-rejected (low payoff) |
| **E3** | Domestic-demand proxy `AU_YHAT_DOM` → `AU_YHAT_NM` (3057/3060) | Production's fixed expenditure shares (C 0.55 vs 0.513 at launch) | Launch or time-varying shares | MEDIUM | **Needs a ruling:** accounting or a behavioural proxy? It feeds 13 h-vector terms |
| **E4** | `AU_X_RES_USE`/`AU_XDD` (3012/2748), import-content index `AU_IAD_L`, `AU_YHAT_NM_DEM` share, `AU_IV_L`, user-cost relative price in `AU_RKB_GAP`, `AU_DSR_GAP`, CPI and price-target composites, mining wage-spill share | Fixed weights or linearised products; second order and path-independent (LR walls unaffected) | Levels or time-varying shares | LOW–MEDIUM | Low; `AU_PI_M`'s 0.95/0.05 composite is **blocked** on an energy-import volume series |
| **F1** | Unread reporting objects: `AU_Q_NM_DEM_L`, `AU_Q_DIV_L`, `AU_DLN_KAGG`, the nominal logs `AU_XN_L`…`AU_GN_L`, `AU_QNM_ABS`, `AU_YHAT_NONFARM`, the sector sinks | Linear, but nothing reads them | **Retire**, not convert | — | Structural-claims and dead-name guards must agree |
| **F2** | Stale prose: `mining.mod:412`/`mining.m:164` and `supply.mod:812`/`supply.m:671` call live objects "UNWIRED"; `supply.mod:1223`; `apply_live_n_target.m`; `consumption.mod:726` ("pure tilt": the weights sum to 0.726 with β_ct = 0) | — | Correct the comments | — | None |

**Not linearisations on inspection:** the policy block; the belief core and PV sums; `AU_WEALTH_GAP` (a composite index whose weights are not
balance-sheet shares, so making it exact would be a respecification); `AU_PROPN` (a deliberate first-order form that keeps property income
positive).

---

## 2. How each change is made without breaking what works (the protocol, every row)

1. **Measure before switching (Tier 0, no model change).** A probe computes the linear and exact objects side by side, on history and on
   the standard shocks in R0 (22 s). It reports the wedge. A row whose wedge is negligible on both is closed as LOW and not converted.
2. **One object per row, pre-registered, applied by a script with asserted anchors.** The three builders (`build_joint`, `build_joint_pf`,
   `build_joint_mce`) aggregate from the same block sources; any post-edit in `dd_twin/model/*.m` is checked for the same text.
3. **The history changes with the equation.** Where the exact form defines a different history (u-gap, mining capital), `build_dbase` /
   the block builds that history, and Check H (identity histories) must pass on it.
4. **Launch treatment: the no-shock baseline must not jump.** Where the exact form sits at a different launch level (mining capital,
   the non-market sum), a launch constant re-bases it so quarter 1 is unchanged. This is the RW1c precedent: the exact form changes the
   dynamics, not the launch.
5. **No coefficient is left fitted to an object that no longer exists.** Where a coefficient was estimated or minted on the linear
   series (u-gap: the Taylor u-weight, `AU_PV_U`, h-vectors), it is re-minted or re-estimated in the same row. Otherwise the row is not
   built.
6. **Walls, as now.** A mini on the arms the row can reach, which reverts on any new LR FAIL. Then one full battery per phase: a new D0
   failure, a lost D3 sign, any D5 wall or an implausible cell reverts. Bands are warnings. The exact permanent-supply tier (LR1/LR2)
   must hold exactly. The declaration's long-run reading (R100) and the family cap (R96/R99) are not re-litigated.

---

## 3. The order (safest first; the long-run-sensitive clusters last)

| Phase | Rows | Why here | Batteries |
|---|---|---|---|
| **NL0: instruments** | the wedge probe for every HIGH/MEDIUM row; F2 prose corrections | No model change; decides which rows are built | 0 |
| **NL1: duplicates and cheap exact counterparts** | A1 dwelling capital; the `AU_KB` δ inconsistency with A2 noted | An exact object already exists; the change removes a disagreement | 1 |
| **NL2: capital and output levels** | A2 mining capital (with launch rebase); A3 non-market output levels sum | Level accumulations; the permanent-supply tier is the check | 1 |
| **NL3: labour** | B1 exact u-gap, with history rebuild and re-mint of `AU_PV_U`, h-vectors and the Taylor u-weight | The largest re-estimation obligation | 1 |
| **NL4: household income and proxies** | E1, E2, E3 (after its ruling), E4 | Medium and low value; many small rows | 1 |
| **NL5: fiscal** | D2 spending legs; D1 debt accumulation and D3 resource revenue (after the ruling) | Moves eps_g responses; the windfall netting needs a decision | 1 |
| **NL6: external** | C1 exact NFA, trade balance and outflow with θ′ derived to keep the 38 q closure; C2 reconciliation | Highest long-run risk; goes last so every other change is settled first | 1–2 |
| **NL7: cleanup** | F1 retire unread objects | After the conversions (some become readers or retire with them) | 0–1 |

**Size:** about 6–7 full batteries (~1 h each) plus a mini per row. That is several sessions of machine time.

---

## 4. Decisions only the principal can take (each with a recommendation)

1. **Fiscal windfall netting (D1/D3).** Exact debt accounting breaks the linear netting that keeps commodity windfalls out of
   household transfers (a closed ruling). *Recommend:* keep the ruling's intent. Windfalls are not recycled, and the netting is re-derived
   exactly: the resource-revenue stock accumulates at the same exact dilution and is subtracted in levels.
2. **The NFA closure (C1).** θ = 0.025 is a closure device (38 q half-life), not the dilution. *Recommend:* exact dilution, plus θ′
   derived so the half-life stays 38 q. It is derived from the existing closure, not tuned to the walls.
3. **The unemployment gap (B1).** The exact form changes the series the Taylor rule, the wage slack and the h-vectors were fitted on.
   *Recommend:* convert, and re-mint and re-estimate in the same row. If the Taylor u-weight becomes identified, R89 adopts it.
4. **The domestic-demand proxy (E3).** Accounting or behavioural? *Recommend:* treat it as accounting and use launch shares, since its
   weights are production's expenditure shares, not estimates.
5. **Launch rebase policy.** *Recommend:* yes, per the RW1c precedent. Where an exact form sits at a different launch level, a launch
   constant keeps quarter 1 unchanged.

# WORKFLOW — porting the multi-industry layer into the dd-form model, properly
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-21 -->
<!-- ⚠ PRODUCTION's stamp. Twin side: consumption_joint.mod a2729186c39b; coverage_inventory.csv regenerated 2026-09-21. -->

**Written for:** the principal, to adopt or amend; then for whoever runs the rows. Status: PROPOSED — nothing here is built.

## 0. Why this layer can be done *properly* here and could not be in production

Production is solved by `stoch_simul(order=1)`. Measured on 2026-06-17 (`research/sessions_archive/NEXT_PROJECT_nominal_PQ_migration_2026-06-17.md`,
Phase 2): a nominal identity `nominal = P·Q`, or a current-share-weighted deflator, is a **product of two steady-state-zero deviations**,
so its first derivative at the steady state is identically zero — **exactly 0 at order 1**. All three gates were bit-identical with the
Divisia deflator wired in; an `order=2` solve **did not run** (Dynare `hessian_eq_zero`). ⇒ production carries the nominal layer as
**fixed-weight first-order share *deviations*** (`au_pac.mod:2555-2583`: `share_x_nom = 100*w_x*(ln_x_level − ln_Q) + w_x*(p_X_level −
pQ_level)`), whose closures hold only up to the statistical discrepancy and a price wedge, and GDP(P) as a **fixed-weight sum of logs**
(`:2552`). ⚠ The principal's recollection was of a "BK" problem. `[stated]` by that note: BK was never what stopped it — the identity
is simply *linearised away*; the BK-flagged items of that project were different ones (live stock-flow closure with `kappa_nfa > 0`, an
I(2) blocker, and the `rho_ynm` stability wall). The same note records the way out production never took as its main solve: a
**nonlinear deterministic** solve, which is what FR-BDF, ECB-MC and ECB-(RE)BASE all use — and what the dd-form model *is*
(`simul_backward_model` in R0, perfect foresight in HY/MCE). **In the dd-form model `nominal = P·Q` holds exactly, every period, for free.**

## 1. What exists today (`[stated]`, read off the compiled twin and `data/`)

| sector | real output | potential / capacity | gap | price | employment |
|---|---|---|---|---|---|
| mining | — (absent: `ln_Q_m`) | `AU_QNM_CYC + AU_QM_TREND` | `AU_QM_GAP` | `AU_P_QM_L` | — |
| non-mining market | — | `AU_QN_NM_L` (CES) | `AU_YHAT_NM_DEM` | `AU_PQ_NM` | the ONE employment host `AU_N` |
| non-market (O+P+Q) | `AU_Q_NMK_L` | `AU_QN_NMK_L` | `AU_YHAT_NMK_DEM` | `AU_P_QG_L` | — |
| dwellings | — (absent: `ln_QN_dw`, `ln_Q_dw`) | `AU_KDW_L` ported unwired | `AU_YHAT_DW_GAP` | `AU_P_QDW_LEVEL` | n/a |
| agriculture | — (absent: `ln_Q_ag`) | follows `AU_ELS_L` | `AU_YHAT_AG_GAP` | uses `AU_PQ_NM` | — |

GDP is **one expenditure-side level identity**, `AU_YER = C + IB + IH + X − M + G + IG + inventories + rest` (`consumption_joint.mod:2956`).
Nominal *expenditure* already exists in exact log form (`AU_CN_L = log(AU_HH_COR) + AU_P_C_L/100`, and the X/IH/G/M/IB siblings).
**Data in the repo:** `data/market_sector_gva_splits.csv` — quarterly chain-volume GVA from ABS 5206 Table 6: total, market, mining,
non-mining market, public admin, education, health, dwellings (agriculture is in the source workbook). ⚠ **Not in the repo:** quarterly
*current-price* GVA by industry (the ABS publishes it annually, 5204) and employment by industry (LFS detailed / Labour Account).
Production's sector weights and Leontief coefficients are calibrated constants, not series.

## 2. Design principles
1. **Levels and exact identities** — this is the dd-form's comparative advantage (§0). No fixed-weight log sums where an identity exists.
2. **One GDP.** `AU_YER` stays *the* GDP. GDP(P) = Σ sector VA + an explicit **statistical discrepancy** variable, data-defined in
   history and held at its launch share on the projection (ECB-MC's add-factor convention). No second, disagreeing GDP.
3. **Inert first.** Stages M1–M3 add reporting identities that nothing reads: by construction no existing response moves, so the test is
   the pilot gate's replication wall plus "0 legs moved" — seconds, not batteries. Behaviour changes only at M4, which is its own decision.
4. **Data where the ABS publishes it, model law where it does not** — and say which, per series (CLAUDE.md evidence discipline).
5. ABS only (data-sourcing rule); builders read raw files.

## 3. The stages

| stage | what | evidence it is right | cost |
|---|---|---|---|
| **M0 data** | One builder for the five-sector quarterly chain-volume VA panel (mining · non-mining market · non-market · dwellings · agriculture) from 5206 T6, plus the statistical discrepancy against `AU_YER`. Decide per sector whether the *price* is data (annual 5204 interpolated — NOT recommended) or the model's own deflator law (recommended; all five exist). Find or rule out an employment-by-industry source. | adding-up of the panel to published GVA; a units table | MATLAB-free + one builder run |
| **M1 real sector levels** | `AU_Q_M`, `AU_Q_NM`, `AU_Q_NMK`, `AU_Q_DW`, `AU_Q_AG` as **levels**, each = its capacity × exp(its gap), residual add-factor carrying the data; **GDP(P) = Σ + `AU_SD`** exactly. Closes 8 ABSENT rows (`ln_Q_m`, `dln_Q_m`, `ln_Q_ag`, `dln_Q_ag`, `ln_QN_dw`, `ln_Q_dw`, `ln_Q_nonfarm`, `dln_y_star_dw`) | pilot gate ALL PASS, replication ≤ 1e-6, **0 legs moved**; new guard **Check SEC S1**: Σ sectors + SD = `AU_YER` to 1e-10 on the no-shock path and on a shocked one | 1–2 builds |
| **M2 exact nominal** | `AU_VN_i = exp(AU_P_i_L/100)·AU_Q_i`; nominal GDP(P) = Σ; **implicit GDP deflator = nominal/real** (an identity, not an index formula to be estimated); **current-weighted nominal VA shares** `AU_VN_i / ΣAU_VN` that sum to 1 *exactly*. Same for the seven expenditure shares from the `AU_*N_L` family. Replaces production's 15 first-order share-deviations | **Check SEC S2**: shares sum to 1 to machine precision on every path (production's close only up to `sd_gap` + a price wedge) ; **S3**: a permanent productivity shock leaves every share unchanged in the long run, a permanent terms-of-trade shock moves the mining share *and stays* | 1–2 builds, R0 only |
| **M3 sector employment, REPORTING** | The three Leontief leaves (mining, non-market, farm) as a *split* of the existing aggregate `AU_N`, market employment the residual — adding-up exact, nothing reads them | pilot gate; 0 legs moved; S1-style adding-up | 1 build |
| **⚖ M4 sector employment, BEHAVIOURAL** | Aggregate employment becomes production's four-sector composite (`au_pac.mod:2196`). **This changes the unemployment gap's dynamics** and lands on the ground N1.13/N1.14/N1.16 fought over | R0 impulse set → mini → **class table** (D3) — not before stage G's re-estimation unless the principal wants it | a real row, with a prereg |
| **M5 close-out** | coverage pin re-adjudicated (expect ~30 rows ABSENT → PORT/DDFORM), `twin_model_object` re-exported, RDP nominal-share tables regenerated from the exact shares, LR walls gain one 1:1 row per sector | Check C, Check I, Tier 2 | MATLAB-light |

## 4. Decisions needed before M0
1. **The sector set** — production's five, as above? (A sixth — construction/goods/services inside the market sector — has data in `division_gva_splits.csv` and is production's reporting-only `*_rep` family; I would leave it for later.)
2. **Sector prices: model law, not data** — quarterly current-price industry VA does not exist at the ABS; interpolating annual data would manufacture a series.
3. **M4 now or after re-estimation.** My recommendation: after. It is the only stage that can move a response.
4. **The implicit deflator** as the GDP deflator of record for the nominal layer (exact, Paasche), with `AU_PQ` remaining the behavioural price. ECB-MC's own choice here is `[assumed-absent]` — I have not found it stated.

## 5. DECIDED 2026-09-21, and M0's result (register §1.-509)
The principal: (1) the five sectors, yes; (2) model-law sector prices, yes; (3) **M4 now**, not after re-estimation; (4) the implicit GDP
deflator (nominal ÷ real), yes — with the behavioural price equations staying on the industry VA deflators, as they already are (the
non-mining market deflator is read by 23 equations; \`AU_PQ\` is the CPI and is read by three). **M0 DONE:** \`data/sector_va_panel.csv\`,
267 quarters to 2026Q1. ⚠ **Correction to §2.2 and stage M1:** the five sectors sum to GVA at basic prices, so the wedge to GDP is
**taxes less subsidies on products + the statistical discrepancy**, carried as one data-defined variable. Shares of GVA at 2026Q1: mining
0.1132, market 0.5817, non-market 0.1903, dwellings 0.0924, agriculture 0.0224 — production's calibrated weights to within half a point.

## 6. STATUS 2026-09-21 23:35 — M0–M4 BUILT, M5 DONE EXCEPT THE PAPER TABLES (registers §1.-509 … §1.-512; ledger MI0–MI5)
Twin model `573d9937208776c5a1262a24fd75ec1e`, 441 endogenous / 155 exogenous / 756 parameters. Pilot gate ALL PASS; Check SEC, C, I, BR, D, T,
PP, RC, O PASS; the sweep's only failures are Z and Q (by design) and U, W, TT (they await the re-pins of a landing battery).
Three regimes on the final model: 993 long-run rows, 83 CONVERGING (R75), **8 failing**; D1, D4, D5 PASS; **D3 loses three signs** on the
price-markup shock (row N1.16, the principal's to adjudicate) and D0 carries one row new against L110A's pin. **Nothing is landed:** no
battery has scored the layer, and the pins are L110A's.
NOT DONE: the RDP's nominal-share tables (they describe production's first-order shares); a nominal GVA-vs-GDP(E) discrepancy variable;
an ABS employment-by-industry source (the leaves are production's calibrated Leontief coefficients, not data).
The final state of every tracked file is `M1_M4_final.patch`; `apply_M3M4.py` records the FIRST design and is superseded in part.

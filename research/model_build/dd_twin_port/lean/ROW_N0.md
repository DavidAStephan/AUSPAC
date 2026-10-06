# ROW N0 — measure the exact tier (D0) on the L96B model; no model change

Charter: `research/model_build/programmes/dd_form_production_2026-09-16/prompt.md` §4, §8 N0. Ruling: register §1.-452. Driver: `research/model_build/programmes/dd_form_production_2026-09-16/DRIVER.md`.
Battery of record: **`L98A`** (the numbers below from the scratch smoke are superseded by L98A's report where they differ; see the register entry).
Evidence: `research/model_build/programmes/dd_form_production_2026-09-16/N0_evidence/`.

## N0.1 — the instrument

| file | what |
|---|---|
| `dd_twin/probes/lr_probe.m` + `run_lr_probe.m` | 14 arms × R0/MCE/HY at T = 400; deviation from the no-shock path at T/2 and T; `LRROW` lines; token `LR NEUTRALITY PROBE:` |
| `dd_twin/aux/check_lr_neutrality.py` | D0: recomputes every verdict from the printed numbers; ratchet on `lr_pin.txt`; self-test **10/10** (new failure kills, pinned failure OPEN, truncated report NOT MEASURED, shrinking row set kills, unsolved arm kills, printed-PASS-with-failing-numbers caught, HDEP disclosed, healed disclosed) |
| `dd_twin/aux/check_three_regime.py` | D0 line above D1, in the token; self-test **22/22** (C18: a new D0 failure kills the scoreboard; D0 isolated from the D1–D3 fixtures) |
| `dd_twin/run_step.sh` | LR leg after the class table (it parses the table's normalised impulses), before the sweep; report in the token block |

Diagnostic mode (scratch only): `LR_DIAG=1` adds decomposition arms, `LR_REGIMES=R0` restricts regimes; either writes
`LR NEUTRALITY PROBE (DIAGNOSTIC -- NOT SCOREABLE)`, which D0 refuses to score.

Smoke defects found and fixed before the battery: `AU_QN_G_L` is a share-weighted contribution integrator (~0.12 per 1 %), not a
value-added level — REPORTED, not walled; verdicts printed at 4 decimals produced one recomputation mismatch at a tolerance edge —
now 6 decimals with a 1e-6 recomputation slack; `AU_PIBAR` added as a REPORT object on the nominal arms (arm-delivery visibility).

## N0.2 — what the smoke measured (L96B model, scratch clone, 21 min, every arm solved in every regime)

632 wall rows PASS, 451 FAIL. Per wall × regime failing rows: LR1 16/23/13, LR2 64/91/52, LR3 26/67/28, LR4 24/24/23 (R0/MCE/HY).

**LR1 population +1 %, R0** (HY within 0.03 of R0 throughout):

| object | T=400 | | object | T=400 |
|---|---|---|---|---|
| potential `AU_YSTAR_L` | +1.023 | | output gap `AU_Y_GAP` | −0.21 pp (parked) |
| GDP | **+0.814** | | demand gap `AU_YHAT_NM_DEM` | −0.13 pp (parked) |
| consumption | +0.857 | | unemployment gap | −0.007 pp |
| business inv / `KB_NM` | +1.13 / +1.17 | | policy rate | +0.017 pp ann |
| exports | **+0.263** | | real wage | −0.008 % |
| imports | +0.743 | | RER | −0.0004 % (does not move) |
| employment | +1.010 (PASS) | | cumulated `B_ROW` | +52.5, unbounded |

GDP's shortfall reconstructs from the Q400 expenditure shares (measured flat from Q50: C .516, IB .142, IH .054, X .267, M .261, G .243,
IG .032) to within 0.002: **exports −0.195, consumption −0.074, imports +0.067** of GDP.

**LR2**: participation and hours reproduce LR1; NAIRU −1 pp reproduces it at +1.039 (employment +1.049 PASS, u −1.007 PASS);
**efficiency +1 %: real wage +0.992 (PASS), employment +0.010 (PASS)** — the wage block scales on efficiency units (row 11.26 holds);
the output side fails as in LR1.

**MCE** does not settle by Q400 on the permanent arms (HDEP everywhere): real wage −1.24 %, capital +1.58 %, u-gap +0.08, policy rate
−0.20 pp. On temporary arms MCE leaves small permanent real-wage and business-capital offsets (e.g. `eps_c` real wage −0.06 %).

**LR3 (R0/HY)**: real levels return on `eps_c/i/g/s/tp/pQ_nm/ustar_B`; the cumulated external and fiscal balances never do (no stock
feedback). ⛔ **`eps_pibar_au` (temporary target shock) leaves dwelling investment −0.53 %, capital −0.19 %, potential −0.07 %** — a
nominal disturbance with a permanent real effect.

**LR4**: inflation +0.39 pp against +1; policy rate −0.05; real rate −0.44; business capital +6.5 %, dwelling investment −9.9 %.

## Diagnostics — scratch clone, R0 only, generated `.mod` edited, NOTHING LANDED

| id | change | result at T=400 (population arm) | verdict |
|---|---|---|---|
| X1 | pop +1 % **and** world demand +1 % | exports +0.75, GDP +0.93, gap −0.07; capital overshoot gone | exports are the largest non-homogeneity, not the only one |
| — | algebra: production's NFA block (row 3.7 / 8.1) | `AU_TB_GAP` is built on the export/import **ECM gaps** (→ 0 in the long run) and `AU_NFA_GDP` decays at `au_theta_nfa` = 0.025 | ⛔ cannot close LR1 by construction; NOT built |
| X2 | NFA stock integrating the ACTUAL trade ratio, `AU_S_BAR −= 0.02·NFA` | RER +0.58, exports +0.49, imports +0.60, gap −0.09 still moving | right mechanism sign, too slow |
| X3 | same, loading 0.1 | trade balance restored; **gap −0.047 parks**, capital undershoots (−3 %), imports +0.55 | ⛔ trade-balance closure ≠ goods-market closure |
| X4 | `AU_S_BAR` on the **integral of the output gap** (0.3) | gap **−0.00001** (exact) — but RER +1.10 lowers imports to +0.47 and capital to +0.94 via the import content of the capital price; **potential and GDP +0.980** | ⛔ option (b) fails LR1's own walls, including output |
| X5 | export target `+ (1 − au_x_wdr_eff)·AU_YSTAR_L` | ⛔ **INVALID TEST**: editing a target's FORM in the generated `.mod` keeps the old `au_exp_tar_const`; the history residual absorbs the level gap but is zero forward, so exports JUMP at launch (X8's baseline measured: exports 91 % of GDP by Q50, baseline gap +2.2) | no evidence either way |
| X8 | export target non-resource leg on `AU_ELS_L + AU_WDR_DD` | ⛔ **INVALID TEST**, same launch-level defect as X5 (`shares_probe.m` on the X8 model) | a form change needs its constant re-estimated in the block pipeline, never a generated-`.mod` edit |
| X6 | pop +1 % **and** export target +1 % (`res_AU_X_O` level) | exports +1.26 (resource exports already +0.26 via mining capacity), gap +0.031; linear interpolation to exports +1.00: gap ≈ −0.03 and converging | the gap is PROPORTIONAL to target shortfalls (no unit root): homogeneous targets close it |
| X7 | VA deflator's price path drifts at `AU_PIBAR` instead of `au_piss_au` | LR1 failing rows 25 → 49; `eps_pibar_au` dwelling leak −0.53 → −0.84, VA price level +6 % | ⛔ rejected: `AU_PIBAR` reads realised inflation (ω = 0.3), so the path becomes self-referential |

## Conclusions that set Phase N1 (each measured above)

1. **LR1's binding defect is target homogeneity, not a missing closure.** The output gap is a finite proportional function of the
   targets' long-run shortfalls, multiplied by the gap terms in the growth equations (`b3_c·AU_Y_GAP` in consumption,
   `chi_m_cyc·AU_YHAT_NM_DEM` in imports, `au_n_ygap_sr`, `au_pq_ygap_sr`). Non-resource exports are the one target that does not
   scale with domestic supply (world-demand elasticity 0.48, a BGP device inherited from production).
2. [superseded by principal ruling R66, §1.-453: GDP is rebuilt the way production builds it, and the trade closure is production's PPP form — the "option (a)" proposal below was never adopted] **Option (b) of prompt §11.8 is inconsistent with the charter's own LR1 table**: a permanent depreciation moves imports and, through
   the import content of the capital price, capital and potential output. ⇒ §1.-453 revises provisional ruling 8 to **option (a)**
   (PPP-anchored RER — the twin already carries `au_lambda_ppp` — with exports homogeneous in domestic capacity), flagged for the principal.
3. The nominal side has **two inconsistent anchors** (CPI base-drifts; the VA deflator price-level-targets a fixed-rate path), which is
   the measured source of LR3's `eps_pibar_au` leak and, with the missing Fisher intercept, of LR4. It is one design object (N3), not a
   one-line swap (X7).
4. The external stock (LR3's cumulated balances) needs a stock that integrates the ACTUAL balance and a stabilising channel that does
   not move the long-run RER under option (a) — a wealth/absorption channel (`kappa_nfa`, §1.-452 item 4), not the FEER leg.
5. MCE's non-settling permanent responses are re-measured after N1.1; the live employment drive reads the parked demand gap through
   `X_AU_DEMREF`, so they may be downstream of conclusion 1.

## Phase N1 worklist (opened by this row)

| id | object | prediction to pre-register |
|---|---|---|
| N1.1 | **R66: GDP rebuilt as production's supply-built object** (sector potentials + VA-content demand gap; expenditure identity report-side) | R0/HY LR1: GDP within ±0.05 of +1 (production ≈0.963 @Q200); D3/D2′ exposure: EVERY arm (every cell reads `gdp_pct`) — pre-register all |
| N1.2 | MCE permanent-arm settling (re-measure after N1.1; the `X_AU_DEMREF` / live employment drive) | — |
| N1.3 | any residual LR1/LR2 shortfall after N1.1 (business capital overshoot +17 % measured with the parked gap) | — |

# ROW N1.10 — A PERMANENT DOMESTIC SUPPLY EXPANSION SCALES THE ECONOMY AT UNCHANGED RELATIVE PRICES.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 7f89cca9 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-20
     ⚠ PRODUCTION's stamp. Claims are against the dd-form twin; the pre-change model of record was consumption_joint.mod 8a0a94e621fc. -->

**Principal's direction, 2026-09-20 (in session, then away):** *"we want two things to be true initially. 1) the unconditional solve
closes gaps, 2) a simple 1 % permanent productivity shock raises all volume variables by 1 % in the long run but prices return to
target (in growth rates) and the unemployment rate = NAIRU … we don't need to copy the production code exactly … ECB-MC might also have
clues … don't waste time on endless batteries."* This row is target **2**. Target 1 is §6 below and is **not** closed.

## 1. Result — mini battery `N110` (4 arms × 3 regimes, T = 200, 205 s) against `L106A`

| wall failures | R0 | HY | MCE |
|---|---|---|---|
| `eps_eff_bar` (productivity +1 %) | **9 → 0** | **7 → 0** | 16 → **7** |
| `eps_pop_bar_B` (population +1 %) | **9 → 0** | **7 → 0** | 16 → **7** |
| `eps_s`, `eps_pibar_perm` (controls) | 1, 20 unchanged | 1, 20 unchanged | 5, 23 unchanged |

`eps_eff_bar`, Q200 — R0 / HY: GDP **+0.978 / +0.977**, consumption **+0.984 / +0.984**, exports +0.995, imports +1.017 / +1.021,
business investment +1.013 / +1.027, `AU_KB_NM` +1.008 / +1.010, `AU_N` −0.002, `AU_U_GAP` +0.001 pp, `AU_Y_GAP` −0.011 pp,
`AU_H_GAP` −0.013 pp, CPI inflation −0.0003 pp, policy rate −0.002 pp, real wage +1.0005. **Every wall inside R67's ±0.05.**
MCE: the N2.2j labour split is **gone** (`AU_N` −0.062 → +0.020, `AU_U_GAP` +0.042 → −0.014, participation, hours, output gap,
inflation and both rates all pass); 7 rows remain (§5). The monetary IRF moves in the 5th–6th decimal (`monetary_irf_report.txt`),
so the change is confined to permanent supply shocks.

## 2. The diagnosis — measured in R0 with a 22-second loop (`dd_twin/probes/r0_supply_diag.m`)

The L106A failure was **not MCE-specific**: `AU_H_GAP` −0.19, `AU_Y_GAP` −0.155, `AU_YHAT_NM_DEM` −0.08 and GDP +0.82…0.93 appeared
in all three regimes. R0 is a backward simulation (seconds), so the whole attribution was done there, dumping **every** endogenous
variable's Q200 deviation. The REPORT rows carried the answer: **exports +0.51 %**, consumption +0.87 %, inflation, the u-gap and the
policy rate all at neutral — so nothing in the nominal/labour block ever sees the output shortfall, and it parks.

- The twin's GDP is the expenditure identity and R66 (§1.-453) rules the trade closure PPP. The export target's non-resource slice is
  anchored on **world** demand alone, so a 1 % larger economy exports +0.51 % (= the resource share N1.2 already scaled) and the
  shortfall costs GDP one-for-one. §1.-453 had already measured the RER route: it closes the gap but takes imports to +0.47 and
  **fails the walls**. ⇒ at an unchanged real exchange rate, "all volumes +1 %" *requires* export capacity to scale with supply.
- The parked gap then does the rest: `AU_TAU_CIT_GAP` reads it (→ user cost → the N1.7 capital overbuild, +1.12), `AU_H_GAP` is
  exactly `α/(1−ρ+λ)·AU_Y_GAP` (N1.8), and `b3_c*AU_Y_GAP` drags consumption below its target (N1.9). **N1.7, N1.8 and N1.9 are one
  defect, not three** — all three heal with no edit of their own.
- ECB-MC was read for the closure (`ECBMC_APPENDIX_E_F_REFERENCE.md`): its GDP-deflator Phillips curve reads the true level output
  gap with no price-level ECM, so the price level integrates the gap. The twin's price equation is a **price-level-targeting ECM**
  (`AU_PQ_NM_CYC` = cumulated inflation − π_ss, pulled back at 0.26/q): measured, `au_pq_ygap_sr` = 0.03 moves the price level
  −0.01 % **and stops**. That channel is proportional, not integral, and cannot deliver a permanent relative-price change.

| R0, `eps_eff_bar`, Q200 (switch diagnostics, then the real build) | GDP | C | X | KB_NM | Y_GAP pp | H_GAP pp | walls failing |
|---|---|---|---|---|---|---|---|
| status quo (L106A) | +0.847 | +0.866 | +0.511 | +1.119 | −0.158 | −0.198 | 9 |
| leg A only (switch) | +0.961 | +0.925 | +0.995 | +1.022 | −0.030 | −0.038 | 1 |
| legs A + B (switch) | +0.977 | +0.982 | +0.995 | +1.010 | −0.012 | −0.015 | 0 |
| **legs A + B, built through the block pipeline** | **+0.978** | **+0.984** | **+0.995** | **+1.008** | **−0.011** | **−0.014** | **0** |

## 3. The change (`apply_N1_10.py`, 9 anchors, 4 files; pilot gate ALL PASS)

- **Leg A — `blocks/exports.mod/.m`.** `+ au_x_nr_leff*(AU_ELS_L − AU_QM_TREND)`, `au_x_nr_leff` = 0.484212 (one minus production's resource-export share, `w_x_res`), **READ**
  from production, never typed. It is ROW N1.2's leg, extended from the resource slice to the rest. `AU_ELS_L − AU_QM_TREND` is
  constant on the bgp baseline, so baseline export growth is unchanged; world demand keeps its own elasticity (`au_x_wdr_eff`
  untouched); the OLS constant re-estimates in the block (never a generated-file edit — §1.-453's INVALID-test trap).
- **Leg B — `blocks/consumption.mod/.m`.** The income base's foreign-owned mining slice reads mining capacity **relative to
  economy-wide effective labour**: `AU_QNM_CYC − au_ypot_qk*(AU_ELS_L − AU_QM_TREND − au_elsqmt_launch)`, `au_ypot_qk = kappa_qk_m`
  (READ), launch constant READ from the dbase (the `au_wb_l_launch` idiom; measured 8.898918, identical to the diagnostic's).
  `AU_QNM_CYC` is mining capital against a *fixed* trend, so after an economy-wide expansion it sits +κ % "above trend" for ever and
  the bare term read a permanent mining boom. Cost before: `AU_HH_YPOT` +0.943 for +0.990.

⚖ **PROVISIONAL, principal-visible.** Leg A is a modelling choice the charter (§11.8) left open and R66 half-settled: it adopts the
small-open-economy price-taker long run for a **domestic supply level** shock. It is what "all volumes +1 % at unchanged relative
prices" logically requires; it is *not* FR-BDF's or ECB-MC's form, where the price level must fall instead.

## 4. Controls

- The switch diagnostics predicted the built model to the third decimal on every object (table above) — the build is what was tested.
- Default baseline **byte-identical** after the `twin_baseline.m` edit of §6 (section 2 of the R0 report, diffed).
- `DD_TWIN_WAGE_SLACK=ecbmc` re-run on this build: **R0 143/143 and HY 143/143 byte-identical**, so the MCE movement is attributable.

## 5. ⛔ What is NOT done — MCE's 7 remaining supply-arm rows, attributed

`AU_YER` +0.935, `AU_K` +0.881, `AU_KB_NM` +0.821, `AU_IB` +0.871, `AU_HH_COR` +0.919, `AU_RW_L` +0.255, `real_wage`. MCE now rests
in a **settled** parked equilibrium (`dd_twin/probes/mce_supply_diag.m`, every endogenous): a residual demand gap of **+0.03 pp** →
the live employment target → `AU_U_GAP` −0.0136 pp → the Taylor rule's u-leg → policy rate +0.0084 %/q (`−0.0273×−0.0136/(1−0.9576)`
= +0.0088, **checks**) → `AU_RKB_GAP` → `AU_IB_NM_HAT` −0.148 → investment +0.85 → capital under-builds. **A chain of high-gain
proportional links with no integral term**: a u-gap *inside its own wall* becomes −0.15 % investment.

- The +0.03 pp is an **adding-up residual and its source is exact**: the demand accumulator's legs sum to `au_w_qn_nm` = 0.583 only
  if every use-side term cumulates to +1 %, and `AU_X_RES_USE` reads the *capital* leg of mining capacity only, missing N1.2's labour
  leg. Implied `0.25×0.5158×0.4695×0.49` = **+0.0297 pp** against a measured +0.028…0.030. Switching it off in MCE cuts `AU_RW_L`
  0.255 → 0.114 and lifts investment, but +0.019 pp remains from slower legs. **Next row: N1.10c**, the labour leg in `AU_X_RES_USE`
  — it changes the dbase history of `AU_IAD`/`AU_Q_NM_DEM_L`, so it is its own row.
- **N2.2g is still not a landing**: with the ECB-MC wage form the MCE real-wage rows and `eps_s` heal (5 → 2) but the supply arms go
  7 → 11 (capital under-build worsens). The form cuts both ways until the gain is dealt with.
- Tested and **rejected** here: production's demand leg in the R0 employment target (row 12.7 without its real-wage leg) — it
  reproduces MCE's chain in R0 (GDP +0.950, `AU_IB` +0.972) and spoils the pass.

## 6. Target 1 — the unconditional solve — MEASURED, NOT CLOSED

Pure model (`TWIN_RES_CARRY=none`), R0: the labour and nominal gaps **do** close (`AU_U_GAP` −0.04…−0.10 pp, inflation gap +0.007,
FX gap → 0, policy rate gap +0.03…0.07) but `AU_Y_GAP` parks at **+1.9 %** (Q200; +2.1 % at Q800). It is **not drift** — every
component grows within 0.01 %/q of the BGP rate. It is **levels**: the target constants are 1995–2026 sample means of ratios that
trended, so the pure steady state is the *average economy of those thirty years*. From launch, relative to potential: mining investment
**+54 %**, non-mining investment **−26 %**, government **−16 %**, exports **+15 %**, imports **−20 %**; +1.9 % is only the net.
Launch-window distances from target: `AU_IB_M` −71 %, `AU_IG` +30 %, `AU_M` +16 %, `AU_IH` −16 %, `AU_G` +14 %.

- 'hosts' (the ruled default) carries host *residuals*, which park a level at `target + r/ecm` — unrelated to today's ratio — and
  carries them on the cyclical hosts too, hence its u-gap −0.98 pp and FX gap +36 %.
- An integrating policy rule (ρ = 1, diagnostic) does **not** close it: R0's u-gap does not respond to the policy rate at all
  (−0.095 either way, rate to +0.96 %/q); with the employment target wired to the demand gap it needs **+8 pp** on the policy rate.
- **Built, opt-in, inert by default: `TWIN_RES_CARRY=rebase`** (`twin_baseline.m`, ROW N1.6b) — each real demand target is re-based
  at its launch-window mean distance (add-factor on the *target's* residual, so `AU_TB_GAP`, which is *defined* from those distances,
  closes; a first draft on the *host* left the FX gap at +18 %), nothing carried on the cyclical/nominal hosts. With the demand-gap
  accumulator re-centred at launch (it launches at an arbitrary −3.8 %): FX gap −0.01, trade gap +0.01, `AU_YHAT_NM_DEM` −0.9 %,
  but `AU_Y_GAP` −1.7 %, `AU_U_GAP` −0.24 pp, and components still migrate (non-mining investment −12.6 %).
- ⚖ **This needs the principal.** A sensible unconditional steady state is a baseline-design decision (which ratios are structural,
  which window, whether targets gain trend terms as ECB-MC's do), not a bug. The evidence is in `ROW_N1_10/`.

**→ Continued at register §1.-489:** target 1 now CLOSES in R0 under the rebased baseline plus two calibrated steady-state scalars
(`dd_twin/probes/unconditional_close.m`); HY and MCE solve on it and come close, not closed; the state-shift variant breaks the MCE terminal seed.

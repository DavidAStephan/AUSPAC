<!-- model-sha1: 43d1771b820a893a75dda24622978c90bdb5a6d0 | repo-head: 735e862 | flags:  | written: 2026-11-02 -->
# Why a fuel price rise barely reaches consumption and GDP (Tier 0, R0, no model change)

The principal, 2026-11-02: "investigate the oil one, it seems strange given oil price->consumer prices->reduce real incomess".
Arm `oil_10pct_8q_ruleoff_neerw` (fuel +10 % for 8 q, then 0.9; rate and nominal rate held) and `oil_10pct_sustained_fxfix_neerw`. Evidence in `evidence/`; the dumps are not tracked, rerun `comparator_arms_probe` with COMPARM_ONLY and COMPARM_DUMP. Control: the replay reproduces the dump exactly on both arms (max|dC| 0.00).

## The chain, link by link
| link | measured, 8q arm | read |
|---|---|---|
| fuel -> import energy price | +10 -> +8.8 | works |
| -> energy CPI | +3.2 | works |
| -> CPI, year-ended | +0.35 (FR-BDF +0.25 / +0.20) | works, larger |
| -> consumption price, level | +0.21 at Q4 | works |
| -> real labour and household income | -0.17, -0.15 for two years | works |
| -> consumption | -0.03 trough | breaks here |

The size is coherent: imports 23.7 % of GDP times P_M +0.42 is a 0.10 % of GDP loss; consumption 51 % of GDP times +0.21 is 0.11 %.

## Why it breaks
1. The consumption target does not read the level of real income. Its income anchor is potential output. A real-income fall reaches consumption through the lagged CHANGE of the wage bill (0.18, -0.024 at Q2-4), then the EC at 0.12 pulls consumption back to a target that has not moved much.
2. The import trading-gain term (DB5.3) is live but small: OCOR -0.024 against income -0.15. It reads the import price relative to the consumption price, on 0.51 of imports.
3. The real-rate story of section 1.-724 no longer carries it: the target's real-rate legs (+0.038 at Q4) cancel against their expectation term (-0.036).

## Why GDP does not move
At Q4 consumption takes -0.016 pp of GDP and imports add +0.012; at Q8 -0.013 and +0.014. Imports fall -0.07 %, about what the relative energy price leg gives (-0.0095 x 8.4 % = -0.08 %) [inferred from that arithmetic; not stripped]. So GDP rises where consumption falls: imported fuel is treated as replaced by domestic output. Business investment is +0.02 against FR-BDF -0.35 / -0.15, and the VA price hardly moves [not decomposed].

## What closes it: tests
Target leg w x AU_YH_INC_AGG outside the PAC expectation, as R383 built it (`tools/oil_strip.m`).
| w | C trough, 8q | GDP trough | unemployment peak | C trough, sustained |
|---|---|---|---|---|
| 0 record | -0.032 | -0.011 | +0.005 | -0.047 |
| 0.266 (R383 estimate) | -0.053 | -0.016 | +0.008 | -0.074 |
| 0.5 | -0.078 | -0.022 | +0.010 | -0.102 |
| 1 | -0.137 | -0.042 | +0.016 | -0.172 |
FR-BDF: consumption -0.23 / -0.20, GDP -0.20 / -0.18, unemployment +0.105 / +0.077. Even w = 1, beyond the estimate, leaves GDP at about a fifth. So the consumption link alone does not close the GDP gap; imports take up most of the demand fall (-0.072 -> -0.164 at w = 1).

## Fuel's weight in imports
`au_wm_e` = 0.05 is PORTED-BY-VALUE (unverified), from the reference's `w_m_e`, and no source is recorded. DFAT 2024-25: refined petroleum A$43.8bn of A$629.9bn goods and services imports, 7.0 %, before crude. Sensitivity at 0.08 with `au_gamma_m_e_w` scaled (a parameter switch, deviations only, not a re-estimate): P_M Q4 +0.42 -> +0.68, income -0.15 -> -0.20, consumption -0.032 -> -0.046, imports -0.072 -> -0.117, GDP unchanged at -0.011.

## Limits
R0 only. The income leg was fed through the host residual, so its PAC expectation does not see it. R383 killed the level leg on MCE eps_tot_perm (D3, D2'), a permanent double count of the trading gain; that arm was not rerun here, and any build must carry that test. FR-BDF's own mechanism was not decomposed, so what carries its GDP fall is unknown. The combination of w and 0.08 was not run.

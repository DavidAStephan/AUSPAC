# Audit 3, part B: stocks and level memory across the whole model (agent read, 2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

A read-only subagent's report, kept as received. Asked for by the principal on 2026-11-17 ("do another audit of the other blocks ...
equations that might have the same issues as you have uncovered in the last few days and/or ... very different target variables
structures/PAC structure compared to ECB/FRBDF"). Basis: `auspac/model/consumption_joint.mod`, joint 76ed80cb5fc7 (the light record
IHKL1). Line numbers are each equation's name-tag line. Not re-verified line by line by the main session; nothing was run.

## 1. Stocks and what returns them

| Stock | Accumulation | Decay /q | Return after a temporary shock | Half-life | Read by | Known? |
|---|---|---|---|---|---|---|
| `AU_KB_NM` non-mining business capital | L3266 `(1-au_delta_k)*KB_NM(-1)+AU_IB_NM` | 0.0134 | **None on the stock** [stated]. `AU_IB_NM_O = const + AU_ELS_L(-1)` (L2540) is a flow target; the stock term `au_binv_kacc*AU_Q_GAP(-1)` (L2537) is wired with `au_binv_kacc` at zero | 37 q as a share of the growing path, 51 q on depreciation alone | `AU_K` -> `AU_YSTAR_L` (L3248); `AU_QN_NM_L` market potential (L3278) | Partly. Pull dropped by R248 (§1.-862; disclosure 42: data -0.035, t -2.35). Tail pinned as the R96 slow-mode family. No text says the stock does not rebuild |
| `AU_KM_L` mining | L2447, L2471 | 0.0154 | **Yes**: `au_ib_m_kgap*AU_KM_TGAP(-1)` (L2438), 0.054 | about 23 q, mildly oscillating | `AU_QNM_CYC` -> mining output, `AU_HH_YPOT`; `AU_OWN_N` | Yes: row 1.5, disclosure 74 |
| `AU_K_G_L` public | L3053, L3056 | 0.01229 | **None**: `AU_IG` corrects to a flow target (L3050, 0.05) | 39 q | `AU_QN_NMK_L` at 0.108 (L3221) | Not found in disclosures; `AU_IG` is in the R96 family |
| `AU_KB_AG` farm | L3269 | 0.0134 | Not applicable: `AU_IB_AG` is exogenous | n/a | `AU_KB` | Disclosure 63 |
| `AU_NFA_GDP` | L2639 | 0.025 less interest 0.0067 | Imposed decay (ported); exchange-rate leg negligible | 38 q own root | `AU_S_GAP`, `AU_INC_OUT_GAP` | Yes: open `lr_pin` rows (R436, R96), §1.-1163 |
| `AU_W_G_GAP` public wealth | L3107 | none | Tax rule reads it (L3089) | about 7 q [inferred] | tax rule, `AU_B_G` | Sound |
| `AU_FWSTOCK_GAP` | L3200 | 0.05 (ported) | Decay, plus saving reads consumption | 13.5 q | `AU_WEALTH_GAP` -> consumption target | §1.-1009 |
| `AU_IV_STOCK`, `AU_S_AGS` | L3314, L3326 | 0.255, 0.48 | Own decay | 2.4 q, 1.1 q | GDP identity | E2 (farm) |
| Relative price levels | integrate inflation less the anchor | n/a | Each has a level correction; slowest `au_b_ecm_pib` 0.0119 and `au_pmne_ecm` 0.018 (both estimated) | 39 q, 33 q | `AU_RP_K` -> user cost | Not flagged |
| `AU_W` wage level | L2957 | n/a | No own correction; prices correct to the wage-based target at 0.05 | fast | price target | Check X EXPECTED; `AU_RW_L` rows open under R436 |

Inert, with no reader [stated]: `AU_W_H_GAP`, `AU_W_F_GAP`, `AU_W_N_GAP`, `AU_GOV_DEBT_RES`, `AU_B_ROW`, `AU_CP_GAP`, `AU_IB_STAR_L`,
`AU_DLN_KAGG`, and `AU_LEV_NFC_GAP` with its two spreads.

Measured tail [stated: the TGF2 long-run report, two landings old], temporary rate shock, R0, at Q100 / Q160 / Q200: `AU_KB_NM`
-0.106 / -0.029 / -0.011 % (0.979 a quarter); `AU_YSTAR_L` -0.021 % and GDP -0.015 % at Q100.

## 2. Growth-differential gaps and unanchored integrators

| State | Equation | Level it stands for | Persistence | Reader | Known? |
|---|---|---|---|---|---|
| **`AU_YHAT_NM`** | L3335 `au_rho_ynm*YHAT_NM(-1) + AU_EPS_Q + AU_YHAT_DOM - ...`; `AU_YHAT_DOM` (L3332) is weighted demand growth less trend | Non-mining output gap | 0.3 (ported), half-life 0.6 q | `AU_IB_NM_HAT` (L2552; 0.306, long-run 1 in the investment target); `AU_IH_HAT` (L2687); the expectation vectors of every host in R0 and HY | Symptom only: §1.-1001; R355 files a re-specification. No disclosure |
| `AU_D2Y_GAP` | L3176 `0.68*D2Y(-1) + 0.1*AU_TO_GAP(-1)` | Household debt to income, a stock | 0.68 | `AU_DSR_GAP`; `AU_WEALTH_GAP` | Audit 2 D3/D4 adjacent; not named as a non-stock |
| `AU_WEALTH_GAP` housing leg | L3203 `au_kappa_ph*AU_PH_GAP(-1)` | Housing wealth; reads the price, never the stock | n/a | consumption target | Not found |
| `AU_P_QDW_LEVEL` rents | L2705, L2708 | Rent relative price; no scarcity | unit root | CPI level correction, `AU_VN_DW` | Ruled: §1.-1092/-1093 |
| `AU_P_QM_L` | L2909, L2915 | Mining value-added price; no level correction | unit root | `AU_VN_M` | Not found; sound unless its residual is shocked |
| `AU_BUF_M` | L3008 | Unsold mining output: a flow into inventories with no stock behind it | n/a | `AU_IV_L` | Farm analogue is E2; mining not found |

## 3. Ranking (the agent's)

1. **`AU_KB_NM`: the dwelling stock defect exactly.** Flow target, perpetual inventory, stock term switched off; lowers aggregate
   and market potential for a decade. Caveat: R248 is a principal ruling against a wrong-signed estimate (on `AU_Q_GAP`, which mixes
   in the user cost). Test: the pure stock gap in the data, as `ih_target_t0` Part 5; then a gap-form term in Tier D.
2. **`AU_YHAT_NM`: the level-memory defect, and wider.** The business-investment target's only activity leg, part of the dwelling
   one, and the R0/HY expectations read a state that forgets a level gap in two quarters. Test: swap for a level gap in the two hat
   laws, as N1.13 did for hours.
3. **Household balance sheet.** Debt is not a stock; housing wealth ignores the number of houses.
4. **Public capital and NFA.** Depreciation-only or imposed clocks of about 38 q.

## 4. Checked and sound (the agent's)

Mining capital and capacity; the fiscal stock and its stabiliser; inventories and farm stocks; every consumer, investment, export and
import price level has a level correction; house prices; the exchange-rate level; the commodity price; the hours, labour-force and
hours-per-worker gaps read levels; capital growth forms are exact linearisations.

One discrepancy the agent raised: the dwelling half-life on depreciation alone is 24 years; as a share of a growing path it is 13.6
years, yet the two readings in `ROW_OI.md` fit depreciation alone, which suggests dwelling investment itself stayed below its path.

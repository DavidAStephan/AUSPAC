# Audit 3, part A2: business and mining investment, capital stocks, inventories, prices and deflators (agent read, 2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

A read-only subagent's report, kept as received. The joint was rebuilt while it read (the imputed-rent row's battery; its values were
re-read on that object, sha 86584c25). Line numbers are for that build. Reference pages are PDF pages. Not re-verified line by line by
the main session; nothing was run.

No dwelling-type defect in the capital stocks by this reviewer's reading: non-mining has no stock term, but neither do the
references. The two findings that matter are in the price target (F1) and the investment target's scale (F2).

## Ranked findings

| id | Equation (joint) | What AUSPAC does | What the references do | Why it matters, size | Disclosed? | Settling test |
|---|---|---|---|---|---|---|
| **F1** | `AU_PQ_O`, `AU_KDEEP`, `AU_YSTAR_L` | Price target = `log W - PROD_LAB - 1*KDEEP(-1)`, where `KDEEP = YSTAR - ELS` is whole-economy potential on total capital `AU_K = AU_KB + AU_KH` [stated]. Non-mining business capital is 44 % of `AU_K`, dwellings 39 %, mining and farm 16 % [stated: launch levels in a scratch dump of an older record]. | FR-BDF eq (38), wp736 p.39; 2026 eq (4), p.31: the target reads the market sector's return on capital, which reduces to `w - e - (1/sigma)(q - e - n)` [inferred, algebra]. | Two departures: coefficient 1, not 1/sigma = 1.86; and economy-wide capital, not `AU_KB_NM`. A 1 % rise in non-mining capital lowers the target 0.15 %; trend unit labour cost of the market sector gives 0.35 %, the CES form 0.65 % [inferred]. Dwelling or mining capital of +1 % of `AU_K` lowers the market price target 0.35 %, a channel with no counterpart. Shocks: permanent user cost, term premium, company tax, commodity arm. | Partly. Line 72(e) and line 60 give the form, not the coefficient or the capital object. R424 (§1.-1154) dropped the K/E term for baseline drift; row KD's deviation form removes that objection. | Tier D patch: `KDEEP -> (AU_QN_NM_L - market ELS - ref)/au_ces_sigma`, with `DEV_MCE=1`. Read the real wage on a permanent user-cost arm and R0 long-run rows. |
| **F2** | `AU_IB_NM_O`, `AU_IB_NM_TARGET`, `AU_IB_NM_HAT` | Target = const + 1*`ELS(-1)` + HAT. HAT = 0.694*HAT(-1) + 0.306*(`YHAT_NM(-1)` - 0.2169*`RKB_GAP(-1)`), so sigma = 0.5366 on the log user cost. The 0.694 and sigma are ported; the stock term's loading is zero [stated]. | FR-BDF eq (63), p.64, and 2026 eq (44), p.53: `q - sigma*log rKB(-1)` on actual value added (sigma 0.53 / 0.4951). ECB-BASE eq (13), p.19, and ECB-MC eq (10)-(11), p.36: `(g+delta)*S*Y/UC`, unit elasticity, actual output. | Trend labour carries no capital, so the long-run capital response to a permanent user-cost change is sigma = 0.54. On capital-inclusive output it is sigma/(1-alpha) = 0.826 [inferred]. The block report (lines 171-187) still says the scale is potential output and prints 0.8255 (stale). | Qualitatively: line 42 (actual output tested, broke W3e) and line 34. The 35 % shortfall is new. | Tier D: add capital-inclusive market potential to `AU_IB_NM_O` in deviation form (row KD's device), `DEV_MCE=1`; read W3e. |
| **F3** | `AU_PQ_HAT`, `AU_PQ_TARGET` | Target adds 0.01*HAT; all six HAT loadings are ported. The wage enters as a level in `AU_PQ_O` and again as a growth gap in HAT. The output and unemployment legs are about 1000 times weaker [stated values, inferred comparison]. | FR-BDF eq (44) / (16), pp.45 / 32: the target is p* alone. | HAT was built for the old price-path target; its place was to be "read, not assumed" and no such read was found. Small on a wage shock. | Not found in DISCLOSURES. | `DEV_SET="au_pq_hat_tw=0"`, R0 panel and cost-push arm. |
| **F4** | `AU_IB_M`, `AU_KM_TGAP`, `AU_DLN_KM` | Flow error-correction 0.03 (calibrated) plus 0.0544*(target - stock), t 0.75. A displaced mining stock returns with a half-life of about 24-27 q, on a complex root of period about 45 years and 8-9 % overshoot [inferred]. | No mining counterpart. | The stock rebuilds, unlike dwellings before row IHK. The slow cycle is a product of two weakly identified speeds. | Line 68 (row 1.5) discloses the term, not the root. | Eigenvalues from the existing probe at the next battery. |
| **F5** | `AU_IB_M_O` | No user cost in the mining target; the rate reaches it only through the A$ commodity price. Mining is 19 % of business investment [stated]. | n/a | Dilutes the aggregate response, already below its band. | Register only; no DISCLOSURES line. | None needed; disclose. |
| **F6** | `AU_EN_IG`, `AU_PI_G` | Public investment is valued at the government consumption deflator: 0.831*wage + 0.169*VA price, no import content. | FR-BDF eq (92), p.86, nets efficiency growth, so it has no drift. | The Baumol drift of line 5 (0.09 pp/q) is carried into public investment prices. | Drift: line 5 (R110). The valuation: register §1.-929 only. | Decision, not a test. |
| **F7** | `AU_PI_M_NE` | Estimated pass-through 0.647 on impact, 0.73 after the own lag; ported long-run weight 0.56; error-correction 0.018 (38 q half-life). | FR-BDF: short-run and long-run weights from one estimate. | Pass-through overshoots its long run and unwinds over decades. | Line 61 (1a) says no weight cointegrates; the overshoot is not stated. | Re-estimate with the long-run weight free; compare 0.56. |

## By block (the agent's)

**Non-mining investment.** In the long run the composite target is FR-BDF's (unit scale, -sigma on the user cost). It differs in two
disclosed ways: the scale is trend labour, and output and the user cost arrive smoothed at a ported 0.694. The user cost has its own
estimated partial adjustment (0.89). The error correction closes on what the expectation forecasts. Speeds: EC 0.07 (FR-BDF 0.085 /
0.096; ECB-BASE 0.169; ECB-MC 0.115-0.405), lags 0.33 and 0.11 and accelerator 0.78 (FR-BDF 2026: 0.33, 0.11, 0.69).

**Capital and inventories.** `AU_KB_NM` is an exact perpetual inventory. A displaced stock returns only through depreciation and
growth: half-life about 36.6 q, perhaps 27 q with the pull through the output gap [inferred]. Potential reads the stock in the same
quarter (elasticity about 0.35). FR-BDF eq (32)-(34), (63) and ECB-BASE eq (12)-(13) have no stock term either, and Australian data
reject one (-0.035, t -2.35), so this is not a defect against the references. Inventories are a stationary stock ratio.

**Mining.** The target is AUSPAC's own: 0.995 on the A$ commodity price, 1 on trend labour. The capital law integrates correctly.

**Prices.** The host matches FR-BDF 2026 (EC 0.05, demand leg 0.09), own lag 0.585 estimated. The target is trend unit labour cost
at unit coefficient, the Cobb-Douglas frontier beside a sigma = 0.54 production function (F1).

## Checked and found clean (the agent's)

Short-run homogeneity and the level anchor of the consumption, business-investment, dwelling-investment, three export and non-energy
import deflators (weights sum to one); user-cost legs scaled to its speed; visible `/100` bridges; the zero parameters are all ruled or
disclosed. Not traced: whether the mining and farm inventory buffers stay bounded after a permanent capacity change.

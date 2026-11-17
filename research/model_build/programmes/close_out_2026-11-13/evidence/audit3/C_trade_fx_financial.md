# Audit 3, part C: trade, exchange rate and financial blocks (agent read, 2026-11-17)

<!-- model-sha1: 76ed80cb5fc7d0199f22db172600a4cbe6a87a76 | repo-head: 609bb05 | flags:  | written: 2026-11-17 -->

A read-only subagent's report, kept as received. Line numbers in the joint are approximate (it was rebuilt while the agent read); use
the variable names. Reference pages are PDF pages. Not re-verified line by line by the main session; nothing was run.

## Ranked findings

| id | Equation | What AUSPAC does | References | Size, and on which shock | Disclosed? | Test |
|---|---|---|---|---|---|---|
| T1 | `AU_X_NR`, `AU_X_NR_O`; `AU_X_RES_O`, `AU_X_AG_O` | Only non-resource exports read the real rate: long run 0.811, same-quarter 0.262 x 0.811 = 0.21, correction 0.0499 a quarter. Resource and farm targets are mining and farm output: elasticity 0 [stated]. Launch volume shares 0.411 / 0.542 / 0.047 [stated]. | FR-BDF 2019 eq. 70-71, Table 4.6.20, p. 74: -1.27 on the relative export price, speed 0.15. FR-BDF 2026 eq. 104-105, pp. 83-84: -1.10, 0.14. ECB-BASE eq. 28-29, p. 26, Table D.7, p. 98: -0.54, 0.072. ECB-MC eq. 19-20, pp. 40-41, Table 5, p. 62: -1.03 to -1.16, 0.10. All on TOTAL exports. | Total exports per 1 % real appreciation: -0.087 at Q1, -0.139 at Q8, -0.333 long run. FR-BDF, after export-price pass-through: about -0.5 to -0.6 at Q8, -0.76 to -0.93 long run [inferred]. Monetary shock: about -0.07 %, the record's -0.05 to -0.09. Non-resource exports' own elasticity matches the references; the gap is the 59 % with none, plus the speed. | Sizes yes (line 69; review A4). This decomposition is new. | Tier D: give resource exports a short-run price term, or accept as design and say so in line 69. |
| T2 | `AU_X_NR_O`; `auspac/blocks/exports.m:93` | The 0.811 is the reference's TOTAL-export elasticity 0.3928 (ported) divided by 1 - 0.5158. The share is 0.411 since the farm split, so the total delivered is 0.333, not 0.393. No free estimate on the dd series; the target has no trend. The speed is estimated on this ported target: 0.016, 0.0499, 0.014 across three samples [stated]. | Every reference target has a market-share term: FR-BDF, ECB-BASE time trend (Table D.7), ECB-MC export trend (Table 5). | The dwelling pattern: a speed estimated on a ported target that does not cointegrate. A missing share trend biases the speed toward zero [inferred]. | Non-cointegration: line 62. Unstable speed: line 69. Missing trend: new. | Re-fit the target with a free elasticity and a trend; read the ADF statistic and the speed. |
| T3 | `AU_X_NR_O`, `AU_S_BAR`, `AU_FEER_L`; arm `eps_wdr` | World demand reaches non-resource exports only, and the equilibrium rate offsets it: about 0.21 on total exports. The arm moves `AU_WDR_L` alone; `AU_YHAT_US`, which drives commodity prices and the US rate, is separate [stated]. | Unit elasticity everywhere; FR-BDF 2026 exports +0.97 % on impact (p. 103). | Record +0.15 against the band 0.34-0.95. | Size: lines 12, 69. The cause, and the unlinked US gap: new. | A linked arm (world demand plus the US gap), read not walled. |
| X1 | `AU_PV_I_UIP` (R0) against the forward files | R0 loads the US rate at -0.08 for the current quarter, plus a belief leg `AU_BS_YHAT_US(-1)/100 x 0.0427` minted in the reference, where the US rule read a FRACTION gap. Row RV2.2 removed the bridge in the live `AU_I_US` rule but not here. | FR-BDF sums the foreign rate path in full (eq. 104, 108, pp. 94-95). | Per 1 % US gap the forward present value is 0.155, R0's 0.040: A$ impulse +0.29 % against +0.075 % [inferred]. No probe shocks the US gap, so nothing reads it. | RV2.2 covers the live rule only. New. | Tier D R0 against MCE on the US gap's residual; re-mint or read the live gap. |
| T4 | `AU_X_NR`: the US-gap term | Ported impact value 0.022 (the reference's own comment: "insig"), kept when row 1.7b re-estimated the speed from 0.3749 to 0.0499. | No reference has an activity-gap level in export growth. | The loading-against-speed class: a sustained 1 % US gap moves non-resource exports 0.91 %, was 0.12 % (7.5x). | No. New, small. | Include it in the 1.7b regression; drop it if \|t\| < 2. |
| F1 | `AU_HH_COR`: `au_c_dsr`, `au_c_dep` on changes of the debt-service and deposit-income gaps | Ported impact loadings ("insig, right-signed" in the archive) on a host whose speed moved from 0.2006 to 0.12. They enter as differences with nothing in the target. | Not checked in the reference papers. | Per +100 bp: consumption -0.046 % at Q5 of the -0.20 % trough, then positive after Q15 [inferred, partial simulation]. | No. | Tier D with both loadings at zero. |

## Block by block (the agent's)

**Trade.** The forms match the family: level targets, unit demand elasticity, growth-form error correction. Imports: relative import
price -0.79 (estimated), speed 0.15 (estimated), same-quarter demand 1.0, plus 0.86 x the demand gap in the target (no counterpart);
references FR-BDF 1.11 / 0.19 / 1.91 and 1.05 / 0.12 / 1 in 2026, ECB-BASE -1.17 / 0.084 / 1.69, ECB-MC -0.30 / 0.094 / 1.50.
Exchange-rate elasticity of imports: 0 at Q1, -0.42 at Q8, -0.45 long run. Import deflator: competitor weight 0.56 (ported), impact
0.647, speed 0.018. The non-resource export deflator's foreign-price weight is 0.52, against 0.27-0.31 in FR-BDF and 0.27 in ECB-BASE.
The competitiveness measure is the competitor price over the VA price, not the export price, so 0.81 is equivalent to about 1.7 on the
references' measure [inferred].

**Exchange rate.** One law in all three regimes: the gap decays at 0.225 a quarter (ruled; free estimate 0.947) with momentum 0.21,
less 1.85 x the UIP present value. R0's present value is the ported belief literal; MCE and HY use a discounted average. Level
anchor: `AU_S_BAR`. Size per +100 bp: -0.56 % (R0), -0.61 / -0.65 (MCE / HY), inside FR-BDF's 0.40 to 0.72. **The exchange rate is
not why exports are small.** R0 reacts a quarter late, as FR-BDF 2019 did.

**Financial.** Nothing new of size. Rule: long run 1.02 on inflation, -0.34 on unemployment. Lending rates all ported: mortgage
pass-through 1.0 at 0.21 a quarter. User cost: long-run pass-through 1.0 imposed. Dead ends with no reader: the corporate spreads and
leverage gap.

## Checked and found clean (the agent's)

Unit bridges (the real-rate-in-price identity, the user cost, debt service, the NFA loading, every `/100` in the two present values
other than X1); the level states `AU_FEER_L`, `AU_ABS_L`, `AU_WDR_DD`, `AU_PCM_F_L`; R0's own-rate loading within 10 % of the
rule-consistent value. Not a defect: the -18.6 % launch gap is held by add-factor.

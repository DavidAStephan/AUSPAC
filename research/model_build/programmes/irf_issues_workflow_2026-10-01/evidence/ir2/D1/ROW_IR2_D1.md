<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 67313c58 | written: 2026-10-06 (IR2.D1: M5; Tier 0; nothing built) -->
# ROW IR2.D1 (M5) — an imported-fuel price rise is expansionary

Evidence: `terms_AU_HH_COR.txt`, `terms_AU_HH_TARGET.txt`, `dev_target_inputs.txt`, `switch_pi0.txt` (dumps `evidence/probe/d1_oil`,
`d1_oil_pi0`, `d1_tot`, `d1_tot_pi0`, R0; identity residuals ≤ 2.2e-10). Prior measurement of the same mechanism: MW2.2 "F5"
(`research/model_build/programmes/model_weaknesses_workflow_2026-09-29/rows/ROW_MW22.md` §2, register §1.-707), CS1 ruling R155 (§1.-709).

## 1. Finding `[stated]`
`oil_10pct_8q_ruleoff` (rule and FX held): consumption +0.044 @1, +0.048 @2; GDP +0.040 @3 (R0/HY; MCE +0.013). Sustained (rule on):
consumption −0.02 @99, against the papers' −0.17..−0.26. Fuel reaches no export price (IR0.4).

## 2. Decomposition `[stated]`
- Consumption's rise is the ECM toward a target that jumps at impact (+0.045 of +0.044 @1).
- The target's jump is ONE term: `AU_PI_GAP·au_c_tw_pi_live` = **+0.222 @0** (headline CPI inflation +0.194 %/q from the fuel price; the
  weight 0.01146 is the inflation half of the target's real-rate pair, `au_c_tw_i_live` = −0.01146). With the nominal rate held, higher
  headline inflation reads as a lower real rate.
- Real-income terms exist and are small: the labour real-wage share −0.015..−0.039, the trading-gain anchor (`OCOR_L`, mining VA deflated by
  consumer prices) −0.001..−0.003, `PV_YH` +0.001..+0.002.

## 3. Switch `[stated]` (`switch_pi0.txt`)
With `au_c_tw_pi_live = 0`: fuel 8q consumption −0.001 @1, −0.004 @2 (was +0.044/+0.048); sustained −0.002..−0.016; the CONTROL (commodity
EXPORT price, `eps_tot_perm`, whose rise should raise income) keeps its sign and size (+0.53 → +0.52 @40). GDP stays slightly positive
(+0.017 @3) — the import response, not consumption.

## 4. Classification `[inferred]`
H5-a CONFIRMED: the expansion is the target's real-rate leg reading HEADLINE CPI inflation, so a fuel-price LEVEL shock lowers the
perceived real rate while the rate is held — MW2.2's F5 mechanism on a different shock. H5-b CONFIRMED as an absence: the target has no
channel by which an import-price loss lowers real disposable income in LEVEL; the export side has one (the DH5 trading gain, DISCLOSURES
line 4), so the import side is asymmetric. Not a code defect: a specification gap, and the term's size is ruled (R155 keeps FR-BDF's
semi-elasticity anchor; `alpha_c_r = 0` is CLOSED and untouched here).

## 5. Candidate menu for IR3.D (R163's bar applies to any build: consumption sign restored on the fuel arm in R0, HY and MCE; D3 unchanged)
| candidate | kind | touches | measured so far |
|---|---|---|---|
| (a) disclose: "an imported-fuel price rise RAISES consumption while the rate is held (the target's real-rate term reads headline inflation) and there is no real-income loss channel for import prices" — extend DISCLOSURES line 11 | disclosure | none | numbers above |
| (b) the target's real-rate term on UNDERLYING inflation (the anchor `AU_PIBAR`, or core CPI) instead of headline | specification | the target's rate pair structure (R155 kept its SIZE; the inflation object is a separate question) and the consumption PAC literals (C-PV) | the term-off switch bounds it: consumption ≈ 0 on fuel (sign restored to ≤ 0 in R0), control unchanged |
| (c) a real disposable-income LEVEL channel symmetric with the trading gain: an import-price loss lowers real household income in the target (MW2.2's candidate (c), already on the feature ledger) | specification / design row | the consumption target and its minted literals (C-PV) | not measured; it is what would carry the papers' long-run fall |

**Recommendation:** (a) now. (b)+(c) together are the like-for-like fix; they are a design row that changes the consumption target, so
they go to the principal as a scoping row (like IR6.1), with R163's bar fixed in advance.

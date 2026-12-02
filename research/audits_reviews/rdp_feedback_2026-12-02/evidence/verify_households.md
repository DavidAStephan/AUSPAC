<!-- model-sha1: 547db798bba715a568f42edc3f393555f5fa09b0 | repo-head: 39a2efe | flags:  | written: 2026-12-02 -->

# Verification of the external review against the compiled model: households

Area: consumption, income, the household stocks, dwelling investment, rent in consumption and in the CPI.
Comments 38, 203, 321, 105, 108, 252, 270, 300, 293, 210, 30, 97, 107, 197, 110, 340.
Read-only pass, no MATLAB. `J` = `auspac/model/consumption_joint.mod`, `M` = `auspac/model/consumption_joint_mce.mod`.
Values are from `python3 auspac/aux/model_facts.py <name>` on joint 547db798bba7. Each claim is marked [stated] (read in code, a
report or a calculation shown here) or [inferred].

## Summary

| n | title | verdict | importance |
|---|---|---|---|
| 38 | rent in household consumption | PAPER-ONLY | low |
| 203 | rents twice in headline CPI | MODEL-DEFECT (latent) | low |
| 321 | dwelling surplus in liquid saving | PAPER-ONLY | low |
| 105 | deflation convention in the stocks | MODEL-DEFECT | medium |
| 108 | basis for matching the wealth sensitivities | DESIGN-CHOICE-RULED, new argument | medium |
| 252 | potential output in the income anchor | TEST-NEEDED | medium |
| 270 | sensitivity to the wealth propensities | TEST-NEEDED | medium |
| 300 | NFA term and household saving | DESIGN-CHOICE-RULED | low |
| 293 | income forecast correction across lags | TEST-NEEDED | medium |
| 210 | backward income forecast outside the belief VAR | PAPER-ONLY | low |
| 30 | MCE consumption growth correction | MODEL-DEFECT (MCE no-shock level) | medium |
| 97 | dwelling speed and the omitted trend | DESIGN-CHOICE-RULED | low |
| 107 | mortgage cash-flow transmission | EMPIRICAL-CHECK-NEEDED | medium |
| 197 | reference-path terms and historical fit | DESIGN-CHOICE-RULED | low |
| 110 | trading-gain term on history | EMPIRICAL-CHECK-NEEDED | low |
| 340 | scope of the income cancellation | PAPER-ONLY | low |

Three things in this area were not in the review and came out of checking it:

1. The posted mortgage rate's law is ported and contradicts the data it now reads (comment 107).
2. The household stock ratios changed denominator between the spec and the landing, so the "RBA panel" propensities that failed the
   forward wall were about 1.3 times the panel's elasticity for housing (comments 108, 270).
3. With the landed income-expectation correction, R0 consumption reaches 8 % of a permanent income change after a year and half after
   five years in partial equilibrium, slower over the first four years than with the correction off (comment 293).

---

## 38. Rent in household consumption: PAPER-ONLY (low)

**What the model does.**
- `AU_HH_COR` on history is TOTAL household final consumption, rent included: `auspac/data/build_dbase.m:134`
  `AU_HH_COR = T.au_consumption_cvm / M_PER_BN;`, and `data/make_manual_data.m:14` names the series ABS 5206 A2304081W (HH FCE, CVM). [stated]
- Trend rent is carved out of it wherever rent needs its own rate: `J:3617` `au_n_cnr*(AU_HH_COR-AU_C_RENT_K)+AU_C_RENT_K*au_n_crent*exp(AU_YHAT_DW_GAP*au_chi_csup)`;
  `J:3854` `au_tlsp_cnr*(AU_HH_COR - AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K`; `J:3620` `AU_C_RENT_K = AU_Q_DW*exp((-AU_YHAT_DW_GAP))/au_od_rent`. [stated]
- Disclosure 81 (`auspac/scenario/DISCLOSURES.txt:87`) says it in words: "rent is inside the consumption the target explains". [stated]

So the host includes baseline rent, and the product-tax split (B429, B431) and the non-market demand bridge (B351, B352) are coherent.
The paper's label "consumption excluding rent" (`documentation/rdp/main_slim.md:458, 2883, 2917, 9982`) is what is wrong.

**The residual the reviewer half-saw, already disclosed.** The cyclical part of rent is treated three ways:
- `J:2537` `AU_DLN_C = diff(log(AU_HH_COR))+au_chi_csup*au_s_crent*(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1))`: the demand indices add the WHOLE dwelling gap's change;
- `J:3665` `AU_YER = AU_HH_COR + ... + AU_C_RDEV` with `J:3851` `AU_C_RDEV = AU_Q_DW*(1 - exp(-AU_DWS))/au_od_rent`: GDP(E) adds only the SHOCK component `AU_DWS`;
- `J:3755` `AU_EN_C = AU_HH_COR*exp(...)`: nominal consumption adds neither.
The endogenous part of the gap (`J:3542`, `au_beta_dw_c` 0.053 on last quarter's demand gap, persistence 0.945) is therefore in the demand
indices and in dwelling value added but not in GDP(E), and market value added, the residual (`J:3692`), gives it up one for one.
Register §1.-552 (row IGDW) discloses it: "the gap's demand-leg component is not delivered". Size [inferred]: per +100 bp the dwelling gap
is of order -0.1 %, times `au_s_crent` 0.2176 times `au_w_c` 0.55, about 0.01 % of GDP.

**Action.** None for the model. Paper: `AU_HH_COR` is household consumption including rent at its trend; cyclical rent is added outside the host.
Optional Tier D read (one equation, `J:2537`): `(AU_YHAT_DW_GAP-AU_YHAT_DW_GAP(-1))` -> `(AU_DWS-AU_DWS(-1))`, the reading register §1.-552 took.
Predicted: no class cell moves by more than 0.02.

---

## 203. Rents twice in headline CPI: MODEL-DEFECT, latent (low)

**What the model does.**
- `J:3149` `AU_PI_AU = AU_PI_AU_FOOD*au_cpi_w_food+AU_PI_AU_EN*au_cpi_w_en+au_cpi_w_rent*AU_PI_AU_RENT+AU_PI_AU_CORE*(1-au_cpi_w_food-au_cpi_w_en-au_cpi_w_rent)`, weights 0.17 / 0.07 / 0.065, core 0.695. [stated]
- `J:3146` core is the consumption deflator's inflation less its food and energy legs; `J:3143` the deflator's error-correction target loads
  `au_pc_wdw*(AU_P_QDW_LEVEL(-1)+AU_PTREND_L(-1))` with `au_pc_wdw` 0.17655, the dwelling content of household consumption from the IO bridge
  (`auspac/blocks/prices.m:2425`, `df_io('dw_c')`). [stated]
- `J:3152` `AU_PI_AU_RENT = au_piss_au+AU_PITAR_DEV+AU_PI_Q_DW+res_AU_PI_AU_RENT`. [stated]

The reviewer's arithmetic is right: the long-run loading of the CPI level on the dwelling price is 0.065 + 0.695 x 0.17655 = 0.188. The
consumption deflator's dwelling content is actual plus imputed rent; the CPI outside its rent group has none, so the proxy for core carries
0.123 of rent exposure the CPI does not have. Weights still sum to one, so homogeneity is not broken.

**Why it is latent.** `J:2909` `AU_PI_Q_DW = diff(AU_PQ_NM_CYC)+au_rho_pdw*(AU_PI_Q_DW(-1)-diff(AU_PQ_NM_CYC(-1)))+au_phi_w_pdw*AU_PIW_GAP+res_AU_PI_Q_DW`
with `au_phi_w_pdw = 0` (imposed, R420, `auspac/blocks/dwelling.m:704`). With that loading zero the dwelling price moves exactly with the
market value-added price unless `res_AU_PI_Q_DW` is shocked, and no class arm shocks it (arms listed in `auspac/probes/class_table_report.txt`).
The split of the deflator target between the dwelling and market prices therefore changes no published response. [stated for the equations; the "no response" is inferred from them]
What does act in every arm is timing: the rent leg passes market price inflation to 6.5 % of the CPI in the quarter, core passes it at 0.318 and then at 0.063 a quarter. That unit loading is ruled (R392, disclosure 48).

**Action.** Disclose that core is the consumption deflator and carries its dwelling content. No clean one-equation fix: the dwelling price
enters the deflator through the level target only, so stripping it from core needs a re-fitted core law. Tier D read of the rent leg's
weight: `DEV_SET="au_cpi_w_rent=0"`; predicted CPI year-ended cells move by less than 0.01 pp.
This also answers comment 244 for whoever holds it: the wage leg in the dwelling deflator is zero in the compiled model.

---

## 321. Dwelling surplus in liquid saving: PAPER-ONLY (low)

**What the model does.** `J:3425` `AU_HH_NLF = AU_HH_YNP+au_hh_sdiv*AU_PROP_H_REAL_GAP+au_hh_sdw*AU_DWH_REAL+4*au_hh_dd*AU_HH_RD/100-4*au_hh_dl*AU_HH_RL/100-au_hh_sc*(log(AU_HH_COR)-AU_ELS_L)-au_hh_sih*(log(AU_IH)-AU_ELS_L)-au_hh_ssup*AU_WT_H_REAL_GAP`;
`J:3401` `AU_DWH_REAL = log(AU_VN_DW)-(AU_P_C_L+AU_P_STAR_L+AU_PADJ_C)/100-...`. [stated]
- The surplus does include imputed rent: it is the gross operating surplus of dwellings owned by persons (disclosure 81; `au_hh_sdw` 0.171). [stated]
- The offset exists: the spending term is total consumption, imputed rent included (comment 38), at `au_hh_sc` 1.083, "consumption over
  non-property income (data share)" (`auspac/model/apply_review_rows.m:511`). The reviewer missed it because the paper calls the host
  "excluding rent". [stated]

**Caveat, true of the model but small.** The offset holds in levels, not in deviations: the host is behavioural, so a deviation of dwelling
value added (the gap, the stock, the shock `AU_DWS`, whose rent `AU_C_RDEV` is outside `AU_HH_COR`) raises the surplus and liquid saving with
no matching imputed-rent spending. Size [inferred]: a lasting 1 % of dwelling value added adds 0.171 % of annual income a year to the flow,
the stock settles near 0.03 of annual income and the target moves 0.03 % at the propensity 0.0095.

**Action.** Paper wording. Optional gap-form Tier D read, `J:3425`: `au_hh_sdw*AU_DWH_REAL` -> `au_hh_sdw*X_AU_DWHREF` (the surplus held on
its no-shock path, baseline untouched). Predicted: no class cell moves by 0.005.

---

## 105. Deflation convention in the household stock equations: MODEL-DEFECT (medium)

**What the model does.**
- `J:3428` `AU_HH_NLA = AU_HH_NLA(-1)/(1+au_hh_g)-au_hh_nla0*(AU_HH_YNP-AU_HH_YNP(-1)+(diff(AU_ELS_L)-au_g_y/100)+diff(log(AU_PQ)))+AU_HH_NLF/4`
- `J:3431` `AU_HH_IFA = AU_HH_IFA(-1)/(1+au_hh_g)+au_hh_ifa0*(au_fw_ve*(...)+au_fw_vb*(...)-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+AU_HH_IFT/4`
- `J:3434` `AU_HH_HA = AU_HH_HA(-1)*(1-au_hh_dep)/(1+au_hh_g)+au_hh_ha0*(AU_DLN_PH-(AU_HH_YNP-AU_HH_YNP(-1))-(diff(AU_ELS_L)-au_g_y/100))+au_hh_sih*(log(AU_IH)-AU_ELS_L)/4`
- `au_hh_g` 0.013 "trend nominal income growth a quarter (CALIBRATED, the 2000-2019 mean)"; `au_g_y` 0.5537 % a quarter; `au_hh_dep` 0.002. [stated]

**The reviewer is right on both points.**
1. *Liquid assets.* Nominal carry-over is correct for a nominal stock. The bracket's `diff(log(AU_PQ))` is the whole of CPI inflation, so
   trend inflation is counted in `au_hh_g` and again in the bracket. That is a constant forcing of `-au_hh_nla0` x 0.00625 a quarter on the
   baseline. It cancels in every response because the target reads `AU_HH_NLA(-1)-X_AU_HHNREF` (`J:2525`) and the law is linear. Level only;
   "read deviations only" is disclosed (register §1.-1194, stated limits). [stated]
2. *Illiquid financial assets and housing.* The exact law of a ratio is a(t) = a(t-1) x (1 + nominal revaluation)/(1 + nominal income growth) + flow.
   The model revalues in REAL terms (the real house-price gap's change, yield changes) and dilutes at NOMINAL income growth. In deviations
   from the baseline the exact carry-over is (1 + real trend revaluation)/(1 + real income growth), so with flat real asset prices:

   | | model | consistent real convention |
   |---|---|---|
   | illiquid financial assets, carry-over | 1/1.013 = 0.9872 | 1/1.005537 = 0.9945 |
   | housing, carry-over | 0.998/1.013 = 0.9852 | 0.998/1.005537 = 0.9925 |
   | half-life of a housing-wealth deviation | 47 quarters | 92 quarters |

   The model's factor is what flat NOMINAL asset prices on the baseline would give. If real house prices trend with real income, as the
   de-trended history implies (`auspac/blocks/dwelling_block_report.txt:230`), there is almost no dilution at all. [stated: arithmetic on the compiled values]
   A second consequence of revaluing on the fixed launch ratio: after a temporary house-price fall the stock ends slightly ABOVE its
   baseline, because the early falls have been diluted when the recovery is added back. [inferred]

**Ruling status.** R458, confirmed R460 (register §1.-1194, §1.-1196); disclosure 87 gives the 1.3 % as calibrated; the apply script
(`auspac/model/apply_review_rows.m:488`) says "The inflation asymmetry (liquid assets nominal, the other two real) is intended and kept".
That covers the bracket, not the carry-over. No record argues for diluting a real-valued stock at nominal growth. The reviewer's argument is new.

**Why it matters and what it may cost.** At the propensity 0.0095 the class peaks will hardly move. The carry-over sets how long a wealth
change lasts, so it reaches the 50-year long-run rows (0.9872^200 = 0.08 against 0.9945^200 = 0.33 of a revaluation left) and wall W3e,
whose bar is 0.99288: a consistent root of 0.9945 or 0.9925 sits at or above it. The nominal factor may be what lets those rows settle. [inferred]

**Tier D edit (gap form, the no-shock path untouched).** `DEV_PATCH`, two equations:
- `J:3431`, append `+(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_IFA(-1)-X_AU_HHIREF)`
- `J:3434`, append `+(1-au_hh_dep)*(1/(1+au_g_y/100)-1/(1+au_hh_g))*(AU_HH_HA(-1)-X_AU_HHHREF)`

`X_AU_HHIREF` and `X_AU_HHHREF` at t are the no-shock stocks at t-1, as the target reads them. Read `eps_i`, `eps_tp`, `eps_pibar_au`,
`eps_tot_perm` and the R0 long-run report. Predicted: consumption peaks move by less than 0.01; consumption after Q40 stays further from
zero on the arms that revalue wealth for good; more long-run rows print MOVING at Q200. Then `DEV_MCE=1` for the consumption host's W3e reading.

---

## 108. Basis for matching the wealth sensitivities: DESIGN-CHOICE-RULED, with a new argument (medium)

**What the model does.** `J:2525`: `au_c_w*AU_WEALTH_GAP(-1)` and
`au_hh3_on*(au_hh_gn*(AU_HH_NLA(-1)-X_AU_HHNREF)+au_hh_gi*(AU_HH_IFA(-1)-X_AU_HHIREF)+au_hh_gh*(AU_HH_HA(-1)-X_AU_HHHREF)-au_c_w*(AU_WEALTH_GAP(-1)-X_AU_HHWREF))`.
`au_c_w` 0.1; the three propensities 0.0095; stock ratios `au_hh_nla0` -1.072, `au_hh_ifa0` 5.006, `au_hh_ha0` 8.654, each "over annual non-property income". [stated]

**The match does not reproduce.**
- A 1 % rise in house prices moved the old term by 0.1 x 0.6887 = 0.069 % of consumption (`au_kappa_ph` 0.6887, `J:3410`). It moves the
  housing stock by 0.08654 and the target by 0.0095 x 8.654 = 0.082 %. Ratio 1.19. [stated: arithmetic]
- For a uniform 1 % rise in every component: 0.0095 x (-1.072 + 5.006 + 8.654) = 0.1196 against 0.1. An exact match to 0.1 is 0.0079. [stated]
- 0.1193 / 12.588 = 0.00948: 0.0095 matches the superseded `au_c_w` 0.1193 (disclosure 38), not the live 0.1. No derivation of 0.0095 is
  recorded in the spec, the log or the apply script; this reading is [inferred].

**A denominator changed between the spec and the landing.** Stage 1 reported "net liquid assets -0.83 times annual income, illiquid financial
assets 3.87, housing 6.70" beside "Non-property income 77.4 % of disposable income"
(`research/model_build/programmes/close_out_2026-11-13/LOG.md:1041-1043`). The spec derived the "RBA panel" propensities on those ratios
("0.16 / 6.70 = 0.024", `specs/a3/HH_STAGE3.md:66`). The landed ratios are 1.292 times larger on all three (-1.072 / 5.006 / 8.654;
6.70 / 0.774 = 8.656), that is, over non-property income. So:

| | tested as "the RBA panel" | implied elasticity at the landed ratio | RBA elasticity | like-for-like propensity |
|---|---|---|---|---|
| housing | 0.024 | 0.208 | 0.16 | 0.0185 |
| illiquid financial | 0.035 | 0.175 (weighted) | 0.135 (weighted) | 0.027 |

The values that failed wall W3e were about 1.3 times the panel's elasticity for housing. And the landed 0.0095 is 51 % of the like-for-like
housing value and 35 % of the financial one, not "about a quarter". [stated for the ratios; that 6.70 was over disposable income is inferred from the exact 1.292 on all three]

**Ruling status.** R458 and R460; disclosure 87: "CALIBRATED at the wealth sensitivity the model had before the row". The reviewer adds the
denominator point; this check adds the 1.292.

**Action.** Feeds comment 270's reads. Ruling question: keep 0.0095 and restate its basis (about 0.12 on log net worth), or move to 0.0079.
The W3e evidence against the panel values should be re-read at 0.0185 / 0.027 before the paper says they fail.

---

## 252. Income anchor, potential in transition: TEST-NEEDED (medium)

**What the model does.** `J:2513` the anchor adds `au_hh_ypot*log(AU_HH_YPOT(-1))`; `J:2528` `AU_YH_RATIO = ...+au_cty_on*(AU_YH_DIS_REP-X_AU_YHREF-au_hy_on*AU_HYDEEP)`;
`J:2531` `AU_HYDEEP = log(AU_HH_YPOT)-AU_ELS_L-X_AU_HYREF`; `J:2540` `AU_PV_YH = AU_YH_RATIO(-1)*0.569638212343+...+au_yp_on*(1-0.569638212343)*AU_YHP(-1)`;
`J:2543` `AU_YHP = au_yp_rho*AU_YHP(-1)+(1-au_yp_rho)*(AU_YH_RATIO-X_AU_YHPREF)`, `au_yp_rho` 0.95. [stated]

**The reviewer's number is exact.** A unit step in log household potential with income and effective labour held: the anchor rises 1 next
quarter, the present value falls 0.5696 + 0.4304 x 0.05 = 0.591, net +0.409. The pass-through is 0.4304 x 0.95^k after k quarters,
half-life 13.5 quarters. [stated: arithmetic on the compiled law]
In general potential's net contribution to the target is 0.4304 x (potential's deviation less its 0.95 average), lagged a quarter. If
potential rises 0.5 % over ten years after the commodity rise, that is about 0.10 % of consumption in years 3 to 10, against a peak
response of 0.7 to 0.9 %. [inferred; the size of the potential response was not read]

**Ruling status.** Row A1 (R440, disclosure 76) and row 2.3 (R435, disclosure 71 (b)); R501 keeps 0.95. Neither separates this channel.

**Test.** (a) No edit: a Tier D R0 run of `eps_tot_perm` saving `AU_HYDEEP`; the contribution is 0.4304 x (AU_HYDEEP(-1) less its own 0.95 average).
(b) A strip, `DEV_PATCH`, two equations, null on the no-shock path because `AU_HYDEEP` is in gap form:
- `J:2543`: `(AU_YH_RATIO-X_AU_YHPREF)` -> `(AU_YH_RATIO+au_hy_on*AU_HYDEEP-X_AU_YHPREF)`
- `J:2540`: `(1-0.569638212343)*AU_YHP(-1)` -> `(1-0.569638212343)*(AU_YHP(-1)-au_hy_on*AU_HYDEEP(-1))`

Then potential cancels from the target in the quarter. Predicted: R0 and HY consumption after `eps_tot_perm` lower by up to about 0.1 over
Q8 to Q40, unchanged at Q200. The `au_cyx_*` terms read `AU_YHP`, so (b) is a diagnostic, not a design.

---

## 270. Sensitivity to the wealth propensities: TEST-NEEDED (medium)

**What the model does.** `au_hh_gn = au_hh_gi = au_hh_gh = 0.0095` (comment 108). The reviewer's ratios, 27 % of the financial value and 40 %
of the housing value, are right on the paper's numbers; like for like they are 35 % and 51 %. [stated]
The W3e failure at the larger values was traced to liquid assets net of debt on the permanent commodity arm (register §1.-1194), so it says
nothing about the housing and illiquid propensities taken alone, as the reviewer says. No sensitivity of the monetary responses exists on this build. [stated]

**Tier D reads** (`DEV_SET`, against the null; the terms are in gap form, so the no-shock path does not move):
1. `au_hh_gn=0.0079,au_hh_gi=0.0079,au_hh_gh=0.0079`: the exact match to `au_c_w` 0.1. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
2. `au_hh_gi=0.027,au_hh_gh=0.0185`, `au_hh_gn` kept: the panel like for like on the two revalued stocks only. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
3. `au_hh_gi=0.035,au_hh_gh=0.024`, `au_hh_gn` kept: the values as tested before, on the two revalued stocks only. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
4. `au_hh_gn=0.019,au_hh_gi=0.019,au_hh_gh=0.019`: all doubled, to show the slow-tail mechanism in R0. [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Read `eps_i`, `eps_tot_perm`, `eps_tp` and the R0 long-run rows; `DEV_MCE=1` on read 2 for the consumption host. Predicted: read 2 deepens
the consumption trough per +100 bp by about 0.078 x the house-price trough (0.04 to 0.08 % if house prices fall 0.5 to 1 %) and hardly
moves the commodity arm; read 1 moves no cell by more than 0.01.

---

## 300. NFA term and household saving: DESIGN-CHOICE-RULED (low)

**What the model does.** `J:2525` `-au_nfw_on*au_c_nfa*AU_NFD_L/400`, `au_c_nfa` 0.0197; `J:2798` `AU_NFD_L = AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_AU_NFREF`
(per cent of quarterly GDP; the `/400` is the visible bridge to a fraction of annual GDP). [stated]

**Ruling.** Disclosure 93 (b) (`DISCLOSURES.txt:99`): "inside ONE private-net-worth aggregate (AUS-M's VMZ; the principal, 2026-11-25)",
0.0095 x 2.076; it reopened `kappa_nfa = 0`. R489 keeps the exchange rate free of an NFA term, so this is the external closure.

**What the reviewer adds.** AUS-M's aggregate nets domestic claims once. Here the three stocks are the household balance sheet and the NFA
term is the national position, both at the same propensity. A dollar households save into deposits raises liquid assets and, unless domestic
investment absorbs it, net foreign assets: counted up to twice. A dollar the government borrows abroad lowers the target with no household
account moving. The overlap is real and unmeasured. [inferred from the equations]

**Test, cheap.** `DEV_SET="au_c_nfa=0.00985"` (half), R0 class panel only. Predicted: consumption after `eps_g` (-0.73 % at HHL1, edge of its [superseded] (trial settings, or the record before this review, joint 547db798bba7)
band -0.75) and after `eps_c` moves toward zero at Q20 to Q60. Do not read the long run: with the term reduced net foreign assets settle more slowly.

---

## 293. Income forecast correction across lags: TEST-NEEDED (medium)

**What the model does.** `J:2507` `pe_yh = ... + h_pac_consumption_component4_var_AU_YH_RATIO_lag_1*AU_YH_RATIO(-1) + ... +au_cyx_on*(au_cyx_y1*AU_YHD(-1)+au_cyx_y2*AU_YHD(-2)+au_cyx_p1*AU_YHP(-1)+au_cyx_p2*AU_YHP(-2))`
with h -0.025688, y1 +0.035081, y2 -0.068357, p1 +0.110608, p2 -0.051643; sum of the four 0.025688. [stated]
The mapping is in `auspac/model/apply_review_rows.m:565-589` and asserted against Dynare's `hVectors`: with w = 0.5696, d0 = 0.12, d1 = 0.1035,
the whole of `pe_yh` is d0 x (change of the present value) + d1 x w x (P(-1) - y(-1)). The individual weights exist and are checked; the paper omits them. [stated]

**The reviewer's question has a real answer.** Partial equilibrium (the host's error correction, own lag and `pe_yh` only; a unit income step
at quarter 0; a calculation with the compiled coefficients):

| quarters after | target | correction off | landed | d0 term only |
|---|---|---|---|---|
| 1 | 0.59 | -0.03 | 0.02 | 0.07 |
| 4 | 0.65 | 0.11 | 0.08 | 0.25 |
| 8 | 0.71 | 0.25 | 0.19 | 0.43 |
| 20 | 0.85 | 0.51 | 0.50 | 0.73 |
| 40 | 0.95 | 0.69 | 0.81 | 0.91 |
| 117 | 1.00 | 0.78 | 1.00 | 1.00 |

The landed correction delivers the long run (1.00 against 0.786) but is BELOW the uncorrected path for about the first 20 quarters, because
the d1 term treats income above its slow average as transitory until the 0.95 average catches up. R0 consumption has taken up 8 % of a
permanent income change after a year and half after five years. For a four-quarter income change the peak is 0.11. [stated: calculation; general equilibrium not run]
This bears on R0 against MCE timing on the permanent arms (disclosure 76: commodity-arm consumption peaks at Q103 in R0 and Q46 in MCE).

**Ruling status.** Row CO2 (programme CO, register §1.-1174) and row 2.3 (R435); R501 keeps `au_yp_rho`. The transition was not shown in either.

**Tier D reads** (`DEV_SET`, R0; the terms are in gap form):
1. `au_cyx_on=0`: the shipped expectation. [superseded] (trial settings, or the record before this review, joint 547db798bba7)
2. `au_cyx_y1=0.09404477257574787,au_cyx_p1=0.05164341451884002`: d1 = 0, so `pe_yh` = d0 x the present value's change; the sum still cancels h. [superseded] (trial settings, or the record before this review, joint 547db798bba7)

Read consumption at Q4, Q8, Q20, Q40 and Q200 on `eps_tot_perm`, the efficiency and population arms and `eps_g`. Predicted: read 2 raises
consumption over Q2 to Q40 on the permanent arms and moves R0's peak toward MCE's date, same long run; read 1 is higher before about Q16,
lower after, and ends at 0.79 of the income move.

---

## 210. Backward income forecast outside the belief VAR: PAPER-ONLY (low)

`J:2540`: every belief-state loading in `AU_PV_YH` is written 0.000000000000; the live terms are `AU_YH_RATIO(-1)*0.569638212343` and
`au_yp_on*(1-0.569638212343)*AU_YHP(-1)`. `J:2507`: `pe_yh` is minted on the perceived autoregression of the income ratio (`rho_yh_aux`), not on
the belief VAR. HY keeps both (the m=1 recursion is MCE only). [stated] So R0's income present value reads no belief state, as the reviewer
says, by design: disclosure 71 (b) (row 2.3, R435) and row CO2. The companion is deliberately separate, not wrong.
**Action.** Paper: name the exception where R0 is described. None for the model.

---

## 30. MCE consumption growth correction: MODEL-DEFECT, MCE no-shock level only (medium)

**What the model does.**
- `M:2509` `au_gn_mce_hh_cor = 1 - (au_hh_cor_pac_L1) - au_ecm_pac_consumption/(1 - 0.97999999999999998*(1 - au_ecm_pac_consumption)) - alpha_c_wb*au_cwg_on;`
  = 1 - 0.01 - 0.12/0.1376 - 0.18 = **-0.0621**. Generator: `auspac/model/build_joint_mce.m:206` (`ex = ' - alpha_c_wb*au_cwg_on'`). [stated]
- `M:2523` the host: `...+alpha_c_wb*(diff(AU_WT_H_REAL_GAP(-1))+au_cwg_on*(diff(AU_ELS_L(-1))-X_AU_DELSREF))+...+PE_MCE_AU_HH_COR+au_gn_mce_hh_cor*diff(AU_HH_OCOR_L(-1))+res_AU_HH_COR`.
- `M:3457` `PE_MCE_AU_HH_COR = (1-au_ecm_pac_consumption)*0.98*PE_MCE_AU_HH_COR(+1) + au_ecm_pac_consumption*(AU_HH_TARGET - AU_HH_TARGET(-1))`.
- `X_AU_DELSREF` is the no-shock path's own lagged change of effective labour (`auspac/parity/auspac_baseline.m:1213`, "filled from the
  all-terms-off no-shock path"; `apply_review_rows.m:397`), so the labour-income leg is ZERO on the no-shock path. [stated]

**The reviewer is right.** With the target growing at g: own lag 0.01 g + recursion 0.8721 g + neutrality term -0.0621 g + labour leg 0 = **0.82 g**.
The shortfall is 0.18 g; with g = `au_g_y` = 0.5537 % a quarter the host needs a standing gap of 0.18 x 0.5537 / 0.12 = **0.83 %** between
target and consumption, or the carried residual takes it. No other term in `M:2523` supplies growth: the R0 expectation constants are gone
from the MCE host. [stated for the coefficients; the standing gap on the solved path is inferred, no path was read]

**The control.** R0 is neutral on its baseline without the labour leg: 0.0047367796 (`J:1384`, "DERIVED on model growth", row MC14) +
(0.01 + 0.009442626 + 0.125050508) x 0.0055368108 = 0.0055368, which is g. So the 0.18 is missing in MCE only. [stated]
Before row MC7 the MCE host had no neutrality term and was short 0.118 g. MC7's subtraction of `alpha_c_wb` makes the baseline shortfall
larger, 0.18 g; it is right only for a change in effective-labour growth against a fixed reference, the reviewer's distinction.

**Why medium and not high.** The forward regimes publish differences from their own no-shock path (R9-P) and the host is linear in logs, so
no class cell moves to first order. What is wrong is the level of the MCE no-shock path and any claim that the MCE host is growth neutral at
a zero target gap. `auspac/probes/pf_gn_wedge_probe.m` still asserts the term is absent (register §1.-1225, open item (b)), so nothing measures it.

**Ruling status.** MC7 landed on MCL4 (register §1.-1223 to -1225) with the consumption loading "also less `alpha_c_wb*au_cwg_on`". The entry
records the subtraction and gives no baseline argument. The reviewer's argument is new.

**Edit and test.** Either drop the subtraction, so the loading is 1 - 0.01 - 0.87209 = +0.11791 (generator `build_joint_mce.m:206`; in the
generated file `M:2509`), or keep it and let the labour leg read growth with no reference in MCE. The first is one line.
Tier D: `DEV_MCE=1` with a `DEV_PATCH` on the generator line (the parameter is in the MCE file only, so a `DEV_SET` on the R0 panel may not
find the name). Check the record panel shows no edited joint. Predicted: MCE class cells move by less than 0.01 on temporary arms; on the
trend-step arms (efficiency, population, trend unemployment) MCE consumption rises 0.18 x the step more in the quarter after the step; the
MCE no-shock target gap falls by about 0.83 %. Then re-point `pf_gn_wedge_probe.m` and read the consumption host's standing gap.

---

## 97. Dwelling investment speed and the omitted trend: DESIGN-CHOICE-RULED (low)

**What the model does.** `J:2882` `diff(log(AU_IH)) = au_ecm_pac_ih*(AU_IH_TARGET(-1)-log(AU_IH(-1)))+...`, `au_ecm_pac_ih` 0.15; no trend in `J:2885` or `J:2888`. [stated]
`auspac/blocks/dwelling_block_report.txt:13`: "ROW IHT, R466: the profile with a linear target trend in the fit, 95% LR set 0.09..0.22; the
no-trend speed 0.05 [superseded] rejected, LR 8.1". The same report, lines 41 and 45: native fit +0.0648 (s.e. 0.0408), "t vs anchor -2.09 ...
DIFFERS from the anchor at 5 %". [stated]

**Ruling.** R466 (the principal, 2026-11-22), register §1.-1202, disclosure 90, which already says: with no trend the optimum is 0.07 (0.03
to 0.11); the trend term has t -4.7; "TRENDS THE PROJECTION DOES NOT CARRY: the ... dwelling gaps trend to the end of the sample (+1.14 % a
year) ... a forecast's level path rests on the launch re-basing and its add-factors. Deviations from the no-shock path are not affected."

**What the reviewer adds.** Only a sharper wording: the likelihood ratio rejects 0.05 inside the trend specification; the evidence for the
trend specification itself is the trend's t. No new test. Effect of the choice, already measured: per +100 bp dwelling investment -1.11 /
-1.02 / -1.10 % at 0.15 against -0.99 / -0.94 / -0.98 at 0.05 (disclosure 90).

**Action.** None. A speed re-mints the expectation, so a read at 0.07 belongs to the screen, not Tier D.

---

## 107. Mortgage cash-flow transmission: EMPIRICAL-CHECK-NEEDED (medium)

**What the model does.**
- `J:2813` `AU_I_LH = au_rho_lh*AU_I_LH(-1)+(1-au_rho_lh)*(AU_I_AU*au_omega_lh+au_spread_lh)+res_AU_I_LH`, `au_rho_lh` 0.7917, `au_omega_lh` 1.
- `J:3419` `AU_HH_RL = AU_HH_RL(-1)+au_hh_kl*(AU_I_LH-AU_HH_RL(-1))`, `au_hh_kl` 0.155 (estimated, s.e. 0.023).
- The host's direct legs are zero: `au_c_dsr` 0, `au_c_dep` 0 (`J:2510`). `AU_DSR_GAP` (`J:3404`) is read by that zero leg only and
  `AU_BLR_HAT` (`J:3365`) by nothing. The mortgage rate's one live reader is `AU_HH_RL`, then `AU_HH_NLF` (`J:3425`), `AU_HH_NLA`, the target at 0.0095.
- The target's rate term is `AU_I_GAP*au_c_tw_i_live` (`J:2525`): the policy rate. [all stated]

**The reviewer's numbers reproduce.** Posted rate 0.208 on impact; effective rate 0.032 on impact, 0.221 at Q4, 0.497 at Q8. [stated: calculation]
Size of the cash-flow route, partial equilibrium, per +100 bp with the rule's persistence 0.92: liquid assets -0.002 / -0.007 / -0.020 of
annual income at Q4 / Q8 / Q16; target -0.002 / -0.007 / -0.019 %, against a consumption trough of -0.21 to -0.26 %. Under a tenth of the
trough, and late. [inferred: the mortgage chain alone, the deposit chain approximated, no feedback]

**New: the posted-rate law is ported and the data reject it.** `auspac/blocks/financial_block_report.txt:136-138`: `au_rho_lh` is "READ
from auspac/ported/model_object.json"; since row SP.M3 the history is the RBA F5 standard variable rate (`auspac/blocks/financial.m:867`), but
the law was not re-estimated on it. A regression on `data/mortgage_rate_q.csv` and `au_cash_rate` in `data/manual_data_quarterly.csv`
(quarterly means, this session, python):

| sample | change in mortgage rate on same-quarter change in cash rate | level law, long run 1 imposed: persistence |
|---|---|---|
| 1993Q2 to 2026Q1 | 0.946 (s.e. 0.024) | 0.908 (0.031) |
| 1996Q1 to 2019Q4 | 1.002 (0.028) | 0.823 (0.038) |
| 1996Q1 to 2026Q1 | 0.994 (0.022) | 0.920 (0.032) |

The posted rate moves one for one with the cash rate within the quarter. The level law reads the persistence of the SPREAD as slow
pass-through and gives 0.21 on impact where the data give 0.95 to 1.00. [stated: regression; the residual's serial correlation not examined]

**Ruling status.** The household account is R458. Disclosure 43 says no mortgage-rate channel was added for the long rate. Nothing rules on
`au_rho_lh`.

**Action.** (1) Empirical read: re-fit the law with the spread as a slow state and the cash rate passing in the quarter. (2) Tier D:
`DEV_SET="au_rho_lh=0"`. Predicted: no class cell moves by 0.01, which is itself the finding: the mortgage rate is nearly weightless in [superseded] (trial settings, or the record before this review, joint 547db798bba7)
spending (the class of Check J). (3) Tier D: `DEV_SET="au_hh_dl=0,au_hh_dd=0"` (the net-interest flow out; this moves the no-shock stock [superseded] (trial settings, or the record before this review, joint 547db798bba7)
against a fixed reference, so compare shocked less no-shock under the patch): the cash-flow contribution to `eps_i` consumption, predicted
under 0.02. (4) Paper: the Introduction's sentence is not a property of this model; the Conclusion's "real-rate term" reads the policy rate.

---

## 197. Reference-path terms and historical fit: DESIGN-CHOICE-RULED (low)

True by construction: `J:2525` reads each stock less its reference (`X_AU_HHNREF`, `X_AU_HHIREF`, `X_AU_HHHREF`), the reference being the
object's own history, so the three terms are zero on history and the fit says nothing about their propensities. [stated]
The record already says so: the propensities are calibrated (R458, disclosure 87), and the single-equation tests found "no wealth term
significant in any form or sample" (`specs/a3/HH_STAGE3.md:58`); 0.15 on liquid assets is rejected, t -3.8. Gap form is the design of rows
CT, RY, DW and HH3. The business-investment capital gap in the same comment belongs to the investment area.
**Action.** None for the model. Paper: state that gap-form terms are calibrated and not validated by fit.

---

## 110. Trading-gain term on history: EMPIRICAL-CHECK-NEEDED (low)

**What the model does.** `J:2513` `au_c_tg*((1-au_trx_on)*AU_TGAIN+au_trx_on*X_AU_TGXREF)` with `au_c_tg` 1, `au_trx_on` 1: the target reads
the reference, the realised gain on history and the no-shock path after. `J:2516` `AU_TGAIN` moves nothing in a scenario. The windfall
reaches households through `J:3386`, `au_trx_on*(AU_TAU_G_RES(-1)-X_AU_TGRREF(-1))` in transfers. [stated]

**Ruling and what is known.** Row SP.J, R238, disclosure 41: "the consumption host fits about 5 BIC points better without the gains in its
history". The speed 0.12 is calibrated (R223, "inside the AU PAC-consistent range 0.04-0.14"), and the block has no estimator left:
"ANCHOR TEST au_ecm_pac_consumption NOT ESTIMABLE HERE" (`auspac/blocks/consumption_block_report.txt:22`). [stated]
So the reviewer is right that nothing shows whether the 0.04 to 0.14 range holds with the gain in the target's history.

**Check.** A PAC-consistent profile of the consumption speed on the history, twice: the target with the realised gain (the record) and
without (`au_c_tg` 0 on history). Outside the pilot, no model change. If 0.12 is inside both 95 % sets, disclose and close.

---

## 340. Scope of the income cancellation: PAPER-ONLY (low)

`J:2528`, `J:2531`, `J:2543`: the ratio is disposable income less `X_AU_YHREF` less (log household potential less effective labour less
`X_AU_HYREF`), and the average subtracts `X_AU_YHPREF`. The cancellation of potential holds for deviations once the average has settled; in
levels the target is the launch-rebased path plus those deviations, not actual income. [stated] The reviewer is right, and it is the gap
form of row A1 (disclosure 76). Comment 252 is the transition of the same cancellation.
**Action.** Paper wording. None for the model.

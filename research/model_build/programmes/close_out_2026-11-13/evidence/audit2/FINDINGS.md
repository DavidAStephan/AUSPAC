# Audit 2: findings ledger

<!-- model-sha1: 634281e35e8f9ce02e967b8089f81861208a2891 | repo-head: 6a1e1c4 | flags:  | written: 2026-11-15 -->

Brief: `../../specs/AUDIT2_BRIEF.md`. Each reviewer's report is condensed here as it arrives; the column "verified" is the
orchestrator's own check against the compiled model (`auspac/model/consumption_joint.mod`, line numbers on the stamp above) and
"test" is the dev-tier result. Nothing here is a ruling. IDs: D = investment and finance, E = supply, labour and GDP identities,
F = income accounts and units, A = households, B = prices and wages, C = external, G = belief expectations.

## Reviewer D (investment, capital, housing, finance)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| D1 | The house-price law reads the same real-rate gap twice: a direct level term in `AU_DLN_PH` (:2672, `au_alpha_ph_r`) and the equilibrium `AU_PH_EQ = -au_theta_uc*AU_UC_TREND(-1)` (:2669), where `AU_UC_TREND` (:2666) is a 0.95 smooth of that gap | 1 | long run per unit of the quarterly rate fraction: direct a/lambda = -0.13604/0.03033 = -4.485, equilibrium -4, total -8.485; per +100 bp a year held, -1.12 % and -1.00 %, -2.12 % in all | see "Adjudication" |
| D2 | The cash-rate legs of the user cost (:2549) and the housing real rates (:2666, :2672, :2660, :3146) read `AU_I_GAP` only, so a neutral-rate (`AU_IBAR`) move reaches the user cost at 0.75 and housing not at all; every other rate object carries it at 1 | other | matters for neutral-rate shocks only | recorded |
| D3 | `AU_DSR_GAP` (:3170): the leverage leg's long-run loading 0.05/(1-0.2897) = 0.070 matches neither accounting value (1.667 or 0.0167, by the unit of `AU_D2Y_GAP`); ported | 3 or 4 | reaches consumption only as a first difference at -0.001 | recorded, small |
| D4 | Household interest paid (debt 5.91 of quarterly income) and received (deposits 3.19) enter consumption only as first differences; neither is in household income; the bank margin is nobody's income; corporate debt service is absent | 2 | a sustained rate rise has no level effect on household income | recorded: a design gap (the cash-flow channel), not a miscount |
| D5 | Mining investment has no user cost; the policy rate reaches it through the exchange rate only | design | long-run commodity loading equals the target's (checked) | recorded |

Clean (D): the user cost's definition and units; CO3's persistence; the term premium counted once per rate; the policy rule (headline
inflation and the unemployment gap only); the three capital accumulation laws; a permanent efficiency rise raises each capital stock
one for one; CO4's scaling arithmetic.

## Reviewer E (supply, labour, GDP identities)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| E1 | Aggregate potential (:3221) is a separate CES on all capital (dwellings 39 %, mining 14 %), not the sum of the sector potentials | 1/other | capital elasticity 0.361; 1 % of the dwelling stock adds $1.00bn to potential and $0.60bn to dwelling output | already known (register §1.-639, R108, disclosure 7) |
| E2 | The farm in-transit stock (:3299) runs down at 0.48 a quarter with no shipment booked: nothing reads the drawdown, so over the stock's life the unexported harvest displaces residual market output | 2 | sustained farm output +1: exports +0.479, market output -0.521 | measured and pinned (Check SEC S6); no ruling that it is intended; see "Adjudication" |
| E3 | The non-market gap state `AU_YHAT_NMK_GAP` (:3281) never reads non-market output (which is pure input-output demand) on the projection; the dwelling hat (weight 0.056) and the beliefs read the state | 5 | small | recorded |
| E4 | (suspected) Cyclical hours per worker (`AU_H_GAP`, long run 0.329 of the output gap) are not paid: `AU_COE` (:3424) is wage per head times heads | 2 | labour income understated by about 0.33 % per 1 % output gap in a boom, IF the wage history is per head | to confirm from the wage history |
| E5 | (latent) `AU_L_HAT` (:2708) carries `AU_DPOP_BAR` at long-run 3.89, and the target already carries population through `AU_LSTAR_MKT_L`; `AU_DPOP_BAR` is an independent AR on the projection | 1 | bites only if a scenario shocks `res_b_dpopbar` beside the population paths | recorded |
| E6 | (tiny) Rent counted twice in the non-market input-output demand map (:3359) | 1 | -0.018 % of market output per 1 % market gap | recorded |

Clean (E): constant returns in potential; no double counting across sector potentials; +1 % population homogeneity; the labour chain
and the unemployment identity; the expenditure identity (government investment outside business investment, rent once); the mining
buffer; inventories; trend growth added once in every drifting law checked.

## Reviewer F (income accounts, government spending, units)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| F1 | The budget `AU_B_G` (:3068) carries the automatic stabiliser twice: the exact real-share leg `-au_she_gx0*((G+IG)/YER/au_rs0-1)` (0.274 per 1 % of GDP, added by row NL5-D2v) and the ported `au_alpha_bG_y*AU_Y_GAP` (0.30), which was the WHOLE cyclical semi-elasticity in the reference, whose spending leg was in growth form. No private account pays the 0.30 | 1, 4, 2 | long-run budget response to a 1 % output gap: 0.274 + 0.30 + PAYG 0.105 + `au_tauG_ygap` 0.05 = 0.73 (class 0.3 to 0.4); row FC's 0.84 -> 0.40 left the 0.274 out | see "Adjudication" |
| F2 | A GST change is booked as budget revenue but `AU_TLS_N` (:3602) never reads the GST gap, so the extra nominal spending lands in market value added (the residual, :3461) and reaches household property income | 2 | +1 pp GST: property income about +1.2 %, +0.14 % on household income against a real labour-income loss of 0.86 %: the consumption fall is about 20 % too small | recorded; a candidate row |
| F3 | The resource sub-account's stabiliser `AU_TAU_G_RES` is paid out of the budget and received by nobody (transfers read the gap net of it) | 2 | a permanent windfall is paid out in full every quarter; live variables do not move; the REPORTED budget and debt after commodity shocks show the windfall spent | recorded; needs a ruling |
| F4 | Residents' share of the mining surplus (`AU_GOS_DIST`, :3632) is gross of company tax and royalties, so the three claims sum to 1.036 of the surplus change plus 0.030 of value added | 2 | about 6.6 % of the surplus change double counted on a price shock | spec item E6, deferred at CO8; register §1.-1174's "sum to it" overstates |
| F5 | The dwelling surplus (imputed rent, `AU_VN_DW`, :3470) reaches no household income account, while rent is inside the consumption the target explains | 2 | second order in nominal GDP | recorded; a candidate row |
| F6 | `AU_PQ_HAT` (:2735) reads the GST gap (a fraction) at `au_pq_hat_gst` 0.05 without the ×100 row FC3 added to the consumer-price law | 3 | tiny (0.075 % on the price target per pp of GST, bridged) | recorded; a candidate row |

Clean (F): the income side adds to nominal GDP by construction; wages lower profits one for one; the debt law's scale, rate, sign
and dilution; resource revenue's unit and base; the whole-model bridge sweep found no other missing `/100`, `*100`, `/4` or `/400`
(list of look-alikes in the reviewer's report: the NFA and UIP terms of the exchange-rate law, the wage law's double `/100`, the
belief VAR's own units).

## Reviewer A (households)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| A1 | The consumption target counts capital deepening twice: `AU_HH_OCOR_L` (:2324) adds `log AU_HH_YPOT`, built on potential `AU_YSTAR_L` (:2327), to an income ratio whose legs are taken from the efficiency-labour trend `AU_ELS_L` (:2330, :3158), so target = log income + (YSTAR - ELS) = log income + `AU_KDEEP` (:2726). FR-BDF's form is PV(yH - ybar) + ybar: potential once | 1 | efficiency shocks cancel; any change in capital per efficiency unit does not; target loads about 1.8 on deepening against about 0.8 | VERIFIED from the equations; see "Adjudication" |
| A2 | = F5: the dwelling surplus reaches household income zero times | 2 | a 1 % rise in rents lowers the target about 0.14 % with no rent receipt | recorded |
| A3 | = F2: GST lands in market surplus and household property income | 2 | offsets about a quarter of the GST hit on disposable income | recorded |
| A4 | = D1: the real rate lowers the long-run house-price level twice | 1 | -8.49 against -4 | see D1 |
| A5 | The saving gap `AU_S_H_GAP` (:3161) omits the income-tax payable leg, so a tax rise RAISES household financial wealth | 7, 1 | model +0.18 per unit of the tax gap, accounting -0.16; +0.012 on the target against -0.010 | recorded; a candidate row (one term) |
| A6 | The unemployment leg of transfers (`au_alpha_tr_u` 0.3, :3155) is in no budget line | 2 | +0.073 % on the target per pp of the unemployment gap | recorded; read with F1 |
| A7 | = G4: `pe_pi_gap` forecasts realised inflation, the target reads expected inflation since row 4.1 | 5 | weight 0.0115 | see G4 |
| A8 | (suspected) `AU_DLN_C` (:2342) adds the demand-driven part of the dwelling gap, which GDP's expenditure side leaves out | 1 | 0.21 of the non-market demand gap | recorded |
| A9 | = F4: royalties on the domestic share of mining not netted from property income | 1 | about 0.006 per $ | see F4 |
| A10 | (suspected, reopens R380) `b3_c*AU_Y_GAP` in the host (0.08) was estimated before row CT made the income leg actual income; it may now duplicate cyclical income | 1 | to confirm by re-estimation | recorded |

Clean (A): TX1's total -0.70; FC1 (one stabiliser dollar is one transfer dollar); the real rate's four routes (none a duplicate);
house prices enter the target once; government debt is not household wealth; the dead legs are intended; the PV weight sums to 1.

## Reviewer B (prices and wages)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| B1 | The market value-added price law's exchange-rate leg (:2720, `au_pq_rer*AU_RER_PQ_EQ(-1)`) is no longer an error correction: the market price cancels out of `AU_RER_PQ_GAP` (:2924, :2858, :2855), leaving a pure forcing `0.0067*S_GAP/100`, with long-run effect `au_pq_rer/au_ecm_pac_pq` = 0.134 per unit of sustained gap against the reference's 0.0067/0.2644 = 0.025 | 4, 6 | 5.3 times the reference; a 10 % depreciation adds about 0.3 % to the market price, the same order as the whole import route into consumer prices | to verify and test (the reviewer's proposed value, `au_pq_rer=0.00127` [superseded]: row AU2.B1 landed 0.0013, on the reference speed 0.2577) |
| B2 | = F2: GST booked twice | 2 | | recorded |
| B3 | Headline CPI counts the imported-energy price twice: core (:2915) keeps the full consumption deflator's import leg (which includes energy imports, :3011) and the energy component (:2894) is added on top (:2918) | 1 | long-run CPI elasticity to the A$ fuel price 0.0382 against 0.0256: +49 % | to verify and test |
| B4 | The CPI rent leg (:2921) is `AU_PIBAR + AU_PI_Q_DW`; since R426 the dwelling price inflation is net of the TARGET, so the rent level drifts by the cumulated gap between the anchor and the target | 1/other | an anchor impulse of 1 lifts the rent level about 14, +0.93 on the CPI level | to verify and test |
| B5 | (minor) `au_pc_wl` 0.229 is imports plus net product taxes (import content 0.2155): the import route into consumer prices is 6 % too large; `au_pih_wq` 0.9626 ported against an import content of 0.18 for dwelling investment | 4 | small | recorded |

Clean (B): every price law's long-run nominal elasticities sum to 1 (16 laws tabulated in the report); each law adds the inflation
target once except B4; the wage law (productivity, inflation, unemployment once each; labour share stationary); every unit bridge.

## Reviewer G (belief expectations, all PAC hosts, R0 against MCE and HY)

The reviewer ported Dynare's `hVectors.m` to Python and reproduced the shipped own-state loadings of all six hosts and all six
growth-neutrality constants before using it.

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| G1 | The dwelling hat component is still `kind ll` (`auspac/blocks/dwelling.mod`; mint report `housing_inv_design2_mint.txt:11`): the expectation loads the hat's LEVEL with the sign of the error correction (h +0.0074313 where `dl` gives -0.0425687), the row DB1.4 defect, never extended to dwellings | 5 | an extra +0.05*hat(-1) a quarter; per +100 bp dwellings R0 -0.480, HY -0.477 against MCE -0.338 | to verify and test (`h_pac_ih_component2_var_AU_IH_HAT_lag_1=-0.0425687248`) |
| G2 | Mining's growth-neutrality term (:2411) multiplies the whole target change (0.24369*diff(target)), most of which is commodity-price and exchange-rate moves the minted expectation already forecasts | 5 | after a step x in the target R0 adds 0.2437*x next quarter against MCE's 0.03*x; business investment's first move on the commodity arm R0 +0.80 against MCE +0.51 | to verify and test |
| G3 | The mining expectation's target slot (:2408) nets the FEER part of `AU_S_BAR` (row MF) but not the public-absorption term row GA added later | 5/1 | R0 and HY mining follows 57 % of that part of the target; small | to test with G2 |
| G4 | = A7 | 5 | about 0.1 % of consumption per 1 %/q price spike, transitory | to test (`au_c_tw_pi=0`) |
| G5 | The consumption target's wealth leg (0.1) has no expectation component: R0 and HY react to house-price paths only through the error correction | 5 | largest on rate and term-premium arms | recorded (disclosures 40 and 50 cover the leg's form, not this) |

Clean (G): every host's component weights equal the target's; MCE recursions read the same targets; discount applied once; HY equals
R0 on every host; the three present values' long-run levels; no missing unit bridge in a companion.

## Adjudication (the orchestrator's own checks and dev-tier reads)

**A1, verified.** `AU_WB_L` (:2330) and `AU_PROP_H_REAL_GAP` (:3158) are log real income less `NSTAR + EFF + LSUP - NSUP`, which is
`AU_ELS_L` (:3218); `AU_HH_YPOT` (:2327) is `exp(AU_YSTAR_L)` times a mining correction; `au_hh_ypot` = 1. So the target is log
income + `AU_KDEEP` + the mining correction + constants. Dev tier `A1a` (`tools/dev_patch_a1.py`: the income ratio less `AU_KDEEP`;
R0, no re-estimation): 1 sign, 1 band (out), 13 move of 208. Consumption after a permanent 10 % commodity rise +0.655 -> +0.342 %,
GDP +0.573 -> +0.456 %; after a permanent efficiency rise +0.918 -> +1.055 %; NAIRU arm A +0.975 -> +1.094 %; imports per +100 bp
-0.253 -> -0.244 % (0.006 outside the band's edge). ⚠ Not yet a fix: with the deepening term gone, the mining correction inside
`AU_HH_YPOT` (the foreign-owned share of mining capacity taken OUT of potential) is no longer offsetting anything and lowers the
target in a mining boom. The consistent form (the same normaliser on both sides) needs a second variant.

## Reviewer C (external sector and exchange rate)

| id | finding | class | reviewer's arithmetic | status |
|---|---|---|---|---|
| C1 | The equilibrium real rate's FEER term (`AU_FEER_L`, :2624) reads the mining capacity trend `AU_QM_TREND` at weight 1 as if it were the whole economy's relative supply, while mining output reads it at 0.51 (:3431) | 4 | mining trend +5 %: equilibrium rate -2.95 % (appreciation) where the model's own trade elasticities warrant 1.12 %: 2.6 times too much; non-resource exports -2.39 %; net foreign assets settle about -15 % of quarterly GDP (the register measures -11.7 at Q200, §1.-1174) | to verify; reopens the scope of R429(a) (PROVISIONAL); the arm is not in the class table |
| C2 | The foreign owners are paid on the mining surplus gross of depreciation (`AU_OWN_N`, :2609, reads `AU_GOS_M`) | 2 | mining depreciation 2.4 % of GDP; after a permanent +10 % commodity price the outflow is overstated by 0.114 % of GDP a quarter once capital has risen 7.8 %; net foreign assets about -6 % of quarterly GDP too low, slowly | to verify |
| C3 | = G3: the mining expectation's slot keeps the public-absorption part of the equilibrium rate | 5 | government consumption +1 % of GDP: mining target -1.19 %, R0 and HY -0.68 % | to test |
| C4 | (small) `AU_YHAT_DOM` (:3305, :3308) subtracts the import content of parts it has already netted out (resource and farm exports, mining capex) | 1 | mining capex +1 %: -0.009 where the domestic content implies +0.018; transient | recorded |
| C5 | `AU_PI_AU_TRAD` (:2822) puts a level in an inflation rate; nothing live reads it | 8 | none | recorded |

Clean (C): the commodity response of the exchange rate is counted once; trade reads the real rate once per equation; the NFA law's
units; world demand's two channels and their size (the FEER loading 0.589 against 0.63 warranted); import weights sum to 1; every
`/100` on the exchange-rate gap. Known and confirmed, not re-reported: CO8's E2 to E6 items on the NFA law.

**A1, continued: what the term does on the commodity arm (`irf_totperm_record.txt`, `tools/irf_vars.m`, the record, R0).** After a
permanent 10 % commodity-price rise, at Q80 (fractions ×100): target +0.47; of it the income present value +0.42 and
`AU_HH_OCOR_L` +0.07. Inside `AU_HH_OCOR_L`: `log AU_HH_YPOT` -0.19 (capital deepening +0.33, the foreign-owned mining correction
-0.52) and the trading-gain term (the public share of the windfall) about +0.26. Inside income: labour about 0, property +0.10,
and transfers +0.31 (real transfers +2.4 %): real GDP is 0.64 % higher, government spending does not follow it, the budget's
spending-share leg improves 0.17 % of GDP, and since row FC1 the debt stabiliser pays that to households in full. So on this arm
the mixed normalisers LOWER the target by about 0.2 (two mining-capital terms of opposite sign), they do not raise it.
Variant `A1b` (the deepening term out AND the mining correction out, i.e. target = present value of actual income + the
trading-gain term, the internally consistent form): consumption +1.02 %, GDP +0.70 %, past the scoreboard's plausibility bar of
0.72 (3 times the comparator's edge; the bar R383 was refused on, at +0.93). Variant `A1a` (deepening out only): +0.34 %.
Reading: the inconsistency is real, but the consistent form exposes how much household income the model generates on this arm
(fiscal rebate, trading gain, property income gross of mining taxes, F4). NOT a one-line fix; a design row for the principal.

**F1, verified.** `AU_B_G` (:3068) carries both legs; the reference's spending leg was `-w_gc*(dln_g-g_g)` (archive/au_pac.mod:3248,
no denominator effect) and its 0.30 was "cyclical revenue sensitivity" (:1806). With the stabiliser's own feedback
(`AU_TAU_G_GAP = 0.9*lag - 0.05*Y_GAP + 0.1*B_G`), the long-run budget response to a 1 % output gap is 0.5*k + 0.25 with
k = 0.274 + 0.30 + 0.105: 0.59 now, 0.44 with the 0.30 out (class 0.3 to 0.5). Dev tier `F1a` (`au_alpha_bG_y=0`, R0): 0 sign,
1 band (out), 8 move: consumption after government spending -0.515 -> -0.572 %, after a permanent commodity rise +0.655 ->
+0.540 %, imports per +100 bp -0.253 -> -0.233 % (0.017 outside the band's edge).

**G1, verified** (`auspac/blocks/dwelling.mod:312` is `kind ll`; the other hats are `dl` with the DB1.4 note). Dev tier `G1a`
(the own-state loading set to the `dl` value -0.0425687, R0): dwellings per +100 bp -0.480 -> -0.352 % (MCE -0.338 on the record):
the R0/MCE gap closes. 2 sign (the commodity arm's unemployment lobes), 1 band (imports per +100 bp out by 0.009), 9 move.

**G4 / A7, verified** (target :2333 reads `AU_BS_PI_GAP + X_AU_PIWEDGE`; component 3 forecasts `AU_PI_GAP`). Dev tier `G4a`
(`au_c_tw_pi=0`, the component off, R0): cost-push consumption -0.317 -> -0.248 %, GDP -0.172 -> -0.133 %; consumption after a
10 % appreciation changes its leading lobe (+0.139 -> -0.246 %, MCE's sign). Switching the component off is not the fix (it
over-states the response to a fast-reverting term); the fix is a component on the expected-inflation state, a block change.

**B1, verified** (:2855, :2858, :2924, :2927: the leg reduces to `au_pq_rer*AU_S_GAP/100`; `au_pq_rer` is ported 1:1,
`auspac/blocks/prices.m:64`, and the speed it was calibrated beside, 0.2577, became 0.05 at row WP3). Dev tier `B1a`
(`au_pq_rer=0`, R0): CPI y/y after a 10 % appreciation -0.814 -> -0.671 pp (INTO the band), per +100 bp -0.136 -> -0.122 pp.

**D1 / A4, a read, no change proposed.** Dev tier `D1a` (`au_alpha_ph_r=0`): dwellings per +100 bp -0.480 -> -0.298 %. The two
routes are the fast and the slow part of one channel: the equilibrium route reads a 0.95 smooth of the rate and barely moves after a
temporary shock, so the direct term IS the short-run response; their sum, -2.1 % of house prices per +100 bp a year sustained, is at
the low end of Australian estimates. Recorded as a calibrated total to disclose, not a double count to remove.

**A6, negligible.** Dev tier `A6a` (`au_alpha_tr_u=0`): 0 of 208 cells move.

**E4, not a defect.** `AU_W` is compensation per EMPLOYEE on history (`auspac/data/build_dbase.m:283`), so cyclical hours per worker
are inside the wage the law is estimated on.

**E2, a recorded design choice.** The farm export law's elasticity to farm output is estimated; booking the whole unshipped harvest
as later exports would impose a stylised fact against it. The displacement is measured and pinned (Check SEC S6, disclosure 73 (vi)).

**C1, explains a disclosed drift.** `AU_FEER_L` (:2624) reads `AU_QM_TREND` as the world trend ("foreign read", R429a) and `AU_Q_M`
(:3431) reads it as mining capacity. The extra arm that shocks it moves both; the -11.7 % of GDP in net foreign assets (§1.-1174)
is that. No class-table arm moves it. Separating the two objects needs a ruling on what the arm means.

**G2, verified** (`auspac/blocks/mining.mod:244`: `growth = diff(AU_IB_M_O(-1))`, the whole target, whose changes are mostly A$
commodity-price moves; :2411 carries it at 0.2437). Dev tier `G2a` (the term on the efficiency-labour leg only, R0): business
investment after a 10 % appreciation -1.239 -> -0.710 % (MCE -0.693 on the record): the R0/MCE gap closes. 0 sign, 5 move; CPI y/y
after the appreciation -0.814 -> -0.795 pp (into the band by 0.005). `G23a` (plus G3, the absorption term in the expectation's
slot): the same, plus government investment after government spending -0.039 -> -0.044 %.

**B4, verified** (:2921 against :2678 and the two other readers of the dwelling price inflation). Dev tier `B4a`: after an anchor
shock CPI y/y +0.120 -> +0.094 pp (MCE +0.100), the policy rate +0.109 -> +0.087 pp. 0 sign, 6 move, all on that arm.

**B1b** (`au_pq_rer = 0.0013`, the reference's 0.0067 times the estimated speed 0.05 over the reference's 0.2577, row CO4's rule):
CPI y/y after a 10 % appreciation -0.814 -> -0.699 pp (into the band -0.80..-0.386); consumption after it changes its leading lobe
to -0.184 % (MCE -0.163). 1 sign, 1 band (in), 2 move.

**A5, F2, F6: no class cell moves** (`A5a`, `F26a`: 0 of 208). They are accounting corrections whose effect is on tax and GST
experiments, which the class table does not run; F2 is read on a GST shock below.

**F1 and row GA's calibration** (`gsus_AU2/`, the sustained-government-spending control with `au_alpha_bG_y=0`, R0, year 25): GDP
-0.011 % at `au_ga_theta` 1.2, +0.009 % at 1.0, +0.029 % at 0.8 (the landed model: +0.018 % at 1.2). The loading does not need
re-calibrating for F1: 1.2 leaves GDP within 0.02 % of its no-shock path either way.

**G2 and the MCE generator.** `auspac/model/build_joint_mce.m:164` reads each host's growth-neutrality term by pattern
(`..._correction*diff(VAR(-1))`) to find the variable whose drift the forward regime's terminal expectation is pinned to (row
4b-M5), then strips the term. The first form of the patch (`au_ibm_leff*diff(AU_ELS_L(-1))`) broke that reader. The form kept is
`diff(AU_ELS_L(-1))` with `au_ibm_leff = 1` asserted: the reader then pins the terminal expectation to the efficiency-labour
drift, which IS the target's drift on a balanced path. MCE's equations do not change (the term is stripped there).

**The candidate batch together (`tierD_AU2all.txt`, `paths_R0_MCE_AU2.txt`, `lr_mini_AU2all.txt`; R0 and MCE; rows G1, G2, G3, F1,
B4, B1 at 0.0013, A5, F6, F2).** Solves in both regimes. 3 sign, 45 move, 23 peak-quarter of 403 cells. Per +100 bp, R0 / MCE:
CPI y/y -0.136 / -0.161 -> -0.119 / -0.143 pp (MCE back inside the band's edge -0.157); dwellings R0 -0.480 -> -0.353 % (MCE
-0.338, unchanged); imports -0.253 / -0.252 -> -0.222 / -0.223 % (0.03 short of the band's edge -0.25). After a 10 % appreciation:
CPI y/y -0.814 / -0.819 -> -0.677 / -0.701 pp (inside the band -0.80..-0.386), R0 business investment -1.239 -> -0.712 % (MCE
-0.693), R0 consumption's leading lobe now MCE's sign (-0.154 %). After government spending: consumption -0.515 / -0.338 -> -0.578
/ -0.401 %. After a permanent commodity rise: consumption +0.655 / +0.583 -> +0.544 / +0.512 %. After an anchor shock: CPI y/y
+0.120 / +0.100 -> +0.094 / +0.072 pp. Long-run mini (R0, five arms): 110 PASS, 5 FAIL, all five "inside tolerance, still moving"
rows of the standing slow net-foreign-asset cycle (R436): net foreign assets after the consumption, government-spending and
exchange-rate shocks (+0.044, -0.033, +0.019 % of GDP at 50 years) and two real-wage rows after government spending (-0.002 %).

**F2 on a GST shock (`irf_gst_record.txt`, `irf_gst_AU2.txt`; +1 pp, decaying at 0.9, R0).** On the record product taxes rise 0.03 %
in the quarter, market value added +0.04 %, household property income +0.09 % rising to +0.46 %, and consumption is ABOVE the
no-shock path from Q8 (+0.05 to +0.08 %): a GST rise raises consumption. With F2 product taxes rise 7.7 % in the quarter, market
value added falls 0.9 % and property income 1.8 % (the tax comes out of margins until consumer prices, which pass it on slowly,
catch up), and consumption is below the no-shock path to Q12 (-0.026 % at Q4).

**The landing form in the dev workspace (`tools/apply_AU2.py`, `tools/au2_ws_test.sh`; `ws_pilot_AU2.log`, `ws_joint_diff_AU2.txt`,
`AU2_landing_form_panel_diff.txt`, `paths_R0_MCE_AU2_landing_form.txt`).** Fresh workspace, the nine rows applied at source, the
workspace pilot: `PILOT GATE: ALL PASS` (Dynare accepts an exogenous growth term in the mining block). The rebuilt joint against the
live one: the four equation lines and the imposed values as intended; the dwelling hat loading -0.0425687 (the `dl` value the
reviewer computed, to seven digits); and two hosts RE-ESTIMATE. Mining, with the growth term on the trend only: `au_ib_m_pcom_sr`
0.214 -> 0.315, `au_ib_m_kgap` 0.040 -> 0.054, `au_ib_m_pac_L1` 0.240 -> 0.197, the growth-neutrality constant 0.244 -> 0.269 (the
short-run commodity term, which both regimes carry, takes up what the R0-only momentum term was doing). The market price host, with
the smaller exchange-rate loading: `au_pq_pac_L1` 0.5822 -> 0.5847, `au_pq_pitar` 0.3838 -> 0.3821. Check SEC and Check IOA PASS
in the workspace (the market account closes to 1e-12 $bn with F2 in). Panel against the record, R0 and MCE: 1 sign, 43 move,
30 peak-quarter of 403. Business investment after a 10 % appreciation: R0 -1.239 -> -0.901 %, MCE -0.693 -> -0.894 % (the two
regimes now agree; the dev tier, without re-estimation, had R0 at -0.71). Everything else as the dev-tier run: dwellings per +100 bp
R0 -0.353 %; CPI y/y per +100 bp -0.120 / -0.144 pp; imports per +100 bp R0 -0.225 %; CPI y/y after the appreciation -0.689 /
-0.712 pp; consumption after government spending -0.577 / -0.401 %, after a permanent commodity rise +0.545 / +0.513 %; CPI y/y
after an anchor shock +0.094 / +0.072 pp. NOT read in the workspace: HY, the forward walls, the long-run probe on the rebuilt
joint (the dev-tier mini is on the un-re-estimated form).

**The landing (2026-11-15, light battery AUL1, joint 9bb1eb6492e2; register §1.-1177, ruling R439).** `LIGHT VERDICT: CONVERGES` in
R0, MCE and HY (71 min); D1, D2', D3 PASS; 4 sign and 51 move cells of 624 against FCL1; INSIDE 16 / 20 / 18 of 40. The battery's
R0 and MCE cells equal the workspace panel above. HY, first read here: dwellings per +100 bp -0.350 %, business investment after the
appreciation -0.885 %, CPI y/y after it -0.674 pp, consumption after a permanent commodity rise +0.518 %; three HY sign cells are
switches between lobes of 0.02 to 0.13. Wall W1 alone 2.598e-13; Check SEC, IOA and CA PASS on the live tree.

Two things the tests before the landing did not show. (1) **F1 against row GA.** The control was read on the dev-tier variant
(-0.011 % of GDP at year 25 with `au_ga_theta` 1.2), not on the workspace's landing form. On the landed model it reads -0.044 %
at 1.2, -0.017 at 1.0, -0.004 at 0.9, +0.009 at 0.8 (`evidence/gsus_AUL1/`): the rule's value is about 0.9, because the mining
host re-estimated. A dev-tier read at 0.9 (`tierD_GA3a.txt`, R0 and MCE): 5 move cells of 403, all after government spending
(exports -0.13 / -0.16 %, further short of the band's edge -0.28; real appreciation 0.66 / 0.62 %). Left at 1.2: an open row.
(2) **G1 on the inflation-anchor arm.** Dwelling investment after an anchor shock is -0.07 / -0.28 / -0.06 % (R0 / MCE / HY;
-0.16 / -0.27 / -0.15 on FCL1): R0 and HY moved away from MCE on that arm while they moved onto it per +100 bp. No strip run.

**A1 and the loading, landed (2026-11-15 evening, light record YTL1, joint 0894983795b0, register §1.-1178, ruling R440).** The principal ruled that target definitions follow the reference models. FR-BDF, ECB-BASE and ECB-MC all divide the income ratio by the output they add back, so the row takes the ratio from household potential (`AU_HYDEEP`, gap form, gate `au_hy_on`; spec `specs/ROW_A1.md`). The mining correction is KEPT in household potential and now cancels; the variant read above with the correction off was not built. The loading is 1.0 under row GA's rule on the landing form (row GA3). Class table R0 / MCE / HY: consumption after a permanent commodity rise +0.70 / +0.66 / +0.68 % (under the 0.72 bar in all three; D2' PASS); after a permanent efficiency rise +1.03 / +0.95 / +1.01 % beside GDP. F4, F3 and C2 stay recorded and unfixed.

**Leftover findings re-read (2026-11-15 evening, on the record YTL1; `evidence/ib/`, `evidence/tg/`, `evidence/income_flows/`).**
B3, not a defect [inferred from the equations, not run]: core inflation is the consumption deflator's inflation LESS the energy and
food contributions it carries (`AU_PI_AU_CORE`), so in the long run core keeps 0.229 x 0.079 = 0.018 of a fuel-price rise through
the import leg and gives back 0.043 x 0.366 = 0.016; the headline elasticity is about 0.027 against the accounting 0.026, 7 % over,
not 49 %. F4, mostly not a defect: household property income moves in proportion to the distributed surplus (`AU_PROPN`), a payout
ratio that already nets average company tax; netting company tax from the mining part again (the dev patch behind the -0.05) would
count it twice. Only royalties are an extra burden on mining. C1 and G4 as adjudicated above (no class arm; small). F3: sized in
`evidence/income_flows/EMMA_AUSM_INCOME_FLOWS.md` (about two fifths of the booked payout on the commodity arm reaches no account);
the row that closes it lifts consumption on that arm over the plausibility bar and is put to the principal. C2: tested, no class
cell moves, kept unapplied. A closure of the permanent output gap through the equilibrium exchange rate was tested and dropped:
0.36 % more appreciation after a permanent commodity rise lowers the gap from 0.33 to 0.28 pp and takes net foreign assets from
-1.9 to -3.3 % of GDP at year 20 (`evidence/ib/totperm_gap_*.txt`); R108 and R321 stand.

**F3 and C2, landed (2026-11-16, full battery TGF2, joint 651b1b388764, register §1.-1179, ruling R441, agent-recommended and PROVISIONAL).** Row TR: household transfers read the whole budget stabiliser and the consumption target's trading-gain add-on is held on its reference path (switch `au_trx_on`; reopens R434). Row C2: the foreign owners are paid on the mining surplus net of depreciation (switch `au_owd_on`). Spec `specs/ROW_TR.md`. Class table R0 / MCE / HY: consumption after a permanent commodity rise +0.95 / +0.83 / +0.91 % (+0.70 / +0.66 / +0.68 on YTL1), OVER the 0.72 bar in all three: D2' NOT MET, the bar not moved, the principal's ruling owed. At five years R0 consumption is +0.17 % against the comparator's +0.24; net foreign assets at year 50 are -0.06 / +0.51 / -0.09 % of GDP (about -1.1 to -1.4 before). F4 stays recorded and unfixed (by the re-read above only the royalties part is a count error).

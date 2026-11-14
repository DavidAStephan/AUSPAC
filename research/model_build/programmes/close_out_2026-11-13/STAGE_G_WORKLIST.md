# Stage G (CO10), pass 1: the paper's prose on the model of record

<!-- model-sha1: 1717d19b53dadf4758c702ae44c111662e7ee81b | repo-head: ebdbbf1 | flags:  | written: 2026-11-13 -->

Pass 1 fixes structural and qualitative statements only. No impulse-response number, band statement, t-statistic, parameter
value or dimension count was changed and none was typed new; every such sentence is listed in part (b) for pass 2, after the
COF1 battery's artefacts exist (lines in this file that quote a value the paper still carries are marked `[superseded]` for
Check G). Nothing was committed; `documentation/rdp/main.pdf` was rebuilt by `build.sh`.

**Scope correction to the brief.** The brief said sections 4 to 10 describe the archived reference. They do not: since
2026-10-09 (row DB6.2, register §1.-777) `sections/S02`-`S12` describe the model of record, and the reference's block text is
kept verbatim in `appendix/reference/R03`-`R11` (input through `appendix/R_reference.tex`). So every file in `sections/` was in
scope; `appendix/reference/`, `appendix/B_equations.tex`, `C_variables.tex`, `D_parameters.tex` (the reference's) and the
generated `B_dd`/`C_dd`/`D_dd` bodies, `tables/` and `main.tex` were not edited. CLAUDE.md's sentence "The paper's §4–§10 still
describe the reference" is stale in the same way.

**Where the facts came from.** `python3 auspac/aux/model_facts.py --check` was FRESH throughout (mod_sha1 1717d19b, generated
2026-11-13T18:16), and `auspac/model/consumption_joint.mod` is byte-identical to `/Users/davidstephan/AUSPAC_devws/auspac/model/consumption_joint.mod`,
so no fact was taken from the devws copy that the repo's own joint does not carry. Block code (`auspac/blocks/*.m`,
`auspac/model/apply_review_rows.m`, `build_joint_mce.m`) for provenance; disclosures 49-72, register §1.-1119..-1173 and this
programme's `LOG.md` for what changed.

**Files edited (git diff --numstat, added / removed).** S01 26/12, S02 92/49, S03 92/54, S04 84/50, S05 110/49, S06 96/63,
S07 111/91, S08 160/141, S09 168/109, S10 65/44, S11 53/35, A 12/0, E 27/1, F 36/10, G 10/5, H 8/2.

**Passage counts (part a).** 256 passages: UPDATED 146, ALREADY CURRENT 68, NEEDS NUMBERS only 38, OUT OF SCOPE (describes the
reference) 4. Many UPDATED passages also carry numbers listed in part (b).

**Guards after the edits.**
- Check G (`check_prose_staleness.py --files` on all 16 edited files): "added prose agrees with the live model" (also before).
- Check I (`check_paper_dims.py`): FAIL, 17 claims, all pre-existing and all dimension counts this pass must not edit
  (537/443/94/211/823 against live 544/448/96/213/832 at main.tex:18, S01:40-41, S02:393-397, H:14-15). Part (b).
- Check P (`check_paper_irf.py`): PASS, 27 claims (3 registry entries find no claim: `eq:monetary_headline`, as before).
- Check PATHS (`check_paths.py`): PASS, 0 dead paths. Check S10T (`check_paper_response_tables.py`): PASS.
- Build (`bash documentation/rdp/build.sh`, tectonic): successful, no undefined references; overfull boxes only.

## (d) Findings for the main session (model or record, not prose)

1. **The consumption target carries the income-tax gap twice**: the PV tax term `AU_TAU_PAYG_GAP*au_c_pvtax` in `AU_HH_TARGET`
   (joint :2375) and again through after-tax income, `AU_YH_DIS_REP = ... - AU_TAU_PAYG_GAP` (joint :3209), which `AU_YH_RATIO`
   and the income PV read. The paper describes both terms as built. Needs a ruling or a disclosure line if unintended. [stated]
2. **The VA price target's launch re-base never runs.** `auspac/parity/auspac_baseline.m:494` runs it only when `AU_RW_REB`
   exists, and row WP3 retired that variable; today's `auspac/ledger/logs/SDN_path.log` prints no re-base line. S08 now says the
   re-base is not run under the markup target. Intended or an orphaned guard: needs a one-line ruling. [stated]
3. **Farm-stock run-down speed provenance conflicts**: `consumption_joint.mod:2338` comments `au_ags_d` as "ESTIMATED with omega = 1
   imposed"; this programme's LOG (stage B, CO7 inputs) says CALIBRATED after the adoption rule was re-fixed. S04 follows the LOG
   ("calibrated within the range the data allow"); S09 names no provenance. Settle the label in the code, the provenance table and
   the paper together.
4. **Price-level anchoring, wording only**: register §1.-1173 row 3.6 says "inflation and the price level still return" with the rule
   off; the evidence (`research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/x36_norule.txt`) shows the GDP
   deflator settling about +0.09 % above baseline after the consumption shock, i.e. inflation returns and the level keeps a small
   shift (base drift, disclosure 60). The paper says this (S02, S08, S12). Disclosure 17 and `auspac/KNOWN_LIMITATIONS.md` §3 still
   say the price level is anchored to the target path (R196) and need a supersession note.
5. **Disclosures that describe removed mechanisms**: 4 (the over-subtracted NFA anchor slice, removed by row NF), 15/16 (the hiring
   target's CES real-wage leg, off since B2L1), 17 (price-level anchor), 25 (world-demand lag), 30 (speeds rejected). The paper now
   cites 60, 63 and 68 where the claim moved; the disclosure file needs the same pass.
6. **Not verified**: whether the fiscal block's "resource-revenue twin keeps windfalls out of transfers" (S01:207, S10:186-208) still
   holds now that the public share of the trading gain reaches household income (`au_c_tg = 1`). Left as written.
7. **The commodity-scenario readiness verdict** (S12, `KNOWN_LIMITATIONS.md` §2: exchange-rate, terms-of-trade, world-demand and
   import-price scenarios not supported) rests on reasons rows NF, XC, GA and CO8.E1 have since changed. Re-scoring the matrix is
   the principal's call; the paper keeps the verdict.
8. Fork E updated three exhibit counts that are not model dimensions but describe how the exhibits are built (the long-run probe's
   eighteen arms in S11 and F; the sensitivity exhibit's six legs and twelve variants), read from the current reports.

## (a) In-scope passages and their status

### Fragment A: S01_intro, S02_overview, S12_conclusion, H_record (+ main.tex abstract, read only)
| file:lines | passage | status |
|---|---|---|
| main.tex:16-39 | abstract: dims, "PAC engine on the non-mining-market branch, 55 years of data", forward regimes "verified stable by Blanchard--Kahn", output gap +0.246 % at Q39, monetary GDP -0.42..-0.63 | NEEDS NUMBERS + wrong structure; NOT EDITED (main.tex out of edit scope; see (c)) |
| S01_intro.tex:9-24 | Australian structure motivation | ALREADY CURRENT (generic) |
| S01_intro.tex:26-41 | design summary: coefficient adoption rule, which speeds are carried/calibrated | UPDATED (speeds now "carried or calibrated, each disclosed"); dims on 40-41 NEEDS NUMBERS |
| S01_intro.tex:43-70 | lineage, four carried choices | ALREADY CURRENT |
| S01_intro.tex:72-83 | four departures (five-way, Dutch-disease trend, housing, unemployment rule) | ALREADY CURRENT |
| S01_intro.tex:85-108 | five machinery differences (debt service and deposit legs verified at joint :2363; anchor; public capital; non-market; BGP walls) | ALREADY CURRENT; the 0.013 % BGP figure NEEDS NUMBERS |
| S01_intro.tex:110-132 | MARTIN / RBA-DSGE comparators | ALREADY CURRENT (qualitative) |
| S01_intro.tex:140-152 | first contribution: five-way partition, weights | ALREADY CURRENT; weights NEEDS NUMBERS check |
| S01_intro.tex:154-178 | second contribution: host speeds, wage Phillips curve, rule | UPDATED (speeds' provenance; wage own lag calibrated not estimated; no real-wage level correction, markup over trend ULC; Phillips slope re-estimate not adopted; rule smoothing ex-floor test, kept); rule numbers NEEDS NUMBERS |
| S01_intro.tex:180-191 | third contribution: three regimes; monetary troughs -0.38/-0.44/-0.51 | ALREADY CURRENT structure; NEEDS NUMBERS (and inconsistent with S02's -0.28/-0.33/-0.34) |
| S01_intro.tex:193-207 | fourth contribution: real exchange rate | UPDATED (RBA-type EC to an equilibrium reading commodity trend, world demand relative to home effective labour, public absorption; gap legs incl. momentum; owners paid from receipts; NFA on nominal trade balance); commodity-arm numbers NEEDS NUMBERS |
| S01_intro.tex:209-220 | one model of record and the feature reference | ALREADY CURRENT |
| S01_intro.tex:222-259 | roadmap | ALREADY CURRENT |
| S02_overview.tex:10-31 | what the model is, two-stage build | ALREADY CURRENT |
| S02_overview.tex:33-63 | block table | UPDATED (text cells: consumption target, wages, prices markup, farm exports, real exchange rate and equilibrium); equation counts NEEDS NUMBERS (dimension) |
| S02_overview.tex:65-71 | notation, unit classes | ALREADY CURRENT |
| S02_overview.tex:77-99 | gap architecture, BGP drift | ALREADY CURRENT; 0.55 / 0.5538 / 0.5540 NEEDS NUMBERS |
| S02_overview.tex:101-119 | nominal anchor and long-run neutrality | UPDATED (price-level anchor replaced by markup over trend ULC with inflation-anchor term; inflation anchored by the perceived target, returns with rule off; base drift; unsettled LR rows now pointed to Section 11, no longer named); lambda/omega/0.625 NEEDS NUMBERS check |
| S02_overview.tex:122-155 | five-way partition table | ALREADY CURRENT text; weights NEEDS NUMBERS check |
| S02_overview.tex:157-177 | production-side closure | UPDATED (farm stock holds the unshipped harvest and runs down; sector nominal VA re-based to ABS current-price accounts; nominal market VA the residual of nominal GDP) |
| S02_overview.tex:179-218 | six PAC hosts, expectation kinds, insulation | UPDATED (belief laws written to follow the live equations: business user cost, hours forcing, consumption income expectation; disclosure 71) |
| S02_overview.tex:220-245 | hosts table and note | UPDATED (consumption, hours, VA price target cells; note on each speed's provenance); alpha column NEEDS NUMBERS (mining 0.1269, hours 0.5034, price 0.2577 are stale) |
| S02_overview.tex:247-271 | non-PAC equations, rule, ten-year rate, exchange rate | UPDATED (wage with no level correction; farm exports; neutral rate tested and not adopted; smoothing ex-floor test; exchange-rate EC to equilibrium with absorption, momentum); rule numbers NEEDS NUMBERS |
| S02_overview.tex:273-288 | coefficient policy, calibrated legs | UPDATED (disclosure 32's six legs named; later calibrations; markup target imposed against the data) |
| S02_overview.tex:290-328 | transmission channels | UPDATED (income PV; user cost weighted cash/ten-year; consumption real rate on expected inflation, wealth revalued on yields; markup target, FR-BDF deflators; commodity route via equilibrium, measured real income, public share, owners paid from receipts, NFA on nominal trade balance); "about half" public hiring NEEDS NUMBERS (disclosure 15 says three-quarters) |
| S02_overview.tex:331-387 | three regimes and forward-form properties | UPDATED (R0 PVs start from the live policy-rate gap; MCE income PV forward and real rate on next quarter's inflation); 2.3e-3 wedge NEEDS NUMBERS |
| S02_overview.tex:389-401 | dimensions | NEEDS NUMBERS (Check I FAIL: 537/443/94/211/823 against live 544/448/96/213/832) |
| S02_overview.tex:404-489 | headline table and four paragraphs | NEEDS NUMBERS throughout; exchange-rate paragraph's cause of two lobes UPDATED (the hiring target's real-wage leg is off, au_n_rw = 0) |
| S02_overview.tex:492-534 | forecasting, scenario, optimal-control modes | ALREADY CURRENT |
| S02_overview.tex:537-561 | relation to the feature reference | UPDATED (departures from the reference's economics: markup price, actual-income consumption, re-estimated deflators and speeds, external accounts) |
| S12_conclusion.tex:16-40 | summary of the model | UPDATED (wage a growth equation; rule smoothing calibrated; estimation description) |
| S12_conclusion.tex:46-68 | fitness and recent changes | UPDATED (the "two most recent changes" replaced by the four groups of the dynamics review: markup/deflators, consumption target, external accounts and equilibrium real rate, regime consistency) |
| S12_conclusion.tex:70-77 | monetary experiment | NEEDS NUMBERS |
| S12_conclusion.tex:79-100 | supported and unsupported uses | UPDATED (rule-scenario limit no longer cites the price-level anchor); OOS counts ALREADY CURRENT (record of the evaluation) |
| S12_conclusion.tex:105-125 | forecast evaluation | ALREADY CURRENT (Appendix G's evaluation; not re-run) |
| S12_conclusion.tex:127-148 | adjustment speeds | UPDATED (heading; mining calibrated; employment calibrated inside native interval; VA price at FR-BDF 2026; export and house-price speeds estimated); numbers NEEDS NUMBERS |
| S12_conclusion.tex:150-162 | price level paragraph | UPDATED (rewritten: markup over trend ULC imposed against the data; inflation-anchor term; base drift) |
| S12_conclusion.tex:164-176 | consumption real rate | UPDATED (expected inflation in R0/HY belief, next quarter in MCE; fuel shock lowers consumption through measured real income; import mirror removed) ; numbers NEEDS NUMBERS |
| S12_conclusion.tex:178-196 | commodity-to-exchange-rate channel | UPDATED (owners paid from receipts; world demand pure demand shock offset by the equilibrium); impact numbers NEEDS NUMBERS |
| S12_conclusion.tex:198-208 | one-lead recursion | ALREADY CURRENT |
| S12_conclusion.tex:210-217 | one machine | ALREADY CURRENT |
| S12_conclusion.tex:219-227 | other standing properties | NEEDS NUMBERS ("about half" public hiring; 30-quarter half-life) |
| S12_conclusion.tex:229-252 | development directions | UPDATED (three earlier candidates done; four open: external accounts on the nominal layer, house-price rate loading, post-pandemic re-estimation, second machine) |
| S12_conclusion.tex:254-end | closing paragraph | UPDATED (speeds "class's or calibrated"; markup not cointegrated instead of "price level anchored by design") |
| H_record.tex:8-11 | scope | ALREADY CURRENT |
| H_record.tex:13-18 | dimensions | NEEDS NUMBERS (Check I FAIL) |
| H_record.tex:20-39 | estimation policy and refusals | UPDATED (mining speed now calibrated, export speeds now estimated; departures from the 1.96 rule both ways) |
| H_record.tex:43-48 | comparator dataset | ALREADY CURRENT |

### Fragment B: S03_expectations.tex and S05_households.tex (stage G pass 1)
#### S03_expectations.tex
| lines | passage | status |
|---|---|---|
| 1-7 | header comment (sources, blob 77c2f1ad9268) | ALREADY CURRENT as provenance comment; not prose |
| 12-33 | section intro, notation | ALREADY CURRENT |
| 39-57 | perceived laws vs realised states, insulation | ALREADY CURRENT |
| 59-112 | shared belief core equations (coefficients) | ALREADY CURRENT (core is frozen port; not re-verified coefficient by coefficient) |
| 114-131 | provenance of the core; two rate persistences | UPDATED (added: smoothing re-estimated without ELB quarters, interval contains 0.92, shipping it tested and rejected) + NEEDS NUMBERS (126-128) |
| 133-151 | belief states in the joint: which PVs read them | UPDATED (R0 financial PVs read the realised lagged rate gap; AU_PV_YH no longer reads belief states) |
| 153-164 | why insulated | UPDATED (the realised rate term closes the loop through one term; VAR itself unchanged) |
| 166-179 | the cost: partnered convention | UPDATED (realised rate gap carries the rule path whatever the convention) |
| 184-201 | host equation | ALREADY CURRENT (six PAC hosts confirmed by the six GN corrections in the joint) |
| 203-246 | composite targets, kinds, Table hosts | UPDATED (employment component names AU_L_O/AU_L_HAT; price target is markup over trend ULC; notes' provenance of speeds and lags) + NEEDS NUMBERS (ec/lag/GN cells) |
| 248-253 | speeds identified? | UPDATED (only dwelling's estimated; others calibrated) |
| 255-268 | belief weights vs live target | UPDATED (only consumption's live target differs; business/dwelling/employment/price targets = trend + hat) + NEEDS NUMBERS (263) |
| 270-284 | NEW paragraph: companions that follow the live laws (business user cost reduced form + persistence, term-premium leg tested/dropped, hours companion bridge, consumption income expectation; unemployment R0/MCE gap open) | UPDATED |
| 286-314 | double count and switch to dl | UPDATED (business-investment and dwelling sentences now historical; ratio not re-measured since) |
| 316-357 | minted loadings, Table hvec | NEEDS NUMBERS (table cells) |
| 359-377 | properties of vectors; growth neutrality | ALREADY CURRENT |
| 379-418 | regimes intro, Table regimes | UPDATED (10-year and UIP rows: realised lagged rate gap; income PV row; new expected-inflation row) |
| 420-430 | R0 paragraph | UPDATED |
| 432-447 | MCE recursion | UPDATED (expected inflation model-consistent; "income present value") |
| 449-494 | one-lead vs native wedge, Table wedge | NEEDS NUMBERS (measured on 77c2f1ad9268, 2026-10-09; see (c)) |
| 496-512 | HY | UPDATED (HY keeps R0 income PV and expected inflation; user cost's rate leg mostly the 10-year with a cash-rate share) |
| 514-529 | deviations only | ALREADY CURRENT (one number, 526) |
| 531-579 | regimes on a monetary tightening, Table monetary, interpretation | NEEDS NUMBERS (whole table and paragraph; 565 structural fix only) |
| 581-603 | relation to the reference | UPDATED (four changes; financial PVs only; backward regime closer to live model) |

#### S05_households.tex
| lines | passage | status |
|---|---|---|
| 1-6 | header comment | ALREADY CURRENT as provenance comment |
| 11-24 | section intro (block equation counts) | NEEDS NUMBERS (17-18 dimension claim) |
| 26-63 | notation, Table notation | UPDATED (rows for pi^e, permanent-income state P, financial wealth fw; yh described as real after-tax income; w as net worth over income) |
| 70-96 | consumption host, total consumption identity | ALREADY CURRENT (host equation matches the joint term for term) + NEEDS NUMBERS (95) |
| 98-136 | composite target: equation (pi^e), tax PV, income PV (new eq. dd_households_c_pv), real rate on expected inflation, wealth as ECB-BASE household wealth | UPDATED + NEEDS NUMBERS |
| 138-154 | wealth gap equation | UPDATED (share identity: housing over nominal income, debt, financial wealth; no smoother, no dwelling flow; fw revalued on yield changes) |
| 156-182 | income anchor, potential income | ALREADY CURRENT structurally (eq. uses a_tgm now) + NEEDS NUMBERS (178, 182) |
| 184-192 | first log: trading gain | UPDATED (public share: company tax + royalty rates; private share through measured income) |
| 194-212 | second log: import mirror | UPDATED (built, loading au_c_tgm off) |
| 214-234 | auxiliary laws: income gap, PAYG | UPDATED (yh = actual real after-tax income less reference; perceived AR; old AR law switched off) |
| 236-253 | expectations, kinds | ALREADY CURRENT + NEEDS NUMBERS (246) |
| 255-261 | NEW: income expectation forecasts the live income leg (au_cyx_*) | UPDATED |
| 263-275 | MCE/HY forms | UPDATED (MCE income PV forward, pi^e next quarter; HY keeps R0 forms) |
| 277-287 | consumption provenance | ALREADY CURRENT + NEEDS NUMBERS |
| 289-312 | Table consumption provenance | UPDATED (a_w provenance; s_M note) + NEEDS NUMBERS |
| 319-348 | dwelling host and target | ALREADY CURRENT (matches joint) |
| 350-367 | dwelling expectations | ALREADY CURRENT + NEEDS NUMBERS |
| 369-382 | dwelling provenance, anchor test | ALREADY CURRENT + NEEDS NUMBERS |
| 384-407 | Table dwelling provenance | UPDATED (house-price rows regrouped by provenance: rho/lambda estimated, loadings calibrated) + NEEDS NUMBERS |
| 410-460 | house prices: law (pi^e), provenance, residual, user cost (block-only), dwelling deflator readers | UPDATED + NEEDS NUMBERS (428-429, 452-456) |
| 462-486 | key responses | NEEDS NUMBERS (477 mechanism clause updated) |
| 489-510 | disclosed limitations | UPDATED (second: expected inflation in consumption too; third: speeds; fourth: government sentence removed, consumption tail disclosure 49 added) + NEEDS NUMBERS |
| 512-533 | relation to the reference | UPDATED |

Counts: S03 24 passages (UPDATED 14, ALREADY CURRENT 6, NEEDS NUMBERS only 4); S05 24 passages (UPDATED 15, ALREADY CURRENT 6,
NEEDS NUMBERS only 3). Many UPDATED passages also carry numbers listed in (b). None OUT OF SCOPE (the reference's text is in
appendix/reference/R03, R05).

### Fragment C: S04_supply.tex, S06_investment.tex, S07_labour.tex
#### S04_supply.tex
| lines | passage | status |
|---|---|---|
| 13-27 | section intro: CES, capital, trend labour; "sixty-five equations" (19) | ALREADY CURRENT (count: NEEDS NUMBERS) |
| 30-79 | trend labour input, NAIRU, unemployment identity, participation | ALREADY CURRENT |
| 81-87 | heads/hours split: θ_h paragraph | UPDATED (θ_h is not in the compiled model since the hours host, SP.C1/R212; AU_H_GAP is live, not reporting-only) |
| 90-120 | capital stocks equation | UPDATED (K^B = K^B,nm + mining stock + farm stock K^B,ag; farm investment AU_IB_AG exogenous) |
| 122-152 | CES potential; readers of the output gap | UPDATED (employment reader is the hours-per-worker law and growth leg) |
| 163-184 | mining capacity; commodity price | UPDATED (mining investment reads the A$ commodity price) |
| 186-203 | dwellings, agriculture, non-market | ALREADY CURRENT |
| 205-230 | non-mining market sector, eq. dd_supply_qnnm | UPDATED (market effective labour = trend effective labour + lagged market share of trend heads from a reference path, row GM; world-demand capacity leg reads AU_WDR_DD_BAR, so a world-demand shock no longer moves capacity) |
| 232-248 | sector employment eq. dd_supply_emp | UPDATED (four-quarter average of trend employment; non-market heads unit long-run elasticity through a smoothed term, row GN; market host is total hours) |
| 250-279 | inventory identity, wedge, nominal layer | UPDATED (farm-held inventories + new in-transit farm stock AU_S_AGS eq. dd_supply_ags, CO7; ABS reference-year re-basing and the IO bridge's basic-to-purchasers' conversion, IS1/IS2; mining GOS net of tax and royalties pays the foreign owners, CO8.E1) |
| 294-303 | sector probe shares and walls | NEEDS NUMBERS |
| 305-320 | provenance paragraph | UPDATED (θ_h removed; GN smoothing estimated, farm run-down calibrated) |
| 322-357 | supply coefficient table | UPDATED (θ_h row and note removed); other rows ALREADY CURRENT as structure, values NEEDS NUMBERS only if the pilot moves them |
| 359-400 | long-run neutrality LR1-LR4, commodity/world-demand permanent arms | NEEDS NUMBERS (and see (c)1: "every LR1 and LR2 row passes" is contradicted by the R430 rows) |
| 403-419 | responses to supply shocks | NEEDS NUMBERS |
| 422-441 | disclosed limitations | UPDATED (θ_h sentence removed; sustained government spending closes through the equilibrium real rate reading absorption, row GA; world demand a pure demand shock, row XC; farm harvest held in the in-transit stock) |
| 444-end | relation to the feature reference | ALREADY CURRENT |

#### S06_investment.tex
| lines | passage | status |
|---|---|---|
| 9-27 | intro | UPDATED (cash rate and ten-year in the user cost; mining target in A$; IB includes exogenous farm investment AU_IB_AG) |
| 30-89 | non-mining notation, target, belief component | ALREADY CURRENT |
| 90-128 | host; PV loadings (113-117) | ALREADY CURRENT (loadings NEEDS NUMBERS) |
| 119-141 | demand leg, Tobin's q | ALREADY CURRENT |
| 143-166 | identities eq. dd_investment_pim | UPDATED (K^B = K^nm + K^m + K^ag; q, not the accelerator, reads K^nm); "eleven equations" NEEDS NUMBERS |
| 169-233 | user cost eq. dd_investment_uc and text | UPDATED (funding rate = 0.25 cash + 0.75 ten-year, row 4.4; a_i IMPOSED = 1-ρ_r, long-run gain one, row 2.2; R0 ten-year PV reads the live policy-rate gap; companion user-cost law at the live law's persistence (CO3) and reduced-form cash-rate loading (row 2.2), does not see the term premium) |
| 236-262 | mining target eq. dd_investment_m_target | UPDATED (target reads p^com,A = p^com + (s_gap+s_bar)/100 + cross-rate wedge) |
| 263-303 | mining host and PV | UPDATED (stock-adjustment term b4(o^m - k^m - c_k), row 1.5; short-run leg on Δp^com,A; PV slot reads the real rate net of the FEER part plus an S_GAP state, row MF); coefficient values NEEDS NUMBERS |
| 304-333 | commodity price laws | UPDATED (step shock ε^step on the observed level; realised permanent rise = class arm); "thirty equations" NEEDS NUMBERS |
| 336-379 | provenance and anchor tests | UPDATED (provenance classes rewritten; mining part rewritten qualitatively: speed calibrated, the rest estimated with speed held; old mining t-tests against the port dropped) |
| 380-427 | provenance table | NEEDS NUMBERS (a_i row and the three mining rows stale: value and status; stock-gap row missing) |
| 429-460 | key responses | NEEDS NUMBERS; mechanism sentences UPDATED (mining reads the appreciation on a rate rise; world demand explanation via FEER and no capacity spillover) |
| 462-475 | double count removed | ALREADY CURRENT |
| 477-485 | speeds and slow modes | UPDATED (sustained spending now closes through the real exchange rate, row GA; moving neutral rate tested and not adopted) |
| 487-494 | forward regimes | NEEDS NUMBERS |
| 496-504 | episodes | UPDATED (replications predate the mining stock-adjustment and A$ reading) |
| 507-end | relation to the reference | UPDATED (user-cost weights and gain one; mining A$, stock adjustment, calibrated speed) |

#### S07_labour.tex
| lines | passage | status |
|---|---|---|
| 12-25 | intro | UPDATED (no wage-side real-wage correction; real wage pinned on the price side); "ten equations ... four" NEEDS NUMBERS |
| 27-59 | notation table | UPDATED (rw definition; demand gap unit) |
| 64-80 | target eq. dd_labour_target | UPDATED (trend component is trend market HOURS AU_LSTAR_MKT_L; parameter name au_hrs_scale; stale names au_n_hat_w/au_emp_scale/au_n_hat_pop/au_n_dpop_rho renamed to the compiled names) |
| 81-112 | hat law eq. dd_labour_hat and companion | UPDATED (market output gap = YHAT_NM_DEM/w_qn_nm, row 3.1; θ_h retired; real-wage leg at zero, row 3.2a, relative-factor-price leg tested and rejected; companion forced by the estimated Okun map, scaled by 1/w_qn_nm, row 2.5) |
| 114-146 | host, MCE form | UPDATED (MCE leg reads the market gap) |
| 148-159 | provenance | UPDATED (speed calibrated inside the hours interval) |
| 161-193 | coefficient table | NEEDS NUMBERS (b_0 row value/status, a_rw row, s_n "free estimate 0.988") |
| 195-210 | EC speed paragraph | UPDATED (port no longer carried; speed calibrated, row 3.4); root modulus 0.64 at 207 NEEDS NUMBERS |
| 212-220 | launch add-factor | UPDATED ("ported speed" -> host's speed); numbers ALREADY CURRENT as history |
| 225-248 | other employment eq. dd_labour_leaves | UPDATED (four-quarter average; GN smoothed unit long-run term) |
| 250-266 | unemployment identity, participation | ALREADY CURRENT |
| 267-276 | NAIRU, trends | UPDATED (one sentence: the market potential reads the same trend market employment) |
| 281-317 | wage Phillips curve, eq. dd_labour_wage / dd_labour_rw | UPDATED (real-wage legs removed; rw = price target - VA price = minus markup gap, with capital deepening netted; rebase retired) |
| 319-331 | slack form | UPDATED (Phillips slope re-estimated four times larger, not significant, kept) |
| 333-346 | provenance (wages) | UPDATED (real-wage ECs re-specified); "dominant root 0.94 (0.87 before)" at 340 NEEDS NUMBERS (disclosure 60 says 1.00) |
| 348-352 | anchors | UPDATED (anchored once, on the price side; unit root; rebase retired) |
| 354-374 | key responses | NEEDS NUMBERS; cost-push mechanism UPDATED (unemployment now rises; leg off) |
| 376-396 | limitations | UPDATED (two-lobe decomposition marked as earlier record; speed calibrated) |
| 398-end | relation to the reference | UPDATED |

Counts: UPDATED 37, ALREADY CURRENT 13, NEEDS NUMBERS-only 9 (plus number items inside UPDATED passages, listed in (b)), OUT OF SCOPE 0.

### Stage G fragment D: S08_prices.tex, S09_trade.tex, S10_fiscal_monetary.tex
#### S08_prices.tex (all passages describe the model of record)
| lines | passage | status |
|---|---|---|
| 10-22 | block intro; two organising features | UPDATED (markup over trend ULC, no price-level anchor; deflators estimated in FR-BDF form). "fifty-six equations" NEEDS NUMBERS |
| 32-39 | the observable (VA price series) | ALREADY CURRENT |
| 41-67 | the target | UPDATED (eq. dd_prices_o rewritten: c0 + ln W - prod - capital deepening; real-wage relation enforced once on the price side) |
| 68-79 | belief component and wage-inflation gap | ALREADY CURRENT (coefficients checked live) |
| 80-107 | host equation and short-run legs | UPDATED (inflation-anchor term, RER leg as gap from equilibrium q^eq, ULC leg imposed 0) |
| 109-123 | expectations | UPDATED (PV^o no longer a constant). Belief loadings line 116-117 NEEDS NUMBERS |
| 125-134 | provenance paragraph | UPDATED (speed calibrated FR-BDF, lag estimated, ULC imposed 0, anchor derived) |
| 136-165 | Table tab:dd_prices_host | NEEDS NUMBERS (values, provenance column and native-fit column all describe the old ported host; rebuild from prices_block_report.txt lines 82-85, 246-253) |
| 167-180 | what the data say | UPDATED (rewritten: markup imposed against data; earlier price-level form replaced) |
| 185-210 | deflator common form | UPDATED (FR-BDF template; estimated in the pilot) |
| 212-225 | import prices | UPDATED (energy imports an identity on the fuel price; composite at ABS import shares) |
| 227-251 | export, investment, mining deflators | UPDATED (three typed export deflators at the VA price level; business-investment VA leg; dwelling import leg 0; mining VA price on the real A$ commodity price + bulk wedge, long-run elasticity IMPOSED at the accounting value (CO5); garbled "The on the..." sentence fixed; user-cost rate leg now gain one) |
| 253-271 | government deflator | UPDATED (intercept on market VA inflation; wage elasticity = non-market VA wage share) |
| 273-300 | Table tab:dd_prices_deflators | notes UPDATED; rows NEEDS NUMBERS (energy row is now an identity, exports row is now three deflators; every value stale) |
| 305-327 | consumption deflator | UPDATED (FR-BDF form on the IO sector content; energy/food in levels; estimated) |
| 329-358 | headline CPI, energy, food | UPDATED (rent component: dwelling VA price relative to market VA price, wage loading 0, no level anchor). Weights/energy/food coefficients ALREADY CURRENT (checked live) |
| 360-367 | where CPI inflation comes from | UPDATED |
| 369-386 | nominal exchange rate | UPDATED (PPP correction gone: nominal rate makes the price-deflated real rate equal s + s_bar) |
| 388-401 | anchors at launch | UPDATED (deflator-star rebase; VA-target and real-wage rebase not run) -- see (c)1 |
| 403-422 | key responses prose | NEEDS NUMBERS; cost-push mechanism UPDATED (base drift, not a return to a path; the "employment target reads the real wage" clause removed) |
| 424-449 | Table tab:dd_prices_responses | NEEDS NUMBERS |
| 451-467 | disclosed limitations | UPDATED (first and fourth items); fifth item NEEDS NUMBERS |
| 469-486 | relation to reference | UPDATED |

#### S09_trade.tex
| lines | passage | status |
|---|---|---|
| 13-21 | intro, five parts | UPDATED (three export equations, RBA-type FX law, equilibrium on relative supply and absorption, NFA on nominal trade balance) |
| 30-37 | export split | UPDATED (farm exports); "thirteen equations" NEEDS NUMBERS |
| 38-79 | non-resource exports target and ECM | UPDATED (effective-labour leg removed; target-change term; speeds estimated; short-run FX leg 0; farm-use term gone) |
| 81-89 | farm exports + farm stock | UPDATED (new paragraph: own host on farm output; CO7 in-transit stock) |
| 90-128 | resource exports, mining gap | UPDATED (speeds no longer "the only estimated"; the overshoot sentence removed because the shipped speed is now below one). Speed values NEEDS NUMBERS |
| 129-178 | imports | UPDATED (export sub-legs in the index; import price shares; income channel via actual real income). Import speed value NEEDS NUMBERS |
| 180-272 | external position | UPDATED (TB_EFF on the nominal trade balance; owners' income from the sector layer's mining surplus net of company tax and royalties (CO8.E1); NFA anchor's commodity leg gone; long-run paragraph rewritten qualitatively). Transitory NFA rows NEEDS NUMBERS |
| 274-311 | exchange-rate law | UPDATED (RBA-type EC with momentum; persistence by ruling) |
| 312-326 | UIP present value | UPDATED (R0 reads the live lagged policy-rate gap) |
| 327-377 | equilibrium rate and nominal rate | UPDATED (FEER relative to home supply; public absorption leg calibrated; PPP correction gone) |
| 379-405 | commodity prices | UPDATED (channels: mining VA price, owners' surplus, taxes and royalties, public share to households) |
| 407-425 | commodity-to-AUD impact | NEEDS NUMBERS (measured on a much earlier record) |
| 427-491 | key responses, table | NEEDS NUMBERS |
| 493-506 | disclosed limitations | UPDATED (lag disclosure 25 replaced; speeds now estimated) |
| 508-528 | relation to reference | UPDATED |

#### S10_fiscal_monetary.tex
| lines | passage | status |
|---|---|---|
| 8-22 | intro | UPDATED (R0 yield PV reads the live rate gap). Equation counts NEEDS NUMBERS |
| 58-131 | government consumption, public investment | ALREADY CURRENT (not re-verified line by line against the GA reference path; no change in scope) |
| 133-226 | taxes, transfers, debt rule | UPDATED (stabiliser stacking sentence added) |
| 228-246 | government deflator | UPDATED (market VA intercept; wage-share calibration). "about 0.09 pp" NEEDS NUMBERS |
| 251-292 | policy rule and provenance | UPDATED (smoothing re-test without ELB quarters, kept; provenance sentence now says the smoothing is calibrated) |
| 293-308 | long-run properties | UPDATED (no "small permanent output gap": absorption leg; nominal stability = perceived target, rule-off test; neutral-rate integral re-tested and not adopted) |
| 309-315 | expectations of the rule | ALREADY CURRENT |
| 316-333 | inflation anchor | ALREADY CURRENT |
| 338-377 | ten-year yield | UPDATED (eq. i10y_r0: live i_{t-1}, not the belief state) |
| 378-395 | mortgage and deposit rates | ALREADY CURRENT |
| 397-422 | user cost of business capital | UPDATED (cash/long-rate weighted cost of debt; gain one imposed; companion uses the live persistence and reduced form (rows 2.2, CO3)) |
| 424-466 | key responses table | ALREADY CURRENT as a table (rows regenerated by Check S10T on the 2026-11-13 class table; will need regenerating after COF1) |
| 467-503 | key responses prose | NEEDS NUMBERS; government-spending sustained-shock sentence UPDATED (absorption leg); term-premium paragraph UPDATED (wealth channel, gain one, companion persistence) |
| 504-520 | disclosed limitations | UPDATED (sustained spending item) |
| 522-540 | relation to reference | UPDATED |

### Slice E: S11_properties, A_pac, E_data, F_solution, G_oos
S11_properties.tex
| lines | passage | status |
|---|---|---|
| 1-15 | %% header comment: sources cite SPM8L1 / 43d1771b820a / ISDL1 | NEEDS NUMBERS (comment; re-point to the final battery's record) |
| 20-39 | section intro, regime definitions | NEEDS NUMBERS (L29 record blob 43d1771b820a); regime text ALREADY CURRENT |
| 42-58 | declaration, amendments, scoreboard footnote | NEEDS NUMBERS (amendment count, ISDL1; Check SB regenerates the table from the newest landing record) |
| 60-92 | scoreboard table and D2' paragraph | NEEDS NUMBERS (table guarded by Check SB; L86-92 prose unguarded) |
| 95-103 | LR probe method | UPDATED (eighteen arms, L98) |
| 105-126 | LR table | NEEDS NUMBERS (lr_neutrality_report.txt; unguarded, typed) |
| 128-151 | LR prose | UPDATED (inflation-anchor terms, not a price-level anchor, L131-132; arm count L132; exchange-rate room sentence L144-146); numbers NEED NUMBERS |
| 154-170 | policy rule | UPDATED (nominal stability rests on the perceived target; rule-off result, L165-167); L157 line pointer NEEDS NUMBERS |
| 172-196 | monetary table | ALREADY CURRENT on NTL2 (generated rows, Check S10T); will regenerate at COF1 |
| 198-228 | monetary prose | UPDATED (consumption target on actual income, expected-inflation real rate, slower house-price correction L213-218; hiring target on market gap, not real wage L225-227); every number NEEDS NUMBERS |
| 229-234 | regime ordering | NEEDS NUMBERS (the ordering claim itself is false on NTL2: R0 -0.25, MCE -0.28, HY -0.25; re-derive from the final table) |
| 236-243 | calibrated-leg sensitivity | UPDATED (six legs incl. the NFA loading, twelve variants); ranges NEED NUMBERS |
| 246-256 | other shocks, inside counts | NEEDS NUMBERS (generated table via Check TT; prose counts typed) |
| 258-270 | government spending | UPDATED (sustained spending no longer leaves a permanent gap: public absorption in the equilibrium real rate, L268-270) |
| 272-284 | exchange rate | UPDATED (CPI pass-through through the estimated deflators L276-277; consumption two lobes and their cause L280-282) |
| 286-300 | commodity prices | UPDATED (realised permanent arm; real after-tax income and public share of the gain; mining VA long-run elasticity imposed at its accounting value; owners paid from receipts / sector surplus, NFA on the nominal trade balance) |
| 301-310 | world demand | UPDATED (farm exports on farm output, no potential spillover, FEER appreciation) |
| 311-318 | supply and anchor | NEEDS NUMBERS |
| 319-332 | term premium, cost push, residuals | UPDATED (wealth channel, user-cost gain one, companion follows the live law; cost-push unemployment mechanism, CES leg removed) |
| 333-387 | Australian suite table and prose | NEEDS NUMBERS (every AUSPAC cell is two to four records old; unguarded) |
| 388-445 | euro-area overlays | NEEDS NUMBERS (overlay run at RV4, e8eeaa56ced8); L442-444 cost-push CES clause removed (UPDATED) |
| 446-451 | fuel shock | UPDATED (household real rates on expected inflation; the dwelling-investment claim dropped) |
| 454-501 | scenarios and optimal control | NEEDS NUMBERS (EXAMPLE_* on 43d1771b820a, PHASE_OC_* on 1ba018de13bb) |
| 504-516 | relation to the feature reference | ALREADY CURRENT |

A_pac.tex
| lines | passage | status |
|---|---|---|
| 10-41 | intro + new scope paragraph | UPDATED (L31-41: which parts apply to both models, which describe the reference, where the dd model's hosts are described) |
| 44-131 | cost function, PV weights, +1 restriction | ALREADY CURRENT (generic) |
| 133-187 | VAR-based PV closed form, chi table | OUT OF SCOPE: describes the reference |
| 190-243 | growth neutrality; kappa form | generic part ALREADY CURRENT; L225-242 OUT OF SCOPE: describes the reference |
| 245-303 | iterative OLS, robustness | OUT OF SCOPE: describes the reference |
| 306-367 | m=1 recursion | recursion ALREADY CURRENT; L355-367 (REGIME flags, BK counts, 2026-07-25 pins) OUT OF SCOPE: describes the reference |
| 370-430 | h-vector construction | OUT OF SCOPE: describes the reference |
| 433-525 | business-investment PAC rejection | OUT OF SCOPE: describes the reference |

E_data.tex
| lines | passage | status |
|---|---|---|
| 12-39 | sourcing policy | ALREADY CURRENT |
| 41-61 | sample coverage | UPDATED (L51-54: equations estimated without or with dummies for 2020-21; deflators on the full sample); NEEDS NUMBERS for L45-47 sample lengths |
| 63-77 | house-price splice | ALREADY CURRENT |
| 77-134 | vintage inputs | UPDATED (L113-134: constructed histories: sector deflators and re-basing, household wealth ABS 5232, farm-exports bundle, IO shares) |
| 138-199 | data quality flags (June 2026 audit) | ALREADY CURRENT as a record of that audit (its coefficients are the reference's) |
| 201-214 | series inventory | ALREADY CURRENT (generated table) |

F_solution.tex
| lines | passage | status |
|---|---|---|
| 9-18 | intro | ALREADY CURRENT |
| 23-38 | R0 method | UPDATED (L31-36: R0 expectations read the live variables they stand for) |
| 39-51 | MCE/HY method | ALREADY CURRENT |
| 52-64 | expectation term under PF | NEEDS NUMBERS (mce_wedge_report.txt relative sizes, row DB2.6) |
| 66-96 | landing vs light battery; system roots; LR probe arms; extra arms | UPDATED |
| 97-107 | forward walls | UPDATED ("every landing battery") |
| 108-122 | identities | UPDATED (sector nominal VA on ABS history; market output as an input-output account; NFA on the nominal trade balance less owners' income) |
| 124-132 | ties | ALREADY CURRENT |
| 134-147 | units doctrine | ALREADY CURRENT |
| 149-159 | reference diagnostics | ALREADY CURRENT |
| 161-176 | what is not established | ALREADY CURRENT |

G_oos.tex
| lines | passage | status |
|---|---|---|
| 12-25 | intro | UPDATED (L20-24: both exercises ran on the October 2026 model and are not re-run) |
| 23-66 | pre-registered headline | NEEDS NUMBERS only if re-run (historical record of that run) |
| 67-80 | re-run 2026-10-12 | ALREADY CURRENT as a record |
| 82-89 | launch dive | ALREADY CURRENT as a record (hours host since changed: see c) |
| 91-130 | episodes table | ALREADY CURRENT as a record |
| 132-148 | reading | UPDATED (L140-146: post-pandemic re-estimation tense fixed; stale disclosure-4 pointer removed) |

Counts (slice E): UPDATED 22, ALREADY CURRENT 22, NEEDS NUMBERS 16 (several UPDATED rows also carry numbers listed in b),
OUT OF SCOPE (describes the reference) 6.

## (b) Numbers worklist (re-quote after the COF1 battery; do not edit before its artefacts exist)

### Fragment A: S01_intro, S02_overview, S12_conclusion, H_record (+ main.tex abstract, read only)
| file:line | sentence (abridged) | source |
|---|---|---|
| main.tex:18 | "537 endogenous variables, 211 shocks and 823 parameters" (Check I FAIL; live 544 / 213 / 832) | `model_facts.py --check` (counts) |
| main.tex:33,38 | output gap +0.246 % at Q39 (reference); "GDP between 0.42 and 0.63 per cent at the trough" (model of record) | the second from `auspac/probes/class_table_report.txt` eps_i gdp_pct |
| S01:40-41 | "compiles to 537 endogenous variables (443 declared), 211 exogenous variables and 823 parameters" (Check I FAIL) | `model_facts.py --check` |
| S01:104-105 | BGP: potential and GDP growth equal within 0.013 % a quarter | `auspac/probes/bgp_coherence_probe_report.txt` |
| S01:142-147 | GVA weights 0.583/0.118/0.1849/0.0928/0.0213; sigma 0.5366 | `model_facts.py au_w_qn_* bc_w_qn_dw au_sigma*` |
| S01:166-168 | Phillips slope about 0.058 %/q per pp | `model_facts.py` (wage slope) / `wages_block_report.txt`; own lag number DROPPED (was 0.526, t 6.53; live au_w_pac_L1 is 0.14, calibrated) - re-quote if wanted |
| S01:172-174 | rule: smoothing 0.92, inflation weight 0.086, long-run response 1.08, slack -0.0273 | `model_facts.py au_taylor_rho au_taylor_pi_r au_taylor_u_r`; disclosure 33 (now 0.0815 and about 1.02) |
| S01:189-191 | +100 bp GDP trough -0.38 / -0.44 / -0.51 (Q7) | `class_table_report.txt` eps_i gdp_pct; `tables/tab_s11_auspac_three_regime.tex` |
| S01:200-207 | permanent commodity +10 %: GDP 0.83/0.78/0.76, output gap +0.35 at Q200, RER 2.1-2.5, consumption 0.60-0.74, business investment 2.2-2.5 | `class_table_report.txt` eps_tot_perm; `lr_neutrality_report.txt` |
| S02:42-56 | block equation counts (27, 11, 16, 30, 10, 4, 56, 13, 7, 64, 32, 4, 65, 67, 3) | `documentation/AUSPAC_MODEL_DESCRIPTION.md` section 1 headers (regenerate first) |
| S02:94-99 | drift about 0.55 %/q; coherence 0.5538 / 0.5540; 0.001 pp | `model_facts.py au_g_y`; `bgp_coherence_probe_report.txt` |
| S02:101-110 | 0.625 %/q target; lambda 0.93, omega 0.3 | `model_facts.py au_pi_ss au_lambda_pibar au_omega_pibar` |
| S02:140-146 | partition weights | `model_facts.py` as above |
| S02:227-232 | host alphas 0.1200 / 0.0700 / 0.0500 / 0.1269 / 0.5034 / 0.2577 (live: mining 0.03, hours 0.3, price 0.05) | `model_facts.py au_ecm_pac_*` (after the COF1 pilot) |
| S02:257-259 | rho 0.92, "Australian estimate 0.9615", phi_pi 0.0865, phi_u -0.0273, long-run 1.08 | `model_facts.py au_taylor_*`; disclosure 33; night-batch ex-floor estimate in `research/audits_reviews/dynamics_review_2026-11-10/evidence/night_2026-11-12/offline_estimates.txt` |
| S02:328 and S02:472, S12:222 | "about half of the fiscal unemployment response is public hiring" (disclosure 15 now says about three-quarters) | disclosure 15 / `class_table_report.txt` eps_g |
| S02:347 | beta 0.98 | `auspac/model/build_joint_mce.m` |
| S02:383 | m=1 vs native order-m wedge at most 2.3e-3 (dwelling) | `auspac/probes/mce_wedge_report.txt` |
| S02:392-398 | dims 537 / 443 / 94 / 443 eqs / 211 exo / 823 params (Check I FAIL) | `model_facts.py --check` |
| S02:417-452 | headline table, 16 cells x 3 regimes, and class bands | `class_table_report.txt` (eps_i, eps_g, eps_s, eps_tot_perm), `auspac/parity/class_bands.txt` |
| S02:455-486 | the four headline paragraphs (troughs, 10y, RER, CPI, unemployment, quarters) | `class_table_report.txt` |
| S02:488-489 | INSIDE counts 26 / 23 / 24 of 40 | `class_table_report.txt` summary; `auspac/ledger/COF1.done` |
| S12:71-76 | +100 bp GDP 0.38/0.44/0.50; consumption 0.31/0.41/0.33; unemployment 0.08/0.10/0.10 | `class_table_report.txt` eps_i |
| S12:93-96 | OOS "6 of 16 cells", "42 of 43 origins" | Appendix G sources (not a model number; unchanged unless re-run) |
| S12:131-139 | profile intervals: dwellings 0.05 (0.02-0.08, ported 0.540), mining 0.02 (0.01-0.03, ported 0.127), business investment 0.002-0.070, FR-BDF 0.096; business 0.07; consumption 0.12 | `auspac/blocks/{dwelling,mining,business_inv}_block_report.txt`; `model_facts.py au_ecm_pac_*` |
| S12:144-147 | employment root pair modulus 0.89, period about eight quarters; dwelling pair 0.75 | `auspac/aux/host_roots_pin.txt` (disclosure 31 says 0.64 / 8.6 since R379; hours speed now 0.30) |
| S12:171-173 | fuel shock: dwelling investment +0.09 % at Q3 (0.31 before) | scenario/probe behind disclosure 11 / row DW1 |
| S12:179-183 | commodity impact appreciation 1.74 %, elasticity 0.17 vs 0.22-0.27; long run 2.1-2.3 % | `evidence/db5/comfx_impact.md` (stale vintage), `class_table_report.txt` eps_tot_perm |
| S12:224 | capital and NFA half-life about 30 quarters | disclosure 13; `lr_neutrality_report.txt` |
| H:14-15 | 537 / 443 / 94 / 211 / 823 / thirteen blocks (Check I FAIL; the block count also differs from S02's fifteen-row table) | `model_facts.py --check`; `AUSPAC_MODEL_DESCRIPTION.md` |

### Fragment B: S03_expectations.tex and S05_households.tex (stage G pass 1)
Source key: CT = `auspac/probes/class_table_report.txt` (block named); MF = `python3 auspac/aux/model_facts.py <name>`;
BR = `auspac/blocks/<block>_block_report.txt`; DISC = `auspac/scenario/DISCLOSURES.txt`. "live now" = MF value at 1717d19b, which
the running battery's pilot may still move for estimated parameters.

#### S03_expectations.tex
- 126-127: "live rule carries persistence 0.92 (calibrated; the Australian estimate is 0.9615) and an inflation response of 0.0865 ... long-run response (1.08) ... unemployment response -0.0273". MF au_taylor_rho (0.92), au_taylor_pi_r (live now 0.0815, stale), au_taylor_u_r; estimate and long-run response from BR policy and DISC 33/72 (ex-floor estimate 0.9435, s.e. 0.020; long-run inflation response 1.02).
- 129-132 (added, no number): smoothing interval; check wording against the register §1.-1173 / DISC 72 (i) when re-quoting.
- 144-145: "the 10-year sum loads the rate gap at 0.21". MF / joint AU_PV_I coefficient on AU_I_GAP(-1) (0.2062 live).
- 225-233, Table hosts (ec, lags, GN): consumption 0.12/0.01/+0.1251 (current); business 0.07/0.33,0.11/+0.0878; dwelling 0.05/0.20/+0.1793; mining "0.1269 / 0.0742 / +0.1011" (live now au_ecm_pac_mining 0.03, au_ib_m_pac_L1 0.2397: stale); employment "0.5034 / 0.40, -0.0048, 0.0201 / -0.0133" (live au_ecm_pac_l 0.30: stale); price "0.2577 / 0.3037 / +0.0116" (live au_ecm_pac_pq 0.05, au_pq_pac_L1 0.5822: stale). MF au_ecm_pac_*, au_*_pac_L*, pac_*_pac_growth_neutrality_correction.
- 263: "income-tax gap at -0.1032 (its live present-value loading)". MF au_c_tw_tau (live now -0.1333, stale).
- 262: "rate and inflation gaps at ∓0.0115". MF au_c_tw_i (current).
- 296-298 (footnote): ratio S before/after the dl switch (+0.66 ... +2.40). Historical record (DB1_RESULT.md), keep or mark [superseded]; not re-measured.
- 337-350, Table hvec: every h_pac_* value. MF h_pac_* / `documentation/AUSPAC_MODEL_DESCRIPTION.md` §4 regenerated. Known stale: consumption income ratio -0.1121 (live h_pac_consumption_component4_var_AU_YH_RATIO_lag_1 -0.0257); employment, price and mining hats moved with their speeds.
- 438-447: "beta = 0.98", "beta_c = 0.95". MF beta_pac / the ported object (current).
- 465-493, Table wedge and notes (measured on 77c2f1ad9268): `auspac/probes/mce_wedge_report.txt` re-run on the final model (see (c)).
- 501-509: "loading 0.0185", "persistence 0.995", "5 per cent ... 46 years", "10--30 per cent". MF au_s_uip; the RI.B record (historical).
- 526: "differ by at most 0.03 percentage points (disclosure 9)". DISC 9 re-quote.
- 539-562, Table monetary (bands and R0/MCE/HY extrema for GDP, consumption, business investment, unemployment, CPI, real exchange rate, 10-year): CT block eps_i (MCE = PF column); band flags (dagger) recomputed.
- 564-578: every number and band verdict in the interpretation paragraph (10-year +0.21/+0.39/+0.42 and "above the class band"; RER 0.9 vs 0.6; GDP 0.27/0.30/0.33 "HY is the deepest"; consumption MCE excess 0.05; "unemployment below the band in every regime"; "CPI inside the band in every regime" (on NTL2 MCE and HY were past the edge); "regimes agree on sign everywhere"). CT eps_i; DISC 18, 72.
- 587-588: discount factors 0.98/0.92/0.95 (current).

#### S05_households.tex
- 17-18: "twenty-seven equations ... dwelling block 16" (dimension claims). Count from the generated `appendix/gen/ddB_equations.tex` / model object by block.
- 95: "au_s_crent, 0.2176". MF au_s_crent (0.217552, current to rounding).
- 108: "a_tau = -0.70 x ... = -0.1333 (au_c_pvtax)". MF au_c_pvtax (current), rho_tau_PAYG.
- 127-128: "au_c_tw_i_live = -0.0115", "semi-elasticity about -0.29 per cent per 100 bp". MF au_c_tw_i_live (current); semi-elasticity derivation unchanged.
- 131: "a_w = 0.1193 (au_c_w)". MF au_c_w (live now 0.1, stale). Also Table row 302.
- DROPPED (structure gone): old line "the dominant loading, on yh_{t-1}, is 0.1534" (now omega_yh, the weight in AU_PV_YH, 0.5696 live; MF has no name for it: read AU_PV_YH in the joint or `auspac/blocks/consumption.m` pv_written); old "rho_w = 0.9 (au_rho_wlth)" (now 0); old "s_res = 1 - phi_fo (au_tg_res = 0.3)" (now au_chi_cit_gos + au_chi_roy_vn, 0.2196 live); old "rho_yh = 0.7837, a_yh,y = 0.12, a_yh,u = -0.07 ported" (now the perceived rho_yh_aux 0.9636 estimated; a_yh_y = a_yh_u = 0). Pass 2 may quote omega_yh, rho_P (au_yp_rho 0.95, calibrated), rho_yh_aux and the wealth shares (au_kappa_ph/au_kappa_nwy 0.6887, au_kappa_fw 0.5129, au_kappa_debt 0.2016) from MF. [superseded]
- 178: "phi_fo_w_qn_m = 0.0826". MF (current).
- 182: "au_consumption_tar_const = -0.6472"; Table 309 "-0.5288". MF au_consumption_tar_const (live now -0.6366; both stale and inconsistent with each other). [superseded]
- 188: "au_tg_rp0 = 0.9469". MF au_tg_rp0 (live now 0.8451, stale). [superseded]
- 199, 304: "au_tgm_res = 0.5146". MF (current).
- 209: "consumption about -0.56 per cent at the 200th quarter" (historical level-form record).
- 230-231: "rho_tau = 0.776", "alpha_tau = 0.05". MF rho_tau_PAYG, alpha_tau (current).
- 246: "constant 0.0060, loading 0.0214; growth-neutrality correction gamma^c = 0.0719". MF h_pac_consumption_component1_*, pac_consumption_component1_pac_growth_neutrality_correction (live 0.1251; stale, and inconsistent with S03's table).
- 278-287: consumption speed 0.12 vs 0.2006, interval 0.04-0.14; real-rate estimates -0.0175 (t -2.11, -0.72), -0.0237 (t -3.38). BR consumption; DISC 37.
- 300-310, Table consumption: -0.0115; a_tau "-0.2387" (MF au_c_tw_tau live -0.1333, stale); a_w 0.1193 (stale); b3_c 0.08 / IV 0.165 t 1.28; alpha_c_wb 0.18; dsr/dep; trwb 0.0309; kappa_0. MF each; BR consumption.
- 350-351: dwelling anchor constant 0.0046, loading 0.0059, gamma^h +0.1793. MF h_pac_ih_*, pac_ih_component1_* (GN current).
- 361-365: 0.699 + 0.301, 0.0074, 0.0044, 0.3607, 0.1261, 0.5397, and rate/inflation loadings -0.0050/0.0031 (358). MF au_ih_hat_*, h_pac_ih_*.
- 370-382: dwelling speed 0.05, lag 0.20, intervals, LR 236, accelerator 0.218/2.24/-4.45/-0.82, roots 0.94/0.21, complex pair 0.75/7.7. BR dwelling; DISC 30-31.
- 390-404, Table dwelling: au_ih_ygap_sr 0.2179 (current), au_ih_ceg 0.5481 (current), kappa^h_0 -5.1876, house-price rows "0.5114, 0.184" (live au_rho_ph 0.5645, au_lambda_ph 0.0303: stale) and "-0.8253, 0.8547" (live au_alpha_ph_r -0.1360, au_alpha_ph_hd 0.1409: stale), theta_uc 4, theta_stamp 2, rho_uc 0.95. MF; BR dwelling (row 4.3 / CO4 lines).
- 428-430: rho_ph 0.5114, alpha_ph,r -0.8253, alpha_ph,hd 0.8547, lambda_ph 0.184 (all stale as above), theta_uc 4, rho_uc 0.95, theta_stamp 2. MF.
- 452-456: AU_I_LH persistence 0.7917 (MF au_rho_lh, current), c_eg 0.5481, policy-lever persistences 0.9 / 0.95, rho_hd 0.714 (current).
- 466-477: per +100 bp consumption 0.28/0.39/0.31 and band verdicts ("R0 inside; HY beyond by 0.01; MCE by 0.09"); reference -0.73; dwelling 0.95/0.59/1.01 and band verdicts; government spending consumption 0.11/0.17 and band; commodity +10 % consumption 0.58/0.66 and band. CT eps_i, eps_g, the commodity arm.
- 479-486: appreciation consumption 0.08/0.09 and "raises consumption slightly" (on NTL2 R0/HY's largest move is a later rise, MCE a fall: sign wording must follow CT); "-0.23 before the import term" (historical, the import term is now off); dwelling 0.74 / 0.41 / 1.26 and band; fuel scenario -0.04/-0.05. CT eps_s (appreciation arm); fuel scenario report (`auspac/scenario/specs/` fuel example) or DISC 11.
- 493-494: "consumption response to the policy rate exceeds the class band in every regime" (on NTL2 only MCE does). CT eps_i.
- 497-499: fuel scenario dwelling 0.09 / 0.31. DISC 11.
- 504-505: "beyond about a hundred quarters" (quoted from DISC 49; re-check after COF1).
- 506-508: wedge 2.3e-3 dwelling, 1.2e-4 consumption. `auspac/probes/mce_wedge_report.txt` (see (c)).

### Fragment C: S04_supply.tex, S06_investment.tex, S07_labour.tex
Source keys: CT = `auspac/probes/class_table_report.txt`; LR = `auspac/probes/lr_neutrality_report.txt`; SEC =
`auspac/probes/sector_layer_report.txt`; MF = `python3 auspac/aux/model_facts.py <name>` (after the COF1 pilot/export);
BR = the block report named; KL = `auspac/KNOWN_LIMITATIONS.md` / `auspac/scenario/DISCLOSURES.txt`; ROOTS = Check ROOTS pin.

- S04:19 "sixty-five equations under the supply block" -- dimension, model object / `AUSPAC_MODEL_DESCRIPTION.md` block counts.
- S04:294-303 sector shares 10.6/54.3/17.8/8.6/2.2, wedge 6.4 %, growth 0.55 %/q, adding-up 3.4e-13, discrepancy 3e-16, wedge drift -0.17 pp -- SEC.
- S04:322-357 table values: all parameter values -- MF (re-check every row after the COF1 pilot; none edited).
- S04:369-379 LR1/LR2 numbers (0.983, 0.984, 0.988, 0.991, 0.989, 0.965, 0.983/0.985, 0.999, 1.038, 1.021/1.018/1.022, sector 0.99/0.91/1/0.98) -- LR, SEC.
- S04:381-391 LR4 MCE row +0.088; "Seventeen rows" LR3 and their description; half-life 30 q -- LR (COAF1 had 8 new LR3 rows: NFA after eps_c/eps_s/eps_ustar_B, dwellings, exports).
- S04:393-400 permanent world demand (+0.01 pp gap), commodity trend (0.39/0.26/0.32 potential, 0.66/0.63/0.60 GDP, +0.27 pp, class +0.70) -- LR, CT.
- S04:406-419 NAIRU arm (+1.02, +1.01, +1.7/+1.6 peaks, +0.72 pp, 1.53/1.38/1.54, CPI 0.19/-0.12, rate -0.20), population arm (0.98, 0.68/0.51 pp, +2.6 %), potential -0.02 % at Q21 -- CT, disclosure 22.
- S06:113-117 belief-component PV loadings (-0.0565, -0.0051, +0.0018, -0.0015; trend 0.0107) -- MF h_pac_binv_* .
- S06:105-109 b_0 0.07, b_1 0.33, b_2 0.11, φ^gn 0.0878 -- MF.
- S06:162 "eleven equations"; S06:333 "thirty equations" -- model object block counts.
- S06:204-215 ρ_r 0.891, t 35.74, derived a_π 0.109, a_rp 0.270, a_cg 0.108, a_cit 0.386 -- MF au_rkb_* (rho re-checked after the pilot; a_i is now 1-ρ_r, not quoted).
- S06:276-279 mining b_0 0.1269, b_1 0.0742, b_3 0.0986, φ^gn 0.1011 -- stale (compiled: speed 0.03 held; lag, leg, b_4 estimated) -- MF au_ecm_pac_mining, au_ib_m_pac_L1, au_ib_m_pcom_sr, au_ib_m_kgap; BR mining_block_report.txt.
- S06:291 h_o -0.1269, h_gap 0.0812, h_bar 0.1263, h_d 0.1039 (h_s not quoted) -- MF h_pac_mining_*.
- S06:356-366 non-mining anchor tests (0.053 vs 0.07, t -0.64; -0.19, t -6.29; accelerator; profile [0.051,0.100]; PAC-consistent intervals) -- BR business_inv_block_report.txt ANCHOR TEST lines.
- S06:401 table a_i "0.068 / Calibrated / earlier OLS t 3.88; -0.023" -- stale: now IMPOSED 1-ρ_r; MF au_rkb_i10y.
- S06:402 table ρ_r 0.891 "on the data history 0.928" -- BR financial_block_report.txt.
- S06:408-410 table mining rows b_0/b_1/b_3 value, status and native estimate -- stale; BR mining_block_report.txt; add a row for b_4 au_ib_m_kgap.
- S06:433-442 monetary business investment (-1.06 Q12 R0, -1.23 HY, -0.65 MCE, band -3.3..-0.67; history -1.75/-2.67, -1.09/-0.83/-1.32), term premium -1.1 at Q7 -- CT (NTL2 read -0.39/-0.57/-0.41, below the band).
- S06:445-450 permanent commodity +2.15/+2.01/+2.11, band 0.37..3, first lobe +0.5 -- CT.
- S06:452-460 world demand +0.07/-0.07, band +0.165..+0.55, -0.12 -- CT, disclosure 12.
- S06:489-494 announced-rate -2.1 by Q16; m=1 vs order-m 1.0e-3 -- forward-guidance scenario report, disclosure 21/9.
- S06:497-500 episodes RMSE 22.5 vs 54, under-prediction 62 % -- DB4.3 episodes SUMMARY (pre-dates the mining rows; re-run or mark as earlier record).
- S07:23 "ten equations ... four" -- model object block counts.
- S07:97-99 au_l_dpop_rho 0.5579 -- MF (current, matches).
- S07:170 table b_0 "0.5034 CARRIED ..." -- stale: au_ecm_pac_l 0.3 CALIBRATED inside the native 95 % interval (native 0.167, s.e. 0.112); BR employment_block_report.txt.
- S07:171-179 table b_1..ρ_h values and hours-fit t's -- BR employment_block_report.txt.
- S07:180 table a_rw "-0.138 DERIVED -σ(1-ρ_n)" -- stale: au_n_rw = 0 (leg off, row 3.2a).
- S07:182 table s_n "free estimate 0.988" -- BR (is a free estimate of the hours-target scale still printed?).
- S07:196-201 heads-host history (0.047, t -19.7, [0.047, 0.095]) -- kept as history; verify against BR or mark as earlier record.
- S07:207 "pair of modulus 0.64" -- ROOTS (C1F1 re-pin: employment pair 0.66 at 12.9 q).
- S07:216 launch add-factor 0.80 / 0.40, decay 0.9 -- ALREADY CURRENT as history.
- S07:236-238 shares 0.307/0.015/0.029; elasticities 0.2538/0.2414/0.25; 0.1762 -- MF.
- S07:332-345 wage provenance: λ_w 0.14, 0.062 (t 0.77), 0.142 (t 1.72), 0.498 (t -5.33), γ_w 0.20 (t 1.70), anchor 0.72, prod 0.86, κ_w 289.8781, spill-over 0.007816 -- MF, BR wages_block_report.txt.
- S07:340 "dominant root 0.94 (0.87 before)" -- stale (disclosure 60: 1.00); ROOTS / BR.
- S07:357-364 monetary unemployment (0.07/0.13/0.09, band 0.11..0.22) and fiscal (0.32, 0.39, -0.31, -0.39, band -0.44..-0.19) -- CT (COAF1: +0.080/+0.169/+0.084; fiscal -0.435/-0.510/-0.434, MCE now OUTSIDE).
- S07:368-374 appreciation (0.14 Q10, 0.30 Q4, comparator 0.35), NAIRU arm (0.72, 1.53, 1.38) -- CT (COAF1 appreciation +0.34/+0.59/+0.33).
- S07:366-367 cost-push: the qualitative claim "now raises unemployment slightly in all three regimes" was read off the COAF1 class table (08:39 today, NTL2 joint: +0.067/+0.071/+0.066 pp); re-verify the sign on COF1.

### Stage G fragment D: S08_prices.tex, S09_trade.tex, S10_fiscal_monetary.tex
| file:line | sentence (abridged) | source for the re-quote |
|---|---|---|
| S08:15 | "The block has fifty-six equations." | dimension: `auspac_model_object.json` / generated description, price block count |
| S08:116-117 | belief-component loadings (-0.224, 0.079, 0.053, 0.021) | h-vector `h_pac_pq_component2_*` in the compiled object (`model_facts.py --like h_pac_pq`) |
| S08:121-122 | MCE vs belief price expectation differ by at most 8e-6 (disclosure 9) | `auspac/probes/mce_wedge_report.txt` |
| S08:136-165 | whole Table tab:dd_prices_host (b0 0.2577, b1 0.3037, ULC 0.3488, native fits, t-stats, notes) | `auspac/blocks/prices_block_report.txt` lines 82-85 and 246-253; add a row for au_pq_pitar (derived) |
| S08:224 | "0.55 of a change ... within the quarter" (non-energy import pass-through) | `prices_block_report.txt` au_pmne_sr |
| S08:240 | history residuals average +1.45 and -3.0 per cent a quarter | prices_block_report.txt residual summary for the dwelling and export deflators (export is now three deflators) |
| S08:244 | "the import speed re-estimates at 0.128" | `imports_block_report.txt` (live au_ecm_pac_m differs) |
| S08:268-269 | government deflator "about 0.09 percentage points a quarter above the target" | no-shock path, `auspac/probes/bgp_coherence_probe_report.txt` or the baseline |
| S08:273-300 | whole Table tab:dd_prices_deflators (rows, values; energy row and export row structure) | `prices_block_report.txt` DF and XD sections |
| S08:406-421 | monetary, appreciation, fiscal, commodity CPI responses; RBA band statements; half/twice demand-leg range (disclosure 32); cost-push impact, policy rate, GDP, unemployment | `auspac/probes/class_table_report.txt` (COF1), `calibrated_leg_sensitivity_report.txt` |
| S08:424-449 | whole Table tab:dd_prices_responses with band column | `class_table_report.txt`, `auspac/parity/class_bands.txt` |
| S08:461-462 | VA-price pass-through to GDP deflator 0.27 / 0.41 (disclosure 26) | the nominal-layer probe cited by disclosure 26 |
| S09:31, 132 | "thirteen equations", "seven equations" | compiled object block counts |
| S09:114-115 | au_xres_a 0.9838 (t 11.78), au_ecm_xres 1.1911 (t 13.48), 126 obs | `auspac/blocks/exports_block_report.txt` (live 0.882 / 0.722) |
| S09:124 | world-demand multiplier about half the class's | `class_table_report.txt` world-demand arm |
| S09:166-171 | import speed 0.128 (t 3.51), lag 0.146, knife-edge 0.0249, t vs carried | `imports_block_report.txt` (live au_ecm_pac_m 0.1515) |
| S09:254 | "small NFA leg (alpha 1.9e-4)" -- contradicts the 1.125e-4 quoted at the loading paragraph | model_facts au_s_nfa |
| S09:260-265 | transitory NFA rows (-0.25 at T/2, -0.03 at T=200, +0.08 / +0.19..0.20, half-life 30 q) | `auspac/probes/lr_neutrality_report.txt` (COF1) |
| S09:408-425 | commodity-to-AUD impact 1.74 %, elasticities 0.174 / 0.19, long run 2.1-2.3; episode replications (62 %, +3.6 / +6.4 pp, RMSE 22.5 vs 54, 6.5 vs 17) | `class_table_report.txt` commodity arm; episodes `evidence/db4/episodes/SUMMARY.md` (old record; re-run or mark as of that record) |
| S09:434-491 | Table tab:dd_trade_responses and all three response paragraphs | `class_table_report.txt` (COF1) |
| S10:9, 12-14 | "sixty-four", "four", "32 equations" | compiled object block counts |
| S10:242 | Baumol drift "about 0.09 percentage points per quarter" | as S08:268 |
| S10:261-262, 294, 507 | rule: 0.9600 / 0.9615 estimates, long-run response 1.02, 1.08 on the anchor gap | `auspac/blocks/policy_block_report.txt` |
| S10:349 note | "0.30 of the impulse (0.51 at the estimated 0.9615)" | arithmetic on the shipped rule; re-check after COF1 |
| S10:467-477 | policy-rate shock paragraph (0.28/0.34/0.36 GDP; CPI 0.09/0.13; unemployment 0.08/0.10; yield 0.21, 0.44/0.47; RER 0.50-0.96) -- disagrees with the table directly above it | `class_table_report.txt` |
| S10:478-492 | government-spending paragraph (1.00 impact, 1.20 peak, unemployment 0.31/0.32, consumption 0.11/0.18, policy rate 0.16-0.23, business investment 0.75/0.72/0.74) | `class_table_report.txt` |
| S10:495-503 | term-premium paragraph (0.22/0.56 business investment; 0.02/0.07 GDP) | `class_table_report.txt` term-premium arm |
| S10:510-511 | half/twice calibrated legs: monetary GDP -0.24..-0.35, fiscal within 0.01 | `auspac/probes/calibrated_leg_sensitivity_report.txt` (not re-run by light batteries) |
| S10:300 note | "twenty-five years" (neutral-rate integral test) | register §1.-1171 table (a pointer, not a battery number) |

### Slice E: S11_properties, A_pac, E_data, F_solution, G_oos
Guard coverage in S11: the monetary table L176-195 is regenerated by Check S10T (check_paper_response_tables.py, from
class_table_report.txt); Table tab:s11:auspac_three_regime is generated (Check TT); the scoreboard table L60-84 and its footnote
file name by Check SB (check_paper_scoreboard.py --write, from the newest landing .done); Check P reads only the frozen
reference's pins (3 of its registry entries find no claim); Check U's registry covers no S11 prose. EVERY OTHER NUMBER BELOW IS
UNGUARDED.

| file:line | sentence (abridged) | source |
|---|---|---|
| S11:29 | "computed on the record ... blob 43d1771b820a" | the COF1 record's joint blob (auspac/ledger/COF1.done) |
| S11:52-58 | "amended thirty-eight times ... (Amendment 38) ... ISDL1.done" | PRODUCTION_READY_DECLARATION_v3.md; Check SB --write for the footnote |
| S11:73-83 | scoreboard D2/D3 cells and footnote ("eight since row SP.H2aR5 ...") | Check SB regenerates cells; footnote prose from COF1.done D0 owners |
| S11:89-90 | D2' "MCE consumption after a permanent commodity-price rise is 0.62 ... 0.76 on the two records before" | class_table_report.txt eps_tot_perm consumption MCE; COF1.done D2' |
| S11:114-121 | LR table (GDP rows LR1/LR2/LR4/LR3) | lr_neutrality_report.txt (COF1) |
| S11:125 | "(model 43d1771b820a)" | COF1 joint blob |
| S11:128-140 | "+0.980 to +0.984", "993 wall rows, 992 pass, one fails", "53 rows ... 35 ... 10 ... +0.064", quarter-400 capital family | lr_neutrality_report.txt (COF1); lr_pin.txt owners; LOG Stage A table |
| S11:146-153 | world-demand and commodity-trend permanent gaps; no-shock gap closure | lr_neutrality_report.txt REPORT rows (COF1) |
| S11:157 | "consumption_joint.mod, line 2269" (rule is now at 2432) | the final joint |
| S11:161-164 | rule coefficients 0.92 / 0.0815 / -0.0273, 1.02; anchor weights 0.30 / 0.93 | model_facts.py (Check G passes them today) |
| S11:198-212 | monetary prose: GDP troughs -0.28/-0.34/-0.36, business investment -1.06/-0.65/-1.22, dwellings 0.8-0.9, RER 0.5-1.0, exports, imports, CPI -0.09/-0.13/-0.13, RBA band position, ten-year 0.21/0.44/0.47 | class_table_report.txt (COF1); the table above it is already NTL2 and disagrees with this prose |
| S11:213-214 | consumption -0.29/-0.30/-0.40; speed 0.12 | class_table_report.txt; model_facts.py for the speed |
| S11:221-224 | unemployment 0.08 / 0.10; "0.05 in R0 and 0.06 in HY before row SP.DY1a ... explains 5 per cent" | class_table_report.txt; drop or mark the SP.DY1a history [superseded] |
| S11:229-234 | regime ordering and "hybrid outside the bracket" | class_table_report.txt (COF1) GDP cells; FR-BDF numbers unchanged |
| S11:240-243 | sensitivity ranges (GDP -0.24..-0.36, u +0.07..+0.11, CPI -0.07..-0.15; FX and fiscal < 0.02) | calibrated_leg_sensitivity_report.txt (COF1) |
| S11:250-254 | "25 lie inside in R0, 23 in MCE and 24 in HY"; farthest cell; "8 in each regime ... archived model also outside" | class_table_report.txt INSIDE counts and the levels-model comparator column (NTL2 had 19/18/19) |
| S11:258-267 | government spending GDP 1.20, unemployment 0.31/0.32, CPI 0.2, "about half ... public-sector hiring" (disclosure 15 says three-quarters), consumption 0.11/0.19, business investment +0.75/+0.72/+0.74 and the knife-edge, exports, policy rate | class_table_report.txt eps_g row; DISCLOSURES 15 |
| S11:272-284 | appreciation: GDP 1.16/1.11/1.15, exports 2.9, business investment 1.18/0.83/1.17 (0.50-0.56 before), CPI 0.87-0.90, imports +0.6 (-0.4 before), consumption +0.07/+0.08, dwellings 0.35 / 0.73 at the ported speeds / MCE +0.36, policy rate, unemployment 0.15/0.34 | class_table_report.txt eps_s row (the consumption lobes after row 4.3) |
| S11:286-300 | commodity: business investment 1.6-1.8, consumption 0.48/0.52, MCE plausibility ceiling, GDP 0.47-0.52, RER 2.1-2.3, CPI 0.10/0.104, policy rate 0.07-0.12 | class_table_report.txt eps_tot_perm row; the dropped mining-VA elasticity numbers (1.14 impact, 1.22 archived) to be replaced by the imposed value from prices_block_report.txt (ROW CO5 line) if a number is wanted |
| S11:301-310 | world demand: GDP 0.07-0.08 / +0.04 Q2, exports 0.31-0.32, imports 0.18-0.22, business investment +0.05 / -0.15, "resource exports about half" | class_table_report.txt eps_wdr row (NTL2 R0 GDP ends -0.037) |
| S11:311-318 | NAIRU 1.5/1.3, policy 0.20; efficiency 0.97 at Q160, CPI -0.07..-0.09; population 0.98, dwellings 2.7-2.9, unemployment 0.6-0.7; anchor shock 0.04/0.14, 0.04-0.05, 0.5-1.4, 0.03 | class_table_report.txt; lr_neutrality_report.txt |
| S11:319-332 | term premium GDP 0.02/0.07, business investment -0.22/-0.58, dwellings +0.004..+0.02 (D3); cost push CPI 0.58, GDP 0.11, the dropped unemployment number (-0.17); consumption residual 0.90, policy 0.09-0.15 | class_table_report.txt eps_tp, eps_pQ_nm, eps_c rows; NTL2 noted the term-premium RER largest move changed sign in all three regimes |
| S11:356-366 | Australian-suite AUSPAC column (all cells) | class_table_report.txt (COF1); au_evidence.md for the peer side (unchanged) |
| S11:374-386 | suite prose (-0.24..-0.28, R384 variants, -0.10 CPI, consumption -0.27..-0.30 and its ratios) | class_table_report.txt; rule-variant numbers from the R384 evidence (historical, mark [superseded] or drop) |
| S11:394-422 | euro overlay table and its record note (RV4, e8eeaa56ced8) | re-run comparator overlays (T3 comparator, research/comparators/...SUMMARY_peaks.md) at the phase close |
| S11:425-445 | overlay prose (monetary, CPI, consumption, unemployment, fiscal, term premium, productivity, cost push) | same; disclosure 43 has newer T3 term-premium numbers (FWVC1) |
| S11:446-451 | fuel: consumption 0.025 / 0.030 | comparator fuel arm (re-run) |
| S11:468-471 | EXAMPLE_policy_rate: 0.42 / 0.52 / 0.59, surprises 0.51, announcement 0.03 | auspac/scenario/out/EXAMPLE_policy_rate* (regenerated at stage F) |
| S11:489-500 | optimal control: 0.5 / 0.7 pp, 4.8 %, 5.4 %, 5.1 %, 8.4 %, 27.9 % | auspac/scenario/out/PHASE_OC_EXAMPLE_* (regenerated at the phase close, CO9) |
| F:57-62 | MCE wedge relative sizes ("same order ... a fifth ... a third ... nil for mining") | auspac/probes/mce_wedge_report.txt (re-run on the final model) |
| F:94-96 | scale-ladder ranges (descriptive design, not results) | ALREADY CURRENT unless the ladder arms changed |
| E:45-47 | PAC NLS sample 1996Q2-2026Q2 (121 obs); OLS/SUR 124-126 obs | the block reports' sample lines (auspac/blocks/*_block_report.txt) |
| E:99 | US gap carried quarters 0.07 / 0.20 pp | data/build_us_ygap.py record (unchanged unless the vintage moves) |
| G:43-66, 72-79, 116-127 | every evaluation and episode number | historical record of the October 2026 model; re-quote only if the evaluation is re-run |
| G:139-140 | "does not beat no change in any headline cell" contradicts L75-76 of the re-run (8 of 16 better) | REPORT.md re-run tables: reword to the re-run's result |
| A:355-367 | BK counts and monetary output-gap troughs (2026-07-25 pins) | reference only: archive/pins/CURRENT_IRF_PINS.txt (frozen); leave |

## (c) Wrong about the dd model, too large for this pass

### Fragment A: S01_intro, S02_overview, S12_conclusion, H_record (+ main.tex abstract, read only)
1. **The abstract (main.tex:16-39)** is out of my edit scope and largely describes the reference: "the non-mining-market branch
   carries the PAC engine, estimated on 55 years of data" (the dd model has six hosts across blocks, samples from 1995), "each
   verified stable ... by the Blanchard--Kahn conditions" (the dd forward regimes are solved by perfect foresight and make no
   determinacy claim: S01:186-188), the reference's +0.246 % output gap, and the dd monetary range. It needs a rewrite of
   five sentences from S01/S02 once COF1's class table exists, plus the Check I dims.
2. **The headline numbers of S01 and S02 disagree with each other and with the live class table** (S01 monetary GDP -0.38/-0.44/-0.51
   against S02 -0.28/-0.33/-0.34, register NTL2 -0.246/-0.282/-0.253). Whole headline table S02:417-452 and its four
   paragraphs need regenerating from the COF1 class table; Check TT/S10T cover only the S10/S11 tables, so these two sections
   have no generator. Writing one (like `check_paper_response_tables.py`) would stop the drift.
3. **Disclosure 17 and KNOWN_LIMITATIONS still say the price level is anchored to the target path** (DISCLOSURES.txt line 17;
   KNOWN_LIMITATIONS §3 "the price level is anchored to the target path by design (R196)"). The paper now says the opposite,
   following the compiled model (`AU_PQ_O = log AU_W + c0 - AU_PROD_LAB - au_kd_on*AU_KDEEP(-1)`, joint :2765) and disclosure 60.
   Disclosure 17 needs a supersession note; the paper's S02:119 cites disclosure 60 instead of 17 for that reason.
4. **The commodity-scenario readiness verdict** (S12 "exchange-rate, terms-of-trade, world-demand and import-price scenarios are
   not supported", KNOWN_LIMITATIONS §2) is a ruling-backed verdict scored at RV4; much of its stated reason (over-subtracted
   owners' slice, world demand half the class's effect) changed with rows NF, XC, GA and CO8.E1. Re-scoring the readiness
   matrix is a principal's call, not prose.
5. **S12:16-40 and S01 do not explain the farm-stock, external-accounts and bulk-wedge rows numerically**; S02 now names them
   qualitatively. Section 9 (trade) is where their equations belong (another fork's slice).
6. Not verified: whether "resource revenue accrues to government net worth rather than to transfers" (S01:207) still holds now
   that the public share of the trading gain reaches household income (au_c_tg = 1, joint :2313). Left unedited; needs a read of
   the fiscal block's revenue legs.

### Fragment B: S03_expectations.tex and S05_households.tex (stage G pass 1)
1. **The MCE wedge table (S03 465-494, S05 506-508) is from 2026-10-09 (joint 77c2f1ad9268).** Every host speed except consumption's,
   the price target, the consumption target and income PV have changed since. It needs `auspac/probes/mce_wedge_report.txt` re-run
   on the final model (a MATLAB probe, about 7 minutes plus the PF paths) and the table and its prose rewritten from it, including
   the attribution sentence (S03 449-463) about which source dominates for each host.
2. **The S05 key-responses section (466-486) and S03's monetary comparison (531-579) need rewriting, not re-quoting.** Several
   qualitative verdicts there are tied to old numbers: the appreciation now raises R0/HY consumption late and lowers MCE's; dwelling
   investment per +100 bp roughly doubled after the house-price law's speed was estimated; consumption per +100 bp is inside the band
   in R0/HY; CPI past the band in MCE/HY; the explanations ("import term", "the switch to dl does not reach the MCE excess") refer
   to mechanisms that have since changed. Needs the final class table (COF1) and a paragraph-level rewrite.
3. **The dl-switch double-count evidence (S03 286-314 and footnote) predates the current business-investment and dwelling targets.**
   Re-measuring the ratio S on the current hosts needs the DB1 probe re-run (MATLAB); until then the text says the ratio has not been
   re-measured.
4. **S05 provenance tables list stale values together with updated provenance text** (house-price rows, a_w, a_tau, kappa_0): pass 2 must
   re-quote the values from MF after the battery's pilot, since the pilot may re-estimate au_rho_ph and au_lambda_ph.
5. **The consumption target carries the income-tax gap twice** (the PV tax term a_tau·tau^P in the target, and through yh, which is
   after-tax income less the PAYG gap). This is a model property found while reading the code, not a prose error; the paper now
   describes both terms as they are. Worth a ruling or a disclosure line if it is not intended. [stated from consumption_joint.mod:2375, 3209]

### Fragment C: S04_supply.tex, S06_investment.tex, S07_labour.tex
1. **S04:369-371 "every LR1 and LR2 row passes in every regime".** Since row XC the home-only efficiency arm leaves business
   investment and capital about 5 % short of +1 (16 rows accepted as composition, R430), and COAF1's D0 had new LR3 rows. The
   whole long-run subsection needs re-writing from the COF1 long-run probe, with the R430 composition result explained
   (dearer imported capital goods, the FEER depreciation) -- a paragraph plus numbers.
2. **S06 provenance table and mining prose numbers.** The mining host's coefficients, its anchor tests and the new stock-gap
   coefficient need a table rebuild from `mining_block_report.txt` after the COF1 pilot; the a_i row needs its status and value
   rewritten. Mechanical once the block reports are final.
3. **S07 labour responses and limitations.** Every unemployment number predates rows 3.1, 3.2a, 3.4, 2.5 and GM; the two-lobe
   discussion rests on a decomposition made when the real-wage leg was live. A re-decomposition of the appreciation-arm lobes
   on the current model (Tier D strip, as DB5.1) would be needed before the paragraph can say what drives the second lobe now.
4. **Price-level anchoring statement (S07 anchors paragraph).** I removed the claim that the price level is pinned to the
   target path, because disclosure 60 says the price level drifts after WP3 while register §1.-1173 row 3.6 says inflation and
   the price level return with the rule off. Section 8's writer should settle which holds and S07 can then point to it.
5. **Code comment inconsistency (not paper):** `consumption_joint.mod:2338` says `au_ags_d` is "ESTIMATED with omega = 1
   imposed", while `specs/CO7_SPEC.md` and the close-out LOG say CALIBRATED. The paper follows the spec (calibrated).
6. Disclosure 2 and the generated model description do not mention θ_h (checked); only the paper still did (S04, S07,
   fixed here). Other sections citing "disclosure 2" for θ_h should be checked by their writers.

### Stage G fragment D: S08_prices.tex, S09_trade.tex, S10_fiscal_monetary.tex
1. **The VA price target's launch re-base is dormant.** `auspac/parity/auspac_baseline.m:494` runs the price-target re-base only
   when `AU_RW_REB` exists (`~isempty(jrw)`); `AU_RW_REB` is no longer in the joint (row WP3 retired it), and the 2026-11-13 run
   log `auspac/ledger/logs/SDN_path.log` prints no "price-level rebase" line. [stated from code and log] The forecast therefore
   launches the markup host with whatever markup gap the launch quarter carries. I wrote S08:388-401 to say the re-base "is not
   run under the markup target"; whether that is intended (a markup gap has a meaning) or an orphaned guard should be ruled and
   the paragraph adjusted. Takes: read the no-shock launch-quarter VA inflation on COF1; a one-line ruling.
2. **S08's two hand tables are structurally obsolete**, not just stale in value: tab:dd_prices_host lists a "ported" host with a
   ULC leg and no anchor term; tab:dd_prices_deflators has a single exports row on the oil price and an energy-imports law that
   is now an identity, and no farm/resource/non-resource export rows. Takes: rebuild both from `prices_block_report.txt`
   (ideally generated, as S10/S11's are by Check S10T).
3. **Mechanism claims inside response paragraphs** (S08:416-418 unemployment falls on cost push; S09:468-491 consumption on
   appreciation, world-demand business-investment trace to "the accelerator reading a demand gap"; S10:467-477 unemployment
   "a lower bound (disclosure 1)") may change sign or cause after COF1 (disclosure 60 reports cost-push unemployment -0.25;
   disclosure 72 reports appreciation consumption's largest move now a later rise in R0/HY). Takes: the numbers pass must re-read
   each mechanism, not only the number.
4. **Disclosure references by number** (3, 5, 9, 13, 14, 17, 25, 26, 28, 30, 31, 32, 33) were not each re-read; several
   (17 price-level anchor, 25 world-demand lag, 30 speeds rejected) describe superseded forms. I removed the in-text citations of
   17, 25, 30 and 31 where the claim is gone; the remaining ones need checking against the current `DISCLOSURES.txt` wording.
5. **Farm stock run-down speed provenance conflicts**: the joint's comment says `au_ags_d` is "ESTIMATED with omega = 1 imposed"
   (`consumption_joint.mod:2338`), the close-out LOG (Stage B, CO7 inputs) says CALIBRATED. S09:81-89 avoids the word. Rule it
   before the paper names its provenance.
6. **S10 fiscal "resource-revenue twin keeps windfalls out of transfers"** (S10:186-208) was not re-checked against row 1.4
   (public share of the trading gain reaches household income, disclosure 67(c)); the households fork should confirm the two
   descriptions agree.
7. **S08:461-466 "mining and export price levels drift far from any plausible history"** (disclosure 28) predates programme XD and
   row 1.1 (mining deflator on the observed commodity level; a transitory rise returns). Probably no longer true; needs a long-horizon
   read of the nominal layer before rewriting.
8. **S08:178-180 one-signed host residual (register item 4.10)** was measured on the old host; unverified under the markup target.

### Slice E: S11_properties, A_pac, E_data, F_solution, G_oos
1. S11 monetary prose (L198-234) and the Australian-suite table (L349-372) describe two to four records ago and contradict the
   generated table directly above them (e.g. prose GDP trough -0.28/-0.34/-0.36 at Q8-9 against the table's -0.25/-0.28/-0.25,
   and the regime ordering). Needs a rewrite of every number and of the ordering paragraph from the COF1 class table; worth
   adding these sentences to Check U's or Check S10T's registry so they cannot drift again.
2. The euro-area overlay subsection (L388-445) rests on the RV4 overlay run (record e8eeaa56ced8, early November): the external
   accounts, deflators, house-price law, consumption target and hours target have all changed since. Needs the full comparator
   re-run (stage F / CO9) and a rewrite of the table and its five paragraphs.
3. Appendix A's implementation half (L133-525) documents only the archived reference's PAC machinery (REGIME flags, frozen
   h-vector literals, kappa form, iterative OLS, business-investment Option-1). The model of record has no equivalent appendix
   material beyond S03: a dd version (the companions, the PAC hosts' estimation, the MCE builder's recursion, the h-vector
   tables) would need writing from auspac/blocks/*_block_report.txt and build_joint_mce.m, or the reference half moved under
   Appendix R.
4. G_oos: both exercises ran on the October 2026 model; the present model is materially different (industry accounting,
   deflators, external accounts, hours target and speed, house-price law). Re-running the recursive evaluation is a day of
   machine time; until then the appendix is a record of an earlier version (now stated in the text).
5. Disclosures cited by S11 are internally inconsistent (not my files, but the paper points to them): disclosure 17 still says
   the model anchors the price level, disclosures 15/16 still describe the hiring target's CES real-wage leg (au_n_rw = 0 since
   B2L1), and disclosure 4 still describes the over-subtracted NFA anchor slice removed by row NF. The paper now points to 60,
   68, 63 instead; the disclosure file itself needs the same pass.
6. Other calibrated legs on the transmission path are not in the sensitivity exhibit: the house-price law's real-rate loading
   (calibrated, fit rejects the reference value), the price host's EC speed (0.05 by ruling), the hours EC speed (0.30), the user
   cost's imposed long-rate gain. Adding them is a probe change (calibrated_leg_sensitivity), then a re-quote of S11 L236-243.

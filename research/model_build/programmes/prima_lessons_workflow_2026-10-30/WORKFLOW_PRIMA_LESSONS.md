<!-- model-sha1: 0b951ee2b478e019127d9e30833159b64aea3b34 | repo-head: 316f287 | flags:  | written: 2026-10-30 -->
# Programme BC — three lessons from the Bank of Canada's Prima, in the principal's order: the exhibits, the rule's form, rents

Source: Coletti, Kuncl, Harding, Matveev, Özden and Zhang, "Prima: The Bank of Canada's New Projection and Policy-Analysis
Model — An Overview", Bank of Canada Staff Analytical Paper 2026-47 (DOI 10.34989/sap-2026-47;
https://www.bankofcanada.ca/wp-content/uploads/2026/09/sap2026-47.pdf). The equations are in a technical report that has not been
published yet (Alves et al., forthcoming), so every Prima number below is READ OFF A CHART.
Principal, 2026-10-30: "design a workflow to do 4) then 1) then 2)". Here (4) is Prima's test exhibits as diagnostics, (1) the policy
rule written in Prima's form, and (2) rents driven by population against the housing stock.
Prefix **BC**; ledger Phase BC; register entries `§1.-NNNN [dd-form production] BC.x`; battery tags `BC<n>L<k>`.
Check `git ls-files auspac/ledger | grep '^.*/BC'` before typing the first tag.

> **Execution status (2026-10-30 night; the principal: "implement the entire BC workflow … implement as you recommend").**
> - **BC0 DONE** (§1.-1089; `SCORECARD_BC0.md`).
> - **BC1.1 LANDED** as a null row (§1.-1091). The (1−ρ) form lives at `policy.m`'s parameterisation, not the joint equation, because
>   the block's `dyn_ols` and nine readers need the reduced form. R387 is a pilot-stopping wall, and its control fired.
> - **BC1.2 NULL** (§1.-1090): the live quarterly term wins.
> - **BC2 STOPPED** at its gate (§1.-1090, R390). A separate finding, BC2.R (the rent law's unit construction-price loading is
>   rejected, t −31), is FILED for the principal.
> - **BC3 LANDED** (§1.-1092, 2026-10-31): BCC1 NO KILL on 0b951ee2b478 (close tier, every D-row read); 18 example reports WALLS PASS,
>   SCN PASS; the full comparator re-run had 38 batches, 0 failed rows and 0 empty; Glance page v16. **PROGRAMME BC CLOSED**; BC2.R PARKED
>   for the principal (with the 2026-10-31 rents → house prices design question, §1.-1092).

**Opening condition.** The landing battery RVXL3 (R375 + R379 + R380 + R381 + R384 under R385) is read, and either landed and
committed or reverted, BEFORE this programme runs any MATLAB. The record at opening is whatever that settles; this file is stamped
on the live joint 0b951ee2b478 under test. One MATLAB at a time.

**The principle.**
- **BC0 changes no model.** It measures where AUSPAC sits against Prima's published exhibits and fixes the controls BC1 and BC2 need.
- **BC1 starts with a reparameterisation that is null by construction.** Only then does it change the rule's specification, and only
  where the Australian estimate says so.
- **BC2 is a new equation on actual data.** If the data cannot identify it, it stops at the Tier 0, unless the principal rules to
  calibrate.
- **Prima is a comparator.** It is a Canadian, model-consistent, Bayesian-estimated model. Its lines are WARNINGS (CLAUDE.md
  "Comparator bands"), never targets, and no BC row tunes AUSPAC toward them.

## 0. Standing rules (CLAUDE.md "Hard rules"; programme RV §0, carried unchanged)

- **Running:** one MATLAB, `caffeinate -dims`, lid open. Judge by report tokens and mtimes, never exit codes.
- **Preregistration:** prereg before any run, with its CONTROL measured on the record. Pre-register every shock a new read can reach.
  Tier 0 in R0, and in the block's own frame, first.
- **Order of chains:** clone chain first, then the live chain. On a KILL, revert and run the record pilot. Battery tags must be unused.
- **Closed items stay closed:** `alpha_c_r=0`, the m=1 MCE recursion, the insulated belief VAR, and the rest of CLAUDE.md's list.
  Before offering the principal any value, grep the disclosures and the register for the parameter.
- **Never impose a stylised fact against a significant estimate.** Disclose every calibration.
- **Rulings are the principal's.** §6 lists every one this programme needs, each with its recommendation.
- **The human commits.** Each landing gets a register entry, a ledger row, the next declaration Amendment, `DISCLOSURES.txt` lines
  where a printed number moved, the Glance page republished, then the commit. Never push.
- **Priority (standing):** model properties and dynamics only. Prima's history exercise (its Chart 8, CPI rebuilt without CPI data)
  is forecasting work and is NOT in this programme.

## 1. What each phase owes (BATTERY_TIERS.md §3; minutes as measured there)

| phase | rows | model change | tier | compute, about |
|---|---|---|---|---|
| BC0 | BC0.1–BC0.5 | none | the comparator probe, PRIMA family only; no battery (identity key unchanged: prove with `BATTERY_CHECK_ONLY=1`) | R0 5 min; MCE+HY 60–90 min |
| BC1 | BC1.1 (null), BC1.2 (spec) | yes | BC1.1 reduced screen (15 min); BC1.2 Tier 0 + full screen (30 min); ONE batch landing `BC1L1` (T2 + landing examples + sentinel, ≈ 92 min) | ≈ 2.5 h |
| BC2 | BC2.0 (data Tier 0), BC2.1 (equation) | yes, if BC2.0 identifies | Tier 0 on data (minutes); full screen; landing `BC2L1` | ≈ 2.5 h |
| BC3 | close | — | T3 once, only if a BC1 or BC2 row landed (T2 + all examples + the full comparator INCLUDING the PRIMA family + record tier) | 5–6 h overnight |

## 2. Phase BC0 — Prima's exhibits as a comparator family (no model change)

The family goes into the existing comparator machinery, not a new tool:
- `comparator_arms_probe.m`, which re-creates paper exhibits in R0/MCE/HY with every forward number a difference from its own no-shock path;
- `twin_arm_map.csv`;
- the digitised lines in `research/comparators/comparator_irfs_2026-09-26/<model>.csv` with a `<model>_NOTES.md`.

**BC0.1 Digitise.**
- Write `prima.csv` and `prima_NOTES.md` in that folder's schema, with the same method and error statement as `ecb_mc_NOTES.md`.
- Lines (PDF pages in brackets):
  - Chart 1 [p.9]: CPI year-ended pp after consumption, housing and export demand shocks, each sized to +1 % of GDP on impact;
  - Chart 2 [p.10]: every line, both energy shocks;
  - Chart 4 panel a [p.13]: total CPI year-ended and its five component bars after +100 bp;
  - Chart 6 [p.16]: per-person consumption excluding shelter after +100 bp, the total and the three household groups;
  - Chart 7 [p.18]: every line, permanent +1 % population.
- Charts 3 and 5 (production-network exhibits) have no AUSPAC counterpart and are not digitised.
- The NOTES carry, per line, the unit, the shock size, and the persistence where Prima states it ("not stated" where it does not).
- Eye-read values, to be replaced by the digitised ones:
  - Chart 1 peaks at Q4: +0.41 / +0.20 / +0.12 pp;
  - Chart 4 total CPI: trough ≈ −0.30 pp at Q5–6, zero by ≈ Q15;
  - Chart 6 consumption: trough ≈ −0.63 % at Q4, zero by ≈ Q12, ≈ +0.1 % at Q16–20.

**BC0.2 The arm map.** One row per exhibit, written into the prereg `PREREG_BC0.md`. Each row gives the AUSPAC shock, its size and
shape, the conditioning variant (`endo`, since Prima holds nothing fixed), the regimes (R0, MCE, HY), the AUSPAC variable each Prima
line maps to, and the mapping caveat. Every "[to verify]" is resolved in the prereg from the `.mod` and `model_facts.py`, never by
analogy.

| arm id | AUSPAC shock and shape | AUSPAC lines read | caveat |
|---|---|---|---|
| `prima_mon_100bp` | the class table's eps_i: `res_AU_I_GAP`, `res_bs_i_gap` +0.25 at Q1 | CPI year-ended from `AU_PQ`; `AU_PI_AU_FOOD/EN/RENT/CORE` year-ended; `AU_HH_COR` per person (÷ `AU_POP_L`) | AUSPAC consumption INCLUDES rent; Prima's excludes shelter. Prima's rule reacts to expected CPI 4 q ahead and the output gap |
| `prima_dem_cons_1gdp` | `res_AU_HH_COR`, one quarter, NORMALISED so GDP (`AU_YER`) is +1.000 % at Q1 | CPI year-ended | the existing `cons_1pctgdp_fxfix` sizes EX ANTE by the C/Y share; Prima sizes EX POST, so this needs a new norm type `gdp_q1` (two-pass, the `potential` norm's construction) |
| `prima_dem_hous_1gdp` | the dwelling DEMAND residual, normalised as above | CPI year-ended, `AU_PI_AU_RENT` | [to verify] which residual is demand: `res_AU_YHAT_DW_GAP` (`consumption_joint.mod:3093`) or `res_AU_IH` |
| `prima_dem_exp_1gdp` | foreign demand `AU_WDR_L` (the `wdr_` arms' path machinery), normalised as above | CPI year-ended | Prima's "export demand" = foreign demand [inferred from its §4.5] |
| `prima_en_short`, `prima_en_long` | `res_AU_P_OIL_USD_L` as a PATH: the digitised Chart 2 energy-price line, fed as the shape, short and long versions | `AU_PI_AU_EN`, and CPI excluding energy built from `AU_PI_AU` and the weight `au_cpi_w_en` | [to verify] that the oil price reaches `AU_P_EN_STAR_L` (`:2715` reads `AU_P_M_E_L`). In R0 the belief VAR cannot see an announced duration; only MCE/HY can, which is the exhibit's point |
| `prima_pop_1pct` | permanent +1 % population LEVEL: REUSE the class table's `eps_pop_barA` / `eps_pop_barB` construction (`class_table_report.txt`, "population +1% PERMANENT", arm A `AU_POP_L` alone, arm B with labour supply; noticed 2026-10-30 at the RVXL3 landing) rather than a new `res_b_dpopbar` sizing; Prima adds people without wealth, housing or land, which is closest to arm B | `AU_PI_AU_RENT`, `AU_Q_DW`, `AU_IH`, `AU_KH`/`AU_POP_L`, CPI year-ended | the prereg states which arm matches Prima's experiment. No LR verdict: no LR arm owns population |

**BC0.3 Build.**
- Add the arms (`mk(...)` rows in the same idiom as `cons_1pctgdp_fxfix`), the `gdp_q1` norm, and the `twin_arm_map.csv` rows.
- `comparator_arms_probe.m` sits under `research/`. Confirm with `battery_key.py --diff` that it is outside the identity key; if it is
  inside, BC0 owes nothing extra but says so.
- Run the family alone into a programme folder, never over the record's CSV:
  `COMPARM_ONLY=prima_* COMPARM_OUTDIR=<programme>/evidence/bc0`. R0 first (minutes), then MCE and HY.

**BC0.4 Controls (before any reading).**
- **C0:** `prima_mon_100bp`'s R0 and MCE consumption and CPI cells reproduce the class table's eps_i cells to 2e-3 (same shock, same
  harness).
- **C1:** every normalised arm has GDP at Q1 = +1.000 % ± 1e-3, in every regime.
- **C2:** the population arm's `AU_POP_L` deviation reaches +1.000 % ± 1e-3 and stays.
- **C3:** an arm with a missing token is NOT a measurement and is reported as absent.

**BC0.5 The scorecard** (`<programme>/SCORECARD_BC0.md`).
- Per exhibit × regime: sign, peak, peak quarter, zero crossing, and AUSPAC ÷ Prima, with overlay figures from the folder's plotting.
- A comparator line outside Prima by more than ×2 in either direction is flagged WARNING, with its mechanism read from AUSPAC's own
  decomposition (`cons_mon_tier0.m` for consumption, the CPI component split for prices). Nothing is tuned.
- **Two named outputs feed the later phases:**
  - (i) the population arm's rent response, which is the measured CONTROL for BC2. `AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res`
    (`:2742`), so AUSPAC's rent can reach population only through dwelling-construction prices. [stated; the size is measured here,
    not predicted];
  - (ii) the monetary arm's CPI and consumption cells, which are the "before" for BC1.2 and BC2.
- Then a register entry, and a commit (research files only).

## 3. Phase BC1 — the policy rule in Prima's form

**The facts, read on 2026-10-30.**
- `consumption_joint.mod:2265`: `AU_I_GAP = au_taylor_rho*AU_I_GAP(-1) + au_taylor_pi_r*AU_PI_GAP(-1) + au_taylor_u_r*AU_U_GAP(-1) + res`.
- `AU_PI_GAP = 100*diff(log(AU_PQ)) - AU_PIBAR` (`:2274`), and `diff(log(AU_PQ)) = AU_PI_AU/100 + res` (`:2667`). The rule therefore
  reacts to LAST quarter's HEADLINE CPI inflation, quarterly.
- Live values: ρ 0.92 (R384), pi_r 0.08648 (re-derived), u_r −0.0273056.
- `auspac/blocks/policy.m:11-13,66-68` ports the reference's own (1−λ) form (`au_taylor_pi_r = (1-lambda_i)*alpha_i_live`,
  `au_taylor_u_r = -(1-lambda_i)*beta_u`). The dd port REDUCED the reference's (1−ρ) form to reduced-form coefficients.
- The estimate is R89 OLS of ρ and pi_r conditional on the fixed u-weight (`:119-120`). R384's calibration is at `:131`.
- Other readers of the three names:
  - `blocks/financial.m` DERIVES the 10-year expectations weights from `au_taylor_rho` (`policy.m:41`);
  - `scenario_run.m:25` and `optcontrol_run.m:66` forbid overriding them;
  - the comparator's `rulefix` variant zeroes all three;
  - `DISCLOSURES.txt` line 33;
  - the paper's rule equation.

**BC1.1 Reparameterise (null by construction).**
- New equation: `AU_I_GAP = ρ·AU_I_GAP(−1) + (1−ρ)·(φπ·AU_PI_GAP(−1) + φu·AU_U_GAP(−1)) + res_AU_I_GAP`, with new parameters
  `au_taylor_phi_pi` and `au_taylor_phi_u`.
- `policy.m` keeps the OLS on the reduced form. It then derives φπ = pi_r/(1−ρ) and φu = u_r/(1−ρ), with delta-method standard
  errors, and prints the t of φπ AGAINST 1 (the Taylor principle is the anchor; memory "test against the anchor").
- R384 becomes "ρ = 0.92, φπ the estimate's". The long-run inflation response then survives any future change of smoothing
  automatically, which is exactly the failure that killed RVXL1.
- To stay null, φu takes the LIVE long-run slack value u_r/(1−0.92) = −0.3413, because R384 kept u_r and not φu. Whether to hold the
  estimate's −0.709 instead is ruling RBC1, a separate row with its own test.
- **Inventory first:** `grep -rn "au_taylor_"` over the repo, every hit classified as reader / text / forbid list / variant. `rulefix`
  must zero φπ and φu too, because ρ = 0 alone would leave (1−0)·φπ live. Keep `au_taylor_pi_r`/`u_r` as DERIVED reporting
  parameters only if a reader needs the names; otherwise retire them. Check V/PP provenance: φπ ESTIMATED (derived from the OLS), ρ
  CALIBRATED (R384).
- **Proof:** the reduced screen (S1 pilot + S3 recalibration + S4 R0 panel). Every R0 panel cell equals the record to 1e-10, and
  Check RC passes. The batch landing runs every wall anyway.
- `policy.m` ASSERTS φπ > 1 and stops the pilot otherwise (R387). Control: the assertion fires on R376's φπ 0.277 in a clone (a wall that cannot fire measures nothing).

**BC1.2 The inflation measure (a spec change, decided by the Australian estimate).**
- Estimate the same rule over the same range with three inflation terms:
  - (a) the live term, quarterly CPI lagged one;
  - (b) year-ended CPI lagged one, i.e. the 4-quarter sum of `AU_PI_GAP` (what the RBA targets);
  - (c) Prima's expected year-ended CPI 4 quarters ahead.
- (c) needs an expectation that exists in every regime:
  - MCE: the actual leads;
  - HY and R0: the belief companion's forecast (HY keeps belief expectations; grep the generated `.mod`);
  - on data: a generated regressor or IV.
  - [to verify] whether a 4-ahead CPI forecast is available from the belief states without new states. If not, (c) is costed, not built.
- **The choice rule (RBC3):** the significant estimate with the better fit wins; a tie goes to (b). (c) is built only if (a) and (b)
  are both rejected, or the principal asks.
- **Pre-registered reach:** every shock moves CPI, so every class-table arm. Also:
  - the 10-year rows (ρ re-estimated ⇒ `financial.m`'s weights move);
  - BK determinacy in MCE and HY;
  - PF wall W3e (the R376 lesson: the long-run response is what W3e reads);
  - the LR rows of the `eps_pibar_*` arms.
- **Control on the record:** RVXL3's class table and lr report.
- **Steps:** Tier 0 in R0 → full screen → batch with BC1.1.

**BC1.3 The ELB in the rule — NOT BUILT (R389).**
- Prima writes max{r_ELB, …}. AUSPAC already carries the ELB in optimal control (the QP, §1.-712).
- Proposal held for RBC4: a scenario-tool switch `"elb": <level>` in R0 only.
- The standard IRFs are deviations around a baseline that never reaches the ELB, so no exhibit changes.

**Landing `BC1L1`** (BC1.1 + BC1.2): T2 + the landing examples + the sentinel.
- Hand acts:
  - re-pins as the sweep flags;
  - Check V/PP provenance;
  - the paper's rule equation and coefficients (Checks TT/U/PD);
  - `DISCLOSURES.txt` line 33 rewritten in φ form;
  - the Glance page, the register, the Amendment.
- Then re-run the BC0 monetary arm to give its "after" cells.

## 4. Phase BC2 — rents on population against the housing stock

**The facts.**
- `AU_PI_AU_RENT = AU_PIBAR + AU_PI_Q_DW + res_AU_PI_AU_RENT` (`:2742`), and `AU_PI_Q_DW = au_rho_pdw·AU_PI_Q_DW(−1) +
  au_phi_w_pdw·AU_PIW_GAP + res` (`:2535`). Rent inflation is therefore trend inflation plus a construction-price term driven by wages.
- The CPI weight is `au_cpi_w_rent` 0.065. Rent enters headline CPI (`:2739`), headline CPI is `AU_PQ` (`:2667`), and the rule reads
  `AU_PQ` (`:2274`). **So rent is NOT reporting-only: a rent equation reaches the policy rate and every arm.** [stated]
- Data: `data/abs_cpi_rents_q.csv` (ABS CPI rents, 1972Q3 on, 216 quarters); `AU_POP_L`; the dwelling stock `AU_KH` (`:3018`) and
  `AU_KDW_L` (`:3153`).
- Prior rulings are on a DIFFERENT object, rent VOLUME in consumption: §1.-531, §1.-534 (PEER-A device; ROW_IG1A_SPEC superseded) and
  §1.-552 (IGDW). This phase changes the rent PRICE only; the prereg says so and quotes them.
- Australia's CPI has excluded mortgage interest charges since 1998, so Prima's mortgage-interest CPI channel is not ported. In
  Australia that channel runs through consumption (`AU_DSR_GAP`, `:2979`).

**BC2.0 Tier 0 on data (no model change).**
- In the block's own frame, on the estimation range, regress ABS rent inflation (gap to `AU_PIBAR`) on:
  - its lag;
  - the live law's term (`AU_PI_Q_DW`);
  - persons per dwelling, `AU_POP_L − AU_KDW_L`, in level-EC form against a trend and in growth form.
- Report:
  - t-statistics against zero AND against the live law (the anchor);
  - the fit against the live law;
  - the live law's own history residual `res_AU_PI_AU_RENT` (mean, sd; a large residual means the live law fails on data).
- Data trap: is the history of `AU_KH` an ABS stock (5204) or an accumulation of `AU_IH`? History must be actual data (R272). Read
  `build_dbase.m` before regressing.
- **Gate:** if no persons-per-dwelling term is significant, BC2 stops here with a disclosure ("rents in the model do not respond to
  population; the Australian data in this frame could not identify it"). A calibrated channel is RBC5's to rule.

**BC2.1 The equation (only if BC2.0 identifies).**
- The form of the food and energy laws (`:2718`, `:2727`):
  `AU_PI_AU_RENT = AU_PIBAR + ρ_r·(AU_PI_AU_RENT(−1) − AU_PIBAR) + ec_r·(AU_P_RENT_STAR_L(−1) − AU_P_RENT_L(−1)) + res`,
  with the target `AU_P_RENT_STAR_L = AU_P_STAR_L + η·(AU_POP_L − AU_KDW_L) + c`. Coefficient policy:
  - the target's FORM is imposed;
  - η, ρ_r and ec_r are estimated where BC2.0 identifies them, calibrated and disclosed where it does not;
  - whether the construction-price term stays is the estimate's call.
- **Units:** read the class of `AU_P_STAR_L` and the `AU_P_*_L` price levels from their equations. `AU_POP_L`/`AU_KDW_L` are logs.
  Any cross-class term carries a VISIBLE `*100` or `/100`.
- **Pre-registered reach (memory "predict nothing from one equation" — these are what to MEASURE, not outcomes):**
  - every shock that moves `AU_IH` moves the stock and hence rents. On eps_i, dwellings fall, so rents and CPI are pushed UP: a sign
    risk on the eps_i CPI rows (D2′). Prima's rents barely move on +100 bp (Chart 4b);
  - the population arm;
  - the `eps_pibar_*` LR rows (nominal neutrality of the new level target);
  - ⚠ the rule anchors the price LEVEL (`DISCLOSURES.txt` 17). A permanent rise in the RELATIVE rent price, if the stock does not
    track population in the long run, forces the non-rent CPI path down. [inferred] Measure whether `AU_KH`/`AU_POP_L` returns in the
    population arm, and what non-rent CPI does.
- **Control:** BC0's population and monetary arms on the record.
- **Steps:** a full screen in the clone, then landing `BC2L1` alone (a new equation does not batch with the rule).
- **Hand acts:** as BC1L1, plus a new disclosure line for the rent law, and the BC0 population and monetary arms re-run for their
  "after" cells.

## 5. Phase BC3 — the close

- **If any BC row landed:** T3 once, overnight, with `BATTERY_TIER=close`, the full comparator including the PRIMA family on the
  record, `SCORECARD_BC0.md` regenerated as `SCORECARD_BC3.md` (before/after per exhibit), a register close entry and the Amendment.
- **If nothing landed:** seal by citation (`seal_phase_close.py`).

## 6. Rulings — ALL TAKEN 2026-10-30 as recommended (register §1.-1087, R386–R391)

The principal: "rbc1: i agree with you, rbc2: yes stop, rbc3: ok, rb4: dont build, rbc5: ok, rbc6: no band".

| id | question | ruling |
|---|---|---|
| RBC1 | BC1.1's long-run slack response: reproduce live (φu = −0.341, R384 kept u_r) or hold the estimate's −0.709 | **R386:** reproduce live, φu = −0.3413; −0.709 only as its own row with its own test |
| RBC2 | `policy.m` ASSERTS φπ > 1 (the pilot stops), or only prints the t against 1 | **R387:** ASSERT — the pilot stops if φπ ≤ 1 (a determinacy wall) |
| RBC3 | the inflation measure in the rule | **R388:** the significant estimate with the better fit; tie → year-ended (b); (c) only if both rejected or on request |
| RBC4 | the ELB inside the rule | **R389:** NOT BUILT (BC1.3 closed; optimal control's QP stays the ELB tool) |
| RBC5 | BC2.0 fails to identify the population term | **R390:** stop and disclose; no calibrated channel |
| RBC6 | Prima as a comparator: bands or overlay only | **R391:** overlay and scorecard only, no band |

## 7. Not taken from Prima here, and why

- **Production network and sectoral Phillips curves; one-system Bayesian estimation; joint trend–cycle filtering:** each is a
  different model class or a rebuild.
- **Cognitive discounting in MCE/HY:** a separate row, after checking it against the closed "m=1 MCE recursion" ruling.
- **Prima's household-type split:** a direct short-run real-rate term in consumption meets the load-bearing `alpha_c_r = 0`.
- **Endogenous credibility** (Kostyshyna, Özden and Zhang 2024): a later extension of PC1's fixed `c`.
- **The Chart 8 history test:** forecasting; standing priority.

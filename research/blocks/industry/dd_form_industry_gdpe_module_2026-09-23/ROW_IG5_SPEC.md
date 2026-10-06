# ROW IG5 — industry employment, N = Σ Nᵢ (P-1): the phase, its decisions, and its Tier-0 plan — FOR THE PRINCIPAL'S REVIEW (register §1.-550)
<!-- written 2026-09-23 BEFORE any build. Model of record dd_twin/model/consumption_joint.mod 0524dac58514 (_mce 960c4d0b0600, _hyb 219514441e7a):
     IG4 built on the mini, NOT landed; head d9973b97 (L120A). NOTHING IN THIS DOCUMENT IS BUILT. Tier-0 evidence in evidence/ig5_*.txt and
     evidence/ig5dw_diag.txt (R0 only; scratch copies deleted). The stamp at the foot is PRODUCTION's (model_facts reads dynare/), as in every
     module document; the twin's hash is the one above. -->

**Written for:** the principal, deciding how IG5 is built. Read §0 first: three measurements taken for this spec change what the workflow
assumed. §1 has the decisions, each with a recommendation. §2 has the pre-registered tests, §3 the Tier-0 plan, §4 every file a build touches,
and §5 the cost and the cadence question.

## 0. Three measurements that change the workflow's picture (Tier 0, R0, model of record; controls passed)

**F1. With the u-gap made exact, the R0 monetary unemployment peak rises from +0.22 to +0.31 pp.** `[stated]`,
`evidence/ig5_r0_monetary_nsec_{1,0}.txt`. The control (`au_nsec = 1`) reproduces the class table's live cell exactly: **+0.2200 @Q12**.
Setting `au_nsec = 0` makes the u-gap read the aggregate `log AU_N − AU_NSTAR_L`. Today that is the exact sum of the heads, because market
employment is the residual. The peak is then **+0.3132 @Q12**, with GDP at −0.455 % in the same quarter; Okun keeps its sign.
- **Why.** The composite gives the host's own gap a weight of `au_nmkt_share` 0.644 (`consumption_joint.mod:3150`). The host's live target
  legs are already scaled by `au_n_mkt_w` 0.644 (:2520). A market-driven move in employment is therefore counted about twice at 0.644. At
  Q12, `AU_N_LEVEL` is −0.0040 and `AU_N_LEVEL_AGG` is −0.0028, a ratio of 0.70. Production has the same composite
  (`au_pac.mod:2196`), but there the host is a MARKET CLONE (`ln_n_level_nm`). In the twin the host is total employment (`build_dbase.m:185`,
  LFS persons), so the scaling is applied twice. `[inferred]` from the two equations. The measurement above is what supports it.
- The band is +0.11…+0.22 pp, so +0.31 is **1.42× the far edge**. That is a comparator warning, not a wall. R58's plausibility wall is
  3× the far edge, 0.66 pp, and +0.31 is well inside it. §1.-512 recorded the composite taking this cell from +0.34 to +0.24 when it was
  switched on. **The composite is what keeps the cell inside the band.** MCE and HY were not measured; that needs Tier 3.

**F2. The employment host has a launch seam: the R0 no-shock u-gap is +0.98 pp at Q5 on the model of record.** `[stated]`,
`evidence/ig5_employment_launch_seam.txt`. The path is +0.02 (Q1), +0.37 (Q2), +0.93 (Q4), **+0.98 (Q5)**, +0.78 (Q8), +0.61 (Q12), +0.24
(Q16), −0.13 (Q20). Every standing report prints only Q1/Q20/Q100/Q200, so no report shows it. §1.-512 recorded a +0.06 hump on
2026-09-21, and nothing since has re-measured the whole path.
- **The measured cause.** `AU_N` is the only real host absent from the rebase list (`twin_baseline.m:346`), which carries C, both IB, IH,
  X_NR, M, G and IG. Only the terminal scalar NADD touches employment. Over the 12-quarter launch window the target sits **1.08 % below
  employment**: −0.41 % at Q0 and −1.11 % at Q1. The ECM (`au_ecm_pac_n` 0.50) closes that gap, and employment falls 1.8 % against trend
  by Q5.
- **The counterfactual.** Shifting NADD by the window distance cuts the hump to **+0.34 pp**. It also leaves the terminal at −0.26 pp,
  because NADD is also the terminal-closure scalar, so one scalar cannot do both jobs. The output-gap dip (−1.36 % @Q8) is unchanged by it.
  That dip is a separate, demand-side launch transient. It is outside IG5's scope and is flagged here, not diagnosed.
- **Consequence for the kill clause.** The workflow's kill clause compares IG5 against "the disclosed N2.2g artefact" (MCE, −0.2 pp at
  Q200). That is the wrong control. The control is this path, in every regime.

**F3. On history the sector employment series are constructed at near-constant shares, and ABS shows large trends.** `[stated]`. The ABS
Labour Account quarterly (`LABOUR_ACCT_Q`, M19, SA; fetched 2026-09-23, to 2026Q2; `evidence/abs_labour_account_m19_by_division_2026q2.csv`)
against the twin's `dbase_updated.mat`:

| share of employment | ABS 1994Q3 | ABS 2005Q4 | ABS 2026Q2 | twin history 1994Q3 / 2005Q4 / 2025Q4 | typed share |
|---|---|---|---|---|---|
| non-market (O+P+Q) | 23.1 % | 23.3 % | 31.0 % | 31.1 / 29.3 / 30.8 % | 0.31 |
| farm (A) | 6.3 % | 5.0 % | 2.8 % | 2.7 / 2.7 / 2.6 % | 0.026 |
| mining (B) | 1.0 % | 1.0 % | 1.5 % | 2.0 / 2.1 / 2.0 % | **0.02** |
| market (residual) | 69.7 % | 70.7 % | 64.6 % | 64.2 / 65.9 / 64.6 % | 0.644 |

The heads are `share·exp(NSTAR + leaf)`, with leaves centred at launch (`build_sector_layer.m:97–108`). This matches the data at launch and
nowhere else. The twin's history therefore has no market employment that the ABS would recognise. Production nets a care-economy trend out
of its non-market leaf (`nmk_trend`, `au_pac.mod:2501`); the twin's leaf has no trend. ⇒ **A market host cannot be estimated on today's
history.**

## 1. The decisions (each: what it does, a recommendation, the Tier-0 that tests it)

**D1 — the host.**
| | (A) market host: `AU_N_MKT` is the PAC host, `AU_N = AU_N_MKT + ΣAU_N_i` an identity | (B) keep `AU_N` as host; market stays the residual; only the u-gap is made exact |
|---|---|---|
| P-1 ("employment decisions come from the industries") | met to the letter; PEER-A's `ne<ind>` form | met for three leaves only; market is the residual of an aggregate decision |
| sector supply shocks | add to aggregate employment | only reallocate employment: non-market arm N +0.0075 % while market −0.110 % at Q1 (measured) — lesson 2's "one host, two contents" |
| h-vector (`employment_nm_design2` mint) | `[inferred]` **keepable**: the O-target moves by a constant log share, so its growth member is unchanged, and the belief `AU_N_HAT` law (employment.mod:253) has no 0.644 in it; Check B and a re-mint diff must confirm | untouched |
| belief/live seam | **closes**: the live legs lose `au_n_mkt_w`, as the belief form never had it | stays open (the live legs carry 0.644; the belief form does not) |
| `pe_n_o`, growth-neutrality correction | same growth ⇒ same number `[inferred]`; verify by re-mint | untouched |
| Check B | `pac_n` is classed DORMANT (`check_belief_fidelity.py:103`); re-classify with the host | untouched |
| MCE / HY builders | the anchors `ancY`/`ancYR` and `mceform` (`build_joint_mce.m:360–363`) change with the legs | unchanged unless the legs change |
| rebase (F2) | `AU_N_MKT` enters `RB` with a target add-factor; NADD stays the terminal scalar | `AU_N` enters `RB` (the same fix) |
| estimation | speeds and lags re-estimated on ABS market employment (after D3) | none |

**Recommendation: (A)**, conditional on D6. It is what P-1 asks for, it closes a belief/live seam, and the h-vector is probably keepable.
The builder risk is N4.3's failure mode: a base the builder recognised, substituted with a stale object. Put it to rest by **deriving
`mceform` from the base's own live string** (insert the `X_*REF` references by regexprep), so that there is one source. The builder already
fails closed on an unrecognised base (`assert(base_live || …)`, :366).

**D2 — the market target's output object.** The CES FOC is `n*_mkt = y_mkt − σ·w` (ECB-MC's `n* = mc + log(1−α) + y − w`, R74(b), unit
elasticity). The two candidates:
(i) the aggregate gap `AU_Y_GAP(−1)` with `au_n_mkt_w` → 1;
(ii) the market gap `AU_YHAT_NM_DEM(−1)/au_w_qn_nm`, which is P-8's residual.
On the monetary arm the market gap is **1.44×** the aggregate gap (−0.693 against −0.480 % at Q8, measured), because the demand shock falls
on the market sector. Circularity: the target reads the gap lagged, so it adds no within-quarter loop. The contemporaneous short-run leg
(D5) already reads `AU_YHAT_NM_DEM` today and the model solves, so nothing new is introduced `[inferred]`.
**Recommendation: (ii)**, because it is the FOC on the host's own output, **but measure both first (T0-b)**. Partial-equilibrium algebra
says (ii) raises the monetary response beyond F1's +0.31. That is not a prediction: the rate and the real wage respond (feedback memory:
predict nothing from one equation).

**D3 — data (a row before the build: IG5-D).** Replace the constructed sector histories with ABS data: Labour Account M19 for A, B, O+P+Q
and TOTAL, applied as SHARES to the LFS `AU_N`. Levels are not mixed (`data/abs_rba/PHASE0_sector_labour_deflator_README.md`), and market
is the data residual. Two things follow:
- the leaves need trends on history: a non-market care-economy trend (production's `nmk_trend`) and the farm decline;
- mining's share is READ (1.54 %), not typed 0.02.
Sourcing rule: ABS only. **Recommendation: IG5-D first**, as a data row, as IG3 had one.

**D4 — the u-gap made exact.** `AU_U_GAP = 100·(φ·AU_LFP_GAP − (log AU_N − AU_NSTAR_L))` with `AU_N = ΣAU_N_i`; `au_nsec`,
`au_nmkt_share` and `AU_N_LEVEL_AGG` are retired.
- Law = history ALREADY holds for the exact form: the u-gap's history is built as `100·(−AU_N_LEVEL + φ·AU_LFP_GAP)`, the exact aggregate
  (`build_dbase.m:553`). ⛔ CORRECTED 2026-09-23 (this spec first said the reverse): it is the COMPOSITE that carries a launch step. At
  launch the composite sits 0.17 pp away from the history's object (`AU_N_LEVEL` 0.00373 against `AU_N_LEVEL_AGG` 0.00203), so the Q0→Q1
  step is +0.226 pp under the composite and +0.056 pp under the exact form. Retiring the composite removes a seam.
- **Recommendation: yes, in the same row as D1.** An exact sum is the row's purpose. F1 is its price.

**D5 — the short-run legs.** `au_n_ygap_sr·AU_YHAT_NM_DEM` (−0.0396, production's `b5_n/w_qn_nm`, contemporaneous, NEGATIVE) reads the
market demand gap, so it belongs to the market host. Its coefficient is re-estimated on market data; in a market-growth equation it
rescales by roughly N/N_MKT `[inferred]`. `au_n_dy` is 0 (RETIRED; production has no GDP-growth leg) and stays a written-out zero. The lag
chain `AU_DLN_N1..3` moves to the market host.

**D6 — the monetary exit test.** The workflow's IG5 exit says the cell "stays inside its class band (+0.11…+0.22)". That makes a comparator
a blocker, which CLAUDE.md's 2026-08-18 ruling forbids (the R0 cell already sits on the edge, +0.2200). **Recommendation:** the wall is
D2′, R58's 3×-far-edge plausibility test (0.66 pp). If the cell lands outside the band, disclose it with its cause, and never tune the
coefficient back into the band. **This is the principal's call:** F1 says the exact design will very probably leave this band.

**D7 — sector wages.** Mining and non-market have their own wage rates (`AU_PI_W_M`, `AU_PI_W_NMK`); farm and market read the aggregate.
DISCLOSED, unchanged.

## 2. Pre-registered tests (WHAT to measure; no outcome predicted)
- **T1 Okun, every sector arm, with a floor.** The u-gap extremum over Q1–Q20 against GDP in the same quarter, scored only when both exceed
  R54's NEGL floor (`negl_floor.m`). Measured today, composite / exact:

  | arm | composite | exact |
  |---|---|---|
  | monetary | RIGHT | RIGHT |
  | farm | RIGHT | RIGHT |
  | non-market | u-gap −0.0835 with GDP flat — the composite's own incoherence | u-gap −0.0075 |
  | dwellings | WRONG (−0.017 pp against GDP −0.004 %, a rounding-scale sign) | WRONG (−0.025 pp against GDP −0.004 %) |

  Without the floor, "right-signed on every arm" fails on noise.
- **T2 Adding-up and the exact u-gap.** `AU_N − ΣAU_N_i` ≡ 0 and the u-gap identity hold to 1e-12 (new pilot WALL 1 rows); ΣCOEᵢ = W·N.
- **T3 The monetary cell** in R0, MCE and HY, against the band as a DISCLOSURE and against D2′ as the wall (D6).
- **T4 The no-shock u-gap over the FULL path** (max |u-gap| and its quarter, Q1…Q200) in every regime, against the control's own values
  (R0: +0.98 @Q5; MCE and HY to be measured at Tier 1). This replaces the N2.2g comparator (F2).
- **T5 Both goals** (terminal closure after re-calibration; LR2 scaling), LR1/LR2 on the mini, D3 no lost class sign (Tier 3/4).

## 3. Tier-0 plan (scratch copies, before any build; the pattern of `make_ig3t0_scratch.py`)
- **T0-a (done in this spec):** composite against the exact sum under today's host — F1.
- **T0-b:** a market-host scratch copy with `AU_N_MKT` in `RB` and NADD re-calibrated. Measure T1, T3 (R0) and T4 (R0), and LR1/LR2 at R0,
  under D2 (i) and (ii). It runs on the constructed history, and says so.
- **T0-c:** the rebase alone on today's host (the F2 fix, with a second scalar so the terminal stays closed), to size what IG5 inherits.
- **T0-d:** after IG5-D, T0-b again on data histories. Then the build, the mini, Tier 3 (the class table: the monetary cell and Okun in
  MCE/HY), and the Tier 4 landing.

## 4. What a build touches (grep, 2026-09-23; lesson 3: every reader of a renamed or retired name)
- **Model and blocks:** `employment.mod`/`.m` (the host, the `employment_nm_design2` mint); `supply.mod:146,304–305,377,686–698` (the
  leaves and the composite live in the supply block, because `aggregate()` carries only cherrypicked parameters, §1.-512);
  `simulation/identities/model.inc:128–164`; `build_sector_layer.m:94–113,134`.
- **Builders:** `build_joint.m:28` and `build_joint_pf.m:45` call `apply_live_n_target.m`. ⚠ That file's header says "NOT CALLED BY ANY
  BUILDER SINCE 2026-09-16", which is false: both builders call it. Correct the header in the same edit. Also `build_joint_mce.m:346–412`.
- **Baseline:** `twin_baseline.m:346` (`RB`).
- **Gates and probes that die or mislead:** `pf_gates_twin.m:316–351` (W5/W6 decompose `AU_N`'s ECM term by term: the L119A class);
  `phase_attribution.m:494–510` (`au_nsec`, `AU_N_LEVEL_AGG`); `sector_layer_probe.m` (C); `pe_eval_names.m:34`; `perm_closure_probe.m:154–181`
  (greps the target's text); `pilot_gate.m:164`; `check_twin_claims.py:103`. Also read `AU_N` or its target: `lr_probe.m`,
  `r0_supply_diag.m`, `pf_/hyb_monetary_irf.m`, `govt_shock.m`, and ten older probes (`n22j`, `p38`, `brake_loop`, `target_level`,
  `fragility`, `hybrid_exhibit`, `pf_gn_wedge`, `pf_price_host_rate`, `scale_map_check`, `w3e`).

## 5. Cost and cadence
Estimate: **3–4 days** (the workflow said 2–3), made up of IG5-D (½–1 day), T0-b/c (½ day) and the build (1½–2 days). The extra comes from
the data row and the rebase (F2, F3).
- **The mini can prove:** adding-up, LR1/LR2 scaling, convergence, the discrepancy wall, and no-shock paths in three regimes.
- **Only Tier 3 can show:** the monetary cell and Okun in MCE/HY.
- **Only Tier 4 can show:** D3 across all class signs, D2′, and R73's landing token.

**Cadence question (for the principal):** does "just the small one" hold for IG5? If it does, IG5 stays BUILT, not LANDED (R73). A phase
that moves a class-banded cell by ~40 % would then carry no Tier-3/4 evidence at all. The recommendation is Tier 3 at T0-d and one Tier 4 at
the landing.

**F2 is on the model of record today and is independent of D1.** Recommended as its own small row before IG5 (IG5-0: employment in `RB`
plus a second scalar), landed with its own battery. That keeps IG5's measurement clean of it.
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b254e42 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-23 -->

---
## ADDENDUM 2026-09-23 (overnight, under the principal's rulings §1.-551: "market host … for the rest implement as you recommend")

### IG5-0 WITHDRAWN as specified — its premise was refuted by its own Tier 0 (`evidence/ig50_diag.txt`)
On the model of record (R0, no-shock), the u-gap's launch rise is:

| target legs | u-gap peak |
|---|---|
| both on (the record) | **+0.98 @Q5** |
| real-wage leg off | +0.60 @Q11 |
| both legs off | +0.11 @Q7 |

Two drivers:
1. `AU_RW_L` starts at **+6.0 %** at 2025Q4 and falls to +0.8 % within four quarters, and the CES leg reads that drop.
2. The no-shock output gap dips to **−1.36 % @Q8** with the legs on or off. That is a demand-side launch transient; the output-gap leg is
   Okun responding to it.

A rebase add-factor on the employment target (the IG5-0 design) addresses neither driver. Referencing the legs to a legs-off path, as MCE
does (N1.6h), would leave every IRF unchanged and only hide the Okun response on the baseline. **Filed for the principal, not built:** the
baseline's launch demand dip and real-wage disequilibrium.

### D2 decided by T0-b: the AGGREGATE-gap object (i), not the market gap (ii) (`evidence/ig5t0_ig5{c,a,b}.txt`)
The recommendation was "(ii), but measure both first"; the measurement overturned it.
- **(ii):** the R0 monetary u-gap reaches +0.466 (2.1× the band's far edge), the farm arm's Okun sign is lost (+0.015 pp @Q6 against GDP
  −0.004 %), and the non-market arm swings +0.094 pp @Q4.
- **(i):** +0.320, within 2 % of the exact-sum control (+0.313).

### Built as (`apply_IG5.py`, then two hand fixes; model 7997866d2dd0)

**IG5-D, data.** `dd_twin/emp_division_shares.m` is the one source. It reads ABS Labour Account M19 SA shares for A, B and O+P+Q (fetched
to 2026Q2) and applies them to the LFS `AU_N`; the heads, market employment and `AU_NSTAR_MKT_L` are built in `build_dbase.m`. The leaves'
`AU_NADJ_*` are time-varying on history and held at launch. The shares are the launch-window means, generated into the identities block by
`build_sector_layer.m`: mining 0.0152, non-market 0.3054, farm 0.0294 (production typed 0.02 / 0.31 / 0.026).
⚠ Lesson 6 hit again: with the composite gone, no supply equation read the shares, so the supply cherrypick dropped them. They now live
where their reader is.

**The host.** `AU_N_MKT` is the host (`res_AU_N_MKT`); `AU_N = AU_N_MKT + ΣAU_N_i` and
`AU_NSTAR_MKT_L = log(exp(AU_NSTAR_L) − ΣAU_N_i)` are identities. The O-target is `const + scale·AU_NSTAR_MKT_L(−1)`, and the free scale
**0.9876** confirms the imposed 1 (CONTROL E2 PASS). The speeds are production's port (disclosed). `au_n_mkt_w` is IMPOSED 1.

**The u-gap.** It is exact; `au_nsec`, `au_nmkt_share` and `AU_N_LEVEL_AGG` are retired. The history was already the exact form, so a
launch seam is removed.

**Readers updated** (lesson 3): `twin_baseline` (res list), `pilot_gate`, `tot_parking`, `pf_gates_twin` W3d6 (host and `PE_MCE_AU_N_MKT`),
`phase_attribution` (u-gap decomposition), `sector_layer_probe`, Check B's host row, and four probes' residual lists. The false header in
`apply_live_n_target.m` is corrected.

**Measured on the build (R0):**
- pilot ALL PASS; cutover package ALL WALLS PASS; PAC host probe reproduced;
- re-calibration YUP −0.005174, NADD −0.001868, MUP +0.014293 (terminal Y gap −0.004 %, u-gap −0.0002 pp);
- monetary u-gap **+0.3202 @Q12** (the record's +0.2200 composite; D2′ wall 0.66);
- no-shock u-gap max **+1.449 @Q5**, of which +0.40 is the composite's under-count removed (control ig5c +1.38) and +0.07 is the host;
- adding-up 3.8e-13; Check SEC PASS; discrepancy wall intact;
- mini 287 PASS / 1 MOVING (MCE `eps_pibar_perm`/RER: Q160 +0.060 → Q200 +0.009, a 40-quarter change of 0.052 against 0.05. At L121A the
  same row read +0.044 → +0.005, 78 % of the settle tolerance already spent).
- **Adjudication:** on the landing battery, L122A (register §1.-553).

### Adjudication on L122A (2026-09-23 23:22): D0 KILL ⇒ IG5 REVERTED (register §1.-553)
- **D0: two NEW failures, both MCE, both MOVING** (inside the band, still travelling at Q200):
  - `LR4/eps_pibar_perm/MCE/RER`: +0.0604 @Q160 → +0.0086 @Q200, a change of 0.0519 against 0.05. At L121A it read +0.044 → +0.005,
    78 % of the tolerance already spent.
  - `LR3/eps_pibar_au/MCE/AU_Y_GAP`: −0.0120 → +0.0003, a change of 0.0123 against 0.01.
  - Two standing rows HEALED (`eps_pibar_au`/AU_IB in HY and MCE).
  - Both new rows are the slow forward-regime MCE mode Phase N2 owns (§1.-462, R68), and the swing into Q200 is the terminal pulling the path
    in: the R81 class. ⛔ R81 cannot be cited for any other cell, so under v6 this is a KILL.
- **Everything else passed:** D1, D2′ (0 implausible), D3 PASS with MCE `eps_tot_perm/consumption_pct` REGAINED and none lost,
  D4 and D5; no new 2×-edge cell.
- **The monetary unemployment cell:** R0 +0.320, MCE +0.158 (INSIDE the band), HY +0.386. The band is +0.11…+0.22, and the D2′ wall
  (0.66) is not reached.
- **Reverted to the IGDW state.** The build is archived as a patch with its battery reports in `evidence/ig5_reverted_L122A/`; re-applying
  it is `git apply` of `ig5_plus_igdw_vs_IG4commit.patch` on the IG4 commit, then the pilot and the calibration.
- **⚖ FOR THE PRINCIPAL:** (a) pin both MCE rows OPEN with owner Phase N2 (R81's form: the same slow mode, floor-marginal) and re-land IG5
  from the archived patch; or (b) keep IG5 parked until Phase N2 closes the slow MCE mode. Recommended: (a). IG5 does what P-1 asks, D3
  regains a sign, and both kills are 3–23 % over a tolerance that a pre-existing mode had already spent.

### LANDED on L124A under R82 (2026-09-24, register §1.-554)
The principal took the recommendation above ("make the decisions you recommend"): both MCE MOVING rows are pinned OPEN with owner
Phase N2 (R82, STANDING_CLAUSES v19). `apply_IG5.py` re-applied the build byte-identically (model 7997866d2dd0), and L124A reproduced L122A.
D0 is OPEN with 11 standing rows and no new failure; D1–D5 PASS; D3 regains one sign.

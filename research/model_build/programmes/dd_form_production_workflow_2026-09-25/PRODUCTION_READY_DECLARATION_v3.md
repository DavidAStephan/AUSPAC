<!-- model-sha1: 16dac6acf25290bd50538a4e0c38b6476d681f0d | repo-head: 0b9db465 | battery of record: L147A (full, NO KILL) | written: 2026-09-25 (ledger row D.1, register §1.-611) -->
# THE dd-FORM MODEL: PRODUCTION-READY DECLARATION v3 (ledger row D.1)

> ✅ **SUPERSEDED BY AMENDMENT 1 (2026-09-26, the principal's R100, register §1.-614): DECLARED.** The verdict below is the
> 2026-09-25 record.

## ⛔ VERDICT (2026-09-25): NOT DECLARED. One exit condition, the charter's own EXACT tier, is unmet: **LR3 (temporary shocks leave zero long-run trace) fails on 28 rows, all one slow mode.** Every other line holds.

This supersedes `research/model_build/dd_twin_port/dd_twin_three_regime_2026-09-14/PRODUCTION_READY_DECLARATION_v2.md` (pre-charter, scored on the retired
production-parity and 80 %-class tests). The standard here is the 2026-09-16 charter (register §1.-451) as the workflow to production
(`WORKFLOW_TO_PRODUCTION_2026-09-25.md`, phases P0–P7) implements it. The verdict was taken under the principal's 2026-09-25 delegation
("finish the entire workflow; make the decisions you would recommend"). **It is the agent's assessment and is reversible by a register
entry.** Every status below is READ from `auspac/L147A.done` (full battery, model 16dac6acf252, `NO KILL`) and the reports it seals.
None is typed from memory.

## 1. The checklist, per regime

| # | line | R0 (backward) | MCE (full forward) | HY (hybrid) | kind |
|---|---|---|---|---|---|
| D0 | **EXACT tier**: LR1 (+1 % population → +1 % output), LR2 (+1 % productivity → +1 %), LR4 (permanent target shift), all at T = 200 | ✅ PASS | ✅ PASS | ✅ PASS | charter exit |
| D0 | **EXACT tier**: LR3 (temporary shock → zero level trace at T = 200) | ⛔ 5 rows | ⛔ 8 rows | ⛔ 15 rows | charter exit |
| D1 | solves the standard shock set | ✅ | ✅ | ✅ | wall |
| D2′ | no implausible magnitude (R58) | ✅ 0 | ✅ 0 | ✅ 0 | wall |
| D3 | class-consensus sign never newly lost (clause 3′) | ✅ (16 standing across regimes, all ratcheted) | ✅ | ✅ | wall |
| D4 | anticipation (10-y and FX impacts decline with the announcement horizon) | ✅ | ✅ | ✅ | wall |
| D4 | regime ordering on eps_i GDP: R0 −0.545, MCE −0.454, HY −0.658 | the twin dampens toward MCE (agrees with ECB-(RE)BASE, not FR-BDF); **HY lies outside the R0/MCE bracket** | | | disclosure |
| D5 | correctness walls: PILOT, PF W2/W3a–e, E2/E3, TIER 1 ×3, BGP coherence, identities | ✅ | ✅ | ✅ | wall |
| D2 | class-band INSIDE count (R88; a disclosure ratchet, not an exit) | 17/40 | 21/40 | 16/40 | disclosure |
| — | guards (the full sweep, 25 checks) | every one PASS after the landing hand acts (§1.-607) | | | wall |

## 2. Why D0 is not met, and why the workflow could not close it

The 28 open LR3 rows are **one object** (N2.2k, §1.-590, measured by four channel switches). **The business capital stock returns slowly
through potential output**, and government consumption, public investment, GDP, potential and consumption ride on it. The same slow
real-side mode carries the NFA rows on eps_i and eps_g. Its half-life is of order 100 quarters [superseded 2026-09-26: measured at T = 400 it is about 30 q, §1.-613]: the rows are still travelling at T = 200.
Most are **converging** (Q160 → Q200 shrinks) but not yet inside the 0.01 % tolerance.

- The candidate shortenings (wage-slack ρ, the CES capital response, the Taylor u-weight, participation ρ) were measured at N2.2l and are
  diagnostic, not remedies. R96 (§1.-591) pinned the family so the rest of the programme could proceed. It did **not** re-rule the exit.
- P6's estimation made it **visible, not better**. Two significant AU estimates, the mining capacity speed (E1-ibm) and the export speed
  (E1-x), were refused *because* they slow the capital/external build further and break LR1/LR3 walls (§1.-602, §1.-604, R98(a)).
- Closing it is a **structural** change: a faster capital return through potential, or an explicit NFA/capital terminal condition. That is
  outside every row the workflow defined, and it is the single next item.

### The D0 table (L147A, T = 200, every open row, with Q100 and Q160 beside Q200)

| wall | arm | regime | object | unit | tol | dev@Q100 | dev@Q160 | dev@Q200 | owner |
|---|---|---|---|---|---|---|---|---|---|
| LR3 | eps_g | HY | AU_NFA_GDP | %GDP | 0.05 | −0.0536 | +0.0538 | +0.0623 | Phase N2 (R96) |
| LR3 | eps_g | HY | AU_X | % | 0.01 | +0.0172 | +0.0111 | −0.0018 | Phase N2 (R96) |
| LR3 | eps_g | HY | RER | % | 0.01 | +0.0408 | +0.0433 | +0.0071 | Phase N2 (R96) |
| LR3 | eps_g | MCE | AU_NFA_GDP | %GDP | 0.05 | −0.0950 | +0.0493 | +0.0609 | Phase N2 (R96) |
| LR3 | eps_g | MCE | AU_X | % | 0.01 | +0.0154 | +0.0097 | −0.0021 | Phase N2 (R96) |
| LR3 | eps_i | HY | AU_NFA_GDP | %GDP | 0.05 | +0.1773 | +0.1635 | +0.1275 | Phase N2 |
| LR3 | eps_i | HY | AU_X | % | 0.01 | +0.0163 | +0.0113 | −0.0036 | Phase N2 |
| LR3 | eps_i | MCE | AU_NFA_GDP | %GDP | 0.05 | +0.1840 | +0.2181 | +0.1715 | Phase N2 |
| LR3 | eps_i | MCE | AU_X | % | 0.01 | +0.0220 | +0.0145 | −0.0051 | Phase N2 |
| LR3 | eps_pibar_au | HY | AU_G | % | 0.01 | +0.0630 | −0.0315 | −0.0282 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_HH_COR | % | 0.01 | −0.0229 | −0.0597 | −0.0345 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_IG | % | 0.01 | −0.0223 | −0.0420 | −0.0255 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_K | % | 0.01 | −0.0783 | −0.1204 | −0.0724 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_KB_NM | % | 0.01 | −0.1505 | −0.2336 | −0.1391 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_Q_NMK_L | % | 0.01 | +0.0168 | −0.0449 | −0.0309 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_YER | % | 0.01 | +0.0042 | −0.0339 | −0.0215 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | AU_YSTAR_L | % | 0.01 | −0.0263 | −0.0407 | −0.0245 | Phase N2 (R83) |
| LR3 | eps_pibar_au | HY | K_over_YSTAR | % | 0.01 | −0.0520 | −0.0797 | −0.0478 | Phase N2 (R83) |
| LR3 | eps_pibar_au | MCE | AU_G | % | 0.01 | +0.0161 | −0.0295 | −0.0215 | Phase N2 (R83) |
| LR3 | eps_pibar_au | MCE | AU_HH_COR | % | 0.01 | −0.0203 | −0.0375 | −0.0204 | Phase N2 (R83) |
| LR3 | eps_pibar_au | MCE | AU_Q_NMK_L | % | 0.01 | −0.0084 | −0.0347 | −0.0215 | Phase N2 (R83) |
| LR3 | eps_pibar_au | MCE | AU_YER | % | 0.01 | +0.0084 | −0.0206 | −0.0128 | Phase N2 (R83) |
| LR3 | eps_pibar_au | R0 | AU_G | % | 0.01 | +0.0370 | −0.0229 | −0.0163 | Phase N2 (R83) |
| LR3 | eps_pibar_au | R0 | AU_HH_COR | % | 0.01 | −0.0436 | −0.0472 | −0.0214 | Phase N2 (R83) |
| LR3 | eps_pibar_au | R0 | AU_IB | % | 0.01 | −0.3736 | −0.0158 | +0.0049 | Phase N2 |
| LR3 | eps_pibar_au | R0 | AU_Q_NMK_L | % | 0.01 | −0.0023 | −0.0330 | −0.0181 | Phase N2 (R83) |
| LR3 | eps_pibar_au | R0 | AU_YER | % | 0.01 | +0.0087 | −0.0203 | −0.0109 | Phase N2 (R96) |
| LR3 | eps_ustar_B | HY | AU_KB_NM | % | 0.01 | +0.1168 | +0.0110 | −0.0029 | Phase N2 (R96) |

Rows whose Q200 value is inside tolerance (e.g. eps_g HY AU_X, eps_ustar_B HY AU_KB_NM) fail R70's **settled** leg: they are still
moving between Q160 and Q200. A further 90 rows pass as R75 CONVERGING and are disclosed in the battery token.
**Scale, for a reader:** the largest GDP trace is −0.021 % (HY, eps_pibar_au) and the largest capital trace −0.14 % (HY business capital).
These are small in economic terms, but the charter asked for this property "to small precision" and chose the tolerance.

## 3. The class table: every OUTSIDE cell and its mechanism

Of the OUTSIDE (cell, regime) instances, **38 are INHERITED**: production is outside the same side (R0 14, MCE 10, HY 14; computed from
the production column, `class_table_report.txt`). **2 are SPLIT-UNKNOWN** (eps_i 10-y, MCE/HY). **23 are twin-own:**

| shock → leg | regimes | twin vs band | mechanism (measured unless marked) |
|---|---|---|---|
| eps_s (10 % appreciation) → consumption, business investment | R0, HY | BI biphasic: −2.73 @Q6, then a +3.14 rebound @Q16 (band −2.6..+1.7) | The rebound is the investment host's own dynamics (lags, PAC expectations, accelerator). The "cheaper imported capital" route is refuted (−0.017 pp). No data-identified lever (the twin's NLS identifies none of the speeds). Row X1, `rows/ROW_P2_MEASURED.md` |
| eps_wdr (+1 % world demand, permanent) → GDP, exports | all three | GDP +0.01 at Q200; total exports +0.23 LR | **Band re-read (X3):** resource exports (52 %) are supply-determined, a disclosed AUSPAC departure (R74(e)). Non-resource exports +0.52 LR are **inside** the class's +0.34..+0.95 |
| eps_g → unemployment rate and gap | all three | −0.63/−0.59/−0.63 on impact vs −0.44..−0.19 | **Okun over-response**: labour input moves 1.5–2× GDP (AU history −0.49 in gap form). Not the employment host's speeds (L1, estimated). The labour-hoarding design is deferred to the feature ledger (R98(e), §1.-594) |
| eps_g → policy rate | all three | R0 +0.40, HY +0.34 (above 0.28); MCE +0.20 (below 0.22) | Measured at F3: the lever is the Taylor u-weight, unidentified on AU data (t −1.02), with no sourced class value; production's value is kept (R98(f)) |
| eps_i → dwelling investment | MCE | −0.62 vs edge −0.64 | 0.02 inside the edge's distance. E1-ih moved it toward the band (−0.52 → −0.62) |
| eps_tot_perm → consumption | all three | below +0.24 (HY a standing D3 sign disagreement) | R0's sign was regained by IG7c (L135A). **[inferred]** the terms-of-trade gain reaches households only through the IG7 property flow and the wage bargain; not decomposed in this workflow |

**D3's 16 standing sign disagreements**, all ratcheted, none newly lost:
- eps_eff_bar → CPI (×3, sign-only R93-v3) and → 10-y (R0).
- eps_g → CPI (×3): the fiscal price channel.
- eps_tot_perm → HY consumption.
- eps_tp → CPI (R0, HY) and → dwelling investment (×3). X4b measured the term-premium transmission: CPI wrong-signed, real legs 5–13×
  FR-BDF.
- eps_wdr → business investment (×3). X2 measured it: it follows X3's GDP path through the accelerator and a user-cost rise.

## 4. The feature ledger: closed except for three named items

Check C PASSES: every production equation is DDFORM, PORT, PARTIAL, SUBST or MINT, or ABSENT with a final ground. What remains is
**three features the model does not yet have, each named with its measurement:**
1. **A faster capital/external return** (the D0 exit, §2 above). This is the only item that blocks the declaration.
2. **Labour hoarding** (the Okun over-response, L1b).
3. **A post-pilot estimation stage.** It is not needed today: E1-c measured production's consumption speeds as not rejected (§1.-607).
   It would be needed if a later vintage rejects them, because the consumption host's history is built after the consumption block runs.

## 5. What IS ready, and for what

- **Forecasting (R0, add-factored, launch 2026Q1)**, verified on the final model by FC1 (§1.-610).
  - Conditional paths on the policy rate, the commodity price and world demand all hit their paths exactly and move nothing else (S1–S4
    PASS).
  - The default `res_carry = 'rebase'` baseline closes its gaps (Y-gap −0.07 %, u-gap +0.06 pp at Q40).
  - 'hosts' is retired: it parks a recession (u-gap +4.3 pp).
  - A quarterly vintage update is rehearsed and written down: `auspac/QUARTERLY_UPDATE_PROCEDURE.md`, about 7 minutes of machine time
    for a projection, and the pipeline is now vintage-relative (FC2a).
- **Impulse responses in all three regimes.** Every arm solves, no magnitude is implausible, no class sign is newly lost, and anticipation
  works. Permanent supply shocks scale output 1:1 **exactly** in every regime (LR1/LR2), which is the charter's own headline property.
- **Estimation under R89.**
  - Adopted where significant: employment (L1), dwelling lag, wage lag.
  - Kept where not identified: prices, imports, business investment, government, consumption.
  - Refused on a correctness wall and disclosed: mining, exports.

## 6. What this verdict decides for D.2 (the cutover): NOT TAKEN

`dynare/au_pac.mod` stays the repository's production model. `model_facts.py`, `export_model_object` and Checks G/I/P keep pointing at
it, and register §3's battery is unchanged. Making the dd-form model the repo's authority while it fails the one property the principal
insisted on "to small precision" would certify the wrong thing. That is v2's reasoning for not re-freezing, applied to the cutover. The
cutover package itself is ready (`auspac/parity/cutover_package_report.txt`: ALL WALLS PASS; the parity record re-frozen at §1.-607).
When D0 passes, D.2 is mechanical.

## 7. Deliberately NOT done

- **R99 (re-basing R96's 3× cap on the record's own |dev@T|)** was drafted and withdrawn (R98(b)). Loosening a kill criterion after seeing
  the result it would rescue is the one move this workflow forbids, delegated or not. It stays a question for the principal.
- **The RDP programme (RDP1)** is scheduled after D.2 by the workflow, so it is not started. The RDP §11 twin table is regenerated and
  current (Check TT PASS, §1.-607).
- **Check W** was re-frozen at the P6 landing (§1.-607), which the ledger row asks for. It is not sealed as a cutover record.

---

## ✅ AMENDMENT 1 — 2026-09-26: DECLARED, under the principal's R100 (register §1.-614)

**The principal's ruling:** *"it's ok if things are not quite zero (but close) in 200 or 400 quarters, that is pretty standard in these
models."* The evidence it rests on is register §1.-613: `evidence/lr_T400_diag/`, the LR probe at T = 400 on the four family shocks in all
regimes, model 16dac6acf252.
- **0 FAIL.** Of the 28 rows open at T = 200, 25 pass at T = 400, inside tol and settled. The other 3 are the external rows (eps_g HY RER;
  eps_i HY/MCE NFA/GDP +0.059/+0.077 @Q400), and they are converging.
- **The capital family decays to ≤ 0.002 % by Q400**, a half-life of about 30 q, in the class's range (FR-BDF documents ~40 years to its
  BGP). The largest GDP trace is −0.021 % at Q200 and −0.0004 % at Q400.
- **12 rows differ at the same quarter** between the T = 200 and T = 400 solutions. Part of the T = 200 residue is the forward regimes'
  terminal truncation.

| # | line | status |
|---|---|---|
| D0 | LR1, LR2, LR4: exact, T = 200, all regimes | ✅ PASS |
| D0 | LR3: temporary shocks leave a long-run impact that is close to zero and converging (R100) | ✅ **MET**. The 28 T = 200 rows are one converging mode, disclosed with the table in §2 |
| D1, D2′, D3, D4, D5 | as in §1 | ✅ |
| D2 | class-band INSIDE count (disclosure) | 17 / 21 / 16 of 40 |

**VERDICT: DECLARED.** The dd-form model meets the charter's three tiers: EXACT (under R100), BALLPARK (D2′ and D3) and FEATURES
(Check C). The disclosures in §2–§4 travel with it. Among them are the slow capital mode, the Okun over-response, the estimates refused on
correctness walls (mining, exports) and λ_kacc, which is rejected downward on the twin's history and stays at production's 0.05.
**Kills are unchanged:** every row is still scored at T = 200 (R70, R96, lr_pin), with R99's no-worse re-base once its pin is written.

**D.2 (the cutover): APPROVED by the principal.** Executed as rows D.2a (the au_pac.mod banner; model_facts and the exporter), D.2b
(Checks G/I/P) and D.2c (register §3 and CLAUDE.md). RDP1 follows D.2c.

**Record update (2026-09-26, §1.-616):** E1-pol re-landed under R99 on **L148A** (model bd5a45a58922). NO KILL; D2 18/21/19. The
T = 400 re-check on this record gives 30 PASS and 3 CONVERGING of the 33 open or disclosed rows, 0 FAIL, so the verdict stands. The battery
of record for this declaration is L148A.

---

## ✅ AMENDMENT 2 — 2026-09-28: DEPLOYMENT-READY FOR R0 SCENARIOS (the deployment-hardening programme, register §1.-669..-678)

<!-- model-sha1: 748c3d2e2144d5878706cc67ae6617079fa1b14d | battery of record: L164A (full fast tier, NO KILL) | written 2026-09-28 -->

**Verdict.** The dd-form model is **deployment-ready for backward (R0) scenario work**: a stable scenario tool, a fresh baseline, a stated
and guarded belief convention, and a disclosure list printed on every report. The forward regimes (MCE, HY) remain differenced IRF
exhibits (R9-P). The programme was `research/model_build/programmes/dd_form_deployment_hardening_2026-09-28/WORKFLOW_DEPLOYMENT_HARDENING.md`, run under rulings
R131–R137, each taken by the agent before the measurement it governed, on the principal's instruction of 2026-09-28.

| # | item | outcome | evidence |
|---|---|---|---|
| E1 | calibration on the record | **MET.** R102's hold lifted (R131); Check RC FRESH on every model since; recalibrated at each row | §1.-670, §1.-672..-674 |
| E2 | scenarios tied to the published IRFs | **MET.** C-EQ: a partnered +100 bp one-quarter path equals the eps_i arm to 0.0, in every scenario run | §1.-671, `auspac/scenario/` |
| E3 | the belief convention stated and guarded | **MET.** `opts.beliefs` DEFAULT 'partnered' (R132), Check U section 2; naive drops a third of the monetary GDP effect | §1.-671 |
| E4 | the Okun over-response | **PARTLY.** θ_h (hours share, calibrated 0.0909) landed; the fiscal impact (−0.63 pp) is the host's estimated short-run leg and is untouched; the monetary peak is +0.33 pp on the record (DH4/DH5 offset DH3's −0.035); **disclosed as an upper bound** | §1.-672, §1.-676 |
| E5 | the fiscal CPI sign | **MET.** +0.22/+0.18/+0.19 pp (R0/MCE/HY), inside the class band; the price host's demand leg calibrated to FR-BDF | §1.-673, §1.-676 |
| E6 | the ToT consumption sign | **MET.** +0.59/+0.63/+0.57 % peak, the class sign in all three regimes; the residents' trading gain counted in the income anchor | §1.-674, §1.-676 |
| E7 | correctness walls | **MET.** L164A NO KILL: LR1/LR2/LR4 exact; no new LR3 failure; D1, D2′, D4 anticipation, D5 PASS; D3 **13 standing, 11 regained** | §1.-676 |
| E8 | the scenario tool | **MET.** Three example scenarios WALLS PASS with DIAGNOSTIC fans | §1.-678 |
| E9 | guards | **MET.** 26/26 (Check SCN added) | §1.-677, §1.-678 |

**Class conformance on the record (D2, a disclosure):** INSIDE 18/40 (R0), 23/40 (MCE), 17/40 (HY), from 16/20/16.

**Standing disclosures** (printed on every scenario report from `auspac/scenario/DISCLOSURES.txt`): the unemployment over-response; the two
calibrated coefficients (θ_h, the price demand leg); the ToT caveats (F-DH5a mining slice, F-DH5b oil-into-food CPI, the larger permanent
output-gap trace); the Baumol nominal drift; the launch u-gap hump; the N4.1 permanent-gap class; the insulated beliefs on unpartnered drivers.

**Recommendations to the principal (not applied; each is a ruling this delegation cannot take):**
1. **θ_h's deciding specification** (§1.-672): if the ex-2020/21 estimate (0.323, t 2.05) is ruled decisive, one literal and the row gates.
2. **F-DH5a** (§1.-674): re-weight the anchor's foreign-owned mining slice to potential's effective mining weight (a ported production term).
3. **F-DH5b** (§1.-675): the oil-into-food CPI leg (au_food_omega) is not supported by AU data (food t 0.93); setting it to the data would
   halve the ToT CPI overshoot.
4. **R137's option (c)** (§1.-670): rebase the employment target at launch if a forecast user needs the projection to start on-model.
5. **The Okun impact** needs a labour-market design beyond this programme: the host's GDP-growth leg is estimated (t 3.75) on market
   employment against total GDP, which a fiscal shock inflates.

---

## ✅ AMENDMENT 3 — 2026-09-28: THE PRINCIPAL'S FIVE DEPLOYMENT DECISIONS (R138–R142, register §1.-679..-686)

<!-- model-sha1: 44b24ff0677fb52c0267f8cf8774d70e682c2bad | battery of record: L165A (full fast tier, NO KILL) | written 2026-09-28 -->

**Verdict.** Amendment 2's verdict stands — **deployment-ready for R0 scenario work** — on the new record L165A. Two of the five rulings
landed; two reverted on their own pre-registered STOPs and one was parked on its own measurement, each routed back to the principal with
the evidence. The programme was `research/model_build/programmes/dd_form_deployment_decisions_2026-09-28/WORKFLOW_DEPLOYMENT_DECISIONS.md`: a prereg committed
before every build, one row chain and one verifier read per row, one battery for the phase.

| ruling | row | outcome | evidence |
|---|---|---|---|
| R138 θ_h = 0.323 (S3) | DP1 | **REVERTED** on STOP P6 (mini): LR4/eps_pibar_perm/HY AU_K +0.0595, AU_KB_NM +0.1235 (MOVING) — smaller at T than the record but non-monotone, so R75's shape rule fails them; T = 400: +0.0038/+0.0073. θ_h stays 0.0909 | §1.-680 |
| R139 mining slice re-weighted | DP2 | **REVERTED** on STOP P3 (C-PV): ε_mining 0.0631 → φ 0.0442 also re-minted the consumption target's nonstationary component (SUR drift/AR → two h_pac literals), outside the workflow's allowance (the NL4-E2d precedent allowed them) | §1.-681 |
| R140 au_food_omega = 0 | DP3 | **LANDED.** ToT CPI y/y +0.275 → +0.107 (R0; MCE +0.114, HY +0.106), the 2×-edge cell cleared in all three regimes; eps_tot_perm/dwelling REGAINS its class sign in R0 and HY | §1.-682, §1.-685 |
| R142 employment leg on market GVA | DP5 | **LANDED.** au_n_dy 0.4793 (t 4.51) on dlog AU_Q_NM; fiscal u impact −0.635 → −0.551 (R0; MCE −0.488, HY −0.546). Two provisional decisions (the widened mint allowance; P3 re-scored on a byte-level test) await ratification | §1.-683, §1.-685 |
| R141 employment launch carry | DP4 | **PARKED, not built.** ρ_N 0.806; the carry deepens the early no-shock u-gap to −0.83 @Q3 and leaves the +0.78 hump — no STOP would have caught it | §1.-684 |

**Exit items revisited.** **E4 (Okun): still PARTLY** — the fiscal impact falls to −0.55 pp (class −0.44..−0.19) and the monetary peak
to +0.31 pp (class +0.11..+0.22; MCE +0.18, inside); both disclosed as upper bounds. **E6** holds (ToT consumption peak +0.60 %). **E7**
(correctness walls): L165A NO KILL — LR1/LR2/LR4 exact, 31 standing LR3 rows at their pins and no new failure; D1, D2′, D4 anticipation,
D5 PASS; **D3 11 standing, 2 regained**. **E9:** guards 26/26. Every other line of Amendment 2 is unchanged.

**Class conformance (D2, a disclosure):** INSIDE 18/40 (R0), 20/40 (MCE), 17/40 (HY); the MCE −3 are edge crossings of ≤ 0.03 adjudicated
before the battery (PREREG_DP7). Dimensions: 483 endogenous (74 auxiliaries), 163 shocks, 785 parameters.

**Returned to the principal (each needs a ruling the delegation cannot take):**
1. **DP1:** rule LR4/eps_pibar_perm/HY/{AU_K, AU_KB_NM} at θ_h 0.323 an R75-class slow mode (the R100 precedent), and θ_h = 0.323 re-lands by one literal.
2. **DP2:** re-land as DP2b with NL4-E2d's allowance (the consumption SUR drift/AR and the two h_pac component-1 literals).
3. **DP4:** choose among (a) keep the hump as a disclosed property, (b) a carry at or above the host's own closing persistence, (c) carry
   the distance on the host's residual — each would need its own pre-named specification.
4. **DP5:** ratify or overturn the two provisional decisions of §1.-683 (the mint allowance widened before the build; P3 re-scored after it).

---

## ✅ AMENDMENT 4 — 2026-09-28: THE FOUR RETURNED ITEMS (R143–R146, register §1.-687..-692)

<!-- model-sha1: 5c887c9bd23f6e8e473fde65a781ed9ad2605585 | battery of record: L166A (full fast tier, NO KILL) | written 2026-09-28 -->

**Verdict.** Amendment 2's verdict stands — **deployment-ready for R0 scenario work** — on the new record **L166A**. The principal ruled
"implement what you recommend" on Amendment 3's four returned items:

| ruling | row | outcome | evidence |
|---|---|---|---|
| R143 θ_h's slow capital rows join the family | DP1b | **LANDED.** θ_h = 0.323 ESTIMATED; eps_i u peak +0.311 → +0.231 (R0), eps_g rate +0.372 → +0.280; **eps_s/unemployment REGAINS its class sign in R0 and HY**; the two HY LR4 capital rows disclosed as family rows (+0.059 / +0.123 at T) | §1.-688, §1.-691 |
| R144 the mining re-weight re-lands with NL4-E2d's allowance | DP2b | **REVERTED** on the launch check C-Q1 (+0.0054 % vs 0.005 %) — the allowance itself held (C-PV PASS); reading C-Q1 after recalibration for level-concept rows is recommended | §1.-689 |
| R145 the launch-carry design by a pre-fixed rule | DP4b | **RULED (a).** Both candidates fail the purpose test (max \|u-gap\| 1.18 and 1.05 pp vs the record's 0.75, bar 0.30); the swing stays disclosed; R141 closed | §1.-690 |
| R146 DP5's provisional decisions | — | **RATIFIED** | §1.-687 |

**Exit items revisited.** **E4 (Okun): still PARTLY, narrower** — fiscal impact −0.55 pp (class −0.44..−0.19), monetary peak +0.23 pp in R0
(class +0.11..+0.22, 0.01 outside; MCE +0.15 inside). **E7:** L166A NO KILL — LR1/LR2 exact, LR4 exact but for the two R143 family rows,
30 standing LR3 rows (seven healed), D1, D2′, D4 anticipation, D5 PASS; **D3 9 standing (from 11), 2 regained**. **E9:** guards 26/26.

**Class conformance (D2):** INSIDE 18/40 (R0), 21/40 (MCE), 19/40 (HY); 2×-edge 5. Dimensions unchanged: 483 endogenous (74 auxiliaries),
163 shocks, 785 parameters.

**Still with the principal:** R139 (F-DH5a) — a bar question now, not a design one: C-Q1 read after the recalibration step for a row whose
purpose is an income-level concept change (§1.-689).

**Amendment 4, closing note (2026-09-29, register §1.-693/-694).** The principal delegated the last open call. The agent ruled R147 (read
C-Q1 after the recalibration for income-level rows, bar unchanged) and re-ran R139 as DP2c: the recalibrated reading is +0.0413 % at Q1,
eight times the bar — the re-weight changes the steady-state demand scalar (YUP −0.0102 → −0.0070), so it moves the launch point under
either reading. **R147 is withdrawn, R139 is closed as not landable on this model, and F-DH5a stays a standing disclosure.** The record is
unchanged: **L166A**. Nothing remains open in the ledger.

---

## ✅ AMENDMENT 5 — 2026-09-29: SCENARIOS IN ALL THREE REGIMES; THE REFERENCE FROZEN; THE PROSE GUARDS RE-POINTED (register §1.-695..-697)

<!-- model-sha1: 5c887c9bd23f6e8e473fde65a781ed9ad2605585 | battery of record: L166A (unchanged; no model change) | written 2026-09-29 -->

**Verdict.** The dd-form model is **deployment-ready for scenario work in all three regimes**. R0 scenarios are unchanged: levels and
deviations, with bands. MCE and HY scenarios condition **announced, fully credible paths** and publish **deviations from the regime's
own no-shock path only**, with no levels and no bands (R9-P). The record stays **L166A**, because nothing in the model changed.

| item | outcome | evidence |
|---|---|---|
| Forward-regime scenarios | **BUILT.** A `regime` spec field; `condition_path_fwd.m` (a whole-path Newton on the anticipated residual path); one leg convention shared with R0 (`condition_legs.m`, the R0 loop reproduced to max\|dX\| = 0) | §1.-697 |
| Tie to the published IRFs | **MET** in every forward run. C-EQ 0.0 (a conditioned one-quarter +100 bp path equals the fired eps_i arm); C-CT exact (GDP −0.4469 MCE, −0.6500 HY) | §1.-697, `auspac/scenario/out/EXAMPLE_*_{MCE,HY}/report.txt` |
| Examples | +100 bp for 4 q: GDP trough R0 −0.60 %, MCE −0.53 %, HY −0.76 %; world demand +1 % for 8 q (MCE): +0.08 % | the example reports |
| The ll reference | **FROZEN** by Check FZ (pin + hook + sweep); its battery is owed only after an UNFREEZE ruling | §1.-695 |
| Prose guards | **RE-POINTED.** Check G judges each name against its owning model; Check I checks the dd object's freshness and scopes claims by the nearest model marker; Check PD gates the dd model's numbers in the paper at commit time | §1.-696 |

**Standing limits added:** no sequence of unannounced surprises in the forward regimes; no forward levels or bands; the MCE and HY
no-shock paths use different calibration pairs (DISCLOSURES.txt line 9). A full re-point of the prose to the dd model as the default
authority waits on rewriting the paper's ll-era sections.

---

## ✅ AMENDMENT 6 — 2026-09-29: THE JUNE-QUARTER 2026 DATA VINTAGE; THE RECORD IS L167A (register §1.-700)

<!-- model-sha1: a06d580c567d9ff00ea3f99cecd8254848ac59f2 | battery of record: L167A (full fast tier, NO KILL) | data to 2026Q2 | written 2026-09-29 -->

**Verdict.** Amendment 5's verdict stands on new data: the dd-form model is deployment-ready for scenario work in all three regimes, now
launched from **2026Q2**. The quarterly update procedure ran end to end: raw tables refreshed and checked, every block re-estimated,
recalibrated, the projection walls passed, and the fast battery **L167A returned NO KILL**.

| line | outcome |
|---|---|
| Estimation decisions (R89) | unchanged; the import EC speed stays ported (t 1.87 against 1.96) |
| D0 long-run neutrality | no new failure; 30 standing, one healed, one slow-mode family row disclosed |
| D1, D2′, D3, D4 anticipation, D5 | PASS |
| D2 class conformance (disclosure) | INSIDE 21 / 20 / 19 of 40 (R0 / MCE / HY), from 18 / 21 / 19 |
| Monetary GDP trough | R0 −0.54 %, MCE −0.45 %, HY −0.66 % (from −0.53, −0.45, −0.65) |
| Example scenarios | all six WALLS PASS |
| Guards | see the final sweep in §1.-700 |

**New standing disclosure:** the June 2026 US output gap is a construction (BEA growth, extrapolated CBO potential), because FRED and
CBO are unreachable from this machine; world demand is rebuilt from the OECD and BEA for the same reason. The largest change the new
data caused is in the rebased baseline's output-level scalar (YUP −0.0102 → −0.0295) and in the launch unemployment-gap swing (now
+0.03 pp at launch rising to +0.87 pp at Q9).

## ✅ AMENDMENT 7 — 2026-09-30: THE SCENARIO-FACING WEAKNESSES PROGRAMME (MW0–MW7); THE RECORD IS L169A (register §1.-701..-711)

Programme `research/model_build/programmes/model_weaknesses_workflow_2026-09-29/WORKFLOW_MODEL_WEAKNESSES.md`, rulings R148–R155
(`DECISIONS_MW_2026-09-29.md`, `DECISIONS_MW_2026-09-30.md`). Every model row passed a pre-registration, two independent verifier
reads, its per-row gates and a phase battery. Each landing was put to the principal as a trade-off before its hand acts.

**Landed (two model rows):**
- **UC1** (L168A, §1.-706): the user cost's capital-gains smoothing 0.85 → 0.975 (ECB-MC's class value; AU data do not identify it).
  It removes the ±1.5 % business-investment swing that any transitory price or cost shock produced (cost-push GDP −0.21/+0.12 →
  −0.08/0.00), and regains MCE's cost-push GDP sign. Costs: launch u-swing +0.2 pp; the temporary inflation-target capital rows converge
  more slowly (re-pinned).
- **LB1** (L169A, §1.-710): the market employment host's legs estimated excluding 2020Q1–2021Q4. The full-sample growth leg's
  significance was carried by the pandemic quarters: 0.482 → 0.232, t 2.06; lag 0.557 → 0.793. Fiscal u per 1 % of GDP: R0/MCE/HY
  −0.55/−0.46/−0.55 → −0.49/−0.31/−0.44 (MCE inside its band). Costs: monetary u +0.24/+0.13/+0.29 → +0.29/+0.13/+0.36; the
  exchange-rate shock's u path gains a larger late opposite-signed lobe; launch u-swing peak +1.19 pp @Q8.

**Ruled "disclose", nothing built:**
- **CS1** (R155, §1.-709): consumption's rate over-response is the target's FR-BDF real-rate term acting twice on a persistent rate
  path. AU data do not support a weaker term: −0.0175, t −2.11, and not distinguishable from FR-BDF's anchor (t −0.72). The anchor is
  kept.
- The labour findings not built (§1.-707):
  - half of the fiscal u impact is public-sector hiring the class shocks do not carry;
  - participation's same-quarter response is not identified in the available design;
  - the CES real-wage leg hires on a cost-push shock.

**Instruments and disclosures (MW1, §1.-703):**
- The comparator now holds the NOMINAL exchange rate where the papers do. No paper holds a real rate; the probe had.
- Its summary reports both lobes of a two-lobed path.
- DISCLOSURES carries 16 owned lines (lines 10–16 new or rewritten by this programme).

**Verdict.** Amendment 6's verdict stands on the new record: the dd-form model is deployment-ready for scenario work in all three
regimes, with the disclosures above. **Record battery L169A** (joint blob 3ccc44b8f675): NO KILL (D0 OPEN with 37 owned standing rows,
D1/D2′/D3/D5 PASS, D4 disclosed); guard sweep 26/26 PASS.

---

## ✅ AMENDMENT 8 — 2026-10-08: THE PAC DOUBLE COUNT REMOVED (ROW DB1.4); THE LAUNCH PATH MOVED AND REPORTED; THE RECORD IS DB1L1 (register §1.-738, §1.-753..-754)

**What changed.** Row DB1.4 (deployment-blockers programme, B1): the seven `kind ll` stationary gap components of the consumption,
employment, business-investment and price hosts are `kind dl` (each expectation now forecasts its component's future CHANGES, the
mining host's own form, BDT A.74); the EC on the full composite target (§1.-74) is unchanged. The market employment host's two
estimated coefficients are HELD at L169A's values (R195) while its hat is re-minted. Record battery **DB1L1** (landing tier, joint blob
8234b53d3a93): NO KILL (D0 OPEN with 22 owned standing rows, D1/D2′/D3/D5 PASS, D4 disclosed).

**What it fixed.** The decomposition that confirmed the double count (§1.-738) now reads S ≤ 0 on consumption, employment and prices.
Consumption per +100 bp: R0/MCE/HY −0.65/−0.42/−0.71 → −0.31/−0.42/−0.34 % (class −0.30..−0.12; R0 0.007 outside). D2 inside counts
19/24/17 → 23/24/20 of 40; D3 standing disagreements 12 → 9; D0 standing LR failures 37 → 22. The launch unemployment swing (Amendment 6:
+1.19 pp @Q8; +1.48 pp @Q11 on the IR6.2 record) is +0.78 pp @Q13. Fiscal unemployment per 1 % of GDP −0.49/−0.31/−0.44 → −0.39/−0.31/−0.39
(inside the class in every regime).

**What it moved on purpose (C-Q1 reported under R195, not a stop).** The no-shock launch path: GDP growth at Q1 −0.045 pp against the
previous record, the consumption level −0.22 % at Q20 and −0.17 % at Q200, GDP −0.38 % and −0.18 %; the baseline was recalibrated. A
user comparing a new projection with one made on the previous record should read disclosure 36 first.

**What it did not fix, disclosed.** Business investment's double count is only halved (S +3.05 → +2.40): its `dl` switch acts on the
belief hat while the live target reads the user-cost gap directly; the pairing was left as built by R195 (2c) (disclosure 34).
Monetary unemployment per +100 bp is now BELOW the class band in R0/HY (+0.07/+0.13/+0.10 against 0.11..0.22; disclosure 1). The MCE
column did not move (the forward regimes do not read the component kinds).

**Verdict.** Amendment 7's verdict stands on the new record: the dd-form model is deployment-ready for scenario work in all three
regimes, with the disclosures (now 36 lines). The RBA readiness review's blocker B1 is FIXED on three hosts and DISCLOSED on the fourth.


## ✅ AMENDMENT 9 — 2026-10-09: THE IMPORT-PRICE REAL-INCOME CHANNEL, IN GAP FORM (ROW DB5.3); THE RECORD IS DB5L2 (register §1.-772..-776)

**What changed.** Row DB5.3 (deployment-blockers programme, B5; rulings R202, R203): household income carries the import mirror of
DH5.2's trading gain — the real-income loss when import prices rise against consumer prices — read as the relative price's deviation
from ITS OWN no-shock path (a new reference exogenous filled by the baseline from one term-off simulation), so the term is zero on history
and on every default no-shock path by construction. Joint blob 77c2f1ad9268; record battery **DB5L2** (landing tier): NO KILL (D0 OPEN,
no new failure, one slow-capital row added to the R143 family by R203 after the first battery DB5L1 killed on it — the row is smaller
than the previous record's at every horizon and passes at T = 300; D1/D3/D5 PASS; D4 disclosed; the MCE terms-of-trade consumption cell
3.16× its far edge disclosed).

**What it fixed.** An imported-fuel price rise now LOWERS consumption in every regime (10 % held 8 q: trough −0.039 % @Q7 R0/HY, −0.046 %
@Q9 MCE; the previous record rose to +0.011 %), the standing wrong-signed response a user hit first (disclosure 11). An appreciation's
consumption trough halves (R0 −0.23 → −0.10 %) and its GDP trough eases (−1.16 → −1.04 %), inside the class band where the class is split.

**What it moved, and what it did not.** The no-shock path: NOTHING (C-Q1 = 0 on every series over 200 quarters; the recalibrated scalars
equal the previous record's to 1e-11). The monetary multipliers barely (GDP R0/MCE/HY −0.380/−0.440/−0.508; consumption −0.306/−0.411/−0.332).
Real rates still read headline CPI, so dwelling investment still spikes on a fuel rise (+0.31 %); that half of IR8.1 is a separate
candidate. Variants that switch parameters after the baseline read the default no-shock path as the reference (disclosure 11).

**Verdict.** Amendment 8's verdict stands on the new record: deployment-ready for scenario work in all three regimes, with the
disclosures (36 lines). The readiness review's blocker B5 (the import-price channel) is FIXED in gap form.

## ✅ AMENDMENT 10 — 2026-10-09: THE DEPLOYMENT-BLOCKERS PROGRAMME CLOSED (DB0–DB9); RECORD-TIER BATTERY DB9C1 (register §1.-779)

**What it closes.** The programme answering the RBA deployment-readiness review (blockers B1–B6) ends with a record-tier battery on the
record of Amendment 9 (joint blob 77c2f1ad9268): **DB9C1, NO KILL** — D0 OPEN with 18 owned rows and no new failure, D1/D3/D5 PASS (D5
now also reads the balanced-growth probe's own verdict, WALLS PASS), D4 disclosed, D2′'s one MCE terms-of-trade consumption cell disclosed.
The review's own account of each blocker is its §7: B1 partly fixed, B2 disclosed, B3 a ruled limit, B4 partly fixed and mostly
disclosed, B5 partly fixed with the commodity→AUD impact open, B6 partly fixed with the second-machine run parked.

**What the user gets.** The paper now describes this model (the levels model kept as its Appendix R); its equations, variables and
parameters are generated from the compiled model; the scenario tool runs announced or surprise paths in the forward regimes; the
disclosures (36) quote the record's numbers; the known-limitations note prints the re-scored readiness matrix.

**Verdict.** Amendment 9's verdict stands: deployment-ready for scenario work in all three regimes with the disclosures read, as the
project's charter defines it. Against the review's institutional test, two uses are usable (R0 what-if deviations, GDP with confidence;
MCE/HY with the regime named), four are not fit (the Australian shocks, rule and anchor scenarios, the baseline forecast, long-horizon
nominal paths) and handover is not ready but narrowed (`research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db9/READINESS_RESCORE.md`).


## ✅ AMENDMENT 11 — 2026-10-10: THE DWELLING REAL RATES ON EXPECTED INFLATION, IN GAP FORM (ROW DW1); THE RECORD IS DW1L1 (register §1.-784)

**What changed.** The dwelling block's three real rates (the user-cost trend, the house-price law, the housing user cost) deflated the
nominal rate by headline CPI inflation, a faithful port of the reference. They now read the belief layer's expected inflation, the class
form (FR-BDF, ECB-MC). The change is in gap form: a reference wedge filled from the all-gap-terms-off no-shock path keeps every no-shock
path unchanged (C-Q1 = 0, exactly). The baseline's reference fill is generalised so DB5.3's and DW1's references come from the same
simulation. Joint blob 56c8b9d48061; 788 parameters, 166 exogenous.

**Evidence.**
- **Landing battery DW1L1, NO KILL:** D0 OPEN with owned rows and no new failure; D1 PASS; D2 counts unchanged (23/24/20); D3 no
  loss and two cells REGAINED (the term premium's dwelling sign in R0 and HY); D4 disclosed; D5 PASS.
- **Purpose (pre-registered):** a 10 % fuel rise with the nominal rate held lifts dwelling investment by +0.09 % (+0.31 % before;
  bar 0.15).
- **Side effects:** the appreciation's dwelling fall is −0.74 % (was −1.26 %), and the 100 bp dwelling trough is −0.96 % in R0.
- **The examples:** all eight landing examples WALLS PASS.

**Verdict.** Amendment 10's verdict stands. The import-price and exchange-rate scenarios remain "not fit" in the readiness matrix
(other reasons stand), with one reason partly fixed.

## ✅ AMENDMENT 12 — 2026-10-11: THE FORWARD UIP PRESENT VALUE WITHOUT ITS SLOW ANCHOR (ROW RI.B); THE RECORD IS RIBL1 (register §1.-790, §1.-793)

**What changed.** In the two forward regimes (MCE and HY) the UIP present value priced the rate differential against a slowly moving
anchor of itself (persistence 0.995, ported from the reference, where it strips parked components after permanent shocks). On this
model the differential is already net of the inflation target and barely parks on the walled permanent arms, while after a temporary
shock the anchor's memory was the whole late tail of the forward exchange rate. The anchor is now unread (kept defined, disclosed). The
R0 model is byte-identical (joint blob 56c8b9d48061); only the generated forward models change, one line each.

**Evidence.**
- **Landing battery RIBL1, NO KILL** (key equal to the clone's RIBC3): D0 no new failure (two slow-mode family rows disclosed; the
  monetary shock's MCE/HY NFA rows heal); D1 PASS; D2 MCE 24 → 23 (the monetary CPI cell, 0.005 pp past the edge); D3 PASS; D4 disclosed;
  D5 PASS, W2 on every host with lower late ratios.
- **Purpose (pre-registered):** the forward exchange rate's late/peak ratio under the transitory +100 bp falls from 4.8e-2 to 2.5e-3
  (bar 1e-2).
- **Side effects:** the forward monetary appreciation deepens (MCE −0.82 → −0.89 %, HY −0.86 → −0.94 %), GDP −0.44 → −0.45 % in MCE; a
  temporary inflation-target shock's NFA trace at Q200 rises +0.14 → +0.31 % of GDP (still converging; R205 governs beyond ten years);
  the permanent terms-of-trade shock's long-run GDP moves by less than 0.01. Comparator sentinel: R0 identical on all 256 cells.
- **The examples:** all eight landing examples WALLS PASS.

**Verdict.** Amendment 10's verdict stands. The forward regimes' exchange-rate path no longer carries a 138-quarter memory of a
temporary rate shock, which removes the prerequisite CN1 was parked on (row RI.C).

## ✅ AMENDMENT 13 — 2026-10-12: THE PANDEMIC QUARTERS TREATED IN THE WAGE AND PRICE LAGS (ROW RI.G); THE RECORD IS RIGL1 (register §1.-796)

**What changed.** The wage lag (E1-w) and the price host's lag (E1-pq) are estimated excluding 2020Q1–2021Q4 with one free dummy per
quarter (row LB1's device, already used by the employment host). Each block's adoption rule is unchanged. On the record's sample the
wage lag is 0.175 (t 2.01, adopted; it was 0.526, t 6.53, on the full sample, which the pandemic quarters made precise) and the price
lag stays at the ported 0.3037 (ex-pandemic fit 0.689, t 0.74). Joint blob ddd53e54144d; parameter and exogenous counts unchanged.

**Evidence.**
- **Purpose (pre-registered):** recursive re-estimation (T2) runs at 10 of the 11 post-COVID headline origins of the forecast
  evaluation (control 1 of 11, bar 9).
- **Landing battery RIGL1, NO KILL** (as the clone's RIGC1): D0 no new failure, 12 standing (14 before), five slow-capital rows healed;
  D1, D3, D5 PASS; D2 23/24/20; D4 disclosed.
- **Side effects:** the wage host's dominant root rises 0.86 → 0.93; the no-shock path moves at most 0.28 % (wage level, Q4) and returns
  by Q200; the R0 monetary response is unchanged at two decimals, the forward CPI trough shallower (MCE back inside its band).
- **The examples:** all eight landing examples WALLS PASS.

**Verdict.** Amendment 10's verdict stands; the baseline forecast's recursive test can now be run on post-COVID samples (the T2 re-score
is recorded separately).

## ✅ AMENDMENT 14 — 2026-10-12: THE REAL EXCHANGE RATE's NFA LOADING CALIBRATED AT THE REFERENCE COMPARATOR's POINT ESTIMATE (ROW RI.J); THE RECORD IS RIJL1 (register §1.-801)

**What changed.** The exchange-rate law's net-foreign-asset loading was the reference's ported coefficient (long-run 0.084 % RER per
% of GDP). The model's own data cannot identify it (the NFA gap is zero on history), and the reference's direct comparator puts it at
0.050 (s.e. 0.050). It is now CALIBRATED at that point estimate: `au_s_nfa` 1.899e-4 → 1.125e-4, disclosed as calibrated. Ruling R208
opened the test; zero was also measured and fails the long-run neutrality rows, so it was not the candidate. Joint blob 8c272d6b012a.

**Evidence.**
- **Landing battery RIJL1, NO KILL** (as the clone's RIJC1): D0 no new failure, 13 standing; D1, D3, D5 PASS (W3e witness 7.93e-3,
  bar 1e-2); D2 23/24/20; D4 disclosed.
- **Effects:** a temporary inflation-target shock's R0 exchange-rate tail falls about a third; in MCE and HY it ends smaller at Q200
  (−0.034 → −0.024 %) but is no longer monotone (disclosed as a slow-mode family row). The no-shock path moves at most 0.07 % (Q20) and
  returns; the R0 monetary response is unchanged. Comparator sentinel: small moves everywhere, the largest on the 10 % exchange-rate
  scenario's NFA ratio (−8.68 → −8.85 pp).
- **The examples:** all eight landing examples WALLS PASS.

**Verdict.** Amendment 10's verdict stands. Nominal and NFA paths beyond about ten years remain a ruled use limit (R205): the NFA stock's
own persistence is unchanged. CN1, tested on top of this row, was killed again on the same PF control and stays parked (R209, §1.-800).

## ✅ AMENDMENT 15 — 2026-10-14: FIRMS CHOOSE TOTAL HOURS (ROW SP.C, R212); THE RECORD IS SPCL1 (register §1.-813)

**What changed.** The market employment host is market total hours. It keeps the old host's error-correction form, expectation terms
and speeds; the speeds are carried by the set rule (R214), because the hours fit is not identified as a set. Its growth leg reads the
change of the output gap, so a supply-driven rise in output does not read as a labour requirement. Hours per worker follow the output
gap (0.090, estimated excluding 2020–21, replacing the reference's hand-calibrated 0.50). Market heads are total hours divided by trend
hours and hours per worker. Total hours and GDP per hour are model objects and scenario outputs. Joint blob 24b23076597f.

**Evidence.**
- **Landing battery SPCL1, NO KILL** (as the clone's SPCC2 on re-score): D0 no new failure; D1, D3, D5 PASS; D2 23/24/20.
- **Effects:** hours per worker move first and heads follow on every class shock; GDP per hour is procyclical on impact. Fiscal
  unemployment −0.30 pp in every regime (was −0.39/−0.31/−0.39), inside the class; monetary unemployment unchanged in R0 (+0.065).
- **What did not work, and is recorded:** adopting the identified hours speeds on market GVA growth (§1.-807..-810) overshot after demand
  shocks and reversed the efficiency shock's policy-rate sign; the growth leg on the output-gap change fixed the sign.

**Verdict.** Amendment 10's verdict stands. The labour block now carries the hours margin, so GDP per hour worked can be simulated.

## ✅ AMENDMENT 16 — 2026-10-14: GOVERNMENT SPENDING OUT OF HOUSEHOLDS' PERMANENT INCOME (ROW SP.D1, R217); THE RECORD IS SPDL1 (register §1.-817)

**What changed.** Consumption's permanent-income base (`AU_HH_YPOT`) is potential output net of the foreign-owned mining share only. It
no longer subtracts 0.577 × current government spending (`w_nm_g`, ported from the archived reference at P52, is removed; 786
parameters). This is the FR-BDF / ECB-BASE form. The target constant is re-estimated (−0.6472). Joint blob 263a7d0044f1.

**Evidence.**
- **The test of the consumption equation (row SP.D, §1.-814/-815):** that one term carried about 80 % of fiscal crowding-out of
  consumption, because a temporary government-spending shock entered as a permanent income loss. Australian data, read exploratorily
  in the aggregate form, put the government-spending coefficient at +0.5 to +1.0 against the model's 0, so households do not appear to
  net it.
- **Landing battery SPDL1, NO KILL** (identical to the clone's SPDC1): D0 no new failure; D1, D2′, D3, D5 PASS; D2 23/23/19 (the
  fiscal-shock consumption cell left its band in MCE and HY, a disclosure). Mini: no new LR failure.
- **Effects:** fiscal-shock consumption now rises first (+0.11 % in R0 and HY, +0.21 % in MCE), as in FR-BDF, then falls by about
  0.12 % (was −0.55 %), short of the class's late trough (disclosure 23). The GDP multiplier is unchanged in R0 and HY (1.15) and
  rises in MCE (1.08 → 1.17). Monetary and terms-of-trade consumption responses move by less than 0.1 pp.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 17 — 2026-10-14: THE CONSUMPTION SPEED CALIBRATED AT 0.12 (ROW SP.D4, R223/R224); THE RECORD IS SPD4L1 (register §1.-825)

**What changed.** The consumption host's error-correction speed is calibrated at 0.12, no longer ported from the archived reference
(0.2006). Its expectation weights are minted at 0.12. The momentum lag and the short-run legs stay at the reference's values. Joint blob
62914a20643b; declarations unchanged (487 endogenous, 414 equations, 786 parameters).

**Evidence.**
- **Estimation (rows SP.D2–SP.D3d, §1.-818..-822):** with the expectation weights re-derived at each candidate speed, Australian data
  excluding 2020–21 put the speed at 0.04–0.14 in every specification tested, under both permanent-income measures, and reject 0.2006
  in all but one. 0.12 sits inside most intervals and is FR-BDF's value. It is an exception to the set rule (R214), disclosed
  (disclosure 37), because the lag and short-run legs are not identified.
- **Landing battery SPD4L1, NO KILL:** D0 no new failure (14 standing; one slow long-run row added by the principal's re-judgement R224:
  the R0 wage-growth gap after a temporary inflation-target shock moves 0.052 over the last 40 of 200 quarters, tolerance 0.05, and
  settles by quarter 300); D1, D2′, D3, D5 PASS; the efficiency shock's CPI sign now agrees with the class in R0 and HY.
- **Effects:** monetary consumption −0.30 → −0.28 % in R0 (now inside its band), GDP −0.38 → −0.35 %; fiscal consumption's early rise
  is now its largest move in every regime; permanent terms-of-trade consumption +0.59 → +0.58 % in R0, reached later.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 18 — 2026-10-14: CONSUMPTION'S TARGET WITH AGGREGATE INCOME AND THE WEALTH TILT (ROW SP.E, R225–R227); THE RECORD IS SPEL1 (register §1.-829)

**What changed.** The consumption target drops the reference's labour, transfer and property income tilts, so income enters as an
aggregate, as in FR-BDF. The wealth tilt (the house-price channel) stays, as in ECB-BASE. Joint blob 4bc310837426; 487 endogenous,
414 equations, 783 parameters.

**Evidence.**
- **Estimation (SP.E T0, §1.-826):** the aggregate target fits Australian data exactly as well as the one with the tilts (BIC −1169.30
  vs −1169.13). Re-estimating the short-run legs as a set with a lagged output gap and a free lag identifies none of them, so they stay
  at the reference's values; that half of the request stopped at T0 under its own rule.
- **Landing battery SPEL1, NO KILL** (lean chain: clone pilot, R0 bars and mini, then one live battery): D0 no new failure; D1, D2′,
  D3, D5 PASS; D2 23 / 23 / 20 (HY +1).
- **Effects:** monetary consumption −0.28 → −0.27 % in R0 and −0.32 → −0.29 % in HY, both now inside the band; permanent
  terms-of-trade consumption +0.58 → +0.52 %; the fiscal response rises first (+0.11 %) and then dips to about −0.12 %.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 19 — 2026-10-15: PERSONAL INCOME TAX THROUGH AFTER-TAX INCOME (ROW SP.F, R228–R231); THE RECORD IS SPFL1 (register §1.-837)

**What changed.** Personal income tax (the PAYG gap, previously mislabelled "payroll tax") reaches consumption the FR-BDF / ECB-BASE way:
through the present value of after-tax income in the target (−0.70 × its PV weight = −0.103 on the lagged gap, replacing a separate ported
−0.24 term), and through after-tax labour income in the host's current-income leg. Its history is the observed ABS 5206 household income-tax
rate on compensation, replacing a synthetic series built from the output gap; its persistence (0.776) is estimated each vintage. Joint blob
566bed8a9f61; 784 parameters.

**Evidence.**
- **Stage A (§1.-831):** the synthetic history was uncorrelated with Australian tax data (−0.11) and ten times too smooth; on observed data the
  consumption tax loading sits at the after-tax values (host −1.1 to −1.9, long run −0.72) and the fit prefers them to −0.24.
- **Two clone versions stopped on the purpose bar** (a tax rise raised consumption: the expectation weight in v1; the missing current-income
  channel in v2, §1.-833/-835); v3 adds the after-tax wage-bill leg.
- **Landing battery SPFL1, NO KILL:** D0 no new failure; D1, D2′, D3, D5 PASS; D2 23 / 23 / 19 (HY monetary consumption −0.305, just past
  the −0.30 edge).
- **Effects:** a 1 pp income-tax rise lowers consumption about 0.08 % at Q3 (was 0.05 %); a permanent rise carries the full after-tax effect
  through the target; the class cells move by ≤ 0.02.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 20 — 2026-10-15: HOUSEHOLD WEALTH AS A LEVEL TERM IN THE CONSUMPTION TARGET (ROW SP.G, R233); THE RECORD IS SPGL1 (register §1.-841)

**What changed.** The consumption target's wealth term reads the household wealth gap as a level (au_c_w 0.1193, the ECB-BASE form), no
longer relative to aggregate household income. Joint blob 88479fdc3db3; declarations unchanged (784 parameters).

**Evidence.** The relative form, left by SP.E, made a fall in household income raise the target. SP.G Tier 0 (§1.-839): the consumption
host fits about 4 BIC points better with the relative form, and the long-run regressions (weakly cointegrated) prefer the level; the principal
took the level form on theory (R233), disclosed (disclosure 40). Landing battery SPGL1, NO KILL: D0 no new failure (three pinned rows healed);
D1, D2′, D3, D5 PASS; D2 23 / 23 / 19. Effects: permanent terms-of-trade consumption +0.52 → +0.58 %; monetary consumption −0.27 → −0.28 %.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 21 — 2026-10-15: THE TERMS-OF-TRADE GAINS IN THE CONSUMPTION TARGET'S HISTORY (ROW SP.J, R238); THE RECORD IS SPJL1 (register §1.-851)

**What changed.** A pilot step (model/apply_tg_history.m, run before the fiscal block) adds the residents' terms-of-trade gains — already in
the simulated consumption target since ROW DH5.2 — to the target's HISTORY, re-centred on its sample mean, so the equation error-corrects on
history to the target it simulates. The model text is unchanged (joint blob 88479fdc3db3); the history and the launch calibration move.

**Evidence.** SP.J Tier 0 (§1.-848): the history residual had been exactly the negative of the gains (corr −0.99); the consumption host fits
about 5 BIC points better without them in the history, and the long run slightly better with them; the principal took consistency (R238),
disclosed (disclosure 41). The first version (the step in build_joint) failed the pilot's replication wall because fiscal.m builds identity
histories from the target before build_joint runs; v2 runs before fiscal. Landing battery SPJL1, NO KILL: D0 no new failure; D1, D2′, D3, D5
PASS; D2 23 / 23 / 19. Effects: shock responses unchanged; the no-shock path moves (consumption −0.41 % at Q8, −0.49 % at Q40).

**Verdict.** Amendment 10's verdict stands. With SP.J the plan SP.G–SP.J (§1.-838) is closed.

## ✅ AMENDMENT 22 — 2026-10-15: BUSINESS INVESTMENT'S HOST WITH FR-BDF 2026'S FINAL-DEMAND ACCELERATOR, THE CAPITAL-GAP PULL OFF (ROW SP.K4, R240–R248); THE RECORD IS SPK4L1 (register §1.-862)

**What changed.** The non-mining business-investment host's short-run demand leg is FR-BDF 2026's (WP 1044 eq. 46): 0.7762 × the growth of
final demand EXCLUDING business investment (C + I_H + G + I_G + X, the new identity AU_DF_G) less the model's balanced-growth rate,
contemporaneous, so the leg is zero on the balanced-growth path; it replaces FR-BDF 2019's 1.18 × the lagged change of the non-mining demand
gap. The capital-gap pull au_binv_kacc is 0. EC 0.096, L1 0.33, L2 0.11 are unchanged (FR-BDF 2026's). Joint blob f1b47f881a56 (784 parameters,
415 equations).

**Evidence.** SP.K (§1.-852..-862): a PAC-consistent NLS (the h vector re-minted on 28 × 26 (EC, L1) points) rejects FR-BDF's EC and L1 jointly
and identifies no accelerator ex-2020/21; no trend, step or break enters; with L1 held at 0.33 (R240) EC 0.096 lies inside the Australian
interval (0.02–0.10). The final-demand form is significant only with the pandemic quarters in (0.78, t 2.20; the block's own native NLS 0.79,
s.e. 0.23); the coefficient is fitted with the history's own demand trend and simulated against the BGP rate (R243–R244). The capital-gap pull
is wrong-signed on the data (−0.035, t −2.35). The clone was killed by a new slow LR row (MCE eps_g AU_G, −0.0115 vs tol 0.01) and re-judged
on a T = 300 test (R245–R246); the landing battery SPK4L1 was killed on D0 by a second (HY eps_pibar_au AU_IB, −0.0116, MOVING) and re-judged
on its own T = 300 test (R247–R248: −0.0011, all 46 rows pass). Both rows are pinned OPEN and disclosed (disclosure 42). SPK4L1 otherwise: D1,
D2′, D3 (5 regained), D5 PASS, D4 disclosed; D2 23 / 22 / 22. One wall instrument fixed on the way: the government-spending parity exercise's
impact identity (G2) summed only part of the GDP identity (row SP.K4 hand acts).

**Effects.** Business investment per +100 bp −1.26 / −0.85 / −1.60 (was −1.75 / −1.75 / −2.67); on government spending +0.72 / −0.72 / +0.71
(was +0.71 / −1.29 / −1.00); on an appreciation −0.50 / −0.54 / −0.49 (was −1.13 / −1.20 / −1.11); on permanent world demand +0.06 in R0 (was
−0.12, now the class's sign); GDP per +100 bp −0.30 / −0.32 / −0.38 (was −0.36 / −0.41 / −0.50).

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 23 — 2026-10-16: BUSINESS INVESTMENT'S EC CALIBRATED AT 0.07; ACTUAL OUTPUT IN THE TARGET TESTED AND NOT ADOPTED (ROWS SP.K6b / SP.K6, R249–R254); THE RECORD IS SPK6EL1 (register §1.-870)

**What changed.** The non-mining business-investment speed `au_ecm_pac_binv` is CALIBRATED at 0.07 (was FR-BDF 2026's 0.096), the top of the
Australian PAC-consistent interval on the specification Amendment 22 landed (0.002–0.070 with L1 held at 0.33; 0.096 rejected, LR 8.5). The h vector
re-mints (growth-neutrality term 0.0606 → 0.0878; the belief loadings shrink). `model/pf_termpe.m`'s derived half-life prose follows (Check MF S5).
Joint blob 101ee68e5c8c. The host's own roots change from a complex pair at 0.72 to real roots 0.85 / 0.62 / 0.21 (slower, monotone adjustment).

**Evidence.** SP.K6 put actual output in the target at the references' unit elasticity (+ AU_Y_GAP(−1); the data indifferent): its landing battery
SPK6L1 was killed on D5, and the attribution test showed the target term makes W3e's horizon witness fail (1.34e-2 vs 1e-2; record 8.56e-3), so it was
dropped (R252) and the revert approved. EC 0.07 alone passed its clone with the PF leg (W3e 8.08e-3, HY exhibit TIER 1, Check MF). Its landing battery
SPK6EL1 was killed on D0 by R0 inflation-target AU_IB MOVING at T = 200 (Q(T) −0.0091 inside tol); R253's T = 300 test settles it (−0.0007, as the record)
and R254 re-judged: the row is pinned OPEN. SPK6EL1 otherwise: D1, D2′, D3, D5 PASS, D4 disclosed; D2 23 / 23 / 22.

**Effects.** Business investment per +100 bp −1.05 / −0.70 / −1.32 (was −1.26 / −0.85 / −1.60); on government spending +0.74 / +0.67 / +0.73 (MCE now
inside the band; was +0.72 / −0.72 / +0.71); GDP per +100 bp −0.28 / −0.30 / −0.35 (was −0.30 / −0.32 / −0.38).

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 24 — 2026-10-16: BUSINESS INVESTMENT'S ERROR CORRECTION CLOSES ON THE TARGET ITS EXPECTATION FORECASTS — THE ECB-BASE PAC STRUCTURE (ROW SP.K4b, R257–R258); THE RECORD IS SPK4BL1 (register §1.-875)

**What changed.** The live non-mining investment target is the composite AU_IB_NM_O + au_binv_hat_w·AU_IB_NM_HAT — the trend and the belief component
the PAC expectation forecasts, the ECB-BASE structure (WP 2315 eq. 14) — in place of AU_IB_NM_O + σ_w·AU_RKB_GAP(−1). The user cost reaches the target
through the belief (with the non-mining output gap, smoothed at 0.694). Disclosure 34's double count is removed. Joint blob 2447fc9171ac; no declaration change.

**Evidence.** SP.K4b Tier 0: the composite fits as well as the earlier target (BIC −669.27 vs −669.20 ex-2020/21; EC 0.07's LR 1.44 vs 2.79). Clone: PF leg
first (W3e witness 8.62e-3, PF GATES ALL WALLS PASS, HY exhibit TIER 1 PASS, Check MF PASS) — the smoothing keeps W3e passing where SP.K6's raw output gap
broke it. Landing battery SPK4BL1 NO KILL: D0 OPEN no new failure (R0 eps_pibar_au AU_IB and MCE K_over_YSTAR healed), D1, D2′, D3, D5 PASS, D4 disclosed;
D2 23 / 23 / 22.

**Effects.** Business investment per +100 bp −0.99 / −0.71 / −1.16 (was −1.05 / −0.70 / −1.32); GDP per +100 bp −0.27 / −0.30 / −0.33 (was −0.28 /
−0.30 / −0.35); permanent commodity prices GDP 0.71 / 0.70 / 0.66 (R0 now beyond twice the band edge, disclosed).

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 25 — 2026-10-16: THE DWELLING HOST'S SPEEDS TAKE THEIR AUSTRALIAN ESTIMATES (ROW SP.L1, R259–R262); THE RECORD IS SPL1L1 (register §1.-879)

**What changed.** au_ecm_pac_ih 0.5397 → 0.05 and au_ih_pac_L1 0.5665 → 0.20, ESTIMATED jointly by a PAC-consistent profile (h re-minted per grid
point, ex-2020/21; EC 95 % interval 0.020–0.080, L1 0.05–0.30; the ported values rejected, LR 236) — close to FR-BDF 2026 (0.11 / 0.19) and ECB-BASE
(0.096). The accelerator au_ih_ygap_sr stays at the ported 0.218, now CALIBRATED (R261): its OLS estimate 2.24 is mostly the mechanical link (dwellings
are inside GDP; predicted bias +1.52); on the dwelling-free output change the 2SLS estimate is −4.45 (t −3.23) ex-2020/21 and −0.82 (t −1.44) in the
full sample. Joint blob 67308d348c00; no declaration change. AU_IH becomes the slowest MCE host (half-life band [0.962, 9.695] q; pf_termpe prose re-derived).

**Evidence.** SP.L0/L1 Tier 0 and R0 knock-out (PREREG_SP_L0.md Addenda A–F). Clone: pilot, C1, P1, the minted h = the grid's (2.8e-17), Check RC, PF leg
(W3e witness 8.54e-3, PF GATES ALL WALLS PASS, HY TIER 1 PASS, Check MF PASS), mini with no new row outside the pinned set and the R96 family. Landing
battery SPL1L1 NO KILL: D0 OPEN no new failure (two R96 rows disclosed: MCE eps_pibar_au K_over_YSTAR −0.0133, AU_G MOVING −0.0004; MCE eps_pibar_au
AU_YER healed), D1, D2′, D3, D5 PASS, D4 disclosed; D2 24 / 24 / 23 (+1 each), the R0 permanent-commodity GDP cell back inside twice the band edge.

**Effects.** Dwellings per +100 bp −0.81 / −0.72 / −0.82 (was −0.93 / −0.58 / −0.96; MCE now inside the band); on a 10 % appreciation −0.29 (was −0.73,
outside); no overshoot after permanent supply shocks; the host's roots real (0.94, 0.21; was a complex pair of modulus 0.75). GDP per +100 bp −0.27 /
−0.32 / −0.34. The dwelling expectation's loadings shrink (belief state 0.36 → 0.007; growth-neutrality −0.024 → +0.179). Disclosures 30, 31 (and the
numbers in 11, 42) updated.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 26 — 2026-10-17: THE DWELLING HOST CLOSES ON THE TARGET ITS EXPECTATION FORECASTS — THE ECB-BASE PAC STRUCTURE (ROW SP.L2, R263–R266); THE RECORD IS SPL2L1 (register §1.-884)

**What changed.** The live dwelling target is AU_IH_O + au_ih_hat_w·AU_IH_HAT (the trend and the belief component the PAC expectation forecasts) in
place of AU_IH_O plus four housing legs the expectation never forecast (user cost −0.497, dwellings per head 0.301, house price 0.043, new-dwelling
relative price 0.174). The four parameters stay declared in the block as reference values; two varexo declarations used only by the relative-price leg
were removed. Joint blob f81e1a31c3aa; 780 parameters (was 784). The h vector is unchanged (the mint never saw the legs).

**Evidence.** SP.L2 Tier 0 (`PREREG_SP_L2.md`): the composite fits as well as the record (BIC −696.63 vs −696.70 ex-2020/21); free legs insignificant
except dwellings per head, significant and wrong-signed (−9.9, t −3.5; R265); output and income scales non-stationary. Clone: PF leg first (W3e
8.51e-3, PF GATES, HY TIER 1, Check MF PASS), h unchanged, mini clean. Landing battery SPL2L1 (re-run in full after the first was cut off) NO KILL: D0
OPEN no new failure (MCE eps_pibar_au AU_G healed), D1, D2′, D3 (two regained), D5 PASS, D4 disclosed; D2 24 / 24 / 23.

**Effects.** Dwellings per +100 bp −0.85 / −0.76 / −0.87 (was −0.81 / −0.72 / −0.82); on a term-premium shock R0 and HY dwellings now fall (the class
sign); GDP per +100 bp −0.28 / −0.33 / −0.34. The housing user cost is now reporting-only. Disclosure 34 extended.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 27 — 2026-10-18: THE CORE PRICE AND THE EXCHANGE RATE RUN ON ACTUAL DATA (ROWS SP.P3, SP.P6, SP.P6b; R267–R275); THE RECORD IS SPP6BL1 (register §1.-908)

**What changed.** AU_PQ_NM's history is the market-sector GVA deflator built from ABS 5204 annual current-price GVA benchmarked on 5206 volumes
(`data/au_industry_deflators_q.csv`), replacing the domestic-final-demand deflator §1.-245(7) had ruled a permanent substitute. AU_S_GAP's history is
the RBA real trade-weighted index (F15), replacing the nominal TWI. The exchange-rate law's inflation-differential leg au_s_pi is CALIBRATED at 0.2
(the reference's +1 rejected on the real TWI; 0.2 inside the estimate's 95 % interval and the class-sign window). The price speeds stay ported (their
estimate on the new history, EC 0.08, was killed at landing and reverted); the wage lag reverts to the ported 0.498 (its estimate 0.142, t 1.72).
Principal's standing rule R272: history is the actual data; the model is calibrated or re-specified to fit it.

**Evidence.** Clones and batteries: SPP4L1 and SPP3L1 killed (D0/D3, D3), SPP6L1 killed (D3, the cost-push RER), SPP6BL1 NO KILL. D2 26 / 24 / 25
(+2 / 0 / +2); four pinned LR rows healed.

**Effects.** GDP per +100 bp −0.27 / −0.32 / −0.33; CPI y/y −0.09 / −0.12 / −0.12 (R0 just short of the RBA comparator range, disclosed); the
productivity-shock real exchange rate takes the class sign.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 28 — 2026-10-18: THE WAGE LAG CALIBRATED AT 0.14 AND A CONSUMER-PRICE INDEXATION LEG (ROW SP.W1; R276, R278); THE RECORD IS SPW1L1 (register §1.-913)

**What changed.** The wage equation's own lag is CALIBRATED at ECB-BASE's 0.14 (R276; the Australian ex-pandemic estimate 0.142, t 1.72, rejects the
ported 0.498) and the equation gains an indexation leg on last quarter's CPI inflation (ABS 6401), weight CALIBRATED at ECB-BASE's 0.14 by the rule fixed
before the run (the estimate in the block's own frame 0.17, t 1.48; FR-BDF 2026 has 0.25). Dynamic homogeneity is kept: anchor weight 0.72, productivity
0.86. One parameter added (au_w_index); joint blob 7189bbcc247f; 781 parameters. R278: total business investment (AU_IB) joins the R96 slow-mode family.

**Evidence.** Clone: pilot, C1, P1, Check RC, PF leg (W3e witness 9.20e-3 vs the record's 8.88e-3, bar 1e-2), HY TIER 1, Check MF PASS; the mini tipped one
non-family row (HY transitory inflation-anchor shock, AU_IB −0.0126 at T = 200), which passes at T = 300 on both models (−0.0011 / −0.0009) — R278. Landing
battery SPW1L1 NO KILL: D0 OPEN, no new failure (5 family rows disclosed), D1, D2′, D3, D5 PASS, D4 disclosed; D2 25 / 24 / 24 (−1 / 0 / −1: the permanent
terms-of-trade CPI y/y peak +0.102 in R0 and HY, 0.002 above the band's edge).

**Effects.** The wage host's dominant root 0.87 → 0.94. GDP per +100 bp −0.27 / −0.32 / −0.33 (unchanged at two decimals); CPI y/y trough per +100 bp −0.09 / −0.12 / −0.12
(unchanged); after a 10 % appreciation the CPI trough deepens −0.81 → −0.84 in all three regimes; §6.2 business investment −0.7329, GDP −0.3202. Disclosure 30 extended.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 29 — 2026-10-18: MARKET TOTAL HOURS ON THE LABOUR ACCOUNT (ROW SP.H4; R277); THE RECORD IS SPH4L1 (register §1.-914)

**What changed.** The employment host's history, market total hours, now carries the market's relative hours per worker from the ABS Labour Account's
hours actually worked by industry (6150.0.55.003): AU_L_MKT = market heads × all-industry hours per worker × exp(AU_HMKT_REL_L). The relative factor
(+0.027 on average, +0.035 at launch) is a new exogenous of the joint model; it enters the heads identity and trend market hours and is held at its
launch value forward. Joint blob 40e66afcff43.

**Evidence.** Clone (after a build-defect re-run): every bar passes; heads and total hours byte-identical to the record; employment's coefficients
unchanged (the SP.C1 set rule), the O-target constant 0.004321 → 0.004366. Landing battery SPH4L1 NO KILL: D0 OPEN no new failure, D1, D2′, D3, D5
PASS, D2 25 / 24 / 24 (unchanged).

**Effects.** None at the two-decimal level of any published IRF (§6.2 business investment −0.7328, GDP −0.3201). Audit item H4 closed.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 30 — 2026-10-18: COMPENSATION PER EMPLOYEE (ROW SP.H7; R277); THE RECORD IS SPH7L1 (register §1.-915)

**What changed.** The wage host's history is compensation per EMPLOYEE (COE over employees and incorporated owner-managers, the national-accounts
employee share of employed persons by sector from the LFS, EQ05), replacing COE per employed person. The real-wage gap is therefore the adjusted wage
share (AMECO / ECB-BASE) and the price target's unit labour cost ECB-BASE's. Four exogenous sector employee shares enter the COE identities (held at launch).
Joint blob 38b03821b962; 171 exogenous variables.

**Evidence.** Clone (third run, after two build defects) passes every bar; COE and heads byte-identical; the wage lag's estimate falls to 0.06 (t 0.78) and
both wage weights stay calibrated at 0.14. Landing battery SPH7L1 NO KILL: D0 OPEN no new failure, D1, D2′, D3, D5 PASS, D2 25 / 24 / 24 (unchanged).

**Effects.** No published IRF moves at two decimals (§6.2 business investment −0.7328, GDP −0.3201). Audit item H7 closed.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 31 — 2026-10-19: THE DWELLING AND EXPORT DEFLATOR HISTORIES ON ABS DATA (ROW SP.H2a-(IH,X); R280, R281); THE RECORD IS SPH2AL1 (register §1.-918)

**What changed.** The histories of the dwelling-investment and export deflators are the ABS 5206 implicit price deflators; their laws keep the ported
coefficients and carry the gap to the data in residuals on history (mean +1.45 and −3.0 % a quarter), zero in simulation. The business-investment and import
deflators stay on their laws: on the data they fail wall W3e (the user-cost OLS and the launch), and a rework is open. Joint blob 664db2d23baf.

**Evidence.** Per-family clones (R281): dwellings and exports pass W3e alone and together (9.08e-3); landing battery SPH2AL1 NO KILL, two LR rows healed, D2
unchanged.

**Effects.** Small: §6.2 business investment −0.7341, GDP −0.3200; permanent terms-of-trade real exchange rate −2.42 (MCE) and −2.28 (HY).

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 32 — 2026-10-20: THE REAL US$ COMMODITY PRICE AND COMMODITY INCOME IN AUSTRALIAN DOLLARS (ROWS SP.H5 + SP.H5R; R279, R288, R289); THE RECORD IS SPH5RL1 (register §1.-925)

**What changed.** The commodity price's history is the real US$ index (the RBA US$ index over US CPI), the foreign-currency real price the simulation
treats it as. Commodity income is converted to Australian dollars: the mining cash flow at the real exchange rate, and the income objects the NFA and GNI
accumulate at the equilibrium real rate, so a transitory exchange-rate tail does not build a permanent foreign-asset position. Joint blob 434c34a4c6d8.

**Evidence.** SP.H5 alone was killed by its battery (an NFA long-run row, §1.-924); the rework passed the row screen and the landing battery SPH5RL1 with no
kill.

**Effects.** An appreciation now lowers mining investment (by 2.50 % on average over three years in R0, not at all before). A permanent commodity gain raises GDP
0.79–0.86 % and consumption 0.69–0.85 %. The MCE consumption response is above the plausibility ceiling (0.85 against 0.72): an open, disclosed exit item
(R289). §6.2 business investment −0.8299, GDP −0.3293.

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 33 — 2026-10-20: THE SECTOR VALUE-ADDED PRICE HISTORIES ON THE INDUSTRY ACCOUNTS AND THE MINING PRICE ELASTICITY ESTIMATED (ROWS SP.H2b + SP.H2b2; R290); THE RECORD IS SPH2BL1 (register §1.-927)

**What changed.** The mining, dwellings, non-market and farm value-added price histories are the industry accounts (5204 annual current prices on the
quarterly volumes); nominal value added by sector now matches the accounts on history. The mining value-added price's response to commodity prices is
estimated on the annual data, 0.46 on impact against the ported 1.22, which had been estimated on an export price. Joint blob 6780f56a54b5.

**Evidence.** Both rows passed the row screen; the landing battery SPH2BL1 found no kill, and the plausibility item left open by Amendment 32 is met.

**Effects.** A permanent commodity gain raises consumption about 0.3 % (was 0.7–0.85 %) and GDP 0.68–0.73 %. §6.2 business investment −0.8292, GDP −0.3270.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 34 — 2026-10-21: THE CPI COMPONENTS, THE CONSUMPTION DEFLATOR AND THE NOMINAL EXPENDITURE LAYER ON DATA (ROWS SP.H2c + SP.H3); THE RECORD IS SPH3L1 (register §1.-928/-929)

**What changed.** The histories of CPI food and energy inflation and of the consumption deflator are the ABS data; nominal GDP's government, public
investment, business investment and import components are valued at their ABS deflators on history. The laws and the forward model are unchanged apart from
two residuals and two add-factors. Joint blob 54b06077eb05.

**Evidence.** Both rows passed the row screen; the landing battery SPH3L1 found no kill; responses moved by at most 0.01 at two decimals.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 35 — 2026-10-21: THE MINING PRICE ELASTICITY CORRECTED (R292), OIL AND FUEL PRICES AND THE CASH RATE ON DATA (ROWS SP.H2b3, SP.H5F-a, SP.M4); THE RECORD IS SPM4L1 (register §1.-930..-933)

**What changed.** The mining value-added price's commodity elasticity is re-estimated on the regressor as the model uses it (1.14 on impact; Amendment 33's
0.46 was a measurement artefact of a history double count). The oil and fuel price histories are real Brent and the import fuel price; the cash rate's history
equals the RBA cash rate. Joint blob 8a4325e931fd.

**Evidence.** All three rows passed the row screen; the landing battery SPM4L1 found no kill.

**Effects.** A permanent commodity gain raises consumption 0.60–0.74 % and GDP 0.76–0.83 %; the MCE consumption response is just above the plausibility
ceiling (0.74 against 0.72) — an open, disclosed exit item again (Amendment 33's met status rested on the artefact).

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 36 — 2026-10-21: THE MORTGAGE RATE, THE HOUSEHOLD BALANCE SHEET AND TRANSFERS ON DATA (ROWS SP.M3, SP.M1a, SP.M1c); THE RECORD IS SPM1L1 (register §1.-934..-937)

**What changed.** The mortgage rate's history is the Reserve Bank's standard variable housing rate. The household debt, debt-service, financial-wealth and
net-worth gaps are the Reserve Bank and ABS ratios less a statistical trend of their own data (R293). Household transfer income is real social assistance
benefits. Each law keeps its coefficients and carries the gap to the data in a residual that is zero in simulation; the net-worth law gains one (180 shocks).
Joint blob 488de49328a1.

**Evidence.** All three rows passed the row screen; the landing battery SPM1L1 found no kill.

**Effects.** None on simulation properties beyond 0.01 in any class-table cell; the launch calibration moves slightly. The MCE consumption response to a
permanent commodity gain stays just above the plausibility ceiling (0.74 against 0.72), the open item of Amendment 35.

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 37 — 2026-10-22: THE GOVERNMENT ACCOUNTS, DEPOSITS AND THE HOUSE-PRICE HISTORY ON DATA (ROWS SP.M1b, SP.M1d, SP.M10); THE RECORD IS SPM1BL1 (register §1.-938..-944)

**What changed.** Government net lending and net financial position are the ABS financial accounts, and transfers social assistance benefits, each against
the model's steady states (R294/R295); three residuals carry, on history, discretionary transfers, the net lending the model's legs do not cover, and
revaluations (183 shocks). The deposit rate is the Reserve Bank's three-month term deposit rate and deposit income the ABS interest-receivable ratio against a
statistical trend (R296/R297). Before 2003 the house-price level follows the BIS index for Australia instead of an undocumented backcast (R298). Joint blob
600dd3623c08.

**Evidence.** All three rows passed the row screen; the landing battery SPM1BL1 found no kill.

**Effects.** None on simulation properties beyond 0.01 in any class-table cell. The launch state moves: the government's net-worth gap +0.013 (was +0.056),
the transfer gap −0.004 (+0.031), the house-price gap −0.109 (−0.072).

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 38 — 2026-10-22: THE USER COST ON THE INDEXED BOND YIELD, THE US BLOCK ON DATA, THE KEYED-FILE CORRECTIONS (ROWS SP.M5, SP.M7, SP.FIX1); THE RECORD IS SPM5L1 (register §1.-945..-951)

**What changed.** The user cost of business capital's real rate is the Reserve Bank's 10-year indexed bond yield (R300), and its law, re-estimated on that
history, is slower (persistence 0.67, was 0.23) with a long-run gain of 0.73 on the 10-year rate (0.91). The US policy rate, inflation and term premium are
data (R302); Australia's term premium is held at zero on history (R303). Corporate leverage and credit spreads are reporting-only (R301). Joint blob
f3858af7c52c.

**Evidence.** All three rows passed the row screen; the landing battery SPM5L1 found no kill; MCE's class-band count rose by one.

**Effects.** Business investment responds less to the policy rate (the R0 trough −1.05 %, MCE −0.71 %, HY −1.23 %) and to the term premium; MCE business
investment rises again after a government-spending shock. The MCE consumption response to a permanent commodity gain stays just above the plausibility
ceiling (0.73 against 0.72), the open item of Amendment 35.

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 39 — 2026-10-22: THE TAX RATES AND THE UNEMPLOYMENT RATE ON DATA (ROWS SP.M2, SP.M9); THE RECORD IS SPM2L1 (register §1.-952..-960)

**What changed.** The GST, company-tax, land-tax and stamp-duty gaps are measured tax rates (R304–R306). The unemployment rate's history is the ABS rate,
the labour-accounting identity carrying the difference in a residual on history (R308); the Taylor rule, re-estimated on it, is more persistent (0.962) and
its long-run response to inflation rises from about 0.80 to 1.08. Business investment's reconciliation to the quarterly national accounts (R307) was killed
at the pilot and waits for the capital-stock row (R309). Joint blob 4322e661e7aa.

**Evidence.** Both rows passed the row screen. The landing battery SPM2L1 scored a D0 kill on two dwelling-investment long-run rows after a temporary
inflation-target shock — inside tolerance at quarter 200 and still converging — which the principal ruled converging slow-mode rows (R310).

**Effects.** A rate rise lowers output a little more (−0.29 / −0.35 / −0.36 per cent) and moves the forward regimes' 10-year rate more; the inflation-target
and commodity shocks raise the policy rate more. MCE business investment falls after a government-spending shock (an MCE knife-edge). The MCE consumption
response to a permanent commodity gain stays just above the plausibility ceiling (0.722 against 0.72).

**Verdict.** Amendment 10's verdict stands, with the D2′ item open and the R310 rows disclosed.

## ✅ AMENDMENT 40 — 2026-10-23: THE CAPITAL STOCKS ANCHORED TO THEIR SECTOR STOCKS, THE 10-YEAR GAP AGAINST THE MODEL'S ANCHOR, THE EXTERNAL BLOCK ON DATA (ROWS SP.M8, SP.LA1, SP.L4); THE RECORD IS SPM8L1 (register §1.-961..-969)

**What changed.** The business, dwelling and non-mining capital stocks keep their perpetual-inventory identity but are anchored at June 2025 to
their own ABS sector stocks (R311). The 10-year yield gap is measured against the cash-rate anchor plus the steady-state term premium (R312), and
the user-cost law re-estimated on it is slower (long-run gain 0.62). Net foreign assets, the trade balance and the primary-income balance are ABS
balance-of-payments data against their own trends (R313 reopened R36; R314). On the re-anchored capital history the imports error-correction speed
is adopted under R89 at t 1.96 (0.048 → 0.025). Joint blob 98161965063a.

**Evidence.** All three rows passed the row screen. The landing battery SPM8L1 scored a D0 kill on six long-run rows of the inflation-target
shocks' slow external mode, all still converging, which the principal ruled converging slow-mode rows (R315).

**Effects.** A rate rise lowers output a little less (−0.28 / −0.32 / −0.35 per cent) and business investment less (MCE now just short of its
band). The temporary inflation-target shock's net foreign assets unwind more slowly. MCE business investment rises again after a government-
spending shock (an MCE knife-edge). The MCE consumption response to a permanent commodity gain stays just above the plausibility ceiling (0.743
against 0.72).

**Verdict.** Amendment 10's verdict stands, with the D2′ item open and the R310 and R315 rows disclosed.

## ✅ AMENDMENT 41 — 2026-10-24: THE BUSINESS-INVESTMENT DEFLATOR HISTORY ON DATA, THE USER COST CALIBRATED (ROW SP.H2aR4); THE RECORD IS SPH2AR4L1 (register §1.-979..-987)

**What changed.** The business-investment deflator's history is the ABS implicit price deflator (R323–R326). On that history the user cost's rate leg
estimates wrong-signed, so its two coefficients are calibrated at their earlier estimates (0.068, 0.891) and disclosed; every compiled parameter equals
the previous record's. The import deflators stay on their laws (on data they fail the W3e wall). Joint blob efa3266c42e4.

**Evidence.** The row passed its screen (W3e witness 5.21e-3) and the landing battery SPH2AR4L1 with no kill; three long-run rows healed.

**Effects.** Small: monetary GDP in MCE −0.33 (−0.32); the MCE consumption response to a permanent commodity gain falls to 0.731 (0.743), still just
above the plausibility ceiling of 0.72.

**Verdict.** Amendment 10's verdict stands, with the D2′ item open.

## ✅ AMENDMENT 42 — 2026-10-24: THE IMPORT DEFLATOR HISTORIES ON DATA (ROW SP.H2aR5); THE RECORD IS SPH2AR5L1 (register §1.-988..-990)

**What changed.** The import deflators' histories are ABS data, completing audit H2 (every expenditure deflator is now data on history). On them the
imports error-correction speed re-estimates at 0.128 (t 3.51; it was a knife-edge 0.0249). Joint blob dd9b5b935bc1.

**Evidence.** The row passed its screen (W3e witness 5.62e-3) and the landing battery SPH2AR5L1 with no kill; sixteen long-run rows healed (24 → 8
standing) and the plausibility test D2′ is met for the first time since R292.

**Effects.** The external slow mode of the temporary inflation-target shock is gone (R0 net foreign assets +0.08 at Q200, was +0.75); an appreciation
now raises imports; the MCE consumption response to a permanent commodity gain falls to 0.687, below the 0.72 ceiling. The baseline's demand scalar
grows (YUP −0.149), disclosed.

**Verdict.** Amendment 10's verdict stands; the D2′ item of Amendments 33–41 is closed.

## ✅ AMENDMENT 43 — 2026-10-25: THE EMPLOYMENT HAT COMPANION ON AN ESTIMATED OKUN MAP (ROW SP.DY1a); THE RECORD IS SPDY1AL1 (register §1.-1000..-1016)

**What changed.** The belief companion that forecasts the employment target's cyclical part reads an estimated Okun map on the unemployment gap (−0.874, t −6.87) in place of the reference's non-mining gap, which explains 5 % of the live forcing on history. Only the 15 minted hat loadings move; the joint model's equations and declarations are unchanged. Joint blob 0b94a2132b13.

**Evidence.** Tier 0 (SP.DY1, R333–R334), the row walls W-R211 (no sign flip) and W-S8 (no double count) PASS in the clone and live, the row screen PASS (W3e 5.59e-3), the batch landing battery SPDY1AL1 NO KILL (D0 8 standing, none new; D2 25/23/24 unchanged; D2′, D3, D5 PASS).

**Effects.** Unemployment per +100 bp +0.081 / +0.103 / +0.103 pp (R0/MCE/HY; was +0.046 / +0.10 / +0.06), still just below the class band; Okun 0.29 in R0; government-spending unemployment −0.36 / −0.32 / −0.36 (inside); the exchange-rate shock's unemployment +0.36 (FR-BDF +0.353). GDP and CPI responses unchanged. The rest of the dynamics programme (R333) closed by disclosure: long rates 43, the fiscal multiplier's shape 44, cost-push 45.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 44 — 2026-10-25: THE NON-FUEL IMPORT-PRICE STAR RE-BASED AT THE LAUNCH (ROW SP.LD2a); THE RECORD IS SPLD2AL1 (register §1.-1017..-1023)

**What changed.** The baseline (auspac_baseline.m, 'rebase') carries a constant add-factor on the non-fuel import-price law equal to minus its error correction times the launch-quarter gap to its star, as it already re-bases the value-added price and the real wage. The model, its estimates and its data histories are unchanged (joint blob 0b94a2132b13).

**Why.** The launch dive of the forecast of record (R331) was attributed (SP.LD2): on the data the non-fuel import price sits about 56 % below its trendless ported star, so at the launch its law error-corrected and imports and consumption fell; an earlier attribution to the import target constant was an instrument artefact (SP.IMPC).

**Evidence.** Row screen PASS (W3e 4.29e-3); the batch landing battery SPLD2AL1 NO KILL: D0 13 standing (none new; five MCE slow-mode siblings after the temporary inflation-target shock, healed at SPH2AR5L1, return as disclosed R96 family rows), D2 26 / 23 / 25 (+1 / 0 / +1), D2′ PASS, D3 PASS (one sign regained), D5 PASS.

**Effects.** YUP −0.060 (−0.148); the launch is mild (imports −1.2 / −2.2 %, consumption +0.0 / −0.7 %, GDP +0.3 / +0.1 % in the first two quarters). Shock responses move a little through the baseline's composition: permanent terms-of-trade GDP +0.70..+0.76 % (+0.76..+0.83), world-demand exports into their band.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 45 — 2026-10-26: FOUR MORE PRICE-LAW STARS RE-BASED AT THE LAUNCH (ROW SP.LD3a); THE RECORD IS SPLD3AL1 (register §1.-1024..-1026)

**What changed.** The baseline extends Amendment 44's launch rebase to the business-investment, dwelling, export and CPI-food price laws (fuel excluded: its launch quarter carries a real price spike the law should revert). Model, estimates and data histories unchanged (joint blob 0b94a2132b13).

**Evidence.** Row screen PASS (W3e 2.89e-3; R0 panel null); landing battery SPLD3AL1 NO KILL (D0 12 standing, none new; D2 26/23/25; D2′, D3, D5 PASS; two beyond-2× cells cleared).

**Effects.** The projection no longer opens with spurious deflator jumps (business investment +1.2 %/q for +4.5, dwellings +0.5 for −3.5, food +0.4 for −1.4); YUP −0.062; volumes ≤ 0.05 pp. The MCE slow capital mode after a temporary inflation-target shock is a little slower (non-mining capital −0.026 at Q200), disclosed under R322.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 46 — 2026-10-27: THE LAUNCH REAL EXCHANGE RATE HELD, DECAYING 0.92 A QUARTER (ROW SP.LD5a v2, R346/R347); THE RECORD IS SPLD5AL1 (register §1.-1030..-1035)

**What changed.** The baseline adds launch add-factors on the real-exchange-rate gap and the PPP leg, decaying at 0.92 a quarter, so the forecast no longer projects the A$ ≈ 17 % lower within six quarters (the RBA's unchanged-exchange-rate convention, with a ≈ 2-year half-life). A permanent hold (v1) was measured and not landed (new long-run failures). Model, estimates and data histories unchanged (joint blob 0b94a2132b13).

**Evidence.** Row screen PASS (W3e 2.96e-3; no new R0 LR row; YUP unchanged −0.0619); landing battery SPLD5AL1 NO KILL (D0 12 standing, none new; D2 25/23/24, the world-demand exports cell out in all three regimes; D2′, D3, D5 PASS); the eight landing examples WALLS PASS.

**Effects.** Export and non-fuel import launch inflation ≈ +1 %/q (was ≈ +4.5); exports dip ≈ 1 % and GDP ≈ 0.3 % in the projection's second quarter. Shock responses shrink slightly through the baseline's trade composition (monetary GDP 2–3 %; the 10 % appreciation's trade responses 8–16 %).

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 47 — 2026-10-27: THE NOMINAL EXCHANGE RATE AND SIX MORE HISTORIES ON ACTUAL DATA (SP.H5F-b, R348/R350; BATCH SP.D, R349); THE RECORD IS SPDL1 (register §1.-1036..-1044)

**What changed.** The nominal TWI and the foreign competitor price; mining capital (the ABS 5204 stock), the wage gap as its law defines it, non-market wages (public-sector WPI), core CPI and CPI rents (a new rent identity), housing turnover (ABS 6432), the commodity gap (its identity) — all on data; re-estimated coefficients follow (mining commodity elasticity 1.27 → 1.05; import-price coefficient 1.14 → 0.93). Two residuals and one identity added (joint 7081edc06668).

**Evidence.** Both rows screened (W3e TRUE — SP.H5F-b's October blocker cleared); SP.H5F-b failed its launch trigger and one knife-edge LR row and was landed by the principal's ruling R350 with both disclosed; SP.D met every bar; landing battery SPDL1 NO KILL; the eight landing examples WALLS PASS.

**Effects.** YUP −0.062 → −0.086; the forecast opens weaker (consumption ≈ −1.1 % by Q4 against the pre-row record); shock responses move ≤ 0.01–0.05 except the external arms (terms of trade GDP −0.03..−0.04; appreciation consumption trough smaller); the MCE slow capital mode smaller.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 48 — 2026-10-27: THE BELIEF STATES, THE SECTOR OUTPUT GAPS AND THE CAPITAL STOCKS ON ACTUAL DATA (BATCH SP.NK, R351–R353); THE RECORD IS SPNKL1 (register §1.-1042..-1048)

**What changed.** The twelve belief states carry their own gaps' data histories (history only; the insulated companion is unchanged); the sector output gaps carry the measured sector cycle (HP cycle of output less capacity), with two residuals (res_AU_QM_GAP, res_AU_NMKS) keeping the GDP adding-up exact; the business, dwellings and non-mining capital stocks equal the published ABS stocks at every June benchmark (the implied mining stock positive throughout); the hours-per-worker slope, t 1.93 on the re-anchored stocks, is calibrated at the data's point estimate 0.0913 (R353). Joint 1f2de8350493; 188 exogenous.

**Evidence.** Clone chain (R349 lean) pilot ALL PASS with every in-pilot control; screen PASS; landing battery SPNKL1 NO KILL; the eight landing examples WALLS PASS; Check SEC PASS.

**Effects.** YUP −0.086 → −0.084; the launch opens slightly higher (GDP +0.15..+0.17 %, consumption +0.03..+0.13 % over Q1–Q4); monetary responses move ≤ 0.002; the R0 permanent terms-of-trade GDP cell reaches 2.03 × its band edge and its policy-rate cell slips just below its band (both disclosed); the productivity arm's wage response rises slightly.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 49 — 2026-10-28: THE US-BLOCK UNIT BRIDGES REMOVED (ROW RV2.2, R354 PROVISIONAL); THE RECORD IS RV2AL2 (register §1.-1049..-1054)

**What changed.** Three inherited `/100` bridges on percent-to-percent couplings are removed (deep review E2/E3): the US Phillips curve and the US policy rule read the US output gap (percent) with no bridge, and the foreign competitor price level reads US trend inflation (%/q) into a percent level with no bridge; the history builders in `financial.m` and `mining.m` change identically. Joint 202c5f3f0ac1; dimensions unchanged (491 endogenous, 188 exogenous, 782 parameters). The batch's second row, RV2.3 (the business capital stock as the sum of its two stocks), was killed at RV2AL1 on one D0 row and reverted (§1.-1053).

**Evidence.** Row screen RV22 PASS (R0 panel null: 0 sign, 0 band, 0 moves over 208 cells; W3e true, its negative control fires); live blob = the clone's; landing battery RV2AL2 NO KILL (D0 the same 13 standing rows at their pins); the eight landing examples WALLS PASS; Check SEC PASS; sweep 42/42 after the hand acts.

**Effects.** YUP −0.0836615 → −0.0836618 (unchanged to six decimals); no class-table cell moves by more than 0.006 (the largest: the 10 % appreciation's exports, MCE −2.827 → −2.833); monetary GDP −0.277 / −0.332 / −0.349 (R0 / MCE / HY), unchanged to three decimals.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 50 — 2026-10-28: TWO UNREAD WAGE COEFFICIENTS LEAVE THE JOINT MODEL; REPORTING-ONLY OBJECTS MARKED (ROWS RV2.4 + RV2.6, R360 PROVISIONAL); THE RECORD IS RV2BL1 (register §1.-1055, §1.-1057)

**What changed.** `wages.m` no longer cherrypicks the wage block's difference law `AU_W_O` into the joint model, which already owns that left-hand side through the level identity `AU_WAGE_TARGET`; its two coefficients `au_w_o_drift` and `au_w_o_ar_L1`, read by no equation, leave the joint model. The rest is comments: REPORTING-ONLY notes on `AU_PI_W_M`, `AU_PI_AU_TRAD`, `AU_PI_IB` and `AU_NAIRU_REP`, a [superseded] note in `dwelling.mod`, the `prices.mod` placeholder `au_pq_hat_u` set to its compiled value, and two comment strings corrected. Joint 66a857736742; 491 endogenous, 188 exogenous, **780 parameters** (from 782).

**Evidence.** C1: the joint model equals RV2AL2's once comments and the two deleted names are removed (3018 code lines). Reduced screen RV26 PASS (pilot, recalibration, R0 panel null: max |change| 5e-5 over 208 cells, the record's rounding); live blob = the clone's; landing battery RV2BL1 NO KILL (D0 the same 13 standing rows at their pins; D2 24/23/23; D3 the same 6 standing); the eight landing examples WALLS PASS; Check SEC PASS; Check UP 0 OPEN after `--repin`; sweep 42/42 after the hand acts.

**Effects.** None on any published number: the class table is identical to RV2AL2's in every cell of all three regimes (the only differing line is the probe's own model stamp); YUP −0.0836618 unchanged; YUP_REF unchanged.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 51 — 2026-10-28: THE BUSINESS CAPITAL STOCK IS THE SUM OF ITS TWO STOCKS; THE DWELLING DEAD-END CHAIN IS DELETED; FULL MCE's DWELLING REAL RATES USE MODEL-CONSISTENT EXPECTED INFLATION (R364, R367, R370; THE PRINCIPAL'S RULINGS); THE RECORD IS RVEL2 (register §1.-1059, §1.-1060)

**What changed.** `supply.mod`: `AU_KB = AU_KB_NM + exp(AU_KM_L) + res_AU_KB` (row RV2.3, E8; the mining stock depreciates inside its own PIM). `dwelling.mod` and its estimator: `AU_UC_H_GAP`, `AU_DLN_IH_L1` and `AU_TAU_PROP_GAP` (with its shock and `au_rho_tau_prop`) and `au_c_eg_h` are deleted, with the four block-only loadings and every control that measured the retired law (R367; no joint equation read them). Full MCE only (`build_joint_mce.m`): the dwelling real rates deflate by `AU_PI_GAP`, the perfect-foresight expectation of the quarter's inflation, instead of the belief layer's (R370); the forward exogenous map names that regime's one legitimate drop (`pf_x_drop.m`). Joint e473b01992e9; 488 endogenous (416 declared), 186 exogenous, **778 parameters**. R366 (the forward 10-year's neutral-rate leg) was in the batch as first run and killed it (below); it is re-landed separately under R372.

**Evidence.** Row screen RVE PASS (R0 panel 0 sign, 1 band in, 3 moves; W3e true with the R287 truncation control firing); C1 the exact declaration sets of the prereg; live blob = the clone's; RVEL1 KILL at D5 (the HY exhibit's compile invariant counted 76 lead auxiliaries against its typed 38 — R366's second lead chain; the run void, nothing adjudicated), R366 reverted, `apply_RVE.py --no-r365 --no-r366` reproduces the live tree byte-for-byte; landing battery **RVEL2 NO KILL** (D0 16 standing, no new failure: R364's pre-pinned row R0 AU_W_G_GAP −0.0502 and two R96-family siblings; D1, D2′, D3, D5 PASS; D2 25/23/23); the eight landing examples WALLS PASS; Check SEC PASS; Check UP 0 OPEN; coverage ratchet re-based 152 → 150 by R367.

**Effects.** YUP −0.0836618 → −0.0862001. Monetary GDP −0.277 / −0.336 / −0.349 (R0 / MCE / HY; MCE was −0.332). The largest class-table move is R370's: MCE dwellings +0.36 → +0.82 % on the 10 % appreciation and −0.78 → −0.85 % on +100 bp, both inside. One cell enters its band: R0's long-run policy rate on the permanent commodity-price rise, +0.114 → +0.121 pp (band ≥ 0.12). No cell leaves one.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 52 — 2026-10-28: THE FORWARD UIP PV HAS ITS OWN FIXED-POINT TERMINAL AND THE FORWARD 10-YEAR CARRIES THE NEUTRAL RATE (RV1.3 UNDER R365 + R371; R366 UNDER R372; THE PRINCIPAL'S RULINGS); THE RECORD IS RVEL3 (register §1.-1061, §1.-1062)

**What changed.** Forward regimes only; the R0 model is byte-identical (joint e473b01992e9, 488/416/186/778). `pf_solve_auspac.m`: the unanchored forward UIP PV's terminal is its own fixed point, AU_PV_I_UIP(T+1) = AU_I_GAP − (AU_I_US − AU_IBAR_US) at T, iterated with the other terminals (it was pinned at 0). `pf_gates_auspac.m`: W3E-R's negative control is a planted terminal wedge (the old 0 pin in the T* permanent solve) that must fire at the wall's own bar 1e-2 (R371); the T*−60 truncation control is reported. `build_joint_mce.m`: Form A (MCE and HY) gains (1/40)·Σ(AU_IBAR(+h) − au_iss_dom), the model-consistent counterpart of R0's unit-loading belief leg. `hyb_monetary_irf.m`: the compile invariant reads the expected lead-auxiliary count from the generated file (R372).

**Evidence.** Row screen RVE2 PASS (R0 panel 0/0/0 over 208 cells; C1 R0 joint byte-identical; W3E-R witness 1.75e-5 against 1e-2, the planted control 1.56e-2 FIRES; Check MF PASS) after a first screen aborted on an apply defect (a quote in a report string; no measurement; Addendum A); landing battery **RVEL3 NO KILL** (D0 the same 16 standing rows, no new failure; D1, D2′, D3, D5 PASS; D2 25/23/23 unchanged; the HY invariant 76 = 76 READ, its negative control rejects 38); the eight landing examples WALLS PASS; Check SEC PASS.

**Effects.** No class-table cell changes class; the largest move is 0.006 (the permanent commodity rise's MCE real exchange rate −2.445 → −2.451). The forward solves are about 145× less horizon-dependent (W3E-R witness 2.54e-3 → 1.75e-5). A +100 bp neutral-rate impulse now moves the MCE 10-year +0.72 pp on impact (was −0.003; R0 +1.00), the 40-quarter expected average of the decaying neutral-rate path.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 53 — 2026-10-28: THE A$ COMMODITY PRICE IS PRICED AT THE TOTAL REAL EXCHANGE RATE AND THE MINING COMPANION IS RE-MINTED IN A$ (R368, R369; THE PRINCIPAL'S RULINGS); THE RECORD IS RVFL1 (register §1.-1059, §1.-1063)

**What changed.** `simulation/identities/model.inc`: AU_PCOM_AUD_L = AU_PCOM_L + (AU_S_GAP + AU_S_BAR)/100 + AU_XUSD_W (R368; it read AU_S_GAP only, so the equilibrium rate never reached the A$ price), the cross-rate wedge AU_XUSD_W rebuilt in `financial.m` net of AU_S_BAR, so AU_PCOM_AUD_EQ and AU_PCOM_AUD_BAR stop counting AU_S_BAR twice on history. `mining.mod`: the mining belief companion carries AU_S_GAP as a member and its target law reads the A$ price (R369), minting one new loading, `h_pac_mining_var_AU_S_GAP_lag_1`. Joint e8eeaa56ced8; 488 endogenous (416 declared), 186 exogenous, **779 parameters**.

**Evidence.** Two screen attempts stopped on instrument or apply defects before measuring (Addenda A, B: a mining.m control asserting the old law's text; the launch instrument called without Dynare); row screen RVF PASS (PF gates ALL WALLS PASS, the planted control 1.96e-2 FIRES; C1 adds exactly the one loading); the launch trigger PASS (YUP −0.086200 → −0.086209; GDP +0.03..+0.11 % and consumption ±0.002 % at Q1–Q4; mining investment +1.6..+5.4 %); live blob = the clone's; landing battery **RVFL1 NO KILL** (D0 14 standing, no new failure — two rows healed, R0 AU_W_G_GAP and HY eps_g AU_G; SPH5L1's NFA rows do not return; D1, D2′, D3, D5 PASS; D2 25/23/24); eight landing examples WALLS PASS; Check SEC PASS.

**Effects.** On the permanent +10 % commodity rise GDP +0.47..+0.52 % (was +0.62..+0.70; R0 now 1.48× the band edge, was 1.99×), business investment +1.79 % in R0 (was +2.27), consumption +0.48 / +0.52 (R0, HY / MCE; under D2′'s 0.72); year-ended CPI enters its band in R0 and HY; R0's long-run policy rate leaves its band (+0.121 → +0.082 pp, band ≥ 0.12). On the 10 % appreciation business investment −0.88 % (was −1.10). Other arms move less than 0.09.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 54 — 2026-10-29: THE CONSUMPTION TARGET READS INCOME TAX IN THE CURRENT QUARTER (R373, THE PRINCIPAL'S RULING); THE RECORD IS RVGL1 (register §1.-1066, §1.-1067)

**What changed.** `consumption.mod`: the live target's income-tax (PAYG) leg reads the gap at t, as the belief target does, closing seam G23; wealth stays at t−1 (a stock, end of period). `consumption.m`: the present-value loading is taken from τ_t, au_c_pvtax = au_c_tw_tau = −0.70 × (1−β_c)/(1−β_cρ) = −0.133255 (was −0.103426 from τ_(t−1)). Joint 3915c7383beb; dimensions unchanged (488/416/186/779).

**Evidence.** Row screen RVG PASS; C1 no declaration change; launch trigger PASS (YUP −0.086209 → −0.086673; consumption +0.004..+0.028 % and GDP +0.002..+0.009 % at Q1–Q4); landing battery **RVGL1 NO KILL** (D0 the same 14 standing rows; D1, D2′, D3, D5 PASS; D2 25/23/24 unchanged); the eight landing examples WALLS PASS; Check SEC PASS.

**Effects.** A +1 pp income-tax rise: consumption −0.005 % at Q2 and −0.090 % at Q3 (was +0.009 % at Q2 and −0.079 % at Q3 — the Q2 rise was the timing mismatch). The class table moves by at most 0.003 (MCE consumption on government spending); no cell changes class.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 55 — 2026-10-30: FIVE ROWS LANDED WITHOUT A BATTERY ARE BATTERY-MEASURED, WITH THE RULE RE-CALIBRATED SO ITS LONG-RUN INFLATION RESPONSE STAYS ABOVE ONE (R384, R385); THE RECORD IS RVXL3 (register §1.-1083..-1088)

**What changed.** `policy.m` (R384): the rule's smoothing is CALIBRATED at 0.92 (the estimate 0.9615 overridden) and the inflation coefficient is RE-DERIVED, pi_r = 0.041623 × (1−0.92)/(1−0.9615) = 0.086481, so the long-run inflation response pi_r/(1−ρ) stays the estimate's 1.081. The slack coefficient −0.0273 is unchanged. R384 supersedes R376 (smoothing 0.85 ALONE, long-run response 0.28). It lands together with the four rows landed earlier without a battery: R375 (the hours target reads the output gap at t), R379 (the hours momentum 0.40), and R380/R381 (the consumption output-gap leg 0.08, the true HFCE deflator). `check_lr_neutrality.py` (R385): LR4/eps_pibar_perm/MCE/AU_K joins the R143 slow-capital family, which passes at T = 300. Joint 0b951ee2b478; dimensions 488/416/186/781.

**Evidence.**
- RVXL1 (R376 in place) was KILLED at D5 on PF wall W3e; the bisection isolated R376.
- R384's row screen: W3e TRUE.
- RVXL2 was KILLED at D0 on the one slow MCE capital row, ruled into the family by R385.
- **RVXL3 NO KILL** (forced re-battery, identity key equal to RVXL2's):
  - D0: 8 standing rows, no new failure, 9 healed;
  - D1, D2′, D3 and D5 PASS;
  - D2 INSIDE 21/20/20, down 4/3/4.
- The eight landing examples: WALLS PASS. Check SEC PASS.
- Comparator sentinel: every family moves against the RVGL1 record, as expected for a rule change.

**Effects** (+100 bp, R0 / MCE / HY):
- GDP −0.27 / −0.25 / −0.28 %;
- consumption −0.27 / −0.30 / −0.27 %, at Q14–16;
- CPI year-ended −0.10 pp;
- 10-year +0.21 / +0.27 / +0.28 pp;
- real exchange rate −0.50 / −0.57 / −0.60 %.

The MCE consumption cell and the HY 10-year cell sit just outside their class bands. These are comparators, and they are disclosed.

**Verdict.** Amendment 10's verdict stands.

## ✅ AMENDMENT 56 — 2026-11-01: THE TWO NOMINAL GDP SIDES NO LONGER PART UNDER A SHOCK (ROW IOC2, R397); THE RECORD IS IOCL1 (register §1.-1102)

**What changed.** Nominal market value added is the residual of nominal GDP, as real market value added already was of real GDP. The nominal discrepancy share `AU_SDN_S` is exogenous: data on history, a no-shock fixed point on the projection. A market margin `AU_MARGIN_NM` takes the gap between the value-added price and the expenditure deflators. Two variables and one exogenous series are added; no parameter changes.

**Evidence.**
- Row screen PASS, W3e TRUE on the standing bar; launch YUP within 2e-8 of the record's.
- **IOCL1 NO KILL:**
  - D0: 7 standing rows, no new failure, 1 healed;
  - D1, D2′, D3 and D5 PASS;
  - D2 INSIDE 21/20/20, unchanged.
- The eight landing examples: WALLS PASS. Check SEC and Check IOA PASS.
- Comparator sentinel: 663 of 768 cells differ, the largest 0.0034 pp, inside the size Tier 0 stated. The class table's largest move is 0.0039 pp (eps_tot_perm consumption).

**Effects.** The discrepancy share holds to 1e-10 pp on every arm. The margin's RMS over 40 quarters is 0.03-0.05 % of market value added on demand shocks and at most 0.39 % (eps_s). IRFs move in the third or fourth decimal.

**Limits, disclosed (26).** The share path holds at the launch and model of record only. Real GDP's market residual is an exact account with named terms: the farm and dwelling rows are not closed and the import weights are not re-based.

**Owed.** A T3 close.

**Verdict.** Amendment 10's verdict stands.

## Amendment 57 (2026-11-01): row PT1, the deflator laws read the target path (§1.-1106, R398)

**What changed.** The six deflator laws for non-energy and energy imports, business and dwelling investment, exports and government consumption read the target path (`au_piss_au + AU_PITAR_DEV`) in the leg that read the perceived trend `AU_PIBAR`; their history laws likewise. Dimensions unchanged. Record blob c4a538696e9d, battery PTL1.

**Battery.** PTL1 NO KILL: D0 OPEN with 1 standing row and no new failure, 6 pinned rows healed; D1, D2', D3, D4, D5 PASS; D2 21/20/20 unchanged. 8 landing examples WALLS PASS; Checks SEC and IOA PASS.

**Effects.** On the belief arm eps_pibar_au imports rise with GDP and the GDP peak falls (R0 +0.48 → +0.28, MCE +0.78 → +0.56, HY +0.57 → +0.38). On a 10 % appreciation imports move up to 0.11 % and the price level 0.05 %, read as the row's own channel. Other arms' cells stay below 0.05 pp.

**Limits, disclosed (26).** Peak R0 CPI inflation on the belief arm flips sign (year-ended +0.15 → −0.05). The history does not choose between belief and target, and the reading is post hoc. Consumer-price components still read the belief. The government deflator ends +0.27 above VA on a permanent target rise.

**Owed.** A T3 close, for this row and row IOC2.

**Verdict.** Amendment 10's verdict stands.

## Amendment 58 (2026-11-02): row WT, the wage anchor, the wage gap and the rule read the target path (§1.-1111, R401)

**What changed.** The wage's anchor leg reads `au_pi_ss + AU_PITAR_DEV` in place of `AU_PIBAR`. `AU_PIW_GAP` nets the target path, on history too. A new identity `AU_PI_GAP_TAR` is read by the policy rule alone, whose inflation coefficient re-derives to 0.0815 and long-run response to 1.02; `AU_PI_GAP` stays for its other readers. 491 endogenous, 419 declared, 187 exogenous, 781 parameters. Record blob 1ba018de13bb, battery WTL1.

**Battery.** WTL1 NO KILL at the close tier: D0 OPEN with 1 standing row and no new failure; D1, D2', D3, D4, D5 PASS; D2 21/20/20 unchanged; D3 7 standing (4 before), three of them lobe changes, one with R50's adjudication owed. All 18 examples WALLS PASS; Checks SCN, SEC and IOA PASS; comparator 38 reports, 0 failed, 0 EMPTY.

**Effects.** The belief arm eps_pibar_au is nearly inert: GDP peak R0 +0.28 → +0.04, MCE +0.56 → +0.14, HY +0.38 → +0.04. On a permanent target rise GDP peaks +0.16 / +0.08 / +0.20 (R0/MCE/HY). R75 converging rows fall 73 → 53. Other arms stay below 0.05 pp except `fx_10pct_8q_ruleoff`, 21 cells up to 0.16, read as the row's own channel.

**Limits, disclosed (26, 33).** The model cannot speak to de-anchoring. The rule's long-run response is 1.02, and the data cannot tell it from one. A target rise jumps the wage at once in R0 and HY. The history does not choose between belief and target.

**T3 close.** Discharged for rows IOC2, PT1 and WT.

**Verdict.** Amendment 10's verdict stands.

## Amendment 59 (2026-11-02): row DV, nominal dwelling value added stands on the target path (§1.-1114, R403)

**What changed.** `AU_VN_DW` no longer reads the belief level `AU_P_STAR_L`; `AU_PADJ_DW` carries that read on history, which does not change, and holds at launch. 491 endogenous, 419 declared, 187 exogenous, 781 parameters. Record blob 43d1771b820a, battery DVL1.

**Battery.** DVL1 NO KILL at the landing tier: D0 OPEN with 1 standing row and no new failure; D1, D2', D3, D4, D5 PASS; D2 21/20/20 unchanged; D3 7 standing. All 8 landing examples WALLS PASS; Checks SEC, IOA and RC PASS. Sentinel: none of 768 cells above 0.05 pp, largest 0.00037.

**Effects.** Market margin RMS on the belief arm 0.49 → 0.10 %, on a permanent target rise 0.35 → 0.12 %. Largest class-table move 0.0085, consumption on the near-inert belief arm. No-shock real paths do not move.

**Limits, disclosed (26).** No-shock dwelling value added is lower by 1.1 % at Q80 and the discrepancy share higher by up to 0.08 pp of nominal GDP. Tier 0's margin bar of 0.10 is missed by 0.004 and was not moved.

**Owed.** A T3 close.

**Verdict.** Amendment 10's verdict stands.

## Amendment 60 (2026-11-03): rows FW and CT, landed with W3e open by ruling (§1.-1119, §1.-1120, R404)

**What changed.** The consumption target reads actual real after-tax income, with an income-only PV and the trading-gain terms off. The fuel weight in AU_PI_M is the ABS import share, 0.0789. 491 endogenous, 189 exogenous, 783 parameters. Record blob c755990683c6, battery CTL1.

**Battery.** As run, KILL D5 on W3e. D0, D1, D3, D4 PASS; D2 19/21/19; D2' NOT MET, MCE consumption on eps_tot_perm 3.04× the far edge. W3e is pinned open by R404 with its bar unchanged, so the PF gates token reads VOID. Checks SEC, IOA, RC PASS.

**Effects.** Fuel consumption −0.045 → −0.056 %. Monetary consumption R0 / MCE / HY −0.264 / −0.301 / −0.270 → −0.302 / −0.392 / −0.322, with the R0 trough at Q25. Consumption on eps_tot_perm +0.490 / +0.616 / +0.487 → +0.136 / +0.729 / +0.122.

**Limits, disclosed (11, 12, 49).** The consumption tail past about Q100 is not settled. Row FW's launch bar 4 is missed and accepted.

**Owed.** A T3 close for rows DV, FW and CT, with the examples, comparator and paper.

**Verdict.** This declaration does not cover W3e on this record. It stays open until a row closes it or the principal rules again.

## Amendment 61 (2026-11-03): row NW, household wealth as ECB-BASE net worth (§1.-1123, §1.-1124, R405)

**What changed.** The consumption target's wealth leg is residential land and dwellings plus financial assets less liabilities (ABS 5232 Table 35) over disposable income, its law the share identity at ABS shares 0.6887 / 0.5129 / 0.2016 with housing over nominal income, no smoother; weight 0.100 (not identified, t 0.74). One new parameter, au_kappa_nwy (784). Record blob 0cc9c7a598a0, battery NWL1.

**Battery.** NO KILL: D0 PASS (every LR wall in every regime), D1, D2', D3, D4, D5 PASS; D2 20/21/19. W3e still fails (rho1 0.99791, rho2 0.99183 against 0.99288) and stays pinned open by R404, its bar unchanged; the PF gates token reads VOID. Checks SEC, IOA, RC PASS.

**Effects.** Monetary consumption R0 / MCE / HY −0.302 / −0.392 / −0.322 → −0.292 / −0.365 / −0.306, the R0 trough Q25 → Q19, half-recovery Q63 → Q51. Consumption on eps_tot_perm +0.136 / +0.729 / +0.122 → +0.091 / +0.658 / +0.082 (D2' met).

**Limits, disclosed (11, 12, 49, 50).** The consumption tail sits in the calibrated financial-wealth law; neither its level form nor ECB-MC's change form is identified on Australian data. The tail past about Q100 is not settled.

**Owed.** As Amendment 60: a T3 close for rows DV, FW, CT and NW, with the examples, comparator and paper.

**Verdict.** This declaration does not cover W3e on this record.

## Amendment 62 (2026-11-03): row FWV, financial wealth revalued on yield changes (§1.-1125, §1.-1126, R406)

**What changed.** The financial-wealth law revalues on CHANGES of the cost-of-equity gap (−0.23128) and the 10-year gap (−0.08938), the ECB-MC form (DE_HH_FWN). The level leg on the short-rate gap (−0.675) is set to zero. The loadings are calibrated from ABS 5232 T35 and APRA shares at perpetuity durations; the form is not identified on Australian data. Two new parameters (786). Record blob 668810a0e826, battery FWVL1.

**Battery.** NO KILL.
- D0 OPEN on one R96-family row, MCE eps_g/AU_G at 1.07× its tolerance, disclosed and pinned.
- D1, D2', D3 and D4 PASS; D2 20/21/19.
- D5 PASS with W3e pinned open by R404. Both roots now fail (0.99978 / 0.99394 against 0.99288), with smaller envelopes than NWL1's, and the PF gates token reads VOID.
- Checks SEC, IOA and RC PASS.

**Effects.** Monetary consumption R0 / MCE / HY −0.292 / −0.365 / −0.306 → −0.292 / −0.345 / −0.317, troughs earlier (R0 Q19 → Q13), R0 half-recovery Q51 → Q38. Consumption on eps_tot_perm +0.091 / +0.658 / +0.082 → +0.096 / +0.681 / +0.085 (D2' met).

**Limits, disclosed (11, 12, 50).** A calibration with an assumed equity premium. No-shock consumption moves −0.15 % at Q20 as the baseline's yield path revalues wealth.

**Programme MC (§1.-1127).** No model change: all four ECB-MC Tier 0s failed their pre-set bars.

**Owed.** As Amendment 61, with row FWV added to the T3 close.

**Verdict.** This declaration does not cover W3e on this record.

## Amendment 63 (2026-11-05): row RX1, an RBA-type real exchange rate (§1.-1131..-1133, R409–R411)
**The record.** Joint blob 430466c6a0cb on landing battery RXL2 (landing tier, key 7458ec6f).

**What changed.**
- The exchange-rate gap's history is the F15 real TWI net of the commodity equilibrium `AU_S_BAR`.
- The gap law is the RBA error-correction model (Hambur et al. 2015; Chapman et al. 2018). The speed is 0.225/q (ρ 0.775, ruled R273). The equilibrium elasticity is 0.214 (ruled). The momentum term is estimated at +0.2075 (Newey–West t 2.83).
- The nominal rate follows the total real rate plus the inflation differential. The model has one real exchange rate, and `lambda_ppp` is retired.
- The W3E-R planted control carries a second plant (R410). No bar moved.

**The battery.**
- D0 PASS in every regime: the record's pinned MCE row healed.
- D1, D2′, D4 (disclosed, anticipation PASS) and D5 PASS. D5: W3e is the standing miss; the control FIRES.
- D2: inside counts 20/21/19 → 16/19/18, with two new beyond-2× cells (MCE eps_s policy rate and unemployment), re-pinned.
- **D3: one cell STANDING by ruling R411:** MCE eps_tot_perm/dwelling_investment_pct, a two-lobed response whose early rise (+0.069 % at Q3) now exceeds its later fall (record −0.092 % at Q10). R0 and HY keep the sign.
- After the re-pin the scoreboard's exit condition is MET.
- Checks SEC, IOA and RC PASS.

**Effects (R0).**
- The FR-BDF 2026 exchange-rate arm reverts: GDP −0.26 % at Q40 against −1.40.
- The own exchange-rate shock is larger: GDP −1.56 against −1.18.
- Monetary: GDP −0.32 against −0.28, consumption −0.302 (just outside the class band), CPI y/y −0.138 (inside the RBA band).
- Cost-push exports and imports change sign.

**Limits, disclosed (3, 11, 12, 14, 18, 47, 51).**
- The ruled speed 0.775 is faster than every estimate on Australian data: 0.947 on the new gap, BIS PPP 0.89–0.92.
- The no-shock path carries the launch wedge between the price-deflated real rate and F15: the nominal rate ends 6.7 % stronger by Q200, exports −3.3 % and GDP −1.3 %.

**Owed.** The T3 close (the PHASE examples, the full comparator re-run and the Glance page, the comparator's held-gap arms re-derived for momentum), and the paper prose.

**Verdict.** This declaration covers RX1 with the one D3 row standing; it does not cover W3e on this record.

## Amendment 64 (2026-11-05): row FS3, farm exports and farm inventories (§1.-1134..-1137, R412–R414)
**The record.** Joint blob 4b78d43274ee on landing battery FSL1 (landing tier, key 834d9c6e).

**What changed.**
- Farm exports are the IO-consistent unprocessed bundle (ABS BOP cereals, wool, live animals, fruit and vegetables, oil-seeds, textile fibres), seasonally adjusted by AUSPAC, with their own host: a growth-neutral error-correction on farm output. The long-run elasticity is imposed at 1 (the free estimate is 1.51). The speeds are estimated: impact 0.3751 (t 4.12), error-correction 0.1018 a quarter (t 2.66).
- The non-resource export host loses its farm leg. Its exchange-rate and world-demand elasticities apply to the non-farm slice only.
- Farm inventories are the ABS series on history and exogenous in scenarios (`AU_IV_FARM` in `AU_IV_L`). The data show no stock response to farm output (first-year share −0.008), so the gap-share rule `AU_IV_AG` is retired with the farm capacity leg.

**The battery.**
- D0 PASS in every regime (993 rows, 0 failing). D1, D2′, D3 (8 standing, unchanged) and D5 PASS. D4 disclosed, anticipation PASS. W3e is the standing miss; the control FIRES.
- D2 inside counts 16/19/18 → 18/18/19. MCE −1 is eps_i imports, 0.0007 past the band edge.
- The scoreboard's exit condition is MET. Checks SEC, IOA and RC PASS.

**Effects (R0).**
- Monetary 25 bp: GDP −0.316 against −0.325; consumption −0.298, now inside the class band; exports −0.234 against −0.269.
- 10 % appreciation: exports −3.19 against −3.62, GDP −1.44 against −1.56.
- A farm supply shock reaches GDP through farm exports: first-year delivery 0.65 against 0.28.

**Limits, disclosed (12, 52).**
- The launch path moves by up to 0.16 % in GDP and 0.65 % in total exports (the new farm histories).
- θ = 1 is imposed against a free 1.51. The farm seasonal filter is not X-13.

**Owed.** The T3 close (with RX1's), the paper prose for the farm block, and the principal's confirmation of the provisional P8 reading (the screen stopped on the standing W3e).

**Verdict.** This declaration covers FS3 on top of RX1; it does not cover W3e on this record.

## Amendment 65 (2026-11-06): programme IS batch A, the industry layer's accounting (§1.-1138..-1140, R415)
**The record.** Joint blob fb811527c9e7 on landing battery ISL1 (landing tier, key ca248516).

**What changed.**
- IS1: sector price indices are re-based to the ABS reference year, found from the data (2023-24, the year the ABS expenditure deflators average 100). Sector nominal value added now equals ABS current-price value added on history to 9.4e-4; the record was off by up to 20 % (farm), 12 % (mining).
- IS2: each demand leg's non-market content is the IO bridge content converted to purchasers' prices leg by leg. The reference's closure scalar s_n = 1.2709, which lifted every non-government leg 27 % against government, is retired.
- IS3: the market demand gap state reads non-resource non-farm exports (launch share 0.099) and no longer the mining inventory change.
- IS4: the non-market gap law is estimated (persistence 0.136, market-gap loading −0.257, t −2.91 against the reference's +0.12), adopted by a rule fixed before the estimate.
- IS5: disclosure 52 states the FS3 farm leak (other sectors −0.82 per $ of farm VA at Q1), and Check SEC S6 ratchets it.

**The battery.**
- D0 PASS in every regime (993 rows, 0 failing). D1, D2′, D3 (9 standing: FSL1's 8 and one R50 lobe crossing, MCE eps_eff_bar CPI, adjudication owed) and D5 PASS. D4 disclosed, anticipation PASS. W3e is the standing miss (ρ1 0.99433 against 0.99328); the control FIRES.
- D2 inside counts 18/18/19 → 18/19/19 (MCE eps_i imports into the band).
- The scoreboard's exit condition is MET. Checks SEC, IOA and RC PASS.

**Effects.** Small: class-table cells move by at most 0.032. Monetary GDP −0.315 against −0.316 (R0); fiscal CPI +0.28 pp against +0.29; the mining nominal share on a permanent terms-of-trade rise +1.26 pp against +1.49.

**Limits, disclosed (3, 52, 53).**
- The launch path moves by up to 0.07 % in GDP and 0.13 % in consumption.
- The market-gap state still disagrees in sign with the output gap at some horizons (R355's design, unchanged).
- The estimated market-gap loading is not significant against zero (t −1.98).
- The AU_QN_G_L history still uses the reference's content (no reader; Check H OPEN; fixed in batch B).

**Owed.** Batch B (the review's other medium findings); the T3 close (with RX1's and FS3's); the paper prose; the principal's confirmation of the provisional P6 reading (the screen stopped on the standing W3e).

**Verdict.** This declaration covers programme IS batch A on top of FS3 and RX1; it does not cover W3e on this record.

## Amendment 66 (2026-11-06): programme IS batch B, the export leg of the import-demand index and the government non-market history (§1.-1141)
**The record.** Joint blob d5a09b6f73c9 on landing battery ISBL1 (landing tier, key 58df58fe).

**What changed.**
- IS6: the AU_QN_G_L history is built with the joint's IO content (0.0151, was the reference's 0.0192). It satisfies its law to 2e-19 (Check H; was 6.4e-05, pinned OPEN at ISL1, now removed).
- IS8: the import-demand index weights resource, non-resource non-farm and farm exports at the IO bridge's within-leg value shares and import contents (0.0429, 0.0825, 0.0062; the leg total 0.1316 is kept). Per dollar against the old blend, resource exports carry 0.63× the import content, farm 1.17×, non-resource non-farm 1.41×.
- Not landed: IS7 (the consumption tax split at the rent line) failed its clone Tier 0 (P1) and was bisected out; its bar ruling is the principal's. M8 was measured and closed (no double count).

**The battery.**
- D0 PASS in every regime (993 rows, 0 failing). D1, D3 and D5 PASS. D4 disclosed, anticipation PASS.
- D3: 8 standing; the R50 lobe crossing owed at Amendment 65 (MCE eps_eff_bar CPI) is regained.
- D2 inside counts 18/19/19 → 20/20/20 (eps_s GDP and imports into their bands).
- D2′ NOT MET: MCE consumption on a permanent commodity-price rise +0.76 % is inside its one-sided band (≥ 0.24) but 3.18× its edge. Disclosed (54), not tuned.
- The scoreboard: NO KILL, NOTHING OPEN. W3e is the standing miss (ρ1 0.99664 against 0.99433 at ISL1, bar 0.99288); the control FIRES. Checks SEC, IOA, RC and H PASS.

**Effects.** On a 10 % appreciation imports rise about 0.27 pp less and GDP falls about 0.12 pp less, in every regime. Consumption on a permanent commodity-price rise is +0.14 % (R0, was +0.11) and +0.76 % (MCE, was +0.69). Monetary GDP −0.308 (R0) against −0.315. Everything else moves by at most 0.06.

**Limits, disclosed (54).**
- The GDP launch path moves by 0.080 % (above the 0.05 % prediction, below the 0.10 % kill).
- The consumption leg's rent split, the leg shares and an energy sub-split are not done.
- D2′ NOT MET on one MCE cell.
- W3e has widened on three successive landings.

**Owed.** The IS7 P1 bar ruling; the W3e readings; the M9, M2, M3 and M6 designs (`research/model_build/programmes/industry_setup_2026-11-06/DESIGNS_FOR_PRINCIPAL.md`); the T3 close; the paper prose.

**Verdict.** This declaration covers programme IS batch B on top of batch A, FS3 and RX1; it does not cover W3e or D2′ on this record.

## Amendment 67 (2026-11-06): programme IS batch C, consumption's product-tax content and the sector relative prices (ruling R416, §1.-1142/-1143)
**The record.** Joint blob 731dce52158c on landing battery ISCL1 (landing tier, key befb730a).

**What changed.**
- IS7: taxes less subsidies on products read consumption at two rates split at the rent line (non-rent 0.0963, rent 0.0194; spend-weighted they rebuild the retired blend 0.0807). The IO bridge's non-market contents use each leg's own rate. The 1993Q1 rent share is carried back from 1993Q2. R416 admitted AU_GDPI_N to P1 as the identity consequence of AU_TLS_N. The model has 788 parameters (au_tlsp_c retired, two added).
- M2c: a false comment in build_dbase.m is corrected. Agriculture is inside market capital and AU_IB_NM but not inside market value added or hours; this is disclosed (55), and M2a is batch D.
- M3b: Check RP ratchets the dwelling, non-market and mining prices against the market price, as full levels, on every long-run arm and regime (144 rows).
- Not landed: M6 (the market deflator interpolated on the domestic final demand deflator) was killed at its clone seam (no-shock GDP 0.18 % against the 0.10 % kill) and bisected out; its redesign is the principal's.

**The battery.**
- D0 PASS in every regime (993 rows, 0 failing). D1, D3 (8 standing) and D5 PASS. D4 disclosed, anticipation PASS.
- D2 inside counts 20/20/20, unchanged.
- D2′ NOT MET on the standing MCE cell: consumption on a permanent commodity-price rise +0.760 %, 3.17× its one-sided edge. Disclosed (54, 55), not tuned.
- The scoreboard: NO KILL, NOTHING OPEN. W3e is the standing miss (ρ1 0.99658 against 0.99664 at ISBL1, bar 0.99288). RC and H PASS.

**Effects.** The class-table cells move by at most 0.002 and the no-shock GDP path by 0.004 %. Check RP's readings: a permanent +1 pp inflation target leaves dwellings' relative price +0.46 % in R0 and HY and −0.17 % in MCE (no level anchor; M3a is batch D), and non-market's +0.27 / −0.14. Hours and efficiency shifts raise non-market's by 0.54 % (Baumol, R110). A permanent terms-of-trade gain raises mining's by about 9 %.

**Limits, disclosed (55).**
- Nominal consumption is split by the real rent share.
- The quarterly sector deflators keep the GDP IPD's commodity loading (M6 not landed).
- Agriculture stays inside market capital and AU_IB_NM.
- D2′ NOT MET on one MCE cell.
- W3e is still open.

**Owed.** Batch D (M9a, M2a, M3a); the W3e readings; the M6 redesign; the T3 close; the paper prose.

**Verdict.** This declaration covers programme IS batch C on top of batches A and B, FS3 and RX1. It does not cover W3e or D2′ on this record.

## Amendment 68 (2026-11-07): programme IS batch D, the mining value-added price on the real A$ commodity price (ruling R416, §1.-1144)
**The record.** Joint blob 55e9c89c230d on landing battery ISDL1 (landing tier, key e942daf1). The scoreboard reads EXIT CONDITION MET (D0–D5 PASS).

**What changed.**
- M9(a): the mining VA price reads the real A$ commodity price plus domestic cyclical inflation, in place of the real US$ index at the nominal exchange rate. Its commodity elasticity is re-estimated on that regressor (FY slope 1.245; long-run multiplier 1.38, was 1.17).
- The model compiles to 505 endogenous variables (85 auxiliaries, +3 from the new lags).
- Not landed: M3(a) (the dwelling-price error correction is not identified in the data) and M2(a) (four specification choices). Both are with the principal.

**The battery.**
- D0, D1, D3 (8 standing) and D5 PASS; D4 disclosed, anticipation PASS.
- D2 20/20/20.
- **D2′ MET:** MCE consumption on a permanent commodity rise is +0.62 % (was +0.76, flagged on the two records before).
- W3e is the standing miss (ρ1 0.99730, bar 0.99288).

**Effects.** A foreign price-level rise no longer lowers the mining price (−4.1 % → −0.02 %). On a permanent commodity rise, mining's relative price is +10.6 % in the long run (was 9.0). The class-table cells move only on that arm (MCE consumption −0.14, imports −0.09, GDP −0.03); everything else moves by at most 0.012.

**Limits, disclosed (56).**
- The oil and fuel conversions keep the same seam, so the foreign price-level shock keeps a small permanent real effect (GDP −0.04 %).
- The quarterly fit is worse.
- The no-shock mining price level is +4.8 pp.
- W3e is still open.

**Verdict.** This declaration covers programme IS batches A–D on top of FS3 and RX1. It does not cover W3e on this record.

## Amendment 69 (2026-11-07): programme IS batch E on the LIGHT battery — M6(a), M9b, M2(a); M3(a) disclosed (rulings R418, §1.-1146/-1147)

**What changed.**
- M9b: the oil and fuel A$ prices read the real A$ rate, as mining does since M9(a). A foreign price-level rise is now exactly neutral (GDP and consumption +0.0000 % at Q200).
- M6(a): the market deflator is interpolated within each published year on the domestic final demand deflator; the extrapolated quarters keep the record's values.
- M2(a): farm investment leaves the non-mining business investment host and its capital stock; it is exogenous at trend, stays in total investment and GDP, and a farm capital stock keeps farm capital in potential output.

**Evidence: the light battery (R418).** ISEL1 and ISEL4 CONVERGE in R0, MCE and HY (the no-shock references and every standard shock solve; D1 PASS). D2 21/20/20, D2′ and D3 PASS on the class table; no cell moves beyond max(0.01, 10 %); one MCE CPI cell switches its peak lobe. Pilot gate, Check H and Check RC PASS. Joint b4189f17b582.

**Limits, disclosed (57, 58).**
- The PF gates, the LR probe and the comparator were NOT run on these rows (R418); W3e is confirmed as the standing miss and not re-measured.
- Farm GFCF is interpolated on farm output (no quarterly ABS series) and does not respond to shocks.
- The dwelling VA price has no level anchor (M3(a), not identified in the data).

**Verdict.** This declaration covers programme IS batches A–E on top of FS3 and RX1, batch E on the light battery's convergence test. It does not cover W3e, or the long-run neutrality rows (D0) on this record, which were last measured on ISDL1.

## Amendment 70 (2026-11-07): programme IS batch E3 on the LIGHT battery — M6b and DW-E (rulings R419 / R420, §1.-1148/-1149)

**What changed.** The non-market and dwelling VA deflators are interpolated within each year on domestic indicators (the government consumption deflator; CPI rents). The dwelling VA price law's persistence is estimated on that history (0.820, t 15.9), replacing the ported 0.6848; its wage loading is imposed at 0 by the principal's ruling (the estimate, −0.076 at t −2.01, had the wrong sign).

**Evidence.** ISEL6 converges in R0, MCE and HY; the class table is unchanged against ISEL4 (largest change 0.003). Joint fafc0883ef60.

**Limits, disclosed (59).** The PF gates, the LR probe and the comparator were not run (R418). The dwelling price's quarterly persistence partly reflects its interpolation indicator. φ = 0 is a calibration against an estimate at the 5 % edge.

**Verdict.** This declaration covers programme IS batches A–E, batch E on the light battery's convergence test. It does not cover W3e, or the long-run neutrality rows (D0), which were last measured on ISDL1.

## Amendment 71 (2026-11-08): row WP3 on the LIGHT battery — the market VA price as a markup over trend ULC (rulings R421–R425, §1.-1151..-1156)

**What changed.** The market value-added price error-corrects on a markup over trend unit labour cost (wage per employee over trend productivity), the EMMA / FR-BDF form, at the speed 0.05 of FR-BDF's 2026 update. The wage equation no longer corrects the real wage: the real-wage relation is enforced once, on the price side. Labour demand reads the same markup gap. FR-BDF's inflation-anchor term keeps a permanent change in the inflation target neutral. Its coefficient is derived from the PAC expectation in R0 and HY, and from the m=1 recursion in MCE.

**Evidence.** WPL1 converges in R0, MCE and HY (joint ca072128970c). The full long-run probe passes 989 of 993 rows. The four failures are a slow tail of the government-spending shock, which pass at T=300. A permanent inflation-target change is neutral in all three regimes.

**Limits, disclosed (60).** The form is imposed against the data: the market price and trend ULC are not cointegrated on Australian data, and the wage-side correction the data support is dropped by the ruling. The speed 0.05 is calibrated against the native 0.029. The price level now drifts after a shock: monetary-policy CPI is outside its class band, a cost push passes through wages and back, and an appreciation raises consumption in R0 and HY. The PF gates and the comparator were not run (R418).

**Verdict.** This declaration covers row WP3 on the light battery's convergence test and the full long-run probe. It does not cover W3e. The paper's prices-and-wages prose still describes the earlier form.

## Amendment 72 (2026-11-08): ruling R426 on the LIGHT battery — the dwelling and government deflators follow the market price (§1.-1157)

**What changed.** The dwelling value-added price law is written relative to the market value-added price, with its persistence re-estimated on the relative series (0.591). The government deflator's anchor share reads market value-added inflation instead of the target path. Both now follow the market price level, which drifts since row WP3.

**Evidence.** WPL3 converges in R0, MCE and HY (joint 43499ef98f28). The full long-run probe passes 989 of 993 rows, the same slow government-spending tail as WPL1. Check RP (§1.-1156's open item) is resolved: the dwelling relative price returns exactly on every arm, the government one within 0.03 % on the nominal arms. Against WPL1 one class cell changes sign (a peak-picking switch) and 45 move.

**Limits, disclosed (3, 59, 60).** Every CPI response is about 11 % larger, because the two deflators now carry the market price into CPI: monetary-policy CPI is −0.26 pp, outside its class band and just outside the RBA comparator band. A permanent real shock still moves the government relative price (Baumol). The PF gates and the comparator were not run (R418).

**Verdict.** This declaration covers ruling R426 on the light battery's convergence test and the full long-run probe. It does not cover W3e. The paper's prose on the satellite deflators still describes the earlier form.

## Amendment 73 (2026-11-08): programme DF on the LIGHT battery — the demand and VA deflators re-estimated in FR-BDF form (ruling R427, §1.-1158/-1159)

**What changed.** The import, consumption, business- and dwelling-investment, export and non-market VA deflators keep FR-BDF's template and lose the archived reference's ported coefficients. Each is estimated in the pilot on Australian data. The consumption deflator corrects toward the input-output content of a dollar of consumption, which includes dwellings and non-market output. The export deflator corrects toward the input-output content of a dollar of exports, which puts the mining VA price in place of the oil price. The energy import price is the A$ fuel price. The non-market wage elasticity is Australia's non-market wage share, 0.831.

**Evidence.** DFL4 converges in R0, MCE and HY (joint 7ef189eb3912). The full long-run probe passes 991 of 993 rows; the two failures are the slow government-spending tail.

**Limits, disclosed (3, 11, 60, 61).** Every CPI response is about 30 % smaller than on WPL3: monetary-policy CPI is back inside the RBA band and the fiscal response inside its class band, while the appreciation response remains outside its class band by less. The dwelling-investment error correction is calibrated because the data do not identify it. The business-investment target weight stays the ported 0.678. No farm VA deflator is built. The government relative price now rises more under a permanent real shock (Baumol). The PF gates and the comparator were not run (R418).

**Verdict.** This declaration covers programme DF on the light battery's convergence test and the full long-run probe. It does not cover W3e. The paper's prose on the deflators still describes the ported laws.

## Amendment 74 (2026-11-09): row XC on the LIGHT battery — the export closure on relative supply (rulings R428/R429, §1.-1160/-1161)

**What changed.** Non-resource exports no longer scale with domestic effective labour; they follow world demand and competitiveness alone, as in FR-BDF (R428, the principal's). Provisionally (R429), the equilibrium real exchange rate reads world demand relative to domestic effective labour, and world demand no longer raises domestic potential on the projection. The long-run supply checks were restated before the battery: home-only supply shocks report consumption and imports, and two global shocks (home and world together) check every volume, exports included.

**Evidence.** XCL1 converges in R0, MCE and HY (joint f2326f90ee33). A global productivity rise takes every volume to +1 % in all three regimes with the real exchange rate and net foreign assets unchanged. A home-only rise depreciates the real exchange rate by 0.59 % (FR-BDF: 0.50 %). No business-cycle shock's response moved. All eight landing examples pass their walls.

**Limits, disclosed (12, 62).** The full long-run probe passes 1,101 of 1,119 rows. Sixteen failures are business investment and non-mining capital about 5 % short of +1 on the home-only supply shocks; they were not walled away and await a ruling. The other two are the slow government-spending tail. A home-only supply rise leaves net foreign assets 2.6 % of GDP lower. World demand is now a pure demand shock, and its GDP response sits below the class band in all three regimes. The PF gates and the comparator's three-regime set were not run (R418).

**Verdict.** This declaration covers row XC on the light battery's convergence test and the full long-run probe. It does not cover W3e, and it does not settle the sixteen investment rows.

## Amendment 75 (2026-11-09): row NF on the LIGHT battery — the foreign owners of mining paid out of the commodity export receipts (ruling R431, §1.-1162/-1163)

**Change.** The trade balance now counts the commodity export receipts that pay the foreign owners of mining, at the same weight and A$ price as the income outflow. The equilibrium NFA anchor's commodity leg, which those receipts cancel exactly, is removed. Before, residents in effect spent the owners' share of every commodity windfall. Now they spend only their own. The income outflow and GNI are unchanged (R279).

**Evidence.** NFL1 converges in R0, MCE and HY (joint 254fbf03be91), and every class impulse response is unchanged. The full long-run probe fails the same 18 rows as XCL1. Under every permanent A$ commodity-price move, net foreign assets now end near zero: −0.04 to −0.50 % of GDP after a +10 % commodity trend, where XCL1 gave −33. The no-shock NFA path decays from its launch level to +2.5 at Q199, where it used to fall to −166. All eight landing examples pass their walls.

**Limits, disclosed (63).** On the projection the reported trade-balance gap sits near +3.2 % of quarterly GDP: these are the owners' receipts, because the projection holds the commodity price above its norm. The PF gates and the comparator's three-regime set were not run (R418). The sixteen home-only investment rows were accepted as composition by R430.

**Verdict.** This declaration covers row NF on the light battery's convergence test and the full long-run probe. It does not cover W3e or the R0 mining-expectation finding of §1.-1162.

## Amendment 76 (2026-11-10): row MF on the LIGHT battery — mining investment responds to the equilibrium real rate in every regime (ruling R432, §1.-1162/-1164)

**Change.** Mining investment's expectation term no longer cancels the FEER part of the equilibrium real exchange rate (R429), which the term's forecasting model does not carry. Before, R0 and HY mining investment ignored a permanent move in that part, while MCE responded. That part now acts through the error correction, as domestic effective labour and the cross rate already do. Check SEC's sector-scaling wall now reads a global productivity shock, home and world together, which leaves relative prices unchanged. The home-only shock's sector outputs are printed as a read (R432).

**Evidence.** MFL1 converges in R0, MCE and HY (joint 8c2aa1b5d1dc); the baseline and the MCE responses are unchanged. On a home-only productivity rise, mining investment is +1.59, +1.57 and +1.57 in R0, MCE and HY (R0 was +1.00), and mining output is +1.28 in all three. A world-demand rise lowers mining investment by 0.55–0.59 % (R0 was 0). The class table moves only on world demand and on the home-only arms' exports, in R0 and HY. Check SEC and all eight landing examples pass.

**Limits, disclosed (64).** On the five home-only supply shocks, R0 and HY now settle with a larger permanent gap between the real product wage and productivity: −0.07 to −0.10 % of the shock, up from −0.035 to −0.05. They also settle with an unemployment gap near −0.017 pp, and non-mining capital ends at 0.92 of the shock. The backward wage–price–hours loop produces these gaps, because the wage equation has no real-wage correction (R423). The full long-run probe now fails 40 rows (18 at NFL1); MCE's rows are unchanged. On world demand, R0 GDP ends 0.02 % lower. The PF gates and the comparator's three-regime set were not run (R418).

**Verdict.** This declaration covers row MF on the light battery's convergence test and the full long-run probe. It does not cover W3e or the R0/HY permanent real-wage gap on composition shifts.

## Amendment 77 (2026-11-10): row RE on the LIGHT battery — the market price law's exchange-rate leg reads the real rate's gap from equilibrium (ruling R433, §1.-1165)

**Change.** The market value-added price law has a small real-exchange-rate term (theta_rer, ported), meant as a pure error correction with a zero steady state. Since RX1 (R409) the real rate it read includes the equilibrium rate S_BAR. Since R429, S_BAR moves permanently. The term had become a permanent constant in a growth equation. It now reads the real rate net of the equilibrium rate's move from its launch reference: a new exogenous, AU_S_BAR_REF, equals S_BAR on history and is held at launch on the projection. History, every estimate and the no-shock path are unchanged.

**Evidence.** REL1 converges in R0, MCE and HY (joint 752ad7b0a138). The no-shock path is within 6e-6 of MFL1's. On the five home-only supply shocks the R0 and HY real-product-wage gap returns inside tolerance: −0.035 to −0.043 % of the shock in R0 and −0.024 to −0.030 in HY, against −0.07 to −0.10 before. The full long-run probe fails 22 rows (40 at MFL1). On world demand, R0 unemployment now falls, as in MCE. Check SEC, Check IOA and all eight landing examples pass.

**Limits, disclosed (65).** On a permanent commodity-price trend, the old term was cancelling the permanent demand gap that the shock leaves (§1.-516, R108). With the term corrected, that gap shows: at Q400 in R0 the unemployment gap is −0.034 pp (−0.005 before) and the policy-rate gap +0.014 pp. R0 and HY business investment ends at 1.05 of a home-only supply shock (the R430 composition class). The class table moves only on the commodity trend and world demand. In MCE the commodity trend's dwelling-investment peak changes sign against the class (+0.09 % at Q3): a small early lobe. The PF gates and the comparator were not run (R418).

**Verdict.** This declaration covers row RE on the light battery's convergence test and the full long-run probe. It does not cover W3e or the permanent demand-composition gap on a commodity trend, which stays disclosed (§1.-516).

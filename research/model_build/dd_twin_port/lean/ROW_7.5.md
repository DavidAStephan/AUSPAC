<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin mod_sha1: 3f741049191c | repo-head: adb82db6 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-12 -->
# ROW 7.5 — the PF harness repairs from the 2026-09-12 solver review
Tag: L50A (BATTERY OF RECORD — shared with rows 7.4 and 7.6)
Clauses: dd_twin/aux/STANDING_CLAUSES.md @ eab3e7a3
Files: dd_twin/model/pf_own_rate.m, dd_twin/model/pf_solve_fp.m, dd_twin/model/build_joint_mce.m, dd_twin/probes/mce_native_xcheck_probe.m, research/model_build/dd_twin_port/lean/ROW_7.5.md
Snapshot: research/model_build/dd_twin_port/lean/snap_7.5/

## Object
Driver §4 Phase 7 row 7.5, five items. ⚠ **Item (i)'s premise does not survive contact with the
code and is reported rather than implemented** — see P1.

| item | what the driver asks | what is done |
|---|---|---|
| (i) | make the lead-auxiliary terminal pin explicit in `pf_solve_twin.m`; measure on the HY Q200 hump, "which today classifies TERMINAL-ARTEFACT" | **the pin IS already explicit** (`pf_solve_twin.m:163-205`: `leadterm='flat'`, each lead auxiliary held at the led variable's own terminal value, **pre-registered** at `DECISION_RULE §2.2`), it **already has a named alternative** (`opt.leadterm='ar'` with `opt.leadrho`, report-only), and the hump is **already classified in code** by an amended, control-backed rule (`hyb_monetary_irf.m:859`, R19 option (b′), §1.-338, with three synthetic triples that must classify on cue). ⇒ **REPORTED, NOT REBUILT.** Adding a third terminal treatment nobody reads would be adding a hazard |
| (ii) | `pf_solve_fp.m` header aligned to the held-fixed PESTAR doctrine | its header said *"AND IT IS PER RUN, NOT PER MODEL"* while `pf_exhibit_setup.m:134` is headed *"PESTAR, derived once at 2T and **HELD FIXED EVERYWHERE**"* and hands the same `termPE` to every solve. **The file described one convention while every published number used the other.** Marked `[superseded]`, the live doctrine and its ground written out, the superseded concern kept rather than dismissed. **No behaviour changes** |
| (iii) | `build_joint_mce.m` anchor comment restated to the live spread | it quoted AU_PQ_TARGET's four-window spread at **1.51** against **0.00–0.05** for the other hosts. **Live, read from `pf_phase2_report.txt`'s own table: 0.11 against 0.00–0.13** — so AU_PQ_TARGET is no longer the outlier the sentence describes. `[superseded]` beside the original; `ANCHOR_DEFAULT` untouched |
| (iv) | `pf_own_rate.m` spread wall guarded at zero drift | built, with four controls |
| (v) | the native cross-check LEG B harness repaired and run once | the 377-vs-376 message is a **stale solve map**, not a non-convergence |

## Predictions
| # | prediction (band) | what else would produce this |
|---|---|---|
| P1 | (i) is **REPORTED**: the terminal pin is explicit and pre-registered, its alternative exists, and the hump's classifier is control-backed. Nothing is added | implementing a third terminal rule to satisfy a premise the code refutes is how dead options enter |
| P2 | ⭐⭐ (iv): the spread wall is a RATIO whose denominator is `max(|mean(f3)|, eps)`; a driftless trend half collapses it and **the easiest host refuses hardest**. The guard is on the **NUMERATOR** — `max(f3)-min(f3)` is a difference of drifts, so **GAPW is already exactly its tolerance**, no new constant. `SPRW` unchanged at 0.30. Controls: **S9** AU_IB_M's own live profile classifies REAL-DRIFTLESS where it read spread 3.000; **S9b** AU_HH_COR disclosed; **S10** a resolvable drift still refuses; **S11** the guard's edge fails on cue at 0.95×/1.05× GAPW | ⛔ my FIRST build guarded on `max|window drift| < GAPW` — a **category slip**, since GAPW is a tolerance on a *difference* of drifts and never on a *level*, and at 2.8e-3 it exempted AU_HH_COR's ~5e-4/q trend half, ~12 % of the model's own ~5e-3/q growth rate. Exempting a host because its drift is "small" against the wrong yardstick is how a guard gets quietly relaxed |
| P3 | (iv) has a LIVE consequence, pre-registered: `pf_termpe`'s two refusals (`AU_HH_COR`, `AU_IB_M`) should **both clear**, because both numerators (2.30e-4 and 6.43e-6) are below GAPW. ⚠ If PF gate `W3e` or the `pf_termpe` classification moves as a result, that is this row's effect and must be adjudicated, not banked | a guard repair with no measurable effect is either unnecessary or not wired |
| P4 | ⭐ (v) LEG B: the map is rebuilt against the model actually compiled, PE\* carried **BY NAME** (its row indices move with the equation count; a positional copy would pin the wrong state), guess widened by name. Leg B then **converges or fails for a stated economic reason** — either way the 377-vs-376 message must not reappear | the spliced equation carries `PE_MCE_AU_IH(+2)`, so Dynare mints one more `AUX_ENDO_LEAD_*`; `pf_map_twin`'s own header says the map is not a bijection and numbers auxiliaries **by equation index**. ⚠ The probe has been reporting a **harness** defect as an economics **REFUSAL** at every run since it was written |
| P5 | (ii) and (iii) change **no number**: both are header text. `mod_sha1` moves only by row 7.6's edit | a comment repair that moves a number is not a comment repair |

## VERDICT — 2026-09-12, batteries `L50A` (with the guard) and `L50B`/`L50C` (after the revert)
| # | MET? | evidence |
|---|---|---|
| P1 | **MET — (i) is REPORTED, not rebuilt** | the lead-auxiliary terminal pin is explicit and pre-registered (`pf_solve_twin.m:163-205`, `leadterm='flat'`, `DECISION_RULE §2.2`), has a named alternative (`opt.leadterm='ar'`), and the HY Q200 hump is already classified in code by an amended control-backed rule (`classify_terminal_rule`, R19 (b′), §1.-338) — this battery prints `Q200-CLASSIFICATION FOR THE RECORD: TERMINAL-ARTEFACT`. **Adding a third terminal treatment nobody reads would be adding a hazard.** ⭐ What (i)'s ask *does* expose is a real gap one regime over: the **PF** row has never been classified, and `pf_monetary_irf.m:367` discloses the exposure in its own words. `dd_twin/probes/pf_fx_phase_horizon_probe.m` is built for it and is row 8.1's P4 instrument |
| P2 | **MET as built** | the guard is on the **numerator** (`max(f3)-min(f3)`, a difference of drifts, so GAPW is already its tolerance — no new constant); `SPRW` unchanged at 0.30; controls **11/11** including S9 (AU_IB_M's own live profile, `numerator 6.425e-06 < GAPW 2.812e-03`, spread would have been **3.000**), S9b (AU_HH_COR disclosed), S10 (a resolvable drift still refuses), S11 (the guard's edge fails on cue at 0.95×/1.05×). ⛔ My **first** build guarded on `max|window drift| < GAPW` — a category slip, GAPW being a tolerance on a *difference* and never on a *level* — which would have exempted AU_HH_COR's ~5e-4/q trend half, ~12 % of the model's own ~5e-3/q growth rate |
| P3 | ⭐⭐⭐ **MET, AND ITS CONSEQUENCE IS THE ROW'S HEADLINE — SEE BELOW** | both `pf_termpe` refusals cleared, exactly as pre-registered. What was **not** pre-registered is what that unmasked |
| P4 | **MET** | LEG B's `377-by-402 / 376-by-402` message is a **stale solve map**, not a non-convergence: `S.a`/`S.PESTAR` are built against `consumption_joint_mce` (376 endo) while the spliced `PE_MCE_AU_IH(+2)` mints one more `AUX_ENDO_LEAD_*` (377). `pf_map_twin`'s own header says the map "is NOT a bijection in either direction" and numbers auxiliaries **by equation index**. Repaired: the map is rebuilt against the model actually compiled, PE\* carried **BY NAME** (a positional copy would pin the wrong state), the guess widened by name. ⚠ **The probe has been reporting a HARNESS defect as an economics REFUSAL at every run since it was written** |
| P5 | **MET** | (ii) and (iii) are header text and move no number |

## ⛔⛔⛔ THE HEADLINE: A NEGATIVE CONTROL HAS BEEN PASSING ON A ROUTE THAT CANNOT SEE WHAT IT TESTS
`pf_phase2_probe.m:396-417`'s spiral control has two routes. Route 2 (the BAND) asks the thing the
control means — is any host's trend-off drift parked at `p ∈ [0.15, 0.85]`? Route 1 (EXCEPTION)
fires when `pf_termpe` throws, and `ctrlFired` is set by
`contains(MEH.message, 'pf_termpe REFUSED')`.

The source justifies keeping route 1 with an explicit proof:
> *"AND THE NEW TEST IS A STRICT SUPERSET OF THE OLD, WHICH IS A PROOF: pf_termpe refuses exactly
> when min(|p|,|p-1|) >= 0.45, i.e. p in [0.45, 0.55], and [0.45,0.55] SUBSET [0.15,0.85]."*

⛔ **THAT PROOF IS FALSE, AND IT IS FALSIFIED BY A COMMITTED ARTEFACT.** Row 4b-M5's own-rate
classifier gave `pf_termpe` a **GAP WALL** and a **SPREAD WALL**, and neither refuses on `p`. At
HEAD the refusal message is (`git show HEAD:dd_twin/probes/pf_phase2_report.txt:133-136`):
> `pf_termpe REFUSED (own-rate classifier, row 4b-M5) … 2 host(s):`
> `host AU_HH_COR …: SPREAD WALL: … (spread/|mean| 0.472, wall 0.30)`
> `host AU_IB_M   …: SPREAD WALL: … (spread/|mean| 3.000, wall 0.30)`

**No `near NEITHER` anywhere.** The substring test matched a spread-wall refusal, route 1 fired, and
the control read SATISFIED — while **route 2's own evidence said ABSENT for every host**, at
p-values **byte-identical before and after this row** (0.05193 / −0.00000 / 0.11659 / −0.01817 /
−0.00078 / 1.60631; margins all negative). ⇒ **The control has been passing for a reason unrelated
to what it tests, and its own measurement has been saying the opposite.**

⭐ **AND THE INDEPENDENT CORROBORATION IS IN THIS SAME ROW.** Item (iii) measured, from
`pf_phase2_report.txt`'s own four-window table, that `AU_PQ_TARGET`'s drift spread is **0.11** today
against the **1.51** the `ANCHOR_DEFAULT` decision was taken on (2026-08-30) — and that the other
five hosts run 0.00–0.13, so the price target is **no longer the outlier that sentence describes**.
A spiral with a 1.51 spread parks `p` near 0.45; one at 0.11 does not. **Two independent
measurements agree that the disinflation spiral is largely gone at this vintage.**

⚖ **DISPOSITION — (iv) IS REVERTED, AND THE FINDING IS THE PRODUCT.** With the guard in,
`pf_termpe` stops refusing ⇒ route 1 stops firing ⇒ the control reads its own evidence and FAILS ⇒
`PF PHASE-2 PROBE: FAIL` ⇒ `pf_monetary_irf`, `pf_e2_e3` and `pf_gates_twin` **refuse to run**
(correctly — they assert phase-2 is at PASS) ⇒ every PF exhibit goes stale and D1 fails. Measured on
`L50A`: four PF reports carried 09-11 stamps inside a 09-12 battery.
⇒ `pf_own_rate.m` is **restored to HEAD** (`L50B`/`L50C` confirm `PF PHASE-2 PROBE: PASS` and all
four exhibits regenerated). **This is not re-masking the defect:** the guard's full build and both
reports are kept at `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_7_5_evidence/`, the proof above rests on
**committed** artefacts, and the finding is in the register.
⛔ **WHAT IS NOT CLAIMED:** that (iv)'s guard CAUSED the control to fail. It did not. The control
fails **on its own evidence at HEAD**, and would fail at HEAD too if `ctrlFired`'s string test were
narrowed to the `near NEITHER` route its own proof assumes. (iv) only removed the mask.
⚖ **FILED FOR THE PRINCIPAL, ledger row 11.4** — two questions, neither a row's to take: does
`ctrlFired` narrow to a p-based refusal (making the failure live), and if the spiral is genuinely
gone, does the `ANCHOR_DEFAULT`/PESTAR decision it guards get re-posed?

**Clause line:** 1 **NOT BREACHED after the revert** (PILOT ALL PASS; `fx_ok` R0/PF/HY true;
`pf_e2_e3` ALL WALLS PASS; `pf_phase2` PASS) · 2 disclosure (R43) · 3′ no LOST sign · 4 **the
controls did their job — every one of this row's own controls fired where it should** · 5 not
engaged. ⚖ **LAND (i), (ii), (iii), (v); REVERT (iv) with its finding filed.**
**Next:** 7.4 / 7.6 verdicts on the L50C class table.

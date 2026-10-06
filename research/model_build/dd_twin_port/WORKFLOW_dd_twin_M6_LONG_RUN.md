# ⛔⛔ STANDING DRIVER — M6 "LONG RUN": eight stages designed to be executed WITHOUT COMING BACK FOR A RULING

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | twin-mod-sha1(joint): sha1(dd_twin/model/consumption_joint.mod)=4a8a604941e1 | repo-head: 5d664cab | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-27 -->

**Invoke:** *"read and implement research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_LONG_RUN.md"* — and it is built to be
invoked **once** and run for many hours, not once per stage.

> ⭑⭑⭑ **STAGES 1 AND 2 ARE DONE (§1.-189, §1.-190). FOR EVERYTHING THAT REMAINS, THE LIVE DRIVER IS
> `research/model_build/dd_twin_port/WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md`** — it enumerates all **278** unadjudicated
> production equations by `file:line` and carries gates **G10–G14**. **This file is not superseded:**
> its §0, §2 (the stop list), §4 (the operational rules) and §6 (the traps) remain binding, and the
> other file extends rather than replaces them. ⛔ **A new session should open the STAGES 3–8 file.**

⭑⭑⭑ **THE STANDING PROGRAMME IS `research/model_build/dd_twin_port/WORKFLOW_dd_twin_FULL_FIDELITY_PORT.md`. It is not
superseded — this driver is its Phase 3 work-list, sequenced.** Read it, then
`research/open project issues.md` §1.-188 … §1.-176 for the rulings this driver assumes.

---

## §0 WHY THIS DRIVER EXISTS, AND WHAT IS ACTUALLY DIFFERENT ABOUT IT

Every driver in this series has been **one step long**. A session reads it, lands one change, writes
findings, and stops — **because the next decision needs a ruling that nobody pre-registered.** That is
the real stopping mechanism: not fatigue, not context, but **an unanswered question with no default.**

⭑⭑⭑ **SO THE DESIGN CHANGE IS: EVERY RULING THIS PROGRAMME NEEDS IS ASKED IN §1, ONCE, WITH A
DEFAULT THAT FIRES IF IT IS NOT ANSWERED.** A session that reads §1, takes the defaults, and works
down §3 never has to stop to ask anything. The **STOP LIST (§2) is short and exhaustive**: if the
condition is not on it, keep going.

**Three further changes, each from a measured failure:**
1. **The unit of a session is a STAGE, not a step** — and a stage is sized to the battery, not to a
   paragraph. §4 gives the run economics.
2. **A RUN LEDGER** (`dd_twin/aux/m6_run_ledger.txt`, created at first use) records stage / verdict /
   tokens / what was left. A session that dies mid-chain resumes from it instead of re-deriving state.
3. ⛔ **THE THREE HARNESS TRAPS THAT COST TIME AT §1.-188 ARE WRITTEN INTO §4**, because each one
   *looks exactly like success*.

---

## §1 ⚖ THE GATES — answer once, or the DEFAULT fires and the run proceeds

> **A session MUST NOT stop to ask any of these.** If the principal has not answered, take the
> default, **write in the findings that the default fired and what it bought**, and continue.

| # | question | options | ⭑ **DEFAULT IF UNANSWERED** |
|---|---|---|---|
| **G1** | **The trend seam (§3.1).** Ported balanced-growth constants (`au_g_c/ib/ih/g/x/m/y/qnm`, all **0.75 %/q**) meet twin data growing at **0.49 – 1.39 %/q** (§3.1's table). How is a *cumulated* object whose drift is ported repaired? | (a) declared normalisation per object; (b) drive the drift from twin data; (c) **anchor it to its own potential counterpart so the trends cancel by construction, as production does**; (d) give it a residual and let `calibrateresiduals` absorb the wedge on history | ⛔ **AMENDED 2026-08-27 BY M6 STAGE 1 — (c) ALONE BUYS 14 % OF THE PROBLEM.** Measured: 86 % of `AU_YHAT_NM_DEM`'s wedge is the **de-drifted components** (−0.0712 %/q), only 14 % the anchor (−0.0115). ⇒ **(c) AND (d) together**, never (c) alone. **(b) REFUSED as re-estimation (§1.-136); (a) refused — a constant cannot fix a trend.** ⚠ And STAGE 1 measured the whole question to be **LOW PRIORITY**: the trend is **not visible in the scored IRFs** |
| **G2** | **Coverage adjudication (§3.2).** 298 rows are `UNADJUDICATED`. Adjudicating a mapping raises COVERAGE **with no model change**. Is that legitimate coverage? | (a) yes, it is the honest number the inventory was built to produce; (b) no, only new ports count | ⭑ **(a)** — the standing workflow §4 already says adjudication *"rides the block ports"*. ⛔ **But `coef_status = IDENTICAL` is required for `PORT`** (§9's risk row), so a present-but-native equation adjudicates `PARTIAL`, never `PORT` |
| **G3** | **The VA deflator (§3.4).** `piQ` is the **only** core belief state not emitted, on a `DATA:` ground. `data/abs_rba/abs_5206_industry_gva.xlsx` and `abs_5206_ipd.xlsx` are **both in the repo** `[stated]`. Build a non-mining-market VA deflator from them? | (a) build it and retire the `DATA:` row; (b) leave it; (c) substitute the aggregate GDP deflator (`data/au_domestic_deflators_q.csv`, `gdp_ipd`) | ⛔ **CLOSED NEGATIVE 2026-08-27 — DEFAULT (b) FIRED, AND THE SEARCH IS WRITTEN DOWN.** `abs_5206_industry_gva.xlsx` is **Table 6, CHAIN VOLUME MEASURES**; `abs_5206_ipd.xlsx` is **Table 5, EXPENDITURE-side deflators**; `market_sector_gva_splits.csv` is built from Table 6 and is therefore volumes too; **no current-price industry GVA exists anywhere in the repo**, so the ratio cannot be formed. ⇒ **`piQ` KEEPS its `DATA:` blocker and it is now EARNED.** Residual search, for a human: ABS 5204 Table 45/46, or GOS by industry to complete the income approach (COE **and** CFC by industry are already in the repo). **(c) REMAINS REFUSED.** Full detail: `M6_STAGES_3_TO_8.md` §3.2.1 |
| **G4** | **The twin-native Okun (§3.3).** `supply.mod:369` is a reduced-form Okun with **no production counterpart at all** — production's live `u_gap` (`:2684`) is the identity `-ln_n_level + phi_lfp*lfp_gap`. Retire it for the identity? | (a) yes, as part of the labour block; (b) keep it | ⭑ **(a)** — but **only inside STAGE 3**, never as a loose edit, because it changes what every slack-reading equation sees |
| **G5** | **Re-estimation.** Any stage that finds a native coefficient where production has one. | (a) port; (b) re-estimate | ⭑ **(a). Always.** §1.-136: re-estimation is **M8**. This gate exists only so no session stops to re-confirm it |
| **G6** | **A leg that gets worse.** | (a) revert; (b) disclose and continue | ⭑ **(b)**, unless a **gate wall** breaks (§2). §1.-167(1): a tightening correctly shows as a worse score. ⛔ **Never tune to the scoreboard** |
| **G7** | **Ratchets.** `TOTALGAP` (pin 99), `INSIDE` (pin 12), Check F SHAREs, `EIG_PIN`, `zero_loaded_pin`, `target_convention_pin`. | (a) re-pin when they move; (b) never | ⭑ **(b) — NEVER, in either direction, in this whole programme.** They are the principal's, unadjudicated since §1.-176. **A stage that re-pins one has broken its own acceptance test** |
| **G9** ✅ | ⭑⭑⭑ **CLOSED 2026-08-27 — `DDFORM` IS LIVE.** Default (a) taken: a fourth relation, adjudicated, **added to nothing**. 13 rows classified; `UNADJUDICATED` 292 → 278; COVERAGE unchanged at 50, which is the proof it is not an inflation. ⭑ **Guarded, not an escape hatch**: Check C's S2 still demands the named twin equation exists, proved by a negative control that fires. ⛔ A shape scan found **42 more accumulation-shaped equations and most are NOT DDFORM** — they accumulate objects the twin does not have, and the trend/cycle decomposition is precisely what dd discards. *The original question, kept:* **THE MISSING RELATION CLASS (opened by M6 STAGE 1 §4.2).** `coverage_map_pin.txt` has `PORT`/`SUBST`/`PARTIAL`. **13 of the first 22 rows adjudicated are none of them**: the twin *computes* production's quantity but not as a separately-named equation (production writes `ln_G = ln_G(-1) + dln_g`; the twin gives `AU_G` its growth law directly and cumulates inline). `PORT` inflates coverage with no equation behind it, `SUBST` is false, `PARTIAL` is false. | (a) add a fourth class that is adjudicated but **NOT counted as coverage**; (b) leave them `UNADJUDICATED`; (c) count them as `PORT` | ⭑ **(a)** — but it changes `make_coverage_inventory.py` **and** Check C's ratchet, so it is **its own step** (§1.-78). ⛔ **(c) IS REFUSED**: coverage counts equations the twin *reproduces as equations*, and inflating it is what §1.-170 exists to prevent. Until (a) lands, (b) holds and the rows are listed in `FINDINGS_M6_STAGE1.md` §4.2 |
| **G10** | ⭑ **OPENED BY G9's CLOSURE, and deliberately not decided by the session that opened it.** The standing workflow's definition of done is `COVERAGE = 100 %` of LIVE, non-`DATA`-blocked equations. **`DDFORM` rows can never become `PORT`** — the twin reproduces the quantity and will never carry a separate equation, because the `ll → dd` rewrite is the transformation the port is *licensed* to make. So done is unreachable as written. | (a) done reads **`PORT + DDFORM`**; (b) `DDFORM` reduces the DENOMINATOR, as `REGIME-GATED` does; (c) leave done unreachable | ⭑ **(a)** — `DDFORM` is a legitimate TERMINAL state, not a debt, and (b) hides how many there are. ⛔ **But this changes the DEFINITION OF DONE, so it is flagged for the principal rather than taken silently**; until ruled, `DDFORM` is reported beside coverage and added to nothing, which is what the guard does today |
| **G8** | **Batching.** How often does the full battery run? | (a) every change; (b) at stage boundaries | ⭑ **(b)** — see §4. A block check is ~1 min, the battery ~5. ⛔ **Hybrids are never IRF-scored** |

---

## §2 ⛔ THE STOP LIST — the ONLY conditions that end a run. Exhaustive.

1. **A GATE WALL BREAKS** and is not repaired within the stage: `pilot_gate` loses a wall; WALL 1
   identity inversion > 1e-6; SANE magnitude (`|yhat_au| < 2 %`, `|s_gap| < 5 %`); nominal bounds
   (`pi_au < 0.15`, `pi_w < 0.50`); the FX sign/phase legs; BK/PF fails to solve; a ratchet pin.
   ⭑ **Comparator bands do NOT stop anything** (ruled 2026-08-18).
2. **A `DATA:` BLOCKER**, *after the search has been done and written down* (Phase 4 rule). ⛔ **Do
   not proxy.** Write the search, mark the stage `BLOCKED`, and **go to the next stage** — a data
   blocker stops a *stage*, never the *run*.
3. **A RULING §1 DOES NOT COVER.** Record it as a new gate row with a proposed default, take the
   default, continue — **and only stop if taking it would be irreversible or would touch
   `dynare/`.**
4. **THE PRINCIPAL ASKS.**

**Everything else — a worse score, a sign flip, a broken guard, a failed prediction, a withdrawn
finding — is CONTENT, not a stop.** Record it and keep going.

---

## §3 THE STAGES — dependency-ordered, each independently landable

> Each stage: **pre-register `DECISION_RULE_M6S<n>.md` before any edit** (P3.a) with predictions,
> kill clauses and a control shown to FAIL; land; write `FINDINGS_M6_STAGE<n>.md`; append to the run
> ledger; **leave the tree dirty and do not commit unless asked.**

### 3.1 ⭑⭑⭑ STAGE 1 — THE TREND SEAM  ✅ **EXECUTED 2026-08-27, AND ITS OWN PREMISE WAS REFUTED**

> ⛔⛔ **THIS SECTION'S OPENING CLAIM — *"it is already blocking four live legs"* — IS WITHDRAWN.**
> It was blocking them only under §1.-188's refusal, and **M6 STAGE 1 landed all four and measured
> that refusal over-cautious**: a **3.39×** change in the regressor moved the certified legs by a
> **median 0.990×** (p10–p90 0.928–1.035), zero sign flips, `pilot_gate` ALL PASS.
> ⭑ **A HISTORY STATISTIC DOES NOT BOUND AN IRF** — the sibling of §1.-167(4). Full record:
> `FINDINGS_M6_STAGE1.md`. **S1.1 (the guard) and S1.2 (the repair) are NOT done and are no longer
> urgent**; the trend is a real port defect that the scored object cannot see. The evidence table
> below stands — it is the diagnosis that was over-read, not the measurement.

⭑ **MEASURED 2026-08-27 `[stated]`**, ported constant vs the twin's own data, 131 quarters:

| constant | series | ported %/q | data %/q | wedge | drift over sample |
|---|---|---:|---:|---:|---:|
| `au_g_m` | `AU_M` | 0.7500 | **1.3897** | −0.6397 | **−85.1 pp** |
| `au_g_ib` | `AU_IB` | 0.7500 | **1.0934** | −0.3434 | **−45.3 pp** |
| `au_g_ih` | `AU_IH` | 0.7500 | **0.4850** | +0.2650 | **+35.0 pp** |
| `au_g_x` | `AU_X` | 0.7500 | 0.9031 | −0.1531 | −20.4 pp |
| `au_g_g` | `AU_G` | 0.7500 | 0.8552 | −0.1052 | −14.0 pp |
| `au_g_c` | `AU_HH_COR` | 0.7500 | 0.7700 | −0.0200 | −2.7 pp |
| `au_g_qnm` | `AU_QN_NM_L` | 0.7500 | 0.7698 | −0.0198 | −2.6 pp |
| `au_g_y` | `AU_YSTAR_L` | 0.7500 | 0.7253 | +0.0247 | +3.3 pp |

⚠⚠ **A WEDGE IS NOT AUTOMATICALLY A DEFECT, AND GETTING THIS WRONG WOULD BE THE §1.-186(5) ERROR
AGAIN.** Production's `g_*` are **balanced-growth-path constants**; its equations live in model space
where they hold by construction. The twin runs the same equations **on history** through
`calibrateresiduals`, and **the residual absorbs the wedge wherever there is one.**
⭑ **THE DEFECT CLASS IS NARROWER AND IS MECHANICALLY DETECTABLE: a CUMULATED (I(1)) twin object,
built by summing de-drifted growth deviations, whose drift constant is ported and which has NO
residual or potential anchor to absorb the wedge.** `AU_Q_NM_DEM_L` → `AU_YHAT_NM_DEM` is the known
member: **−0.0828 %/q, −10.85 pp**, fully explained by `0.366 − 0.449` (§1.-188(4)).

**S1.1 Build the detector as a guard — propose `dd_twin/aux/check_gap_drift.py`, CHECK D** (the
letter is free; `A/D/H/K/O/P/Q` are unused on the twin side). It must:
- enumerate every twin endogenous whose name or law marks it a **gap** or a **cumulated level**;
- report `sd`, linear trend, **pp over sample**, detrended `sd`, and correlation with `AU_Y_GAP`
  (`build_dbase.m` already prints this for three objects — **promote it, do not duplicate it**);
- be a **RATCHET with a hand-adjudicated verdict per state** (`EXPECTED`/`OPEN`), never a threshold —
  the Check J / Check F pattern;
- ⭑ carry a **negative control that visibly FAILS** (rule §1.-56). `AU_Y_GAP` at **−0.05 pp** is the
  natural pass case; force a known-stationary state to a trend and prove the guard fires.
- ⚠ **STATE ITS LIMIT IN ITS OWN OUTPUT**, as every guard here does: *a trend is not a defect; it is
  a defect only in an object with no anchor. This guard finds candidates, it does not adjudicate.*

**S1.2 Repair the members under G1(c).** For `AU_YHAT_NM_DEM`, production's own structure is the
repair: `dln_Q_nm_dem`'s SS is `w_qn_nm*g_qnm` (`au_pac.mod:3728`) and `ln_QN_nm` trends at `g_qnm`
(`:2486`), **so the difference is stationary by construction.** Express that in the twin rather than
approximating it.

**S1.3 Then, and only then, land the four refused legs** — `:2211` `pQ_level_nm`, `:2231`
`ln_ib_level_nm`, `:2257` `ln_n_level_nm`, `:3008` `ln_m_ne_eq`. ⭑ **Every coefficient is already
correct**: each twin coefficient carries the `/w_qn_nm` fold and the object is the only thing wrong
(§1.-188(1)'s signature table). **This is the pay-off that makes STAGE 1 worth doing first.**

⭑ **PREDICT AND CHECK:** after S1.2 the object's sample drift falls below `AU_YHAT_NM`'s **0.67 pp**;
after S1.3 the four legs move and `imports`/`pQ`/`employment`/`ib_nm` UNPORTED counts fall.

### 3.2 STAGE 2 — THE ADJUDICATION SWEEP  *(MATLAB-free; the cheapest coverage in the programme)*

`coverage_inventory.csv`: **298 `UNADJUDICATED`**, of which **22 already carry a `twin_candidate`**
and **28 are `blocker = NONE`** (portable with no new upstream object) `[stated]`.

⛔ **A NAME MATCH IS A HYPOTHESIS, NOT A MAPPING** (P1.1). Every row is adjudicated by **reading both
equations** and pinned in `coverage_map_pin.txt` with the reason. Under **G2**, an equation that is
present but carries native coefficients adjudicates **`PARTIAL`**, never `PORT`.

⭑ **Do the 22 candidates first** (`:2115` `pQ_level`→`AU_PQ`, `:2196` `ln_n_level`→`AU_N`, `:2378`
`pcom_gap`→`AU_PCOM_GAP`, `:2470`/`:2472` the world-demand pair→M5 STEP A's, `:2482`
`ln_QN_nm`→`AU_QN_NM_L`, `:3056` `pi_m`→`AU_PI_M`, `:3152` `ln_Q_nm_dem`→`AU_Q_NM_DEM_L`, …) — these
are **adjudication debt on objects the twin already has**, and several were built by M5 STEPS A–E
without their inventory row being updated.
⚠ **Expect some to adjudicate `SUBST` or `PARTIAL` and say so** — a candidate is where the work
starts, not where it ends. ⛔ **If the sweep raises COVERAGE without a single `PARTIAL`, suspect the
adjudication, not the twin.**

Then the **28 `blocker = NONE`** rows as a work-list. ⭑ **`s_bar` (`:2381`) is on it** — §1.-169
measured its port and refused it **only because its counterpart channels were missing**, and the
standing workflow §10 already records that refusal as *superseded by construction*. ⚠ It flips two
unemployment legs and moved `TOTALGAP` the wrong way when last measured; under **G6** that is
disclosed, not reverted.

### 3.3 STAGE 3 — LABOUR AND SLACK  *(~45 unadjudicated rows, 43 LIVE — the largest UNPORTED block)*

`employment` carries **14** `ATTRIBUTED-UNPORTED` legs and `wages` **4** — the biggest single block in
the residue. The spine is production's **live `u_gap` identity** (`:2684`
`-ln_n_level + phi_lfp*lfp_gap`) and the objects around it: `lfp_gap`, `h_gap` (`:2736`), `h_star_gap`,
`u_star_gap`, `nairu_rep`, `u_meas_rep`, `tr_H_real_gap`, `wt_H_real_gap` (`:3375`).

⛔⛔ **G4 IS PAID HERE OR NOWHERE.** `supply.mod:369`'s reduced-form Okun is a **twin-native object
with no production counterpart** — retiring it for production's identity changes what *every*
slack-reading equation sees, so it must land **with** the identity's inputs, never before them.
⚠ **The belief core's own Okun (`AU_U_GAP`, `belief_core_eqns.inc`) is production's `b_u_gap`
(`:2106`) and is CORRECT — do not touch it.** The live and belief laws differing is the Zimic split
working, exactly as `AU_YH_RATIO` / its live twin now do (§1.-188(1.2)).

### 3.4 STAGE 4 — THE VA DEFLATOR, AND THE LAST `DATA:`-BLOCKED CORE STATE

`piQ` is the **only** core belief state `make_belief_core.py` does not emit, on the ground *"the
non-mining VA deflator; the twin AU_PQ is au_cpi (`build_dbase.m:57`)"*. Its absence costs the
`alpha_pc_belief` leg of `AU_PI_GAP` — **disclosed in the core's own comment, which predicts Check B
reads `pibar_au` at ~1.01 and says that 1.01 IS the missing leg.**

⭑ **THE SEARCH HAS A CONCRETE, UNOPENED LEAD `[stated]`:** `data/abs_rba/abs_5206_industry_gva.xlsx`
(sheets `Data1`, `Data2`) and `data/abs_rba/abs_5206_ipd.xlsx` are **both already in the repo**, and
`data/market_sector_gva_splits.csv` already carries the `q_nonmining_market` split the volume side
uses. A non-mining-market VA deflator is plausibly **(current-price non-mining-market GVA) /
(chain-volume non-mining-market GVA)**.
⛔ **NOT CLAIMED: I did not open either workbook.** This is a lead, sized, not a finding —
and this repo has had **three absence claims dissolve under a search in two sessions**, so the search
is worth doing properly. ⚠ **And §1.-186(2)'s twin lesson applies in reverse: a correct absence about
an object nothing needs is still irrelevant — read the equation that consumes `piQ` before building
anything.**

**Pay-off if it closes:** the last `DATA:` core state, `UP-pQ`'s `theta_rer`, and §1.-169's
`pQ_level_nm_cyc` half of the trade object — **three blockers on one series.**

### 3.5 STAGE 5 — THE NOMINAL P*Q OVERLAY AND THE FX / COMMODITY CHAIN
The largest unadjudicated bucket (**~78 rows by a crude keyword split, 66 LIVE — treat the number as
an upper bound, the section labels in the inventory are `.mod` block-comment boundaries and are
coarse**). Depends on STAGE 4 for the deflator. Brings `pQ_level`, `p_*_level`, the `pi_au_*`
decomposition and the `share_*_nom` family.

### 3.6 STAGE 6 — TRADE
`ln_x_level`, `ln_m_level`, `ln_d_iad_e`, the `x_res`/`x_ag` split, `tb_gap`, `ca_gap`, `nfa_bar`.
Several rows are `blocker = NONE` today and ride STAGE 2. §1.-169's trade object completes here once
STAGE 4 supplies the deflator half.

### 3.7 STAGE 7 — THE DOCUMENTATION AND GUARD DEBT  *(no model change; do it in one pass)*
⛔⛔ **CHECKS U, W AND I ARE ONE JOB and have been nobody's since §1.-179** — `S02_overview.tex`
claims **300 parameters** against a live **509**. **Fixing one alone makes the section look current
when it is not.** Plus: Check X `S3:AU_DPOP_BAR` and `S4:hpac_structural`; Check Y's `fiscal.m:36`
(carried nine sessions); and **`eps_s/dwelling_investment_pct`**, the regression §1.-188 caused —
certified −1.1684 @Q4, twin +0.2607 @Q25, now an OPEN DEFECT with a cert-signed lobe at −0.2334 @Q4
(ratio 0.895) that the peak selection does not report.

### 3.8 STAGE 8 — SWEEP, RE-FREEZE, HANDOVER TO M7
Full battery twice; every guard on one tree; re-freeze the parity record and re-hash it (Check W);
regenerate `coverage_inventory.csv` and commit it; **write the M7 equivalence-proof driver.**

---

## §4 ⛔ HOW TO RUN LONG — the operational rules, each from a measured failure

```
zsh dd_twin/run_block_check.sh <block> <tag>   # block -> build_joint -> Check B      ~1 min
zsh dd_twin/run_step.sh <tag>                  # the full battery                     ~5 min
python3 dd_twin/aux/check_frozen_states.py [--negative]   # CHECK F  (+ its control)
python3 dd_twin/aux/diff_legs.py <before.csv>             # LEG VERDICTS, never totals
```

1. ⛔⛔⛔ **NEVER LAUNCH A BATTERY DETACHED (`nohup … &`).** At §1.-188 the launcher exited, the
   harness reported **exit code 0**, and the run was **reaped after the pilot leg**. Run it as an
   ordinary foreground command inside a background task and **poll for the `dd_twin/<TAG>.done`
   token** — the token, not the exit code, is the evidence the run finished.
2. ⛔⛔ **A DIFF AGAINST A STALE ARTEFACT ALWAYS PASSES.** With no `.done`, `diff_legs.py` compared
   the pass-1 legs CSV **to itself** and said *"IDENTICAL"*. ⭑ **Before believing any before/after
   diff, check the AFTER image is newer than the BEFORE snapshot.** This is §1.-183's *"an aborted
   run whose report still said PORTED"* in a new costume.
3. ⚠ **AN INSTRUMENT THAT DID NOT RUN READS EXACTLY LIKE ONE THAT RAN AND FOUND NOTHING.** Check F's
   negative control is `--negative`; `--neg` is silently ignored and the guard returns `PASS`.
   **Confirm a control by its own token line** (`CHECK F NEGATIVE CONTROL: ✅ FAILED as required`).
4. ⛔ **`run_block_check.sh` LOADS `dbase_updated.mat`, written by the PREVIOUS block in the chain.**
   A change to `build_dbase.m` does **not** reach a single-block check — it needs the **full pilot**.
5. ⭑ **SNAPSHOT `dd_twin/parity/equivalence_legs.csv` BEFORE every battery** so `diff_legs.py` has a
   before-image. Judge by **leg verdicts**, never by the totals.
6. ⭑ **ONE MATLAB AT A TIME.** Everything contends for one Dynare install and one dbase.
   ⭑ **But guards, greps, inventory work and adjudication are MATLAB-free** — STAGE 2 and STAGE 7
   are entirely off the critical path and are the right thing to do while nothing is running.
7. ⭑ **Judge by report tokens, not exit codes** (§1.-66). The `M5*_pilot.log` always carries **one**
   abort — the intentional preprocessor-bug probe (§1.-73).
8. ⚠ **A `tail -1` token summary can capture a partial read.** At §1.-188 the pass-2 summary showed
   an interior line of `shock_battery_report.txt` while the file on disk carried the identical
   verdict. **Check the file, not only the summary, before calling a token difference a regression.**
9. ⭑ **Run the whole tree TWICE at every stage boundary**, and record both.

---

## §5 THE RUN LEDGER
Create `dd_twin/aux/m6_run_ledger.txt` at first use; append one line per stage:
```
<stage> | <date> | <verdict LANDED/BLOCKED/KILLED> | COVERAGE | TOTALGAP | INSIDE | CheckB MEAN(LIVE) | <what was left, and for whom>
```
⭑ **It is a hand-maintained record of RULINGS AND RESIDUE, never of values** — the register's own
taxonomy. Model state is looked up, never read from here.

---

## §6 ⭑⭑⭑ TRAPS ALREADY PAID FOR — read before touching anything

1. ⛔⛔⛔ **A BLOCK-WIDE COMMON FACTOR LOOKS EXACTLY LIKE A PER-STATE SIGNAL.** §1.-186 derived a
   100× unit finding from the STATE's scale and never checked the CONSUMERS; it was wrong.
   ⭑ **Before acting on any scale — or trend — finding, check what READS the object.** §3.1's own
   warning is this trap's newest form.
2. ⛔⛔ **THE EQUATION AND THE HISTORY MUST AGREE.** New laws with old proxy histories broke WALL 1
   twice. Any repoint of a state repoints its **constructed history** too.
3. ⛔⛔ **THE dd/PF CONTAINER FORBIDS ONE RESIDUAL IN TWO EQUATIONS** — `calibrateresiduals` aborts.
   The answer is a one-line carrier read at production's loadings (§1.-187(5)).
4. ⛔ **READ THE VALUE, NOT THE COMMENT** — `chi_ivmcap = 1` while production's own comment calls 0
   the default.
5. ⛔ **READ THE EQUATION, NOT THE SERIES NAME.** §1.-186(2): a correct absence about an object
   nothing needed. ⭑ Its twin: **read the estimator, not the equation.**
6. ⚠ **A PIN WITH A WRITTEN EXPIRY MUST BE RE-ADJUDICATED, NOT CARRIED.** Two have now expired
   exactly on schedule (`AU_QN_NM_L`, `AU_YHAT_NM`). **Grep `twin_claims_pin.txt` for expiries
   before each stage.**
7. ⚠ **A GUARD THAT CAN NEVER GO GREEN TRAINS YOU TO IGNORE IT** — and **a negative control that
   silently stops firing is worse.** §1.-188 caught one that named a state the step was renaming.
   ⭑ **When a stage renames or retires a state, grep the guards for it.**
8. ⚠ **CHECK R'S FIX IS TO REPHRASE, NOT TO PIN.** It has caught this author's own documents in
   three consecutive sessions; twice the offender was an **equation tag written as if it were a
   model object**.
9. ⚠ **CHECK YOUR PRE-REGISTRATION AGAINST ITSELF.** §1.-188's §3 table contradicted its own §2
   refusal until it was corrected before implementing.
10. ⭑ **A WEIGHT SAYS HOW MUCH A SLOT MATTERS; IT DOES NOT SAY WHETHER THE SUBSTITUTE BELONGS IN
    IT** — and now its sibling: **a `sd` says an object is the right size; only a TREND says it is
    the right shape.**

---

## §7 WHAT IS **NOT** IN THIS PROGRAMME
⛔ **No re-estimation** (§1.-136; that is M8) — **G5 exists so no session stops to re-confirm this.**
⛔ **No ratchet re-pinned, in either direction** (G7). ⛔ **Production (`dynare/`) is READ-ONLY, never
run, never written.** ⛔ **No object substituted for a missing one** — G3(c) is refused for exactly
this reason. ⛔ **No commit, push, branch or stash unless the principal asks.**

## §8 NON-NEGOTIABLES
Mark claims `[stated]` / `[inferred]` / `[assumed-absent]`. **Pre-register before editing** (P3.a),
with predictions, kill clauses, and a control shown to FAIL on a negative control. Comparator bands
are WARNINGS; **gate walls BLOCK**. **Record a kill as fully as a landing, and report what got WORSE
as prominently as what improved. When a measurement refutes something you published — including in
this document — WITHDRAW IT IN THE RECORD.** ⭑ **And do not stop for anything not on §2.**

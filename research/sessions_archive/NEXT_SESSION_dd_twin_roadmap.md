# NEXT SESSION — dd-twin ROADMAP TO CUTOVER (multi-session driver; §1.-85 baseline)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: 20b4c6e6 (WORKING TREE DIRTY — §1.-85 uncommitted) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-08-21 -->

**What this file is.** The standing driver for finishing the dd/PF migration. It covers
everything left between "the twin has a certified forward regime" (§1.-85) and "production
is cut over". It is designed to be re-used: **each session, work the FIRST stage in the
ledger not marked DONE**, then update the ledger line with the register entry that closed
it. One stage — usually one sub-item — per session; the staging discipline (§1.-78's
lesson) applies at roadmap scale too.

**How to invoke:** "read and implement research/sessions_archive/NEXT_SESSION_dd_twin_roadmap.md" — the
§1.-83..85 delegation continued. Delegated-implement freely inside a stage; the ⛔ PRINCIPAL
CHECKPOINT items are different: there the session's deliverable is a decision memo and a
STOP — present the evidence and the options, take no ruling silently.

**Read first, in order:** register §1.-85 (and the [dd-twin] chain §1.-68..84 as needed);
`dd_twin/README.md` (top-to-bottom once per fresh context — it is the trap ledger);
`research/model_build/dd_twin_port/dd_twin_scoping_2026-08-20/SCOPING_dd_twin.md` (the ratified plan this roadmap
executes); the FINDINGS of whichever stage was last worked. Memory:
`project_dd_twin_leg_c_horizon_2026_08_21` and neighbours.

---

## Hard rules — unchanged, restated once so no stage can shed them

Production untouched and authoritative until cutover (§1.-68); R6 holds everywhere — a PF
path certifies EXISTENCE only, never parity or uniqueness; no pin, battery item or
conformance verdict may cite one where a stochastic object exists. NEVER
commit/push/branch/stash — the human commits. One change at a time, measured; decision
rule pre-registered in `research/<topic>_<date>/` BEFORE each run and not edited after.
Every new wall needs a visible-failing negative control. Comparator bands WARN, gate walls
BLOCK (2026-08-18 ruling). Claims `[stated]`/`[inferred]`/`[assumed-absent]`. Register
entry per session, memory updated, this file's ledger updated.

## THE LEDGER (update in place; newest state wins)

| stage | status | closed by |
|---|---|---|
| 1. PF parity exhibits (§6.2 / §6.3 / PF-§6.5) | **DONE** | §1.-86 (2026-08-21) — §6.2 MEASURED (misses attributed to the absent belief layer, feeds stage 3); §6.3 ALL WALLS PASS; §6.5 machinery PASS, reversion walls outlasted by T_ec (stage-6 wall-design note). ⚠ New stage-3 scope item: the MCE transform covers PAC hosts only — the 10y/FX do not anticipate (E3 measured). |
| 2. ⛔ Checkpoint A: three stacked rulings | **DONE + EXECUTED** | Ruled at §1.-87; **executed at §1.-88** (2026-08-22): trend-ON default live (3rd-decimal re-baseline only), ruled T_valid criterion live (Q400, control fires, T2/T3 preserved), ladder report-only (LEG C sole wall, 1.151e-04). Full battery green-or-attributed; before/after in `research/model_build/dd_twin_port/dd_twin_trend_flip_2026-08-22/`. New standing machinery: `pf_solve_ramp` (cold flat guesses DIVERGE trend-ON — measured). |
| 3. Belief-layer state port (⛔ Checkpoint B gates the build) | **RULED at §1.-89**; kill LIFTED at §1.-95. **Session 1 (consumption) DONE** — backward parity 71.55 → **84.79 %**, twin-PF **37.4 → 46.1 %** (P-B confirmed). **Session 2 (`ih`, dwelling) DONE at §1.-96** — full K-ladder green first attempt (WALL 12 at exact machine zero, WALL 6 ratio 1.882, K6 `T_shk` 346, K7 `PF PHASE-2: PASS`), zero downstream contamination; the one live constructible leg (`a_ih_hd` on `hd_gap`) ported, `a_ih_ph`/`a_ih_pnew` disclosed absent for want of a house-price index and an IH deflator. ⚠ **P-A REFUTED**: the monetary dwelling leg moved only 31.24 → 31.47 %, because scarcity is a slow negative feedback that OFFSETS a tightening — the port's value is a channel that did not exist (`hd_channel_probe`: +0.123 pp on a population shock against **exactly 0** with the loading zeroed). **Session 3 (`ib_nm` + `pQ_nm`) DONE at §1.-97** — `ib_nm` VERIFIED a **NULL PORT** (`ib_hat` has exactly two drivers, both already twin components; its 0.9355 miss is the §1.-79 **D2** weak-rate debt, and the rate channel was MEASURED live at 13.6 % of the peak against the accelerator's 87 %), and the verification caught a tracked parity artefact asserting *"THERE IS STILL NO TERM STRUCTURE IN THE TWIN"* five sessions after §1.-74 built one. `pQ_nm`'s `a_pQ_pi` component ported, full ladder green, zero downstream contamination. ⚠ **P-A refuted again** (inflation peak moved 1e-6 %/q) and the reason is measured: in a **block-diagonal** companion the minted h is a function of the state's own perceived persistence, and `au_pq_pigap_ar_L1` = 0.209 — so a live weight buys almost no forward sum. **§1.-98 (same session, principal-directed follow-ups)**: the twin gets its **Check E analogue** — `dd_twin/aux/check_twin_claims.py` (**Check T**), whose FIRST RUN found four more live stale claims including a `prices.mod` paragraph arguing against wiring a channel live since §1.-74; all four price-target weights **derived** from `model_object.json` (`a_pQ_y_w` had drifted 5.9e-04); and **`a_pQ_u` settled by WALL 6 and KEPT** at ratio 1.268e-03 on a rule committing both ways, so `pQ_nm` went three components → **six** and every live loading in its precondition table is now declared. ⚠ P-U2 refuted. **Session 5 (`n_nm`) KILLED AT K7 AND REVERTED at §1.-99** — `a_n_pop` = 1 (the LARGEST loading in `n_hat`) became constructible when §1.-96 built `AU_POP_L`, and the port reached K6 green with WALL 13 at exact machine zero and the block's strongest WALL-6 row (3.793); K7 died because the near-unit-root component (perceived ρ **0.9863**) halved the host EC (0.0717 → 0.0305), slowing the PESTAR fixed-point contraction 0.9097 → 0.9501 until the terminal condition stopped solving to the correctness wall. ⚠⚠⚠ **The pre-registered stationarity kill clause (≥0.99) did NOT fire, by 0.0037** — not restated retrospectively; the kind-ll persistence ceiling is now BRACKETED BY MEASUREMENT at (0.9775 works, 0.9863 does not). ⛔ Four options for the principal in the memo. **Session 6 (trade) — NULL PORT at §1.-100, and THE BLOCK ROLLOUT IS COMPLETE.** Production's trade blocks are NOT PAC blocks (`dln_x` is a plain EC equation, `dln_m` a composite), so there is no belief-layer state to port; imports' three EC drivers all have twin counterparts, and exports' two unconstructible ones (`w_x_res` = 0.5158 on mining capacity, `w_x_ag` = 0.1 on agriculture — 61.6 % of the weight) were **already accurately disclosed in the block**. All six production PAC blocks are now read and adjudicated. **R-B3(a) PROBED AND KILLED AT K6 (§1.-101)**: the model-consistent EH 10y is feasible in the harness (PESTAR unchanged, LEG B 7e-16, anticipates dated shocks 0.4020 → 0.2915) and fails LEG C at 1.510e-03 on the drifting-policy-gap substrate (D1/D3); option (b) is PERMANENT, D2/D4 are DISCLOSE-CONDITIONAL (re-runnable if D1/D3 are paid). **STAGE 3 IS CLOSED.** ⚠ Per block, read the LIVE target's loadings from `au_pac.mod` — `ih`'s rate/inflation/slack legs are all ZERO, so a composite built by analogy with consumption would declare the wrong states. | sessions 1–6: §1.-95..§1.-100 |
| 4. Estimation in the twin's own space (scoping §7) | **DONE at §1.-102** — the machinery (seeded NLS hosts, `dyn_ols` targets, `sur` pairs, generated mint, `dyn_ols` non-PAC) was built during stages 0–3; the exit criterion is now a GUARD: `dd_twin/aux/check_provenance.py` (**Check V**) — 240 live parameters, ESTIMATED 49 / IMPOSED 29 / PORTED 20 / MINTED 142 / **UNTAGGED 0**, every tag on the live value. First run found a 12-session silent port (`au_ibm_leff`) and a tag on a non-live value (`au_rkb_ar_L1`, perceived vs realized under one name); both fixed at the generator. | §1.-102 |
| 5. Debts: pay-vs-disclose adjudication (⛔) then the payable ones | **RULED at §1.-91**; **D5 PAID at §1.-94** (the generalised scale-hygiene pass: `S_max` 2.73e+08 → 2.73e+05, 0 of 162 above the typed 1e-9, `T_valid` 400 → 520). **D1-NAIRU** RE-SCOPED at §1.-103/-104 and then **PARTLY DISSOLVED at §1.-105**: the "+6 % boom" that motivated the re-scope is **the projection's residual convention, not economics** — so the boom is *not* evidence of a D1 defect, and the §1.-104 attribution of it to targets outrunning potential is superseded. ⚠ **D1's actual economics debt (the gap-identified, circular NAIRU, §1.-76) is untouched by that and stays unpaid.** ⚠ **§1.-101's R-B3(a) kill was attributed to D1/D3 and that attribution is REFUTED (§1.-108)**: on the carried-residual baseline LEG C reads 1.240e-02 against the 1.510e-03 that killed it — removing the drift made it **worse**. Option (b) permanent, for a measured reason. — stays unpaid ECONOMICS, re-sized under the live port (Y_GAP +5.8 %, U_GAP −4.54 pp at Q346 from +10 % pcom — a comparator, not a wall). **D2/D4** ride the ruled R-B3(a) probe at stage 3's financial/FX step. **D3** disclosed, and it bounds the §1.-94 fix to ~Q460. **D6** at the next production touch. **NEW at §1.-95**: the PF stopping rule normalises by `max|endo|` while the correctness test normalises per equation (ratio ~87 here), so `TOL_REL` = 1e-12 leaves ~12 % margin on the tightest §6.3 solve; a per-equation stopping rule is the principled answer and `options_.dynatol.f` cannot express one. Named, not fixed. ⛔⛔ **PROMOTED AT §1.-115 FROM "NAMED, NOT FIXED" TO THE ACTIVE BLOCKER**: it is what kills the ruled `hosts`/12 convention flip. The shocked PF solve stalls at ramp rung T = 100 with `relres` **1.346e-11 — INSIDE the 1e-10 correctness wall** — because `absres` 2.047e-09 never gets under `dynatol.f` 1.526e-09. One ∞-norm scalar cannot be tight where LEG B's `AU_PQ_O` residual lives and loose where the shocked rung's does, and **D-WINDOW is empty over six `tolrel` rungs** with an implied band ~4 % wide. **This is now D7 and it is the payable object between the twin and a non-artefact level exhibit.** ⭑⭑⭑ **AND IT IS NOW MEASURED PAYABLE (§1.-116)**: a prototype per-equation rule (`pf_solve_pereq.m`) converges in 3 bursts where the ∞-norm rule fails at 201 iterations, delivers all four `hosts`/12 solves with **LEG C 7.539e-05** [superseded — 6.988e-06 after §1.-137's port], and moves the shipped `none` control by **0.00 %**. ⭑⭑⭑ **AND IT IS PAID AT §1.-117** — adopted on the ramped path (three call sites, not `pf_solve_twin`'s sixteen), battery-clean, with every residual bit-identical under the shipped convention. `pf_solve_twin`'s direct call sites deliberately keep the ∞-norm rule. | §1.-94 (D5), §1.-95 (the new one named) |
| 6. Cutover mechanics (scoping §6 tail + §8) | OPEN — ⚠ **THE §1.-103 BLOCKER IS DIAGNOSED, NOT CLEARED** (§1.-104..108). The "+6 % boom" is **NOT economics**: it is `twin_baseline` zeroing every residual from Q1, which teleports each block to its fitted target (mining's sits at **2.04× actual** at launch) and makes the projection a sprint to the model's own fixed point. Carrying the PAC **host** residuals gives `Y_GAP` **−0.005 / U_GAP +0.38 pp / I_GAP −0.07 %/q` and **WALL T7 PASSES**. ⛔ The convention **cannot ship yet**: it costs the PF solve **4–5 orders of accuracy**, entering at the **terminal-condition fixed point** and propagating through `PESTAR` (§1.-107 and §1.-108, two independent probes; the economics is invariant to 3 decimals). **PASSES 6-9 ARE DONE and the object is now LOCATED, not just named** (§1.-109, §1.-110). The cost is **real conditioning** (normalisation-artefact hypothesis refuted: scale falls 1.91× while |R| rises 5.5e4×) and it is **not D3** (`hosts_real` is *worse*, 2.204e-10). Split by horizon it is **ONE boundary wedge reaching ≈250 quarters back**, decaying at the twin's own **(1−ec)·β = 0.9584 ⇒ ec = 0.0221** (the wage host): INT Q1-380 **2.976e-11**, TERM **6.945e-11**, **LEGC Q1-100 4.458e-16** — so it is neither a truncation statistic nor a global degradation, and **LEG C's 8× is a `PESTAR`-VALUE debt, newly named, not residual-field contamination**. ⛔⛔ **THE FIRST-NAMED REMEDY IS BLOCKED BY A NEW AND UNRELATED FACT**: the **SHIPPED** `none` control does **not** solve to the PF wall at the ruled `T_valid` = 520 (relres **8.622e-07** vs 1e-10, all of it in ONE quarter, Q520, in `PE_MCE_AU_W`; Q1-500 at 2-4e-16), and under `hosts` the leg does not even seed (9.514e-10). `T_valid` = 520 was a **demand-share** ruling and nothing had measured PF solvability there. Refuted along the way: B-b (**on sign** — the wage slack leg amplifies), B-c as a lever (needs ×25 of ported/imposed numbers), B-a (closes 81 %, still fails), the §1.-104 feedback loop as the gain, and **§1.-101's D1/D3 attribution of the R-B3(a) kill** (removing the drift made LEG C **8× worse**). ⭑ **AND THE Q520 BLOCKER IS CURED, AND WAS NEVER THE CONVENTION** (§1.-111, shipped `res_carry='none'` throughout): `tolrel` 1e-12 → **1e-14** takes 2T = 520 from **8.622e-07 to 6.612e-16** while 2T = 400 stays at the floor (4.926e-16); 1e-16 diverges at both, so the range is bounded and 1e-14…1e-16 is untested. The mechanism is **warm-start × loose ∞-norm wall** — `dynatol.f = tolrel·max|endo|` grows 9.3× with the horizon and Newton's SECOND iterate is already inside it (`iter` 2 vs 4), while the 520 **seed** under the same wall reads 6.595e-16. ⛔ **NOT ADOPTED**: `TOL_REL` moves the stopping rule of every PF solve, so it is a **re-pinning pass** across every leg, control and shipped alike, with rule N's kill clauses. ⭑⭑ **THE RE-PIN IS EXECUTED AND THE HORIZON REMEDY WORKS** (§1.-112, §1.-113). `TOL_REL` **1e-12 → 1e-13** is LIVE (uncommitted), battery-clean on every restated kill clause — eleven tokens unchanged, LEG C **1.177e-04 bit-identical**, all eight twin-PF IRF peaks bit-identical, backward half 0 non-stamp lines — and it **pays §1.-95's own named §6.3 margin debt** (SR/E2 8.78e-11 / 9.08e-11 → **4.40e-16 / 5.18e-16**). Usable window [1e-12, 1e-14]; one disclosed cost (a report-only T = 60 ladder rung). With 520 reachable, the wedge is measured to be a **FIXED BOUNDARY PROPERTY THAT TRANSLATES WITH T**: `q(T)` 6.945e-11 → **7.255e-11** (invariant) while the fixed **Q1-400 window goes 6.945e-11 → 4.360e-13** against a blind point prediction of 4.2e-13 (**3.8 % out**), crossover Q143 → Q254. ⛔ **ONE PF QUESTION LEFT: LEG B** — §1.-107's actual kill (5.153e-10), never re-tested under either the new tolerance or the reachable horizon. ⛔⛔ **AND LEG B — §1.-107's ACTUAL KILL — IS VOID ON THE CURRENT HARNESS** (§1.-114): reproduced to four digits at `tolrel` = 1e-12, then **4.417e-16** under §1.-112's re-pin. **THE PF BLOCKER CHAIN IS NOW MEASURED OUT**: LEG B void; the no-shock fixed point passes and always did; §1.-108's LEG C 8× is a `PESTAR`-VALUE debt whose own window is at the floor; the wedge is horizon-invariant with a Q1-400 window of 4.360e-13 at 2T = 520; D3 / normalisation-artefact / truncation / global each refuted with their own measurement. ⚠⚠ Two caveats travel with it: the **passing point is NOT robust** (legs C and D, small perturbations, neither converges) and **adoption is a RE-PINNING pass** (business investment's monetary peak moves 23.3 %). ⛔ **THE ONLY THING LEFT IS THE RULING** — `DECISION_RULE_H.md` clause 1, reserved before the answer was known and honoured by TEN passes. ⛔⛔ **THE RULING WAS GIVEN AND THE FLIP IS KILLED** (§1.-115). The principal ruled course **(a)** (`hosts`/12 ships, WALL T7 not re-scoped); the pre-registered pass ran it with a CLEAN reproduction control (eleven tokens verbatim, 0 non-stamp lines) and **K5 fired twice** — `pf_phase2_probe` **FAIL** with LEG C = **NaN**, `rb3a_probe` token gone — reverted bit-for-bit. ⭑ It DID deliver: `WALL T7 = -0.00507 : true [superseded — −0.00379 after §1.-137's port]`, **`PARITY 2: ALL WALLS PASS` for the first time**, pilot gate bit-identical, every sign wall intact, staged rows bit-identical, and §1.-112's disclosed T = 60 cost repaid. ⚠⚠⚠ **THE KILL IS NOT WHAT TEN PASSES WERE LOOKING AT**: `pf_phase2_probe` needs **FOUR** solves and prints diagnostics for **ONE**; the two that die are the **SHOCKED** ones, at ramp rung T = 100, and they die by **stopping-rule NON-CONVERGENCE WHILE CORRECTNESS IS MET** (`relres` 1.346e-11, INSIDE the 1e-10 wall; `absres` 2.047e-09 vs `dynatol.f` 1.526e-09). **§1.-114's LEG B is the UNSHOCKED solve** — true, still true, never sufficient; a **SCOPE** instance of the §1.-111 pattern rather than a threshold one. ⭑⭑ **THE CONVENTION FLIP AND §1.-112's `TOL_REL` RE-PIN DO NOT COMMUTE** (2x2, both prior records reproduced to four digits): 1e-12 → 4 of 4 converge but LEG B fails correctness at 5.153e-10; 1e-13 → LEG B 4.417e-16 but the shocked pair stalls. **D-WINDOW EMPTY over six rungs**; the transition is **ONE Newton iteration** (relres bit-identical at 5.153e-10 across four rungs, `iter` 4,4,4,4, then 5) and the implied band is **~4 % wide** against §1.-112's ruled **two-order** margin. ⛔ **THE MENU HAS CHANGED SHAPE**: no longer (a)/(b)/(c) but **pay §1.-95's per-equation stopping-rule debt, or take course (c) and disclose**. Course (b) UNMEASURED at 1e-13, recorded as such. ⭑⭑⭑ **AND THE DEBT IS PAYABLE — THE PROTOTYPE DELIVERS THE RULED CONVENTION** (§1.-116). Course (b) closed first (`hosts_real` D-WINDOW EMPTY; its `PESTAR` fp is **2.204e-10** at every rung, so it fails BEFORE the four solves; ⭑ and **`AU_PQ_O` @Q100 stalls under BOTH conventions even though `hosts_real` DROPS `res_AU_PQ`** — the obstruction is the ∞-norm wall meeting a shocked path, not the carry set). Then `pf_solve_pereq.m`/`pf_solve_ramp_pereq.m` (NEW, nothing calls them) run Dynare's Newton in bursts and apply `d.relres` — the correctness test, which already existed — as the STOPPING rule between them: **all four `hosts`/12 solves CONVERGE and LEG C = 7.539e-05 [superseded], §1.-107's EXACT value**, with the `none` control at **0.00 %**. ⚠⚠⚠ Two passes, because PASS 19's own code ran §1.-111's mechanism BACKWARDS (target at EVERY ramp rung → worse warm start → the T=400 pair stalled at 2.357e-10, WORSE than the ∞-norm rule); `mid_pereq = 0` fixes it and PASS 20 scored **5 of 5**. ⚠ Also recorded: **D-FLOOR, a predicate written in this session's own rule, could not be satisfied by the floor it named** (7th §1.-111 instance). ⛔⛔ **NOTHING ADOPTED — a solver-wide stopping-rule change is a re-pinning pass, and it is TWO defaults (solver + convention), so the STAGING is itself a ruling.** Driver `research/sessions_archive/NEXT_SESSION_dd_twin_stopping_rule.md`; memos `FINDINGS_{P16,P18,P19,P20}.md` ⭑⭑⭑ **AND THE RULE IS NOW ADOPTED ON THE RAMPED PATH** (§1.-117, solver-first staging): `pf_solve_ramp` runs each rung until its per-equation residual **stops improving** — no stopping tolerance at all — and the caller's unchanged 1e-10 wall is the only test. Battery: **all eleven tokens unchanged, 0 non-stamp lines in 8 of 11 reports**, LEG C 1.177e-04, the eight twin-PF peaks and the staged rows **bit-identical**, every negative control still firing, **no measurable slowdown** (49 s vs 59 s). ⛔ PASS 21 was killed first by its own **loose inner wall** (`rb3a` K3 738x looser but still inside the 1e-10 wall — **eleven green tokens would have shipped it**); the transferable device is **clause 10**, an accuracy-regression clause a token-only check cannot express. ⛔ **NEXT: the convention flip is now a CLEAN SINGLE-CHANGE successor** on a battery-proven solver. Driver `research/sessions_archive/NEXT_SESSION_dd_twin_stopping_rule.md`; memos `FINDINGS_{P16,P18,P19,P20,P21_P22}.md` ⭑⭑⭑ **AND THE FLIP IS DELIVERED** (§1.-118): `res_carry='hosts'`/`res_window=12` is **LIVE**, **`WALL T7` +0.06330 → −0.00507 : true**, **`PARITY 2: ALL WALLS PASS` for the first time in this chain — and WALL T7 was NEVER TOUCHED**; LEG C 1.177e-04 → **7.539e-05 [superseded]** (better); staged rows and the pilot gate bit-identical; every sign wall and `fx_ok` hold; **7 of 7 predictions held, no kill clause fired**. The §1.-103 blocker is **CLOSED**. ⚠⚠ Four caveats ship with it and are written at the site: a change in T7 under this convention is **not a change in the model**; the passing point's neighbourhood is **thin**; the convention hard-codes a fitted mis-specification into every forward exercise; and `res_decay` stays 1.0, so the launch disequilibrium is carried forever — the decay legs H4/H5 were **never ruled**. ⚠ The §6.2 exhibit is **re-pinned** (business inv −0.0703 @Q11 → [superseded §1.-137] −0.0783 @Q12; parity-1 +14.88 %). Memos `FINDINGS_{P16,P18,P19,P20,P21_P22,P23}.md` Driver `research/sessions_archive/NEXT_SESSION_dd_twin_cutover.md` ⭑⭑⭑ **AND STAGE 6 HAS STARTED** (§1.-119): the twin gets its **Check P analogue** — `dd_twin/aux/check_twin_irf.py` (**CHECK U**), S1 an explicit IRF-claim registry and S2 a declared-defaults ratchet, both **seen failing** on a planted defect — and the sweep that built it found **16 stale live claims**, all corrected at the generator, battery-clean (11/11 tokens, every achieved residual bit-identical). ⛔⛔ **The worst was the §6.2 exhibit's ATTRIBUTION PARAGRAPH — the artefact the wall ratification reads**: it promised the misses *"close at stage 3"* when **stage 3 closed at §1.-100 and they did not**, and repeated the *"no term-structure channel"* claim §1.-97 had already refuted in the report it cites. ⚠⚠⚠ **A report's attribution paragraph is where a ruling is actually decided, and it is the least-guarded text in the project.** ⛔ **THE WALL RATIFICATION IS PREPARED AND WAITING** (`research/model_build/dd_twin_port/dd_twin_cutover_2026-08-23/DECISION_MEMO_walls.md`): **15 of 15 magnitude legs outside their wall** (twin-R0 15×–148×, twin-PF 11×–19×) while **SIGN passes 15 of 15** and every structural wall is green — and what remains absent is now **largely PERMANENT** (`yh_ratio_hat`, `a_ih_ph`/`a_ih_pnew`, `n_nm`'s K7-killed population leg, exports' 61.6 %), so **no scheduled work closes the gap**. Four options costed, **C recommended** (structural wall + magnitude demoted to comparator) with its cost stated: the twin would ship with **no blocking test that its responses are the right SIZE**. **`res_decay` = 1.0 is in the same memo, still unruled.** ⛔ **NO WALL CHOSEN — the session stopped at the memo.** ⭑⭑⭑ **AND THE RULING WAS GIVEN AND EXECUTED** (§1.-120): **option C is LIVE** — the parity magnitude walls are **comparators**, the 1e-2 / 5e-2 bands retained and printed, the tokens forbidden from reading a bare pass. ⚠⚠ **THE TWIN NOW SHIPS WITH NO BLOCKING TEST THAT ITS RESPONSES ARE THE RIGHT SIZE**, written at both sites. `res_decay` = 1.0 **ruled explicitly**. No measurement moved. ⚠⚠⚠ **AND THE MEMO THE RULING WAS TAKEN ON CONTAINED A FALSE CLAIM I PUT THERE** — *"PHASE is exact on both investment legs"*, false when written (`git show 6d4a5587`), read out of the same report's summary in the pass whose whole finding was that summaries contradict their own walls. **So phase was NOT demoted** — it stays TIER 2, blocking and red, and goes back to the principal. **Check U gains SECTION 3** (intra-report consistency), which catches all three historical instances **unaided, on untouched report vintages**. ⭑⭑ **AND DRIVER §3(5) IS ANSWERED** (§1.-121): the thin-neighbourhood caveat is **HALVED, not retired** — `pf_legb_probe` LEG C (`PESTAR` at 2T = 520) **now converges** under the §1.-117 per-equation rule (201 iters/1.143e-11 → **4 iters/4.635e-16**), LEG D (its own fixed point at T = 200) is **bit-identical** and still does not; the `absres/dynatol.f` ratio separates them (1.098 wall-bound vs 2.483 never-reached-the-wall). ⛔⛔ **P26 died on its OWN control** — `pf_solve_pereq.m:74` overrides any caller's `tolrel` **unconditionally**, so a reproduction control that pins a tolerance is **retired by construction** (9th D-FLOOR instance; P26's K1 imported it, making 10). ⛔⛔ **And thirteen more control arms were found vacuous**: `NONE = struct('trend',true)` inherited `res_carry`, which §1.-118 made `'hosts'` — fourteen arms silently comparing `hosts` against `hosts`. All pinned; **Check U section 4** enforces it. ⭑⭑ **AND DRIVER §3(2)+(3) ARE ANSWERED** (§1.-122, `pf_coexist_probe`): **`TOL_REL` is NOT load-bearing** on any live legacy solve — `absres/dynatol.f` 0.001–0.011, Newton overshoots the ∞-norm wall by 100–1000× — and the per-equation rule returns **bit-identical `relres` on all four** (factor 1.000). ⛔⛔ **BUT EXTENDING IS NOT FREE: 1 of 4 solves FLIPS ITS `ok` FLAG AT UNCHANGED ACCURACY**, and `pf_gates_twin.m:58` gates on `d.ok` — so an extension fails a gate without losing accuracy, and its real cost is a **gate-semantics rewrite**, invisible in every residual. ⭑ **§3(3)'s control gap is CLOSABLE**: a per-equation analogue at `outer_max = 1` fires (`relres` Inf). ⚠⚠⚠ Run 1 **diverged on a recorded trap** — cold `pf_solve_twin` at T = 200, §1.-88's "cold flat guesses DIVERGE trend-ON"; **a probe that reproduces the CALL but not the SEED is not measuring the shipped object.** ⭑⭑ **AND STAGE 6's PREPARATORY WORK IS DONE** (§1.-123): the **parity record is FROZEN and HASHED** (`dd_twin/parity/frozen_parity_record/` + `MANIFEST.txt`, **Check W** with three visible-failing controls; `SEALED: no` until cutover, when drift turns from a NOTE into a FAILURE), and the twin **has a model object** (`twin_model_object.json`, **129 endo / 47 exo / 240 param** against production's 430/92/735, to production's OWN schema). The scoping doc's re-point line is now a **table**: 4 of 6 consumer checks are schema-READY (a path edit), `check_target_convention` reads `au_pac.mod` directly (larger), `check_satellite_fidelity` **collapses** by scoping §6 — with the **semantic** question listed per check, because that is the part no schema check answers. ⚠⚠⚠ The sweep's first draft counted a **mention** as a **read** and returned READY for a check that reads no model object at all — CLAUDE.md's `find_dead_names` failure exactly; detection now runs on the **AST** and the table is cross-checked against it. ⛔⛔ **THE CUTOVER ITSELF IS NOT EXECUTED**: §4 items 2/4/5 hand production's role over and stay with the principal. ⛔⛔ **AND THE REMAINDER IS DELEGATED** (2026-08-23): the three reserved items are now DECIDED COURSES in **`research/sessions_archive/NEXT_SESSION_dd_twin_FINISH.md`**, the run-to-completion driver — invoke it every session until its §1 DEFINITION OF DONE (seven falsifiable criteria) is met. ⭑ Its §5 closes the **solver extension NEGATIVE** on §1.-122's measurement (buys nothing, costs a gate-semantics rewrite). ⚠⚠⚠ Its §0 lists what the delegation does **NOT** cover — no wall widened, no blocking test demoted except by Stage 1's measured route, production untouched until Stage 6, nothing committed. | §1.-104..123; ➡ **`NEXT_SESSION_dd_twin_FINISH.md`** — stages 1-7, DONE defined in its §1 |

Stages 1 and 2 are independent — if a session cannot run MATLAB long enough for stage 1's
exhibits, stage 2's memos are a legitimate alternative. Stage 3 must not start before its
checkpoint; 4 depends on 3 for belief companions but its host/target legs can start after
1; 5's adjudication memo can be drafted any time; 6 is strictly last.

---

## STAGE 1 — the PF parity exhibits (delegable now)

**Detailed brief: `research/sessions_archive/NEXT_SESSION_dd_twin_pf_parity.md` — use it as written**
(read-first list, traps, battery tokens including the flipped `PF PHASE-2 PROBE: PASS`).
Summary of scope: (a) §6.2 twin-PF vs ll-R1/R2 monetary 100bp IRF per regime-analogue via
the §1.-66 G1 chain; (b) §6.3 E2 double shock + E3 forward guidance, regime-ranking flips
and no-FG-puzzle shape; (c) PF half of §6.5 — zero-path exact, jumper reversion,
permanent-shock I(1) parking (LEG C already is the horizon wall; do not duplicate it).

* Run **report-first** against the provisional 5e-2 wall — the wall is ratified at
  cutover (stage 6), so a miss is DISCLOSED, adjudicated per-block, never tuned away.
* The open question stage 1 answers: forward/backward consumption ratio is 0.374 —
  whether twin-PF lands within 5e-2 of ll's forward regimes is genuinely undecided.
* Every forward number carries the §1.-85 horizon disclosure (~1.2e-04 relative) and R6.
* **Exit criterion**: all three exhibit sets measured with pre-registered rules, register
  entries written, misses (if any) disclosed with per-block adjudication — NOT necessarily
  all green. A red exhibit is a stage-1 finding that feeds stage 2/5, not a blocker to
  marking stage 1 DONE.

## STAGE 2 — ⛔ PRINCIPAL CHECKPOINT A: the three stacked rulings

Deliverable: **one decision memo per ruling** (`research/<topic>_<date>/DECISION_MEMO.md`),
each with the evidence already on file, the options, the cost of each option, and a
recommendation — then STOP and ask. No ruling is taken by a delegate. The three:

1. **`opts.trend` default flip** (§1.-84(8)): the recorded blocker (nominal spiral) is
   GONE; the cost is that the flip re-baselines EVERY gate and parity wall at once. If
   ruled ON: execute as its own session — full twin battery re-run, every wall re-read,
   one deliberate pass, before/after published (the §1.-82(17) prohibition pattern).
2. **The fine-partition `T_valid` wall redesign** (§1.-84(5)): fine Q59 vs coarse Q520;
   the [0.5×,2×] band grazes mining's settled 2.01× transition. Candidates: band on the
   PARKED share, or exit-without-settling. Whatever is ruled, T2/T3 availability at the
   fine horizon must be re-read under the new criterion, and the new wall needs its
   visible-failing negative control.
3. **The ladder-criterion restatement** (§1.-85(4), new): monotone-|steps| tests |·| of a
   signed, repeatedly-stalling object (stalls measured at rungs 100 and 180). Candidates:
   a signed-error criterion, or an error-vs-reference envelope. Note in the memo: LEG C's
   own G3 form does not have the defect and now passes — the ladder is belt-and-braces,
   so "retire it to report-only" is a legitimate option to present.

## STAGE 3 — the belief-layer STATE port (the known hard part, scoping §4 block 6 + §5)

> **STATUS: STAGE 3 IS CLOSED (§1.-101) — the R-B3(a) probe KILLED at K6, option (b) permanent.** Historical: the BLOCK rollout completed at §1.-100 and one item remained — the ruled **R-B3(a)**
> financial/FX MCE extension — and it has its own brief:
> **`research/sessions_archive/NEXT_SESSION_dd_twin_rb3a.md`**. The retired rollout driver
> (`NEXT_SESSION_dd_twin_stage3_rollout.md`) is kept as the record of the per-block method.

**⛔ CHECKPOINT B first, no build before it**: the design ratification the scoping doc
requires. The memo largely exists — assemble scoping §5 + `dd_twin/blocks/`
`step5_belief_layer_report.txt` (Design II composite targets reproduce production's
forward transmission at bit level on production's OWN companions; mining is the control)
— present II (recommended) vs I (mutes the forward monetary channel — measured, NOT
recommended) vs III (hand-rolled carryover fallback), and STOP.

What step 5 did NOT close, which is this stage's actual work once ratified:

* **The STATE question.** The twin's blocks run 2–4-state reduced companions fitted on
  bridge data; production's insulated 23-state gap-space belief VARs (`esat_consumption`
  class) have no twin counterpart. `yh_ratio_hat` alone is 54.6% of consumption's
  expectation and has no twin state (§1.-72, unchanged). The port must either grow the
  states in the twin or justify the reduced companion per block, measured.
* **The I(1)-state idiom**: how a trending state enters a `var_model` companion — the old
  R0 blow-up (belief companion on trending states) lives exactly here; the
  `{c_star, c_bel}` cointegrated-pair idiom from the dd mint is the candidate answer.
  Pilot it on consumption with Phase-0-style kill criteria before any rollout.
* **Partial adoption is legitimate** (the `c_hat` wealth/income seam legs may stay outside
  the declared target) — but it must be a per-block recorded decision, not drift.
* Roll block-by-block in the scoping §4 order, each with its parity exercise; the
  insulation property survives by construction under Design II (a `var_model` auxiliary
  is a declared block, not the realized live laws) — assert it anyway, per block.
* **Exit criterion**: every live PAC host's expectation runs on a declared in-model
  companion (or a recorded per-block exception), parity exercises re-run, and the
  full-monetary-IRF-per-regime exhibit (scoping §4 row 6) green or disclosed.

## STAGE 4 — estimation in the twin's own space (scoping §7, verbatim doctrine)

Per-estimator migration of the 16 estimators' jobs, recorded in the twin's trail:

* Six PAC hosts → `pac.estimate.nls` — **fix the RNG seed in every script** (annealing is
  stochastic; twin estimates must be reproducible).
* PAC target equations → `dyn_ols`, elasticities IMPOSED, constants estimated (the
  coefficient policy expressed natively: impose targets, estimate speeds, disclose
  calibrations). Trend/ECM companion pairs → `sur`.
* Belief companions (ESAT-BVAR Bayesian refits) STAY CUSTOM — two-step unchanged, minus
  the frozen-literal transplant.
* Values currently imposed as ports get their twin-space estimate or a recorded
  imposition: the unit import elasticity (§1.-78), the Taylor-rule constants read from
  production (§1.-79), and any others surfaced by an imposed-vs-estimated sweep.
* **"Same estimates" means**: numerical identity ONLY for form-invariant objects; host
  speeds change OBJECT (0.1313 vs 0.2006, same order, different thing — disclosed).
  Parity is adjudicated at the IRF/property level, never by forcing coefficient equality.
  Never impose against a significant estimate — the twin's own estimates included.
* **Exit criterion**: every live twin coefficient carries a provenance tag
  (estimated-in-twin / imposed-with-citation / ported-pending), none left silently ported.

## STAGE 5 — the debts: adjudicate, then pay the payable

First a **⛔ pay-vs-disclose memo** covering, at minimum: the non-structural NAIRU
(§1.-76 — gap-identified, circular; T6's ToT slack divergence its live symptom), the weak
rate channels (§1.-79), the nominal-level unit root, the EH joint-expectation debt,
`AU_COE` scale hygiene (§1.-81), and the production-side `au_pac.mod:2489` vs `:2147`
comment contradiction. For each: what it costs at cutover if merely disclosed, what paying
it involves, recommendation. STOP for the ruling. Each debt ruled "pay" then becomes its
own session with its own pre-registered rule. A red stage-1 exhibit traced to a debt
strengthens the "pay" case and belongs in this memo.

## STAGE 6 — cutover (strictly last; scoping §6 tail + §8)

* Freeze the parity record as evidence (never re-run post-cutover).
* ⛔ Principal ratifies the tolerance walls (5e-2/1e-2 provisional) against the measured
  stage-1/3 record — walls ratified against measurement, not fitted to it.
* Swap to the post-cutover gate list as written in scoping §6: backward-R0 stability
  (max|eig| + reversion), PF gates, `fx_ok` in all regime-analogues, SANE + nominal
  walls, GN identity, unit-class bridge visibility; **retire** Tier-3 Leg A and the
  frozen-literal drift class (the splice they guard stops existing); **accept and
  document** the R1/R2 BK certificate loss (§1.-68) anchored to the last certified ll
  vintage.
* Re-point the consumer-side python checks (appendix bijections, zero-loaded ratchet,
  target-convention ratchet, Check N's collapsed question) at the twin's model object.
* The RDP migration/cutover rewrite — scheduled here, not before (scoping §8).
* **Exit criterion**: production's role handed over in one recorded register entry, with
  the ll model archived as the certified reference vintage.

---

## Standing traps (the cross-stage set; README has the full ledger)

* Judge every PF/native run by its report TOKEN — MATLAB segfaults at teardown (§1.-66);
  the exit code is never the verdict. A gate report is not proof the gate ran; re-run
  anything whose provenance you cannot date.
* PIN `dynatol` on every solve (`dynare()` returns a fresh `options_`); it is ABSOLUTE
  and the twin spans 1e5..1e-4 in one vector — the RELATIVE residual is the correctness
  test. PESTAR: derived ONCE at the longest reachable horizon (currently 2T = 400), held
  fixed everywhere; per-run derivation measured 10× the wrong way.
* Probes compile the joint model themselves; `tot_parking` does NOT — compile
  `consumption_joint` first when standalone. Never `run()` twin scripts — call BY NAME
  with CWD = `dd_twin/model/`.
* The /1000 bridge ($bn stocks, $m flows) — write it VISIBLY, every time.
* Read shares at LAUNCH, never terminal — and the trap applies to PREDICTIONS
  (§1.-84's REST case) and to walls evaluated on late windows (§1.-83's T6 case).
* Battery tokens before reading any baseline: `PILOT GATE: ALL PASS`, `PARITY 2 ... WALL
  FAILURE — T7 LEVEL WALL` (⚠ EXPECTED since §1.-104 and it is a BASELINE-CONVENTION artefact,
  not a model defect — read `T7-D` in the same report, which carries the −0.005 the carried-residual
  convention gives; any OTHER parity-2 failure is a regression), `CUTOVER ... ALL WALLS PASS`, the probe `MEASURED` tokens,
  `PF BLIP PROBE: MEASURED — M`, `PF PHASE-2 PROBE: PASS` (a FAIL here is a regression —
  stop the session on it).
* A restated control is restated, NOT widened — and say which instance number it is.
* MATLAB is not on PATH: `/Applications/MATLAB_R2026a.app/bin/matlab -batch`, generous
  timeouts, background + poll the log.

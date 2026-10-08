<!-- model-sha1: 3ccc44b8f67598b087c466f3abcf4408c64c9b5b | repo-head: 17fd2eb | record battery: L169A / IR6 (§1.-731) | written: 2026-10-07 -->
# WORKFLOW: the deployment blockers (phases DB0–DB9)

**What this is.** The implementable workflow for the six blockers named in
`research/audits_reviews/rba_deployment_readiness_review_2026-10-07/REVIEW.md` ("What blocks deployment"), in the conventions of
`research/model_build/programmes/irf_issues_workflow_2026-10-01/WORKFLOW_IRF_ISSUES.md` §0: a spec, a pre-registration, an apply
script, a mini per live row, a battery per phase, verifier reads, hand acts, a register entry and a ledger row, and the human commits.
Its exit test is not the charter's three tiers (already met) but the review's **readiness matrix** (REVIEW.md §0): each row of that
matrix must flip from "not fit / not ready" to "usable", or be ruled a permanent, disclosed limit by the principal. DB9.5 re-scores it.

**Invocation for a new session:** *"read and implement
research/model_build/programmes/deployment_blockers_workflow_2026-10-07/WORKFLOW_DEPLOYMENT_BLOCKERS.md, starting at the first ledger
row not LANDED/RULED."* One session executes one phase (or one live row) and stops with a report.

**Where it starts from** (REVIEW.md §3; every number is a pointer, re-derive before quoting):

| # | blocker (2026-10-07) | status in the register | kind |
|---|---|---|---|
| B1 | **A candidate PAC double count.** Hosts error-correct on the FULL composite target (§1.-74 convention) while their gap components are `kind ll`, whose h-vectors forecast LEVELS (`hVectors.m:55-56`, BDT A.84). In consumption the rate gap enters the EC (0.2006 × the target's rate term) and the expectation (h +0.1416 on `AU_I_GAP(-1)`, `consumption_joint.mod:1254`). Evaluator arithmetic: ~2.4× consumption, ~2.7× employment. Fits disclosure 11 and part of disclosure 1. NOT run. | §1.-74 is a ruled convention; R155 closed the consumption anchor's VALUE (not its transmission); CS1 "disclose". New. | model: diagnose first (Tier 0), then fix if ruled |
| B2 | **Identification and provenance.** 0/6 EC speeds AU-identified (native dd NLS 4–10× slower; prices degenerate; consumption has no NLS call); 2/15 speed-lag coefficients dd-estimated, conditional on ported EC; ~14 % of 785 parameters move with data, ~48 % ported; the price demand leg calibrated to land the CPI response in the RBA band; parameter fan draws six speeds only. None of this reaches a scenario user. | R89 (adoption rule) stands; disclosure 3/10/11 partial; no provenance table exists | disclosure + instruments; no model change unless DB2.5 finds an AU-identified speed |
| B3 | **Nominal anchor and rule.** Price host error-corrects to the inflation-target PRICE-LEVEL path (`AU_PQ_O`, `consumption_joint.mod:2560-2567, 2654`); ULC short-run only. Rule long-run inflation response 0.038/(1−0.9525) ≈ 0.80, no r* term, lagged gaps. README "trend ULC" text stale. | §1.-491/R85 (inherited anchor); R110 (Baumol); disclosures 7, 17, 19 | ruling (design intent vs debt) + diagnosis + README fix |
| B4 | **Validation.** 0/16 cells beat no-change; u RMSE 3.3–7.5× AR; recursion fails at every 2019Q2–2024Q2 origin (six post-COVID re-fits diverge in prices, §1.-727); launch u-dive untraced; no GFC/mining-boom replication; no MARTIN/SVAR table; R158 RBA-forecast comparison deferred; no shock-scale ladder; no T = 300 re-solve of a published forward scenario. | §1.-715..-717, §1.-727, §1.-731 (IR10.3); R158 deferred by the principal | instruments + measurements; fixes only where DB4 names a defect |
| B5 | **The Australian shocks.** 10 % appreciation → u −0.61 pp @Q16 (OPPOSED); commodity→AUD impact ~12× under (§4 4.3, ll-era, ported FX law); import-price rise raises consumption (IR8.2 reverted, §4 4.12); world demand half the class and wrong-signed investment. | §4 4.3 (parked), §4 4.12 (parked), §1.-544/R74(e) (capacity exports, closed), disclosures 11, 12, 16, 18 | model: diagnose first; fix rows only as ruled |
| B6 | **Handover and portability.** No dd equation description; paper §3–§10 + App B–G describe the archived model, 47 dead paths, rename damage; README a 2,022-line diary; 124 `.m/.sh/.py` under `auspac/` + 47 under `data/` hardcode `/Users/davidstephan`; macOS/zsh-only runners; guard sweep never aggregates; example reports carry 16 of 28 disclosures; two hand-maintained data inputs. | §1.-696/-698 (paper ll-era sections, open); §1.-700 (data constructions) | documentation + engineering; no model change |

**Out of scope, each closed by a ruling (cite, never re-argue):** `alpha_c_r = 0`; the insulated belief VAR (the R0 10-year's impact
zero, disclosure 20, is its consequence and is DISCLOSED, not fixed here); the hand-rolled m=1 MCE recursion (DB2.6 MEASURES its
wedge, it does not replace it); world demand at about half the class (§1.-544; DB5.4 investigates the investment SIGN only); the
launch u-gap swing as a baseline property (R145(a); DB4.2 traces the HISTORICAL dive, a different object); the Baumol drift (R110);
beliefs partnered on the rate and FX only (§1.-671); the ~30 q half-life (§1.-613); CS1 not built (R155 — the anchor's value); LB1
landed (R153); the +1 PV restriction; every item on the CLAUDE.md closed list. A diagnosis may measure a closed item's consequence; a
fix that would reopen one goes to the principal with an explicit "this reopens X" line.

---

## §0 Ground rules (carried from WORKFLOW_IRF_ISSUES.md §0; only the deltas are stated)

0.1 **Model of record** `auspac/` on `3ccc44b8f675` (record battery IR6 = L169A, §1.-731). Values from `python3 auspac/aux/model_facts.py`;
IRFs from `auspac/probes/class_table_report.txt`; `archive/` frozen (Check FZ). Read the register for rulings only.

0.2 **Batteries: LEAN, by tier (principal direction 2026-10-07; `auspac/BATTERY_TIERS.md` is the measured budget and the rules).**
- **Key first.** `BATTERY_CHECK_ONLY=1 zsh auspac/run_step_fast.sh X` says whether a battery is owed; `run_step_fast.sh` refuses to
  run on a key a recorded battery already carries (`auspac/aux/battery_key.py`; 191 input files). A row whose key is unchanged owes
  nothing (R97). `battery_key.py --diff <TAG>` opens every prereg's "what this row touches".
- **T0** (`run_r0_diag.sh`, scratch probes; seconds) and **T1a** (`MINI_REGIMES=R0 zsh auspac/run_mini.sh`; ≈ 1 min) while building.
- **T1 mini** (`zsh auspac/run_mini.sh <label>` + `MINI_ARMS=` for the row's own arm; 4–12 min) before any claim and before read (a).
- **T2 landing battery** (`zsh auspac/run_step_fast.sh <TAG>`; ≈ 53 min today, ≈ 38 after DB0.4/DB0.6) **once per PHASE**, overnight,
  plus the **landing exhibits**: the landing example set (DB0.5; ≈ 15 min) and the comparator **sentinel**
  (`run_rerun_sentinel.sh <TAG>` + `sentinel_compare.py`; ≈ 25 min, never merged). A row re-runs in full only the comparator families
  its prereg names.
- **T3 phase close** (DB9, and the end of DB1/DB3/DB5 if a model row landed): T2 + all 13 examples + the full comparator re-run.
- The guard sweep (`zsh auspac/aux/run_guard_sweep.sh`; 26/26 at writing, re-count at DB0.2 and after DB7.2) runs with every tier
  ≥ T1. Judge by report tokens and mtimes, never exit codes. `caffeinate -i`; one MATLAB at a time; nothing else open; swap noted.
- **No wall is removed by any tier**; a lean tier prints what it did not run (the mini's precedent).

0.3 **Pre-registration and verifier reads** unchanged: `PREREG_<row>.md` before any live build; `ladder-verifier` read (a) on the
prereg plus diff, read (b) on the adjudication plus digest; only NAMED STOPs stop (R129); kill clauses by reference to
`auspac/aux/STANDING_CLAUSES.md` (sha `1b94706e7502` at writing; re-read at each prereg).

0.4 **Pre-register every shock a change can reach.** B1's remedies touch every composite host, so they reach EVERY arm: the 16 LR arms,
all class-table arms, and every comparator arm. B5 rows reach every arm through the exchange rate and income. There is no "local" row
in this workflow.

0.5 **Kill clauses D0–D5 unchanged.** D2 is a disclosure ratchet; comparator bands are warnings; gate walls block.
**New standing STOP for every live row, C-Q1 (the DP2c/IR8.2 class):** the no-shock projection's GDP at Q1 moves by less than
0.005 % and consumption's level at Q20 and Q200 by less than 0.05 %, read at Tier 0 BEFORE recalibration for a specification row and
after it for an income-level row (R147's distinction) [superseded 2026-10-07, DB1.4 read (a): R147 is WITHDRAWN at §1.-694; C-Q1 is read BEFORE recalibration for every row until a new ruling]. A term that is normalised on a launch-quarter value is normalised on the
projection instead (memory `feedback_normalise_level_terms_on_the_projection`).

0.6 **Coefficient policy** unchanged. A specification fix needs an algebraic argument plus a reference convention, not an estimate.
**Nothing in this workflow may be tuned toward a class band, the RBA band, MARTIN or a forecast score.** Where a bar is needed it is
computed from the control arm by a formula fixed in the ruling (memory `feedback_calibrate_a_bar_on_its_control`).

0.7 **Results are never re-judged; predict nothing from one equation.** Every statistic, control and decision rule below is fixed at
DB0.3 or at the phase's ruling step, before the measurement it governs. The prereg states what is measured and on which arms; it does
not state the expected number.

0.8 **Closed items** as the box above.

0.9 **Diagnose in R0 first** (22 s a run; dump every variable). MCE/HY only for the arms the R0 diagnosis names.

0.10 **Scratch discipline** unchanged: diagnosis never edits the tree; parameter switches post-compile on `M_.params`; FORM changes go
through the block `.mod`/`.m` and the pilot in a scratch clone (the forecast evaluation's `tools/run_origin.sh` clone pattern), never
by editing the generated joint `.mod` (stale constants trap); apply scripts run from the clone's path.

0.11 **Ledger, register, commits.** New ledger block **"Phase DB"** in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`, row ids `DB<phase>.<n>`; **ADDENDUM A60** in
`SYNTHESIS_AND_WORKFLOW.md` listing every row id (Check O S1). Register entries continue from **§1.-736**; rulings from **R189**.
Decisions go in `DECISIONS_DB_<date>.md` in this folder, verbatim in substance, dated before the measurement they govern. Never commit,
push, branch or stash unless the principal asks. New tracked `*.txt` outside `research/` need `git add -f`.

0.12 **Evidence discipline** unchanged: `[stated]`/`[inferred]`/`[assumed-absent]`; describe what a run printed; every number a pointer;
new documents open with `model_facts.py --stamp`.

0.13 **Two reviewers' rule for documents (new, B6).** A document written for an outside reader (DB6.1, DB6.3, DB6.5, DB7.5) is read
once by a fresh-context agent that has NOT read this workflow, who must answer three questions from the document alone: what the model
is, how to run one scenario, and what the model is not fit for. A document that fails any question is not finished.

0.14 **Shell trap (new, found writing this).** In zsh a word beginning with `=` is expanded as a command path (`=foo` → `$(which foo)`);
`echo ====` fails as "not found". Use `echo '----'` in every runner and log line.

---

## §1 Phase map and order

| phase | blocker | what | model change? | battery |
|---|---|---|---|---|
| **DB0** | — | setup, baseline read, up-front rulings R-DB1..R-DB6 | no | none |
| **DB1** | B1 | the PAC double-count test (Tier 0, scratch), then the remedy row if ruled | yes, if ruled | mini per row, phase battery |
| **DB2** | B2 | provenance table, native-vs-anchor tests, host roots, m=1 wedge, calibrated-leg sensitivity, disclosure lines | no (instruments) | guards only |
| **DB3** | B3 | the nominal anchor: ruling on the price-level-path target, a scratch ULC-markup comparison, the rule's response and r*, README fix | no unless DB3.3 is ruled a debt | mini/battery only if a row is built |
| **DB4** | B4 | validation: post-COVID recursion, the launch dive, episode replications, the MARTIN/SVAR table, R158, the shock ladder, the T = 300 re-solve | no (measurements) | none; a fix row found here goes to DB5 or back to DB1 |
| **DB5** | B5 | the Australian shocks: FX→u sign, commodity→AUD impact, import-price income channel (gap form), world-demand investment sign | yes, per ruled row | mini per row, phase battery |
| **DB6** | B6 | documentation and handover: dd model description, paper re-target, known-limitations note, operator guide, README split, ruling index, stale-report guard | no | guards only |
| **DB7** | B6 | portability and operations: config file, path purge, second-machine run, aggregated guard sweep, vintage smoke test, scripted data builders | no | guards + one clean-clone battery on the second machine |
| **DB8** | B3/B5 | forward regimes: an unannounced-surprise sequence option | no (tool) | Check SCN + the example set |
| **DB9** | — | close-out: record battery, comparator and class-table re-run, declaration Amendment 8, DISCLOSURES, readiness matrix re-score | — | record battery |

**Why this order.**
- **DB1 first, before any other model row.** If the double count is real it changes the measured size of every demand and labour
  response, so DB2's provenance numbers, DB3's anchor comparison, DB4's episode replications and DB5's FX diagnosis would all be
  measured on a specification that is about to change. It is also the cheapest row in the programme (one R0 session on an existing
  instrument) and the one with the largest expected reach.
- **DB2 before DB3–DB5**: the native-versus-anchor tests and the host roots are inputs to every later ruling (a remedy whose parameter
  is unidentified is ineligible, R151 point 4's precedent).
- **DB3 (ruling) before DB4**: whether the price-level anchor is intent or debt decides what the episode replications are scored on
  (a price-level round-trip is either a feature to display or a defect to measure).
- **DB4 before DB5**: the FX→u sign and the commodity→AUD impact must be measured against the Australian evidence DB4.4 assembles,
  not against recollection.
- **DB6 and DB7 run in parallel with DB2–DB5** (different files, no model change; one editing agent per file). DB6.1 (the model
  description) is generated from the compiled object, so it is regenerated at DB9 whatever lands in between.
- **DB8 last among builds**: it is a tool, its C-EQ wall reads the class table, and the class table is re-scored at DB9.

**Time budget (measured precedents).** DB0 half a session. DB1 one session for the test, one to two for a remedy row with its mini and
battery. DB2 one to two sessions. DB3 one session. DB4 three to five sessions plus overnight runs (the recursive evaluation is 58 × 5
min; the comparator re-run 2–3 h; episode replications are R0 and fast). DB5 one to two sessions per ruled row. DB6 three to four
sessions (writing, not computing). DB7 two sessions plus a second machine. DB8 one to two sessions. DB9 one session plus a record
battery and a comparator re-run. Order of magnitude: six to ten weeks of sessions if every row is built; less if the principal rules
several blockers as permanent disclosed limits.

---

## §2 DB0 — setup and up-front rulings

**DB0.1** Folder exists (`specs/ evidence/ rows/ tools/` + `DECISIONS_DB_2026-10-07.md`). Append the "Phase DB" ledger block with every
row of §12, all OPEN. ADDENDUM A60. Register §1.-736: this workflow opened, citing REVIEW.md.

**DB0.2 Baseline read** (evidence only, `evidence/db0/`): guard sweep (record the count); `check_three_regime.py`; `model_facts.py
--check`; `git hash-object auspac/model/consumption_joint.mod` equals the stamp above; the class-table P5 line's exit sha equals it;
`git status` clean. If any differs, stop and re-read every pointer in the blocker table.

**DB0.3 Rulings before any build** (one `AskUserQuestion` block, recommended option first):

| # | question | options | recommended, and why |
|---|---|---|---|
| R-DB1 | Scope | (a) all phases, any model row may end "disclose, nothing built"; (b) DB0–DB2 + DB6–DB7 only (no model rows); (c) DB1 only, then re-plan | **(a)**. DB6/DB7 are owed whatever the model rows do; DB1 is cheap and decides the rest. |
| R-DB2 | **The DB1 decision rule** (fixed now, applied at DB1.3 to DB1.2's numbers) | the rule in §3 DB1.3 | **take it as written**: it chooses between "double count confirmed → build DB1.4" and "not confirmed → disclose the test, close B1". |
| R-DB3 | Which anchor question DB3 asks | (a) ask "intent or debt?" with the scratch ULC-markup comparison as the evidence; (b) rule now that the price-level-path anchor is the design (FR-BDF/ECB-MC do not share it; disclose and stop) | **(a)**. The comparison costs one session and the answer governs how DB4 scores price paths. |
| R-DB4 | The validation evidence the principal would accept as sufficient for an RBA-facing claim | the DB4 set as written, or a named subset | **the set as written**; a subset is a ruled lower bar, stated in the limitations note. |
| R-DB5 | Paper strategy | (a) re-target §3–§10 and Appendices B–G to the model of record, demoting the ll text to a historical appendix; (b) a new, shorter dd model description and the paper frozen as the ll record | **(a)**; the appendix generators exist for the ll model and are the template. |
| R-DB6 | Second machine | name one (an RBA-like Linux box or a second Mac) and who runs DB7.4 | the principal's call; without it DB7's exit cannot be met. |

DB1.4, DB3.3, DB5.x and DB8 rulings are NOT taken here: their candidate menus depend on the diagnoses.

**DB0.4–DB0.6 The lean battery (tool rows; `auspac/BATTERY_TIERS.md` §4–§5). Done BEFORE DB1 so every later row is measured on the
lean tiers. Each is a tool change validated by the FB.1 precedent: an equality run against the unchanged battery on the same key, every
consumer-parsed line byte-identical.** Already in place at writing (MATLAB-free, no equality run needed): the identity key and the
refusal gate in `run_step_fast.sh`; `MINI_REGIMES`; the comparator sentinel driver and its comparison script.
- **DB0.4 `pf_phase2_probe` landing tier.** Keep the live 2T seed ramp, the terminal fixed point and LEG C; print `SPIRAL CONTROL:
  record tier only` for the trend-OFF historical seed and S1–S3 (a closed, pinned finding re-solved on every battery today);
  `run_step.sh` (record tier) unchanged. Then measure a warm start of the 2T ramp from the previous battery's path when
  `battery_key.py --diff` shows only parameter files changed (same wall, fewer rungs). Equality: `pf_phase2_report.txt`'s PASS token,
  the LEG C wall line, the fixed-point line and the p-table byte-identical to the untrimmed run on the same key; the scoreboard's D-lines
  identical. Expected saving 5–8 min (+ the warm start, measured).
- **DB0.5 Example tiers.** The six `EXAMPLE_*` specs set `bands: none` (landing set, ≈ 15 min); their band-bearing twins become
  `PHASE_EXAMPLE_*_bands.json` and the seven optimal-control specs `PHASE_OC_*.json`. `check_scenario_tool.py` S3 gains two freshness
  classes: `EXAMPLE_*` on the live model's md5, `PHASE_*` on the record battery's md5 (read from the newest `.done`'s key manifest);
  S4 unchanged. One MATLAB pass regenerates all reports. Equality: the deviation tables of the six landing examples byte-identical
  before and after the band removal (bands do not enter the deviations). Expected saving ≈ 110 min per landing.
- **DB0.6 Shared solves.** (i) `class_table_probe` saves each arm's solved paths per regime (`auspac/probes/class_paths_<key16>.mat`,
  gitignored) and `lr_probe` reads them for its eight shared arms, solving only the eight supply/permanent arms; (ii) `hyb_monetary_irf`
  landing tier runs A and D, record tier all four. Equality: `lr_neutrality_report.txt` and `hyb_monetary_irf_report.txt`'s wall lines
  byte-identical on the same key. Expected saving ≈ 6–7 min.
- Order: DB0.5 first (largest saving, no probe maths), then DB0.4, then DB0.6. Each is one session plus one equality battery (overnight).
  If an equality run fails, the trim is reverted, not tuned.

---

## §3 DB1 — the PAC double-count test, and the remedy if ruled

**What is being tested.** For a composite target `y* = d + Σ wᵢ xᵢ` (d nonstationary, `kind dd`; xᵢ stationary, `kind ll`), the host as
built is `Δy = ec·(y*₋₁ − y₋₁) + Σ ar·Δy₋ⱼ + pe_d + Σ wᵢ·pe_xᵢ + …` with `pe_xᵢ` minted by `hVectors.m` case `'ll'`, which forecasts
the component's future LEVELS at gain A(1)A(β). The question is whether, for a mean-reverting xᵢ, the EC term and the expectation
term move the SAME way (a double count) or OPPOSITE ways (the BDT-consistent damping). Algebra says which to measure; it does not
decide the outcome (0.7).

**DB1.1 Instrument** (`tools/db1_host_decomposition.m`, generalised from
`research/model_build/programmes/model_weaknesses_workflow_2026-09-29/tools/mw22_consumption_accounting.m`, which already splits the EC
term per target component on the live tree with a residual-zero check):
- For each of the six composite hosts (consumption, business investment, dwellings, employment, prices; mining is the `dl` CONTROL),
  on an arm, write per quarter h = 1..40 the exact additive accounting of the host's level deviation: `ec × (component k's contribution
  to y*₋₁)` for every component k, `−ec × y₋₁`, each AR lag term, `pe_d`, each `wᵢ × pe_xᵢ`, each short-run leg, and the residual row
  (must print ≤ 1e-10; a non-zero residual means a term was missed and the run is invalid).
- Arms: `eps_i` (rule on; the consumption and employment case), `eps_g` (employment), `eps_s` (business investment and prices),
  `eps_pQ_nm` (prices). R0 only at this step. MCE is NOT a valid comparison here (its m=1 recursion forecasts target changes and has no
  `pe_xᵢ`); it is the reason MCE sits closest to the band, which is itself evidence to record, not a control.
- Output per host and arm: a table of the EC-part attributable to each gap component and the matching `wᵢ × pe_xᵢ` part, at h = 1, 2,
  4, 8, 12, 20, 40, plus their cumulative sums.
- **Controls, all run before any treatment number is read:**
  - C1 **mining** (`kind dl`, the reference's own F1b fix): the same decomposition on `eps_tot_perm`. Its gap-component EC part and
    expectation part are the pattern a `dl` component produces on this machinery.
  - C2 **residual-zero** on every host and arm.
  - C3 **the pulse control** of `probes/mce_native_xcheck_report.txt`: re-run it at the current lags and record whether it still passes.
  - C4 **a one-component host**: a scratch composite target with ONE `ll` component and known h, so the sign relation between EC-part
    and expectation-part is read on a case where the algebra is unambiguous.

**DB1.2 Measurement** (Tier 0, live tree read-only, `evidence/db1/`): the statistic per (host, gap component, arm) is
`S = Σₕ₌₁..₈ pe-part(h) / Σₕ₌₁..₈ EC-part(h)` (same sign ⇒ S > 0). Record S at the 8- and 20-quarter windows and the share of the
host's level deviation at Q8 carried by the two parts together.

**DB1.3 Decision rule (R-DB2, fixed before DB1.2 runs):**
1. **Confirmed** for a host if, on its named arm, S > 0 for the gap component that carries the arm (consumption: the rate gap on
   `eps_i`; employment: the demand gap on `eps_g`; business investment: the user-cost gap on `eps_s` or `eps_i`; prices: the ULC/demand
   gap on `eps_pQ_nm`) **and** C1 (mining) shows S ≤ 0 on its own gap component **and** C4 reproduces the algebra's sign relation.
   If C1 or C4 fails, the instrument is wrong and nothing is concluded; the row is re-tooled.
2. **Not confirmed** if S ≤ 0 on every host. Then B1 closes as "tested, not a double count"; DISCLOSURES line 11 gains one sentence
   recording the test and its pointer; REVIEW.md §3.2b is marked superseded.
3. **Confirmed on some hosts**: DB1.4 builds the remedy for those hosts only.
4. The size of the over-count (the evaluator's 2.4×/2.7×) is NOT a bar and is not read; S's sign is the whole test.

**DB1.4 Remedy row (LIVE, only if ruled at DB1.3; one prereg, one apply script, one mini, one battery):**
- Candidate remedies, both scratch-minted through the block `.mod`/`.m` and the pilot in a clone (0.10), never by editing the joint:
  (i) **declare the gap components `kind dl`** (the reference's mining fix generalised; `hVectors.m` case `'dl'` forecasts the level
  member's CHANGES, so the component reaches Δy through its expected change while the EC on the full target supplies the level pull);
  (ii) **EC on `pac_target_nonstationary(...)`** with the gap components reaching the host only through their `ll` expectations
  (Dynare's own composition; the §1.-74 record says it compiles and cut transmission ~8×; with DB1.2's decomposition in hand that
  record is re-read, not re-argued: the ×8 is either the double count or something else, and the decomposition says which).
- **Eligibility** (R151 point 4's precedent): a remedy introduces no new parameter and moves no estimated value; the re-mint of
  `h_pac_*` literals is the mint machinery's output, logged by WALL 5/5b. The EC speeds stay ported (B2 is not reopened here).
- **Prereg must carry:** the full reachable-shock list (every arm, 0.4); the D0–D5 clauses by sha; **C-Q1** at Tier 0 before
  recalibration (0.5); the C-EQ/C-CT re-tie of the scenario tool; the class-table arms whose verdict it may change, each pre-named with
  "inside→outside is a disclosure, a NEW sign loss is a D3 kill"; the comparator arms re-run after the battery (the eps_i, eps_g and
  eps_s families at minimum).
- **What it may not do:** move consumption into the class band by any means other than the specification change itself. If the
  remedy lands and consumption is still outside −0.30..−0.12, that is disclosed; it is not followed by a parameter move.
- **Choice between (i) and (ii)** if both are built: the one with fewer D3 signs newly lost, then fewer new D2 OUTSIDE cells, then the
  smaller C-Q1 reading. A tie goes to (i), whose precedent is in the reference.
- **Hand acts on landing:** re-mint and re-freeze WALL 5/5b literals; lr and three-regime re-pins; class table; `make_auspac_regime_table.py`;
  DISCLOSURES lines 1 and 11 rewritten with the new numbers and the row cited; register entry; declaration note; REVIEW.md §3.2b marked.
- **This row touches §1.-74 and the transmission half of R155.** The register entry says so in its heading. It reopens neither the
  anchor's value nor the insulated belief VAR.

**DB1 exit:** B1 is either FIXED (DB1.4 landed), DISCLOSED (confirmed but the remedy fails its STOPs; the test and the numbers go into
DISCLOSURES line 11 and the limitations note), or CLOSED NEGATIVE (not confirmed; the test recorded).

---

## §4 DB2 — identification and provenance (instruments and disclosures; no model change)

**DB2.1 The provenance table** (`tools/make_provenance_table.py`, MATLAB-free; writes `evidence/db2/provenance.tsv` and, at DB6.1, a
paper appendix body). For every one of the 785 joint parameters: name; live value (from `auspac/aux/auspac_model_object.json`, freshness
asserted); class ∈ {ESTIMATED-AU, PORTED, CALIBRATED, TYPED, SWITCH, MINTED (h_pac/GN), LAUNCH/NORMALISATION}; for ESTIMATED-AU the block
report line, t-stat, sample, and whether COVID quarters were excluded; for PORTED the reference name and value from
`auspac/ported/model_object.json` and whether the reference itself estimated or calibrated it (its inline comment, read-only); for
CALIBRATED the source (paper, page) and the register entry. Method: the look-ahead audit's vintage-diff method
(`E2_LOOKAHEAD_AUDIT.md §4`) for the data-dependent set, then the block reports' own PORTED/ESTIMATED headers, then the reference's
comments. **Control:** the table's class counts must reproduce the audit's 109/242/136/153/145 split to within the UC1/LB1 rows the
audit names; a parameter the script cannot classify prints UNCLASSIFIED and the count of those is a ratchet pin
(`auspac/aux/provenance_pin.txt`, shrink-only; new guard **Check PV-TAB** in the sweep).

**DB2.2 Native-versus-anchor tests, printed per block.** For every ported or calibrated behavioural coefficient that a block can estimate,
the block report prints the native estimate, its s.e., **t against the ported/calibrated value** (memory
`feedback_test_against_the_anchor`), and the sample. Where a block has no estimator for it (consumption EC, the UIP loading, the price
demand leg's AU fit), it prints `NOT ESTIMABLE HERE` and the reason. No value changes; this is a reporting change to `blocks/*.m`
(the P49 chain rule: re-run `run_pilot.m`, not single drivers).

**DB2.3 Host roots.** Each block report prints the roots of its host's own homogeneous polynomial at the shipped (ec, ar) and at the
native (ec, ar): modulus, period, real/complex. New guard **Check ROOTS** pins the shipped set (ratchet: a root crossing from real to
complex, or modulus rising by more than 0.05, is a disclosure the landing row must own).

**DB2.4 Profile over the EC speed** (diagnosis, `tools/db2_ec_profile.m`, scratch): for employment, dwellings and business investment,
the NLS objective profiled over ec on a grid from the native value to 2× the ported value, with the AR lag re-estimated at each point.
Output: the profile, the 95 % likelihood set, and whether the ported value lies inside it. This answers "do the AU data REJECT the
ported speed, or merely not identify it?", which is the question the disclosure must state.

**DB2.5 What DB2.4 may license.** If the ported speed lies OUTSIDE the 95 % set for a host, that host's speed is a B2 item for the
principal with its test attached (0.7): the options are keep-and-disclose (the data reject the port), or re-estimate under R89 with
the row's own prereg, mini and battery. Nothing is estimated inside DB2.

**DB2.6 The m=1 wedge at the current lags.** Re-run the M7A wedge measurement (`ADJUDICATION_4B_M7_M7A.md` method) on all six hosts at
the shipped AR lags (dwellings 0.57, employment 0.80): the MCE host's deviation from a native Dynare MCE solve on a pulse, per host.
Published beside the regime table as the regime-comparability caveat. The recursion is closed; the number is owed.

**DB2.7 Calibrated-leg sensitivity (not draws).** The parameter fan draws only estimated speeds (correct: unidentified parameters have
no distribution to draw). For the calibrated legs (price demand leg, UIP loading, capital-gain smoother, Taylor slack weight,
consumption real-rate term) publish a **sensitivity table**: each key multiplier (eps_i GDP, u, CPI y/y; eps_s GDP; eps_g GDP) at the
shipped value and at 0.5× and 2× (or the class range's ends where a class range exists), R0, in `auspac/probes/calibrated_leg_sensitivity_report.txt`,
regenerated by the battery's probe leg. Scenario reports print a pointer line to it.

**DB2.8 Disclosure lines** (each owned by the DB2 register entry; Check SCN S2): (29) the provenance split in one sentence with the
pointer to the table; (30) "no error-correction speed is identified on Australian data in this form; native estimates are slower by
the factors in the block reports; the ported speeds are kept by R89"; (31) the host-roots sentence for employment and dwellings; (32)
the pointer to the calibrated-leg sensitivity table. Line 3 (price demand leg) is rewritten to say the AU estimate's sign and t and
that the calibration is what lands the CPI response in the RBA band.

**DB2 exit:** a reader of any scenario report can find, in one hop, what is estimated, what is ported, what is calibrated, and how much
the headline multipliers move under the calibrated legs.

---

## §5 DB3 — the nominal anchor and the rule

**DB3.1 Read first** (no run): the price-target conventions of the class, with page cites: FR-BDF wp736 (the VA price target as a
markup over unit labour cost, its eq. number), FR-BDF WP1044, ECB-MC code appendix (`references/`), ECB-BASE. Record in
`evidence/db3/class_price_targets.md` what each anchors to in the LONG RUN (ULC markup; import prices; a price level?). Then the
register's own record of why AUSPAC anchors to the target price-level path (§1.-491, R85, the IG7a/PC0′ rows of 2026-09-24): what
problem it solved (the CPI/VA LR4 non-neutrality) and what it was compared against. The README's "trend ULC" paragraphs are marked
`[superseded]` with the pointer (B3's README fix; a guard-visible edit, Check G).

**DB3.2 The scratch comparison** (Tier 0, clone, through the block and the pilot; measurement only). Build the ULC-markup target as the
class writes it: `AU_PQ_TARGET_alt = log(ULC_trend) + markup_const + hat`, with the markup constant normalised on the projection (0.5)
and the belief component unchanged. Compile; do NOT recalibrate. Measure, R0, on `eps_i`, `eps_eff_bar`, `eps_g`, `eps_pQ_nm`,
`eps_pibar_au` (LR4 — the arm the price-level anchor was adopted to pass): the price LEVEL path at Q12/Q28/Q40, CPI y/y at Q3/Q8/Q21,
and the LR4 wall's own reading at T = 200. Control: the status quo on the same arms by the same script. Output: one table,
`evidence/db3/anchor_comparison.md`. This is evidence for a ruling, not a candidate row; it may fail LR4, and that failure is the
reason the current anchor exists, so it must be printed beside the price-level round-trip it removes.

**DB3.3 Ruling R-DB7 (taken on DB3.2's table):**
- (a) **the price-level-path anchor is the design**: disclosure 17 is rewritten to say so in those words ("the model anchors the price
  LEVEL to the target path; a tightening's price level returns to the path; this is price-level targeting by construction and differs
  from FR-BDF/ECB-MC, which anchor a markup over unit labour cost"); the limitations note carries it under "do not use for";
- (b) **it is a debt**: a live row DB3.4 is opened with the ULC-markup target, its own prereg, the LR4 wall as a named STOP, the full
  reachable-shock list (every arm: a price change reaches everything), C-Q1, mini and battery. If LR4 cannot be passed under the ULC
  form by a specification change alone, the row reverts and (a) applies with the attempt cited.

**DB3.5 The rule.** Three things, none a tuning:
1. **Disclose the arithmetic**: a new disclosure line (33) states the shipped rule's long-run inflation response (0.038/(1−0.9525)
   ≈ 0.80, lower against the anchor's lagged-inflation weight), the ported slack weight, the absence of an r* term and the lagged
   timing, and that nominal stability comes from the price anchor plus the slack term.
2. **Refuse what the tool cannot do**: `scenario_run.m` rejects a spec that sets `au_taylor_*` or `au_omega_pibar` or an r* path (a
   new spec field is not added); the refusal message cites line 33. Check SCN gains S7: the refusal is tested on a spec in
   `specs/REFUSE_rule_change.json`.
3. **The r* question goes to the principal as a ruling with its test** (0.7): if an ECB-MC-form neutral-rate term is wanted, the
   candidate is a row with the sourced form, a measured r* series (the RBA's published estimates are a source), and the sustained-G
   arm (disclosure 7) as its purpose test with a bar computed from the control's Q99 gap. Not built in this workflow unless ruled.

**DB3 exit:** the anchor is either declared design (and said so everywhere) or is a landed/reverted row; the rule's limits are printed
and the tool refuses rule experiments.

---

## §6 DB4 — validation

Every DB4 row is a measurement. A defect found here becomes a candidate row in DB5 (open-economy) or a return to DB1/DB3; nothing in
DB4 is tuned toward a score (0.6).

**DB4.1 Post-COVID recursion.** The IR4 tool fixes landed (solver fallback, Newton helper, tolerance-sized WALL 1, §1.-727). What is
left is the finding that six of eight post-COVID T2 re-fits diverge in prices within 6–12 quarters under every solver.
- Diagnose on the 2022Q2 build in the clone: which block's estimate moved, by how much, against the record (the pilot's block reports
  diff); whether the divergence is one host (prices: the degenerate EC, DB2.4 will have its profile) or the nominal layer's reference
  year (A2's real-time rule). Output: `evidence/db4/postcovid_divergence.md` naming the equation and the parameter.
- The resolution is a RULING, not a fix in DB4: (a) a minimum estimation sample per block below which the ported value is kept (an R89
  amendment, stated in the limitations note), or (b) a per-block identification wall in the pilot (the block refuses an estimate whose
  root modulus > 1 or whose EC ≤ 0, printing why), or (c) disclose that the model cannot be re-estimated on a sample ending in
  2020–2022. Whichever is ruled, the T2 evaluation is re-run on the 18 missing origins and `REPORT.md` is amended (no headline change
  is claimed until N ≥ 39, PREREG's own rule).

**DB4.2 The launch unemployment dive, traced.** On the record model (R0, seconds a run), at six historical launches (2010Q1, 2012Q1,
2014Q1, 2016Q1, 2018Q1, 2023Q1) with `TWIN_LAUNCH=t`: the exact additive accounting of `AU_U`'s first eight quarters into the employment
host's EC closing of the launch distance, its momentum term, the participation and hours gaps, and the reconstituted `AU_U`'s
construction wedge (`AU_U − AU_U_OBS`). The instrument is DB1.1's decomposition applied to the employment host plus the identity. Output:
one table per launch and the share of the Q1–Q2 dive carried by each term. The candidate mechanisms named in `REPORT.md §6` are the
columns; the table says which. **This may name a DB1 object** (if the employment host's EC-plus-expectation pull on the launch distance
is the carrier, B1's remedy is the fix and DB4.2 is re-read after DB1.4) or a launch-convention object (R145's family, closed as a
baseline property; then the disclosure is extended with the trace and nothing is built).

**DB4.3 Episode replications** (R0, outturn-conditioned, the forecast evaluation's `tools/run_cond.sh` legs extended):
- **GFC**: launch 2008Q2, horizon 12, condition world demand, commodity prices, the US gap/rate/inflation, government consumption and
  investment, the cash rate (as a leg, so the rule is off), the exchange rate (as a leg). Score GDP y/y, unemployment, CPI y/y,
  employment against outturns at h = 1..12; report the model's unconditional path beside it.
- **Mining boom**: launch 2003Q4, horizon 40, condition commodity prices and world demand only (rule on, FX endogenous): the test is
  whether mining investment, the real exchange rate, the terms-of-trade income and non-mining output move in the observed directions
  and magnitudes; score the AUD level path explicitly (B5's commodity→AUD channel) and the mining investment share.
- **Mining unwind**: launch 2012Q2, horizon 20, the same legs.
- **Pandemic**: launch 2019Q4, horizon 12, conditioned as the GFC run; the T2 recursion cannot run here (DB4.1), so this is T0 on the
  record model, said so.
- Statistic (fixed now): RMSE and bias per variable and horizon against the same no-change and AR benchmarks the evaluation uses,
  computed by `tools/score.py` on the episode windows, plus a sign-agreement count on the 4-quarter changes. No bar; the result is
  published in the limitations note and the paper's validation section (DB6.2).

**DB4.4 The Australian evidence table** (`evidence/db4/au_evidence.md`, read, not recalled): MARTIN's published monetary IRFs (RBA RDP
2019-07 and its updates), the RBA's transmission evidence (`references/RBA_mon_transmission.pdf`), the Beckers (2020) SVAR, the
event-study 10-year band already in `CLAUDE.md`, the RBA's terms-of-trade and exchange-rate elasticity estimates, Treasury's. Each
number with paper, figure/table and page. Then a side-by-side table of AUSPAC (R0/MCE/HY, from the class table and the comparator
CSV, same shock size and timing) against each: GDP, unemployment, trimmed-mean/headline CPI, the cash rate path, the AUD, dwelling
investment, for +100 bp; the AUD and GDP for a 10 % ToT move; GDP and exports for a 10 % appreciation. The `cpi_inflation_yy_pp@RBA`
row of `class_bands.txt` is made scoreable in the class-table probe (it prints NOT compared today). **The table is evidence; bands
remain warnings.**

**DB4.5 The RBA published-forecast comparison (R158, deferred by the principal).** The SMP forecast archive (RBA website) for the 2010–
2024 origins at the horizons the SMP publishes; the model's T0 and T2 forecasts scored against the same outturns on the same origins;
the comparison published beside the AR/no-change table. Ask the principal to lift the deferral at DB0.3 or leave it deferred with the
reason stated in the limitations note.

**DB4.6 The shock-scale ladder** (per regime; `tools/db4_scale_ladder.m`): the policy rate at ±50, ±100, ±200, ±300 bp; commodity
prices at ±5/10/20/40 %; world demand at ±1/2/4 %; government consumption at 1/2/4 % of GDP. For each: solved (route), walls, the
reversion at T, and **linearity**: the GDP peak divided by the shock size, printed as a ratio to the ±100 bp (or ±10 %) value. The
report states the range inside which that ratio stays within 10 % of the unit-shock value; that range is the tool's stated validity
range (a disclosure line, 34), and the scenario tool prints a warning when a leg's path exceeds it.

**DB4.7 Horizon sensitivity of the published forward scenarios.** Re-solve `EXAMPLE_policy_rate_MCE` and `EXAMPLE_policy_rate_HY` at
T = 300 (and 400 if it solves inside the wall) with the terminal condition re-derived at 2T; report the maximum absolute difference of
every deviation leg over Q1–Q40 against the T = 200 run. If any leg differs by more than its class table's printed precision the H cap
is lowered to the horizon where it does not, and the README says so.

**DB4.8 Stability statement.** For R0: the backward model's reversion on every ladder arm is the statement. For MCE/HY: a note stating
that uniqueness is not tested and what is (relative residual, derived terminal condition, horizon sensitivity), written into the
solution appendix (DB6.2) in those words. No new solver work.

**DB4 exit:** `evidence/db4/` holds the recursion diagnosis, the dive trace, four episode replications, the Australian evidence table,
the ladder with its validity range, and the horizon test; `REPORT.md` is amended; the limitations note cites each.

---

## §7 DB5 — the Australian shocks

Diagnose first (R0, scratch), rule, then build. Every row here reaches every arm (0.4).

**DB5.1 The exchange-rate shock's unemployment sign (diagnosis).** On `eps_s` (10 % appreciation, R0 and HY): the u-gap decomposition
(`mw23_ugap_decomposition.m` method) at Q2, Q8, Q16: market employment host (EC on its target; the CES real-wage leg N1.14b; the GVA
growth leg), public employment following non-market output, participation, hours. The two lobes are attributed term by term. Then
channel knock-outs post-compile (`M_.params`): the CES real-wage leg zeroed; the LB1 lag at its pre-LB1 value; the public-hiring leg
zeroed. Output: `rows/ROW_DB5_1.md` naming the carrier of the Q16 lobe with its share. If the carrier is the real-wage leg, the candidate
is a specification question about that leg (what the class does: ECB-MC's labour demand carries no real-wage hiring leg of this form;
FR-BDF's does, read and cite) and goes to R-DB8 with the test: the eps_s u path's second lobe over first lobe ratio, bar computed from
the control (status quo) as 0.5× its measured ratio, with the `eps_g` and `eps_i` u paths as side conditions (no new D3 loss).

**DB5.2 The commodity→AUD impact channel (re-measure first).** §4 4.3's 12× is an ll-era number. Re-measure on the dd model: the
impact AUD response to a +10 % commodity shock in R0/MCE/HY from the class table and the comparator CSV, against the register's
0.22–0.27 data elasticity (its estimation is in `research/sessions_archive/session_2026-07-27/A_comfx_phaseA.md`; re-run the single
regression on the current panel to 2026Q2 so the comparator is current). Then the DB4.3 mining-boom replication's AUD path. If the
dd undershoot is of the same order, the candidate mechanisms are the ones 4.3 already rejected (COMFX) plus the class's: a
commodity-price term in the exchange-rate law's long-run anchor (`AU_S_BAR`'s construction) with the FEER leg's share re-read (the
M7/§5.21 record). Eligibility: estimated and significant on AU data, or sourced from the class; a parameter supported only by the
0.22–0.27 comparator is ineligible (it is the test, not the source). Ruling R-DB9 with the test fixed: the impact elasticity in
R0, bar = the control's measured value × 3 (an order-of-magnitude move, not the band), side conditions on `eps_i` FX (fx_ok leg) and the
RER's Q200 reading (no new LR3 loss).

**DB5.3 The import-price real-income channel, in gap form (§4 4.12).** IR8.2 was reverted because its level term was normalised on the
launch quarter's relative price and drifted on the projection. The gap-form redesign: the term reads the import-to-consumer relative
price's DEVIATION from its own projection path (a gap that is zero on the no-shock path by construction), so C-Q1 is met by
construction and must be shown at Tier 0 before any battery (0.5). Prereg carries IR8.2's prereg as its parent, the fuel arm
(`fuel_10pct_8q`) and the `eps_s`, `eps_tot_perm`, `eps_pQ_nm` families as named arms, D2′ at the calibrated import share, and the
consumption sign on the fuel arm as the purpose test with the control's sign as the bar. The core-inflation real-rate half of IR8.1
(b) is a separate candidate and is pre-registered separately; landing one does not license the other.

**DB5.4 World demand: the business-investment sign** (diagnosis only; the half-size GDP effect is closed, §1.-544). On `eps_wdr`
(+1 % permanent): the business-investment host decomposition (DB1.1's instrument) at Q4–Q16; the user-cost rise's share versus the
accelerator's. If the sign is the user-cost term reading the forward 10-year (disclosure 21's family) it is disclosed with the trace;
if it is the accelerator reading GDP that does not rise because exports are capacity-set, it is the closed item's consequence and is
disclosed as such. No build.

**DB5.5 Rulings R-DB8/R-DB9** on DB5.1–DB5.2's menus, each with its decision rule fixed before the build; DB5.3 is ruled at DB0.3 if the
principal wants it built (it has a parent ruling, R185) or here.

**DB5 exit:** each of the four is FIXED, DISCLOSED with its trace, or CLOSED NEGATIVE with its test; disclosures 11, 12, 16, 18 rewritten
by the landing rows; the readiness matrix row "exchange-rate, terms-of-trade, world-demand or import-price scenarios" re-scored.

---

## §8 DB6 — documentation and handover (parallel with DB2–DB5; no model change)

**DB6.1 The dd model description** (`documentation/rdp/appendix/gen/` + a standalone `documentation/AUSPAC_MODEL_DESCRIPTION.md`,
both GENERATED): `tools/make_dd_model_description.py` (MATLAB-free) reads `auspac/aux/auspac_model_object.json` (freshness asserted),
`auspac/model/consumption_joint.mod` (equations, by the `[name=...]` tags), the block `.mod` comment headers (the economics, which are
well written), `auspac/simulation/identities/*.inc`, and DB2.1's provenance table. It writes: equations by block in the paper's
Appendix B pattern (ECB-MC's), with each equation's variables linked to the glossary; the variable glossary with units (the two unit
classes stated per variable); the parameter table with provenance class, value, t/s.e. and sample; the h-vector table (D2 pattern).
A consumer-side guard **Check DD-DESC** (the `check_appendix_tables.py` pattern) asserts the generated text matches the compiled object
(equation count, parameter count, every name) and is in the sweep and pre-commit on staged paper files. The `.inc` identities get
one-line comments as part of this row (zero today).

**DB6.2 Paper re-target (R-DB5 (a)).** Section by section: S02 overview rewritten for the model of record (dimensions from
`model_facts.py --check`); S03 expectations rewritten around the dd belief layer and the three regimes; S04–S10 each rewritten to
describe the dd block, with the ll text moved to a historical appendix ("The feature reference", with its own frozen tables); S11
properties from the class table and the comparator overlays (already dd); S12. Appendices B–D from DB6.1; E (data) updated to the
2026Q2 vintage with the constructed inputs stated; F (solution) rewritten for the backward/PF solvers with DB4.8's stability
statement; G (OOS) replaced by the dd evaluation (REPORT.md) and DB4.3's episodes; H (record). The abstract quotes one model. The 47
dead paths: a new guard **Check PATHS** greps every `\texttt{...}`/`\path{...}` and code-formatted path in `documentation/rdp/**/*.tex`
and `*.md` under `auspac/` and asserts existence (allow-list for intentionally historical paths marked `[superseded]`); it runs in
the sweep and pre-commit on staged `.tex`. The rename damage ("an AUSPAC of the ll form", "the AUSPAC's") is fixed by a grep of
`AUSPAC of`, `the AUSPAC's`, `AUSPAC-side` with each hit read. The RBA deck (`research/paper_rdp/rba_deck/`) is rebuilt from S02 and
S11 or withdrawn (a line in its header saying which).

**DB6.3 The known-limitations note** (`auspac/KNOWN_LIMITATIONS.md`, generated head + written body): the 28+ DISCLOSURES lines (verbatim,
pulled at build so they cannot drift), the §4 parked items in one line each, the forecast-evaluation result in four sentences, the
data constructions, the validity range from DB4.6, the horizon caps, the regime guidance (which regime for which question, the
R0/MCE/HY spread as the uncertainty band), and the "not fit for" list from the readiness matrix. Check SCN S2's ownership rule
extends to it. 0.13 applies.

**DB6.4 README split.** `auspac/README.md` becomes a ≤ 300-line manual (layout, conventions that still bind, how to run each thing,
pointers) and `auspac/README_BUILD_HISTORY.md` keeps the diary verbatim. The first screen names only objects that exist (`model_facts.py`
asserts each name in a new tiny guard, **Check README-NAMES**). The root README's table points to the manual and to KNOWN_LIMITATIONS.

**DB6.5 The operator guide** (`auspac/OPERATOR_GUIDE.md`, 20–40 pages): install (after DB7.1's config file), machine requirements and
measured timings, the data update (QUARTERLY_UPDATE_PROCEDURE folded in), running a scenario and optimal control, reading walls and
disclosures, what an operator may and may not touch (pins, ratchets, calibration files), what to do when a run fails (the report-token
rule, the segfault dump, the fallback chain), and the vintage smoke test (DB7.3). 0.13 applies.

**DB6.6 The ruling index and the open-items statement.** `research/RULINGS_INDEX.tsv` (R-number, date, question in one line, decision
in one line, decided by principal / agent-provisional / ratified, register anchor), generated by a script that parses the register's
headings and is hand-corrected once (a ratchet pin on its row count); `research/OPEN_ITEMS.md`, ten lines, regenerated at every
phase close. The register's header is rewritten to point to both and to cite `auspac/` paths (its `dynare/` lines).

**DB6.7 Stale example reports.** `run_scenario.sh` gains a post-run check that the report's disclosure count equals `DISCLOSURES.txt`'s
(Check SCN S8), and the 13 examples are re-run whenever DISCLOSURES changes (a hand act listed in §3.0's landing acts).

**DB6 exit:** 0.13's three questions answered from the documents alone by a fresh reader; Checks DD-DESC, PATHS, README-NAMES, SCN S8 in
the sweep; the paper builds with no dead path and one model in its abstract.

---

## §9 DB7 — portability and operations (no model change)

**DB7.1 One config file.** `auspac/aux/auspac_env.sh` (zsh/bash; exports `AUSPAC_MATLAB`, `AUSPAC_DYNARE`, `AUSPAC_ROOT`) and
`auspac/auspac_paths.m` (reads the same values via `getenv`, with the current literals as the documented DEFAULT when unset, so today's
machine keeps working). `apply_DB7_1.py` rewrites every `/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab` and
`/Applications/MATLAB_R2026a.app/bin/matlab` literal in `auspac/**` and `data/**` (`.m`, `.sh`, `.py`) to the config read, with an
anchor assert on the count (124 + 47 at writing) and a post-apply assert of zero remaining in live code; `.txt`/`.done`/`.log` evidence
files are NOT edited (history). The runners (`run_step.sh`, `run_step_fast.sh`, `run_mini.sh`, `run_unconditional.sh`, `run_block_check.sh`,
`run_r0_diag.sh`, `run_sector_probe.sh`, `run_scenario.sh`, `run_guard_sweep.sh`) source the env file; macOS-only calls (`stat -f %m`,
`caffeinate`) get a portable branch. A guard **Check PATHS-LIVE** fails on any new absolute user path in live code. Control: the full
battery on this machine after the apply is bit-identical to IR6's report set (the `.done` compare).

**DB7.2 Aggregated guard sweep.** `run_guard_sweep.sh` prints a summary (`N PASS / M non-PASS / K empty`), lists the non-PASS with
their one-line verdicts, and exits non-zero on any non-PASS or empty verdict; guards that fail by design between a landing and its
re-pin (U, W) are declared in a small allow-file with the row that owns the exemption, so a silent failure cannot hide behind them.

**DB7.3 Vintage smoke test.** `auspac/run_vintage_smoke.sh`: after a pilot, run the no-shock path to H = 160 in R0 and assert finite,
bounded prices (every price level's growth inside ±4× its historical s.d. over the horizon), the u-gap inside ±3 pp, and C-EQ on the
+100 bp leg; print a token. QUARTERLY_UPDATE_PROCEDURE lists it as a mandatory step before the battery. Its bar is calibrated on the
record vintage (it must pass today, and fail on the 2022Q2 clone build of DB4.1: both are run and printed).

**DB7.4 Second-machine run (R-DB6).** From a fresh clone on the named machine: `BOOTSTRAP.md`'s recipe with the env file set; one
example scenario in each regime; `run_mini.sh`; then `run_step_fast.sh CLEAN2`. Report: the edited-path list (must be empty after
DB7.1), timings, and byte-equality of the reports against this machine's. BOOTSTRAP.md is rewritten from what actually happened.

**DB7.5 Scripted data builders.** `data/build_labour_macro_series.m` (ABS 6202/6291 reads; the series today has no committed
builder) and `data/build_us_ygap.m` (the OECD/BEA route as the documented construction, with the FRED/CBO route behind a flag for a
machine that can reach them); both print a diff against the committed CSV on first run (must be ≤ rounding on the record vintage).
`data/DATA_DICTIONARY.md` regenerated for the dd model's inputs.

**DB7.6 Repo hygiene for an institutional review.** `.gitignore` rewritten as a short rule set with the negations listed once; the
untracked `auspac/*.log` moved under `auspac/ledger/logs/` by the runners; the single tracked e-mail address replaced by a role
address; a `CONTRIBUTING.md` stating the AI-assisted authorship and the register's role.

**DB7 exit:** a clean clone runs on a second machine with one config file and no edits; the sweep has one verdict; a bad vintage cannot
reach a battery silently.

---

## §10 DB8 — forward regimes: an unannounced-surprise sequence

**DB8.1 Design** (`scenario_run_fwd.m`, a new `"credibility": "surprise"` spec value beside the default `"announced"`): for a
conditioned path over quarters 1..K, solve K perfect-foresight problems, the k-th launched at quarter k from the realised state of the
(k−1)-th with only quarter k's leg value known and the remainder of the path at the no-shock value; concatenate the realised first
quarters. This is the "sequence of surprises" the class papers draw beside their announced paths (ECB-(RE)BASE's two conventions;
cite the figure). Cost: K forward solves per leg; H ≤ 160 and K ≤ 16 at first.

**DB8.2 Walls.** S2/S3/S4 as today; **C-EQ-S**: a one-quarter surprise equals the fired `eps_i` arm in that regime to 1e-9 (by
construction identical to the announced one-quarter path, which is the control); **C-SEQ**: for K = 1 the surprise and announced
solutions coincide; for K > 1 the difference between them is printed per leg and is the forward-guidance effect. Check SCN S9 runs the
K = 1 identity on an example spec.

**DB8.3 Examples and docs.** `EXAMPLE_policy_rate_MCE_surprise.json`; the README's "What the tool will not do" loses its first line and
gains the cost statement; disclosure 9 rewritten.

**DB8 exit:** an SMP-style scenario (a rate path the market does not fully believe) can be run outside R0, with its announced twin
beside it.

---

## §11 DB9 — close-out

**DB9.1** Record battery on the final model (`run_step_fast.sh DB9`), landing hand acts (lr and three-regime re-pins, parity re-freeze,
`make_auspac_regime_table.py`, README §6.2, sector probe), guard sweep at its new aggregated verdict.
**DB9.2** Comparator re-run (`run_rerun_*.sh` pattern) and class-table re-score; `SUMMARY_peaks.md`; DB4.4's table regenerated.
**DB9.3** `DISCLOSURES.txt` final: lines removed only by the landings that closed them, in the same commit; new lines owned.
**DB9.4** Declaration Amendment 8 and a REVIEW.md addendum: every blocker's end state (FIXED / DISCLOSED / CLOSED NEGATIVE / RULED LIMIT).
**DB9.5 Readiness matrix re-score.** Each row of REVIEW.md §0's matrix re-read against the evidence, by a fresh-context agent that has
read REVIEW.md and the evidence folders only, with a one-line verdict per row and the pointer. A row still "not fit" that the
principal has not ruled a permanent limit is the next programme's first item.
**DB9.6** Register entry, ledger rows closed, memory note.

---

## §12 Ledger rows (Phase DB) — add all at DB0.1, status OPEN

| id | stage |
|---|---|
| DB0.1 | folder, ledger block, A60, register opening |
| DB0.2 | baseline read on the record |
| DB0.3 | rulings R-DB1..R-DB6 |
| DB0.4 | lean battery: pf_phase2 landing tier + warm start (equality run) |
| DB0.5 | lean battery: example tiers + Check SCN S3 classes (one MATLAB regeneration pass) |
| DB0.6 | lean battery: class-table paths shared with the LR probe; hyb A/D landing tier (equality run) |
| DB1.1 | decomposition instrument and its four controls |
| DB1.2 | Tier-0 measurement on the six hosts |
| DB1.3 | decision under R-DB2 |
| DB1.4 | LIVE remedy row (only if ruled) |
| DB2.1 | provenance table + Check PV-TAB |
| DB2.2 | native-vs-anchor tests in block reports |
| DB2.3 | host roots + Check ROOTS |
| DB2.4 | EC profile likelihoods |
| DB2.5 | principal's items from DB2.4 (if any) |
| DB2.6 | m=1 wedge at current lags |
| DB2.7 | calibrated-leg sensitivity table |
| DB2.8 | disclosure lines 29–32, line 3 rewritten |
| DB3.1 | class price-target conventions read; README superseded marks |
| DB3.2 | scratch ULC-markup comparison |
| DB3.3 | ruling R-DB7 |
| DB3.4 | LIVE ULC-markup row (only if ruled (b)) |
| DB3.5 | rule disclosure line 33, scenario-tool refusal + SCN S7, r* ruling question |
| DB4.1 | post-COVID recursion diagnosis and ruling; T2 completion |
| DB4.2 | launch-dive trace at six launches |
| DB4.3 | four episode replications |
| DB4.4 | Australian evidence table; RBA band row scoreable |
| DB4.5 | RBA published-forecast comparison (R158) |
| DB4.6 | shock-scale ladder + validity range (line 34) + tool warning |
| DB4.7 | T = 300 re-solve of the published forward examples |
| DB4.8 | stability statement |
| DB5.1 | eps_s unemployment sign diagnosis |
| DB5.2 | commodity→AUD impact re-measure + mechanism menu |
| DB5.3 | LIVE import-price income channel, gap form |
| DB5.4 | world-demand investment sign diagnosis |
| DB5.5 | rulings R-DB8/R-DB9; DB5.x LIVE rows as ruled |
| DB6.1 | dd model description generator + Check DD-DESC |
| DB6.2 | paper re-target + Check PATHS + rename fixes + deck |
| DB6.3 | KNOWN_LIMITATIONS.md |
| DB6.4 | README split + Check README-NAMES |
| DB6.5 | OPERATOR_GUIDE.md |
| DB6.6 | rulings index + OPEN_ITEMS.md + register header |
| DB6.7 | SCN S8 report-disclosure count; examples re-run |
| DB7.1 | config file + path purge + Check PATHS-LIVE |
| DB7.2 | aggregated guard sweep |
| DB7.3 | vintage smoke test |
| DB7.4 | second-machine clone-and-run |
| DB7.5 | scripted data builders + data dictionary |
| DB7.6 | repo hygiene |
| DB8.1 | surprise-sequence design and build |
| DB8.2 | walls C-EQ-S, C-SEQ, SCN S9 |
| DB8.3 | example, README, disclosure 9 |
| DB9.1 | record battery and hand acts |
| DB9.2 | comparator and class-table re-run |
| DB9.3 | DISCLOSURES final |
| DB9.4 | Amendment 8 + REVIEW addendum |
| DB9.5 | readiness matrix re-score |
| DB9.6 | register, ledger, memory |

---

## §13 Traps checklist (WORKFLOW_IRF_ISSUES.md §9 applies in full; these are new or newly relevant)

- **The decomposition's residual row is the instrument's own wall.** A non-zero residual means a term was missed; the whole table is
  invalid, not approximately right (DB1.1 C2).
- **A `dl` kind on a component that is not a level member of the companion mints a wrong h** (README conventions). DB1.4 (i) must
  show each gap component IS a level member of its companion before declaring `dl`.
- **Editing the generated joint `.mod` keeps the block's estimated constant**: every DB1/DB3/DB5 form change goes through the block and
  the pilot in a clone.
- **A level term normalised on the launch quarter drifts on the projection** (DP2c, IR8.2): normalise on the projection and read C-Q1
  at Tier 0 before any battery.
- **"Inside the RBA band" is not scored until the row is compared** (class-table P2 footer). Make the row scoreable before quoting it.
- **The example reports go stale the moment DISCLOSURES changes** (16 of 28 today). Re-run them as a landing act; SCN S8 enforces it.
- **The ll-era numbers in §4 (4.3's 12×) are not dd measurements.** Re-measure before any mechanism is proposed (DB5.2).
- **A generated document that is not freshness-checked is a second README diary.** DD-DESC, PATHS and README-NAMES exist so the new
  documents cannot drift silently.
- **zsh expands `=word`** (0.14).
- **A path purge that edits evidence files rewrites history.** DB7.1 edits live code only and asserts its count.

---

## §14 Effort, dependencies and exit

| phase | effort | waits on |
|---|---|---|
| DB0 | half a session + 3 lean-battery rows (one session each + an overnight equality battery each) | — |
| DB1 | 1 session (test) + 1–2 (remedy, mini, battery) | DB0.3; DB0.4–0.6 so the remedy's battery is the lean one |
| DB2 | 1–2 sessions | DB1 outcome (re-run DB2.3/2.7 after DB1.4 if it lands) |
| DB3 | 1 session (+1–2 if (b) is ruled) | DB2.1 (eligibility), DB1 |
| DB4 | 3–5 sessions + overnight runs | DB3.3 (scoring convention), DB1 |
| DB5 | 1–2 sessions per ruled row + minis + a phase battery | DB4.4 (evidence), DB1 |
| DB6 | 3–4 sessions, parallel from DB0 | DB2.1 for the parameter appendix; regenerated at DB9 |
| DB7 | 2 sessions + the second machine | R-DB6 |
| DB8 | 1–2 sessions | class table stable (after DB5) |
| DB9 | 1 session + record battery + comparator re-run | all |

**Exit criterion for the programme:** DB9.5's re-score shows every readiness-matrix row either "usable" with its evidence pointer, or
"ruled limit" with the principal's ruling cited. "Not ready" with neither is a carried item for the next programme, and the
declaration's Amendment 8 says so.

Start: DB0.1. Stop and report at the end of each phase.

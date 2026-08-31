# ⭐⭐⭐ THE OVERNIGHT LADDER — T1..T12 (2026-08-31 → 09-01). STANDING DELEGATION IN FORCE; RUN THE STAGES IN ORDER; COMMIT+PUSH EACH LANDED STAGE; A BLOCKED STAGE RECORDS AND MOVES ON; ONLY A §X STOP CONDITION HALTS THE LADDER.

<!-- repo-head: e5f605cb (§1.-231/-232 committed & pushed; tree CLEAN at write time) |
     twin: endo 317 (aux 65) | exo 112 | param 680 | mod_sha1 53eca10626e7 | flags: REGIME=0 |
     written: 2026-08-31 late evening -->

**Invoke in a NEW session:** *"read and implement research/NEW_SESSION_PROMPT.md"*

## §A THE STANDING AUTHORIZATIONS — quoted, scoped, and what they do NOT cover

**The delegation (the principal, 2026-08-31, verbatim):** *"commit and push then write a
next session prompt, can you make it a very long one, i want to go to bed so i wnt to setup
a very long series of stages that you can run (including implementing your recommendations
as we go without my review)"*.

What this LICENSES, for the T-stages of this driver only:
1. **Implementing the agent's own recommendations without per-item review** — including
   rulings of the class previously presented as "principal packets", PROVIDED the stage's
   prereg quotes this §A, states the recommendation AND the considered alternative, and
   records a kill as fully as a landing. The §1.-227/-230/-232 ruling form, standing.
2. **Committing and pushing each LANDED stage** (the principal's own instruction pattern
   this session: "ok push and commit then keep working"). Commit ONLY when the stage's
   acceptance is green (battery/sweep/probes as the stage specifies), with a register
   entry in the same commit; push after each commit; NEVER force-push; NEVER rewrite
   history. A stage that fails its kill clause commits NOTHING of its model edits (revert
   first), but DOES commit its prereg + scored RESULTS + register entry — the record of
   the kill is a deliverable.
3. **Wall re-arming TIGHTER at measured×3 after a repair** (the standing clause) and
   **ratchet re-pins that pass the §1.-167(1) reconciliation** (a rise matched 1:1 by
   legs leaving DEFECT), each with the reconciliation printed in the prereg RESULTS.

What this does NOT cover — **the fences hold even under delegation**:
- ⛔ `dynare/` (production) stays READ-ONLY. Never run its gates, never write it.
- ⛔ `theta_dem` stays LOCKED (Check A). The closed items of CLAUDE.md §Hard-rules stay
  closed. Option A on the shock park is RULED (§1.-232) — do not re-chase it.
- ⛔ Never impose a stylised fact against a significant estimate; comparator bands warn,
  gate walls block (the standing doctrine, unchanged).
- ⛔ The DEFECT ratchet stays at ZERO — no OPEN defect is ever licensed to make Z pass.
- ⛔ The SEALED parity record moves only as a register decision with `--register=`
  provenance AND only from a single fully-regenerated battery set (trap 54).
- ⛔ The ULC classifier menu and the W3e economic floor stay NOT TAKEN (recommended
  against at §1.-232) **unless a battery starts GATING on one** — that event alone
  re-opens them, and then T-stage rules apply.
- ⛔ Do not open Tier C quasi-industries expecting success (G12: production's own comment
  says NOT IRF-neutral; §1.-186 ruled it out of scope) — a porting tranche that reaches
  them records BLOCKED and moves on.
- ⚠ G10 — the words "PRODUCTION READY" — is handled by T2 exactly as written there:
  PROVISIONAL under this delegation, flagged for the principal's morning countermand.

## §B HOW TO RUN THE LADDER — the session protocol

1. **Verify §0 first** (every line). Then run stages IN ORDER. One stage at a time; one
   MATLAB at a time; batteries in the background with a Monitor on the `.done` token.
2. **Every stage that edits a model or data file gets a prereg FIRST**
   (`research/overnight_2026-08-31/PREREG_<T>.md`): mechanism [stated] from code read
   that session, predictions with bands, kill clauses, a control that must FIRE, the §A
   quote. Measurement-only stages get a findings memo instead. Score EVERY prediction,
   misses as prominently as holds.
3. **The stage acceptance battery**: any stage that touches `blocks/`, `data/`,
   `simulation/`, or `parity/twin_baseline.m` runs the FULL battery
   (`zsh dd_twin/run_step.sh <TAG>`) + the coherence probe + the seam probe + `diff_legs`
   against a pre-snapshot + the 15-guard sweep. Read the `.done` ABORT lines FIRST, then
   MTIMES (trap 43). Report-only/doc/aux stages run the sweep alone.
4. **The standing green-state to preserve at every commit**: PILOT ALL PASS; PF battery
   0 aborts; coherence WALLS PASS all three (0.013/0.022/0.020); ratchets at pin
   (TOTALGAP 99, INSIDE 12) or re-pinned under §A.3 with reconciliation; sweep 13 PASS +
   A GREEN + W PASS, X 2 by design, Z 33-by-design (or fewer); Check I PASS. ⚠ W is now
   PASSING and must STAY passing: any stage that regenerates one of the 11 frozen reports
   with a CONTENT change must either (a) show the change is stamp-only, or (b) re-freeze
   under §A + trap 54 (full battery set, `--register=` citing the stage) in the same
   commit. Prefer designing stages so frozen-report content does not move.
5. **A blocked stage** lands what stands, names the blocking object, writes its findings
   anyway (G14), commits the record, and the ladder MOVES ON.
6. **STOP THE LADDER** (commit the record, write `research/overnight_2026-08-31/
   STOP_REPORT.md`, end the session) if ANY of: a coherence wall FAILS; a ratchet moves
   off pin outside §A.3; a sign flip or verdict transition appears in `diff_legs` that
   the stage's prereg did not predict; PILOT bit-identity breaks; a NEW PF abort resists
   one attribution pass; any evidence of data corruption. These are the walls — they
   block, comparators only warn.
7. **Time-boxes**: an investigation stage that has not converged in ~90 minutes of work
   records its state and moves on. The porting stage T9 is the designated sink for
   leftover time — loop its tranches until the session/context budget is spent, then
   write the handover.
8. **At ladder end (or budget end)**: rewrite this driver for the next session (same
   shape: what landed, what is next, the §A delegation carries FORWARD verbatim until
   the principal revokes it), update MEMORY, commit+push.

## §0 STATE AT HANDOVER — verify every line
| | value | re-verify |
|---|---|---|
| head | `e5f605cb`, tree CLEAN, pushed | `git status && git log -1` |
| ladder state | Stage-2 CLOSED: S1 §1.-228, S2 §1.-229, S10 §1.-230 (objective 3 DONE — triple 0.0005/0.0072/0.0066, all three walls pass), S3 §1.-231, S4/S5/S7/S8 §1.-232 | the register |
| capstone | `S12A`: 0 aborts, 136 legs BIT-IDENTICAL pre/post, dims stable | `S12A.done` |
| Check W | PASS on the §1.-232 re-frozen record (from the S12A set); §1.-122 freeze preserved at `ca113981` | `check_frozen_parity.py` |
| Check Z | FAIL(33) BY DESIGN — every line an adjudicated OPEN defect; 0 unpinned/rises/stale | `check_equivalence.py` |
| guards | 13 PASS + A GREEN + W PASS; X 2 by design (T8's object) | the §F sweep |
| exit checklist | 5/6 — open leg: the clean-checkout battery (T1) | workflow file |
| leads on record | AU_N gObs margin 0.622 (T3); fiscal de-drift flow-gaps (T4); NMK miniature READD (T5); 20 UNATTRIBUTED tier-3 (T6); parity-1 TIER 2 PHASE (T7); X's 2 OPEN (T8); COVERAGE 121/377 (T9) | tokens + §1.-230..-232 |
| dead ends | per-leg g_j rates; R2 closure; capital-transition story; reverting the M6 S3 Okun port; tuning uck/ulc against estimates; re-chasing the park (option A RULED); the 28×-fence on `au_g_world`'s value; §1.-84 WDR projection slowing | §1.-226..-232 |

---

## THE LADDER

### T1 — THE CLEAN-CHECKOUT BATTERY (the last exit leg; item 6's second half)
**Objective.** Prove the twin battery runs 0-abort from a fresh clone — reproducibility
as a fact, not an in-place claim (S12A proved determinism only on the working tree).
**Steps.**
1. Fresh clone into the session scratchpad (`git clone <repo> <scratch>/auspac_clean`),
   NOT a worktree — the point is what git alone carries.
2. **Bootstrap inventory FIRST, before running anything**: enumerate what the twin
   battery reads that git does not carry. Known-suspect set: `dynare/estimation_data.mat`
   / `estimation_meta.mat` / `nairu_bar.mat` (gitignored, production side),
   `dd_twin/data/dbase.mat` and friends (rebuilt by `run_pilot` via `build_dbase` — check
   whether the raw inputs it reads are ALL tracked), `supply_calib.mat`,
   `dynare/aux/model_object.json` (tracked — verify), the belief-mint inputs. Grep the
   load/fileread sites; do not assume.
3. If a gitignored input is required: rebuild it from tracked sources in the clone if a
   builder exists (`matlab -batch "cd data; build_from_manual"` etc. per CLAUDE.md) — and
   RECORD the exact bootstrap sequence. If something is REQUIRED and NOT rebuildable from
   tracked sources, that is the stage's headline finding: record it, evaluate committing
   the artefact or its builder (a recommendation you may implement under §A — prefer a
   builder or a tracked source over committing a binary), and re-run.
4. `zsh <clean>/dd_twin/run_step.sh CLEAN1` in the CLONE + the 15-guard sweep there +
   the coherence probe.
**Acceptance.** CLEAN1: 0 aborts; tokens in S12A's classes; dims
`endo 317 | exo 112 | param 680`; sweep matches §0's green-state; a written
`BOOTSTRAP.md` (in `dd_twin/`) stating the from-clone sequence, tracked and cited from
`dd_twin/README.md`.
**Kill/stop.** A clean-clone battery that diverges from S12A's leg values beyond noise
(diff_legs against the main tree's CSV: any sign flip or verdict transition) is a
reproducibility DEFECT — stop T1, attribute (an untracked input is the first suspect),
fix under §A, re-run. Do not declare the leg met on a diverging run.
**Commit.** `feat(dd-twin): §1.-233 T1 — clean-checkout battery 0-abort; BOOTSTRAP.md`.

### T2 — G10, HANDLED HONESTLY: THE PROVISIONAL DECLARATION
**Objective.** With T1 green the exit checklist reads 6/6. §1.-191 reserves "the
definition of done" to the principal; §A's delegation is broad but the declaration is
exactly the kind of thing the morning review should see.
**Action.** Write `research/overnight_2026-08-31/PRODUCTION_READY_DECLARATION.md`: the
six checklist items each with its evidence pointer (report + register entry + commit);
the standing disclosed non-goals (the DIRECTION leg's ruled cause, the park option A,
Z's 33-by-design, the belief-content permanent absences, COVERAGE's ~49 % ceiling
without the NM deflator); and the header: **"PRODUCTION-READY — PROVISIONAL, DECLARED
UNDER THE §A DELEGATION (§1.-233); the principal may countermand on review, and until
the principal's own word appears in the register this is the agent's assessment, not
the project's."** Update the workflow's exit checklist to point at it. Register entry.
**Commit** with the register entry. No model files move in T2.

### T3 — THE AU_N TERMINAL-PE MARGIN (the recorded lead, measurement first)
**Objective.** AU_N's gObs margin has sat at 0.622 of the 0.45 wall through S2A/S10A/S12A
(target drift 3.81e-03 vs real rate 5.56e-03): **why does the employment target drift
BELOW g_y* on the PF path?** Nothing gates on it; it is the thinnest REAL-class margin
and unexplained.
**Steps.** Instrument in `research/overnight_2026-08-31/` (the s3/s1 instrument pattern,
CWD contract + leg-exact decomposition + leg-sum control): decompose
`AU_N_TARGET`'s drift on the PF no-shock path over the classifier's own window —
`AU_N_TARGET` reads `AU_NSTAR_L` + its gap legs; compare the backward path; identify
which leg carries the 1.75e-03 shortfall (candidates: `AU_NSTAR_L`'s own projection rate
vs g_LSUP; heads-vs-hours composition post-BGP1; the de-drifted gap legs). Desk-predict
before running (the prereg's P1).
**Acceptance.** The shortfall attributed to named legs to ≤10 % residual; verdict one of:
(a) COHERENT — employment's target SHOULD drift at g_LSUP-not-g_y* (labour input grows
slower than output by the productivity rate; if so the margin is CORRECT and the finding
retires the lead — likely, state it plainly); (b) a seam of the S1/S2/S10 class — then
scope-only here, schedule the repair as its own stage with the rate-series pattern.
**No edit in T3** unless (b) and the repair is one seam of the ratified class — then a
full prereg + battery per §B.3.

### T4 — THE FISCAL DE-DRIFT FLOW-GAP CLASS (scope, then repair only if live-biased)
**Objective.** The S10 prereg's STAY row: `AU_B_F/B_G/B_H` (joint :2192-2198) de-drift
their flows at the 0.75 constants while the projection grows at g* — each carries a
constant bias ≈ (0.75−g*)·w/100 on the projection. The register's PB-7-adjacent lead.
**Steps.** (i) MEASURE: the projection paths of B_F/B_G/B_H, W_G_GAP, W_G_RES and every
LIVE reader downstream (does the fiscal balance bias reach the policy rate, taxes, or
any host? map the reader closure first). (ii) If nothing live reads a biased object
beyond reporting: RECORD (the finding is "reporting-class bias, no transmission"), no
edit — that is a legitimate T4 landing. (iii) If a live channel carries it: repair by
the RATIFIED pattern — the identity de-drifts in the B_* equations read `AU_G_QNM`
(the existing series — NO new exo needed; %/q, /100 bridges), history bit-identical by
the one-rate premise, projection g_y*. ⛔ The RELATIVE pairings (`au_g_g−au_g_y` in
QN_G_TARGET/QN_GC_TARGET) and the accumulation/discount constants STAY — the BGP2-prereg
hazard, re-swept in the prereg.
**Acceptance (iii).** Full battery green per §B.3/§B.4; the measured fiscal bias → ~0 on
the projection; PILOT bit-identity; ratchets at pin; predictions scored.
**Kill.** Any unpredicted verdict transition ⇒ revert, record, move on.

### T5 — THE NMK MINIATURE READD (measure; repair only if it moves anything)
**Objective.** `AU_Q_NMK_DEM_L` (joint :2477) carries the same READD non-homogeneity in
miniature (`au_g_y·w_qn_nmk/100` vs legs de-drifted at 0.75 riding a g* economy).
Outside every wall; recorded at S10 as a lead.
**Steps.** Measure its projection drift and its reader closure (`AU_YHAT_NMK_GAP` reads
it? — verify from the .mod, not from memory). Desk arithmetic first: the wedge scales
with `w_qn_nmk` ≈ 0.18 vs Σ(w·n) — likely ≤0.01 %/q class. If measured negligible AND
nothing live biased: RECORD, done. If material: the same `AU_G_QNM` one-rate repair,
full prereg + battery. Either outcome commits with its record.

### T6 — THE 20 UNATTRIBUTED TIER-3 COMPARATOR MISSES (attribution sweep)
**Objective.** The shock-battery token has carried "20 UNATTRIBUTED" for many batteries.
Tier 3 is comparator-only (blocks nothing) but an unattributed miss is an unfinished
sentence. **Measurement/documentation only.**
**Steps.** Enumerate the 20 from `shock_battery_report.txt` / the legs CSV (`why` empty
or unattributed at tier 3); for each, one attribution line in the report generator's
registry or the pin's note field, using the existing block-decomposition machinery (the
`GDP decomposition at Qx` idiom). Batch them; do not re-derive what a pinned note
already says; a leg that resists attribution in ~10 minutes gets "NOT LOCALISED —
candidates {a,b}" which is itself an honest attribution.
**Acceptance.** The token's UNATTRIBUTED count falls to 0 (or the residual each carry
NOT-LOCALISED lines); battery re-run ONLY if the generator changed (it will have — full
battery per §B.3 since shock_battery regenerates; W-safe: shock_battery_report is NOT
in the frozen 11 — verify before assuming).

### T7 — PARITY-1 TIER 2 PHASE MISS, RE-ATTRIBUTED POST-S10
**Objective.** The backward monetary exhibit's standing "TIER 2 PHASE MISS" attribution
predates the whole BGP program; S10 moved every projection path. Refresh the phase
attribution so the standing record describes the CURRENT model. Measurement/doc only;
phase_attribution already runs per battery (25/25 LOCALISED) — this stage reconciles the
monetary exhibit's own phase notes with it and marks superseded prose [superseded].
**Acceptance.** Check U PASS after; no stale phase claims in the parity-1 report
generator's fixed prose.

### T8 — CHECK X'S TWO OPEN ITEMS (adjudicate close-or-by-design)
**Objective.** `S4:hpac_structural` and `S4:beta_ct` have ridden as "2 by design" since
their stage. Read what each actually asserts (check_twin_structure.py's own text), decide
close vs permanent-by-design, and either do the bounded fix or write the dated
adjudication INTO the check's pin/verdict file so the sweep line reads its status
honestly (e.g. "X: 2 ADJUDICATED-PERMANENT" not "2 OPEN/FAIL"). A guard upgrade of the
zero_loaded_verdicts class — EXPECTED/OPEN verdicts, ratcheted.
**Acceptance.** Sweep line self-describing; controls (if the check has them) still fire.

### T9 — S6 PORTING RESUMED (the designated time sink; loop tranches until budget)
**Objective.** COVERAGE 121/377 (ceiling ≈ 49 % without the NM deflator). The standing
porting programme (`WORKFLOW_dd_twin_M6_STAGES_3_TO_8.md`, G1–G14 at defaults) continues.
**Tranche order (each tranche = prereg → edit → FULL battery → sweep → commit):**
1. **G13's REPORTING-ONLY rows** (41 at last count — the cheapest honest coverage;
   Check C's S2 must pass on every one; do NOT let reporting rows inflate the number
   without their equations actually landing).
2. The remaining STAGE-8b Tier B items in the stage map's own order, skipping anything
   whose row says `DATA:` (piQ's NM-deflator blocker is EARNED and STANDS — re-verify
   its one named table, ABS 5204 T45/46, is still absent from the repo, then leave it)
   or `BLOCKED` (Tier C / G12 class).
3. Each tranche ≤ ~6 equations so the battery attribution stays legible; the block=own-
   .mod trap (35) and the DDFORM-vs-PORT adjudication discipline apply; Check C/F/T
   candidates verified before pinning.
**Per-tranche acceptance.** COVERAGE rises by the tranche's count; battery green per
§B.4; every new verdict transition predicted or adjudicated; UNPORTED re-pins only under
§A.3 reconciliation.
**Stop looping** when the session budget says write the handover (§B.8) — porting is
never "done" tonight; it is the sink.

### T10 — THE RDP BROUGHT CURRENT (documentation; run any time a battery is in flight)
**Objective.** The paper's twin sections describe the final Stage-2 state.
**Steps.** (i) `S02_overview.tex` — verify dims/tallies (Check I/U green already; add the
Stage-2 outcome sentence: the walled triple, the three rate-series repairs as fidelity
restorations, with register citations). (ii) `S11_properties.tex` — the exhibit-chain
adjudications (DIRECTION's ruled cause, one paragraph; the park option A, one sentence);
every number READ from a live report or pin, NEVER typed (Check P/U discipline — extend
the claim registry for any new quoted number rather than quoting unguarded). (iii) A new
short subsection or appendix note on the BGP coherence result if S11's structure has a
home for it. (iv) `documentation/rdp/build.sh` — clean build, no new warnings.
**Acceptance.** build.sh clean; Checks U, I, P, G all PASS; no [superseded] left in live
prose unmarked.

### T11 — THE TRAPS CONSOLIDATED (docs only)
**Objective.** Traps now live across DEEP_PUSH §5/§6/§7 + driver-29..55. Consolidate into
`research/TRAPS_dd_twin.md`: one numbered canonical list, each with its one-line lesson
and register citation; the driver thereafter cites the FILE. Do not renumber existing
citations — keep the numbers, fill gaps with the section they came from.
**Acceptance.** Check R/T pass (new doc, claims marked); next driver references it.

### T12 — S9 SCOPING: THE RE-ESTIMATION PROGRAMME (design memo, NO model change)
**Objective.** The charter's second half — *"recreate production first, then we
re-estimate as we go"* — needs a programme before the principal opens it. Write
`research/overnight_2026-08-31/S9_REESTIMATION_SCOPE.md`:
- What is currently PORTED-not-estimated (the fidelity-first speeds: policy, financial,
  mining, business-inv, dwelling, employment blocks — enumerate from the block reports),
  vs estimated-on-twin-data, vs calibrated — a full inventory with sources.
- The estimation questions the rulings deferred here: the park/closure design (options
  (b)/(c) as ESTIMATION questions), the flat-Phillips/ULC channel strengths (uck/ulc are
  significant estimates — the DIRECTION cause says what re-estimation could and could
  not change), the belief-companion refits (2-4-state fits — what data would identify
  more), b3-class gap loadings post-S10 (the de-drifted gap CHANGES the regressor the
  original estimates saw — name which estimates are now on a different-behaving driver;
  this is the sleeper issue, scope it carefully).
- Identification and data constraints per candidate (the coefficient policy: impose
  targets, estimate speeds, calibrate only where unidentified — and DISCLOSE).
- A staged order with acceptance tests (the battery + walls as the harness), each stage
  sized for one session.
**Acceptance.** The memo stands alone; the register entry marks S9 SCOPED (opening it
remains the principal's — the memo IS the packet). This is the ladder's natural last
stage: commit, then write the next driver per §B.8.

---

## §F COMMANDS (verbatim)
```
for g in check_belief_fidelity check_frozen_states check_coverage check_provenance \
         check_claim_names check_twin_claims check_cherrypick check_ledger_freshness \
         check_twin_structure check_twin_alignment check_param_shadowing check_equivalence \
         check_twin_irf check_frozen_parity check_zero_lock; do printf "%-26s " "$g"; \
  python3 dd_twin/aux/$g.py 2>&1 | grep -E "^(CHECK|\[)" | tail -1; done

zsh dd_twin/run_step.sh <TAG>        # full battery ~20 min; .done ABORT LINES FIRST, then MTIMES (trap 43)
matlab -batch "run('dd_twin/probes/run_bgp_coherence_probe.m')"    # walls 0.013/0.022/0.020
matlab -batch "run('dd_twin/probes/run_bgp_sector_seam_probe.m')"  # S1/S2/S10 seams + NC controls
python3 dd_twin/aux/diff_legs.py <before.csv>    # snapshot equivalence_legs.csv BEFORE any edit
python3 dd_twin/aux/freeze_parity_record.py '--register=<entry>'   # ONLY per §B.4(W) + trap 54
python3 dynare/aux/check_paper_dims.py           # Check I after any dims/tex move
grep "pf_termpe:" dd_twin/<TAG>_pf.log           # terminal-PE margins
```

## §G TRAPS — the load-bearing subset for tonight (full lists: DEEP_PUSH §5-§7, drivers 29..55)
- 43 report mtimes are the only proof a gate ran; 18 a token can quote stale files.
- 35 a block compiles against its OWN .mod; joint artefacts don't tell you declarations.
- 40 TWO unit classes; every cross-class coupling needs a VISIBLE /100 or ×100.
- 45/48 success-margin prints turn the next marginal failure into a measurement.
- 46 when a repair worsens a walled number, ask what second error was netting.
- 49 `@name` names a FUNCTION, not the workspace's anonymous handle.
- 51 decompose the law the SOLVER runs (MCE replaces pe_*_o/gn/hat with PE_MCE_*).
- 52 a max-|.| peak convention can flip a sign leg without any channel flipping.
- 53 mlP = 1: no t = −1 column; a lagged-diff deviation at Q1 is 0 by shared history.
- 54 freeze from ONE fully-regenerated battery set; frozen members QUOTE each other.
- 55 a tool that writes provenance takes the provenance as an INPUT.
- MATLAB `-batch` may segfault at teardown AFTER the work (§1.-232 accepted) — judge by
  report tokens, never exit codes; and never edit a file while its run is in flight.
- A guard firing on a ruled change is the guard WORKING: update the named site, never
  silence the guard.

## §H NON-NEGOTIABLES (unchanged, restated last so they are read last)
Mark claims `[stated]`/`[inferred]`/`[assumed-absent]`. Pre-register before editing;
predictions, kill clauses, a control shown to FAIL. Record a kill as fully as a landing.
Honour the stopping rule you wrote. `dynare/` READ-ONLY. `theta_dem` LOCKED. The DEFECT
ratchet at ZERO. Walls block; comparator bands warn and oblige disclosure, never tuning.
Commits per §A.2 only — green state, register entry in the same commit, push, never
force. The §A delegation covers THIS ladder's stages and carries forward only through
the §B.8 handover until the principal revokes it. Anything §A fences goes to the
principal's morning packet, not into the tree.

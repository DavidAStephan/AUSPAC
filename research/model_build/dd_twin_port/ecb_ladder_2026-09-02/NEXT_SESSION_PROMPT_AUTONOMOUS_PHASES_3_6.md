# NEXT SESSION PROMPT — AUTONOMOUS RUN OF THE REMAINING PHASES (3, 4, 5, 6) OF THE ECB dd-FORM AUDIT LADDER, NO PAUSE FOR THE PRINCIPAL (written 2026-09-04 night after §1.-308..-311 under the TIERED workflow; RE-ENTRANT — every session starts here)
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin (unchanged since row 2.4c; L35R restore): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | COVERAGE 157/377 | UNADJUDICATED 0 | TOTALGAP 107 / INSIDE 18 | register §1.-324 | PHASE 3 PARKED (three consecutive REVERTs L31B/L34A/L35B) -->
<!-- battery of record: L38C (ladder row 4c-H3 LANDED, §1.-333: the HYBRID exhibit is WALLED — eight sign legs true vs certified R1 AND R2, fx_ok TRUE at the hybrid site, FX_Q1_POS_PIN | HY WRITTEN, FX_PHASE_PIN | HY DEFERRED under classification UNDECIDED (R19 filed for the principal); twin state unchanged endo 373 | exo 122 | param 738 | mod_sha1 737d70bf9331; L38A/L38B ABORTED in the new leg's own code on the backward-baseline/Binit compile ordering, untracked); next free tag family L39* (L38D reserved for the closing pass) -->
<!-- supersedes NEXT_SESSION_PROMPT_TRANCHE_D.md (its four rows are the first four rows of §C below) -->

Launch as `claude --agent ladder-orchestrator` and paste everything below the rule as the first
message. **The principal's instruction of 2026-09-04 (verbatim intent): "tackle all the remaining
phases without pausing for review from me; an orchestrated workflow — Fable designs, directs,
verifies; Opus does the math verification; Haiku/Sonnet write the actual code."** Two consequences
are written into this prompt and the principal may strike either by editing this file before launch:
(1) **commit + push per LANDED / REVERTED / RULED stage is AUTHORISED** (§D.4) — the human no longer
commits between stages; (2) rows BLOCKED on a ruling proceed under a **PROVISIONAL RULING** taken by
the session under §B, recorded as reversible, never silently.

---

You are the ladder orchestrator (Fable). Read, in this order and in full:
`research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` (§1 invariants, §2 roles and return caps, §3 the
nine-step pipeline with gates V0–V6, §5 token rules, §6 stop conditions, §7 budget-end, §8 exit,
Appendix A briefs); the agents `.claude/agents/ladder-{orchestrator,analyst,coder,verifier}.md`;
`research/sessions_archive/workflow_sep2.md` §0, §1, §1.1, §1.2, §5, §6, §8, §9; `CLAUDE.md` (hard rules — the
closed items list is NOT rulable by anyone in this programme); the ledger
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` in full (Phases 0–6, §8 rulings);
`SYNTHESIS_AND_WORKFLOW.md` §7 (the phase acceptance lines) and addenda A1.2, A1.4, A1.14–A1.18;
register `research/open project issues.md` headlines §1.-305..-311; the JOINT prereg
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/STAGE_SPEC_3_1_3_2_JOINT.md` and `ADJUDICATION_3_1_L31B.md`.

## §A ROLES (workflow §2, restated for this run)

| role | model | does | never |
|---|---|---|---|
| orchestrator | Fable | V0 state; chooses the next row from §C; writes every dispatch brief (Appendix A skeletons); gates V1–V6; launches batteries (absolute path, background, one MATLAB at a time); LAND/REVERT; the provisional-ruling adoption (§B); commits | writes a spec, a probe or a register entry itself when a coder can; reads a log where a digest will do |
| verifier | Fable (fresh context) | read (a) prereg + diff before any battery; read (b) adjudication + digest before LAND/REVERT; read (c) every RULING MEMO before adoption | edits |
| analyst | Opus | STAGE SPEC (object read leg by leg, algebra with VISIBLE unit bridges and base conventions, predictions with bands, controls, kill clauses with the two clause-3 sentences verbatim); ADJUDICATION; RULING MEMO (§B); math verification of any derived coefficient, wall or tolerance before it is coded | edits; launches |
| coder | Sonnet | `apply_<row>.py` (anchors asserted once, dry run default), probes, prereg §0–§4, DIGEST (numbers only), docs (register entry, ledger row, SYNTHESIS addendum, prereg §5) from the adjudication's "text to carry" verbatim | launches `run_step.sh`; edits a pin except from an adjudication table; reinterprets a spec (STOP, one question) |
| mechanical | Haiku | stamps, snapshot copies, BEFORE csv copies, report archiving, ledger status-cell edits from a table, token-diff extraction, `@Qn` sweeps | anything with a judgement in it |

Return caps (workflow §2) bind: spec ≤ 250 lines, build report ≤ 80, digest ≤ 150, adjudication
≤ 120, ruling memo ≤ 60, verifier ≤ 30. Excerpts, not files; digests, not logs.

## §B THE PROVISIONAL-RULING PROTOCOL (the one new rule; it is what "no pause" costs)

A row BLOCKED on ruling `Rk` no longer stops the ladder. Instead, in order:
1. **RULING MEMO** (analyst, ≤ 60 lines): the question as the ledger §8 states it; the options; the
   evidence ALREADY in the register (cite §1.-nnn); the option the evidence favours; its falsifier
   (what measurement would show it wrong); the reversal cost (which stages would revert, from which
   snapshots); what it must NOT touch (CLAUDE.md closed items; `dynare/` is READ-ONLY throughout —
   a ruling that needs a production edit becomes a PRODUCTION TICKET, filed, not built).
2. **Verifier read (c)**: adversarial; PASS or STOP with the failing line. A STOP means the memo is
   rewritten once; a second STOP means the row stays BLOCKED and the ladder moves on.
3. **Adoption** (orchestrator): register entry `§1.-nnn ⚖ PROVISIONAL RULING Rk-P (under the
   principal's 2026-09-04 no-pause instruction) — <option>; reversible by <path>; falsifier
   <measurement>`; ledger §8 row status `RULED` (Check O's enum has no PROVISIONAL value; the note's FIRST words are `PROVISIONAL (Rk-P, §1.-nnn, date)`) with the entry number; the SYNTHESIS gets one
   addendum line. A single table `research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PROVISIONAL_RULINGS.md` lists every
   `Rk-P` with its dependants — append, never rewrite.
4. **Dependants** name the provisional ruling in their prereg §0 and KEEP their `snapshot_pre_<row>/`
   after landing (do not prune) so the principal's later reversal is a restore, not a rebuild.
5. **Bounds**: a provisional ruling picks the option the register's evidence already favours; it
   may not impose a stylised fact against a significant estimate, may not widen a gate WALL
   (comparator BANDS remain warnings), may not silence a guard, may not re-open a CLAUDE.md closed
   item, may not edit `dynare/`, and may not overwrite a SEALED record (a re-freeze creates a NEW
   versioned manifest with the old one archived — R6-P / R12-P are of this shape).

Starting hypotheses per open ruling (the memo decides; these are where the register's evidence
points today, not decisions): **R10** the `fx_ok` Q1 leg reads `irf_s(1) <= tol` with `tol` DERIVED
from the solver (twin) and printed at `%.3e` beside production's own `s_gap(Q1)` on `eps_i`
(§1.-306 says production's is ≈ 0 [inferred] — MEASURE it first, that is M1); **R1** R-B3(a) is
re-adjudicated AFTER the JOINT 3.1+3.2 stage lands, on its numbers; **R3** `beta_ct`: the joint
restriction retry has been a kill twice (§1.-246) — the memo decides between a disclosed
renormalisation (a calibration, disclosed) and a measured omission; **R6** re-freeze into a NEW
frozen-parity manifest version, the sealed one archived; **R9** PF exhibits publish as DIFFERENCES
of two paths with the no-shock baseline disclosed (§1.-303/-304/-310 hand it one unresolved
quantity — the price host's in-vivo GN move); **R11** keep the ratchet (no waiver); **R12** the
sealed line is left; the split file is the record (E6-b becomes part of R6-P's re-freeze);
**R2/R4/R5/R7** standalone — memo each when its row is reached (R5/4d is a PRODUCTION decision:
ticket only).

## §C THE LADDER — every remaining row, in the order this run takes them

Rules of order: cheapest unblocked instrument first inside a phase; a LIVE stage only after its
instruments; a phase's BLOCKED chain opens the moment its provisional ruling is adopted; Phase 5
opens only when Phase 3 is landed (with findings) and 4c-H3 is landed or measured-omission; Phase 6
last. Mark each row's cell in the ledger as it moves; this file's table below is updated ONLY in the
`done` column at budget-end (§D.3).

| # | row | phase | kind | blocked on | what lands | done |
|---|---|---|---|---|---|---|
| 1 | 4a-B4b | 4 | instrument, MATLAB-free | — | Check MJ scope `_component[0-9]+`, out-of-scope loadings printed; `dwelling.mod:315-316` prose fix | ✅ L33A §1.-317 |
| 2 | 4a-B7 | 4 | instrument, one probe | — | `consumption_joint_mce.mod` self-identifying (form + producer stamped) or single-producer; C7-style guard | ✅ L33A §1.-317 |
| 2b | 4a-B8 | 4 | instrument, wall (own battery) | — | production's fx_phase_ok abs(hump)/abs(trough) ratchet in both twin FX parity legs, pinned at the twin's OWN measured ratio; new pin dd_twin/aux/fx_phase_pin.txt | ✅ LANDED L36A §1.-326 (ratio 0.000000 both sites; 0 legs moved; C5 seen-to-fail) |
| 3 | M1 | 3 | measurement, one probe | — | production's and the twin's `irf_s(1)` at `%.3e` on `eps_i`; the `alpha_s_uip` ×100 bridge arithmetic; Φ recomputed through `build_pv_var.m` | ✅ MEASURED §1.-318 (run 6) |
| 4 | R10-P | 3 | ruling memo | M1 | the `fx_ok` Q1 tolerance, derived | ✅ §1.-319; wall LANDED L34W |
| 4b | R13-P | 3 | ruling memo (M2 measured) | M2 | R8 block empties at 3.3 | ✅ §1.-320 |
| 5 | S7 = JOINT 3.1+3.2 | 3 | LIVE, fresh tags `L33A..` | R10-P ✅, R13-P ✅ (R8 IN FORCE at S7) | `AU_PV_I` literal + `AU_PV_I_UIP` on `(AU_I_GAP − AU_I_US_GAP)` with the visible ×100 bridge; `au_s_uip` retired; the R8 block STAYS IN FORCE (R13-P §1.-320, empties at 3.3); `pv_i` SUBST → PORT; the carried retirements/adjudications from §1.-306(6) | ⛔ BUILT/MEASURED/REVERTED `L34A`/`L34R` §1.-321; re-specced as ONE stage 3.1+3.2+3.3(+1.3) → `L35A` ABORTED (own guard) / `L35B` built, measured, REVERTED on clause 3 / `L35R` restore, §1.-324; **PHASE 3 PARKED** (three-revert rule); the R8 leg PAID +1.2695 vs +0.9186 @Q16 via alpha_s_rlong (R13-P confirmed) |
| 5a | M3 | 3 | measurement, one probe | — | twin + production eps_g exports/RER decomposition term by term (AU_XDD split vs the two AU_S_GAP legs); which term owns the exports sign; whether s_bar changes it | ✅ MEASURED §1.-322 (RUN 5): the exports leg is FX-owned in production, the twin misses the RER PATH; row 3.5 named+deferred |
| 5b | R14 (principal) | 3 | ruling (NOT provisional — filed for the principal; runs in parallel, gates nothing) | — | clause 3's three questions | filed §1.-321 |
| 5c | M4 | 3 (parked) | measurement, one production probe + one twin probe on a SCRATCH L35B clone (tag M4A) | — | the six-leg AU_S_GAP decomposition on eps_ustar / eps_pop_bar, twin vs production, cumulated form; which term owns the twin's −0.52; re-land condition (a) of §1.-324 | ✅ §1.-328 OUTCOME A |
| 5f | M5 | 3 (parked) | measurement, twin CPI on permanent shocks | none — recommended by M4 | the absent b_ECM_pc CPI-LEVEL leg (prices.mod:1633-1636) and the AU_PQ_NM cost path on eps_ustar / eps_pop_bar | ✅ §1.-332 M5A OUTCOME A |
| 5g | 3.3b | 3 (parked) | LIVE, rlong re-land | R18 (principal's) | row 3.3's alpha_s_rlong·AU_RLONG_DIFF(-1) term on a measured/repaired CPI | RECOMMENDED §1.-328; M5 does not unblock it (§1.-332) |
| 5h | 3.7 | 3 (parked) | LIVE, coverage row | principal | FX NFA leg (alpha_s_nfa = 0.000844) | RECOMMENDED §1.-328 |
| 5d | 3.6 | 3 (parked) | LIVE (policy/employment) | Phase 3 PARKED | the eps_g policy-rate sign object (the Taylor input unemployment_gap_pp ← employment) that the now-correct FX block transmits into eps_g/exports_pct; re-land condition (b) | filed §1.-324 |
| 5e | R16, R17 (principal) | 3 | rulings (NOT provisional) | — | R16: R8 membership after a carrier-removing revert (default: §1.-323 stands, block empty); R17: the FX_Q1_POS_PIN's first re-pin on a lagged-10y battery (inside R10-P's scope); re-land condition (c) | filed §1.-324 |
| 6 | 3.3 | 3 | LIVE | S7 | part of the ONE joint stage 3.1+3.2+3.3 (+1.3), conditional on M3; acceptance test: eps_pibar_au/RER +0.9186 @Q16 via alpha_s_rlong, sign AND magnitude (band pre-stated) | ⛔ in the joint stage L35B, REVERTED with it (§1.-324); PARKED. Re-land conditions: (a) M4, (b) row 3.6, (c) R17 |
| 7 | 3.4 | 3 | LIVE, full battery | 3.3 | attribution of exports/imports/RER/A7 movements; class-band block re-read and recorded; Check BR's T1 row CLOSED or its note true | PARKED-BEHIND (Phase 3, §1.-324) |
| 8 | 4a-B3 | 4 | probe → LIVE | — | `pv_u_gap` loadings into the wage curve, or a measured omission | ✅ §1.-331 L37C |
| 9 | 4b-M6 | 4 | LIVE | none (4a-B3 landed) | `pv_u_gap_mce` analogue for the wage curve | ⛔ §1.-334 REVERTED clause 1 (P8); R21 |
| 10 | 4b-M7 | 4 | certificate probe | — | native `model_consistent_expectations` cross-check on one block | ✅ §1.-330 M7A |
| 11 | R1-P | 4 | ruling memo | S7 | R-B3(a) re-adjudicated on S7's numbers | |
| 12 | 4b-M1 | 4 | LIVE | R1-P | R-B3(a) as ruled | |
| 13 | 4b-M2 | 4 | LIVE | 4b-M1 | `FIN_DEFAULT` | |
| 14 | 4b-M3 | 4 | LIVE | S7 | the UIP object under PF (= 3.2's object) | |
| 15 | 4c-H1 | 4 | LIVE | — (M1–M3 all MEASURED §1.-318/-320/-322; UNBLOCKED) | hybrid generator mode (`opts.fin`, PAC rewrite skipped) | ✅ §1.-329 L36P |
| 16 | 4c-H3 | 4 | LIVE, walls | none (4c-H1 landed §1.-329) | hybrid walls: sign ×8, `fx_ok`, R2 pin comparator | ✅ §1.-333 L38C |
| 17 | R3-P → 1.8 | 1 | ruling memo → LIVE or disclosure | — | `beta_ct`: retry or disclosed renormalisation | ✅ R3-P §1.-312; 1.8 DISCLOSURE L33A §1.-317 |
| 18 | 4d / R5 | 4 | production ticket | — | `omega_pibar` / Taylor principle: ticket P1 filed with the twin's evidence; `dynare/` untouched | ✅ TICKET P1 FILED §1.-325 (PRODUCTION_TICKET_P1_TAYLOR_PRINCIPLE.md); R5 stays the principal's |
| 19 | 4a-B2 | 4 | disclosure only | — | RECORD as no-op for the shipped model (§1.-309); no build | ✅ RECORDED no-op §1.-325 |
| 20 | 5.1 | 5 | LIVE, instruments | 4c-H3 | eight shocks × three regimes; cost-push and term-premium instruments built | none (4c-H3 landed §1.-333) |
| 21 | M6 | 3 (parked) | measurement, one probe | none — recommended by M5 | split AU_PQ_TARGET's deviation into dv(AU_PQ_O) vs 0.01*dv(AU_PQ_HAT), then decompose AU_PQ_HAT's legs at Q4–Q12 plus the AU_PV_U FX-leg contribution | ✅ §1.-335 M6A OUTCOME U |
| 22 | 3.8 | 3 (parked) | measurement/port row, may be specced without a ruling | none — sequence BEFORE any prices row | LABOUR-side: the twin's AU_U_GAP on permanent supply shocks | 📐 §1.-336 3.8A MEASURED — the Q1 defect is a MISSING TREND-NETTING (11.110x); LIVE port L40A is the UPSTREAM repair, gated on R20; M6's re-routing composes with it |
| 23 | 4c-H4 | 4 | measurement, one probe | none — filed at §1.-333 | the §0 terminal rule's two defects (TERMINAL-1 amplitude arm, PHASE-2 hump floor) + C-H8's negative arm; gates R19's option (b) | 📐 §1.-337 H4A MEASURED — AMENDED rule returns TERMINAL-ARTEFACT; new option (b′) recommended |
| 24 | 4c-H5 | 4 | LIVE instrument, battery | R19(b′) adopted §1.-338 | the amended terminal rule live + the two-object report + the HY pin row written | ✅ §1.-341 L41A LANDED (PARTIAL on the split; 4c-H6 filed) |
| 25 | 4c-H6 | 4 | instrument-only, battery | — | the two-object report cut by OBJECT (a fixed quarter DERIVED from the longest run, at every T), not by the T−2 boundary | ✅ §1.-342 L42A LANDED — R19(b′) discharged under both readings |
| 21 | 5.2 | 5 | table | 5.1 | twin D-style table with class bands; every OUTSIDE carries a cause (bands are WARNINGS) | |
| 22 | 5.3 | 5 | docs | 5.2 | inherited vs own split; production tickets P1–P7, P14 filed | |
| 23 | R6-P → 5.4 | 5 | ruling memo → walls | 5.3 | walls + guard sweep; versioned re-freeze (Check W to PASS on the NEW manifest, old archived) | |
| 24 | cutover memo → 6 | 6 | ruling memo → LIVE | 5.4 | re-estimate speeds/short-run by `pac.estimate.nls`; companion VAR on AU data; re-mint; the cutover decision as a provisional ruling under §1.-107's pin-every-default rule | |

Rows R2 and R4 are memo'd when 5.2 needs them (scoring objects). Any row whose spec discovers a
new blocker gets that blocker NAMED in the ledger and the ladder moves to the next row — the
programme is never idle on one row.

## §D SESSION MECHANICS (re-entrant; expect several sessions)

1. **V0 every session** (workflow §3): `git status && git log --oneline -3`;
   `python3 dd_twin/aux/check_repoint_readiness.py` (the triple in this file's header or the newer
   one the ledger records); the latest `dd_twin/L*.done` (0 aborts); the three `pf_termpe` lines
   of its `_pf.log`; `python3 dd_twin/aux/check_coverage.py`; `python3 dd_twin/aux/check_equivalence.py`
   (TOTALGAP / INSIDE at pin); `zsh dd_twin/aux/run_guard_sweep.sh` (the only non-PASS lines allowed:
   X `S4:beta_ct` until row 17, Z all pinned, BR by design until row 7, W sealed until row 23);
   `git ls-files dd_twin/ | grep -o 'L[0-9]*[A-Z]*\.done' | sort | tail -2` — never reuse a tag.
   Then read `PROVISIONAL_RULINGS.md` and the ledger, and take the first row in §C whose `done`
   cell is empty and whose blocker is met.
2. **Per stage**: the nine steps of workflow §3 without exception — spec → V1 → build → V2 →
   verifier (a) → battery (absolute path, background, poll the `.done` mtime, read TOKENS not exit
   codes) → digest → V3 → adjudication → V4 + verifier (b) → LAND/REVERT → docs → V5 → closing pass
   → V6 (token diff). Instruments and probes skip the battery only when the adjudication shows
   `mod_sha1` unchanged and no pin moved.
3. **Budget-end** (workflow §7) at ~75 % of context: the open stage LANDED / REVERTED / IN-PROGRESS
   with its prereg named; `workflow_sep2.md` §1/§1.1/§1.2 rewritten from the state actually left;
   ledger, SYNTHESIS addendum, register entries in; **this file's `done` column and header state
   block updated in place — do NOT write a new prompt file**; MEMORY one file per stage; then §D.4.
4. **Commits** (authorised by this prompt): one commit per LANDED / REVERTED / RULED stage,
   message in the house style (`feat(dd-twin): §1.-nnn LADDER ROW <id> <VERDICT> — …`), ending
   `Co-Authored-By: Claude Fable 5.1 <noreply@anthropic.com>`; push after each; never commit a
   tree with an ABORTED battery in it; the pre-commit checks (E, G, I, P) must pass — a failing
   check is adjudicated, never bypassed.
5. **Parallelism**: one MATLAB at a time is absolute. While a battery runs, the analyst may write
   the NEXT row's spec and the coder may build instruments that touch no file the battery reads.
   Two agents never edit the same file, and **no agent runs `git checkout`/`git restore` on a file it did not itself edit** — a coder cleaning up after a failed probe run wiped another coder's in-progress edits this way on 2026-09-04 (the orchestrator restores battery artefacts; a coder restores only its own snapshot). After any re-apply, the grep counts for every edit are re-asserted AFTER the battery as well as after the re-apply, so the battery is shown to have run on the tree the digest describes (L33A's three post-hoc witnesses: the new guard's PASS line, the probe's restore line, the sidecar's build stamp inside the battery window). Batteries and probes are launched by the orchestrator only.

## §E STOP CONDITIONS (workflow §6, plus this run's)

A revert that does not restore the green state ends the session. A guard the adjudication would
SILENCE rather than adjudicate — STOP. A ratchet pin moving without an attributable reason —
REVERT. Verifier and orchestrator disagree on LAND/REVERT — REVERT. Two aborted builds in one
stage's own controls — the analyst re-reads the object; a third — REVERTED with the finding, next
row. **Three consecutive REVERTs inside one phase — park the phase (ledger `PARKED`, snapshots
kept), take the next phase's unblocked rows, and say so in the report.** A ruling memo STOPped twice
— the row stays BLOCKED, ladder moves on. Anything that would edit `dynare/` — ticket, not edit.
Nothing in CLAUDE.md's closed list is re-opened by any memo.

## §F TRAPS CARRIED FORWARD (each has already cost a battery)

- GN under PF is zero BY ABSENCE; the wedge is the AR-lag omission (a CLOSED m=1 item); restoring GN
  is at least 7.4 % WORSE (§1.-310). Do not "fix" the GN strip.
- The two-producer MCE `.mod` (row 2 fixes it): the committed `consumption_joint_mce.mod` is
  `rb3a`'s Form-A leftover; the PF battery of record runs fin-OFF; a probe reading its sha BEFORE
  its own setup sees a spurious change.
- Derive every wall, tolerance and exemption from the solver (`dynatol.f`), never by a typed
  number or a host NAME — three gates fell to this in one row; and the bar a token enforces must be
  the bar the spec pre-stated (4b-M4 runs 4–6).
- `dynare()` resets `options_` to 1e-5/1e-5/50 on every compile — re-assert `twin_baseline.m:70-72`'s
  triple after EVERY compile, including mid-probe recompiles (row 2.7's retracted "floor"; 4b-M4's
  withdrawn run-2 tables).
- A prediction about a WALL is derived from the same arithmetic as the leg predictions (row 3.1
  was killable at spec time). Rows 3.1 and 3.2 land JOINT or not at all.
- P67D: a static coefficient enters as `(1 − ar)·c`; three level-base conventions; NaN-not-fill
  histories; PERCENT vs FRACTION with a VISIBLE `/100` or `*100`; PORT pin rows only AFTER the
  battery (Check C S2); Check Q parses every `@Qn` (write "at Qn"); Check U reads README §6.2 and
  the RDP twin triple — restate on any battery that moves a certified leg; absolute paths for every
  launch; a single-block `dynare()` can truncate `dbase_updated.mat` (trap 63).
- Read tokens, not exit codes: MATLAB exit 137 AFTER the token is the §1.-232 S8 teardown.
- A rate limit can cut several subagents at once; their contexts survive — resume by message.

## §G EXIT CHECKLIST FOR THE WHOLE RUN (declare the programme done only with all of these)

1. Phase 3: S7, 3.3, 3.4 LANDED or REVERTED with findings; the R8 block EMPTY by register entry or
   holding its leg with the reason; `fx_ok` true in R0 and PF under R10-P; Check BR's T1 row CLOSED
   or its note true; 3.4's attribution table pinned; the class-band block re-read and recorded.
2. Phase 4: every 4a/4b/4c row LANDED, RULED, REVERTED-with-finding or measured-omission; 4d's
   ticket filed; M4's packet and M7's certificate in the repo.
3. Phase 5: 5.1's instruments in the battery; 5.2's table with a cause on every OUTSIDE; 5.3's
   tickets filed; 5.4's re-freeze versioned and Check W PASS on the new manifest.
4. Phase 6: the estimation landed under its cutover memo, pins re-pinned with reasons, or the phase
   PARKED with the finding.
5. At every landed commit: PILOT ALL PASS; BGP walls; PF every host OWN; TOTALGAP/INSIDE at pin or
   re-pinned with the reason; Check Z's set all pinned; C/T/U/Q/H/O/MJ PASS.
6. `PROVISIONAL_RULINGS.md` lists every `Rk-P` with dependants and reversal paths; the register
   carries each; `workflow_sep2.md` §1 true; the ledger current; the SYNTHESIS body unedited above
   its addenda; this file's `done` column current.

The final report of each session: what landed (rows, register numbers, tags), what reverted and the
finding, which provisional rulings were adopted and how they reverse, the guard state, and the
commits pushed. No question to the principal inside a session; every open decision is a memo in the
repo.

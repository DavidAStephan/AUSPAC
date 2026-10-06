# NEXT SESSION PROMPT — the TIERED ladder (workflow `research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md`), starting at stage S1 = row 2.4c
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin: endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 b5371d97a5d3 | COVERAGE 156/377 = 41.4 % | UNADJUDICATED 1 | register §1.-301 -->

Launch the session as `claude --agent ladder-orchestrator` and paste the block below as the first
message. `NEXT_SESSION_PROMPT_24c.md` is NOT superseded: it is stage S1's technical brief and the
orchestrator pastes its numbered item 1 into the analyst's brief.

---

Read `research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` in full (it is the plan), then
`research/sessions_archive/workflow_sep2.md` §1, §1.1, §5, §6, §8, §9, then `research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md`
Phase 2, Phase 3, Phase 4 and §8, then the headlines of register entries §1.-298 to §1.-301, then
`research/model_build/dd_twin_port/ecb_ladder_2026-09-02/NEXT_SESSION_PROMPT_24c.md` (stage S1's brief; its standing-rules
paragraph is current).

**V0 before anything** (the workflow's §3): `git status && git log --oneline -6` (tree CLEAN and PUSHED at `b46212db`
or a later commit that only adds this workflow's files), `python3 dd_twin/aux/check_repoint_readiness.py`
(`endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 b5371d97a5d3`), `dd_twin/L28B.done` (0 aborts; C, T, U, Q, H, O PASS;
Z 45 all pinned; W and BR FAIL by design), the three `pf_termpe` lines in `dd_twin/L28B_pf.log`
(`AU_PQ_NM … own +1.5739e-02 -> OWN`; `AU_IH … gap-drift 0.173`; `AU_IB_NM … gap-drift 0.009`),
`python3 dd_twin/aux/check_coverage.py` (156/377; UNADJUDICATED 1 = `cg_k`), `python3 dd_twin/aux/check_equivalence.py`
(TOTALGAP 110 / INSIDE 15), and `git ls-files dd_twin/ | grep -o 'L[0-9]*[A-Z]*\.done' | sort | tail -3` (`L29*` free).
If any value disagrees with the driver's §1, correct §1 first.

**THEN run the workflow's §4 ladder in order under its §3 pipeline and §2 tiers**: S1 (row 2.4c `cg_k`, LIVE,
`L29A`/`L29B`) → S2 (2.7 T19 probe) → S3 (4b-M8 probe) → S4 (4b-M9 probe) → S5 (0.7 instrument, `L30A`) → Tranche B
(3.1 `L31*`, 3.2 + row 1.3 `L32*`, 3.3 `L33*`, 3.4 `L34A`) → Tranche C as far as the budget allows. Dispatch the analyst
(Opus) with Appendix A.1, the coder (Sonnet) with A.2/A.3/A.5, the verifier (Fable) with A.6 (a) and (b) on LIVE stages
only. Check every hand-off at V1–V6 yourself; hold the ladder, not the logs; the return caps in §2 are hard.

**Standing discipline** (unchanged): prereg BEFORE any edit under driver §6 with both clause-3 sentences verbatim;
snapshot the pre-stage files and both leg CSVs; every edit through `apply_<row>.py` (anchors once, dry run); one battery
per stage, launched with an ABSOLUTE path from the repo root in the background, `.done` mtime polled; ABORT lines then
stamps then the token diff; `refresh_before.sh <TAG>` after a green landing; the register entry BEFORE the closing pass;
the ledger row in the same commit. **Commit and push each LANDED or REVERTED stage** (this sentence is the per-stage
commit authorisation the workflow's §1.6 requires; subagents never commit). Rows BLOCKED on R1/R3/M1–M3/4c/4d/Phase 5/6
stay blocked; do not rule for the principal. Traps that bit on 2026-09-03 are listed in `NEXT_SESSION_PROMPT_24c.md`'s
last paragraph and in the agent files — they are in force.

**At budget end** (workflow §7): land, revert or park the open stage; rewrite `workflow_sep2.md` §1 from the state you
leave; ledger, addendum, register; write `NEXT_SESSION_PROMPT_<next stage>.md` in this shape; update the workflow's §4
status column; MEMORY one file per stage; tree committed and pushed.

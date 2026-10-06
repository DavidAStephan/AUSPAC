# [SUPERSEDED 2026-09-04 night by NEXT_SESSION_PROMPT_AUTONOMOUS_PHASES_3_6.md — the principal ruled the remaining phases run WITHOUT pausing for review; its §C rows 1–4 are this file's four rows. Do not launch from this file.]
# NEXT SESSION PROMPT — the two cheap instruments (4a-B4b, 4a-B7), the JOINT 3.1+3.2 pre-stage measurement M1 (BLOCKED build, unblocked measurement), then the next lowest OPEN ladder row not blocked on a ruling (4a-B3, S12) (written 2026-09-04 night after §1.-308..-311 under the TIERED workflow)
<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin (unchanged since row 2.4c): endo 372 (aux 66) | exo 122 | param 738 | mod_sha1 6d584195df63 | COVERAGE 157/377 | UNADJUDICATED 0 | TOTALGAP 107 / INSIDE 18 | register §1.-311 -->
<!-- battery of record: L32B (= L32A + the ledger-count closing pass, §1.-311) -->
<!-- supersedes NEXT_SESSION_PROMPT_TRANCHE_C.md (row 0.7 LANDED CONFINED §1.-308; 4a-B1/B4/B5 LANDED §1.-309; 4b-M4 RULED-by-default §1.-310; closing pass L32B §1.-311) -->

Launch as `claude --agent ladder-orchestrator` and paste the block below as the first message. Commit
authorisation must be stated in the first line or the session leaves the tree dirty (it is dirty now
— register §1.-308..-311, the ledger, SYNTHESIS A1.16–A1.18 and the row 0.7 / 4a-B1/B4/B5 instrument
artefacts are all uncommitted; the human commits).

---

Read `research/model_build/dd_twin_port/WORKFLOW_dd_twin_ECB_LADDER_TIERED.md` in full (§4's status column: S1/S2/S3/S4/S5
LANDED, S6 REVERTED, S7 = JOINT 3.1+3.2 BLOCKED on R10 and M1 — its planned tags `L32A`/`L32B` are
ALREADY CONSUMED, it needs fresh tags, S10/S13/S14 LANDED, S15 RULED), the agents
`.claude/agents/ladder-*.md`, then `research/sessions_archive/workflow_sep2.md` §1 and §1.1 (rewritten 2026-09-04
night), §5, §6, §8, §9, then `WORKFLOW_STATUS.md` rows 4a-B2/B3/B4b/B7, 3.1–3.4, 4b-M1..M9 and §8
(R1, R7, R9, R10, R11, R12), then register §1.-308..-311 headlines, then
`STAGE_SPEC_3_1_3_2_JOINT.md` (the JOINT prereg, already written) and
`ADJUDICATION_3_1_L31B.md` (the finding that shapes Phase 3).

**V0** (workflow §3): `git status && git log --oneline -3` (dirty is expected this session — do not
discard it), `python3 dd_twin/aux/check_repoint_readiness.py` (`endo 372 (aux 66) | exo 122 | param
738 | mod_sha1 6d584195df63` unchanged since row 2.4c), `dd_twin/L32B.done` (the battery of record;
0 aborts), the three `pf_termpe` lines in `dd_twin/L32B_pf.log`, `python3 dd_twin/aux/check_coverage.py`
(157/377), `python3 dd_twin/aux/check_equivalence.py` (TOTALGAP 107 / INSIDE 18, 2 ACTIVE FRAGILE
pairs), `zsh dd_twin/aux/run_guard_sweep.sh` (20 guards; Check O 26/63), `git ls-files dd_twin/ |
grep -o 'L[0-9]*[A-Z]*\.done' | sort | tail -2` (`L33*` free — do NOT reuse `L32*`, it is fully spent).

**OPEN / BLOCKED ROWS TABLE** (read from `WORKFLOW_STATUS.md`; this session's candidates are marked ►):

| row | status | blocked on | note |
|---|---|---|---|
| 1.8 | BLOCKED | R3 | joint-restriction retry already a kill; renormalise is R3's |
| 3.2 | OPEN | JOINT with 3.1, needs R10 | folded into S7 |
| 3.3 | OPEN | 3.1 (REVERTED, waits for the JOINT) | `alpha_s_rlong` + `s_bar` |
| 3.4 | OPEN | 3.1–3.3 landing first | full-battery attribution |
| ► 4a-B2 | OPEN | none named, but §1.-309 found it a NO-OP for the shipped model | skip — do not build; note why if asked |
| ► 4a-B3 | OPEN | none | **the next lowest unblocked row** (S12) — probe first |
| ► 4a-B4b | OPEN | none | MJ scope widen + dwelling.mod prose fix — this session |
| ► 4a-B7 | OPEN | none | MCE `.mod` two-producer defect — this session |
| 4b-M1 | BLOCKED | R1 | R-B3(a) re-adjudication |
| 4b-M2 | BLOCKED | M1 | FIN_DEFAULT |
| 4b-M3 | BLOCKED | 3.2 (= S7) | UIP object under PF |
| 4b-M6 | OPEN | S12's outcome (4a-B3) | wage-curve PF analogue |
| 4b-M7 | OPEN | none | native MCE cross-check certificate |
| 4c-H1 | BLOCKED | M1–M3 | hybrid generator mode |
| 4c-H3 | BLOCKED | H1 | hybrid walls |
| 4d | OPEN | referred (= R5) | omega_pibar / Taylor principle |
| 5.1–5.4 | BLOCKED | 4c-H3, R6, each other | class-conformance pass |
| 6 | BLOCKED | 5.4, cutover decision | dd estimation |
| ► S7 (JOINT 3.1+3.2) | BLOCKED (build) | R10 | **the pre-stage measurement M1 is NOT blocked** — measure it this session |

**THE LADDER THIS SESSION (in order; none needs a ruling to MEASURE, only S7's build needs R10):**

1. **4a-B4b** (INSTRUMENT, MATLAB-free or one probe; filed §1.-309): widen Check MJ's scope from
   `component[12]` to `_component[0-9]+` so it reads consumption `component3`–`component5` (it
   currently misses `AU_TAU_PAYG_GAP` in `component5` and `AU_YH_RATIO` in `component4`), print
   out-of-scope loadings per finding; separately fix `dwelling.mod:315-316`'s "AU_HD_GAP … they
   predict" prose, which is FALSE for `AU_HD_GAP` (0.0 in both components measured) — a prose-only
   correction, no model change proposed by either half. Prereg first (small, one clause: MJ's
   ratchet floor must not shrink under the widened scope).
2. **4a-B7** (INSTRUMENT, no battery; filed §1.-310): `consumption_joint_mce.mod` is a GENERATED
   file with TWO PRODUCERS — the PF battery/`pf_exhibit_setup` builds it with R-B3(a) OFF (the
   PF-of-record fin-OFF form), `rb3a_probe` builds it OFF then ON and leaves Form A (the 40-q
   forward EH average) on disk, which is what HEAD has committed. Make the file self-identifying
   (print form + producer as a header comment or a companion `.txt`) or give it one producer —
   the analyst decides which; either way, a reader must never again check the file's sha before
   its own setup and see a spurious "change". No model change; a probe-level fix.
3. **JOINT 3.1+3.2 pre-stage measurement M1** (MEASURE, does NOT need R10 — read
   `STAGE_SPEC_3_1_3_2_JOINT.md`'s M1 clause): print production's and the twin's `irf_s(1)` at
   `%.3e` on `eps_i`; show the `alpha_s_uip = 0.0185` ×100 bridge arithmetic (verbatim ~26× too
   small into the twin's PERCENT `AU_S_GAP`; bridged ~2× the old `au_s_uip` leg) as a printed
   table, not asserted; recompute Φ through `build_pv_var.m` (a MATLAB recompute of the belief-core
   loadings, not a text-parse of the literal — C5's `[superseded]` degradation from row 3.1).
   **State plainly in the report and the register: the JOINT BUILD ITSELF STAYS BLOCKED until the
   principal rules R10 — M1 is a measurement, not a green light.** No model change, no battery.
4. **4a-B3** (S12, LIVE or MEASURE, the next lowest OPEN row not blocked on a ruling): `pv_u_gap`
   loadings into the wage curve (at minimum `b_yhat_nm`), OR the omission stated as a measured
   cost if a probe shows it is small. The analyst settles whether the twin's wage curve has a slot
   and the unit class of `pv_u_gap` (fraction) vs `AU_PIW_GAP` (percent) BEFORE building; measure
   the omission's size on a probe clone first, build only if material and the port is a literal.
   `4a-B2` (S11) is OPEN in the ledger but is a known NO-OP for the shipped model (§1.-309) —
   do not spend a stage on it; if asked, the answer is already on file.

**RULINGS QUEUE FOR THE PRINCIPAL — DO NOT RULE ON THESE.** Name them, carry them, do not decide them:

- **R10** — the `fx_ok` wall's Q1 leg: an analytic zero vs a tolerance (`monetary_irf.m:345`,
  `all(irf_s(1:12) <= 0)`). Unblocks the JOINT 3.1+3.2 BUILD (S7), which in turn unblocks 3.3, 3.4,
  and `4b-M3`.
- **R7** — whether SYNTHESIS §7 is superseded by this ledger as the driver's ladder (referred, not
  decided; in practice every stage since Phase 0 has run off §7 through `WORKFLOW_STATUS.md`).
  Unblocks nothing structurally; it is a documentation-authority question.
- **R9** — is a PF no-shock baseline that sustains inflation above `pi_ss` acceptable for exhibits
  that DIFFERENCE two paths? Row 4b-M4 (§1.-310) hands R9 one unresolved quantity (the price
  host's in-vivo GN move, ×30.8 and not settled by Q400) but does not need to be ruled for R9 to be
  ruled. Unblocks nothing structurally; gates future PF-exhibit publication decisions.
- **R11** — row 0.7's ratchet waiver: may a FRAGILE-pinned lobe-order crossing be exempted from
  re-pinning TOTALGAP/INSIDE? Row 0.7 already landed CONFINED without it; ruling it only changes
  whether FUTURE FRAGILE crossings re-pin.
- **R12** — may `pilot_gate.m:280-281`'s WALL 5b line be rewritten in the SEALED
  `pilot_gate_report.txt` to the bit-level/live-regime split (E6-b)? E6-a (the split file) is
  already built and needs no ruling. Unblocks only 4a-B5's E6-b half; 4a-B5 itself is LANDED.
- (Standing, not this session's to chase either: **R1** blocks `4b-M1`→`M2`→`H1`→`H3`→Phase 5/6;
  **R3** blocks `1.8`; **R6** blocks `5.4`; **R2**, **R4**, **R5** are standalone.)

**TRAPS CARRIED FORWARD:**
- GN under PF is zero BY ABSENCE; the wedge is the AR-lag omission (a CLOSED m=1 item) — restoring
  GN is at least 7.4 % WORSE. Do not "fix" the GN strip if it resurfaces in a probe touching PF.
- The two-producer MCE `.mod`: the committed `consumption_joint_mce.mod` is `rb3a`'s Form-A
  leftover; the PF battery of record runs fin-OFF. A probe reading its sha BEFORE its own setup
  sees a spurious change — this is row 4a-B7's object, fix it before it bites a second probe.
- Derive every wall/gate from the solver (`dynatol.f`) — never type a tolerance or an exemption by
  NAME. Three gates fell to exactly this in one row (4b-M4's runs 1–3).
- `dynare()` resets `options_` to 1e-5/1e-5/50 on every bare compile — re-assert
  `twin_baseline.m:70-72`'s solver triple after EVERY compile, including mid-probe recompiles.
- A Check Q note quoting a production or twin number with `@Qn` fires the guard — write "at Qn" or
  bracket it (row 1.9's trap). Check U reads README §6.2 and the RDP twin triple — restate both on
  any battery that moves a certified leg. Launch every battery with an ABSOLUTE path from the repo
  root; a shell whose cwd has moved dies with exit 127, not a battery failure.
- **Read tokens, not exit codes.** A MATLAB exit 137 AFTER the token has been written is the §1.-232
  S8 pthread-teardown class, not a failure — `stat` the token before you quote an exit code.

**Standing discipline** (unchanged): prereg BEFORE any edit under driver §6 with both clause-3
sentences verbatim; a prediction about a WALL derived from the same arithmetic as the leg
predictions (row 3.1's lesson); snapshot the pre-stage files and both leg CSVs; every edit through
`apply_<row>.py`; one battery per LIVE stage, ABSOLUTE path from the repo root in the background;
ABORT lines, stamps, the token diff; `refresh_before.sh <TAG>` after a green landing; register entry
BEFORE the closing pass; ledger row in the same commit. Hard return caps per role (workflow §2);
excerpts not files, digests not logs (§5); a Haiku subagent may do purely mechanical edits (stamps,
CSV copies) if one is configured. Rows BLOCKED on R1/R3/R6/R10/M1–M3/4c/4d/Phase 5/6 stay blocked;
do not rule for the principal.

**EXIT CHECKLIST (workflow §8), applied to this session's scope:** 4a-B4b/4a-B7 LANDED or their
findings recorded; the JOINT M1 measurement report exists and the register states the build stays
BLOCKED on R10; 4a-B3 LANDED, REVERTED or measured-omission with a finding; at every landed commit
PILOT ALL PASS, BGP walls 0.013/0.022/0.020, PF every host OWN, TOTALGAP/INSIDE at pin or re-pinned
with the reason, Check Z's set all pinned, C/T/U/Q/H/O/MJ PASS, W and BR failing by design and said
so; `workflow_sep2.md` §1 true, the ledger current, the SYNTHESIS body unedited above its addenda.

**BUDGET-END PROTOCOL** (workflow §7, every session, in this order): rewrite `workflow_sep2.md` §1
(the table) and §1.1 for the state at the end of THIS session (keep their form; the header line
names the session's outcome); write the next `NEXT_SESSION_PROMPT_TRANCHE_E.md` and mark this file
SUPERSEDED at its top, one line, pointing forward; update `MEMORY.md`; commit ONLY if the user
authorises it in the session's first line — otherwise leave the tree dirty and say so in the final
report.

# WORKFLOW — dd-twin ECB LADDER · TIERED EXECUTION (Phase 2 close-out → Phase 3 financial/FX → Phase 4a/4b probes)

<!-- model-sha1: 81152876c356c591092d579de017fe671ace2b20 | repo-head: b46212db (row 1.9 LANDED, §1.-301, tree CLEAN and PUSHED) | flags: REGIME=0 COMFX=0 OPS=0 | written: 2026-09-04 -->
<!-- twin at writing (battery L28B): endo 371 (aux 66) | exo 122 | param 736 | mod_sha1 b5371d97a5d3 | COVERAGE 156/377 = 41.4 % | UNADJUDICATED 1 (cg_k) | TOTALGAP 110 / INSIDE 15 | register §1.-301 -->
<!-- ledger: research/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md (Check O). This file ADDS NO LEDGER ROWS; it sequences the ones that exist. -->

**WHAT THIS IS.** A multi-session execution plan for the rows of `WORKFLOW_STATUS.md` that are
OPEN and whose dependencies are LANDED or RULED — as many of them as the batteries allow — run
as a **tiered pipeline**: a Fable orchestrator that plans and verifies, an Opus analyst that
does the mathematics, the scoping and the adjudication, and a Sonnet coder that writes the
scripts, the preregs and the documentation from a spec. The discipline is unchanged and is not
restated here: `research/workflow_sep2.md` §5 (protocol), §6 (prereg), §8 (traps), §9
(non-negotiables) and SYNTHESIS §7.0 govern every stage. **This file tells you WHO does each
step, WHAT each hands to the next, and WHERE the orchestrator checks.**

**WHAT IT SUPERSEDES.** Nothing. `NEXT_SESSION_PROMPT_24c.md` is stage S1's technical brief
and is incorporated by reference. `workflow_sep2.md` stays the entry point; its §1 is rewritten
at every budget end as before. Ruling R7 (whether SYNTHESIS §7 supersedes the driver's §3) is
still the principal's; in practice every stage since Phase 0 has run off §7 through the ledger,
and this file does the same.

**THE GOAL IT SERVES** (memory `project_dd_twin_goal_ecb_port`): a working dd-form twin of
production in an ECB-familiar structure, with the twin's OWN class distance — FX 3.2× below the
floor, the 10y 1.77× above the top, and everything downstream of the RER on every shock —
finally moved. Six landed Phase 2 rows did not touch that distance because none was in
Phase 3 (SYNTHESIS A1.4). **Phase 3 is where this workflow earns its cost; Phase 2's last
rows are cleared first because they are cheap and each closes a named defect.**

---

## §1 THE INVARIANTS (pointers, not restatements — read the originals once per session)

1. **One stage, one prereg, one battery, one MATLAB at a time** (driver §5). ~12 min per
   `run_step.sh`; budget three per LIVE stage, the first two find your own mistakes.
2. **Prereg BEFORE any edit**, with predictions in the instrument's units, controls that can be
   seen to fail, all five kill clauses, clause 3 carrying the R8 sentence and the §1.-299-refined
   3(b) VERBATIM (driver §6; template `PREREG_1_9_T20_TARGET_LAG.md`).
3. **Honour the kill clause.** A near-balanced result is the case the clause was written for.
   `T1:INVERTED` kills only on a CHANGE in `t1b_sign_ok` 1 → 0; a crossing on a FRAGILE path
   (ratio ≥ 0.95) with `t1b_sign_ok` 0 before is row 0.7's class, pinned OPEN, not a kill.
4. **Every edit through an `apply_<row>.py`** with every anchor asserted exactly once and a dry
   run; pre-stage files in `snapshot_pre_<row>/`; BEFORE snapshots of both leg CSVs.
5. **Closed items stay closed** (CLAUDE.md hard rules; driver §9). **Do not rule for the
   principal**: R1–R7, R9, T15's closure, 4c, 4d, Phase 5/6 are not this workflow's.
6. **`dynare/` is READ-ONLY. The human commits** unless the session prompt authorises per-stage
   commits (the 24c prompt does: "commit and push each LANDED or REVERTED stage"); subagents
   NEVER commit, push, stash or branch.
7. **Read tokens, not exit codes.** The PF and R-B3 logs end in a fatal-error teardown on every
   battery; the `.done` token block and its stamps are the verdict.
8. **Guards firing is the guard working.** Adjudicate in the pin with a reason; where the guard is
   right, fix the construction. Check W fails by design; Check BR fails by design on T1 until S8.

---

## §2 THE TIERS AND THE ROLE CONTRACT

| role | model | agent file | does | never does | returns (hard cap) |
|---|---|---|---|---|---|
| **Orchestrator** | Fable (the session) | `.claude/agents/ladder-orchestrator.md` | verifies state (§3 V0), selects the stage, writes the brief, dispatches, **checks every hand-off** (V1–V6), launches batteries, decides LAND/REVERT on the analyst's adjudication, owns the register entry's truth | reads whole logs; writes model code; re-derives what a subagent measured; rules for the principal | — |
| **Analyst** | Opus | `.claude/agents/ladder-analyst.md` | the STAGE SPEC (object read leg by leg with `file:line`, the algebra incl. unit-class bridges and base conventions, predictions with bands, controls, kill clauses); after the battery, the ADJUDICATION (prediction vs measured, clause by clause, verdict) | edits files; runs MATLAB; adjudicates past a kill clause | STAGE SPEC ≤ 250 lines; ADJUDICATION ≤ 120 lines |
| **Coder** | Sonnet | `.claude/agents/ladder-coder.md` | `apply_<row>.py` from the spec; the prereg file from the spec (verbatim clauses); block controls; probe `.m` scripts; dry run, block compile check, `checkcode`; after the battery the DIGEST (token diff, PF lines, `diff_legs`, flips, Check H rows); pins, register entry draft, ledger row, addendum, prereg §5 from the adjudication | changes an equation the spec did not name; edits a pin without the adjudication's line for it; launches a full battery; commits | BUILD REPORT ≤ 80 lines; DIGEST ≤ 150 lines; DOC REPORT ≤ 60 lines |
| **Verifier** | Fable (fresh context) | `.claude/agents/ladder-verifier.md` | two independent reads per LIVE stage: (a) the spec + apply script before the battery, (b) the adjudication + digest before LAND/REVERT. Adversarial: "what else would produce this number", "which clause does this trip", "is the bridge visible" | writes anything | VERDICT ≤ 40 lines: PASS / STOP with the line that fails |

**Why these tiers.** The scoping and the adjudication are where a stage is won or lost
(§1.-259, §1.-263, §1.-266, §1.-299: every kill was a judgement about a clause or an object,
never a typo) — Opus. The edits are mechanical once the spec names the anchors — Sonnet, with the
traps embedded in its agent file. The orchestrator's context is the scarce resource; it holds the
ladder, not the logs. The independent verifier exists because a control that does not visibly
FAIL proves nothing and the orchestrator that wrote the brief is the wrong reader of its own
brief.

**Model names.** Agent frontmatter carries `opus` / `sonnet` / `fable`. If the harness rejects
`fable` as a frontmatter value, dispatch with the Agent tool's `model` override instead and
change the frontmatter to whatever the account resolves (`claude-fable-5-1`, else `opus`).

---

## §3 THE STAGE PIPELINE — the same nine steps for every row, with the orchestrator's gates

```
V0 state ─► [Opus] SPEC ─► V1 ─► [Sonnet] BUILD ─► V2 ─► [Verifier] pre-battery ─► BATTERY (bg)
  ─► [Sonnet] DIGEST ─► V3 ─► [Opus] ADJUDICATE ─► V4 + [Verifier] ─► LAND | REVERT
  ─► [Sonnet] DOCS+PINS ─► V5 ─► closing battery ─► V6 ─► (commit if authorised) ─► next row
```

**V0 — state (orchestrator, ~2k tokens).** The driver §1 table, verified with its own commands:
`git status && git log --oneline -3`; `python3 dd_twin/aux/check_repoint_readiness.py` (the
triple); the last `.done` token exists and its stamps are newer than the head commit's parent;
the three `pf_termpe` lines; `check_coverage.py`; `check_equivalence.py` (TOTALGAP/INSIDE at
pin); `git ls-files dd_twin/ | grep -o 'L[0-9]*[A-Z]*\.done'` for the next free tag. Any
disagreement with §1 ⇒ the session's first deliverable is the corrected §1, not a stage.

**SPEC (analyst).** Brief = this file's §4 stage row + the paragraphs it cites (pasted, not
pointed at) + the production and twin lines by `file:line` (the orchestrator pastes the lines;
the analyst may read ±40 lines around each). The analyst returns the STAGE SPEC in the prereg's
own section order (§0 object, §1 change with anchors, §2 predictions, §3 controls, §4 kill
clauses) plus a "what else would produce each predicted number" line per prediction.

**V1 — spec gate (orchestrator, ~5k tokens).** Checks, in this order: (i) every anchor quoted
exists verbatim (`grep -c` each); (ii) no closed item re-opened, no ruling taken; (iii) every
cross-class coupling shows a visible `/100` or `*100`; (iv) each new level's base convention is
named (§8.3) and each new history's pre-launch quarters are NaN (§8.4); (v) the regressor END
date vs the block's OLS range is stated (L25A/L25B class); (vi) clause 3 carries both sentences
verbatim; (vii) the P4b fragile pairs are listed from the current `biphasic_legs.csv`; (viii) at
least one control can be seen to fail. Fail ⇒ back to the analyst with the failing item only.

**BUILD (coder).** Inputs: the STAGE SPEC, the template prereg, the `apply_1_9.py` idiom. Outputs:
`snapshot_pre_<row>/`, both BEFORE CSVs, `apply_<row>.py` (dry run printed), the prereg file
(§0–§4 only), any block control, then: `--apply`, the block compile check(s), `checkcode` on any
`.m` touched, the cherrypick-list grep (§8.1), the preprocessor's "not used in the model"
warning read. BUILD REPORT: files touched, anchor counts, compile/checkcode output tails, the
cherrypick grep, and **anything it noticed but did not fix**.

**V2 — code gate (orchestrator, ~4k tokens).** `git diff --stat` matches the spec's file list
exactly; `git diff` of the `.mod` hunks read in full (they are short); the apply script's anchors
are the spec's; the prereg's clauses are verbatim (diff against the template's clause block);
no battery has been started; `dbase_updated.mat` hazard noted if any single-block check ran
(trap 63 ⇒ full battery is the only valid next step anyway).

**VERIFIER (a).** Fresh context reads the prereg + `git diff` only. Returns PASS or STOP.

**BATTERY.** The orchestrator launches from the repo root with ABSOLUTE paths, in the background:
`zsh /Users/davidstephan/Documents/AUSPAC/dd_twin/run_step.sh <TAG>`. Never edit a source while
it runs. Poll the `.done` mtime, not `pgrep`. Nothing else runs MATLAB meanwhile; the orchestrator
may use the wait to brief the NEXT row's analyst (read-only work only).

**DIGEST (coder).** The token diff against the last green `.done` (driver §5's `sed` idiom);
ABORT/UNREGENERATED lines; the triple and `mod_sha1`; the three `pf_termpe` lines; Check S; the
`diff_legs.py` output against BEFORE with every flip named with its biphasic label, `t1b_sign_ok`
before/after and lobe ratio; the Check H rows the spec named; TOTALGAP/INSIDE; Check Z's new
lines; Check B/H/C/Q/U/O states. Numbers only — no interpretation.

**V3 — battery gate (orchestrator, ~3k tokens).** Reads the digest's first 20 lines: aborts,
triple, Check S, PF lines. Clause 1 or a control failure is decided HERE, before the analyst
spends tokens on an adjudication that is already a revert.

**ADJUDICATE (analyst).** Inputs: the prereg §2–§4 and the DIGEST. Output: the §5 OUTCOME table
(predicted | measured | verdict per prediction), each kill clause with TRIPPED / NOT TRIPPED and
the digest line that decides it, every INSIDE/TOTALGAP move attributed or declared
unattributable, the pin edits required (row, old, new, reason), and ONE verdict: LAND or REVERT.

**V4 — verdict gate (orchestrator + verifier (b)).** The orchestrator re-derives clause 3 alone
from the digest's flip list (the one clause a wrong reading has cost three builds); the verifier
reads adjudication + digest and returns PASS/STOP. Disagreement ⇒ REVERT (the conservative
branch is always available: restore from the snapshot, restore battery, bit-identical check,
findings recorded — a revert is a diagnosis, driver §6).

**DOCS + PINS (coder).** On LAND: `refresh_before.sh <TAG>` (`research/dd_twin_rb3a_2026-08-22/`),
the pin edits exactly as listed (Check Q grammar: any number that is not the live cert/twin pair
is written `at Qn`; no `|` in a pin note; PORT pin rows only AFTER the battery, Check C S2),
`coverage_map_pin` restatements marked `[superseded]`, the register entry drafted in the §1.-301
format (headline in bold caps, battery tags, prereg path, triple, numbered findings, NEXT), the
ledger row (same commit as the register entry), the SYNTHESIS addendum A1.N (dated, appended,
nothing above it edited), the prereg §5 OUTCOME, Check U's named restatements (README §6.2 PF
pin, the RDP twin-dimension sentence). On REVERT: the restore, the prereg §5 with the kill,
the ledger row REVERTED, the register entry, no pin moves.

**V5 — documentation gate (orchestrator, ~6k tokens).** Every number in the register entry is
traced to a digest line (the coder lists them side by side); `zsh dd_twin/aux/run_guard_sweep.sh`
with C/Q/U/O PASS (C prints FAIL once after a pin change — re-run), Z's set all pinned; the ledger
row cites the battery tag and the register §; the SYNTHESIS body above the addenda is byte-identical
(`git diff --stat` on it shows only appended lines).

**CLOSING PASS + V6.** `run_step.sh <TAG+1>`; the token diff against the landing battery must
show ONLY the expected lines (stamps, the re-pinned guards). Anything else ⇒ not closed.

**Commit.** Only under the session prompt's authorisation; message in the repo's style (the
`b46212db` message is the template); register entry, ledger row, pins, prereg, apply script,
snapshots and both AFTER CSVs in the one commit.

---

## §4 THE LADDER — stages in execution order

Kinds: **LIVE** (a model change; full pipeline, 2–3 batteries), **PROBE** (a `.m` under
`dd_twin/probes/` with a report; no model change; no full battery), **INSTRUMENT** (a change to a
parity/guard script; one battery to regenerate the report), **MEASURE** (MATLAB-free or one probe;
files a packet). Dependencies are as the ledger records them on 2026-09-04. Tags: `L29*` onward is
free — verify with `git ls-files` at V0; a stage's landing tag is `Lnn A`, its closing pass
`Lnn B`, a restore `Lnn R`; aborted builds keep their tags.

### Tranche A — Phase 2 close-out and the filed probes (cheap; each closes a named defect)

Status is carried in the `#` column (workflow §7.5); nothing else in these tables is renumbered.

| # | row | kind | the object (anchors verified 2026-09-04) | analyst must settle | coder builds | acceptance / kill class | tags |
|---|---|---|---|---|---|---|---|
| **S1** ✅ LANDED 2026-09-04 (L29A/L29B, §1.-302) | **2.4c `cg_k`** | LIVE | production `au_pac.mod:2780` `cg_k = rho_cg*cg_k(-1) + (1-rho_cg)*(rp_k - rp_k(-1))`, entering `uc_k` at `-(1-delta_k)` (`:2774`); twin host `financial.mod:543-545` `AU_RKB_GAP = au_rkb_i10y*AU_I10Y_GAP + au_rkb_ar_L1*AU_RKB_GAP(-1) + au_rkb_rpk*(AU_RP_K/100) …`; `AU_RP_K` (`:558-559`) is PERCENT, SS-0, re-centred by `au_rpk_launch`, history ends 2025Q4 | the LONG-RUN gain under P67D `(1 − au_rkb_ar_L1)×(−(1−delta_k))` folded into ONE derived coefficient (`dyn_ols` refuses a product of parameters); `/100` visible on the variable; `AU_CG_K`'s history generated by its own law from the launch quarter, seeded 0, NaN before (§8.4); base convention stated (§8.3); OLS range vs the regressor's end date (L25B class); the OLS conditional on the fixed term, run to a fixed point on `ar` (10 passes at 2.4b); predictions for `eps_s/business_investment_pct` (the leg DAMPS the late positive lobe 2.4b created — by how much) and `eps_i/IB`; `rho_cg` 0.85 CALIBRATED-DISCLOSED, ported as READ | `apply_2_4c.py` on `financial.mod` + `financial.m` (history + a control that sweeps the WHOLE series, §6); cherrypick list; prereg | all three PF lines as clause 1 (`AU_PQ_NM` own 1.5739e-2 ± 1e-3, `AU_IH` ≈ 0.173, `AU_IB_NM` ≈ 0.009 of the wall); Check H ZIMIC `AU_IB_NM_TARGET` owned; P4b: the `eps_tot_perm` unemployment pair (ratio 0.993, `t1b_sign_ok` 0), `eps_s/policy_rate` pair, `eps_wdr/dwelling`, `eps_g/imports` (0.995), `eps_s/business_investment_pct` (0.753, LOBE-ORDER pinned); lands UNADJUDICATED 1 → 0, the `uc_k` pin row PARTIAL → "credit chain only (R-B3)" | `L29A` / `L29B` |
| **S2** ✅ LANDED 2026-09-04 (probe run 6, DISCLOSED-CLOSE ≤ 0.31 %, §1.-307; §1.-305's 'floor' RETRACTED — a dynare() options reset) | **2.7 T19** | PROBE | the housing→productivity→wage→price loop: `wages.mod:27,116` `au_w_prod_sr = 0.5021` on `diff(AU_PROD_TR)`; `prices.mod:72,675` `au_pq_ulc`/`au_pq_ulc_sr`; the object substitution itself is CLOSED (§1.-200(5)) — only the loop's SIZE is open | the counterfactual design: zero the weight(s) in a PROBE CLONE (never the shipped block — driver §9 "prefer a clone to a probe switch"), run `eps_ih`, report the size on the CPI, wage and `AU_PROD_TR` legs at Q1/Q4/Q8/peak; decide-or-file rule stated BEFORE the run: size < 1 % of the leg ⇒ DISCLOSED and closed; ≥ 1 % ⇒ filed as a design question with the numbers, NOT changed | `dd_twin/probes/t19_prod_loop_probe.m` + report; no `.mod` edit | the report exists with a stamp; the ledger row LANDED/RULED with the size; register entry | none (probe report is the artefact) |
| **S3** ✅ LANDED 2026-09-04 (probe run 1; §1.-303) | **4b-M8** | PROBE | the dwelling target's regressor `(AU_P_IH_L − AU_P_C_L)` under PF: `AU_IH` gap-drift 0.173 of the wall at L28B; R9's class | attribute the drift to the rates `pi_ih` and `pi_c` sustain on the no-shock PF path (the `pf_price_host_rate_probe.m` method, A3 table); state whether the term needs its own anchor before the margin is reached and at what drift it would be; no model change | `dd_twin/probes/pf_ih_regressor_drift_probe.m` + report | report + the sentence "needs / does not need its own anchor, because …" | none |
| **S4** ✅ LANDED 2026-09-04 (probe run 2; §1.-304) | **4b-M9** | PROBE | R9's next measurement: leave-one-out over the `res_carry='hosts'` set (each constant in `pf_price_host_rate_probe_report.txt` A3; `baseline_residual_probe.m:49` carries the `res_carry` option) | which carried residual sustains the PF no-shock drift; a table one row per constant dropped; feeds R9, does NOT rule it | `dd_twin/probes/pf_hosts_loo_probe.m` + report | report; R9's ledger note gains the pointer | none |
| **S5** ✅ LANDED (CONFINED) 2026-09-04 (L32A, §1.-308; R11 filed) | **0.7 knife-edge label** | INSTRUMENT | `eps_s/policy_rate_{ann,qtr}` (ratio ~0.955, crossed at 1.6/2.1/2.2/2.4b) and now the `eps_tot_perm` unemployment pair (0.993, four crossings): print the lobe ratio and a FRAGILE label BESIDE the verdict in `equivalence_report.txt`, and pin the pairs FRAGILE so a crossing does not re-pin TOTALGAP/INSIDE. **Rule P51 is NOT changed — a scoring-rule change is a ruling.** | which script computes the verdict line (`dd_twin/parity/equivalence_battery.m`, `check_equivalence.py`), whether "pinned FRAGILE" can be a label the ratchet ignores WITHOUT changing the DEFECT count (it must — the count is P51's), the negative control (a synthetic crossing on a non-FRAGILE pair must still re-pin) | the script edit + a pin grammar + Check Z's reader; prereg with the negative control shown to fail | one battery; 0 of 145 legs move; TOTALGAP/INSIDE unchanged; the label prints; the synthetic control fails as designed then is removed | `L30A` |

### Tranche B — Phase 3, the financial/FX block (the class miss the twin OWNS)

Read first: SYNTHESIS §7.4; the pin's R8 block (`equivalence_pin.txt:434-446`) and the term-by-term
reading of production's `s_gap` in the `eps_wdr/real_exchange_rate_pct` row (`:91`); the row 1.3
finding (§1.-280(3)): the `au_s_pi` ×100 bridge cannot land without the UIP PV counterweight;
production `au_pac.mod:2833` (`i_10y_eh = pv_i + tp + cp_gap`), `:2862-2866` (`pv_i_uip` literal
and forward form), `:2878` (`s_gap`); twin `financial.mod:298-299` (`AU_I10Y_GAP` = a two-lag
average of `AU_I_GAP`, T10), `:281` (`au_s_uip = 1.00` ESTIMATED), `:366-367` (`AU_S_GAP`'s UIP
leg), `:427-428` (`AU_S_BAR`, zero consumers); `dynare/aux/build_pv_var.m`; the twin's belief core
`dd_twin/blocks/belief_core_{decl,eqns,vals}.inc`, `belief_core_dbase.m`. The acceptance set is
pre-registered: the R8 leg `eps_pibar_au/real_exchange_rate_pct` (cert +0.9186 @Q16) and row 1.3's
five legs (RER on `eps_pibar_au`/`eps_pop_bar`/`eps_ustar`, `eps_s` policy ×2); `fx_ok` in every
regime; Check BR's T1 row closes at S8.

| # | row | kind | the object | analyst must settle | coder builds | acceptance / kill class | tags |
|---|---|---|---|---|---|---|---|
| **S6** ⛔ REVERTED 2026-09-04 (L31A/B/C/R, §1.-306; JOINT with S7 next) | **3.1 `AU_PV_I`** | LIVE | a geometric PV (κ₁₀ = 0.97) over the twin's belief core with production's Φ, replacing the perceived-AR average in `AU_I10Y_GAP` (T10) | (a) which belief states the twin's core carries against production's 15-state `pv_i` literal (Check F's frozen-state pin says which the live model can move); (b) port the LITERAL (bit-equal coefficients, production's Φ, §7.4's "ports directly") vs recompute over the twin's Φ — recommend one, say what the other costs; (c) the SS-exact deviation form and the percent class of every state (a fraction-class `b_*` state needs a visible bridge); (d) what `AU_I10Y_GAP`'s readers are (`AU_RKB_GAP`, the mortgage/COE rates at `:606-611`, `AU_S_GAP`) and which of them change meaning; (e) `pf_e2_e3`'s front-loading ratio as a reported diagnostic; (f) the belief forms untouched (mint files stamps-only, Check B) | `apply_3_1.py` on `financial.mod`/`financial.m`; the new state's history from the belief core's history (NaN before launch); cherrypick; prereg | `eps_i`/10y within the 36 % band of +0.206 pp (today +0.4854, ln-ratio +0.856); `fx_ok`; all three PF lines clause 1; clause 3 with the R8 sentence STILL IN FORCE (the channel lands at S8, not here); the E2/E3 walls | `L31A` / `L31B` |
| **S7** (JOINT 3.1+3.2 under R10 — prereg WRITTEN 2026-09-04 evening: `STAGE_SPEC_3_1_3_2_JOINT.md`; BLOCKED on R10 and on the pre-stage measurement M1 of the twin's non-FX Q1 CPI response; `au_s_uip`'s compiled value is 0.3400, not the declared 1.00 — §1.-306 corrected; ⚠ its planned tags `L32A`/`L32B` are ALREADY CONSUMED — rows 0.7/4a-B1/B4/B5 landed at `L32A` and the closing pass at `L32B` (§1.-308/-309/-311) — S7 needs FRESH tags when it runs) | **3.2 `AU_PV_I_UIP` + row 1.3** | LIVE | `AU_PV_I_UIP` on `(AU_I_GAP − AU_I_US_GAP)` at β = 0.92 (production `:2866` forward form; `:2864` the REGIME=0 literal), re-point `AU_S_GAP`'s UIP leg to it at `alpha_s_uip = 0.0185`, retire `au_s_uip`; AND land row 1.3's `au_s_pi × S_BRIDGE` (×100, unit-correct, reverted at L13A only for want of this counterweight) in the SAME stage | (a) the twin has no `AU_I_US_GAP`/`ibar_us` object? — establish what exists (`grep -n 'I_US\|IBAR_US' dd_twin/blocks/*.mod`) and the base of each; (b) REGIME=0 form = the belief-VAR literal over the core, as S6; (c) the sign convention (`AU_S_GAP < 0` = appreciation; production's `−alpha_s_uip*pv_i_uip`); (d) **the R8 block EMPTIES at this stage** — the prereg's clause 3 says so, and the emptying is a REGISTER ENTRY, never a pin edit; the R8 leg's sign is licensed and a wrong sign KILLS; (e) row 1.3's five legs are the second acceptance set; (f) Check BR's T1 row closes — the bridge pin row moves to CLOSED with the reason; (g) `au_s_uip` retirement = a parameter leaving: the triple changes, Check X/D/BR read | `apply_3_2.py` (financial.mod/.m, the `au_s_pi` bridge site, `unit_bridges_pin.txt`), prereg, controls incl. a hand evaluation of the UIP PV at three dates | the R8 leg sign-correct and within the 36 % band's spirit (magnitude reported, not promised); `eps_i`/RER sign, phase, within 36 % of −1.32 (today ln-ratio −2.344); `fx_ok` in every regime (R0 and PF); row 1.3's five legs not flipping AWAY; PF lines clause 1 | `L32A` / `L32B` |
| **S8** | **3.3 `alpha_s_rlong` + `s_bar`** | LIVE | the long real-rate differential leg `alpha_s_rlong = 0.02` (production `:2878`, reads `i_10y_eh(-1)` — available after S6) and `s_bar = −theta_rer_com·pcom_bar` (the twin's `AU_S_BAR`, `:427-428`, already on `au_pcom_norm`, zero consumers today); `alpha_s_nfa = 0.000844` on the NFA gap is the OTHER absent leg the pin names — scope it, do not assume it belongs here (`kappa_nfa = 0` is CLOSED; `alpha_s_nfa` is a different parameter — the analyst says whether porting it re-opens anything) | the real-rate object's units (percent, annualised?) and each term's base; where `AU_S_BAR` enters (the level anchor of `AU_S_GAP`'s ECM?) — production's `s_gap` is a GAP, so `s_bar` enters the LEVEL identity, not `:2878`; find the twin's level reader | `apply_3_3.py`, prereg | `eps_tot_perm`/RER stays INSIDE (−2.130 vs −2.133 today — preserve, not win); PF lines; `fx_ok` | `L33A` / `L33B` |
| **S9** | **3.4 attribution** | MEASURE + battery | the full battery on the S8 state; attribute every moved export/import/RER/A7 leg; Check Z should fall; the `financial` UNPORTED ratchet falls; every class-band OUTSIDE on the FX/10y legs carries a cause | the attribution table (leg, before, after, cause: S6/S7/S8/inherited) and the class-band re-read (twin outside N of 36 vs production 17) | the table into `equivalence_pin` notes, the SYNTHESIS addendum, the RDP class note (Check U) | no model change; Check Z falls or every survivor has a dated note | `L34A` |

### Tranche C — Phase 4a instruments and the 4b probes that need no ruling

| # | row | kind | the object | analyst must settle | coder builds | acceptance | tags |
|---|---|---|---|---|---|---|---|
| **S10** ✅ LANDED 2026-09-04 (L32A, §1.-309) | **4a-B1** | MEASURE | live `kappa_pac_*` comparator for `ib_nm`/`ih`/`n_nm` at live `b0_*`, MATLAB-free from `model_object.json` | the kappa arithmetic per host (SYNTHESIS `C` §6.1) and what "reproduces the literal" vs "reproduces production's live term" means numerically | `dd_twin/aux/kappa_live_comparator.py` + a pin | the table; a ratchet only if a wedge is found | none |
| **S11** | **4a-B2** | LIVE | re-mint `ih` at live `b0_ih = 0.5397` | which mint file, what changes in the h-vector, WALL 5/5b's expected move, the belief-fidelity pin (Check B) rows this stage OWNS | `apply_4a_b2.py`, prereg | Check B re-pinned with reason; legs predicted per host; PF lines | `L35A` / `L35B` |
| **S12** | **4a-B3** | LIVE or MEASURE | `pv_u_gap` loadings into the wage curve (at minimum `b_yhat_nm`) OR the omission stated as a measured cost | whether the twin's wage curve has a slot; the unit class of `pv_u_gap` (fraction) vs `AU_PIW_GAP` (percent); the omission's size measured FIRST on a probe clone — build only if the cost is material and the port is a literal | probe first; `apply_4a_b3.py` only on the analyst's "build" | monetary IRF: wage/CPI legs move TOWARD; else the measured-omission note | `L36A` / `L36B` (if built) |
| **S13** ✅ LANDED 2026-09-04 (L32A, §1.-309; 4a-B4b filed) | **4a-B4** | INSTRUMENT | a Check-J analogue over the MINTED h-vectors (weightless states in every vector they appear in; same-unit-class comparison) | the ratchet's verdict grammar (EXPECTED/OPEN per state) copied from `check_zero_loaded.py` | `dd_twin/aux/check_minted_loadings.py` + pin + the sweep entry | guard in the sweep; first read all adjudicated | none |
| **S14** ✅ LANDED (E6-a) 2026-09-04 (L32A, §1.-309; R12 filed) | **4a-B5** | INSTRUMENT | split WALL 5b's headline into "reproduces the literal" / "reproduces production's live term" | where WALL 5b is computed (`step5_belief_layer_report.txt`'s writer) | the report split; no model change | one battery; 0 legs move | `L37A` |
| **S15** ✅ RULED (§1.-310) 2026-09-04 (GN probe runs 2/3/4 on `L32B`; row 4a-B7 filed) | **4b-M4** | MEASURE | GN on a trending target under PF: keep (native MCE) / detrend / measure-and-publish the wedge | measure the wedge under each option on a probe clone; the DEFAULT that changes nothing (keep + publish) is the only one this workflow may take; the other two are filed as a packet with the numbers | probe + report + the packet | packet filed; ledger row RULED-by-default or referred | none |
| **S16** | **4b-M6** | LIVE | a `pv_u_gap_mce` analogue so the wage slack term goes forward under PF | depends on S12's outcome; the PF-side object only; E2/E3 walls | `apply_4b_m6.py`, prereg | PF phase-0/2 PASS; jumpers revert; E2/E3 | `L38A` / `L38B` |
| **S17** | **4b-M7** | MEASURE | one block cross-checked against Dynare's native `pac_model(... model_consistent_expectations ...)` — a correctness CERTIFICATE, not a migration | which block (the smallest with one PAC host), the comparison metric, the tolerance | `dd_twin/probes/mce_native_xcheck_probe.m` + report | the wedge reported; nothing shipped changes | none |

### Optional filler (only when a battery slot would otherwise idle, e.g. awaiting a ruling)
- **1.2b inventories** — SCOPING-GATED: the analyst reads `PREREG_1_2A_GDP_IDENTITY_IG.md` §0 and says whether the WALL 2 decision is the principal's. If yes: file and stop. If no: LIVE stage with WALL 2 (1.1e-13) as clause 1.
- **The star-trend quartet** (`dln_c_star_bar`, `ln_C_star`, `dln_ih_star_bar`, `ln_IH_star`) — an INERT four-point coverage tranche with its recipe in `coverage_map_pin`; home after prices and financial; predicted 0 of 145 legs, which is byte-identical to the §8.1 failure mode — Check S and the triple BEFORE the legs.

### NOT THIS WORKFLOW'S (blocked on a ruling or a closure the principal owns — do not touch)
1.8/R3 (`beta_ct`), 2.5/T15 (the I/K closure), 4b-M1/M2/R1 (R-B3(a), `FIN_DEFAULT`), 4b-M3 (= 3.2, lands at S7 and is then M1–M3's), 4c-H1/H3 (needs M1–M3), 4d/R5, Phase 5, Phase 6, R2, R4, R6 (Check W), R7, R9 (S4 feeds it). If a stage's analyst finds it cannot proceed without one of these, the stage is BLOCKED in the ledger with the ruling named, and the workflow moves to the next row.

---

## §5 TOKEN-EFFICIENCY RULES (these are what make the tiers pay)

1. **Excerpts, not files.** The orchestrator pastes the lines a subagent needs (`sed -n a,bp`)
   and names the file:line; the subagent may read ±40 lines around an anchor, never a whole
   636-line driver or a 79 KB audit. The standing rules live in the agent files, not in prompts.
2. **Digests, not logs.** Nobody pastes a `_pf.log` (~2,400 `err. = NaN` lines). The coder reads
   logs with `grep`/`tail` and returns numbers; the orchestrator reads the `.done` token diff.
3. **Hard return caps** (§2). A subagent that needs more than its cap returns the cap and a
   one-line list of what it left out; the orchestrator asks for the specific item.
4. **One analyst call per spec, one per adjudication.** A spec that fails V1 goes back with the
   failing item only (≤ 10 lines), not the whole brief again. Use `SendMessage` to the same agent
   to keep its context rather than re-briefing.
5. **The verifier gets two calls per LIVE stage, none for PROBE/MEASURE.**
6. **Battery wait time is brief-writing time** for the next row (read-only; no MATLAB).
7. **Do not re-derive.** A number the digest carries is cited by its digest line, not
   recomputed by the orchestrator. A number NOT in the digest is asked of the coder, not
   estimated.
8. **Memory writes are one file per landed/reverted stage** (the existing per-row pattern),
   written by the orchestrator at the stage's close in ≤ 25 lines.
9. **Fable's own reading budget per LIVE stage ≈ V0 2k + V1 5k + V2 4k + V3 3k + V4 4k + V5 6k
   ≈ 25k tokens of input beyond the dispatch messages.** If a gate needs more than twice that, the
   subagent's output was the wrong shape — fix the return contract, not the gate.

---

## §6 STOP CONDITIONS AND ESCALATION

- **A revert that does not restore the green state ends the session** (driver §6). Report, do
  not diagnose past the restore.
- **A stage whose spec needs a ruling** ⇒ BLOCKED with the ruling named; next row.
- **Two consecutive aborted builds in a stage's own controls** ⇒ the analyst re-reads the object
  (the L25A/L25B pattern was base and range; the third build landed). A third abort ⇒ REVERTED with
  the finding, next row.
- **Any guard the adjudication proposes to SILENCE rather than adjudicate** ⇒ STOP; the guard is
  right until shown otherwise.
- **A ratchet pin moving without an attributable reason in the adjudication** ⇒ REVERT.
- **The verifier and the orchestrator disagree on LAND/REVERT** ⇒ REVERT.
- **Budget**: at ~75 % of the session's context, no new LIVE stage starts; finish the open one
  (land, revert or park with its snapshot intact and the ledger row IN-PROGRESS naming the prereg),
  then §7.

---

## §7 BUDGET-END PROTOCOL (every session, in this order)

1. The open stage is LANDED, REVERTED, or IN-PROGRESS with its prereg named in the ledger.
2. `research/workflow_sep2.md` §1 rewritten from the state actually left (the table's every row
   re-verified with its own command); §1.1 gains a bullet per landed/reverted stage.
3. `WORKFLOW_STATUS.md` rows current; the SYNTHESIS addendum appended; the register entries in.
4. `NEXT_SESSION_PROMPT_<next stage>.md` written in the 24c prompt's shape, pointing at THIS file's
   §4 row for the next stage, with the state block and the traps that bit this session.
5. This file's §4 status column (add one: `status` — LANDED/REVERTED/IN-PROGRESS/BLOCKED with the
   tag) updated; nothing else in §4 renumbered.
6. MEMORY: one file per stage, one index line each.
7. Commit + push per landed/reverted stage if the session prompt authorises it; else leave the
   tree dirty and say so in the report.

---

## §8 EXIT CHECKLIST FOR THIS WORKFLOW (declare nothing without all of these)

1. Tranche A: 2.4c LANDED or REVERTED with a finding; 2.7, 4b-M8, 4b-M9 reports exist and their
   rows are LANDED/RULED; 0.7's label prints and the pairs are pinned FRAGILE.
2. Tranche B: 3.1–3.3 LANDED or REVERTED with findings; the R8 block EMPTY by register entry or
   still holding its leg with the reason; `fx_ok` in R0 and PF; Check BR's T1 row CLOSED or its
   OPEN note true; 3.4's attribution table in the pin; the class-band block re-read and recorded.
3. Tranche C: B1/B4/B5 instruments in the sweep; B2/B3/M6 LANDED, REVERTED or measured-omission;
   M4's packet filed; M7's certificate reported.
4. At every landed commit: PILOT ALL PASS; BGP walls 0.013/0.022/0.020; PF every host OWN;
   TOTALGAP/INSIDE at pin or re-pinned with the reason; Check Z's set all pinned; C/T/U/Q/H/O
   PASS; W and BR (until S7) failing by design and said so.
5. `workflow_sep2.md` §1 true; the ledger current; the SYNTHESIS body unedited above its addenda.

---

## APPENDIX A — DISPATCH BRIEFS (skeletons; the agent files carry the standing rules)

**A.1 Analyst SPEC brief (Opus).**
```
STAGE <S#> = ledger row <id> (<kind>). Goal: <one sentence from §4>.
STATE: <the V0 line: triple, tags, PF lines, TOTALGAP/INSIDE>.
OBJECT — production lines (verbatim): <paste sed -n output with file:line>.
OBJECT — twin lines (verbatim): <paste>.
FACTS ESTABLISHED (do not re-derive): <bullets from §4 "analyst must settle" that are already known, e.g. AU_RP_K is percent/SS-0/ends 2025Q4>.
QUESTIONS YOU MUST SETTLE: <the §4 list>.
FRAGILE PAIRS TODAY (from biphasic_legs.csv): <paste the rows with ratio ≥ 0.95>.
RETURN: STAGE SPEC in prereg order §0–§4, ≤ 250 lines; clause 3 = the two sentences below VERBATIM; per prediction one line "what else would produce this number".
<paste the R8 sentence and the §1.-299 refinement from PREREG_1_9 §4 clause 3>
```

**A.2 Coder BUILD brief (Sonnet).**
```
STAGE <S#>, row <id>. Build from the attached STAGE SPEC (do not reinterpret it; where it is ambiguous, STOP and ask one question).
TEMPLATE: research/ecb_ladder_2026-09-02/PREREG_1_9_T20_TARGET_LAG.md (structure) and apply_1_9.py (idiom).
DO, IN ORDER: snapshot_pre_<row>/ of every file the spec names; cp dd_twin/parity/{equivalence,biphasic}_legs.csv research/ecb_ladder_2026-09-02/*_BEFORE_<row>.csv; write apply_<row>.py (anchors once, dry run default); write PREREG_<row>_<slug>.md §0–§4 (stamp: python3 dynare/aux/model_facts.py --stamp); run the dry run; --apply; block compile check(s); checkcode on any .m; grep the cherrypick list for every new name; read the preprocessor's "not used" warning.
DO NOT: launch run_step.sh; touch any file the spec did not name; edit a pin; commit.
RETURN: BUILD REPORT ≤ 80 lines: files, anchor counts, compile/checkcode tails, cherrypick grep, "noticed but did not fix".
```

**A.3 Coder DIGEST brief (Sonnet).**
```
Battery <TAG> finished (dd_twin/<TAG>.done mtime <t>). Last green: <TAG0>.
RETURN ≤ 150 lines, numbers only, in this order: (1) token diff <TAG0> vs <TAG> with stamps normalised (driver §5 idiom); (2) grep ABORTED|UNREGENERATED across dd_twin/<TAG>_*.log; (3) the 'endo ' line of <TAG>_export.log; (4) the three pf_termpe lines; (5) Check S line; (6) python3 dd_twin/aux/diff_legs.py research/ecb_ladder_2026-09-02/equivalence_legs_BEFORE_<row>.csv — legs moved, every flip with its biphasic label, t1b_sign_ok before/after, lobe ratio; (7) Check H rows: <names from the spec>; (8) TOTALGAP/INSIDE and Check Z's new lines; (9) the guard sweep's one-line-per-guard state.
```

**A.4 Analyst ADJUDICATION brief (Opus).**
```
Attached: PREREG §2–§4 and the DIGEST for <TAG>. Produce the §5 OUTCOME table (predicted | measured | verdict), then each kill clause 1–5 with TRIPPED/NOT TRIPPED and the digest line that decides it (clause 3: every flip, its label, t1b_sign_ok change, R8 status), every INSIDE/TOTALGAP move attributed or 'UNATTRIBUTABLE', the pin edits required (row | old | new | reason), ONE verdict LAND or REVERT. ≤ 120 lines. Do not argue past a tripped clause.
```

**A.5 Coder DOCS brief (Sonnet).** The adjudication's pin-edit list verbatim; the register entry in
the §1.-301 shape; the ledger row; SYNTHESIS addendum `A1.<n>`; prereg §5; Check U's restatements;
then `zsh dd_twin/aux/run_guard_sweep.sh` and return the C/Q/U/O/Z lines plus a side-by-side
"register number ← digest line" list (≤ 60 lines).

**A.6 Verifier brief (Fable).** (a) "Read the attached prereg and `git diff`. Return PASS or STOP
with the failing line. Check: anchors exist; bridges visible; base and NaN conventions; regressor
end date; clause 3 verbatim; a control that can fail; nothing closed re-opened." (b) "Read the
attached adjudication and digest. Re-derive clause 3 from the flip list alone. Return PASS or STOP."

## APPENDIX B — COMMANDS (absolute paths; from the repo root)
```
python3 dd_twin/aux/check_repoint_readiness.py            # the triple
python3 dd_twin/aux/check_coverage.py                     # 156/377, UNADJUDICATED
python3 dd_twin/aux/check_equivalence.py                  # TOTALGAP / INSIDE
zsh dd_twin/aux/run_guard_sweep.sh                        # 19 guards
zsh /Users/davidstephan/Documents/AUSPAC/dd_twin/run_step.sh <TAG>   # background; poll dd_twin/<TAG>.done mtime
python3 dd_twin/aux/diff_legs.py <BEFORE.csv>
zsh research/dd_twin_rb3a_2026-08-22/refresh_before.sh <TAG>       # after a green landing
python3 dynare/aux/model_facts.py --stamp                 # every new document's first line
grep 'pf_termpe: AU_PQ_NM\|pf_termpe: AU_IH \|pf_termpe: AU_IB_NM' dd_twin/<TAG>_pf.log
```

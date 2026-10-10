<!-- model-sha1: 56c8b9d48061c84f53dbf2abc77d57aa986effd7 | repo-head: cfcb34d | flags:  | written: 2026-10-11 -->
# PROMPT — finish the remaining open rows (new session, written 2026-10-11)

Paste everything below the line into a fresh Claude Code session started in `/Users/davidstephan/Documents/AUSPAC`.

---

You are continuing work on AUSPAC, the dd-form PAC model in `auspac/` (MATLAB R2026a + Dynare 7.0). Your job is to **finish every
remaining open row and ledger item**, autonomously, landing what can be landed and recording a verdict for everything else. The
programme is authorised by me: run scripts yourself, adjudicate against pre-registered tests, and **commit and push each finished row**.

## 0. Read first, in this order

1. `CLAUDE.md`, and the memory index. Read every ⚠ feedback note before you design anything.
2. The register `research/open project issues.md`: its top header, then entries §1.-776 to §1.-786. They are the last 48 hours.
3. `research/OPEN_ITEMS.md` and `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/evidence/db9/READINESS_RESCORE.md`
   §(b) and §(d).
4. Verify the state before acting:
   - `python3 auspac/aux/model_facts.py --check` must report FRESH with mod_sha1 **56c8b9d48061…**, the record DW1L1.
   - `git status` must be clean.
   - `zsh auspac/aux/run_guard_sweep.sh` must read 37/37 PASS.

   If any of these differs, stop and report it.

**First act:** the register's "CURRENT STATE" header line still names 77c2f1ad9268 / DB9C1 as the record. Correct it to 56c8b9d48061
(DW1L1, Amendment 11, §1.-784), cite the entries since, and commit.

## 1. The work, in priority order

Open a new programme folder `research/model_build/programmes/remaining_items_2026-10-11/`. Write `WORKFLOW.md` there with one row
per item below, and give each row a ledger row in
`research/model_build/dd_twin_port/dd_twin_ecb_audit_2026-09-02/WORKFLOW_STATUS.md` (prefix **RI**).

**A. Ledger hygiene. These are cheap, so do them first.** Three rows are still IN-PROGRESS from earlier programmes: **N1.6** (the
unconditional baseline's u-gap non-closure), **N1.0b** (the typed growth constants 0.75 vs the BGP) and **W0.3** (the mini instrument).

- For each, measure whether the defect still exists on the record. For example, Check RC now prints a terminal AU_U_GAP of
  −0.0001 pp, and `run_mini.sh` is in daily use.
- Close it as RULED or LANDED with the measurement and the entry that superseded it, or re-open it as a real RI row.
- Never close a row on a summary: cite the artefact.

**B. The real exchange rate's slow late-horizon reversion.** This is the prerequisite that CN1 is parked on (§1.-786). It shows as:
- the LR3 eps_pibar_au RER/NFA rows (R75 converging, disclosed);
- the permanent-ToT RER outside the class band (disclosure 4);
- PF wall W2 failing as soon as any host reads the RER.

Diagnose it in R0 first ("diagnose in the fast regime first"): decompose the late RER path into the S_GAP law's legs (ρ, UIP-PV, the π
leg, NFA) and the S_BAR anchor. Then write a pre-registered candidate. Its test must include W2 on the existing hosts and the LR3 rows.
Matrix row 6 is a RULED use limit (R205). Fixing the mechanism is allowed, but re-opening the ruling is not: say so in the prereg.

**C. Re-attempt CN1 (AUD commodity income)** only if B lands. The patch, `apply_CN1.py` and `PREREG_CN1.md` (v3 = mining cash flow
only, real exchange rate, gap form) are in `deployment_blockers_workflow_2026-10-07/`. The control is measured: eps_s mining
investment is 0.0000 on the record, and the bar is "candidate < 0".

**D. The monetary unemployment under-response.** R0/HY +0.07/+0.09 pp against the band 0.11..0.22, tagged OPPOSED, disclosure 1.
- Diagnose by a knock-out decomposition in R0.
- A remedy must not re-open DB1.4's double-count fix (§1.-754), and must carry that row's S statistic as a side test.
- Remember the closed list in CLAUDE.md, and that `alpha_c_r = 0` is load-bearing.

**E. The terms-of-trade GDP outside the class.** +0.44..+0.70 against 0.33..0.35; F-DH5a ruled it "not landable" (§1.-674..-694).
Read those rulings first. If the reasons still hold, record RULED (disclosed, owner cited) and stop. Do not re-litigate.

**F. The appreciation's opposed unemployment lobe.** −0.23 pp @h15, ratio 0.75; R198's bar of 0.50 failed in DB5.6. Same as E:
re-measure, and re-attempt only with a candidate that differs from DB5.6's class-form test. Otherwise record it as disclosed.

**G. Forecast skill and post-COVID re-estimation.** This is the largest item (R200 disclosed; recursion on samples ending 2020–22
fails; 3/16 beat AR on the T2 headline).
- Scope it first: write `SCOPE.md` with the failure classes from `research/forecasting/forecast_evaluation_2026-10-01/REPORT.md`.
- Build a pre-registered recursive re-estimation that survives the 2020–22 samples, for example a COVID dummy treatment in the
  block estimators, disclosed per block.
- Re-run the T2 evaluation on the pre-registered scorer. Do not change the scorer or its benchmarks after seeing results.

**H. A phase close at the end.** The record moved twice since the last record-tier battery (DB9C1 on 77c2f1ad).
- After the last landing, run `BATTERY_TIER=close` on the final record.
- Run the full comparator re-run, `run_rerun_ir10.sh`, every batch. The overlays are one landing back, and S11 says so.
- Run the PHASE examples, the hand acts and a fresh readiness re-score.
- Use `research/model_build/programmes/deployment_blockers_workflow_2026-10-07/tools/db9_close.sh` as the template.

**I. Still parked unless I say otherwise.**
- **DB7.4, the second-machine run:** needs a machine I name (R194).
- **DB4.5, the RBA forecast comparison:** R158, deferred by me.
- Ask me about both once, with AskUserQuestion, at the start. If I do not lift them, leave them PARKED.

## 2. How every model row runs. This is the machinery that worked; copy it.

1. **Prereg first.** Write `PREREG_<ROW>.md` stamped with `model_facts.py --stamp`, BEFORE any run. Include:
   - the statistic, computed exactly as named;
   - the control, MEASURED on the record before the bar is set. A bar the control already passes or fails measures nothing;
   - the bar and the side tests;
   - what you do NOT predict.
2. **Gap form** for any new level or reference term. A reference exogenous is filled in `auspac_baseline.m`'s **single
   all-gap-terms-off simulation**: add your gate and column to that block, not a second fill. That gives C-Q1 = 0 by construction.
   Check the unit class of both sides: percent vs fraction, and **real vs nominal**. CN1 v1 converted a real price by a nominal rate
   and broke LR4.
3. **Clone chain**, templated on `deployment_blockers_workflow_2026-10-07/tools/cn1_clone.sh`:
   - rsync `auspac/`, `data/`, the **whole `archive/`** and the comparator folder;
   - apply with `--root`, then the pilot, then a T0 read (C-Q1 STOP, construction check, purpose, sides);
   - **the mini** (`run_mini.sh`; any new LR row is a STOP);
   - **the full landing battery in the clone** (`run_step_fast.sh <TAG>`).

   A crashed step is NOT a measurement. Grep the PF log for `Error` before reading any wall, because later walls are read off stale
   copies.
4. **Live chain**, templated on `tools/dw1_live.sh`, only after the clone battery reads NO KILL:
   - a record copy, apply, then the pilot (the live blob must equal the clone's);
   - recalibration and Check RC, then T0 again, then the mini;
   - the landing battery, the guard sweep, the landing examples and the comparator sentinel.

   If the battery key equals the clone's, R97 lets you cite the clone's verdict.
5. **On a KILL:**
   - stop the chain;
   - revert every tracked file with `git checkout`, and remove the installed patch and the ledger markers;
   - **re-run the DW1/record pilot to rebuild the untracked `auspac/data/dbase_updated.mat`**, then restore its stamp-only report
     rewrites;
   - record the kill with its evidence folder.

   A re-judgement of a killed result is MY act. Recommend it via AskUserQuestion; never apply it yourself.
6. **On NO KILL, the hand acts** (the DW1 landing's list, §1.-784):
   - `check_lr_neutrality.py --repin` and `check_three_regime.py --repin`;
   - `freeze_parity_record.py --refreeze --register="<entry>"`;
   - README §6.2 / parity-1 pins, then Check U;
   - regenerate TT, DD-DESC, DD-APP, DICT and KL;
   - the counts (parameters/exogenous) in S01, S02, H, `main.tex`'s abstract and disclosure 29;
   - the disclosures whose numbers moved, the paper prose (grep the old numbers), the sector probe and the declaration amendment;
   - the guard sweep must read 37/37 before the commit. The pre-commit Check I blocks stale counts.
7. **Record every act.** Write a register entry (§1.-787 onward, newest at the top), close the ledger row, append to the night report
   or programme log, update memory (one fact per file), then commit and push.

## 3. Hard rules (from CLAUDE.md and memory; breaking one has cost a day before)

- **Process discipline:**
  - One MATLAB at a time; wrap long runs in `caffeinate -i`.
  - Judge by report tokens and mtimes, never exit codes. A `-batch` error ends in a segfault dump, so read above it.
  - The machine has 8 GB and is swapping. A clone battery took about 5 h on 2026-10-10. Budget for it, run chains detached, and poll
    their logs. Never `pkill -f MATLAB_maca64` blindly; kill the PID you started.
- **Model state:** read the register for verdicts, never for values. Look values up with `model_facts.py`.
- **Closed items are not reopened** (the CLAUDE.md list; `beta_s_tot`/`au_s_tot` = 3 is closed).
- **Evidence discipline:**
  - Never impose a stylised fact against a significant estimate.
  - Comparator bands are warnings. Gate walls, D0 and D5 block.
  - Predict nothing from one equation. Read every D-row before adjudicating. Name what your instrument cannot see.
  - An identity wall must run the hand-over, not only the first step (the DB8 lesson).
- **Rulings are mine.** Ask with AskUserQuestion when a row needs one, carrying the test and any closed ruling it touches. Proceed
  under a stated assumption on everything that does not depend on the answer.

## 4. Done means

- Every RI row is LANDED, RULED or PARKED with its owner, and `check_workflow_status.py` reads 0 OPEN and 0 IN-PROGRESS outside
  PARKED.
- The phase close (H) is on the final record.
- The guard sweep reads 37/37, and the readiness re-score is regenerated.
- The register header, OPEN_ITEMS and KNOWN_LIMITATIONS state the new position.
- Everything is committed and pushed.

Finish with a short report: what landed, what was killed and why, what is ruled or parked, and the decisions you need from me.

<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | written: 2026-12-03 | coder build for row OE1, programme OB (register §1.-1238) -->
# OE1 run list (imports: the sample and a growth-neutral level step in the target)

This list covers specs/OE1_SPEC.md section 9, built under section 10. Everything here is in `build/OE1/`, and every log goes to
`research/model_build/programmes/open_economy_beliefs_2026-12-03/evidence/` (written `$EV` below). Run every command from the repo root
`/Users/davidstephan/Documents/AUSPAC`. Only one MATLAB runs at a time. Plug the charger in and keep the lid open. Judge each run by its token, not
its exit code. Every path below is ABSOLUTE, so a standalone command that first does `cd auspac/blocks` (P1) or runs with CWD
`$WS/auspac/model` (dev_panel, through `DEV_PATHS`) still finds `$B` and `$EV` (fix round 2026-12-03, build finding 2):

```
cd /Users/davidstephan/Documents/AUSPAC; source auspac/aux/auspac_env.sh
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/OE1; EV=$P/evidence
RVQ=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/rdp_review_rows_2026-12-02/tools/rv_queue1.sh
ARMS=$(grep -m1 '^ARMS=' $RVQ | cut -d= -f2)
```

Two scripts run everything. They stop on a missing token, and each guards against a second MATLAB, a running `run_dev.sh`, battery power, and a
record other than b7e77fdc54fb:

| order | command | runs | about |
|---|---|---|---|
| 1 | `caffeinate -ims zsh $B/oe1_queue.sh > $EV/OE1_queue.out 2>&1` (add `OE1_REUSE_P1=1` when P1 already ran standalone, runs/QUEUE.md B7) | CC, P1, T0, T1a to T1d, T2 (null, a, b), then the lr diffs, the assertions and K7 | 70 min (64 with `OE1_REUSE_P1=1`) |
| 2 | `caffeinate -ims zsh $B/oe1_w1.sh > $EV/OE1_W1.out 2>&1` | W1 (W1-0 to W1-8), with N1 inside it | 55 min |

Each script's last line is its token: `OE1 QUEUE END` / `OE1 W1 END` only when every run it owes has its DONE token and artefacts (and, for the
queue, the assertions read ALL PASS and the RVT6 positive control PASSES). Otherwise the last line is `OE1 QUEUE NO END: <items>` /
`OE1 W1 NO END: <items>`, or a `STOP: ...` line. Never read a run's reads after a NO END without reading the items it names.

Each block below also gives the standalone command for a single run, for use when a queue stops partway through.

## Decided (provisional, main session 2026-12-03): the S2d window runs in report mode

The build read found (finding 1) that rule B (the smallest AIC-lag ADF) dates the step at **2023Q2**, not at the 2022Q3 the spec assumed from
its ADF(1) read. 2023Q2 is the last date the search allows (row T-12, the quarter before the 12-quarter launch window), so rule B's minimum sits
on the search boundary, and the date set {B-2..B+2} reaches **2023Q3 and 2023Q4, inside the launch window**. The spec's S2d said: print
`IDENTITY: STEP INSIDE THE WINDOW` and stop. The main session decided, under the principal's "land under provisional rulings":

- **`OE1_WINDOW=report` is the default** of both `oe1_probe.m` and `oe1_queue.sh` (the queue exports it to the probe). The probe prints
  `IDENTITY: STEP INSIDE THE WINDOW (2023Q3 2023Q4)`, reads the in-window dates too (each marked `[INSIDE THE LAUNCH WINDOW]`), says when rule
  B's date is on the search boundary, and goes on to the token. Neither in-window date is taken to Tier D. The rule-B date itself (2023Q2) is
  constant over the window, so section 3's identity holds for T1b.
- **A date of the set inside the window makes K10 FIRE**, so form (c) is **FOR THE PRINCIPAL and is not adopted provisionally**, whatever K1
  says. The `K10:` line carries `inwin=<dates|none>`, and beside it a report line `K10 read on the N dates outside the window only` (decides
  nothing) so the principal sees whether K10 would also fire without them. The token gains a last field `inwin=<q,q|none>` (OE2's parsers read
  `dateA`/`pairA` by key, unaffected).
- `OE1_WINDOW=stop` restores the spec's original stop (no token). It is now checked right after the date search, **before** the 20,000-draw
  simulations, so it costs about a minute rather than six. Any other value is refused.
- **The memo must record:** rule B on the search boundary (2023Q2 = row T-12); the two in-window dates in K10's `s3_fail` and `r89_form`;
  that the T1b pair is rule B's at 2023Q2, about (0.2297, 0.1369) in the Octave self-test, **not** the spec's (0.2566, 0.1311) at 2022Q3, so
  section 5's "rule-B at about 0.60 of RVT6" scaling is void (T1b is reported, not scored).

The Octave self-test of the edited probe (200 draws, `build/OE1/tmp/test_report.txt`; arithmetic only, not evidence) printed
`K10: FIRES s3_fail=2022Q3,2023Q1,2023Q2,2023Q3,2023Q4 ... inwin=2023Q3,2023Q4`, the outside-window read `would FIRE s3_fail=2022Q3,2023Q1,2023Q2
r89_form_differs=1`, and `OE1 PROBE: DONE form=c verdict=FOR_THE_PRINCIPAL ... k10=FIRES inwin=2023Q3,2023Q4`. With `OE1_WINDOW=stop` it stopped
before the S1 section.

## Other things the Octave self-test showed (arithmetic only, 500 and 300 draws; the 20,000-draw run decides)

These are [inferred] and are not evidence:
- The self-check passes on the live dbase. The constant, speed and lag all reproduce to 1e-15. The fast simulation ADF equals the copied
  `adf_aic`. The target rows are rangeOLS less its first quarter (SC7).
- The pairs: rule-A (c) at 2022Q1 is (0.3037049988, 0.0804); rule-B (c) at 2023Q2 is (0.2296737139, 0.1368581833), against the spec's
  (0.2566, 0.1311); (b2) is (0.2985638302, 0.1544015135).
- At 500 draws, rule A's AIC-lag 5 % value is about -4.04 against a statistic of -4.00, which falls between 5 % and 10 %. Rule B passes at 5 %, so
  K1 sends (c) to the principal.
- The planted-step control reached about 0.39 power at 300 draws (bar 0.80). I scaled its innovation s.d. to the rule-A gap's own AR(0.83)
  residual, because the spec does not fix the scale; this choice is disclosed in the probe output. K2 is likely to say "no power here".
- The placebo at 2012Q1 fails both S1 and S3, so that control holds.

---

## CC: checkcode on the three OE1 .m files (inside the queue)

- **Command (standalone):** the first MATLAB call in `oe1_queue.sh` (under `caffeinate -ims` since the fix round, finding 5), which runs
  `checkcode` on `oe1_probe.m`, `oe1_identity.m` and `oe1_noshock.m`. It runs also with `OE1_REUSE_P1=1` (W1 needs the other two).
- **Log:** `$EV/OE1_checkcode.log` (deleted first). **Token:** `CHECKCODE DONE bad=0`. **Minutes:** 1.
- **Read:** any `CC ERROR` line. All three files, and both edited `imports.m` variants, already parse under the Octave parser, and that parser
  catches unescaped apostrophes. MATLAB's checkcode is still the gate.

## OE1-P1: the estimation probe (spec section 4)

- **Command (standalone):** `(cd auspac/blocks && env OE1_WINDOW=report caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B'); oe1_probe" > $EV/OE1_P1.log 2>&1)`
  with the absolute `$B`/`$EV` of the block at the top (report is also the probe's default; written out so the log of the command says it).
  The probe is read-only: it reads a temporary copy of `auspac/data/dbase_updated.mat` made under `$B/tmp/` (`tempname(fullfile(here,'tmp'))`,
  deleted by an `onCleanup`; never the system temp directory, second fix round), `auspac_model_object.json` and `ported/model_object.json`.
- **Reuse (switch Q-a, runs/QUEUE.md section 4):** `OE1_REUSE_P1=1` makes the queue skip P1 and read the token from `$EV/OE1_probe.txt`, but only
  if that file is newer than `oe1_probe.m`, carries `model-sha1: b7e77fdc54fb` in its stamp line and `; OE1_WINDOW=<the queue's mode>` on its
  date-set line; otherwise the queue STOPs and says to re-run P1. The probe seeds `rng(20261203,'twister')`, so a re-run redraws the same
  simulations [stated: `oe1_probe.m:39`; bit-identity across MATLAB sessions is inferred], but reuse also keeps OE2-P1's read of this run valid.
- **Log:** `$EV/OE1_P1.log`. **Result:** `$EV/OE1_probe.txt`. **Minutes:** about 6, mostly the simulations: 20,000 draws each for the plain test at
  T 125 and T 99, the break search with rules A and B on the same draws, and the 2012Q1 fixed date, plus 2,000 draws for power.
- **Token (last line):** `OE1 PROBE: DONE form=<c|b2|none> verdict=<CANDIDATE|FOR_THE_PRINCIPAL|NOT_ADOPTED> dateA=<q> pairA=<s>,<l> dateB=<q> pairB=<s>,<l> pairB2=<s>,<l> k10=<PASS|FIRES>`.
  ` inwin=<q,q|none>` follows `k10=` (the in-window dates of the S2d set). There is no token if the self-check fails (`SELF-CHECK: FAIL`), or
  under `OE1_WINDOW=stop` when a date of the set is inside the window (`IDENTITY: STEP INSIDE THE WINDOW`, printed before the simulations).
- **Read, in order:**
  1. SC0 to SC7, all PASS.
  2. S1: each form's statistic against its own simulated value. The RULE A and RULE B lines must never be crossed.
  3. The K1, K2, K3, K9 and K10 lines; K10's `inwin=` field and the report line beside it (`K10 read on the N dates outside the window only`).
  4. `OE1 VERDICT` with its reasons.
  5. The S2d table, which K10's side-by-side needs.
  6. PLACEBO (must read `CONTROL HOLDS`) and PLANTED STEP (`HAS POWER` or `NO POWER HERE`).
  7. S5 for the record only: intercepts, the seam read, launch gaps.
- **Coder's readings, stated:**
  - When K2 fails, a CANDIDATE is downgraded to FOR_THE_PRINCIPAL. The spec says only that (c) "also needs" K2.
  - The token has no `b1` form. K3's (b1) offer is printed as a reason line.

## OE1-T0: the null (Tier D, MCE)

- **Command (standalone):** `rm -f $EV/OE1_T0_paths.txt; env DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE1_T0_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE1_T0 > $EV/OE1_T0.out 2>&1`
  (absolute `DEV_PATHS`: dev_panel opens it with CWD `$WS/auspac/model`). `ARMS` is read from `rv_queue1.sh:15` (block at the top). The paths
  file is deleted first because dev_panel appends to it. Copy `$WS/auspac/probes/lr_neutrality_report.txt` only if it is newer than the run's
  start (the file is tracked and re-synced from the live tree, so a crashed mini leaves the RECORD's report there); the queue does this check.
  The queue first checks for the cached record panel `~/AUSPAC_devws/devcache/record_b7e77fdc54fb_R200_M100_R0MCE_all.csv`. It exists (12-02
  23:41). If it were missing, the queue would warm it with an `OE1_WARM` run without `DEV_PATHS`, so the T0 paths file never holds two panels
  (RVT0's file held two).
- **Logs:** `$EV/OE1_T0.out`, `_paths.txt`, `_panel.csv`, `_lr_report.txt`, `_lr_mini.log`. **Minutes:** 8.
- **Token:** `DEV OE1_T0: DONE`, with `record dev panel CACHED`, and `DEV PANEL DIFF: 0 sign, 0 move` (the null must move nothing).
  T0 is the control: the queue STOPs right after it unless it has its DONE, `record dev panel CACHED`, its panel CSV, its paths file and a
  freshly written LR report.
- **Read:** the long-run line `... over 18 arms x 3 regimes` and its ABSENT count (36 on 12-02's null). This list is the "before" for clause 4,
  and the paths are the "before" for K7.

## OE1-T1a, T1b, T1c: the candidate pairs (Tier D, MCE; one run_dev.sh call each)

- **Command (standalone):**
  `rm -f $EV/OE1_T1x_paths.txt; env DEV_SET="au_ecm_pac_m=<s>,au_m_pac_L1=<l>" DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE1_T1x_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE1_T1x > $EV/OE1_T1x.out 2>&1`
  (absolute `$EV`).
  The pairs are P1's `pairA` (T1a), `pairB` (T1b) and `pairB2` (T1c), read from the token and never typed. T1b is skipped, and the queue log says
  so, if `pairB` equals `pairA`; the queue then sets `T1B=0`, deletes every `OE1_T1b*`/`OE1_T2b*` artefact an earlier queue left, and
  every later step (T2b, the assertions' pair list, K7's candidates) tests the flag, not the file (second fix round).
- **Logs:** `$EV/OE1_T1x.out`, `_paths.txt`, `_panel.csv`, `_lr_report.txt`, `_lr_mini.log`, `_lr_diff.txt` (lr_diff against T0). **Minutes:** 8 each.
- **Token:** `DEV OE1_T1x: DONE`, and no `did not finish` line (run_dev.sh prints DONE even when a variant's panel failed; the queue counts
  that line as missing).
- **Read:**
  - The panel diff, against section 5's table. The bands are for the rule-A pair and (b2). The rule-B pair is reported, not scored.
  - `_lr_diff.txt` for clause 4 at Q200: no R0 row newly FAILS.
  - The DEV_SET lines.
- T1c, the (b2) pair, is K3's: for the principal only.

## OE1-T1d: the planted RVT6 pair, the positive control

- **Command (standalone):** as T1a, with `DEV_SKIP_LR=1` and the pair read from `rdp_review_rows_2026-12-02/evidence/RVT6.out`'s DEV_SET lines
  (0.3278, 0.0971).
- **Logs:** `$EV/OE1_T1d.out`, `_paths.txt`, `_panel.csv`. **Minutes:** 6. **Token:** `DEV OE1_T1d: DONE`.
- **Read:** `CONTROL RVT6` in `$EV/OE1_K7.txt`. R0 eps_s imports must scale by 1.4 to 1.7 and GDP by 1.25 to 1.5, or section 5's bands are void.
  The script reproduces RVT6 on 547db at x1.580 and x1.375 (PASS).

## OE1-T2: the Q400 read (Tier D phase 1, R0; always run)

- **Commands (standalone):**
  `env MINI_T=400 DEV_LR_ARMS=$ARMS caffeinate -ims zsh auspac/run_dev.sh OE1_T2null > $EV/OE1_T2null.out 2>&1`, then the same with
  `DEV_SET=<pairA>` (`OE1_T2a`) and with `<pairB>` (`OE1_T2b`, only if T1b ran).
- **Logs:** `$EV/OE1_T2x.out`, `_mini.log` (the run_mini log), `_lr_report.txt`, `_lr_diff.txt` (against T2null),
  `$EV/OE1_T2null_vs_record_q400.txt` (a sanity read against `RDRL1_q400_R0_report.txt`). **Minutes:** about 6 each.
- **Token:** `DEV OE1_T2x: DONE`. The mini header must read `T    : 400` and list the 18 arms, which oe1_asserts.py checks. T2null is the
  Q400 control: without a freshly written LR report from it, the queue does not run T2a/T2b and ends with NO END.
- **Read:** the `_lr_diff.txt` first line and its rows, for clause 4's Q400 read (no new drift).
- **Unverified:** `MINI_T` reaching run_mini.sh is [inferred]. run_dev.sh's `run_lr` subshell inherits the environment, and run_mini.sh:54 reads
  `MINI_T`. The header assertion is the proof.

## After the Tier D runs (inside the queue, MATLAB-free)

- `python3 $B/oe1_asserts.py --ev $EV --arms $ARMS --pair T1a=... ...` writes `$EV/OE1_asserts.txt`. Its last line is
  `OE1 ASSERTS: ALL PASS | n VOID (...)`. A VOID read is not scored.
- `python3 $B/oe1_k7.py --null T0 --cand T1a --cand T1b --cand T1c --control T1d --panel-null --panel-control` writes `$EV/OE1_K7.txt` (deleted
  first; its stdout and errors go to `$EV/OE1_K7.out`), with all 30
  cells per candidate and the lines `K7 <run>: PASS|KILL|VOID kills=<n> cells=30`. On the calibration pair RVT0 -> RVT6 it gives PASS with 0 kills,
  and the nearest cell, R0 eps_i imports C8, goes -0.0504 -> +0.0090, as the spec states.

## OE1-W1: the workspace pilot of the rule-A (c) form (clauses 2 and 3; K8)

- **Command:** `zsh $B/oe1_w1.sh > $EV/OE1_W1.out 2>&1`. The form comes from P1's token. Pass `b2` only if the token says `form=b2`.
  W1 always takes the (c) form when the token says `form=c`, even when K10 fires, because the principal needs its walls.
- **Stages, logs and tokens:**
  - **W1-0:** the workspace is synced and `cmp`-identical to the live tree on the joint, the dbase, `auspac_baseline.m`, the calibration file and
    the two import block files.
  - **W1-1:** `OE1_W1_identity_record.log` must read `OE1 IDENTITY RECORD: DONE`. `OE1_N1_record.txt` must read `OE1 NOSHOCK: DONE`.
  - **W1-2:** `OE1_W1_apply.txt` must read `OE1c APPLIED`. `OE1_W1_blocks_diff.txt` holds the edits. `OE1_W1_checkcode.log` must read
    `CHECKCODE DONE bad=0` (the checkcode call runs under `caffeinate -ims` since the fix round, finding 5).
  - **W1-3:** before the pilot the script deletes the workspace `gates/pilot_gate_report.txt` and `blocks/imports_block_report.txt` (both tracked:
    the W1-0 sync copies the RECORD's ALL PASS report in) and touches `$EV/.OE1_W1_pilot_start`. After it: `OE1_W1_pilot.log` must not contain
    `PILOT: ABORTED`, must contain `=== PILOT step 8: gates`, both reports must exist and be newer than the mark, and the gate must read
    `PILOT GATE: ALL PASS` (fix round, finding 3: a MATLAB that dies hard between build_joint and pilot_gate can no longer read as a pass).
    `OE1_W1_imports_block_report.txt` shows the re-estimated speeds as printed by imports.m (K4), the step, and its date assert.
    `OE1_W1_joint_diff.txt` is the joint diff; `OE1_W1_joint_other_params.txt` (also in the log line) names every parameter the pilot moved
    OUTSIDE the imports block (`none` for a bit-reproducing pilot): it diffs only the parameter-assignment section (the lines before `model;`),
    so an equation line such as `AU_M_O`, which form (c) edits, is never listed as a parameter (second fix round). `OE1_W1_post.txt` must read `OE1c POST: PASS`.
  - **W1-4 (K8):** `OE1_W1_identity.log` must read `OE1 IDENTITY: PASS daf=.. expected=.. others_max=.. launch_gap=..,.. fail=none`. **A FAIL is
    a stop.** The `fail=` field names the failed legs. Leg (ii) holds the other eight re-base rows to 1e-12 and so assumes the pilot reproduces
    every other block bit for bit [inferred, finding 4]. When `fail=ii` alone, the script says so: read the per-row diffs in the identity log and
    `OE1_W1_joint_other_params.txt` before calling it a build error (round-off-sized diffs with other blocks moved = pilot non-determinism).
    The 1e-12 bar is the spec's (section 7 K8) and is not relaxed here.
  - **W1-5:** `OE1_W1_recal.log`. `OE1_W1_rc.txt` must read `CHECK RC: PASS`.
  - **W1-6 (N1, K5):** `OE1_N1_candidate.txt`. `OE1_K5.txt` gives `OE1 K5: PASS|FOR_THE_PRINCIPAL max_gdp_pct=.. at Q..` (bar 0.5 %).
  - **W1-7:** `OE1_W1_panel.csv`, `OE1_W1_paths.txt` and `OE1_W1_panel_diff.txt` (the panel against the cached record). `OE1_W1_K7_report.txt` is a
    report, not scored: W1 re-estimates.
  - **W1-8:** `OE1_W1_pf_gates.txt` (the evidence copy is deleted before the run, so a failed copy cannot leave an older run's walls) gives
    the WALL W1, W2 and W3e lines. Read them line by line, not through D5.
  - **Last line:** `OE1 W1 END` only when the N1 candidate file has its token, K5 printed PASS or FOR_THE_PRINCIPAL, the W1-7 panel finished
    and the wall report holds all three WALL lines; otherwise `OE1 W1 NO END: <items>`.
- **Minutes:** about 55: sync 1, the record reads 6, apply and checkcode 2, the pilot about 20, identity 3, recalibration about 10, N1 3, the panel 6,
  the walls 8. The spec budgets 40 for W1 and 4 for N1.
- **Deviation from section 6, stated:**
  - The spec has the identity's record call, and N1's record read, made "on the live tree". Both run on the workspace before the edit, after W1-0
    asserts it is byte-identical to the live tree on every file those reads use. Nothing is compiled in the live tree.
  - The record's YUP, NADD and MUP are read from the LIVE `auspac/parity/rebase_calibration.txt`, never typed. The live Check RC must pass first.
- The rule-B pair is not taken through W1, and the memo must say so.

## OE1-N1: K5 (inside W1)

- **Command (standalone):** in a tree, `(cd auspac/model && env OE1_NS_OUT=<absolute file> caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$B'); oe1_noshock")`
  (absolute `$B` from the block at the top),
  then `python3 $B/oe1_k5.py <record file> <candidate file>`.
- **Token:** `OE1 NOSHOCK: DONE` (in each file), then `OE1 K5: ...`. **Minutes:** 3 per tree.
- **Read:** the largest GDP difference to Q40 (bar 0.5 %), reported with imports and the trade gap.

## Not run here (the spec's)

These stay with the landing battery:
- HY;
- the 18-arm read on the re-estimated model;
- examples, Check I, `param_shadow_pin.txt`, `coverage_map_pin.txt`;
- the provenance tag for `au_imp_tar_shift` (Check V);
- `make_provenance_table.py`, run only with `--check`.

`apply_OE1c.py <live root> --date <dateA>` is the LAND edit.

## Files

| file | role |
|---|---|
| `oe1_probe.m` | P1: section 4, self-locating, read-only; `OE1_WINDOW` report (default) or stop; a `TEST` struct input runs the arithmetic without Dynare (used for the Octave self-test; `tmp/run_test.m` with `tmp/oe1_test_in.mat`) |
| `oe1_identity.m` | W1-1/W1-4: section 6's identity control, record and candidate modes |
| `oe1_noshock.m` | N1: the no-shock R0 path to Q40 of the tree it runs in |
| `apply_OE1c.py` | the (c) form: `<root> --date <q>` (edit), `--dry` (diff only), `--post` (the joint carries the step); every anchor exactly once; refuses a second application |
| `apply_OE1b.py` | the (b2) form (K3), built and run only if P1 says `form=b2`; writes AU_M_O on the full range and asserts it against dyn_ols's own fit |
| `oe1_queue.sh` | CC, P1 (or its reuse, `OE1_REUSE_P1=1`), T0 (the control: STOP if it fails), T1a to T1d, T2, assertions, K7; END only when clean |
| `oe1_w1.sh` | W1-0 to W1-8, with N1 inside |
| `oe1_k7.py`, `oe1_asserts.py`, `oe1_k5.py` | the MATLAB-free reads (K7 and the RVT6 control; the section 9 assertions; K5) |

## Fix round (2026-12-03): the build read's findings and the provisional decisions

| finding | verdict | what changed |
|---|---|---|
| 1 S2d window stop | confirmed (certain on the data: rule B = 2023Q2 = row T-12) | decided provisionally: report mode is the default (`oe1_probe.m`, `oe1_queue.sh`); an in-window date makes K10 FIRE, so (c) is FOR THE PRINCIPAL; token field `inwin=`; outside-window K10 report line; boundary line; the `stop` mode is checked before the simulations; spec S2d/K10 amended, section 11.1 |
| 2 relative standalone paths | confirmed (`cd auspac/blocks` then a relative `$EV`; `addpath('$PWD/$B')`; relative `DEV_PATHS` opened from `$WS/auspac/model`) | the block at the top defines absolute `P`, `B`, `EV`, `RVQ`, `ARMS`; P1 uses `addpath('$B')`; T0/T1x delete their paths file first; N1 standalone is absolute and under `caffeinate` |
| 3 stale pilot gate report | confirmed (`pilot_gate_report.txt` and `imports_block_report.txt` are tracked; W1-0's rsync copies the record's) | W1-3 deletes both, marks the start, requires `PILOT step 8: gates` in the log and both reports newer than the mark. Same class, fixed alongside: the queue copies the workspace LR report only if rewritten after the run's mark (it is tracked too); W1-8 deletes the evidence copy of the wall report first; the K7 output is deleted first |
| 4 K8 (ii) bit-for-bit | confirmed as a risk to read, not a defect | the 1e-12 bar is the spec's and stays; `oe1_identity.m` adds `fail=<legs>`; W1-3 writes `OE1_W1_joint_other_params.txt`; a `fail=ii`-only STOP says what to read first |
| 5 checkcode outside caffeinate | confirmed | both calls now run under `caffeinate -ims` |
| QUEUE.md Q-a | asked of the fix round | `OE1_REUSE_P1=1`, stamp-checked (newer than the probe, record hash, same window mode); CC still runs |
| end tokens | the run contract ("never print DONE after a failed control or a missing artefact") | T0 is a control: STOP if it fails; T2null gates T2a/T2b; `OE1 QUEUE END` / `OE1 W1 END` only when clean, else `... NO END: <items>` |

Verified without MATLAB: Octave `__parse_file__` on the three `.m` files; the edited probe's arithmetic self-test in Octave in report mode
(token above) and stop mode (stops before S1) and with a bad `OE1_WINDOW` (refused); `zsh -n` on both scripts; `python3 -m py_compile` on the
five Python files; `apply_OE1c.py --dry` and `apply_OE1b.py --dry` on a copy under `tmp/` write nothing, the real apply edits only the stated
lines and a second application is refused; the reuse stamp greps and the token parse (shell and OE2's Python parser) on a mock probe file.
MATLAB's checkcode remains the gate (CC, W1-2).

## Second fix round (2026-12-03): the independent build read (STOP)

| finding | verdict | what changed |
|---|---|---|
| STOP: P1 copied the dbase to the system temp directory (`oe1_probe.m:24`, `tempname()`) | confirmed (grep: the only temp write in the OE1 files) | the copy goes to `tempname(fullfile(here,'tmp'))` under `build/OE1/tmp/` (`mkdir` if absent), `onCleanup` delete kept; header comments of the probe and the queue say so. Editing the probe makes any older `evidence/OE1_probe.txt` fail the reuse check, so the next queue re-runs P1 (about 6 min, row 1's 70 against 64; no P1 output exists yet, `evidence/` holds only `wf1_result.json`) |
| anchors, units and signs, the S2d decision, tokens and controls (four PASS reads) | confirmed PASS | none |
| nit: a stale `OE1_T1b.out` read as this run's when T1b is skipped | confirmed (queue :114/:122/:125 and `oe1_asserts.py:29/:47` test the file) | flag `T1B`; on a skip the old T1b/T2b artefacts are deleted (zsh `(N)` globs, tested on a scratch folder), so the asserts' file test is also right |
| nit: `OE1_W1_joint_other_params.txt` always lists `AU_M_O` | confirmed (tested on a copy of the joint: old pipeline printed `AU_M_O`, new prints `none`; a moved `a_yh_u` is still listed) | W1-3 reads only the lines before `model;` |
| nit: `runs/QUEUE.md` B7/F1 carry `OE1_WINDOW=<the decision>` | confirmed (QUEUE.md:69, :183; `<` is a redirect) | not edited here (the queue is outside this row's build folder): the main session should write `OE1_WINDOW=report` there and lift the OE1.1 block. The commands in this run list are already literal |
| nit: `run_dev.sh` phase 1 judges a class-table token it never deletes | confirmed (`auspac/run_dev.sh:64-65`), not OE1's | none for OE1 (T2 is scored on the mark-checked LR report); a note against `run_dev.sh` for the main session |

Verified without MATLAB (second round): Octave `__parse_file__` on the three `.m` files; Octave `tempname(fullfile(pwd,'tmp'))` resolves under
`build/OE1/tmp/`; the arithmetic self-test re-run gives the same report as before (only the time line differs); `zsh -n` on both scripts.

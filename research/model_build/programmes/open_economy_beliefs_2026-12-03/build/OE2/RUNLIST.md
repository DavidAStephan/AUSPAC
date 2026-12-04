<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | written: 2026-12-03 | row OE2 build (programme OB, register 1.-1238) | fix round 2026-12-03 | fix round 2 2026-12-04 -->
# OE2 run list (trade elasticities and the FEER coefficient)

The spec is `specs/OE2_SPEC.md`; this list covers its section 9. The main session runs every step, one MATLAB at a time, under
`caffeinate -ims`, on AC power with the lid open. Each step is judged by its token, never by its exit code. Evidence goes to
`research/model_build/programmes/open_economy_beliefs_2026-12-03/evidence/` (shortened to `$EV` below).

## Variables used below

```
LIVE=/Users/davidstephan/Documents/AUSPAC; P=$LIVE/research/model_build/programmes/open_economy_beliefs_2026-12-03
B=$P/build/OE2; EV=$P/evidence; WS=$HOME/AUSPAC_devws
cd $LIVE; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
ARMS=eps_c,eps_eff_bar,eps_eff_wdr,eps_g,eps_hours_bar,eps_i,eps_pQ_nm,eps_part_bar,eps_pibar_au,eps_pibar_perm,eps_pop_bar_B,eps_pop_wdr,eps_s,eps_tot_perm,eps_tp,eps_ustar_A,eps_ustar_B,eps_wdr_perm
# for the hand-run Tier D blocks below (the queue's dev() does the same and more): is run <L> complete, and keep its LR report only if THIS run
# wrote it, it has a SUMMARY line, and its stamp carries THIS run's own edited joint at horizon T (lr_probe.m:77 stamps the workspace joint)
devok() { grep -q "DEV $1: DONE" $EV/$1.out && ! grep -qE "did not finish|DEV $1: STOP|DEV_SET FAILED" $EV/$1.out && grep -q "DEV PANEL DIFF:" $EV/$1.out && echo "RUN $1 COMPLETE" || echo "RUN $1 INCOMPLETE: do not read it"; }
lrkeep() { local H=$(grep -oE 'edited joint [0-9a-f]{12}' $EV/$1.out | tail -1 | cut -d' ' -f3) R=$WS/auspac/probes/lr_neutrality_report.txt
  if [ $R -nt $EV/.$1.start ] && grep -q '^SUMMARY' $R && sed -n 2p $R | grep -q "consumption_joint.mod $H | T=$2,"; then cp -p $R $EV/$1_lr_report.txt; echo "LR KEPT $1"
  else echo "LR NOT KEPT $1: not written by this run, no SUMMARY line, or not stamped with its joint $H at T=$2"; fi; }
```

## Fix round 2026-12-03 (build verdict STOP): what changed

| finding | fix | where |
|---|---|---|
| 1. W1's CONDITIONAL_OE1 branch: the sync wiped OE1's edit and `apply_OE2.py` refused form (c) | for a set with `--m-form c`, `oe2_w1.sh` runs OE1's `apply_OE1c.py <ws> --date <--m-break>` after the sync and before `apply_OE2.py` (token `OE1c APPLIED`), and `apply_OE1c.py <ws> --post` after the pilot (token `OE1c POST: PASS`). The stacked pilot runs OE1's in-block date assert at OE2.M's slopes: the probe now replicates that assert (`I2c_lsdate`, `I3c_lsdate`, control `OE1_lsdate_imposed`), `oe2_devset.py` prints `M_DATE_ASSERT = HOLDS / ABORTS / VOID` and keeps M out of the provisional W1 set on ABORTS; a pilot abort that carries OE1's message is named as such | `tools/oe2_w1.sh`, `probes/oe2_trade_probe.m`, `tools/oe2_devset.py` |
| 2. a failed self-check KeyErrored `oe2_theta.py` and stopped the queue before the unconditional D3 | `oe2_theta.py` prints `SET <x> VOID: <part> (self-check ...) -- no candidate (K1)` and goes on; the probe writes the launch-window means outside the `okE1` / `okI1` guards (they are data reads), so D1 and D3 never depend on E1 / I1 | `tools/oe2_theta.py`, `probes/oe2_trade_probe.m` |
| 3. re-runs read stale artefacts | every step deletes its own outputs first (`OE2_P2_comp.txt`, `OE2_devset.{txt,env}`, `OE2_theta.txt`, each dev run's `.out` / `_lr_report` / `_lr_diff` / `_paths`, the FQ files, every W1 output); D2's labels are cleared before the D2 case; `oe2_devset.py`'s output goes to `OE2_devset.log`, not `/dev/null`. In W1 the sync's copies of `pilot_gate_report.txt` and `pf_gates_auspac_report.txt` are deleted and each report must be newer than this run's stamp (the old `-nt` check compared a `cp` copy, so it was always true). W1's summary log is truncated before its first line, and W1 ends `INCOMPLETE -- n gap(s)` (not DONE) when an artefact is missing; the queue stops unless W1 printed DONE | `tools/oe2_queue.sh`, `tools/oe2_w1.sh` |
| 4. provenance nits | `apply_OE2.py` P drops `au_pmne_w` from the prices report's PORTED loop (`prices.m:3039`); M removes the orphaned continuation line (`imports.m:334`); the probe loads `dbase_updated.mat` in place (no copy in the system temp directory) | `tools/apply_OE2.py`, `probes/oe2_trade_probe.m` |
| "OE1's probe must print `break_date = YYYYQn`" | **not needed for OE2** (rejected as an OE2 change): OE1's DONE line carries `dateA=` (OE1_SPEC section 10, `oe1_probe.m:246`), which OE2 already read as the fallback. The spec text that said otherwise is corrected (section 11.1) | `specs/OE2_SPEC.md` |
| QUEUE.md Q-b | `OE2_REUSE_P1=1` and `OE2_NULL_FROM_OE1=1` (below) | `tools/oe2_queue.sh` |

## Fix round 2 (2026-12-04, build verdict STOP): what changed

| finding | fix | where |
|---|---|---|
| STOP 1. `dev()` took `DEV <L>: DONE` as success, but `run_dev.sh` prints DONE after a variant's panel failed (`run_dev.sh:93` `continue`, then `:98` DONE); a crashed `run_mini` / `lr_probe` (header-only report) was never caught; the lr-diff loops skipped a missing report and the queue still ended DONE | `dev()` judges completion itself: `DEV <L>: DONE`; no `did not finish`, `DEV <L>: STOP` or `DEV_SET FAILED`; a `DEV PANEL DIFF:` line; the variant CSV; and, unless `DEV_SKIP_LR=1`, an LR report newer than the run's start stamp that passes `lrcheck` (stamp, horizon, the 18 arms, a `SUMMARY` line). A failing report is kept as `<L>_lr_report.REJECTED.txt` and never diffed. An incomplete null (D0, Q4N), planted control (D1) or unconditional D3 STOPS the queue; an incomplete candidate read (D2, D2A, D2B, Q4D3, Q4D2) is recorded, W1 is not run, and the last line is `OE2 QUEUE: INCOMPLETE -- n incomplete read(s): ...`, never DONE. Before the diff loops `OE2D0`, `OE2D3` and `OE2Q4N` reports must exist (STOP otherwise) | `tools/oe2_queue.sh` (`dev`, `nullcheck`, the callers, the end) |
| STOP 2. every candidate's Q400 report read `LRCHECK FAIL`: `lr_probe.m:77` stamps the workspace joint, which for a `DEV_SET` run is the edited joint (`RVT4_lr_report.txt` is stamped `76f2b43b4696`, its `.out` says `edited joint 76f2b43b4696`) | `lrcheck` takes the hash to test as a third argument (default the record). The nulls (Q-b's `OE1_T0` / `OE1_T2null`, and D0 / Q4N run here, which also pass `nullcheck`: last `edited joint` = the record, `(0 line(s) changed)`, no `DEV_SET` line) are held to the record; a candidate to the hash on the LAST `edited joint <hash>` line of its own `.out` (the variant's; the record's line comes first when the record panel is computed in the same run). Each run's `LRCHECK` line is printed by `dev()` | `tools/oe2_queue.sh`, this list (Q4 tokens) |
| nit: hand blocks D2 and Q4 copied the workspace LR report with no start-stamp test | every hand-run Tier D block touches `.<L>.start`, then runs `devok <L>` and `lrkeep <L> <T>` (defined above); D0 and D3 too | this list |
| nit: Check RC, header and RUNLIST said "recorded and carries on", the code records a GAP | the code is kept (conservative: the reads after it sit on a stale launch calibration); the header of `oe2_w1.sh` and the W1 tokens below now say a failed Check RC is a GAP, so W1 ends INCOMPLETE and the queue stops | `tools/oe2_w1.sh`, this list |
| nit (a): printed W1 commands lacked `caffeinate -ims` | every printed command carries it; so do C0's and W1's checkcode MATLAB calls and the queue's own W1 call | `tools/oe2_queue.sh`, `tools/oe2_w1.sh` |
| nit (b): `OE2_REUSE_P1=1` did not check the record | the estimates file's `# model_facts --check (status 0): model_facts: FRESH  mod_sha1=<REC>` line is required, for a reused P1 and after a fresh one (`p1record`) | `tools/oe2_queue.sh` |
| nit (c): W1 step 7 copied the LR report with no SUMMARY test | step 7 requires a `SUMMARY` line and the stamp of the workspace joint at `T=200`, or records a GAP (report kept as `<label>_lr_report.REJECTED.txt`) | `tools/oe2_w1.sh` |
| nit (d): the OE2.P in-block re-assert | no change (a mismatch aborts the pilot with a named message) | -- |

Also: the queue NOTEs (does not stop) when `OE1_probe.txt` does not record `OE1_WINDOW=report` (the provisional decision).

**PROVISIONAL DECISION built in (main session 2026-12-03, OE1 S2d):** OE1-P1 runs with `OE1_WINDOW=report`. `oe2_devset.py` reads OE1's
token (`verdict=`, `k10=`) and OE1's `IDENTITY: STEP INSIDE THE WINDOW` line. OE1's form (c) is adoptable provisionally only with
`verdict=CANDIDATE`, `k10=PASS` and no such line. Otherwise a CONDITIONAL_OE1 OE2.M is `M_ADOPT=FOR_THE_PRINCIPAL`: D2A and D2B still run
as reads, but D3, its FQ weight and the provisional W1 set leave OE2.M and OE1's pair out (D3 then sits on the rest of D2's set, at that
set's theta), and the W1 command with OE2.M is printed as `W1_ARGS_M`, never run by the queue. Rule M itself stays mechanical.

## Running everything in order

```
# recommended (QUEUE.md G1; OE1-P1 and OE1's queue have run, OE2-P1 ran at B8):
OE2_REUSE_P1=1 OE2_NULL_FROM_OE1=1 caffeinate -ims zsh $B/tools/oe2_queue.sh > $EV/OE2_queue.out 2>&1
# standalone (runs its own C0, P1, D0 and Q4N):
caffeinate -ims zsh $B/tools/oe2_queue.sh > $EV/OE2_queue.out 2>&1
```

- **Token:** `OE2 QUEUE: DONE` (the last line of `$EV/OE2_queue.log`). A missing token in P1, P2, FQ, devset or an incomplete null, D1
  or D3 stops the queue with `OE2 QUEUE STOP: <reason>`. An incomplete candidate read (D2, D2A, D2B, Q4D3, Q4D2: a `<L> INCOMPLETE: ...`
  line) is recorded, W1 is then not run, and the last line is `OE2 QUEUE: INCOMPLETE -- n incomplete read(s): ...`; neither is DONE.
  It also stops if a MATLAB or a `run_dev.sh` is running. Each Tier D run with a long-run report prints `<L>: LRCHECK PASS|FAIL: ...`.
- **Time:** standalone 42 min unconditional (C0 1, P1 6, P2 3, D0 8, D1 3, FQ 5, D3 8, Q4N 4, Q4D3 4; theta and devset take seconds);
  with D2 up to 62 (D2 8, or 16 for D2A + D2B, plus Q4D2 4). With both switches, 18 min less (P1 6, D0 8, Q4N 4 become checks; C0 still
  checks `oe2_comp_read.m`, about 1 min): 24 unconditional, up to 44 with D2 (QUEUE.md G1 counts 43 without C0). W1 adds 25 to 35
  minutes when the queue runs it.
- **Prerequisites:** OE1-P1 has finished with `OE1_WINDOW=report` (the provisional decision): `$EV/OE1_probe.txt` carries its
  `OE1 PROBE: DONE form=... verdict=... dateA=<q> pairA=<speed>,<lag> ... k10=...` line. The queue stops without it. With
  `OE2_NULL_FROM_OE1=1`, OE1's queue must have run T0 and T2null on the same record.
- **The switches (QUEUE.md section 4, Q-b):**
  - `OE2_REUSE_P1=1`: P1 is not re-run when `OE2_P1_estimates.txt` ends with `OE2 PROBE: DONE`, is newer than `OE1_probe.txt` (if
    OE1-P1 was re-run after OE2-P1, OE2-P1 is void, interaction I-6: STOP) AND carries `# model_facts --check (status 0): model_facts:
    FRESH  mod_sha1=<the record>` (fix round 2; a fresh P1 is held to the same line). `oe2_theta.py` and `oe2_devset.py` always re-run.
  - `OE2_NULL_FROM_OE1=1`: D0 is taken from OE1-T0 and Q4N from OE1-T2null. Asserted before use: `DEV OE1_T0: DONE`; the record hash
    in OE1-T0's START line; `(0 line(s) changed)` and no `DEV_SET` line; the R0+MCE all-shock record panel (`record dev panel CACHED:
    record_<rec>_R200_M100_R0MCE_all.csv` or the `computed and cached` line); `OE1_T0_panel.csv` present (V0 for D1's control); and for
    each LR report `LRCHECK PASS` (the record hash and `T=200` / `T=400` in its stamp, exactly the 18 arms, a SUMMARY line).

The blocks below are the queue's steps one by one, so any step can be re-run alone. Delete a step's outputs before re-running it by hand.

---

### C0: checkcode on the new probes (about 1 min)

```
$AUSPAC_MATLAB -batch "fs={'$B/probes/oe2_trade_probe.m','$B/probes/oe2_comp_read.m'}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OE2_checkcode.log 2>&1
```

- **Log:** `$EV/OE2_checkcode.log`
- **Token:** `CHECKCODE DONE bad=0`
- **What to read:** any `CC ERROR` line. Warnings are not errors. With `OE2_REUSE_P1=1` the queue checks `oe2_comp_read.m` only.

### Workspace sync (seconds; this is the queue's step and also what `run_dev.sh` does)

```
rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $LIVE/auspac/ $WS/auspac/
rsync -a --delete $LIVE/data/ $WS/data/; rsync -a --delete --exclude '*.log' $LIVE/archive/ $WS/archive/
```

### OE2-P1: the estimation probe, then theta and the DEV_SET strings (about 3 min; the spec allowed 6)

```
rm -f $EV/OE2_P1_estimates.txt $EV/OE2_theta.txt $EV/OE2_devset.txt $EV/OE2_devset.env
( cd $WS/auspac/blocks && env AUSPAC_ROOT=$WS caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B/probes'); oe2_trade_probe" > $EV/OE2_P1.log 2>&1 )
python3 $B/tools/oe2_theta.py --estimates $EV/OE2_P1_estimates.txt > $EV/OE2_theta.txt 2>&1
python3 $B/tools/oe2_devset.py > $EV/OE2_devset.log 2>&1     # writes $EV/OE2_devset.txt and $EV/OE2_devset.env
```

- **Logs:** `$EV/OE2_P1.log`, `$EV/OE2_P1_estimates.txt` (one `key = value` per statistic; `#` lines are prose), `$EV/OE2_theta.txt`,
  `$EV/OE2_devset.txt`, `$EV/OE2_devset.env`, `$EV/OE2_devset.log`.
- **Tokens:**
  - the last line of `OE2_P1_estimates.txt` is `OE2 PROBE: DONE`;
  - `OE2 THETA: DONE` (`SET <x> VOID: ...` lines are K1's "no candidate", not a failure);
  - `OE2 DEVSET: DONE` (`OE2 DEVSET: STOP -- ...` means OE1's file, its DONE line or its date is missing, or K8 fails).
- **What to read (K1 to K3, rule M, K7):**
  - the four `SELFCHECK` lines: E1, I1 and T1 must PASS for their parts to yield candidates. `OE1_date` FAIL voids form (c) only. A part
    whose self-check fails yields no candidate (K1); the row goes on (D1, FQ, D3 and Q4 do not depend on it).
  - **E4** (`E4_gamma`, `E4_gamma_t_rec`), with **E5** (`E5_E1_adf` against `E5_E1_cv5`): OE2.X.
  - **I2** and **I3** per form, with **I4** (`I4s*`, `I4c*`): rule M, whose decisions `oe2_devset.txt` prints line by line.
  - **Form (c) only:** `OE1_lsdate_imposed` must equal OE1's date (the control of the replica of OE1's in-block date assert); `I2c_lsdate` /
    `I3c_lsdate` is the date that assert finds at OE2.M's slopes. `oe2_devset.txt`: `OE1 date assert at OE2.M's slopes ...: HOLDS | ABORTS`
    (or `pre-read VOID`), and `OE2.M ADOPTION: PROVISIONAL | PROVISIONAL_WITH_OE1 | FOR_THE_PRINCIPAL` (the provisional decision).
  - **T2**, **T3** and **T4** form (p) (`T4p_adf` against `T4p_cv5`): OE2.P. The spec expects no OE2.P candidate.
  - The controls: `I4ship_adf1` should read about -2.52 (DESIGN.md). `T4h_adf1` should read about -2.4 (register 1.-1158).
    `T1_ecm_notrend` should be +0.0182 (t 2.33).
  - `oe2_theta.txt`: the three labelled lines (reference 0.5894640047; RVT4's formula as a control; live 0.67195), and K7's t for each
    set.
- **Changed from the spec:**
  1. **Critical values.** Every one is simulated as the test is run (5,000 draws, BIC lag up to 4, the same deterministic terms
     including the dummies, the step and the kink). No MacKinnon value is typed. As a check, the simulation reproduces MacKinnon's
     values for the plain cases: T4n is about -3.33 (two variables, constant) and I4ship is about -2.9 (Dickey-Fuller, constant).
  2. **OE1's break date.** It is read from a `break_date = YYYYQn` line, or else from the `dateA=` token of OE1's DONE line (OE1_SPEC
     section 10 prints `dateA`; the spec now says so, section 11.1). There is never a default date.

### OE2-P2: the composition read on the record, OE2.R (about 3 min)

```
rm -f $EV/OE2_P2_comp.txt
( cd $WS/auspac/model && env AUSPAC_ROOT=$WS OE2_IMPULSES=$LIVE/auspac/probes/class_table_report.txt OE2_COMP_OUT=$EV/OE2_P2_comp.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('$B/probes'); oe2_comp_read" > $EV/OE2_P2.log 2>&1 )
```

- **Logs:** `$EV/OE2_P2.log`, `$EV/OE2_P2_comp.txt`
- **Token:** the last line of `OE2_P2_comp.txt` is `OE2 COMP: DONE` (the file is deleted first, so a crash leaves no token)
- **What to read:**
  - the launch volume shares, and the exports split on eps_s, eps_wdr and eps_i. Each leg is shown as its own % change and as its
    contribution in pp of AU_X, at Q1, Q4, Q8, Q20 and Q40. Section 3's composition arithmetic predicts non-resource exports near
    -2.2 % on eps_s.
  - the four legs of AU_M_O against the model variable. Their sum must equal the variable.
  - the price rows on eps_s and eps_i.
  - the held-shock block, which gives FR-BDF's shape. First check its "largest |achieved - target|" line: the held path is solved
    from the class arm's own impulse response. Then read the exports and imports at that shape.
- **Changed from the spec:** the simulations go through `auspac_simul_bw(..., [2 9 0])`, as `dev_panel.m` does, rather than through the
  bare `simul_backward_model` that `extra_arms_probe.m` uses. Probes that bypass the wrapper have stalled at quarter 2.

### OE2-D0: the null, R0 and MCE, 18 long-run arms (about 8 min; taken from OE1-T0 with `OE2_NULL_FROM_OE1=1`)

```
rm -f $EV/OE2D0.out $EV/OE2D0_paths.txt $EV/OE2D0_lr_report.txt; touch $EV/.OE2D0.start
env DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D0_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D0 > $EV/OE2D0.out 2>&1
devok OE2D0; lrkeep OE2D0 200
```

- **Logs:** `$EV/OE2D0.out`, `$EV/OE2D0_lr_report.txt`, `$EV/OE2D0_paths.txt`
- **Tokens:** `DEV OE2D0: DONE` and `edited joint <the record> (0 line(s) changed)`, with no `did not finish` (by hand: `RUN OE2D0 COMPLETE`
  and `LR KEPT OE2D0`; in the queue: `OE2D0: LRCHECK PASS` and no `OE2D0 INCOMPLETE`). From OE1-T0: the queue's `D0 FROM OE1-T0: LRCHECK PASS`
  line. An incomplete D0 stops the queue.
- **What to read:** the `DEV PANEL DIFF:` line, which should show about 0 moves (a null can differ from the record by up to 0.005),
  and the `SUMMARY` line of the long-run report. That count is the null for K4.

### OE2-D1: the planted control (about 3 min; the first call also caches an R0-only record panel)

```
source $EV/OE2_devset.env
rm -f $EV/OE2D1.out $EV/OE2_D1_control.txt
env DEV_REGIMES=R0 DEV_SKIP_LR=1 DEV_SET=$D1 DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D1_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D1 > $EV/OE2D1.out 2>&1
devok OE2D1    # no LR report: DEV_SKIP_LR=1
```

- **Logs:** `$EV/OE2D1.out`, `$EV/OE2_D1_control.txt` (the queue writes this from the D1 variant CSV, the null's (D0's variant CSV, or
  `OE1_T0_panel.csv` with Q-b) and the cached record panel)
- **Tokens:** `DEV OE2D1: DONE` with no `did not finish` (`RUN OE2D1 COMPLETE`; an incomplete D1 stops the queue), a `DEV_SET au_xnr_gamma: 0.5357392081313632 -> 1.071478416262726` line, and
  `OE2 D1 CONTROL: PASS`
- **What to read:** eps_s exports on the R0 panel, which must fall between -2.2 and -1.6. The null's cell must be within 0.005 of the
  record's. If either fails, the instrument is void and the queue stops. The imports cell is reported, not judged.
- **The value set:** `D1` doubles the elasticity and also moves the constant to its launch-neutral value (section 3):
  `au_exp_tar_const` = 3.2253671931 - 0.5357392081 × (12-quarter window mean of AU_RER_PQ_GAP, -0.1623), which is 3.3123
  (`D1='au_xnr_gamma=1.071478416262726,au_exp_tar_const=3.312306585816867'` [superseded] (the D1 PLANTED control, gamma doubled, not the model's value) on an Octave run of the probe on a scratch copy). The window
  mean is now written whatever E1 says.

### OE2-D2: the surviving elasticities, only if P1 leaves OE2.X or OE2.M (8 min; 16 min if conditional)

```
source $EV/OE2_devset.env      # D2MODE = INDEPENDENT | CONDITIONAL_OE1 | NONE; M_ADOPT; M_DATE_ASSERT
for L in OE2D2 OE2D2A OE2D2B; do rm -f $EV/$L.out $EV/${L}_paths.txt $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt $EV/${L}_lr_diff.txt; done
# INDEPENDENT:
touch $EV/.OE2D2.start; env DEV_SET=$D2 DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D2_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D2 > $EV/OE2D2.out 2>&1; devok OE2D2; lrkeep OE2D2 200
# CONDITIONAL_OE1 (after OE1-T1): D2A = OE1's (c) pair alone, D2B = the pair plus the OE2 set (run as READS even when M_ADOPT=FOR_THE_PRINCIPAL)
touch $EV/.OE2D2A.start; env DEV_SET=$D2A DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D2A_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D2A > $EV/OE2D2A.out 2>&1; devok OE2D2A; lrkeep OE2D2A 200
touch $EV/.OE2D2B.start; env DEV_SET=$D2B DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D2B_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D2B > $EV/OE2D2B.out 2>&1; devok OE2D2B; lrkeep OE2D2B 200
# only for a report that was KEPT:
[ -f $EV/OE2D2_lr_report.txt ] && python3 $LIVE/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $EV/OE2D0_lr_report.txt $EV/OE2D2_lr_report.txt > $EV/OE2D2_lr_diff.txt
```

- **Logs:** `$EV/OE2D2*.out`, `$EV/OE2D2*_lr_report.txt`, `$EV/OE2D2*_lr_diff.txt`, `$EV/OE2D2*_paths.txt` (the queue deletes all of
  them, and `OE2Q4D2*`, before the D2 case, so an earlier run's D2 is never read)
- **Token:** `DEV OE2D2: DONE` (or `OE2D2A`, `OE2D2B`) with no `did not finish`: by hand `RUN OE2D2 COMPLETE` and `LR KEPT OE2D2`; in the
  queue `OE2D2: LRCHECK PASS` and no `OE2D2 INCOMPLETE` line. An incomplete D2 is recorded and makes the queue end INCOMPLETE.
- **What to read:** section 5's predictions against the panel diff and paths (eps_s, eps_wdr, eps_i, eps_tot_perm, eps_g). Then
  clauses 4 and 5, K4, K5 and K9 against the null's report, not the record. Theta stays at 0.5895 in D2.
- **How the strings are built:** `oe2_devset.py` builds them from the probe only. Each constant is the launch-neutral one, so the
  regression constant goes to the pilot and not to Tier D. OE2.P enters D2 only when its launch gap is under 0.5 % and OE2.X or OE2.M
  also exists.

### OE2-FQ: row FQ's rule at the live theta of the D3 set (about 5 min)

```
source $EV/OE2_devset.env      # TH (the theta of the D3 set: D2's set, less OE2.M and OE1's pair when M is out; 0.6719462412 if no
                               # elasticity moves), FQSET (the D3 set's values, or empty)
rm -f $EV/OE2_FQ_w*.txt(N) $EV/OE2_FQ_w*.log(N) $EV/OE2_FQ_weight.txt
cp $LIVE/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod; rsync -a $LIVE/auspac/parity/ $WS/auspac/parity/; rsync -a $LIVE/auspac/probes/ $WS/auspac/probes/
for W in 0.186 0; do ( cd $WS/auspac/model && env AUSPAC_ROOT=$WS EXTRA_ARMS=eps_qm_trend EXTRA_SET="${FQSET:+$FQSET,}au_theta_feer=$TH,au_feer_qm=$W" EXTRA_OUT=$EV/OE2_FQ_w$W.txt caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$AUSPAC_DYNARE'); dynare_config; addpath('../probes'); extra_arms_probe" > $EV/OE2_FQ_w$W.log 2>&1 ); done
# QM = 0.186 - NFA(0.186)*0.186/(NFA(0.186) - NFA(0)), from the AU_NFA_GDP Q200 column; then the control run at QM (the queue does both)
```

- **Logs:** `$EV/OE2_FQ_w0.186.{txt,log}`, `$EV/OE2_FQ_w0.{txt,log}`, `$EV/OE2_FQ_w<QM>.{txt,log}`, `$EV/OE2_FQ_weight.txt`
- **Token:** `EXTRA ARMS PROBE: DONE` in each of the three logs, and a non-empty `.txt` beside it
- **What to read:** the AU_NFA_GDP and AU_S_BAR rows. The control's Q200 net foreign assets should be about 0, because the rule is
  linear in the weight.
- **Where the values come from:** TH comes from `oe2_devset.py`, which calls `oe2_theta.py`; it is never typed. On the current record
  RVT4's formula gives 0.6747650521 against `rv_queue1.sh`'s 0.674773791 on the previous record. The live formula used here gives
  0.6719462412.

### OE2-D3: unconditional, the live theta and its FQ weight on top of the D3 set (about 8 min)

```
rm -f $EV/OE2_devset.txt $EV/OE2_devset.env
python3 $B/tools/oe2_devset.py --feer-qm $(cat $EV/OE2_FQ_weight.txt) > $EV/OE2_devset.log 2>&1; source $EV/OE2_devset.env
rm -f $EV/OE2D3.out $EV/OE2D3_lr_report.txt $EV/OE2D3_lr_report.REJECTED.txt $EV/OE2D3_lr_diff.txt; touch $EV/.OE2D3.start
env DEV_SET=$D3 DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2D3_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2D3 > $EV/OE2D3.out 2>&1
devok OE2D3; lrkeep OE2D3 200
[ -f $EV/OE2D3_lr_report.txt ] && python3 $LIVE/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $EV/OE2D0_lr_report.txt $EV/OE2D3_lr_report.txt > $EV/OE2D3_lr_diff.txt
```

- **Logs:** `$EV/OE2D3.out`, `$EV/OE2D3_lr_report.txt`, `$EV/OE2D3_lr_diff.txt`, `$EV/OE2D3_paths.txt`
- **Tokens:** `DEV OE2D3: DONE` with no `did not finish` (by hand `RUN OE2D3 COMPLETE` and `LR KEPT OE2D3`; in the queue `OE2D3: LRCHECK PASS`
  against D3's own `edited joint` hash; an incomplete D3 stops the queue), and the `DEV_SET au_theta_feer: 0.5894640047284505 -> <TH>` and `DEV_SET au_feer_qm: 0.186 -> <QM>`
  lines
- **The D3 set:** D2's set (D2, or D2B when conditional), EXCEPT when `oe2_devset.txt` says `theta for the D3 set (OE2.M out: ...)`:
  then OE2.M and OE1's pair are left out (M_ADOPT=FOR_THE_PRINCIPAL, or M_DATE_ASSERT=ABORTS), and TH is that smaller set's theta.
- **What to read:**
  - **K4:** at Q200, `real_wage` and `AU_RW_L` on eps_eff_bar, eps_pop_bar_B, eps_part_bar, eps_hours_bar and eps_ustar_A. None may
    newly fail; the tolerance is 0.05, and MOVING counts as a fail. The report's `SUMMARY` FAIL count must not rise above D0's.
    Section 5 predicts a pass by 0.002 to 0.004, which is too close to call.
  - the unemployment-gap rows: a move of more than 0.01 pp against the null is disclosed.
  - **K5:** the AU_KB_NM rows.
  - **K6:** all inputs are live and the energy pass-through is 1.
  - **K7:** its t is printed in `oe2_devset.txt` and gates adoption only. D3 is run either way.

### OE2-Q4: clause 4's Q400 read, R0 only (about 4 min per read: 8 min, or 12 with D2; Q4N taken from OE1-T2null with Q-b)

```
for L in OE2Q4N OE2Q4D3 OE2Q4D2; do rm -f $EV/$L.out $EV/${L}_paths.txt $EV/${L}_lr_report.txt $EV/${L}_lr_report.REJECTED.txt $EV/${L}_lr_diff.txt; done
touch $EV/.OE2Q4N.start; env DEV_REGIMES=R0 DEV_CERTS=eps_s MINI_T=400 DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2Q4N_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2Q4N > $EV/OE2Q4N.out 2>&1; devok OE2Q4N; lrkeep OE2Q4N 400
touch $EV/.OE2Q4D3.start; env DEV_REGIMES=R0 DEV_CERTS=eps_s MINI_T=400 DEV_SET=$D3 DEV_MCE=1 DEV_LR_ARMS=$ARMS DEV_PATHS=$EV/OE2Q4D3_paths.txt caffeinate -ims zsh auspac/run_dev.sh OE2Q4D3 > $EV/OE2Q4D3.out 2>&1; devok OE2Q4D3; lrkeep OE2Q4D3 400
# and OE2Q4D2 with DEV_SET=$D2 (or $D2B) when D2 ran, the same three steps; then, only for reports that were KEPT:
[ -f $EV/OE2Q4N_lr_report.txt ] && [ -f $EV/OE2Q4D3_lr_report.txt ] && python3 $LIVE/research/model_build/programmes/close_out_2026-11-13/tools/a3/lr_diff.py $EV/OE2Q4N_lr_report.txt $EV/OE2Q4D3_lr_report.txt > $EV/OE2Q4D3_lr_diff.txt
```

- **Logs:** `$EV/OE2Q4*.out`, `$EV/OE2Q4*_lr_report.txt`, `$EV/OE2Q4*_lr_diff.txt`
- **Tokens:** `DEV OE2Q4N: DONE` (or `Q4N FROM OE1-T2null: LRCHECK PASS`) and `DEV OE2Q4D3: DONE`, each with no `did not finish` (by hand
  `RUN ... COMPLETE` and `LR KEPT ...`). The queue prints an `LRCHECK` line per Q400 report: `T=400`, the 18 arms, a `SUMMARY` line, and the
  stamp of THAT RUN'S OWN joint. For the null (Q4N, or OE1-T2null) that is the record; for a candidate (Q4D3, Q4D2) it is the hash on
  the last `edited joint <hash>` line of its `.out`, because `lr_probe.m:77` stamps the joint the probe ran on, which is the edited one (fix
  round 2: the record's hash was asked of every report, so a candidate's always read FAIL). An incomplete Q4N stops the queue; an incomplete
  Q4D3 or Q4D2 is recorded and the queue ends INCOMPLETE.
- **What to read:** K4b. No row that passes in the null's Q400 report may be FAIL or MOVING in the candidate's.

### OE2-W1: the workspace pilot (about 25 to 35 min; 9 min more when the set holds OE2.T)

```
source $EV/OE2_devset.env       # W1_ARGS, W1_FQSET, W1_THETA (and *_NOP for the repeat without OE2.P; *_M for the principal's set with OE2.M)
caffeinate -ims zsh $B/tools/oe2_w1.sh OE2W1 "$W1_ARGS" "$W1_FQSET" "$W1_THETA"
# the attribution repeat, only if the set holds OE2.P with other candidates and a clause failed:
caffeinate -ims zsh $B/tools/oe2_w1.sh OE2W1NP "$W1_ARGS_NOP" "$W1_FQSET_NOP" "$W1_THETA_NOP"
# FOR THE PRINCIPAL only (printed when OE2.M is out of the provisional set; needs a cap slot; after OE1-W1):
caffeinate -ims zsh $B/tools/oe2_w1.sh OE2W1M "$W1_ARGS_M" "$W1_FQSET_M" "$W1_THETA_M"
```

- **When the queue runs it:** only when the W1 set holds OE2.P and there is no OE2.X or OE2.M (OE2.P has no Tier D read), or when the
  main session sets `OE2_W1=1` after reading D2, D3 and Q4. In every other case the queue prints the command above. The spec allows W1
  only for a set that passed its Tier D runs, or for a set that contains OE2.P. The queue never runs `W1_ARGS_M`.
- **What it does:**
  - when the arguments contain `__FQ_WEIGHT__` (the set holds T), it first runs row FQ's rule at the set's theta;
  - the sync; the live tree's `pilot_gate_report.txt` and `pf_gates_auspac_report.txt` are deleted from the workspace;
  - **form (c) (`--m-form c`):** OE1's `build/OE1/apply_OE1c.py <ws> --date <the --m-break date>` FIRST (the sync wiped any OE1 edit);
    a NOTE if `OE1_W1.log` has no `OE1 W1 END` (the spec orders a conditional W1 after OE1-W1) or if devset marked M FOR THE PRINCIPAL;
  - `apply_OE2.py` on the workspace, then checkcode on the four edited files;
  - the pilot and its gate (the gate report must be newer than this pilot's start stamp); form (c): `apply_OE1c.py <ws> --post`;
  - `run_unconditional.sh` and Check RC;
  - the R0 + MCE panel against the cached record panel;
  - `run_pf_gates_only` (W1, W2, W3e; the report must be newer than this step's stamp);
  - `oe2_comp_read.m` on the workspace joint (the price paths);
  - the R0 long-run rows (18 arms, T 200), diffed against D0;
  - row FQ's control on the workspace joint.
- **Logs:** `$EV/OE2W1_w1.log` is the summary (truncated at the start of each run). Beside it:
  - the pilot and apply: `_apply_OE1c.log` (form c), `_apply.log`, `_checkcode.log`, `_ws_pilot.log`, `_pilot_gate.txt`,
    `_OE1c_post.txt` (form c), `_ws_joint_diff.txt`;
  - the recalibration: `_recal.log`, `_checkRC.txt`;
  - the panel: `_panel.csv`, `_panel.log`, `_panel_diff.txt`, `_paths.txt`;
  - the walls: `_pfg.log`, `_pf_gates.txt`;
  - the reads: `_comp.txt`, `_lr_report.txt`, `_lr_diff.txt`, `_qm_trend.txt`.
- **Tokens:** form (c) `OE1c APPLIED` and `OE1c POST: PASS`; `APPLY OE2: DONE`, `CHECKCODE DONE bad=0`, no `PILOT: ABORTED`,
  `PILOT GATE: ALL PASS` in a report this pilot wrote, `CHECK RC: PASS`, `DEV PANEL: DONE`, the three `WALL` lines in a report this run
  wrote, a step-7 long-run report with a `SUMMARY` line and the workspace joint's stamp at `T=200`, and finally `OE2 W1 OE2W1: DONE`. A stop
  prints `OE2 W1 <label> STOP: <reason>`; an abort at OE1's in-block date assert is named as such. A failed WALL later is a measurement:
  recorded, and the script carries on. A failed **Check RC is a GAP**, as is a MISSING or invalid artefact later: the reads still run (on a
  stale launch calibration, after a Check RC failure), but the last line is then `OE2 W1 <label>: INCOMPLETE -- n gap(s): ...`, never DONE
  (the queue stops on it). Fix round 2 aligned this text with the code, which always recorded Check RC as a gap.
- **What to read:**
  - **Clause 2:** the pilot gate and Check RC.
  - **Clause 3:** W1, W2 and W3e line by line, with the R492 floor.
  - **Clause 5 and K9:** the panel diff and the paths on +100 bp.
  - **The re-fit:** the pilot's `ROW OE2` (and, form (c), `ROW OE1`) lines, and the speeds it re-fitted (`ROW E1-m`, `REVIEW ROW 1.7b ships`).
  - **Section 5's price table:** the workspace `_comp.txt`, when the set holds OE2.P.

---

## Files built (all under `build/OE2/`)

| file | what it is | checked here by |
|---|---|---|
| `probes/oe2_trade_probe.m` | section 4: E1 to E5, I1 to I5, T1 to T4, and (form c) the replica of OE1's in-block date assert. It reads only (load() of the workspace file in place, no Dynare) | Octave 11 run on a scratch copy of the tree (fix round, 60 draws): E1, I1, T1 and OE1_date PASS; the replica gives 2022Q1 at the imposed slopes; parse check |
| `probes/oe2_comp_read.m` | OE2.R: the export split, the import-target legs, the price paths, the held eps_s | Octave parse only (it needs Dynare) |
| `tools/oe2_theta.py` | section 3's theta, the labelled lines and the delta-method s.e.; void parts skipped (K1) | py_compile; reproduces 0.5894640047 exactly and 0.67195 live, s.e. 0.0416, t 1.98; a void E1 / I1 estimates file prints VOID sets and `OE2 THETA: DONE` |
| `tools/oe2_devset.py` | K1 to K3, rule M and K7, applied mechanically; the provisional decision on OE1 S2d; the OE1 date-assert pre-read; the D1/D2/D3/W1 strings with launch-neutral constants | py_compile; run on the probe's output and on edited copies: no candidate; void E1 and I1; conditional with OE1 adoptable (HOLDS) and with the date moved (ABORTS); OE1 FOR_THE_PRINCIPAL by verdict / k10 and by the window line alone |
| `tools/apply_OE2.py` | the W1 and landing edits: exports.m (X), imports.m (M), prices.m (P), apply_review_rows.m (T) | dry run on a scratch copy and diffed; form (c) refused without OE1's edit and applied cleanly after `apply_OE1c.py --date 2022Q1`; Octave parse of every edited file (stacked form c included) |
| `tools/oe2_queue.sh` | section 9 in order, with the Q-b switches | `zsh -n`; `lrcheck` run on RDRL1's Q200 and Q400 reports (PASS) and on a wrong horizon, a wrong record and an absent file (FAIL). Fix round 2: `dev()`, `nullcheck` and `lrcheck` sourced into a harness with a mock `run_dev.sh` (`tmp/mock/`) over eleven cases: a complete null and a complete candidate (PASS on its own edited hash `76f2b43b4696`, RVT4's report), a failed variant panel with DONE printed (INCOMPLETE: panel failure, no DIFF line, no CSV, no LR report), a header-only crashed report (FAIL), no report, a stale report older than the start stamp, a candidate report stamped with the record (FAIL), a Q400 null, `DEV_SKIP_LR=1`; `nullcheck` passes the null and stops on a candidate; the `p1record` regex matched against a live `model_facts --check` line |
| `tools/oe2_w1.sh` | W1 on the rv_post.sh part P2 pattern; form (c) stacked on OE1's apply | `zsh -n`; the `--m-form c` / `--m-break` parsing on five argument strings |

No Tier D patch (`DEV_PATCH`) is needed: every OE2 Tier D run is a parameter change through `DEV_SET`, and no candidate adds a term or
a branch to an equation. Nothing here was run in MATLAB or Dynare.

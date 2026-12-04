<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | written: 2026-12-03 | row OE3 build, programme OB (register §1.-1238) -->
# OE3 run list: the equilibrium real exchange rate inside rulings R489 to R493

The spec is `specs/OE3_SPEC.md`. Its section 9 sets the runs and section 10 the files. Every command runs from the repo root
`/Users/davidstephan/Documents/AUSPAC`. Set these first:

```
cd /Users/davidstephan/Documents/AUSPAC && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh
PR=$PWD/research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$PR/build/OE3; EV=$PR/evidence; mkdir -p $EV
```
These lines assume one persistent shell. Where each call gets a fresh shell (an agent's Bash tool), put the two lines in front of every
command in the same call (fix of build finding OE3.2c).

Rules for every run:
- One MATLAB at a time. Every runner stops if `pgrep -f 'MATLAB_R2026[a]'` finds one.
- The runners stop on battery unless `OE3_ALLOW_BATTERY=1` is set. At build time the Mac was on battery (85 %, discharging). Keep the
  charger in and the lid open.
- Judge a run by its token, never by its exit code.
- `~/AUSPAC_devws` is the Tier D workspace that `run_dev.sh` uses, so runs must be serial. `oe3_dev.sh` refuses to overwrite an existing
  `OE3_<id>.out` unless `OE3_FORCE=1` is set.
- Nothing here writes to the live tree. The one exception is `apply_OE3_labels.py`, which is for the landing only (row L below).

## Order and summary

| id | kind | command | log / outputs | token | min | settles |
|---|---|---|---|---|---|---|
| CC | checkcode | see CC below | `$EV/OE3_checkcode.log` | `CHECKCODE DONE bad=0` | 1 | no parse error in the two new `.m` files |
| OE3-P | PROBE | `caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B/tools'); oe3_probe" > $EV/OE3_P.log 2>&1` | `$EV/OE3_P.txt` | `PROBE OE3-P: DONE` (the line before it is `OE3 PROBE: DONE S1-S3 PASS ...`; a failed S1–S3 ends `OE3 PROBE: STOP <number>`, no token) | 3 | S1–S3, P1–P4; C4 scopes P2 only (a C4 FAIL prints `P2 VERDICT: VOID`, the token still prints) |
| OE3-N | TIER_D_MCE | `caffeinate -ims zsh $B/tools/oe3_dev.sh N > $EV/oe3_dev_N.log 2>&1` | `$EV/OE3_N.out`, `_panel.csv`, `_paths.txt`, `_lr_report.txt`, `_joint.txt` | `N DONE:` and `OE3 DEV: DONE (N)` | 8 (+16 warm-up if the record cache is gone) | C1; the reference for every other run; the paths for item 3 |
| OE3-R | PROBE (Python) | `python3 $B/tools/oe3_rule_decomp.py $EV/OE3_N_paths.txt > $EV/OE3_R.txt` (step X runs it too) | `$EV/OE3_R.txt` | `OE3 RULE DECOMP (N): DONE` | <1 | item 3: the two legs of the rule (spec 3e) |
| OE3-A | TIER_D_MCE | `caffeinate -ims zsh $B/tools/oe3_dev.sh A > $EV/oe3_dev_A.log 2>&1` | `$EV/OE3_A.*` | `A DONE:` and `OE3 DEV: DONE (A)` | 8 | D-A: item 3's counterfactual; C3 |
| OE3-IO | TIER_D_MCE | `caffeinate -ims zsh $B/tools/oe3_dev.sh IO > $EV/oe3_dev_IO.log 2>&1` | `$EV/OE3_IO.*` | `IO DONE:` and `OE3 DEV: DONE (IO)` | 8 | IO: K1, K2, K3 |
| OE3-C | TIER_D_MCE | `caffeinate -ims zsh $B/tools/oe3_dev.sh C > $EV/oe3_dev_C.log 2>&1` | `$EV/OE3_C.*` | `C DONE:` and `OE3 DEV: DONE (C)` | 8 | D-C: what the integral adds; C5 against IO |
| OE3-S | PROBE (R0) | `caffeinate -ims zsh $B/tools/oe3_dev.sh S > $EV/oe3_dev_S.log 2>&1` | `$EV/OE3_S_{N,IO,C}.txt` and `.log`, `$EV/OE3_S_N_noshock.mat` | `S <id>:` for each of N, IO and C, then `OE3 DEV: DONE (S)`. Inside each `OE3_S_<id>.txt`: `OE3-S C2 (<id>): PASS`, `OE3 SPREAD PROBE: DONE <id> (C2 PASS; ...)`, `PROBE OE3-S-<id>: DONE`. A C2 FAIL ends the file `OE3 SPREAD PROBE: STOP C2 FAIL <id>` (an arm without paths: `STOP ARM FAIL`), with no DONE, and the step prints `OE3 DEV: STOP -- S: C2 FAILED for <id> ...` | 6 | C2, measured (a CONTROL: a FAIL stops S); the paths of the spread for section 5b |
| X | compare (Python) | `zsh $B/tools/oe3_dev.sh X > $EV/oe3_dev_X.log 2>&1` | `$EV/OE3_{A,IO,C}_vsN_{panel,lr}_diff.txt`, `OE3_C5_*`, `OE3_R*.txt`, `OE3_{N,IO,C}_signlegs.txt`, `OE3_X_controls.txt` | `OE3 DEV: DONE (X)`, printed only after every comparison ran and closed and C3 and C5 PASS (`OE3_X_controls.txt` ends `OE3-X: DONE`); otherwise `OE3 DEV: STOP -- X: ...` and no DONE | <1 | K1, K2 and K3's exchange-rate leg (verdicts); C5 and C3 (controls) |
| OE3-W | WORKSPACE (walls only) | ONLY if IO passes K1 to K3 and C2 (IO), C3 and C5 PASS: `OE3_K3=PASS caffeinate -ims zsh $B/tools/oe3_walls.sh > $EV/oe3_walls.log 2>&1` | `$EV/OE3_IO_pf_gates.txt`, `$EV/OE3_IO_pfg.log` | `OE3-W: DONE` and the `OE3-W K4: PASS\|KILL` line (`OE3-W K4: INCOMPLETE` or `VOID`, and `PF GATES: ABORTED`, are followed by `OE3-W: STOP`, never DONE) | 25 | K4 |
| L | LANDING ONLY | `python3 $B/patches/apply_OE3_labels.py --stage labels`, then `--stage pin` | stdout | see L | <1 | E1's citation, E3's label fix, E2's class |

One call runs the whole Tier D part in order (N, A, IO, C, S, X; about 40 minutes with the record cached):
`caffeinate -ims zsh $B/tools/oe3_dev.sh > $EV/oe3_dev.log 2>&1`. Token: `OE3 DEV: DONE (N A IO C S X)`; every step's own line
(`N DONE:` ... `X controls:`) comes before it, and any `OE3 DEV: STOP` ends the call with no DONE. A failed control (C2 in S; C3 or C5 in X)
is a STOP, so `OE3 DEV: DONE` certifies every control the call measured.
The no-argument default is an explicit zsh array since the fix of build finding OE3.1 (before it, the default was one word,
`N A IO C S X`, and the call stopped at once with `unknown step`). Checked in zsh on a copy of the step parser: no arguments gives six
steps N A IO C S X, `S X` gives two, and one quoted argument `'N A'` is refused as an unknown step [stated, `build/OE3/tmp/steps_test.zsh`].
The per-step calls (`oe3_dev.sh N`, `oe3_dev.sh A`, ...) are unchanged, and the queue's stage H loop still works.

Times: an eighteen-arm Tier D run with the record panel cached took 441 to 457 s, measured on RVT4 to RVT6 (`rdp_review_rows_2026-12-02/evidence/RVT{4,5,6}.out`)
[stated]. The record cache `~/AUSPAC_devws/devcache/record_b7e77fdc54fb_R200_M100_R0MCE_all.csv` existed at build time [stated]. If it is
gone, run N first runs the warm-up of spec section 9, about 16 minutes (`run_dev.sh` computes the record panel and a null variant panel), with DEV_PATHS unset. The output goes to `$EV/OE3_warmup.out`, and the
warm-up checks that the record panel's joint is the record (`0 line(s) changed`).

## The runs in detail

### CC: checkcode (1 min)
```
$AUSPAC_MATLAB -batch "fs={'$B/tools/oe3_probe.m','$B/tools/oe3_spread_probe.m'}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/OE3_checkcode.log 2>&1
```
This is `rv_chain.sh` A0's form. Token: `CHECKCODE DONE bad=0`. If you get `CC ERROR`, fix the file before any run.

### OE3-P: the estimation probe (3 min)
- Command: as in the table. The probe locates itself, so CWD does not matter. It reads `auspac/data/dbase_updated.mat` in place with `dseries`, as `financial.m:11` does (no copy; fixer pass 2 removed the system-temp copy),
  plus `auspac/aux/auspac_model_object.json`, `auspac/ported/model_object.json` and `data/abs_expenditure_deflators_q.csv`. It writes only
  `$EV/OE3_P.txt`.
- It stops before any P result if a self-check fails. The file then ends with `OE3 PROBE: STOP <the failing number>` and has no token.
- What to read:
  1. `S1 PASS`, `S2 PASS`, `S3 PASS`.
  2. Under `==== P1`, the `full` line: the DOLS slope and its t against the anchor 0.399552, then the line
     `E1 CLAUSE (1) ... -> PASS | FOR THE PRINCIPAL` (spec section 7). Also on each sample's line: the Engle-Granger ADF(1) t, then
     the SIMULATED 5 % and 1 % critical values (the ones to read: 40,000 draws of the exact test the probe computes, at that sample's n,
     on a private RandStream so C4's draws do not change), then MacKinnon's 5 % and 1 % for comparison.
     - Fix of build finding OE3.1b: the MacKinnon (2010) Table 2 coefficients were checked on 2026-12-03 against the table as transcribed in
       statsmodels `tsa/adfvalues.py` (`tau_c_2010`, N = 2). The 5 % row was right. The 1 % b2 was typed -22.527 and is -33.527; it is
       corrected. The error moved the 1 % value by 0.0006 at n 134, so nothing read off it would have changed.
     - Preview, NOT evidence: a numpy mirror of the simulation (`build/OE3/tmp/eg_sim_mirror.py`, 40,000 draws, scratch) gives
       5 % -3.358 and 1 % -3.955 at n 134, against MacKinnon's -3.382 and -3.980. The gap of 0.02 to 0.05 is the ADF(1)-against-lag-0
       difference plus simulation error. MATLAB's stream differs, so its numbers will differ in the second decimal.
  3. `(b)`: `b_tot` per sample, t against 0.63 and against 0.98. Also the cross-check line on the dbase's `AU_P_X_L - AU_P_M_L`.
  4. `(c)` eta and `0.404/eta`, then `(d)`.
  5. `==== P2`:
     - the SSR profile and the `P2 IDENTIFIED: YES|NO` line;
     - the two `C4` lines. The first is the planted replication. The second gives coverage over 500 replications and the share
       "identified" (a build addition: one replication can pass or fail by chance);
     - `P2 VERDICT: IDENTIFIED | NOT IDENTIFIED`, or `VOID (C4 FAIL ...)` when the planted replication misses a true value. C4 is a control on
       P2 alone (spec sections 6 and 7): a VOID P2 means E3/E4 adopt nothing, and the token still prints because S1–S3, P1, P3 and P4 stand.
       The summary line then reads `P2 VOID (C4 FAIL)`, never a P2 verdict beside a failed C4.
  6. `==== P3`: the roots, the larger root's t against 0.775, and the F test.
  7. `==== P4`: the sd (expected 0.0000) and the proxy read.
- Preview, NOT evidence: I re-ran the probe's arithmetic in a Python mirror on the same dbase (scratch only) [inferred; MATLAB not run].
  - S1 reproduces: 0.4037 (0.0389, n 134) and 0.4238 (0.0357, n 129). S2's three maxima are under 2e-14. S3 gives 0.3544026773 on 132 pairs.
  - P1: DOLS t against the anchor +0.68, so E1 clause (1) reads PASS.
  - P1(b), P1(c) and P3 land just outside the spec's section 5 bands:
    - levels `b_tot` 0.544 (s.e. 0.062) against the band 0.55 to 1.00;
    - eta 0.688 against 0.40 to 0.65;
    - 0.404/eta 0.587 against 0.62 to 1.0;
    - the larger P3 root 0.809, t against 0.775 +0.44, against the band 0.82 to 0.92 with t +1 to +3.
  - P2 reads IDENTIFIED by the spec's rule: rho-hat 0.92, LR interval [0.88, 0.95], th2 0.259 (NW s.e. 0.089). The spec predicted
    NOT identified. The sum is 0.49 to 0.51, against the prediction 0.36 to 0.45.
  - C4 on 300 mirror replications covers the true rho only 39 % of the time (th1 69 %, th2 61 %). The rule called 39 % of them
    identified. The iid-error LR interval is far too tight with these residuals, so a P2 "IDENTIFIED" is not reliable evidence. Read the
    C4 coverage line before E4 goes anywhere.
  - P4: sd 0. The proxy slope is +1.79 (NW s.e. 2.12), with t against 0 +0.85 and t against -3 +2.27.

### OE3-N, OE3-A, OE3-IO, OE3-C: Tier D (8 min each)
- What `oe3_dev.sh <id>` does:
  - it runs `run_dev.sh OE3<id>` with `DEV_MCE=1`, the eighteen long-run arms (`rv_chain.sh:51`'s list),
    `DEV_PATCH=$B/patches/oe3_pcdv_switch.py`, `OE3_K` and `DEV_SET` per run;
  - it sets `DEV_PATHS=$EV/OE3_<id>_paths.txt`, an ABSOLUTE path, and removes the file first.

| id | OE3_K | DEV_SET | 'edited joint' lines |
|---|---|---|---|
| N | 1 | none | 3 |
| A | 0 | none | 3 |
| IO | 0 | the integral's input `au_em_a` set to 1.0 | 4 |
| C | 1 | the integral's input `au_em_a` set to 1.0 | 4 |

- It stops on any of these:
  - no `DEV OE3<id>: DONE` line, or `the dev panel did not finish`;
  - the patch line `PATCH oe3_pcdv_switch: 3 anchors, au_oe3_k = <k>` missing;
  - for IO and C, a `DEV_SET au_em_a: 0 -> 1.0` line missing;
  - the wrong edited-line count;
  - no `DEV PANEL: DONE` in the variant panel log;
  - an empty paths file;
  - an LR report whose stamp is not the edited joint's hash, or that has no closing line.
- It copies the variant panel CSV and log, the LR report and the joint hash (`OE3_<id>_joint.txt`) to `$EV`.
- Run N before A, IO and C. They compare with N, and step S re-applies each run's edit and checks it against `OE3_<id>_joint.txt`.
- What to read:
  - **N:** the `DEV PANEL DIFF:` line in `OE3_N.out` against the record (C1). A null patch is not exact against the record (memory: Tier D
    null patch), so a non-zero count there is noted, and every other run is read against N, not against the record.
  - **A, IO, C:** step X's files (below).
- How the patch was checked: a dry run on copies of the live joint, diffed.
  - N changes exactly three lines: `au_oe3_k` declared, `au_oe3_k = 1;` before `model;`, and
    `AU_PCDV_L = AU_PCDV_L(-1)+au_oe3_k*(AU_PCOM_BAR-AU_PCOM_BAR(-1))+res_AU_PCDV_L;`.
  - IO (DEV_SET first, as `run_dev.sh` does) changes four lines.
  - A second application is refused, `OE3_K=2` is refused, and the live joint is refused [stated, scratch dry run].

### OE3-S: the spread probe, R0 (6 min)
- What `oe3_dev.sh S` does:
  1. Re-syncs `auspac/` and `data/` into the workspace, as `run_dev.sh` does.
  2. For each of N, IO and C: copies the live joint, applies that run's DEV_SET with `run_dev.sh`'s own regex, applies the patch with the same
     `OE3_K`, and asserts the hash equals `OE3_<id>_joint.txt`.
  3. Calls `oe3_spread_probe` by name with CWD `$WS/auspac/model`.
  4. Restores the workspace joint.
- What to read in `OE3_S_<id>.txt`:
  - the `C2` block: four statistics, each under 1e-8, and the line `OE3-S C2 (<id>): PASS|FAIL`. A FAIL voids that run's R0 reads: the
    probe still writes the paths (diagnostic), ends `OE3 SPREAD PROBE: STOP C2 FAIL <id>` with no DONE line, and `oe3_dev.sh S` stops there
    with `OE3 DEV: STOP -- S: C2 FAILED for <id>` after restoring the workspace joint. An arm with no paths (EXO-MISSING or FAILED) ends
    `STOP ARM FAIL` the same way. For IO and C it also prints the five largest no-shock differences from N over every endogenous series.
  - per arm, the `ARM` header: the real-rate peak, the cumulated `AU_SPR` to the peak, the early sign of the spread over Q1..Q8,
    `AU_SEI_L` at the peak, and the check that the rule's legs sum to `AU_I_SYS`.
  - the rows of `AU_I_SYS`, `AU_SPR`, `AU_SEI_L`, `AU_S_BAR`, `AU_S_GAP`, the real rate, `AU_I_GAP`, `AU_PI_GAP_TAR`, `AU_U_GAP`, `AU_PCIB_L`,
    and the EXACT rule legs `L_pi` and `L_u` at Q1..Q200. These rows are section 5b's signs and item 3's exact decomposition in R0.
- Not measured: the MCE half of C2, as the spec says.

### X: the comparisons, no MATLAB (<1 min)
`oe3_dev.sh X` writes these files. Every comparison must run, return status 0, carry no Python `Traceback` and end with its own closing line
(`DEV PANEL DIFF:`, `OE3 LR DIFF (<id>):`, `OE3 C5 PAIR: DONE (C5 LR PASS, C5 PANEL PASS)`, `OE3 RULE DECOMP (<id>): DONE`, a `K3 exchange-rate leg`
verdict), or the step prints `OE3 DEV: STOP -- X: ...` and no DONE. A panel diff with any one-sided cell or zero cells compared is a STOP too: a
missing or unreadable panel otherwise reads "0 sign, 0 move". Every panel, LR report, paths file and joint file of N and of the runs in the call
must exist (a missing one is a STOP, not a skip). `OE3_X_RUNS="IO C"` (any subset of A, IO, C) limits the call; a control whose runs are not in it
reads `NOT RUN` in `OE3_X_controls.txt`, and OE3-W then refuses.

- CONTROLS stop X on a FAIL: **C3** (`OE3_R_A.txt`: `C3: FAIL` gives `OE3 RULE DECOMP (A): STOP C3 FAIL` and `OE3 DEV: STOP -- X: C3 FAILED`),
  **C5** (`OE3_C5_lr_pair.txt`: `C5 LR: FAIL` or `C5 PANEL: FAIL` gives `OE3 C5 PAIR: STOP C5 FAIL` and `OE3 DEV: STOP -- X: C5 FAILED`).
- VERDICTS never stop X: K1, K2 (printed per run) and the K3 exchange-rate leg (PASS or KILL). They gate OE3-W.
- `OE3_X_controls.txt` is X's own record: the call's runs and joint hashes, `OE3-X C3: PASS|NOT RUN`, `OE3-X C5: PASS|NOT RUN`, each run's
  `OE3 LR DIFF` line, each run's K3 exchange-rate leg, and `OE3-X: DONE`. `oe3_walls.sh` reads it.
- Checked without MATLAB on copies under `build/OE3/tmp/xtest/` (RVT4 as N, RVT5/RVT6 as runs, record panels from `~/AUSPAC_devws`) [stated, scratch run]:
  IO = C (both RVT5) gives C5 PASS and `OE3 DEV: DONE (X)`; IO RVT5 against C RVT6 gives `STOP -- X: C5 FAILED` and no controls file; a missing A
  panel gives a STOP; A = RVT5 gives `STOP -- X: C3 FAILED` (R0 -2.56 against -2.14); a garbage IO panel gives the one-sided STOP; a corrupt
  LR report gives the Traceback STOP.

| file | what to read |
|---|---|
| `OE3_<A,IO,C>_vsN_panel_diff.txt` | `dev_panel_diff.py`, N against the run: the SIGN lines feed K3 (map each to `auspac/parity/class_bands.txt`; read its lead lobe on the run's paths grid against N's) |
| `OE3_<A,IO,C>_vsN_lr_diff.txt` | from `oe3_lr_diff.py`, see below |
| `OE3_C5_panel_diff.txt` and `OE3_C5_lr_pair.txt` | C5, see below |
| `OE3_R.txt` | item 3, the rule decomposition on N's paths (see below) |
| `OE3_R_A.txt` | D-A's decomposition and C3 (see below) |
| `OE3_<N,IO,C>_signlegs.txt` | adoption item 5 and K3's exchange-rate leg (see below) |

- `oe3_lr_diff.py` prints:
  - the rows that moved by more than 0.001 or changed verdict;
  - one `ARMDIFF` line per arm;
  - the `NEWLY FAILING` rows (adoption item 4; "not passing" uses `lr_diff.py`'s convention);
  - section 5's `eps_tot_perm` rows at Q200;
  - `K1 <arm>` × 3, `K2`, and `OE3 LR DIFF (<id>): ... K1 PASS|KILL; K2 PASS|KILL`. K1 and K2 bind IO only.
- C5:
  - `OE3_C5_panel_diff.txt` is `dev_panel_diff.py` on C against IO, the spec's instrument: expect 0 sign, 0 move outside `eps_tot_perm`.
  - `OE3_C5_lr_pair.txt` has `C5 LR:` and `C5 PANEL:`. Its equality is the printed precision plus solver noise: 2e-6 on long-run rows,
    max(1e-6, 1e-5·|x|) on panel cells. This is a build choice: the two joints are separate compiles whose Jacobians differ in the
    `au_oe3_k` entry. The file also gives the section 5b `AU_NFA_GDP` rows for N, IO and C.
- `OE3_R.txt` (item 3):
  - for R0 and MCE: `L_pi`, `L_u`, their sum, the policy rate and the closure at Q2, 8, 12, 20, 40 and the trough;
  - the inflation leg's share at the trough;
  - `APPROXIMATE` when the grid interpolation leaves over 10 % of the trough. OE3-S has the exact R0 legs.
  - On RVT0's record paths (547db798bba7) the mechanics gave a 63 % inflation share at an R0 trough of -0.165 pp a year, with a 2.9 %
    closure error. This was a tool test, not this record [stated, scratch run].
- `OE3_R_A.txt`:
  - C3: the real rate at Q4 after `eps_tot_perm`, R0 and MCE, within 0.15 of -100·0.214·0.1 = -2.14 % (the spec's -2.04 % times the arm's
    size ratio 1.049);
  - 0 flagged panel cells and 0 differing long-run arms outside `eps_tot_perm`;
  - `C3: PASS|FAIL`.
- `OE3_<N,IO,C>_signlegs.txt`:
  - `SIGNLEG` lines on `eps_i`, in R0 and MCE: the real rate, the unemployment gap, GDP, consumption, and CPI (y/y and quarterly). Each gives
    the peak from the run's CSV and the largest opposite lobe on its paths grid;
  - `K3 exchange-rate leg ...: PASS|KILL`.
  - The D3-class reading of the other banded cells stays the adjudicator's.

### OE3-W: the forward walls on IO (25 min; conditional)
- Run it only if `OE3_IO_vsN_lr_diff.txt` ends `K1 PASS; K2 PASS` AND the adjudicator has read K3 as PASS. The script checks the first
  mechanically and requires `OE3_K3=PASS` for the second.
- It also refuses (fixer pass 3), before any sync, unless: `OE3_X_controls.txt` ends `OE3-X: DONE`, is of IO's joint, and reads
  `OE3-X C3: PASS`, `OE3-X C5: PASS` and `OE3-X K3 exchange-rate leg (IO): PASS`; `OE3_C5_lr_pair.txt` has `C5 LR: PASS`, `C5 PANEL: PASS` and
  its DONE line; and `OE3_S_IO.txt` has `OE3-S C2 (IO): PASS`, `PROBE OE3-S-IO: DONE` and IO's joint. Each refusal was checked on planted
  copies in `build/OE3/tmp/xtest/` (C3 NOT RUN, no S file, S with C2 FAIL, C5 PANEL FAIL, controls of another joint, K3 leg KILL: each STOP;
  all present: through) [stated, scratch run].
- The script:
  1. Re-syncs the live `auspac/`, `data/` and `archive/` into the workspace.
  2. Re-applies IO's edit and asserts the hash equals `OE3_IO_joint.txt`.
  3. Runs `run_pf_gates_only.m` there with `PF_SETUP_CACHE=1`. The cache key hashes the joint bytes, so a patched joint is a cache miss
     (`pf_exhibit_setup.m:144-146`).
  4. Restores the workspace joint at once (before any exit; also on a hash mismatch), removes any earlier `OE3_IO_pf_gates.txt`, then copies
     the report and proves it new: its run stamp must not be older than the script's start. `PF GATES: ABORTED` is a STOP with no K4 verdict.
- It prints the walls, the W3E-R lines (including NC-R, the planted commodity-trend control) and the host table. Then it prints
  `K4 W1`, `K4 W2`, `K4 verdict` (the report's closing line: ALL WALLS PASS, else KILL), `K4 W3e`, `K4 witness` and `K4 AU_PQ_NM` (E(L2)
  against the floor in the report), and `OE3-W K4: PASS|KILL`. A report whose closing line is VOID prints `OE3-W K4: VOID` and STOPs.
- A leg whose line the parser cannot find reads `-> ABSENT`, never KILL (fix of build finding OE3.2a). Then the script prints
  `OE3-W K4: INCOMPLETE -- <legs> not found in the report`, then `OE3-W: STOP -- K4 not read in full`, and no DONE. Read those rows in
  `$EV/OE3_IO_pf_gates.txt` by hand before any verdict. A KILL is printed only when the row was found and fails.
- The K4 parser was checked on `RDRL1_pf_gates.txt`: PASS, with E(L2) 8.209e-06 against the floor 9.531e-06. It was also checked on a
  planted copy with W3e false and the witness not invariant: KILL [stated, scratch run]. After the fix it was re-checked on scratch copies
  in `build/OE3/tmp/`: the full report PASS; W3e planted false KILL; the `AU_PQ_NM` host row removed INCOMPLETE (exit 2, so STOP); the W3e
  line and the floor line removed INCOMPLETE [stated, scratch run]. Fixer pass 3 re-checked the extended parser (`tmp/k4_parser_v3.py`, cut
  from the script): full PASS; W1 false KILL; closing line WALLS MISS KILL; closing line VOID, exit 3 (STOP); closing line removed INCOMPLETE [stated, scratch run].
- An IO pass here is FOR THE PRINCIPAL (K5), never a provisional landing. Adoption items 2, HY, Q400 and the battery's own D-rows remain
  unmeasured (spec K5).

### L: labels, at the landing only (main session, batch OE)
- `python3 $B/patches/apply_OE3_labels.py --stage labels`. It refuses unless `$EV/OE3_P.txt` carries the token and an E1 clause (1) that
  reads PASS. It makes three edits:
  1. `auspac/model/apply_review_rows.m:807`: the `au_pcib_theta` comment keeps CALIBRATED (R479) as its first provenance word and gains the
     citation, whose numbers are read from `OE3_P.txt`;
  2. `:840`: `ESTIMATED persistence (financial block)` becomes `PORTED persistence (the reference''s rho_s, ...; native fit 0.866; ...)`;
  3. `auspac/aux/provenance_pin.txt` gains one line, `PORTED   au_s_tot   # ...`.
- `python3 $B/patches/apply_OE3_labels.py --stage pin`. This needs a fresh model object, so run it before the landing pilot or after its
  export leg. It runs `make_provenance_table.py --check --out <tmp>` (never without `--check`). It edits `UNCLASSIFIED = 35` to `34` in
  `auspac/aux/provenance_table_pin.txt` only if the check reports 34 with `au_s_tot` PORTED. The generator's temporary output folder is made
  under `build/OE3/tmp/` and removed after (fixer pass 2; re-checked in pass 3 with a stand-in generator on a copy tree, `tmp/ltest/`).
- How it was checked: dry runs on a copy tree, including a generator copy pointed at the copy.
  - The `--check` result with the new pin line: `UNCLASSIFIED 34`, with `au_s_tot` PORTED. This answers the spec's open question about
    whether the generator accepts a PORTED pin line for a bridged value: it does [stated].
  - `au_pcib_theta` stays CALIBRATED: it is in the generator's CALIB_NAMES. `au_fr_rho` was already PORTED, through its alias to
    `au_s_rho` [stated].
  - Both edited MATLAB lines pass a string and bracket lint. A second application is refused. A probe file whose E1 reads FOR THE PRINCIPAL
    is refused.
- The comment edits change the joint only when the pilot rebuilds it, so they ride batch OE's landing battery.
- The disclosure text is `$B/OE3_DISCLOSURE_DRAFT.txt`. Fill its `<...>` from the evidence named there, copy it to `$EV/`, and append it
  to `auspac/scenario/DISCLOSURES.txt` at the landing. Its three Check DN pointers match the live class table at build time.

## Build notes (what differs from the spec's section 10, and why)
- Paths:
  - The spec's `tools/` and `patches/` live under `build/OE3/` (the build brief).
  - `OE3_DISCLOSURE_DRAFT.txt` is in `build/OE3/`, not `evidence/`.
  - The probes write their evidence to `$EV` at run time.
- Tokens: the brief's `PROBE <id>: DONE` is printed as the final line (`PROBE OE3-P: DONE`, `PROBE OE3-S-<id>: DONE`). The spec's own tokens
  (`OE3 PROBE: DONE`, `OE3 SPREAD PROBE: DONE <id>`) are printed on the line before.
- Additions beyond the spec, each a READ:
  - C4 coverage over 500 replications;
  - the exact R0 rule legs in OE3-S;
  - the sign-leg read for adoption item 5 and K3's exchange-rate leg;
  - a guard in `oe3_rule_decomp.py` that stops on a paths file holding two panels. RVT0's file holds two, the trap of spec section 9.
- `oe3_lr_diff.py` counts "newly failing" in `lr_diff.py`'s convention: anything but PASS, REPORT or ABSENT. As a tool test on RVT0 to RVT4,
  it reproduced the "nine new real-wage long-run fails" of the 12-02 `au_theta_feer` read [stated, scratch run].
- `oe3_spread_probe.m` is a SCRIPT, like `dev_panel.m`, so Dynare's globals behave the same way. Its local variables carry an `oe3_` prefix.
- Fixer pass (2026-12-03, after the build verifier's STOP): OE3.1 the no-argument step list (`oe3_dev.sh`), OE3.1b the MacKinnon 1 % b2
  and the simulated critical values (`oe3_probe.m`), OE3.2a the K4 ABSENT read (`oe3_walls.sh`), OE3.2c the env prefix (above). OE3.2b
  (Check V's advisory "can be pruned" on the new `PORTED au_s_tot` pin line) and OE3.2d (where the disclosure draft lives) need no change.
  None of the main session's provisional decisions of 2026-12-03 names row OE3 (they concern OE1 and BV/BV3); the probe reads every
  compiled value from the live model object, so on a BV record it compares with that record's values without an edit (QUEUE I-2: re-run it).
- Fixer pass 2 and 3 (2026-12-03/04, after the second build STOP): (1) `oe3_spread_probe.m` prints its DONE lines only when C2 passed and every
  arm has paths, else `STOP C2 FAIL` / `STOP ARM FAIL`, and `oe3_dev.sh S` stops on them; (2) step X tests status, Tracebacks, closing lines,
  one-sided or empty panel diffs and missing files, stops on C3 or C5 FAIL, and writes `OE3_X_controls.txt`; `oe3_rule_decomp.py --c3` and
  `oe3_lr_diff.py --pair` end with a STOP line and status 1 on a failed control; (3) `oe3_probe.m` makes a C4 failure VOID P2 instead of
  printing `C4 FAIL` beside P2's verdict and the token (spec section 11); (4) no temporary file outside `build/OE3/tmp/` (the probe reads the
  dbase in place; the pin stage's folder is under `tmp/`; byte code via `PYTHONPYCACHEPREFIX=$B/tmp/pycache`); (5) `oe3_walls.sh` refuses
  without C2 (IO), C3, C5 and IO's K3 exchange-rate leg PASS, restores the workspace joint before every exit after the patch, treats
  `PF GATES: ABORTED` and a VOID report as STOP, and reads W1, W2 and the report's verdict in K4; (6) run1 removes the run's earlier evidence
  copies first, so a stale LR report cannot pass under `OE3_FORCE=1`.

<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | repo-head: 43e9d556b | flags:  | written: 2026-12-03, regenerated 2026-12-04 after the build fix round | programme OB (register §1.-1238), WF-1 queue -->
# RUN-1 queue, programme OB: one serial queue, run as six session scripts

The main session runs this queue in order. Only one MATLAB runs at a time, under `caffeinate -ims`, on AC power with the lid open. Judge
every run by its token or by a report newer than the run's start, never by an exit code. When a MATLAB log ends in "Abnormal termination",
read the lines above it before calling the run a crash.

The queue now runs as six zsh scripts, `runs/session_1.sh` to `runs/session_6.sh` (section 7). Each takes at most about three hours. Each
script runs its steps in order under one `caffeinate -ims`. It refuses to start while a MATLAB is running or when the Mac is not on AC power.
It stops at the first missing token with a `STOP:` line, and its last line is `SESSION <N>: DONE` only when every step's token was found.

Read this first:
- **Every row's build verdict is now PASS.** The fix round closed every blocking finding (`evidence/fix_round_result.json`, `final`: BV, BV3,
  OE1, OE2 and OE3 all PASS). **No run is BLOCKED.** What the verifiers left are nits. Section 2 lists them. The session scripts apply the
  stopgap for each nit that touches a run.
- **Provisional decisions (main session, 2026-12-03, the principal's "land under provisional rulings").** Each is built into the rows, and
  this queue now uses them:
  - **OE1 S2d.** OE1-P1 runs with `OE1_WINDOW=report` (B7, F1). It prints `IDENTITY: STEP INSIDE THE WINDOW` and continues.
    - A date of the set inside the launch window makes K10 FIRE. Form (c) is then FOR THE PRINCIPAL and is not adopted provisionally.
    - OE1-W1 still runs on form c, because the principal needs its walls (OE1 RUNLIST W1).
    - OE2 keeps a CONDITIONAL_OE1 OE2.M out of D3, FQ and the provisional W1 set when OE1's verdict is FOR THE PRINCIPAL (`W1_ARGS_M` is only
      printed).
  - **BV K-RKBB.** `K-RKBB <S>: PASS|REDERIVE` both go on. On REDERIVE the 0.0442 literal at `business_inv.m:56` and `rkbb_ship` are
    re-derived from the new companion inside BV's apply scripts. Only `FAIL`, where the re-derived literal itself misses a wall, refuses a set.
  - **BV G-FREE.** A significant phi_g is printed FOR THE PRINCIPAL. The primary row keeps phi_g and rho_g PORTED.
  - **BV system filters.** `SPECTRAL WALL` (radius < 1) is the only automatic wall. A 0.99 or monotone-filter miss is a `FILTER MISS` line,
    not a drop.
  - **BV Check B.** Check B is re-pinned against the new mint after adoption (landing tail, section 6), and that is disclosed.
  - **BV3 base.** The speed reads run on the BV-re-minted base if BV is adopted, else on the record. Both paths are built, and `session_3.sh`
    takes the base as its argument (`bv2 A|B` or `record`).
- **Power.** At the time of writing the Mac was on AC power: `Now drawing from 'AC Power'`, 100 %, charged [stated: `pmset -g batt`,
  2026-12-04]. Every session checks this itself.
- **Evidence folder.** `evidence/` holds only `wf1_result.json` and `fix_round_result.json` [stated: `ls`, 2026-12-04], so no run label has
  been used yet.
- **Record.** The record joint is b7e77fdc54fb [stated: `git hash-object`]. The cached record panel
  `~/AUSPAC_devws/devcache/record_b7e77fdc54fb_R200_M100_R0MCE_all.csv` exists (2026-12-02 23:41) [stated: `ls`]. So BV-R4, OE1_WARM and
  OE3's warm-up are skipped.
- **By hand, once:** `rmdir ~/AUSPAC_bv3_base`. This EMPTY directory was left by BV3's build test on 2026-12-03. Nothing reads it, and the
  build may not write outside the programme folder [stated: `ls -d`, 2026-12-04; BV3 RUNLIST].

## 0 Preamble (hand runs only; every session script does this itself)

```zsh
cd /Users/davidstephan/Documents/AUSPAC
for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)LR_*]} \
         ${(k)parameters[(I)NL5_*]} ${(k)parameters[(I)EXTRA_*]} ${(k)parameters[(I)BV_*]} ${(k)parameters[(I)BV3_*]} ${(k)parameters[(I)OE[123]_*]}; do
  case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) unset $v ;; esac; done
source auspac/aux/auspac_env.sh
PR=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/open_economy_beliefs_2026-12-03; EV=$PR/evidence; WS=$HOME/AUSPAC_devws
BB=$PR/build/BV; B3=$PR/build/BV3/tools; B1=$PR/build/OE1; B2=$PR/build/OE2; BO3=$PR/build/OE3
RD=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
pgrep -f 'MATLAB_R20[2]6a' > /dev/null && echo "STOP: a MATLAB is running"; pgrep -f 'run_dev[.]sh' > /dev/null && echo "STOP: a run_dev.sh is running"
pmset -g batt | head -1                                                                   # must say 'AC Power'
[ "$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12)" = b7e77fdc54fb ] || echo "STOP: the record moved; every null below is void"
```

The variables cleared are the calling shell's model switches and probe variables. A stray `DEV_SET`, `MINI_T`, `AUSPAC_LK`, `AUSPAC_RKBB`,
`BV_EV` or `OE1_WINDOW` would otherwise reach the runs (nits BV-n7(5), OE1-n2, BV3.6).

## 1 The queue

Each run's **file to keep** goes in `evidence/`, unless a full path is given. The minutes come from the rows' RUNLISTs (they are build
estimates unless the RUNLIST says measured). `[cap n]` marks a run that uses one of the six workspace-pilot slots (section 3). The **S**
column gives the session that runs it.

### Stage A: checkcode on every new .m (2 min)

| id | S | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|
| A1 | 1 | the ten new `.m` files in one `checkcode` call (`session_1.sh` A1; the list is BV's `bv_est.m`, `bv_pv.m`; BV3's `bv3_pac_profile.m`; OE1's `oe1_probe.m`, `oe1_identity.m`, `oe1_noshock.m`; OE2's `oe2_trade_probe.m`, `oe2_comp_read.m`; OE3's `oe3_probe.m`, `oe3_spread_probe.m`) | `CHECKCODE DONE bad=0` | `OB_checkcode.log` | 2 | always |

A1 replaces the standalone BV-R0 and OE3-CC. The checkcode calls built into `oe1_queue.sh`, `oe2_queue.sh`, `bv3_p2.sh`, `bv_ws.sh` W2,
`oe1_w1.sh` W1-2 and `oe2_w1.sh` still run inside those scripts. Their minutes are counted there.

### Stage B: data-only estimation probes, cheapest first (24 min)

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| B1 | 1 | BV-R1 | `python3 $BB/tools/bv_static.py > $EV/BV_static.txt 2>&1` | `BV STATIC: PASS`, then `BV STATIC: DONE` | `BV_static.txt`, `BV_record_literals.json` | 1 | always |
| B2 | 1 | BV3-P1 | `python3 $B3/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log > $EV/BV3_P1.txt 2>&1` | `BV3 NATIVES: DONE` | `BV3_P1.txt` | 1 | always (kept in both branches; disclosure 30 cites it) |
| B3 | 1 | BV-R2 | `caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BB/probes'); bv_est" > $EV/BV_est.log 2>&1` | `PROBE BV-P1: DONE` in `BV_est.txt` | `BV_est.txt`, `BV_est.log`, `bv_est_A.json`, `bv_est_B.json`, `bv_est_resid.mat` | 3 | always |
| B4 | 1 | BV-R3a | `for S in A B; do grep -q '"status": "ESTIMATED"' $EV/bv_est_$S.json && python3 $BB/tools/bv_gen_scratch.py $S > $EV/BV_gen_$S.out 2>&1; done` | `K-INS <S>: PASS` and `BV GEN SCRATCH <S>: DONE`, per estimated set | `BV_gen_<S>.out`, `BV_gen_<S>/` | 1 | per set with an ESTIMATED coefficient; must run before B6 |
| B5 | 1 | OE3-P | `caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BO3/tools'); oe3_probe" > $EV/OE3_P.log 2>&1` | `OE3 PROBE: DONE`, then `PROBE OE3-P: DONE` in `OE3_P.txt` | `OE3_P.txt`, `OE3_P.log` | 3 | always (a record-only read, I-2) |
| B6 | 1 | BV-R3 | `caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$BB/probes'); bv_pv" > $EV/BV_pv.log 2>&1`, then `bv_signs.py predict` per set | `PROBE BV-P2: DONE` and `K-PV: PASS` in `BV_companion.txt`; verdicts `K-RKBB <S>: PASS\|REDERIVE\|FAIL`, `SPECTRAL WALL <S>: PASS\|FAIL` | `BV_companion.txt`, `BV_pv.log`, `BV_literals_{PORTED,A,B,PLANT_A1}.json`, `BV_predict_<S>.txt` | 5 | always |
| B7 | 1 | OE1-P1 | `( cd auspac/blocks && env OE1_WINDOW=report caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B1'); oe1_probe" > $EV/OE1_P1.log 2>&1 )` | last line `OE1 PROBE: DONE form=<c\|b2\|none> verdict=... dateA=... pairA=... dateB=... pairB=... pairB2=... k10=... inwin=...` in `OE1_probe.txt`, with `model-sha1: b7e77fdc54fb` and `; OE1_WINDOW=report` | `OE1_probe.txt`, `OE1_P1.log` | 6 | always |
| B8 | 1 | OE2-P1 | the workspace sync (three rsyncs, as `oe2_queue.sh`), then `( cd $WS/auspac/blocks && env AUSPAC_ROOT=$WS caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$B2/probes'); oe2_trade_probe" > $EV/OE2_P1.log 2>&1 )`; `python3 $B2/tools/oe2_theta.py --estimates $EV/OE2_P1_estimates.txt > $EV/OE2_theta.txt 2>&1`; `python3 $B2/tools/oe2_devset.py > $EV/OE2_devset.log 2>&1` | last line `OE2 PROBE: DONE` of `OE2_P1_estimates.txt`, which also carries `# model_facts --check (status 0): model_facts: FRESH mod_sha1=b7e77fdc54fb`; `OE2 THETA: DONE`; `OE2 DEVSET: DONE` | `OE2_P1.log`, `OE2_P1_estimates.txt`, `OE2_theta.txt`, `OE2_devset.{txt,env,log}` | 4 | after B7 (OE2-P1 reads OE1's date and pair) |

Notes on stage B:
- **B7 and B8 run once in the programme.** `oe1_queue.sh` reads B7 through `OE1_REUSE_P1=1`, which is switch Q-a, now built. It accepts the
  file only if it is newer than `oe1_probe.m`, was written on the record and was run under `OE1_WINDOW=report`. `oe2_queue.sh` reads B8 through
  `OE2_REUSE_P1=1`, which is switch Q-b. It accepts the file only if it is newer than `OE1_probe.txt` and carries the FRESH line. If OE1-P1 is
  ever re-run, OE2-P1, D2 and W1 are void (I-6).
- **Read B3** in the order RUNLIST BV R2 gives: PROVENANCE (the `CIRCULAR` guard of the former BV.7 is now built), SC1, the plants, SC2, E1,
  the ARMS and IS arms (a significant G-FREE phi_g is FOR THE PRINCIPAL), SC3, then the ADOPTION SETS. If set A has no ESTIMATED coefficient,
  row BV is NOT ADOPTED. Then B4 for A, D2, D3 and D4 are skipped by rule, and BV3 takes the record base.
- **Read B6.** A K-PV FAIL prints `PROBE BV-P2: STOP` with no DONE, and row BV stops. A `K-RKBB <S>: FAIL` or `SPECTRAL WALL <S>: FAIL` keeps
  that set out of its workspace read. A `FILTER MISS` line is read FOR THE PRINCIPAL. If a set flips `AU_PV_I`'s `AU_BS_G_GAP` loading
  negative, `session_1.sh` prints a NOTE: the pilot may then abort at ROW MC5 on the `(-x)*` print form (nit BV-n6).
- **BV3-P2 is not in this stage.** It is an estimation probe, but its numbers depend on the base (BV3_SPEC 5.5), so it runs in stage E.

### Stage C: the standalone null (8 min)

| id | S | serves | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| C1 | — | BV-R4 | SKIPPED: the record cache exists (header). `bv_ws.sh` W0 stops without it | — | — | 0 | only if the cache is gone |
| C2 | 1 | OE3-N, the reference for OE3-A, IO, C and S | `caffeinate -ims zsh $BO3/tools/oe3_dev.sh N > $EV/oe3_dev_N.log 2>&1` | `N DONE:` and `OE3 DEV: DONE (N)` | `OE3_N.out`, `OE3_N_panel.csv`, `OE3_N_paths.txt`, `OE3_N_lr_report.txt`, `OE3_N_joint.txt`, `oe3_dev_N.log` | 8 | always (+16 for the warm-up if the cache is gone) |

Some nulls run inside a row's script, at that row's position:
- **OE1-T0** (MCE, 18 arms, paths, no edit) and **OE1-T2null** (R0 at Q400, 18 arms) are the first runs of `oe1_queue.sh` in F1.
  - With `OE2_NULL_FROM_OE1=1` they are also row OE2's D0 and Q4N.
  - `oe2_queue.sh` checks each one before it uses it: the DONE token, the record hash in its START line, `(0 line(s) changed)`, no `DEV_SET`
    line, the record panel, and `LRCHECK PASS` (the stamp, `T=200` or `T=400`, the 18 arms and a SUMMARY line).
- **BV3-D0** (the null and plant sweep) is a record-base control. It runs in stage E's record branch only.

### Stage D: row BV's workspace read (71.5 min; D5 +69)

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| D1 | 1 | BV-R5, the planted control and the gate before R6 | `DEV_PATCH=$BB/patches/bv_planted_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_plant > $EV/BV_plant.out 2>&1`; copy `$WS/auspac/probes/class_table_r0_screen.txt` to `$EV/BV_plant_ct_r0.txt` (only if it was rewritten after the step's start); `python3 $BB/tools/bv_signs.py i10y $EV/BV_plant_ct_r0.txt $EV/BV_literals_PLANT_A1.json auspac/probes/class_table_report.txt > $EV/BV_plant_i10y.txt 2>&1` | `DEV BV_plant: DONE` with no `did not finish`; `PLANT I10Y: PASS\|FAIL` | `BV_plant.out`, `BV_plant_ct_r0.txt`, `BV_plant_i10y.txt` | 2.5 | always (also when set A is not estimated: RUNLIST R2) |
| D2 | 1 | BV-R6, set A's literals on the old minted h | `DEV_MCE=1 BV_SET=A DEV_PATHS=$EV/BV_A_lit_paths.txt DEV_PATCH=$BB/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_A_lit > $EV/BV_A_lit.out 2>&1` (the old paths file is moved aside first) | `DEV BV_A_lit: DONE`; `record dev panel CACHED`; no `did not finish` | `BV_A_lit.out`, `BV_A_lit_paths.txt` | 4 | **set A's rule**: an ESTIMATED coefficient, `K-INS A: PASS`, `K-PV: PASS`, `K-RKBB A: PASS\|REDERIVE`, `SPECTRAL WALL A: PASS`, and `PLANT I10Y: PASS` |
| D3 | 1 | BV-R7 `[cap 1]` | `caffeinate -ims zsh $BB/tools/bv_ws.sh A ws > $EV/BV_A_ws.out 2>&1` | `BV WS A ws: DONE` (any `BV WS A ws: STOP -- <line>` is the failing clause); `session_1.sh` also prints `K-LAUNCH A: PASS\|FAIL` from `WALL W1` | every `BV_A_*` file RUNLIST R7 lists, especially `BV_A_ws_pilot.log` (`_pilot2.log` and `_pin_recut.txt` after an RV104 re-cut), `BV_A_ws_joint.sha`, `BV_A_rc.txt`, `BV_A_param_diff.txt`, `BV_A_panel.csv`, `BV_A_paths.txt`, `BV_A_pf_gates.txt`, `BV_A_lr_R0_report.txt`, `BV_A_q400_R0_report.txt`, `BV_A_lr_diff.txt`, `BV_A_q400_diff.txt` | 45 | set A's rule, after D2 |
| D4 | 1 | BV-R7b | `caffeinate -ims zsh $BB/tools/bv_ws.sh A hy > $EV/BV_A_hy.out 2>&1`, **straight after D3** (the script and the session both check the workspace joint against `BV_A_ws_joint.sha`) | `BV WS A hy: DONE`; also `^CLASS TABLE PROBE (` in `BV_A_class_table.txt` and `^CLASS DIFF3: [0-9]` in `BV_A_diff3.txt` (nit BV-n3); the verdict is `SIGN LEGS: PASS` (`K-HY: FAIL` otherwise) | `BV_A_classtab.log`, `BV_A_class_table.txt`, `BV_A_scoreboard.txt`, `BV_A_signs.txt`, `BV_A_diff3.txt` | 20 | after D3 |
| D5 | 2 | BV-R6 for B (`BV_B_lit`, 4), BV-R8 `[cap 2]` (45), BV-R8b (20) | `session_2.sh "<the clause set A failed>"`: `DEV_MCE=1 BV_SET=B DEV_PATHS=$EV/BV_B_lit_paths.txt DEV_PATCH=$BB/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_B_lit`; `caffeinate -ims zsh $BB/tools/bv_ws.sh B ws > $EV/BV_B_ws.out 2>&1`; then `... B hy > $EV/BV_B_hy.out 2>&1` straight after | `DEV BV_B_lit: DONE`; `BV WS B ws: DONE`; `BV WS B hy: DONE` (with the two nit checks of D4) | `BV_B_*` (as for A) | 69 | only if set A failed a clause other than K-PV or K-INS (the reader's line-by-line read), and set B's rule holds (the same as A's; `K-RKBB B: PASS\|REDERIVE`) |

Read D3 line by line:
- the pilot gate and `BV_A_pilot_rows.txt` (rows 2.2, MC5 and UIP; MC14 and MC15 must not abort);
- Check RC;
- K-ZERO, K-GN and K-LIT. A moved growth-neutrality scalar that is TRACED to its host's re-estimate is reported, and only an UNTRACED move
  fails. On REDERIVE, K-LIT checks the shipped literal;
- Check B and the re-pin dry run (both reports);
- `BV_A_param_diff.txt` and `BV_A_panel_diff.txt`;
- WALL W1, W2 and W3e in `BV_A_pf_gates.txt` itself, not through D5. The R492 floor is inside the W3e verdict [stated: `pf_gates_auspac.m:29`,
  `:752`];
- the 18 R0 arms at Q200 against RDRL1, and at Q400.

Of the workspace scoreboard (D4), only D1, D2 and D3 are this set's own measurement. Its other inputs are synced from the record (nit BV-n4).

**The base decision for row BV3 (made after stage D, before WF-2).** `session_1.sh` (and `session_2.sh` for set B) writes
`evidence/OB_bv_base_check_<S>.txt`. It holds every mechanical condition below and ends `BV BASE CHECK <S>: ELIGIBLE` or `NOT ELIGIBLE --
<items>`. BV3 takes the **BV2 base** on set S only if the set is ELIGIBLE and the reader's line-by-line read of D3/D4 (or D5) does not
reject it. Otherwise it takes the **record base**.
- B3 has ESTIMATED coefficients. B4 reads `K-INS <S>: PASS`.
- B6 reads K-PV PASS, `K-RKBB <S>: PASS|REDERIVE` and `SPECTRAL WALL <S>: PASS`. D1 reads `PLANT I10Y: PASS`.
- D3 (D5) ends `BV WS <S> ws: DONE`, with `CHECK RC: PASS` and WALL W1, W2 and W3e true.
- No R0 row newly not passing at Q200 or Q400 against RDRL1. This is computed with `lr_diff.py`'s own convention: anything but PASS, REPORT or
  ABSENT is not passing.
- D4 (D5) ends `BV WS <S> hy: DONE`, its class table is complete, `CLASS DIFF3` is measured, `SIGN LEGS: PASS` and the scoreboard reads
  `D1: PASS`.

`session_3.sh bv2 <S>` refuses a set that is not ELIGIBLE. `session_3.sh record` asks for `OB_BASE_NOTE='<why>'` when a set is ELIGIBLE, so
an override of the mechanical rule is written down. The choice is kept in `evidence/OB_bv3_base.txt`. If WF-2 later rules BV NOT ADOPTED,
every BV3 number on the BV2 base is void (BV3_SPEC 5.5), and BV3 must be re-read on the record base before LAND. The converse also holds
(interaction I-1). A second base needs new labels.

### Stage E: row BV3's reads on the base the BV read leaves (session 3, then session 6)

The rows come from BV3 RUNLIST "Rows for the QUEUE (fix round 2)". The old `export BVCMD=...` block and the hand N2 line are gone.
`bv3_ws_read.sh` applies BV through `bv3_bv_base.sh` by default, which is W2's sequence with the five `.inc` comparisons and K-INS. B0
asserts N2 against `BV_<S>_ws_joint.sha` itself, and an RV104 abort is re-cut once inside B0 and every BV-base read. Nothing writes to
`~/AUSPAC_bv3_p2` or `~/AUSPAC_bv3_base` any more; P2b runs in place in `~/AUSPAC_devws`.

**E, BV2 branch (`session_3.sh bv2 <S>`; up to 136 min in session 3).** Run it straight after session 1 (set A) or session 2 (set B).

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| E1 | 3 | BV3-P2b + P1b | first `[ "$(git hash-object $WS/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_<S>_ws_joint.sha)" ]`; then `BV3_P2_SRC=$WS BV3_P2_TAG=_bv2 caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2_bv2.log 2>&1`; then `python3 $B3/bv3_natives.py --root $WS --pilot-log $EV/BV_<S>_ws_pilot.log --p2 $EV --tag _bv2 > $EV/BV3_P1P2_bv2.txt 2>&1` (`BV_<S>_ws_pilot2.log` if R7/R8 re-cut the pin) | `BV3 PROFILE (<host>): DONE` ×6 and `BV3 P2: DONE (6 hosts ...)` in `bv3_p2_bv2.log`; `BV3 CANDIDATES: DONE` in `BV3_candidates_bv2.txt`, newer than the P2 log (nit BV3-n3b) | `bv3_p2_bv2.log`, `BV3_P2_bv2_<host>.{txt,log}`, `BV3_P2_bv2_<host>_H.mat`, `BV3_P2_bv2_checkcode.log`, `BV3_P1P2_bv2.txt`, `BV3_candidates_bv2.txt` | 41 | BV2 base, set S ELIGIBLE |
| E2 | 3 (or 6) | BV3-B0 `[cap 4]` | `BV3_BASE=bv2 BV3_BV_SET=<S> BV3_N2=0 caffeinate -ims zsh $B3/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1` | `BV3 WS READ (B0): DONE`; `N2 B0's pilot returns BV's R7/R8 joint ...: PASS` in `BV3_B0_n2.txt` | `bv3_B0.log`, `BV3_B0_*`, `BV3_base_{panel.csv,paths.txt,pf_gates.txt,lr_R0_report.txt,q400_R0_report.txt,joint_hash.txt}`, `$PR/build/BV3/tmp/base/consumption_joint_bv_base.mod.keep` | 50 | in session 3 when W1 is OWED; otherwise in session 6, before the first OWED BV-base read the cap admits |
| E3 | 3 | BV3-W1 business investment `[cap 5]` | `BV3_BASE=bv2 BV3_BV_SET=<S> caffeinate -ims zsh $B3/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1` | `BV3 WS READ (W1): DONE`; `BV3 DIGEST (W1): DONE` in `BV3_W1_digest.txt`; `^DEV PANEL DIFF:` in `BV3_W1_panel_diff.txt` (nit BV3-n3c) | `bv3_W1.log`, `BV3_W1_*` | 45 | `CANDIDATE \| binv \| W1 \| OWED` |
| E4… | 6 | further OWED reads in the BV2 cap order: W2 pq, W5 (joint), W3 cons, W6 ih, W4K hours_k, W4 hours_set | `BV3_BASE=bv2 BV3_BV_SET=<S> caffeinate -ims zsh $B3/bv3_ws_read.sh <label> <edit...> > $EV/bv3_<label>.log 2>&1` | `BV3 WS READ (<label>): DONE`; `BV3 DIGEST (<label>): DONE` | `bv3_<label>.log`, `BV3_<label>_*` | 45 each | OWED, and the cap admits it (section 3) |

**E, record branch (`session_3.sh record`; up to 107 min in session 3).**

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| E1r | 3 | BV3-D0 | `caffeinate -ims zsh $B3/bv3_d0.sh > $EV/bv3_d0.log 2>&1` | `DEV BV3D0: DONE` in `BV3_D0.out`; `BV3 D0: DONE` in `bv3_d0.log`, printed only when the null does not fire, PL1b fires and no reader stopped | `bv3_d0.log`, `BV3_D0.out`, `BV3_D0_{PL1,null,PL1b}.txt`, `BV3_D0_paths.txt` | 12 | record base |
| E2r | 3 | BV3-P2 (record) | `caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2.log 2>&1`, then `python3 $B3/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log --p2 $EV > $EV/BV3_P1P2.txt 2>&1` | `BV3 P2: DONE (6 hosts ...)`; `BV3 CANDIDATES: DONE` in `BV3_candidates.txt`, newer than the P2 log | `bv3_p2.log`, `BV3_P2_<host>.{txt,log}`, `BV3_P2_<host>_H.mat`, `BV3_P2_checkcode.log`, `BV3_P1P2.txt`, `BV3_candidates.txt` | 40 | record base |
| E3r | 3 | BV3-W1 business investment `[cap]` | `BV3_N2=1 caffeinate -ims zsh $B3/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1` (N2 goes in the first read of the record base) | `BV3 WS READ (W1): DONE`; `BV3 DIGEST (W1): DONE`; `: PASS` in `BV3_W1_n2.txt`; `BV3 D0: DONE` required first (nit BV3-n3a) | `bv3_W1.log`, `BV3_W1_*` incl. `BV3_W1_n2.txt` | 55 | `CANDIDATE \| binv \| W1 \| OWED` |
| E4r… | 6 | further OWED reads in the record cap order: W5, W3, W6, W4K, W4, then W2 as the W3e positive control | `caffeinate -ims zsh $B3/bv3_ws_read.sh <label> <edit...>` (`BV3_N2=1` on the first record read if W1 did not run) | `BV3 WS READ (<label>): DONE` | `BV3_<label>_*` | 45 each (55 with N2) | OWED, and the cap admits it |

Dropped in the record branch: BV3-B0, P1b and P2b. They are BV2-base only.

Read every W-read's `BV3_<label>_digest.txt` clause by clause (BV3 RUNLIST). The reads do not recalibrate (BV3.7b, still open). Read K7's
level gaps and the W3e rows beside the digest's `CALIBRATION` block. The differenced reads are unaffected. An MC14 ratio outside (0.4, 1) is
FOR THE PRINCIPAL, and the edit scripts refuse it (BV3.3). If a P2 host STOPs on C-V, check the `(n failed)` count on its stage-1 line before
calling the tool broken (nit BV3-n4). Read C-L for consumption (nit BV3-n5).

### Stage F: row OE1 (64 min at Tier D in session 4, plus 55 for W1 in session 5)

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| F1 | 4 | OE1 queue: CC, P1 REUSED, T0, T1a, T1b (skipped when pair B = pair A), T1c, T1d, T2null, T2a, T2b, the lr diffs, the asserts, K7 | `OE1_WINDOW=report OE1_REUSE_P1=1 caffeinate -ims zsh $B1/oe1_queue.sh > $EV/OE1_queue.out 2>&1` | `OE1 QUEUE END` (not `OE1 QUEUE NO END: <items>`) in `OE1_queue.out`; inside it: `P1 REUSED`, `DEV OE1_<run>: DONE` per run, T0's `record dev panel CACHED` and `DEV PANEL DIFF: 0 sign, 0 move`, `OE1 ASSERTS: ALL PASS`, `K7 <run>: PASS\|KILL\|VOID`, `CONTROL RVT6 ... -> PASS` | `OE1_queue.{out,log}`, `OE1_checkcode.log`, `OE1_T*.out`, `OE1_T*_{paths.txt,panel.csv,lr_report.txt,lr_mini.log,mini.log,lr_diff.txt}`, `OE1_T2null_vs_record_q400.txt`, `OE1_asserts.txt`, `OE1_K7.{txt,out}` | 64 | always (needs B7) |
| F2 | 5 | OE1-W1 with N1 inside `[cap 3]` | `caffeinate -ims zsh $B1/oe1_w1.sh > $EV/OE1_W1.out 2>&1` (the form comes from B7's token) | `OE1 W1 END` (not `OE1 W1 NO END`) in `OE1_W1.out`; inside it: `OE1c APPLIED`, `CHECKCODE DONE bad=0`, no `PILOT: ABORTED`, `PILOT step 8: gates`, `PILOT GATE: ALL PASS` in a gate report newer than the pilot's start, `OE1c POST: PASS`, `OE1 IDENTITY: PASS ...`, `CHECK RC: PASS`, `OE1 NOSHOCK: DONE` ×2, `OE1 K5: ...`, the three WALL lines | `OE1_W1.{out,log}`, `OE1_W1_*` (identity_record, apply, blocks_diff, checkcode, pilot, imports_block_report, joint_diff, joint_other_params, post, identity, recal, rc, panel, paths, panel_diff, K7_report, pf_gates), `OE1_N1_{record,candidate}.txt`, `OE1_K5.txt` | 55 | B7's token says `form=c` or `form=b2`. Form c runs even when K10 fires: the principal needs its walls, and (c) is then FOR THE PRINCIPAL, not adopted provisionally |

The OE1.3 stale-gate finding is fixed: W1-3 deletes both tracked reports and requires them newer than the pilot's mark. **Read with OE1.4**:
a K8 identity FAIL with `fail=ii` alone may be pilot non-determinism. Read `OE1_W1_joint_other_params.txt` and the per-row diffs before
calling it a build error. The memo must record rule B on the search boundary (2023Q2), the two in-window dates, and that T1b's pair is rule B's
(0.2297, 0.1369), not the spec's (OE1 RUNLIST).

### Stage G: row OE2 (24 to 44 min at Tier D in session 4, plus 35 for W1)

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| G1 | 4 | OE2 queue: C0, P1 REUSED, theta, devset, P2, D0 and Q4N from OE1, D1, D2 (D2A and D2B when conditional), FQ, D3, Q4D3, Q4D2 | `OE2_REUSE_P1=1 OE2_NULL_FROM_OE1=1 caffeinate -ims zsh $B2/tools/oe2_queue.sh > $EV/OE2_queue.out 2>&1` | `OE2 QUEUE: DONE` as the last line of `OE2_queue.out` (not `OE2 QUEUE: INCOMPLETE -- ...` or `OE2 QUEUE STOP: ...`); inside it: `D0 FROM OE1-T0: LRCHECK PASS`, `Q4N FROM OE1-T2null: LRCHECK PASS`, `OE2 COMP: DONE`, `OE2 D1 CONTROL: PASS`, `<L>: LRCHECK PASS` per read, `EXTRA ARMS PROBE: DONE` ×3 | `OE2_queue.{out,log}`, `OE2_checkcode.log`, `OE2_P2.log`, `OE2_P2_comp.txt`, `OE2D1.out`, `OE2_D1_control.txt`, `OE2D2*.out`, `OE2D2*_{paths,lr_report,lr_diff}.txt`, `OE2_FQ_w*.{txt,log}`, `OE2_FQ_weight.txt`, `OE2D3.out`, `OE2D3_{paths,lr_report,lr_diff}.txt`, `OE2Q4*.out`, `OE2Q4*_{lr_report,lr_diff}.txt`, `OE2D0_lr_report.txt`, `OE2Q4N_lr_report.txt` | 24 unconditional, up to 44 with D2 | after F1 (T0 and T2null are its nulls) |
| G1-W1 | 4 | OE2-W1 run BY THE QUEUE `[cap 6]` | inside G1, automatically | `OE2 W1 OE2W1: DONE` in `OE2W1_w1.log` | as G2 | +35 | only when the W1 set holds OE2.P alone (`W1_HAS_P=1`, `D2MODE=NONE`; OE2.P has no Tier D read) |
| G2 | 5 | OE2-W1 `[cap 6]` | `( source $EV/OE2_devset.env; caffeinate -ims zsh $B2/tools/oe2_w1.sh OE2W1 "$W1_ARGS" "${W1_FQSET:-}" "$W1_THETA" ) > $EV/OE2W1.out 2>&1` | `OE2 W1 OE2W1: DONE` as the last line of `OE2W1_w1.log` (truncated at each start; `INCOMPLETE -- n gap(s)` otherwise, and a failed Check RC is a gap); inside it: `APPLY OE2: DONE`, `CHECKCODE DONE bad=0`, no `PILOT: ABORTED`, `PILOT GATE: ALL PASS` newer than the pilot's stamp, `CHECK RC: PASS`, `DEV PANEL: DONE`, the three WALL lines in a report this run wrote; form c also `OE1c APPLIED` and `OE1c POST: PASS` | `OE2W1.out`, `OE2W1_w1.log` and every `OE2W1_*` file RUNLIST W1 lists | 35 (+9 when the set holds OE2.T) | `OB_OE2_W1=run`, the reader's decision after D2, D3 and Q4 (a set that passed them, or one holding OE2.P); not when G1-W1 already ran it |
| G3 | 6 | OE2-W1NP, the attribution repeat without OE2.P `[cap]` | as G2 with `OE2W1NP "$W1_ARGS_NOP" "${W1_FQSET_NOP:-}" "$W1_THETA_NOP"` | `OE2 W1 OE2W1NP: DONE` | `OE2W1NP_*` | 35 | `OB_OE2_W1NP=run` and a free cap slot after everything else |

The OE2.1 (conditional W1 losing OE1's edit), OE2.2 (theta KeyError) and OE2.3 (stale artefacts, live gate report) findings are fixed:
`oe2_w1.sh` re-applies OE1's (c) edit itself, theta prints `SET <x> VOID` and goes on, and every step deletes its outputs and stamp-checks its
reports. **`W1_ARGS_M`** (W1 with OE2.M, FOR THE PRINCIPAL when OE1's form (c) is) is printed by the queue and is **not scheduled**. It would
need a cap slot after OE1-W1, and that is the principal's call.

### Stage H: row OE3 (31 min at Tier D in session 4, plus 25 for OE3-W in session 5)

Each step is called explicitly (`oe3_dev.sh <step>`). The no-argument entry works since the fix round, but the queue does not use it. N
already ran in C2.

| id | S | row run | command | token | keep | min | runs when |
|---|---|---|---|---|---|---|---|
| H1 | 4 | OE3-A | `caffeinate -ims zsh $BO3/tools/oe3_dev.sh A > $EV/oe3_dev_A.log 2>&1` | `A DONE:`, `OE3 DEV: DONE (A)` | `OE3_A.*`, `oe3_dev_A.log` | 8 | always |
| H2 | 4 | OE3-IO | the same with `IO` | `IO DONE:`, `OE3 DEV: DONE (IO)` | `OE3_IO.*`, `oe3_dev_IO.log` | 8 | always |
| H3 | 4 | OE3-C | the same with `C` | `C DONE:`, `OE3 DEV: DONE (C)` | `OE3_C.*`, `oe3_dev_C.log` | 8 | always |
| H4 | 4 | OE3-S, the spread probe (R0) | the same with `S` | `OE3 DEV: DONE (S)`; in each `OE3_S_<id>.txt` `OE3-S C2 (<id>): PASS` and `PROBE OE3-S-<id>: DONE` (C2 is a control: a FAIL stops S, with no DONE) | `OE3_S_{N,IO,C}.{txt,log}`, `OE3_S_N_noshock.mat`, `oe3_dev_S.log` | 6 | always |
| H5 | 4 | X, the comparisons; OE3-R runs inside it | the same with `X` | `OE3 DEV: DONE (X)` (only after C3 and C5 PASS), `OE3-X: DONE` in `OE3_X_controls.txt`, `OE3 RULE DECOMP (N): DONE` in `OE3_R.txt` | `OE3_{A,IO,C}_vsN_{panel,lr}_diff.txt`, `OE3_C5_*`, `OE3_R.txt`, `OE3_R_A.txt`, `OE3_{N,IO,C}_signlegs.txt`, `OE3_X_controls.txt` | 1 | always |
| H6 | 5 | OE3-W, IO's forward walls (no pilot; outside the cap) | `OE3_K3=PASS caffeinate -ims zsh $BO3/tools/oe3_walls.sh > $EV/oe3_walls.log 2>&1` | `OE3-W: DONE` and `OE3-W K4: PASS\|KILL` (`INCOMPLETE`, `VOID` or `PF GATES: ABORTED` are followed by `OE3-W: STOP`) | `oe3_walls.log`, `OE3_IO_pf_gates.txt`, `OE3_IO_pfg.log` | 25 | `OB_OE3_K3=PASS` (the adjudicated D3-class sign read of IO), `; K1 PASS; K2 PASS` in `OE3_IO_vsN_lr_diff.txt` and `OE3-X K3 exchange-rate leg (IO): PASS`. The script also refuses without C2 (IO), C3 and C5 |
| H7 | 4 | a MATLAB-free cross-read of the nulls | `python3 auspac/aux/dev_panel_diff.py $EV/OE1_T0_panel.csv $EV/OE3_N_panel.csv > $EV/OB_null_T0_vs_OE3N.txt 2>&1` | the last line `DEV PANEL DIFF: <n> sign, <m> move, ...`: expect 0 sign and about 0 move | `OB_null_T0_vs_OE3N.txt` | 0 | after F1 and C2. It compares the null patch with a null, not with the record. That makes it a stronger C1 than OE3-N against the record, given the 0.005 noise of a Tier D null (memory 11-17) |

An IO pass at H6 is FOR THE PRINCIPAL, never a provisional landing (OE3_SPEC K5). A missing `AU_PQ_NM` row now reads ABSENT, then
INCOMPLETE, then STOP, never KILL (the old OE3.2(a) is fixed). If X STOPs on `C3 FAIL`, read the differing rows' sizes in
`OE3_A_vsN_lr_diff.txt` and `OE3_R_A.txt` first. C3 compares long-run rows by printed string and counts peak-quarter flags, so it can stop
falsely, but it can never pass falsely (nit OE3-n1).

### Stage I: leftovers within the cap (session 6)

`session_6.sh` runs BV3's remaining OWED reads in section 3's cap order, on the base in `evidence/OB_bv3_base.txt`, after `SESSION 5: DONE`.
By then OE2-W1's slot is known. On the BV2 base it runs B0 first if B0 has not run. Each read takes 45 minutes (55 with N2, plus 50 for B0).
The options are:
- `OB_W5_EDITS="binv pq"`: W5, only when two or more hosts survived alone (the reader's call);
- `OB_SKIP_READS`: reads the reader drops;
- `OB_OE2_W1NP=run`: G3.

A read whose pilot log already exists is checked and not re-run. A read that would end past `OB_BUDGET` (default 180 min) is DEFERRED, and so
is every read after it in the order. The session then ends `SESSION 6: NOT DONE -- deferred ...`; run it again.

### Totals

| session | stages | expected min | longest min |
|---|---|---|---|
| 1 | A, B, C, D1-D4 | 105.5 (36.5 when set A is not estimated) | 105.5 |
| 2 | D5 (only if set A failed a clause and B is admitted) | 0 | 69 |
| 3 | E (BV2: E1 41, B0 50, W1 45 / record: D0 12, P2 40, W1 55) | 107 to 136 | 136 |
| 4 | F1, G1, H1-H5, H7 | 119 to 139 | 174 (the OE2 queue runs W1 itself) |
| 5 | F2, G2, H6 | 0 to 115 | 124 (OE2.T in the W1 set) |
| 6 | I: BV3 W-reads within the cap, B0 if needed, G3 | 0 to 45 | 180 (budget) |

- **The longest path within the cap.** The BV2 base; R7 passes; OE1 form c with T1b run; OE2 with a conditional D2 and W1 owed; IO alive for
  H6. That gives 105.5 + 136 + 139 + 124 + 45 (BV3-W2 in the sixth slot) = **549.5 min, about 9.2 h of serial MATLAB in five sessions**. If
  D5 triggers, add session 2 (69 min); R8 then takes slot 2 and BV3-W2 is dropped.
- **The shortest path.** Set A has no ESTIMATED coefficient; record base; no workspace read is owed anywhere. Session 1 is 36.5 (A, B, C2, D1),
  session 3 is 52 (D0, P2) and session 4 is 119 (F1 64, G1 24, H 31) = **207.5 min, about 3.5 h**.
- No overnight authorisation is on record for this programme. Each session checks the power at its start.

## 2 Build verdicts and the nits that remain

All five rows are PASS (`evidence/fix_round_result.json`, `final`). The fix rounds fixed BV 14, BV3 9 + 10, OE1 8 + 5, OE2 9 + 9 and OE3 5 + 11
findings; the rejected ones are recorded there. Every finding of the earlier queue (BV.1 to BV.8, BV3.1 to BV3.7, OE1.1 to OE1.5, OE2.1 to OE2.4,
OE3.1 and OE3.2) is closed as a block. Three stay open as reads, not blocks: BV3.7b (the reads do not recalibrate), BV3.3 (an MC14 ratio
outside (0.4, 1) is FOR THE PRINCIPAL and refused by the edit scripts) and OE1.4 (K8 leg (ii) assumes a bit-identical pilot). OE3.2(b) and
(d) were rejected as needing no change. The nits below are the final verifiers'. None blocks a run. "Covered" means a session script applies
the stopgap.

| ID | nit (verifier's words, shortened) | runs touched | handling |
|---|---|---|---|
| BV-n1 | R2 and R3 read DONE tokens from reports they do not delete first; stale `BV_gen_<S>/` and `BV_literals_*.json` survive a re-run | B3, B4, B6 (re-runs only) | **covered**: each step moves its old outputs to `evidence/superseded/` first; each report must also be newer than the step's start |
| BV-n2 | R6's paths file can hold two panels (`dev_panel` appends) | D2, D5 | **covered**: the old paths file is moved aside first |
| BV-n3 | `bv_ws.sh hy` can print DONE on a partial class table; `CLASS DIFF3: NOT MEASURED` passes its check | D4, D5 | **covered**: the session requires `^CLASS TABLE PROBE (` and `^CLASS DIFF3: [0-9]` |
| BV-n4 | K-LAUNCH (W1 FALSE) and the other K-HY legs have no token; the workspace scoreboard reads record-synced artefacts | D3, D4, D5 | **covered**: the session prints `K-LAUNCH <S>: PASS\|FAIL`, and the base check reads W1, W2, W3e and the scoreboard's D1; only D1 to D3 of the scoreboard are the set's own |
| BV-n5 | QUEUE.md had not caught up with K-RKBB REDERIVE or with the fixer | the queue | **fixed here** |
| BV-n6 | a negative leading `AU_PV_I` term has an unpredicted print form; the pilot would abort at ROW MC5 (a named STOP) | D3, D5 | read: B6 prints a NOTE when a set flips `AU_BS_G_GAP` negative |
| BV-n7 | (1) `au_rkb_wcash` typed 0.25 (correct today); (2) the window's lower edge is 0.15215, not 0.1521 (label only); (3) the apply scripts default `--root` to the live tree; (4) a STOP in `bv_checkb_repin.py --write` leaves the live pin rewritten; (5) `AUSPAC_RKBB`, `AUSPAC_RKBR`, `AUSPAC_BC_EST`, `BV_EV` are not unset; (6) the RUNLIST preamble's pgrep only echoes | (3) LAND; (4) the landing tail; (5) every BV run | (1), (2) read; (3) every call in the queue passes `--root` (through `bv_ws.sh` and `bv3_bv_base.sh`); (4) section 6; (5) **covered** by the sessions' clearing; (6) **covered**: the sessions exit |
| BV3-n1 | QUEUE.md stage E predated both fix rounds (`$BVCMD`, `~/AUSPAC_bv3_base`, "B0 aborts at RV104") | stage E | **fixed here** (RUNLIST rows of fix round 2) |
| BV3-n2 | `bv3_bv_base.sh` takes `BV_<S>_ws_joint.sha` as proof R7 passed; the file is written straight after the pilot | E1, E2, E4 | **covered**: sessions 3 and 6 require `BV WS <S> ws: DONE`, `BV WS <S> hy: DONE` and `BV BASE CHECK <S>: ELIGIBLE` |
| BV3-n3 | (a) a record read checks D0's paths file, not D0's token; (b) the candidates file is not checked against P2; (c) the panel diff's summary is not checked | E3r, E4r; E2, E3, E4 | **covered**: `BV3 D0: DONE` is required; the candidates file must carry its token and be newer than the P2 log that says `BV3 P2: DONE`; `^DEV PANEL DIFF:` is required after each read |
| BV3-n4 | one host's P2 STOP blocks the whole candidate rule (C-V reads the grid ends) | E1, E2r | read: check the `(n failed)` count before calling the tool broken |
| BV3-n5 | the consumption form K profile holds ROW CO2's `au_cyx_*` at their 0.12 values (zero on history) | E1, E2r | read C-L for consumption |
| BV3-n6 (BV3.7b) | the W-reads and B0 do not recalibrate | every BV3 W-read, B0 | read the digest's CALIBRATION block beside K7 and W3e |
| OE1-n1 | QUEUE.md carried `OE1_WINDOW=<the decision>` and stale OE1.1 and OE1.3 notes | B7, F1 | **fixed here** (`OE1_WINDOW=report`) |
| OE1-n2 | `oe1_queue.sh` does not unset stray Tier D variables | F1 | **covered** by the sessions' clearing |
| OE1-n3 | a few derived files are overwritten only on success | F1, F2 | none needed: each failure ends `NO END` |
| OE1-n4 | `run_dev.sh` phase 1 never deletes the R0 class-table screen (not OE1's) | D1 (it reads the screen) | **covered**: D1 copies the screen only if it was rewritten after the step's start |
| OE2-n1 | without the cache, a standalone D0's paths file holds two panels | G1 standalone | none needed: the cache exists and Q-b takes D0 from OE1-T0 |
| OE2-n2 | with OE2.M out, a lone OE2.P can reach D3 at Tier D | G1 | read: disclose it from `OE2_devset.txt` |
| OE2-n3 | `OE2_queue.log` is appended, never truncated | G1 | **covered**: the session reads `OE2_queue.out`, which each run rewrites |
| OE2-n4 | `oe2_w1.sh` step 0 runs FQ before syncing `data/` and `archive/` | G2 (set with OE2.T) | none needed in RUN-1: nothing changes the live data |
| OE2-n5 | the hand `lrkeep` does not count the arms; hand D1 keeps an old paths file | hand runs only | none: the queue uses `oe2_queue.sh` |
| OE3-n1 | C3 compares long-run rows by printed string and counts peak-quarter flags (a false STOP is possible, never a false pass) | H5 | read the sizes before taking a C3 FAIL |
| OE3-n2 | CC was not under `caffeinate`; the queue text was stale | A1 | **covered** (A1 is under the session's `caffeinate`); text fixed here |
| OE3-n3 | step X does not check that N and the variants share a record | H5 | **covered**: S runs before X and re-derives every hash; every session asserts the record at its start |

## 3 The workspace-pilot cap (six in total)

**What counts.** A read counts when it runs a pilot that re-mints (DESIGN stage 2). The sessions count them from the pilot logs on disk
(`capled`): `BV_<S>_ws_pilot.log`, `OE1_W1_pilot.log`, `BV3_<label>_ws_pilot.log`, `OE2W1*_ws_pilot.log`. These do not count:
- R7b and R8b run no pilot; they read the same workspace after R7 or R8.
- A read's own N2 pilot (`BV3_N2=1`) is part of that read.
- OE3-W (H6) runs only `run_pf_gates_only` on a patched joint, with no pilot and no re-mint (OE3_SPEC §9: "no re-estimation is involved, so
  no pilot").

**Priority.** It was fixed before any result, so that no read is chosen after seeing another read's numbers. The first six that are OWED run:

| priority | read | owed when |
|---|---|---|
| 1 | BV-R7 (D3) | set A's rule holds (ESTIMATED, K-INS, K-PV, `K-RKBB A: PASS\|REDERIVE`, the spectral wall, PLANT I10Y) |
| 2 | BV-R8 (D5) | A fails a clause other than K-PV or K-INS, and set B's rule holds (`K-RKBB B: PASS\|REDERIVE`) |
| 3 | OE1-W1 (F2) | B7's token gives `form=c` or `form=b2` |
| 4 | BV3-B0 (E2) | BV2 base, and at least one BV3 W-read is owed and admitted by the cap. B0 alone is worthless, so it takes a slot only together with priority 5 or 7 |
| 5 | BV3-W1 business investment | OWED in the candidates file |
| 6 | OE2-W1 (G1-W1 or G2) | a set passed D2, D3 and Q4, or the set holds OE2.P |
| 7 | BV3-W2 price | BV2 base: OWED. Record base: the W3e positive control only; it moves to the end of this list |
| 8 | BV3-W5 joint | two or more BV3 hosts survive alone (K8) |
| 9 | BV3-W3 consumption | OWED |
| 10, 11, 12 | BV3-W6, W4K, W4 | OWED (BV3_SPEC: "not expected") |
| — | OE2-W1NP (G3), the attribution repeat | only if a slot is free after everything above |

**How the sessions apply it.** Priorities 1 to 6 each name at most one read, so a read of priority 6 or higher always fits in six slots.
Those reads run where their stage puts them: R7 in session 1, R8 in session 2, B0 and BV3-W1 in session 3, OE1-W1 and OE2-W1 in session 5
(OE2-W1 in session 4 when the OE2 queue runs it itself). The cap binds only priority 7 and lower. Those reads wait for session 6, when every
higher priority has resolved. Session 6 counts the slots used and drops a read that would exceed six, saying `DROPPED by the cap`.

**Expected use on the longest path:** R7, OE1-W1, B0, BV3-W1, OE2-W1, BV3-W2 = 6.

**Dropped by the cap on that path, and what is lost:**
- **BV3-W5.** Two surviving hosts are never read jointly (K8). WF-2 can then send at most one host forward per verdict, or put the pair to the
  principal.
- **BV3-W3.** No consumption native can be adopted in this programme; 0.12 stays and is recorded as "not read (cap)". (The former BV3.2 block
  on W3, the N1 allow-list, is fixed.)
- **BV3-W6, W4K, W4.** These are owed only on profile outcomes the spec does not expect. If P2 does owe one, dwellings (W6, R466's test) or
  hours (W4K and W4, R378's and R379's tests) cannot be adopted, and their rulings stay as they are.
- **OE2-W1NP.** A mixed OE2 set that fails a clause cannot be attributed between OE2.P and the elasticities.
- **BV-R8, if it triggers.** It takes slot 2 and pushes out BV3-W2 (on the BV2 base, if B passes) or the last BV3 read (on the record base).

**On the record base** (BV not taken) B0 is not needed, so the BV3 W-reads get one more slot: R7 (+R8), OE1-W1, BV3-W1 with N2, OE2-W1, then
W5, W3, W6, W4K, W4, and W2 as the positive control last.
- In that branch W2 would only reproduce D12's W3e FAIL. BV3_SPEC section 9: "otherwise D12 stands, with its two caveats".

## 4 The reuse switches (asked of the fix round; now built)

- **Q-a, `oe1_queue.sh`: `OE1_REUSE_P1=1`** [stated: OE1 RUNLIST P1, `oe1_queue.sh:44-52`]. P1 is skipped when `evidence/OE1_probe.txt`
  carries `OE1 PROBE: DONE`, is newer than `oe1_probe.m`, carries `model-sha1: <record>` and was run under the same `OE1_WINDOW`. Otherwise
  the queue STOPs. CC still runs. The probe seeds `rng(20261203,'twister')`.
- **Q-b, `oe2_queue.sh`** [stated: OE2 RUNLIST "Running everything in order", `oe2_queue.sh:114-126, :167-185, :243-251`]:
  - `OE2_REUSE_P1=1`: P1 is not re-run when the estimates file ends `OE2 PROBE: DONE`, is newer than `OE1_probe.txt` and carries the FRESH
    model-facts line on the record. C0 then checks only `oe2_comp_read.m`. Theta and devset always re-run.
  - `OE2_NULL_FROM_OE1=1`: D0 is taken from OE1-T0, with `OE1_T0_panel.csv` as V0 for the D1 control, and Q4N from OE1-T2null. Each is
    asserted first (stage C notes).
  - Saving: 18 min (P1 6, D0 8, Q4N 4).

## 5 Interactions an adjudicator must know

1. **I-1, base for everything: BV re-mints every h vector and lands first.**
   - BV re-derives `AU_PV_I`, `AU_PV_I_UIP`, `AU_PV_PID` and `AU_PV_FRB`, the twelve `AU_BS_*` laws and the ROW UIP constant [stated: BV_SPEC
     :28-40, :418-421]. Its pilot re-mints all six PAC companions. On K-RKBB REDERIVE it also re-derives the business-investment user-cost
     literal (`business_inv.m:56`, `rkbb_ship`).
   - DESIGN stage 5 lands batch BV before batch OE. So every Tier D number of OE1, OE2 and OE3 (all on b7e77fdc54fb) is on a superseded record
     when batch OE lands. Batch OE's own light battery is then the only read of the OE changes on the BV record.
   - OE3_SPEC :274 already requires IO to be re-read on the BV record before any landing. The same applies to OE1's K7 and section-5 bands
     and to OE2's K4 and K4b [inferred].
   - BV3: its BV2-base reads are void if WF-2 rules BV NOT ADOPTED, and its record-base reads are void if BV is adopted (BV3_SPEC 5.5). The
     base decision is mechanical plus the reader's read (stage D). WF-2 must check that its BV verdict matches `evidence/OB_bv3_base.txt`.
2. **I-2, `au_sp_rho`.** It is 0.3544026772756249 compiled [stated: model_facts], and OE3-P's self-check S3 reproduces exactly that.
   - BV's pilot re-estimates it from the premium history, which moves with the `AU_PV_FRB` literals [stated: BV_SPEC :407].
   - So OE3-P (B5) is a record-only read: on the BV record S3 compares with a different value and has to be re-run.
   - BV-R6 (D2) runs on the stale record value (disclosed in BV_SPEC); R7 settles it.
3. **I-3, the s_gap persistence pair.**
   - BV estimates `rho_s_belief` (the `AU_BS_S_GAP` law, ported 0.775, "= live rho_s") [stated: BV_SPEC :70].
   - OE3 re-labels the live gap-law persistence `au_fr_rho` (= `au_s_rho` = 0.775 compiled [stated: model_facts]; native fit 0.866) as PORTED.
   - If BV adopts `rho_s_belief` away from 0.775, the belief law and the live law part company, and the eps_s import-price and CPI cells move
     (BV_SPEC :293).
   - OE3's label stays right for `au_fr_rho`, but the "= live rho_s" equality the satellite carried no longer holds. Both memos must name it.
4. **I-4, the exchange rate on +100 bp** (adoption clause 5's first leg, and OE3's K3).
   - BV moves it through `AU_PV_FRB`'s loading on `AU_I_GAP`: the R0 eps_i RER peak scales with the new loading over 6.2403 (BV_SPEC :290).
   - OE3-IO and C move it through the integral, which works against the appreciation (OE3_SPEC 1h).
   - Each is read alone on the record, and the two together are unread. A BV set that weakens the appreciation plus IO could fail the sign
     jointly while both pass alone.
5. **I-5, the equilibrium exchange rate and NFA** (OE2.T against OE3).
   - OE2 sets `au_theta_feer` and `au_feer_qm`. FQ's weight comes from `AU_NFA_GDP` at Q200 on the record joint with `au_em_a` = 0 [stated:
     `oe2_queue.sh:214-235`; `au_em_a` 0 compiled].
   - OE3-IO sets `au_em_a` = 1. That moves `AU_S_BAR`'s long run and therefore NFA, so if IO goes forward the FQ weight is void and must be
     recomputed with IO in place.
   - `au_theta_feer` also sits in the mining expectation slot that OE3's edits net out (OE3_SPEC 1j).
   - Both rows also reach the real-wage long-run rows: K4 here, which carried the nine new fails of 12-02, and OE3's eps_tot_perm rows.
6. **I-6, the imports block** (OE1 against OE2.M).
   - Coefficients both rows move: `au_imp_tar_const` (OE1's step re-fits it; OE2.M re-fits it with its slopes), and `au_ecm_pac_m` (0.1515)
     and `au_m_pac_L1` (0.1455) [stated: model_facts]. OE1 sets those two in Tier D, and both rows' pilots re-fit them.
   - OE2.M in form (c) is CONDITIONAL on OE1 (rule M3). Under the provisional decision, OE1's form (c) is FOR THE PRINCIPAL whenever K10 fires
     on an in-window date. Then OE2.M is FOR THE PRINCIPAL too, and it is left out of D3, FQ and the provisional W1 set.
   - OE1's in-block least-squares date assert runs with OE2.M's slopes in place. OE2-P1 now replicates it (`M_DATE_ASSERT = HOLDS / ABORTS /
     VOID`), and `oe2_w1.sh` names an abort at it.
   - The R0 eps_s imports cell is read by both: OE1's K7 and RVT6 control, and OE2's import elasticity. Attribute it with D2A against D2B,
     never from one run.
   - OE2-P1 reads OE1-P1's break date and pair. If OE1-P1 is re-run or the `OE1_WINDOW` decision changes, OE2-P1, D2 and W1 are void (both
     queues check the file order).
   - Imports reads no belief state (`imports.mod` has no `var_model`, `AU_BS_*` or `AU_PV_*` [stated: grep]). OE1's estimates therefore do not
     move with BV, though its Tier D cells do.
7. **I-7, the price host and the W3e margin.**
   - BV3-W2 (the price speed, with `au_pq_rer` and `au_pq_pitar` re-derived) and OE2.P (`au_pmne_w`) both edit `prices.m` and both move
     `AU_PQ_NM`. BV's re-mint moves it too.
   - The W3e `AU_PQ_NM` host has E(L2) 8.209e-06 on the record against the floor 9.531e-06 [stated: `RDRL1_pf_gates.txt`], a headroom of
     1.3e-06 that BV3's K4, OE3-W's K4 and every wall read share.
   - Two changes that each pass alone do not show that the pair passes.
8. **I-8, the MC14/MC15 derived constants** (`h_pac_<host>_component1_constant`, `apply_review_rows.m:987-1007`, assert :993).
   - BV moves them through the re-mint (K-GN). BV3 moves them through each new speed; P2 now re-derives them at every grid point and prints
     `BV3MC` lines (the former BV3.1).
   - The record ratios are 0.81, 0.60 and 0.75 for consumption, business investment and dwellings [stated: BV3.3 evidence]. A BV set that
     moves the business-investment ratio toward 0.4 leaves BV3-W1 less room on the BV2 base. A candidate that fails the assert is FOR THE
     PRINCIPAL and refused.
9. **I-9, business investment.** BV's K-RKBB tests the `AU_PV_I` weight against the 0.0442 user-cost literal. On REDERIVE, BV re-derives the
   literal itself (provisional decision), so BV3-W1 on the BV2 base reads the investment speed on top of BV's new weight AND new literal. R499
   (`au_binv_k` 0.75 stays) is nearby.
10. **I-10, shared nulls and shared baselines.**
    - OE1-T0 and OE1-T2null are also OE2's nulls (Q-b). If T0 fails its control, `oe1_queue.sh` STOPs and OE2's D1 control is void as well.
    - Clause 4's baselines differ by row:
      - BV and record-base BV3 compare against RDRL1's reports;
      - BV2-base BV3 compares against B0;
      - OE1 and OE2 compare against their Tier D nulls;
      - OE3 compares against OE3-N.
    - So a "new FAIL" means something slightly different in each memo. A Tier D null is not exact against the record (up to 0.005, memory
      11-17); H7 measures the null against the null.
11. **I-11, the shared workspace `~/AUSPAC_devws`.**
    - `run_dev.sh`, `bv_ws.sh`, `bv3_ws_read.sh`, `oe1_w1.sh`, `oe2_w1.sh`, `oe2_queue.sh`, `oe3_dev.sh S` and `oe3_walls.sh` all re-sync it with
      `--delete`.
    - D4 must follow D3 directly, and D5c must follow D5b. On the BV2 branch E1 must run before anything re-syncs the workspace, so session 3
      follows session 1 (or 2) with nothing in between. Each of these checks the workspace joint against `BV_<S>_ws_joint.sha` and stops on a
      mismatch.
    - The lock `evidence/.OB_session.lock` keeps two sessions from running at once.
12. **I-12, calibration.** BV-R7 recalibrates (W4, with Check RC); the BV3 W-reads and B0 do not (BV3.7b); OE1-W1 and OE2-W1 do. A BV3
    W-read's long-run rows are therefore not comparable with R7's. This is why B0 is kept.

## 6 LAND notes collected here (not RUN-1)

- **BV, the Check B re-pin (provisional decision).** Run `python3 $BB/tools/bv_checkb_repin.py --root $PWD --set <S> --write`, once, after the
  adoption lands. The token is `CHECKB REPIN: DONE`. A `STOP` there leaves the live pin already rewritten: restore it as the message says (nit
  BV-n7(4)).
- **BV, the landing-tail items BV RUNLIST lists as not built:** the verdicts file, the NC controls, the `bc_*` provenance rows, the typed
  literals of `m1_prestage_probe.m` and `rkb_channel_probe.m`, the comments at `financial.m:195` and `financial.mod:428`, and the disclosures.
  Each apply script must get an explicit `--root` (nit BV-n7(3)).
- **BV.3 is fixed:** `apply_bv_review_rows.py`'s selftest now reads `--root` only, so it applies in the LAND order.
- **OE1:** `apply_OE1c.py <live root> --date <dateA>`, only if WF-2 adopts form (c). Under the provisional decision it is FOR THE PRINCIPAL
  whenever K10 fires.
- **OE2.4 is fixed in `apply_OE2.py`** (`au_pmne_w` leaves the PORTED loop at `prices.m:3039`; the orphaned `imports.m:334` line goes).
- **OE3 row L:** run `apply_OE3_labels.py --stage labels`, then `--stage pin`. The pin stage runs `make_provenance_table.py` only with
  `--check` (memory 11-06). Fill and append `build/OE3/OE3_DISCLOSURE_DRAFT.txt`.
- **BV3:** `apply_BV3.py --live $EV/BV3_candidates[_bv2].txt <runs>` with the candidates file of the base WF-2 adopted. It rehearses on a copy
  under `build/BV3/tmp/` first. Disclosure 30, KNOWN_LIMITATIONS and the register are owed by hand.

## 7 Sessions

Run each from anywhere: `zsh /Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/open_economy_beliefs_2026-12-03/runs/session_<N>.sh`.

Every script works the same way:
- It re-runs itself once under ONE `caffeinate -ims`. The nested `caffeinate -ims` of the commands above is harmless.
- It clears the calling shell's model switches and probe variables, then sources `auspac/aux/auspac_env.sh`.
- It refuses to start when:
  - a MATLAB is running (`pgrep -f 'MATLAB_R20[2]6a'`);
  - a `run_dev.sh` is running;
  - another session holds `evidence/.OB_session.lock`;
  - `pmset -g batt` does not say `AC Power`;
  - the record is not b7e77fdc54fb.
- It logs to `evidence/OB_session_<N>.log` (appended).
- Before a step re-runs, it moves the step's earlier outputs to `evidence/superseded/<time>_S<N>_<step>/`. It never deletes them. It then
  requires each report to be newer than the step's start, so a crashed run cannot read as the last run's pass.
- It stops at the first missing token with `STOP: <step>: no '<token>' in <file>` and `SESSION <N>: STOPPED (no DONE)`.
- Its last line is `SESSION <N>: DONE` only when every step that ran or was checked has its token. A step skipped by a rule written in this
  queue is listed as `skipped by rule`, with the reason.
- `OB_FROM=<step id>` resumes sessions 1 to 5: the steps before `<id>` are checked only (their tokens must be on disk), and `<id>` and the
  steps after it run. Session 6 is idempotent instead.

| session | script and arguments | steps | min | start it when | the reader decides before the next session |
|---|---|---|---|---|---|
| 1 | `session_1.sh` | A1, B1-B8, C2, D1, D2, D3, D4 | 105.5 | now (AC power, lid open) | read D3/D4 line by line and `OB_bv_base_check_A.txt`: set A stands (go to 3 with `bv2 A`), set A failed a clause other than K-PV/K-INS and set B is admitted (go to 2), or record (go to 3 with `record`) |
| 2 | `session_2.sh "<the clause set A failed>"` | D5a, D5b, D5c | 69 | only in that case, straight after session 1's read | read D5b/D5c and `OB_bv_base_check_B.txt`: `bv2 B` or `record` |
| 3 | `session_3.sh bv2 A` \| `session_3.sh bv2 B` \| `OB_BASE_NOTE='<why>' session_3.sh record` | BV2: E1, E2, E3 / record: E1r, E2r, E3r | 136 / 107 | straight after session 1 or 2 on the BV2 branch (nothing may touch `~/AUSPAC_devws` in between) | none (the candidates file decides the reads mechanically) |
| 4 | `session_4.sh` | F1, G1 (+G1-W1), H1-H5, H7 | 119-174 | after session 3 | read D2/D3/Q4 (`OE2_queue.out`, the lr diffs) and IO's K1/K2/K3 (`OE3_IO_vsN_lr_diff.txt`, `OE3_IO_signlegs.txt`, `OE3_IO_vsN_panel_diff.txt`) |
| 5 | `OB_OE2_W1=run\|skip OB_OE3_K3=PASS\|skip session_5.sh` | F2, G2, H6 | 0-124 | after session 4 | which BV3 hosts survived alone (`OB_W5_EDITS`), and any read to drop (`OB_SKIP_READS`) |
| 6 | `[OB_W5_EDITS=...] [OB_SKIP_READS=...] [OB_OE2_W1NP=run] session_6.sh` | B0 if needed, the OWED BV3 reads in cap order, G3 | 0-180 | after `SESSION 5: DONE` | WF-2 |

What the sessions were checked against [stated, 2026-12-04]:
- `zsh -n` passes on all six scripts, and none of them contains the literal MATLAB app name.
- The base-check, set-rule, environment-clearing, cap-ledger and OWED-parsing functions were run on a fabricated evidence folder under
  `build/BV/tmp/` (since removed):
  - a complete set read ELIGIBLE;
  - a set with W3e false read NOT ELIGIBLE, naming W3e;
  - a set with long-run rows planted FAIL read NOT ELIGIBLE, naming the Q200 leg;
  - planted `DEV_SET`, `AUSPAC_LK`, `BV_EV`, `OE1_WINDOW` and `MINI_T` were cleared, and `AUSPAC_MATLAB` was kept;
  - the cap ledger counted three reads and ignored `_rv104` and N2 pilot logs;
  - `W4` and `W4K` were told apart.
- The token patterns were tested on sample lines:
  - `OE1 QUEUE END` against `OE1 QUEUE NO END`;
  - `OE2 QUEUE: DONE`;
  - the OE2 queue's own W1 line against its `W1: no provisional candidate set` and `W1 NOT RUN` lines;
  - B0's N2 PASS line;
  - OE1's token and window lines.
- Sessions 2 to 6 were started once each, with a stray `DEV_SET` and `AUSPAC_LK` in the calling shell, on today's empty evidence folder:
  - each re-ran itself under `caffeinate -ims`, cleared both variables, passed the MATLAB, power and record checks, and stopped at its first
    precondition before any MATLAB call;
  - session 2 needs its argument, session 3 its base, session 4 `OE1_probe.txt`, session 5 `OB_OE2_W1`, and session 6
    `OB_bv3_base.txt`;
  - each released the lock. Their five logs were removed afterwards.
- No session was run end to end: that needs MATLAB, which this build may not start. Session 1 was not started, because its first step calls
  MATLAB.

## 8 Run-time fixes and amendments made during RUN-1 (2026-12-04; each before the read it affects, each backed up beside its tool)
| id | what stopped | fix | effect on the reads |
|---|---|---|---|
| R1-1 | session 1 B8: the `model_facts: FRESH` grep missed (model_facts colours FRESH with ANSI codes) | `runs/session_1.sh` B8 regex allows the codes | none (a false stop) |
| R1-2 | session 1 B1: `bv_est.m:483` reshape | shape fixed | none (the estimates were not produced before) |
| R1-3 | session 1 D4: `class_table_probe.m:519` reads the register in the workspace | the register copied into `~/AUSPAC_devws/research/` | none |
| R1-4 | session 3 E1 consumption C-R (3e-3 at 2021Q4-2023Q3) | `bv3_pac_profile.m` re-evaluates `pe_eval_names()` on the data base as `auspac_baseline.m:114` does | the profile reads the target the model simulates; FINDING: `dbase_updated.mat`'s AU_HH_TARGET differs from the joint's own target equation by up to 2.5 % (2022Q2), in the record too -- the block estimates on a different target history (disclose at LAND) |
| R1-5 | session 3 E1 price: `prices.m:404` launch-index assert | the price host replays `run_pilot.m` steps 1-7b first; the other block reports are byte-copied and restored | none (C-P PASS) |
| R1-6 | session 4 G1: `oe2_queue.sh` p1record FRESH grep (ANSI codes, as R1-1) | regex allows the codes (backup `build/OE2/tmp/oe2_queue.sh.before_run1_ansi`) | none (a false stop) |
| R1-7 | session 4 H4: OE3-S C2 FAIL for N, max \|AU_SPR\| 4.291e-3 %/q at Q118 | AMENDMENT of `oe3_spread_probe.m` (backup `build/OE3/tmp/oe3_spread_probe.m.before_run1_c2`): the spec's "C2 holds BY CONSTRUCTION" is false IN THE RECORD. Measured on the record joint b7e77fdc54fb (scratchpad oe3c2diag/oe3c2gate): the record's no-shock AU_SPR is the same 4.291e-3 (N adds nothing); 25 of the 33 reference-pass gates, each off alone, move the no-shock AU_I_SYS by 1e-6 to 4.9e-3 %/q (largest au_ibr_on 4.9e-3, au_cty_on 4.8e-3, au_hy_on 4.0e-3, au_gm_on 3.7e-3) -- the all-off pass is the all-on path only approximately. The probe now solves X_AU_SPREF to its fixed point (no-shock AU_SPR zero, the identity the spec assumed), prints the raw statistic beside it, and re-reads every arm on the raw reference ('max \|dev corrected - dev raw\|') | C2 is judged on the corrected reference; the arm reads carry their own dependence on it. FINDING for LAND of IO or C: with au_em_a > 0 the record's reference fill lets the no-shock spread integrate into AU_SEI_L; such a landing must fill X_AU_SPREF exactly (a pass with only the EM gates off), not from the all-off pass |
| R1-8 | session 6 W2 (price): N1 STOP, `au_pq_pac_L1` 0.5944 -> 0.5810 not on the allow-list | `bv3_digest.py` price allow-list adds `au_pq_pac_L1` (backup `build/BV3/tmp/bv3_digest.py.before_run1_pqL1`): it is NLS-estimated conditional on the fixed EC speed (`prices.m:2304`), and the allowed `au_pq_pitar` is computed from it (`prices.m:2332`), so the spec's list implied it. W2 re-run whole (no resume inside a read); the stopped run's logs moved to `evidence/superseded/` | none on any other host; the same read in the same cap slot (6) |
| R1-9 | WF-2 memo D8: PL1b (K1 reader's power) never ran on the BV2 base (D0 is record-base only) | run after WF-2, MATLAB-free, as BV3_SPEC :174 ("run always"): `bv3_usign.py evidence/BV3_base_paths.txt:1/1 evidence/BV3_base_paths.txt:1/1 --plant` -> `K1 (R0+MCE): FIRES` (`evidence/BV3_PL1b_bv2_plant.txt`); the same without --plant -> `DOES NOT FIRE` (`evidence/BV3_PL1b_bv2.txt`) | K1's reader has power on the BV2 base; W1's "does not fire" stands; D8 is resolved |

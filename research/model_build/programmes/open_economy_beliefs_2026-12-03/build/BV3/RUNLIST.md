<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | written: 2026-12-03, fix round 2026-12-03, fix round 2 2026-12-04 | row BV3 build, programme OB (register §1.-1238) -->
# BV3 run list: native adjustment speeds, host by host

The spec is `specs/BV3_SPEC.md`; its section 9 sets the runs and section 10 the files, and section 11.1 logs the fix round's amendments. Fix round 2
(2026-12-04) changed only the build, not the spec; it is logged at the end of this file. Run every command from the repo root after this preamble
(absolute paths, so a command also works from elsewhere):

```zsh
cd /Users/davidstephan/Documents/AUSPAC; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
PR=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/open_economy_beliefs_2026-12-03; T=$PR/build/BV3/tools; EV=$PR/evidence
RD=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/rdp_review_rows_2026-12-02/evidence
```

Rules that apply to every run:
- One MATLAB at a time. Each runner stops if `pgrep -f 'MATLAB_R2026[a]'` finds one running.
- On AC power, charger in and lid open. Since fix round 2, `bv3_ws_read.sh`, `bv3_p2.sh` and `bv3_d0.sh` STOP when `pmset -g batt` does not say
  `AC Power` (as `bv_ws.sh` does).
- Judge a run by its token or by a report newer than the run's start marker, never by its exit code. Since the fix round no runner prints its
  DONE token after a failed control, a missing artefact or a STOP.
- Every runner clears the calling shell's model switches and probe variables first (`AUSPAC_*` except `AUSPAC_MATLAB`/`AUSPAC_DYNARE`, `PF_*`, `DEV_*`,
  `MINI_*`, `LR_*`, `NL5_*`) and prints what it cleared (`environment cleared: ...`). `AUSPAC_LK`, `AUSPAC_IHT`, `AUSPAC_R1_NATIVE` and `AUSPAC_CYX` are
  among them (finding BV3.6).
- Scratch: only the Tier D workspace `~/AUSPAC_devws` (its `auspac/`, `data/`, `archive/`, as `run_dev.sh` uses them) and `$PR/build/BV3/tmp/` (start
  stamps, the P2 manifest, the kept BV base joint, the landing rehearsal). There is no `~/AUSPAC_bv3_p2` or `~/AUSPAC_bv3_base` any more (finding
  BV3.5). An EMPTY directory `~/AUSPAC_bv3_base` was left by the build's early-stop test on 2026-12-03 20:24; it holds nothing and nothing reads it.
  It was still there on 2026-12-04. Remove it by hand (`rmdir ~/AUSPAC_bv3_base`); the fixer may not write outside the programme folder.
- `~/AUSPAC_devws` is shared with `run_dev.sh` and the other rows' runners, so the runs must be serial. `bv3_ws_read.sh` re-syncs it every time;
  `bv3_p2.sh` re-syncs it per host on the record base and runs IN PLACE on the BV base.

Provisional decisions of the main session (2026-12-03) built into this row:
- **The base.** The speed reads run on the BV-re-minted base if row BV is adopted, else on the record; both paths are built. The scripts call the
  BV base `bv2` (this build's older name for row BV): `BV3_BASE=bv2`, with `BV3_BV_SET=A|B` (default A) naming the set the QUEUE's stage D took.
  Without `BV3_BASE_CMD` (the default, and the one to use), `tools/bv3_bv_base.sh` applies the set exactly as `build/BV/tools/bv_ws.sh` step W2
  does (token `BV3 BV BASE: DONE`), with W2's comparison of the five `.inc` files against `evidence/BV_gen_<S>/` and K-INS. **Do not pass the
  QUEUE's `$BVCMD`**: the override still exists but is judged by its exit status only and lacks the `.inc` comparison and K-INS.
- **BV K-RKBB reaches this row through the BV base, and is covered.** When BV's set moves `AU_PV_I`'s weight on `AU_I_GAP(-1)` outside
  [0.1521, 0.2371], BV's provisional decision re-derives `business_inv.m:56`'s 0.0442 literal and `rkbb_ship` from the new companion. That step
  lives inside BV's own apply scripts, which `bv3_bv_base.sh` runs: `apply_bv_blocks.py:213-218` types `business_inv.m:56` from
  `BV_literals_<S>.json`'s `rkbb_ship`, and `apply_bv_review_rows.py:178-185` follows with `rkbb_ship` (K-RKBB REDERIVE only). (Fix round 2: the
  earlier text said `bv3_bv_base.sh` did not know it; that was wrong.) B0's N2 against BV's R7 joint still guards any NEW step row BV might add.
- The other provisional decisions (OE1 S2d, BV G-FREE, BV filters, BV Check B) belong to rows OE1 and BV; nothing in this row reads them
  except through the BV base (BV's R7 must have passed its spectral wall before `evidence/BV_<S>_ws_joint.sha` exists, which `bv3_bv_base.sh` requires).

## Order

1. Record base: P1, D0, P2, then the candidate rule.
2. Then only the workspace reads the candidates file marks `OWED`, at most six in the programme (B0 counts as one). If the cap binds, run them in
   this order: B0 (BV base only), W1, W2 (on a re-minted base), W5, W3, W6, W4K, W4. A `FOR THE PRINCIPAL` line is never run.
3. If row BV is taken as the base (QUEUE stage D), run P2b and P1b right after BV's R7/R7b, IN the workspace BV left, then B0, and compare the reads
   only with the B0 files. Section 5.5 of the spec voids every record-base number in that case.

| id | base | command | log | token | min | settles |
|---|---|---|---|---|---|---|
| BV3-P1 | record | `python3 $T/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log > $EV/BV3_P1.txt 2>&1` | `$EV/BV3_P1.txt` | `BV3 NATIVES: DONE` | 1 | natives table, clause 1 (block NLS), K3 roots, disclosure 30 refresh |
| BV3-D0 | record | `caffeinate -ims zsh $T/bv3_d0.sh > $EV/bv3_d0.log 2>&1` | `$EV/bv3_d0.log`, `$EV/BV3_D0.out`, `$EV/BV3_D0_{PL1,null,PL1b}.txt`, `$EV/BV3_D0_paths.txt` | `BV3 D0: DONE` (printed only if the null does not fire, PL1b fires and no reader stopped) | 12 | K1's base paths (block 1); planted controls PL1 and PL1b |
| BV3-P2 | record | `caffeinate -ims zsh $T/bv3_p2.sh > $EV/bv3_p2.log 2>&1`, then `python3 $T/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log --p2 $EV > $EV/BV3_P1P2.txt 2>&1` | `$EV/bv3_p2.log`, `$EV/BV3_P2_<host>.{txt,log}`, `$EV/BV3_P2_checkcode.log`, `$EV/BV3_P1P2.txt` | `BV3 PROFILE (<host>): DONE` ×6 and `BV3 P2: DONE (6 hosts ...)` in `bv3_p2.log`; then `BV3 CANDIDATES: DONE` in `$EV/BV3_candidates.txt` | 30–45 [inferred; the spec guessed 15] | form K profiles and form S sets; the candidate set, mechanically |
| BV3-P2b + P1b | BV only | right after BV's R7/R7b, while `~/AUSPAC_devws` still holds BV's piloted workspace (check `[ "$(git hash-object ~/AUSPAC_devws/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_A_ws_joint.sha)" ]` first): `BV3_P2_SRC=$HOME/AUSPAC_devws BV3_P2_TAG=_bv2 caffeinate -ims zsh $T/bv3_p2.sh > $EV/bv3_p2_bv2.log 2>&1`, then `python3 $T/bv3_natives.py --root $HOME/AUSPAC_devws --pilot-log $EV/BV_A_ws_pilot.log --p2 $EV --tag _bv2 > $EV/BV3_P1P2_bv2.txt 2>&1` (use `BV_A_ws_pilot2.log` if R7 re-cut the pin; set B: `BV_B_*`) | `$EV/BV3_P2_bv2_<host>.{txt,log}`, `$EV/BV3_P1P2_bv2.txt` | as P2; writes `$EV/BV3_candidates_bv2.txt` | 30–45 | the candidate set on the re-minted base |
| BV3-B0 | BV only | `BV3_BASE=bv2 BV3_BV_SET=A BV3_N2=0 caffeinate -ims zsh $T/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1` | `$EV/bv3_B0.log`, `$EV/BV3_B0_*`, `$EV/BV3_base_*` | `BV3 WS READ (B0): DONE`; `N2 ... PASS` in `$EV/BV3_B0_n2.txt` | 50 (+10 with `BV3_N2=1`) | the BV base files; N2 against BV's R7 |
| BV3-W1 | either | `[BV3_N2=1] caffeinate -ims zsh $T/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1` | `$EV/bv3_W1.log`, `$EV/BV3_W1_*` | `BV3 WS READ (W1): DONE` (printed only after `BV3 USIGN: DONE` and `BV3 DIGEST (W1): DONE`) | 45 (+10 with N2) | business investment alone |
| BV3-W2 | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W2 pq > $EV/bv3_W2.log 2>&1` | `$EV/BV3_W2_*` | `BV3 WS READ (W2): DONE` | 45 | price alone. On the record base it is the W3e positive control and must reproduce D12's FAIL |
| BV3-W3 | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W3 cons > $EV/bv3_W3.log 2>&1` | `$EV/BV3_W3_*` | `BV3 WS READ (W3): DONE` | 45 | consumption alone |
| BV3-W4 | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W4 hours_set > $EV/bv3_W4.log 2>&1` | `$EV/BV3_W4_*` | `BV3 WS READ (W4): DONE` | 45 | the hours set, form S |
| BV3-W4K | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W4K hours_k > $EV/bv3_W4K.log 2>&1` | `$EV/BV3_W4K_*` | `BV3 WS READ (W4K): DONE` | 45 | the hours speed alone, form K |
| BV3-W6 | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W6 ih > $EV/bv3_W6.log 2>&1` | `$EV/BV3_W6_*` | `BV3 WS READ (W6): DONE` | 45 | dwellings with the trend, form K |
| BV3-W5 | either | `caffeinate -ims zsh $T/bv3_ws_read.sh W5 <edits of the survivors, e.g. binv pq> > $EV/bv3_W5.log 2>&1` | `$EV/BV3_W5_*` | `BV3 WS READ (W5): DONE` | 45 | the survivors read jointly (K8). Only when two or more survive alone |

On the BV base, prefix every W-read with `BV3_BASE=bv2 BV3_BV_SET=<A|B>` and no `BV3_BASE_CMD` (the default `bv3_bv_base.sh` is stricter than the
QUEUE's `$BVCMD`). The candidates file then defaults to `$EV/BV3_candidates_bv2.txt`. Put `BV3_N2=1` on the FIRST read of the record base; on the BV base B0's pilot
against BV's R7 joint is the N2. Labels must be unique: a used label is refused, so a second base needs new labels.

## The runs in detail

### BV3-P1: natives table (no MATLAB, 1 min)
- Command: `python3 $T/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log > $EV/BV3_P1.txt 2>&1`
- Token: `BV3 NATIVES: DONE`. `BV3 NATIVES: STOP <why>` means a self-check failed: a report `=` line disagrees with the compiled value, or the
  employment roots do not reproduce `host_roots_pin.txt`.
- What to read:
  - the table (t vs 0 and t vs compiled; anchors are never read);
  - the ex-2020-21 hours set line;
  - the K3 roots, with the employment self-check PASS.
- Dry run (stated, re-run in the fix round on the record): business investment 0.0520 (t 1.92), price 0.0238 (t 2.72, t vs 0.05 -3.00), hours
  0.1567 (t 1.53); the ex-2020-21 set EC 0.0394 (t 1.91), so the set rule FAILS; employment roots 0.660253 c ×2 and 0.214728 c ×2, self-check PASS.

### BV3-D0: Tier D null and plant (12 min, record base only)
- Command: `caffeinate -ims zsh $T/bv3_d0.sh > $EV/bv3_d0.log 2>&1`
- Before you run it: the record cache `~/AUSPAC_devws/devcache/record_b7e77fdc54fb_R200_M100_R0MCE_all.csv` must exist (it did at build time; the
  script stops without it, because `run_dev.sh` would append the record's paths as a third block). `$EV/BV3_D0.out` must not exist.
- Inside: `DEV_MCE=1 DEV_SKIP_LR=1 DEV_SWEEP="au_ecm_pac_l=0.30;au_ecm_pac_l=0.05" DEV_PATHS=$EV/BV3_D0_paths.txt zsh auspac/run_dev.sh BV3D0`,
  then `bv3_usign.py` three times.
- Tokens: `DEV BV3D0: DONE` in `BV3_D0.out`, and `BV3 D0: DONE` in `bv3_d0.log`. Fix round (finding BV3.4): the script now EXITS with
  `BV3 D0: STOP ...` and no DONE when run_dev.sh did not finish, when any of the three reader outputs carries a STOP (the block-count assertion, a
  missing row) or lacks `BV3 USIGN: DONE`, when K1 FIRES on the null against itself, or when PL1b does not fire.
- What to read: K1 in `BV3_D0_null.txt` says `DOES NOT FIRE` and in `BV3_D0_PL1b.txt` `FIRES` (both guaranteed by the DONE token). K1 in
  `BV3_D0_PL1.txt` should say `FIRES`; if it does not while PL1b does, the log says `REPORT (not a stop)`: the Tier D plant was too weak.
- `BV3_D0_paths.txt` block 1 is the record base's paths file for K1 in every record-base read.
- Dry runs (stated): the reader on `rdp_review_rows_2026-12-02/evidence/RVT0_paths.txt` (null DOES NOT FIRE; PL1b FIRES at Q12, Q16, Q20 and (c);
  D12 against RVT0 DOES NOT FIRE; a wrong block count stops). In the fix round the script's control tail was run on stand-in reader outputs: the
  good case ends `BV3 D0: DONE`; a null that fires ends `STOP: the reader fires on the null against itself` with no DONE; a four-block paths file
  ends `STOP: bv3_usign.py stopped on PL1` with no DONE.

### BV3-P2: form K profiles (MATLAB, six hosts, one at a time)
- Command: `caffeinate -ims zsh $T/bv3_p2.sh > $EV/bv3_p2.log 2>&1`
- `checkcode` runs on `bv3_pac_profile.m` first (`$EV/BV3_P2_checkcode.log`, `CHECKCODE DONE bad=0`).
- Frame (fix round, finding BV3.5): the Tier D workspace `~/AUSPAC_devws`, the TR2 pattern (`close_out_2026-11-13/tools/a3/tr2_t0.sh`).
  - Record base (default `BV3_P2_SRC` = the repository): the workspace is re-synced from the live tree before every host (run_dev.sh's three rsyncs).
  - BV base (`BV3_P2_SRC=$HOME/AUSPAC_devws`): the profile runs IN PLACE, without a re-sync, which would lose BV's pilot. A manifest of the joint,
    `~/AUSPAC_devws/auspac/data/dbase_updated.mat` and the six block reports (8 lines) is written to `$PR/build/BV3/tmp/p2_bv2_manifest.txt` at the
    start; before every host the joint, `dbase_updated.mat` (restored from the profile's `.bv3bak` if the previous host crashed) and the host's own
    block report must match it, or STOP. The six reports are copied aside and put back at the end, so P1b reads the reports BV's pilot wrote.
  - Fix round 2: `dbase_updated.mat` is `<root>/data/` with root = `~/AUSPAC_devws/auspac` (`run_pilot.m:209`, `bv3_pac_profile.m:33`); the build
    pointed at `~/AUSPAC_devws/data/`, which holds none, so P2b stopped before its first host. The profile now deletes its `.bv3bak` after its own
    restore, so a `.bv3bak` means a host did not finish; the runner restores it before the next host and also at the end (a crashed LAST host), so a
    re-run of P2b does not stop at the start check. A `.bv3bak` found before the first host is still a STOP (restore it by hand or re-run BV's R7).
- Per host: `bv3_pac_profile('$EV/BV3_P2<tag>_<host>.txt', '~/AUSPAC_devws/auspac', '<host>')`. The hosts are consumption, binv, hours, price, dwelling
  and mining; `BV3_P2_HOSTS="price binv"` runs a subset. The h grid is saved beside the text as `$EV/BV3_P2<tag>_<host>_H.mat` (fix round 2: named
  after the output, so P2b's `_bv2` grids no longer overwrite P2's; nothing reads them).
- Tokens: per host `BV3 PROFILE (<host>): DONE`, or `BV3 PROFILE (<host>): STOP C-H,C-R,...` naming the failed record-exact check. The runner's last
  line is `BV3 P2: DONE (<n> hosts: ...)` only when every host printed DONE, else `BV3 P2: STOP (no DONE token for: ...)`.
- Fix round (findings BV3.1 and BV3.3): rows MC14 and MC15 (`apply_review_rows.m:987-1008`) replace the minted expectation constant of consumption,
  business investment, dwellings and mining in the joint by a DERIVED value. The profile now re-derives that constant at every grid point exactly
  as `apply_review_rows` does, before C-H and C-R, so they compare like with like and the no-constant profiles use the constant the pilot ships.
  [stated] The formula reproduces the four constants of the record joint from its own literals (`consumption_joint.mod:1384, :1505, :1526, :1648`)
  to about 1e-18; it was not run in MATLAB.
- What to read in each `BV3_P2_<host>.txt`:
  - the `BV3CHK` lines (C-H, C-R, C-V, C-N; price also C-P; consumption, binv, dwelling and mining also C-MC, the held own lag the derivation reads)
    are all PASS. C-H names the parameter with the largest difference;
  - the `BV3MC` lines (consumption, binv, dwelling, mining): per grid speed the minted and derived constants and `apply_review_rows`'s own assert
    (MC14 `:993`, ratio in (0.4, 1); MC15 `:1005`, share in (0.001, 0.005)), `OK` or `FAIL`;
  - the C-L line is printed for information;
  - `BV3K | <host> | DUMMIES | <spec>` gives the optimum, the 95 % set, LR(0.002), LR(carried) and the t-equivalent;
  - `BV3TR` gives the dwelling trend t; `BV3S` the hours ex-2020-21 set;
  - `C-D` (dwelling and mining) is printed, not a stop.
- If C-N STOPs (finding BV3.7a): the file says where to look. Every block driver seeds `rng(20260820, 'twister')` at its top, so the annealing draws
  do not depend on what ran before it; compare the driver's numbers with the block's lines in the pilot log, because a difference means the
  driver's INPUTS differ (`dbase_updated.mat` as the whole pilot left it). Do not call the tool broken before that comparison.
- Then the candidate rule:
  `python3 $T/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log --p2 $EV > $EV/BV3_P1P2.txt 2>&1`.
  It refuses a host whose file lacks the DONE token, or (consumption, binv, dwelling, mining) has no `BV3MC` line, and writes `$EV/BV3_candidates.txt`.
  Its token is `BV3 CANDIDATES: DONE`.
- Read the `P2 <host> MC14/MC15 assert` lines (how many grid speeds hold the assert, the value at the carried speed, where it fails), then the
  `CANDIDATE` lines: OWED, NOT OWED or FOR THE PRINCIPAL, with the reason and K3 at the candidate. A consumption, business-investment or dwelling
  candidate whose speed FAILS the MC14 assert is `FOR THE PRINCIPAL` (its pilot would abort inside `build_joint`), and its edit script refuses it.
  Also read the `C-D WARNING` lines and the consumption 2008Q4-step sensitivity.
- Dry run (stated, fix round, synthetic P2 files under `$PR/build/BV3/tmp/`, since removed): consumption, price, dwellings and hours form K came out
  OWED on the synthetic numbers; business investment, whose synthetic optimum 0.040 was planted with an MC14 ratio of 0.35, came out FOR THE
  PRINCIPAL with the assert named, and `bv3_edit_binv.py` / `apply_BV3.py` refused it.
- Time: about 30–45 min [inferred]. Each host runs the block driver (1–4 min), 41 mints with the own lag held, one joint compile, one
  `auspac_baseline(40)` and one `equation.evaluate` per h parameter (consumption 76). TR2's two-host runs took about 15 min on a 2-D grid.

### BV3-B0: the BV base step (BV base only; about 50 min, 60 with `BV3_N2=1`)
- Command: `BV3_BASE=bv2 BV3_BV_SET=A BV3_N2=0 caffeinate -ims zsh $T/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1`
- Base command: by default `tools/bv3_bv_base.sh` (WS exported) applies BV's set as `bv_ws.sh` W2 does: `apply_bv_generator.py`, `make_belief_core.py`
  with its five `.inc` files compared with `evidence/BV_gen_<S>/`, `apply_bv_blocks.py`, `apply_bv_review_rows.py`, and K-INS on `belief_partner.m`.
  It refuses a set whose R7/R8 did not pass (`evidence/BV_<S>_ws_joint.sha` absent). Its log is `$EV/BV3_B0_bv2_apply.log`, token
  `BV3 BV BASE: DONE (set <S>)`.
- Pilot: the gate report is deleted before each pilot (only this pilot's report can pass). A pilot that aborts at ROW RV104 is repaired once with
  `build/BV/tools/bv_pin_recut.py` (print form only; a numerical difference is its STOP) and run again, as `bv_ws.sh` W3 does; the first log is kept
  as `BV3_B0_ws_pilot_rv104.log` and the re-cut as `BV3_B0_ws_pilot_pin_recut.txt`. Fix round 2: `run_pilot.m:231` prints `PILOT: ABORTED` and
  THEN the error report, so the trigger reads the 12 lines AFTER the token for `apply_review_rows ROW RV104: the belief law` (`bv_ws.sh:80`'s
  test). The build read the 8 lines before it, so the repair could never fire, and since every BV-base read re-syncs and re-applies BV (losing
  R7's re-cut), every read would have stopped. The pin-count assert (`apply_review_rows.m:757`) is not repairable and still stops.
- N2: B0's pilot must return BV's R7/R8 joint (`evidence/BV_<S>_ws_joint.sha`) byte for byte, or STOP. This replaces the QUEUE's hand check after E2
  and catches a BV apply step `bv3_bv_base.sh` does not know. With `BV3_N2=1` an extra first pilot of the unedited BV workspace runs too.
- Then the dev panel R0+MCE with paths, `run_pf_gates_only` and the eighteen R0 arms at T = 200 and T = 400.
- It writes `$EV/BV3_base_{panel.csv,paths.txt,pf_gates.txt,lr_R0_report.txt,q400_R0_report.txt,joint_hash.txt}` and keeps the joint as
  `$PR/build/BV3/tmp/base/consumption_joint_bv_base.mod.keep` for N1 (the `.keep` suffix keeps a second model copy out of every `*.mod` glob).
- Token: `BV3 WS READ (B0): DONE`. Read `BV3_B0_n2.txt` and `BV3_B0_panel_diff_vs_record.txt`, which shows what BV moved.

### BV3-W1 … W6, W5: workspace reads (about 45 min each; the D12 pattern)
- Command: `[BV3_N2=1] [BV3_BASE=bv2 BV3_BV_SET=A] caffeinate -ims zsh $T/bv3_ws_read.sh <label> <edit…>`. The edits are binv (W1), pq (W2),
  cons (W3), hours_set (W4), hours_k (W4K) and ih (W6). Several edits make the joint read W5.
- Steps:
  - Sync the live tree into `~/AUSPAC_devws`; on the BV base, apply BV (`bv3_bv_base.sh`; do not use the override).
  - Optional N2.
  - Each edit script reads its value from the candidates file and refuses a run that is not OWED.
  - The pilot (gate report deleted first; the RV104 re-cut on the BV base as in B0): `PILOT: ABORTED` must be absent, and the gate report must be
    newer than the start and read ALL PASS.
  - N1 and C-V (`bv3_digest.py n1`). Fix round (finding BV3.2): a consumption read may also move ROW CO2's `au_cyx_y1`, `au_cyx_y2`, `au_cyx_p1`,
    `au_cyx_p2`, which `apply_review_rows.m:577-594` computes from the consumption speed; the MC14 derived constant is inside `h_pac_<host>_*`.
  - The dev panel R0+MCE with `DEV_PATHS`, then `dev_panel_diff.py` against the base panel.
  - `run_pf_gates_only`, whose report must be newer than the start and (fix round 2) carry its final line `PF GATES (auspac, §6.5 PF half): ...`
    (`ALL WALLS PASS`, `WALLS MISS ...` or `VOID ...`; a miss is a result, the missing line is a STOP).
  - The eighteen R0 arms at Q200 and Q400; the MATLAB log each mini writes in the workspace (`auspac/ledger/logs/MINI_BV3<label>T<T>_*.log`) is
    copied to `$EV/BV3_<label>_{lr_R0,q400_R0}_matlab.log`. Fix round 2: each report must be newer than the start AND end with the probe's token
    (`^LR NEUTRALITY PROBE ...`, `lr_probe.m:485`; the header the probe writes first no longer counts), and must show 18
    `LRARM | <arm> | R0 | SOLVED` lines. Fewer is a STOP that names the unsolved arms; the report is kept, because an arm the edit leaves unsolved
    is a model result for WF-2, not a tool failure.
  - `bv3_usign.py` (K1, clause 5), which must end `BV3 USIGN: DONE` with no STOP; then `bv3_digest.py read`, which must end
    `BV3 DIGEST (<label>): DONE`. Only then `BV3 WS READ (<label>): DONE`.
- Log: `$EV/bv3_<label>.log`. Evidence: `$EV/BV3_<label>_{edits.txt,[bv2_apply.log],ws_pilot.log,pilot_gate.txt,n1.txt,[n2.txt],panel.csv,panel.log,panel_diff.txt,paths.txt,pfg.log,pf_gates.txt,lr_R0.log,lr_R0_report.txt,lr_R0_matlab.log,q400_R0.log,q400_R0_report.txt,q400_R0_matlab.log,usign.txt,digest.txt}`.
- Tokens: `BV3 WS READ (<label>): DONE` in the log and `BV3 DIGEST (<label>): DONE` in the digest. A line `STOP: …` names the failing control.
- What to read, clause by clause, in `BV3_<label>_digest.txt` (numbers only; WF-2 gives the verdict):
  - clause 2: pilot and gate;
  - N1 and C-V;
  - clause 3: panel cells all ok; W1, W2 and W3e; the W3e host rows; WITNESS-NEG, NC4 and NC-R firing;
  - K4: E(L2) under 9.531e-06 for `AU_PQ_NM` and `AU_HH_COR`;
  - clause 4: NEWLY FAIL at Q200 against the base's own report, and NEWLY MOVING at Q400. Fix round 2: the arm set is the BASE report's; an arm
    the read did not solve (or that is missing from it) prints `NEWLY NOT SOLVED` and counts in NEWLY FAIL / NEWLY MOVING; a base row missing from
    the read prints `ROW MISSING` and counts too; a read report without its final token prints `READ REPORT CUT SHORT`; a bare `ABSENT` row
    verdict (a WALL object missing, which `lr_probe.m:395-398` says still FAILS) counts as FAIL, while `REPORT ABSENT` is skipped as before;
  - CALIBRATION (fix round, finding BV3.7b): per leg (pilot, panel, walls, Q200, Q400), how many `auspac_baseline rebase` lines said MATCHES and how
    many STALE, for the read and for its base. The reads do not recalibrate, so their legs run STALE for an edited joint, while RDRL1's walls ran
    on a matching calibration. A differenced read is unaffected; read K7's level gaps with this beside them;
  - K6: `AU_PQ_NM`, `AU_N` and `AU_HH_COR` on eps_g and eps_c;
  - K7: the LRBASE gaps;
  - K1 and clause 5;
  - K5's inputs: the panel-diff sign cells, each to be checked for a two-lobe swap in `BV3_<label>_paths.txt` against the base paths.
- Not in this read: K3 is in the candidates file. HY sign legs and P17/P12 proper are read at the landing's light battery.
- Dry runs (stated): the digest on D12's artefacts at build time (W3e `AU_PQ_NM` E(L2) 1.299e-05 FAIL, K1 DOES NOT FIRE, clause 5 PASS, the
  planted W3e controls FIRES). N1 in the fix round on edited copies of the record joint: a consumption read moving the speed, the four `au_cyx_*`,
  the MC14 constant, an h parameter and the GN correction gives `BV3 N1: PASS` and `BV3 C-V: PASS`; the same with `au_g_y` changed gives
  `BV3 N1: STOP`. The runner's early stops were exercised: unknown edit, a bad `BV3_BV_SET`, B0 on the record base, a missing record base file,
  a missing BV base joint, and `AUSPAC_LK` cleared from the environment.

## After RUN-1 (not part of RUN-1)
- `python3 $T/bv3_digest.py read <label> --base record|bv2 --hosts …` can be re-run on its own.
- LAND (stage 5, after WF-2 names the adopted runs):
  - `python3 $T/apply_BV3.py --live $EV/BV3_candidates[_bv2].txt W1[,W2,...]`. It rehearses every anchor on a copy under
    `$PR/build/BV3/tmp/apply_rehearsal_<pid>/` (fix round: no longer the system temp directory) before it writes the live tree, and removes the copy.
  - It keeps prices.m's AU2.B1-C1 literal half at the new `au_pq_rer`.
  - Dry run (stated, fix round, on a copy under `$PR/build/BV3/tmp/`, since removed): W2, W3 and W6 applied, each anchor exactly once; a
    FOR THE PRINCIPAL run refused.
  - Fix round 2: `--root` now also accepts a copy under `$PR/build/BV3/tmp/` (any other path inside the repository is still refused), so the
    documented dry run can use the one allowed scratch: `python3 $T/apply_BV3.py --root $PR/build/BV3/tmp/<copy> <candidates file> <runs>`, where
    `<copy>` holds `auspac/blocks/{business_inv.m,prices.m,prices.mod,consumption.m,dwelling.m,employment.m}` and `auspac/ported/model_object.json`.
    Dry run (stated, 2026-12-04, synthetic candidates file, since removed): W1, W2, W3 applied to such a copy, each anchor exactly once,
    `au_pq_rer` 0.000652580519984478 at speed 0.0251 and the control's literal half at 0.000652581; a FOR THE PRINCIPAL W6, a second W2 on the
    edited copy (idempotence) and a `--root` inside `build/BV3/tools` were refused.
  - Disclosure 30, KNOWN_LIMITATIONS and the register are owed by hand.

## Not built / limits (stated)
- **Price form S on the ex-2020-21 sample.** `prices_xcovid_nls.m` returns only the lag and restores `oo_`, so the joint ex-2020-21 price native
  (speed, lag, ULC) cannot be read without editing a live block helper. P2 prints only the full-sample price native. The price rule uses form K,
  so no candidate depends on it.
- **The runners (`bv3_ws_read.sh`, `bv3_d0.sh`, `bv3_p2.sh`, `bv3_bv_base.sh`) were not run end to end** without MATLAB. They pass `zsh -n`. In the
  fix round `bv3_p2.sh` ran on a stand-in workspace with a stub MATLAB (in-place mode: a crashed host's `.bv3bak` restored, the six reports put back,
  `BV3 P2: STOP` naming the host without DONE; a joint changed between hosts is a STOP; a bad `BV3_P2_SRC` is a STOP). That stand-in put
  `dbase_updated.mat` where the script looked, so it could not see the path bug fix round 2 corrected. Fix round 2 re-ran it on a stand-in laid out
  like the real workspace (`<ws>/auspac/data/dbase_updated.mat`; a copy of the runner pointed at it under `build/BV3/tmp/`, since removed): the start
  manifest holds 8 lines; a crashed middle host is restored before the next and the run ends `BV3 P2: STOP (no DONE token for: hours)`; a crashed
  LAST host is restored at the end, and the immediate re-run passes the start check and ends `BV3 P2: DONE (6 hosts ...)`; a joint changed by a
  driver is a STOP; a bad `BV3_P2_SRC` is a STOP. Against the real `~/AUSPAC_devws` (read-only), the corrected manifest command gives 8 lines and
  the `dbase_updated.mat` line matches.
- **`bv3_natives.py --root <ws>` (P1b) still reads the REPOSITORY's `auspac/aux/host_roots_pin.txt`** for its K3 self-check. Harmless: the
  employment lags come from `pprod(b2_n/b3_n)`, which the BV base holds. Not changed.
- **`bv3_pac_profile.m` was not run, and `checkcode` was not run on it** (`bv3_p2.sh` and the QUEUE's A1 run it first). It passes a quote-parity
  scan and has no lookahead character classes. Its hand-built residuals for consumption, binv, hours and price are written from the joint's
  equations at `consumption_joint.mod` :2510, :2705, :2921 and :2951, and C-R decides whether they are exact.
- **The reads do not recalibrate** (finding BV3.7b): the digest reports it per leg; recalibrating inside each read (as BV's R7 does with
  `run_unconditional.sh 200` and Check RC) was not built.
- **`bv3_edit_hours_set.py` writes the speed into the `AUSPAC_LK` default in the source** rather than passing `AUSPAC_LK=<ec>` as section 10
  says, for the reason the spec gives for W4K (and the runners now clear `AUSPAC_LK` anyway). It also refuses (FOR THE PRINCIPAL) a set whose
  FULL-sample fit passes too, because employment.m would then adopt the full-sample set and never read the `HOLD_DY` edit.

## Rows for the QUEUE (fix round 2; `runs/QUEUE.md` predates the fix rounds and is not edited by the row's fixer)
`runs/QUEUE.md` stage E (written 2026-12-03 21:30) still marks these rows BLOCKED on findings the two fix rounds closed, lists `~/AUSPAC_bv3_base` as
an output, and passes `BV3_BASE_CMD="$BVCMD"`, which is judged by its exit status only and lacks the `.inc` comparison and K-INS. When the queue is
regenerated, use these rows (`$B3` = `$PR/build/BV3/tools`, `$WS` = `~/AUSPAC_devws`; set B: replace `A` by `B`). Drop the `export BVCMD=...` block
and the hand N2 line after it (B0 asserts N2 against `evidence/BV_<S>_ws_joint.sha` itself). The QUEUE's note "if D3 needed the RV104 re-cut, B0 as
built aborts at RV104" no longer holds: B0 re-cuts once itself (fix round 2, finding 2).

| id | row run | command | token | keep | min |
|---|---|---|---|---|---|
| E1 | BV3-P2b + P1b | right after D4, before anything re-syncs `$WS`: `[ "$(git hash-object $WS/auspac/model/consumption_joint.mod)" = "$(cat $EV/BV_A_ws_joint.sha)" ] && BV3_P2_SRC=$WS BV3_P2_TAG=_bv2 caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2_bv2.log 2>&1`, then `python3 $B3/bv3_natives.py --root $WS --pilot-log $EV/BV_A_ws_pilot.log --p2 $EV --tag _bv2 > $EV/BV3_P1P2_bv2.txt 2>&1` (`BV_A_ws_pilot2.log` if D3 re-cut the pin) | `BV3 PROFILE (<host>): DONE` x6, `BV3 P2: DONE (6 hosts ...)`; `BV3 CANDIDATES: DONE` in `BV3_candidates_bv2.txt` | `bv3_p2_bv2.log`, `BV3_P2_bv2_<host>.{txt,log}`, `BV3_P2_bv2_<host>_H.mat`, `BV3_P2_bv2_checkcode.log`, `BV3_P1P2_bv2.txt`, `BV3_candidates_bv2.txt` | 41 |
| E2 | BV3-B0 `[cap]` | `BV3_BASE=bv2 BV3_BV_SET=A BV3_N2=0 caffeinate -ims zsh $B3/bv3_ws_read.sh B0 > $EV/bv3_B0.log 2>&1` | `BV3 WS READ (B0): DONE`; `N2 ... PASS` in `BV3_B0_n2.txt` | `bv3_B0.log`, `BV3_B0_*`, `BV3_base_{panel.csv,paths.txt,pf_gates.txt,lr_R0_report.txt,q400_R0_report.txt,joint_hash.txt}`, `$PR/build/BV3/tmp/base/consumption_joint_bv_base.mod.keep` | 50 |
| E3 | BV3-W1 `[cap]` | `BV3_BASE=bv2 BV3_BV_SET=A caffeinate -ims zsh $B3/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1` | `BV3 WS READ (W1): DONE`; `BV3 DIGEST (W1): DONE` in `BV3_W1_digest.txt` | `bv3_W1.log`, `BV3_W1_*` | 45 |
| E4 | BV3-W2 `[cap]` | the same with `W2 pq` | `BV3 WS READ (W2): DONE`; `BV3 DIGEST (W2): DONE` | `bv3_W2.log`, `BV3_W2_*` | 45 |
| E1r | BV3-D0 | `caffeinate -ims zsh $B3/bv3_d0.sh > $EV/bv3_d0.log 2>&1` | `DEV BV3D0: DONE` in `BV3_D0.out`; `BV3 D0: DONE` (printed only when every control holds) | `bv3_d0.log`, `BV3_D0.out`, `BV3_D0_{PL1,null,PL1b}.txt`, `BV3_D0_paths.txt` | 12 |
| E2r | BV3-P2 (record) | `caffeinate -ims zsh $B3/bv3_p2.sh > $EV/bv3_p2.log 2>&1`, then `python3 $B3/bv3_natives.py --pilot-log $RD/RDRL1_ws_pilot.log --p2 $EV > $EV/BV3_P1P2.txt 2>&1` | `BV3 P2: DONE (6 hosts ...)`; `BV3 CANDIDATES: DONE` in `BV3_candidates.txt` | `bv3_p2.log`, `BV3_P2_<host>.{txt,log}`, `BV3_P2_<host>_H.mat`, `BV3_P2_checkcode.log`, `BV3_P1P2.txt`, `BV3_candidates.txt` | 40 |
| E3r | BV3-W1 `[cap]` | `BV3_N2=1 caffeinate -ims zsh $B3/bv3_ws_read.sh W1 binv > $EV/bv3_W1.log 2>&1` | `BV3 WS READ (W1): DONE`; `BV3 DIGEST (W1): DONE` | `bv3_W1.log`, `BV3_W1_*` incl. `BV3_W1_n2.txt` | 55 |
| E4r... | further OWED reads in the record-base order (W5, W3, W6, W4K, W4, then W2 as the positive control) | `caffeinate -ims zsh $B3/bv3_ws_read.sh <label> <edit>` | `BV3 WS READ (<label>): DONE` | `BV3_<label>_*` | 45 each |

Open in every row: BV3.7b (the reads do not recalibrate; the digest prints MATCHES / STALE per leg) and BV3.3 (an MC14 ratio outside (0.4, 1) is
FOR THE PRINCIPAL and refused by the edit scripts). Neither blocks a run.

## Fix round 2 (2026-12-04, the build read's STOP on row BV3)
Every finding was checked against the code it names; the spec (`specs/BV3_SPEC.md`) was not wrong and is unchanged.
1. **P2b's `dbase_updated.mat` path** (STOP, fixed). `bv3_p2.sh` pointed at `$WS/data/dbase_updated.mat`; the file is `$WS/auspac/data/` (stated:
   `ls` of both on 2026-12-04; `run_pilot.m:209`, `bv3_pac_profile.m:33`). Corrected; `bv3_pac_profile.m` deletes its `.bv3bak` after its own
   restore; the runner also restores a `.bv3bak` at the end.
2. **The RV104 re-cut never fired** (STOP, fixed). `bv3_ws_read.sh` now reads `grep -A12 "PILOT: ABORTED" | grep -q "apply_review_rows ROW RV104:
   the belief law"`, `bv_ws.sh:80`'s test. Dry run: a synthetic `:759` abort log triggers the repair; a `:757` pin-count abort does not.
3. **LR leg accepted a cut-short report** (STOP, fixed). `bv3_ws_read.sh` requires the final `^LR NEUTRALITY PROBE` token and 18 R0 SOLVED arms;
   `bv3_digest.py` clause 4 takes its arms from the base and counts NEWLY NOT SOLVED and missing rows; a bare `ABSENT` verdict now fails. Dry runs
   on copies of RDRL1's reports: identity gives NEWLY FAIL 0; eps_g unsolved gives `NEWLY FAIL 1 (eps_g NOT SOLVED)` and Q400 NEWLY MOVING 1;
   a report cut at line 300 gives `READ REPORT CUT SHORT` and 21; one wall row turned `ABSENT` gives NEWLY FAIL 1. The runner's check on the
   same copies: 18 / 17 (names eps_g) / no token.
4. **Two PASS verdicts** (anchors and units; `bv3_d0.sh` controls): no change needed.
5. **K-RKBB text** (nit, fixed): `bv3_bv_base.sh` header and this list now say the re-derivation is covered by BV's apply scripts.
6. **QUEUE.md is older than the fix rounds** (nit): not edited here (outside `build/BV3/`); the corrected rows are above.
7. **PF gate token** (nit, fixed): the report must carry its final `PF GATES (auspac` line.
8. **P2b overwrote P2's h grids** (nit, fixed): the `.mat` is named after the output.
9. **Minor nits:** `apply_BV3.py --root` accepts a copy under `build/BV3/tmp/` (fixed, dry-run above); the three MATLAB runners refuse to run off
   AC power (fixed); `~/AUSPAC_bv3_base` must be removed by hand (not fixed: outside the allowed places); P1b's repository `host_roots_pin.txt`
   (not changed: harmless).
Verification without MATLAB: `zsh -n` on the four runners, `py_compile` on the eleven Python files, a quote-parity scan of `bv3_pac_profile.m` (no
unterminated string; no lookahead character class). MATLAB has not run any of it; `checkcode` runs first inside `bv3_p2.sh`.

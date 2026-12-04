<!-- model-sha1: b7e77fdc54fb9b326ed715d153d72bcaef8b8f2a | written: 2026-12-03 | row BV (BV1 + BV2), programme OB (register 1.-1238) -->
# Row BV: run list (specs/BV_SPEC.md section 9)

Built by the row-BV coder on 2026-12-03 from `specs/BV_SPEC.md` (revision 1), then repaired by the BV fixer the same day (the build read's eight
findings and the main session's provisional decisions; see "Fixer's changes" at the end). Nothing here has been run in MATLAB. Every Python file
passed `py_compile`. Every patch and apply script was dry-run on a copy of its target in the coder's scratch folder, with the results
listed under "Dry runs" at the end. Every run below is judged by its **token**, not by its exit code. When a MATLAB run ends in
"Abnormal termination", read the lines above it first. Run one MATLAB at a time, under `caffeinate -ims`, on AC power with the lid open. Every command below that starts MATLAB, and every
`bv_ws.sh` call (whose rsync, apply and Python stretches sit between MATLAB calls), is wrapped in `caffeinate -ims`. Temporary trees go under
`build/BV/tmp/` only (`bv_lib.SCRATCH` = `build/BV/tmp/bv_scratch/`; `bv_pv.m`'s Dynare scratch `build/BV/tmp/bv_pv_scratch/`); the only
`~/AUSPAC_devws` paths are the Tier D workspace that `run_dev.sh` and `rv_post.sh` already use.

## Common preamble (every block assumes it)

```zsh
cd /Users/davidstephan/Documents/AUSPAC; unset AUSPAC_ROOT; source auspac/aux/auspac_env.sh
P=research/model_build/programmes/open_economy_beliefs_2026-12-03; B=$P/build/BV; EV=$P/evidence; mkdir -p $EV
pgrep -f 'MATLAB_R2026[a]' > /dev/null && echo "STOP: a MATLAB is running"; pmset -g batt | head -1     # must say 'AC Power'
```

## Files (all under `build/BV/`)

| file | role |
|---|---|
| `lib/bv_lib.py` | shared writers and readers: `belief_core_vals.inc` values; the twelve `AU_BS_*` laws in the joint's print form; the four PV literals term by term; the closed forms of rows MC2, MC9 and UIP; a numerical law comparison |
| `lib/bv_apply.py` | the apply harness: every anchor is a literal asserted once at `--check` and again at write time; a file that already carries `ROW BV2` is refused, and so is a new file that already exists; `selftest` checks that the writers reproduce the record's text |
| `probes/bv_est.m` | BV-P1 (R2) |
| `probes/bv_pv.m` | BV-P2 (R3) |
| `tools/bv_static.py` | R1 (no MATLAB) |
| `tools/bv_gen_scratch.py` | runs the patched generator in a scratch tree: the generator null (inside R1), and the cores of sets A and B (R3a) with K-INS |
| `patches/bv_null_patch.py`, `bv_lit_patch.py`, `bv_planted_patch.py` | Tier D `DEV_PATCH` scripts (R1 null, R6, R5) |
| `apply/apply_bv_generator.py` | `make_belief_core.py` reads `auspac/blocks/belief_core_est.json`; creates that file from `evidence/bv_est_<set>.json` |
| `apply/apply_bv_blocks.py` | the five `bc_ok` asserts and `belmap` (new helper `belief_core_source.m`); `financial.mod`'s two literals; `financial.m`'s two tables, C5 re-pointed to `belief_literals.json` (new), the C7 anchor, two report `fprintf`s |
| `apply/apply_bv_review_rows.py` | `apply_review_rows.m`: the root read from the joint (twelve 0.8954 sites), the ROW UIP constant, `eu_pid` and `eu_c` with an equality assert, the twelve `uf_t` loadings, the two literal-string asserts; the RV104 pin re-cut |
| `tools/bv_ws.sh` | R7 / R8 (`<SET> ws`) and R7b / R8b (`<SET> hy`) in `~/AUSPAC_devws` |
| `tools/bv_param_diff.py` | K-ZERO, K-GN, K-LIT, and every parameter that moved (called by `bv_ws.sh`) |
| `tools/bv_pin_recut.py` | repairs the RV104 pin from the pilot's printed laws (form only; numeric equality required) (called by `bv_ws.sh`) |
| `tools/bv_signs.py` | the `eps_i` sign legs in three regimes; the R5 ten-year check (reads the R0 SCREEN's pipe rows); the identity-level predictions for a set |
| `tools/bv_checkb_repin.py` | Check B after adoption: a dry run in R7 (W5, a report) and the landing-tail re-pin against the new mint (`--write`, disclosed in the pin) |

---

## R0 `BV_checkcode`: MATLAB, 1 min (memory 11-18: run checkcode on a new .m before running it)

```zsh
L="'$PWD/$B/probes/bv_est.m','$PWD/$B/probes/bv_pv.m'"
caffeinate -ims $AUSPAC_MATLAB -batch "fs={$L}; bad=0; for k=1:numel(fs), r=checkcode(fs{k},'-id'); for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %s:%d %s\n',fs{k},r(j).line,m); bad=1; end, end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/BV_checkcode.log 2>&1
grep -h "CC ERROR" $EV/BV_checkcode.log; grep -q "CHECKCODE DONE bad=0" $EV/BV_checkcode.log && echo R0 PASS
```
- **Log:** `evidence/BV_checkcode.log`. **Token:** `CHECKCODE DONE bad=0`.
- **Read:** any `CC ERROR` line. These files were never parsed by MATLAB, so this is their first parse.

## R1 `BV_static`: no MATLAB, 1 min

```zsh
python3 $B/tools/bv_static.py > $EV/BV_static.txt 2>&1; grep -E "^S[1-7]|^BV STATIC" $EV/BV_static.txt
```
- **Log:** `evidence/BV_static.txt`. It also writes `evidence/BV_record_literals.json`, which R3 and K-LIT read.
- **Token:** `BV STATIC: DONE`, printed only after the verdict line `BV STATIC: PASS`. A failed leg prints `BV STATIC: FAIL (...)` and then
  `BV STATIC: STOP` (no DONE after a failed control); it stops the row.
- **Read:**
  - S1: the three apply scripts pass `--check` and `SELFTEST` (9, 16 and 34 anchors: apply_bv_blocks now owns business_inv.m:56, and
    apply_bv_review_rows owns rkbb_ship at apply_review_rows.m:171 and the :948 comment, edited on K-RKBB REDERIVE only).
  - S2: the 28 satellite assignments are each found once in code, and the map scales hold.
  - S3: `GENERATOR NULL: PASS (5 of 5 files byte-identical)` (scratch tree `build/BV/tmp/bv_scratch/gen_null/`).
  - S4: the patch-writer null is byte-identical (the joint copy in `build/BV/tmp/bv_scratch/null_joint/`, not the system temp directory).
  - S5: the closed forms.
  - S6: the ownership sweep. The coder's dry run gave 57 numbers, 66 hit lines and 0 unowned. The landing tail lists `financial.m:195` and `financial.mod:428`.

## R2 `BV_est`: MATLAB, about 3 min (PROBE BV-P1)

```zsh
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$PWD/$B/probes'); bv_est" > $EV/BV_est.log 2>&1
grep -q "PROBE BV-P1: DONE" $EV/BV_est.txt && echo R2 DONE || tail -30 $EV/BV_est.log
```
- **Logs:** `evidence/BV_est.log` (console) and `evidence/BV_est.txt` (the report). **Outputs:** `bv_est_A.json`, `bv_est_B.json`, `bv_est_resid.mat`.
- **Token:** `PROBE BV-P1: DONE`.
- **Hard stops before any estimate:**
  - a unit-class bound fails (`bv_est PROVENANCE: ...`);
  - SC1 does not fail on a plant (`PROBE BV-P1: SC1 did not fail on the planted ...`).
- **Read, in order:**
  1. PROVENANCE: the source of each state. If `AU_PI_M` comes from `belief_core_dbase`, the FRAME-EXCEPTION applies.
  2. SC1-mint and SC1-sim for every row. A row that is `LAW-GENERATED` is not estimable. A `CIRCULAR` line (a regressand whose mint-frame history
     `belief_core_dbase` built from its own ported law, e.g. the AU_YHAT_DW_GAP branch, whose law residual is (1-rho_dw)*d(t-1) and so is not
     caught as law-generated) keeps that row out of both sets. Expected today: none (dbase.mat ships AU_YHAT_DW_GAP and AU_YHAT_NMK_GAP).
  3. The two `SC1 PLANT` lines, which must read `FAILS, as required`.
  4. SC2 for every row. A mismatch keeps the row out of the sets.
  5. The E1 table: t0, t_anchor, status. Also the `FOR THE PRINCIPAL` flags.
  6. The ARMS block and the IS arms. A `SHIFT > 1 SE` or a significant `phi_g` goes FOR THE PRINCIPAL (provisional decision 2026-12-03: the
     primary row keeps phi_g and rho_g PORTED under the AU_G_GAP frozen-state verdict; the G-FREE arm is a read only).
  7. READ (i), `a1_i` free.
  8. E2 SUR, which is a read only.
  9. SC3: any `SIGN DIFFERS` against the reference OLS column.
  10. ADOPTION SETS.
- **If set A has no ESTIMATED coefficient** (`grep -c '"ESTIMATED"' $EV/bv_est_A.json` is 0), the row's verdict is NOT ADOPTED. Run R3 for the ported controls and R5, and skip R3a for A and R6 to R8.

## R3a `BV_gen`: no MATLAB, under 1 min per set (it must run before R3)

```zsh
for S in A B; do grep -q '"status": "ESTIMATED"' $EV/bv_est_$S.json && python3 $B/tools/bv_gen_scratch.py $S > $EV/BV_gen_$S.out 2>&1; done
grep -hE "K-INS|BV GEN SCRATCH|NOTE" $EV/BV_gen_*.out
```
- **Logs:** `evidence/BV_gen_<S>.out` and `evidence/BV_gen_<S>/generator.log`. **Outputs:** the five `.inc` files in `evidence/BV_gen_<S>/`. The scratch tree is `build/BV/tmp/bv_scratch/gen_<S>/`.
- **Tokens:** `K-INS <S>: PASS`, then `BV GEN SCRATCH <S>: DONE`. A K-INS FAIL prints `BV GEN SCRATCH <S>: STOP` instead of DONE and stops the row (BV_SPEC section 7).
- **Read:** the values that moved. A `NOTE: negative value(s)` line means the print form of that slot in the pilot is uncertain; R7 repairs the pin if needed.

## R3 `BV_pv`: MATLAB, about 5 min (PROBE BV-P2)

```zsh
caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$PWD/$B/probes'); bv_pv" > $EV/BV_pv.log 2>&1
grep -q "PROBE BV-P2: DONE" $EV/BV_companion.txt && grep -E "^K-PV|^K-RKBB|^SPECTRAL WALL|COMPANION CONTROL|PLANTED SCALE|CONTROLS at|spectral radius|FILTER MISS|FOR THE PRINCIPAL" $EV/BV_companion.txt \
  || { grep -h "PROBE BV-P2: STOP" $EV/BV_companion.txt; tail -30 $EV/BV_pv.log; }
for S in A B; do [ -s $EV/BV_literals_$S.json ] && python3 $B/tools/bv_signs.py predict $EV/BV_literals_$S.json; done
```
- **Logs:** `evidence/BV_pv.log` and `evidence/BV_companion.txt`. **Outputs:** `BV_literals_{PORTED,A,B,PLANT_A1}.json`, written only when K-PV passes. The Dynare scratch is `build/BV/tmp/bv_pv_scratch/aux_bv_<set>/`.
- **Token:** `PROBE BV-P2: DONE`, printed only when K-PV passes; a failed control prints `PROBE BV-P2: STOP (K-PV FAIL ...)` instead.
  **Verdicts:** `K-PV: PASS|FAIL`, `K-RKBB <SET>: PASS|REDERIVE|FAIL` and `SPECTRAL WALL <SET>: PASS|FAIL`.
- **Stop rules:**
  - K-PV FAIL stops the row: no literal is re-derived.
  - **K-RKBB (provisional decision 2026-12-03).** Inside the w window [0.1521, 0.2371]: PASS, 0.0442 kept. Outside: REDERIVE. The set ships
    `au_rkb_i10y*(0.25 + 0.75*w)` to 4 decimals (`rkbb_ship` in the JSON). `apply_bv_blocks.py` types it at business_inv.m:56 and
    `apply_bv_review_rows.py` at apply_review_rows.m:171 (rkbb_ship), so business investment re-mints on it in the pilot. This is disclosed. K-RKBB FAIL
    (the re-derived literal would itself miss a 10 % wall) is the only K-RKBB refusal.
  - SPECTRAL WALL FAIL (radius >= 1) refuses the set: `bv_ws.sh` W0 and both apply scripts check it.
  - A FILTER MISS (radius >= 0.99, kappa_pi < 0, a non-monotone believed-rate response) is NOT a stop (provisional decision 2026-12-03):
    the `FILTER MISS` lines name each adopted row's reversion effect and the `FOR THE PRINCIPAL` line the responsible row.
- **Read:**
  - The ported CONTROLS line: AU_PV_I and AU_PV_FRB to 5e-13; AU_PV_I_UIP and AU_PV_PID to 1e-9; the MC2, MC9 and UIP closed forms.
  - The COMPANION CONTROL for every set.
  - The PLANTED SCALE CONTROL, within 1 %.
  - The spectral radius of each set (the wall is < 1) and the three retention filters (reported only).
  - The Lyapunov sd against the data sd.
  - The sustained and discounted responses.
  - The re-derived literals and the ROW UIP constant.
  - `w`, the two reduced forms and the shipped user-cost literal for each set (`K-RKBB <SET>: ... the set ships ...`).
  - READ_LIVE_RULE, the read for the principal.

## R4 `NULL_BV`: Tier D MCE, 4 min, CONDITIONAL

Run it only when the record's cached panel is missing (for example, if the record moved):
```zsh
REC=$(git hash-object auspac/model/consumption_joint.mod | cut -c1-12); ls ~/AUSPAC_devws/devcache/record_${REC}_R200_M100_R0MCE_all.csv 2>/dev/null \
 || DEV_MCE=1 DEV_SKIP_LR=1 DEV_PATCH=$PWD/$B/patches/bv_null_patch.py caffeinate -ims zsh auspac/run_dev.sh NULL_BV > $EV/NULL_BV.out 2>&1
```
- **Log:** `evidence/NULL_BV.out`. **Token:** `DEV NULL_BV: DONE`. Also read `edited joint ... (0 line(s) changed)`: the null patch is byte-identical.
- **Read:** the `DEV PANEL DIFF` line, which must report 0 cells moved.

## R5 `BV_plant`: Tier D (R0), 2.5 min (the planted-model control)

```zsh
rm -f $EV/BV_plant_ct_r0.txt     # a stale copy must never be read as this run's screen
DEV_PATCH=$PWD/$B/patches/bv_planted_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_plant > $EV/BV_plant.out 2>&1
grep -q "DEV BV_plant: DONE" $EV/BV_plant.out && cp ~/AUSPAC_devws/auspac/probes/class_table_r0_screen.txt $EV/BV_plant_ct_r0.txt \
  && python3 $B/tools/bv_signs.py i10y $EV/BV_plant_ct_r0.txt $EV/BV_literals_PLANT_A1.json auspac/probes/class_table_report.txt \
  || echo "R5 STOP: no 'DEV BV_plant: DONE', or the screen could not be read (read $EV/BV_plant.out)"
```
- **Log:** `evidence/BV_plant.out`. The patch prints `BV PLANT PREDICTION`. **Tokens:** `DEV BV_plant: DONE` and `PLANT I10Y: PASS|FAIL`.
- **Read:** the R0 `eps_i` ten-year response must peak at Q1 and equal `0.03 + 0.97*h_i(0.85)` to within ±0.002. It must also FALL from the record's +0.2296.
  - dev_panel's R0 legs carry no ten-year, so the R0 class table (run_dev phase 1) is the instrument. Its dump
    `class_table_r0_screen.txt` is pipe-delimited (`R0SCREEN | eps_i | i10y_ann_pp | <val> | <q> | <lead> | <leadq>`,
    `class_table_probe.m:276-284`), with no `-- eps_i (` block; `bv_signs.py i10y` reads that row and requires the dump's
    `CLASS TABLE R0 SCREEN: DONE` token. The record's value comes from the full report's block.
  - A FAIL means the literal channel does not behave as derived; stop before R6.

## R6 `BV_A_lit`: Tier D MCE, 4 min (set A's laws and literals, the OLD minted h)

```zsh
DEV_MCE=1 BV_SET=A DEV_PATHS=$PWD/$EV/BV_A_lit_paths.txt DEV_PATCH=$PWD/$B/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_A_lit > $EV/BV_A_lit.out 2>&1
grep -E "BV LIT PATCH|PREDICTED|edited joint|record dev panel|DEV PANEL DIFF|DEV BV_A_lit" $EV/BV_A_lit.out
```
- **Log:** `evidence/BV_A_lit.out`, plus the variant panel and paths in the workspace ledger and `evidence/BV_A_lit_paths.txt`. **Token:** `DEV BV_A_lit: DONE`.
- **Hygiene:** the record panel is CACHED, or `edited joint ... (0 line(s) changed)` on the record step (`run_dev.sh:31-33`).
- **Read against BV_SPEC section 5:**
  - The R0 `eps_i` RER peak should scale with the AU_PV_FRB rate-loading ratio that the patch prints (±15 %).
  - The R0 `eps_i` cells for GDP, consumption, investment, unemployment and CPI keep their signs (±25 %).
  - MCE cells move only through the ten-year rate (±5 %).
  - The LR mini has 4 arms.
- **Disclosed:** `au_sp_rho` and the R0 reference histories are the record's (Tier D does not run the pilot). R7 settles both.

## R7 `BV_A_ws`: workspace pilot, about 45 min (set A; only if R3 gave `K-RKBB A: PASS|REDERIVE` and `SPECTRAL WALL A: PASS`)

```zsh
caffeinate -ims zsh $B/tools/bv_ws.sh A ws > $EV/BV_A_ws.out 2>&1; grep -E "^\[|K-(ZERO|GN|LIT)|WALL|W3E|STOP|DONE|TRACED|CHECK B" $EV/BV_A_ws.out
```
- **Logs (all `evidence/BV_A_*`):** `ws.out`, `apply.log`, `checkcode.log`, `ws_pilot.log` (and `ws_pilot2.log` with `pin_recut.txt` if RV104 forced one re-cut), `pilot_rows.txt`, `recal.log`, `rc.txt`, `param_diff.txt`, `ws_joint_diff.txt`, `checkb.txt`, `checkb_repin_dry.txt`, `panel.csv`, `panel_diff.txt`, `paths.txt`, `pf_gates.txt`, `lr_mini.log`, `q400_R0.log`, `lr_R0_report.txt`, `q400_R0_report.txt`, `lr_diff.txt`, `q400_diff.txt`.
- **W3 RV104 repair:** `run_pilot.m:230-231` prints `PILOT: ABORTED` and THEN the error report, so `bv_ws.sh` looks AFTER the token
  (`grep -A12`) for `apply_review_rows ROW RV104: the belief law`. The pin-count assert at `apply_review_rows.m:757` is not repairable and
  stops the run. A stop message prints the 8 lines after the token, which is where the failing assert is.
- **Token:** `BV WS A ws: DONE`. Any `BV WS A ws: STOP -- <line>` is the failing clause.
- **Read, line by line:**
  - The pilot gate.
  - `pilot_rows.txt`: rows 2.2, MC5 and UIP print `w`, the reduced forms and the root; MC14 and MC15 must not abort.
  - Check RC.
  - K-ZERO, K-GN, K-LIT. K-GN (a): a moved growth-neutrality scalar is TRACED and REPORTED when a parameter on its host equation moved too.
    Dynare builds the scalar from the host's own ECM/AR polynomial and beta only (`pac-tools/hVectors.m:70`), never from the companion. Only an
    UNTRACED move fails. K-GN (b) is every gap component's identity. K-LIT reads the shipped user-cost literal: it is exempt on K-RKBB PASS, and on
    REDERIVE business_inv.m:56 and rkbb_ship must both equal the set's `rkbb_ship`.
  - Check B in the workspace (`checkb.txt`, a REPORT) and the re-pin dry run (`checkb_repin_dry.txt`: which rows the adoption moves and which
    are the record's own pre-existing ratchet slack; on the record today 3 of 6 rows are slack: ih, c, n_nm).
  - Every parameter that moved (`param_diff.txt`; a host whose vector did NOT move is flagged).
  - `panel_diff.txt`.
  - WALL W1, W2 and W3e (with the R492 floor), read line by line (memory 11-13: D5 does not read W1).
  - The eighteen R0 long-run arms at Q200 against RDRL1 (no new FAIL) and Q400 (no new drift). W8 stops unless each mini's report exists
    with its closing `^LR NEUTRALITY PROBE` line, the right `T=` and `ARMS (18)`, and `lr_diff.py` read both reports. `run_mini.sh:71`
    deletes the report first, so a report that passes this check was written by this run.

## R7b `BV_A_hy`: same workspace, about 20 min (only after R7 is DONE)

```zsh
caffeinate -ims zsh $B/tools/bv_ws.sh A hy > $EV/BV_A_hy.out 2>&1; cat $EV/BV_A_hy.out | cut -c1-220
```
- **Logs (all `evidence/BV_A_*`):** `classtab.log`, `class_table.txt`, `scoreboard.txt`, `signs.txt`, `diff3.txt`.
- **Token:** `BV WS A hy: DONE`, printed only when every artefact is present: the scoreboard's `THREE-REGIME SCOREBOARD:` line, a `SIGN LEGS:` line and
  `CLASS DIFF3:`. **Verdict:** `SIGN LEGS: PASS`. `K-HY: FAIL` means the set is not adopted. It is a verdict on a complete measurement.
- **Read:**
  - The scoreboard's D1 (every standard shock solves) and the HY no-shock lines.
  - The sign legs in R0, MCE and HY.
  - `diff3.txt`, the class table in three regimes against the record, judged against the bands of BV_SPEC section 5.
- **Note:** the recalibration and Check RC that BV_SPEC puts in R7b ran in R7 W4.

## R8 / R8b `BV_B_ws` / `BV_B_hy`: only if set A fails a clause other than K-PV or K-INS, and `K-RKBB B: PASS|REDERIVE` with `SPECTRAL WALL B: PASS`

```zsh
[ -s $EV/BV_gen_B/belief_core_vals.inc ] && DEV_MCE=1 BV_SET=B DEV_PATCH=$PWD/$B/patches/bv_lit_patch.py caffeinate -ims zsh auspac/run_dev.sh BV_B_lit > $EV/BV_B_lit.out 2>&1   # optional R6 for B, 4 min
caffeinate -ims zsh $B/tools/bv_ws.sh B ws > $EV/BV_B_ws.out 2>&1      # about 45 min; re-syncs the workspace (set A's state is discarded)
caffeinate -ims zsh $B/tools/bv_ws.sh B hy > $EV/BV_B_hy.out 2>&1      # about 20 min
```
- **Tokens:** `BV WS B ws: DONE` and `BV WS B hy: DONE`. Read them as for R7 and R7b. If B fails, the verdict is NOT ADOPTED, with the failing line.

**MATLAB total if A passes:** about 85 min.
- R0: 1
- R2: 3
- R3: 5
- R5: 2.5
- R6: 4
- R7: 45
- R7b: 20
- R4: 4, only if the cache is gone

The spec estimated 70 min. The difference comes from the recalibration moved into R7 and the eighteen-arm long-run reads at two horizons.
The fixer's changes add no MATLAB minutes. R7 W5's Check B report and re-pin dry run are Python, a few seconds. A K-RKBB REDERIVE set
re-mints business investment inside R7's own pilot, so it adds no run. The landing-tail Check B re-pin is Python, under a minute.

---

## Departures from BV_SPEC, each deliberate

1. **The companion control's D on `dln_pcom` is 1/100, not 1.** The satellite's `dln_pcom` is in PERCENT and dd's `AU_DPCOM` in FRACTION, so the dd cell (PI, DPCOM) is 100·γ_oil. With D = 1 the control would fail on a correct map. [stated: `belief_core_eqns.inc:77`, `aux_consumption.mod:192`]
2. **Unit-class bounds:** asserted for the eleven states the estimable rows read. `AU_DPCOM`'s upper bound is 0.5, not 0.1, since it is a quarterly log change of commodity prices (a ×100 error gives sd ≈ 5). `AU_G_GAP`, `AU_PIBAR` and the two lag states are printed with a WARN. None of those four is a regressand of an adoptable row, and AU_PIBAR is a level filter.
3. **Set B is row-level:** a row of A is in B when one of its ESTIMATED coefficients has |t_anchor| ≥ 1.96, and the row is then adopted whole (BV_SPEC section 7, "a row is adopted whole").
4. **R89's re-fit imposes all insignificant coefficients at once** and repeats until the set is stable.
5. **The residual covariance for the Lyapunov moments** drops 2020Q1 to 2021Q4, consistent with the primary dummies.
6. **R5 reads the R0 class table, not dev_panel paths:** dev_panel's R0 legs have no ten-year leg [stated: `dev_panel.m:44`, `:56`].
7. **Check RC runs in R7** (after the pilot), not in R7b, so no leg of R7 reads a stale launch calibration (memory 11-15).
8. **The RV104 pin is predicted, then verified.** Dynare orders a commutative product by node age, so the joint's print form of a law with a new value is predictable, except for a negative value's parenthesisation. `apply_bv_review_rows.py` writes the predicted lines. `bv_ws.sh` repairs a miss once from the pilot's `model.inc`, and only when the laws are numerically equal. A null run of the predictor reproduces today's ten pin lines and twelve joint lines exactly.
9. **Additions beyond the spec's table:**
   - `financial.m` also asserts `r32_coef` against `belief_literals.json`.
   - `apply_review_rows.m:772`'s comment, which quotes the MC9 value, is re-worded, since it sits on the ownership sweep.
   - `:773` is owned but unchanged, because ROW MC2's value does not depend on the core.

## Landing tail: the Check B re-pin (provisional decision 2026-12-03)

Run this after the adoption lands in the live tree, on that tree, once:
```zsh
python3 $B/tools/bv_checkb_repin.py --root $PWD --set A --write > $EV/BV_checkb_repin.txt 2>&1; tail -1 $EV/BV_checkb_repin.txt
```
- **Token:** `CHECKB REPIN: DONE`. It is printed only after the re-pinned tree prints `CHECK B: PASS`; otherwise `CHECKB REPIN: STOP`.
- What it does: it keeps every comment line of `belief_fidelity_pin.txt` (the PIN-CLASS header among them), replaces each data row with the
  measured one, and writes a `# ROW BV2 RE-PIN` line carrying the superseded rows. It is a SELF-CONSISTENCY pin, not a fidelity gain, and it is disclosed.
- The checker's NC4 opens a temporary file, so TMPDIR is pointed at `build/BV/tmp/`.

## Not built, and why

- **Landing-tail items (BV_SPEC section 10), listed and not built:**
  - Check B's verdicts file (`belief_fidelity_verdicts.txt`): the pin re-pin is built (above), but no verdict row is changed by it;
  - `nc_m3c_control.py` and `nc_m4b_control.py`;
  - the provenance rows for the `bc_*` values;
  - the typed literals of `auspac/probes/m1_prestage_probe.m` and `rkb_channel_probe.m`;
  - the comments at `financial.m:195` and `financial.mod:428`;
  - the disclosures.
- **Read (ii), "the believed rule set to the live rule":** no estimation was built for it. `bv_pv.m` computes its companion, literals and K-RKBB as set READ_LIVE_RULE, if `au_taylor_rho`, `au_taylor_pi_r` and `au_taylor_u_r` are numeric literals in the joint. Nothing applies it.
- **Not re-pointed, flagged for WF-2 [inferred harmless]:**
  - `consumption.m`'s C-T16b re-derives the AU_PV_YH legs from `pprod`, not from the adopted core. Its written belief-state legs are zero, so the adopted core changes nothing it asserts, unless the income law reads a belief state.
  - `belief_core_dbase.m` keeps `pprod('rho_nmk')` and `pprod('rho_dw')` in its construction branches (dead when the dbase ships those series; `consumption.m` reads `AU_YHAT_DW_GAP` from the dbase before the call, so that branch is dead today).

## Dry runs by the coder (no MATLAB)

| check | result |
|---|---|
| `bv_static.py` on the live tree | `BV STATIC: PASS` (S1 to S7) |
| `bv_gen_scratch.py null` | 5 of 5 files byte-identical |
| a fabricated set A applied with all three apply scripts to a scratch copy of the targets | every edit applied; a second apply was refused; `git diff`-style reviews were read |
| `bv_lit_patch.py` and `bv_planted_patch.py` on copies of the joint | the twelve laws, four literals and `au_uip_us_x` rewritten in the record's form |
| `bv_param_diff.py` with the record against itself | K-ZERO, K-GN (6 gap components) and K-LIT all PASS |
| `bv_signs.py signs` on the live class table | PASS |
| `bv_pin_recut.py` against the live `model.inc` | NOT NEEDED |
| heuristic MATLAB lexer on `bv_est.m`, `bv_pv.m` and the patched block files | no unterminated string or unbalanced bracket |
| `apply_review_rows.m` and the block files after the dry-run apply | no new lexer finding; block/end balance unchanged |

## Fixer's changes (2026-12-03, after the independent build read returned STOP)

Each finding of `evidence/wf1_result.json` rows[key=BV].build_findings was checked against the build files and the code they target. All eight are
confirmed and fixed.

| # | finding | fix |
|---|---|---|
| 1 | R5: `bv_signs.py i10y` parsed the R0 SCREEN as a full report | `screen_leg()` reads the `R0SCREEN \| eps_i \| i10y_ann_pp \| val \| q` row and requires `CLASS TABLE R0 SCREEN: DONE`; a full report is still read by block. R5 deletes the old copy first and runs the reader only after `DEV BV_plant: DONE` |
| 2 | RV104 re-cut never fired (`grep -B8` before `PILOT: ABORTED`) | `grep -A12 ... \| grep -q "apply_review_rows ROW RV104: the belief law"` (the error follows the token, `run_pilot.m:230-231`); the stop message shows `-A8` |
| 3 | `apply_bv_review_rows.py` selftest read `L.REPO`, so it refused in the LAND order | selftest and anchors read `--root` only; the pin null rebuilds the record laws from root's vals via `bv_lib.read_ref_vals` (an overlaid line returns its `reference <v>`) |
| 4 | K-GN (a) was stricter than the spec | a moved scalar is TRACED (and reported) when a parameter on its host equation moved; only an UNTRACED move fails. The trace rests on the fact that Dynare's correction depends on the host's ECM/AR and beta only (`hVectors.m:70`) |
| 5 | W8 had no token check | `lr_ok`: the report exists, has its closing `^LR NEUTRALITY PROBE` line, `T=<h>,` and `ARMS (18)`; `lr_diff.py`'s summary line is required |
| 6 | sleep cover | R0's checkcode, `bv_ws.sh` W2's checkcode and every `bv_ws.sh` launch are now under `caffeinate -ims` |
| 7 | DW-row circularity unguarded | `bv_est.m`: a row whose regressand's history `belief_core_dbase` built is `CIRCULAR`, out of both sets and the SUR read; PIM under the FRAME-EXCEPTION excepted |
| 8 | S4 used the system temp directory | S4's copy goes in `build/BV/tmp/bv_scratch/null_joint/`; `bv_gen_scratch.py`, R1's S3 and `bv_pv.m` default to `build/BV/tmp/` as well (the run contract) |

**Also fixed under the run contract** (no DONE after a failed control): `bv_static.py` prints `BV STATIC: STOP` on a failed leg; `bv_gen_scratch.py`
prints `STOP` after a failed generator null or K-INS; `bv_pv.m` prints `PROBE BV-P2: STOP` after K-PV FAIL; `bv_ws.sh hy` requires its three
artefacts before DONE.

**Provisional decisions built in** (main session 2026-12-03; BV_SPEC section 11 records each):

- **K-RKBB.** Outside the w window, `bv_pv.m` returns REDERIVE with `rkbb_ship`. `apply_bv_blocks.py` (business_inv.m:56) and
  `apply_bv_review_rows.py` (rkbb_ship and the :948 comment) type it, `bv_ws.sh` W0 accepts it, and `bv_param_diff.py` K-LIT checks it.
- **G-FREE.** Already built. The primary row keeps phi_g and rho_g ported, and a significant G-FREE phi_g prints FOR THE PRINCIPAL. Unchanged.
- **System filters.** `SPECTRAL WALL` (radius < 1) is the only automatic wall; `bv_ws.sh` W0 and both apply scripts check it. A filter miss is
  reported with each row's reversion effect and the responsible row, FOR THE PRINCIPAL (`bv_pv.m` `local_resp`).
- **Check B.** `tools/bv_checkb_repin.py`: a dry run in R7 W5 and a `--write` landing-tail re-pin, disclosed in the pin file.
- BV3's base (BV-re-minted vs record) belongs to row BV3 and is not built here.

**Fixer's dry runs (no MATLAB; every scratch under `build/BV/tmp/`)**

| check | result |
|---|---|
| `py_compile` on every `.py`; `zsh -n bv_ws.sh` | clean |
| `bv_static.py --out build/BV/tmp/static_out` | S1 to S7 PASS (9, 16, 34 anchors), `BV STATIC: DONE` |
| the LAND order (generator, make_belief_core, blocks, review rows) on a copy of the targets (`tmp/land/tree`), fabricated set A with w 0.25 (REDERIVE, ships 0.0478), root 0.9612345678901234 | all four applied; review-rows SELFTEST PASS on the regenerated vals with the record pin; the old logic (set values vs record pin) gives False; with the reference markers stripped the selftest fails (negative control); a second apply is REFUSED; business_inv.m:56, rkbb_ship and :948 carry 0.0478 |
| `bv_gen_scratch.py A` on the same set | K-INS A PASS, DONE; its five files byte-identical to the tree's regeneration (the W2 cmp) |
| `bv_param_diff.py` record vs record | K-ZERO, K-GN (0 traced, 0 untraced), K-LIT PASS, exempt 0.0442 |
| `bv_param_diff.py` on a planted workspace (binv GN + au_ecm_pac_binv moved; ih GN alone moved) | binv TRACED (reported), ih UNTRACED, so K-GN FAIL, as designed |
| `bv_signs.py i10y` on a 208-row R0 SCREEN (`review_fixes_workflow_2026-10-27/evidence/rvx2`) | read the `eps_i \| i10y_ann_pp` row (+0.2062 @Q2, a pre-MC5 screen); without the DONE token it errors; a full report is still read by block |
| `bv_checkb_repin.py --root <repo>` (dry) | DRY RUN DONE: 3 of 6 rows differ, 0 moved by the adoption (the record's own slack: ih, c, n_nm) |
| `bv_checkb_repin.py --write` on a scratch tree with a planted ib_nm pin (Check B FAIL before) | re-pinned, `CHECK B: PASS`, `CHECKB REPIN: DONE`; PIN-CLASS header kept, disclosure line written |
| heuristic MATLAB lexer on `bv_est.m` and `bv_pv.m` after the edits | no unterminated string or unbalanced bracket; no new `regexprep`, and no lookahead character class |

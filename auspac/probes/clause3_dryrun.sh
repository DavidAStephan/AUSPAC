#!/bin/zsh
source "$(cd "$(dirname "$0")" && pwd)/../aux/auspac_env.sh"   # ROW DB7.1: the one config file (AUSPAC_MATLAB, AUSPAC_DYNARE, AUSPAC_ROOT)
# clause3_dryrun.sh — THE CLAUSE-3 DRY RUN (completion workflow T0.1, research/model_build/dd_twin_port/lean/ROW_T0.md).
#
# ⛔⛔ A PROBE, NEVER EVIDENCE. It mints no .done token, so check_stage S1 gives it no battery relief,
# and a row may NEVER be sealed on it. It answers ONE question cheaply -- "will this stage kill on
# clause 3?" -- before a ~17-minute battery is spent finding out.
#
# ⛔ WHY IT RUNS THE PILOT (the workflow's §F recipe did not, and was wrong as written).
# run_equivalence_battery.m recompiles the TRACKED auspac/model/consumption_joint.mod. A stage edits
# blocks/*.mod, blocks/*.m or data/, and the joint .mod is re-aggregated from those only by
# run_pilot.m (build_joint); auspac_baseline.m reads data/dbase_updated.mat, also a pilot output. So an
# equivalence-only run on a block-editing stage SCORES HEAD'S MODEL and reports "no kill". That form
# survives here only as --equiv-only, the NEGATIVE CONTROL, and it prints STALE when it applies.
#
# WHAT IT DOES NOT MEASURE, printed on every run: clause 1 beyond the pilot gate (PF solvability,
# pf_termpe refusals, fx_ok R0/PF/HY, the fx_phase ratchets, BGP), clause 4 (the row's own controls)
# and clause 5 (Check H). A dry-run PASS is "no clause-3 kill", never "the stage lands".
#
# RESTORE, STATED EXACTLY (verifier reads 1 and 2, row T0). BEFORE the run it tars, as working-tree
# content: every TRACKED file under auspac/, every UNTRACKED non-ignored file already there (a stage's
# own new files -- so a pilot that rewrites one is reverted too), and every GITIGNORED .mat already there.
# After the run, every one of those whose content changed OR WHICH IS GONE is extracted back, mtime included (so a
# restored report does not masquerade as a fresh one -- trap 43). UNTRACKED non-ignored files the run
# CREATED are listed and removed. GITIGNORED .mat files the run CREATED are listed and LEFT (a battery
# creates them too). Logs and the Dynare build dirs are left rebuilt. Anything changed OUTSIDE auspac/
# shows as a git-status RESIDUE and is never touched. Never git checkout / restore / stash.
#
# ⛔ DO NOT EDIT OR CREATE ANY FILE UNDER auspac/ WHILE A DRY RUN IS IN FLIGHT: the restore reverts
# every tracked file whose content changed during the run and deletes every file the run "created".
# ⚠ IT SCORES CLAUSE 3 WITH clause3_scan.py AS THAT FILE STANDS -- it inherits that scorer's coverage,
# including any class of flip the scorer does not examine.
#
# USAGE:  zsh auspac/probes/clause3_dryrun.sh [--keep] [--equiv-only] [--watch shock/leg ...]
#   --keep        leave the run's outputs on the tree (e.g. to follow with the real battery)
#   --equiv-only  §F's recipe, kept ONLY as the negative control
#   --watch       passed to clause3_scan.py: pre-registered kill risks, printed whether or not they move
#   --probe FILE  a MATLAB run-file run after the pilot on the stage-applied model (row M11); it receives
#                 C3DRY_OUT and must write there. A failed/aborted probe => exit 3, NO VERDICT
# OUTPUT: stdout, plus the run's logs and post-run CSVs in $C3DRY_OUT (default: a fresh mktemp dir,
#         printed). It writes no dated evidence file into the repo, by default or otherwise.
# EXIT:   0 no clause-3 kill · 1 clause-3 kill · 2 usage/refusal/snapshot failure · 3 NO VERDICT: the pilot
#         or the equivalence battery failed, aborted or DID NOT RUN (a non-zero exit status, ABORTED, a report
#         no newer than the run's snapshot, or a pilot gate report not ending `ALL PASS` -- pilot_gate.m writes
#         `PILOT GATE: FAIL` WITHOUT erroring), the scored .mod is not the one on disk, --equiv-only is STALE,
#         a leg count is unread or unequal or a shock contributed no legs, or the scanner's exit code and its
#         own printed line disagree. Each is forced by clause3_dryrun_selftest.sh.
set -u
cd "$(dirname "$0")/../.." || exit 2
# C3DRY_MATLAB overrides the binary ONLY to exercise the failure paths (e.g. /usr/bin/false, /usr/bin/true).
M=${C3DRY_MATLAB:-$AUSPAC_MATLAB}
# C3DRY_SCANNER overrides the scorer ONLY for clause3_dryrun_selftest.sh's disagreement path.
SCAN=${C3DRY_SCANNER:-auspac/aux/clause3_scan.py}
# ⚠ NOT `WATCH`: that is a zsh SPECIAL parameter (a scalar tied to the `watch` array), and assigning
# an array to it killed this script's first run at this line, before its snapshot (row T0, D1).
KEEP=0; EQONLY=0; WATCHLEGS=(); PROBE=''
while (( $# )); do
  case $1 in
    --keep) KEEP=1 ;;
    --equiv-only) EQONLY=1 ;;
    # ROW M11: a MATLAB run-file executed AFTER the pilot, on the stage-applied model, BEFORE the restore.
    # It gets C3DRY_OUT so its report lands OUTSIDE auspac/ (the restore removes files the run created).
    --probe) shift; PROBE=${1:-}
             [[ -n $PROBE && -f $PROBE ]] || { echo "clause3_dryrun: --probe file not found: $PROBE"; exit 2; } ;;
    --watch) shift; while (( $# )) && [[ $1 != --* ]]; do WATCHLEGS+=("$1"); shift; done; continue ;;
    *) echo "clause3_dryrun: unknown argument $1"; exit 2 ;;
  esac
  shift
done
if pgrep -f MATLAB_R2026a >/dev/null; then
  echo "clause3_dryrun: REFUSING -- a MATLAB process is already running (one process at a time)"; exit 2
fi
OUT=${C3DRY_OUT:-$(mktemp -d "${TMPDIR:-/tmp}/c3dry.XXXXXX")}
mkdir -p "$OUT"
JM=auspac/model/consumption_joint.mod
DB=auspac/data/dbase_updated.mat
T0=$(date +%s)

banner() {
  echo "⛔ PROBE, NEVER EVIDENCE -- no .done token is minted; a row is never sealed on this output."
  echo "   MEASURED: the pilot gate, clause 3 (clause3_scan), clause 2's TOTALGAP/INSIDE ratchets (check_equivalence)."
  echo "   NOT MEASURED: PF solvability, pf_termpe, fx_ok R0/PF/HY, fx_phase, BGP (clause 1); clause 4; Check H (clause 5)."
}

# ---- snapshot ---------------------------------------------------------------------------------
# tracked files, PLUS every gitignored .mat already present (the pilot rewrites blocks/*_mint.mat, the
# blocks' Output/*_results.mat, data/dbase.mat, data/supply_calib.mat, data/dbase_updated.mat). Logs and
# the Dynare build dirs are left rebuilt -- a battery regenerates them -- and that is printed.
{ git ls-files -z auspac
  git ls-files -z --others --exclude-standard auspac
  git ls-files -z --others --ignored --exclude-standard auspac | tr '\0' '\n' | grep '\.mat$' | tr '\n' '\0'
} > "$OUT/tracked.lst"
git ls-files --others --ignored --exclude-standard auspac | grep '\.mat$' | sort > "$OUT/ignmat_pre.lst"
ZPRE=$(python3 auspac/aux/check_equivalence.py 2>&1 | grep -m1 '^CHECK Z')
tar -cf "$OUT/pre.tar" --null -T "$OUT/tracked.lst" 2>/dev/null || { echo "clause3_dryrun: snapshot tar FAILED"; exit 2; }
xargs -0 shasum < "$OUT/tracked.lst" > "$OUT/pre.sha"
git ls-files --others --exclude-standard auspac | sort > "$OUT/untracked_pre.lst"
git status --porcelain > "$OUT/status_pre.txt"
[[ -f $DB ]] && cp -p "$DB" "$OUT/dbase_pre.mat"
HEAD_JM=$(git rev-parse HEAD:$JM)
PRE_JM=$(git hash-object $JM)
SRC_DIRTY=$(git status --porcelain -- auspac/blocks auspac/data auspac/model auspac/simulation auspac/*.m | grep -v "consumption_joint" | wc -l | tr -d ' ')

restore() {
  (( KEEP )) && { echo "  --keep: the run's outputs are LEFT on the tree (pre-run tar: $OUT/pre.tar)"; return; }
  xargs -0 shasum < "$OUT/tracked.lst" > "$OUT/post.sha" 2>/dev/null
  # every snapshotted path whose hash CHANGED **or which is GONE** (verifier read 3, row T0: the first form
  # read only diff's '>' lines, so a file the run DELETED -- the pilot rmdirs block build dirs that hold
  # snapshotted gitignored .mat files -- was never put back, and git status cannot show an ignored file)
  local changed; changed=$(awk 'NR==FNR { h=$1; $1=""; sub(/^ +/,""); post[$0]=h; next }
                                 { h=$1; $1=""; sub(/^ +/,""); if (!($0 in post) || post[$0] != h) print $0 }' \
                               "$OUT/post.sha" "$OUT/pre.sha")
  if [[ -n $changed ]]; then
    echo "$changed" | tr '\n' '\0' > "$OUT/changed.lst"
    tar -xpf "$OUT/pre.tar" --null -T "$OUT/changed.lst"
    echo "  RESTORED $(echo "$changed" | wc -l | tr -d ' ') file(s) (tracked, plus pre-existing gitignored .mat) from the pre-run tar (mtimes preserved)"
  fi
  git ls-files --others --exclude-standard auspac | sort > "$OUT/untracked_post.lst"
  local created; created=$(comm -13 "$OUT/untracked_pre.lst" "$OUT/untracked_post.lst")
  if [[ -n $created ]]; then
    echo "  REMOVING $(echo "$created" | wc -l | tr -d ' ') file(s) the run created:"; echo "$created" | sed 's/^/    /'
    echo "$created" | while read -r f; do rm -f -- "$f"; done
  fi
  git ls-files --others --ignored --exclude-standard auspac | grep '\.mat$' | sort > "$OUT/ignmat_post.lst"
  local newign; newign=$(comm -13 "$OUT/ignmat_pre.lst" "$OUT/ignmat_post.lst")
  if [[ -n $newign ]]; then
    echo "  ⚠ LEFT IN PLACE -- gitignored .mat file(s) this run CREATED (a battery creates them too):"; echo "$newign" | sed 's/^/    /'
  fi
  if [[ -f $OUT/dbase_pre.mat ]] && ! cmp -s "$DB" "$OUT/dbase_pre.mat"; then
    cp -p "$OUT/dbase_pre.mat" "$DB"; echo "  RESTORED $DB (gitignored; the pilot rewrites it)"
  fi
  git status --porcelain > "$OUT/status_post.txt"
  if cmp -s "$OUT/status_pre.txt" "$OUT/status_post.txt"; then
    echo "  TREE: git status IDENTICAL to the pre-run state ($(wc -l < "$OUT/status_pre.txt" | tr -d ' ') entr(y/ies))"
  else
    echo "  ⛔ TREE RESIDUE -- git status differs from the pre-run state:"; diff "$OUT/status_pre.txt" "$OUT/status_post.txt" | sed 's/^/    /'
  fi
  echo "  ⚠ LEFT REBUILT: logs and every Dynare build dir (the joint model's, the ~20 blocks/<name>/ and blocks/+<name>/"
  echo "    dirs, probes/pac_host_one_difflog/) -- a battery rebuilds them; the .mat files in them that existed before the run WERE restored"
}
# Every exit goes through finish(), which restores and THEN exits with the verdict's code, so the exit
# status is set in exactly one place. (Row T0 first blamed an EXIT trap for D3b's `exit 0` on a KILL.
# That mechanism was NEVER SHOWN and is WITHDRAWN -- the measured cause is the pipestatus read below.)
finish() { trap - INT TERM; restore; exit $1; }
trap 'echo "clause3_dryrun: INTERRUPTED -- restoring"; finish 3' INT TERM

echo "=== CLAUSE-3 DRY RUN -- $(date '+%Y-%m-%d %H:%M:%S') -- out $OUT ==="
banner
echo "  joint .mod: HEAD $HEAD_JM | working (pre-run) $PRE_JM | source files dirty vs HEAD: $SRC_DIRTY"

# ---- pilot ------------------------------------------------------------------------------------
if (( EQONLY )); then
  echo "  ⚠⚠ --equiv-only: §F's recipe. The pilot is NOT run, so the scored model is the joint .mod AS IT"
  echo "     STANDS; a stage's edits to blocks/, data/ or the block .m scripts are INVISIBLE to this run."
else
  $M -batch "run('auspac/run_pilot.m')" > "$OUT/pilot.log" 2>&1; PST=$?
  PG=$(tail -1 auspac/gates/pilot_gate_report.txt 2>/dev/null)
  # ⛔ FRESHNESS, NOT JUST CONTENT (verifier read, row T0). The gate report is TRACKED, so a MATLAB that
  # never started -- or died before run_pilot's try/catch could print ABORTED -- leaves HEAD's `ALL PASS`
  # in place. A report no newer than this run's snapshot DID NOT RUN (trap 43), whatever it says.
  PFRESH=0; [[ auspac/gates/pilot_gate_report.txt -nt $OUT/pre.tar ]] && PFRESH=1
  if (( PST != 0 || ! PFRESH )) || grep -q "ABORTED" "$OUT/pilot.log" || [[ $PG != *"ALL PASS"* ]]; then
    echo "  ⛔ PILOT FAILED OR DID NOT RUN: matlab exit $PST ; gate report regenerated by this run: $PFRESH ; [$PG] ; $(grep -m1 ABORTED "$OUT/pilot.log")"
    echo "     A real battery stops here on clause 1. log: $OUT/pilot.log"
    echo "CLAUSE-3 DRY RUN: PILOT-FAILED -- PROBE ONLY"; finish 3
  fi
  echo "  PILOT: $PG ($(( $(date +%s) - T0 )) s)"
fi
POST_JM=$(git hash-object $JM)

# ---- the optional probe (row M11) -------------------------------------------------------------
# A failed or aborted probe ends the run with NO VERDICT: its output is the reason it was asked for, and a
# clause-3 line printed beside a dead probe would read as a complete run.
if [[ -n $PROBE ]]; then
  C3DRY_OUT="$OUT" $M -batch "run('$PROBE')" > "$OUT/probe.log" 2>&1; PRST=$?
  if (( PRST != 0 )) || grep -q "ABORTED" "$OUT/probe.log"; then
    echo "  ⛔ PROBE FAILED: $PROBE -- matlab exit $PRST ; $(grep -m1 ABORTED "$OUT/probe.log") -- log: $OUT/probe.log"
    echo "CLAUSE-3 DRY RUN: PROBE-FAILED -- NO VERDICT -- PROBE ONLY"; finish 3
  fi
  echo "  PROBE: $PROBE ran (matlab exit 0) -- its log, and any report it wrote to C3DRY_OUT, are in $OUT"
fi

# ---- equivalence ------------------------------------------------------------------------------
$M -batch "run('auspac/parity/run_equivalence_battery.m')" > "$OUT/equiv.log" 2>&1; EST=$?
EFRESH=0; [[ auspac/parity/equivalence_report.txt -nt $OUT/pre.tar && auspac/parity/biphasic_legs.csv -nt $OUT/pre.tar ]] && EFRESH=1
if (( EST != 0 || ! EFRESH )) || grep -q "EQUIVALENCE: ABORTED" "$OUT/equiv.log"; then
  echo "  ⛔ EQUIVALENCE ABORTED OR DID NOT RUN: matlab exit $EST ; report + biphasic csv regenerated by this run: $EFRESH -- log: $OUT/equiv.log"
  echo "CLAUSE-3 DRY RUN: EQUIV-ABORTED -- PROBE ONLY"; finish 3
fi
SCORED=$(grep -m1 "AUSPAC .mod: git hash-object" auspac/parity/equivalence_report.txt | awk '{print $NF}')
echo "  SCORED MODEL: $SCORED (== joint .mod after the pilot: $([[ $SCORED == $POST_JM ]] && echo yes || echo ⛔NO)) ($(( $(date +%s) - T0 )) s)"
echo "     (the hash is of the joint .mod TEXT; parameter values arriving through @#include'd .inc files are not in it)"
# ⛔ BOTH OF THESE USED TO PRINT AND CARRY ON (verifier read, row T0). They now end the run with NO VERDICT.
if [[ $SCORED != $POST_JM ]]; then
  echo "  ⛔ the equivalence battery scored a .mod other than the one on disk"
  echo "CLAUSE-3 DRY RUN: MODEL MISMATCH -- NO VERDICT -- PROBE ONLY"; finish 3
fi
if (( EQONLY )) && [[ $SCORED == $HEAD_JM && $SRC_DIRTY -gt 0 ]]; then
  echo "  ⛔⛔ STALE: the scored model IS HEAD's joint .mod while $SRC_DIRTY source file(s) differ from HEAD --"
  echo "     THIS RUN CANNOT SEE THE STAGE (row T0 D3a: this recipe returned PASS on a stage that kills)."
  echo "CLAUSE-3 DRY RUN: STALE -- NO VERDICT -- PROBE ONLY"; finish 3
fi
if (( ! EQONLY )) && [[ $SCORED == $HEAD_JM && $SRC_DIRTY -gt 0 ]]; then
  echo "  ⚠ the rebuilt joint .mod TEXT equals HEAD's: expected for a stage that edits only a block .m, data/ or an .inc"
fi
for f in biphasic_legs.csv equivalence_legs.csv; do
  cp -p auspac/parity/$f "$OUT/$f"
  if git diff --quiet HEAD -- auspac/parity/$f; then echo "  $f: BYTE-IDENTICAL to HEAD"
  else echo "  $f: DIFFERS from HEAD ($(git diff --numstat HEAD -- auspac/parity/$f | awk '{print $1}') line(s))"; fi
done

# ---- clause 3, then clause 2's ratchets -------------------------------------------------------
echo ""
# ⛔ NO PIPE HERE (row T0, D3b and D3c). This used to read `C3=${pipestatus[1]}` after an if/fi wrapped
# around `scan | tee`; zsh had reset pipestatus by then, so C3 was ALWAYS 0 and the probe printed the
# scanner's `CLAUSE 3: KILL (1)` followed by its own `DRY RUN: PASS` and exit 0 -- twice, on the fixture.
if (( ${#WATCHLEGS} )); then python3 "$SCAN" --watch "${WATCHLEGS[@]}" > "$OUT/clause3.txt" 2>&1; C3=$?
else python3 "$SCAN" > "$OUT/clause3.txt" 2>&1; C3=$?; fi
cat "$OUT/clause3.txt"
SCANLINE=$(grep '^CLAUSE 3:' "$OUT/clause3.txt")
# ⛔ THE LEG COUNT IS GATED, NOT PRINTED (verifier read 2, row T0). equivalence_battery.m drops a shock
# that will not solve ("contributes no legs") and carries on -- fresh report, exit 0 -- and the scanner
# scores only legs present on BOTH sides. STANDING_CLAUSES.md clause 4: a probe that "silently skips a
# shock" is a STOP. So a pre/post leg-count mismatch, or any dropped shock, ends with NO VERDICT.
NPRE=$(sed -nE 's/.*legs: ([0-9]+) pre, ([0-9]+) post.*/\1/p' "$OUT/clause3.txt" | head -1)
NPOST=$(sed -nE 's/.*legs: ([0-9]+) pre, ([0-9]+) post.*/\2/p' "$OUT/clause3.txt" | head -1)
NOLEGS=$(grep -c "contributes no legs\|PASS-1 PROBE FAILED" auspac/parity/equivalence_report.txt)
echo "  LEG COUNT: ${NPRE:-?} pre, ${NPOST:-?} post ; shocks that contributed no legs: $NOLEGS"
if [[ -z $NPRE || $NPRE != $NPOST ]] || (( NOLEGS > 0 )); then
  echo "  ⛔ legs were DROPPED -- a clause-4 stop (a probe that silently skips a shock)"
  echo "CLAUSE-3 DRY RUN: LEGS DROPPED -- NO VERDICT -- PROBE ONLY"; finish 3
fi
echo ""
python3 auspac/aux/check_equivalence.py > "$OUT/check_equivalence.txt" 2>&1
# S4/S5 match with a SPACE or a COLON: the failing form is `✗ S5: INSIDE FELL`, which the first grep
# (`S5 `) dropped (verifier read 2). Check Z -- clause 2 proper -- is printed at BOTH ends.
grep -E "S4[ :]|S5[ :]" "$OUT/check_equivalence.txt" | grep -v "^\s*OPEN" | head -6 | sed 's/^/  clause 2: /'
echo "  clause 2: Check Z  pre [$ZPRE]  ->  post [$(grep -m1 '^CHECK Z' "$OUT/check_equivalence.txt")]"
echo ""
banner
echo "  wall time $(( $(date +%s) - T0 )) s"
# THE VERDICT IS THE CONJUNCTION OF TWO INDEPENDENT READS -- the scanner's exit code and its own
# printed line -- and both are printed (trap 7). If they disagree the probe gives NO verdict.
if (( C3 )) && [[ $SCANLINE == "CLAUSE 3: KILL"* ]]; then
  echo "CLAUSE-3 DRY RUN: KILL -- $SCANLINE -- PROBE ONLY (scanner exit $C3)"; finish 1
elif (( ! C3 )) && [[ $SCANLINE == "CLAUSE 3: PASS"* ]]; then
  echo "CLAUSE-3 DRY RUN: PASS (no clause-3 kill) -- PROBE ONLY, clauses 1/4/5 NOT MEASURED (scanner exit 0)"; finish 0
else
  echo "⛔ CLAUSE-3 DRY RUN: INTERNAL DISAGREEMENT -- scanner exit $C3 vs its own line [$SCANLINE] -- NO VERDICT"; finish 3
fi

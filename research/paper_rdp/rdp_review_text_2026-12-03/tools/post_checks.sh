#!/bin/zsh
# post_checks.sh -- after the text workflow (run by the main session, never by a workflow agent). No MATLAB. Tokens, not exit codes.
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; D=$REPO/research/paper_rdp/rdp_review_text_2026-12-03; E=$D/evidence; mkdir -p $E
cd $REPO
CHANGED=($(git diff --name-only 947d9170b -- documentation/rdp/ | grep '\.tex$'))
echo "changed .tex: ${#CHANGED}"
# 1 the full paper and the abridged paper build, no undefined reference or citation
# (tectonic's stdout does not carry natbib's undefined-citation warnings: read LaTeX's own log, kept with --keep-logs)
( cd documentation/rdp && ./build.sh > $E/build_main.log 2>&1; tectonic --keep-logs main.tex > /dev/null 2>&1; tectonic --keep-logs main_slim.tex > $E/build_slim.log 2>&1 )
grep -c 'Build successful' $E/build_main.log
grep -hE "(Citation|Reference) .* undefined" documentation/rdp/main.log documentation/rdp/main_slim.log | sed -E 's/ on page [0-9]+//' | sort | uniq -c
# 2 the paper guards (Checks I, P, F, G on every changed file; TT, S10T, SB, U, RDP-H through the guard sweep)
python3 auspac/aux/check_paper_dims.py > $E/check_I.txt 2>&1; tail -1 $E/check_I.txt
python3 auspac/aux/check_paper_irf.py > $E/check_P.txt 2>&1; tail -1 $E/check_P.txt
python3 auspac/aux/check_paper_pins.py > $E/check_F.txt 2>&1; tail -1 $E/check_F.txt
python3 auspac/aux/check_prose_staleness.py --files ${CHANGED[@]} > $E/check_G.txt 2>&1; tail -3 $E/check_G.txt
zsh auspac/aux/run_guard_sweep.sh > $E/guard_sweep.txt 2>&1; grep 'GUARD SWEEP:' $E/guard_sweep.txt
# 3 numbers the pass added (each must match a sourced disposition, or be reverted)
python3 $D/tools/number_guard.py 947d9170b > $E/number_guard.txt; tail -1 $E/number_guard.txt
# 4 labels: none lost
git diff 947d9170b -- documentation/rdp/ | grep -E '^-.*\\label\{' | grep -vE '^---' > $E/labels_removed.txt; echo "labels removed: $(wc -l < $E/labels_removed.txt)"
# 5 the abridged markdown (pandoc; the title and abstract are then re-added by hand, as at bf1ff926c)
( cd documentation/rdp && pandoc main_slim.tex -f latex -t gfm -o $E/main_slim_pandoc.md 2>/dev/null; wc -w $E/main_slim_pandoc.md )
echo "POST CHECKS END"

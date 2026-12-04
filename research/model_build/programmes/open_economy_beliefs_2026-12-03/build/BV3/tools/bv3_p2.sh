#!/bin/zsh
# bv3_p2.sh -- PROBE BV3-P2 runner (row BV3, specs/BV3_SPEC.md sections 4 and 9): checkcode on bv3_pac_profile.m, then the form K profile of each
# host, ONE MATLAB AT A TIME. Nothing in the live tree is written but evidence/. Judged by each output's token 'BV3 PROFILE (<host>): DONE', never
# by exit codes; the runner's own last line is 'BV3 P2: DONE (<n> hosts)' only when every host printed its DONE token, else 'BV3 P2: STOP ...'.
#   BV3_P2_SRC   the base tree: the repository (default; the record base) or the BV workspace $HOME/AUSPAC_devws right after BV's R7/R7b
#   BV3_P2_HOSTS the hosts (default: consumption binv hours price dwelling mining)
#   BV3_P2_TAG   a suffix for the evidence names (default empty; use e.g. _bv2 on the BV base so the record-base outputs are kept)
# THE FRAME (fix round 2026-12-03, finding BV3.5): ONE tree, $HOME/AUSPAC_devws, the TR2 / run_dev.sh pattern (close_out_2026-11-13/tools/a3/tr2_t0.sh);
# no second scratch tree outside it.
#   record base (SRC = the repository): the workspace is re-synced from the live tree before EVERY host with run_dev.sh's own three rsyncs (the block
#     driver rewrites tracked artefacts in the copy).
#   BV base (SRC = $HOME/AUSPAC_devws): the profile runs IN PLACE, with no re-sync (a re-sync would lose BV's pilot). Before every host the files the
#     profile reads from the tree are checked against their state at the start: the joint (C-H), $WS/auspac/data/dbase_updated.mat (restored from the
#     profile's own .bv3bak if a crash left one; the profile deletes its .bv3bak after its own restore, so a .bv3bak means a host did not finish) and the host's own block report (C-N reads it before its driver rewrites it). Any change is a STOP. The six block
#     reports are copied aside at the start and put back at the end (also after a STOP), so P1b (bv3_natives.py --root $HOME/AUSPAC_devws) reads the
#     reports BV's pilot wrote, not the ones the profile's drivers rewrote.
# The start-state manifest is kept under build/BV3/tmp/ (the only scratch this runner writes inside the repository).
set -u
REPO=/Users/davidstephan/Documents/AUSPAC; PR=$REPO/research/model_build/programmes/open_economy_beliefs_2026-12-03; TOOLS=$PR/build/BV3/tools; EV=$PR/evidence
WS=$HOME/AUSPAC_devws; TMP=$PR/build/BV3/tmp; SRC=${BV3_P2_SRC:-$REPO}; TG=${BV3_P2_TAG:-}
say() { echo "[$(date '+%m-%d %H:%M:%S')] $*"; }
# finding BV3.6: clear every model switch and probe variable the calling shell may carry (AUSPAC_LK/IHT/R1_NATIVE/CYX/RKBB/REBASE_*, PF_*, LR_*):
# the block drivers and auspac_baseline read them, so a stray one would build a host other than the base's
clean_env() { local v; local -a cl; cl=(); for v in ${(k)parameters[(I)AUSPAC_*]} ${(k)parameters[(I)PF_*]} ${(k)parameters[(I)DEV_*]} ${(k)parameters[(I)MINI_*]} ${(k)parameters[(I)LR_*]} ${(k)parameters[(I)NL5_*]}; do case $v in AUSPAC_MATLAB|AUSPAC_DYNARE) ;; *) cl+=$v; unset $v;; esac; done; say "environment cleared: ${cl[*]:-nothing was set}"; }
cd $REPO; clean_env; source auspac/aux/auspac_env.sh
pgrep -f 'MATLAB_R2026[a]' > /dev/null && { say "STOP: a MATLAB is running"; exit 1; }
pmset -g batt | head -1 | grep -q "AC Power" || { say "STOP: not on AC power ($(pmset -g batt | tail -1 | cut -c1-60)): a long run on battery stalled the 11-30 night (as bv_ws.sh)"; exit 1; }
case "$WS" in $REPO*) say "STOP: the workspace may not be inside the repository"; exit 1;; esac
if [ "${SRC:A}" = "${REPO:A}" ]; then MODE=sync
elif [ "${SRC:A}" = "${WS:A}" ]; then MODE=inplace
else say "STOP: BV3_P2_SRC must be the repository or $WS (got $SRC)"; exit 1; fi
mkdir -p $EV $TMP $WS
BLK=(consumption:consumption binv:business_inv hours:employment price:prices dwelling:dwelling mining:mining)
blk_of() { local x; for x in $BLK; do [ "${x%%:*}" = "$1" ] && { echo ${x#*:}; return; }; done; echo UNKNOWN; }
# fix round 2 (2026-12-04, BV3 fixer, finding 1): dbase_updated.mat lives at <root>/data/ with root = $WS/auspac (run_pilot.m:209, bv3_pac_profile.m:33),
# i.e. $WS/auspac/data/dbase_updated.mat. $WS/data/ (the repository's data/, synced) holds none: the old path left the manifest one line short.
MAN=$TMP/p2${TG}_manifest.txt; DBU=$WS/auspac/data/dbase_updated.mat; RSV=$TMP/p2${TG}_reports
fin() {   # in-place mode: restore dbase_updated.mat from a .bv3bak a crashed LAST host left, put the BV pilot's block reports back (P1b reads them); then the last line
  if [ $MODE = inplace ] && [ -e $DBU.bv3bak ]; then cp -p $DBU.bv3bak $DBU && rm -f $DBU.bv3bak && say "dbase_updated.mat restored from the .bv3bak the last host left (it did not finish)"; fi
  if [ $MODE = inplace ] && [ -d $RSV ]; then for x in $BLK; do cp -p $RSV/${x#*:}_block_report.txt $WS/auspac/blocks/; done; say "the six block reports of the BV base put back in $WS"; fi
  say "$1"; exit 0
}
if [ $MODE = inplace ]; then
  [ -s $WS/auspac/model/consumption_joint.mod ] || { say "STOP: no joint in $WS"; exit 1; }
  [ -e $DBU.bv3bak ] && { say "STOP: $DBU.bv3bak exists before the first host (a crashed earlier P2): restore it by hand or re-run BV's R7"; exit 1; }
  { shasum $WS/auspac/model/consumption_joint.mod $DBU; for x in $BLK; do shasum $WS/auspac/blocks/${x#*:}_block_report.txt; done; } > $MAN
  [ $(grep -c . $MAN) -eq 8 ] || { say "STOP: the start manifest $MAN does not hold the joint, dbase_updated.mat and six block reports"; exit 1; }
  rm -rf $RSV; mkdir -p $RSV; for x in $BLK; do cp -p $WS/auspac/blocks/${x#*:}_block_report.txt $RSV/ || { say "STOP: cannot copy ${x#*:}_block_report.txt aside"; exit 1; }; done
fi
say "BV3 P2 start | mode $MODE | source $SRC (joint $(git hash-object $SRC/auspac/model/consumption_joint.mod | cut -c1-12)) | $(pmset -g batt | tail -1 | cut -c1-60)"
caffeinate -ims $AUSPAC_MATLAB -batch "r=checkcode('$TOOLS/bv3_pac_profile.m','-id'); bad=0; for j=1:numel(r), m=r(j).message; if startsWith(m,'Parse error') || contains(m,'Invalid') || contains(m,'unbalanced') || contains(m,'is not terminated') || any(strcmp(r(j).id,{'NOPAR','ENDCT','EOFNL','MCNPN','SYNER'})), fprintf('CC ERROR %d %s\n',r(j).line,m); bad=1; end, end; fprintf('CHECKCODE DONE bad=%d\n',bad)" > $EV/BV3_P2${TG}_checkcode.log 2>&1
grep -h "CC ERROR" $EV/BV3_P2${TG}_checkcode.log | head
grep -q "CHECKCODE DONE bad=0" $EV/BV3_P2${TG}_checkcode.log || { say "STOP: checkcode (read $EV/BV3_P2${TG}_checkcode.log)"; exit 1; }
HOSTS=(${=BV3_P2_HOSTS:-consumption binv hours price dwelling mining}); NOTDONE=()
for h in $HOSTS; do
  B=$(blk_of $h); [ $B = UNKNOWN ] && { say "STOP: unknown host $h"; exit 1; }
  if [ $MODE = sync ]; then
    rsync -a --delete --exclude '*.log' --exclude 'ledger/' --exclude 'scenario/out/' $REPO/auspac/ $WS/auspac/
    rsync -a --delete $REPO/data/ $WS/data/; rsync -a --delete --exclude '*.log' $REPO/archive/ $WS/archive/
    cmp -s $REPO/auspac/model/consumption_joint.mod $WS/auspac/model/consumption_joint.mod || { say "STOP: the workspace joint is not the live joint after the sync"; exit 1; }
  else
    if [ -e $DBU.bv3bak ]; then cp -p $DBU.bv3bak $DBU && rm -f $DBU.bv3bak && say "$h: dbase_updated.mat restored from the previous host's .bv3bak (that host did not finish)"; fi
    for f in $WS/auspac/model/consumption_joint.mod $DBU $WS/auspac/blocks/${B}_block_report.txt; do
      [ "$(shasum $f)" = "$(grep -F "  $f" $MAN)" ] || fin "BV3 P2: STOP ($f changed since the start of P2, in-place mode: the profile of $h would not read the BV base)"
    done
  fi
  OUT=$EV/BV3_P2${TG}_$h.txt; rm -f $OUT
  ( cd $WS && unset AUSPAC_ROOT && source auspac/aux/auspac_env.sh && caffeinate -ims $AUSPAC_MATLAB -batch "addpath('$TOOLS'); bv3_pac_profile('$OUT', '$WS/auspac', '$h')" > $EV/BV3_P2${TG}_$h.log 2>&1 )
  if grep -q "BV3 PROFILE ($h): DONE" $OUT 2>/dev/null; then
    say "$h DONE | $(grep -E '^BV3CHK' $OUT | awk -F'|' '{printf "%s%s ", $3, $NF}') | $(grep -E '^BV3K .*\| DUMMIES \|' $OUT | head -1 | cut -c1-150)"
  else
    NOTDONE+=$h
    say "$h NOT DONE: $(grep -h 'BV3 PROFILE' $OUT 2>/dev/null | tail -1) $(grep -h -m3 -E 'Error|error' $EV/BV3_P2${TG}_$h.log | cut -c1-200 | tr '\n' ' ')"
  fi
done
if [ ${#NOTDONE[@]} -eq 0 ]; then fin "BV3 P2: DONE (${#HOSTS[@]} hosts: ${HOSTS[*]})"; else fin "BV3 P2: STOP (no DONE token for: ${NOTDONE[*]})"; fi

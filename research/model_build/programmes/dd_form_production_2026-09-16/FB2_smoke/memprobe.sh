#!/bin/zsh
# launch MATLAB, sample its RSS and the machine's swap every 2 s, report the peak
cd /Users/davidstephan/Documents/AUSPAC
LOG=$1; T=$2
FB6T=$T PF_SETUP_CACHE=1 /Applications/MATLAB_R2026a.app/bin/matlab -batch "run('research/model_build/programmes/dd_form_production_2026-09-16/FB2_smoke/fb6_mem.m')" > $LOG 2>&1 &
MPID=$!
peak=0; peakswap=0
while kill -0 $MPID 2>/dev/null; do
  rss=$(ps -o rss= -p $MPID 2>/dev/null | tr -d ' ')
  sw=$(sysctl -n vm.swapusage | sed 's/.*used = \([0-9.]*\)M.*/\1/')
  [[ -n "$rss" && "$rss" -gt "$peak" ]] && peak=$rss
  [[ -n "$sw" ]] && (( ${sw%.*} > ${peakswap%.*} )) && peakswap=$sw
  sleep 2
done
wait $MPID
echo "FB6MEM T=$T peak_matlab_rss_MB=$((peak/1024)) peak_swap_used_MB=${peakswap%.*}" >> $LOG

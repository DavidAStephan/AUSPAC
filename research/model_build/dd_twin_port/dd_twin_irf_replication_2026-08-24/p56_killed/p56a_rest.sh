#!/bin/zsh
cd /Users/davidstephan/Documents/AUSPAC
for R in N2 N5 N4; do dd_twin/p56a_rung.sh $R > dd_twin/p56a_$R.out 2>&1; done
echo LADDER_DONE > dd_twin/p56a_rest.done

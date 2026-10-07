#!/bin/zsh
cd /Users/davidstephan/Documents/AUSPAC
for R in N2 N5 N4; do auspac/p56a_rung.sh $R > auspac/p56a_$R.out 2>&1; done
echo LADDER_DONE > auspac/p56a_rest.done

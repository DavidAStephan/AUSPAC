#!/bin/zsh
# sg_chain.sh -- re-measure sustained public spending (+1 % of GDP, the XR3 size 0.0021861) on FTL1 c29f29fc0bbb, R0, T = 1000; world demand as a control
set -u; D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/feer_theta_2026-12-18
SL_T=1000 SL_Q=4,8,20,40,80,200,400,1000 zsh $D/sg_run.sh SGFT1 none "perm:res_AU_G=0.0021861;perm:AU_WDR_L=0.01" "as built:"

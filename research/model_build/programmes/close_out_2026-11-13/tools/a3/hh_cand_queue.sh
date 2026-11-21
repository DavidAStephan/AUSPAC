#!/bin/zsh
# hh_cand_queue.sh -- the two shortlisted options, one after the other (hh_cand.sh).
P=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/close_out_2026-11-13
R20="au_c_tw_i=-0.008,au_c_tw_pi=0.008,au_c_tw_i_live=-0.008,au_c_tw_pi_live=0.008"
zsh $P/tools/a3/hh_cand.sh TR0 "au_c_trwb=0"
HH_NP=0 zsh $P/tools/a3/hh_cand.sh DES "au_c_w=0.232,$R20,au_c_trwb=0"

#!/bin/zsh
# uf_legs.sh <label> -- PROGRAMME SW stage S11, ROW UF: calibrate the four R0 legs on R0's OWN internal balance (stages/S10.md §6's method).
# R0 to Q1000 in the dev workspace (sw_run.sh: rsync of the live tree, which must hold the piloted row), two variants: the legs as the live joint
# carries them, and each leg perturbed (public absorption +0.113, commodity slower part +0.00907, private demand +0.06, world demand +0.05;
# about 0.05-0.11 of real exchange rate each). tools/uf_legs.py interpolates each leg to a zero unemployment gap at Q1000. One MATLAB at a time.
set -u
D=/Users/davidstephan/Documents/AUSPAC/research/model_build/programmes/exchange_rate_closure_2026-11-24; LAB=${1:?label}
J=/Users/davidstephan/Documents/AUSPAC/auspac/model/consumption_joint.mod
pv() { grep -m1 "^$1 = " $J | sed -E "s/^$1 = ([-0-9.eE+]+);.*/\1/"; }
G1=$(pv au_ga_theta); C1=$(pv au_pcib_theta); P1=$(pv au_pd_theta); W1=$(pv au_wd_theta)
[ -n "$G1" ] && [ -n "$C1" ] && [ -n "$P1" ] && [ -n "$W1" ] || { echo "STOP: a leg is not a numeric assignment in the live joint"; exit 1; }
G2=$(python3 -c "print(repr($G1+0.113))"); C2=$(python3 -c "print(repr($C1+0.00907))"); P2=$(python3 -c "print(repr($P1+0.06))"); W2=$(python3 -c "print(repr($W1+0.05))")
echo "[$(date '+%m-%d %H:%M:%S')] UF LEGS $LAB start: legs ga $G1 pcib $C1 pd $P1 wd $W1 -> perturbed ga $G2 pcib $C2 pd $P2 wd $W2"
export SL_T=1000 SL_Q=1,4,20,40,80,200,400,600,800,1000 SL_CUM=AU_U_GAP
export SL_VARS=AU_S_GAP,AU_S_BAR,AU_E_L,AU_PQ,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_YER,AU_NFA_GDP
export SL_DIF=AU_S_GAP,AU_S_BAR,AU_E_L,AU_I_GAP,AU_PI_GAP_TAR,AU_U_GAP,AU_NFA_GDP
# variant 'integral' = row EU's closure rebuilt from the code ROW UF keeps at zero weight (the S10 §6 closure-gap test at this wealth)
zsh $D/tools/sw_run.sh $LAB none "perm:res_AU_G=0.0021861;perm:res_AU_HH_OCOR=0.01;eps_tot_perm;perm:AU_WDR_L=0.01;perm:AU_EFF_L=0.01;perm:AU_UBAR=-1;eps_c;eps_i" \
  "legs:|legs perturbed:au_ga_theta=$G2,au_pcib_theta=$C2,au_pd_theta=$P2,au_wd_theta=$W2|integral:au_frb_on=0,au_em_a=1,au_em_s=1,au_ga_theta=0,au_pcib_theta=0,au_pd_on=0,au_wd_on=0"
python3 $D/tools/uf_legs.py $D/evidence/$LAB.txt $G1 $C1 $P1 $W1 $G2 $C2 $P2 $W2
echo "[$(date '+%m-%d %H:%M:%S')] UF LEGS $LAB END"

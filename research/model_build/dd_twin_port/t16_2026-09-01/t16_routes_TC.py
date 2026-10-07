#!/usr/bin/env python3
"""T16 STEP 1, routes T and C. Run t16_pv_yh_reconstruct.py first (control P1)."""
import json, numpy as np
PROD={x['name']:x['value'] for x in json.load(open('dynare/aux/model_object.json'))['param']}
SAT={'rho_piQ':0.85,'rho_pm':0.2230,'b_pm_s_belief':54.9}
def p(n): return PROD[n] if n in PROD else SAT[n]
BETA=p('beta_c')

LITERAL={'b_g_gap':+0.004584151597,'b_s_gap':+0.000046643678,'b_s_gap_lag':-0.000246045400,
 'b_yhat_nm':+0.047939909352,'b_q_m_gap':+0.007222000817,'b_yhat_nmk_gap':+0.005754057174,
 'b_yhat_dw_gap':+0.022209168407,'b_i_gap':-0.001728858060,'b_pi_au_gap':+0.000202790341,
 'b_u_gap':-0.033395127595,'b_yhat_us':+0.006295684247,'piQ_dev':-0.000000200157,
 'pi_m_dev':+0.000004717580,'dln_pcom':+0.000001455582,'yh_ratio_hat':+0.153374953520}

# ------------------------------------------------------------------ ROUTE T: the auspac core
# 16 states = production's 17 minus piQ (DATA-blocked; belief_core_decl.inc names it).
T=['AU_YHAT_NM','AU_G_GAP','AU_S_GAP','AU_S_GAP_LAG','AU_QM_GAP','AU_YHAT_NMK_GAP',
   'AU_YHAT_DW_GAP','AU_I_GAP','AU_I_GAP_LAG','AU_PI_GAP','AU_U_GAP','AU_YHAT_US',
   'AU_PI_M','AU_DPCOM','AU_PIBAR','AU_YH_RATIO']
J={s:i for i,s in enumerate(T)}; m=len(T)
# auspac state = D * production state (belief_core_eqns.inc's VISIBLE bridges)
D={'AU_U_GAP':100.,'AU_S_GAP':100.,'AU_S_GAP_LAG':100.,'AU_YHAT_US':100.,'AU_DPCOM':0.01}
# and the production name each auspac slot carries
NAME={'AU_YHAT_NM':'b_yhat_nm','AU_G_GAP':'b_g_gap','AU_S_GAP':'b_s_gap',
 'AU_S_GAP_LAG':'b_s_gap_lag','AU_QM_GAP':'b_q_m_gap','AU_YHAT_NMK_GAP':'b_yhat_nmk_gap',
 'AU_YHAT_DW_GAP':'b_yhat_dw_gap','AU_I_GAP':'b_i_gap','AU_I_GAP_LAG':'b_i_gap_lag',
 'AU_PI_GAP':'b_pi_au_gap','AU_U_GAP':'b_u_gap','AU_YHAT_US':'b_yhat_us','AU_PI_M':'pi_m_dev',
 'AU_DPCOM':'dln_pcom','AU_PIBAR':'pibar_dev','AU_YH_RATIO':'yh_ratio_hat'}

A0=np.eye(m); A1=np.zeros((m,m))
def a1(r,c,v): A1[J[r],J[c]]+=v
def a0(r,c,v): A0[J[r],J[c]]+=v
bc=lambda n: p(n)                      # belief_core_vals.inc == compiled (asserted below)
w_nm=p('w_qn_nm')+p('w_qn_ag')
a1('AU_YHAT_NM','AU_YHAT_NM',p('lambda_q')); a1('AU_YHAT_NM','AU_I_GAP',-p('sigma_q'))
a1('AU_YHAT_NM','AU_PI_GAP',p('sigma_q'));   a1('AU_YHAT_NM','AU_YHAT_US',p('delta')/100.)
a1('AU_YHAT_NM','AU_G_GAP',p('phi_g_belief'))
a1('AU_G_GAP','AU_G_GAP',p('rho_g_belief'))
a1('AU_S_GAP','AU_S_GAP',p('rho_s_belief')); a1('AU_S_GAP_LAG','AU_S_GAP',1.)
a1('AU_QM_GAP','AU_QM_GAP',p('rho_qm_belief')); a1('AU_QM_GAP','AU_DPCOM',p('psi_qm')*100.)
a1('AU_QM_GAP','AU_YHAT_US',p('psi_qm_wd_belief')/100.)
a1('AU_YHAT_NMK_GAP','AU_YHAT_NMK_GAP',p('rho_nmk'))
a1('AU_YHAT_NMK_GAP','AU_YHAT_US',p('beta_nmk_xed')/100.)
a1('AU_YHAT_NMK_GAP','AU_YHAT_NM',p('beta_nmk_c'))
a1('AU_YHAT_DW_GAP','AU_YHAT_DW_GAP',p('rho_dw'))
a1('AU_I_GAP','AU_I_GAP',p('a1_i')); a1('AU_I_GAP','AU_I_GAP_LAG',p('a2_i'))
a1('AU_I_GAP','AU_PI_GAP',p('alpha_i_belief')); a0('AU_I_GAP','AU_U_GAP',p('beta_u_belief'))
a1('AU_I_GAP_LAG','AU_I_GAP',1.)
a1('AU_PI_GAP','AU_PI_GAP',p('lambda_pi_belief'))
a1('AU_PI_GAP','AU_QM_GAP',p('kappa_pi_belief')*p('w_qn_m'))
a1('AU_PI_GAP','AU_YHAT_NM',p('kappa_pi_belief')*w_nm)
a1('AU_PI_GAP','AU_YHAT_NMK_GAP',p('kappa_pi_belief')*p('w_qn_nmk'))
a1('AU_PI_GAP','AU_YHAT_DW_GAP',p('kappa_pi_belief')*p('w_qn_dw'))
a1('AU_PI_GAP','AU_DPCOM',p('gamma_oil_belief')*100.)
a1('AU_PI_GAP','AU_PI_M',p('beta_pc_m_belief'))
a1('AU_PI_GAP','AU_PIBAR',-p('beta_pc_m_belief'))          # ⚠ auspac loads -beta_pc_m ONLY
okun_map=p('okun_coeff')*(p('w_okun_m')+p('w_okun_nm')+p('w_okun_nmk'))*100.
a1('AU_U_GAP','AU_U_GAP',p('rho_u_gap'))
a0('AU_U_GAP','AU_QM_GAP',-okun_map*p('w_okun_m'))
a0('AU_U_GAP','AU_YHAT_NM',-okun_map*p('w_okun_nm'))
a0('AU_U_GAP','AU_YHAT_NMK_GAP',-okun_map*p('w_okun_nmk'))
a1('AU_YHAT_US','AU_YHAT_US',p('lambda_q_us_belief'))
a1('AU_DPCOM','AU_DPCOM',p('rho_pcom'))
a1('AU_PIBAR','AU_PIBAR',p('lambda_pibar'))
a1('AU_PI_M','AU_PI_M',p('rho_pm'))
a1('AU_PI_M','AU_S_GAP',p('b_pm_s_belief')/100.); a1('AU_PI_M','AU_S_GAP_LAG',-p('b_pm_s_belief')/100.)
a1('AU_YH_RATIO','AU_YH_RATIO',p('rho_yh_aux'))
a1('AU_YH_RATIO','AU_QM_GAP',p('a_yh_y')*p('w_qn_m'))
a1('AU_YH_RATIO','AU_YHAT_NM',p('a_yh_y')*w_nm)
a1('AU_YH_RATIO','AU_YHAT_NMK_GAP',p('a_yh_y')*p('w_qn_nmk'))
a1('AU_YH_RATIO','AU_YHAT_DW_GAP',p('a_yh_y')*p('w_qn_dw'))
a1('AU_YH_RATIO','AU_U_GAP',p('a_yh_u')/100.)
FT=np.linalg.solve(A0,A1)
e=np.zeros(m); e[J['AU_YH_RATIO']]=1.
wT=(1-BETA)*(e@np.linalg.inv(np.eye(m)-BETA*FT))@FT

# ------------------------------------------------------------------ ROUTE C: today's collapse
# consumption.m:265-277, verbatim, 7 states [YH Y U I ILAG PI TAU]
nC=7; iYH,iY,iU,iI,iIL,iPI,iTAU=range(7)
w_qn_c_sum=p('w_qn_m')+p('w_qn_nm')+p('w_qn_nmk')+p('w_qn_dw')     # the RETIRED collapsed sum
C0=np.eye(nC); C1=np.zeros((nC,nC))
C1[iYH,[iYH,iY,iU]]=[p('rho_yh_aux'),p('a_yh_y')*w_qn_c_sum,p('a_yh_u')/100.]
C1[iY,[iY,iI,iPI]]=[p('lambda_q'),-p('sigma_q'),p('sigma_q')]
C0[iU,iY]=-okun_map; C1[iU,iU]=p('rho_u_gap')
C0[iI,iU]=p('beta_u_belief'); C1[iI,[iI,iIL,iPI]]=[p('a1_i'),p('a2_i'),p('alpha_i_belief')]
C1[iIL,iI]=1.; C1[iPI,[iY,iPI]]=[p('kappa_pi_belief'),p('lambda_pi_belief')]
C1[iTAU,iTAU]=p('rho_tau_PAYG')
FC=np.linalg.solve(C0,C1)
eC=np.zeros(nC); eC[iYH]=1.
wC=(1-BETA)*(eC@np.linalg.inv(np.eye(nC)-BETA*FC))        # ⚠ NO trailing F -- t-dated

# ------------------------------------------------------------------ report
L=[]
def say(s=''): L.append(s); print(s)
say('='*104)
say('T16 STEP 1 -- ROUTE T (auspac belief core, 16 states) and ROUTE C (today\'s 7-state collapse)')
say('='*104)
say('ROUTE T weights converted to PRODUCTION units via the core\'s own VISIBLE bridges')
say('  (w_prod[k] = w_auspac[k] * D_k ; D = 100 for u/s/s_lag/yhat_us, 1/100 for dpcom, else 1)')
say()
say(f'{"production leg":18s} {"literal":>19s} {"ROUTE T (prod units)":>21s} {"abs diff":>12s} {"rel":>10s}')
tot=sum(abs(v) for v in LITERAL.values()); mx=0.; agg=0.
for s in T:
    k=NAME[s]; r=wT[J[s]]*D.get(s,1.)
    v=LITERAL.get(k)
    if v is None:
        say(f'{k:18s} {"(absent from literal)":>19s} {r:21.12f} {"":>12s} {"":>10s}'); continue
    d=r-v; mx=max(mx,abs(d)); agg+=abs(d)
    say(f'{k:18s} {v:19.12f} {r:21.12f} {d:12.2e} {abs(d)/abs(v) if abs(v)>1e-14 else float("nan"):10.2e}')
say(f'{"piQ_dev":18s} {LITERAL["piQ_dev"]:19.12f} {"NOT IN THE AUSPAC":>21s}   <- the DATA blocker')
say()
say(f'ROUTE T: max|abs diff| vs literal = {mx:.3e} ; sum|diff| = {agg:.3e} '
    f'= {100*agg/tot:.4f} % of sum|literal| ({tot:.9f})')
say()
say('-'*104)
say('ROUTE C -- what the auspac runs TODAY (consumption.m:265-277)')
say('-'*104)
lbl=['YH(=yh_ratio_hat)','Y(=b_yhat_nm)','U(=b_u_gap)','I(=b_i_gap)','ILAG','PI(=b_pi_au_gap)','TAU']
prodk=['yh_ratio_hat','b_yhat_nm','b_u_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap',None]
say(f'{"state":22s} {"ROUTE C weight":>18s} {"literal":>19s} {"ratio C/literal":>17s}')
for i,(a,b) in enumerate(zip(lbl,prodk)):
    v=LITERAL.get(b)
    # ROUTE C's U weight multiplies a PERCENT AU_U_GAP; literal's b_u_gap is FRACTION
    scale=1.
    r=wC[i]
    rat=(r/v) if (v not in (None,) and abs(v)>1e-14) else float('nan')
    vs = f"{v:19.12f}" if v is not None else f'{"n/a":>19s}'
    say(f'{a:22s} {r:18.12f} {vs} {rat:17.4f}')
say()
say('STATES ROUTE C CANNOT SEE AT ALL (present in the literal, absent from the 7-state F):')
miss=[k for k in LITERAL if k not in ('yh_ratio_hat','b_yhat_nm','b_u_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap')]
msum=sum(abs(LITERAL[k]) for k in miss)
for k in miss: say(f'   {k:18s} {LITERAL[k]:+.12f}   ({100*abs(LITERAL[k])/tot:6.3f} % of |coef| mass)')
say(f'   => {len(miss)} states, {100*msum/tot:.3f} % of the literal\'s coefficient mass')
open('research/model_build/dd_twin_port/t16_2026-09-01/T16_STEP1_routes_TC.txt','w').write('\n'.join(L)+'\n')

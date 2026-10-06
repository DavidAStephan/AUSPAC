#!/usr/bin/env python3
"""T16 STEP 1 -- ROUTE C, CONVENTION-MATCHED.

An earlier cut of this comparison put ROUTE C's u weight against the literal WITHOUT the
x100 percent->fraction bridge and against a DIFFERENT timing convention. Both are fixed
here, and the two error sources are separated, because they have different remedies:

  (i)  TIMING.   production's pv_yh_t = (1-b) e'(I-bF)^-1 F x_{t-1} = E_{t-1}[P_t]
                 -- the PV formed on the belief companion's t-1 information set.
       consumption.m's wpv  = (1-b) e'(I-bF)^-1 x_t = P_t -- formed on t information.
       Same object, ONE INFORMATION LAG apart. Comparing across it is a category error.
  (ii) TRUNCATION. consumption.m's F is 7 hand-built states; production's is 17.

So ROUTE C is compared against production in ITS OWN convention (no trailing F), and the
timing gap is reported separately and exactly.
"""
import json, numpy as np
PROD={x['name']:x['value'] for x in json.load(open('dynare/aux/model_object.json'))['param']}
SAT={'rho_piQ':0.85,'rho_pm':0.2230,'b_pm_s_belief':54.9}
def p(n): return PROD[n] if n in PROD else SAT[n]
B=p('beta_c')
import importlib.util
spec=importlib.util.spec_from_file_location('r','research/model_build/dd_twin_port/t16_2026-09-01/t16_pv_yh_reconstruct.py')

# rebuild production F (17 states) -- same code path as the control, satellite w_qn_nm
S=['b_yhat_nm','b_g_gap','b_s_gap','b_s_gap_lag','b_q_m_gap','b_yhat_nmk_gap',
   'b_yhat_dw_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap','b_u_gap','b_yhat_us',
   'piQ_dev','pi_m_dev','dln_pcom','pibar_dev','yh_ratio_hat']
IX={n:i for i,n in enumerate(S)}; n=len(S)
A0=np.eye(n); A1=np.zeros((n,n))
a1=lambda r,c,v: A1.__setitem__((IX[r],IX[c]), A1[IX[r],IX[c]]+v)
a0=lambda r,c,v: A0.__setitem__((IX[r],IX[c]), A0[IX[r],IX[c]]+v)
wnm=p('w_qn_nm')+p('w_qn_ag')
a1('b_yhat_nm','b_yhat_nm',p('lambda_q')); a1('b_yhat_nm','b_i_gap',-p('sigma_q'))
a1('b_yhat_nm','b_pi_au_gap',p('sigma_q')); a1('b_yhat_nm','b_yhat_us',p('delta'))
a1('b_yhat_nm','b_g_gap',p('phi_g_belief')); a1('b_g_gap','b_g_gap',p('rho_g_belief'))
a1('b_s_gap','b_s_gap',p('rho_s_belief')); a1('b_s_gap_lag','b_s_gap',1.)
a1('b_q_m_gap','b_q_m_gap',p('rho_qm_belief')); a1('b_q_m_gap','dln_pcom',p('psi_qm'))
a1('b_q_m_gap','b_yhat_us',p('psi_qm_wd_belief'))
a1('b_yhat_nmk_gap','b_yhat_nmk_gap',p('rho_nmk')); a1('b_yhat_nmk_gap','b_yhat_us',p('beta_nmk_xed'))
a1('b_yhat_nmk_gap','b_yhat_nm',p('beta_nmk_c')); a1('b_yhat_dw_gap','b_yhat_dw_gap',p('rho_dw'))
a1('b_i_gap','b_i_gap',p('a1_i')); a1('b_i_gap','b_i_gap_lag',p('a2_i'))
a1('b_i_gap','b_pi_au_gap',p('alpha_i_belief')); a0('b_i_gap','b_u_gap',p('beta_u_belief')*100.)
a1('b_i_gap_lag','b_i_gap',1.)
a1('b_pi_au_gap','b_pi_au_gap',p('lambda_pi_belief'))
a1('b_pi_au_gap','b_q_m_gap',p('kappa_pi_belief')*p('w_qn_m'))
a1('b_pi_au_gap','b_yhat_nm',p('kappa_pi_belief')*wnm)
a1('b_pi_au_gap','b_yhat_nmk_gap',p('kappa_pi_belief')*p('w_qn_nmk'))
a1('b_pi_au_gap','b_yhat_dw_gap',p('kappa_pi_belief')*p('w_qn_dw'))
a1('b_pi_au_gap','piQ_dev',p('alpha_pc_belief')); a1('b_pi_au_gap','pi_m_dev',p('beta_pc_m_belief'))
a1('b_pi_au_gap','pibar_dev',-(p('alpha_pc_belief')+p('beta_pc_m_belief')))
a1('b_pi_au_gap','dln_pcom',p('gamma_oil_belief'))
a1('b_u_gap','b_u_gap',p('rho_u_gap'))
a0('b_u_gap','b_q_m_gap',-p('okun_coeff')*p('w_okun_m'))
a0('b_u_gap','b_yhat_nm',-p('okun_coeff')*p('w_okun_nm'))
a0('b_u_gap','b_yhat_nmk_gap',-p('okun_coeff')*p('w_okun_nmk'))
a1('b_yhat_us','b_yhat_us',p('lambda_q_us_belief'))
a1('piQ_dev','piQ_dev',p('rho_piQ')); a1('pi_m_dev','pi_m_dev',p('rho_pm'))
a1('pi_m_dev','b_s_gap',p('b_pm_s_belief')); a1('pi_m_dev','b_s_gap_lag',-p('b_pm_s_belief'))
a1('dln_pcom','dln_pcom',p('rho_pcom')); a1('pibar_dev','pibar_dev',p('lambda_pibar'))
a1('yh_ratio_hat','yh_ratio_hat',p('rho_yh_aux'))
a1('yh_ratio_hat','b_q_m_gap',p('a_yh_y')*p('w_qn_m'))
a1('yh_ratio_hat','b_yhat_nm',p('a_yh_y')*wnm)
a1('yh_ratio_hat','b_yhat_nmk_gap',p('a_yh_y')*p('w_qn_nmk'))
a1('yh_ratio_hat','b_yhat_dw_gap',p('a_yh_y')*p('w_qn_dw'))
a1('yh_ratio_hat','b_u_gap',p('a_yh_u'))
F=np.linalg.solve(A0,A1)
e=np.zeros(n); e[IX['yh_ratio_hat']]=1.
wP_lag =(1-B)*(e@np.linalg.inv(np.eye(n)-B*F))@F     # production's convention (t-1 dated)
wP_now =(1-B)*(e@np.linalg.inv(np.eye(n)-B*F))       # consumption.m's convention (t dated)

# ROUTE C, 7 states
okun_map=p('okun_coeff')*(p('w_okun_m')+p('w_okun_nm')+p('w_okun_nmk'))*100.
w_sum=p('w_qn_m')+p('w_qn_nm')+p('w_qn_nmk')+p('w_qn_dw')
nC=7; iYH,iY,iU,iI,iIL,iPI,iTAU=range(7)
C0=np.eye(nC); C1=np.zeros((nC,nC))
C1[iYH,[iYH,iY,iU]]=[p('rho_yh_aux'),p('a_yh_y')*w_sum,p('a_yh_u')/100.]
C1[iY,[iY,iI,iPI]]=[p('lambda_q'),-p('sigma_q'),p('sigma_q')]
C0[iU,iY]=-okun_map; C1[iU,iU]=p('rho_u_gap')
C0[iI,iU]=p('beta_u_belief'); C1[iI,[iI,iIL,iPI]]=[p('a1_i'),p('a2_i'),p('alpha_i_belief')]
C1[iIL,iI]=1.; C1[iPI,[iY,iPI]]=[p('kappa_pi_belief'),p('lambda_pi_belief')]
C1[iTAU,iTAU]=p('rho_tau_PAYG')
FC=np.linalg.solve(C0,C1); eC=np.zeros(nC); eC[iYH]=1.
wC=(1-B)*(eC@np.linalg.inv(np.eye(nC)-B*FC))         # consumption.m:311, NO trailing F

# ROUTE C's u state is PERCENT (okun_map carries the *100); production's b_u_gap is FRACTION.
CSCALE={iU:100.}    # production-equivalent weight = wC[i] * 100
KEY={iYH:'yh_ratio_hat',iY:'b_yhat_nm',iU:'b_u_gap',iI:'b_i_gap',iIL:'b_i_gap_lag',iPI:'b_pi_au_gap'}
LBL={iYH:'YH  yh_ratio_hat',iY:'Y   b_yhat_nm',iU:'U   b_u_gap',iI:'I   b_i_gap',
     iIL:'ILAG b_i_gap_lag',iPI:'PI  b_pi_au_gap',iTAU:'TAU tau_PAYG_gap'}
L=[]
def say(s=''): L.append(s); print(s)
say('='*100)
say('T16 STEP 1 -- ROUTE C vs PRODUCTION, CONVENTION-MATCHED AND UNIT-BRIDGED')
say('='*100)
say('(i) TIMING. The two conventions differ by ONE INFORMATION LAG of the belief companion:')
say(f'      production  pv_yh_t = E_(t-1)[P_t] : weight on yh_ratio_hat = {wP_lag[IX["yh_ratio_hat"]]:.12f}')
say(f'      consumption.m wpv    = P_t          : weight on yh_ratio_hat = {wP_now[IX["yh_ratio_hat"]]:.12f}')
say(f'      ratio = {wP_now[IX["yh_ratio_hat"]]/wP_lag[IX["yh_ratio_hat"]]:.10f}   '
    f'1/rho_yh_aux = {1/p("rho_yh_aux"):.10f}')
say('    -> on the OWN-AR leg the two differ by exactly 1/rho_yh_aux, as the algebra requires.')
say()
say('(ii) TRUNCATION. ROUTE C (7 states) against production (17) IN ROUTE C\'S OWN CONVENTION:')
say()
say(f'{"state":22s} {"ROUTE C (prod units)":>21s} {"PRODUCTION t-dated":>20s} {"ratio":>9s} {"error":>10s}')
for i in range(nC):
    k=KEY.get(i); r=wC[i]*CSCALE.get(i,1.)
    if k is None:
        say(f'{LBL[i]:22s} {r:21.12f} {"(not in prod F)":>20s} {"":>9s} {"":>10s}'); continue
    v=wP_now[IX[k]]
    rat=r/v if abs(v)>1e-14 else float('nan')
    err=f'{100*(rat-1):+.1f} %' if abs(v)>1e-14 else ''
    say(f'{LBL[i]:22s} {r:21.12f} {v:20.12f} {rat:9.4f} {err:>10s}')
say()
say('STATES ROUTE C CANNOT SEE (production t-dated weights, production units):')
tot=sum(abs(wP_now[IX[k]]) for k in S)
seen={'yh_ratio_hat','b_yhat_nm','b_u_gap','b_i_gap','b_i_gap_lag','b_pi_au_gap'}
ms=0.
for k in S:
    if k in seen: continue
    v=wP_now[IX[k]]; ms+=abs(v)
    say(f'   {k:18s} {v:+.12f}   ({100*abs(v)/tot:6.3f} % of |weight| mass)')
say(f'   => {len([k for k in S if k not in seen])} states, {100*ms/tot:.3f} % of the PV weight mass')
say()
say('SUMMARY OF THE TRUNCATION ERROR (convention held fixed, units bridged):')
for i in (iYH,iY,iU,iI,iPI):
    k=KEY[i]; r=wC[i]*CSCALE.get(i,1.); v=wP_now[IX[k]]
    say(f'   {LBL[i]:22s} {100*(r/v-1):+8.2f} %')
open('research/model_build/dd_twin_port/t16_2026-09-01/T16_STEP1_route_C.txt','w').write('\n'.join(L)+'\n')

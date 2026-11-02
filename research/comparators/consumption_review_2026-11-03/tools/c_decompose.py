import csv,math,sys
E_='research/model_build/programmes/consumption_target_test_2026-11-02/evidence/'
def load(f):
    r=list(csv.reader(open(f))); h=r[0]; R=[[float(x) for x in row] for row in r[1:]]
    return {n:[row[i] for row in R] for i,n in enumerate(h)}
def run(v,arm):
    s1=load(E_+f'{v}/dump/{arm}_R0_s1.csv'); s0=load(E_+f'{v}/dump/{arm}_R0_s0.csv')
    P={a:float(b) for a,b in list(csv.reader(open(E_+f'{v}/dump/{arm}_R0_params.csv')))[1:] if a!='__model__'}
    i0=s1['h'].index(0.0); n=len(s1['h'])
    def dev(x,log=False):
        return [ (math.log(s1[x][i])-math.log(s0[x][i])) if log else s1[x][i]-s0[x][i] for i in range(n)]
    ec=P['au_ecm_pac_consumption']; L=P['au_hh_cor_pac_L1']; 
    c=dev('AU_HH_COR',True)
    d={k:dev(k) for k in 'AU_HH_TARGET AU_PV_YH AU_HH_OCOR_L AU_I_GAP AU_PI_GAP AU_TAU_PAYG_GAP AU_WEALTH_GAP AU_Y_GAP AU_WT_H_REAL_GAP AU_DSR_GAP AU_DEP_INC_GAP AU_TR_H_REAL_GAP pe_ocor pe_i_gap pe_pi_gap pe_yh pe_c_tau AU_PROP_H_REAL_GAP AU_YH_DIS_REP AU_YH_RATIO res_AU_HH_COR'.split()}
    lag=lambda x,k=1:[0.0]*k+x[:-k]
    tcomp={'PV income':d['AU_PV_YH'],'potential+TG (OCOR)':d['AU_HH_OCOR_L'],
      'rate gap':[P['au_c_tw_i_live']*x for x in d['AU_I_GAP']],'inflation gap':[P['au_c_tw_pi_live']*x for x in d['AU_PI_GAP']],
      'tax':[P['au_c_pvtax']*x for x in d['AU_TAU_PAYG_GAP']],'wealth':[P['au_c_w']*x for x in lag(d['AU_WEALTH_GAP'])]}
    resid=[d['AU_HH_TARGET'][i]-sum(v_[i] for v_ in tcomp.values()) for i in range(n)]
    f={k+' (target)':[ec*x for x in lag(v_)] for k,v_ in tcomp.items()}
    f['b3 output gap']=[P['b3_c']*x for x in d['AU_Y_GAP']]
    dwt=[d['AU_WT_H_REAL_GAP'][i]-(d['AU_WT_H_REAL_GAP'][i-1] if i else 0) for i in range(n)]
    f['wage bill growth']=[P['alpha_c_wb']*x for x in lag(dwt)]
    f['DSR/deposit']=[P['au_c_dsr']*(d['AU_DSR_GAP'][i]-(d['AU_DSR_GAP'][i-1] if i else 0))+P['au_c_dep']*(d['AU_DEP_INC_GAP'][i]-(d['AU_DEP_INC_GAP'][i-1] if i else 0)) for i in range(n)]
    tr=d['AU_TR_H_REAL_GAP']; f['transfer growth']=[P.get('au_c_trwb',0)*(lag(tr)[i]-lag(tr,2)[i]) for i in range(n)]
    f['PE (expectation terms)']=[d['pe_ocor'][i]+P['au_c_tw_i']*d['pe_i_gap'][i]+P['au_c_tw_pi']*d['pe_pi_gap'][i]+P['au_c_tw_yh']*d['pe_yh'][i]+P['au_c_tw_tau']*d['pe_c_tau'][i] for i in range(n)]
    gnk='pac_consumption_component1_pac_growth_neutrality_correction'
    oc=d['AU_HH_OCOR_L']; f['GN correction']=[P[gnk]*(lag(oc)[i]-lag(oc,2)[i]) for i in range(n)]
    f['residual shock']=[0.0 if x!=x else x for x in d['res_AU_HH_COR']]
    def filt(u):
        y=[0.0]*n
        for i in range(1,n):
            dl=(y[i-1]-y[i-2]) if i>1 else 0
            y[i]=y[i-1]+(-ec*y[i-1]+L*dl+u[i])
        return y
    Q=[1,4,8,12,16,20,25,30,40,60,80]
    at=lambda x,q:x[i0+q-1]
    print('\n==',v,arm,'ec',ec,'L1',L,'c_w',P['au_c_w'],'tw_yh',P['au_c_tw_yh'],'tw_i',P['au_c_tw_i'],'tw_i_live',P['au_c_tw_i_live'],'pvtax',P['au_c_pvtax'],'tgt comp resid max',max(abs(x) for x in resid))
    print('%-28s'%'Q',' '.join('%7d'%q for q in Q))
    print('%-28s'%'C % dev',' '.join('%7.3f'%(100*at(c,q)) for q in Q))
    tot=[0]*n
    for k,u in f.items():
        y=filt(u); tot=[a+b for a,b in zip(tot,y)]
        print('%-28s'%k,' '.join('%7.3f'%(100*at(y,q)) for q in Q))
    print('%-28s'%'sum',' '.join('%7.3f'%(100*at(tot,q)) for q in Q))
    print('--- target and income (100*)')
    for k in ['AU_HH_TARGET','AU_PV_YH','AU_HH_OCOR_L','AU_YH_DIS_REP','AU_WT_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_PROP_H_REAL_GAP','AU_TAU_PAYG_GAP','AU_WEALTH_GAP','AU_Y_GAP']:
        print('%-28s'%k,' '.join('%7.3f'%(100*at(d[k],q)) for q in Q))
    print('%-28s'%'c - target',' '.join('%7.3f'%(100*(at(c,q)-at(d['AU_HH_TARGET'],q-1))) for q in Q))
    for k in ['AU_I_GAP','AU_PI_GAP','AU_U_GAP']:
        x=dev(k); print('%-28s'%(k+' (raw)'),' '.join('%7.3f'%at(x,q) for q in Q))
for a in sys.argv[1:]:
    v,arm=a.split(':'); run(v,arm)

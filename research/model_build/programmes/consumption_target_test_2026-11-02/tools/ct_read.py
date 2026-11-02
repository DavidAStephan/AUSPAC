#!/usr/bin/env python3
"""ct_read.py -- the test row's R0 arms against the papers: consumption, GDP, unemployment, imports by variant (rec = FW base; A income actual; B + no trading-gain terms; C + real wealth)."""
import csv, json, math, sys
E='research/model_build/programmes/consumption_target_test_2026-11-02/evidence/'
def load(f):
    r=list(csv.reader(open(f))); h=r[0]; R=[[float(x) for x in row] for row in r[1:]]
    return {n:[row[i] for row in R] for i,n in enumerate(h)}
PAP={('oil_10pct_8q_ruleoff_neerw','C'):'-0.23/-0.20',('oil_10pct_8q_ruleoff_neerw','Y'):'-0.20/-0.18',('oil_10pct_8q_ruleoff_neerw','U'):'+0.105/+0.077',
 ('mon_100bp','C'):'-0.15/-0.17 (ECB -0.28)',('mon_100bp','Y'):'-0.14/-0.21 (ECB -0.53)',('mon_100bp','U'):'+0.11/+0.13',
 ('fisc_1pct_rho09_ruleoff_neerw','C'):'+0.34/-0.15',('fisc_1pct_rho09_ruleoff_neerw','Y'):'+1.15/+0.86',('fisc_1pct_rho09_ruleoff_neerw','U'):'-0.44/-0.19',
 ('wdr_1pct_rho09_ruleoff_neerw','C'):'+0.09/+0.13',('wdr_1pct_rho09_ruleoff_neerw','Y'):'+0.14/+0.26',('wdr_1pct_rho09_ruleoff_neerw','U'):'-0.07/-0.08',
 ('costpush_1pct_ruleoff_neerw','C'):'-0.25',('costpush_1pct_ruleoff_neerw','Y'):'-0.47',('costpush_1pct_ruleoff_neerw','U'):'+0.18',
 ('prod_1pct_phased_ruleoff_neerw','C'):'+0.72 (Q40)',('prod_1pct_phased_ruleoff_neerw','Y'):'+0.81 (Q40)',('prod_1pct_phased_ruleoff_neerw','U'):'+0.13'}
arms=['oil_10pct_8q_ruleoff_neerw','oil_10pct_sustained_fxfix_neerw','mon_100bp','fisc_1pct_rho09_ruleoff_neerw','wdr_1pct_rho09_ruleoff_neerw','fx_10pct_8q_ruleoff','costpush_1pct_ruleoff_neerw','prod_1pct_phased_ruleoff_neerw']
for arm in arms:
    print('\n',arm)
    for v in ['clone/rec','clone/A','clone/B','clone/C','cloneD/D','cloneD/DnoTG','cloneE2/E']:
        s1=load(E+f'{v}/dump/{arm}_R0_s1.csv'); s0=load(E+f'{v}/dump/{arm}_R0_s0.csv'); i0=s1['h'].index(0.0)
        dl=lambda n,q:100*(math.log(s1[n][i0+q-1])-math.log(s0[n][i0+q-1])); d=lambda n,q:s1[n][i0+q-1]-s0[n][i0+q-1]; Q=range(1,41)
        pk=lambda f:(lambda q:(f(q),q))(max(Q,key=lambda q:abs(f(q))))
        c=pk(lambda q:dl('AU_HH_COR',q)); y=pk(lambda q:dl('AU_YER',q)); u=pk(lambda q:d('AU_U_GAP',q)); m=pk(lambda q:dl('AU_M',q)); inc=pk(lambda q:100*d('AU_YH_DIS_REP',q)); pv=pk(lambda q:100*d('AU_PV_YH',q)); t=pk(lambda q:100*d('AU_HH_TARGET',q))
        print('  %-13s C %+.3f@%-2d(Q40 %+.3f) GDP %+.3f@%-2d(Q40 %+.3f) U %+.3f@%-2d M %+.3f@%-2d | yH %+.3f PV %+.3f tgt %+.3f'%(v,c[0],c[1],dl('AU_HH_COR',40),y[0],y[1],dl('AU_YER',40),u[0],u[1],m[0],m[1],inc[0],pv[0],t[0]))
    print('  papers C',PAP.get((arm,'C'),'-'),'| GDP',PAP.get((arm,'Y'),'-'),'| U',PAP.get((arm,'U'),'-'))

#!/usr/bin/env python3
"""oil_strip_read.py -- oil_strip.csv in percent of the no-shock path (levels from the dump's s0), troughs over Q1-40, and the expenditure account of GDP on the record."""
import csv,collections
E='research/model_build/programmes/oil_real_income_2026-11-02/evidence/'
def load(f):
    r=list(csv.reader(open(f))); h=r[0]; R=[[float(x) for x in row] for row in r[1:]]
    return {n:[row[i] for row in R] for i,n in enumerate(h)}
rows=list(csv.reader(open(E+'oil_strip.csv'))); h=rows[0]
S=collections.defaultdict(dict)
for r in rows[1:]:
    if r[0].startswith('#'): continue
    S[(r[0],r[1])][int(r[2])]={h[i]:float(r[i]) for i in range(3,len(h))}
print('%-34s %6s | %8s %8s | %8s %8s | %8s | %8s'%('arm','w','C min','@Q','GDP min','@Q','U max','M min'))
for k,v in S.items():
    b=load(E+'dump/'+k[0]+'_R0_s0.csv'); i0=b['h'].index(0.0)
    pc=lambda n,q:100*v[q][n]/b[n][i0+q-1]
    Q=range(1,41)
    c=min(Q,key=lambda q:pc('AU_HH_COR',q)); g=min(Q,key=lambda q:pc('AU_YER',q)); u=max(Q,key=lambda q:v[q]['AU_U_GAP']); m=min(Q,key=lambda q:pc('AU_M',q))
    print('%-34s %6s | %+8.3f %8d | %+8.3f %8d | %+8.4f | %+8.3f'%(k[0][:34],k[1],pc('AU_HH_COR',c),c,pc('AU_YER',g),g,v[u]['AU_U_GAP'],pc('AU_M',m)))
for arm in ['oil_10pct_8q_ruleoff_neerw']:
    a=load(E+'dump/'+arm+'_R0_s1.csv'); b=load(E+'dump/'+arm+'_R0_s0.csv'); i0=a['h'].index(0.0)
    print('\nGDP account, contribution pp of GDP (dev $bn / no-shock GDP), R0',arm); Qs=[2,4,8,12,20]
    print('%-22s'%'q',''.join('%9d'%q for q in Qs))
    for n,sgn in [('AU_HH_COR',1),('AU_IB',1),('AU_IH',1),('AU_G',1),('AU_IG',1),('AU_X',1),('AU_M',-1)]:
        print('%-22s'%(('-' if sgn<0 else '')+n),''.join('%+9.4f'%(100*sgn*(a[n][i0+q-1]-b[n][i0+q-1])/b['AU_YER'][i0+q-1]) for q in Qs))
    print('%-22s'%'GDP %',''.join('%+9.4f'%(100*(a['AU_YER'][i0+q-1]-b['AU_YER'][i0+q-1])/b['AU_YER'][i0+q-1]) for q in Qs))
    M=b['AU_M'][i0]/b['AU_YER'][i0]; print('launch M/GDP %.4f C/GDP %.4f; trading loss at P_M +0.42: %.3f %% of GDP; at a fuel share of 0.05: M_E/GDP %.4f'%(M,b['AU_HH_COR'][i0]/b['AU_YER'][i0],0.42*M,0.05*M))

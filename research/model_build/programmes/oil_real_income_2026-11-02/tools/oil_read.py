#!/usr/bin/env python3
"""oil_read.py -- Tier 0 read of the imported-fuel arms (R0, record 43d1771b820a, no model change): prices, income and expenditure from the comparator dump."""
import csv,sys,math
D='research/model_build/programmes/oil_real_income_2026-11-02/evidence/dump/'
def load(f):
    r=list(csv.reader(open(f))); h=r[0]; R=[[float(x) for x in row] for row in r[1:]]
    return {n:[row[i] for row in R] for i,n in enumerate(h)}
Q=[1,2,4,8,12,20,40,80]
for arm in ['oil_10pct_8q_ruleoff_neerw','oil_10pct_sustained_fxfix_neerw']:
    a=load(D+arm+'_R0_s1.csv'); b=load(D+arm+'_R0_s0.csv'); i0=a['h'].index(0.0)
    d=lambda n:[x-y for x,y in zip(a[n],b[n])]
    dl=lambda n:[100*(math.log(x)-math.log(y)) for x,y in zip(a[n],b[n])]
    print('\n===',arm); print('%-34s'%'q',''.join('%9d'%q for q in Q))
    def row(n,x): print('%-34s'%n,''.join('%+9.3f'%x[i0+q-1] for q in Q))
    sect=sys.argv[1:] 
    for n in ['AU_P_FUEL_USD_L','AU_P_FUEL_AUD_L','AU_P_M_E_L','AU_P_M_L','AU_P_EN_L','AU_P_EN_STAR_L','AU_P_C_L','AU_P_STAR_L','AU_PADJ_C','AU_P_QNM_L','AU_PTREND_L']:
        if n in a: row(n,d(n))
    for n in ['AU_PI_AU','AU_PI_C','AU_PI_AU_EN','AU_PI_GAP','AU_PIBAR','AU_I_GAP']:
        if n in a: row(n+' %/q',d(n))
    for n,lab in [('AU_W','nominal wage'),('AU_PQ_NM','VA price PQ_NM'),('AU_HH_DIR','real wage bill HH_DIR'),('AU_HH_COR','consumption'),('AU_YER','GDP'),('AU_IB','business inv'),('AU_IH','dwelling inv'),('AU_X','exports'),('AU_M','imports'),('AU_G','gov cons'),('AU_COE','COE nominal'),('AU_YEN','nominal GDP'),('AU_VN_NM','market VA nominal')]:
        if n in a: row(lab,dl(n))
    for n in ['AU_U_GAP','AU_Y_GAP','AU_MARGIN_NM','AU_WT_H_REAL_GAP','AU_PROP_H_REAL_GAP','AU_TR_H_REAL_GAP','AU_YH_INC_AGG','AU_YH_DIS_REP','AU_RW_L','AU_WEALTH_GAP','AU_HH_OCOR_L','AU_HH_TARGET']:
        if n in a: row(n,[100*x if n.startswith(('AU_WT','AU_PROP_H','AU_TR_H','AU_YH','AU_WEALTH','AU_HH','AU_RW')) else x for x in d(n)])

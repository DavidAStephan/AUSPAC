#!/usr/bin/env python3
"""c_trial_read.py <tag> ... -- consumption and GDP paths and half-recovery for the R0 trial variants."""
import csv,math,sys
S='/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/ctrial/'
def load(f):
    r=list(csv.reader(open(f))); h=r[0]; R=[[float(x) for x in row] for row in r[1:]]
    return {n:[row[i] for row in R] for i,n in enumerate(h)}
Q=[4,8,12,16,20,25,30,40,60,80]
for arm in ['mon_100bp','fisc_1pct_rho09_ruleoff_neerw','costpush_1pct_ruleoff_neerw','prod_1pct_phased_ruleoff_neerw']:
    print(arm,'Q',' '.join('%7d'%q for q in Q),' peak, half')
    for L in sys.argv[1:]:
        for vn,v in (('C','AU_HH_COR'),('Y','AU_YER')):
            try: s1=load(S+L+'/dump/'+arm+'_R0_s1.csv'); s0=load(S+L+'/dump/'+arm+'_R0_s0.csv')
            except Exception: continue
            i0=s1['h'].index(0.0); p=[100*(math.log(s1[v][i0+q])-math.log(s0[v][i0+q])) for q in range(160)]
            pk=max(range(160),key=lambda i:abs(p[i])); hr=next((i+1 for i in range(pk,160) if abs(p[i])<=abs(p[pk])/2),None)
            print('%-7s%-2s'%(L,vn),' '.join('%7.3f'%p[q-1] for q in Q),' %+.3f@Q%d, Q%s'%(p[pk],pk+1,hr))

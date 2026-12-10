"""Reduced-EMMA scope: intermediate input shares of the non-mining MARKET sector, ABS IO Table 5
(industry x industry, direct allocation of imports), sector partition as data/build_io_bridge.m."""
import pandas as pd, numpy as np, sys
X='data/io_tables_australia.xlsx'
code=pd.read_excel(X,sheet_name='code',header=None)
t5=pd.read_excel(X,sheet_name='Table 5',header=None)
codes=[]; labels=[]
for _,r in code.iterrows():
    v=r[0]
    try: c=int(round(float(v)))
    except: continue
    codes.append(c); labels.append(str(r[1]) if len(r)>1 else '')
codes=codes[:115]; labels=labels[:115]
MIN=[601,701,801,802,901,1001]; AG=[101,102,103,201,301,401,501]
NONMKT=[7501,7601,7701,8010,8110,8210,8401,8601,6700,6701]
pos=lambda L:[codes.index(c) for c in L]
mn,ag,nm=pos(MIN),pos(AG),pos(NONMKT)
mk=[i for i in range(115) if i not in mn+ag+nm]
num=lambda v: float(v) if pd.notna(v) and str(v).strip() not in ('','-') else 0.0
Z=np.array([[num(t5.iat[r+1,c+1]) for c in range(115)] for r in range(115)])
row=lambda R: np.array([num(t5.iat[R-1,c+1]) for c in range(115)])   # MATLAB 1-based row
x=row(127); v1=row(129); p6=row(125); t1=row(118)
assert np.allclose(Z.sum(0),t1,rtol=1e-4,atol=1e-3)
X_mk=x[mk].sum()
def sh(rows): return Z[np.ix_(rows,mk)].sum()/X_mk
energy=[i for i,l in enumerate(labels) if any(k in l.lower() for k in ('electricity','gas supply','petroleum and coal'))]
print('market sector: %d industries, gross output %.0f $m, VA share %.4f' % (len(mk),X_mk,v1[mk].sum()/X_mk))
print('energy industries (by label):', [(codes[i],labels[i]) for i in energy])
print('input shares of market gross output:')
print('  domestic mining                 %.4f' % sh(mn))
print('  domestic agriculture            %.4f' % sh(ag))
print('  domestic energy (market inds)   %.4f' % sh([i for i in energy if i in mk]))
print('  domestic market (own sector)    %.4f' % sh(mk))
print('  domestic non-market+dwellings   %.4f' % sh(nm))
print('  imports (P6, direct alloc.)     %.4f' % (p6[mk].sum()/X_mk))
print('  all domestic intermediates      %.4f' % (t1[mk].sum()/X_mk))
print('  domestic ex own-sector + imports %.4f' % ((t1[mk].sum()-Z[np.ix_(mk,mk)].sum()+p6[mk].sum())/X_mk))

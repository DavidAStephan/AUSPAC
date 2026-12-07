import numpy as np, pandas as pd, scipy.sparse as sp, scipy.sparse.linalg as sl
L=pd.read_csv('/Users/davidstephan/Documents/AUSPAC/data/labour_macro_series.csv').dropna(subset=['unemployment_rate_sa'])
u=L.unemployment_rate_sa.values; n=len(u)
def hp(y,lam=1e5):
    m=len(y); e=np.ones(m); D=sp.diags([e[:-2],-2*e[:-2],e[:-2]],[0,1,2],shape=(m-2,m))
    return sl.spsolve((sp.eye(m)+lam*(D.T@D)).tocsc(),y)
full=hp(u)
# (a) flat extension: latest NAIRU if u stays at its latest value for h more quarters
for h in (4,8,12):
    t=hp(np.r_[u,np.full(h,u[-1])]); print('flat u extension %2d q: NAIRU(2026Q2) %.4f vs %.4f, change %+.4f; gap %+.4f'%(h,t[n-1],full[-1],t[n-1]-full[-1],u[-1]-t[n-1]))
# (b) rolling end-point revision statistics: revision at the end of a sample ending k q before the last, for all ends from 1990Q1 on
for k in (4,8,12):
    r=[]
    for m in range(n-k,n-k+1): pass
    rev=[]
    for m in range(48,n+1-k):          # sample ends at m, revised using sample ending m+k
        a=hp(u[:m])[-1]; b=hp(u[:m+k])[m-1]; rev.append(b-a)
    rev=np.array(rev); print('rolling end-point revision, k=%2d: n=%d mean %+.3f sd %.3f mean|rev| %.3f max|rev| %.3f'%(k,len(rev),rev.mean(),rev.std(ddof=1),np.abs(rev).mean(),np.abs(rev).max()))

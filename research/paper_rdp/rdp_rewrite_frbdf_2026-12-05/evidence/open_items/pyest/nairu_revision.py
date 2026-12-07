import numpy as np, pandas as pd, scipy.sparse as sp, scipy.sparse.linalg as sl
root='/Users/davidstephan/Documents/AUSPAC/'
L=pd.read_csv(root+'data/labour_macro_series.csv'); L=L.dropna(subset=['unemployment_rate_sa'])
q=pd.PeriodIndex(pd.to_datetime(L.date),freq='Q').astype(str); u=L.unemployment_rate_sa.values
def hp(y,lam=1e5):
    n=len(y); e=np.ones(n); D=sp.diags([e[:-2],-2*e[:-2],e[:-2]],[0,1,2],shape=(n-2,n))
    return sl.spsolve((sp.eye(n)+lam*(D.T@D)).tocsc(),y)
full=hp(u)
h=pd.read_csv(root+'auspac/probes/contrib_history.csv',comment='#').set_index('date')
chk=pd.Series(full,index=q).reindex(h.index)
print('check vs AU_UBAR: n=%d max|diff|=%.2e'%(chk.notna().sum(),(chk-h.AU_UBAR).abs().max()))
n=len(u); out=[]
print('last',q[-1],'u=%.4f full NAIRU=%.4f gap=%.4f'%(u[-1],full[-1],u[-1]-full[-1]))
for k in (0,4,8,12):
    m=n-k; t=hp(u[:m])
    # end-point revision at the sample end, and at the latest quarter vs its trend as it would have stood
    print('truncated at %s (k=%d): NAIRU at end (trunc) %.4f, full-sample %.4f, revision (full-trunc) %+.4f; u at end %.4f, gap trunc %+.4f, full %+.4f'%(q[m-1],k,t[-1],full[m-1],full[m-1]-t[-1],u[m-1],u[m-1]-t[-1],u[m-1]-full[m-1]))
    if k: print('   max |rev| over last 12q of trunc sample %.4f; mean abs over whole truncated sample %.4f'%(np.abs(full[m-12:m]-t[m-12:])).max(), 0) if False else None
# latest-quarter NAIRU as estimated on each truncated sample, extrapolated? report trunc-sample NAIRU path value at each q and the full value
rows=[]
for k in (4,8,12):
    m=n-k; t=hp(u[:m]); rows.append((k,q[m-1],t[-1],full[m-1],full[m-1]-t[-1],u[m-1]-t[-1],u[m-1]-full[m-1],np.abs(full[m-8:m]-t[m-8:]).mean()))
pd.DataFrame(rows,columns=['k','end','nairu_trunc','nairu_full','revision','ugap_trunc','ugap_full','mean_abs_rev_last8']).to_csv(root+'research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/open_items/pyest/nairu_revision.csv',index=False,float_format='%.4f')
print(pd.read_csv(root+'research/paper_rdp/rdp_rewrite_frbdf_2026-12-05/evidence/open_items/pyest/nairu_revision.csv').to_string())

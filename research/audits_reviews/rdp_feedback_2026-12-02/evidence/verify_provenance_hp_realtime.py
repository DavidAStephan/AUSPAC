import csv, numpy as np, sys
from scipy import sparse
from scipy.sparse.linalg import spsolve
rows=list(csv.DictReader(open(sys.argv[1])))
d=[r['date'] for r in rows]; u=np.array([float(r['unemployment_rate_sa']) if r['unemployment_rate_sa'] not in ('','NaN') else np.nan for r in rows])
ok=np.isfinite(u); d=[x for x,k in zip(d,ok) if k]; u=u[ok]
def hp(y,lam):
    n=len(y); D=sparse.diags([1,-2,1],[0,1,2],shape=(n-2,n)); return spsolve(sparse.eye(n)+lam*D.T@D, y)
full=hp(u,1e5); n=len(u)
print('n',n,d[0],d[-1],'full-sample trend at end %.3f, u end %.3f'%(full[-1],u[-1]))
# real-time endpoints for the last 80 quarters, final revision = endpoint - full-sample value (only interior t where later data exist)
rev=[];tm=[]
for t in range(n-80,n):
    tr=hp(u[:t+1],1e5); rev.append(tr[-1]-full[t]); tm.append(u[max(0,t-39):t+1].mean()-full[t])
rev=np.array(rev); tm=np.array(tm)
k=slice(0,len(rev)-12)  # only origins with >=12 later quarters
print('HP(1e5) endpoint minus full-sample (origins with >=12q of later data): mean %.3f  mean|.| %.3f  max|.| %.3f  sd %.3f'%(rev[k].mean(),np.abs(rev[k]).mean(),np.abs(rev[k]).max(),rev[k].std()))
print('40q trailing mean minus full-sample HP           : mean %.3f  mean|.| %.3f  max|.| %.3f'%(tm[k].mean(),np.abs(tm[k]).mean(),np.abs(tm[k]).max()))
print('trailing mean minus full HP at the last quarter: %.3f'%(u[-40:].mean()-full[-1]))
for j in (-1,-2,-4,-8):
    tr=hp(u[:n+j+1] if j<-1 else u,1e5)
# revision of the launch-date trend as data are added: compare trend at T-8 from sample ending T-8 vs full
for h in (4,8,12,20):
    t=n-1-h; print('origin %s: endpoint %.3f, full-sample %.3f, revision after %d q %.3f'%(d[t],hp(u[:t+1],1e5)[-1],full[t],h,full[t]-hp(u[:t+1],1e5)[-1]))
print('--- origins 2000Q1..2019Q4 (no pandemic in the window to the origin)')
idx=[i for i,x in enumerate(d) if '2000-01-01'<=x<='2019-10-01']
r=np.array([hp(u[:t+1],1e5)[-1]-full[t] for t in idx]); m=np.array([u[t-39:t+1].mean()-full[t] for t in idx])
print('HP endpoint - full HP: mean %.3f mean|.| %.3f max|.| %.3f ; trailing40 - full HP: mean %.3f mean|.| %.3f'%(r.mean(),np.abs(r).mean(),np.abs(r).max(),m.mean(),np.abs(m).mean()))

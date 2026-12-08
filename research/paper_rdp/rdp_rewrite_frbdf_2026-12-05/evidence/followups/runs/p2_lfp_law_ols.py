#!/usr/bin/env python3
"""p2_lfp_law_ols.py -- the participation gap law (consumption_joint.mod:3578) estimated on history, to see what the data say about
alpha_lfp_u (ported -0.15, calibrated) and so whether a loop-gain-preserving pair (phi 1, alpha -0.075) or (phi 1, alpha -0.15) sits
against a significant estimate. LFP_GAP_t = rho*LFP_GAP_{t-1} + alpha*U_GAP_{t-1}/100 + e (no constant; with a constant also).
Read-only. Token: P2 LFP OLS: DONE."""
import numpy as np, scipy.io as sio, os
REPO='/Users/davidstephan/Documents/AUSPAC'; HERE=os.path.dirname(os.path.abspath(__file__))
m=sio.loadmat(os.path.join(REPO,'auspac/data/dbase_updated.mat')); names=[n[0][0] for n in m['NAMES__']]; D=m['DATA__']
s=lambda n: D[:,names.index(n)].astype(float)
G=s('AU_LFP_GAP'); UG=s('AU_U_GAP'); n=len(G)
yrs=[1993+(i//4) for i in range(n)]
out=[]
def ols(msk,label,const=False):
    y=G[1:]; X=[G[:-1], UG[:-1]/100]
    if const: X=[np.ones(n-1)]+X
    X=np.column_stack(X); k=msk[1:]&np.isfinite(y)&np.all(np.isfinite(X),1)
    b,*_=np.linalg.lstsq(X[k],y[k],rcond=None); e=y[k]-X[k]@b; s2=e@e/(k.sum()-X.shape[1])
    V=s2*np.linalg.inv(X[k].T@X[k]); se=np.sqrt(np.diag(V))
    # Newey-West (4 lags) as well
    u=X[k]*e[:,None]; S=u.T@u
    for L in range(1,5):
        w=1-L/5; G_=u[L:].T@u[:-L]; S+=w*(G_+G_.T)
    XtXi=np.linalg.inv(X[k].T@X[k]); Vnw=XtXi@S@XtXi; senw=np.sqrt(np.diag(Vnw))
    j=X.shape[1]-1; ia=j; ir=j-1
    t_a=b[ia]/se[ia]; t_a_nw=b[ia]/senw[ia]
    line=(f'{label:30s} T {k.sum():3d}  rho {b[ir]:+.4f} (s.e. {se[ir]:.4f})  alpha {b[ia]:+.4f} (s.e. {se[ia]:.4f}, t {t_a:+.2f}; NW s.e. {senw[ia]:.4f}, t {t_a_nw:+.2f})'
          f'  t vs -0.15 {(b[ia]+0.15)/senw[ia]:+.2f}, t vs -0.075 {(b[ia]+0.075)/senw[ia]:+.2f} (NW)  long-run alpha/(1-rho) {b[ia]/(1-b[ir]):+.3f}')
    print(line); out.append(line)
al=np.ones(n,bool); cov=np.array([y in (2020,2021) for y in yrs])
ols(al,'full sample'); ols(~cov,'ex 2020-21'); ols(np.array([y>=2000 for y in yrs])&~cov,'2000 on, ex 2020-21'); ols(al,'full, with constant',True)
out.append('P2 LFP OLS: DONE'); print(out[-1])
open(os.path.join(HERE,'p2_lfp_law_ols.txt'),'w').write('\n'.join(out)+'\n')

import pandas as pd, numpy as np
d=pd.read_csv('auspac/probes/contrib_history.csv',comment='#')
y=(d.AU_YH_DIS_REP-d.X_AU_YHREF).values
yr=d.date.str[:4].astype(int).values; q=d.date.str[-1].astype(int).values
bad=np.isin(yr,[2020,2021])
def fit(const,mode,lab):
    yl=np.r_[np.nan,y[:-1]]; m=np.isfinite(yl)
    if mode=='t': m&=~bad
    if mode=='both': m&=~bad&~np.r_[False,bad[:-1]]
    if mode=='pre': m&=(yr<2020)
    X=np.c_[np.ones(m.sum()),yl[m]] if const else yl[m][:,None]
    Y=y[m]; b=np.linalg.solve(X.T@X,X.T@Y); r=Y-X@b; n,k=X.shape
    XtXi=np.linalg.inv(X.T@X); se=np.sqrt(r@r/(n-k)*XtXi[-1,-1])
    L=int(np.floor(4*(n/100)**(2/9))); S=(X*r[:,None]).T@(X*r[:,None])
    for l in range(1,L+1):
        w=1-l/(L+1); G=(X[l:]*r[l:,None]).T@(X[:-l]*r[:-l,None]); S+=w*(G+G.T)
    Vn=XtXi@S@XtXi*n/(n-k); sen=np.sqrt(Vn[-1,-1])
    print('%-28s const=%d n=%d rho=%.4f se=%.4f t=%.1f  NWse(L=%d)=%.4f  t_vs_0.9636=%.2f  CI95=[%.4f,%.4f] NWCI=[%.4f,%.4f]'%(lab,const,n,b[-1],se,b[-1]/se,L,sen,(b[-1]-.9636)/se,b[-1]-1.96*se,b[-1]+1.96*se,b[-1]-1.96*sen,b[-1]+1.96*sen))
    return n
for mode,lab in [('t','drop t in 2020-21'),('both','drop t or t-1 in 2020-21'),('pre','pre-2020 only'),('all','full')]:
    for c in (1,0): fit(c,mode,lab)
print(d.date.iloc[0])

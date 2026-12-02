# Read-only empirical reads for verify_trade_fx.md (2026-12-02). Python on auspac/data/dbase_updated.mat; NOT an AUSPAC artefact:
# repeat in the block's own frame before quoting. Usage (repo root): python3 research/audits_reviews/rdp_feedback_2026-12-02/tools/trade_fx_reads.py
import scipy.io as s, numpy as np
m=s.loadmat('auspac/data/dbase_updated.mat',squeeze_me=True,struct_as_record=False)
N=[str(x) for x in m['NAMES__']]; D=m['DATA__']; print('init',m['INIT__'],'T',D.shape[0])
g=lambda n: D[:,N.index(n)].astype(float)
def ols(y,X):
    b,_,_,_=np.linalg.lstsq(X,y,rcond=None); e=y-X@b; s2=e@e/(len(y)-X.shape[1]); V=s2*np.linalg.inv(X.T@X); return b,np.sqrt(np.diag(V)),e
def adf(x,p=1,const=True):
    x=x[np.isfinite(x)]; dx=np.diff(x); y=dx[p:]; cols=[x[p:-1]]+[dx[p-j:-j] for j in range(1,p+1)]
    if const: cols.append(np.ones(len(y)))
    b,se,_=ols(y,np.column_stack(cols)); return b[0]/se[0], 1+b[0], len(y)
def ar1(x):
    x=x[np.isfinite(x)]; b,se,_=ols(x[1:],np.column_stack([x[:-1]])); return b[0],se[0]
S=g('AU_S_GAP'); SB=g('AU_S_BAR'); P=g('AU_PCOM_BAR'); PL=g('AU_PCOM_L')
k=np.isfinite(S)&np.isfinite(P); norm=np.nanmean(P[np.isfinite(P)])
print('max|PCOM_L-PCOM_BAR| on history', np.nanmax(np.abs(PL-P)))
print('pcom norm',norm,'pcom last',P[k][-1],'last-norm',P[k][-1]-norm)
print('S_GAP: last',S[k][-1],'mean',S[k].mean(),'sd',S[k].std(),'AR1',ar1(S[k]),'ADF(1) t, rho, n',adf(S[k]))
for th in (0.30,0.3996,0.404):
    S2=S[k]+100*(th-0.214)*(P[k]-norm)   # gap if history S_BAR loaded th on the commodity level (S_GAP = RER - S_BAR, S_BAR=-100*th*(p-norm))
    pr=S2[1:]-0.775*S2[:-1]
    print('theta',th,': gap last %.2f sd %.2f AR1 %.3f ADF t %.2f rho %.3f | premium AR1 %.3f (se %.3f)'%(S2[-1],S2.std(),ar1(S2)[0],adf(S2)[0],adf(S2)[1],*ar1(pr)))
pr=S[k][1:]-0.775*S[k][:-1]; print('premium (0.214 history) AR1',ar1(pr))
# free AR(2) on the gap = what (1-0.775L)(1-0.46L) imposes: 1.235, -0.356
x=S[k]; b,se,_=ols(x[2:],np.column_stack([x[1:-1],x[:-2]])); print('free AR(2) on S_GAP',b,se,'sum',b.sum(),' imposed 1.2348,-0.3564 sum 0.8784')
# regression of gap on commodity level: does the 0.214 gap still load on pcom?
b,se,_=ols(S[k],np.column_stack([P[k]-norm,np.ones(k.sum())])); print('S_GAP on (pcom-norm): b %.2f se(OLS) %.2f (percent per unit log) -> residual loading %.3f'%(b[0],se[0],-b[0]/100))

# ---------------- imports ECM (imports.m:209-213, ROW E1-m) replicated, then variants (comments 95, 206, 254)
print('\n==== IMPORTS')
T=D.shape[0]; yr=1993+np.arange(T)//4; qq=np.arange(T)%4+1   # init 1993Q1
i1=int(np.where((yr==1995)&(qq==1))[0][0]); i2=int(np.where((yr==2026)&(qq==2))[0][0]); r=np.arange(i1,i2+1)
lm=np.log(g('AU_M')); MO=g('AU_M_O'); IAD=g('AU_IAD_L'); GI=g('AU_G_IAD'); gm=0.5536810775594332/100
print('AU_G_IAD history: min %.6f max %.6f ; au_g_m/100 %.6f ; mean dlog M %.5f ; mean d IAD %.5f (range)'%(np.nanmin(GI[r]),np.nanmax(GI[r]),gm,np.nanmean(np.diff(lm)[r-1]),np.nanmean(np.diff(IAD)[r-1])))
y=(lm[r]-lm[r-1])-gm-(IAD[r]-IAD[r-1]-GI[r]); X=np.column_stack([MO[r-1]-lm[r-1],(lm[r-1]-lm[r-2])-gm]); k=np.isfinite(y)&np.all(np.isfinite(X),1)
def rep(tag,y,X,names):
    b,se,e=ols(y,X); print('  %-46s n %3d : '%(tag,len(y))+' | '.join('%s %+.4f (t %.2f)'%(n,bb,bb/ss) for n,bb,ss in zip(names,b,se)))
rep('as the block (no intercept)',y[k],X[k],['EC','L1'])
rep('+ intercept',y[k],np.column_stack([X[k],np.ones(k.sum())]),['EC','L1','c'])
cov=(yr[r]>=2020)&(yr[r]<=2021)
rep('excluding 2020Q1-2021Q4 as dependent quarters',y[k&~cov],X[k&~cov],['EC','L1'])
cov2=cov|((yr[r]==2022)&(qq[r]==1))
rep('excluding 2020Q1-2022Q1 (lag clean too)',y[k&~cov2],X[k&~cov2],['EC','L1'])
Dm=np.column_stack([(yr[r]==Y)&(qq[r]==Q) for Y in (2020,2021) for Q in (1,2,3,4)]).astype(float)
rep('one dummy per quarter 2020Q1-2021Q4',y[k],np.column_stack([X[k],Dm[k]]),['EC','L1']+['d']*8)
pre=yr[r]<=2019
rep('sample to 2019Q4',y[k&pre],X[k&pre],['EC','L1'])
gapm=(MO-lm)[r]; print('  import target gap AU_M_O-log(AU_M): sd %.4f last %.4f AR1 %.3f ; ADF(1) t %.2f rho %.3f n %d ; ADF(4) t %.2f'%(np.nanstd(gapm),gapm[-1],ar1(gapm)[0],*adf(gapm,1),adf(gapm,4)[0]))
gp=gapm[yr[r]<=2019]; print('  same to 2019Q4: ADF(1) t %.2f rho %.3f n %d'%adf(gp,1))
# ---------------- non-resource exports (exports.m:102-108, ROW XT) (comment 175)
print('\n==== NON-RESOURCE EXPORTS')
xy=np.log(g('AU_X_NR'))-g('AU_WDR_L'); rer=g('AU_RER_PQ_GAP'); tr=g('AU_XNR_TR')
Dx=np.column_stack([(yr[r]==Y)&(qq[r]==Q) for Y in (2020,2021) for Q in (1,2,3,4)]).astype(float)
def nw(y,X,L=8):
    b=np.linalg.lstsq(X,y,rcond=None)[0]; e=y-X@b; Q=np.linalg.inv(X.T@X); Xe=X*e[:,None]; S=Xe.T@Xe
    for l in range(1,L+1):
        G=Xe[l:].T@Xe[:-l]; S+= (1-l/(L+1))*(G+G.T)
    return b,np.sqrt(np.diag(Q@S@Q)),e
Xx=np.column_stack([np.ones(len(r)),rer[r],tr[r],Dx]); b,se,e=nw(xy[r],Xx)
print('  as the block: gamma %+.4f (NW t %.2f) trend %+.4f (NW t %.2f) n %d'%(b[1],b[1]/se[1],b[2],b[2]/se[2],len(r)))
nd=~cov
print('  residual (dummied quarters are zero by construction): AR1 %.3f ; ADF(1) on the 118 undummied-quarter residual run-together t %.2f rho %.3f'%(ar1(e[nd])[0],*adf(e[nd],1)[:2]))
Xn=np.column_stack([np.ones(len(r)),rer[r],tr[r]]); b2,se2,e2=nw(xy[r],Xn); print('  no dummies: gamma %+.4f (NW t %.2f) trend %+.4f ; residual AR1 %.3f ADF(1) t %.2f rho %.3f ADF(4) t %.2f'%(b2[1],b2[1]/se2[1],b2[2],ar1(e2)[0],*adf(e2,1)[:2],adf(e2,4)[0]))
Xp=Xn[pre]; b3,se3,e3=nw(xy[r][pre],Xp); print('  to 2019Q4: gamma %+.4f (NW t %.2f) trend %+.4f ; residual AR1 %.3f ADF(1) t %.2f rho %.3f'%(b3[1],b3[1]/se3[1],b3[2],ar1(e3)[0],*adf(e3,1)[:2]))
def adft(x,p=1):   # ADF with constant and trend
    x=x[np.isfinite(x)]; dx=np.diff(x); y=dx[p:]; cols=[x[p:-1]]+[dx[p-j:-j] for j in range(1,p+1)]+[np.ones(len(y)),np.arange(len(y))]
    b,se,_=ols(y,np.column_stack(cols)); return b[0]/se[0],1+b[0]
print('  the series: export share log(X_NR)-WDR ADF(1) c+trend t %.2f rho %.3f ; RER_PQ_GAP ADF(1) c t %.2f rho %.3f, c+trend t %.2f'%(*adft(xy[r]),*adf(rer[r],1)[:2],adft(rer[r])[0]))
xg=g('AU_X_NR_GAP')[r]; print('  AU_X_NR_GAP in the dbase: sd %.4f last %.4f AR1 %.3f ADF(1) t %.2f rho %.3f'%(np.nanstd(xg),xg[-1],ar1(xg)[0],*adf(xg,1)[:2]))
# ECM second stage with the same form as the host, for au_x_us reference (comment 253 is a provenance question; nothing estimated here)

# ---------------- the gap law's interest leg on history in LEVEL form (comment 111): does the belief sum predict the gap?
print('\n==== GAP LAW, LEVEL FORM ON HISTORY')
for nm in ('AU_PV_FRB','X_AU_FRBREF','AU_S_PREM','AU_PV_I_UIP'):
    print('  in dbase_updated:',nm, nm in N)
if 'AU_PV_FRB' in N or 'X_AU_FRBREF' in N:
    pv=g('AU_PV_FRB') if 'AU_PV_FRB' in N else g('X_AU_FRBREF')
    kk=np.isfinite(S)&np.isfinite(pv); idx=np.where(kk)[0]; idx=idx[idx>0]; idx=idx[np.isfinite(S[idx-1])]
    yy=S[idx]-0.775*S[idx-1]; xx=-(1-0.775)*(pv[idx]-np.mean(pv[idx]))
    for tag,X in (('y = S - 0.775 S(-1) on -(0.225)*(PV - mean) + c',np.column_stack([xx,np.ones(len(idx))])),('... + lagged y (premium AR)',np.column_stack([xx[1:],np.ones(len(idx)-1),yy[:-1]]))):
        y2=yy if X.shape[0]==len(yy) else yy[1:]
        b,se,e=nw(y2,X); print('  %-52s n %d: loading %+.3f (NW se %.3f; law imposes +1; t vs 0 %.2f, vs 1 %.2f)'%(tag,len(y2),b[0],se[0],b[0]/se[0],(b[0]-1)/se[0]))
    X=np.column_stack([S[idx-1],-(pv[idx]-np.mean(pv[idx])),np.ones(len(idx))]); b,se,e=nw(S[idx],X); print('  free: S on S(-1), -(PV-mean), c: rho %.3f (se %.3f), PV loading %+.3f (se %.3f; law 0.225)'%(b[0],se[0],b[1],se[1]))

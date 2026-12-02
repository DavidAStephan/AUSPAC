# Read-only empirical reads for verify_fiscal_monetary.md (2026-12-02). Python on auspac/data/dbase_updated.mat; NOT an AUSPAC artefact:
# repeat in the block's own frame before quoting. Usage (repo root):
#   python3 research/audits_reviews/rdp_feedback_2026-12-02/tools/fiscal_monetary_reads.py
import scipy.io as s, numpy as np, csv
m=s.loadmat('auspac/data/dbase_updated.mat',squeeze_me=True,struct_as_record=False)
N=[str(x) for x in m['NAMES__']]; D=m['DATA__']; T=D.shape[0]
g=lambda n: D[:,N.index(n)].astype(float)
yr=1993+np.arange(T)//4; qq=np.arange(T)%4+1
idx=lambda Y,Q: int(np.where((yr==Y)&(qq==Q))[0][0])
def ols(y,X):
    b,_,_,_=np.linalg.lstsq(X,y,rcond=None); e=y-X@b; s2=e@e/(len(y)-X.shape[1]); V=s2*np.linalg.inv(X.T@X); return b,np.sqrt(np.diag(V))
def hp(y,lam):
    n=len(y); K=np.zeros((n-2,n))
    for i in range(n-2): K[i,i:i+3]=[1,-2,1]
    return np.linalg.solve(np.eye(n)+lam*K.T@K,y)

# ================= comment 141: the rule on a one-sided (real-time-style) unemployment gap
print('==== 141 POLICY RULE (policy.m:109-117 replicated: OLS of I_GAP - u_r*U_GAP(-1) on I_GAP(-1), PI_GAP_TAR(-1), 1995Q1..2026Q2)')
I=g('AU_I_GAP'); PG=g('AU_PI_GAP_TAR'); UG=g('AU_U_GAP'); UO=g('AU_U_OBS'); UB=g('AU_UBAR')
r=np.arange(idx(1995,1),idx(2026,2)+1); ufix=-0.0273056
def rule(ug,label,free=False,mask=None):
    rr=r if mask is None else r[mask]
    y=I[rr]-(0 if free else ufix*ug[rr-1]); X=[I[rr-1],PG[rr-1]]+([ug[rr-1]] if free else [])
    X=np.column_stack(X); k=np.isfinite(y)&np.all(np.isfinite(X),1); b,se=ols(y[k],X[k])
    lr_u = (b[2]/(1-b[0])) if free else ufix/(1-b[0])
    print('  %-58s n %3d rho %.4f (se %.4f) pi_r %.4f (se %.4f)%s  LR pi %.3f LR u %.3f'%(label,k.sum(),b[0],se[0],b[1],se[1],
          (' u_r %.4f (se %.4f, t vs -0.0273 %+.2f)'%(b[2],se[2],(b[2]-ufix)/se[2])) if free else '', b[1]/(1-b[0]), lr_u))
    return b
k=np.isfinite(UO); print('  control: dbase U_GAP == U_OBS - UBAR: max|d| %.2e'%np.nanmax(np.abs(UG-(UO-UB))))
tw=np.full(T,np.nan); tw[k]=hp(UO[k],1e5); print('  control: two-sided HP(1e5) on the dbase U_OBS sample vs AU_UBAR: max|d| %.3f pp (AU_UBAR is filtered on the longer raw series)'%np.nanmax(np.abs(tw-UB)))
os_=np.full(T,np.nan); f=np.where(k)[0]
for t in f:
    if t-f[0]>=11: os_[t]=hp(UO[f[0]:t+1],1e5)[-1]
UG1=UO-os_; UG2=UO-tw
print('  one-sided gap minus the record gap: mean %+.3f sd %.3f max|.| %.3f pp (1995Q1..2026Q2)'%(np.nanmean((UG1-UG)[r]),np.nanstd((UG1-UG)[r]),np.nanmax(np.abs((UG1-UG)[r]))))
rule(UG,'record gap, conditional (reproduces 0.960038 / 0.040731)')
rule(UG,'record gap, conditional, on the one-sided sample (1996Q1 on)',mask=np.isfinite(UG1[r-1]))
rule(UG,'record gap, u_r free (my OLS; the block prints 0.960045/0.041934/-0.021843 by dyn_ols, NOT reproduced)',free=True)
rule(UG,'record gap, u_r free, on the one-sided sample',free=True,mask=np.isfinite(UG1[r-1]))
rule(UG2,'two-sided HP on the dbase sample, u_r free',free=True)
rule(UG1,'ONE-SIDED HP(1e5) gap, conditional',free=False)
rule(UG1,'ONE-SIDED HP(1e5) gap, u_r free',free=True)
fl=~((r>=idx(2020,2))&(r<=idx(2022,2)))
rule(UG,'record gap, u_r free, ex floor 2020Q2-2022Q1 (+lag)',free=True,mask=fl)
rule(UG1,'ONE-SIDED gap, u_r free, ex floor',free=True,mask=fl)

# ================= comment 211: model nominal GDP (AU_YEN) against the ABS current-price GDP (RBA H1, ABS 5206)
print('\n==== 211 NOMINAL GDP: AU_YEN (build_sector_layer.m:163-164) vs ABS current-price GDP (data/rba_h1_gdp_2026q1.csv, $m)')
rows=list(csv.reader(open('data/rba_h1_gdp_2026q1.csv',encoding='utf-8-sig')))
hdr=rows[1]; jn=hdr.index('Nominal GDP'); dat={}
for rw in rows:
    if len(rw)>jn and rw[0][:1].isdigit():
        try: dat[rw[0]]=float(rw[jn])
        except ValueError: pass
import datetime
def key2q(kk):
    for fmt in ('%b-%Y','%d/%m/%Y','%Y-%m-%d','%d-%b-%Y'):
        try: d=datetime.datetime.strptime(kk,fmt); return d.year,(d.month-1)//3+1
        except: pass
    return None
abs_n=np.full(T,np.nan)
for kk,v in dat.items():
    q=key2q(kk)
    if q and (yr==q[0]).any():
        w=np.where((yr==q[0])&(qq==q[1]))[0]
        if len(w): abs_n[w[0]]=v/1000.0
YEN=g('AU_YEN'); ok=np.isfinite(YEN)&np.isfinite(abs_n)
if ok.sum()>10:
    rat=100*np.log(YEN[ok]/abs_n[ok]); qs=[(yr[i],qq[i]) for i in np.where(ok)[0]]
    print('  quarters matched %d (%d Q%d .. %d Q%d)'%(ok.sum(),*qs[0],*qs[-1]))
    print('  100*log(AU_YEN / ABS nominal GDP): mean %+.3f sd %.3f min %+.3f max %+.3f last %+.3f'%(rat.mean(),rat.std(),rat.min(),rat.max(),rat[-1]))
    for Y in (1995,2000,2005,2010,2015,2020,2024,2025):
        w=[i for i,(a,b) in enumerate(qs) if a==Y and b==2]
        if w: print('    %dQ2 %+.3f'%(Y,rat[w[0]]))
    dg=np.diff(np.log(YEN[ok]))-np.diff(np.log(abs_n[ok])); print('  quarterly growth difference (pp): sd %.3f max|.| %.3f'%(100*dg.std(),100*np.abs(dg).max()))
else:
    print('  could not align the RBA H1 dates (matched %d)'%ok.sum())

# ================= comments 284 / 239: the house-price law's fit (dwelling.m:299-313 replicated) and the post-2021 splice
print('\n==== 284/239 HOUSE PRICES (dwelling.m:247-273 gap, :299-313 fit; OLS, 1995Q1 on without 2020Q1-2021Q4)')
PQ=np.log(g('AU_PQ')); IG_=g('AU_I_GAP'); PIG=g('AU_PI_GAP'); HD=g('AU_HD_GAP'); PEQ=g('AU_PH_EQ'); PHrec=g('AU_PH_GAP')
def load_ph(alt=False):
    ph={}
    for rw in csv.DictReader(open('data/house_price_q.csv')):
        d=datetime.date.fromisoformat(rw['date']); ph[(d.year,(d.month-1)//3+1)]=float(rw['ph_spliced'])
    if alt:   # post-2021Q4 growth from the BIS index (Q:AU:N:628) in place of the ABS 6432 mean dwelling price
        bis={}
        for rw in csv.DictReader(open('data/abs_rba/bis_spp_au_q.csv',encoding='utf-8-sig')):
            if rw['REF_AREA']=='AU' and rw['VALUE']=='N' and rw['UNIT_MEASURE']=='628' and rw['OBS_VALUE']:
                y,q=rw['TIME_PERIOD'].split('-Q'); bis[(int(y),int(q))]=float(rw['OBS_VALUE'])
        ks=sorted(k for k in ph if k>(2021,4))
        for k in ks:
            pk=(k[0]-1,4) if k[1]==1 else (k[0],k[1]-1)
            ph[k]=ph[pk]*bis[k]/bis[pk] if (k in bis and pk in bis) else np.nan
    v=np.full(T,np.nan)
    for i in range(T):
        if (yr[i],qq[i]) in ph: v[i]=np.log(ph[(yr[i],qq[i])])
    re=v-PQ; ok=np.isfinite(re); X=np.column_stack([np.ones(ok.sum()),np.arange(T)[ok]]); b=np.linalg.lstsq(X,re[ok],rcond=None)[0]
    gp=np.full(T,np.nan); gp[ok]=re[ok]-X@b; return gp
def phfit(gp,label,trend='pht',t0=(1995,1),t1=None,kink=(2003,3)):
    dl=np.r_[np.nan,np.diff(gp)]; ucr=(IG_-PIG)/100
    t=np.arange(idx(*t0),T if t1 is None else idx(*t1)+1); cv=(yr[t]>=2020)&(yr[t]<=2021); t=t[~cv]
    X=[dl[t-1],ucr[t-1],-(gp[t-1]-PEQ[t-1]),HD[t-1]]
    if trend in ('pht','lin'): X+=[np.ones(len(t)),(t).astype(float)]
    if trend=='pht': X+=[np.minimum(t,idx(*kink)).astype(float)]
    X=np.column_stack(X); y=dl[t]; k=np.isfinite(y)&np.all(np.isfinite(X),1); b,se=ols(y[k],X[k])
    print('  %-62s T %3d persistence %.4f (t %.2f) speed %.4f (t %.2f; vs 0.184 %+.2f) rate %+.3f (t %.2f)'%(label,k.sum(),b[0],b[0]/se[0],b[2],b[2]/se[2],(b[2]-0.184)/se[2],b[1],b[1]/se[1]))
gp0=load_ph(False); print('  control: rebuilt AU_PH_GAP vs dbase: max|d| %.2e'%np.nanmax(np.abs(gp0-PHrec)))
phfit(gp0,'record: const + linear + trend stopping 2003Q3 (reproduce 0.5050 / 0.1129)')
phfit(gp0,'no trend (reproduce the pre-PHT 0.030)',trend='none')
phfit(gp0,'const + linear only',trend='lin')
for kk in ((2001,3),(2005,3),(2008,3)): phfit(gp0,'const + linear + kink %dQ%d'%kk,kink=kk)
phfit(gp0,'sample from 2003Q4 (ABS index only), const + linear',trend='lin',t0=(2003,4))
phfit(gp0,'sample to 2019Q4, record trends',t1=(2019,4))
phfit(gp0,'sample to 2021Q4 (no ABS 6432 extension), record trends',t1=(2021,4))
gp1=load_ph(True)
phfit(gp1,'post-2021 on BIS growth instead of ABS 6432, record trends')
L=np.where(np.isfinite(gp0))[0][-1]
for nm,gp in (('record (6432 mean price after 2021Q4)',gp0),('alternative (BIS index after 2021Q4)',gp1)):
    print('  launch %dQ%d %-40s PH_GAP %+.4f  DLN_PH %+.4f  (DLN_PH(-1) %+.4f)'%(yr[L],qq[L],nm,gp[L],gp[L]-gp[L-1],gp[L-1]-gp[L-2]))
print('  cumulative log growth 2021Q4->2026Q2: 6432-extended %.4f, BIS %.4f'%(gp0[L]-gp0[idx(2021,4)]+(PQ[L]-PQ[idx(2021,4)]), gp1[L]-gp1[idx(2021,4)]+(PQ[L]-PQ[idx(2021,4)])))

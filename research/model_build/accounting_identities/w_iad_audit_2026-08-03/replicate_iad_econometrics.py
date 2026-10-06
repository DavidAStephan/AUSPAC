import csv, numpy as np, scipy.io as sio, warnings
warnings.filterwarnings('ignore')
P='/Users/davidstephan/Documents/AUSPAC/'
np.set_printoptions(suppress=True)

# ---------- load ----------
rows=list(csv.reader(open(P+'data/model_data_quarterly.csv')))
hdr=rows[0]
def ccol(name):
    j=hdr.index(name)
    return np.array([float(r[j]) if r[j] not in ('NaN','','nan') else np.nan for r in rows[1:]])
dk=np.array([int(r[0][:4])*10+((int(r[0][5:7])-1)//3+1) for r in rows[1:]])
D=sio.loadmat(P+'data/trade_price_data.mat',squeeze_me=True,struct_as_record=False)
E=sio.loadmat(P+'dynare/estimation_data.mat',squeeze_me=True,struct_as_record=False)

# master grid = vol grid, 266 obs starting 1959Q3
xv_csv=ccol('A2304114F'); volmask=~np.isnan(xv_csv)
mk = dk[volmask][:len(D['m_vol'])]          # 266 quarter keys
T=len(mk)
dln_m=D['dln_m'].astype(float); dln_x=D['dln_x'].astype(float); dln_g=D['dln_g'].astype(float)
ln_m=np.log(D['m_vol'].astype(float))

# est grid 1993Q2 .. (132 obs)
def qseq(start,n):
    y,q=start//10,start%10; out=[]
    for i in range(n):
        out.append(y*10+q); q+=1
        if q==5: q=1; y+=1
    return np.array(out)
ek=qseq(19932,len(E['dln_c']))
assert ek[-1]==20261, ek[-1]
dln_c_full=np.full(T,np.nan); dln_ib_full=np.full(T,np.nan)
pos={k:i for i,k in enumerate(ek)}
for t in range(T):
    if mk[t] in pos:
        dln_c_full[t]=E['dln_c'][pos[mk[t]]]; dln_ib_full[t]=E['dln_ib'][pos[mk[t]]]

# dln_ih from csv A2304098T
ihv=ccol('A2304098T'); ihm=~np.isnan(ihv); ihk=dk[ihm]
dln_ih_arr=np.concatenate([[np.nan],100*np.diff(np.log(ihv[ihm]))])
posih={k:i for i,k in enumerate(ihk)}
dln_ih=np.full(T,np.nan)
for t in range(T):
    if mk[t] in posih: dln_ih[t]=dln_ih_arr[posih[mk[t]]]

# s_gap_proxy on TWI grid 1970Q2..2026Q2
twik=qseq(19702,len(D['s_gap_proxy'])); postw={k:i for i,k in enumerate(twik)}
s_gap=np.full(T,np.nan)
for t in range(T):
    if mk[t] in postw: s_gap[t]=D['s_gap_proxy'][postw[mk[t]]]

W=dict(c=0.193,ib=0.276,ih=0.161,g=0.106,x=0.337)
def build_iad(dc,di):
    return W['c']*dc + W['ib']*di + W['ih']*dln_ih + W['g']*dln_g + W['x']*dln_x
iad=build_iad(dln_c_full,dln_ib_full)                        # as-coded (half-demeaned)
iad_raw=build_iad(dln_c_full+0.7596257227132608, dln_ib_full+1.242965030651378)  # D4-corrected

def cumln(iadv):
    out=np.full(T,np.nan); fv=int(np.nanargmax(~np.isnan(iadv)))
    fv=int(np.where(~np.isnan(iadv))[0][0]); out[fv]=0.0
    for t in range(fv+1,T):
        out[t]=out[t-1]+(iadv[t]/100 if not np.isnan(iadv[t]) else 0.0)
    return out
ln_d_iad=cumln(iad); ln_d_iad_raw=cumln(iad_raw)

def hp(y,lam=1600):
    v=~np.isnan(y); yv=y[v]; m=len(yv)
    Dm=np.zeros((m-2,m))
    for i in range(m-2): Dm[i,i]=1; Dm[i,i+1]=-2; Dm[i,i+2]=1
    tv=np.linalg.solve(np.eye(m)+lam*Dm.T@Dm, yv)
    out=np.full(len(y),np.nan); out[v]=tv; return out
ln_m_centered=(ln_m-hp(ln_m))*100

def lag1(x): return np.concatenate([[np.nan],x[:-1]])
def ols(X,y,nw=0):
    v=~np.any(np.isnan(np.column_stack([X,y])),axis=1)
    X=X[v]; y=y[v]; n,k=X.shape
    XtX=X.T@X; b=np.linalg.solve(XtX,X.T@y); e=y-X@b
    rss=e@e; s2=rss/(n-k); XtXi=np.linalg.inv(XtX)
    if nw>0:
        S=(X*e[:,None]).T@(X*e[:,None])
        for l in range(1,nw+1):
            w=1-l/(nw+1); G=(X[l:]*e[l:,None]).T@(X[:-l]*e[:-l,None])
            S+=w*(G+G.T)
        V=XtXi@S@XtXi
    else:
        V=s2*XtXi
    se=np.sqrt(np.diag(V)); tss=((y-y.mean())**2).sum()
    return b,se,b/se,1-rss/tss,n,e

def show(name,names,b,se,t,R2,n):
    print(f'\n--- {name} (N={n}, R2={R2:.4f}) ---')
    for k,nm in enumerate(names): print(f'  {nm:<22} {b[k]:+10.4f}  se {se[k]:8.4f}  t {t[k]:+7.2f}')

# ---------- 1. replicate committed regression ----------
y=dln_m-iad
X=np.column_stack([np.ones(T),lag1(ln_m_centered),lag1(ln_d_iad*100),lag1(s_gap),lag1(dln_m)])
b,se,t,R2,n,e=ols(X,y)
show('REPLICATION of results_imports.txt',['const','ln_m_centered(-1)','ln_d_iad(-1)[%]','s_gap(-1)','dln_m(-1)'],b,se,t,R2,n)
b0=-b[1]; print(f'  recovered b0={b0:+.4f} beta={b[2]/b0:+.4f} gamma={b[3]/b0:+.4f} b1={b[4]:+.4f}')
print('  committed:  b0=+0.2560 beta=-0.0173 gamma=+73.6701 b1=+0.0695 (N=126)')

print('\n================ 2. WHAT DOES a2 IDENTIFY? ================')
v=~np.any(np.isnan(np.column_stack([X,y])),axis=1)
idx=np.where(v)[0]
print('  sample:', mk[idx[0]],'..',mk[idx[-1]], 'n=',v.sum())
ldi=lag1(ln_d_iad*100)[v]; tt=np.arange(v.sum(),dtype=float)
# (a) collinearity of ln_d_iad with a linear trend
bb,ss,tt_,R2t,nn,ee=ols(np.column_stack([np.ones(len(tt)),tt]),ldi)
print(f'  (a) ln_d_iad(-1) on [1,t]:  R2 = {R2t:.6f}   drift = {bb[1]:+.4f} %/q   sd(resid)= {ee.std():.3f} %')
print(f'      sd(ln_d_iad) = {ldi.std():.3f} %  ->  only {100*ee.std()/ldi.std():.1f}% of its variation is non-trend')
# (b) the same for the D4-corrected index
ldi_r=lag1(ln_d_iad_raw*100)[v]
bb2,_,_,R2t2,_,ee2=ols(np.column_stack([np.ones(len(tt)),tt]),ldi_r)
print(f'  (b) D4-corrected ln_d_iad:  R2 = {R2t2:.6f}   drift = {bb2[1]:+.4f} %/q  (as-coded {bb[1]:+.4f})')
print(f'      omitted demean mass = {0.193*0.7596257227132608+0.276*1.242965030651378:+.4f} %/q'
      f'  -> {100*(bb2[1]-bb[1])/bb2[1]:.1f}% of the true drift is missing')
# (c) trend slope of y  -> the value a2 is actually recovering
yy=y[v]
bt,st,ttt,R2y,ny,_=ols(np.column_stack([np.ones(len(tt)),tt]),yy)
print(f'  (c) y=dln_m-iad on [1,t]:   slope = {bt[1]:+.6f} %/q per q (t={ttt[1]:+.2f})')
print(f'      implied a2 if ln_d_iad were a pure trend: slope/drift = {bt[1]/bb[1]:+.6f}   (actual a2 = {b[2]:+.6f})')
# (d) Frisch-Waugh: partial variation left in ln_d_iad
Xo=np.column_stack([np.ones(v.sum()),lag1(ln_m_centered)[v],lag1(s_gap)[v],lag1(dln_m)[v]])
_,_,_,_,_,r_ldi=ols(Xo,ldi)
_,_,_,_,_,r_y=ols(Xo,yy)
print(f'  (d) Frisch-Waugh: sd(ln_d_iad | others) = {r_ldi.std():.3f} %, corr with y-resid = {np.corrcoef(r_ldi,r_y)[0,1]:+.4f}')
print(f'      -> a2 = {(r_ldi@r_y)/(r_ldi@r_ldi):+.6f}  (identical to OLS by FWL)')
# (e) what a2 WOULD have to be for beta=1
print(f'  (e) for beta_m_ne = 1 we need a2 = b0 = {b0:+.4f};  observed {b[2]:+.4f} -> {b[2]/b0:.4f}x')
print(f'      a2 se = {se[2]:.4f}  -> beta=1 is rejected at t = {(b[2]-b0)/se[2]:+.1f}')

print('\n================ 3. IS THE SPLIT-EC TERM THE CULPRIT? ================')
# correct ECM: single EC term (ln_d_iad - ln_m) with unit elasticity, no HP
ec=(ln_d_iad*100-(ln_m*100))
ec=ec-np.nanmean(ec[v])
X2=np.column_stack([np.ones(T),lag1(ec),lag1(s_gap),lag1(dln_m)])
b2,se2,t2,R22,n2,_=ols(X2,y)
show('unit-elasticity EC, NO HP (ln_d_iad-ln_m)',['const','EC(-1)','s_gap(-1)','dln_m(-1)'],b2,se2,t2,R22,n2)
print(f'  -> b0 = {b2[1]:+.4f} (t={t2[1]:+.2f});  gamma(model conv) = {-(b2[2]/b2[1])/100:+.4f}')
# unrestricted: both levels, NO HP
X3=np.column_stack([np.ones(T),lag1(ln_m*100),lag1(ln_d_iad*100),lag1(s_gap),lag1(dln_m)])
b3,se3,t3,R23,n3,_=ols(X3,y)
show('unrestricted levels, NO HP',['const','ln_m(-1)[%]','ln_d_iad(-1)[%]','s_gap(-1)','dln_m(-1)'],b3,se3,t3,R23,n3)
b0c=-b3[1]; print(f'  -> b0={b0c:+.4f}  beta={b3[2]/b0c:+.4f}  gamma(model)={-(b3[3]/b0c)/100:+.4f}')
# same but WITH a deterministic trend
X4=np.column_stack([np.ones(T),np.arange(T,dtype=float),lag1(ln_m*100),lag1(ln_d_iad*100),lag1(s_gap),lag1(dln_m)])
b4,se4,t4,R24,n4,_=ols(X4,y)
show('unrestricted levels + trend, NO HP',['const','trend','ln_m(-1)[%]','ln_d_iad(-1)[%]','s_gap(-1)','dln_m(-1)'],b4,se4,t4,R24,n4)
b0d=-b4[2]; print(f'  -> b0={b0d:+.4f}  beta={b4[3]/b0d:+.4f}  gamma(model)={-(b4[4]/b0d)/100:+.4f}')

print('\n================ 4. WHAT IS a1 = -0.2560 ? ================')
# AR(1) of the HP cycle of ln_m over the same sample
cyc=ln_m_centered[v]; cyc_l=lag1(ln_m_centered)[v]
ba,sa,ta,R2a,na,_=ols(np.column_stack([np.ones(len(cyc)),cyc_l]),cyc)
print(f'  AR(1) of HP(1600) cycle of ln_m: rho = {ba[1]:+.4f} (t={ta[1]:+.2f}) -> 1-rho = {1-ba[1]:.4f}')
print(f'  regression a1 = {b[1]:+.4f}   |a1| vs (1-rho) = {abs(b[1])/(1-ba[1]):.3f}x')
print(f'  production b0_m_ne = 0.0480 (dl estimator)  ->  a1 is {abs(b[1])/0.0480:.1f}x the promoted speed')

print('\n================ 5. dl ESTIMATOR (production source of b0=0.0480,b1=0.0804) ================')
tt_full=np.arange(1,T+1,dtype=float)
boom=np.clip((np.array([k//10 + (k%10-1)/4 for k in mk])-2004)/10.0,0,1)
def dl_run(iadv,ldi,label):
    pen=(ln_m-ldi)*100
    X1=np.column_stack([np.ones(T),tt_full,s_gap])
    b1,s1,t1,R1,n1,_=ols(X1,pen)
    z=np.full(T,np.nan); vv=~np.any(np.isnan(np.column_stack([X1,pen])),axis=1)
    z[vv]=pen[vv]-X1[vv]@b1
    y2=dln_m-iadv
    X2=np.column_stack([np.ones(T),lag1(z),lag1(dln_m)])
    b2,s2,t2,R2b,n2,_=ols(X2,y2)
    print(f'  [{label}] STEP1 N={n1} R2={R1:.3f}: trend {b1[1]:+.4f} (t={t1[1]:+.2f})  s_gap {b1[2]:+.3f} (t={t1[2]:+.2f})')
    print(f'            -> gamma in MODEL convention = {-b1[2]/100:+.4f}   (calibrated -0.40)')
    print(f'            STEP2 N={n2} R2={R2b:.3f}: z(-1) {b2[1]:+.4f} (t={t2[1]:+.2f}) -> b0={-b2[1]:+.4f}; dln_m(-1) {b2[2]:+.4f} (t={t2[2]:+.2f})')
    return b1,z
b1a,za=dl_run(iad,ln_d_iad,'as-coded  ')
b1b,zb=dl_run(iad_raw,ln_d_iad_raw,'D4-fixed  ')
print(f'  committed results_imports_dl.txt: trend +0.9489, s_gap +54.82 (t=+3.26), b0=0.0480, b1=0.0804')
print(f'  => import-penetration trend: as-coded {b1a[1]:+.4f} %/q ({4*b1a[1]:+.2f}%/yr);  D4-fixed {b1b[1]:+.4f} %/q ({4*b1b[1]:+.2f}%/yr)')

print('\n================ 6. UNIT ROOT / COINTEGRATION ================')
def adf(x,p=4,trend=True):
    x=x[~np.isnan(x)]; dx=np.diff(x); n=len(dx)
    Z=[np.ones(n-p),x[p:-1+0][:n-p] if False else x[p:len(x)-1]]
    Z=[np.ones(n-p), x[p:len(x)-1]]
    if trend: Z.append(np.arange(n-p,dtype=float))
    for l in range(1,p+1): Z.append(dx[p-l:n-l])
    Z=np.column_stack(Z); yv=dx[p:]
    b,se,t,_,_,_=ols(Z,yv)
    return t[1], len(yv)
for nm,ser in [('ln_m',ln_m*100),('ln_d_iad(as-coded)',ln_d_iad*100),('ln_d_iad(D4-fixed)',ln_d_iad_raw*100),
               ('penratio as-coded',(ln_m-ln_d_iad)*100),('penratio D4-fixed',(ln_m-ln_d_iad_raw)*100),
               ('s_gap',s_gap)]:
    s=ser.copy(); s[~v]=np.nan
    tc,nn=adf(s,4,True); tn,_=adf(s,4,False)
    print(f'  ADF(4) {nm:<22} t_trend={tc:+6.2f}  t_const={tn:+6.2f}  (N={nn})  [5% cv: -3.45 trend / -2.89 const]')
for nm,z_ in [('EG resid as-coded',za),('EG resid D4-fixed',zb)]:
    s=z_.copy(); s[~v]=np.nan
    tn,nn=adf(s,4,False)
    print(f'  ADF(4) {nm:<22} t_const={tn:+6.2f}  (N={nn})  [EG 5% cv w/ 2 regressors+trend approx -4.2]')

print('\n================ 7. CAN beta BE IDENTIFIED? ================')
for lbl,ldi in [('as-coded',ln_d_iad),('D4-fixed',ln_d_iad_raw)]:
    Xl=np.column_stack([np.ones(T),ldi*100,tt_full,s_gap])
    bl,sl,tl,Rl,nl,el=ols(Xl,ln_m*100,nw=8)
    print(f'  [{lbl}] levels ln_m = a + beta*ln_d_iad + delta*t + g*s_gap  (N={nl}, R2={Rl:.4f}, NW8 se)')
    print(f'       beta = {bl[1]:+.4f}  se {sl[1]:.4f}  t {tl[1]:+.2f}   [t vs 1: {(bl[1]-1)/sl[1]:+.2f}]')
    print(f'       delta= {bl[2]:+.4f}  t {tl[2]:+.2f} ;  gamma(model) = {-bl[3]/100:+.4f} (t {tl[3]:+.2f})')
    Xl2=np.column_stack([np.ones(T),ldi*100,s_gap])
    bl2,sl2,tl2,Rl2,nl2,_=ols(Xl2,ln_m*100,nw=8)
    print(f'       NO-TREND: beta = {bl2[1]:+.4f} se {sl2[1]:.4f}; gamma(model)= {-bl2[2]/100:+.4f}')

print('\n================ 8. MODEL-CONSISTENT BASIS (all 5 legs demeaned, as au_pac.mod:3316) ================')
sel=v  # regression sample
mu=lambda a: np.nanmean(a[sel])
dc=dln_c_full+0.7596257227132608; di=dln_ib_full+1.242965030651378
legs={'c':(dc,W['c']),'ib':(di,W['ib']),'ih':(dln_ih,W['ih']),'g':(dln_g,W['g']),'x':(dln_x,W['x'])}
print('  sample means (%/q) over the regression window:')
for k,(a,w) in legs.items(): print(f'    dln_{k:<3} mean {mu(a):+7.4f}  weight {w:.3f}  contribution {w*mu(a):+7.4f}')
print(f'    dln_m   mean {mu(dln_m):+7.4f}')
iad_dm=sum(w*(a-mu(a)) for a,w in legs.values())
print(f'  iad_data means: as-coded {mu(iad):+7.4f} | D4-"fixed"(all raw) {mu(iad_raw):+7.4f} | model-consistent {mu(iad_dm):+7.4f}')
ln_d_iad_dm=cumln(iad_dm)
bb,_,_,R2d,_,ed=ols(np.column_stack([np.ones(sel.sum()),np.arange(sel.sum(),dtype=float)]),(ln_d_iad_dm*100)[sel])
print(f'  cumulated model-consistent index vs [1,t]: drift {bb[1]:+.4f} %/q, R2 {R2d:.4f} (as-coded drift +0.4150, R2 0.869)')

y_dm=(dln_m-mu(dln_m))-iad_dm
Xm=np.column_stack([np.ones(T),lag1(ln_m_centered),lag1(ln_d_iad_dm*100),lag1(s_gap),lag1(dln_m-mu(dln_m))])
bm,sm,tm,R2m,nm_,_=ols(Xm,y_dm)
show('MODEL-CONSISTENT: HP-detrended ln_m + fully-demeaned cumulated iad',
     ['const','ln_m_centered(-1)','ln_d_iad_dm(-1)[%]','s_gap(-1)','dln_m(-1)'],bm,sm,tm,R2m,nm_)
b0m=-bm[1]; print(f'  -> b0={b0m:+.4f}  beta={bm[2]/b0m:+.4f} (se {sm[2]/b0m:.4f}, t vs 1 = {(bm[2]-b0m)/sm[2]:+.2f})  gamma(model)={-(bm[3]/b0m)/100:+.4f}  b1={bm[4]:+.4f}')
# restricted: impose beta=1 -> single EC term
ecm=(ln_d_iad_dm*100-ln_m_centered)
Xr=np.column_stack([np.ones(T),lag1(ecm),lag1(s_gap),lag1(dln_m-mu(dln_m))])
br,sr,tr,R2r,nr,_=ols(Xr,y_dm)
show('MODEL-CONSISTENT, beta=1 IMPOSED (single EC term)',['const','EC(-1)','s_gap(-1)','dln_m(-1)'],br,sr,tr,R2r,nr)
print(f'  -> b0={br[1]:+.4f} (t={tr[1]:+.2f})  gamma(model)={-(br[2]/br[1])/100:+.4f}  b1={br[3]:+.4f}')
tt2,_=adf(np.where(sel,ln_d_iad_dm*100,np.nan),4,False); print(f'  ADF(4) cumulated demeaned iad: t_const = {tt2:+.2f}')
tt3,_=adf(np.where(sel,ecm,np.nan),4,False); print(f'  ADF(4) EC term (beta=1, both detrended): t_const = {tt3:+.2f}  [5% cv -2.89]')

print('\n================ 9. gamma SIGN LEDGER (all artefacts, converted to MODEL convention) ================')
print('  model s_gap: UP = DEPRECIATION, FRACTION class (au_pac.mod:1376,1408,3231)')
print('  s_gap_proxy: log TWI - HP trend, UP = APPRECIATION, log points (prepare_trade_price_data.m:163;')
print('               convention documented at estimate_rer_commodity.m:10-12)')
print('  => gamma_model = -(printed)/100')
for lbl,printed,tst in [('results_imports.txt         gamma_m',73.6701,3.61),
                        ('results_imports_dl.txt      s_gap',54.82,3.26),
                        ('results_imports_dl_precovid s_gap (trend)',54.0876,3.87),
                        ('results_imports_dl_precovid s_gap (trend+boom)',55.5825,4.11)]:
    print(f'    {lbl:<46} {printed:+8.3f} (t={tst:+.2f})  ->  gamma_model = {-printed/100:+.4f}')
print('    calibrated gamma_m_ne = -0.40')

print('\n================ 10. WHERE DOES gamma = -0.317 COME FROM? (spec 3.4 headline) ================')
def step1(ldi_index, sgap, lbl, extra=None):
    pen=(ln_m-ldi_index)*100
    cols=[np.ones(T),tt_full,sgap]; nmz=['const','trend','s_gap']
    if extra is not None: cols.append(extra); nmz.append('boom')
    X1=np.column_stack(cols)
    b1,s1,t1,R1,n1,e1=ols(X1,pen)
    b1n,s1n,t1n,_,_,_=ols(X1,pen,nw=8)
    print(f'  {lbl:<44} N={n1} R2={R1:.3f}  s_gap {b1[2]:+7.2f} (t {t1[2]:+.2f}, NW8 t {t1n[2]:+.2f}) -> gamma_model {-b1[2]/100:+.4f}')
    return b1,t1
step1(ln_d_iad,s_gap,'as-coded (my alignment, dln_ih mean 0.5299)')
step1(ln_d_iad,s_gap,'  + mining-boom ramp',extra=boom)
for sh in (1,2,-1,-2):
    ih_sh=np.roll(dln_ih,sh); ih_sh[:max(sh,0)]=np.nan
    if sh<0: ih_sh[sh:]=np.nan
    iad_sh=W['c']*dln_c_full+W['ib']*dln_ib_full+W['ih']*ih_sh+W['g']*dln_g+W['x']*dln_x
    step1(cumln(iad_sh),s_gap,f'  dln_ih shifted {sh:+d}q  (mean {np.nanmean(ih_sh[v]):.4f})')
for sh in (1,2,-1,-2):
    sg=np.roll(s_gap,sh); 
    if sh>0: sg[:sh]=np.nan
    else: sg[sh:]=np.nan
    step1(ln_d_iad,sg,f'  s_gap shifted {sh:+d}q')
# c/ib shifted (the make_rdp 2q misalignment family)
for sh in (1,2):
    dc=np.roll(dln_c_full,sh); dc[:sh]=np.nan
    dib=np.roll(dln_ib_full,sh); dib[:sh]=np.nan
    iad_sh=W['c']*dc+W['ib']*dib+W['ih']*dln_ih+W['g']*dln_g+W['x']*dln_x
    step1(cumln(iad_sh),s_gap,f'  dln_c/dln_ib shifted {sh:+d}q')

print('\n================ 11. CAN A LEVELS REGRESSION RECOVER THE **LR** gamma AT ALL? ================')
sg=s_gap[v]; sgl=lag1(s_gap)[v]
ba,sa,ta,_,na,_=ols(np.column_stack([np.ones(len(sg)),sgl]),sg)
rho=ba[1]; print(f'  s_gap AR(1) rho = {rho:.4f} (t {ta[1]:+.1f}) -> half-life {np.log(0.5)/np.log(rho):.1f} q')
for b0v in (0.0480,0.1088,0.2560):
    print(f'  EC speed b0={b0v:.4f}: import half-life {np.log(0.5)/np.log(1-b0v):5.1f} q ; '
          f'levels-regression attenuation of gamma = b0/(1-rho+b0) = {b0v/(1-rho+b0v):.3f} '
          f'-> implied TRUE gamma if measured -0.55: {-0.55/(b0v/(1-rho+b0v)):+.2f}')

print('\n================ 12. EXPORT BLOCK — same sign/units slip? ================')
sgm1=np.roll(s_gap,-1); sgm1[-1:]=np.nan
step1(ln_d_iad,sgm1,'s_gap shifted -1q + mining-boom ramp',extra=boom)
print('  spec 3.4 reports: production -0.317 (t 1.81) ; +boom -0.329 (t 2.09)')

print('\n  exact attenuation, LR gamma vs levels-regression projection coefficient:')
for b0v in (0.0480,0.1088,0.2560,0.0465):
    att=b0v*rho/(1-(1-b0v)*rho)
    print(f'    b0={b0v:.4f}: proj/LR = {att:.4f}  -> measured -0.553 implies LR gamma = {-0.553/att:+.2f}')
print('  ADL specs (which recover LR gamma as a3/b0 directly, no attenuation): -2.24 (no trend), -1.68 (trend)')

print('\n================ 13. HP-BOTH-SIDES (spec 4.5 justification) ================')
ldi_c=(ln_d_iad*100); ldi_c=ldi_c-hp(np.where(v,ldi_c,np.nan))
bh,sh_,th,Rh,nh,_=ols(np.column_stack([np.ones(T),ldi_c]),ln_m_centered)
print(f'  HP both sides, ln_m_centered ~ 1 + HPcycle(ln_d_iad): beta={bh[1]:+.4f} se {sh_[1]:.4f} '
      f'CI [{bh[1]-1.96*sh_[1]:.2f},{bh[1]+1.96*sh_[1]:.2f}] R2={Rh:.3f} N={nh}')
ldi_dm_c=(ln_d_iad_dm*100); ldi_dm_c=ldi_dm_c-hp(np.where(v,ldi_dm_c,np.nan))
bh2,sh2,th2,Rh2,nh2,_=ols(np.column_stack([np.ones(T),ldi_dm_c]),ln_m_centered)
print(f'  HP both sides, DEMEANED iad:                          beta={bh2[1]:+.4f} se {sh2[1]:.4f} R2={Rh2:.3f}')

print('\n================ 14. a1 ROBUSTNESS (designer open Q1: -0.2560 vs -0.2032) ================')
for sh in (0,1,2,-1,-2):
    ih_sh=np.roll(dln_ih,sh).astype(float)
    if sh>0: ih_sh[:sh]=np.nan
    elif sh<0: ih_sh[sh:]=np.nan
    ia=W['c']*dln_c_full+W['ib']*dln_ib_full+W['ih']*ih_sh+W['g']*dln_g+W['x']*dln_x
    Xs=np.column_stack([np.ones(T),lag1(ln_m_centered),lag1(cumln(ia)*100),lag1(s_gap),lag1(dln_m)])
    bs,ses,ts,R2s,ns,_=ols(Xs,dln_m-ia)
    print(f'  dln_ih shift {sh:+d}q (mean {np.nanmean(ih_sh[v]):.4f}): a1={bs[1]:+.4f} a2={bs[2]:+.4f} a3={bs[3]:+.2f} N={ns}')
# restrict to last 126 obs of the valid sample (the committed N)
idxv=np.where(v)[0]; keep=np.zeros(T,bool); keep[idxv[-126:]]=True
Xk=np.column_stack([np.ones(T),lag1(ln_m_centered),lag1(ln_d_iad*100),lag1(s_gap),lag1(dln_m)]).copy()
yk=(dln_m-iad).copy(); Xk[~keep]=np.nan
bk,sek,tk,R2k,nk,_=ols(Xk,yk)
print(f'  last 126 obs only: a1={bk[1]:+.4f} a2={bk[2]:+.4f} a3={bk[3]:+.2f} N={nk}  (committed -0.2560/-0.0044/18.856, N=126)')

print('\n================ 15. SIGN GUARD: is corr(s_gap_proxy, pcom_gap) a usable assert? ================')
pc=D['pcom_lvl'].astype(float); lnpc=np.log(pc)
pcg=lnpc-hp(lnpc)
pk=qseq(19823,len(pc))  # placeholder start; align by tail to 2026Q2 like twi
pk=qseq(20262-(len(pc)-1)//4*10-((len(pc)-1)%4),1)  # unused
# align pcom by assuming it ends at the same quarter as twi (2026Q2)
def endalign(arr,endkey):
    n=len(arr); ks=[]; y,q=endkey//10,endkey%10
    for i in range(n):
        ks.append(y*10+q); q-=1
        if q==0: q=4; y-=1
    return np.array(ks[::-1])
pck=endalign(pc,20262); pos_pc={k:i for i,k in enumerate(pck)}
sg_on_pc=[]; pg=[]
for i,k in enumerate(twik):
    if k in pos_pc: sg_on_pc.append(D['s_gap_proxy'][i]); pg.append(pcg[pos_pc[k]])
sg_on_pc=np.array(sg_on_pc); pg=np.array(pg); m2=~np.isnan(sg_on_pc)&~np.isnan(pg)
print(f'  pcom span assumed ending 2026Q2, n={len(pc)} -> {pck[0]}..{pck[-1]}')
print(f'  corr(s_gap_proxy, pcom_gap) = {np.corrcoef(sg_on_pc[m2],pg[m2])[0,1]:+.4f}  (n={m2.sum()})')
print('  results_rer_commodity.txt: beta=+0.0624 (t=+3.10) R2=0.053 -> implied corr +0.23')

print('\n================ 16. RESIDUAL SIZE (spec 5.3 cites REVIEW_econ 7.4: 0.0253-0.0260 FRACTION) ================')
pen=(ln_m-ln_d_iad)*100
X1=np.column_stack([np.ones(T),tt_full,s_gap]); b1,_,_,_,_,_=ols(X1,pen)
z=np.full(T,np.nan); vv=~np.any(np.isnan(np.column_stack([X1,pen])),axis=1); z[vv]=pen[vv]-X1[vv]@b1
X2=np.column_stack([np.ones(T),lag1(z),lag1(dln_m)])
b2,_,_,R2b,n2,e2=ols(X2,dln_m-iad)
print(f'  dl Step-2 residual sd = {e2.std(ddof=3):.4f} %/q = {e2.std(ddof=3)/100:.6f} FRACTION  (compiled eps_m_ne stderr 0.01)')
print(f'    -> {e2.std(ddof=3)/100/0.01:.2f}x the compiled stderr; R2={R2b:.3f}')
_,_,_,_,_,e3=ols(np.column_stack([np.ones(T),lag1(ln_m_centered),lag1(ln_d_iad*100),lag1(s_gap),lag1(dln_m)]),dln_m-iad)
print(f'  one-step (D3-broken) residual sd = {e3.std(ddof=5):.4f} %/q = {e3.std(ddof=5)/100:.6f} FRACTION')
_,_,_,_,_,e4=ols(Xr,y_dm)
print(f'  model-basis (beta=1, both detrended) residual sd = {e4.std(ddof=4):.4f} %/q = {e4.std(ddof=4)/100:.6f} FRACTION')
print('\n  NOTE these are AGGREGATE dln_m residuals; eps_m_ne sits on dln_m_ne (w_m_ne=0.95) -> divide by 0.95:')
for lbl,e_ in [('dl step2',e2),('one-step',e3),('model-basis',e4)]:
    print(f'    {lbl:<12} implied eps_m_ne sd = {e_.std()/100/0.95:.6f} FRACTION ({e_.std()/100/0.95/0.01:.2f}x compiled)')

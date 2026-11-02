# okun_hist.py -- data Okun statistics on the model's own history (u_mon_hist.csv) against the same statistics on the model's IRFs (u_mon_t0.csv). OLS with Newey-West (4) s.e.
import pandas as pd,numpy as np
h=pd.read_csv('u_mon_hist.csv'); h['t']=pd.PeriodIndex(h.date,freq='Q'); h=h.set_index('t')
h['y']=100*h.AU_Y_GAP; h['u']=h.AU_U_GAP; h['ly']=100*np.log(h.AU_YER); h['U']=h.AU_U; h['ln']=100*np.log(h.AU_N); h['lL']=100*np.log(h.AU_L_MKT)
def ols(Y,X,name,ex=True):
    df=pd.concat([Y,X],axis=1).dropna()
    if ex: df=df[~((df.index>=pd.Period('2020Q1'))&(df.index<=pd.Period('2021Q4')))]
    y=df.iloc[:,0].values; x=np.c_[np.ones(len(df)),df.iloc[:,1:].values]
    XtXi=np.linalg.inv(x.T@x); b=XtXi@x.T@y; e=y-x@b
    S=np.zeros((x.shape[1],)*2); L=4
    gs=x*e[:,None]
    for l in range(L+1):
        G=gs[l:].T@gs[:len(gs)-l]; w=1-l/(L+1); S+= (G if l==0 else w*(G+G.T))
    V=XtXi@S@XtXi; se=np.sqrt(np.diag(V))
    r2=1-e.var()/y.var()
    print(f'{name:58s} n {len(df)} b {" ".join(f"{v:+.3f}({v/s:+.1f})" for v,s in zip(b[1:],se[1:]))} sum {b[1:].sum():+.3f} R2 {r2:.2f}')
for ex in (True,False):
    print('--- ex 2020-21' if ex else '--- full')
    ols(h.u,h.y,'u gap on y gap, same q',ex)
    ols(h.u,pd.concat([h.y,h.y.shift(1),h.y.shift(2),h.y.shift(3)],axis=1),'u gap on y gap q..q-3',ex)
    d4u=h.U.diff(4); d4y=h.ly.diff(4)
    ols(d4u,d4y,'4q change U on 4q growth',ex)
    ols(d4u,h.y.diff(4),'4q change U on 4q change y gap',ex)
    ols(h.U.diff(8),h.y.diff(8),'8q change U on 8q change y gap',ex)
    ols(h.U.diff(1),pd.concat([h.y.diff(1),h.y.diff(1).shift(1),h.y.diff(1).shift(2),h.y.diff(1).shift(3)],axis=1),'dU on dy gap q..q-3',ex)
    ols(h.ln.diff(4),h.ly.diff(4),'4q employment growth on 4q GDP growth',ex)
print(h[['u','y']].corr().round(3).to_string(), h[['u','y']].std().round(3).to_dict())
d=pd.read_csv('u_mon_t0.csv',comment='#')
print('MODEL IRF same statistics (Q1-40)')
b=d[d.arm=='base'].query("case=='cf0'").set_index('q')
for arm in ['eps_i','eps_c','eps_s']:
    a=d[(d.arm==arm)&(d.case=='cf0')].set_index('q')
    y=100*(a.AU_Y_GAP-b.AU_Y_GAP); u=a.AU_U_GAP-b.AU_U_GAP
    qnm=100*np.log(a.AU_Q_NM/b.AU_Q_NM); yer=100*np.log(a.AU_YER/b.AU_YER); L=100*np.log(a.AU_L_MKT/b.AU_L_MKT)
    n=100*np.log(a.AU_N/b.AU_N)
    for w in (4,8):
        dy=y.diff(w).dropna().iloc[:40]; du=u.diff(w).dropna().iloc[:40]
        print(arm,f'{w}q change slope',round(np.polyfit(dy,du,1)[0],3))
    print(arm,'same-q slope Q1-40',round(np.polyfit(y.iloc[:40],u.iloc[:40],1)[0],3),'| Q_NM/GDP at Q2,Q4,Q8',[round(qnm[q]/yer[q],2) for q in (2,4,8)],'L_MKT/Q_NM',[round(L[q]/qnm[q],2) for q in (4,8,12)],'N/Y',[round(n[q]/yer[q],2) for q in (4,8,12)])

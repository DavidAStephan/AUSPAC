# account.py -- exact linear account of unemployment on an arm: market hours by host term (AR/EC filter of each forcing), hours per head, other sectors, NAIRU employment, participation. Reads u_mon_t0.csv.
import pandas as pd,numpy as np,sys
d=pd.read_csv('u_mon_t0.csv',comment='#')
a,b1,b2,b3=0.5034,0.4,-0.0048,0.0201; gn=-0.013291; dy=0.2313605526606332; sr=-0.03962264150943396; rho=0.743; rw=-0.1379062; phi=0.5
def S(arm,cs,v): return d[(d.arm==arm)&(d.case==cs)].sort_values('q')[v].values
def dv(arm,cs,v): return S(arm,cs,v)-S('base','cf0',v)
def lag(x,k=1): return np.r_[np.zeros(k),x[:-k]]
def filt(T,f):
    n=len(f); x=np.zeros(n); dx=np.zeros(n)
    for t in range(n):
        xm=x[t-1] if t>=1 else 0; Tm=T[t-1] if t>=1 else 0
        g=lambda k: dx[t-k] if t-k>=0 else 0
        dx[t]=a*(Tm-xm)+b1*g(1)+b2*g(2)+b3*g(3)+f[t]; x[t]=xm+dx[t]
    return x
def account(arm,cs='cf0',Qs=(4,8,12,16,20)):
    b='base'
    u=dv(arm,cs,'AU_U_GAP'); ubar=S(arm,cs,'AU_UBAR_EFF'); y=dv(arm,cs,'AU_Y_GAP')
    logL=np.log(S(arm,cs,'AU_L_MKT'))-np.log(S(b,'cf0','AU_L_MKT'))
    LO=dv(arm,cs,'AU_L_O'); LH=dv(arm,cs,'AU_L_HAT'); RW=dv(arm,cs,'AU_RW_L')
    rwleg=np.zeros(len(y)); 
    for t in range(1,len(y)): rwleg[t]=rho*rwleg[t-1]+rw*RW[t-1]
    yleg=LH-rwleg
    z=np.zeros(len(y))
    pieces={'target: Y-gap leg':(yleg,z),'target: real-wage leg':(rwleg,z),'target: L_O':(LO,z),
      'pe_l_hat':(z,dv(arm,cs,'pe_l_hat')),'pe_l_o':(z,dv(arm,cs,'pe_l_o')),'short-run YHAT':(z,sr*dv(arm,cs,'AU_YHAT_NM_DEM')),
      'short-run dY':(z,dy*(y-lag(y))),'growth neutrality':(z,gn*lag(LO-lag(LO)))}
    px={k:filt(*v) for k,v in pieces.items()}
    tot=sum(px.values())
    N=S(b,'cf0','AU_N'); sh=S(b,'cf0','AU_N_MKT')/N
    K=-100*(1-ubar/100)
    H=dv(arm,cs,'AU_H_GAP'); hr=dv(arm,cs,'AU_HRS_TR_L')+dv(arm,cs,'AU_HMKT_REL_L')
    nN=np.log(S(arm,cs,'AU_N'))-np.log(N)
    oth=(dv(arm,cs,'AU_N_M')+dv(arm,cs,'AU_N_NMK')+dv(arm,cs,'AU_N_AG'))/N
    Nst=dv(arm,cs,'AU_NSTAR_L'); LFP=dv(arm,cs,'AU_LFP_GAP')
    rows=[]
    cols={k:K*sh*v for k,v in px.items()}
    cols['hours per head']=K*sh*(-H); cols['hours trend/rel']=K*sh*(-hr); cols['other sectors']=K*oth; cols['NAIRU employment']=K*(-Nst); cols['participation']=K*(-phi*LFP)
    tab=pd.DataFrame(cols,index=range(1,len(y)+1))
    tab['SUM']=tab.sum(axis=1); tab['u actual']=u; tab['y gap %']=100*y; tab['L filter err']=100*(tot-logL)
    print(f'-- {arm} {cs}: share market heads {sh[7]:.3f}, K {K[7]:.2f}')
    print(tab.loc[list(Qs)].T.round(4).to_string())
    return tab
for arm in sys.argv[1:] or ['eps_i','eps_c']: account(arm)

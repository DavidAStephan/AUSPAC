# ioc0_model_bridge.py -- IOC0 Tier 0: the column-closed bridge built from the MODEL's OWN rows (TLS, mining, non-market, dwellings); the market column is one less the rest.
# Reads gdp_io2.csv (the R0 dump, gdp_io2.m) and the compiled parameters; every term of the exact market account is printed. No model run, no model change.
import csv,collections,json,math,sys
S='/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/'
p={x['name']:x['value'] for x in json.load(open('auspac/aux/auspac_model_object.json'))['param']}
c={}
for l in open('data/io_bridge_coefficients.csv',encoding='utf-8'):
    q=l.split(',')
    try:c[q[0]]=float(q[1])
    except:pass
D=collections.defaultdict(dict)
for r in csv.reader(open(S+'gdp_io2.csv')):
    if r[0]=='arm': H=r[2:]; continue
    D[r[0]][int(r[1])]=dict(zip(H,map(float,r[2:len(H)+2])))
def sumS(x):
    return (p['au_n_cnr']*(x['AU_HH_COR']-x['AU_C_RENT_K'])+x['AU_C_RENT_K']*p['au_n_crent']+x['AU_IB_NM']*p['au_n_ib']+x['AU_IB_M']*p['au_phi_mcapex_nmk']+x['AU_IH']*p['au_n_ih']+x['AU_G']*p['au_w_nm_g']+x['AU_IG']*p['au_n_gi']+p['au_n_xoth']*x['AU_X_NR']+p['au_n_xres']*x['AU_X_RES'])
def tlsS(x):
    return p['au_tlsp_c']*x['AU_HH_COR']+p['au_tlsp_ibx']*(x['AU_IB_M']+x['AU_IB_NM'])+p['au_tlsp_ih']*x['AU_IH']+p['au_tlsp_gc']*x['AU_G']+p['au_tlsp_gi']*x['AU_IG']+p['au_tlsp_x']*x['AU_X']+p['au_tlsp_inv']*x['AU_IV_L']
def mnS(x):
    return p['au_mnio_c']*x['AU_HH_COR']+p['au_mnio_ibx']*(x['AU_IB_M']+x['AU_IB_NM'])+p['au_mnio_ih']*x['AU_IH']+p['au_mnio_gc']*x['AU_G']+p['au_mnio_gi']*x['AU_IG']+p['au_mnio_xnr']*x['AU_X_NR']+p['au_mn_xres_c']*x['AU_X_RES']
b=D['base'][1]
rN=b['AU_Q_NMK']/sumS(b); rT=b['AU_TLS']/tlsS(b); rM=(b['AU_Q_M']-b['AU_BUF_M'])/mnS(b)
print('launch ratios: non-market Q/S %.4f  TLS %.4f  mining %.4f  od_rent %.4f (dw_c/s_crent %.4f)'%(rN,rT,rM,p['au_od_rent'],c['dw_c']/c['s_crent_val']))
print('ratio path Q1,Q40,Q80: nmk',[round(D['base'][q]['AU_Q_NMK']/sumS(D['base'][q]),4) for q in (1,40,80)],'tls',[round(D['base'][q]['AU_TLS']/tlsS(D['base'][q]),4) for q in (1,40,80)])
imp={'cnr':c['imp_cnr'],'crent':(c['imp_c']-(1-c['s_crent_val'])*c['imp_cnr'])/c['s_crent_val'],'ibnm':c['imp_ibx'],'ibm':c['imp_ibx'],'ih':c['imp_ih'],'g':c['imp_g'],'gi':c['imp_gi'],'xnr':c['imp_xnr'],'xres':c['imp_xres']}
tx={'cnr':c['tax_cnr'],'crent':(c['tax_c']-(1-c['s_crent_val'])*c['tax_cnr'])/c['s_crent_val'],'ibnm':c['tax_ibx'],'ibm':c['tax_ibx'],'ih':c['tax_ih'],'g':c['tax_g'],'gi':c['tax_gi'],'xnr':c['tax_xnr'],'xres':c['tax_xres']}
tl={'cnr':p['au_tlsp_c'],'crent':p['au_tlsp_c'],'ibnm':p['au_tlsp_ibx'],'ibm':p['au_tlsp_ibx'],'ih':p['au_tlsp_ih'],'g':p['au_tlsp_gc'],'gi':p['au_tlsp_gi'],'xnr':p['au_tlsp_x'],'xres':p['au_tlsp_x']}
fB={k:(1-tl[k])/(1-tx[k]) for k in imp}
F=lambda x:{'cnr':x['AU_HH_COR']-x['AU_C_RENT_K'],'crent':x['AU_C_RENT_K'],'ibnm':x['AU_IB_NM'],'ibm':x['AU_IB_M'],'ih':x['AU_IH'],'g':x['AU_G'],'gi':x['AU_IG'],'xnr':x['AU_X_NR'],'xres':x['AU_X_RES']}
f=F(b)
xiM=b['AU_M']/sum(imp[k]*fB[k]*f[k] for k in f); print('imports launch ratio M/sum(imp*F) %.4f'%xiM)
ag={'cnr':c['ag_cnr'],'crent':(c['ag_c']-(1-c['s_crent_val'])*c['ag_cnr'])/c['s_crent_val'],'ibnm':c['ag_ibx'],'ibm':c['ag_ibx'],'ih':c['ag_ih_io'],'g':c['ag_g'],'gi':c['ag_gi_io'],'xnr':c['ag_xnr'],'xres':c['ag_xres']}
xiA=b['AU_Q_AG']/sum(ag[k]*fB[k]*f[k] for k in f); print('farm launch ratio %.4f'%xiA)
mn={'cnr':p['au_mnio_c'],'crent':p['au_mnio_c'],'ibnm':p['au_mnio_ibx'],'ibm':p['au_mnio_ibx'],'ih':p['au_mnio_ih'],'g':p['au_mnio_gc'],'gi':p['au_mnio_gi'],'xnr':p['au_mnio_xnr'],'xres':p['au_mn_xres_c']}
nk={'cnr':p['au_n_cnr'],'crent':p['au_n_crent'],'ibnm':p['au_n_ib'],'ibm':p['au_phi_mcapex_nmk'],'ih':p['au_n_ih'],'g':p['au_w_nm_g'],'gi':p['au_n_gi'],'xnr':p['au_n_xoth'],'xres':p['au_n_xres']}
dw={k:0 for k in f}; dw['crent']=p['au_od_rent']
tab={'cnr':c['m_cnr'],'crent':(c['m_c']-(1-c['s_crent_val'])*c['m_cnr'])/c['s_crent_val'],'ibnm':c['m_ibx'],'ibm':c['m_ibx'],'ih':c['m_ih_io'],'g':c['m_g'],'gi':c['m_gi_io'],'xnr':c['m_xnr'],'xres':c['m_xres']}
print('\nmarket column, one less the rest (bridge table beside it, basic / purchasers basis)')
M={}
for k in f:
    M[k]=1-rT*tl[k]-rM*mn[k]-rN*nk[k]-dw[k]-xiM*imp[k]*fB[k]-xiA*ag[k]*fB[k]
    print(f'  {k:6s} {M[k]:7.4f}   {tab[k]:7.4f} / {tab[k]*fB[k]:7.4f}')
L0=sum(M[k]*f[k] for k in f); print('market level launch: account %.2f actual %.2f'%(L0,b['AU_Q_NM']))
def rms(x): return math.sqrt(sum(v*v for v in x)/len(x))
Q=range(1,41)
names=('Z','IVgoods','farm','dwgap','nmk','tax','rest')
print(f"\n{'shock':10s}{'rmsNM':>8s}{'rmsIO':>8s} "+' '.join(f'{n:>8s}' for n in names)+'   check')
for arm in ('eps_i','eps_c','eps_g','eps_s','eps_pibar','eps_wdr','eps_tot'):
    R=collections.defaultdict(list);nm=[];io=[];chk=[]
    for q in Q:
        x=D[arm][q];y=D['base'][q];d={k:x[k]-y[k] for k in y}
        Fd={k:F(x)[k]-F(y)[k] for k in f}
        ioM=sum(M[k]*Fd[k] for k in f)
        impIO=sum(xiM*imp[k]*fB[k]*Fd[k] for k in f); agIO=sum(xiA*ag[k]*fB[k]*Fd[k] for k in f)
        t=dict(Z=-(d['AU_M']-impIO),IVgoods=(d['AU_IV_L']-d['AU_BUF_M'])*(1-0),farm=agIO-d['AU_Q_AG'],dwgap=p['au_od_rent']*d['AU_C_RENT_K']-d['AU_Q_DW'],nmk=rN*(sumS(x)-sumS(y))-d['AU_Q_NMK'],tax=rT*(tlsS(x)-tlsS(y)-p['au_tlsp_inv']*d['AU_IV_L'])-d['AU_TLS'])
        res=d['AU_Q_NM']-ioM-sum(t.values()); t['rest']=res
        for k,v in t.items(): R[k].append(v)
        nm.append(d['AU_Q_NM']); io.append(ioM)
    print(f"{arm:10s}{rms(nm):8.3f}{rms(io):8.3f} "+' '.join(f'{rms(R[n]):8.3f}' for n in names))

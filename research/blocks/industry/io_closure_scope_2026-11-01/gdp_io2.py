import csv,collections,math
S='/private/tmp/claude-501/-Users-davidstephan-Documents-AUSPAC/f72e9467-0fef-4338-a482-75a16514cd5c/scratchpad/'
c={}
for l in open('/Users/davidstephan/Documents/AUSPAC/data/io_bridge_coefficients.csv',encoding='utf-8'):
    p=l.split(',')
    try:c[p[0]]=float(p[1])
    except:pass
s=c['s_crent_val']
K={'cnr':('m_cnr','n_cnr','mn_cnr','dw_cnr','ag_cnr','imp_cnr','tax_cnr','tlsp_c'),'ib':('m_ibx','n_ibx','mn_ibx','dw_ibx','ag_ibx','imp_ibx','tax_ibx','tlsp_ibx'),'ih':('m_ih_io','n_ih_io','mn_ih_io','dw_ih_io','ag_ih_io','imp_ih','tax_ih','tlsp_ih'),'g':('m_g','n_g','mn_g','dw_g','ag_g','imp_g','tax_g','tlsp_g'),'gi':('m_gi_io','n_gi_io','mn_gi_io','dw_gi_io','ag_gi_io','imp_gi','tax_gi','tlsp_gi'),'xnr':('m_xnr','n_xnr','mn_xnr','dw_xnr','ag_xnr','imp_xnr','tax_xnr','tlsp_x'),'xres':('m_xres','n_xres','mn_xres','dw_xres','ag_xres','imp_xres','tax_xres','tlsp_x')}
B={k:[c[x] for x in v[:7]]+[c[v[7]]] for k,v in K.items()}
cr=[(c[n+'_c']-(1-s)*c[n+'_cnr'])/s for n in('m','n','mn','dw','ag','imp','tax')]+[c['tlsp_c']]
B['crent']=cr
# restate on purchasers' basis: contents scaled by (1-tlsp)/(1-tax), tax share = tlsp
P={}
for k,v in B.items():
    f=(1-v[7])/(1-v[6]); P[k]=[x*f for x in v[:6]]+[v[7]]
print('column sums purchasers basis',{k:round(sum(v),4) for k,v in P.items()})
D=collections.defaultdict(dict)
for r in csv.reader(open(S+'gdp_io2.csv')):
    if r[0]=='arm': H=r[2:]; continue
    D[r[0]][int(r[1])]=dict(zip(H,map(float,r[2:len(H)+2])))
def F(x): return {'cnr':x['AU_HH_COR']-x['AU_C_RENT_K'],'crent':x['AU_C_RENT_K'],'ib':x['AU_IB_M']+x['AU_IB_NM'],'ih':x['AU_IH'],'g':x['AU_G'],'gi':x['AU_IG'],'xnr':x['AU_X_NR'],'xres':x['AU_X_RES']}
b1=D['base'][1]; f=F(b1)
print('launch F',{k:round(v,1) for k,v in f.items()})
lvl=[sum(P[k][i]*f[k] for k in f) for i in range(7)]
act=[b1['AU_Q_NM'],b1['AU_Q_NMK'],b1['AU_Q_M'],b1['AU_Q_DW'],b1['AU_Q_AG'],b1['AU_M'],b1['AU_TLS']]
print('sector  IOlevel@launch  actual  ratio')
xi=[]
for n,a,b in zip(('market','nonmkt','mining','dwell','farm','imports','tax'),lvl,act):
    print(f'{n:8s} {a:9.2f} {b:9.2f} {b/a:7.3f}'); xi.append(b/a)
def rms(x): return math.sqrt(sum(v*v for v in x)/len(x))
Q=range(1,41)
names=('imp_mom','imp_wt','IV_ex_buf','mine_net','farm','dwell','nonmkt','tax')
print('\nRMS over Q1-40, $bn, purchasers basis, unscaled contents. gap=dQ_NM-IO_m')
print(f"{'shock':10s}{'rmsNM':>8s}{'rmsGap':>8s}{'gap%':>7s}{'peak%':>7s} "+' '.join(f'{n:>9s}' for n in names)+'  nomSD%  dYgap->yhatNM')
for arm in ('eps_i','eps_c','eps_g','eps_s','eps_pibar','eps_wdr','eps_tot'):
    rows=[];nm=[];gap=[];sd=[];yen=[]
    for q in Q:
        x=D[arm][q];y=D['base'][q];d={k:x[k]-y[k] for k in y}
        Fd={k:F(x)[k]-F(y)[k] for k in f}
        io=[sum(P[k][i]*Fd[k] for k in f) for i in range(7)]
        dM_iad=y['AU_M']*d['AU_IAD_L']
        p=dict(imp_mom=dM_iad-d['AU_M'],imp_wt=io[5]-dM_iad,IV_ex_buf=d['AU_IV_L']-d['AU_BUF_M'],mine_net=d['AU_BUF_M']+io[2]-d['AU_Q_M'],farm=io[4]-d['AU_Q_AG'],dwell=io[3]-d['AU_Q_DW'],nonmkt=io[1]-d['AU_Q_NMK'],tax=io[6]-d['AU_TLS'])
        g=d['AU_Q_NM']-io[0]; rows.append(p); nm.append(d['AU_Q_NM']); gap.append(g); sd.append(d['AU_SD_N']); yen.append(d['AU_YEN'])
        assert abs(g-sum(p.values()))<1e-3,(g,sum(p.values()))
    pk=max(range(40),key=lambda i:abs(gap[i]))
    print(f"{arm:10s}{rms(nm):8.3f}{rms(gap):8.3f}{100*rms(gap)/rms(nm):7.0f}{100*abs(gap[pk])/max(abs(v) for v in nm):7.0f} "+' '.join(f"{rms([r[n] for r in rows]):9.3f}" for n in names)+f"  {100*rms(sd)/rms(yen):6.0f}")
print('\nno-shock: SD_N % nominal GDP at Q1,Q20,Q40,Q80',[round(100*D['base'][q]['AU_SD_N']/D['base'][q]['AU_YEN'],2) for q in (1,20,40,80)])
print('no-shock PGDP/PGVA',[round(D['base'][q]['AU_PGDP']/D['base'][q]['AU_PGVA'],4) for q in (1,20,40,80)])

print('\nSPLIT: named economics (imports vs demand index + inventories) vs unallocated (import weights, mining, farm, dwellings, non-market, tax); and imports: price target vs lag')
print(f"{'shock':10s}{'rmsNM':>8s}{'gap%':>7s}{'named%':>8s}{'unalloc%':>9s}{'|dM-IAD|':>10s}{'|targetPx|':>11s}{'|EC+mom|':>10s}")
for arm in ('eps_i','eps_c','eps_g','eps_s','eps_pibar','eps_wdr','eps_tot'):
    nm=[];named=[];un=[];gap=[];z=[];tp=[];lag=[]
    for q in Q:
        x=D[arm][q];y=D['base'][q];d={k:x[k]-y[k] for k in y}
        Fd={k:F(x)[k]-F(y)[k] for k in f}
        io=[sum(P[k][i]*Fd[k] for k in f) for i in range(7)]
        dM_iad=y['AU_M']*d['AU_IAD_L']
        n=(dM_iad-d['AU_M'])+(d['AU_IV_L']-d['AU_BUF_M'])
        g=d['AU_Q_NM']-io[0]; nm.append(d['AU_Q_NM']); named.append(n); un.append(g-n); gap.append(g)
        zz=d['AU_M']-dM_iad; z.append(zz)
        px=y['AU_M']*(d['AU_M_O']-d['AU_IAD_L']); tp.append(px); lag.append(zz-px)
    print(f"{arm:10s}{rms(nm):8.3f}{100*rms(gap)/rms(nm):7.0f}{100*rms(named)/rms(nm):8.0f}{100*rms(un)/rms(nm):9.0f}{rms(z):10.3f}{rms(tp):11.3f}{rms(lag):10.3f}")

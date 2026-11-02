import pandas as pd,numpy as np
d=pd.read_csv('cp_t0.csv',comment='#')
base=d[(d.arm=='base')&(d.case=='cf0')].set_index('q')
def get(a,c): return d[(d.arm==a)&(d.case==c)].set_index('q')
for arm in ['eps_pibar','eps_pibar_perm','eps_i','eps_c','eps_s','eps_tot','eps_pQ']:
    print('==',arm)
    for c in ['cf0','cfA','cfD','cfDR','cfDA']:
        s=get(arm,c)
        m=(s.AU_MARGIN_NM-base.AU_MARGIN_NM).iloc[:40]; y=100*np.log(s.AU_YER/base.AU_YER).iloc[:40]; u=(s.AU_U_GAP-base.AU_U_GAP).iloc[:40]
        pi=(s.AU_PI_AU-base.AU_PI_AU); yy=pi.rolling(4).sum().iloc[:40]; rate=4*(s.AU_I_GAP-base.AU_I_GAP).iloc[:40]
        e=lambda x:(x[x.abs().idxmax()],x.abs().idxmax())
        print(f'{c} margin RMS {np.sqrt((m**2).mean()):.3f} peak {e(m)[0]:+.3f}@Q{e(m)[1]} | GDP {e(y)[0]:+.3f}@Q{e(y)[1]} | u {e(u)[0]:+.3f}@Q{e(u)[1]} | yy CPI {e(yy.dropna())[0]:+.3f}@Q{e(yy.dropna())[1]} | rate {e(rate)[0]:+.3f}')

import pandas as pd,numpy as np
d=pd.read_csv('u_mon_t0.csv',comment='#')
def dev(arm,cs,v):
    a=d[(d.arm==arm)&(d.case==cs)].set_index('q')[v]; b=d[(d.arm=='base')&(d.case=='cf0')].set_index('q')[v]; return a-b
def ldev(arm,cs,v):
    a=d[(d.arm==arm)&(d.case==cs)].set_index('q')[v]; b=d[(d.arm=='base')&(d.case=='cf0')].set_index('q')[v]; return 100*np.log(a/b)
for arm in ['eps_i','eps_c','eps_s']:
    print('==',arm)
    for cs in ['cf0','cfW','cfE','cfH','cfP','cfX']:
        u=dev(arm,cs,'AU_U_GAP'); y=100*dev(arm,cs,'AU_Y_GAP'); 
        qu=u.abs().iloc[:40].idxmax(); qy=y.abs().iloc[:40].idxmax()
        w=d.q<=20
        print(f'{cs} u peak {u[qu]:+.4f}@Q{qu} ygap peak {y[qy]:+.4f}@Q{qy} peak ratio {u[qu]/y[qy]:+.3f}  slope u on y Q1-16 {np.polyfit(y.iloc[:16],u.iloc[:16],1)[0]:+.3f}')

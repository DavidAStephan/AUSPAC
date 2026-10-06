import re,sys,os
REPO='/Users/davidstephan/Documents/AUSPAC'
NAT = dict(au_ecm_pac_pq='0.0593464473', au_pq_pac_L1='0.1750119062', au_pq_ulc_sr='-0.0158558726',
           au_pq_ygap_sr='0', au_pq_uck_sr='0',
           au_ecm_pac_w='0.0662229054', au_w_pac_L1='-0.0005102947',
           au_w_prod_sr='0.219328055', au_w_slack='-0.0022195593')
PORT= dict(au_ecm_pac_pq='0.2577', au_pq_pac_L1='0.3037', au_pq_ulc_sr='0.3488',
           au_pq_ygap_sr='-0.001303602058319039', au_pq_uck_sr='0.001878',
           au_ecm_pac_w='0.055', au_w_pac_L1='0.4979',
           au_w_prod_sr='0.5021', au_w_slack='-0.00183405663053253')
RUNG = {
 'L0': [],
 'L1': ['au_ecm_pac_pq'],
 'L2': ['au_ecm_pac_pq','au_pq_pac_L1'],
 'L3': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr'],
 'L4': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr','au_pq_ygap_sr','au_pq_uck_sr'],
            'L5': list(PORT),
 'W1': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr','au_pq_ygap_sr','au_pq_uck_sr','au_w_pac_L1'],
 'W2': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr','au_pq_ygap_sr','au_pq_uck_sr','au_ecm_pac_w'],
 'W3': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr','au_pq_ygap_sr','au_pq_uck_sr','au_w_prod_sr'],
 'W4': ['au_ecm_pac_pq','au_pq_pac_L1','au_pq_ulc_sr','au_pq_ygap_sr','au_pq_uck_sr','au_w_slack'],
}
BLOCK = {k:('prices' if k.startswith(('au_ecm_pac_pq','au_pq')) else 'wages') for k in PORT}
rung = sys.argv[1]
base = rung.rstrip('abc') if rung.startswith('W1') else rung
vals = {k:(PORT[k] if k in RUNG[base if base in RUNG else 'W1'] else NAT[k]) for k in PORT}
if len(sys.argv)>2: vals['au_w_pac_L1']=sys.argv[2]
files = [os.path.join(REPO,'dd_twin/model/consumption_joint.mod'),
         os.path.join(REPO,'dd_twin/simulation/estimation/prices/parameter-values.inc'),
         os.path.join(REPO,'dd_twin/simulation/estimation/wages/parameter-values.inc')]
for f in files:
    s=open(f).read(); n=0
    for k,v in vals.items():
        s2,c = re.subn(r'(?m)^(%s\s*=\s*)[^;]+;' % re.escape(k), lambda m: m.group(1)+v+';', s)
        s=s2; n+=c
    open(f,'w').write(s); print(f"{os.path.basename(f)}: {n} assignment(s) set")
print(rung, "->", {k:vals[k] for k in PORT})

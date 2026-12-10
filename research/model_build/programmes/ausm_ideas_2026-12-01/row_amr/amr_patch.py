#!/usr/bin/env python3
"""amr_patch.py -- ROW AMR, the AUS-M remainder (the principal, 2026-12-10: "queue aus-m remainder row"). DESIGN ONLY (Tier D DEV_PATCH); NOT LANDED.

AUS-M maps supply prices to demand deflators through the Leontief bridge (primary input content of final demand). Programme DF (R427) already did this
for AUSPAC's demand deflators, with two gaps this row closes:
  (1) the consumption deflator's content target folds MINING's content (IO bridge mn_c 0.010275) into the non-mining market weight;
  (2) the business- and dwelling-investment targets carry only the non-mining market VA price and import prices: their MINING (mn_ibx 0.024843,
      mn_ih_io 0.019960) and NON-MARKET (n_ibx 0.016901, n_ih_io 0.013869) content is folded into the market weight.
Each new term enters as a RELATIVE price against the non-mining market VA price, net of its launch value, so (a) carving a weight w out of the market
weight and giving it to sector j is exactly w*(P_j - P_QNM), (b) the target does not jump at launch. Level conventions copied from the live consumption
target (consumption_joint.mod:3146): mining like dwellings (+AU_PTREND_L, cf. AU_VN_M :3716), non-market like the consumption target's (+AU_P_STAR_L).
NOT in this row: the investment IMPORT weights (au_pib_wq is the ported 0.678 that financial.m ROW 2.4b reads; au_pih_wq 0.9626 vs the bridge's 0.806
is a separate decision); farm content (no farm VA price law); the estimation (the EC speeds stay; in a landing prices.m would set the weights from
data/io_bridge_coefficients.csv and the launch constants from its own series, the au_pc_lvl0 doctrine).

Usage: python3 amr_patch.py <tree>/auspac/model/consumption_joint.mod   (anchors asserted exactly once)
The launch constants are read from <tree>/auspac/data/dbase_updated.mat (last finite quarter), the series the baseline launches from.
"""
import os, sys
import numpy as np, scipy.io as sio

J = sys.argv[1]
TREE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(J))))
W = dict(au_pc_wmn=0.010275, au_pib_wmn=0.024843, au_pib_wnk=0.016901, au_pih_wmn=0.019960, au_pih_wnk=0.013869)
# AMR_MODE (the dev loop's DEV_SET runs BEFORE the patch, so it cannot reach these new names): null = every new weight 0 (the terms are present,
# multiplied by zero: the null control, which must reproduce the record panel); cons = the consumption leg only; full (default) = all five.
MODE = os.environ.get('AMR_MODE', 'full')
assert MODE in ('null', 'cons', 'full'), 'amr_patch: AMR_MODE must be null, cons or full'
if MODE == 'null': W = {p: 0.0 for p in W}
if MODE == 'cons': W = {p: (v if p == 'au_pc_wmn' else 0.0) for p, v in W.items()}

d = sio.loadmat(os.path.join(TREE, 'auspac', 'data', 'dbase_updated.mat'))
names = [str(x).strip().strip("[]'") for x in d['NAMES__'].ravel()]
D = d['DATA__']
col = lambda v: D[:, names.index(v)]
rq = col('AU_P_QM_L') + col('AU_PTREND_L') - col('AU_P_QNM_L')
rg = col('AU_P_QG_L') + col('AU_P_STAR_L') - col('AU_P_QNM_L')
k = int(np.where(np.isfinite(rq) & np.isfinite(rg))[0][-1])
C = dict(au_rp_qm0=float(rq[k]), au_rp_qg0=float(rg[k]))

s = open(J).read()
def rep(old, new):
    global s
    n = s.count(old)
    assert n == 1, 'amr_patch: anchor found %d times: %r' % (n, old[:80])
    s = s.replace(old, new)

# declarations (after the consumption weight's) and values (after its assignment)
names_new = list(W) + list(C)
rep('\tau_pc_wn\n', '\tau_pc_wn\n' + ''.join('\t%s\n' % p for p in names_new))
rep('au_pc_wn = 0.079612;\n', 'au_pc_wn = 0.079612;\n' + ''.join('%s = %.10f;\n' % (p, v) for p, v in {**W, **C}.items()))

QM = '(AU_P_QM_L%s+AU_PTREND_L%s-AU_P_QNM_L%s-au_rp_qm0)'
QG = '(AU_P_QG_L%s+AU_P_STAR_L%s-AU_P_QNM_L%s-au_rp_qg0)'
L1 = ('(-1)',) * 3; L0 = ('',) * 3
# (1) consumption: mining content out of the market weight
rep('au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_wn-au_pc_wdw-au_pc_wl)+',
    'au_b_ecm_pc*(AU_P_QNM_L(-1)*(1-au_pc_wn-au_pc_wdw-au_pc_wl)+au_pc_wmn*' + QM % L1 + '+')
# (2) business and dwelling investment: mining and non-market content
rep('AU_P_IB_STAR_L =  au_pib_wq*AU_P_QNM_L+AU_P_M_L*(1-au_pib_wq);',
    'AU_P_IB_STAR_L =  au_pib_wq*AU_P_QNM_L+AU_P_M_L*(1-au_pib_wq)+au_pib_wmn*' + QM % L0 + '+au_pib_wnk*' + QG % L0 + ';')
rep('AU_P_IH_STAR_L =  au_pih_wq*AU_P_QNM_L+(1-au_pih_wq)*AU_P_M_L;',
    'AU_P_IH_STAR_L =  au_pih_wq*AU_P_QNM_L+(1-au_pih_wq)*AU_P_M_L+au_pih_wmn*' + QM % L0 + '+au_pih_wnk*' + QG % L0 + ';')
open(J, 'w').write(s)
print('amr_patch: AMR_MODE ' + MODE + ' applied to %s | weights %s | launch constants (dbase index %d of %d) %s'
      % (J, ', '.join('%s %.6f' % kv for kv in W.items()), k + 1, len(rq), ', '.join('%s %+.6f' % kv for kv in C.items())))

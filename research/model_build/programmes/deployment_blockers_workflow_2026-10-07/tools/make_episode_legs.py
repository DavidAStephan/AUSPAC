#!/usr/bin/env python3
"""make_episode_legs.py EPISODE -- ROW DB4.3: the conditioning legs of one historical episode from the record database's OUTTURNS alone
(auspac/data/dbase_updated.mat, the record pilot's dseries database): level paths at t+1..t+H in forecast_eval_origin's leg format
(var,instr,v1..vH; mode level, window [1 H]). A leg whose outturn runs past the database's last quarter is cut there and said so.
Episodes (workflow §6 DB4.3): gfc 2008Q2 H12, boom 2003Q4 H40, unwind 2012Q2 H20, pandemic 2019Q4 H12.
  gfc / pandemic: the eight foreign/fiscal drivers + the cash-rate gap (res_AU_I_GAP, partnered) + the real exchange-rate gap (res_AU_S_GAP, partnered)
  boom / unwind : commodity prices (res_AU_PCOM) and world demand (a driver) only -- rule on, FX endogenous
Writes evidence/db4/episodes/<EPISODE>/legs.txt and prints the horizon actually written."""
import os, sys
import scipy.io as sio
HERE = os.path.dirname(os.path.abspath(__file__)); DB = os.path.dirname(HERE); REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(DB))))
EIGHT = [('AU_WDR_L', 'AU_WDR_L'), ('AU_PCOM_L', 'res_AU_PCOM'), ('AU_YHAT_US', 'res_AU_YHAT_US'), ('AU_I_US', 'res_AU_I_US'),
         ('AU_PI_US_GAP', 'res_AU_PI_US_GAP'), ('AU_P_FUEL_USD_L', 'res_AU_P_FUEL_USD_L'), ('AU_G', 'res_AU_G'), ('AU_IG', 'res_AU_IG')]
POLICY_FX = [('AU_I_GAP', 'res_AU_I_GAP'), ('AU_S_GAP', 'res_AU_S_GAP')]
EPISODES = {'gfc':      ('2008Q2', 12, EIGHT + POLICY_FX),
            'boom':     ('2003Q4', 40, [('AU_PCOM_L', 'res_AU_PCOM'), ('AU_WDR_L', 'AU_WDR_L')]),
            'unwind':   ('2012Q2', 20, [('AU_PCOM_L', 'res_AU_PCOM'), ('AU_WDR_L', 'AU_WDR_L')]),
            'pandemic': ('2019Q4', 12, EIGHT + POLICY_FX)}
def qkey(lab): return int(lab[:4]) * 4 + int(lab[5]) - 1
def main(ep):
    origin, H, legs = EPISODES[ep]
    m = sio.loadmat(os.path.join(REPO, 'auspac', 'data', 'dbase_updated.mat'), simplify_cells=True)
    names = list(m['NAMES__']); data = m['DATA__']; k_first = qkey(str(m['INIT__']).strip()); nobs = data.shape[0]
    k0 = qkey(origin); last_k = k_first + nobs - 1
    Hw = min(H, last_k - k0)
    out = os.path.join(DB, 'evidence', 'db4', 'episodes', ep); os.makedirs(out, exist_ok=True)
    lines = [f'# DB4.3 episode {ep}: origin {origin}, legs = the record database outturns at t+1..t+{Hw} (requested H {H}; database ends at row {nobs} = {last_k - k_first} quarters after {str(m["INIT__"]).strip()})']
    for var, instr in legs:
        j = names.index(var); vals = [data[k - k_first, j] for k in range(k0 + 1, k0 + Hw + 1)]
        assert all(v == v for v in vals), f'{ep}: {var} has a NaN in the episode window'
        lines.append(','.join([var, instr] + [f'{v:.12g}' for v in vals]))
    open(os.path.join(out, 'legs.txt'), 'w').write('\n'.join(lines) + '\n')
    print(f'{ep}: origin {origin}, H written {Hw} (requested {H}), {len(legs)} legs -> {out}/legs.txt')
    return Hw
if __name__ == '__main__':
    sys.exit(0 if main(sys.argv[1]) else 1)

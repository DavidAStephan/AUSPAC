#!/usr/bin/env python3
"""apply_M3b.py -- programme IS batch C (ruling R416, register §1.-1142; review M3 option (b); PREREG_ISB.md Addendum H): the LR probe REPORTS the
sector RELATIVE PRICE LEVELS on every arm and regime -- dwellings, non-market and mining value-added price levels against the market one
(AU_P_QDW_LEVEL + AU_PTREND_L, AU_P_QG_L + AU_P_STAR_L, AU_P_QM_L + AU_PTREND_L minus AU_P_QNM_L, the FULL price as the nominal accounts use it; all PERCENT
class, 100*log levels, so no bridge). [superseded 2026-11-06] the first version compared the DETRENDED sector levels with the full market level (a construction error, corrected in lr_probe.m before any battery). A disclosure, never a wall: the ratchet is
auspac/aux/check_relative_prices.py (Check RP) against auspac/aux/relprice_pin.txt. Usage: python3 apply_M3b.py --root <tree>."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new): E.setdefault(path, []).append((old, new))
T = 'ROW M3b (programme IS batch C, ruling R416, register §1.-1142; review M3)'
p = 'auspac/probes/lr_probe.m'
ed(p, "        'AU_SD_GDP'};   % ROW IG0", "        'AU_P_QNM_L','AU_P_QDW_LEVEL','AU_P_QG_L','AU_P_QM_L', ...   % " + T + ": the sector price levels\n        'AU_SD_GDP'};   % ROW IG0")
ed(p, "  case 'real_wage'                                                                % 100*dlog(W/PQ_NM)\n",
      "  case {'relp_dw','relp_g','relp_m'}   % " + T + ": a sector's VA price level against the market one, 100*log, PERCENT class both sides\n"
      "    src = struct('relp_dw', 'AU_P_QDW_LEVEL', 'relp_g', 'AU_P_QG_L', 'relp_m', 'AU_P_QM_L');\n"
      "    unit = '%';  ok = has(src.(key), 'AU_P_QNM_L'); if ok, x = dv(src.(key)) - dv('AU_P_QNM_L'); end\n"
      "  case 'real_wage'                                                                % 100*dlog(W/PQ_NM)\n")
ed(p, "                'cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','cum_B_ROW','AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}, NaN, NaN, 'report');\nend\nend\n",
      "                'cum_B_G','AU_GOV_DEBT_RES','AU_NFA_BAR','cum_B_ROW','AU_TB_GAP','AU_INC_OUT_GAP','AU_SD_GDP'}, NaN, NaN, 'report');\nend\n"
      "W = add(W, {'relp_dw','relp_g','relp_m'}, NaN, NaN, 'report');   % " + T + ": EVERY arm; Check RP ratchets |dev@T|\nend\n")
new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_M3b: %-45s %2d edits' % (path, len(E[path])))
print('apply_M3b: DONE')

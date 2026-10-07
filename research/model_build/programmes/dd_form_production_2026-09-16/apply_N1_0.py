#!/usr/bin/env python3
"""apply_N1_0.py -- ROW N1.0 (research/model_build/dd_twin_port/lean/ROW_N1.0.md): the trend-OFF baseline's de-drift RATE series are aligned with its flat drivers.

MEASURED (scratch n10_drift.m, 2026-09-17): auspac_baseline(trend=false) holds every trend DRIVER flat (AU_LSUP_L, AU_NSUP_L, AU_EFF_L,
AU_WDR_L, AU_QM_TREND at their terminal value) but leaves the de-drift RATE series AU_G_QNM / AU_G_WORLD / AU_G_IAD at their HISTORICAL
constants (AU_G_QNM = 0.75 %/q), because the only code that sets them lives inside `if opts.trend`. The demand accumulator
AU_Q_NM_DEM_L therefore subtracts a trend nothing grows at: AU_YHAT_NM_DEM drifts +1.0e-3/q (-0.027 @Q1 -> +0.425 @Q400) and AU_QN_NM_L
FALLS -3.0e-3/q through AU_WDR_DD. On the trend-ON baselines the same objects drift +4e-5/q. This is the ADDING-UP defect §1.-220 names
(the principal's alignment doctrine; never theta_dem > 0). The fix: under trend=false the three rate series are ZERO -- exactly the
rate their own flat drivers grow at -- set in the `else` branch, so trend-ON is byte-identical.

Files: auspac/parity/auspac_baseline.m. Anchor asserted EXACTLY ONCE. --root REQUIRED. DRY RUN unless --apply.
"""
import os
import sys

if '--root' not in sys.argv:
    sys.exit('apply_N1_0.py: --root <repo root> is required')
ROOT = os.path.abspath(sys.argv[sys.argv.index('--root') + 1])
APPLY = '--apply' in sys.argv
p = os.path.join(ROOT, 'auspac', 'parity', 'auspac_baseline.m')
s = open(p, encoding='utf-8').read()
old = """        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');
    end
end

innov0 = dseries(X0, last+1, exon);
"""
new = """        X0(:, j) = lvl * exp((gder.AU_EFF_L + gder.AU_LSUP_L) * (1:T)');
    end
else
    % ⭐ ROW N1.0 (2026-09-17, register §1.-459): THE TREND-OFF BASELINE'S DE-DRIFT RATES ARE ALIGNED WITH ITS FLAT DRIVERS.
    % Every trend driver is held at its terminal value above, so the rate each de-drift subtracts must be ZERO. Before this row
    % the three rate series kept their HISTORICAL constants (AU_G_QNM 0.75 %/q), the only code setting them being inside
    % `if opts.trend`, and the demand gap AU_YHAT_NM_DEM drifted +1.0e-3/q on this baseline (+0.425 @Q400, scratch n10_drift.m):
    % the adding-up defect §1.-220 names. Trend-ON is untouched (this branch runs only when opts.trend is false).
    for rn = {'AU_G_QNM', 'AU_G_WORLD', 'AU_G_IAD'}
        j = find(strcmp(exon, rn{1}), 1);
        assert(~isempty(j), 'auspac_baseline ROW N1.0: %s is not an exogenous of the joint model', rn{1});
        X0(:, j) = 0;
    end
end

innov0 = dseries(X0, last+1, exon);
"""
n = s.count(old)
assert n == 1, 'anchor found %d times' % n
print('[%s] 1 anchor in auspac/parity/auspac_baseline.m%s' % ('APPLY' if APPLY else 'DRY RUN', '' if APPLY else ' -- nothing written'))
if APPLY:
    open(p, 'w', encoding='utf-8').write(s.replace(old, new))
    print('APPLIED')

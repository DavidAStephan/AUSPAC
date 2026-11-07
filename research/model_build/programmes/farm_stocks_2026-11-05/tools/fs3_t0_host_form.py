# fs3_t0_host_form.py -- FS3 Tier 0 (R414): the farm export host in the RESOURCE HOST's growth-neutral form, before PREREG_FS3 fixes its predictions.
# dx = dxO(-1) + a*(dxO - dxO(-1)) + ecm*(xO - x)(-1) + res, xO = q + const, const = sample mean of (x - q); OLS, no constant. Block sample 1995Q1+ and 1987Q1+.
import numpy as np
exec(open('research/model_build/programmes/farm_stocks_2026-11-05/tools/fs2_tier0.py').read().split('# ---- (a)')[0])
for start in ('1995-Q1', '1987-Q1'):
    ks = [k for k in sorted(F) if F[k]['x_ag_cvm_sa'] and k in Q and k >= start]
    x = np.log([float(F[k]['x_ag_cvm_sa'])/1000 for k in ks]); q = np.log([Q[k]/1000 for k in ks]); const = (x - q).mean(); xO = q + const
    i = np.arange(2, len(ks)); y = (x[i] - x[i-1]) - (xO[i-1] - xO[i-2])
    b, se, r2, e = ols(y, [(xO[i] - xO[i-1]) - (xO[i-1] - xO[i-2]), xO[i-1] - x[i-1]])
    print('%s..%s (%d): const %.4f | a (impact) %+.4f (t %+.2f) | ecm %+.4f (t %+.2f) | R2 %.3f | res sd %.4f | launch gap %+.4f' % (ks[i[0]], ks[-1], len(i), const, b[0], b[0]/se[0], b[1], b[1]/se[1], r2, e.std(), xO[-1] - x[-1]))

# fs2_explore_export_law.py -- EXPLORATORY (not an FS2 bar; written after FS2-B1/B2 failed, for the principal's choice): farm exports error-correcting on
# farm OUTPUT rather than on the stock. dx = c + a*(x - theta*q)(-1) + eta*dq + b*dx(-1); theta also imposed at 1 (exports a constant share of output).
import csv, numpy as np
np.seterr(all='ignore')
exec(open('research/model_build/programmes/farm_stocks_2026-11-05/tools/fs2_tier0.py').read().split('# ---- (a)')[0])
ks = [k for k in sorted(F) if F[k]['x_ag_cvm_sa'] and k in Q and k >= '1986-Q3']
x = np.log([float(F[k]['x_ag_cvm_sa']) for k in ks]); lq = np.log([Q[k] for k in ks]); i = np.arange(2, len(ks)); y = x[i] - x[i - 1]
b, se, r2, _ = ols(y, [np.ones(len(i)), x[i - 1], lq[i - 1], lq[i] - lq[i - 1], x[i - 1] - x[i - 2], np.arange(len(i))/400])
print('free:   a %+.4f (t %+.2f)  theta = -b_q/a %.3f  eta %+.4f (t %+.2f)  b %+.3f  trend %+.4f/yr (t %+.2f)  R2 %.3f  %s..%s' % (b[1], b[1]/se[1], -b[2]/b[1], b[3], b[3]/se[3], b[4], b[5]/4*4, b[5]/se[5], r2, ks[i[0]], ks[-1]))
b, se, r2, _ = ols(y, [np.ones(len(i)), x[i - 1] - lq[i - 1], lq[i] - lq[i - 1], x[i - 1] - x[i - 2], np.arange(len(i))/400])
print('theta=1: a %+.4f (t %+.2f)  eta %+.4f (t %+.2f)  b %+.3f  trend (t %+.2f)  R2 %.3f; half-life %.1f q' % (b[1], b[1]/se[1], b[2], b[2]/se[2], b[3], b[4]/se[4], r2, np.log(.5)/np.log(1 + b[1])))
print('export volume / farm VA, start %.3f end %.3f (CVM, FY2024 reference)' % (np.exp(x[0] - lq[0]), np.exp(x[-1] - lq[-1])))

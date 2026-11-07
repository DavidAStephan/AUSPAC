#!/usr/bin/env python3
"""apply_E3b.py -- ruling R420 (register §1.-1149; the principal, 2026-11-07: "do the second (impose phi=0)"), on a tree that carries apply_E3.py:
the dwellings VA price law's wage loading is IMPOSED at 0 and rho re-estimated with it fixed (pdw_ols.m mode 'phi0'). The ISEL5 estimate was
phi -0.0757 (NW t -2.01): the wrong sign at the 5 % edge, for a sector (owner-occupied dwellings) with almost no labour input. A calibration against
an estimate at the significance edge, ruled by the principal, disclosed. dwelling_deflator.m and dwelling.m call the estimator the same way, so
control 2.3b-C2 still compares two builds; the block report tags rho ESTIMATED and phi IMPOSED.
Usage: python3 apply_E3b.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, shutil, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T = 'RULING R420 (register §1.-1149)'
p = 'auspac/blocks/dwelling_deflator.m'
ed(p, "dwe_rho0 = rho_pdw; dwe_phi0 = phi_w_pdw; [rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq, pw, d0, d1);\n",
      "% " + T + ": phi IMPOSED at 0, rho re-estimated with it fixed. [superseded 2026-11-07, R420] pdw_ols(pq, pw, d0, d1), phi estimated -0.0757 (t -2.01).\n"
      "dwe_rho0 = rho_pdw; dwe_phi0 = phi_w_pdw; [rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq, pw, d0, d1, 'phi0');\n")
ed(p, "fprintf('dwelling_deflator ROW DW-E: rho %.4f (NW t %.2f) phi %.4f (NW t %.2f) const %+.4f, n %d, %s..%s, residual sd %.3f %%/q; ported %.4f / %.4f\\n', rho_pdw, dwe_st.t(2), phi_w_pdw, dwe_st.t(3),",
      "fprintf('dwelling_deflator ROW DW-E (R420: phi IMPOSED 0; unrestricted phi %.4f, NW t %.2f): rho %.4f (NW t %.2f) phi %.4f const %+.4f, n %d, %s..%s, residual sd %.3f %%/q; ported %.4f / %.4f\\n', dwe_st.u.b(3), dwe_st.u.t(3), rho_pdw, dwe_st.t(2), phi_w_pdw,")
p = 'auspac/blocks/dwelling.m'
ed(p, "[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data, dwe_pw, dwe_ok(1), dwe_ok(end));\n",
      "[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data, dwe_pw, dwe_ok(1), dwe_ok(end), 'phi0');   % " + T + ": phi IMPOSED 0\n")
ed(p, "fprintf(fid_fd, '\\n=== M6 STAGE 7 STEP F: dln_ih_1, pi_Q_dw, p_Qdw_level (ESTIMATED since ROW DW-E, R419: OLS with a constant, Newey-West(4), pdw_ols.m) ===\\n');\n",
      "fprintf(fid_fd, '\\n=== M6 STAGE 7 STEP F: dln_ih_1, pi_Q_dw, p_Qdw_level (rho ESTIMATED since ROW DW-E, R419; phi IMPOSED 0, R420; pdw_ols.m) ===\\n');\n")
ed(p, "fprintf(fid_fd, '  %-24s = %+.16g   <- ESTIMATED (NW t %.2f; the ported phi_w_pdw %.4f, superseded)\\n', 'au_phi_w_pdw', pval('au_phi_w_pdw'), dwe_st.t(3), pprod('phi_w_pdw'));\n",
      "fprintf(fid_fd, '  %-24s = %+.16g   <- IMPOSED 0 (R420, register §1.-1149: the unrestricted estimate %.4f, NW t %.2f, is the wrong sign at the 5 %% edge; the ported %.4f, superseded)\\n', 'au_phi_w_pdw', pval('au_phi_w_pdw'), dwe_st.u.b(3), dwe_st.u.t(3), pprod('phi_w_pdw'));\n")
new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:100]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_E3b: %-36s %2d edits' % (path, len(E[path])))
shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pdw_ols.m'), os.path.join(root, 'auspac', 'blocks', 'pdw_ols.m')); print('apply_E3b: auspac/blocks/pdw_ols.m updated (mode phi0)')
print('apply_E3b: DONE')

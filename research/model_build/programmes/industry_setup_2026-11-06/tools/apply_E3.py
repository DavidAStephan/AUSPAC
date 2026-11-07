#!/usr/bin/env python3
"""apply_E3.py -- programme IS batch E3 (ruling R419, register §1.-1148): rows M6b and DW-E on a tree.
  M6b   data/build_industry_deflators_q.py: the non-market and dwelling groups' within-year indicator is DOMESTIC -- the general government final
        consumption IPD (ABS 5206, SA) and CPI rents (data/abs_cpi_rents_q.csv) -- in place of the GDP IPD, which carries the mining terms of trade
        within each year (review M6; DESIGNS_FOR_PRINCIPAL.md §7 "same issue elsewhere"). Each is still benchmarked to its own 5204 FY totals; the
        extrapolated quarters keep the record's values (M6(a)'s rule, so the launch price levels do not move).
  DW-E  the dwellings VA price law's rho / phi ESTIMATED on the dd history by auspac/blocks/pdw_ols.m (OLS with a constant, Newey-West(4); the
        constant stays out of the law), in dwelling_deflator.m (pilot 7a; the residual history is re-derived on the estimates) and dwelling.m (the
        same estimator on the same hoisted series, so control 2.3b-C2 still compares two builds); the block report tags them ESTIMATED.
Usage: python3 apply_E3.py --root <tree>. Every anchor is asserted; nothing is written unless every edit applies."""
import os, shutil, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new, n=1): E.setdefault(path, []).append((old, new, n))
T6 = 'ROW M6b (ruling R419, register §1.-1148)'; TD = 'ROW DW-E (ruling R419, register §1.-1148)'

p = 'data/build_industry_deflators_q.py'
ed(p, "IND = {'mining': comm['GRCPNRAD'], 'agriculture': comm['GRCPRCAD'], 'nonmarket': gdp, 'dwellings': gdp, 'total': gdp}\n",
      "# ⭐ " + T6 + ": DOMESTIC within-year indicators for non-market (the general government final consumption IPD, ABS 5206 SA) and dwellings (CPI rents);\n"
      "# [superseded 2026-11-07, ROW M6b] both on the GDP IPD, whose within-year path carries the mining terms of trade (q/q commodity corr +0.43 / +0.19).\n"
      "IPD = sheet(RAW / 'abs_5206_ipd.xlsx', 'Data1', 'Seasonally Adjusted', 'Index Numbers')\n"
      "ggfce = one(IPD, 'General government ;  Final consumption expenditure ;')\n"
      "rents = {r['date']: float(r['rents']) for r in csv.DictReader(open(HERE / 'abs_cpi_rents_q.csv')) if r['rents'].strip()}\n"
      "IND = {'mining': comm['GRCPNRAD'], 'agriculture': comm['GRCPRCAD'], 'nonmarket': ggfce, 'dwellings': rents, 'total': gdp}\n"
      "M6B = ('nonmarket', 'dwellings')   # the extrapolated quarters keep the record's (GDP-IPD) values, M6(a)'s rule\n")
ed(p, "    Y = denton(V * I, fy_idx, bench)\n",
      "    Y = denton(V * I, fy_idx, bench)\n"
      "    if g in M6B:   # " + T6 + "\n"
      "        Yr = denton(V * np.array([gdp.get(k, np.nan) for k in qs]), fy_idx, bench); Y[ext] = Yr[ext]\n"
      "        p(f'  M6b {g:11s}: the {int(ext.sum())} extrapolated quarter(s) keep the record value; max |deflator change| {100 * np.nanmax(np.abs(Y / Yr - 1)):.2f} %')\n")

p = 'auspac/blocks/dwelling_deflator.m'
ed(p, "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % ROW SP.H2b: the data overlay\n",
      "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % ROW SP.H2b: the data overlay\n"
      "% ⭐ " + TD + ": rho / phi ESTIMATED on the series the overlay just put in pq (pdw_ols.m: OLS with a constant, NW(4)); the overlay is re-run\n"
      "% on the estimates, which leaves pq / pl unchanged (they are data) and re-derives the residual. [superseded 2026-11-07, ROW DW-E] the ported\n"
      "% pprod values 0.6848 / 0.0967 (about 3.4 se from the dd estimate, PREREG_ISB Addendum L).\n"
      "dwe_rho0 = rho_pdw; dwe_phi0 = phi_w_pdw; [rho_pdw, phi_w_pdw, dwe_st] = pdw_ols(pq, pw, d0, d1);\n"
      "fprintf('dwelling_deflator ROW DW-E: rho %.4f (NW t %.2f) phi %.4f (NW t %.2f) const %+.4f, n %d, %s..%s, residual sd %.3f %%/q; ported %.4f / %.4f\\n', rho_pdw, dwe_st.t(2), phi_w_pdw, dwe_st.t(3), dwe_st.b(1), dwe_st.n, char(dbase.dates(dwe_st.first)), char(dbase.dates(dwe_st.last)), dwe_st.sd, dwe_rho0, dwe_phi0);\n"
      "[pq, pl, h2b_res_dw] = h2b_dwelling_overlay(pq, pl, pw, rho_pdw, phi_w_pdw, d0, d1, dbase);   % " + TD + ": the residual on the estimates\n")
ed(p, "% Inputs: step-1 data only (AU_IH, AU_PIW_GAP from build_dbase.m) and two PORTED parameters read\n% via pprod (no compiled model here).",
      "% Inputs: step-1 data only (AU_IH, AU_PIW_GAP from build_dbase.m); the two law parameters are ESTIMATED here since ROW DW-E (R419; the\n% ported pprod values are read only as the comparator).")

p = 'auspac/blocks/dwelling.m'
ed(p, "port_fd = struct('au_rho_pdw', pprod('rho_pdw'), 'au_phi_w_pdw', pprod('phi_w_pdw'));\n",
      "% ⭐ " + TD + ": ESTIMATED by pdw_ols.m on the hoisted data series (dwelling_deflator.m, pilot 7a, ran the same estimator on the same series).\n"
      "% [superseded 2026-11-07, ROW DW-E] struct('au_rho_pdw', pprod('rho_pdw'), 'au_phi_w_pdw', pprod('phi_w_pdw')), the ported values.\n"
      "dwe_pw = dbase.AU_PIW_GAP.data; dwe_ok = find(isfinite(dwe_pw));\n"
      "[dwe_rho, dwe_phi, dwe_st] = pdw_ols(dbase.AU_PI_Q_DW.data, dwe_pw, dwe_ok(1), dwe_ok(end));\n"
      "port_fd = struct('au_rho_pdw', dwe_rho, 'au_phi_w_pdw', dwe_phi);\n")
ed(p, "fprintf(fid_fd, '\\n=== M6 STAGE 7 STEP F: dln_ih_1, pi_Q_dw, p_Qdw_level (PORTED, READ not typed) ===\\n');\n"
      "fprintf(fid_fd, '  %-24s = %+.16g   <- production rho_pdw\\n', 'au_rho_pdw', pval('au_rho_pdw'));\n"
      "fprintf(fid_fd, '  %-24s = %+.16g   <- production phi_w_pdw\\n', 'au_phi_w_pdw', pval('au_phi_w_pdw'));\n",
      "fprintf(fid_fd, '\\n=== M6 STAGE 7 STEP F: dln_ih_1, pi_Q_dw, p_Qdw_level (ESTIMATED since ROW DW-E, R419: OLS with a constant, Newey-West(4), pdw_ols.m) ===\\n');\n"
      "fprintf(fid_fd, '  %-24s = %+.16g   <- ESTIMATED (NW t %.2f; n %d; the ported rho_pdw %.4f, superseded)\\n', 'au_rho_pdw', pval('au_rho_pdw'), dwe_st.t(2), dwe_st.n, pprod('rho_pdw'));\n"
      "fprintf(fid_fd, '  %-24s = %+.16g   <- ESTIMATED (NW t %.2f; the ported phi_w_pdw %.4f, superseded)\\n', 'au_phi_w_pdw', pval('au_phi_w_pdw'), dwe_st.t(3), pprod('phi_w_pdw'));\n"
      "fprintf(fid_fd, '  (the regression constant %+.4f %%/q is the history''s relative-price drift; it is NOT in the law, so the projection keeps balanced growth)\\n', dwe_st.b(1));\n")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw, n in edits:
        c = t.count(old); assert c == n, '%s: anchor found %d times (want %d): %r' % (path, c, n, old[:100]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_E3: %-40s %2d edits' % (path, len(E[path])))
shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pdw_ols.m'), os.path.join(root, 'auspac', 'blocks', 'pdw_ols.m')); print('apply_E3: auspac/blocks/pdw_ols.m new')
print('apply_E3: DONE')

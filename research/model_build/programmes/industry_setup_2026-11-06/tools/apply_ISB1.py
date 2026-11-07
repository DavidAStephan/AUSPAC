#!/usr/bin/env python3
"""apply_ISB1.py -- programme IS batch B1 (register §1.-1140's owed list; review M4; PREREG_ISB.md): rows IS6 and IS7 on a tree.
  IS6  the AU_QN_G_L history reads au_n_gi from nmk_io_contents() (build_dbase.m), as the joint does since ROW IS2 (Check H's OPEN row)
  IS7  household consumption's net product-tax content split at the rent line: tlsp_cnr / tlsp_crent built by data/build_io_bridge.m from
       ABS 5209 Table 4 (direct taxes) and the domestic chain over the non-rent and dwelling products; AU_TLS and AU_TLS_N read
       au_tlsp_cnr*(AU_HH_COR - AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K; au_tlsp_c retired; tls_weights, pilot_gate WALL 13, Check IOA and
       nmk_io_contents (the basis factor) follow.
Usage: python3 apply_ISB1.py --root <tree>. Every anchor is asserted exactly once; nothing is written unless every edit applies.
After it: run data/build_io_bridge.m in the tree (the CSV gains two rows), then the pilot."""
import os, sys
root = sys.argv[sys.argv.index('--root') + 1]
E = {}
def ed(path, old, new): E.setdefault(path, []).append((old, new))
T6 = 'ROW IS6 (programme IS batch B, register §1.-1141)'
T7 = 'ROW IS7 (programme IS batch B, register §1.-1141; review M4)'

# ------------------------------------------------------------------ IS6: build_dbase.m
p = 'auspac/data/build_dbase.m'
ed(p, """for f = {'rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk','w_nm_g','n_gi'}
    f5.(f{1}) = pprod(f{1});
end
""", """for f = {'rho_ig','b_ig','delta_k_g','rho_nt','kappa_qk_g','chi_gnmk','w_nm_g','n_gi'}
    f5.(f{1}) = pprod(f{1});
end
f5.n_gi = getfield(nmk_io_contents(), 'gi');   % """ + T6 + """: the joint's au_n_gi (ROW IS2); [superseded 2026-11-06] pprod('n_gi'), the s_n-scaled 0.019175
""")

# ------------------------------------------------------------------ IS7: data/build_io_bridge.m (the two rows)
p = 'data/build_io_bridge.m'
ed(p, """    tl_dir = tl_dir + dr; tl_chain = tl_chain + ch;
end
p3row = find_label_row(t5, 'P3');""", """    tl_dir = tl_dir + dr; tl_chain = tl_chain + ch;
end
% """ + T7 + """: the consumption leg split at the rent line, the SAME carve as the
% cnr content rows above (nonrent_pos / dwell_pos): direct taxes are Table 4's household column over each product set, chain taxes the
% chainamt of each slice. NOT in the seven-leg closure sums (they partition tlsp_c), so they are asserted to rebuild it instead.
c4 = t4col(T4C.c); D_Crent = cv(D_C, dwell_pos); M_Crent = cv(M_C, dwell_pos);
tlsp_sub = {'cnr', D_Cnr, M_Cnr, sum(c4(nonrent_pos + 1)); 'crent', D_Crent, M_Crent, sum(c4(dwell_pos + 1))};
for li = 1:size(tlsp_sub, 1)
    kk = tlsp_sub{li, 1}; Dk = tlsp_sub{li, 2}; Mk = tlsp_sub{li, 3}; dr = tlsp_sub{li, 4};
    tlsp.(kk) = (dr + chainamt(Dk)) / (sum(Dk) + sum(Mk) + dr); tlsp.(['spend_' kk]) = sum(Dk) + sum(Mk) + dr;
end
assert(abs(tlsp.spend_cnr + tlsp.spend_crent - tlsp.spend_c) < 1e-9*tlsp.spend_c && ...
       abs(tlsp.cnr*tlsp.spend_cnr + tlsp.crent*tlsp.spend_crent - tlsp.c*tlsp.spend_c) < 1e-9*tlsp.spend_c, ...
       'build_io_bridge IS7: tlsp_cnr / tlsp_crent do not rebuild tlsp_c spend-weighted');
fprintf('build_io_bridge IS7: consumption net product-tax content non-rent %.6f rent %.6f (blend %.6f; rent purchasers'' share %.6f)\\n', ...
        tlsp.cnr, tlsp.crent, tlsp.c, tlsp.spend_crent/tlsp.spend_c);
p3row = find_label_row(t5, 'P3');""")
ed(p, """% THE THREE-FRAME RECONCILIATION for consumption -- register 1.-6's owed s_c item, discharged.
% Emitted together""", """for kk = {'cnr', 'crent'}   % """ + T7 + """
    w(sprintf('tlsp_%s,%.6f,nominal_purchasers_price,NET-PRODUCT-TAX content per $ of PURCHASERS''-price %s (the consumption leg split at the rent line, ROW IS7): direct taxes on its products (Table 4) + chain taxes; spend-weighted the two rebuild tlsp_c (asserted)', kk{1}, tlsp.(kk{1}), kk{1}));
end
% THE THREE-FRAME RECONCILIATION for consumption -- register 1.-6's owed s_c item, discharged.
% Emitted together""")

# ------------------------------------------------------------------ IS7: tls_weights.m
p = 'auspac/tls_weights.m'
ed(p, "%   c   household consumption                 AU_HH_COR\n",
      "%   cnr non-rent household consumption        AU_HH_COR - AU_C_RENT_K   (" + T7 + ")\n"
      "%   crent rent (actual + imputed)             AU_C_RENT_K               [superseded 2026-11-06, ROW IS7] c on AU_HH_COR, one blended rate\n")
ed(p, "map = {'c', 'tlsp_c'; 'ibx', 'tlsp_ibx';", "map = {'cnr', 'tlsp_cnr'; 'crent', 'tlsp_crent'; 'ibx', 'tlsp_ibx';")

# ------------------------------------------------------------------ IS7: build_sector_layer.m (parameters, histories, print)
p = 'auspac/data/build_sector_layer.m'
ed(p, "TP = {'au_tlsp_c', tw.c; 'au_tlsp_ibx', tw.ibx;", "TP = {'au_tlsp_cnr', tw.cnr; 'au_tlsp_crent', tw.crent; 'au_tlsp_ibx', tw.ibx;   % " + T7 + "\n     ")
ed(p, "dem = tw.c*g('AU_HH_COR') + tw.ibx*g('AU_IB')",
      "crs = crk ./ g('AU_HH_COR');   % " + T7 + ": the rent share of consumption (real), also used for the nominal leg\n"
      "dem = tw.cnr*(g('AU_HH_COR') - crk) + tw.crent*crk + tw.ibx*g('AU_IB')")
ed(p, "tlsn = xr .* (tw.c*EN(:, 1) + tw.ibx*EN(:, 2)", "tlsn = xr .* ((tw.cnr*(1 - crs) + tw.crent*crs).*EN(:, 1) + tw.ibx*EN(:, 2)")
ed(p, "(tax ratio AU_XR_TLS %.4f; IO weights c %.4f ibx", "(tax ratio AU_XR_TLS %.4f; IO weights cnr %.4f crent %.4f ibx")
ed(p, "100*tls(iT)/ygdp(iT), xr(iT), tw.c, tw.ibx,", "100*tls(iT)/ygdp(iT), xr(iT), tw.cnr, tw.crent, tw.ibx,")

# ------------------------------------------------------------------ IS7: the identities model.inc (both laws)
p = 'auspac/simulation/identities/model.inc'
ed(p, "AU_TLS = AU_XR_TLS*(au_tlsp_c*AU_HH_COR + au_tlsp_ibx*AU_IB",
      "AU_TLS = AU_XR_TLS*(au_tlsp_cnr*(AU_HH_COR - AU_C_RENT_K) + au_tlsp_crent*AU_C_RENT_K + au_tlsp_ibx*AU_IB")
ed(p, "AU_TLS_N = AU_XR_TLS*(au_tlsp_c*AU_EN_C + au_tlsp_ibx*AU_EN_IB",
      "AU_TLS_N = AU_XR_TLS*((au_tlsp_cnr + (au_tlsp_crent - au_tlsp_cnr)*AU_C_RENT_K/AU_HH_COR)*AU_EN_C + au_tlsp_ibx*AU_EN_IB")
ed(p, "// NOMINAL taxes less subsidies, the same weights on nominal expenditure",
      "// NOMINAL taxes less subsidies, the same weights on nominal expenditure (ROW IS7: nominal consumption split by the REAL rent share, AUSPAC carries no nominal rent)")

# ------------------------------------------------------------------ IS7: pilot_gate WALL 13
p = 'auspac/gates/pilot_gate.m'
ed(p, "f13 = {'c','ibx','ih','gc','gi','x','inv'};", "f13 = {'cnr','crent','ibx','ih','gc','gi','x','inv'};")   # ROW IS7 (the line continues with ok13 = true; no trailing comment)
ed(p, "WALL 13 the seven purchasers''-price tax contents", "WALL 13 the eight purchasers''-price tax contents")

# ------------------------------------------------------------------ IS7: Check IOA
p = 'auspac/aux/check_io_account.py'
ed(p, "tl = dict(cnr=p['au_tlsp_c'], crent=p['au_tlsp_c'],", "tl = dict(cnr=p['au_tlsp_cnr'], crent=p['au_tlsp_crent'],   # ROW IS7 (review M4): the rent line's own rate\n              ")

# ------------------------------------------------------------------ IS7: nmk_io_contents.m (the basis factor of the two consumption legs)
p = 'auspac/nmk_io_contents.m'
ed(p, "         'tlsp_c','tlsp_ibx',", "         'tlsp_cnr','tlsp_crent','tlsp_ibx',")
ed(p, "n.cnr   = v('n_cnr')   * B(v('tlsp_c'),   v('tax_cnr'));\nn.crent = rent('n')    * B(v('tlsp_c'),   rent('tax'));",
      "n.cnr   = v('n_cnr')   * B(v('tlsp_cnr'),   v('tax_cnr'));     % ROW IS7: each leg's own purchasers'-price tax content\nn.crent = rent('n')    * B(v('tlsp_crent'), rent('tax'));")
ed(p, "% The rent leg uses the consumption tlsp (the model's AU_TLS has one consumption rate; M4 of the 2026-11-06 review, disclosed).",
      "% The rent and non-rent legs use their own tlsp since ROW IS7 (review M4). [superseded 2026-11-06, ROW IS7] both used the blended tlsp_c.")

new = {}
for path, edits in E.items():
    t = open(os.path.join(root, path)).read()
    for old, nw in edits:
        c = t.count(old); assert c == 1, '%s: anchor found %d times: %r' % (path, c, old[:90]); t = t.replace(old, nw)
    new[path] = t
for path, t in new.items():
    open(os.path.join(root, path), 'w').write(t); print('apply_ISB1: %-45s %2d edits' % (path, len(E[path])))
print('apply_ISB1: DONE')

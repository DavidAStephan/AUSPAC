#!/usr/bin/env python3
"""apply_DB2_2.py -- ROW DB2.2 (register §1.-76x): native-versus-anchor tests PRINTED per block (a reporting change; no value moves). For every
ported or calibrated behavioural coefficient a block can estimate, the block report gains an `ANCHOR TEST` line: native estimate, s.e.,
t AGAINST the ported/calibrated value, sample (auspac/anchor_test.m); where the block has no estimator it prints NOT ESTIMABLE HERE and why
(auspac/anchor_not_estimable.m). The lines carry no '=' (Check V reads none of them). Blocks: business_inv, dwelling, employment, mining,
prices (NLS natives: the t against zero is read from oo_.pac.<model>.student right after the native fit), fiscal (OLS: s.e. computed from the
regression), imports, policy, wages (OLS t's already in the block), consumption and exports (NOT ESTIMABLE HERE). Anchors asserted once;
sentinel 'ROW DB2.2'. Usage: apply_DB2_2.py [--root <auspac dir>] [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
def edit(block, reps):
    p = os.path.join(root, 'blocks', block + '.m'); s = open(p).read(); assert 'ROW DB2.2' not in s, f'sentinel in {block}'
    for a, b in reps:
        assert s.count(a) == 1, f'anchor in {block}: {a[:70]!r} x{s.count(a)}'
        s = s.replace(a, a + b)
    if not dry: open(p, 'w').write(s)
    return len(reps)
n = 0
def cap(model, var):   # capture the native t's right after the native NLS
    return f"global oo_; nat_T_{var} = oo_.pac.{model}.student; nat_N_{var} = oo_.pac.{model}.parnames;   % ROW DB2.2: the native fit's t (vs zero), for the anchor tests in the report\n"
def tst(var, name, native, anchor, rng):
    return f"anchor_test(fid, '{name}', {native}, nat_T_{var}(strcmp(nat_N_{var}, '{name}')), {anchor}, numel({rng}), sprintf('%s..%s', char({rng}(1)), char({rng}(end))), 'NLS native fit');   % ROW DB2.2\n"
n += edit('business_inv', [
 ("nat_ec_b = pval('au_ecm_pac_binv'); nat_L1_b = pval('au_ib_nm_pac_L1'); nat_yg_b = pval('au_binv_ygap');\n", cap('pac_binv', 'b')),
 ("fprintf(fid, '  au_binv_ygap    native %+.10f   ported %+.10f\\n', nat_yg_b, pval('au_binv_ygap'));\n",
  tst('b', 'au_ecm_pac_binv', 'nat_ec_b', "pval('au_ecm_pac_binv')", 'rangePAC') + tst('b', 'au_ib_nm_pac_L1', 'nat_L1_b', "pval('au_ib_nm_pac_L1')", 'rangePAC') + tst('b', 'au_binv_ygap', 'nat_yg_b', "pval('au_binv_ygap')", 'rangePAC'))])
n += edit('dwelling', [
 ("nat_ec_ih = pval('au_ecm_pac_ih'); nat_L1_ih = pval('au_ih_pac_L1'); nat_dy_ih = pval('au_ih_dy');\n", cap('pac_ih', 'h')),
 ("fprintf(fid, '  au_ih_dy      native %+.10f   retired 0\\n', nat_dy_ih);\n",
  tst('h', 'au_ecm_pac_ih', 'nat_ec_ih', "pval('au_ecm_pac_ih')", 'rangePAC') + tst('h', 'au_ih_pac_L1', 'nat_L1_ih', "pval('au_ih_pac_L1')", 'rangePAC') + tst('h', 'au_ih_dy', 'nat_dy_ih', "pval('au_ih_dy')", 'rangePAC'))])
n += edit('employment', [
 ("nat_ec_n = pval('au_ecm_pac_n'); nat_L1_n = pval('au_n_pac_L1'); nat_dy_n = pval('au_n_dy');\n", cap('pac_n', 'n')),
 ("fprintf(fid, '  au_n_dy       native %+.10f   live %+.10f\\n', nat_dy_n, pval('au_n_dy'));\n",
  tst('n', 'au_ecm_pac_n', 'nat_ec_n', "pval('au_ecm_pac_n')", 'rangePAC') + tst('n', 'au_n_pac_L1', 'nat_L1_n', "pval('au_n_pac_L1')", 'rangePAC') + tst('n', 'au_n_dy', 'nat_dy_n', "pval('au_n_dy')", 'rangePAC'))])
n += edit('mining', [
 ("nat_ec_m = pval('au_ecm_pac_mining'); nat_L1_m = pval('au_ib_m_pac_L1'); nat_pc_m = pval('au_ib_m_pcom_sr');\n", cap('pac_mining', 'm')),
 ("fprintf(fid, '  au_ib_m_pcom_sr   native %+.10f   ported %+.10f\\n', nat_pc_m, pval('au_ib_m_pcom_sr'));\n",
  tst('m', 'au_ecm_pac_mining', 'nat_ec_m', "pval('au_ecm_pac_mining')", 'rangePAC') + tst('m', 'au_ib_m_pac_L1', 'nat_L1_m', "pval('au_ib_m_pac_L1')", 'rangePAC') + tst('m', 'au_ib_m_pcom_sr', 'nat_pc_m', "pval('au_ib_m_pcom_sr')", 'rangePAC'))])
n += edit('prices', [
 ("nat_ulc_sr = pval('au_pq_ulc_sr');\n", cap('pac_pq', 'p')),
 ("fprintf(fid, '  au_pq_ulc_sr   native %+.10f   ported %+.10f\\n', nat_ulc_sr, pval('au_pq_ulc_sr'));\n",
  tst('p', 'au_ecm_pac_pq', 'nat_ec_pq', "pval('au_ecm_pac_pq')", 'rangePAC') + tst('p', 'au_pq_pac_L1', 'nat_L1_pq', "pval('au_pq_pac_L1')", 'rangePAC') + tst('p', 'au_pq_ulc_sr', 'nat_ulc_sr', "pval('au_pq_ulc_sr')", 'rangePAC'))])
n += edit('fiscal', [
 ("nat_L1_g = bnat(1); nat_ec_g = bnat(2);\n",
  "eG = yv(kp) - Xv(kp,:)*bnat; seG = sqrt(diag(((eG'*eG)/(sum(kp) - 2))*inv(Xv(kp,:)'*Xv(kp,:)))); nat_T_g = bnat ./ seG;   % ROW DB2.2: classical s.e. of the native OLS\n"),
 ("fprintf(fid, '    au_g_pac_L1 native %+.6f ported %+.6f\\n', nat_L1_g, pval('au_g_pac_L1'));\n",
  "anchor_test(fid, 'au_ecm_pac_g', nat_ec_g, nat_T_g(2), pval('au_ecm_pac_g'), sum(kp), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS in the equation''s form');   % ROW DB2.2\n"
  "anchor_test(fid, 'au_g_pac_L1', nat_L1_g, nat_T_g(1), pval('au_g_pac_L1'), sum(kp), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS in the equation''s form');   % ROW DB2.2\n")])
n += edit('imports', [
 ("fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ecm_pac_m', pval('au_ecm_pac_m'), mTag{1});   % ROW E1-m (register 1.-603)\n",
  "anchor_test(fid, 'au_ecm_pac_m', bE(1), tE(1), pprod('b0_m_ne'), numel(yE), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'joint OLS in the equation''s form; anchor = production b0_m_ne');   % ROW DB2.2\n"
  "anchor_test(fid, 'au_m_pac_L1', bE(2), tE(2), pprod('b1_m_ne'), numel(yE), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'joint OLS; anchor = production b1_m_ne');   % ROW DB2.2\n")])
n += edit('policy', [
 ("u_fix = port.au_taylor_u_r;\n", "anc_pol = port;   % ROW DB2.2: the ported rule coefficients BEFORE any R89 adoption, the anchors of the tests below\n"),
 ("fprintf(fid, 'CONDITIONAL OLS (ROW E1-pol) -- u-weight held at %.6f: rho %+.6f (t %.2f), pi_r %+.6f (t %.2f), T %d\\n\\n', u_fix, bc(1), tc(1), bc(2), tc(2), numel(yc));\n",
  "anchor_test(fid, 'au_taylor_rho', nat_rho, nat_rho/se_of('au_taylor_rho'), anc_pol.au_taylor_rho, numel(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS (dyn_ols); anchor = production lambda_i');   % ROW DB2.2\n"
  "anchor_test(fid, 'au_taylor_pi_r', nat_pi_r, nat_pi_r/se_of('au_taylor_pi_r'), anc_pol.au_taylor_pi_r, numel(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS; anchor = (1-lambda_i)*alpha_i_live');   % ROW DB2.2\n"
  "anchor_test(fid, 'au_taylor_u_r', nat_u_r, nat_u_r/se_of('au_taylor_u_r'), anc_pol.au_taylor_u_r, numel(rangeOLS), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'native OLS; anchor = the ported unemployment weight');   % ROW DB2.2\n")])
n += edit('wages', [
 ("fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_w_pac_L1', pval('au_w_pac_L1'), wTag);   % ROW E1-w (register 1.-605)\n",
  "anchor_test(fid, 'au_w_pac_L1', bW, tW, lambda_w, numel(yW), sprintf('%s..%s', char(rangeOLS(1)), char(rangeOLS(end))), 'OLS under dynamic homogeneity; anchor = production lambda_w');   % ROW DB2.2\n")])
n += edit('consumption', [
 ("fprintf(fid, '  au_hh_cor_pac_L1         archived %+.10f\\n', native.au_hh_cor_pac_L1);\n",
  "anchor_not_estimable(fid, 'au_ecm_pac_consumption', pval('au_ecm_pac_consumption'), 'this block has no pac.estimate.nls call (the host speeds are fully ported, rule P55); restoring an NLS run would be a behaviour change, not a report');   % ROW DB2.2\n"
  "anchor_not_estimable(fid, 'au_hh_cor_pac_L1', pval('au_hh_cor_pac_L1'), 'same: no native estimator in this block');   % ROW DB2.2\n")])
n += edit('exports', [
 ("fprintf(fid, '  %-24s = %+.10f   <- b0_x  (EC speed on the log gap; the old NLS estimate was 0.0476)\\n', 'au_ecm_pac_x', pval('au_ecm_pac_x'));\n",
  "anchor_not_estimable(fid, 'au_ecm_pac_x', pval('au_ecm_pac_x'), 'the non-resource host has no NLS call since ROW IG3 (its last native NLS, 0.0476, is history); the RESOURCE host''s two speeds are ESTIMATED below with their t');   % ROW DB2.2\n")])
print(f'apply_DB2_2: {"DRY RUN -- " if dry else ""}{n} edits across 11 blocks; root {root}')

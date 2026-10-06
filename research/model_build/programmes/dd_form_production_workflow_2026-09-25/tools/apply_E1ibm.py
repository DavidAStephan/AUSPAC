#!/usr/bin/env python3
"""apply_E1ibm.py -- ROW E1-ibm (register 1.-602): R89 on the mining-investment host. The commodity-price leg (native t 0.33) is unidentified
and keeps production's b3_ibm; the EC speed and the lag are RE-ESTIMATED by pac.estimate.nls CONDITIONAL on it, each adopted iff |t| >= 1.96.
Usage: python3 apply_E1ibm.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-ibm (register 1.-602)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1ibm: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1ibm: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1ibm: edited {rel} ({len(pairs)} anchors)')
COND = """% ---- """ + SENT + """: R89. The commodity leg is unidentified -> production's; EC speed and lag re-estimated CONDITIONAL on it.
global oo_
set_param_value('au_ib_m_pcom_sr', pprod('b3_ibm'));
eparams_mc = rmfield(eparams_m, {'au_ib_m_pcom_sr'});
pac.update.expectation('pac_mining');
pac.estimate.nls('AU_MINING_PAC', eparams_mc, dbase, rangePAC, 'annealing');
pn_m = oo_.pac.pac_mining.parnames; pb_m = oo_.pac.pac_mining.estimator; pt_m = oo_.pac.pac_mining.student;
cEm = pb_m(strcmp(pn_m, 'au_ecm_pac_mining')); tEm = pt_m(strcmp(pn_m, 'au_ecm_pac_mining'));
cLm = pb_m(strcmp(pn_m, 'au_ib_m_pac_L1'));    tLm = pt_m(strcmp(pn_m, 'au_ib_m_pac_L1'));
assert(isscalar(cEm) && isscalar(cLm) && isfinite(tEm) && isfinite(tLm), 'mining ROW E1-ibm: the conditional NLS did not return both legs');
Em_live = pprod('b0_ibm'); Em_tag = sprintf('b0_ibm, ported (ROW E1-ibm: conditional NLS %+.4f, t %.2f < 1.96)', cEm, tEm);
if abs(tEm) >= 1.96, Em_live = cEm; Em_tag = sprintf('ESTIMATED (ROW E1-ibm, R89: NLS conditional on the fixed commodity leg, t %.2f)', tEm); end
Lm_live = pprod('b1_ibm'); Lm_tag = sprintf('b1_ibm, ported (ROW E1-ibm: conditional NLS %+.4f, t %.2f < 1.96)', cLm, tLm);
if abs(tLm) >= 1.96, Lm_live = cLm; Lm_tag = sprintf('ESTIMATED (ROW E1-ibm, R89: NLS conditional on the fixed commodity leg, t %.2f)', tLm); end
"""
edit('blocks/mining.m', [
    ("set_param_value('au_ecm_pac_mining', pprod('b0_ibm'));\nset_param_value('au_ib_m_pac_L1',    pprod('b1_ibm'));",
     COND + "set_param_value('au_ecm_pac_mining', Em_live);   % " + SENT + "\nset_param_value('au_ib_m_pac_L1',    Lm_live);", 1, 'port + conditional NLS'),
    ("abs(pval('au_ecm_pac_mining') - pprod('b0_ibm')) < 1e-12 && abs(pval('au_ib_m_pac_L1') - pprod('b1_ibm')) < 1e-12",
     "abs(pval('au_ecm_pac_mining') - Em_live) < 1e-12 && abs(pval('au_ib_m_pac_L1') - Lm_live) < 1e-12", 1, 'port_ok'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b0_ibm\\n', 'au_ecm_pac_mining', pval('au_ecm_pac_mining'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ecm_pac_mining', pval('au_ecm_pac_mining'), Em_tag);   % " + SENT, 1, 'EC line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b1_ibm\\n', 'au_ib_m_pac_L1', pval('au_ib_m_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ib_m_pac_L1', pval('au_ib_m_pac_L1'), Lm_tag);   % " + SENT, 1, 'L1 line'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; EC and lag per ROW E1-ibm) : %s\\n', string(port_ok));\n"
     "fprintf(fid, 'CONDITIONAL NLS (ROW E1-ibm) -- commodity leg %.4f held: EC %+.6f (t %.2f), lag %+.6f (t %.2f)\\n', pprod('b3_ibm'), cEm, tEm, cLm, tLm);", 1, 'report'),
    ("ported %+.10f   ratio %.2fx\\n', nat_ec_m, pval('au_ecm_pac_mining')", "live %+.10f   ratio %.2fx\\n', nat_ec_m, pval('au_ecm_pac_mining')", 1, 'cmp EC label'),
    ("fprintf(fid, '  au_ib_m_pac_L1    native %+.10f   ported %+.10f\\n', nat_L1_m", "fprintf(fid, '  au_ib_m_pac_L1    native %+.10f   live %+.10f\\n', nat_L1_m", 1, 'cmp L1 label'),
])
print('apply_E1ibm: done')

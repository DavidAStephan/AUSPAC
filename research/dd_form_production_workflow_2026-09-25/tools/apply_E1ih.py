#!/usr/bin/env python3
"""apply_E1ih.py -- ROW E1-ih (register 1.-601): R89 on the dwelling host. EC speed (native t 1.41) and the GDP-growth leg (t 1.39) are
unidentified and keep their imposed values (b0_ih; 0); the lag is RE-ESTIMATED CONDITIONAL on them and adopted iff |t| >= 1.96.
Usage: python3 apply_E1ih.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-ih (register 1.-601)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1ih: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1ih: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1ih: edited {rel} ({len(pairs)} anchors)')
COND = """% ---- """ + SENT + """: R89. EC speed and dy unidentified -> imposed (b0_ih, 0); the lag re-estimated CONDITIONAL on them.
global oo_
set_param_value('au_ecm_pac_ih', pprod('b0_ih')); set_param_value('au_ih_dy', 0);
eparams_hc = rmfield(eparams_h, {'au_ecm_pac_ih', 'au_ih_dy'});
pac.update.expectation('pac_ih');
pac.estimate.nls('AU_DWL_PAC', eparams_hc, dbase, rangePAC, 'annealing');
cL1h = oo_.pac.pac_ih.estimator(strcmp(oo_.pac.pac_ih.parnames, 'au_ih_pac_L1')); tL1h = oo_.pac.pac_ih.student(strcmp(oo_.pac.pac_ih.parnames, 'au_ih_pac_L1'));
assert(isscalar(cL1h) && isfinite(tL1h), 'dwelling ROW E1-ih: the conditional NLS did not return the lag');
L1h_live = pprod('b1_ih'); L1h_tag = sprintf('b1_ih, ported (ROW E1-ih: conditional NLS %+.4f, t %.2f < 1.96; b2_ih = 0 asserted)', cL1h, tL1h);
if abs(tL1h) >= 1.96, L1h_live = cL1h; L1h_tag = sprintf('ESTIMATED (ROW E1-ih, R89: NLS conditional on the fixed EC speed and dy, t %.2f; b2_ih = 0 asserted)', tL1h); end
"""
edit('blocks/dwelling.m', [
    ("set_param_value('au_ecm_pac_ih', pprod('b0_ih'));\nset_param_value('au_ih_pac_L1',  pprod('b1_ih'));\nset_param_value('au_ih_dy',      0);",
     COND + "set_param_value('au_ecm_pac_ih', pprod('b0_ih'));\nset_param_value('au_ih_pac_L1',  L1h_live);   % " + SENT + "\nset_param_value('au_ih_dy',      0);", 1, 'port + conditional NLS'),
    ("abs(pval('au_ih_pac_L1') - pprod('b1_ih')) < 1e-12", "abs(pval('au_ih_pac_L1') - L1h_live) < 1e-12", 1, 'port_ok'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b1_ih (b2_ih = 0 asserted)\\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_ih_pac_L1', pval('au_ih_pac_L1'), L1h_tag);   % " + SENT, 1, 'L1 line'),
    ("fprintf(fid, '  au_ih_pac_L1  native %+.10f   ported %+.10f\\n', nat_L1_ih, pval('au_ih_pac_L1'));",
     "fprintf(fid, '  au_ih_pac_L1  native %+.10f   live %+.10f\\n', nat_L1_ih, pval('au_ih_pac_L1'));\n"
     "fprintf(fid, 'CONDITIONAL NLS (ROW E1-ih) -- EC %.4f and dy 0 held: au_ih_pac_L1 %+.6f (t %.2f)\\n', pprod('b0_ih'), cL1h, tL1h);", 1, 'comparator'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-ih) : %s\\n', string(port_ok));", 1, 'port label'),
])
print('apply_E1ih: done')

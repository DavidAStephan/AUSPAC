#!/usr/bin/env python3
"""apply_E1pq.py -- ROW E1-pq (register 1.-600): R89 on the price host. EC speed (native t 0.45) and ULC leg (t -1.03) are unidentified and
keep production's values; the host's lag is RE-ESTIMATED by pac.estimate.nls CONDITIONAL on them and adopted iff |t| >= 1.96.
Usage: python3 apply_E1pq.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-pq (register 1.-600)'
def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1pq: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1pq: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1pq: edited {rel} ({len(pairs)} anchors)')
COND = """
% ---- """ + SENT + """: R89. EC speed and ULC leg unidentified -> production's; the lag re-estimated CONDITIONAL on them.
global oo_
set_param_value('au_ecm_pac_pq', port_host.au_ecm_pac_pq); set_param_value('au_pq_ulc_sr', port_host.au_pq_ulc_sr);
eparams_pc = rmfield(eparams_p, {'au_ecm_pac_pq', 'au_pq_ulc_sr'});
pac.update.expectation('pac_pq');
pac.estimate.nls('AU_PRICE_PAC', eparams_pc, dbase, rangePAC, 'annealing');
cL1p = oo_.pac.pac_pq.estimator(strcmp(oo_.pac.pac_pq.parnames, 'au_pq_pac_L1')); tL1p = oo_.pac.pac_pq.student(strcmp(oo_.pac.pac_pq.parnames, 'au_pq_pac_L1'));
assert(isscalar(cL1p) && isfinite(tL1p), 'prices ROW E1-pq: the conditional NLS did not return the lag');
L1p_tag = sprintf('b1_pQ, ported (ROW E1-pq: conditional NLS %+.4f, t %.2f < 1.96)', cL1p, tL1p);
if abs(tL1p) >= 1.96, port_host.au_pq_pac_L1 = cL1p; L1p_tag = sprintf('ESTIMATED (ROW E1-pq, R89: NLS conditional on the fixed EC and ULC legs, t %.2f)', tL1p); end
"""
edit('blocks/prices.m', [
    ("nat_ulc_sr = pval('au_pq_ulc_sr');\n", "nat_ulc_sr = pval('au_pq_ulc_sr');\n" + COND, 1, 'conditional NLS'),
    ("       && abs(pval('au_pq_pac_L1')  - pprod('b1_pQ'))        < 1e-12 ...", "       && abs(pval('au_pq_pac_L1')  - port_host.au_pq_pac_L1) < 1e-12 ...   % " + SENT, 1, 'port_ok'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b1_pQ        (1:1, lagged own inflation)\\n', ...\n        'au_pq_pac_L1', pval('au_pq_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', ...   % " + SENT + "\n        'au_pq_pac_L1', pval('au_pq_pac_L1'), L1p_tag);", 1, 'L1 line'),
    ("fprintf(fid, '  au_pq_pac_L1   native %+.10f   ported %+.10f\\n', nat_L1_pq, pval('au_pq_pac_L1'));",
     "fprintf(fid, '  au_pq_pac_L1   native %+.10f   live %+.10f\\n', nat_L1_pq, pval('au_pq_pac_L1'));\n"
     "fprintf(fid, 'CONDITIONAL NLS (ROW E1-pq) -- EC %.4f and ULC %.4f held: au_pq_pac_L1 %+.6f (t %.2f)\\n', port_host.au_ecm_pac_pq, port_host.au_pq_ulc_sr, cL1p, tL1p);", 1, 'comparator'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_ok));\nfprintf(fid, 'THE LIVE HOST.",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; the lag per ROW E1-pq) : %s\\n', string(port_ok));\nfprintf(fid, 'THE LIVE HOST.", 1, 'port label'),
])
print('apply_E1pq: done')

#!/usr/bin/env python3
"""apply_L1.py -- ROW L1 (register 1.-588): R89 on the employment host. au_ecm_pac_n stays production's b0_n (native t 1.85, not
significant); au_n_pac_L1 and au_n_dy are RE-ESTIMATED by a second pac.estimate.nls CONDITIONAL on that EC speed and each is adopted
iff |t| >= 1.96 (else b1_n / 0). The unconstrained fit stays the comparator. Edits dd_twin/blocks/employment.m (+ a comment in .mod).
Usage: python3 apply_L1.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW L1 (register 1.-588)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_L1: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_L1: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_L1: edited {rel} ({len(pairs)} anchors)')


COND = """
% ---- """ + SENT + """: R89 (R-CUT lifted for the dd-form model). The EC speed stays production's b0_n -- its native estimate is
% not significant at 5 % -- and the host's lag and GDP-growth legs are RE-ESTIMATED CONDITIONAL on it (the unconstrained pair was
% fitted jointly with a 0.055 EC speed and is not coherent with b0_n). Each is adopted iff |t| >= 1.96, else its imposed value.
global oo_
set_param_value('au_ecm_pac_n', pprod('b0_n'));
eparams_c = rmfield(eparams_n, 'au_ecm_pac_n');
pac.update.expectation('pac_n');
pac.estimate.nls('AU_EMP_PAC', eparams_c, dbase, rangePAC, 'annealing');
cnd_nm = oo_.pac.pac_n.parnames; cnd_b = oo_.pac.pac_n.estimator; cnd_t = oo_.pac.pac_n.student;
cL1 = cnd_b(strcmp(cnd_nm, 'au_n_pac_L1')); tL1 = cnd_t(strcmp(cnd_nm, 'au_n_pac_L1'));
cdy = cnd_b(strcmp(cnd_nm, 'au_n_dy'));     tdy = cnd_t(strcmp(cnd_nm, 'au_n_dy'));
assert(isscalar(cL1) && isscalar(cdy) && isfinite(tL1) && isfinite(tdy), 'employment ROW L1: the conditional NLS did not return both legs');
L1_live = pprod('b1_n'); L1_tag = sprintf('b1_n, ported (ROW L1: conditional NLS %+.4f, t %.2f < 1.96)', cL1, tL1);
if abs(tL1) >= 1.96, L1_live = cL1; L1_tag = sprintf('ESTIMATED (ROW L1, R89: NLS conditional on the fixed EC speed, t %.2f)', tL1); end
dy_live = 0; dy_tag = sprintf('IMPOSED 0 (ROW L1: conditional NLS %+.4f, t %.2f < 1.96)', cdy, tdy);
if abs(tdy) >= 1.96, dy_live = cdy; dy_tag = sprintf('ESTIMATED (ROW L1, R89: NLS conditional on the fixed EC speed, t %.2f)', tdy); end
"""

edit('blocks/employment.m', [
    ("nat_ec_n = pval('au_ecm_pac_n'); nat_L1_n = pval('au_n_pac_L1'); nat_dy_n = pval('au_n_dy');\n",
     "nat_ec_n = pval('au_ecm_pac_n'); nat_L1_n = pval('au_n_pac_L1'); nat_dy_n = pval('au_n_dy');\n" + COND, 1, 'conditional NLS'),
    ("port_n_host = struct('au_ecm_pac_n', pprod('b0_n'), 'au_n_pac_L1', pprod('b1_n'), 'au_n_dy', 0);",
     "port_n_host = struct('au_ecm_pac_n', pprod('b0_n'), 'au_n_pac_L1', L1_live, 'au_n_dy', dy_live);   % " + SENT, 1, 'port struct'),
    ("abs(pval('au_n_pac_L1') - pprod('b1_n')) < 1e-12", "abs(pval('au_n_pac_L1') - L1_live) < 1e-12", 1, 'port_ok L1'),
    ("&& pval('au_n_dy') == 0 &&", "&& abs(pval('au_n_dy') - dy_live) < 1e-12 &&", 1, 'port_ok dy'),
    ("fprintf(fid, '  %-24s = %+.10f   <- b1_n\\n', 'au_n_pac_L1', pval('au_n_pac_L1'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_n_pac_L1', pval('au_n_pac_L1'), L1_tag);   % " + SENT, 1, 'L1 report line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- RETIRED: production has no GDP-growth host leg\\n', 'au_n_dy', pval('au_n_dy'));",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_n_dy', pval('au_n_dy'), dy_tag);   % " + SENT + " (the parity ground 'production has no GDP-growth leg' is retired)", 1, 'dy report line'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; L1 and dy per ROW L1) : %s\\n', string(port_ok));", 1, 'port label'),
    ("fprintf(fid, '  au_n_dy       native %+.10f   retired 0\\n', nat_dy_n);",
     "fprintf(fid, '  au_n_dy       native %+.10f   live %+.10f\\n', nat_dy_n, pval('au_n_dy'));\n"
     "fprintf(fid, 'CONDITIONAL NLS (ROW L1) -- the EC speed held at b0_n %.4f: au_n_pac_L1 %+.6f (t %.2f), au_n_dy %+.6f (t %.2f)\\n', pprod('b0_n'), cL1, tL1, cdy, tdy);", 1, 'comparator lines'),
])
edit('blocks/employment.mod', [
    ("// (nls holds them fixed). au_n_dy stays declared and is RETIRED at 0: production has no GDP-growth leg.",
     "// (nls holds them fixed). au_n_dy was RETIRED at 0 on a parity ground until " + SENT + ": now estimated (employment.m).", 1, 'mod comment'),
])
print('apply_L1: done')

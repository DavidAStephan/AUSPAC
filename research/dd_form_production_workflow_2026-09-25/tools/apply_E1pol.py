#!/usr/bin/env python3
"""apply_E1pol.py -- ROW E1-pol (register 1.-599): R89 on the policy block. The Taylor rule's u-gap weight is UNIDENTIFIED on the twin's
history (native t -1.02) and keeps its imposed value (production's -(1-lambda_i)*beta_u). The smoothing and the inflation weight are
RE-ESTIMATED by OLS CONDITIONAL on it, and each is adopted iff |t| >= 1.96 (else production's value). The native unconstrained OLS stays
the comparator. financial.m derives the 10-y EH weights from au_taylor_rho downstream, so the chain carries the move.
Usage: python3 apply_E1pol.py --root <dd_twin dir>"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parents[3] / 'dd_twin'
if '--root' in sys.argv: R = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]).resolve()
SENT = 'ROW E1-pol (register 1.-599)'


def edit(rel, pairs):
    p = R / rel; t = p.read_text()
    if SENT in t: sys.exit(f'apply_E1pol: {rel} already carries the sentinel')
    for old, new, n_exp, what in pairs:
        n = t.count(old)
        if n != n_exp: sys.exit(f'apply_E1pol: {rel}: anchor for {what} found {n} times, expected {n_exp}')
        t = t.replace(old, new)
    p.write_text(t); print(f'apply_E1pol: edited {rel} ({len(pairs)} anchors)')


COND = """
% ---- """ + SENT + """: R89. The u-gap weight is unidentified (native t ~ -1) and keeps its imposed value; rho and pi_r are
% re-estimated by OLS CONDITIONAL on it (classical s.e., dyn_ols's own convention) and each is adopted iff |t| >= 1.96.
u_fix = port.au_taylor_u_r;
yc = dbase.AU_I_GAP(rangeOLS).data - u_fix*dbase.AU_U_GAP(rangeOLS-1).data;
Xc = [dbase.AU_I_GAP(rangeOLS-1).data, dbase.AU_PI_GAP(rangeOLS-1).data];
kc = isfinite(yc) & all(isfinite(Xc), 2); yc = yc(kc); Xc = Xc(kc, :);
bc = Xc \\ yc; ecr = yc - Xc*bc; s2c = (ecr'*ecr)/(numel(yc) - 2); tc = bc ./ sqrt(diag(s2c*inv(Xc'*Xc)));
assert(numel(yc) > 40 && all(isfinite(tc)), 'policy ROW E1-pol: the conditional OLS did not return');
rho_tag = sprintf('lambda_i, ported (ROW E1-pol: conditional OLS %+.4f, t %.2f < 1.96)', bc(1), tc(1));
pir_tag = sprintf('(1-lambda_i)*alpha_i_live, ported (ROW E1-pol: conditional OLS %+.4f, t %.2f < 1.96)', bc(2), tc(2));
if abs(tc(1)) >= 1.96, port.au_taylor_rho = bc(1); rho_tag = sprintf('ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weight, t %.2f, T %d)', tc(1), numel(yc)); end
if abs(tc(2)) >= 1.96, port.au_taylor_pi_r = bc(2); pir_tag = sprintf('ESTIMATED (ROW E1-pol, R89: OLS conditional on the fixed u-weight, t %.2f, T %d)', tc(2), numel(yc)); end
"""

edit('blocks/policy.m', [
    ("nat_beta  = -nat_u_r / (1 - nat_rho);   % sign flipped so it is comparable with beta_u > 0\n",
     "nat_beta  = -nat_u_r / (1 - nat_rho);   % sign flipped so it is comparable with beta_u > 0\n" + COND, 1, 'conditional OLS'),
    ("port_ok = abs(rho  - lambda_i) < 1e-12 ...\n       && abs(pi_r - (1 - lambda_i)*alpha_i_live) < 1e-12 ...\n       && abs(u_r  + (1 - lambda_i)*beta_u) < 1e-12;",
     "port_ok = abs(rho  - port.au_taylor_rho) < 1e-12 ...   % " + SENT + ": the live values must equal the port struct (rho, pi_r per the R89 rule)\n"
     "       && abs(pi_r - port.au_taylor_pi_r) < 1e-12 ...\n       && abs(u_r  - port.au_taylor_u_r) < 1e-12;", 1, 'port_ok'),
    ("fprintf(fid, '  %-24s = %+.10f   <- lambda_i\\n',                       'au_taylor_rho',  rho);\n",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_taylor_rho', rho, rho_tag);   % " + SENT + "\n", 1, 'rho line'),
    ("fprintf(fid, '  %-24s = %+.10f   <- (1-lambda_i)*alpha_i_live\\n',      'au_taylor_pi_r', pi_r);\n",
     "fprintf(fid, '  %-24s = %+.10f   <- %s\\n', 'au_taylor_pi_r', pi_r, pir_tag);   % " + SENT + "\n", 1, 'pi_r line'),
    ("fprintf(fid, '  PORT LANDED (live values equal production''s to 1e-12) : %s\\n\\n', string(port_ok));",
     "fprintf(fid, '  PORT LANDED (live values equal the port struct to 1e-12; rho and pi_r per ROW E1-pol) : %s\\n', string(port_ok));\n"
     "fprintf(fid, 'CONDITIONAL OLS (ROW E1-pol) -- u-weight held at %.6f: rho %+.6f (t %.2f), pi_r %+.6f (t %.2f), T %d\\n\\n', u_fix, bc(1), tc(1), bc(2), tc(2), numel(yc));", 1, 'report'),
])
print('apply_E1pol: done')

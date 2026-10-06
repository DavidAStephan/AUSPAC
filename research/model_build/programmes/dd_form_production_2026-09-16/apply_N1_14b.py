#!/usr/bin/env python3
"""ROW N1.14b (2026-09-21, PRINCIPAL: "i like the model CES consistent number"; register 1.-501).
The real-wage leg of the employment target carries the model's OWN technology: long-run elasticity -au_ces_sigma, i.e.
    au_n_rw = -au_ces_sigma*(1 - au_n_hat_rho)      -- a PARAMETER EXPRESSION in the .mod, DERIVED, never typed,
so it moves with au_ces_sigma and with the target's own smoothing. DD_TWIN_NLEG defaults to 'ygap_rw'; 'ygap' rebuilds N1.13 (control).
MCE inherits the SAME value: with a ygap_rw base build_joint_mce neither declares nor assigns au_n_rw (N1.14), so all three regimes
carry one coefficient (before this row MCE read production's a_n_rw = -0.0159, elasticity -0.06).
MEASURED in R0 before the build (1.-500): -0.54 stable; ECB-MC's -1 an UNDAMPED cycle. Applied AFTER apply_N1_14.py. Dry-run by default."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); E = []
p = os.path.join(R, 'dd_twin/model/apply_live_n_target.m')
E.append((p, "if any(strcmp(legs, {'demand','ygap'}))\n    asg = sprintf(",
 """if strcmp(legs, 'ygap_rw')   % ROW N1.14b: the real-wage coefficient is the model's OWN CES elasticity, as a parameter EXPRESSION (DERIVED, never typed)
    assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_ces_sigma\\s*=', 'once')) && ~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_n_hat_rho\\s*=', 'once')), ...
           'apply_live_n_target ROW N1.14b: au_ces_sigma / au_n_hat_rho are not assigned by the aggregated model');
    asg = sprintf(['au_nlive = 1;   // ROW N1.12: 1 = the live legs of the employment target; 0 switches them off\\n' ...
                   'au_n_mkt_w = %.16g;   // share_n_nm - share_n_nmk - share_n_ag, READ: production''s n_hat drives the MARKET employment clone only\\n' ...
                   'au_n_rw = -au_ces_sigma*(1-au_n_hat_rho);   // ROW N1.14b: long-run elasticity of the target to the real wage = -au_ces_sigma (the model''s own technology), DERIVED\\n'], n_mkt_w);
end
if any(strcmp(legs, {'demand','ygap'}))
    asg = sprintf("""))
for f in ('build_joint.m', 'build_joint_pf.m'):
    q = os.path.join(R, 'dd_twin/model', f)
    E.append((q, "if isempty(nleg), nleg = 'ygap'; end   % ROW N1.13 (register 1.-493): DEFAULT 'ygap' = the LEVEL output gap AU_Y_GAP(-1); 'demand' = N1.12's raw accumulator (control)",
                 "if isempty(nleg), nleg = 'ygap_rw'; end   % ROW N1.14b (register 1.-501): DEFAULT 'ygap_rw' = the level output gap PLUS the real-wage leg at -au_ces_sigma; 'ygap' = N1.13, 'demand' = N1.12 (controls)"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:80])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))

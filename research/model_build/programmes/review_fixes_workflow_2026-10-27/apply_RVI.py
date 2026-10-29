#!/usr/bin/env python3
"""apply_RVI.py -- batch I (PREREG_RVI.md; the principal's ruling R375, register §1.-1070, 2026-10-29: "Gap at t, wage smoothed").
  R375  the LIVE cyclical hours target reads the output gap in the CURRENT quarter while its real-wage leg keeps the record's partial
        adjustment:  AU_L_HAT = rho*AU_L_HAT(-1) + au_nlive*au_n_mkt_w*(AU_Y_GAP - rho*AU_Y_GAP(-1) + au_n_rw*AU_RW_L(-1)) + pop + res,
        so AU_L_HAT - AU_Y_GAP follows the record's smoother on the real wage alone (long-run loadings 1 and -au_ces_sigma unchanged).
        One specification in every regime (the principal, §1.-1068). R374's immediate real-wage leg was killed at D3 (§1.-1069).
        MCE: the referenced form is (AU_Y_GAP - rho*AU_Y_GAP(-1) - X_AU_YGAPREF) + au_n_rw*(AU_RW_L(-1) - X_AU_RWREF); the marker
        au_l_ref_t = 2 tells pf_solve_auspac and condition_path_surprise to put the QUASI-DIFFERENCED reference ref_t - rho*ref_(t-1) in
        column t (no exogenous lead or lag); X_AU_RWREF keeps today's alignment. Without the marker both fill sites are byte-identical.
Usage: apply_RVI.py --root <...>/auspac [--dry]. Every anchor asserted exactly once; a sentinel refuses a second application."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVI: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}; REG = 'register §1.-1070'
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVI: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, new.replace('@REG@', REG))
A = 'model/apply_live_n_target.m'
assert "'gapt'" not in (root / A).read_text(encoding='utf-8'), 'apply_RVI: already applied'
rep(A, "assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'' or ''both''');",
       "assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw', 'gapt'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'', ''gapt'' or ''both''');")
rep(A, "elseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';",
       "elseif strcmp(legs, 'gapt')\n"
       "    % ⭐ R375 (@REG@, the principal): the output gap in the CURRENT quarter, the real-wage leg with the record's partial adjustment --\n"
       "    % AU_L_HAT - AU_Y_GAP = rho*(AU_L_HAT(-1) - AU_Y_GAP(-1)) + au_n_rw*AU_RW_L(-1); long run 1 and -au_ces_sigma as under ygap_rw.\n"
       "    % ygap_rw put the hours target 4-6 quarters behind the output gap (§1.-1068); R374's immediate real-wage leg was killed at D3 (§1.-1069).\n"
       "    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)+au_n_rw*AU_RW_L(-1))';\n"
       "elseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';")
rep(A, "if strcmp(legs, 'ygap_rw')   % ROW N1.14b", "if any(strcmp(legs, {'ygap_rw', 'gapt'}))   % R375: gapt carries the same derived real-wage loading   % ROW N1.14b")
for B in ('model/build_joint.m', 'model/build_joint_pf.m'):
    rep(B, "nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'ygap_rw'; end",
           "nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'gapt'; end   % ⭐ R375 (@REG@): DEFAULT 'gapt', the output gap at t with the real-wage leg smoothed (ygap_rw retired)\n%")
M = 'model/build_joint_mce.m'
rep(M, "    base_rw = contains(lines{hnh}, ancYR); base_y = ~base_rw && contains(lines{hnh}, ancY); base_live = base_rw || base_y || contains(lines{hnh}, ancNew);",
       "    % ⭐ R375 (@REG@): the 'gapt' base. Its referenced form subtracts ONE quasi-differenced output-gap reference (ref_t - rho*ref_(t-1),\n"
       "    % filled by pf_solve_auspac / condition_path_surprise under the marker au_l_ref_t = 2) and the real-wage reference at today's alignment.\n"
       "    ancGT = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)+au_n_rw*AU_RW_L(-1))';\n"
       "    mceform_gt = 'au_nlive*au_n_mkt_w*((AU_Y_GAP-au_l_hat_rho*AU_Y_GAP(-1)-X_AU_YGAPREF)+au_n_rw*(AU_RW_L(-1)-X_AU_RWREF))';\n"
       "    base_gt = contains(lines{hnh}, ancGT);\n"
       "    base_rw = ~base_gt && contains(lines{hnh}, ancYR); base_y = ~base_gt && ~base_rw && contains(lines{hnh}, ancY); base_live = base_gt || base_rw || base_y || contains(lines{hnh}, ancNew);")
rep(M, "    if base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform);",
       "    if base_gt, lines{hnh} = strrep(lines{hnh}, ancGT, mceform_gt); elseif base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform);")
rep(M, "        if ~base_rw, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end",
       "        if ~base_rw && ~base_gt, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end   % R375: a gapt base declares it")
rep(M, "        if base_rw      % ROW N1.14: the base assigns all three",
       "        if base_gt   % R375 (@REG@): the marker tells the fill sites to put the quasi-differenced output-gap reference in column t\n"
       "            txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_l_ref_t\\n')], 'once', 'lineanchors');\n"
       "            txt2 = regexprep(txt2, '^model;', ['au_l_ref_t = 2;   // R375: X_AU_YGAPREF carries ref_t - au_l_hat_rho*ref_(t-1) in column t (X_AU_RWREF unchanged)' newline 'model;'], 'once', 'lineanchors');\n"
       "        end\n"
       "        if base_rw || base_gt      % ROW N1.14: the base assigns all three   % R375: so does a gapt base")
S = 'model/pf_solve_auspac.m'
rep(S, "        idm0 = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); d0 = oo.endo_simul(idm0, a.mlP);\n        rl = [d0; a.uref(1:Tn-1,2)];",
       "        idm0 = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); d0 = oo.endo_simul(idm0, a.mlP);\n"
       "        ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); lrt = 0; if ~isempty(ilrt), lrt = M_.params(ilrt); end   % R375 (@REG@)\n"
       "        if lrt == 2   % the gapt target: column t = ref_t - rho*ref_(t-1), ref_0 = the launch value\n"
       "            rho_lh = M_.params(strcmp(M_.param_names, 'au_l_hat_rho')); rl = a.uref(1:Tn,2) - rho_lh*[d0; a.uref(1:Tn-1,2)];\n"
       "        else, rl = [d0; a.uref(1:Tn-1,2)]; end")
rep(S, "oo.exo_simul(:, idr) = a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl;",
       "oo.exo_simul(:, idr) = a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl;\n"
       "        if lrt == 2, oo.exo_simul(:, idr) = (1 - rho_lh)*a.uref(Tn,2); oo.exo_simul(1:a.mlP, idr) = (1 - rho_lh)*d0; oo.exo_simul(a.mlP+1:a.mlP+Tn, idr) = rl; end   % R375: settled columns quasi-differenced too")
Q = 'scenario/condition_path_surprise.m'
rep(Q, "refq = @(col, launch, q) (q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col);",
       "refq = @(col, launch, q) (q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col);\n"
       "ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); lrt = 0; if ~isempty(ilrt), lrt = M_.params(ilrt); end   % R375 (@REG@): the gapt target\n"
       "if lrt == 2   % its output-gap column is ref_q - rho*ref_(q-1) with ref at t (ref_q = the launch value for q <= 0); the real-wage column is unchanged\n"
       "    rho_lh = M_.params(strcmp(M_.param_names, 'au_l_hat_rho')); reft = @(launch, q) (q <= 0)*launch + (q > 0)*uref0(max(q, 1), 2);\n"
       "    refq = @(col, launch, q) (col == 2)*(reft(launch, q) - rho_lh*reft(launch, q - 1)) + (col ~= 2)*((q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col));\n"
       "end")
for k, v in E.items():
    if DRY: print('would write', k)
    else: (root / k).write_text(v, encoding='utf-8'); print('apply_RVI: wrote', k)

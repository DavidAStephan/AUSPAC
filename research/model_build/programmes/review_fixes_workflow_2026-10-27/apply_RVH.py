#!/usr/bin/env python3
"""apply_RVH.py -- batch H (PREREG_RVH.md; the principal's ruling R374, register §1.-1068, 2026-10-29: "Labour-demand target").
  R374  the LIVE cyclical hours target AU_L_HAT is the CES conditional labour demand in the CURRENT quarter,
            AU_L_HAT = au_nlive*au_n_mkt_w*(AU_Y_GAP - au_ces_sigma*AU_RW_L) + au_l_hat_pop/(1-au_l_hat_rho)*AU_DPOP_BAR(-1) + res_b_lhat,
        the long-run loadings of the retired smoother (au_l_hat_y/(1-rho) = 1 on the output gap, au_n_rw/(1-rho) = -au_ces_sigma on the real
        wage, N1.14b) without its partial adjustment (rho 0.743) or its extra lag. The belief companion's AU_L_HAT (employment.mod, an Okun
        map on AU_U_GAP, minted) is UNCHANGED, so the expectation pe_l_hat and the h-vector are unchanged. MCE: the referenced form reads the
        reference at t; the marker au_l_ref_t = 1 tells pf_solve_auspac and condition_path_surprise to fill column t with quarter t's reference
        (an exogenous lead, tried first in a clone, broke Dynare's auxiliary initialiser; evidence/rvh_quick/).
Usage: apply_RVH.py --root <...>/auspac [--dry]. Every anchor asserted exactly once; a sentinel refuses a second application."""
import sys, pathlib
root = pathlib.Path(sys.argv[sys.argv.index('--root') + 1]) if '--root' in sys.argv else None
assert root is not None and (root / 'model' / 'consumption_joint.mod').is_file(), 'apply_RVH: --root <...>/auspac is required'
DRY = '--dry' in sys.argv; E = {}; REG = 'register §1.-1068'
def txt(rel): return E.get(rel) or (root / rel).read_text(encoding='utf-8')
def rep(rel, old, new, n=1):
    s = txt(rel); c = s.count(old)
    assert c == n, 'apply_RVH: %s anchor found %dx (want %d): %r' % (rel, c, n, old[:100]); E[rel] = s.replace(old, new.replace('@REG@', REG))
A = 'model/apply_live_n_target.m'
assert "'ld'" not in (root / A).read_text(encoding='utf-8'), 'apply_RVH: already applied'
rep(A, "assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'' or ''both''');",
       "assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw', 'ld'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'', ''ld'' or ''both''');")
rep(A, "elseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';",
       "elseif strcmp(legs, 'ld')\n"
       "    % ⭐ R374 (@REG@, the principal): the CES CONDITIONAL LABOUR DEMAND in the current quarter, l* = y - sigma*(w - p - a): the long run of\n"
       "    % the retired ygap_rw smoother (unit loading on the output gap, -au_ces_sigma on the real wage, N1.14b) without its partial adjustment.\n"
       "    % The smoother put the hours target 4-6 quarters behind the output gap (employment flat for six quarters on a rate shock, §1.-1068).\n"
       "    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_ces_sigma*AU_RW_L)';\n"
       "elseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_l_hat_y*(1-au_theta_h)';")
rep(A, "txt = strrep(txt, anc, live);\n",
       "txt = strrep(txt, anc, live);\n"
       "if strcmp(legs, 'ld')   % R374: no partial adjustment in the LIVE law; the population leg at its long-run weight (the belief law keeps both)\n"
       "    nr = numel(strfind(txt, 'au_l_hat_rho*AU_L_HAT(-1)+')); np = numel(strfind(txt, 'au_l_hat_pop*AU_DPOP_BAR(-1)'));\n"
       "    assert(nr == 1 && np == 1, 'apply_live_n_target R374: the live hat law''s rho term %d / pop term %d (expected 1 / 1)', nr, np);\n"
       "    txt = strrep(txt, 'au_l_hat_rho*AU_L_HAT(-1)+', '');\n"
       "    txt = strrep(txt, 'au_l_hat_pop*AU_DPOP_BAR(-1)', 'au_l_hat_pop/(1-au_l_hat_rho)*AU_DPOP_BAR(-1)');\n"
       "    assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_ces_sigma\\s*=', 'once')), 'apply_live_n_target R374: au_ces_sigma is not assigned by the aggregated model');\n"
       "end\n")
rep(A, "if any(strcmp(legs, {'demand','ygap'})), pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n');",
       "if any(strcmp(legs, {'demand','ygap','ld'})), pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n');")
rep(A, "if any(strcmp(legs, {'ygap'}))   % ROW DH3 (R133)",
       "if strcmp(legs, 'ld')   % R374: au_n_rw is not read by the ld form (the real-wage loading is -au_ces_sigma itself), so it is neither declared nor assigned\n"
       "    asg = sprintf(['au_nlive = 1;   // R374: 1 = the live cyclical hours target (the CES conditional labour demand); 0 switches it off (pf_uref_auspac)\\n' ...\n"
       "                   'au_n_mkt_w = %.16g;   // ROW IG5: IMPOSED 1 -- the host IS market employment\\n'], n_mkt_w);\n"
       "end\n"
       "if any(strcmp(legs, {'ygap'}))   % ROW DH3 (R133)")
for B in ('model/build_joint.m', 'model/build_joint_pf.m'):
    rep(B, "nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'ygap_rw'; end",
           "nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'ld'; end   % ⭐ R374 (@REG@): DEFAULT 'ld', the CES conditional labour demand in the current quarter (ygap_rw retired)\n%")
M = 'model/build_joint_mce.m'
rep(M, "    base_rw = contains(lines{hnh}, ancYR); base_y = ~base_rw && contains(lines{hnh}, ancY); base_live = base_rw || base_y || contains(lines{hnh}, ancNew);",
       "    % ⭐ R374 (@REG@): the 'ld' base (the current-quarter conditional labour demand). Its referenced form reads the reference at t; au_l_ref_t = 1 (below) tells the fill sites:\n"
       "    % pf_solve_auspac and condition_path_surprise then put quarter t's reference in column t (an exogenous LEAD, tried first, broke Dynare's auxiliary initialiser).\n"
       "    ancLD = 'au_nlive*au_n_mkt_w*(AU_Y_GAP-au_ces_sigma*AU_RW_L)';\n"
       "    mceform_ld = 'au_nlive*au_n_mkt_w*((AU_Y_GAP-X_AU_YGAPREF)-au_ces_sigma*(AU_RW_L-X_AU_RWREF))';\n"
       "    base_ld = contains(lines{hnh}, ancLD);\n"
       "    base_rw = ~base_ld && contains(lines{hnh}, ancYR); base_y = ~base_ld && ~base_rw && contains(lines{hnh}, ancY); base_live = base_ld || base_rw || base_y || contains(lines{hnh}, ancNew);")
rep(M, "    if base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform);",
       "    if base_ld, lines{hnh} = strrep(lines{hnh}, ancLD, mceform_ld); elseif base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, mceform);")
rep(M, "        if ~base_rw, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end",
       "        if ~base_rw && ~base_ld, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end   % R374: the ld form reads no au_n_rw")
rep(M, "        if base_rw      % ROW N1.14: the base assigns all three",
       "        if base_rw || base_ld      % ROW N1.14: the base assigns all three   % R374: the ld base assigns au_nlive and au_n_mkt_w and reads no au_n_rw")
# MCE marker and the two fill sites (tested in the clone, evidence/rvh_quick/mce_clone.txt)
rep(M, "        if base_rw || base_ld      % ROW N1.14: the base assigns all three   % R374: the ld base assigns au_nlive and au_n_mkt_w and reads no au_n_rw",
       "        if base_ld   % R374 (@REG@): the reference is read at t; the marker tells the fill sites\n"
       "            txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_l_ref_t\\n')], 'once', 'lineanchors');\n"
       "            txt2 = regexprep(txt2, '^model;', ['au_l_ref_t = 1;   // R374: X_AU_YGAPREF / X_AU_RWREF carry quarter t''s reference in column t (read at t by the ld target)' newline 'model;'], 'once', 'lineanchors');\n"
       "        end\n"
       "        if base_rw || base_ld      % ROW N1.14: the base assigns all three   % R374: the ld base assigns au_nlive and au_n_mkt_w and reads no au_n_rw")
S = 'model/pf_solve_auspac.m'
rep(S, "        idm0 = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); d0 = oo.endo_simul(idm0, a.mlP);\n        rl = [d0; a.uref(1:Tn-1,2)];",
       "        idm0 = find(strcmp(M_.endo_names, 'AU_Y_GAP'), 1); d0 = oo.endo_simul(idm0, a.mlP);\n"
       "        ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); reft = ~isempty(ilrt) && M_.params(ilrt) == 1;   % R374 (@REG@): the ld target reads the reference at t\n"
       "        if reft, rl = a.uref(1:Tn,2); else, rl = [d0; a.uref(1:Tn-1,2)]; end")
rep(S, "oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = [r0; a.uref(1:Tn-1,3)];",
       "oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = [r0; a.uref(1:Tn-1,3)]; if reft, oo.exo_simul(a.mlP+1:a.mlP+Tn, irr) = a.uref(1:Tn,3); end   % R374")
Q = 'scenario/condition_path_surprise.m'
rep(Q, "refq = @(col, launch, q) (q <= 1)*launch + (q > 1)*uref0(max(q - 1, 1), col);",
       "ilrt = find(strcmp(M_.param_names, 'au_l_ref_t'), 1); rsh = 1 - (~isempty(ilrt) && M_.params(ilrt) == 1);   % R374 (@REG@): the ld target reads the reference at t (shift 0)\n"
       "refq = @(col, launch, q) (q <= 1 - rsh)*launch + (q > 1 - rsh)*uref0(max(q - rsh, 1), col);")
for k, v in E.items():
    if DRY: print('would write', k)
    else: (root / k).write_text(v, encoding='utf-8'); print('apply_RVH: wrote', k)

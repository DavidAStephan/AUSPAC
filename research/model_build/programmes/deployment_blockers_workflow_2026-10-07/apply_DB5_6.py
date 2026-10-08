#!/usr/bin/env python3
"""apply_DB5_6.py -- ROW DB5.6 (R198 / R198a, register §1.-755): the real-wage leg moves from the employment belief hat's LIVE law to the
employment TARGET as a contemporaneous level term at -au_ces_sigma (FR-BDF wp736 eq. 55, ECB-MC eq. 34). A JOINT-LEVEL change: four MATLAB
builders are edited, no block file, no re-mint, no re-estimation.
  1. auspac/model/apply_live_n_target.m  gains legs 'ygap_rwT': the hat's live string is the 'ygap' one (no au_n_rw leg); the target line
     becomes  AU_N_TARGET = AU_N_O + AU_N_HAT*au_n_hat_w - au_nlive*au_ces_sigma*AU_RW_L ;  au_n_rw is not declared.
  2. auspac/model/build_joint.m, build_joint_pf.m  default AUSPAC_NLEG 'ygap_rw' -> 'ygap_rwT'.
  3. auspac/model/build_joint_mce.m  recognises a 'T' base (the target line carries the term): the hat's MCE form drops the rw leg and the
     target term is REFERENCED to the no-shock path, -au_nlive*au_ces_sigma*(AU_RW_L-X_AU_RWREF0) (the 10.2r/N4.3 pattern); au_n_rw is
     neither declared nor assigned; X_AU_RWREF0 declared.
  4. auspac/model/pf_solve_auspac.m  fills X_AU_RWREF0;
  5. auspac/parity/auspac_baseline.m  normalises the launch gap D_n for the new level term (+sigma*Drw; flag au_n_rwT) AND shifts the target's init history with the real-wage rebase (second clone: u +1.4 pp by h2 without it), the DP2c class found at Tier 0 with the CONTEMPORANEOUS no-shock AU_RW_L (column t = reference at t; X_AU_RWREF
     carries t-1 for the lagged read).
Every anchor asserted exactly once; sentinel 'ROW DB5.6'. Usage: apply_DB5_6.py [--root <auspac dir>] [--dry]"""
import sys, os
root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', '..', 'auspac')
if '--root' in sys.argv: root = sys.argv[sys.argv.index('--root') + 1]
dry = '--dry' in sys.argv
def edit(path, reps):
    p = os.path.join(root, 'model', path); s = open(p).read(); assert 'ROW DB5.6' not in s, f'sentinel in {path}'
    for a, b in reps:
        assert s.count(a) == 1, f'anchor in {path}: {a[:60]!r} x{s.count(a)}'
        s = s.replace(a, b)
    if not dry: open(p, 'w').write(s)
    return len(reps)
n = 0
# 1. apply_live_n_target.m
n += edit('apply_live_n_target.m', [
 ("assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'' or ''both''');",
  "assert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw', 'ygap_rwT'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'', ''ygap_rwT'' or ''both''');   % ROW DB5.6 (R198a, register §1.-755): 'ygap_rwT' = the real wage in the TARGET level, not the hat"),
 ("elseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';",
  "elseif strcmp(legs, 'ygap_rwT')   % ROW DB5.6: the hat keeps the gap leg only; the real wage enters the TARGET below (class form, FR-BDF eq. 55 / ECB-MC eq. 34)\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';\nelseif strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y*(1-au_theta_h)';"),
 ("txt = strrep(txt, anc, live);\n",
  "txt = strrep(txt, anc, live);\nif strcmp(legs, 'ygap_rwT')   % ROW DB5.6 (R198a): the target's real-wage term, contemporaneous, at the model's OWN CES elasticity (DERIVED, never typed)\n"
  "    anct = 'AU_N_TARGET =  AU_N_O+AU_N_HAT*au_n_hat_w;'; livet = 'AU_N_TARGET =  AU_N_O+AU_N_HAT*au_n_hat_w-au_nlive*au_ces_sigma*AU_RW_L;';\n"
  "    assert(numel(strfind(txt, anct)) == 1, 'apply_live_n_target ROW DB5.6: expected exactly ONE AU_N_TARGET equation in the aggregated spelling');\n"
  "    assert(~isempty(regexp(txt, '(?<![A-Za-z0-9_])au_ces_sigma\\s*=', 'once')), 'apply_live_n_target ROW DB5.6: au_ces_sigma is not assigned by the aggregated model');\n"
  "    txt = strrep(txt, anct, livet);\nend\n"),
 ("if any(strcmp(legs, {'demand','ygap'})), pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n'); else, pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n\\tau_n_rw\\n'); end",
  "if strcmp(legs, 'ygap_rwT'), pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n\\tau_n_rwT\\n'); elseif any(strcmp(legs, {'demand','ygap'})), pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n'); else, pdecl = sprintf('\\tau_nlive\\n\\tau_n_mkt_w\\n\\tau_n_rw\\n'); end   % ROW DB5.6: no au_n_rw in the T form; au_n_rwT = 1 flags the target term for auspac_baseline's launch normalisation"),
 ("if any(strcmp(legs, {'demand','ygap'}))\n    asg = sprintf(['au_nlive = 1;   // ROW N1.12: 1 = production''s DEMAND leg in the employment target; 0 switches it off\\n' ...",
  "if any(strcmp(legs, {'demand','ygap','ygap_rwT'}))   % ROW DB5.6: the T form assigns the same two switches (au_ces_sigma is the supply block's)\n    asg = sprintf(['au_nlive = 1;   // ROW N1.12: 1 = production''s DEMAND leg in the employment target; 0 switches it off\\n' ..."),
 ("if any(strcmp(legs, {'ygap', 'ygap_rw'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it",
  "if strcmp(legs, 'ygap_rwT'), asg = [asg sprintf('au_n_rwT = 1;   // ROW DB5.6 (R198a, register §1.-755): 1 = the employment TARGET carries -au_ces_sigma*AU_RW_L; read by auspac_baseline to normalise the launch gap D_n on the rebased real wage\\n')]; end\nif any(strcmp(legs, {'ygap', 'ygap_rw'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it"),
 ("if any(strcmp(legs, {'ygap', 'ygap_rw'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it",
  "if any(strcmp(legs, {'ygap', 'ygap_rw', 'ygap_rwT'}))   % ROW DH3 (R133): declare and assign theta_h only where the live string reads it   % ROW DB5.6: the T form reads it too"),
])
# 2. the two builders' defaults
for f in ('build_joint.m', 'build_joint_pf.m'):
    n += edit(f, [("nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'ygap_rw'; end",
                   "nleg = getenv('AUSPAC_NLEG'); if isempty(nleg), nleg = 'ygap_rwT'; end   % ⭐ ROW DB5.6 (R198a, register §1.-755): the real wage is a level term of the employment TARGET (class form); 'ygap_rw' = the hat-leg form of N1.14b/N1.15, kept as the control")])
# 3. build_joint_mce.m
n += edit('build_joint_mce.m', [
 ("    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n",
  "    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n"
  "    % ROW DB5.6 (R198a, register §1.-755): a 'T' base carries the real wage in the TARGET line, not the hat. The hat's MCE form then has no rw\n"
  "    % leg, and the target term is referenced to the no-shock path CONTEMPORANEOUSLY (X_AU_RWREF0; X_AU_RWREF carries t-1 for the lagged read).\n"
  "    hnt = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_N_TARGET\\s*=.*;\\s*$', 'once'))); assert(numel(hnt) == 1, 'DB5.6: AU_N_TARGET eq count %d', numel(hnt));\n"
  "    base_T = contains(lines{hnt}, '-au_nlive*au_ces_sigma*AU_RW_L;');\n"
  "    if base_T\n        mceform = 'au_nlive*au_n_mkt_w*((AU_Y_GAP(-1)-X_AU_YGAPREF)*au_n_hat_y*(1-au_theta_h))';\n"
  "        lines{hnt} = strrep(lines{hnt}, '-au_nlive*au_ces_sigma*AU_RW_L;', '-au_nlive*au_ces_sigma*(AU_RW_L-X_AU_RWREF0);');\n"
  "        fprintf('build_joint_mce ROW DB5.6: T base -- the real-wage term stays in the TARGET, referenced to X_AU_RWREF0; the hat''s MCE form has no rw leg\\n');\n    end\n"),
 ("        txt2 = regexprep(txt2, '^varexo\\n', ['varexo' newline sprintf('\\tX_AU_YGAPREF\\n\\tX_AU_RWREF\\n')], 'once', 'lineanchors');   % ROW N4.3: was X_AU_DEMREF",
  "        if base_T, refdecl = sprintf('\\tX_AU_YGAPREF\\n\\tX_AU_RWREF0\\n'); else, refdecl = sprintf('\\tX_AU_YGAPREF\\n\\tX_AU_RWREF\\n'); end   % ROW DB5.6\n"
  "        txt2 = regexprep(txt2, '^varexo\\n', ['varexo' newline refdecl], 'once', 'lineanchors');   % ROW N4.3: was X_AU_DEMREF"),
 ("        if ~base_rw, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end   % ROW N1.14: a ygap_rw base already declares it",
  "        if ~base_rw && ~base_T, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end   % ROW N1.14: a ygap_rw base already declares it   % ROW DB5.6: a T base has no au_n_rw"),
 ("        elseif base_live   % ROW N1.12: only au_n_rw is new here -- the base assigns au_nlive and au_n_mkt_w itself",
  "        elseif base_T      % ROW DB5.6: nothing to assign -- the base assigns au_nlive and au_n_mkt_w, and au_ces_sigma is the supply block's\n        elseif base_live   % ROW N1.12: only au_n_rw is new here -- the base assigns au_nlive and au_n_mkt_w itself"),
])
# 5. auspac/parity/auspac_baseline.m -- the launch-gap normalisation of the new LEVEL term (DP2c class; memory: normalise new level terms on the projection)
pb = os.path.join(root, 'parity', 'auspac_baseline.m'); sb = open(pb).read(); assert 'ROW DB5.6' not in sb
a = "        assert(isfinite(Dn), 'auspac_baseline IR6.1: no finite launch distance D_n');\n"
assert sb.count(a) == 1, 'baseline anchor'
sb = sb.replace(a, a + "        irwT = find(strcmp(M_.param_names, 'au_n_rwT'), 1);   % ROW DB5.6 (R198a, register §1.-755): the employment TARGET's contemporaneous real-wage term. The dbase target at the launch\n"
 "        if ~isempty(irwT) && M_.params(irwT) ~= 0 && exist('Drw', 'var') && isfinite(Drw)   %   quarter reads the RAW launch real wage (+Drw), but the projection reads it REBASED to zero (RW1c, rwshift), so the\n"
 "            isig = find(strcmp(M_.param_names, 'au_ces_sigma'), 1); assert(~isempty(isig), 'auspac_baseline ROW DB5.6: au_ces_sigma is not a parameter');   %   raw D_n is sigma*Drw too low and the host would chase a target\n"
 "            Dn_raw = Dn; Dn = Dn + M_.params(isig) * Drw;   %   3.6 % above launch employment (measured 2026-10-08 in the clone: u -2.4 pp by h3). Normalised here so the new level term cannot move\n"
 "            fprintf('  %-14s D_n raw %+8.4f -> %+8.4f: the target''s real-wage term read at the REBASED launch real wage (ROW DB5.6, +sigma*Drw = %+.4f)\\n', 'AU_N_MKT', Dn_raw, Dn, M_.params(isig) * Drw);   %   the launch gap (the IR8.2 / DP2c lesson)\n"
 "        end\n")
# 5b. the employment TARGET's init HISTORY was evaluated on the RAW real wage (the live equation on the dbase); the rwshift block rebases the
#     real-wage state by -Drw on the whole history, so the target state must move with it (+sigma*Drw), or the host reads a -3.6 % launch gap at
#     Q1 (measured in the second clone: u +1.4 pp by h2, -0.8 pp by h6). BL1b's pattern: shift the whole history, then the auxiliaries follow.
a2 = "    init{'AU_RW_L'} = dseries(init{'AU_RW_L'}.data + rwshift, init.dates(1), 'AU_RW_L');\n"
assert sb.count(a2) == 1, 'baseline rwshift anchor'
sb = sb.replace(a2, a2 + "    irwT2 = find(strcmp(M_.param_names, 'au_n_rwT'), 1);   % ROW DB5.6 (R198a): the employment TARGET's history was evaluated on the RAW real wage; it moves with the real-wage\n"
 "    if ~isempty(irwT2) && M_.params(irwT2) ~= 0   %   state (+sigma*Drw = -sigma*rwshift, whole history, BL1b's pattern) so Q1 reads the SAME launch gap as the record (D_n above is normalised the same way)\n"
 "        isig2 = find(strcmp(M_.param_names, 'au_ces_sigma'), 1); assert(~isempty(isig2), 'auspac_baseline ROW DB5.6: au_ces_sigma is not a parameter');\n"
 "        init{'AU_N_TARGET'} = dseries(init{'AU_N_TARGET'}.data - M_.params(isig2) * rwshift, init.dates(1), 'AU_N_TARGET');\n"
 "        fprintf('  %-14s state shifted %+.4f with the real-wage rebase (ROW DB5.6: the target''s real-wage term on the rebased launch real wage)\\n', 'AU_N_TARGET', -M_.params(isig2) * rwshift);\n"
 "    end\n")
if not dry: open(pb, 'w').write(sb)
n += 2
# 4. pf_solve_auspac.m
n += edit('pf_solve_auspac.m', [
 ("        irr = find(strcmp(M_.exo_names, 'X_AU_RWREF'), 1);\n",
  "        irr0 = find(strcmp(M_.exo_names, 'X_AU_RWREF0'), 1);   % ROW DB5.6 (R198a): the TARGET's contemporaneous real-wage term reads the reference at t\n"
  "        if ~isempty(irr0)\n            irw0 = find(strcmp(M_.endo_names, 'AU_RW_L'), 1); r0 = oo.endo_simul(irw0, a.mlP);\n"
  "            oo.exo_simul(:, irr0) = a.uref(Tn,3); oo.exo_simul(1:a.mlP, irr0) = r0; oo.exo_simul(a.mlP+1:a.mlP+Tn, irr0) = a.uref(1:Tn,3);\n        end\n"
  "        irr = find(strcmp(M_.exo_names, 'X_AU_RWREF'), 1);\n"),
])
print(f'apply_DB5_6: {"DRY RUN -- " if dry else ""}{n} edits in apply_live_n_target.m, build_joint.m, build_joint_pf.m, build_joint_mce.m, pf_solve_auspac.m; root {root}')

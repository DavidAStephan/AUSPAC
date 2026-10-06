#!/usr/bin/env python3
"""ROW N1.13 (2026-09-21, register 1.-493): a BUILD-TIME SWITCH for which output gap the employment target's demand leg reads.
DD_TWIN_NLEG unset / 'demand' = N1.12 (the fixed-weight accumulator AU_YHAT_NM_DEM(-1)/au_w_qn_nm) -- BYTE-IDENTICAL build.
DD_TWIN_NLEG = 'ygap' = the LEVEL output gap AU_Y_GAP(-1): ECB-MC's inverted-production-function idea (employment demand from actual
output against potential), which CLOSES on the no-shock path and cannot disagree in sign with the gap the Taylor rule's world sees.
The MCE variant keeps its own referenced form in either case. Dry-run by default; --apply writes. Anchors asserted exactly once."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); E = []
p = os.path.join(R, 'dd_twin/model/apply_live_n_target.m')
E.append((p, "assert(any(strcmp(legs, {'demand', 'both'})), 'apply_live_n_target: legs must be ''demand'' or ''both''');",
"""% ROW N1.13 (register 1.-493): legs = 'ygap' is 'demand' with the LEVEL output gap AU_Y_GAP(-1) in place of the accumulator. MEASURED NEED (1.-492):
% AU_YHAT_NM_DEM is a fixed-weight growth integrator with no error correction (au_theta_dem = 0, RULED 1.-220). It sits at +0.41 % at Q200 on the
% no-shock path while AU_Y_GAP is ~0, and after a permanent productivity shock in HY it parks OPPOSITE-SIGNED to AU_Y_GAP (+0.0043 against
% -0.0121), so the target raises employment, the Taylor rule raises the rate into a negative output gap, and investment parks at 0.93.
% NO /au_w_qn_nm: AU_Y_GAP is the ECONOMY-WIDE gap (on impact -0.672 against the accumulator's -0.435/0.583 = -0.745), not the market share of it.
assert(any(strcmp(legs, {'demand', 'both', 'ygap'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'' or ''both''');"""))
E.append((p, "if strcmp(legs, 'demand')\n    live = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_n_hat_y';",
"if strcmp(legs, 'ygap')\n    live = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y';   % build_joint_mce.m recognises THIS EXACT STRING too\nelseif strcmp(legs, 'demand')\n    live = 'au_nlive*au_n_mkt_w*AU_YHAT_NM_DEM(-1)/au_w_qn_nm*au_n_hat_y';"))
E.append((p, "if strcmp(legs, 'demand'), pdecl = sprintf(", "if any(strcmp(legs, {'demand','ygap'})), pdecl = sprintf("))
E.append((p, "if strcmp(legs, 'demand')\n    asg = sprintf(", "if any(strcmp(legs, {'demand','ygap'}))\n    asg = sprintf("))
for f, mod in (('build_joint.m', 'consumption_joint.mod'), ('build_joint_pf.m', 'consumption_joint_pf.mod')):
    q = os.path.join(R, 'dd_twin/model', f)
    E.append((q, "apply_live_n_target(fullfile(root, 'model', '%s'), root, 'demand');" % mod,
              "nleg = getenv('DD_TWIN_NLEG'); if isempty(nleg), nleg = 'demand'; end   %% ROW N1.13: 'ygap' = the level output gap; unset = N1.12, byte-identical\napply_live_n_target(fullfile(root, 'model', '%s'), root, nleg);" % mod))
q = os.path.join(R, 'dd_twin/model/build_joint_mce.m')
E.append((q, "    base_live = contains(lines{hnh}, ancNew);\n    assert(base_live || contains(lines{hnh}, ancOld), '11.1m: anchor');\n    if base_live, lines{hnh} = strrep(lines{hnh}, ancNew, mceform); else, lines{hnh} = strrep(lines{hnh}, ancOld, mceform); end",
"    ancY = 'au_nlive*au_n_mkt_w*AU_Y_GAP(-1)*au_n_hat_y';   % ROW N1.13: the base built with DD_TWIN_NLEG=ygap\n    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n    assert(base_live || contains(lines{hnh}, ancOld), '11.1m: anchor');\n    if base_y, lines{hnh} = strrep(lines{hnh}, ancY, mceform); elseif base_live, lines{hnh} = strrep(lines{hnh}, ancNew, mceform); else, lines{hnh} = strrep(lines{hnh}, ancOld, mceform); end"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:70])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))

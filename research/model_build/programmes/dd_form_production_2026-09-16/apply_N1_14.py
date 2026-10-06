#!/usr/bin/env python3
"""ROW N1.14 (2026-09-21, R74, register 1.-500): ECB-MC's REAL-WAGE term in the R0/HY employment target, as a BUILD SWITCH.
ECB-MC's target is the labour-demand condition n* = mc + log(1-alpha) + y - w (wp3119 A.2.2). The twin's R0/HY target reads the output gap
only (N1.13); MCE already carries production's real-wage leg, referenced. DD_TWIN_NLEG=ygap_rw adds  au_n_rw*AU_RW_L(-1)  beside the output
gap, au_n_rw READ from production (a_n_rw). Default stays 'ygap' -- BYTE-IDENTICAL build. ⚠ PREREG: row 12.7 put this leg in and was KILLED
on the D3 class-sign ratchet (five lost signs, four on eps_pQ_nm, ALL through AU_RW_L, register 1.-450). A mini cannot see D3, so this row
cannot become the default on mini evidence alone: it needs the class table (Tier 3). Dry-run by default; --apply writes."""
import os, argparse
ap = argparse.ArgumentParser(); ap.add_argument('--root', required=True); ap.add_argument('--apply', action='store_true'); A = ap.parse_args()
R = os.path.abspath(A.root); E = []
p = os.path.join(R, 'dd_twin/model/apply_live_n_target.m')
E.append((p, "assert(any(strcmp(legs, {'demand', 'both', 'ygap'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'' or ''both''');",
 "% ROW N1.14 (register 1.-500): 'ygap_rw' = 'ygap' plus the real-wage leg -- ECB-MC's n* = ... + y - w, with production's a_n_rw READ.\nassert(any(strcmp(legs, {'demand', 'both', 'ygap', 'ygap_rw'})), 'apply_live_n_target: legs must be ''demand'', ''ygap'', ''ygap_rw'' or ''both''');"))
E.append((p, "if strcmp(legs, 'ygap')\n", "if strcmp(legs, 'ygap_rw')\n    live = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y+au_n_rw*AU_RW_L(-1))';   % build_joint_mce.m recognises THIS EXACT STRING too\nelseif strcmp(legs, 'ygap')\n"))
q = os.path.join(R, 'dd_twin/model/build_joint_mce.m')
E.append((q, "    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n",
 "    ancYR = 'au_nlive*au_n_mkt_w*(AU_Y_GAP(-1)*au_n_hat_y+au_n_rw*AU_RW_L(-1))';   % ROW N1.14: the base built with DD_TWIN_NLEG=ygap_rw (it DECLARES au_n_rw)\n    base_rw = contains(lines{hnh}, ancYR); if base_rw, lines{hnh} = strrep(lines{hnh}, ancYR, ancY); end   % normalise, then the ygap path below applies\n    base_y = contains(lines{hnh}, ancY); base_live = base_y || contains(lines{hnh}, ancNew);\n"))
E.append((q, "        txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors');\n",
 "        if ~base_rw, txt2 = regexprep(txt2, '^parameters\\n', ['parameters' newline sprintf('\\tau_n_rw\\n')], 'once', 'lineanchors'); end   % ROW N1.14: a ygap_rw base already declares it\n"))
E.append((q, "        if base_live   % ROW N1.12: only au_n_rw is new here -- the base assigns au_nlive and au_n_mkt_w itself\n",
 "        if base_rw      % ROW N1.14: the base assigns all three\n        elseif base_live   % ROW N1.12: only au_n_rw is new here -- the base assigns au_nlive and au_n_mkt_w itself\n"))
for f, o, n in E:
    s = open(f).read(); c = s.count(o); assert c == 1, (f, c, o[:80])
    if A.apply: open(f, 'w').write(s.replace(o, n, 1))
    print(('APPLIED ' if A.apply else 'DRY     ') + os.path.relpath(f, R))

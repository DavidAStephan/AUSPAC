#!/usr/bin/env python3
"""apply_10_2.py -- ROW 10.2: the wage-slack PV FORWARD in the 'mce' generator mode (production REGIME=1, PVMODE_ugap = 1).
    AU_PV_U          = (1-beta_w)*(AU_U_GAP/100 - AU_PV_ANCHOR_U) + beta_w*AU_PV_U(+1)              (au_pac.mod:2701)
    AU_PV_ANCHOR_U   = rho_pv_anchor*AU_PV_ANCHOR_U(-1) + (1-rho_pv_anchor)*AU_U_GAP/100           (au_pac.mod:2703)
UNITS (CORRECTED 2026-09-14 after a homotopy measured the 100x seam): AU_PV_U is in production's pv_u_gap units, FRACTION -- the auspac's
literal loads `0.063269927274*AU_U_GAP(-1)/100` -- so the forward form reads AU_U_GAP/100 with a VISIBLE bridge on both the PV and the anchor.
[superseded] 'AU_PV_U is 100 x pv_u_gap ... no new bridge' was a grep truncated at the `-` of `(-1)`; it made the wage leg 100x strong
(kappa x 0.25 already gave dlog W 55 %/q). AU_PV_U has ONE reader (the wage
law); production's premium leg keeps the VAR pv_u_gap and the auspac has no premium reader, so the in-place replacement is faithful.
beta_w READ from model_object.json; rho_pv_anchor READ from its single au_pac.mod assignment (compiled only under the forward branch).
Independent of apply_9_2.py. Terminal: anchored => row 10.0's 0 pin (production's fixed point). Usage: python3 apply_10_2.py [--apply]"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
P = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')
# RE-ANCHORED 2026-09-15 (row 10.2 re-attempt): [superseded] the anchor was the section header immediately followed by `txt2 = strjoin(...)`; row 9.2
# landed its forward-UIP newvars append BETWEEN them, so the old anchor counted 0. The block now goes AFTER 9.2's append (nrw recomputed there).
A = "    nrw     = numel(newvars);\nend\ntxt2 = strjoin(lines, newline);\n"
BLOCK = r"""% ---- ROW 10.2 (2026-09-14): WAGE-SLACK PV FORWARD in 'mce' mode -- production REGIME=1's pv_u_gap_mce (au_pac.mod:2701-2703).
% AU_PV_U is in pv_u_gap units, FRACTION (the literal reads 0.0633*AU_U_GAP(-1)/100), so the PERCENT gap enters with a VISIBLE /100 bridge.
% rho_pv_anchor is assigned only under production's forward macro branch (absent from model_object.json): READ from its single assignment.
if pac_on
    beta_w = PJ.param(find(strcmp({PJ.param.name}, 'beta_w'), 1)).value;
    assert(isscalar(beta_w) && beta_w > 0 && beta_w < 1, 'build_joint_mce ROW 10.2: beta_w not read');
    if ~exist('rho_pv_anchor', 'var')
        tkr2 = regexp(fileread(fullfile(root, '..', 'dynare', 'au_pac.mod')), '(?m)^rho_pv_anchor\s*=\s*([0-9.eE+-]+)\s*;', 'tokens');
        assert(numel(tkr2) == 1, 'build_joint_mce ROW 10.2: expected ONE rho_pv_anchor assignment in au_pac.mod, found %d', numel(tkr2));
        rho_pv_anchor = str2double(tkr2{1}{1});
    end
    hpu = find(~cellfun(@isempty, regexp(lines, '^\s*AU_PV_U\s*=.*;\s*$', 'once')));
    assert(numel(hpu) == 1, 'build_joint_mce ROW 10.2: expected exactly one AU_PV_U equation, found %d', numel(hpu));
    lines{hpu} = sprintf('\tAU_PV_U =  (1-%.16g)*(AU_U_GAP/100-AU_PV_ANCHOR_U)+%.16g*AU_PV_U(+1);', beta_w, beta_w);
    newvars = [newvars(:); {'AU_PV_ANCHOR_U'}];
    neweqs  = [neweqs(:); {sprintf(['\t[blockname='''',name=''AU_PV_ANCHOR_U'']\n\tAU_PV_ANCHOR_U =  %.16g*AU_PV_ANCHOR_U(-1)' ...
                                    '+(1-%.16g)*AU_U_GAP/100;\n'], rho_pv_anchor, rho_pv_anchor)}];
    nrw = numel(newvars);
end
"""
B = "    nrw     = numel(newvars);\nend\n" + BLOCK + "txt2 = strjoin(lines, newline);\n"
s = open(P, encoding='utf-8').read()
if s.count(B) == 1: print('NOOP'); sys.exit(0)
assert s.count(A) == 1, 'anchor count %d' % s.count(A)
s = s.replace(A, B)
if '--apply' in sys.argv: open(P, 'w', encoding='utf-8').write(s); print('APPLIED 1')
else: print('DRY RUN 1 OK')

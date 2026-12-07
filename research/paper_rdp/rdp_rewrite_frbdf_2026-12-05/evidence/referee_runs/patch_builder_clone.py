#!/usr/bin/env python3
"""patch_builder_clone.py <clone>/auspac/model/build_joint_mce.m -- referee run M2 (2026-12-07).
Adds ONE diagnostic verb to a SCRATCH CLONE's copy of the MCE builder (never the live tree's file; the script refuses a path inside the repo):
  AUSPAC_REF_BACKWARD = comma list of items the MCE build leaves in their backward (R0 / HY) form:
    AU_HH_COR, AU_IB_M, AU_IB_NM, AU_IH, AU_L_MKT, AU_PQ_NM   a PAC host keeps its belief-VAR expectation terms (no PE_MCE_ recursion, no MC7/WP3 term)
    PVYH   AU_PV_YH (the household income PV) keeps its R0 law
    PIE    the expected-inflation deflators keep the belief form (AU_PIE_DW / AU_PI_GAP(+1) not used)
    PVU    the wage-slack term AU_PV_U keeps its R0 law
Unset => the generated file is byte-identical to the unpatched builder's (asserted by the caller with cmp)."""
import sys, os
p = os.path.realpath(sys.argv[1])
assert '/Documents/AUSPAC/' not in p, 'refusing to patch a file inside the live repository'
t = open(p).read()
def rep(old, new, n=1):
    global t
    assert t.count(old) == n, f'anchor count {t.count(old)} != {n}: {old[:70]}'
    t = t.replace(old, new)
rep("nrw = numel(hosts); if ~pac_on, nrw = 0; end\n",
    "nrw = numel(hosts); if ~pac_on, nrw = 0; end\nrefbw = strsplit(getenv('AUSPAC_REF_BACKWARD'), ',');   % REFEREE M2 (clone only)\n")
rep("for k = 1:nrw\n    h  = hosts(k);\n",
    "for k = 1:nrw\n    h  = hosts(k);\n    if ismember(h.name, refbw), fprintf('build_joint_mce REFEREE M2: host %s LEFT BACKWARD\\n', h.name); continue, end\n")
rep("% ---- 2b. R-B3(a): the financial/FX extension (Form A, explicit leads) -------------\n",
    "if nrw > 0, kp = ~cellfun(@isempty, newvars); newvars = newvars(kp); neweqs = neweqs(kp); nrw = numel(newvars); end   % REFEREE M2\n% ---- 2b. R-B3(a): the financial/FX extension (Form A, explicit leads) -------------\n")
rep("    lines{hyh} = sprintf('\\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c);\n",
    "    if ~ismember('PVYH', refbw), lines{hyh} = sprintf('\\tAU_PV_YH =  (1-%.16g)*AU_YH_RATIO+%.16g*AU_PV_YH(+1);', beta_c, beta_c); else, fprintf('build_joint_mce REFEREE M2: AU_PV_YH LEFT BACKWARD\\n'); end\n")
# PIE: wrap from the 'dwl =' line to the end of the 'if ncw == 1 ... end' block
i0 = t.index("    dwl = '(au_dwei_on*(AU_BS_PI_GAP(-1)+X_AU_PIWEDGE_L)")
i1 = t.index("    if ncw == 1\n", i0); i2 = t.index("\n    end\n", i1) + len("\n    end\n")
t = t[:i0] + "    if ~ismember('PIE', refbw)   % REFEREE M2\n" + t[i0:i2] + "    else, fprintf('build_joint_mce REFEREE M2: the expected-inflation deflators LEFT BACKWARD\\n');\n    end   % REFEREE M2\n" + t[i2:]
rep("if pac_on\n    rv5o = ", "if pac_on && ~ismember('AU_HH_COR', refbw)\n    rv5o = ")
rep("    hpu = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_PV_U\\s*=.*;\\s*$', 'once')));\n",
    "    hpu = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_PV_U\\s*=.*;\\s*$', 'once')));\n    if isscalar(hpu), hpu_r0 = lines{hpu}; end   % REFEREE M2\n")
rep("    newvars = [newvars(:); {'AU_PV_ANCHOR_U'}];\n",
    "    if ismember('PVU', refbw), lines{hpu} = hpu_r0; fprintf('build_joint_mce REFEREE M2: AU_PV_U LEFT BACKWARD\\n'); end   % REFEREE M2\n    newvars = [newvars(:); {'AU_PV_ANCHOR_U'}];\n")
rep("if pac_on && contains(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')", "if pac_on && ~ismember('AU_PQ_NM', refbw) && contains(txt2, 'AU_PITAR_DEV*au_pq_pitar/100')")
rep("info = struct('n_hosts', numel(hosts), 'beta', beta, ...",
    "if pac_on, hosts = hosts(~ismember({hosts.name}, refbw)); end   % REFEREE M2: pf_termpe reads only the rewritten hosts\ninfo = struct('n_hosts', numel(hosts), 'beta', beta, ...")
open(p, 'w').write(t)
print('patched', p)

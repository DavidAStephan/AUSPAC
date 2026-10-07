#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""apply_4b_m6.py -- LADDER ROW 4b-M6: the wage curve's FORWARD slack PV under the auspac's
MCE/PF mode -- production's REGIME=1 pv_u_gap_mce analogue (au_pac.mod:2693-2704). Two NEW
MCE-only variables AU_PVU_ANCH / AU_PVU_MCE, one token swap in the compiled wage host line,
AU_PV_U's own law LEFT IN PLACE (auspac/blocks/wages.mod, ladder row 4a-B3, untouched).
PF-ONLY, default OFF via WAGEPV_DEFAULT = false + AUSPAC_WAGEPV=1. Tag L39A.

Every anchor asserted EXACTLY ONCE, IN ITS OWN FILE. DRY RUN by default, --apply to write.
Idempotent: re-running --apply against an already-applied tree re-asserts every anchor as
ABSENT (the [superseded] restatement makes the old anchor text disappear) and refuses with a
clear message rather than double-applying.

Prereg: PREREG_4B_M6_PV_U_MCE.md. Spec: STAGE_SPEC_4B_M6_PV_U_MCE.md.

Four files, nine anchors (the spec's table groups them as 5 + 2 + 1 = 8 in the three model/
gate files; C-IPE in pf_termpe.m is the ninth, added as "a fourth file" per the brief):
  auspac/model/build_joint_mce.m   (6 anchors: the 5 table rows + the consequential
                                      info-struct/diagnostic-print addition the spec's own
                                      prose requires alongside edit 4/5 -- "info gains
                                      'wagepv', ugap ... and the fprintf at :268 gains one
                                      line, printed only when ugap.on")
  auspac/model/pf_solve_auspac.m     (2 anchors: A initial, B terminal)
  auspac/gates/pf_gates_auspac.m     (1 anchor: C, the live-PV resolution)
  auspac/model/pf_termpe.m         (1 anchor: C-IPE)
"""
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..', '..'))
BJM  = os.path.join(REPO, 'auspac', 'model', 'build_joint_mce.m')
PST  = os.path.join(REPO, 'auspac', 'model', 'pf_solve_auspac.m')
PGT  = os.path.join(REPO, 'auspac', 'gates', 'pf_gates_auspac.m')
PTP  = os.path.join(REPO, 'auspac', 'model', 'pf_termpe.m')
APPLY = '--apply' in sys.argv

def sub(s, old, new, label):
    n = s.count(old)
    assert n == 1, f'{label}: anchor found {n} times, expected exactly once: {old[:90]!r}'
    return s.replace(old, new)

bjm = open(BJM, encoding='utf-8').read()
pst = open(PST, encoding='utf-8').read()
pgt = open(PGT, encoding='utf-8').read()
ptp = open(PTP, encoding='utf-8').read()

# ================================================================================================
# auspac/model/build_joint_mce.m -- 6 anchors
# ================================================================================================

# ---- edit 1: WAGEPV_DEFAULT, the FIN_DEFAULT idiom exactly -------------------------------------
bjm = sub(bjm,
"ANCHOR_DEFAULT = false;  % OFF until this probe records a PASS -- the FIN_DEFAULT idiom exactly\n",
"ANCHOR_DEFAULT = false;  % OFF until this probe records a PASS -- the FIN_DEFAULT idiom exactly\n"
"WAGEPV_DEFAULT = false;  % ROW 4b-M6: the wage curve's forward slack PV, OFF until a PASS is recorded -- the FIN_DEFAULT idiom exactly\n",
"build_joint_mce.m edit 1")

# ---- edit 2: opts.wagepv resolution, outside the opts.anchor if, anded with pac_on --------------
bjm = sub(bjm,
"if ~isfield(opts, 'anchor') || isempty(opts.anchor)\n"
"    opts.anchor = ANCHOR_DEFAULT || strcmp(getenv('AUSPAC_ANCHOR0'), '1');\n"
"end\n",
"if ~isfield(opts, 'anchor') || isempty(opts.anchor)\n"
"    opts.anchor = ANCHOR_DEFAULT || strcmp(getenv('AUSPAC_ANCHOR0'), '1');\n"
"end\n"
"% ROW 4b-M6: the wage curve's forward slack PV, the ANCHOR_DEFAULT/opts.anchor idiom exactly,\n"
"% anded with pac_on because production's own switch (au_pac.mod:55-62, PVMODE_ugap = 0 under\n"
"% REGIME=2) makes this a 'mce'-mode-only rewrite -- the hybrid skips it too (§0's HYBRID QUESTION).\n"
"if ~isfield(opts,'wagepv') || isempty(opts.wagepv), opts.wagepv = WAGEPV_DEFAULT || strcmp(getenv('AUSPAC_WAGEPV'),'1'); end\n"
"opts.wagepv = opts.wagepv && pac_on;\n",
"build_joint_mce.m edit 2")

# ---- edit 3: the §2c block, inserted before "---- 3. declare..." -------------------------------
bjm = sub(bjm,
"% ---- 3. declare the new endogenous and append the equations ---------------------\n",
"% ---- 2c. ROW 4b-M6: the wage curve's FORWARD slack PV (production REGIME=1, au_pac.mod:2693-2704)\n"
"ugap = struct('on', logical(opts.wagepv), 'bw', NaN, 'rho', NaN, 'line', 0);\n"
"if ugap.on\n"
"    ugap.bw  = PJ.param(find(strcmp({PJ.param.name}, 'beta_w'), 1)).value;      % READ, never typed\n"
"    rtxt = fileread(fullfile(root, '..', 'dynare', 'au_pac.mod'));              % rho_pv_anchor is\n"
"    tkR  = regexp(rtxt, 'rho_pv_anchor\\s*=\\s*([0-9.]+)\\s*;', 'tokens');         % NOT in model_object.json\n"
"    assert(numel(tkR) == 1, 'build_joint_mce: rho_pv_anchor is not uniquely assigned in au_pac.mod (row 4b-M6)');\n"
"    ugap.rho = str2double(tkR{1}{1});\n"
"    pat = '(?<![A-Za-z0-9_])au_w_kappa\\*AU_PV_U/100(?![A-Za-z0-9_])';\n"
"    hit = find(~cellfun(@isempty, regexp(lines, pat, 'once')));\n"
"    assert(numel(hit) == 1, ['build_joint_mce: expected exactly one au_w_kappa*AU_PV_U/100 term, ' ...\n"
"           'found %d -- the wage curve''s shape has moved (row 4a-B3, §1.-331)'], numel(hit));\n"
"    lines{hit} = regexprep(lines{hit}, pat, 'au_w_kappa*AU_PVU_MCE/100', 'once');\n"
"    ugap.line = hit;\n"
"    assert(~contains(lines{hit}, 'AU_PV_U/100'), 'build_joint_mce: the backward slack PV survived the rewrite');\n"
"end\n"
"\n"
"% ---- 3. declare the new endogenous and append the equations ---------------------\n",
"build_joint_mce.m edit 3")

# ---- edit 4: the ugap declaration + append, guarded if ugap.on ---------------------------------
bjm = sub(bjm,
"    assert(contains(txt2, newvars{1}), 'build_joint_mce: failed to declare the MCE variables');\n",
"    assert(contains(txt2, newvars{1}), 'build_joint_mce: failed to declare the MCE variables');\n"
"    if ugap.on\n"
"        ugvars = {'AU_PVU_ANCH'; 'AU_PVU_MCE'};\n"
"        ugeq = sprintf([ ...\n"
"          '\\t[blockname='''',name=''AU_PVU_ANCH'']\\n' ...\n"
"          '\\tAU_PVU_ANCH =  %.16g*AU_PVU_ANCH(-1) + (1-%.16g)*(AU_U_GAP/100);\\n' ...\n"
"          '\\t[blockname='''',name=''AU_PVU_MCE'']\\n' ...\n"
"          '\\tAU_PVU_MCE =  (1-%.16g)*((AU_U_GAP/100) - AU_PVU_ANCH) + %.16g*AU_PVU_MCE(+1);\\n'], ...\n"
"          ugap.rho, ugap.rho, ugap.bw, ugap.bw);\n"
"        txt2 = regexprep(txt2, '^var\\n', ['var' newline sprintf('\\t%s\\n', ugvars{:})], 'once', 'lineanchors');\n"
"        assert(contains(txt2, 'AU_PVU_MCE') && contains(txt2, 'AU_PVU_ANCH'), 'build_joint_mce: ugap vars undeclared');\n"
"        txt2 = regexprep(txt2, 'end;\\s*$', [ugeq newline 'end;' newline]);\n"
"    end\n",
"build_joint_mce.m edit 4")

# ---- edit 5: info struct gains 'wagepv' (spec §1 prose, right after the table) ------------------
bjm = sub(bjm,
"              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on);\n",
"              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on, 'wagepv', ugap);\n",
"build_joint_mce.m edit 5")

# ---- edit 6: the fprintf at :268 gains one line, printed only when ugap.on ----------------------
bjm = sub(bjm,
"fprintf('build_joint_mce: %d PAC hosts rewritten to the m=1 forward recursion at beta = %.4f\\n', ...\n"
"        numel(hosts), beta);\n",
"fprintf('build_joint_mce: %d PAC hosts rewritten to the m=1 forward recursion at beta = %.4f\\n', ...\n"
"        numel(hosts), beta);\n"
"% ROW 4b-M6: printed only when the wage curve's forward slack PV is on -- beta_w and\n"
"% rho_pv_anchor are READ, never typed (§0's rho_pv_anchor-absent-from-model_object.json finding).\n"
"if ugap.on\n"
"    fprintf('build_joint_mce: ROW 4b-M6 -- wage curve forward slack PV ON (beta_w=%.4f, rho_pv_anchor=%.4f, host line %d rewritten)\\n', ...\n"
"            ugap.bw, ugap.rho, ugap.line);\n"
"end\n",
"build_joint_mce.m edit 6")

# ---- the PRODUCER sidecar line gains a WAGEPV field (table row 5) ------------------------------
bjm = sub(bjm,
"fprintf(scfh, 'PRODUCER %s | FORM %s | SOURCE mod_sha1 %s | ANCHOR %s | built %s\\n', ...\n"
"        producer_name, form_tag, src_sha12, anchor_tag, ...\n"
"        char(datetime('now', 'Format', 'yyyy-MM-dd''T''HH:mm:ss')));\n",
"fprintf(scfh, 'PRODUCER %s | FORM %s | SOURCE mod_sha1 %s | ANCHOR %s | WAGEPV %s | built %s\\n', ...\n"
"        producer_name, form_tag, src_sha12, anchor_tag, wagepv_tag, ...\n"
"        char(datetime('now', 'Format', 'yyyy-MM-dd''T''HH:mm:ss')));\n",
"build_joint_mce.m edit 5 (PRODUCER line)")
bjm = sub(bjm,
"scfh = fopen(sidecar_path, 'w');\n",
"wagepv_tag = 'off'; if ugap.on, wagepv_tag = 'on'; end   % ROW 4b-M6: an ADDITIVE field, never FORM\n"
"scfh = fopen(sidecar_path, 'w');\n",
"build_joint_mce.m edit 5 (wagepv_tag)")

# ================================================================================================
# auspac/model/pf_solve_auspac.m -- 2 anchors (A initial, B terminal)
# ================================================================================================

pst = sub(pst,
"if isfield(opt, 'auxinit') && opt.auxinit && isfield(a, 'auxIdx') && ~isempty(a.auxIdx)\n"
"    oo.endo_simul(a.auxIdx, 1:a.mlP) = a.auxVal(:, end-a.mlP+1:end);\n"
"end\n",
"if isfield(opt, 'auxinit') && opt.auxinit && isfield(a, 'auxIdx') && ~isempty(a.auxIdx)\n"
"    oo.endo_simul(a.auxIdx, 1:a.mlP) = a.auxVal(:, end-a.mlP+1:end);\n"
"end\n"
"\n"
"% ⭐ ROW 4b-M6 -- the wage curve's forward slack PV INITIAL condition. AU_PVU_ANCH and\n"
"% AU_PVU_MCE land in pf_map_auspac's a.mceOnlyNonPE (§0) -- neither a.e2p nor a.ipe gives them\n"
"% one, so without this block they would enter every solve with NO initial condition at all\n"
"% (§1.-81's own defect #3, verbatim). The anchor is initialised AT its own fixed point given\n"
"% the launch slack, so the priced deviation (AU_U_GAP/100 - AU_PVU_ANCH) starts at exactly 0;\n"
"% the alternative (0) would price a spurious deviation of order 0.02*u/(1-beta_w*rho_pv_anchor),\n"
"% an O(0.5 pp/q) fictitious wage shift at kappa_w/100 (§0, arithmetic). A no-op when the\n"
"% variable is absent (wagepv OFF, the default).\n"
"iA = find(strcmp(M_.endo_names, 'AU_PVU_ANCH'), 1);\n"
"iU = find(strcmp(M_.endo_names, 'AU_U_GAP'), 1);\n"
"if ~isempty(iA)\n"
"    assert(~isempty(iU), 'pf_solve_auspac: AU_PVU_ANCH is declared but AU_U_GAP is not (row 4b-M6)');\n"
"    oo.endo_simul(iA, 1:a.mlP) = oo.endo_simul(iU, 1:a.mlP)/100;\n"
"end\n",
"pf_solve_auspac.m edit A")

pst = sub(pst,
"if isfield(opt, 'termPE') && ~isempty(opt.termPE)\n"
"    oo.endo_simul(a.ipe, end) = opt.termPE(:);\n"
"else\n"
"    oo.endo_simul(a.ipe, end) = 0;\n"
"end\n",
"if isfield(opt, 'termPE') && ~isempty(opt.termPE)\n"
"    oo.endo_simul(a.ipe, end) = opt.termPE(:);\n"
"else\n"
"    oo.endo_simul(a.ipe, end) = 0;\n"
"end\n"
"\n"
"% ⭐ ROW 4b-M6 -- the wage curve's forward slack PV TERMINAL condition. AU_PVU_MCE's anchor\n"
"% makes the priced object mean-zero at any settled path (§0), so 0 is the STATIONARY value --\n"
"% this is NOT pf_termpe's object (that classifier prices DRIFTING targets; §0 deliberately\n"
"% withholds the PE_MCE_ prefix from this variable so C-IPE's numel(ipe) == binfo.n_hosts assert\n"
"% cannot silently absorb it). Without this, pf_solve_fp.m's warm-start guess (:36,51) overwrites\n"
"% the WHOLE array including the terminal column, so an unset terminal would be the PREVIOUS\n"
"% ITERATION'S OWN VALUE -- the exact circularity that file's header exists to prevent. A no-op\n"
"% when the variable is absent (wagepv OFF, the default).\n"
"iM = find(strcmp(M_.endo_names, 'AU_PVU_MCE'), 1);\n"
"if ~isempty(iM), oo.endo_simul(iM, end) = 0; end\n",
"pf_solve_auspac.m edit B")

# ================================================================================================
# auspac/gates/pf_gates_auspac.m -- 1 anchor (C, the live-PV resolution)
# ================================================================================================

pgt = sub(pgt,
"iPVU = find(strcmp(M_.endo_names, 'AU_PV_U'), 1);   % LADDER ROW 4a-B3\n",
"% ⭐ LADDER ROW 4b-M6: resolve the LIVE wage-curve PV by which name the compiled AU_W\n"
"% equation actually carries -- AU_PVU_MCE (this row's forward slack PV) when the wagepv\n"
"% rewrite is ON, else AU_PV_U (LADDER ROW 4a-B3, the backward VAR PV the host always\n"
"% declares) -- so a stale index here is fixed because it would be wrong, not because it\n"
"% blocks (W3d4 is REPORTED, NOT WALLED, :262).\n"
"pvCand = {'AU_PVU_MCE', 'AU_PV_U'};\n"
"pvName = '';\n"
"for pvc = 1:numel(pvCand)\n"
"    if any(strcmp(M_.endo_names, pvCand{pvc})), pvName = pvCand{pvc}; break; end\n"
"end\n"
"assert(~isempty(pvName), 'pf_gates_auspac: neither AU_PVU_MCE nor AU_PV_U is in the compiled model (W3d4)');\n"
"frep('  W3d4 live PV resolved: %s\\n', pvName);\n"
"iPVU = find(strcmp(M_.endo_names, pvName), 1);\n",
"pf_gates_auspac.m edit C (resolve)")

pgt = sub(pgt,
"if ~isempty(iPVU), w4(end+1,:) = {'  -au_w_kappa*(AU_PV_U/100)', -pv_('au_w_kappa')*dev(iPVU)/100}; end\n",
"if ~isempty(iPVU), w4(end+1,:) = {sprintf('  -au_w_kappa*(%s/100)', pvName), -pv_('au_w_kappa')*dev(iPVU)/100}; end   % ROW 4b-M6: label = resolved name\n",
"pf_gates_auspac.m edit C (:283 label)")

# ================================================================================================
# auspac/model/pf_termpe.m -- C-IPE, after :105
# ================================================================================================

ptp = sub(ptp,
"ipe = find(startsWith(M_.endo_names, 'PE_MCE_'));\n",
"ipe = find(startsWith(M_.endo_names, 'PE_MCE_'));\n"
"% ⭐ C-IPE (ROW 4b-M6): a control against a FUTURE PE_MCE_-prefixed addition getting a silent\n"
"% zero terminal it was never classified for. binfo.n_hosts is the m=1 PAC host count\n"
"% build_joint_mce.m returns; AU_PVU_ANCH/AU_PVU_MCE deliberately do NOT carry the PE_MCE_\n"
"% prefix (§0), so this count must stay exactly the six hosts whether or not wagepv is on.\n"
"assert(numel(ipe) == binfo.n_hosts, ...\n"
"    'pf_termpe: numel(ipe) = %d ~= binfo.n_hosts = %d -- a PE_MCE_-prefixed variable was added or dropped without pf_termpe knowing (C-IPE, row 4b-M6)', ...\n"
"    numel(ipe), binfo.n_hosts);\n",
"pf_termpe.m C-IPE")

print('[build_joint_mce.m] 8 anchors (5 table rows + info/print/wagepv_tag consequential edits)')
print('[pf_solve_auspac.m] 2 anchors (A initial, B terminal)')
print('[pf_gates_auspac.m] 2 anchors (C resolve + :283 label)')
print('[pf_termpe.m] 1 anchor (C-IPE)')
if APPLY:
    open(BJM, 'w', encoding='utf-8').write(bjm)
    open(PST, 'w', encoding='utf-8').write(pst)
    open(PGT, 'w', encoding='utf-8').write(pgt)
    open(PTP, 'w', encoding='utf-8').write(ptp)
    print('WRITTEN', BJM, PST, PGT, PTP)
else:
    print('DRY RUN -- nothing written. Re-run with --apply.')

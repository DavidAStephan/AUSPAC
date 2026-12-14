#!/usr/bin/env python3
"""patch_orderm_clone_87a34.py <clone root> -- the R3 re-run on 87a34d84bad6 (rerun_87a34, 2026-12-14). A COPY of
open_items/runs/patch_orderm_clone.py with two changes: (1) the clone may live under $HOME/AUSPAC_rerun87/ (the root assertion); (2) it ALSO
applies the pf_map_auspac.m zero-pad branch that the 2026-12-08 run applied by hand (open_items/runs/clone_code_patches.diff, pf_map_auspac.m hunk),
switch-guarded like the rest. The R3_DEBUG print in pf_solve_auspac.m is not applied (debug only). Original docstring follows.
patch_orderm_clone.py <clone root> -- open item R3 (programme RW, 2026-12-08). CLONE ONLY: refuses the live repository.
Adds ONE diagnostic switch, AUSPAC_REF_ORDERM=1, to a scratch clone's auspac/model/build_joint_mce.m and auspac/model/pf_termpe.m.
With the switch set, every PAC host's one-lead recursion
    PE_MCE_h = (1-ec)*beta*PE_MCE_h(+1) + ec*(T - T(-1))
is replaced by the ORDER-m forward expectation of Dynare 7.0's write_pac_mce_expectations.m (the form mce_wedge_probe.m's bwdDDm evaluates):
    PE_MCE_h = -sum_{i=1..m} alpha_i beta^i PE_MCE_h(+i) + ec*( DT_h - sum_{k=1..m-1} w_k DT_h(+k) ),   DT_MCE_h = T - T(-1),
    m = own lags + 1, alpha = a2alpha([ec; lags]), w_k = sum_{j=k+1..m} alpha_j beta^j,
applied to the SAME live target the model of record's recursion forecasts (so only the ORDER of the recursion changes; the mint-composite
question, mce_wedge_probe's S3, is not touched). With m = 1 the form is the shipped recursion exactly. The MCE growth-neutrality
coefficients (row MC7's au_gn_mce_*, row WP3's au_pq_pitar_mce) carry the order-m long-run gain ec*(1-sum w)/(1+sum alpha_i beta^i) in
place of ec/(1-beta*(1-ec)), and pf_termpe's terminal PE* uses the same gain. Unset, both files behave exactly as before (the patch adds
only branches guarded by the switch)."""
import sys, os
root = os.path.realpath(sys.argv[1])
assert '/Documents/AUSPAC/auspac' not in root and root != '/Users/davidstephan/Documents/AUSPAC', 'refusing the live repository'
assert root.startswith(os.path.expanduser('~/AUSPAC_rerun87/')) and root.endswith('/clone'), 'not a rerun_87a34 scratch clone (~/AUSPAC_rerun87/*/clone)'
bp = os.path.join(root, 'auspac/model/build_joint_mce.m'); tp = os.path.join(root, 'auspac/model/pf_termpe.m')
t = open(bp).read()
def rep(old, new, n=1):
    global t
    assert t.count(old) == n, f'anchor count {t.count(old)} != {n}: {old[:80]}'
    t = t.replace(old, new)
rep("neweqs  = cell(nrw,1);\nfor k = 1:nrw\n",
    "neweqs  = cell(nrw,1);\nORDV = {}; ORDE = {}; ORDERM_GAIN = struct(); om = strcmp(getenv('AUSPAC_REF_ORDERM'), '1');   % R3 ORDER-M (clone only)\nfor k = 1:nrw\n")
rep("    L  = lines{h.line};\n    % drop every expectation term",
    """    L  = lines{h.line};
    if om   % R3 ORDER-M (clone only): the native order-m forward expectation on the live target
        pnum = @(n) str2double(regexp(txt, ['(?m)^' n '\\s*=\\s*([-+0-9.eE]+)\\s*;'], 'tokens', 'once'));
        lgn = unique(regexp(L, '\\w+_pac_L\\d+', 'match'), 'stable');
        [~, so] = sort(cellfun(@(s) str2double(regexp(s, '\\d+$', 'match', 'once')), lgn)); lgn = lgn(so);
        av = [pnum(h.ec); reshape(cellfun(pnum, lgn), [], 1)];
        assert(all(isfinite(av)), 'R3 ORDER-M: a coefficient of %s is not a numeric literal in the R0 joint', h.name);
        mm = numel(av); al = zeros(mm, 1); al(mm) = av(mm); if mm > 2, al(2:mm-1) = av(2:mm-1) - av(3:mm); end
        if mm > 1, al(1) = av(1) - av(2) - 1; else, al(1) = av(1) - 1; end   % Dynare's a2alpha
        assert(abs(1 + sum(al) - av(1)) < 1e-12, 'R3 ORDER-M: A(1) identity fails for %s', h.name);
        bpw = beta.^(1:mm)'; ww = zeros(mm-1, 1); for kk = 1:mm-1, ww(kk) = sum(al(kk+1:mm).*bpw(kk+1:mm)); end
        omgain = av(1)*(1 - sum(ww))/(1 + sum(al.*bpw)); ORDERM_GAIN.(h.name) = omgain;
        dtv = sprintf('DT_MCE_%s', h.name);
        rhs = ''; for kk = 1:mm, rhs = [rhs sprintf('%+.16g*%s(+%d)', -al(kk)*bpw(kk), pv, kk)]; end %#ok<AGROW>
        if startsWith(rhs, '+'), rhs = rhs(2:end); end
        fw = dtv; for kk = 1:mm-1, fw = [fw sprintf('%+.16g*%s(+%d)', -ww(kk), dtv, kk)]; end %#ok<AGROW>
        omeq = sprintf('\\t[blockname='''',name=''%s'']\\n\\t%s =  %s+%s*(%s);\\n', pv, pv, rhs, h.ec, fw);
        ORDV{end+1} = dtv; ORDE{end+1} = sprintf('\\t[blockname='''',name=''%s'']\\n\\t%s =  %s-%s(-1);\\n', dtv, dtv, h.target, h.target); %#ok<AGROW>
        fprintf('build_joint_mce R3 ORDER-M: %s m=%d a=%s alpha=%s w=%s gain %.6f (m=1 gain %.6f)\\n', h.name, mm, mat2str(av', 6), mat2str(al', 6), mat2str(ww', 6), omgain, av(1)/(1 - beta*(1 - av(1))));
    end
    % drop every expectation term""")
rep("        gnt = sprintf('+%s*diff(%s(-1))', gp, h.trend);\n",
    "        if om, gnF06{end, 2} = sprintf('%s = 1 - (%s) - %.17g%s;   // R3 ORDER-M gain (clone only): MCE growth neutrality of %s', gp, strjoin(lg, ' + '), omgain, ex, h.name); end\n        gnt = sprintf('+%s*diff(%s(-1))', gp, h.trend);\n")
rep("                         pv, pv, h.ec, beta, pv, h.ec, h.target, h.target);\nend\n",
    "                         pv, pv, h.ec, beta, pv, h.ec, h.target, h.target);\n    if om, neweqs{k} = omeq; end   % R3 ORDER-M\nend\nif om && nrw > 0, newvars = [newvars(:); ORDV(:)]; neweqs = [neweqs(:); ORDE(:)]; nrw = numel(newvars); end   % R3 ORDER-M: the DT_MCE_ growth states\n")
old = "    txt2 = regexprep(txt2, '^model;', sprintf('au_pq_pitar_mce = 1 - au_pq_pac_L1 - au_ecm_pac_pq/(1 - %.17g*(1 - au_ecm_pac_pq));   // ROW WP3: MCE homogeneity\\nmodel;', beta), 'once', 'lineanchors');\n"
rep(old, old + "    if om, assert(isfield(ORDERM_GAIN, 'AU_PQ_NM'), 'R3 ORDER-M: no price-host gain'); txt2 = strrep(txt2, sprintf('au_ecm_pac_pq/(1 - %.17g*(1 - au_ecm_pac_pq));   // ROW WP3', beta), sprintf('%.17g;   // R3 ORDER-M gain (clone only); ROW WP3', ORDERM_GAIN.AU_PQ_NM)); end\n")
rep("              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on);\n",
    "              'file',  dst, 'anchor', opts.anchor, 'mode', opts.mode, 'pac', pac_on);\nif om && pac_on, info.pegain = cellfun(@(n) ORDERM_GAIN.(n), info.hosts); end   % R3 ORDER-M: pf_termpe's terminal gain\n")
open(bp, 'w').write(t)
u = open(tp).read()
o2 = "    ps  = ec*g/(1-aa);\n"
assert u.count(o2) == 1, 'pf_termpe anchor'
u = u.replace(o2, o2 + "    if isfield(binfo, 'pegain'), ps = binfo.pegain(k)*g; end   % R3 ORDER-M (clone only): the order-m long-run gain\n")
open(tp, 'w').write(u)
# (2) pf_map_auspac.m: the zero-pad branch of open_items/runs/clone_code_patches.diff (hunk @@ -122,6 +122,11 @@), switch-guarded
mp = os.path.join(root, 'auspac/model/pf_map_auspac.m'); v = open(mp).read()
o3 = "a.auxShared = 0; a.auxSharedChanged = 0; a.auxNew = 0;\ntry\n    ds = feval([M_.fname '.dynamic_set_auxiliary_series'], init, M_.params);\n"
assert v.count(o3) == 1, 'pf_map_auspac anchor'
n3 = ("a.auxShared = 0; a.auxSharedChanged = 0; a.auxNew = 0;\n"
      "if strcmp(getenv('AUSPAC_REF_ORDERM'), '1')   % OPEN ITEM R3 (clone only): the order-m build's lead auxiliaries read MCE-only states (PE_MCE_*, DT_MCE_*)\n"
      "    mo = setdiff(M_.endo_names(~startsWith(M_.endo_names, 'AUX_')), init.name);   % absent from the R0 history; their lead auxiliaries' initial columns are never read\n"
      "    for jm = 1:numel(mo), init = [init, dseries(zeros(init.nobs, 1), init.dates(1), mo{jm})]; end %#ok<AGROW>\n"
      "    fprintf('pf_map_auspac R3 ORDER-M: %d MCE-only states padded with zeros for the auxiliary-series call\\n', numel(mo));\n"
      "end\n"
      "try\n    ds = feval([M_.fname '.dynamic_set_auxiliary_series'], init, M_.params);\n")
v = v.replace(o3, n3); open(mp, 'w').write(v)
print('patched', bp, tp, mp)

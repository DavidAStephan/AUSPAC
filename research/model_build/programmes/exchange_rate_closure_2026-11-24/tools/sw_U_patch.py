#!/usr/bin/env python3
"""sw_U_patch.py <workspace joint.mod> -- PROGRAMME SW, ROW EU's PROTOTYPE (2026-11-25; the principal: "1. use 1.0; 2. real spread for a real exchange
rate ...; 3. once 1, 2 done move onto landing"). A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted), on the LIVE joint (not on sw_N / sw_S). It edits
the workspace joint and the workspace copies of parity/auspac_baseline.m, model/pf_emref_attach.m, pf_uref_auspac.m, pf_exhibit_setup.m and
build_joint_mce.m. THE FORM:
  (1) the closure reads the RULE's rate: AU_I_SYS is the policy rule's own equation without its residual; AU_SPR reads it (au_em_s = 1);
      the hard-coded jump goes (au_em_b = 0).
  (2) UIP with an explicit expectation of the REAL rate-gap spread, at 1.0 of the discounted expected sum. The gap law keeps its ported nominal leg;
      the increment enters in gap form (zero on history and on the no-shock path, as rows GA / UIP / EM):
          AU_PV_PID = the discounted (0.92) expected inflation-gap differential, EX-ANTE (home less US, quarter t+j+1)
                      R0: the belief layer's forecast, h-vector from the reference companion (the scratch build of 2026-11-25, whose control
                      reproduced the stored nominal literal to 12 digits);  MCE / HY: 0.08*(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1)) + 0.92*AU_PV_PID(+1)
                      (the gap to the TARGET: AU_I_GAP is the rate net of the target, not of the trend belief AU_PIBAR; with AU_PI_GAP a trend-belief shock
                      read as a real-rate rise, evidence/td_EU_pibar_gap.out)
          AU_RUX    = (au_ru_k - au_s_uip)*AU_PV_I_UIP - au_ru_k*AU_PV_PID            au_ru_k = (1-au_s_rho)/(1-0.92)/100  (DERIVED: 1.0 of the sum)
          AU_S_GAP  = ... - au_ru_on*100*(AU_RUX - X_AU_RUREF)
"""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('au_em_s', 'au_ru_on', 'au_ru_k', 'AU_I_SYS', 'AU_PV_PID', 'AU_RUX', 'X_AU_RUREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
rule = '\tAU_I_GAP =  au_taylor_rho*AU_I_GAP(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1)+res_AU_I_GAP;'
assert t.count(rule) == 1, 'the policy rule is not the line the shadow rate is written from'
shadow = rule.replace('AU_I_GAP', 'AU_I_SYS').replace('+res_AU_I_SYS;', ';'); assert 'res_' not in shadow
t = sub(t, '\tAU_SPR =  AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;', '\tAU_SPR =  au_em_s*AU_I_SYS+(1-au_em_s)*AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_AU_SPREF;', 'the spread')
t = sub(t, '+au_s_nfa*100*AU_NFA_BAR(-1)+res_AU_S_GAP;', '+au_s_nfa*100*AU_NFA_BAR(-1)-au_ru_on*100*(AU_RUX-X_AU_RUREF)+res_AU_S_GAP;', 'the gap law')
PID = ('\tAU_PV_PID =  0.071562680483*AU_BS_G_GAP(-1)+0.040101634678*AU_BS_S_GAP(-1)/100-0.143864614406*AU_BS_S_GAP_LAG(-1)/100+0.652924298682*AU_BS_YHAT_NM(-1)'
       '+0.115550508608*AU_BS_QM_GAP(-1)+0.054426004609*AU_BS_YHAT_NMK_GAP(-1)+0.385315463554*AU_BS_YHAT_DW_GAP(-1)-0.023401214297*AU_I_GAP(-1)'
       '+0.010569995831*AU_BS_PI_GAP(-1)+0.355721859695*AU_BS_U_GAP(-1)/100+0.095586534056*AU_BS_YHAT_US(-1)/100-0.085398297156*AU_PI_US_GAP(-1)'
       '+0.001170092152*(AU_PI_M(-1)-au_pi_ss)+0.000453129969*100*AU_DPCOM(-1);')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_I_SYS']\n" + shadow + "\n\n\t[blockname='',name='AU_PV_PID']\n" + PID + "\n\n"
        "\t[blockname='',name='AU_RUX']\n\tAU_RUX =  (au_ru_k-au_s_uip)*AU_PV_I_UIP-au_ru_k*AU_PV_PID;\n\nend;", 'the new laws')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_I_SYS\n\tAU_PV_PID\n\tAU_RUX\n\tpe_yh\n;\n', 'the variable declarations')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_AU_RUREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_em_s\n\tau_ru_on\n\tau_ru_k\n\tau_ga_sh\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_em_s = 1;\nau_ru_on = 1;\nau_ru_k = (1-au_s_rho)/(1-0.92)/100;\nau_ga_sh = 0.2233;', 'the parameter values')
n = len(re.findall(r'^au_em_b = 3\.0;', t, re.M)); assert n == 1, 'au_em_b assignment occurs %d times' % n
t = re.sub(r'^au_em_b = 3\.0;', 'au_em_b = 0;', t, flags=re.M)
open(p, 'w', encoding='utf-8').write(t)

root = os.path.dirname(os.path.dirname(p))
def edit(rel, pairs):
    f = os.path.join(root, rel); s = open(f, encoding='utf-8').read()
    if all(new in s for _, new, _ in pairs): return   # already patched
    for old, new, what in pairs: s = sub(s, old, new, rel + ': ' + what)
    open(f, 'w', encoding='utf-8').write(s)
G2 = "{'au_em_on', 'au_nfw_on'}"; G3 = "{'au_em_on', 'au_nfw_on', 'au_ru_on'}"
edit('parity/auspac_baseline.m', [
    ("if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
     "if any(strcmp(M_.endo_names, 'AU_I_SYS')) && ~any(strcmp(dbase.name, 'AU_I_SYS'))   % ROW EU (prototype): the shadow rate starts at the realised rate; the two statics at zero\n"
     "    dbase.AU_I_SYS = dseries(dbase.AU_I_GAP.data, dbase.dates(1), 'AU_I_SYS');\n"
     "    for eun = {'AU_PV_PID', 'AU_RUX', 'X_AU_RUREF'}, dbase.(eun{1}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), eun{1}); end\n"
     "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the histories'),
    ("if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end",
     "if ~isempty(jse), gnm{end+1} = 'au_em_on'; gnm{end+1} = 'au_nfw_on'; end; jru = find(strcmp(exon, 'X_AU_RUREF'), 1); if ~isempty(jru), gnm{end+1} = 'au_ru_on'; end   % ROW EU", 'the gate'),
    ("spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data); X0(:, jse) = spq(ilast + (1:T));",
     "spq = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data);\n"
     "            if any(strcmp(M_.param_names, 'au_em_s'))   % ROW EU: the spread the row reads, the shadow rate at weight au_em_s\n"
     "                eus = M_.params(strcmp(M_.param_names, 'au_em_s')); spq = eus*sref.AU_I_SYS.data + (1 - eus)*sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data);\n"
     "            end\n"
     "            X0(:, jse) = spq(ilast + (1:T));\n"
     "            if ~isempty(jru), rux = sref.AU_RUX.data; X0(:, jru) = rux(ilast + (1:T)); fprintf('auspac_baseline ROW EU: X_AU_RUREF filled from the all-terms-off no-shock path (Q1 %.6f, Q%d %.6f)\\n', X0(1, jru), T, X0(T, jru)); end",
     'the reference fill')])
edit('model/pf_emref_attach.m', [
    (G2, G3, 'the gates'),
    ("assert(numel(ige) == 2,", "assert(numel(ige) >= 2,", 'the gate count (ROW EU: + au_ru_on when the row is built)'),
    ("spr = (Y(iI, q) - (Y(iUS, q) - Y(iBU, q))).';",
     "spr = (Y(iI, q) - (Y(iUS, q) - Y(iBU, q))).';\n"
     "ieus = find(strcmp(M_.param_names, 'au_em_s'), 1);   % ROW EU: the spread the row reads, the shadow rate at weight au_em_s\n"
     "if ~isempty(ieus), eus = M_.params(ieus); spr = (eus*Y(ix('AU_I_SYS'), q) + (1 - eus)*Y(iI, q) - (Y(iUS, q) - Y(iBU, q))).'; end", 'the spread'),
    ("fprintf('pf_emref_attach ROW EM: X_AU_SPREF / X_AU_NFREF from the forward",
     "jru = find(strcmp(M_.exo_names, 'X_AU_RUREF'), 1);   % ROW EU: the UIP increment's reference, the same path\n"
     "if ~isempty(jru)\n"
     "    cR = find(a.x2p == jru); assert(numel(cR) == 1, 'pf_emref_attach ROW EU: X_AU_RUREF is not a mapped column'); rux = Y(ix('AU_RUX'), q).';\n"
     "    for fld = {'Xall', 'Xbase'}\n"
     "        if ~isfield(a, fld{1}) || isempty(a.(fld{1})), continue; end\n"
     "        X = a.(fld{1}); n = size(X, 1); m = min(n, Tn); X(1:m, cR) = rux(1:m); if n > Tn, X(Tn+1:n, cR) = rux(Tn); end; a.(fld{1}) = X;\n"
     "    end\n"
     "    fprintf('pf_emref_attach ROW EU: X_AU_RUREF from the same path (Q1 %+.6f Q%d %+.6f)\\n', rux(1), Tn, rux(Tn));\n"
     "end\n"
     "fprintf('pf_emref_attach ROW EM: X_AU_SPREF / X_AU_NFREF from the forward", 'the reference')])
edit('model/pf_uref_auspac.m', [(G2, G3, 'the gates')])   # no trailing comment: the list sits mid-statement
edit('model/pf_exhibit_setup.m', [(G2, G3, 'the gates')])
edit('model/build_joint_mce.m', [
    ("    fin.uipline = hitu;",
     "    fin.uipline = hitu;\n"
     "    % ROW EU: the expected inflation-gap differential, EX-ANTE, by the same forward recursion (R0's belief literal is replaced, never summed with)\n"
     "    hitp = find(~cellfun(@isempty, regexp(lines, '^\\s*AU_PV_PID\\s*=.*;\\s*$', 'once')));\n"
     "    assert(numel(hitp) <= 1, 'build_joint_mce ROW EU: expected at most one AU_PV_PID equation, found %d', numel(hitp));\n"
     "    if ~isempty(hitp), lines{hitp} = sprintf('\\tAU_PV_PID =  (1-%.16g)*(AU_PI_GAP_TAR(+1)-AU_PI_US_GAP(+1))+%.16g*AU_PV_PID(+1);', beta_uip, beta_uip); end",
     'the forward recursion')])
print('sw_U_patch: row EU prototype installed (shadow closure, no jump, real-rate UIP at 1.0 of the discounted sum)')

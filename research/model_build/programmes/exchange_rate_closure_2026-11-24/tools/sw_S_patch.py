#!/usr/bin/env python3
"""sw_S_patch.py <workspace joint.mod> -- PROGRAMME SW, the deep read of 2026-11-25 (stages/S4.md). A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted),
applied AFTER sw_N_patch.py. THE INTEGRAL READS THE RULE'S RATE, NOT THE REALISED RATE.
Row EM integrates the realised policy-rate spread, which carries the rule's residual (a policy shock, a scenario's rate path). An integral returns to
zero only when the cumulated spread is zero, so a discretionary tightening has to be paid back by an equal cumulated easing. Here the level term reads
the SHADOW rate, the rule's own equation without its residual:
    AU_I_SYS = au_taylor_rho*AU_I_SYS(-1) + au_taylor_pi_r*AU_PI_GAP_TAR(-1) + au_taylor_u_r*AU_U_GAP(-1)
    AU_SPRS  = AU_I_SYS - (AU_I_US - AU_IBAR_US) - X_AU_SPSREF
    AU_SEI_L = AU_SEI_L(-1) - au_em_a*(au_em_s*AU_SPRS + (1-au_em_s)*AU_SPR) - au_em_b*(AU_SPR - AU_SPR(-1))
The jump term keeps the realised spread (a proportional term, it leaves no stock behind). au_em_s = 0 (default) is row EM as landed: the null control.
For every shock that does not move the rule's residual, AU_I_SYS and AU_I_GAP have the same deviation, so au_em_s = 1 changes policy-rate shocks only."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
assert 'AU_SEX_L' in t, 'apply sw_N_patch.py first'
for name in ('au_em_s', 'AU_I_SYS', 'AU_SPRS', 'X_AU_SPSREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, '\tAU_SEI_L =  AU_SEI_L(-1)-au_em_a*AU_SPR-au_em_b*(AU_SPR-AU_SPR(-1));',
        '\tAU_SEI_L =  AU_SEI_L(-1)-au_em_a*(au_em_s*AU_SPRS+(1-au_em_s)*AU_SPR)-au_em_b*(AU_SPR-AU_SPR(-1));', 'the integral')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_I_SYS']\n\tAU_I_SYS =  au_taylor_rho*AU_I_SYS(-1)+au_taylor_pi_r*AU_PI_GAP_TAR(-1)+au_taylor_u_r*AU_U_GAP(-1);\n\n"
        "\t[blockname='',name='AU_SPRS']\n\tAU_SPRS =  AU_I_SYS-(AU_I_US-AU_IBAR_US)-X_AU_SPSREF;\n\nend;", 'the new laws')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_I_SYS\n\tAU_SPRS\n\tpe_yh\n;\n', 'the variable declarations')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_AU_SPSREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tau_em_s\n\tau_ga_sh\n', 'the parameter declaration')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nau_em_s = 0;\nau_ga_sh = 0.2233;', 'the parameter value')
open(p, 'w', encoding='utf-8').write(t)

b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
if 'PROGRAMME SW S4b' not in s:
    s = sub(s, "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
            "if any(strcmp(M_.endo_names, 'AU_I_SYS')) && ~any(strcmp(dbase.name, 'AU_I_SYS'))   % PROGRAMME SW S4b: the shadow rate starts at the realised rate\n"
            "    dbase.AU_I_SYS = dseries(dbase.AU_I_GAP.data, dbase.dates(1), 'AU_I_SYS'); dbase.AU_SPRS = dseries(zeros(dbase.nobs, 1), dbase.dates(1), 'AU_SPRS');\n"
            "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the history')
    s = sub(s, "            X0(:, jse) = spq(ilast + (1:T));",
            "            X0(:, jse) = spq(ilast + (1:T));\n"
            "            jss = find(strcmp(exon, 'X_AU_SPSREF'), 1);\n"
            "            if ~isempty(jss), s4s = sref.AU_I_SYS.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data); X0(:, jss) = s4s(ilast + (1:T)); fprintf('PROGRAMME SW S4b: X_AU_SPSREF filled (Q1 %.4f, Q%d %.4f)\\n', X0(1, jss), T, X0(T, jss)); end", 'the reference fill')
    open(b, 'w', encoding='utf-8').write(s)
# the forward regimes: the same two references on the forward model's own EM-off no-shock path (the workspace copy of pf_emref_attach.m)
e = os.path.join(os.path.dirname(p), 'pf_emref_attach.m'); s = open(e, encoding='utf-8').read()
if 'PROGRAMME SW S4b' not in s:
    s = sub(s, "fprintf('pf_emref_attach ROW EM: X_AU_SPREF / X_AU_NFREF from the forward",
            "if ~isempty(ix('AU_I_SYS'))   % PROGRAMME SW S4b: the shadow-rate and the price-level references, on the same path\n"
            "    s4n = {'X_AU_SPSREF', 'X_AU_EMPREF'}; s4v = {(Y(ix('AU_I_SYS'), q) - (Y(iUS, q) - Y(iBU, q))).', (Y(ix('AU_PQ_NM_CYC'), q) - Y(ix('AU_PCM_F_L'), q)).'};\n"
            "    for s4k = 1:2\n"
            "        s4j = find(strcmp(M_.exo_names, s4n{s4k}), 1); if isempty(s4j), continue; end\n"
            "        s4c = find(a.x2p == s4j); assert(numel(s4c) == 1, 'pf_emref_attach S4b: %s is not a mapped column', s4n{s4k});\n"
            "        for fld = {'Xall', 'Xbase'}\n"
            "            if ~isfield(a, fld{1}) || isempty(a.(fld{1})), continue; end\n"
            "            X = a.(fld{1}); n = size(X, 1); m = min(n, Tn); X(1:m, s4c) = s4v{s4k}(1:m); if n > Tn, X(Tn+1:n, s4c) = s4v{s4k}(Tn); end; a.(fld{1}) = X;\n"
            "        end\n"
            "    end\n"
            "    fprintf('pf_emref_attach S4b: X_AU_SPSREF / X_AU_EMPREF from the same path (shadow spread Q1 %+.4f Q%d %+.4f)\\n', s4v{1}(1), Tn, s4v{1}(Tn));\n"
            "end\n"
            "fprintf('pf_emref_attach ROW EM: X_AU_SPREF / X_AU_NFREF from the forward", 'the forward references')
    open(e, 'w', encoding='utf-8').write(s)
print('sw_S_patch: the shadow-rate integral installed, off at au_em_s = 0')

#!/usr/bin/env python3
"""sw_A_patch.py <workspace joint.mod> -- PROGRAMME SW, OPTION A (the external anchor). A TEST PATCH FOR THE DEV WORKSPACE ONLY (asserted). It edits the
workspace joint AND the workspace copy of parity/auspac_baseline.m. Three forms, each gated by its own parameter (all zero = inert; sw_nf_on is the
all-terms-off gate the baseline's reference pass switches off):
    AU_NFD_L = AU_NFA_BAR(-1) - AU_NFA_GDP(-1) - X_SW_NFREF       NFA's shortfall from its anchor, NET of its own no-shock path (% of quarterly GDP)
    A1  AU_S_GAP  = ... + sw_nf_on*sw_a1*AU_NFD_L                 a risk premium in the gap law (the leg row AB2 removed, read as a deviation)
    A2  AU_S_BAR  = ... + sw_nf_on*sw_theta_x*AU_NFX_L,  AU_NFX_L = sw_rho_x*AU_NFX_L(-1) + (1-sw_rho_x)*AU_NFD_L     a proportional level anchor
    A3  AU_S_BAR  = ... + sw_nf_on*AU_NFI_L,             AU_NFI_L = AU_NFI_L(-1) + sw_k_x*AU_NFD_L                    an integral level anchor (Murphy)
A shortfall (AU_NFD_L > 0) DEPRECIATES (AU_S_GAP / AU_S_BAR rise). Units: % of real rate per % of quarterly GDP; both percent class, no bridge.
X_SW_NFREF is the gap-form reference (as rows GA, TB): the R0 baseline fills it from its all-terms-off pass (sw_nf_on = 0), so AU_NFD_L is zero on
the no-shock path and the launch path is unchanged by construction; it also saves the path for a forward model in the same session (tempdir).
Every anchor the solve patch (sw_slv_patch.py) uses is kept intact, so the two compose. Every new name is asserted absent."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('sw_nf_on', 'sw_a1', 'sw_theta_x', 'sw_rho_x', 'sw_k_x', 'AU_NFD_L', 'AU_NFX_L', 'AU_NFI_L', 'X_SW_NFREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, '-100*au_pcib_theta*AU_PCIB_L;', '+sw_nf_on*(sw_theta_x*AU_NFX_L+AU_NFI_L)-100*au_pcib_theta*AU_PCIB_L;', 'the equilibrium rate (A2, A3)')
t = sub(t, '+res_AU_S_GAP;', '+sw_nf_on*sw_a1*AU_NFD_L+res_AU_S_GAP;', 'the gap law (A1)')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_NFD_L']\n"
        '\tAU_NFD_L =  AU_NFA_BAR(-1)-AU_NFA_GDP(-1)-X_SW_NFREF;\n\n'
        "\t[blockname='',name='AU_NFX_L']\n"
        '\tAU_NFX_L =  sw_rho_x*AU_NFX_L(-1)+(1-sw_rho_x)*AU_NFD_L;\n\n'
        "\t[blockname='',name='AU_NFI_L']\n"
        '\tAU_NFI_L =  AU_NFI_L(-1)+sw_k_x*AU_NFD_L;\n\nend;', 'the new laws, the last equations')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_NFD_L\n\tAU_NFX_L\n\tAU_NFI_L\n\tpe_yh\n;\n', 'the variable declarations')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_SW_NFREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tsw_nf_on\n\tsw_a1\n\tsw_theta_x\n\tsw_rho_x\n\tsw_k_x\n\tau_ga_sh\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nsw_nf_on = 1;\nsw_a1 = 0;\nsw_theta_x = 0;\nsw_rho_x = 0.9;\nsw_k_x = 0;\nau_ga_sh = 0.2233;', 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)

b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
if 'PROGRAMME SW A' not in s:
    s = sub(s, "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
            "if any(strcmp(M_.endo_names, 'AU_NFD_L')) && ~any(strcmp(dbase.name, 'AU_NFD_L'))   % PROGRAMME SW A: the three new states start at zero\n"
            "    for swn = {'AU_NFD_L', 'AU_NFX_L', 'AU_NFI_L'}, dbase.(swn{1}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), swn{1}); end\n"
            "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the zero history')
    s = sub(s, "jga = find(strcmp(exon, 'X_AU_GAREF'), 1);", "jga = find(strcmp(exon, 'X_AU_GAREF'), 1); jsw = find(strcmp(exon, 'X_SW_NFREF'), 1);", 'jsw')
    s = sub(s, "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end", "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end; if ~isempty(jsw), gnm{end+1} = 'sw_nf_on'; end", 'the gate')
    s = sub(s, "        if ~isempty(jtb)   % REVIEW ROW TB",
            "        if ~isempty(jsw)   % PROGRAMME SW A: X(t) = (AU_NFA_BAR - AU_NFA_GDP) of quarter t-1 on the all-terms-off no-shock path\n"
            "            swd = sref.AU_NFA_BAR.data - sref.AU_NFA_GDP.data; X0(:, jsw) = swd(ilast + (0:T-1)); save(fullfile(tempdir, 'sw_nfref.mat'), 'swd', 'ilast');\n"
            "            fprintf('PROGRAMME SW A: X_SW_NFREF filled from the all-terms-off no-shock path (Q1 %.4f, Q%d %.4f)\\n', X0(1, jsw), T, X0(T, jsw));\n"
            "        end\n"
            "        if ~isempty(jtb)   % REVIEW ROW TB", 'the fill')
    s = sub(s, "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded",
            "        if ~isempty(jsw) && isfile(fullfile(tempdir, 'sw_nfref.mat'))   % PROGRAMME SW A: a forward model reads the R0 reference of the same session\n"
            "            swS = load(fullfile(tempdir, 'sw_nfref.mat')); swn = min(T, numel(swS.swd) - swS.ilast + 1); X0(1:swn, jsw) = swS.swd(swS.ilast + (0:swn-1)); X0(swn+1:end, jsw) = X0(swn, jsw);\n"
            "            innov0 = dseries(X0, last+1, exon); fprintf('PROGRAMME SW A: X_SW_NFREF from the R0 reference (forward model, %d quarters)\\n', swn);\n"
            "        end\n"
            "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded", 'the forward branch')
    open(b, 'w', encoding='utf-8').write(s)
print('sw_A_patch: options A1/A2/A3 installed, all gated off (sw_a1 = sw_theta_x = sw_k_x = 0)')

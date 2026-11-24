#!/usr/bin/env python3
"""sw_E_patch.py <workspace joint.mod> -- PROGRAMME SW, OPTION EM (the EMMA closure of the exchange rate). A TEST PATCH FOR THE DEV WORKSPACE ONLY
(asserted). It edits the workspace joint AND the workspace copy of parity/auspac_baseline.m. EMMA's backward TWI equation (references/emma/15.finblock.prg)
    dlog(rtwi) = 0.25*rnsp1y/100 + 0.75*d(rnsp1y)/100 + 0.5*dlog(ptt)
makes the exchange rate an INTEGRAL of the interest spread: it keeps moving until the domestic rate is back at the world rate, so with a fixed neutral
rate equal to the world rate a permanent demand shock is absorbed by the exchange rate without calibrated legs. Here, gated by sw_e_on (the
all-terms-off gate the baseline's reference pass switches off):
    AU_SPR   = AU_I_GAP - (AU_I_US - AU_IBAR_US) - X_SW_SPREF          the policy-rate spread over the world rate (%/q), net of its no-shock path
    AU_SEI_L = AU_SEI_L(-1) - sw_e_a*AU_SPR - sw_e_b*(AU_SPR - AU_SPR(-1))
    AU_S_BAR = ... + sw_e_on*AU_SEI_L
A positive spread APPRECIATES (AU_S_BAR falls; + = depreciation). Units: AU_SEI_L is % of the real rate, AU_SPR %/q, both percent class, no bridge.
EMMA's 0.25 per annual point a quarter is sw_e_a = 1.0 per %/q; its 0.75 is sw_e_b = 3.0. X_SW_SPREF(t) is the spread on the baseline's all-terms-off
pass (quarter t), saved for a forward model in the same session (tempdir). Anchors of sw_A_patch.py / sw_B_patch.py / sw_slv_patch.py kept intact."""
import os, re, sys
p = sys.argv[1]; assert '/AUSPAC_devws/' in p, 'this patch is for the dev workspace only'
t = open(p, encoding='utf-8').read()
def sub(t, old, new, what):
    assert t.count(old) == 1, '%s: anchor occurs %d times' % (what, t.count(old)); return t.replace(old, new)
for name in ('sw_e_on', 'sw_e_a', 'sw_e_b', 'AU_SPR', 'AU_SEI_L', 'X_SW_SPREF'):
    assert not re.search(r'\b' + name + r'\b', t), 'the name %s already exists in the joint' % name
t = sub(t, '-100*au_pcib_theta*AU_PCIB_L;', '+sw_e_on*AU_SEI_L-100*au_pcib_theta*AU_PCIB_L;', 'the equilibrium rate')
t = sub(t, '\nend;', "\n\t[blockname='',name='AU_SPR']\n"
        '\tAU_SPR =  AU_I_GAP-(AU_I_US-AU_IBAR_US)-X_SW_SPREF;\n\n'
        "\t[blockname='',name='AU_SEI_L']\n"
        '\tAU_SEI_L =  AU_SEI_L(-1)-sw_e_a*AU_SPR-sw_e_b*(AU_SPR-AU_SPR(-1));\n\nend;', 'the new laws, the last equations')
t = sub(t, '\n\tpe_yh\n;\n', '\n\tAU_SPR\n\tAU_SEI_L\n\tpe_yh\n;\n', 'the variable declarations')
t = sub(t, '\n\tres_AU_PCOM_BAR\n', '\n\tX_SW_SPREF\n\tres_AU_PCOM_BAR\n', 'the exogenous declaration')
t = sub(t, '\n\tau_ga_sh\n', '\n\tsw_e_on\n\tsw_e_a\n\tsw_e_b\n\tau_ga_sh\n', 'the parameter declarations')
t = sub(t, '\nau_ga_sh = 0.2233;', '\nsw_e_on = 1;\nsw_e_a = 0;\nsw_e_b = 0;\nau_ga_sh = 0.2233;', 'the parameter values')
open(p, 'w', encoding='utf-8').write(t)

b = os.path.join(os.path.dirname(os.path.dirname(p)), 'parity', 'auspac_baseline.m'); s = open(b, encoding='utf-8').read()
if 'PROGRAMME SW EM' not in s:
    s = sub(s, "if strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')",
            "if any(strcmp(M_.endo_names, 'AU_SEI_L')) && ~any(strcmp(dbase.name, 'AU_SEI_L'))   % PROGRAMME SW EM: the two new states start at zero\n"
            "    for swn = {'AU_SPR', 'AU_SEI_L'}, dbase.(swn{1}) = dseries(zeros(dbase.nobs, 1), dbase.dates(1), swn{1}); end\n"
            "end\nif strcmp(getenv('AUSPAC_SCRATCH_ZERO_FILL'), '1')", 'the zero history')
    s = sub(s, "jga = find(strcmp(exon, 'X_AU_GAREF'), 1);", "jga = find(strcmp(exon, 'X_AU_GAREF'), 1); jse = find(strcmp(exon, 'X_SW_SPREF'), 1);", 'jse')
    s = sub(s, "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end", "if ~isempty(jtb), gnm{end+1} = 'au_tbn_on'; end; if ~isempty(jse), gnm{end+1} = 'sw_e_on'; end", 'the gate')
    s = sub(s, "        if ~isempty(jtb)   % REVIEW ROW TB",
            "        if ~isempty(jse)   % PROGRAMME SW EM: X(t) = the policy-rate spread over the world rate in quarter t, on the all-terms-off no-shock path\n"
            "            swe = sref.AU_I_GAP.data - (sref.AU_I_US.data - sref.AU_IBAR_US.data); X0(:, jse) = swe(ilast + (1:T)); save(fullfile(tempdir, 'sw_spref.mat'), 'swe', 'ilast');\n"
            "            fprintf('PROGRAMME SW EM: X_SW_SPREF filled from the all-terms-off no-shock path (Q1 %.4f, Q%d %.4f)\\n', X0(1, jse), T, X0(T, jse));\n"
            "        end\n"
            "        if ~isempty(jtb)   % REVIEW ROW TB", 'the fill')
    s = sub(s, "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded",
            "        if ~isempty(jse) && isfile(fullfile(tempdir, 'sw_spref.mat'))   % PROGRAMME SW EM: a forward model reads the R0 reference of the same session\n"
            "            swS = load(fullfile(tempdir, 'sw_spref.mat')); swn = min(T, numel(swS.swe) - swS.ilast); X0(1:swn, jse) = swS.swe(swS.ilast + (1:swn)); X0(swn+1:end, jse) = X0(swn, jse);\n"
            "            innov0 = dseries(X0, last+1, exon); fprintf('PROGRAMME SW EM: X_SW_SPREF from the R0 reference (forward model, %d quarters)\\n', swn);\n"
            "        end\n"
            "        if ~isempty(jrp), fprintf('auspac_baseline ROW DB5.3: a forward model is loaded", 'the forward branch')
    open(b, 'w', encoding='utf-8').write(s)
print('sw_E_patch: option EM installed, gated off (sw_e_a = sw_e_b = 0)')
